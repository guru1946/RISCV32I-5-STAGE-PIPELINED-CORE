`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.11.2026 11:49:02
// Design Name: 
// Module Name: RISC_forwarding_unit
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


module RISC_forwarding_unit(
     input [4:0] rs1_addr_E, rs2_addr_E,
     input [4:0] rd_addr_M,
     input reg_write_M,
     input [4:0] rd_addr_W,
     input reg_write_W, 
     output reg [1:0] forward_A, forward_B
    );
    
   //3 possibilities: no forwarding - 00-no frowarding 01- take value fromm EX/MEM 10-take value from MEM/WB
   
   //forward_a
   always @(*) begin
   if(reg_write_M == 1 && rd_addr_M !=0 && rs1_addr_E == rd_addr_M) forward_A <= 2'b01;
   else if(reg_write_W ==1 && rd_addr_W !=0 && rs1_addr_E == rd_addr_W) forward_A <= 2'b10;
   else forward_A <= 2'b00;
   end
   
   //forward_B
   
   always @(*) begin
   if(reg_write_M == 1 && rd_addr_M !=0 && rs2_addr_E == rd_addr_M) forward_B <= 2'b01;
   else if(reg_write_W ==1 && rd_addr_W !=0 && rs2_addr_E == rd_addr_W) forward_B <= 2'b10;
   else forward_B <= 2'b00;
   end
   
endmodule
