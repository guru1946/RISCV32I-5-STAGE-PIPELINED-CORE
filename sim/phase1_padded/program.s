# =====================================================================
# Phase 1 full test for the 5-stage pipeline (NO hazard handling needed)
# Rules followed everywhere:
#   * >= 2 instructions between writing a register and reading it
#   * exactly 2 NOPs after every branch, jal and jalr
# x12 = failure counter (must end at 0)
# =====================================================================

# ---------- 1. Setup: addi, lui ----------
addi x1, x0, 10          # x1 = 10
addi x2, x0, -3          # x2 = -3  (0xFFFFFFFD)
lui  x3, 0x12345         # x3 = 0x12345000
lui  x26, 0x8            # x26 = 0x00008000
addi x4, x0, 4           # x4 = 4   (shift amount)
addi x24, x0, 0x100      # x24 = data base address 0x100
addi x25, x0, -128       # x25 = 0xFFFFFF80 (byte to store)
addi x3, x3, 0x678       # x3 = 0x12345678  (its lui is 5 instructions earlier)
addi x26, x26, 1         # x26 = 0x00008001 (its lui is 5 instructions earlier)
nop
nop

# ---------- 2. R-type (x5..x14), then saved to memory 0x200.. ----------
add  x5,  x1, x2         # 7
sub  x6,  x1, x2         # 13
and  x7,  x1, x2         # 8
or   x8,  x1, x2         # 0xFFFFFFFF
xor  x9,  x1, x2         # 0xFFFFFFF7
slt  x10, x2, x1         # 1   (-3 < 10 signed)
sltu x11, x2, x1         # 0   (0xFFFFFFFD < 10 unsigned? no)
sll  x12, x1, x4         # 160
srl  x13, x2, x4         # 0x0FFFFFFF
sra  x14, x2, x4         # 0xFFFFFFFF
sw   x5,  0x100(x24)     # mem[0x200] = 7
sw   x6,  0x104(x24)
sw   x7,  0x108(x24)
sw   x8,  0x10C(x24)
sw   x9,  0x110(x24)
sw   x10, 0x114(x24)
sw   x11, 0x118(x24)
sw   x12, 0x11C(x24)
sw   x13, 0x120(x24)
sw   x14, 0x124(x24)     # mem[0x224] = 0xFFFFFFFF

# ---------- 3. I-type ALU (x15..x23) ----------
addi  x15, x1, -20       # -10 (0xFFFFFFF6)
andi  x16, x3, 0xFF      # 0x78
ori   x17, x1, 0x700     # 0x70A
xori  x18, x1, -1        # 0xFFFFFFF5 (bitwise NOT of 10)
slti  x19, x2, 0         # 1
sltiu x20, x1, 5         # 0
slli  x21, x1, 3         # 80
srli  x22, x3, 8         # 0x00123456
srai  x23, x2, 1         # -2 (0xFFFFFFFE)

# ---------- 4. Stores and loads (base x24 = 0x100) ----------
sw   x3,  0(x24)         # mem[0x100] = 0x12345678
sw   x0,  4(x24)         # mem[0x104] = 0
sw   x0,  8(x24)         # mem[0x108] = 0
sb   x25, 5(x24)         # byte 0x105 = 0x80   -> mem[0x104] = 0x00008000
sh   x26, 10(x24)        # half 0x10A = 0x8001 -> mem[0x108] = 0x80010000
lw   x5,  0(x24)         # 0x12345678
lb   x6,  5(x24)         # 0xFFFFFF80 (sign-extended)
lbu  x7,  5(x24)         # 0x00000080
lh   x8,  10(x24)        # 0xFFFF8001 (sign-extended)
lhu  x9,  10(x24)        # 0x00008001
lw   x10, 4(x24)         # 0x00008000
lw   x26, 8(x24)         # 0x80010000

# ---------- 5. Branches: 6 taken, 6 not taken ----------
# taken branch must SKIP the "addi x12" after its 2 NOPs
# not-taken branch must FALL THROUGH and increment x11
addi x11, x0, 0          # x11 = not-taken counter (expect 6)
addi x12, x0, 0          # x12 = failure counter   (expect 0)
nop
nop
beq  x1, x1, t1          # taken (10 == 10)
nop
nop
addi x12, x12, 1
t1:
bne  x1, x2, t2          # taken
nop
nop
addi x12, x12, 1
t2:
blt  x2, x1, t3          # taken (-3 < 10 signed)
nop
nop
addi x12, x12, 1
t3:
bge  x1, x2, t4          # taken (10 >= -3 signed)
nop
nop
addi x12, x12, 1
t4:
bltu x1, x2, t5          # taken (10 < 0xFFFFFFFD unsigned)
nop
nop
addi x12, x12, 1
t5:
bgeu x2, x1, t6          # taken (0xFFFFFFFD >= 10 unsigned)
nop
nop
addi x12, x12, 1
t6:
beq  x1, x2, fail        # not taken
nop
nop
addi x11, x11, 1
bne  x1, x1, fail        # not taken
nop
nop
addi x11, x11, 1
blt  x1, x2, fail        # not taken (10 < -3 false)
nop
nop
addi x11, x11, 1
bge  x2, x1, fail        # not taken (-3 >= 10 false)
nop
nop
addi x11, x11, 1
bltu x2, x1, fail        # not taken (unsigned)
nop
nop
addi x11, x11, 1
bgeu x1, x2, fail        # not taken (unsigned)
nop
nop
addi x11, x11, 1

# ---------- 6. Backward-branch loop: x13 counts to 5 ----------
addi x13, x0, 0
addi x14, x0, 5
nop
nop
loop:
addi x13, x13, 1
nop
nop
bne  x13, x14, loop
nop
nop

# ---------- 7. JAL call + JALR return ----------
jal  x27, func           # x27 = return address, func sets x28 = 77
nop
nop

# ---------- 8. AUIPC + JALR with offset ----------
auipc x29, 0             # x29 = address of this instruction
nop
nop
jalr x30, 28(x29)        # jump to x29 + 28, x30 = return address
nop
nop
addi x12, x12, 1         # (x29+24) must be skipped
auipc x31, 1             # (x29+28) x31 = this address + 0x1000
j    halt
nop
nop

fail:
addi x12, x12, 100       # only reached if a branch went the wrong way
halt:
j    halt                # end of program (testbench stops here)
nop
nop

func:
addi x28, x0, 77         # x28 = 77
nop
nop
jalr x0, 0(x27)          # return
nop
nop
