`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// CSULB Fall 2026 - CECS 361
// Module Name: nexys_top
//////////////////////////////////////////////////////////////////////////////////

module nexys_top #(
    parameter IMEM_INIT = "program.mem",     // program to run on the board
    parameter DMEM_INIT = "data.mem"         // circuit pairs for the equivalence checker
) (
    input  wire        CLK100MHZ,
    input  wire        CPU_RESETN,
    input  wire [15:0] SW,
    input  wire        BTNC,
    input  wire        BTNU,
    input  wire        BTNR,
    output wire [15:0] LED,
    output wire [6:0]  SEG,        // {CG,CF,CE,CD,CC,CB,CA}
    output wire        DP,
    output wire [7:0]  AN
);
    // ------------------------------------------------------------ clocking
    // VCO = 100 MHz * 10 = 1000 MHz;  CLKOUT0 = 1000 / 40 = 25 MHz
    wire clk_fb, clk25_unbuf, clk;
    wire locked;

    MMCME2_BASE #(
        .CLKIN1_PERIOD    (10.0),
        .CLKFBOUT_MULT_F  (10.0),
        .DIVCLK_DIVIDE    (1),
        .CLKOUT0_DIVIDE_F (40.0)
    ) mmcm (
        .CLKIN1   (CLK100MHZ),
        .CLKFBIN  (clk_fb),
        .CLKFBOUT (clk_fb),
        .CLKOUT0  (clk25_unbuf),
        .LOCKED   (locked),
        .PWRDWN   (1'b0),
        .RST      (1'b0),
        // unused outputs
        .CLKOUT0B(), .CLKOUT1(), .CLKOUT1B(), .CLKOUT2(), .CLKOUT2B(),
        .CLKOUT3(), .CLKOUT3B(), .CLKOUT4(), .CLKOUT5(), .CLKOUT6(),
        .CLKFBOUTB()
    );

    BUFG bufg_cpu (.I(clk25_unbuf), .O(clk));

    // ------------------------------------------------------------ reset sync
    // Asserts immediately, releases synchronously 2 clocks after the button
    // is let go and the MMCM is locked.
    reg [1:0] rst_sync = 2'b11;
    wire rst_async = ~CPU_RESETN | ~locked;
    always @(posedge clk or posedge rst_async) begin
        if (rst_async) rst_sync <= 2'b11;
        else           rst_sync <= {rst_sync[0], 1'b0};
    end
    wire rst = rst_sync[1];

    // ------------------------------------------------------------ buttons
    wire step_pulse, pause_pulse, reg_pulse;
    debounce db_c (.clk(clk), .btn(BTNC), .level(), .pulse(step_pulse));
    debounce db_u (.clk(clk), .btn(BTNU), .level(), .pulse(pause_pulse));
    debounce db_r (.clk(clk), .btn(BTNR), .level(), .pulse(reg_pulse));

    reg       running = 1'b1;
    reg [2:0] dbg_reg = 3'd0;
    always @(posedge clk) begin
        if (rst) begin
            running <= 1'b1;
            dbg_reg <= 3'd0;
        end else begin
            if (pause_pulse) running <= ~running;
            if (reg_pulse)   dbg_reg <= dbg_reg + 3'd1;
        end
    end

    wire en = running | step_pulse;

    // ------------------------------------------------------------ CPU
    wire [15:0] pc, dbg_data;

    cpu #(
        .IMEM_INIT(IMEM_INIT),
        .DMEM_INIT(DMEM_INIT)
    ) u_cpu (
        .clk(clk), .rst(rst), .en(en),
        .switches(SW), .leds(LED),
        .pc_out(pc), .dbg_reg(dbg_reg), .dbg_data(dbg_data));

    // ------------------------------------------------------------ display
    sevenseg disp (
        .clk(clk),
        .value({pc[7:0], 4'h0, 1'b0, dbg_reg, dbg_data}),
        .blank(8'b0010_0000),          // AN5 off as a spacer
        .seg(SEG), .dp(DP), .an(AN));
endmodule
