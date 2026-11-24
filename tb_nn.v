`timescale 1ns / 1ps

module tb_nn;

    reg signed [31:0] input_1;
    reg signed [31:0] input_2;
    reg clk;
    reg resetn;
    reg enable;

    wire signed [31:0] final_output;
    wire total_ovf;
    wire total_zero;
    wire [2:0] ovf_fsm_stage;
    wire [2:0] zero_fsm_stage;

    integer i;
    integer pass_count = 0;
    integer total_tests = 0;
    
    reg signed [31:0] ref_output;
    
    localparam integer MAX_POS = 2147483647;
    localparam integer MAX_NEG = -2147483648;

    nn uut (
        .input_1(input_1),
        .input_2(input_2),
        .clk(clk),
        .resetn(resetn),
        .enable(enable),
        .final_output(final_output),
        .total_ovf(total_ovf),
        .total_zero(total_zero),
        .ovf_fsm_stage(ovf_fsm_stage),
        .zero_fsm_stage(zero_fsm_stage)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $display("----------------------------------------------------------------------");
        $display("Starting Neural Network Testbench (Speed Optimized)");
        $display("----------------------------------------------------------------------");

        resetn = 0; enable = 0; input_1 = 0; input_2 = 0;
        #20;
        resetn = 1; 
        
        @(posedge clk); 
        enable = 1; 
        @(posedge clk); 
        enable = 0; 

        $display("Status: Loading Weights...");
        
        #170; 

        for (i = 0; i < 100; i = i + 1) begin
            
            input_1 = $signed($urandom_range(8191)) - 4096;
            input_2 = $signed($urandom_range(8191)) - 4096;
            run_test_case("Range A (Normal)");

            input_1 = $urandom_range(MAX_POS, 1073741823); 
            input_2 = $urandom_range(MAX_POS, 1073741823);
            run_test_case("Range B (Pos Ovf)");

            input_1 = -1073741824 - $signed($urandom_range(1073741824));
            input_2 = -1073741824 - $signed($urandom_range(1073741824));
            run_test_case("Range C (Neg Ovf)");
            
        end

        $display("----------------------------------------------------------------------");
        $display("Simulation Finished.");
        $display("Final Result: %d PASS / %d TOTAL", pass_count, total_tests);
        $display("----------------------------------------------------------------------");
        
        if (pass_count == total_tests) 
            $display("*** SUCCESS: ALL TESTS PASSED ***");
        else 
            $display("!!! FAILURE: ERRORS DETECTED !!!");

        $finish;
    end

    task run_test_case;
        input [8*20:1] case_name;
        begin
            
            enable = 1;
            
            #10; 
            enable = 0;

            #50; 

            ref_output = nn_model(input_1, input_2);

            if (ref_output == 32'hFFFFFFFF) begin
                if (total_ovf === 1'b1 && final_output === 32'h7FFFFFFF) begin
                    pass_count = pass_count + 1;
                end else begin
                    print_fail(case_name, ref_output);
                end
            end else begin
                if (final_output === ref_output && total_ovf === 1'b0) begin
                    pass_count = pass_count + 1;
                end else begin
                    print_fail(case_name, ref_output);
                end
            end
            
            total_tests = total_tests + 1;
        end
    endtask

    task print_fail;
        input [8*20:1] case_name;
        input [31:0] expected;
        begin
            $display("FAIL at Time %0t | %s", $time, case_name);
            $display("    Inputs: i1=%d, i2=%d", input_1, input_2);
            $display("    Output: %h (%d) | Expected (Ref): %h (%d)", final_output, final_output, expected, expected);
            $display("    Total OVF Flag: %b", total_ovf);
        end
    endtask

    function [31:0] nn_model (input [31:0] input_1, input [31:0] input_2);
        reg [7:0] ROM [0:511];
        reg [31:0] inter1, inter2;
        reg [63:0] mul1, mul2, mac1, mac2, mul3, mul4, mac3, mac4;
        
        reg ovf_mul1, ovf_mul2, ovf_mul3, ovf_mul4, ovf_mac1, ovf_mac2, ovf_mac3, ovf_mac4, ovf_sb;

        reg [31:0] weight1, weight2, weight3, weight4, bias1, bias2, bias3;
        reg [31:0] shift_bias1, shift_bias2, shift_bias3;
        reg [63:0] result;
        integer addr;

        begin
            addr = 8;
            $readmemb("rom_bytes.data", ROM);

            shift_bias1 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            shift_bias2 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;

            inter1 = $signed(input_1) >>> shift_bias1; 
            inter2 = $signed(input_2) >>> shift_bias2;

            weight1 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            bias1 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            weight2 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            bias2 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;

            mul1 = $signed({{32{inter1[31]}}, inter1}) * $signed({{32{weight1[31]}}, weight1});
            ovf_mul1 = (mul1[63:32] != {32{mul1[31]}})? 1'b1 : 1'b0;
            mac1 = $signed({{32{mul1[31]}}, mul1[31:0]}) + $signed({{32{bias1[31]}}, bias1});
            ovf_mac1 = (mac1[63:32] != {32{mac1[31]}})? 1'b1 : 1'b0;

            mul2 = $signed({{32{inter2[31]}}, inter2}) * $signed({{32{weight2[31]}}, weight2});
            ovf_mul2 = (mul2[63:32] != {32{mul2[31]}})? 1'b1 : 1'b0;
            mac2 = $signed({{32{mul2[31]}}, mul2[31:0]}) + $signed({{32{bias2[31]}}, bias2});
            ovf_mac2 = (mac2[63:32] != {32{mac2[31]}})? 1'b1 : 1'b0;

            weight3 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            weight4 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            bias3 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;

            mul3 = $signed({{32{mac1[31]}}, mac1[31:0]}) * $signed({{32{weight3[31]}}, weight3});
            ovf_mul3 = (mul3[63:32] != {32{mul3[31]}})? 1'b1 : 1'b0;
            mul4 = $signed({{32{mac2[31]}}, mac2[31:0]}) * $signed({{32{weight4[31]}}, weight4});
            ovf_mul4 = (mul4[63:32] != {32{mul4[31]}})? 1'b1 : 1'b0;

            mac3 = $signed({{32{mul3[31]}}, mul3[31:0]}) + $signed({{32{bias3[31]}}, bias3});
            ovf_mac3 = (mac3[63:32] != {32{mac3[31]}})? 1'b1 : 1'b0;
            mac4 = $signed({{32{mul4[31]}}, mul4[31:0]}) + $signed({{32{mac3[31]}}, mac3[31:0]});
            ovf_mac4 = (mac4[63:32] != {32{mac4[31]}})? 1'b1 : 1'b0;

            shift_bias3 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
            addr = addr + 4;
            result = $signed(mac4[31:0]) <<< shift_bias3;

            ovf_sb = (result[63:32] != {32{result[31]}})? 1'b1 : 1'b0;

            if (ovf_mul1 | ovf_mul2 | ovf_mul3 | ovf_mul4 | ovf_mac1 | ovf_mac2 | ovf_mac3 | ovf_mac4 | ovf_sb) begin
                nn_model = 32'hFFFFFFFF;
            end else begin
                nn_model = result[31:0];
            end
        end
    endfunction

endmodule