`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 00:50:55
// Design Name: 
// Module Name: IF_ID_pipeline_register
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


module IF_ID_pipeline_register(
      input [31:0] instr_F, pc_address_F, pc_plus4_F,
      output reg [31:0] instr_D, pc_address_D, pc_plus4_D,
      input clk, pc_reset, stall, flush
    );
    
    always @(posedge clk) begin
        if(pc_reset || flush) begin
            instr_D <= 32'b0;
            pc_address_D <= 32'b0;
            pc_plus4_D <= 32'b0;
        end
        
        else if(!stall) begin
           instr_D <= instr_F;
           pc_address_D <= pc_address_F;
           pc_plus4_D <= pc_plus4_F;
        end
    end
endmodule
