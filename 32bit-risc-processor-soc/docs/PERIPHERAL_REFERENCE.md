# Peripheral IP Reference Manual

## Overview
The SoC integrates 8 peripheral IP blocks accessible via memory-mapped I/O (MMIO) at base address `0x3000`.

## Memory Map Summary

| Offset | Peripheral | Base Address | Size |
|--------|------------|--------------|------|
| 0x00 | 4:1 Mux / 1:4 Demux | 0x3000 | 16 bytes |
| 0x04 | ASCII Encoder/Decoder | 0x3004 | 4 bytes |
| 0x08 | 4-Bit Barrel Shifter | 0x3008 | 4 bytes |
| 0x0C | 4-Bit LFSR | 0x300C | 4 bytes |
| 0x10 | Synchronous FIFO | 0x3010 | 4 bytes |
| 0x14 | Binary-to-BCD Converter | 0x3014 | 4 bytes |

---

## 1. 4:1 Multiplexer & 1:4 Demultiplexer

**Base Address**: `0x3000`

### Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | MUX_SEL | R/W | 2-bit select for 4:1 mux input |
| 0x00 | MUX_OUT | R | 32-bit mux output (read) |
| 0x04 | DEMUX_IN | W | 32-bit demux input data |
| 0x04 | DEMUX_SEL | W | 2-bit select (addr bits [1:0]) |
| 0x04 | DEMUX_EN | W | Enable (bit 2) |
| 0x08-0x0F | DEMUX_OUT[0:3] | R | Demux outputs (read-only) |

### Usage Example

```c
#define MUX_BASE 0x3000

// Select mux input 2 (0, 1, 2, or 3)
*(volatile uint32_t*)(MUX_BASE + 0x00) = 2;

// Read mux output
uint32_t result = *(volatile uint32_t*)(MUX_BASE + 0x00);

// Demux: write to input, auto-routed by address
// Write to 0x3004 -> DEMUX_OUT0
// Write to 0x3005 -> DEMUX_OUT1
// Write to 0x3006 -> DEMUX_OUT2
// Write to 0x3007 -> DEMUX_OUT3
*(volatile uint32_t*)(MUX_BASE + 0x04) = 0xDEADBEEF;  // Goes to OUT0
*(volatile uint32_t*)(MUX_BASE + 0x05) = 0xCAFEBABE;  // Goes to OUT1
```

### Verilog Interface

```verilog
mux_4to1 #(.DATA_WIDTH(32)) mux_inst (
    .in0  (input0),
    .in1  (input1),
    .in2  (input2),
    .in3  (input3),
    .sel  (select),
    .out  (output)
);

demux_1to4 #(.DATA_WIDTH(32)) demux_inst (
    .in   (input_data),
    .sel  (select),
    .en   (enable),
    .out0 (out0),
    .out1 (out1),
    .out2 (out2),
    .out3 (out3)
);
```

---

## 2. ASCII Encoder / Decoder

**Base Address**: `0x3004`

### Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | ENC_IN / DEC_OUT | R/W | Write: 8-bit binary to encode. Read: 8-bit decoded binary |
| 0x01 | ENC_OUT_HI | R | High nibble ASCII (bits 15:8) |
| 0x02 | ENC_OUT_LO | R | Low nibble ASCII (bits 7:0) |
| 0x03 | DEC_IN | W | 16-bit ASCII input (2 chars) for decoding |

### Encoding Table

| Binary | ASCII | Binary | ASCII |
|--------|-------|--------|-------|
| 0x0 | '0' (0x30) | 0x8 | '8' (0x38) |
| 0x1 | '1' (0x31) | 0x9 | '9' (0x39) |
| 0x2 | '2' (0x32) | 0xA | 'A' (0x41) |
| 0x3 | '3' (0x33) | 0xB | 'B' (0x42) |
| 0x4 | '4' (0x34) | 0xC | 'C' (0x43) |
| 0x5 | '5' (0x35) | 0xD | 'D' (0x44) |
| 0x6 | '6' (0x36) | 0xE | 'E' (0x45) |
| 0x7 | '7' (0x37) | 0xF | 'F' (0x46) |

### Usage Example

```c
#define ASCII_BASE 0x3004

// Encode 0xAB -> 'A' 'B' (0x4142)
*(volatile uint8_t*)(ASCII_BASE + 0x00) = 0xAB;
uint16_t encoded = *(volatile uint16_t*)(ASCII_BASE + 0x01);  // 0x4142

// Decode 'C' 'D' (0x4344) -> 0xCD
*(volatile uint16_t*)(ASCII_BASE + 0x03) = 0x4344;
uint8_t decoded = *(volatile uint8_t*)(ASCII_BASE + 0x00);  // 0xCD
```

### Verilog Interface

```verilog
ascii_encoder enc_inst (
    .bin_in    (binary_in),
    .encode_en (encode_enable),
    .ascii_out (ascii_out),
    .valid     (enc_valid)
);

ascii_decoder dec_inst (
    .ascii_in  (ascii_in),
    .decode_en (decode_enable),
    .bin_out   (binary_out),
    .valid     (dec_valid)
);
```

---

## 3. 4-Bit Barrel Shifter

**Base Address**: `0x3008`

### Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | SHIFTER_CTRL | R/W | Control register |
| 0x00 | SHIFTER_OUT | R | 4-bit shift result |

### Control Register (0x3008)

| Bits | Name | Description |
|------|------|-------------|
| 3:0 | DATA_IN | 4-bit input data |
| 5:4 | SHIFT_AMT | Shift amount (0-3) |
| 6 | DIR_RIGHT | 1 = Right shift, 0 = Left shift |
| 7 | CIRCULAR | 1 = Circular/rotate, 0 = Logical (fill with 0) |
| 31:8 | Reserved | Read as 0 |

### Shift Operations

| DIR | CIRC | Operation | Example (in=0xC, amt=2) |
|-----|------|-----------|------------------------|
| 0 | 0 | Logical Left | 0xC (1100) << 2 = 0x0 (0000) |
| 0 | 1 | Circular Left | 0xC (1100) rotl 2 = 0x3 (0011) |
| 1 | 0 | Logical Right | 0xC (1100) >> 2 = 0x3 (0011) |
| 1 | 1 | Circular Right | 0xC (1100) rotr 2 = 0x3 (0011) |

### Usage Example

```c
#define SHIFTER_BASE 0x3008

// Circular left shift: 0xC (1100) rotate left by 2 = 0x3 (0011)
*(volatile uint8_t*)(SHIFTER_BASE) = (0xC) | (2 << 4) | (0 << 6) | (1 << 7);
uint8_t result = *(volatile uint8_t*)(SHIFTER_BASE) & 0xF;  // 0x3

// Logical right shift: 0x9 (1001) >> 1 = 0x4 (0100)
*(volatile uint8_t*)(SHIFTER_BASE) = (0x9) | (1 << 4) | (1 << 6) | (0 << 7);
result = *(volatile uint8_t*)(SHIFTER_BASE) & 0xF;  // 0x4
```

### Verilog Interface

```verilog
barrel_shifter_4bit shifter_inst (
    .data_in    (data_in),
    .shift_amt  (shift_amt),
    .dir_right  (dir_right),
    .circular   (circular),
    .data_out   (data_out)
);
```

---

## 4. 4-Bit LFSR (PRNG)

**Base Address**: `0x300C`

### Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | LFSR_CTRL | R/W | Control register |
| 0x00 | LFSR_OUT | R | 4-bit LFSR output |

### Control Register (0x300C)

| Bits | Name | Description |
|------|------|-------------|
| 3:0 | SEED | Seed value (when LOAD=1) |
| 8 | LOAD | 1 = Load seed, 0 = Enable LFSR |
| 31:9 | Reserved | Read as 0 |

### Status (Read)

| Bits | Name | Description |
|------|------|-------------|
| 3:0 | LFSR_OUT | Current LFSR value |
| 4 | MAX_REACHED | 1 when LFSR = 0xF (max value) |
| 31:5 | Reserved | Read as 0 |

### Polynomial
**x⁴ + x³ + 1** (taps at bits 3 and 0)
- Feedback = bit[3] ⊕ bit[0]
- Maximum period: 15 cycles (2⁴ - 1)
- Avoids all-zero state (auto-corrects to 0x1)

### Usage Example

```c
#define LFSR_BASE 0x300C

// Load seed 0x5
*(volatile uint16_t*)(LFSR_BASE) = (0x5) | (1 << 8);  // SEED=5, LOAD=1

// Enable LFSR (generate next value each write with LOAD=0)
for (int i = 0; i < 20; i++) {
    *(volatile uint8_t*)(LFSR_BASE) = 0x00;  // LOAD=0, enable
    uint8_t rand = *(volatile uint8_t*)(LFSR_BASE) & 0xF;
    printf("Random: 0x%X\n", rand);
}
```

### Verilog Interface

```verilog
lfsr_4bit lfsr_inst (
    .clk         (clk),
    .rst_n       (rst_n),
    .load_seed   (load_seed),
    .seed        (seed),
    .enable      (enable),
    .lfsr_out    (lfsr_out),
    .max_reached (max_reached)
);
```

---

## 5. Synchronous FIFO

**Base Address**: `0x3010`

### Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | FIFO_DATA | R/W | Push (write) / Pop (read) 32-bit data |
| 0x04 | FIFO_STATUS | R | Status flags |

### Status Register (0x3014)

| Bits | Name | Description |
|------|------|-------------|
| 0 | EMPTY | 1 = FIFO empty |
| 1 | FULL | 1 = FIFO full |
| 16:2 | COUNT | Number of elements in FIFO (0-16) |
| 31:17 | Reserved | Read as 0 |

### Parameters
- **Depth**: 16 entries
- **Width**: 32 bits
- **Latency**: 1 cycle push, 0 cycle pop (combinational read)

### Usage Example

```c
#define FIFO_BASE 0x3010

// Push data
*(volatile uint32_t*)(FIFO_BASE + 0x00) = 0xDEADBEEF;
*(volatile uint32_t*)(FIFO_BASE + 0x00) = 0xCAFEBABE;

// Check status
uint32_t status = *(volatile uint32_t*)(FIFO_BASE + 0x04);
if (!(status & (1 << 1))) {  // Not full
    // Safe to push
}

// Pop data
uint32_t data = *(volatile uint32_t*)(FIFO_BASE + 0x00);

// Check empty
status = *(volatile uint32_t*)(FIFO_BASE + 0x04);
if (!(status & (1 << 0))) {  // Not empty
    // Data valid
}
```

### Verilog Interface

```verilog
sync_fifo #(
    .DATA_WIDTH (32),
    .DEPTH      (16),
    .ADDR_WIDTH (4)
) fifo_inst (
    .clk      (clk),
    .rst_n    (rst_n),
    .push     (push),
    .pop      (pop),
    .data_in  (data_in),
    .data_out (data_out),
    .full     (full),
    .empty    (empty),
    .count    (count)
);
```

---

## 6. Binary-to-BCD Converter

**Base Address**: `0x3014`

### Register Map

| Offset | Name | Access | Description |
|--------|------|--------|-------------|
| 0x00 | BCD_CTRL | R/W | Control register |
| 0x00 | BCD_OUT | R | 16-bit BCD output (4 digits) |

### Control Register (0x3014)

| Bits | Name | Description |
|------|------|-------------|
| 11:0 | BIN_IN | 12-bit binary input (0-4095) |
| 12 | CONVERT | 1 = Start conversion |
| 31:13 | Reserved | Read as 0 |

### Output (Read after DONE)

| Bits | Name | Description |
|------|------|-------------|
| 3:0 | BCD_D0 | Ones digit (0-9) |
| 7:4 | BCD_D1 | Tens digit (0-9) |
| 11:8 | BCD_D2 | Hundreds digit (0-9) |
| 15:12 | BCD_D3 | Thousands digit (0-9) |
| 16 | DONE | Conversion complete |

### Algorithm
**Double-Dabble (Shift-and-Add-3)**
- 12 iterations (1 per input bit)
- Each iteration: add 3 to any BCD digit ≥ 5, then shift left
- Latency: 12 clock cycles

### Usage Example

```c
#define BCD_BASE 0x3014

// Convert 1234 to BCD
*(volatile uint32_t*)(BCD_BASE) = (1234 & 0xFFF) | (1 << 12);  // BIN_IN=1234, CONVERT=1

// Wait for conversion (poll DONE bit)
uint32_t status;
do {
    status = *(volatile uint32_t*)(BCD_BASE);
} while (!(status & (1 << 16)));

// Read BCD digits
uint16_t bcd = status & 0xFFFF;
// bcd = 0x1234 (digits: 1, 2, 3, 4)
uint8_t thousands = (bcd >> 12) & 0xF;  // 1
uint8_t hundreds  = (bcd >> 8) & 0xF;   // 2
uint8_t tens      = (bcd >> 4) & 0xF;   // 3
uint8_t ones      = bcd & 0xF;          // 4
```

### Verilog Interface

```verilog
bin_to_bcd #(
    .BIN_WIDTH  (12),
    .BCD_DIGITS (4)
) bcd_inst (
    .clk        (clk),
    .rst_n      (rst_n),
    .bin_in     (bin_in),
    .convert_en (convert_en),
    .bcd_out    (bcd_out),
    .done       (done)
);
```

---

## Complete MMIO Access Example

```c
#include <stdint.h>

#define UART_BASE     0x2000
#define PERIPH_BASE   0x3000

#define REG32(addr)   (*(volatile uint32_t*)(addr))
#define REG16(addr)   (*(volatile uint16_t*)(addr))
#define REG8(addr)    (*(volatile uint8_t*)(addr))

void peripheral_demo() {
    // UART: Send "OK"
    while (REG32(UART_BASE + 0x08) & 0x1);  // Wait TX ready
    REG32(UART_BASE + 0x00) = 'O';
    while (REG32(UART_BASE + 0x08) & 0x1);
    REG32(UART_BASE + 0x00) = 'K';

    // Mux: Select input 3
    REG32(PERIPH_BASE + 0x00) = 3;

    // ASCII Encode: 0xAB -> "AB"
    REG8(PERIPH_BASE + 0x04) = 0xAB;
    uint16_t ascii = REG16(PERIPH_BASE + 0x05);  // 0x4142

    // Barrel Shifter: Rotate 0xF right by 2
    REG8(PERIPH_BASE + 0x08) = 0xF | (2 << 4) | (1 << 6) | (1 << 7);
    uint8_t shifted = REG8(PERIPH_BASE + 0x08) & 0xF;  // 0xF

    // LFSR: Load seed, generate 5 values
    REG16(PERIPH_BASE + 0x0C) = 0x7 | (1 << 8);  // Seed=7
    for (int i = 0; i < 5; i++) {
        REG8(PERIPH_BASE + 0x0C) = 0;  // Enable
        uint8_t rand = REG8(PERIPH_BASE + 0x0C) & 0xF;
    }

    // FIFO: Push 3 values, pop 2
    REG32(PERIPH_BASE + 0x10) = 0x11111111;
    REG32(PERIPH_BASE + 0x10) = 0x22222222;
    REG32(PERIPH_BASE + 0x10) = 0x33333333;
    uint32_t a = REG32(PERIPH_BASE + 0x10);  // 0x11111111
    uint32_t b = REG32(PERIPH_BASE + 0x10);  // 0x22222222

    // BCD: Convert 255
    REG32(PERIPH_BASE + 0x14) = 255 | (1 << 12);
    while (!(REG32(PERIPH_BASE + 0x14) & (1 << 16)));
    uint16_t bcd = REG32(PERIPH_BASE + 0x14) & 0xFFFF;  // 0x0255
}
```

---

## Address Decoding Logic (in soc_top.v)

```verilog
// UART: 0x2000 - 0x2FFF
assign uart_sel = (addr >= 32'h2000) && (addr < 32'h3000);

// Peripherals: 0x3000 - 0x3FFF
assign periph_sel = (addr >= 32'h3000) && (addr < 32'h4000);

// Peripheral sub-decoding
case (addr[15:0])
    16'h3000: ... // Mux/Demux
    16'h3004: ... // ASCII Enc/Dec
    16'h3008: ... // Barrel Shifter
    16'h300C: ... // LFSR
    16'h3010: ... // FIFO
    16'h3014: ... // BCD Converter
    default:  ...
endcase
```