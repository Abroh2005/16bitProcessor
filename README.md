# 16-Bit CPU — SystemVerilog Implementation

A fully functional 16-bit single-cycle CPU designed and verified in Vivado using SystemVerilog. Supports arithmetic, logic, immediate, memory, and branch instructions with a 4-flag status register.

---

## Project Structure

```
16BitProcessor/
├── src/                        # RTL source files
│   ├── cpu_top.sv              # Top-level CPU module
│   ├── alu.sv                  # Arithmetic Logic Unit
│   ├── control_unit.sv         # Instruction decoder & control signals
│   ├── register_file.sv        # 8 x 16-bit register file
│   ├── program_counter.sv      # Program counter
│   ├── instruction_memory.sv   # ROM — loads program.mem
│   └── data_memory.sv          # RAM — read/write data memory
├── sim/
│   └── cpu_tb.sv               # Behavioural testbench
├── program/
│   └── program.mem             # Binary program loaded at simulation
├── docs/
│   └── INSTRUCTION_MANUAL.md  # Full ISA reference
└── README.md
```

---

## Instruction Set Architecture

**16-bit fixed-width instructions:**

```
[15:12]  opcode   (4 bits)
[11:9]   rd       (destination register)
[8:6]    rs       (source register)
[5:0]    imm      (6-bit signed immediate)
```

| Opcode | Binary | Operation        |
|--------|--------|-----------------|
| ADD    | 0000   | rd = rd + rs     |
| SUB    | 0001   | rd = rd − rs     |
| AND    | 0010   | rd = rd & rs     |
| OR     | 0011   | rd = rd \| rs    |
| XOR    | 0100   | rd = rd ^ rs     |
| ADDI   | 0101   | rd = rs + imm    |
| LOAD   | 0110   | rd = mem[imm]    |
| STORE  | 0111   | mem[imm] = rs    |
| JZ     | 1000   | if Z: PC = imm   |
| JNZ    | 1001   | if !Z: PC = imm  |
| JC     | 1010   | if C: PC = imm   |
| JNC    | 1011   | if !C: PC = imm  |

Full ISA details → [`docs/INSTRUCTION_MANUAL.md`](docs/INSTRUCTION_MANUAL.md)

---

## Register File

| Register | Binary | Notes        |
|----------|--------|-------------|
| R0       | 000    | General purpose |
| R1       | 001    | General purpose |
| R2       | 010    | General purpose |
| R3       | 011    | General purpose |
| R4       | 100    | General purpose |
| R5       | 101    | General purpose |
| R6       | 110    | General purpose |
| R7       | 111    | General purpose |

---

## Flags

| Flag | Meaning                   |
|------|--------------------------|
| Z    | Zero — result == 0       |
| C    | Carry — overflow bit 16  |
| N    | Negative — result[15]    |
| P    | Parity — ~^result        |

---

## CPU Architecture

```
         ┌──────────┐     ┌─────────────────┐
         │    PC    │────▶│ Instruction Mem  │
         └──────────┘     └────────┬────────┘
              ▲                    │ instruction[15:0]
              │           ┌────────▼────────┐
         next_pc          │     Decode      │
              │           │ opcode/rd/rs/imm│
              │           └──┬──────┬───────┘
              │              │      │
         ┌────┴────┐   ┌─────▼──┐  ┌▼──────────────┐
         │ Control │   │  Reg   │  │  Sign Extend   │
         │  Unit   │   │  File  │  │   imm → 16b    │
         └────┬────┘   └──┬──┬──┘  └──────┬─────────┘
              │           │  │             │
         alu_op        A(rs) B(rd)       imm_ext
              │           │  │      use_imm▼
              │           │  └──────▶ MUX ──▶ B
              │           │            
         ┌────▼───────────▼──────┐
         │          ALU          │
         │   result / Z,C,N,P    │
         └───────────┬───────────┘
                     │
              ┌──────▼──────┐
              │  Write Back │──▶ Register File
              └─────────────┘
```

---

## How to Run in Vivado

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/16BitProcessor.git
```

### 2. Create a new Vivado project

- Open Vivado → **Create Project**
- Add all files from `src/` as **Design Sources**
- Add `sim/cpu_tb.sv` as a **Simulation Source**
- Set `cpu_top` as the top module

### 3. Update the memory file path

In `src/instruction_memory.sv`, update the path to your local `program.mem`:

```verilog
$readmemb("C:/path/to/your/program/program.mem", memory);
```

### 4. Run Behavioural Simulation

- Click **Run Simulation → Run Behavioural Simulation**
- Add signals: `clk`, `reset`, `pc[7:0]`, `alu_result[15:0]`, `Z`, `C`, `N`, `P`
- Run for **300 ns**

### 5. Expected waveform

```
PC:        00 → 01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 08 → 08 ...
alu_result: 0000  0005  0008  0005  000d  0003  0000  000d  0000  0000
Z:          0     0     0     0     0     0     1     0     1     1  ← halted
```

---

## Sample Program

The included `program/program.mem` tests all ALU opcodes in sequence and halts:

```
Addr  Binary              Instruction        Result
────────────────────────────────────────────────────
 0    0101000000000101    ADDI R0, R0, #5    R0 = 5
 1    0101001000000011    ADDI R1, R0, #3    R1 = 8
 2    0000010000000000    ADD  R2, R0        R2 = 5
 3    0000010001000000    ADD  R2, R1        R2 = 13
 4    0001000001000000    SUB  R0, R1        R0 = 3
 5    0010000001000000    AND  R0, R1        R0 = 0  → Z=1
 6    0011000010000000    OR   R0, R2        R0 = 13
 7    0100000010000000    XOR  R0, R2        R0 = 0  → Z=1
 8    1000000000001000    JZ   #8            HALT (loop forever)
```

---

## Writing Your Own Program

1. Edit `program/program.mem`
2. One 16-bit binary instruction per line
3. Use the encoding table in [`docs/INSTRUCTION_MANUAL.md`](docs/INSTRUCTION_MANUAL.md)
4. Re-run simulation

---

## Module Summary

| Module | File | Description |
|--------|------|-------------|
| `cpu_top` | `src/cpu_top.sv` | Connects all modules, wires datapath |
| `alu` | `src/alu.sv` | ADD/SUB/AND/OR/XOR + flags |
| `control_unit` | `src/control_unit.sv` | Decodes opcode → control signals |
| `register_file` | `src/register_file.sv` | 8×16-bit registers, sync write, async read |
| `program_counter` | `src/program_counter.sv` | PC with sync reset |
| `instruction_memory` | `src/instruction_memory.sv` | 256×16-bit ROM |
| `data_memory` | `src/data_memory.sv` | 256×16-bit RAM |
| `cpu_tb` | `sim/cpu_tb.sv` | Testbench — no preload, clean reset |

---

## Tools Used

- **Vivado 2024.x** — Synthesis & Simulation
- **SystemVerilog** — HDL
- **GTKWave / Vivado Waveform Viewer** — Verification

---
