`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 20:34:34
// Design Name: 
// Module Name: RISC_program_counter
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


module RISC_program_counter(
    output reg [31:0] pc_address,
    input [31:0] pc_next,
    input pc_reset, stall,
    input clk
    );
    
    always @(posedge clk) begin
    if(pc_reset) pc_address <= 32'b0;
    else if(!stall)   pc_address <= pc_next;
    end
endmodule
   
