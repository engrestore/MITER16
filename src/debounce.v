`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// CSULB Fall 2026 - CECS 361
// Module Name: debounce
// Description: Push-button synchronizer + debouncer.
//   - 2-flip-flop synchronizer for the asynchronous button input.
//   - The button must hold a new level for 2^CNT_BITS clocks before the
//     output changes (2^18 at 25 MHz = ~10 ms).
//   - pulse is high for exactly one clock when the button is pressed.
//////////////////////////////////////////////////////////////////////////////////

module debounce #(
    parameter CNT_BITS = 18
) (
    input  wire clk,
    input  wire btn,          // raw button (active high)
    output reg  level,        // debounced level
    output wire pulse         // one-clock pulse on press
);
    reg s0, s1;
    reg [CNT_BITS-1:0] cnt = 0;
    reg level_d;

    initial begin
        level   = 1'b0;
        level_d = 1'b0;
    end

    always @(posedge clk) begin
        s0 <= btn;
        s1 <= s0;
        if (s1 == level)
            cnt <= 0;
        else begin
            cnt <= cnt + 1'b1;
            if (&cnt)
                level <= s1;
        end
        level_d <= level;
    end

    assign pulse = level & ~level_d;
endmodule
