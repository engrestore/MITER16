# MITER-16: 16-Bit Single-Cycle MIPS Processor for Equivalence Checking

Digital Design Techniques and Verification Final Project, CSULB, Fall 2026

A 16-bit single-cycle MIPS-style processor written in Verilog and running on the Digilent Nexys A7-100T. It runs a program that checks whether two combinational circuits are equivalent. The user picks a circuit pair with the switches, and the LEDs show either "equivalent" or a counterexample input.

## Team
- Edgar Restor
- Kyle Sutkus
- Stacy Mazariego
- Karishma Sachdev

## How It Works
Two circuits are stored as gate-level netlists in data memory. The checker program builds a **miter**: it XORs each pair of corresponding outputs and ORs the results together. If some input makes the miter 1, the circuits differ, and that input is a counterexample. If no input does, the miter is unsatisfiable and the circuits are equivalent.

The processor answers this satisfiability question by **exhaustive, bit-parallel search**. Each 16-bit register holds 16 input patterns, one per bit position ("lane"), so each gate is evaluated for 16 inputs with one instruction. Circuits with up to 4 inputs are checked in a single pass; circuits with up to 12 inputs are checked in blocks of 16 patterns.

## Architecture

| Feature | Value |
|---|---|
| Instruction / data width | 16 bits |
| Registers | 8 × 16-bit |
| Instructions | 20 |
| Instruction memory | 256 × 16 ROM, loaded from `program.mem` |
| Data memory | 1024 × 16 RAM, loaded from `data.mem`, plus memory-mapped I/O |
| Addressing | Word-addressed (next PC = PC + 1) |
| CPI | 1 (single-cycle) |
| Clock | 25 MHz CPU clock (MMCM) |
| FPGA resources | about 1% LUTs / FFs, 0 block RAM, timing met (WNS ≈ +20 ns) |

### Instruction Formats

| Format | [15:13] | [12:10] | [9:7] | [6:4] | [3:0] |
|---|---|---|---|---|---|
| R | opcode | rs | rt | rd | funct |
| I | opcode | rs | rt | imm7 (signed, −64..63) | |
| J | opcode | address (13 bits) | | | |

### Opcodes

| Opcode | Instruction | Operation |
|---|---|---|
| 000 | R-type | selected by funct |
| 001 | `addi` | rt = rs + sext(imm) |
| 010 | `lw` | rt = Mem[rs + sext(imm)] |
| 011 | `sw` | Mem[rs + sext(imm)] = rt |
| 100 | `beq` | if rs == rt: PC = PC+1 + sext(imm) |
| 101 | `bne` | if rs != rt: PC = PC+1 + sext(imm) |
| 110 | `j` | PC = {PC+1[15:13], addr} |
| 111 | `jal` | $r7 = PC+1; jump |

### R-Type Functions

| funct | Instr | funct | Instr |
|---|---|---|---|
| 0000 | `add` | 1000 | `slt` (signed) |
| 0001 | `sub` | 1001 | `sll` |
| 0010 | `and` | 1010 | `srl` |
| 0011 | `or` | 1011 | `sra` |
| 0100 | `xor` | 1100 | `jr` |
| 0101 | `nor` | 1101–1111 | NOP |
| 0110 | `nand` | | |
| 0111 | `xnor` | | |

All six two-input gates are single instructions, so each gate in a netlist takes exactly one instruction to evaluate.

### Memory Map

| Address | Contents | Access |
|---|---|---|
| `0x0000`–`0x03FF` | Data RAM (netlists, variables) | `lw` / `sw` |
| `0xFFFE` | Switches (read-only) | `lw $rX, -2($r0)` |
| `0xFFFF` | LEDs | `sw $rX, -1($r0)` |

## Circuit Pairs and Results

| SW[3:0] | Circuit A | Circuit B | Result | LEDs |
|---|---|---|---|---|
| 0000 | ~(A+B) | ~A·~B | Equivalent (De Morgan) | LED14 |
| 0001 | ~(A·B) | ~A·~B | Different: A=1, B=0 | LED15, LED0 |
| 0010 | A·(B+C) | A·B + A·C | Equivalent (distributive) | LED14 |
| 0011 | A ⊕ B | A + B | Different: A=1, B=1 | LED15, LED1, LED0 |

Unused switch settings fall back to pair 0. Each check finishes in at most 166 clock cycles (under 0.01 ms).

## Board Controls

| Control | Function |
|---|---|
| SW[3:0] | Select circuit pair (read at program start) |
| CPU_RESET | Restart the program; press after changing switches |
| LED15 / LED14 | Different / equivalent |
| LED0–LED2 | Counterexample inputs A, B, C |
| BTNU | Pause / resume the CPU |
| BTNC | Step one instruction while paused |
| BTNR | Select which register the display shows |
| Display | `[PC] [ ] [reg #] [register value]` |

After a check, `$r6` holds `EEEE` (equivalent) or `DDDD` (different), and `$r5` holds the counterexample.

## Repository Organization

```
.
├── README.md
├── src/
│   ├── nexys_top.v    
│   ├── cpu.v         
│   ├── pc.v           
│   ├── instr_mem.v       
│   ├── control_unit.v  
│   ├── alu_control.v      
│   ├── alu.v, alu_def.vh  
│   ├── regfile.v 
│   ├── extender.v
│   ├── data_mem.v
│   ├── mux2.v, adder16.v, branch_logic.v
│   ├── debounce.v, sevenseg.v
│   ├── program.mem        checker program (assembled checker.asm)
│   └── data.mem           circuit-pair netlists
├── testbench/
│   ├── alu_tb.v, control_tb.v, regfile_tb.v
│   ├── instr_mem_tb.v, data_mem_tb.v
│   ├── tb_cpu.v
│   └── checker_tb.v
├── constraints/
│   └── nexys_a7.xdc
└──
```

## Getting Started

**Tools:** Vivado 2022.2.

**Simulate**
1. Create a Vivado project for part `xc7a100tcsg324-1`.
2. Add `src/` as design sources (including both `.mem` files) and `testbench/` as simulation sources.
3. Set `checker_tb` as the simulation top and run behavioral simulation. It should print `ALL TESTS PASSED`.

**Build and program the board**
1. Add `constraints/nexys_a7.xdc` and set `nexys_top` as the design top.
2. Generate the bitstream and program the board from Hardware Manager.
3. Set SW[3:0], press CPU_RESET, and read the LEDs.

If Vivado doesn't pick up a changed `.mem` file, right-click **synth_1 → Reset Runs** and rebuild.

## Verification
- **Unit testbenches:** every module has a self-checking testbench that reports PASS or FAIL automatically.
- **Full CPU:** `tb_cpu.v` runs a self-test program that uses all 20 instructions and checks 21 stored results, along with the registers and I/O.
- **Equivalence checker:** `checker_tb.v` runs every circuit pair and compares the LEDs, status code, counterexample and halt address against answers computed independently by brute force.
- **On the board:** all four circuit pairs give the expected LED results.

## Limitations and Future Work
- Combinational circuits only. Netlists are loaded with the bitstream, not at run time.
- Up to 12 inputs; run time doubles with each additional input.
- Circuit size is limited by the 1024-word data memory.
- **Future work:** a true SAT algorithm (DPLL) for larger circuits, support for sequential circuits, loading netlists over UART, and a pipelined datapath.

## References
1. D. A. Patterson and J. L. Hennessy, *Computer Organization and Design: The Hardware/Software Interface*, 5th ed., Morgan Kaufmann, 2014.
2. C. Nelson, "R/I/J-Type Instructions," Walla Walla University.
3. "CS 232 Lecture 9," University of Illinois.
4. okantorun, "16-bit MIPS CPU," GitHub.
5. "MIPS Processor," Stanford University.
6. aadarshk81, "MIPS Single-Cycle 16-bit," GitHub.
7. Digilent, "Nexys A7 Reference Manual."
