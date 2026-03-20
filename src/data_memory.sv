`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.03.2026 21:10:57
// Design Name: 
// Module Name: data_memory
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

module data_memory(

    input  logic clk,
    input  logic mem_write,
    input  logic mem_read,

    input  logic [7:0] address,
    input  logic [15:0] write_data,

    output logic [15:0] read_data

);

logic [15:0] memory [255:0];
initial begin
    for (int i = 0; i < 256; i++)
        memory[i] = 16'b0;
end
// WRITE
always_ff @(posedge clk) begin
    if (mem_write)
        memory[address] <= write_data;
end

// READ
assign read_data = (mem_read) ? memory[address] : 16'b0;

endmodule
