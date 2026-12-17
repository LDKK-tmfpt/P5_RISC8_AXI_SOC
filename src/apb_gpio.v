`timescale 1ns/1ps
module apb_gpio (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] paddr,
    input  wire [31:0] pwdata,
    input  wire [3:0]  pstrb,
    output wire [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    output reg  [7:0]  gpio_out
);
    wire hit_out = (paddr[3:2] == 2'd0);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            gpio_out <= 8'h00;
        else if (psel && penable && pwrite && hit_out && pstrb[0])
            gpio_out <= pwdata[7:0];
    end

    assign prdata  = hit_out ? {24'h0, gpio_out} : 32'h0;
    assign pready  = 1'b1;
    assign pslverr = 1'b0;
endmodule
