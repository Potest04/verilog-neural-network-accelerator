`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/09/2026 01:33:05 PM
// Design Name: 
// Module Name: nn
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


module nn(
    input [31:0] input_1,
    input [31:0] input_2,
    input clk,
    input resetn,
    input enable,
    output reg [31:0] final_output,
    output reg total_ovf,
    output reg total_zero,
    output reg [2:0] ovf_fsm_stage,
    output reg [2:0] zero_fsm_stage
    );
    
    //--FSM STATES--
    localparam [2:0] ST_DEACTIVATED = 3'b000;
    localparam [2:0] ST_LOADING = 3'b001;
    localparam [2:0] ST_IDLE = 3'b010;
    localparam [2:0] ST_PRE_PROC = 3'b011;
    localparam [2:0] ST_INPUT_LAYER = 3'b100;
    localparam [2:0] ST_OUTPUT_LAYER = 3'b101;
    localparam [2:0] ST_POST_PROC = 3'b110;
    localparam [2:0] ST_ERROR = 3'b111;
    
    reg [2:0] current_state, next_state;
    
    reg [4:0] load_counter;
    
    reg [3:0] rf_readReg1, rf_readReg2, rf_readReg3, rf_readReg4;
    reg [3:0] rf_writeReg1, rf_writeReg2;
    reg [31:0] rf_writeData1, rf_writeData2;
    reg rf_write_en;
    wire [31:0] rf_readData1, rf_readData2, rf_readData3, rf_readData4;
    
    reg [31:0] alu1_op1, alu1_op2, alu2_op1, alu2_op2;
    reg [3:0] alu1_opcode, alu2_opcode;
    wire [31:0] alu1_res, alu2_res;
    wire alu1_ovf, alu2_ovf;
    
    reg [31:0] mac1_op1, mac1_op2, mac1_op3;
    reg [31:0] mac2_op1, mac2_op2, mac2_op3;
    wire [31:0] mac1_res, mac2_res;
    wire mac1_ovf_mul, mac1_ovf_add, mac2_ovf_mul, mac2_ovf_add;
    
    reg [31:0] inter_1, inter_2; 
    reg [31:0] inter_3, inter_4; 
    reg [31:0] inter_5;          
    
    localparam [31:0] MAX_POS = 32'h7FFFFFFF;
    
    regfile #(.DATAWIDTH(32)) reg_file_inst (
        .clk(clk),
        .resetn(resetn),
        .readReg1(rf_readReg1), 
        .readReg2(rf_readReg2), 
        .readReg3(rf_readReg3), 
        .readReg4(rf_readReg4),
        .writeReg1(rf_writeReg1), 
        .writeReg2(rf_writeReg2),
        .writeData1(rf_writeData1),
        .writeData2(rf_writeData2),
        .write(rf_write_en),
        .readData1(rf_readData1),
        .readData2(rf_readData2),
        .readData3(rf_readData3),
        .readData4(rf_readData4)
    );
    
    alu alu1 (
        .op1(alu1_op1), .op2(alu1_op2), .alu_op(alu1_opcode),
        .result(alu1_res), .ovf(alu1_ovf), .zero() 
    );
    
    alu alu2 (
        .op1(alu2_op1), .op2(alu2_op2), .alu_op(alu2_opcode),
        .result(alu2_res), .ovf(alu2_ovf), .zero()
    );
    
    mac_unit mac1 (
        .op1(mac1_op1), .op2(mac1_op2), .op3(mac1_op3),
        .total_result(mac1_res), 
        .ovf_mul(mac1_ovf_mul), .ovf_add(mac1_ovf_add),
        .zero_mul(), .zero_add()
    );
    
    mac_unit mac2 (
        .op1(mac2_op1), .op2(mac2_op2), .op3(mac2_op3),
        .total_result(mac2_res), 
        .ovf_mul(mac2_ovf_mul), .ovf_add(mac2_ovf_add),
        .zero_mul(), .zero_add()
    );
    
    function [31:0] get_rom_data(input [4:0] addr);
        case(addr)
            4'h02: get_rom_data = 32'd2;  
            4'h03: get_rom_data = 32'd1;  
            4'h04: get_rom_data = 32'd6; 
            4'h05: get_rom_data = -32'd4;  
            4'h06: get_rom_data = 32'd5; 
            4'h07: get_rom_data = -32'd3;  
            4'h08: get_rom_data = 32'd8;  
            4'h09: get_rom_data = 32'd10;  
            4'h0a: get_rom_data = -32'd5; 
            4'h0b: get_rom_data = 32'd2;  
            default: get_rom_data = 32'd0;
        endcase
    endfunction
    
    // --- FSM Sequential Logic ---
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            current_state <= ST_DEACTIVATED;
            load_counter <= 0;
            total_ovf <= 0;
            total_zero <= 0;
            ovf_fsm_stage <= 3'b111;
            zero_fsm_stage <= 3'b111;
            final_output <= 0;
            inter_1 <= 0; inter_2 <= 0; inter_3 <= 0; inter_4 <= 0; inter_5 <= 0;
        end else begin
            current_state <= next_state;

            if (current_state == ST_LOADING)
                load_counter <= load_counter + 1;
            
            if (next_state == ST_IDLE && current_state != ST_LOADING && current_state != ST_DEACTIVATED) begin
               
            end else if (next_state == ST_IDLE && total_ovf) begin
                final_output <= MAX_POS; 
            end

            case (current_state)
                ST_PRE_PROC: begin
                    if (!total_ovf) begin 
                        inter_1 <= alu1_res;
                        inter_2 <= alu2_res;
                        if (alu1_ovf || alu2_ovf) begin
                            total_ovf <= 1;
                            ovf_fsm_stage <= ST_PRE_PROC;
                            final_output <= MAX_POS;
                        end
                    end
                end
                ST_INPUT_LAYER: begin
                    if (!total_ovf) begin
                        inter_3 <= mac1_res;
                        inter_4 <= mac2_res;
                        if (mac1_ovf_mul || mac1_ovf_add || mac2_ovf_mul || mac2_ovf_add) begin
                            total_ovf <= 1;
                            ovf_fsm_stage <= ST_INPUT_LAYER;
                            final_output <= MAX_POS;
                        end
                    end
                end
                ST_OUTPUT_LAYER: begin
                    if (!total_ovf) begin
                        inter_5 <= mac2_res; 
                        if (mac1_ovf_mul || mac1_ovf_add || mac2_ovf_mul || mac2_ovf_add) begin
                            total_ovf <= 1;
                            ovf_fsm_stage <= ST_OUTPUT_LAYER;
                            final_output <= MAX_POS;
                        end
                    end
                end
                ST_POST_PROC: begin
                    if (!total_ovf) begin
                        final_output <= alu1_res;
                        if (alu1_ovf) begin
                            total_ovf <= 1;
                            ovf_fsm_stage <= ST_POST_PROC;
                            final_output <= MAX_POS;
                        end else begin
                            if (alu1_res == 0) begin
                                total_zero <= 1;
                                zero_fsm_stage <= ST_POST_PROC;
                            end else begin
                                total_zero <= 0;
                                zero_fsm_stage <= 3'b111;
                            end
                        end
                    end
                end
            endcase
            
            if (current_state == ST_IDLE && enable) begin
                total_ovf <= 0;
                total_zero <= 0;
                ovf_fsm_stage <= 3'b111;
                zero_fsm_stage <= 3'b111;
            end
        end
    end
    
    // --- FSM Combinational Logic ---
    always @(*) begin
        next_state = current_state;
        
        rf_write_en = 0;
        rf_writeReg1 = 0; rf_writeReg2 = 0;
        rf_writeData1 = 0; rf_writeData2 = 0;
        rf_readReg1 = 0; rf_readReg2 = 0; rf_readReg3 = 0; rf_readReg4 = 0;

        alu1_op1=0; alu1_op2=0; alu1_opcode=4'b0000;
        alu2_op1=0; alu2_op2=0; alu2_opcode=4'b0000;
        mac1_op1=0; mac1_op2=0; mac1_op3=0;
        mac2_op1=0; mac2_op2=0; mac2_op3=0;

        if (total_ovf && current_state != ST_IDLE) begin
            next_state = ST_IDLE;
        end else begin

            case (current_state)
                ST_DEACTIVATED: begin
                    if (enable) next_state = ST_LOADING;
                end

                ST_LOADING: begin
                    rf_write_en = 1;
                    rf_writeReg1 = load_counter;
                    rf_writeData1 = get_rom_data(load_counter);
                    
                    if (load_counter > 4'h0c) begin
                        rf_write_en = 0;
                        next_state = ST_IDLE;
                    end
                end

                ST_IDLE: begin
                    if (enable) next_state = ST_PRE_PROC;
                end

                ST_PRE_PROC: begin
                    rf_readReg1 = 4'h02; 
                    rf_readReg2 = 4'h03;

                    alu1_op1 = input_1;
                    alu1_op2 = rf_readData1;
                    alu1_opcode = 4'b0010;

                    alu2_op1 = input_2;
                    alu2_op2 = rf_readData2;
                    alu2_opcode = 4'b0010; 

                    next_state = ST_INPUT_LAYER;
                end

                ST_INPUT_LAYER: begin
                    rf_readReg1 = 4'h04; rf_readReg2 = 4'h05;
                    rf_readReg3 = 4'h06; rf_readReg4 = 4'h07;

                    mac1_op1 = inter_1; 
                    mac1_op2 = rf_readData1; 
                    mac1_op3 = rf_readData2;

                    mac2_op1 = inter_2; 
                    mac2_op2 = rf_readData3; 
                    mac2_op3 = rf_readData4;

                    next_state = ST_OUTPUT_LAYER;
                end

                ST_OUTPUT_LAYER: begin
                    rf_readReg1 = 4'h08; 
                    rf_readReg2 = 4'h09;
                    rf_readReg3 = 4'h0a;

                    mac1_op1 = inter_3;
                    mac1_op2 = rf_readData1; 
                    mac1_op3 = rf_readData3;

                    mac2_op1 = inter_4;
                    mac2_op2 = rf_readData2; 
                    mac2_op3 = mac1_res;    

                    next_state = ST_POST_PROC;
                end

                ST_POST_PROC: begin
                    rf_readReg1 = 4'h0b;
                    alu1_op1 = inter_5;
                    alu1_op2 = rf_readData1;
                    alu1_opcode = 4'b0011; 

                    next_state = ST_IDLE;
                end
            endcase
        end
    end
endmodule
