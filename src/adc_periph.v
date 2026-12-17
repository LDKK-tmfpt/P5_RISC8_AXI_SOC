`timescale 1ns/1ps
module adc_periph (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       wr,
    input  wire       rd,
    input  wire [3:0] addr,
    input  wire [7:0] wdata,
    output reg  [7:0] rdata,
    input  wire       conv_done,
    input  wire [7:0] conv_result
);
    localparam A_DATA = 4'h0, A_MVH = 4'h1, A_MVL = 4'h2, A_STAT = 4'h3;

    reg [7:0] code_q;
    reg [7:0] data;
    reg [3:0] dig_h, dig_t, dig_o;
    reg [3:0] mvh_q, mvt_q, mvo_q;
    reg       new_flag;

    wire       bcd_done;
    wire [3:0] d_h, d_t, d_o;

    adc_to_bcd u_bcd (
        .clk      (clk),       .rst_n    (rst_n),
        .start    (conv_done),
        .code     (conv_result),
        .done     (bcd_done),
        .hundreds (d_h),
        .tens     (d_t),
        .ones     (d_o)
    );

    wire rd_data = rd && (addr == A_DATA);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            code_q <= 8'h00; data <= 8'h00;
            dig_h <= 4'h0; dig_t <= 4'h0; dig_o <= 4'h0;
            mvh_q <= 4'h0; mvt_q <= 4'h0; mvo_q <= 4'h0;
            new_flag <= 1'b0;
        end else begin
            if (conv_done) code_q <= conv_result;

            if (bcd_done) begin
                data  <= code_q;
                dig_h <= d_h; dig_t <= d_t; dig_o <= d_o;
            end

            if (bcd_done)     new_flag <= 1'b1;
            else if (rd_data) new_flag <= 1'b0;

            if (rd_data) begin
                mvh_q <= dig_h; mvt_q <= dig_t; mvo_q <= dig_o;
            end
        end
    end

    always @(*) begin
        case (addr)
            A_DATA:  rdata = data;
            A_MVH:   rdata = {4'h0, mvh_q};
            A_MVL:   rdata = {mvt_q, mvo_q};
            A_STAT:  rdata = {7'h00, new_flag};
            default: rdata = 8'h00;
        endcase
    end
endmodule
