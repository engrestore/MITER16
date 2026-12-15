`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 04:17:04 PM
// Design Name: 
// Module Name: instr_mem_tb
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


module instr_mem_tb;

    reg  [15:0] addr;
    wire [15:0] instr;
    integer errors = 0;

    instr_mem #(.ADDR_BITS(8), .INIT_FILE("")) dut (.addr(addr), .instr(instr));

    task check(input [15:0] a, input [15:0] exp);
        begin
            addr = a; #1;
            if (instr !== exp) begin
                $display("FAIL addr=%h: got %h expected %h", a, instr, exp);
                errors = errors + 1;
            end
        end
    endtask

    initial begin

        #1;
        dut.rom[0] = 16'h2081;   // addi $r1, $r0, 1
        dut.rom[1] = 16'h2102;   // addi $r2, $r0, 2
        dut.rom[2] = 16'h0530;   // add  $r3, $r1, $r2
        dut.rom[3] = 16'h61FF;   // sw   $r3, -1($r0)
        dut.rom[4] = 16'hC004;   // j    4

        check(16'h0000, 16'h2081);
        check(16'h0001, 16'h2102);
        check(16'h0002, 16'h0530);
        check(16'h0003, 16'h61FF);
        check(16'h0004, 16'hC004);
        // Locations that were not loaded are 0 (NOP)
        check(16'h0005, 16'h0000);
        check(16'h00FF, 16'h0000);
        // Only the low ADDR_BITS bits are used: 0x0100 wraps to 0x00
        check(16'h0100, 16'h2081);
        // Read is combinational: output follows the address with no clock
        addr = 16'h0001; #1;
        addr = 16'h0003; #1;
        if (instr !== 16'h61FF) begin
            $display("FAIL combinational read");
            errors = errors + 1;
        end

        if (errors == 0) $display("tb_instr_mem: ALL TESTS PASSED");
        else             $display("tb_instr_mem: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule