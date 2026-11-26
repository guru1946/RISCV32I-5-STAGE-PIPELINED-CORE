`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 01:09:17
// Design Name: 
// Module Name: ID_EX_pipeline_register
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


module ID_EX_pipeline_register(
      input clk, pc_reset, flush,
      input [1:0] wb_sel_D, mem_size_D,
      input [31:0] rs1_data_D, rs2_data_D, pc_address_D, pc_plus4_D, immediate_D,
      input reg_write_D, mem_write_D, mem_read_D, mem_unsigned_D, alu_src_a_D, alu_src_b_D,
      input [4:0] rs1_addr_D, rs2_addr_D, rd_addr_D,
      input [2:0] imm_sel_D, funct_3_D,
      input [3:0] alu_ctrl_D,
      input branch_D, jal_D, jalr_D,
      
      output reg [1:0] wb_sel_E, mem_size_E,
      output reg [31:0] rs1_data_E, rs2_data_E, pc_address_E, pc_plus4_E, immediate_E,
      output reg reg_write_E, mem_write_E, mem_read_E, mem_unsigned_E, alu_src_a_E, alu_src_b_E,
      output reg [4:0] rs1_addr_E, rs2_addr_E, rd_addr_E,
      output reg [2:0] imm_sel_E, funct_3_E,
      output reg [3:0] alu_ctrl_E,
      output reg branch_E, jal_E, jalr_E
     );
     
     always @(posedge clk) begin
     if(pc_reset || flush) begin
         wb_sel_E <= 2'b0;
         mem_size_E <= 2'b0;
         rs1_data_E <= 32'b0;
         rs2_data_E <= 32'b0;
          pc_address_E <= 32'b0;
          pc_plus4_E <= 32'b0;
          immediate_E <= 32'b0;
          reg_write_E <= 1'b0;
          mem_write_E <= 1'b0;
          mem_read_E <= 1'b0;
          mem_unsigned_E <= 1'b0;
          alu_src_a_E <= 1'b0;
          alu_src_b_E <= 1'b0;
          branch_E <= 1'b0;
          jal_E <= 1'b0;
          jalr_E <= 1'b0;
          rd_addr_E  <= 5'b0;
          imm_sel_E  <= 3'b0;
          funct_3_E  <= 3'b0;
          alu_ctrl_E <= 4'b0;
          rs1_addr_E <= 5'b0;
          rs2_addr_E <= 5'b0;
          
     end
     
     else begin 
         wb_sel_E <= wb_sel_D;
         mem_size_E <= mem_size_D;
         rs1_data_E <= rs1_data_D;
         rs2_data_E <= rs2_data_D;
          pc_address_E <= pc_address_D;
          pc_plus4_E <= pc_plus4_D;
          immediate_E <= immediate_D;
          reg_write_E <= reg_write_D;
          mem_write_E <= mem_write_D;
          mem_read_E <= mem_read_D;
          mem_unsigned_E <= mem_unsigned_D;
          alu_src_a_E <= alu_src_a_D;
          alu_src_b_E <= alu_src_b_D;
          branch_E <= branch_D;
          jal_E <= jal_D;
          jalr_E <= jalr_D;
          rd_addr_E  <= rd_addr_D;
          imm_sel_E  <= imm_sel_D;
          funct_3_E  <= funct_3_D;
          alu_ctrl_E <= alu_ctrl_D;
          rs1_addr_E <= rs1_addr_D;
          rs2_addr_E <= rs2_addr_D;
     end
     end
endmodule
