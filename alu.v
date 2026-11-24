`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/04/2026 10:57:35 AM
// Design Name: 
// Module Name: alu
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


module alu(
    input [31:0] op1,       
    input [31:0] op2,       
    input [3:0] alu_op,     
    output zero,            
    output reg [31:0] result,  
    output reg ovf          
    );
    
    parameter [3:0] ALU_AND         = 4'b1000;
    parameter [3:0] ALU_OR          = 4'b1001;
    parameter [3:0] ALU_NOR         = 4'b1010;
    parameter [3:0] ALU_NAND        = 4'b1011;
    parameter [3:0] ALU_XOR         = 4'b1100;
    parameter [3:0] ALU_ADD         = 4'b0100;
    parameter [3:0] ALU_SUB         = 4'b0101;
    parameter [3:0] ALU_MULT        = 4'b0110;
    parameter [3:0] ALU_SRA         = 4'b0010; 
    parameter [3:0] ALU_SLA         = 4'b0011; 
    parameter [3:0] ALU_SRL         = 4'b0000; 
    parameter [3:0] ALU_SLL         = 4'b0001; 
    
    reg [63:0] mult_temp;
    
    always @(*) begin
        result = 32'b0;
        ovf = 1'b0;
        mult_temp = 64'b0;

        case (alu_op)
            ALU_AND:  result = op1 & op2;
            ALU_OR:   result = op1 | op2;
            ALU_NOR:  result = ~(op1 | op2);
            ALU_NAND: result = ~(op1 & op2);
            ALU_XOR:  result = op1 ^ op2;

            ALU_ADD: begin
                result = op1 + op2;
                ovf = (op1[31] == op2[31]) && (result[31] != op1[31]);
            end

            ALU_SUB: begin
                result = op1 - op2;
                ovf = (op1[31] != op2[31]) && (result[31] != op1[31]);
            end

            ALU_MULT: begin
                mult_temp = $signed(op1) * $signed(op2);
                result = mult_temp[31:0];
                
                if (mult_temp[63:31] != {33{result[31]}}) begin
                    ovf = 1'b1;
                end else begin
                    ovf = 1'b0;
                end
            end
            
            ALU_SRL: result = op1 >> op2[4:0];  
            ALU_SLL: result = op1 << op2[4:0];  
            
            ALU_SRA: result = $signed(op1) >>> op2[4:0]; 
            ALU_SLA: begin
                result = $signed(op1) <<< op2[4:0]; 
                if (($signed(result) >>> op2[4:0]) != $signed(op1)) 
                    ovf = 1'b1;
                else 
                    ovf = 1'b0;
            end
            
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);
endmodule
