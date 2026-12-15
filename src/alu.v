`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 01:45:54 PM
// Design Name: 
// Module Name: alu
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


module alu(
    input [15:0] a,  //opperand 1
    input [15:0] b, //opperand 2
    input [3:0] alu_ctrl,  // selection for operation
    
    output reg [15:0] result, //result of opperands
    output zero
    );
`include "alu_def.vh"

  always @(*)
    begin
        case(alu_ctrl)
        alu_add : result = a + b;
        alu_sub : result = a - b;
        alu_and : result = a & b;
        alu_or : result = a | b;
        alu_xor : result = a ^ b;
        alu_nor : result = ~(a | b);
        alu_nand : result = ~(a & b);
        alu_xnor : result = ~(a ^ b);
        alu_slt : result = $signed(a) < $signed(b);
        alu_sll : result = a << b[3:0];
        alu_srl : result = a >> b[3:0];
        alu_sra : result = $signed(a) >>> b[3:0];
        alu_jr : result = 16'b0;
        alu_NOP1 : result = 16'b0;
        alu_NOP2 : result = 16'b0;
        alu_NOP3 : result = 16'b0;
        default: result =16'b0;
    endcase
  end
  assign zero = (result == 16'b0);
endmodule
