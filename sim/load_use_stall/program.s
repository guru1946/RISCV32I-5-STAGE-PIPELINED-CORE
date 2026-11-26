# ==================================================================
# Phase 3 load-use stall test - NO gap after any load
# Rule still followed (fixed in Phase 4): 2 NOPs after branch/jal/jalr
# x31 = failure counter (must end at 0)
# ==================================================================

# --- setup: put some values in memory ---
addi x8, x0, 0x100      # x8 = base address 0x100
addi x1, x0, 77
sw   x1, 0(x8)          # mem[0x100] = 77
addi x1, x0, 0x104
sw   x1, 4(x8)          # mem[0x104] = 0x104 (an address, for pointer chasing)
addi x1, x0, -5
sw   x1, 8(x8)          # mem[0x108] = -5
addi x31, x0, 0         # failure counter

# 1. Load then ALU use (rs1 and rs2)
lw   x2, 0(x8)          # x2 = 77
add  x3, x2, x2         # STALL, then x2 from MEM/WB -> 154

# 2. Load then dependent addi (would be wrong if executed twice)
lw   x4, 0(x8)          # x4 = 77
addi x4, x4, 1          # STALL -> 78

# 3. Load then use as rs2 only
lw   x5, 8(x8)          # x5 = -5
sub  x6, x0, x5         # STALL, x5 is rs2 -> 5

# 4. Load then store of the loaded value (store data = rs2)
lw   x7, 0(x8)          # x7 = 77
sw   x7, 12(x8)         # STALL -> mem[0x10C] = 77

# 5. Load then load using it as the address (pointer chasing)
lw   x9, 4(x8)          # x9 = 0x104
lw   x10, 0(x9)         # STALL, address from x9 -> x10 = mem[0x104] = 0x104
lw   x11, -4(x10)       # STALL again -> x11 = mem[0x100] = 77

# 6. Load then branch on the loaded value
lw   x12, 8(x8)         # x12 = -5
blt  x12, x0, br_ok     # STALL, then must be TAKEN (-5 < 0)
nop
nop
addi x31, x31, 1        # skipped if correct
br_ok:

# 7. Load then use two instructions later (no stall, MEM/WB forwarding)
lw   x13, 0(x8)         # 77
addi x14, x0, 1
add  x15, x13, x14      # no stall -> 78

# 8. lw into x0 must NOT stall (and x0 stays 0)
lw   x0, 0(x8)
add  x16, x0, x0        # x16 = 0

# 9. Load whose result is NOT used next (no stall)
lw   x17, 0(x8)
addi x18, x0, 9         # independent

# 10. Load then JALR using the loaded value as the base
auipc x19, 0            # x19 = this address
addi  x19, x19, 32      # x19 = jalr target (8 instructions ahead)
sw    x19, 16(x8)       # mem[0x110] = target
lw    x20, 16(x8)       # x20 = target
jalr  x21, 0(x20)       # STALL, base from MEM/WB
nop
nop
addi  x31, x31, 1       # skipped if correct
addi  x22, x0, 33       # jalr target

# 11. Loop: load-use inside a loop body
addi x23, x0, 0         # sum
addi x24, x0, 3         # counter
loop:
lw   x25, 0(x8)         # 77
add  x23, x23, x25      # STALL every iteration
addi x24, x24, -1
bne  x24, x0, loop
nop
nop
# x23 = 3 * 77 = 231

halt:
j halt
nop
nop
