//This is includes all the function definitions of the ALU
    localparam alu_add = 4'b0000; // addition
    localparam alu_sub = 4'b0001; // subtraction
    localparam alu_and = 4'b0010; // AND gate
    localparam alu_or = 4'b0011; //OR gate
    localparam alu_xor = 4'b0100; // XOR gate
    localparam alu_nor = 4'b0101; //NOOR gate 
    localparam alu_nand = 4'b0110; // NAND gate
    localparam alu_xnor = 4'b0111; // XNOR gate
    localparam alu_slt = 4'b1000; // less than
    localparam alu_sll = 4'b1001; // shift logical left
    localparam alu_srl = 4'b1010; // shift logical right
    localparam alu_sra = 4'b1011; // shift arith. right
    localparam alu_jr = 4'b1100; // jump register
    localparam alu_NOP1 = 4'b1101; // no operation
    localparam alu_NOP2 = 4'b1110; // no op
    localparam alu_NOP3 = 4'b1111; // no op