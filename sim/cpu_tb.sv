`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.03.2026 12:18:36
// Design Name: 
// Module Name: cpu_tb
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

module cpu_tb;

logic        clk;
logic        reset;
logic        load_en;
logic [2:0]  load_addr;
logic [15:0] load_data;
logic [15:0] alu_result;
logic        Z, C, N, P;

// ==============================
// DUT
// ==============================
cpu_top dut (
    .clk       (clk),
    .reset     (reset),
    .load_en   (load_en),
    .load_addr (load_addr),
    .load_data (load_data),
    .alu_result(alu_result),
    .Z(Z), .C(C), .N(N), .P(P)
);

// ==============================
// CLOCK - 10ns period
// ==============================
initial clk = 0;
always #5 clk = ~clk;

// ==============================
// MONITOR - prints every change
// ==============================
initial begin
    $monitor("t=%0t | PC=%02h | ALU=%h | Z=%b C=%b N=%b P=%b",
              $time, dut.pc, alu_result, Z, C, N, P);
end

// ==============================
// TEST
// ==============================
initial begin
    // --- Initialise ---
    clk       = 0;
    reset     = 1;
    load_en   = 0;
    load_addr = 3'd0;
    load_data = 16'd0;

    // Hold reset for 3 full cycles - PC=0, all regs=0 guaranteed
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    // Release on negedge so next posedge cleanly fetches PC=0
    @(negedge clk);
    reset = 0;

    // Run 25 cycles: 9 instructions + observe halt loop at PC=08
    repeat(25) @(posedge clk);

    $display("=== Simulation complete ===");
    $stop;
end

endmodule