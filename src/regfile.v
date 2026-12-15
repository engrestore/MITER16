`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: CSULB Fall 2026 - CECS 361
// Engineer: Edgar Restor
// 
// Create Date: 11/22/2026 12:23:24 PM
// Design Name: 
// Module Name: regfile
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

module regfile (
    input wire clk,
    input wire rst,
    input wire we, 
    input wire [2:0] ra1,
    input wire [2:0] ra2,
    input wire [2:0] wa,
    input wire [15:0] wd,
    output wire [15:0] rd1,
    output wire [15:0] rd2,
    input wire [2:0] dbg_addr,
    output wire [15:0] dbg_data
);
    reg [15:0] regs [0:7];
    integer i;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                regs[i] <= 16'h0000;
        end else if (we && (wa != 3'd0)) begin
            regs[wa] <= wd;
        end
    end

    assign rd1 = (ra1 == 3'd0) ? 16'h0000 : regs[ra1];
    assign rd2 = (ra2 == 3'd0) ? 16'h0000 : regs[ra2];
    assign dbg_data = (dbg_addr == 3'd0) ? 16'h0000 : regs[dbg_addr];
endmodule