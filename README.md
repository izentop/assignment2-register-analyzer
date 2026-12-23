# Assignment 2: Register and Memory Operations Analyzer

## A. Project Overview

A small NASM x86-64 program that shows how registers of different sizes are related, how memory is addressed, how arithmetic changes the processor flags, and how bitwise operations work. There is no input or console output: correctness is verified by inspecting registers, flags and memory in the SASM debugger.

Implemented: register experiment with `RAX`, six addressing modes, four flag experiments (ZF, CF, SF, OF), and `AND`, `OR`, `XOR`, `NOT`.

## B. Register Organization

### Development environment

| Component | Value |
|---|---|
| Operating system | Linux 6.12 |
| CPU architecture | x86-64 |
| IDE | SASM 3.15 |
| Execution mode | x64 |
| Assembler | NASM 2.16.03 |
| Debugger | GDB 18.1 |

### General-purpose registers

`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI` and `R8`-`R15` hold values and addresses during calculations. Each 64-bit register has smaller parts:

| 64-bit | 32-bit | 16-bit | 8-bit high | 8-bit low |
|---|---|---|---|---|
| `RAX` | `EAX` | `AX` | `AH` | `AL` |
| `RBX` | `EBX` | `BX` | `BH` | `BL` |
| `RCX` | `ECX` | `CX` | `CH` | `CL` |
| `RDX` | `EDX` | `DX` | `DH` | `DL` |

### Register experiment

| Step | Instruction | `RAX` after the step |
|---|---|---|
| 1 | `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` |
| 2 | `mov al, 0x55` | `0x123456789ABCDE55` |
| 3 | `mov ax, 0x1122` | `0x123456789ABC1122` |
| 4 | `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |

Writing to `AL` or `AX` changes only that part of `RAX`. Writing to `EAX` also clears the upper 32 bits of `RAX`. This is a rule of x86-64: every write to a 32-bit register is extended with zeros to 64 bits.

![RAX before](docs/screenshots/rax_before.png)

*Fig. 1. After step 1. `RAX` holds the full value. The copies show its parts: `AL = 0xF0`, `AH = 0xDE`, `AX = 0xDEF0`, `EAX = 0x9ABCDEF0`.*

![RAX after AL](docs/screenshots/rax_after_al.png)

*Fig. 2. After `mov al, 0x55`. Only the lowest byte changed.*

![RAX after AX](docs/screenshots/rax_after_ax.png)

*Fig. 3. After `mov ax, 0x1122`. Only the lowest 16 bits changed.*

![RAX after EAX](docs/screenshots/rax_after_eax.png)

*Fig. 4. After `mov eax, 0xAABBCCDD`. The upper 32 bits became zero.*

### Special-purpose registers

| Register | Purpose |
|---|---|
| `RIP` | Instruction pointer: address of the next instruction |
| `RFLAGS` | Processor flags (ZF, CF, SF, OF, ...) |
| `RSP` | Stack pointer: top of the stack |
| `RBP` | Base pointer: base of the current stack frame |
| `CS`, `DS`, `SS`, `ES` | Segment registers (code, data, stack, extra); not modified in this program |

`RAX`, `RBX`, `RCX`, `RDX`, `RSI`, `RDI` and `R8`-`R15` are used for calculations. The registers in the table above have special roles.

`RIP` grows by the length of each instruction after it is executed, so it always points to the next one.

## C. Addressing Modes

| Mode | Instruction | Result |
|---|---|---|
| Register | `mov rax, rbx` | source `RBX`, destination `RAX` |
| Immediate | `mov rcx, 100` | source is the constant 100 |
| Direct | `mov rax, [numbers]` | 10 |
| Register indirect | `lea rbx, [numbers]`, `mov rax, [rbx]` | 10 |
| Based-indexed | `mov rax, [rbx + rcx*8]` (`RCX = 2`) | 30 |
| Displacement | `mov rax, [rbx + 8]`, `mov rax, [rbx + 16]` | 20, 30 |
| Index with scale | `mov rax, [rbx + rcx*8]` (`RCX = 4`) | 50 |
| Base + index + displacement | `mov rax, [rbx + rcx*8 + 8]` (`RCX = 2`) | 40 |

A register operand reads a value from the CPU. An immediate operand is a constant stored inside the instruction.

**Effective address:** `address = base + index * scale + displacement`. Here `base` is `RBX` (the array address), `index` is `RCX`, and `displacement` is a fixed offset. Each element is a 64-bit number (8 bytes), so the scale is 8. For example, `numbers[2]` is at `numbers + 2*8`.

## D. Processor Flags

| Flag | Meaning |
|---|---|
| ZF | Result is zero |
| CF | Unsigned carry or borrow |
| SF | Copy of the top bit of the result |
| OF | Signed overflow |

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| `25 - 25` | `0` | 1 | 0 | 0 | 0 |
| `3 - 5` (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |
| `127 + 1` (8-bit) | `0x80` | 0 | 0 | 1 | 1 |

- **ZF:** the result is 0, so ZF = 1.
- **CF:** 3 is smaller than 5, so unsigned subtraction needs a borrow. CF = 1.
- **SF:** `0xFFFE` starts with the bit 1, so SF = 1.
- **OF:** 127 is the biggest signed 8-bit number. Adding 1 gives `0x80`, which is -128 as a signed number. The sign flipped, so OF = 1. CF stays 0 because 128 fits in 8 bits as an unsigned number.

**Carry vs overflow:** CF is about unsigned numbers, OF is about signed numbers. Each flag checks a different property of the result, so different operations give different flags.

After each operation the flags are saved to memory with `pushfq` / `pop`. Breakpoints are placed on the `pushfq` lines, so the flags are read before anything changes them. In the saved value, CF is bit 0, ZF is bit 6, SF is bit 7 and OF is bit 11.

| Variable | Saved `RFLAGS` | Set flags |
|---|---|---|
| `flags_zero` | `0x246` | ZF |
| `flags_borrow` | `0x293` | CF, SF |
| `flags_overflow` | `0xA92` | SF, OF |

## E. Bitwise Operations

| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | `0x3C` = `0011 1100` | `0x0F` = `0000 1111` | `0x0C` = `0000 1100` |
| OR | `0x3C` = `0011 1100` | `0x0F` = `0000 1111` | `0x3F` = `0011 1111` |
| XOR | `0x3C` = `0011 1100` | `0x0F` = `0000 1111` | `0x33` = `0011 0011` |
| NOT | `0x3C` = `0011 1100` | - | `0xC3` = `1100 0011` |

- **AND:** result bit is 1 only if both bits are 1.
- **OR:** result bit is 1 if at least one bit is 1.
- **XOR:** result bit is 1 if the bits are different.
- **NOT:** flips every bit. It does not change the flags.

All results are stored in `and_result`, `or_result`, `xor_result` and `not_result`.

### Verification

![Program exit](docs/screenshots/exit.png)

*Fig. 5. Debugger state at program exit: registers, and memory with the addressing results (10, 10, 30, 20, 30, 50, 40), the saved flags (`0x246`, `0x293`, `0xA92`) and the bitwise results (`0x0C`, `0x3F`, `0x33`, `0xC3`).*

## F. Instructions to Compile and Run

1. Open SASM, go to Settings, choose assembler **NASM** and mode **x64**.
2. Open `src/register_analyzer.asm`.
3. Build and run (**Build -> Build & Run**); no output is expected.
4. To inspect: set breakpoints (on the `pushfq` lines for flags), start debugging, step through the code, and open **Debug -> Show registers** and **Show memory**.

## G. Reflection

In this assignment I learned that a 64-bit register is made of smaller parts, and that writing to a part can affect the whole register. Changing `AL` or `AX` leaves the rest of `RAX` untouched, but writing to `EAX` clears the upper 32 bits. Addressing modes showed me how the CPU reaches data in memory: the formula `base + index * scale + displacement` lets me walk through an array, and the scale is 8 because each 64-bit number takes 8 bytes. Flags are important because they remember what happened in the last operation, so the program can react to a zero result, a borrow or an overflow. Bitwise operations work on single bits, so they are useful for masks and for checking or flipping parts of a value.

The main challenge was inspecting results in SASM. It shows only full 64-bit registers, so I copied `AL`, `AH`, `AX` and `EAX` into other registers to see them. Flags were also tricky because the next instruction changes them, so I put breakpoints right after each operation and saved `RFLAGS` with `pushfq`.
