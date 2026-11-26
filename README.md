# RV32I 5-Stage Pipelined Processor

A 32-bit RISC-V processor implementing the RV32I base integer instruction set as a classic
5-stage pipeline (IF, ID, EX, MEM, WB), written in Verilog. It handles all three kinds of
pipeline hazard in hardware, so programs run correctly with no NOPs inserted by hand:

- **Data hazards:** forwarding from EX/MEM and MEM/WB, plus a write-through register file
- **Load-use hazards:** a one-cycle stall, after which the loaded value is forwarded
- **Control hazards:** predict-not-taken, with the two wrong-path instructions flushed on a
  taken branch, `jal` or `jalr`

This design is the pipelined version of my
[single-cycle RV32I core](https://github.com/guru1946/RISCV32I-SINGLE-CYCLE-CORE) and reuses
its datapath modules.

## Features

- 37 RV32I instructions: register and immediate arithmetic/logic, shifts, `slt`/`sltu`,
  loads and stores (byte, halfword, word; signed and unsigned loads), all six branches,
  `jal`, `jalr`, `lui`, `auipc`. Not implemented: `fence`, `ecall`, `ebreak`, CSRs.
- 5-stage in-order pipeline, one instruction issued per cycle
- Branches and jumps resolved in EX (2-cycle penalty when taken, 0 when not taken)
- Separate instruction and data memories, 256 words (1 KiB) each
- Synchronous, active-high reset (`pc_reset`) of the PC and all four pipeline registers

## Pipeline

```
   IF          IF/ID     ID          ID/EX     EX            EX/MEM     MEM         MEM/WB     WB
 +--------+    +--+   +---------+    +--+   +-----------+    +--+   +----------+    +--+   +--------+
 | PC     |    |  |   | decode  |    |  |   | fwd muxes |    |  |   | data     |    |  |   | wb mux |
 | instr  |--->|  |-->| reg file|--->|  |-->| ALU       |--->|  |-->| memory   |--->|  |-->|   |    |
 | memory |    |  |   | imm gen |    |  |   | branch cmp|    |  |   | result   |    |  |   |   v    |
 | PC + 4 |    +--+   | hazard  |    +--+   | pc_sel    |    +--+   | mux      |    +--+   | reg    |
 +--------+           +---------+           +-----------+           +----------+           | file   |
     ^                                         |    ^                     |                +--------+
     |      next PC on taken branch / jump     |    |  forward result_M   |                     |
     +-----------------------------------------+    +---------------------+                     |
                                                    |  forward rd_data_W                        |
                                                    +-------------------------------------------+
```

| Stage | Modules (instance) |
| --- | --- |
| IF | `RISC_program_counter` (A1), `RISC_pc_sel_mux` (A2), `RISC_instruction_memory` (A3), `RISC_pc_plus4_adder` (A12) |
| IF/ID | `IF_ID_pipeline_register` (P1) |
| ID | `RISC_control_unit` (A4), `RISC_register_file` (A5, read ports), `RISC_imm_generator` (A10), `RISC_hazard_detection` (A19) |
| ID/EX | `ID_EX_pipeline_register` (P2) |
| EX | `RISC_forwarding_unit` (A16), `RISC_forwarding_mux` (A17, A18), `RISC_alu_control_mux` (A6), `RISC_ALU` (A7), `RISC_branch_comparator` (A11), `RISC_target_adder` (A13), `RISC_pc_sel_logic` (A14) |
| EX/MEM | `EX_MEM_pipeline_register` (P3) |
| MEM | `RISC_data_memory` (A8), `RISC_wb_sel_mux` (A15, result for forwarding) |
| MEM/WB | `MEM_WB_pipeline_register` (P4) |
| WB | `RISC_wb_sel_mux` (A9), `RISC_register_file` (A5, write port) |

Every signal in the top module carries the suffix of the stage it belongs to (`_F`, `_D`,
`_E`, `_M`, `_W`). For example, `rd_addr_W` is always the destination register of the
instruction currently in WB.

## Hazard handling

### Forwarding (data hazards)

`RISC_forwarding_unit` compares the source registers of the instruction in EX
(`rs1_addr_E`, `rs2_addr_E`) with the destination registers of the instructions in MEM and WB.
For each operand:

| `forward_A` / `forward_B` | Source | Condition (checked in this order) |
| --- | --- | --- |
| `01` | EX/MEM (`result_M`) | `reg_write_M` and `rd_addr_M != 0` and `rd_addr_M == rs_E` |
| `10` | MEM/WB (`rd_data_W`) | `reg_write_W` and `rd_addr_W != 0` and `rd_addr_W == rs_E` |
| `00` | register file value | otherwise |

- EX/MEM is checked first, so the most recent value wins.
- `result_M` comes from a second `RISC_wb_sel_mux` in the MEM stage, so LUI (immediate),
  JAL/JALR (PC + 4) and ALU instructions all forward the value they will actually write.
  Its load-data input is tied to 0: load data is never forwarded from MEM (see the stall).
- The forwarded values feed the ALU operand mux, the branch comparator **and** the store
  data going into EX/MEM.
- The register file is **write-through**: if WB writes a register in the same cycle that ID
  reads it, the read returns the new value. This covers dependencies three instructions apart.

### Load-use stall

A load's data is only available at the end of MEM, too late for the next instruction's EX
stage. `RISC_hazard_detection` detects this in ID:

```
stall = mem_read_E && rd_addr_E != 0 &&
        (rd_addr_E == rs1_addr_D || rd_addr_E == rs2_addr_D)
```

When `stall` is 1 for one cycle: the PC holds, IF/ID holds, and ID/EX is cleared to a
bubble. On the next cycle the load is in WB and its data is forwarded from MEM/WB.

### Control hazards (flush)

Branches and jumps are resolved in EX. The fetch unit keeps fetching PC + 4
(predict not taken). When `pc_sel_E != 00` (taken branch, `jal` or `jalr`):

- the PC loads the target (from the target adder, or the ALU for `jalr`),
- IF/ID is cleared (its instruction becomes `0x00000000`, which the decoder turns into
  all-zero control signals),
- ID/EX is cleared to a bubble.

ID/EX is cleared when either hazard occurs: `flush(flush | stall)`. In IF/ID, flush has
priority over stall.

### Changes from the single-cycle core

- `RISC_control_unit` no longer computes the next PC; it outputs `branch`, `jal`, `jalr`.
  The decision moved to `RISC_pc_sel_logic` in EX, where `bout` is available for the same
  instruction.
- `RISC_register_file` gained the write-through read path.
- `RISC_program_counter` gained a `stall` input.

## Repository structure

```
rv32i-5-stage-pipeline/
├── rtl/                       Verilog source files (see rtl/README.md)
├── sim/
│   ├── phase1_padded/         every instruction type, NOP-padded (no hazards)
│   ├── forwarding/            back-to-back dependencies, no padding
│   ├── load_use_stall/        every load used by the very next instruction
│   └── final/                 no NOPs anywhere: all hazards at once
│       (each folder: program.s, program.mem, testbench, expected_output.txt)
├── constraints/
│   └── core.xdc               10 ns clock constraint
└── README.md
```

## Test programs

Each folder in `sim/` contains the program in readable assembly (`program.s`), the same
program as machine code (`program.mem`), a self-checking testbench, and the console output of
a passing run (`expected_output.txt`). Every testbench:

- prints one line per clock cycle showing what is in IF, ID, EX and WB (and the forwarding,
  stall and flush signals where relevant),
- stops when the program's final `j .` (`0x0000006F`) reaches ID, then runs 5 more cycles,
- compares all 31 registers and the data-memory words the program writes against expected
  values from a reference model, and prints `PASS` or every mismatch.

| Test | What it checks | Instructions | Cycles | CPI | Stalls | Taken branches/jumps |
| --- | --- | --- | --- | --- | --- | --- |
| `phase1_padded` | all instruction types; 2 NOPs between dependent instructions | 125 | 162 | 1.30 | 0 | 14 |
| `forwarding` | both forwarding paths, priority, `x0`, LUI/AUIPC, store data, branch operands, JALR base | 57 | 81 | 1.42 | 0 | 8 |
| `load_use_stall` | load followed immediately by ALU use, store data, load address, branch, JALR | 50 | 77 | 1.54 | 11 | 4 |
| `final` | every instruction type with **no NOPs**; each taken branch is followed by 2 instructions that must be flushed | 101 | 148 | 1.47 | 7 | 16 |

Instruction counts exclude the final `j .`; cycle counts are those printed by the testbench and
include filling and draining the pipeline. In `final`, the failure counter `x12` must end at 0
(every flush worked) and `x11` at 6 (every not-taken branch fell through).

## Running a simulation

### Icarus Verilog

```bash
cd sim/final
iverilog -g2005 -o sim.vvp ../../rtl/*.v tb_final.v
vvp sim.vvp
```

Run from inside the test folder so the instruction memory finds `program.mem`. Use the matching
testbench in each folder (`tb_pipeline_full.v`, `tb_forwarding.v`, `tb_stall.v`, `tb_final.v`).

### Vivado

1. Add all files in `rtl/` as design sources, and `constraints/core.xdc` as a constraint.
2. Add the `program.mem` of **one** test as a design source (all four use the same file name).
3. Add the matching testbench as a simulation source and set it as the simulation top.
4. Settings > Simulation > Simulation tab: set `xsim.simulate.runtime` to `all`.
5. Run Behavioral Simulation and compare the Tcl Console with `expected_output.txt`.

### Testbench requirements

The testbenches look inside the design, so the top module must keep the instance names `A5`
(register file, array `regs`) and `A8` (data memory, array `data_memory`), and the signal names
used in the trace (`pc_address_F`, `instr_D`, `pc_address_E`, `alu_out_E`, `forward_A_E`,
`forward_B_E`, `stall`, `flush`, `reg_write_W`, `rd_addr_W`, `rd_data_W`).

## Synthesis

The top module has six debug outputs (`debug_pc`, `debug_wb_data`, `debug_reg_write`,
`debug_mem_addr`, `debug_mem_wdata`, `debug_mem_write`) so that synthesis keeps the design.
They need more pins than the Zynq-7010 package has, so synthesize out of context
(Settings > Synthesis > More Options: `-mode out_of_context`).

Results and the comparison with the single-cycle core will be added here.

| Metric | Single-cycle | 5-stage pipeline |
| --- | --- | --- |
| Fmax | | |
| Critical path | | |
| Slice LUTs | | |
| Flip-flops | | |
| CPI (`final` test) | 1.00 | 1.47 |
| Execution time (`final` test) | | |

## Known limitations

- Branches and jumps resolve in EX, so every taken branch or jump costs 2 cycles.
- The hazard unit compares `rs2` even for instructions that have no `rs2` (I-type, loads,
  `jalr`), so it occasionally stalls one cycle unnecessarily. Results are never wrong.
- Word and halfword accesses must be aligned; the data memory ignores the low address bits
  for word accesses.
- No exceptions, interrupts or CSRs.
