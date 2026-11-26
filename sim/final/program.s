# =====================================================================
# FINAL TEST - 5-stage pipeline with forwarding, stall and flush
# NO NOPs anywhere. Every taken branch / jal / jalr is followed by
# TWO instructions that must be flushed (they add to x12).
# x12 = failure counter (must end at 0)
# x11 = not-taken branch counter (must end at 6)
# =====================================================================

# ---------- 1. Setup (back-to-back dependencies -> forwarding) ----------
addi x1, x0, 10          # 10
addi x2, x0, -3          # -3
lui  x3, 0x12345
addi x3, x3, 0x678       # 0x12345678 (LUI forwarded from EX/MEM)
addi x4, x0, 4
addi x24, x0, 0x100      # data base
addi x25, x0, -128       # 0xFFFFFF80
lui  x26, 0x8
addi x26, x26, 1         # 0x00008001
addi x12, x0, 0          # failure counter
addi x11, x0, 0          # not-taken counter

# ---------- 2. All R-type, results stored straight away ----------
add  x5,  x1, x2         # 7
sw   x5,  0x100(x24)     # store data forwarded from EX/MEM
sub  x6,  x1, x2         # 13
sw   x6,  0x104(x24)
and  x7,  x1, x2         # 8
sw   x7,  0x108(x24)
or   x8,  x1, x2         # 0xFFFFFFFF
sw   x8,  0x10C(x24)
xor  x9,  x1, x2         # 0xFFFFFFF7
sw   x9,  0x110(x24)
slt  x10, x2, x1         # 1
sw   x10, 0x114(x24)
sltu x13, x2, x1         # 0
sw   x13, 0x118(x24)
sll  x14, x1, x4         # 160
sw   x14, 0x11C(x24)
srl  x15, x2, x4         # 0x0FFFFFFF
sw   x15, 0x120(x24)
sra  x16, x2, x4         # 0xFFFFFFFF
sw   x16, 0x124(x24)

# ---------- 3. I-type ALU ----------
addi  x15, x1, -20       # -10
andi  x16, x3, 0xFF      # 0x78
ori   x17, x1, 0x700     # 0x70A
xori  x18, x1, -1        # 0xFFFFFFF5
slti  x19, x2, 0         # 1
sltiu x20, x1, 5         # 0
slli  x21, x1, 3         # 80
srli  x22, x3, 8         # 0x00123456
srai  x23, x2, 1         # -2

# ---------- 4. Stores and loads, every load used immediately (stall) ----------
sw   x3,  0(x24)         # mem[0x100] = 0x12345678
sw   x0,  4(x24)
sw   x0,  8(x24)
sb   x25, 5(x24)         # mem[0x104] = 0x00008000
sh   x26, 10(x24)        # mem[0x108] = 0x80010000
lw   x5,  0(x24)
addi x5,  x5, 1          # STALL -> 0x12345679
lb   x6,  5(x24)
add  x6,  x6, x0         # STALL -> 0xFFFFFF80
lbu  x7,  5(x24)
sub  x7,  x0, x7         # STALL (rs2) -> 0xFFFFFF80
lh   x8,  10(x24)        # 0xFFFF8001
lhu  x9,  10(x24)        # 0x00008001 (no stall: x8 not used)
add  x10, x8, x9         # x9 from MEM/WB after stall... -> 0x00000002
lw   x27, 4(x24)         # 0x00008000
sw   x27, 12(x24)        # STALL, store data -> mem[0x10C] = 0x8000
addi x28, x24, 4         # 0x104
sw   x28, 16(x24)        # mem[0x110] = 0x104
lw   x29, 16(x24)        # 0x104
lw   x30, 0(x29)         # STALL, pointer -> mem[0x104] = 0x8000

# ---------- 5. Taken branches: each followed by 2 instructions to flush ----------
beq  x1, x1, t1          # taken
addi x12, x12, 1         # must be flushed (was in ID)
addi x12, x12, 1         # must be flushed (was in IF)
t1:
bne  x1, x2, t2
addi x12, x12, 1
addi x12, x12, 1
t2:
blt  x2, x1, t3
addi x12, x12, 1
addi x12, x12, 1
t3:
bge  x1, x2, t4
addi x12, x12, 1
addi x12, x12, 1
t4:
bltu x1, x2, t5
addi x12, x12, 1
addi x12, x12, 1
t5:
bgeu x2, x1, t6
addi x12, x12, 1
addi x12, x12, 1
t6:

# ---------- 6. Not-taken branches: next instruction MUST execute ----------
beq  x1, x2, fail
addi x11, x11, 1
bne  x1, x1, fail
addi x11, x11, 1
blt  x1, x2, fail
addi x11, x11, 1
bge  x2, x1, fail
addi x11, x11, 1
bltu x2, x1, fail
addi x11, x11, 1
bgeu x1, x2, fail
addi x11, x11, 1

# ---------- 7. Branch on a just-loaded value (stall + forward + flush) ----------
lw   x13, 8(x24)         # 0x80010000 (negative)
blt  x13, x0, t7         # STALL, then taken
addi x12, x12, 1
addi x12, x12, 1
t7:

# ---------- 8. Loop: counter forwarded into branch every iteration ----------
addi x13, x0, 0
addi x14, x0, 5
loop:
addi x13, x13, 1
bne  x13, x14, loop      # taken 4 times (each flushes 2), falls through once

# ---------- 9. JAL call + JALR return ----------
jal  x27, func           # x27 = return address; func sets x28 = 77
addi x28, x28, 1         # runs AFTER the return (x28 forwarded) -> 78
j    after_call
addi x12, x12, 1         # must be flushed (after j)
addi x12, x12, 1         # must be flushed
after_call:

# ---------- 10. AUIPC + JALR with offset ----------
auipc x29, 0
jalr x30, 20(x29)        # jump to x29+20, base forwarded from EX/MEM
addi x12, x12, 1         # flushed
addi x12, x12, 1         # flushed
addi x12, x12, 1         # (x29+16) jumped over
auipc x31, 1             # (x29+20) x31 = this address + 0x1000
j    halt
addi x12, x12, 1         # flushed
addi x12, x12, 1         # flushed

fail:
addi x12, x12, 100
halt:
j    halt

func:
addi x28, x0, 77
jalr x0, 0(x27)          # return (flushes the 2 instructions after it)
addi x12, x12, 1
addi x12, x12, 1
