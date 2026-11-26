`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 25.11.2026 10:13:21
// Design Name: 
// Module Name: tb_final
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


`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench : tb_final
// DUT       : pipelined_main_module
// Program   : final_test.s  ->  program.mem
//  * holds pc_reset for 2 clock edges, then releases it
//  * prints one line per cycle (TRACE = 0 turns it off)
//  * stops when the final "j ." (32'h0000006F) reaches ID, then runs 5
//    more cycles so all older instructions finish WB
//  * checks all 31 registers and 15 data-memory words, prints PASS/FAIL
// Hierarchical names used: P.A5.regs (register file), P.A8.data_memory
//////////////////////////////////////////////////////////////////////////////////
module tb_final;

    parameter TRACE   = 1;
    parameter NUM_MEM = 15;

    reg clk = 0;
    reg pc_reset = 1;
    always #5 clk = ~clk;

    pipelined_main_module P (.pc_reset(pc_reset), .clk(clk));

    reg [31:0] exp_reg  [1:31];
    reg [31:0] exp_addr [0:NUM_MEM-1];
    reg [31:0] exp_mem  [0:NUM_MEM-1];

    integer cycle = 0, drain = -1, errors = 0, i;

    initial begin
        exp_reg[ 1] = 32'h0000000a;
        exp_reg[ 2] = 32'hfffffffd;
        exp_reg[ 3] = 32'h12345678;
        exp_reg[ 4] = 32'h00000004;
        exp_reg[ 5] = 32'h12345679;
        exp_reg[ 6] = 32'hffffff80;
        exp_reg[ 7] = 32'hffffff80;
        exp_reg[ 8] = 32'hffff8001;
        exp_reg[ 9] = 32'h00008001;
        exp_reg[10] = 32'h00000002;
        exp_reg[11] = 32'h00000006;
        exp_reg[12] = 32'h00000000;
        exp_reg[13] = 32'h00000005;
        exp_reg[14] = 32'h00000005;
        exp_reg[15] = 32'hfffffff6;
        exp_reg[16] = 32'h00000078;
        exp_reg[17] = 32'h0000070a;
        exp_reg[18] = 32'hfffffff5;
        exp_reg[19] = 32'h00000001;
        exp_reg[20] = 32'h00000000;
        exp_reg[21] = 32'h00000050;
        exp_reg[22] = 32'h00123456;
        exp_reg[23] = 32'hfffffffe;
        exp_reg[24] = 32'h00000100;
        exp_reg[25] = 32'hffffff80;
        exp_reg[26] = 32'h00008001;
        exp_reg[27] = 32'h0000018c;
        exp_reg[28] = 32'h0000004e;
        exp_reg[29] = 32'h0000019c;
        exp_reg[30] = 32'h000001a4;
        exp_reg[31] = 32'h000011b0;
        exp_addr[ 0] = 32'h100; exp_mem[ 0] = 32'h12345678;
        exp_addr[ 1] = 32'h104; exp_mem[ 1] = 32'h00008000;
        exp_addr[ 2] = 32'h108; exp_mem[ 2] = 32'h80010000;
        exp_addr[ 3] = 32'h10c; exp_mem[ 3] = 32'h00008000;
        exp_addr[ 4] = 32'h110; exp_mem[ 4] = 32'h00000104;
        exp_addr[ 5] = 32'h200; exp_mem[ 5] = 32'h00000007;
        exp_addr[ 6] = 32'h204; exp_mem[ 6] = 32'h0000000d;
        exp_addr[ 7] = 32'h208; exp_mem[ 7] = 32'h00000008;
        exp_addr[ 8] = 32'h20c; exp_mem[ 8] = 32'hffffffff;
        exp_addr[ 9] = 32'h210; exp_mem[ 9] = 32'hfffffff7;
        exp_addr[10] = 32'h214; exp_mem[10] = 32'h00000001;
        exp_addr[11] = 32'h218; exp_mem[11] = 32'h00000000;
        exp_addr[12] = 32'h21c; exp_mem[12] = 32'h000000a0;
        exp_addr[13] = 32'h220; exp_mem[13] = 32'h0fffffff;
        exp_addr[14] = 32'h224; exp_mem[14] = 32'hffffffff;
        repeat (2) @(posedge clk);
        #1 pc_reset = 0;
    end

    always @(posedge clk) begin
        if (!pc_reset) begin
            cycle = cycle + 1;
            if (TRACE)
                $display("C%0d | IF pc=%h | ID instr=%h | stall=%b flush=%b | EX pc=%h fwdA=%b fwdB=%b alu=%h | WB we=%b rd=x%0d data=%h",
                         cycle, P.pc_address_F, P.instr_D, P.stall, P.flush, P.pc_address_E, P.forward_A_E, P.forward_B_E,
                         P.alu_out_E, P.reg_write_W, P.rd_addr_W, P.rd_data_W);

            if (drain < 0 && P.instr_D == 32'h0000006F) drain = 5;
            else if (drain > 0) drain = drain - 1;
            else if (drain == 0) begin
                $display("");
                $display("=========== RESULTS after %0d cycles ===========", cycle);
                for (i = 1; i < 32; i = i + 1)
                    if (P.A5.regs[i] !== exp_reg[i]) begin
                        errors = errors + 1;
                        $display("REG MISMATCH x%0d : got %h, expected %h", i, P.A5.regs[i], exp_reg[i]);
                    end
                for (i = 0; i < NUM_MEM; i = i + 1)
                    if (P.A8.data_memory[exp_addr[i][9:2]] !== exp_mem[i]) begin
                        errors = errors + 1;
                        $display("MEM MISMATCH [0x%h] : got %h, expected %h",
                                 exp_addr[i], P.A8.data_memory[exp_addr[i][9:2]], exp_mem[i]);
                    end
                if (errors == 0) $display("*** PASS : all 31 registers and %0d memory words correct ***", NUM_MEM);
                else             $display("*** FAIL : %0d mismatch(es) ***", errors);
                $finish;
            end
            if (cycle > 2000) begin
                $display("*** TIMEOUT : halt never reached ID ***");
                $finish;
            end
        end
    end
endmodule   
