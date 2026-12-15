`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Stacy Mazariego
// 
// Create Date: 11/28/2026 05:55:17 PM
// Design Name: 
// Module Name: extender_tb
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


module extender_tb( );
    reg [6:0] imm_in_tb;
    wire [15:0] imm_out_tb;
    
    extender uut(.imm_in(imm_in_tb), .imm_out(imm_out_tb));
    
    initial begin
        imm_in_tb = 7'h12;
        #10;
        
        imm_in_tb = 7'h00;
        #10;
        
        imm_in_tb = 7'h40;
        #10;
        
        imm_in_tb = 7'h36;
        #10;
        
        imm_in_tb = 7'h3F;
        #10;
        
        imm_in_tb = 7'h7F;
        #10;
        
        imm_in_tb = 7'h42;
        #10;
        $finish;
        
      end
        
endmodule
