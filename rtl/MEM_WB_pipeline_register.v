`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 02:14:08
// Design Name: 
// Module Name: MEM_WB_pipeline_register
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


module MEM_WB_pipeline_register(
     input clk, pc_reset,
     input [1:0] wb_sel_M,
     input [4:0] rd_addr_M,
     input [31:0] immediate_M, alu_out_M, read_data_M, pc_plus4_M,
     input reg_write_M,
     output reg [1:0] wb_sel_W,
     output reg [4:0] rd_addr_W,
     output reg [31:0] immediate_W, alu_out_W, read_data_W, pc_plus4_W,
     output reg reg_write_W
    );
    
    always @(posedge clk) begin
       if(pc_reset) begin
          wb_sel_W <= 2'b0;
          reg_write_W <= 1'b0;
          rd_addr_W <= 5'b0;
       end
       
       else begin
          wb_sel_W <= wb_sel_M;
          rd_addr_W <= rd_addr_M;
          immediate_W <= immediate_M;
          alu_out_W <= alu_out_M;
          read_data_W <= read_data_M;
          pc_plus4_W <= pc_plus4_M;
          reg_write_W <= reg_write_M;
       end
    end
endmodule
