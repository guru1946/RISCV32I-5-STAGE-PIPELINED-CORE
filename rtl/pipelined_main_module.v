`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 11:14:11
// Design Name: 
// Module Name: pipelined_main_module
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module pipelined_main_module(
    input  wire        pc_reset,
    input  wire        clk,
    // debug outputs: only so that synthesis keeps the design (no outputs -> whole design is optimised away)
    output wire [31:0] debug_pc,          // IF : address being fetched
    output wire [31:0] debug_wb_data,     // WB : value being written to a register
    output wire        debug_reg_write,   // WB : register write enable
    output wire [31:0] debug_mem_addr,    // MEM: data-memory address
    output wire [31:0] debug_mem_wdata,   // MEM: data being stored
    output wire        debug_mem_write    // MEM: data-memory write enable
    );
    //WIRE DECLARATIONS
    // IF
    wire [31:0] pc_next, pc_address_F, pc_plus4_F, instr_F;
 
    // ID
    wire [31:0] instr_D, pc_address_D, pc_plus4_D;
    wire [31:0] rs1_data_D, rs2_data_D, immediate_D;
    wire [4:0]  rs1_addr_D, rs2_addr_D, rd_addr_D;
    wire [2:0]  funct_3_D, imm_sel_D;
    wire        reg_write_D, alu_src_a_D, alu_src_b_D, mem_write_D, mem_read_D, mem_unsigned_D;
    wire        branch_D, jal_D, jalr_D;
    wire [1:0]  wb_sel_D, mem_size_D;
    wire [3:0]  alu_ctrl_D;
    wire stall, flush;
 
    // EX
    wire [31:0] rs1_data_E, rs2_data_E, immediate_E, pc_address_E, pc_plus4_E;
    wire [31:0] op1_E, op2_E, alu_out_E, pc_target_E;
    wire [4:0]  rs1_addr_E, rs2_addr_E, rd_addr_E;
    wire [2:0]  funct_3_E, imm_sel_E;
    wire        reg_write_E, alu_src_a_E, alu_src_b_E, mem_write_E, mem_read_E, mem_unsigned_E;
    wire        branch_E, jal_E, jalr_E, bout_E;
    wire [1:0]  wb_sel_E, mem_size_E;
    wire [3:0]  alu_ctrl_E;
    wire  [1:0]  pc_sel_E;
    wire [1:0] forward_A_E, forward_B_E;
    wire [31:0] rs1_fwd_E, rs2_fwd_E;
 
    // MEM
    wire [31:0] pc_plus4_M, rs2_data_M, immediate_M, alu_out_M, read_data_M;
    wire [4:0]  rd_addr_M;
    wire        mem_write_M, mem_read_M, mem_unsigned_M, reg_write_M;
    wire [1:0]  wb_sel_M, mem_size_M;
    wire [31:0] result_M;
 
    // WB
    wire [31:0] immediate_W, alu_out_W, read_data_W, pc_plus4_W, rd_data_W;
    wire [4:0]  rd_addr_W;
    wire        reg_write_W;
    wire [1:0]  wb_sel_W;
    
    
    assign rd_addr_D = instr_D[11:7];
    assign funct_3_D = instr_D[14:12];
    assign rs1_addr_D = instr_D[19:15];
    assign rs2_addr_D = instr_D[24:20];
    
    //IF
    RISC_program_counter A1(.pc_next(pc_next), .pc_address(pc_address_F), .clk(clk), .pc_reset(pc_reset), .stall(stall));
    RISC_pc_sel_mux A2(.pc_plus4(pc_plus4_F), .pc_sel(pc_sel_E), .pc_target(pc_target_E), .alu_out(alu_out_E), .pc_next(pc_next));
    RISC_instruction_memory A3(.pc_address(pc_address_F), .instr(instr_F));
    RISC_pc_plus4_adder  A12(.pc_address(pc_address_F), .pc_plus4(pc_plus4_F));
    
    IF_ID_pipeline_register P1(.clk(clk), .pc_reset(pc_reset), .stall(stall), .flush(flush), .instr_F(instr_F), .pc_address_F(pc_address_F), .pc_plus4_F(pc_plus4_F), .instr_D(instr_D), .pc_address_D(pc_address_D), .pc_plus4_D(pc_plus4_D));
    //ID
     RISC_control_unit A4(.branch(branch_D), .jal(jal_D), .jalr(jalr_D), .instr(instr_D), .reg_write(reg_write_D),
      .alu_src_a(alu_src_a_D), .alu_src_b(alu_src_b_D), .mem_write(mem_write_D), .mem_read(mem_read_D), 
      .wb_sel(wb_sel_D), .mem_size(mem_size_D), .mem_unsigned(mem_unsigned_D), .alu_ctrl(alu_ctrl_D), .imm_sel(imm_sel_D));
     RISC_register_file A5(.clk(clk), .rd_data(rd_data_W), .rs1_addr(instr_D[19:15]), .rs2_addr(instr_D[24:20]), .rd_addr(rd_addr_W), .reg_write(reg_write_W), .rs1_data(rs1_data_D), .rs2_data(rs2_data_D));
    RISC_imm_generator A10(.imm_sel(imm_sel_D), .instr(instr_D), .immediate(immediate_D));
    RISC_hazard_detection A19(.mem_read(mem_read_E), .rd_addr(rd_addr_E), .rs1_addr_D(rs1_addr_D), .rs2_addr_D(rs2_addr_D), .pc_sel(pc_sel_E), .stall(stall), .flush(flush));
    
    ID_EX_pipeline_register P2(.clk(clk), .pc_reset(pc_reset), .flush(flush | stall), .wb_sel_D(wb_sel_D), .mem_size_D(mem_size_D),
    .rs1_data_D(rs1_data_D), .rs2_data_D(rs2_data_D), .pc_address_D(pc_address_D), .pc_plus4_D(pc_plus4_D), .immediate_D(immediate_D),
     .reg_write_D(reg_write_D), .mem_write_D(mem_write_D), .mem_read_D(mem_read_D), .mem_unsigned_D(mem_unsigned_D),
      .alu_src_a_D(alu_src_a_D), .alu_src_b_D(alu_src_b_D), .rd_addr_D(rd_addr_D), .imm_sel_D(imm_sel_D),
       .funct_3_D(funct_3_D), .branch_D(branch_D), .jal_D(jal_D), .jalr_D(jalr_D), .alu_ctrl_D(alu_ctrl_D), .rs1_addr_D(rs1_addr_D), .rs2_addr_D(rs2_addr_D),
        .wb_sel_E(wb_sel_E), .mem_size_E(mem_size_E),
    .rs1_data_E(rs1_data_E), .rs2_data_E(rs2_data_E), .pc_address_E(pc_address_E), .pc_plus4_E(pc_plus4_E), .immediate_E(immediate_E),
     .reg_write_E(reg_write_E), .mem_write_E(mem_write_E), .mem_read_E(mem_read_E), .mem_unsigned_E(mem_unsigned_E),
      .alu_src_a_E(alu_src_a_E), .alu_src_b_E(alu_src_b_E), .rd_addr_E(rd_addr_E), .imm_sel_E(imm_sel_E),
       .funct_3_E(funct_3_E), .branch_E(branch_E), .jal_E(jal_E), .jalr_E(jalr_E), .alu_ctrl_E(alu_ctrl_E), .rs1_addr_E(rs1_addr_E), .rs2_addr_E(rs2_addr_E));
       
       //EX
       
        RISC_branch_comparator A11(.rs1_data(rs1_fwd_E), .rs2_data(rs2_fwd_E), .bout(bout_E), .func3(funct_3_E));
        RISC_alu_control_mux A6(.alu_src_a(alu_src_a_E), .alu_src_b(alu_src_b_E), .immediate(immediate_E), .pc_address(pc_address_E), .rs1_data(rs1_fwd_E), .rs2_data(rs2_fwd_E), .op1(op1_E), .op2(op2_E));
        RISC_ALU A7(.op1(op1_E), .op2(op2_E), .alu_ctrl(alu_ctrl_E), .alu_out(alu_out_E));
        RISC_target_adder A13(.pc_address(pc_address_E), .immediate(immediate_E), .pc_target(pc_target_E));
        RISC_pc_sel_logic A14(.branch(branch_E), .bout(bout_E), .jal(jal_E), .jalr(jalr_E), .pc_sel(pc_sel_E));
        RISC_forwarding_unit A16(.rs1_addr_E(rs1_addr_E), .rs2_addr_E(rs2_addr_E), .rd_addr_M(rd_addr_M), .reg_write_M(reg_write_M), .rd_addr_W(rd_addr_W), .reg_write_W(reg_write_W), .forward_A(forward_A_E), .forward_B(forward_B_E));
        RISC_forwarding_mux A17(.forward(forward_A_E), .reg_data(rs1_data_E), .mem_data(result_M), .wb_data(rd_data_W), .rs_fwd(rs1_fwd_E));
        RISC_forwarding_mux A18(.forward(forward_B_E), .reg_data(rs2_data_E), .mem_data(result_M), .wb_data(rd_data_W), .rs_fwd(rs2_fwd_E));  
        
        
        EX_MEM_pipeline_register P3(.clk(clk), .pc_reset(pc_reset), 
        .pc_plus4_E(pc_plus4_E), .rs2_data_E(rs2_fwd_E), .immediate_E(immediate_E), .alu_out_E(alu_out_E), 
        .mem_write_E(mem_write_E), .mem_read_E(mem_read_E), .mem_unsigned_E(mem_unsigned_E), .reg_write_E(reg_write_E), 
        .wb_sel_E(wb_sel_E), .mem_size_E(mem_size_E), 
        .rd_addr_E(rd_addr_E),
        .pc_plus4_M(pc_plus4_M), .rs2_data_M(rs2_data_M), .immediate_M(immediate_M), .alu_out_M(alu_out_M), 
        .mem_write_M(mem_write_M), .mem_read_M(mem_read_M), .mem_unsigned_M(mem_unsigned_M), .reg_write_M(reg_write_M), 
        .wb_sel_M(wb_sel_M), .mem_size_M(mem_size_M), 
        .rd_addr_M(rd_addr_M)
        );
        
        //MEM
        
         RISC_data_memory A8(.clk(clk), .mem_read(mem_read_M), .mem_write(mem_write_M), .mem_size(mem_size_M), .mem_unsigned(mem_unsigned_M), .write_data(rs2_data_M), .mem_addr(alu_out_M), .read_data(read_data_M));
        RISC_wb_sel_mux A15(.wb_sel(wb_sel_M), .alu_out(alu_out_M), .pc_plus4(pc_plus4_M), .read_data(32'b0), .immediate(immediate_M), .rd_data(result_M));   ///read_data taken care of in stall
         
         
         MEM_WB_pipeline_register P4(.clk(clk), .pc_reset(pc_reset),
         .immediate_M(immediate_M), .alu_out_M(alu_out_M), .read_data_M(read_data_M), .pc_plus4_M(pc_plus4_M),
         .wb_sel_M(wb_sel_M), .rd_addr_M(rd_addr_M), .reg_write_M(reg_write_M),
         .immediate_W(immediate_W), .alu_out_W(alu_out_W), .read_data_W(read_data_W), .pc_plus4_W(pc_plus4_W),
         .wb_sel_W(wb_sel_W), .rd_addr_W(rd_addr_W), .reg_write_W(reg_write_W)
         );
         
         //WB
         
         RISC_wb_sel_mux A9(.wb_sel(wb_sel_W), .alu_out(alu_out_W), .pc_plus4(pc_plus4_W), .read_data(read_data_W), .immediate(immediate_W), .rd_data(rd_data_W));
                 
         //DEBUG OUTPUTS (each taken from the stage where that action happens)
         assign debug_pc        = pc_address_F;
         assign debug_wb_data   = rd_data_W;
         assign debug_reg_write = reg_write_W;
         assign debug_mem_addr  = alu_out_M;
         assign debug_mem_wdata = rs2_data_M;
         assign debug_mem_write = mem_write_M;

endmodule
    