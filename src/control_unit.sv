
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.03.2026 12:11:02
// Design Name: 
// Module Name: control_unit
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
`timescale 1ns / 1ps

module control_unit(

    input  logic [3:0] opcode,
    input  logic Z,
    input  logic C,
    
    output logic mem_read,
    output logic mem_write,
    output logic pc_src,

    output logic [3:0] alu_op,
    output logic reg_write,
    output logic use_imm

);

always_comb begin

    // ============================
    // DEFAULTS (VERY IMPORTANT)
    // ============================
    alu_op    = 4'b0000;
    reg_write = 0;
    use_imm   = 0;
    mem_read  = 0;
    mem_write = 0;
    pc_src    = 0;

    // ============================
    // OPCODE DECODE
    // ============================
    case(opcode)

        // -------- ALU OPS --------
        4'b0000: begin // ADD
            alu_op    = 4'b0000;
            reg_write = 1;
        end

        4'b0001: begin // SUB
            alu_op    = 4'b0001;
            reg_write = 1;
        end

        4'b0010: begin // AND
            alu_op    = 4'b0010;
            reg_write = 1;
        end

        4'b0011: begin // OR
            alu_op    = 4'b0011;
            reg_write = 1;
        end

        4'b0100: begin // XOR
            alu_op    = 4'b0100;
            reg_write = 1;
        end

        // -------- IMMEDIATE --------
        4'b0101: begin // ADDI
            alu_op    = 4'b0000;
            reg_write = 1;
            use_imm   = 1;
        end

        // -------- MEMORY --------
        4'b0110: begin // LOAD
            alu_op    = 4'b0000; // address calc
            mem_read  = 1;
            reg_write = 1;
            use_imm   = 1;
        end

        4'b0111: begin // STORE
            alu_op    = 4'b0000; // address calc
            mem_write = 1;
            use_imm   = 1;
        end

        // -------- BRANCH --------
        4'b1000: begin // JZ
            if (Z == 1)
                pc_src = 1;
        end

        4'b1001: begin // JNZ
            if (Z == 0)
                pc_src = 1;
        end

        4'b1010: begin // JC
            if (C == 1)
                pc_src = 1;
        end

        4'b1011: begin // JNC
            if (C == 0)
                pc_src = 1;
        end

        default: begin
            // keep safe defaults
        end

    endcase
end

endmodule