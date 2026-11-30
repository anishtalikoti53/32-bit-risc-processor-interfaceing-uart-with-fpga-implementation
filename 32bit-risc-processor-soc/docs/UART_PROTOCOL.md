# UART Protocol Specification

## Overview
The SoC includes a full-duplex UART subsystem operating at **115,200 bps** with 8 data bits, no parity, and 1 stop bit (8N1 format).

## Frame Format

```
┌─────┬───────────┬─────┐
│ Start │  Data (8) │ Stop │
│  (0)  │  LSB→MSB  │ (1)  │
└─────┴───────────┴─────┘
  1 bit   8 bits    1 bit  = 10 bits/frame
```

**Bit Rate**: 115,200 bits/second
**Bit Period**: ~8.68 µs
**Frame Time**: ~86.8 µs
**Byte Rate**: ~11,520 bytes/second

## Memory-Mapped Registers

| Address | Name | Access | Description |
|---------|------|--------|-------------|
| 0x2000 | UART_TX_DATA | W | Write 8-bit data to transmit |
| 0x2004 | UART_RX_DATA | R | Read 8-bit received data |
| 0x2008 | UART_STATUS | R | Status flags |

### UART_STATUS Register (0x2008)

| Bit | Name | Description |
|-----|------|-------------|
| 0 | TX_BUSY | 1 = Transmitter busy, 0 = Ready for new data |
| 1 | RX_READY | 1 = New byte received, 0 = No new data |
| 31:2 | Reserved | Read as 0 |

## Transmitter Operation

1. **Check Status**: Read UART_STATUS (0x2008), verify TX_BUSY = 0
2. **Write Data**: Write 8-bit value to UART_TX_DATA (0x2000)
3. **Hardware Action**: 
   - TX_BUSY goes high
   - Start bit (0) transmitted
   - 8 data bits transmitted LSB first
   - Stop bit (1) transmitted
   - TX_BUSY goes low
   - TX_DONE pulse generated (1 cycle)

## Receiver Operation

1. **Idle**: Line held high (1)
2. **Start Detection**: Falling edge (1→0) detected
3. **Oversampling**: 16× clock samples each bit
4. **Mid-bit Sampling**: Sample at 8th oversample clock
5. **Data Collection**: 8 bits shifted in LSB first
6. **Stop Bit Check**: Verify stop bit = 1
7. **Data Ready**: RX_READY goes high, data in UART_RX_DATA (0x2004)
8. **Clear**: RX_READY clears on next read or new start bit

## Software Example (C)

```c
#define UART_TX_DATA  (*(volatile uint32_t*)0x2000)
#define UART_RX_DATA  (*(volatile uint32_t*)0x2004)
#define UART_STATUS   (*(volatile uint32_t*)0x2008)

#define UART_TX_BUSY  (1 << 0)
#define UART_RX_READY (1 << 1)

// Blocking transmit
void uart_putc(char c) {
    while (UART_STATUS & UART_TX_BUSY);  // Wait for ready
    UART_TX_DATA = c & 0xFF;             // Write byte
}

// Blocking receive
char uart_getc(void) {
    while (!(UART_STATUS & UART_RX_READY));  // Wait for data
    return UART_RX_DATA & 0xFF;              // Read byte
}

// Non-blocking receive
int uart_try_getc(char *c) {
    if (UART_STATUS & UART_RX_READY) {
        *c = UART_RX_DATA & 0xFF;
        return 1;
    }
    return 0;
}

// Print string
void uart_puts(const char *s) {
    while (*s) uart_putc(*s++);
}

// Print hex byte
void uart_puthex(uint8_t val) {
    const char *hex = "0123456789ABCDEF";
    uart_putc(hex[val >> 4]);
    uart_putc(hex[val & 0xF]);
}
```

## Hardware Testing

### Loopback Test
Connect TX to RX (short pins or use loopback in testbench):
```bash
# Expected: TX byte = RX byte for all test patterns
Test patterns: 0x00, 0x55, 0xAA, 0xFF, "Hello"
```

### Host PC Communication
1. Connect FPGA UART to USB-UART bridge (FTDI, CP2102, CH340)
2. Configure terminal: **115200 bps, 8N1, no flow control**
3. Use: PuTTY, minicom, screen, or Python pyserial

```python
# Python example
import serial
ser = serial.Serial('/dev/ttyUSB0', 115200, timeout=1)
ser.write(b'Hello FPGA\n')
response = ser.read(100)
print(response.decode())
```

## Timing Diagram

```
TX Line:  ──────┐   ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐ ┌─┐
              │ S │D0│D1│D2│D3│D4│D5│D6│D7│ P │
Idle ─────────┘   └─┘ └─┘ └─┘ └─┘ └─┘ └─┘ └─┘ └─┘ └─┘─────
      Start     Data (LSB→MSB)      Parity/Stop   Idle

RX Sampling (16× oversample):
┌────┬────┬────┬────┬────┬────┬────┬────┬────┬────┬────┐
│ S0 │ S1 │ S2 │ S3 │ S4 │ S5 │ S6 │ S7 │ S8 │ S9 │...
└────┴────┴────┴────┴────┴────┴────┴────┴────┴────┴────┘
                              ↑ Sample here (mid-bit)
```

## Error Handling

| Error | Detection | Action |
|-------|-----------|--------|
| Framing Error | Stop bit ≠ 1 | Discard byte, flag in status (future) |
| Overrun | New byte before read | Overwrite RX_DATA (future: flag) |
| Break Condition | Line held low > 1 frame | Detect as 0x00 with framing error |

## Baud Rate Accuracy

| Target | Actual | Error |
|--------|--------|-------|
| 115,200 | 115,200 | 0% (exact with 25 MHz clock) |

**Clock**: 25 MHz system clock
**Divisor**: 25,000,000 / (115,200 × 16) = 13.56 → 14 (rounded)
**Actual Baud**: 25,000,000 / (14 × 16) = 111,607 bps (-3.1% error)

*Note: For better accuracy, use 24.576 MHz or 48 MHz clock, or implement fractional baud generator.*

## Integration with SoC

The UART is memory-mapped at `0x2000-0x200F`:
- Processor core accesses via standard load/store instructions
- No special instructions needed
- Interrupt support can be added by connecting `rx_done`/`tx_done` to interrupt controller