`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 20:42:47
// Design Name: 
// Module Name: RISC_target_adder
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


module RISC_target_adder(
     input [31:0] pc_address, immediate,
     output [31:0] pc_target
    );
    
    assign pc_target = pc_address + immediate;
endmodule
