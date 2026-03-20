`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.03.2026 19:41:08
// Design Name: 
// Module Name: instruction_memory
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

module instruction_memory(

    input  logic [7:0] address,        // from PC
    output logic [15:0] instruction    // to CPU

);

    // 256 instructions, each 16-bit
    logic [15:0] memory [255:0];

    // ===============================
    // LOAD PROGRAM FROM FILE
    // ===============================
//    initial begin
//        $readmemb("D:/VIVADO/Projects/16BitProcessor/program.mem", memory);
//    end
    initial begin
        // Zero out memory first so unloaded slots are 0, not X
        for (int i = 0; i < 256; i++)
            memory[i] = 16'b0;
        // Then load program
        // $readmemb("D:/VIVADO/Projects/16BitProcessor/program.mem", memory);
	$readmemb("../program/program.mem", memory);
        // Debug check - print first 8 instructions to confirm load
        $display("=== Instruction Memory Loaded ===");
        for (int i = 0; i < 8; i++)
            $display("  mem[%0d] = %b", i, memory[i]);
    end
    // ===============================
    // FETCH INSTRUCTION
    // ===============================
    assign instruction = memory[address];

endmodule