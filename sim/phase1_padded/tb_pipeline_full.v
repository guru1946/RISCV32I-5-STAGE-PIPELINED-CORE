`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Testbench : tb_pipeline_full
// DUT       : pipelined_main_module (Phase 1 - pipeline registers only)
// Program   : full_test.s  ->  program.mem
//
// What it does
//   1. Holds pc_reset high for 2 clock edges, then releases it.
//   2. Prints one line per cycle (set TRACE = 0 to turn this off).
//   3. Stops when the final "j ." (32'h0000006F) reaches the ID stage,
//      then runs 5 more cycles so every older instruction finishes WB.
//   4. Compares all 31 registers and 13 data-memory words with the
//      expected values and prints PASS or every mismatch.
//
// Hierarchical names used (change these if your instance names differ):
//   P.A5.regs            register file array
//   P.A8.data_memory     data memory array
//   P.instr_D, P.pc_address_F, P.pc_address_E, P.alu_out_E,
//   P.reg_write_W, P.rd_addr_W, P.rd_data_W
//////////////////////////////////////////////////////////////////////////////////
module tb_pipeline_full;

    parameter TRACE   = 1;          // 1 = print a line every cycle
    parameter NUM_MEM = 13;

    reg clk = 0;
    reg pc_reset = 1;
    always #5 clk = ~clk;           // 10 ns period

    pipelined_main_module P (.pc_reset(pc_reset), .clk(clk));

    reg [31:0] exp_reg  [1:31];
    reg [31:0] exp_addr [0:NUM_MEM-1];
    reg [31:0] exp_mem  [0:NUM_MEM-1];

    integer cycle  = 0;
    integer drain  = -1;
    integer errors = 0;
    integer i;

    initial begin
        // ---------- expected register values ----------
        exp_reg[ 1] = 32'h0000000a;
        exp_reg[ 2] = 32'hfffffffd;
        exp_reg[ 3] = 32'h12345678;
        exp_reg[ 4] = 32'h00000004;
        exp_reg[ 5] = 32'h12345678;
        exp_reg[ 6] = 32'hffffff80;
        exp_reg[ 7] = 32'h00000080;
        exp_reg[ 8] = 32'hffff8001;
        exp_reg[ 9] = 32'h00008001;
        exp_reg[10] = 32'h00008000;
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
        exp_reg[26] = 32'h80010000;
        exp_reg[27] = 32'h000001cc;
        exp_reg[28] = 32'h0000004d;
        exp_reg[29] = 32'h000001d4;
        exp_reg[30] = 32'h000001e4;
        exp_reg[31] = 32'h000011f0;
        // ---------- expected data-memory words ----------
        exp_addr[ 0] = 32'h100; exp_mem[ 0] = 32'h12345678;
        exp_addr[ 1] = 32'h104; exp_mem[ 1] = 32'h00008000;
        exp_addr[ 2] = 32'h108; exp_mem[ 2] = 32'h80010000;
        exp_addr[ 3] = 32'h200; exp_mem[ 3] = 32'h00000007;
        exp_addr[ 4] = 32'h204; exp_mem[ 4] = 32'h0000000d;
        exp_addr[ 5] = 32'h208; exp_mem[ 5] = 32'h00000008;
        exp_addr[ 6] = 32'h20c; exp_mem[ 6] = 32'hffffffff;
        exp_addr[ 7] = 32'h210; exp_mem[ 7] = 32'hfffffff7;
        exp_addr[ 8] = 32'h214; exp_mem[ 8] = 32'h00000001;
        exp_addr[ 9] = 32'h218; exp_mem[ 9] = 32'h00000000;
        exp_addr[10] = 32'h21c; exp_mem[10] = 32'h000000a0;
        exp_addr[11] = 32'h220; exp_mem[11] = 32'h0fffffff;
        exp_addr[12] = 32'h224; exp_mem[12] = 32'hffffffff;

        repeat (2) @(posedge clk);
        #1 pc_reset = 0;
    end

    always @(posedge clk) begin
        if (!pc_reset) begin
            cycle = cycle + 1;

            if (TRACE)
                $display("C%0d | IF pc=%h | ID instr=%h | EX pc=%h alu=%h | WB we=%b rd=x%0d data=%h",
                         cycle, P.pc_address_F, P.instr_D, P.pc_address_E, P.alu_out_E,
                         P.reg_write_W, P.rd_addr_W, P.rd_data_W);

            if (drain < 0 && P.instr_D == 32'h0000006F) drain = 5;     // halt reached ID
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

                if (P.A5.regs[12] !== 32'd0)
                    $display("NOTE: x12 (failure counter) = %0d -> a branch/jump went the wrong way", P.A5.regs[12]);

                if (errors == 0)
                    $display("*** PASS : all 31 registers and %0d memory words correct ***", NUM_MEM);
                else
                    $display("*** FAIL : %0d mismatch(es) ***", errors);
                $finish;
            end

            if (cycle > 2000) begin
                $display("*** TIMEOUT : halt never reached ID - check pc_address_F in the waveform ***");
                $finish;
            end
        end
    end
endmodule
