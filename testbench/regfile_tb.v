`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: CSULB Fall 2026 - CECS 361
// Engineer: Edgar Restor
// 
// Create Date: 11/22/2026 03:02:54 PM
// Design Name: 
// Module Name: regfile_tb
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

module regfile_tb;
    reg clk = 0, rst = 1, we = 0;
    reg [2:0] ra1 = 0, ra2 = 0, wa = 0, dbg_addr = 0;
    reg [15:0] wd = 0;
    wire [15:0] rd1, rd2, dbg_data;
    integer errors = 0;
    integer i;

    regfile dut (.clk(clk), .rst(rst), .we(we), .ra1(ra1), .ra2(ra2),
                 .wa(wa), .wd(wd), .rd1(rd1), .rd2(rd2),
                 .dbg_addr(dbg_addr), .dbg_data(dbg_data));

    always #5 clk = ~clk;

    task expect16(input [15:0] got, input [15:0] exp, input [8*24-1:0] what);
        begin
            if (got !== exp) begin
                $display("FAIL %0s : got %h expected %h", what, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    task write_reg(input [2:0] addr, input [15:0] data);
        begin
            @(negedge clk);
            we = 1; wa = addr; wd = data;
            @(negedge clk);
            we = 0;
        end
    endtask

    initial begin
        // Reset
        @(negedge clk); @(negedge clk);
        rst = 0;
        for (i = 0; i < 8; i = i + 1) begin
            ra1 = i; #1;
            expect16(rd1, 16'h0000, "reset clears");
        end

        // Write every register with a distinct value
        for (i = 1; i < 8; i = i + 1)
            write_reg(i, 16'h1000 * i + i);

        // Read back on both ports
        for (i = 1; i < 8; i = i + 1) begin
            ra1 = i; ra2 = 8 - i; #1;
            expect16(rd1, 16'h1000 * i + i,             "port 1 readback");
            expect16(rd2, 16'h1000 * (8 - i) + (8 - i), "port 2 readback");
        end

        // $r0 is hardwired to zero
        write_reg(0, 16'hDEAD);
        ra1 = 0; ra2 = 0; dbg_addr = 0; #1;
        expect16(rd1,      16'h0000, "r0 port 1");
        expect16(rd2,      16'h0000, "r0 port 2");
        expect16(dbg_data, 16'h0000, "r0 debug");

        // we = 0 must not write
        @(negedge clk);
        we = 0; wa = 3; wd = 16'hBEEF;
        @(negedge clk);
        ra1 = 3; #1;
        expect16(rd1, 16'h3003, "we=0 no write");

        // Debug port
        dbg_addr = 5; #1;
        expect16(dbg_data, 16'h5005, "debug port");

        // Async read: new value appears only after the clock edge
        @(negedge clk);
        we = 1; wa = 2; wd = 16'hCAFE; ra1 = 2; #1;
        expect16(rd1, 16'h2002, "old value before edge");
        @(posedge clk); #1;
        expect16(rd1, 16'hCAFE, "new value after edge");
        @(negedge clk); we = 0;

        // Reset again clears everything
        rst = 1; @(negedge clk); rst = 0;
        for (i = 0; i < 8; i = i + 1) begin
            ra1 = i; #1;
            expect16(rd1, 16'h0000, "second reset");
        end

        if (errors == 0) $display("tb_regfile: ALL TESTS PASSED");
        else             $display("tb_regfile: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
