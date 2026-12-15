
`timescale 1ns / 1ps

module control_tb;

    reg [2:0] opcode;
    reg [3:0] funct;

    wire RegDst, Jump, JumpReg, Link;
    wire Branch, BranchNE;
    wire MemRead, MemtoReg, MemWrite;
    wire ALUSrc, RegWrite;
    wire [1:0] ALUOp;
    wire [3:0] alu_ctrl;

    integer errors;
    integer i;

    control_unit dut (
        .opcode(opcode),
        .funct(funct),
        .RegDst(RegDst),
        .Jump(Jump),
        .JumpReg(JumpReg),
        .Link(Link),
        .Branch(Branch),
        .BranchNE(BranchNE),
        .MemRead(MemRead),
        .MemtoReg(MemtoReg),
        .ALUOp(ALUOp),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .RegWrite(RegWrite)
    );

    alu_control ac (
        .ALUOp(ALUOp),
        .funct(funct),
        .alu_ctrl(alu_ctrl)
    );

    task check;
        input condition;
        input [255:0] description;
        begin
            if (!condition) begin
                $display("FAIL: %s", description);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        errors = 0;

        // Test all R-type functions
        opcode = 3'b000;

        for (i = 0; i < 16; i = i + 1) begin
            funct = i;
            #1;

            check(alu_ctrl == funct,
                  "R-type ALU function mapping");

            if (i < 12)
                check(RegWrite && RegDst && !JumpReg,
                      "R-type register write");

            else if (i == 12)
                check(JumpReg && !RegWrite, "JR");

            else
                check(!RegWrite && !JumpReg, "NOP");
        end

        funct = 0;

        // Test ADDI
        opcode = 3'b001;
        #1;
        check(ALUSrc && RegWrite && alu_ctrl == 0,
              "ADDI");

        // Test LW
        opcode = 3'b010;
        #1;
        check(ALUSrc && MemRead && MemtoReg &&
              RegWrite && alu_ctrl == 0, "LW");

        // Test SW
        opcode = 3'b011;
        #1;
        check(ALUSrc && MemWrite && !RegWrite &&
              alu_ctrl == 0, "SW");

        // Test BEQ
        opcode = 3'b100;
        #1;
        check(Branch && !BranchNE &&
              alu_ctrl == 1 && !RegWrite, "BEQ");

        // Test BNE
        opcode = 3'b101;
        #1;
        check(Branch && BranchNE &&
              alu_ctrl == 1 && !RegWrite, "BNE");

        // Test J
        opcode = 3'b110;
        #1;
        check(Jump && !Link && !RegWrite, "J");

        // Test JAL
        opcode = 3'b111;
        #1;
        check(Jump && Link && RegWrite, "JAL");

        if (errors == 0)
            $display("PASS: all control tests");
        else
            $display("FAIL: %0d control tests", errors);

        $finish;
    end

endmodule
