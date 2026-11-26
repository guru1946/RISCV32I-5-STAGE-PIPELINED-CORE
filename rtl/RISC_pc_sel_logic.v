`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 10:32:35
// Design Name: 
// Module Name: RISC_pc_sel_logic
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


module RISC_pc_sel_logic(
     input branch, bout, jal, jalr,
     output reg [1:0] pc_sel
    );
      always @(*) begin
        if (jalr)                       pc_sel = 2'b10;
        else if (jal | (branch & bout)) pc_sel = 2'b01;  //also always ensure if it is the appropriate instruction
        else    pc_sel = 2'b00;  
      end
endmodule
