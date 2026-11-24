`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/06/2026 04:45:03 PM
// Design Name: 
// Module Name: calc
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


module calc(
    input clk,
    input btnc,
    input btnac,
    input btnl,
    input btnr,
    input btnd,
    input [15:0] sw,
    output [15:0] led
    );
    
    wire [31:0] op1_extended;
    wire [31:0] op2_extended;
    wire [31:0] alu_result;
    wire [3:0] alu_op;
    wire alu_zero;
    wire alu_ovf;
    
    reg [15:0] accumulator;
    
    calc_enc encoder_inst (
        .btnl(btnl),
        .btnr(btnr),
        .btnd(btnd),
        .alu_op(alu_op)
    );
    
    assign op1_extended = { {16{accumulator[15]}}, accumulator };
    assign op2_extended = { {16{sw[15]}}, sw };
    
    alu alu_inst (
        .op1(op1_extended),
        .op2(op2_extended),
        .alu_op(alu_op),
        .zero(alu_zero),
        .result(alu_result),
        .ovf(alu_ovf)
    );
    
    always @(posedge clk) begin
        if (btnac) begin
            accumulator <= 16'b0;
        end else if (btnc) begin
            accumulator <= alu_result[15:0];
        end
    end

    assign led = accumulator;
    
endmodule
