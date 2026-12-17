`timescale 1ns/1ps
module prog_rom (
    input  wire [7:0]  addr,
    output reg  [15:0] data
);
    always @(*) begin
        case (addr)
            8'h00: data = 16'h8EF0;
            8'h01: data = 16'h8CF4;
            8'h02: data = 16'h8601;

            8'h03: data = 16'h884F;
            8'h04: data = 16'hA580;
            8'h05: data = 16'h3498;
            8'h06: data = 16'hD404;
            8'h07: data = 16'hB9C0;

            8'h08: data = 16'h884B;
            8'h09: data = 16'hA580;
            8'h0A: data = 16'h3498;
            8'h0B: data = 16'hD409;
            8'h0C: data = 16'hB9C0;

            8'h0D: data = 16'h880D;
            8'h0E: data = 16'hA580;
            8'h0F: data = 16'h3498;
            8'h10: data = 16'hD40E;
            8'h11: data = 16'hB9C0;

            8'h12: data = 16'h880A;
            8'h13: data = 16'hA580;
            8'h14: data = 16'h3498;
            8'h15: data = 16'hD413;
            8'h16: data = 16'hB9C0;

            8'h17: data = 16'h8234;
            8'h18: data = 16'h84FF;
            8'h19: data = 16'hB440;
            8'h1A: data = 16'h9201;
            8'h1B: data = 16'hB040;
            8'h1C: data = 16'h9201;
            8'h1D: data = 16'h8440;
            8'h1E: data = 16'hB440;
            8'h1F: data = 16'h9201;
            8'h20: data = 16'hB040;
            8'h21: data = 16'h8231;
            8'h22: data = 16'hB640;
            8'h23: data = 16'h8230;
            8'h24: data = 16'h844B;
            8'h25: data = 16'hB440;

            8'h26: data = 16'h823A;
            8'h27: data = 16'hA440;
            8'h28: data = 16'h3498;
            8'h29: data = 16'hC427;
            8'h2A: data = 16'hB640;

            8'h2B: data = 16'hA580;
            8'h2C: data = 16'h8802;
            8'h2D: data = 16'h34A0;
            8'h2E: data = 16'hC435;
            8'h2F: data = 16'h82F8;
            8'h30: data = 16'hA840;
            8'h31: data = 16'h8236;
            8'h32: data = 16'hB840;
            8'h33: data = 16'h9201;
            8'h34: data = 16'hB040;

            8'h35: data = 16'h8213;
            8'h36: data = 16'hA440;
            8'h37: data = 16'h3498;
            8'h38: data = 16'hC436;
            8'h39: data = 16'h8210;
            8'h3A: data = 16'hAA40;
            8'h3B: data = 16'h8205;
            8'h3C: data = 16'hBA40;
            8'h3D: data = 16'hA840;
            8'h3E: data = 16'h82E0;
            8'h3F: data = 16'hB840;

            8'h40: data = 16'h8211;
            8'h41: data = 16'hA840;
            8'h42: data = 16'h9830;
            8'h43: data = 16'hA580;
            8'h44: data = 16'h3498;
            8'h45: data = 16'hD443;
            8'h46: data = 16'hB9C0;

            8'h47: data = 16'h8212;
            8'h48: data = 16'hAA40;
            8'h49: data = 16'h7940;
            8'h4A: data = 16'h7900;
            8'h4B: data = 16'h7900;
            8'h4C: data = 16'h7900;
            8'h4D: data = 16'h9830;
            8'h4E: data = 16'hA580;
            8'h4F: data = 16'h3498;
            8'h50: data = 16'hD44E;
            8'h51: data = 16'hB9C0;

            8'h52: data = 16'h840F;
            8'h53: data = 16'h3950;
            8'h54: data = 16'h9830;
            8'h55: data = 16'hA580;
            8'h56: data = 16'h3498;
            8'h57: data = 16'hD455;
            8'h58: data = 16'hB9C0;

            8'h59: data = 16'h886D;
            8'h5A: data = 16'hA580;
            8'h5B: data = 16'h3498;
            8'h5C: data = 16'hD45A;
            8'h5D: data = 16'hB9C0;

            8'h5E: data = 16'h8856;
            8'h5F: data = 16'hA580;
            8'h60: data = 16'h3498;
            8'h61: data = 16'hD45F;
            8'h62: data = 16'hB9C0;

            8'h63: data = 16'h880D;
            8'h64: data = 16'hA580;
            8'h65: data = 16'h3498;
            8'h66: data = 16'hD464;
            8'h67: data = 16'hB9C0;

            8'h68: data = 16'h880A;
            8'h69: data = 16'hA580;
            8'h6A: data = 16'h3498;
            8'h6B: data = 16'hD469;
            8'h6C: data = 16'hB9C0;

            8'h6D: data = 16'hE026;
            default: data = 16'h0000;
        endcase
    end
endmodule
