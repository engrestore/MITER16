`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 04:17:04 PM
// Design Name: 
// Module Name: data_mem_tb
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


module data_mem_tb;

    reg         clk = 0, rst = 1, mem_write = 0;
    reg  [15:0] addr = 0, write_data = 0, switches = 0;
    wire [15:0] read_data, leds;
    integer errors = 0;

    data_mem #(.ADDR_BITS(10), .INIT_FILE("")) dut (
        .clk(clk), .rst(rst), .mem_write(mem_write), .addr(addr),
        .write_data(write_data), .read_data(read_data),
        .switches(switches), .leds(leds));

    always #5 clk = ~clk;

    task expect16(input [15:0] got, input [15:0] exp, input [8*24-1:0] what);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got %h expected %h", what, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    task read(input [15:0] a, input [15:0] exp, input [8*24-1:0] what);
        begin
            addr = a; mem_write = 0; #1;
            expect16(read_data, exp, what);
        end
    endtask

    task write(input [15:0] a, input [15:0] d);
        begin
            @(negedge clk);
            addr = a; write_data = d; mem_write = 1;
            @(negedge clk);
            mem_write = 0;
        end
    endtask

    initial begin
        // Preload RAM. The #1 lets data_mem's own initial block (which
        // zeroes the RAM at time 0) finish first.
        #1;
        dut.ram[0] = 16'h1234;
        dut.ram[1] = 16'hABCD;
        dut.ram[3] = 16'hFFFF;

        @(negedge clk); @(negedge clk);
        rst = 0;

        // Preloaded contents
        read(16'h0000, 16'h1234, "preload word 0");
        read(16'h0001, 16'hABCD, "preload word 1");
        read(16'h0002, 16'h0000, "unloaded word = 0");
        read(16'h0003, 16'hFFFF, "preload word 3");
        read(16'h0004, 16'h0000, "unloaded word = 0");

        // RAM write and readback
        write(16'h0010, 16'hBEEF);
        read (16'h0010, 16'hBEEF, "ram write/read");
        write(16'h03FF, 16'h5A5A);                 // last RAM word
        read (16'h03FF, 16'h5A5A, "ram last word");

        // mem_write = 0 must not write
        @(negedge clk);
        addr = 16'h0010; write_data = 16'h0BAD; mem_write = 0;
        @(negedge clk);
        read(16'h0010, 16'hBEEF, "no write when we=0");

        // Write lands on the clock edge, not before
        @(negedge clk);
        addr = 16'h0020; write_data = 16'hCAFE; mem_write = 1; #1;
        expect16(read_data, 16'h0000, "old value before edge");
        @(posedge clk); #1;
        expect16(read_data, 16'hCAFE, "new value after edge");
        @(negedge clk); mem_write = 0;

        // LEDs: write 0xFFFF sets LEDs, read 0xFFFF returns them
        write(16'hFFFF, 16'hA5C3);
        expect16(leds, 16'hA5C3, "led write");
        read(16'hFFFF, 16'hA5C3, "led readback");

        // LED write must not touch RAM (0xFFFF aliases to RAM index 0x3FF)
        read(16'h03FF, 16'h5A5A, "led write left ram alone");

        // Switches: value appears after the 2-flop synchronizer
        switches = 16'h00C7;
        @(posedge clk); @(posedge clk); #1;
        read(16'hFFFE, 16'h00C7, "switch read");

        // Writes to the switch address are ignored and do not touch RAM
        write(16'hFFFE, 16'h1111);
        read(16'hFFFE, 16'h00C7, "switch addr read-only");
        read(16'h03FE, 16'h0000, "switch write left ram alone");

        // Reset clears the LEDs
        rst = 1; @(negedge clk); rst = 0;
        expect16(leds, 16'h0000, "reset clears leds");
        // ...but RAM keeps its contents
        read(16'h0010, 16'hBEEF, "ram survives reset");

        if (errors == 0) $display("tb_data_mem: ALL TESTS PASSED");
        else             $display("tb_data_mem: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule

