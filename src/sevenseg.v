`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// CSULB Fall 2026 - CECS 361
// Module Name: sevenseg
// Description: 8-digit multiplexed hex display driver for the Nexys A7.
//   - value[31:28] shows on the leftmost digit (AN7), value[3:0] on the
//     rightmost (AN0).
//   - blank[i] = 1 turns digit i off.
//   - Segments and anodes are active low.
//   - Each digit is lit for 2^REFRESH_BITS clocks (2^15 at 25 MHz = 1.3 ms,
//     so the full display refreshes at about 95 Hz).
//////////////////////////////////////////////////////////////////////////////////

module sevenseg #(
    parameter REFRESH_BITS = 15
) (
    input  wire        clk,
    input  wire [31:0] value,
    input  wire [7:0]  blank,
    output reg  [6:0]  seg,        // {CG,CF,CE,CD,CC,CB,CA}
    output wire        dp,
    output reg  [7:0]  an
);
    reg [REFRESH_BITS+2:0] refresh = 0;
    always @(posedge clk)
        refresh <= refresh + 1'b1;

    wire [2:0] digit = refresh[REFRESH_BITS+2:REFRESH_BITS];
    wire [3:0] nibble = value[digit*4 +: 4];

    always @* begin
        an = 8'hFF;
        if (!blank[digit])
            an[digit] = 1'b0;
    end

    // segment patterns, active low: bit 0 = CA (top) ... bit 6 = CG (middle)
    always @* begin
        case (nibble)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            default: seg = 7'b0001110;   // F
        endcase
    end

    assign dp = 1'b1;   // decimal points off
endmodule
