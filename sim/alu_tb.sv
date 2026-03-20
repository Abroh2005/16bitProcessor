`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.03.2026 21:28:32
// Design Name: 
// Module Name: alu_tb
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


module alu_tb;

logic [15:0] A;
logic [15:0] B;
logic [3:0] opcode;

logic [15:0] result;
logic carry;
logic zero;
logic negative;
logic parity;

// Instantiate ALU
alu dut(
    .A(A),
    .B(B),
    .opcode(opcode),
    .result(result),
    .carry(carry),
    .zero(zero),
    .negative(negative),
    .parity(parity)
);

initial begin

    // ADD test
    A = 16'd10;
    B = 16'd5;
    opcode = 4'b0000;
    #10;

    // SUB test
    A = 16'd10;
    B = 16'd10;
    opcode = 4'b0001;
    #10;

    // AND test
    A = 16'b10101010;
    B = 16'b11001100;
    opcode = 4'b0010;
    #10;

    // OR test
    opcode = 4'b0011;
    #10;

    // XOR test
    opcode = 4'b0100;
    #10;

    $finish;

end

endmodule
