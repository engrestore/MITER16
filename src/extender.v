`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Stacy Mazariego
// 
// Create Date: 11/27/2026 11:32:22 PM
// Design Name: 
// Module Name: extender
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module extender(
    input [6:0]imm_in, //7 bits coming out of the instruction
    output [15:0] imm_out // same value extended to 16 bits
    );
    
    assign imm_out = {{9{imm_in[6]}}, imm_in[6:0]};
endmodule
