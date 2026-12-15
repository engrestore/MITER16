`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 04:17:04 PM
// Design Name: 
// Module Name: instr_mem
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


module instr_mem #(
    parameter ADDR_BITS = 8,                 // 2^8 = 256 instructions
    parameter INIT_FILE = ""                 // "" = no file
) (
    input  wire [15:0] addr,                 // from PC
    output wire [15:0] instr
);
    localparam DEPTH = 1 << ADDR_BITS;

    reg [15:0] rom [0:DEPTH-1];
    integer i;

    initial begin
        // Unused locations decode as opcode 000 / funct 0000 = add $r0,$r0,$r0,
        // which writes nothing ($r0 is hardwired to 0), so it acts as a NOP.
        for (i = 0; i < DEPTH; i = i + 1)
            rom[i] = 16'h0000;
        if (INIT_FILE != "")
            $readmemh(INIT_FILE, rom);
    end

    assign instr = rom[addr[ADDR_BITS-1:0]];
endmodule