
`timescale 1ns / 1ps

module control_unit (
    input wire [2:0] opcode,
    input wire [3:0] funct,

    output reg RegDst,
    output reg Jump,
    output reg JumpReg,
    output reg Link,
    output reg Branch,
    output reg BranchNE,
    output reg MemRead,
    output reg MemtoReg,
    output reg [1:0] ALUOp,
    output reg MemWrite,
    output reg ALUSrc,
    output reg RegWrite
);

always @(*) begin
    RegDst = 1'b0;
    Jump = 1'b0;
    JumpReg = 1'b0;
    Link = 1'b0;
    Branch = 1'b0;
    BranchNE = 1'b0;
    MemRead = 1'b0;
    MemtoReg = 1'b0;
    ALUOp = 2'b00;
    MemWrite = 1'b0;
    ALUSrc = 1'b0;
    RegWrite = 1'b0;

    case (opcode)

        3'b000: begin // R-type
            ALUOp = 2'b10;

            if (funct == 4'b1100) begin // jr
                JumpReg = 1'b1;
            end
            else if (funct <= 4'b1011) begin
                RegDst = 1'b1;
                RegWrite = 1'b1;
            end
            // 1101-1111 are NOP
        end

        3'b001: begin // addi
            ALUSrc = 1'b1;
            RegWrite = 1'b1;
        end

        3'b010: begin // lw
            ALUSrc = 1'b1;
            MemRead = 1'b1;
            MemtoReg = 1'b1;
            RegWrite = 1'b1;
        end

        3'b011: begin // sw
            ALUSrc = 1'b1;
            MemWrite = 1'b1;
        end

        3'b100: begin // beq
            Branch = 1'b1;
            ALUOp = 2'b01;
        end

        3'b101: begin // bne
            Branch = 1'b1;
            BranchNE = 1'b1;
            ALUOp = 2'b01;
        end

        3'b110: begin // j
            Jump = 1'b1;
        end

        3'b111: begin // jal
            Jump = 1'b1;
            Link = 1'b1;
            RegWrite = 1'b1;
            // Top-level selects link register
            // and PC+1 as write data
        end

        default: begin
        end

    endcase
end

endmodule
