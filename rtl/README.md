# RTL source files

Top module: `pipelined_main_module.v`. All other modules are instantiated inside it.

| File | Stage | Function |
| --- | --- | --- |
| `pipelined_main_module.v` | top | connects all stages, pipeline registers and hazard logic; six debug outputs |
| `RISC_program_counter.v` | IF | 32-bit PC; synchronous reset; holds when `stall` = 1 |
| `RISC_pc_sel_mux.v` | IF | next PC: PC + 4, branch/JAL target, or JALR target (bit 0 cleared) |
| `RISC_instruction_memory.v` | IF | 256-word ROM loaded from `program.mem` |
| `RISC_pc_plus4_adder.v` | IF | PC + 4 |
| `IF_ID_pipeline_register.v` | IF/ID | instruction, PC, PC + 4; `stall` holds, `flush` clears |
| `RISC_control_unit.v` | ID | main decoder + ALU control; outputs `branch`, `jal`, `jalr` |
| `RISC_main_decoder.v` | ID | opcode to control signals (inside the control unit) |
| `RISC_alu_op_control.v` | ID | ALU operation from `alu_op`, funct3, funct7[5] (inside the control unit) |
| `RISC_register_file.v` | ID / WB | 32 x 32-bit, 2 read ports, 1 write port, `x0` = 0, write-through |
| `RISC_imm_generator.v` | ID | I, S, B, U and J immediates |
| `RISC_hazard_detection.v` | ID | load-use `stall` and branch/jump `flush` |
| `ID_EX_pipeline_register.v` | ID/EX | all control and data for EX/MEM/WB; `flush` inserts a bubble |
| `RISC_forwarding_unit.v` | EX | selects the source of each ALU operand (register, EX/MEM, MEM/WB) |
| `RISC_forwarding_mux.v` | EX | 3-input operand mux (instantiated twice) |
| `RISC_alu_control_mux.v` | EX | ALU operands: rs1 or PC, rs2 or immediate |
| `RISC_ALU.v` | EX | 10 operations: ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND |
| `RISC_branch_comparator.v` | EX | branch condition selected by funct3 |
| `RISC_target_adder.v` | EX | PC + immediate (branch and JAL target) |
| `RISC_pc_sel_logic.v` | EX | next-PC select from `branch`, `jal`, `jalr` and `bout` |
| `EX_MEM_pipeline_register.v` | EX/MEM | ALU result, store data, immediate, PC + 4, control |
| `RISC_data_memory.v` | MEM | 1 KiB, byte addressable, little endian; byte/half/word loads and stores |
| `RISC_wb_sel_mux.v` | MEM, WB | result select: ALU, memory data, PC + 4 or immediate (used twice) |
| `MEM_WB_pipeline_register.v` | MEM/WB | values needed for write-back |
