`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.03.2026 20:49:48
// Design Name: 
// Module Name: alu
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


module alu(
    input  logic [15:0] A,
    input  logic [15:0] B,
    input  logic [3:0] opcode,
    output logic [15:0] result,
    output logic carry,
    output logic zero,
    output logic negative,
    output logic parity
);

logic [16:0] temp;

always_comb begin
    
    carry = 0; // default
    result = 16'b0;  // ← add this default
    temp   = 17'b0;  // ← add this too
    
    case(opcode)

        4'b0000: begin
            temp = A + B;   // ADD
            result = temp[15:0];
            carry = temp[16];
        end
            
        4'b0001: begin
            temp = A - B;
            result = temp[15:0];
            carry  = temp[16];
        end

        4'b0010: result = A & B;   // AND
        4'b0011: result = A | B;   // OR
        4'b0100: result = A ^ B;   // XOR

        default: result = 16'b0;

    endcase
    
    //Zero flag
    zero = (result == 16'b0);
    
    //Neg flag
    negative = result[15];
    
    //Parity flag
    parity = ~^result;
        
end

endmodule
