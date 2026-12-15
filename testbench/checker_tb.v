`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// CSULB Fall 2026 - CECS 361
// Module Name: checker_tb
//////////////////////////////////////////////////////////////////////////////////

module checker_tb;
    reg         clk = 0, rst = 1;
    reg  [15:0] sw = 16'h0000;
    wire [15:0] leds, pc_out, dbg_data;
    integer errors = 0;
    integer cycles;

    localparam [15:0] EQ_HALT   = 16'h0048;   // "eq_halt" in checker.asm
    localparam [15:0] DIFF_HALT = 16'h005A;   // "diff_halt"
    localparam integer MAX_CYCLES = 1000000;

    cpu #(.IMEM_INIT("program.mem"), .DMEM_INIT("data.mem")) dut (
        .clk(clk), .rst(rst), .en(1'b1),
        .switches(sw), .leds(leds),
        .pc_out(pc_out), .dbg_reg(3'd0), .dbg_data(dbg_data));

    always #20 clk = ~clk;                     // 25 MHz, same as the board

    task run_pair(input [3:0] setting, input equivalent, input [11:0] cex);
        reg [15:0] exp_leds;
        begin
            sw  = {12'h000, setting};
            rst = 1;
            repeat (4) @(negedge clk);
            rst = 0;
            cycles = 0;
            while (pc_out !== EQ_HALT && pc_out !== DIFF_HALT && cycles < MAX_CYCLES) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            exp_leds = equivalent ? 16'h4000 : (16'h8000 | cex);

            if (cycles >= MAX_CYCLES) begin
                $display("FAIL SW=%0d: did not finish (pc=%h)", setting, pc_out);
                errors = errors + 1;
            end else begin
                if (pc_out !== (equivalent ? EQ_HALT : DIFF_HALT)) begin
                    $display("FAIL SW=%0d: halted at %h", setting, pc_out);
                    errors = errors + 1;
                end
                if (leds !== exp_leds) begin
                    $display("FAIL SW=%0d: LEDs=%h expected %h", setting, leds, exp_leds);
                    errors = errors + 1;
                end
                if (dut.u_regfile.regs[6] !== (equivalent ? 16'hEEEE : 16'hDDDD)) begin
                    $display("FAIL SW=%0d: status $r6=%h", setting, dut.u_regfile.regs[6]);
                    errors = errors + 1;
                end
                if (!equivalent && dut.u_regfile.regs[5] !== {4'h0, cex}) begin
                    $display("FAIL SW=%0d: counterexample $r5=%h expected %h",
                             setting, dut.u_regfile.regs[5], cex);
                    errors = errors + 1;
                end
            end
            $display("SW=%0d  %s  LEDs=%h  %0d cycles (%0.3f ms at 25 MHz)", setting,
                     (leds[15] ? "DIFFERENT " : (leds[14] ? "EQUIVALENT" : "??????????")),
                     leds, cycles, cycles * 40.0 / 1.0e6);
        end
    endtask

    initial begin
        run_pair(4'd0, 1'b1, 12'h000);
        run_pair(4'd1, 1'b0, 12'h001);
        run_pair(4'd2, 1'b1, 12'h000);
        run_pair(4'd3, 1'b0, 12'h003);
        run_pair(4'd9, 1'b1, 12'h000);         // unused setting falls back to pair 0
        run_pair(4'd1, 1'b0, 12'h001);         // run again: netlists survive reset

        if (errors == 0) $display("tb_checker: ALL TESTS PASSED");
        else             $display("tb_checker: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule