`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 04:17:04 PM
// Design Name: 
// Module Name: data_mem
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


module data_mem #(
    parameter ADDR_BITS = 10,                // 2^10 = 1024 words of RAM
    parameter INIT_FILE = ""                 // "" = no file
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        mem_write,            // MemWrite from control
    input  wire [15:0] addr,                 // ALU result
    input  wire [15:0] write_data,           // read data 2 (rt)
    output wire [15:0] read_data,            // to MemtoReg mux

    input  wire [15:0] switches,             // board switches (asynchronous)
    output reg  [15:0] leds                  // board LEDs
);
    localparam DEPTH    = 1 << ADDR_BITS;
    localparam ADDR_SW  = 16'hFFFE;
    localparam ADDR_LED = 16'hFFFF;

    // ---------------- address decode ----------------
    wire sel_sw  = (addr == ADDR_SW);
    wire sel_led = (addr == ADDR_LED);
    wire sel_ram = ~(sel_sw | sel_led);

    // ---------------- RAM ----------------
    reg [15:0] ram [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            ram[i] = 16'h0000;
        if (INIT_FILE != "")
            $readmemh(INIT_FILE, ram);
    end

    always @(posedge clk) begin
        if (mem_write && sel_ram)
            ram[addr[ADDR_BITS-1:0]] <= write_data;
    end

    // ---------------- switch synchronizer ----------------
    reg [15:0] sw_meta, sw_sync;
    always @(posedge clk) begin
        sw_meta <= switches;
        sw_sync <= sw_meta;
    end

    // ---------------- LED register ----------------
    always @(posedge clk) begin
        if (rst)
            leds <= 16'h0000;
        else if (mem_write && sel_led)
            leds <= write_data;
    end

    // ---------------- read mux ----------------
    assign read_data = sel_sw  ? sw_sync :
                       sel_led ? leds    :
                                 ram[addr[ADDR_BITS-1:0]];
endmodule
