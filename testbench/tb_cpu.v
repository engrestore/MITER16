`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// CSULB Fall 2026 - CECS 361
// Module Name: tb_cpu
// Description: Full-CPU self-checking testbench. Runs selftest.asm, which
//              exercises every instruction and stores each result in data
//              memory, then checks memory, registers, PC and LEDs.
//
//   No .mem files: the program is written straight into the instruction ROM.
//   The preload lines were generated with:
//       python3 mips16asm.py selftest.asm --tb dut
//////////////////////////////////////////////////////////////////////////////////

module tb_cpu;
    reg         clk = 0, rst = 1, en = 1;
    reg  [15:0] switches = 16'hA5C3;
    wire [15:0] leds, pc_out, dbg_data;
    reg  [2:0]  dbg_reg = 3'd0;
    integer errors = 0;
    integer cycles = 0;

    localparam [15:0] DONE_PC = 16'h003E;   // address of "done: j done"
    localparam [15:0] JAL_RA  = 16'h0031;   // address after "jal func"

    cpu dut (
        .clk(clk), .rst(rst), .en(en),
        .switches(switches), .leds(leds),
        .pc_out(pc_out), .dbg_reg(dbg_reg), .dbg_data(dbg_data));

    always #5 clk = ~clk;

    task expect16(input [15:0] got, input [15:0] exp, input [8*20-1:0] what);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got %h expected %h", what, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    task check_mem(input integer a, input [15:0] exp, input [8*20-1:0] what);
        expect16(dut.u_dmem.ram[a], exp, what);
    endtask

    initial begin
        // ---------------- load program (after the memories zero themselves)
        #1;
        dut.u_imem.rom[0] = 16'h208C;  // addi $r1, $r0, 12       # r1 = 12      (0x000C)
        dut.u_imem.rom[1] = 16'h217A;  // addi $r2, $r0, -6       # r2 = -6      (0xFFFA)
        dut.u_imem.rom[2] = 16'h0530;  // add  $r3, $r1, $r2      # 12 + -6      = 0x0006
        dut.u_imem.rom[3] = 16'h6180;  // sw   $r3, 0($r0)
        dut.u_imem.rom[4] = 16'h0531;  // sub  $r3, $r1, $r2      # 12 - -6      = 0x0012
        dut.u_imem.rom[5] = 16'h6181;  // sw   $r3, 1($r0)
        dut.u_imem.rom[6] = 16'h0532;  // and  $r3, $r1, $r2      # 000C & FFFA  = 0x0008
        dut.u_imem.rom[7] = 16'h6182;  // sw   $r3, 2($r0)
        dut.u_imem.rom[8] = 16'h0533;  // or   $r3, $r1, $r2      # 000C | FFFA  = 0xFFFE
        dut.u_imem.rom[9] = 16'h6183;  // sw   $r3, 3($r0)
        dut.u_imem.rom[10] = 16'h0534;  // xor  $r3, $r1, $r2      # 000C ^ FFFA  = 0xFFF6
        dut.u_imem.rom[11] = 16'h6184;  // sw   $r3, 4($r0)
        dut.u_imem.rom[12] = 16'h0535;  // nor  $r3, $r1, $r2      # ~(FFFE)      = 0x0001
        dut.u_imem.rom[13] = 16'h6185;  // sw   $r3, 5($r0)
        dut.u_imem.rom[14] = 16'h0536;  // nand $r3, $r1, $r2      # ~(0008)      = 0xFFF7
        dut.u_imem.rom[15] = 16'h6186;  // sw   $r3, 6($r0)
        dut.u_imem.rom[16] = 16'h0537;  // xnor $r3, $r1, $r2      # ~(FFF6)      = 0x0009
        dut.u_imem.rom[17] = 16'h6187;  // sw   $r3, 7($r0)
        dut.u_imem.rom[18] = 16'h08B8;  // slt  $r3, $r2, $r1      # -6 < 12      = 1
        dut.u_imem.rom[19] = 16'h6188;  // sw   $r3, 8($r0)
        dut.u_imem.rom[20] = 16'h0538;  // slt  $r3, $r1, $r2      # 12 < -6      = 0
        dut.u_imem.rom[21] = 16'h6189;  // sw   $r3, 9($r0)
        dut.u_imem.rom[22] = 16'h2202;  // addi $r4, $r0, 2        # shift amount
        dut.u_imem.rom[23] = 16'h0639;  // sll  $r3, $r1, $r4      # 000C << 2    = 0x0030
        dut.u_imem.rom[24] = 16'h618A;  // sw   $r3, 10($r0)
        dut.u_imem.rom[25] = 16'h0A3A;  // srl  $r3, $r2, $r4      # FFFA >> 2    = 0x3FFE
        dut.u_imem.rom[26] = 16'h618B;  // sw   $r3, 11($r0)
        dut.u_imem.rom[27] = 16'h0A3B;  // sra  $r3, $r2, $r4      # FFFA >>> 2   = 0xFFFE
        dut.u_imem.rom[28] = 16'h618C;  // sw   $r3, 12($r0)
        dut.u_imem.rom[29] = 16'h4281;  // lw   $r5, 1($r0)
        dut.u_imem.rom[30] = 16'h3681;  // addi $r5, $r5, 1        # 0x13
        dut.u_imem.rom[31] = 16'h628D;  // sw   $r5, 13($r0)
        dut.u_imem.rom[32] = 16'h2180;  // addi $r3, $r0, 0
        dut.u_imem.rom[33] = 16'h8481;  // beq  $r1, $r1, b1       # taken
        dut.u_imem.rom[34] = 16'h2D81;  // addi $r3, $r3, 1        #   skipped
        dut.u_imem.rom[35] = 16'h8501;  // b1:     beq  $r1, $r2, b2       # not taken
        dut.u_imem.rom[36] = 16'h2D82;  // addi $r3, $r3, 2        #   runs
        dut.u_imem.rom[37] = 16'hA501;  // b2:     bne  $r1, $r2, b3       # taken
        dut.u_imem.rom[38] = 16'h2D84;  // addi $r3, $r3, 4        #   skipped
        dut.u_imem.rom[39] = 16'hA481;  // b3:     bne  $r1, $r1, b4       # not taken
        dut.u_imem.rom[40] = 16'h2D88;  // addi $r3, $r3, 8        #   runs
        dut.u_imem.rom[41] = 16'h618E;  // b4:     sw   $r3, 14($r0)       # 2 + 8        = 0x000A
        dut.u_imem.rom[42] = 16'h2180;  // addi $r3, $r0, 0
        dut.u_imem.rom[43] = 16'h2205;  // addi $r4, $r0, 5
        dut.u_imem.rom[44] = 16'h0E30;  // loop:   add  $r3, $r3, $r4
        dut.u_imem.rom[45] = 16'h327F;  // addi $r4, $r4, -1
        dut.u_imem.rom[46] = 16'hB07D;  // bne  $r4, $r0, loop
        dut.u_imem.rom[47] = 16'h618F;  // sw   $r3, 15($r0)       # 15           = 0x000F
        dut.u_imem.rom[48] = 16'hE03F;  // jal  func               # r7 = address of next instruction
        dut.u_imem.rom[49] = 16'h6310;  // sw   $r6, 16($r0)       # func sets r6 = 42 = 0x002A
        dut.u_imem.rom[50] = 16'hC034;  // j    skip
        dut.u_imem.rom[51] = 16'h2301;  // addi $r6, $r0, 1        #   skipped
        dut.u_imem.rom[52] = 16'h41FE;  // lw   $r3, -2($r0)       # read switches (0xFFFE)
        dut.u_imem.rom[53] = 16'h61FF;  // sw   $r3, -1($r0)       # LEDs = switches (0xFFFF)
        dut.u_imem.rom[54] = 16'h6191;  // sw   $r3, 17($r0)
        dut.u_imem.rom[55] = 16'h2005;  // addi $r0, $r0, 5
        dut.u_imem.rom[56] = 16'h6012;  // sw   $r0, 18($r0)       # 0
        dut.u_imem.rom[57] = 16'h2187;  // addi $r3, $r0, 7
        dut.u_imem.rom[58] = 16'h053D;  // .word 0x053D            # R-type rs=r1 rt=r2 rd=r3 funct=1101
        dut.u_imem.rom[59] = 16'h6193;  // sw   $r3, 19($r0)       # still 7
        dut.u_imem.rom[60] = 16'h21BF;  // addi $r3, $r0, 63
        dut.u_imem.rom[61] = 16'h6194;  // sw   $r3, 20($r0)       # 0x003F
        dut.u_imem.rom[62] = 16'hC03E;  // done:   j    done
        dut.u_imem.rom[63] = 16'h232A;  // func:   addi $r6, $r0, 42
        dut.u_imem.rom[64] = 16'h1C0C;  // jr   $r7

        // ---------------- reset, then run until the program reaches "done"
        @(negedge clk); @(negedge clk);
        rst = 0;
        while (pc_out !== DONE_PC && cycles < 1000) begin
            @(negedge clk);
            cycles = cycles + 1;
        end
        if (pc_out !== DONE_PC) begin
            $display("FAIL: program never reached done (pc=%h)", pc_out);
            errors = errors + 1;
        end else
            $display("reached done after %0d cycles", cycles);

        // ---------------- results stored by the program
        check_mem( 0, 16'h0006, "add");
        check_mem( 1, 16'h0012, "sub");
        check_mem( 2, 16'h0008, "and");
        check_mem( 3, 16'hFFFE, "or");
        check_mem( 4, 16'hFFF6, "xor");
        check_mem( 5, 16'h0001, "nor");
        check_mem( 6, 16'hFFF7, "nand");
        check_mem( 7, 16'h0009, "xnor");
        check_mem( 8, 16'h0001, "slt true");
        check_mem( 9, 16'h0000, "slt false");
        check_mem(10, 16'h0030, "sll");
        check_mem(11, 16'h3FFE, "srl");
        check_mem(12, 16'hFFFE, "sra");
        check_mem(13, 16'h0013, "lw + addi");
        check_mem(14, 16'h000A, "beq/bne");
        check_mem(15, 16'h000F, "loop sum");
        check_mem(16, 16'h002A, "jal/jr");
        check_mem(17, 16'hA5C3, "switch read");
        check_mem(18, 16'h0000, "r0 stays zero");
        check_mem(19, 16'h0007, "unused funct = nop");
        check_mem(20, 16'h003F, "done marker");

        // ---------------- registers and I/O
        expect16(leds,             16'hA5C3, "LEDs = switches");
        expect16(dut.u_regfile.regs[1],   16'h000C, "r1");
        expect16(dut.u_regfile.regs[2],   16'hFFFA, "r2");
        expect16(dut.u_regfile.regs[6],   16'h002A, "r6 (not skipped)");
        expect16(dut.u_regfile.regs[7],   JAL_RA,   "r7 = return addr");
        dbg_reg = 3'd2; #1;
        expect16(dbg_data,         16'hFFFA, "debug port r2");

        // ---------------- en = 0 freezes the CPU
        en = 0;
        @(negedge clk); @(negedge clk);
        expect16(pc_out, DONE_PC, "pc frozen when en=0");

        // ---------------- reset returns PC to 0 and clears LEDs
        rst = 1; en = 1; @(negedge clk); rst = 0;
        expect16(pc_out, 16'h0000, "pc after reset");
        expect16(leds,   16'h0000, "leds after reset");

        if (errors == 0) $display("tb_cpu: ALL TESTS PASSED");
        else             $display("tb_cpu: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
