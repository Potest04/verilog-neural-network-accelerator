`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/09/2026 01:19:12 PM
// Design Name: 
// Module Name: mac_unit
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


module mac_unit(
    input [31:0] op1,
    input [31:0] op2,
    input [31:0] op3,
    output [31:0] total_result,
    output zero_mul,
    output zero_add,
    output ovf_mul,
    output ovf_add
    );
    
    wire [31:0] mult_result;
    
    localparam [3:0] OP_MULT = 4'b0110;
    localparam [3:0] OP_ADD = 4'b0100;
    
    alu alu_mult_inst (
        .op1(op1),
        .op2(op2),
        .alu_op(OP_MULT),
        .zero(zero_mul),
        .result(mult_result),
        .ovf(ovf_mul)
    );
    
    alu alu_add_inst (
        .op1(mult_result),   
        .op2(op3),           
        .alu_op(OP_ADD),
        .zero(zero_add),
        .result(total_result),
        .ovf(ovf_add)
    );
endmodule
