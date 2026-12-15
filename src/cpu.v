`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/30/2026 11:23:14 PM
// Design Name: 
// Module Name: cpu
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


module cpu #(
parameter IMEM_INIT = "",   // instruction memory file ("" = none, testbench loads it)
parameter DMEM_INIT = ""    // data memory file ("" = none)
)(
input clk, rst,
input en,                   // 1 = run, 0 = hold (used for pause / single-step)
input [15:0] switches,
output [15:0] leds,

// Debug outputs for the seven-segment display
output [15:0] pc_out,
input [2:0] dbg_reg,
output [15:0] dbg_data
    );
    
    //PC Connections
    wire [15:0] pc, pc_plus1, branch_target, jump_addr, branch_mux_out, jump_mux_out, pc_next;
    wire take_branch;
    
    //Instruction
    wire [15:0] instr;
    
    //Control
    wire RegDst, Jump, JumpReg, Link, Branch, BranchNE, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite;
    wire [1:0] ALUOp;
    wire [3:0] alu_ctrl;
    
    // Register File
    wire [2:0] regdst_out, write_reg;
    wire [15:0] write_data, rd1, rd2;
    
    //Sign Extender
    wire [15:0] imm_ext;
    
    //ALU
    wire [15:0] alu_b, alu_result;
    wire zero;
    
    //Memory and Wwriteback
    wire [15:0] read_data, memtoreg_out;
    
    
    //PC Wire Connections
    pc u_pc(.clk(clk), .rst(rst), .en(en), .pc_next(pc_next), .pc(pc));

    //Instruction Memmory Wire Connections
    instr_mem #(.INIT_FILE(IMEM_INIT)) u_imem(.addr(pc), .instr(instr));
    
    //Instruction Memory Output mapping
    control_unit u_ctrl(.opcode(instr[15:13]), .funct(instr[3:0]), .RegDst(RegDst), .Jump(Jump), .JumpReg(JumpReg), .Link(Link), .Branch(Branch), .BranchNE(BranchNE), .MemRead(MemRead), .MemtoReg(MemtoReg), .ALUOp(ALUOp), .MemWrite(MemWrite), .ALUSrc(ALUSrc), .RegWrite(RegWrite));
    alu_control u_aluCtrl(.ALUOp(ALUOp), .funct(instr[3:0]), .alu_ctrl(alu_ctrl));
    mux2 #(.width(3)) u_regdst(.in0(instr[9:7]), .in1(instr[6:4]), .sel(RegDst), .out(regdst_out));
    mux2 #(.width(3)) u_link(.in0(regdst_out), .in1(3'd7), .sel(Link), .out(write_reg));
    regfile u_regfile(.clk(clk), .rst(rst), .we(RegWrite & en), .wa(write_reg), .wd(write_data), .ra1(instr[12:10]), .ra2(instr[9:7]), .rd1(rd1), .rd2(rd2), .dbg_addr(dbg_reg), .dbg_data(dbg_data));
    extender u_ext(.imm_in(instr[6:0]), .imm_out(imm_ext));
    
    //ALU Mapping
    mux2 u_alusrc(.in0(rd2), .in1(imm_ext), .sel(ALUSrc), .out(alu_b));
    alu u_alu(.a(rd1), .b(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result), .zero(zero));
    
    //Data Memory Mapping
    data_mem #(.INIT_FILE(DMEM_INIT)) u_dmem(.clk(clk), .rst(rst), .mem_write(MemWrite & en), .addr(alu_result), .write_data(rd2), .read_data(read_data), .switches(switches), .leds(leds));
    
    //Memreg and Link Mux mapping
    mux2 u_memtoreg(.in0(alu_result), .in1(read_data), .sel(MemtoReg), .out(memtoreg_out));
    mux2 u_linkData(.in0(memtoreg_out), .in1(pc_plus1), .sel(Link), .out(write_data));
    
    //Next PC Logic Mapping
    adder16 u_pc_plus1(.a(pc), .b(16'd1), .sum(pc_plus1));
    adder16 u_branchAdd(.a(pc_plus1), .b(imm_ext), .sum(branch_target));
    branch_logic u_branchLogic(.zero(zero), .BranchNE(BranchNE), .Branch(Branch), .take_branch(take_branch));
    
    //Jump Address
    assign jump_addr = {pc_plus1[15:13], instr[12:0]};
    
    //Mux Lines mapping
    mux2 u_branchMux(.in0(pc_plus1), .in1(branch_target), .sel(take_branch), .out(branch_mux_out));
    mux2 u_jumpMux(.in0(branch_mux_out), .in1(jump_addr), .sel(Jump), .out(jump_mux_out));
    mux2 u_jumpRegMux(.in0(jump_mux_out), .in1(rd1), .sel(JumpReg), .out(pc_next));

    //Debug output
    assign pc_out = pc;

    
    
endmodule