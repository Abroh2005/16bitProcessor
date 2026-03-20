`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.03.2026 21:47:33
// Design Name: 
// Module Name: register_file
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

module register_file(
    input  logic        clk,
    input  logic        reset,      // NEW: synchronous reset
    input  logic        we,

    // Load from testbench
    input  logic        load_en,
    input  logic [2:0]  load_addr,
    input  logic [15:0] load_data,

    input  logic [2:0]  read_addr1,
    input  logic [2:0]  read_addr2,
    input  logic [2:0]  write_addr,
    input  logic [15:0] write_data,

    output logic [15:0] read_data1,
    output logic [15:0] read_data2
);

logic [15:0] registers [7:0];

// Async read
assign read_data1 = registers[read_addr1];
assign read_data2 = registers[read_addr2];

// Sync write with reset
always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        // Guarantee all registers = 0 on reset
        registers[0] <= 16'b0;
        registers[1] <= 16'b0;
        registers[2] <= 16'b0;
        registers[3] <= 16'b0;
        registers[4] <= 16'b0;
        registers[5] <= 16'b0;
        registers[6] <= 16'b0;
        registers[7] <= 16'b0;
    end
    else if (load_en)
        registers[load_addr] <= load_data;
    else if (we)
        registers[write_addr] <= write_data;
end

endmodule