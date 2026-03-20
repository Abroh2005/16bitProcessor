`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.03.2026 20:42:35
// Design Name: 
// Module Name: program_counter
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


module program_counter(
    input logic clk,
    input logic reset,
    
    input logic [7:0] next_pc,
    output logic [7:0] pc
    );
    
// Sequential Logic 
always_ff @(posedge clk or posedge reset) begin
    if(reset)
        pc <= 8'd0; // At Reset start from 0
    else
        pc <= next_pc; // Update Every cycle
end

endmodule
