`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/06/2026 05:28:44 PM
// Design Name: 
// Module Name: calc_enc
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


module calc_enc(
    input btnl,
    input btnr,
    input btnd,
    output [3:0] alu_op
    );
    
    wire not_l, not_r, not_d;
    
    not invL(not_l, btnl);
    not invR(not_r, btnr);
    not invD(not_d, btnd);
    
    // --- Logic for alu_op[0] ---
    wire op0_term1, op0_term2;
    and g0_1(op0_term1, not_l, btnd);
    and g0_2(op0_term2, btnl, btnr, not_d);
    or g0_out(alu_op[0], op0_term1, op0_term2);
    
    // --- Logic for alu_op[1] ---
    wire op1_term1;
    or g1_1(op1_term1, not_r, not_d);
    and g1_out(alu_op[1], btnl, op1_term1); 
    
    // --- Logic for alu_op[2] ---   
    wire op2_term1, op2_term2, op2_term3;
    and g2_1(op2_term1, not_l, btnr);
    xnor g2_2(op2_term2, btnr, btnd);
    and g2_3(op2_term3, btnl, op2_term2);
    or g2_out(alu_op[2], op2_term1, op2_term3);
    
    // --- Logic for alu_op[3] ---  
    wire op3_term1, op3_term2;
    and g3_1(op3_term1, btnl, btnr);
    and g3_2(op3_term2, btnl, btnd);
    or g3_out(alu_op[3], op3_term1, op3_term2);
    
endmodule
