# RISC-V RV32I ISA Reference (Subset Implemented)

## Instruction Format Overview

All instructions are 32 bits. The core implements a subset of RV32I base ISA.

### R-Type (Register-Register)
```
| funct7 | rs2 | rs1 | funct3 | rd | opcode |
| 31:25  | 24:20|19:15| 14:12 |11:7| 6:0    |
```

### I-Type (Immediate)
```
| imm[11:0]    | rs1 | funct3 | rd | opcode |
| 31:20        |19:15| 14:12  |11:7| 6:0    |
```

### S-Type (Store)
```
| imm[11:5] | rs2 | rs1 | funct3 | imm[4:0] | opcode |
| 31:25     |24:20|19:15| 14:12  | 11:7     | 6:0    |
```

### B-Type (Branch)
```
| imm[12] | imm[10:5] | rs2 | rs1 | funct3 | imm[4:1] | imm[11] | opcode |
| 31      | 30:25     |24:20|19:15| 14:12  | 11:8     | 7       | 6:0    |
```

### U-Type (Upper Immediate)
```
| imm[31:12]       | rd | opcode |
| 31:12            |11:7| 6:0    |
```

### J-Type (Jump)
```
| imm[20] | imm[10:1] | imm[11] | imm[19:12] | rd | opcode |
| 31      | 30:21     | 20      | 19:12      |11:7| 6:0    |
```

---

## Implemented Instructions

### Arithmetic

| Instruction | Format | Opcode | Funct3 | Funct7 | Operation | Description |
|-------------|--------|--------|--------|--------|-----------|-------------|
| ADD | R | 0x33 | 0x0 | 0x00 | `rd = rs1 + rs2` | Add |
| SUB | R | 0x33 | 0x0 | 0x20 | `rd = rs1 - rs2` | Subtract |
| ADDI | I | 0x13 | 0x0 | - | `rd = rs1 + imm` | Add immediate |

### Logic

| Instruction | Format | Opcode | Funct3 | Funct7 | Operation | Description |
|-------------|--------|--------|--------|--------|-----------|-------------|
| AND | R | 0x33 | 0x7 | 0x00 | `rd = rs1 & rs2` | Bitwise AND |
| OR | R | 0x33 | 0x6 | 0x00 | `rd = rs1 \| rs2` | Bitwise OR |
| XOR | R | 0x33 | 0x4 | 0x00 | `rd = rs1 ^ rs2` | Bitwise XOR |
| ANDI | I | 0x13 | 0x7 | - | `rd = rs1 & imm` | AND immediate |
| ORI | I | 0x13 | 0x6 | - | `rd = rs1 \| imm` | OR immediate |
| XORI | I | 0x13 | 0x4 | - | `rd = rs1 ^ imm` | XOR immediate |

### Shifts

| Instruction | Format | Opcode | Funct3 | Funct7 | Operation | Description |
|-------------|--------|--------|--------|--------|-----------|-------------|
| SLL | R | 0x33 | 0x1 | 0x00 | `rd = rs1 << rs2[4:0]` | Shift left logical |
| SRL | R | 0x33 | 0x5 | 0x00 | `rd = rs1 >> rs2[4:0]` | Shift right logical |
| SRA | R | 0x33 | 0x5 | 0x20 | `rd = $signed(rs1) >>> rs2[4:0]` | Shift right arithmetic |

### Comparison

| Instruction | Format | Opcode | Funct3 | Funct7 | Operation | Description |
|-------------|--------|--------|--------|--------|-----------|-------------|
| SLT | R | 0x33 | 0x2 | 0x00 | `rd = ($signed(rs1) < $signed(rs2)) ? 1 : 0` | Set less than (signed) |
| SLTU | R | 0x33 | 0x3 | 0x00 | `rd = (rs1 < rs2) ? 1 : 0` | Set less than (unsigned) |
| SLTI | I | 0x13 | 0x2 | - | `rd = ($signed(rs1) < $signed(imm)) ? 1 : 0` | SLT immediate |
| SLTIU | I | 0x13 | 0x3 | - | `rd = (rs1 < imm) ? 1 : 0` | SLTU immediate |

### Memory Access

| Instruction | Format | Opcode | Funct3 | Operation | Description |
|-------------|--------|--------|--------|-----------|-------------|
| LB | I | 0x03 | 0x0 | `rd = sign_ext(mem[rs1+imm][7:0])` | Load byte |
| LH | I | 0x03 | 0x1 | `rd = sign_ext(mem[rs1+imm][15:0])` | Load half |
| LW | I | 0x03 | 0x2 | `rd = mem[rs1+imm]` | Load word |
| LBU | I | 0x03 | 0x4 | `rd = zero_ext(mem[rs1+imm][7:0])` | Load byte unsigned |
| LHU | I | 0x03 | 0x5 | `rd = zero_ext(mem[rs1+imm][15:0])` | Load half unsigned |
| SB | S | 0x23 | 0x0 | `mem[rs1+imm][7:0] = rs2[7:0]` | Store byte |
| SH | S | 0x23 | 0x1 | `mem[rs1+imm][15:0] = rs2[15:0]` | Store half |
| SW | S | 0x23 | 0x2 | `mem[rs1+imm] = rs2` | Store word |

### Control Flow

| Instruction | Format | Opcode | Funct3 | Operation | Description |
|-------------|--------|--------|--------|-----------|-------------|
| BEQ | B | 0x63 | 0x0 | `if (rs1 == rs2) PC += imm` | Branch if equal |
| BNE | B | 0x63 | 0x1 | `if (rs1 != rs2) PC += imm` | Branch if not equal |
| BLT | B | 0x63 | 0x4 | `if ($signed(rs1) < $signed(rs2)) PC += imm` | Branch if less (signed) |
| BGE | B | 0x63 | 0x5 | `if ($signed(rs1) >= $signed(rs2)) PC += imm` | Branch if >= (signed) |
| BLTU | B | 0x63 | 0x6 | `if (rs1 < rs2) PC += imm` | Branch if less (unsigned) |
| BGEU | B | 0x63 | 0x7 | `if (rs1 >= rs2) PC += imm` | Branch if >= (unsigned) |
| JAL | J | 0x6F | - | `rd = PC+4; PC += imm` | Jump and link |
| JALR | I | 0x67 | 0x0 | `rd = PC+4; PC = (rs1 + imm) & ~1` | Jump and link register |

### Upper Immediate

| Instruction | Format | Opcode | Operation | Description |
|-------------|--------|--------|-----------|-------------|
| LUI | U | 0x37 | `rd = imm << 12` | Load upper immediate |
| AUIPC | U | 0x17 | `rd = PC + (imm << 12)` | Add upper immediate to PC |

---

## Register File (x0-x31)

| Register | ABI Name | Description | Saver |
|----------|----------|-------------|-------|
| x0 | zero | Hardwired to 0 | — |
| x1 | ra | Return address | Caller |
| x2 | sp | Stack pointer | Callee |
| x3 | gp | Global pointer | — |
| x4 | tp | Thread pointer | — |
| x5-x7 | t0-t2 | Temporaries | Caller |
| x8 | s0/fp | Saved register / frame pointer | Callee |
| x9 | s1 | Saved register | Callee |
| x10-x11 | a0-a1 | Function args / return values | Caller |
| x12-x17 | a2-a7 | Function args | Caller |
| x18-x27 | s2-s11 | Saved registers | Callee |
| x28-x31 | t3-t6 | Temporaries | Caller |

---

## Immediate Encoding

### I-Type (12-bit signed)
```
imm[11:0] = instr[31:20]
```
Sign-extended to 32 bits.

### S-Type (12-bit signed)
```
imm[11:5] = instr[31:25]
imm[4:0]  = instr[11:7]
```
Sign-extended to 32 bits.

### B-Type (13-bit signed, shifted left 1)
```
imm[12]   = instr[31]
imm[10:5] = instr[30:25]
imm[4:1]  = instr[11:8]
imm[11]   = instr[7]
imm[0]    = 0
```
Sign-extended to 32 bits.

### U-Type (20-bit, shifted left 12)
```
imm[31:12] = instr[31:12]
imm[11:0]  = 0
```

### J-Type (21-bit signed, shifted left 1)
```
imm[20]    = instr[31]
imm[10:1]  = instr[30:21]
imm[11]    = instr[20]
imm[19:12] = instr[19:12]
imm[0]     = 0
```
Sign-extended to 32 bits.

---

## Control Signal Mapping

| Instruction | RegWrite | ALUSrc | MemRead | MemWrite | MemToReg | Branch | ALUOp |
|-------------|----------|--------|---------|----------|----------|--------|-------|
| R-type (ADD, SUB, etc.) | 1 | 0 | 0 | 0 | 0 | 0 | 2'b10 |
| I-type (ADDI, etc.) | 1 | 1 | 0 | 0 | 0 | 0 | 2'b10 |
| Load (LW, etc.) | 1 | 1 | 1 | 0 | 1 | 0 | 2'b00 |
| Store (SW, etc.) | 0 | 1 | 0 | 1 | X | 0 | 2'b00 |
| Branch (BEQ, etc.) | 0 | 0 | 0 | 0 | X | 1 | 2'b01 |
| LUI | 1 | 1 | 0 | 0 | 0 | 0 | 2'b11 |
| AUIPC | 1 | 1 | 0 | 0 | 0 | 0 | 2'b11 |
| JAL | 1 | 0 | 0 | 0 | 0 | 0 | — |
| JALR | 1 | 1 | 0 | 0 | 0 | 0 | — |

---

## ALU Operations (ALUOp)

| ALUOp | Operation | Used By |
|-------|-----------|---------|
| 2'b00 | ADD | Load/Store address calc |
| 2'b01 | SUB | Branch comparison |
| 2'b10 | Funct3-dependent | R-type / I-type ALU |
| 2'b11 | Pass immediate | LUI / AUIPC |

### ALU Funct3 Decoding (when ALUOp=2'b10)

| Funct3 | Funct7 | Operation |
|--------|--------|-----------|
| 0x0 | 0x00 | ADD |
| 0x0 | 0x20 | SUB |
| 0x7 | 0x00 | AND |
| 0x6 | 0x00 | OR |
| 0x4 | 0x00 | XOR |
| 0x1 | 0x00 | SLL |
| 0x5 | 0x00 | SRL |
| 0x5 | 0x20 | SRA |
| 0x2 | 0x00 | SLT |
| 0x3 | 0x00 | SLTU |

---

## Example Instruction Encodings

```assembly
# ADD x1, x2, x3        -> 0x003100B3
# ADDI x4, x1, 10       -> 0x00A08213
# LW x5, 0(x0)          -> 0x00002283
# SW x4, 4(x0)          -> 0x00402023
# BEQ x1, x2, offset    -> 0x00208463 (offset=8)
# LUI x6, 0x12345       -> 0x12345337
# AUIPC x7, 0x1000      -> 0x00001017
# AND x8, x1, x2        -> 0x0020F3B3
# OR x9, x1, x2         -> 0x0020F433
# XOR x10, x1, x2       -> 0x0020F4B3
# SLL x11, x1, x2       -> 0x0020F533
# SLT x12, x2, x1       -> 0x001125B3
# JAL x13, offset       -> 0x008006EF (offset=16)
# JALR x14, 0(x13)      -> 0x0000D713
```

---

## Pipeline Behavior (Single-Cycle)

Since this is a single-cycle implementation:
- **All instructions complete in 1 clock cycle**
- **CPI = 1** (except for multi-cycle peripherals)
- **No pipeline hazards** (no forwarding/stalling needed)
- **Branch delay**: None (branch resolved in same cycle)
- **Memory latency**: 1 cycle (synchronous RAM)

---

## Differences from Full RV32I

### Not Implemented (Future Work)
- FENCE, FENCE.I
- ECALL, EBREAK
- CSR instructions (CSRRW, CSRRS, CSRRC, CSRRWI, CSRRSI, CSRRCI)
- MUL/DIV (M extension)
- Atomic (A extension)
- Floating point (F/D extensions)
- Compressed (C extension)
- Interrupts/exceptions
- User mode / privilege levels

### Simplifications
- No pipeline (single-cycle)
- No cache
- No virtual memory
- Hardwired control (no microcode)