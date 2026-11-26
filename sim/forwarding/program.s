# ==================================================================
# Phase 2 forwarding test - NO padding between dependent instructions
# Rules still followed (not fixed until Phase 3/4):
#   * 1 instruction between a load and the instruction that uses it
#   * 2 NOPs after every branch / jal / jalr
# x31 = failure counter (must end at 0)
# ==================================================================

# 1. Basic: distance 1 (EX/MEM) and distance 2 (MEM/WB)
addi x1, x0, 5          # x1 = 5
add  x2, x1, x1         # x1 from EX/MEM              -> x2 = 10
sub  x3, x1, x2         # x1 from MEM/WB, x2 from EX/MEM -> x3 = -5

# 2. Priority: newest value must win
addi x4, x0, 1          # x4 = 1
addi x4, x4, 1          # x4 = 2
addi x4, x4, 1          # x4 = 3  (MEM has 2, WB has 1 -> must take 2)

# 3. x0 must never be forwarded
addi x0, x1, 7          # "writes" 7 to x0 (ignored)
add  x5, x0, x0         # x5 = 0, not 14

# 4. LUI forwarding (value is the immediate, not the ALU output)
lui  x6, 0x12345        # x6 = 0x12345000
addi x6, x6, 0x678      # x6 from EX/MEM (result_M) -> 0x12345678

# 5. AUIPC forwarding
auipc x7, 0             # x7 = address of this instruction (0x28)
addi  x7, x7, 4         # x7 = 0x2c

# 6. Store data forwarding + store address forwarding
addi x8, x0, 0x100      # x8 = 0x100 (base address)
addi x9, x0, 77         # x9 = 77
sw   x9, 0(x8)          # data x9 from EX/MEM, address x8 from MEM/WB
addi x10, x0, -1        # x10 = 0xFFFFFFFF
sw   x10, 4(x8)         # data from EX/MEM

# 7. Load then use 2 instructions later (MEM/WB forwards load data)
lw   x11, 0(x8)         # x11 = 77
nop                     # required gap (load-use stall comes in Phase 3)
addi x12, x11, 3        # x11 from MEM/WB -> 80
lw   x13, 4(x8)         # x13 = 0xFFFFFFFF
nop
sw   x13, 8(x8)         # store data from MEM/WB -> mem[0x108] = 0xFFFFFFFF

# 8. Branch comparator forwarding
addi x31, x0, 0         # failure counter
addi x14, x0, 9
bne  x14, x0, b_ok      # x14 from EX/MEM: must be TAKEN (9 != 0)
nop
nop
addi x31, x31, 1        # skipped if correct
b_ok:
addi x15, x0, 4
addi x16, x0, 4
beq  x15, x16, b_ok2    # x15 from MEM/WB, x16 from EX/MEM: TAKEN
nop
nop
addi x31, x31, 1
b_ok2:

# 9. Loop with forwarded counter
addi x17, x0, 0
addi x18, x0, 6
loop:
addi x17, x17, 1
bne  x17, x18, loop     # x17 from EX/MEM every iteration
nop
nop

# 10. JALR base register from EX/MEM
auipc x19, 0            # x19 = this address
addi  x19, x19, 24      # x19 = jalr target (6 instructions ahead)
jalr  x20, 0(x19)       # base from EX/MEM; x20 = return address
nop
nop
addi  x31, x31, 1       # skipped if JALR used the forwarded base
addi  x21, x0, 55       # jalr target: x21 = 55
add   x22, x21, x20     # x21 from EX/MEM, x20 (jalr result) from MEM/WB

# 11. Long dependency chain
addi x23, x0, 1
add  x23, x23, x23      # 2
add  x23, x23, x23      # 4
add  x23, x23, x23      # 8
add  x23, x23, x23      # 16
slli x24, x23, 2        # 64
or   x25, x24, x23      # 80

halt:
j halt
nop
nop
