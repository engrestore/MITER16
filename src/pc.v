`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Kyle sutkus
// 
// Create Date: 11/30/2026 12:17:54 PM
// Design Name: 
// Module Name: pc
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


module pc(
input wire clk, rst,
input wire en,
input wire [15:0] pc_next,
output reg [15:0] pc
    );

    always @(posedge clk) begin
        if (rst) pc <= 16'h0000; else if (en) pc <= pc_next;
    end
endmodule
