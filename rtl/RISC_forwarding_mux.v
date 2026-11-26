`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.11.2026 13:29:07
// Design Name: 
// Module Name: RISC_forwarding_mux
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

//execute stage
module RISC_forwarding_mux(
    input [1:0] forward,
    input [31:0] reg_data, mem_data, wb_data,
    output reg [31:0] rs_fwd
    );
    
    always @(*) begin
    case(forward) 
    2'b00: rs_fwd <= reg_data;
    2'b01: rs_fwd <= mem_data;
    2'b10: rs_fwd <= wb_data;
    2'b11: rs_fwd <= reg_data;
    endcase
    end
   
endmodule
