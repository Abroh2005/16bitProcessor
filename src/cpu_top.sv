`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: cpu_top
// Fixed version - all bugs resolved
//
// INSTRUCTION FORMAT (16-bit):
//   [15:12] opcode
//   [11:9]  rd  (destination register)
//   [8:6]   rs  (source register)
//   [5:0]   imm (6-bit immediate, sign-extended)
//
// ALU inputs:
//   A = registers[rs]   (reg_data1)
//   B = registers[rd]   (reg_data2)  for R-type (rd is second source)
//   B = imm_ext         for I-type (use_imm=1)
//   result written to rd
//
// FIXES APPLIED:
//   FIX 1 - read_addr1=rs → reg_data1=A-input (source operand)
//           read_addr2=rd → reg_data2=B-input for R-type
//   FIX 2 - ALU: A=reg_data1(rs), B=reg_data1(rs) when use_imm else reg_data2(rd)
//           CORRECTED: for I-type: A=reg_data1(rs), B=imm_ext
//           for R-type: A=reg_data1(rs), B=reg_data2(rd)  <-- rd as 2nd src
//   FIX 3 - write_data uses alu_result_comb (not reg), no write-back lag
//   FIX 4 - Z/C fed directly to control_unit (not registered), no stale flags
//   FIX 5 - next_pc = pc+1 (word-addressed memory, one word per slot)
//   FIX 6 - alu_result output port still uses alu_result_reg (for clean output)
//   FIX 7 - flag pipeline registers removed entirely
//////////////////////////////////////////////////////////////////////////////////

module cpu_top(
    input  logic        clk,
    input  logic        reset,

    input  logic        load_en,
    input  logic [2:0]  load_addr,
    input  logic [15:0] load_data,

    output logic [15:0] alu_result,
    output logic        Z, C, N, P,
    output logic [7:0] pc
);

// ==============================
// PC
// ==============================
//logic [7:0] pc;
logic [7:0] next_pc;
logic [15:0] instruction;

program_counter pc_inst (
    .clk     (clk),
    .reset   (reset),
    .next_pc (next_pc),
    .pc      (pc)
);

// ==============================
// INSTRUCTION MEMORY
// ==============================
instruction_memory imem (
    .address     (pc),
    .instruction (instruction)
);

// ==============================
// DECODE
// ==============================
logic [3:0]  opcode;
logic [2:0]  rd, rs;
logic [5:0]  imm;
logic [15:0] imm_ext;

assign opcode  = instruction[15:12];
assign rd      = instruction[11:9];
assign rs      = instruction[8:6];
assign imm     = instruction[5:0];
assign imm_ext = {{10{imm[5]}}, imm};

// ==============================
// CONTROL SIGNALS
// ==============================
logic [3:0] alu_op;
logic       reg_write, use_imm, mem_read, mem_write, pc_src;

// FIX 4: live Z/C - not registered
control_unit cu (
    .opcode    (opcode),
    .Z         (Z),
    .C         (C),
    .mem_read  (mem_read),
    .mem_write (mem_write),
    .pc_src    (pc_src),
    .alu_op    (alu_op),
    .reg_write (reg_write),
    .use_imm   (use_imm)
);

// ==============================
// REGISTER FILE
// FIX 1: rs→addr1(A), rd→addr2(B)
// FIX 6: reset passed in
// ==============================
logic [15:0] reg_data1;   // registers[rs] → ALU A
logic [15:0] reg_data2;   // registers[rd] → ALU B (R-type)
logic [15:0] write_data;

register_file rf (
    .clk        (clk),
    .reset      (reset),      // FIX 6
    .we         (reg_write),
    .load_en    (load_en),
    .load_addr  (load_addr),
    .load_data  (load_data),
    .read_addr1 (rs),         // FIX 1
    .read_addr2 (rd),         // FIX 1
    .write_addr (rd),
    .write_data (write_data),
    .read_data1 (reg_data1),
    .read_data2 (reg_data2)
);

// ==============================
// ALU INPUT SELECT
// FIX 2: A=rs, B=imm or rd
// ==============================
logic [15:0] alu_A, alu_B;

assign alu_A = reg_data1;                        // registers[rs]
assign alu_B = (use_imm) ? imm_ext : reg_data2; // imm OR registers[rd]

// ==============================
// ALU
// ==============================
logic [15:0] alu_result_comb;

alu alu_inst (
    .A        (alu_A),
    .B        (alu_B),
    .opcode   (alu_op),
    .result   (alu_result_comb),
    .carry    (C),
    .zero     (Z),
    .negative (N),
    .parity   (P)
);

// ==============================
// OUTPUT REGISTER (display only)
// ==============================
logic [15:0] alu_result_reg;

always_ff @(posedge clk or posedge reset) begin
    if (reset)
        alu_result_reg <= 16'b0;
    else
        alu_result_reg <= alu_result_comb;
end

assign alu_result = alu_result_reg;

// ==============================
// DATA MEMORY
// ==============================
logic [15:0] mem_data;

data_memory dmem (
    .clk        (clk),
    .mem_write  (mem_write),
    .mem_read   (mem_read),
    .address    (imm_ext[7:0]),
    .write_data (reg_data1),
    .read_data  (mem_data)
);

// ==============================
// WRITE BACK - FIX 3: use comb, no lag
// ==============================
assign write_data = (mem_read) ? mem_data : alu_result_comb;

// ==============================
// NEXT PC - FIX 5: +1 word-addressed
// ==============================
assign next_pc = (pc_src) ? imm_ext[7:0] : (pc + 8'd1);

endmodule