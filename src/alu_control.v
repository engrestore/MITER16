`timescale 1ns / 1ps

module alu_control (
    input wire [1:0] ALUOp,
    input wire [3:0] funct,
    output reg [3:0] alu_ctrl
);

always @(*) begin
    case (ALUOp)

2'b00: begin
            // addi, lw, sw
            alu_ctrl = 4'b0000; // ADD
        end

2'b01: begin
            // beq, bne
            alu_ctrl = 4'b0001; // SUB
        end

2'b10: begin
            // R-type instructions
            // Function codes match ALU operations
            alu_ctrl = funct;
        end

default: begin
            alu_ctrl = 4'b1101; // NOP
        end

endcase
end

endmodule
