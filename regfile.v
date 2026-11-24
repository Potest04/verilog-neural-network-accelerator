`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 06:03:10 PM
// Design Name: 
// Module Name: regfile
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


module regfile #(
    parameter DATAWIDTH = 32
    )(
    input clk,
    input resetn,
    input [3:0] readReg1,
    input [3:0] readReg2,
    input [3:0] readReg3,
    input [3:0] readReg4,
    input [3:0] writeReg1,
    input [3:0] writeReg2,
    input [DATAWIDTH-1:0] writeData1,
    input [DATAWIDTH-1:0] writeData2,
    input write,
    output reg [DATAWIDTH-1:0] readData1,
    output reg [DATAWIDTH-1:0] readData2,
    output reg [DATAWIDTH-1:0] readData3,
    output reg [DATAWIDTH-1:0] readData4
    );
    
    reg [DATAWIDTH-1:0] registers [0:15];
    integer i;
    
    always@(posedge clk or negedge resetn) begin
        if (!resetn) begin
            for(i = 0; i < 16; i = i+1) begin
                registers[i] <= {DATAWIDTH{1'b0}};
            end
        end
        else if (write) begin
            registers[writeReg1] <= writeData1;
            registers[writeReg2] <= writeData2;
        end
     end   
    
     always @(*) begin
        if (write && (readReg1 == writeReg1)) 
            readData1 = writeData1;
        else if (write && (readReg1 == writeReg2)) 
            readData1 = writeData2;
        else 
            readData1 = registers[readReg1];

        if (write && (readReg2 == writeReg1)) 
            readData2 = writeData1;
        else if (write && (readReg2 == writeReg2)) 
            readData2 = writeData2;
        else 
            readData2 = registers[readReg2];

        if (write && (readReg3 == writeReg1)) 
            readData3 = writeData1;
        else if (write && (readReg3 == writeReg2)) 
            readData3 = writeData2;
        else 
            readData3 = registers[readReg3];

        if (write && (readReg4 == writeReg1)) 
            readData4 = writeData1;
        else if (write && (readReg4 == writeReg2)) 
            readData4 = writeData2;
        else 
            readData4 = registers[readReg4];
    end
            
endmodule
