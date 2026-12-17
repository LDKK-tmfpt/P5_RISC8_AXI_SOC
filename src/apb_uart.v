`timescale 1ns/1ps
module apb_uart #(
    parameter CLKS_PER_BIT = 868
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] paddr,
    input  wire [31:0] pwdata,
    output reg  [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    input  wire        rx,
    output wire        tx
);
    localparam REG_TX = 2'd0, REG_STATUS = 2'd1, REG_RX = 2'd2;
    wire [1:0] reg_sel = paddr[3:2];

`ifdef APB_WAIT
    reg [1:0] wait_cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            wait_cnt <= 2'd0;
        else if (psel && penable && !pready)
            wait_cnt <= wait_cnt + 2'd1;
        else
            wait_cnt <= 2'd0;
    end
    assign pready = (wait_cnt == 2'd2);
`else
    assign pready = 1'b1;
`endif
    assign pslverr = 1'b0;

    wire access = psel && penable && pready;

    wire tx_busy;
    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk   (clk),
        .rst_n (rst_n),
        .start (access && pwrite && (reg_sel == REG_TX)),
        .data  (pwdata[7:0]),
        .tx    (tx),
        .busy  (tx_busy)
    );

    wire [7:0] rx_byte;
    wire       rx_done;
    reg  [7:0] rx_buf;
    reg        rx_valid;

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk   (clk),
        .rst_n (rst_n),
        .rx    (rx),
        .data  (rx_byte),
        .done  (rx_done)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_buf   <= 8'h00;
            rx_valid <= 1'b0;
        end else if (rx_done) begin
            rx_buf   <= rx_byte;
            rx_valid <= 1'b1;
        end else if (access && !pwrite && (reg_sel == REG_RX)) begin
            rx_valid <= 1'b0;
        end
    end

    always @(*) begin
        case (reg_sel)
            REG_STATUS: prdata = {30'h0, rx_valid, tx_busy};
            REG_RX:     prdata = {24'h0, rx_buf};
            default:    prdata = 32'h0;
        endcase
    end
endmodule
