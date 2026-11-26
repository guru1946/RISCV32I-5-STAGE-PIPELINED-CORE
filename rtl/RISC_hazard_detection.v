`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.11.2026 17:35:25
// Design Name: 
// Module Name: RISC_hazard_detection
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

//is the instruction in EX a load and does the instruction in ID need the result ?
    module RISC_hazard_detection(
    input mem_read ,
    input [1:0] pc_sel,
    input [4:0] rd_addr, rs1_addr_D, rs2_addr_D,
    output reg stall, flush
    );
    
    always @(*) begin
      if(mem_read == 1 && rd_addr !=0 && (rs1_addr_D == rd_addr || rs2_addr_D == rd_addr)) stall = 1;
      else stall = 0;
      
      if(pc_sel != 2'b00) flush = 1;
      else flush = 0;
    end
endmodule
