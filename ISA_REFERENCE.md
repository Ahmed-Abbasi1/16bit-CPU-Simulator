# ISA Reference - 16-Bit CPU Simulator

## Instruction Set Architecture (ISA) Specification

### Instruction Format

All instructions are **16 bits** (2 bytes) wide:

```
┌────────┬────────┬────────┬────────┐
│ OPCODE │  REG1  │  REG2  │  IMM   │
│ 4 bits │ 4 bits │ 4 bits │ 4 bits │
└────────┴────────┴────────┴────────┘
  15-12    11-8     7-4      3-0
```

---

## Instruction Reference

### 1. Data Transfer Instructions

#### LOADI - Load Immediate
```
Opcode: 0x0
Format: LOADI Rd, imm
Encoding: 0000 Rd 0000 imm
Description: Load immediate value into register
Example: LOADI R1, 5  ; R1 = 5
Flags: None affected
```

#### LOADM - Load from Memory
```
Opcode: 0x1
Format: LOADM Rd, Maddr
Encoding: 0001 Rd 0000 addr
Description: Load value from memory into register
Example: LOADM R2, M8  ; R2 = Memory[8]
Flags: None affected
```

#### STOREI - Store Immediate to Memory
```
Opcode: 0x2
Format: STOREI imm, Maddr
Encoding: 0010 imm 0000 addr
Description: Store immediate value to memory
Example: STOREI 10, M5  ; Memory[5] = 10
Flags: None affected
```

#### STORER - Store Register to Memory
```
Opcode: 0x3
Format: STORER Rs, Maddr
Encoding: 0011 Rs 0000 addr
Description: Store register value to memory
Example: STORER R3, M7  ; Memory[7] = R3
Flags: None affected
```

---

### 2. Arithmetic Instructions

#### ADDI - Add Immediate
```
Opcode: 0x4
Format: ADDI Rd, imm
Encoding: 0100 Rd 0000 imm
Description: Add immediate to register
Example: ADDI R1, 3  ; R1 = R1 + 3
Flags: ZF, SF, CF, OF
```

#### ADDR - Add Registers
```
Opcode: 0x5
Format: ADDR Rd, Rs
Encoding: 0101 Rd Rs 0000
Description: Add two registers
Example: ADDR R1, R2  ; R1 = R1 + R2
Flags: ZF, SF, CF, OF
```

#### SUBI - Subtract Immediate
```
Opcode: 0x6
Format: SUBI Rd, imm
Encoding: 0110 Rd 0000 imm
Description: Subtract immediate from register
Example: SUBI R1, 2  ; R1 = R1 - 2
Flags: ZF, SF, CF, OF
```

#### SUBR - Subtract Registers
```
Opcode: 0x7
Format: SUBR Rd, Rs
Encoding: 0111 Rd Rs 0000
Description: Subtract source from destination
Example: SUBR R1, R2  ; R1 = R1 - R2
Flags: ZF, SF, CF, OF
```

---

### 3. Logical Instructions

#### AND - Bitwise AND
```
Opcode: 0x8
Format: AND Rd, Rs
Encoding: 1000 Rd Rs 0000
Description: Bitwise AND of two registers
Example: AND R1, R2  ; R1 = R1 & R2
Flags: ZF, SF (CF=0, OF=0)
```

#### OR - Bitwise OR
```
Opcode: 0x9
Format: OR Rd, Rs
Encoding: 1001 Rd Rs 0000
Description: Bitwise OR of two registers
Example: OR R1, R2  ; R1 = R1 | R2
Flags: ZF, SF (CF=0, OF=0)
```

#### XOR - Bitwise XOR
```
Opcode: 0xA
Format: XOR Rd, Rs
Encoding: 1010 Rd Rs 0000
Description: Bitwise XOR of two registers
Example: XOR R1, R2  ; R1 = R1 ^ R2
Flags: ZF, SF (CF=0, OF=0)
```

#### NOT - Bitwise NOT
```
Opcode: 0xB
Format: NOT Rd
Encoding: 1011 Rd 0000 0000
Description: Bitwise NOT of register
Example: NOT R1  ; R1 = ~R1
Flags: ZF, SF (CF=0, OF=0)
```

---

### 4. Control Flow Instructions

#### JMP - Unconditional Jump
```
Opcode: 0xC
Format: JMP addr
Encoding: 1100 addr (12-bit address)
Description: Jump to address
Example: JMP 0x10  ; PC = 0x10
Flags: None affected
```

#### JZ - Jump if Zero
```
Opcode: 0xD
Format: JZ addr
Encoding: 1101 addr (12-bit address)
Description: Jump if Zero Flag is set
Example: JZ 0x20  ; if ZF=1 then PC = 0x20
Flags: None affected
Condition: ZF = 1
```

#### CMP - Compare
```
Opcode: 0xE
Format: CMP R1, R2
Encoding: 1110 R1 R2 0000
Description: Compare two registers (R1 - R2)
Example: CMP R1, R2  ; Sets flags based on R1 - R2
Flags: ZF, SF, CF, OF
Note: Result not stored, only flags affected
```

---

### 5. System Instructions

#### HALT - Halt Execution
```
Opcode: 0xF
Format: HALT
Encoding: 1111 0000 0000 0000
Description: Stop CPU execution
Example: HALT  ; CPU stops
Flags: None affected
```

---

## Status Flags

### Flag Register Format
```
┌────┬────┬────┬────┬─────────┐
│ OF │ CF │ SF │ ZF │ Reserved│
│ b3 │ b2 │ b1 │ b0 │  b7-b4  │
└────┴────┴────┴────┴─────────┘
```

### Flag Descriptions

**ZF (Zero Flag) - bit 0**
- Set (1) when result is zero
- Clear (0) when result is non-zero
- Used by: JZ, CMP

**SF (Sign Flag) - bit 1**
- Set (1) when result is negative (MSB = 1)
- Clear (0) when result is positive (MSB = 0)
- Indicates sign in two's complement

**CF (Carry Flag) - bit 2**
- Set (1) on unsigned overflow (carry out)
- Set (1) on borrow in subtraction
- Clear (0) otherwise
- Used for multi-precision arithmetic

**OF (Overflow Flag) - bit 3**
- Set (1) on signed overflow
- Clear (0) otherwise
- Indicates result too large for signed representation

---

## Registers

### General Purpose Registers
- **R0 - R15**: 16 general purpose registers (16-bit each)
- All can be used for arithmetic, logical, and data transfer

### Special Registers
- **PC (Program Counter)**: Points to next instruction
- **IR (Instruction Register)**: Holds current instruction
- **SP (Stack Pointer)**: Stack top pointer (grows downward)
- **BP (Base Pointer)**: Stack frame base pointer

---

## Memory Organization

### Address Space
- **Size**: 64KB (65,536 bytes)
- **Addressing**: 16-bit addresses (0x0000 - 0xFFFF)
- **Byte Order**: Little-endian

### Memory Layout
```
0xFFFF ┌──────────────┐
       │    Stack     │ (grows down)
       ├──────────────┤
0xF000 │     Free     │
       │              │
0x1000 ├──────────────┤
       │     Data     │
0x0100 ├──────────────┤
       │     Code     │
0x0000 └──────────────┘
```

---

## Addressing Modes

### 1. Immediate Addressing
```
LOADI R1, 5    ; R1 = 5 (immediate value)
```

### 2. Register Addressing
```
ADDR R1, R2    ; R1 = R1 + R2 (register values)
```

### 3. Direct Memory Addressing
```
LOADM R1, M8   ; R1 = Memory[8] (direct address)
```

---

## Instruction Encoding Examples

### Example 1: LOADI R1, 5
```
Binary:  0000 0001 0000 0101
Hex:     0x0105
Fields:  OPCODE=0x0, REG1=0x1, REG2=0x0, IMM=0x5
```

### Example 2: ADDR R2, R1
```
Binary:  0101 0010 0001 0000
Hex:     0x5210
Fields:  OPCODE=0x5, REG1=0x2, REG2=0x1, IMM=0x0
```

### Example 3: STORER R3, M7
```
Binary:  0011 0011 0000 0111
Hex:     0x3307
Fields:  OPCODE=0x3, REG1=0x3, REG2=0x0, IMM=0x7
```

### Example 4: HALT
```
Binary:  1111 0000 0000 0000
Hex:     0xF000
Fields:  OPCODE=0xF, REG1=0x0, REG2=0x0, IMM=0x0
```

---

## Sample Programs

### Program 1: Add Two Numbers
```assembly
LOADI R1, 10     ; 0x010A
LOADI R2, 5      ; 0x0205
ADDR R1, R2      ; 0x5120
STORER R1, M15   ; 0x310F
HALT             ; 0xF000
```

### Program 2: Memory Operations
```assembly
STOREI 20, M10   ; 0x2A0A
LOADM R1, M10    ; 0x110A
ADDI R1, 5       ; 0x4105
STORER R1, M11   ; 0x310B
HALT             ; 0xF000
```

---

## Instruction Timing (Theoretical)

| Instruction | Cycles |
|-------------|--------|
| LOADI       | 1      |
| LOADM       | 3      |
| STOREI      | 3      |
| STORER      | 3      |
| ADDI/SUBI   | 1      |
| ADDR/SUBR   | 1      |
| AND/OR/XOR  | 1      |
| NOT         | 1      |
| JMP         | 2      |
| JZ          | 2/3    |
| CMP         | 1      |
| HALT        | 1      |

---

This ISA reference provides complete documentation for the 16-bit CPU simulator instruction set.
