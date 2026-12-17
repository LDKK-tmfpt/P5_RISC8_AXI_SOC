`timescale 1ns/1ps
module risc8_pipe (
    input  wire        clk,
    input  wire        rst_n,
    output wire [7:0]  pc_out,
    input  wire [15:0] instr_in,
    output wire        dreq,
    output wire        dwe,
    output wire [7:0]  daddr,
    output wire [7:0]  dwdata,
    input  wire        ddone,
    input  wire [7:0]  drdata,
    output wire        retire,
    output wire        halted
);
    localparam OP_NOP = 4'h0, OP_ADD = 4'h1, OP_XOR = 4'h5, OP_SHL = 4'h6,
               OP_SHR = 4'h7, OP_LDI = 4'h8, OP_ADDI= 4'h9, OP_LD  = 4'hA,
               OP_ST  = 4'hB, OP_BEQZ= 4'hC, OP_BNEZ= 4'hD, OP_JMP = 4'hE,
               OP_HALT= 4'hF;

    reg [7:0]  pc;
    reg        halt_seen;
    reg [15:0] fd_instr;
    reg        fd_valid;

    wire [3:0] id_op  = fd_instr[15:12];
    wire [2:0] id_rd  = fd_instr[11:9];
    wire [2:0] id_rs1 = fd_instr[8:6];
    wire [2:0] id_rs2 = fd_instr[5:3];
    wire [7:0] id_imm = fd_instr[7:0];

    wire id_rtype = (id_op >= OP_ADD) && (id_op <= OP_SHR);
    wire [2:0] id_srca = (id_op == OP_ADDI) ? id_rd : id_rs1;
    wire id_usea = id_rtype || (id_op == OP_ADDI) || (id_op == OP_LD) || (id_op == OP_ST);
    wire [2:0] id_srcb = id_rtype ? id_rs2 : id_rd;
    wire id_useb = ((id_op >= OP_ADD) && (id_op <= OP_XOR)) || (id_op == OP_ST) ||
                   (id_op == OP_BEQZ) || (id_op == OP_BNEZ);
    wire id_bimm = (id_op == OP_LDI) || (id_op == OP_ADDI);
    wire id_we   = (id_op >= OP_ADD) && (id_op <= OP_LD) && (id_rd != 3'd0);

    wire [7:0] rf_a, rf_b;

    reg        de_valid;
    reg [3:0]  de_op;
    reg [2:0]  de_rd;
    reg        de_we;
    reg [1:0]  de_fwd_a, de_fwd_b;
    reg [7:0]  de_a, de_b, de_imm;

    reg        em_valid;
    reg [3:0]  em_op;
    reg [2:0]  em_rd;
    reg        em_we;
    reg [7:0]  em_res, em_addr, em_sdata;

    reg        mw_valid;
    reg [2:0]  mw_rd;
    reg        mw_we;
    reg [7:0]  mw_res;

    regfile u_regfile (
        .clk     (clk),
        .rst_n   (rst_n),
        .we      (mw_valid && mw_we),
        .waddr   (mw_rd),
        .wdata   (mw_res),
        .raddr_a (id_srca),
        .rdata_a (rf_a),
        .raddr_b (id_srcb),
        .rdata_b (rf_b)
    );

    wire [7:0] id_a = (mw_valid && mw_we && (mw_rd == id_srca)) ? mw_res : rf_a;
    wire [7:0] id_b = id_bimm ? id_imm :
                      (mw_valid && mw_we && (mw_rd == id_srcb)) ? mw_res : rf_b;

`ifdef NO_FORWARDING
    wire [1:0] id_fwd_a = 2'd0;
    wire [1:0] id_fwd_b = 2'd0;
`else
    wire [1:0] id_fwd_a = (id_usea && de_valid && de_we && (de_rd == id_srca)) ? 2'd2 :
                          (id_usea && em_valid && em_we && (em_rd == id_srca)) ? 2'd1 : 2'd0;
    wire [1:0] id_fwd_b = (id_useb && de_valid && de_we && (de_rd == id_srcb)) ? 2'd2 :
                          (id_useb && em_valid && em_we && (em_rd == id_srcb)) ? 2'd1 : 2'd0;
`endif

    wire [7:0] ex_a = (de_fwd_a == 2'd2) ? em_res : (de_fwd_a == 2'd1) ? mw_res : de_a;
    wire [7:0] ex_b = (de_fwd_b == 2'd2) ? em_res : (de_fwd_b == 2'd1) ? mw_res : de_b;
    wire [7:0] alu_y;

    alu u_alu (
        .op (de_op),
        .a  (ex_a),
        .b  (ex_b),
        .y  (alu_y)
    );

    wire ex_b_zero = (de_fwd_b == 2'd2) ? (em_res == 8'h00) :
                     (de_fwd_b == 2'd1) ? (mw_res == 8'h00) : (de_b == 8'h00);
    wire ex_take = de_valid && ((de_op == OP_JMP) ||
                                ((de_op == OP_BEQZ) && ex_b_zero) ||
                                ((de_op == OP_BNEZ) && !ex_b_zero));
    wire ex_halt = de_valid && (de_op == OP_HALT);

    wire em_mem   = em_valid && ((em_op == OP_LD) || (em_op == OP_ST));
    assign dreq   = em_mem;
    assign dwe    = (em_op == OP_ST);
    assign daddr  = em_addr;
    assign dwdata = em_sdata;
    wire [7:0] mem_res = (em_op == OP_LD) ? drdata : em_res;

    wire freeze = em_mem && !ddone;
    wire ld_use = de_valid && (de_op == OP_LD) && de_we &&
                  ((id_usea && (id_srca == de_rd)) || (id_useb && (id_srcb == de_rd)));

`ifdef NO_FORWARDING
    wire raw_ex  = de_valid && de_we &&
                   ((id_usea && (id_srca == de_rd)) || (id_useb && (id_srcb == de_rd)));
    wire raw_mem = em_valid && em_we &&
                   ((id_usea && (id_srca == em_rd)) || (id_useb && (id_srcb == em_rd)));
    wire stall_id = fd_valid && (raw_ex || raw_mem);
`else
    wire stall_id = fd_valid && ld_use;
`endif

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc        <= 8'h00;
            fd_instr  <= 16'h0000;
            fd_valid  <= 1'b0;
            halt_seen <= 1'b0;
            de_valid  <= 1'b0; de_op <= OP_NOP; de_rd <= 3'd0; de_we <= 1'b0;
            de_fwd_a  <= 2'd0; de_fwd_b <= 2'd0; de_a <= 8'h00; de_b <= 8'h00; de_imm <= 8'h00;
            em_valid  <= 1'b0; em_op <= OP_NOP; em_rd <= 3'd0; em_we <= 1'b0;
            em_res    <= 8'h00; em_addr <= 8'h00; em_sdata <= 8'h00;
            mw_valid  <= 1'b0; mw_rd <= 3'd0; mw_we <= 1'b0; mw_res <= 8'h00;
        end else if (!freeze) begin
            mw_valid <= em_valid;
            mw_rd    <= em_rd;
            mw_we    <= em_we;
            mw_res   <= mem_res;

            em_valid <= de_valid;
            em_op    <= de_op;
            em_rd    <= de_rd;
            em_we    <= de_we;
            em_res   <= alu_y;
            em_addr  <= ex_a;
            em_sdata <= ex_b;

            de_rd    <= id_rd;
            de_fwd_a <= id_fwd_a;
            de_fwd_b <= id_fwd_b;
            de_a     <= id_a;
            de_b     <= id_b;
            de_imm   <= id_imm;

            if (ex_take || ex_halt || stall_id) begin
                de_valid <= 1'b0;
                de_op    <= OP_NOP;
                de_we    <= 1'b0;
            end else begin
                de_valid <= fd_valid;
                de_op    <= fd_valid ? id_op : OP_NOP;
                de_we    <= fd_valid && id_we;
            end

            if (!stall_id)
                fd_instr <= instr_in;

            if (ex_halt) begin
                halt_seen <= 1'b1;
                fd_valid  <= 1'b0;
            end else if (ex_take) begin
                pc       <= de_imm;
                fd_valid <= 1'b0;
            end else if (!stall_id && !halt_seen) begin
                fd_valid <= 1'b1;
                pc       <= pc + 8'd1;
            end else if (halt_seen) begin
                fd_valid <= 1'b0;
            end
        end
    end

    assign pc_out = pc;
    assign retire = mw_valid && !freeze;
    assign halted = halt_seen;
endmodule
