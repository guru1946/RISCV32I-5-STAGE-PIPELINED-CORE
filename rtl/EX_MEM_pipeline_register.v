`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 01:36:58
// Design Name: 
// Module Name: EX_MEM_pipeline_register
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


module EX_MEM_pipeline_register(
     input clk, pc_reset,
     input [31:0] pc_plus4_E, rs2_data_E, immediate_E, alu_out_E, 
     input mem_write_E, mem_read_E, mem_unsigned_E, reg_write_E,
     input [1:0] wb_sel_E, mem_size_E,
     input [4:0] rd_addr_E,
     
     output reg [31:0] pc_plus4_M, rs2_data_M, immediate_M, alu_out_M, 
     output reg mem_write_M, mem_read_M, mem_unsigned_M, reg_write_M,
     output reg [1:0] wb_sel_M, mem_size_M,
     output reg [4:0] rd_addr_M
    );
     
    always @(posedge clk) begin
       if (pc_reset) begin
          pc_plus4_M <= 32'b0;
          immediate_M <= 32'b0;
          alu_out_M <= 32'b0;
          mem_write_M <= 1'b0;
          mem_read_M <= 1'b0;
          mem_unsigned_M <= 1'b0;
          reg_write_M <= 1'b0;
          wb_sel_M <= 2'b0;
          mem_size_M <= 2'b0;
          rd_addr_M <= 5'b0;
       
       end
       
       else begin
          pc_plus4_M <= pc_plus4_E;
          rs2_data_M <= rs2_data_E;
          immediate_M <= immediate_E;
          alu_out_M <= alu_out_E;
          mem_write_M <= mem_write_E;
          mem_read_M <= mem_read_E;
          mem_unsigned_M <= mem_unsigned_E;
          reg_write_M <= reg_write_E;
          wb_sel_M <= wb_sel_E;
          mem_size_M <= mem_size_E;
          rd_addr_M <= rd_addr_E;
       end
    end
    
endmodule
