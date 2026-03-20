# 16-bit CPU INSTRUCTION MANUAL

---

# INSTRUCTION FORMAT (16-bit)

```
[15:12]  opcode   (4 bits)
[11:9]   rd       (destination register)
[8:6]    rs       (source register)
[5:0]    imm      (6-bit immediate)
```

---

# REGISTER SET

```
R0 → 000
R1 → 001
R2 → 010
R3 → 011
R4 → 100
R5 → 101
R6 → 110
R7 → 111
```

---

# OPCODE TABLE

| Opcode | Binary | Instruction      | Description   |
| ------ | ------ | ---------------- | ------------- |
| ADD    | 0000   | ADD rd, rs       | rd = rd + rs  |
| SUB    | 0001   | SUB rd, rs       | rd = rd - rs  |
| AND    | 0010   | AND rd, rs       | rd = rd & rs  |
| OR     | 0011   | OR rd, rs        | rd = rd | rs  |
| XOR    | 0100   | XOR rd, rs       | rd = rd ^ rs  |
| ADDI   | 0101   | ADDI rd, rs, imm | rd = rs + imm |

---

# HOW INSTRUCTIONS WORK

---

## 1. ADD

```
0000 rd rs 000000
```

Example:

```
ADD R1, R2
```

Binary:

```
0000 001 010 000000
```

Meaning:

```
R1 = R1 + R2
```

---

##  2. SUB

```
0001 rd rs 000000
```

Example:

```
SUB R3, R1
```

Binary:

```
0001 011 001 000000
```

Meaning:

```
R3 = R3 - R1
```

---

##  3. AND

```
0010 rd rs 000000
```

```
Rdest = Rdest & Rsrc
```

---

##  4. OR

```
0011 rd rs 000000
```

```
Rdest = Rdest | Rsrc
```

---

##  5. XOR

```
0100 rd rs 000000
```

```
Rdest = Rdest ^ Rsrc
```

---

##  6. ADDI (VERY IMPORTANT)

```
0101 rd rs imm
```

Example:

```
ADDI R1, R0, 5
```

Binary:

```
0101 001 000 000101
```

Meaning:

```
R1 = R0 + 5
```

---

#  IMMEDIATE DETAILS

* `imm` = 6-bit signed number
* Range:

```
-32 to +31
```

Sign extended inside CPU:

```
000101 → +5
111111 → -1
```

---

#  FLAGS

After ALU operation:

| Flag | Meaning            |
| ---- | ------------------ |
| Z    | Zero (result == 0) |
| C    | Carry              |
| N    | Negative           |
| P    | Parity             |

---

#  SPECIAL NOTES

### ⚠️ Important behavior:

```
Rdest = Rdest OP Rsrc
```

NOT:

```
Rdest = Rsrc OP Rdest
```

---

#  SAMPLE PROGRAM

```
ADDI R1, R0, 5     → R1 = 5
ADDI R2, R1, 3     → R2 = 8
ADD  R3, R2        → R3 = 8
SUB  R4, R3        → R4 = 8
```

Binary (`program.mem`):

```
0101001000000101
0101010001000011
0000011010000000
0001100011000000
```

---

#  HOW TO WRITE program.mem

Rules:

✔ One instruction per line
✔ Binary only (no spaces ideally)
✔ 16 bits each

Example:

```
0101001000000101
0101010001000011
0000011010000000
0001100011000000
```

---

#  QUICK ENCODING CHEAT

```
ADD  → 0000
SUB  → 0001
AND  → 0010
OR   → 0011
XOR  → 0100
ADDI → 0101
```