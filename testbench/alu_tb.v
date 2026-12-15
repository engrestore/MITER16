`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Stacy Mazariego
// 
// Create Date: 11/24/2026 03:06:51 PM
// Design Name: 
// Module Name: alu_tb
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


module alu_tb();
reg [15:0]a_tb;
reg [15:0]b_tb;
reg [3:0]alu_ctrl_tb;

wire [15:0] result_tb;
wire zero_tb;

alu uut( .a(a_tb), .b(b_tb), .alu_ctrl(alu_ctrl_tb), .result(result_tb), .zero(zero_tb));

initial begin 
    //add test:
    a_tb = 16'h0003;
    b_tb = 16'h0005;
    alu_ctrl_tb = 4'b0000;
    #10;
    
    
    //sub test
    a_tb = 16'h0007;
    b_tb = 16'h0007;
    alu_ctrl_tb = 4'b0001;
    #10;
    
    
    //AND test
    a_tb = 16'h0004;
    b_tb = 16'h0002;
    alu_ctrl_tb = 4'b0010;
    #10;
    
    
    //OR test
    a_tb = 16'h0007;
    b_tb = 16'h0007;
    alu_ctrl_tb = 4'b0011;
    #10;
    
    
    //XOR test
    a_tb = 16'h00F3;
    b_tb = 16'h003C;
    alu_ctrl_tb = 4'b0100;
    #10;
    
     //NOR test:
    a_tb = 16'h0003;
    b_tb = 16'h00A8;
    alu_ctrl_tb = 4'b0101;
    #10;
    
    
    //NAND test
    a_tb = 16'h0007;
    b_tb = 16'hF007;
    alu_ctrl_tb = 4'b0110;
    #10;
    
    
    //XNOR test
    a_tb = 16'h0407;
    b_tb = 16'h0C07;
    alu_ctrl_tb = 4'b0111;
    #10;
    
    
    //slt test
    a_tb = 16'h8000;
    b_tb = 16'h7FFF;
    alu_ctrl_tb = 4'b1000;
    #10;
    
    
    //sll test
    a_tb = 16'h0112;
    b_tb = 16'h002D;
    alu_ctrl_tb = 4'b1001;
    #10;
    
    
    //srl test
    a_tb = 16'hFF00;
    b_tb = 16'h0004;
    alu_ctrl_tb = 4'b1010;
    #10;
    
    
    //sra test
    a_tb = 16'hFF00;
    b_tb = 16'h0004;
    alu_ctrl_tb = 4'b1011;
    #10;
    
    
    //jr test
    a_tb = 16'hF00;
    b_tb = 16'h0230;
    alu_ctrl_tb = 4'b1100;
    #10;
    
    
    //NOP test
    a_tb = 16'h1230;
    b_tb = 16'h4560;
    alu_ctrl_tb = 4'b1101;
    #10;
    
    $finish;
end
endmodule
