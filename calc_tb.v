`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/06/2026 06:06:30 PM
// Design Name: 
// Module Name: calc_tb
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


module calc_tb(
  );
  
    reg clk;
    reg btnc;  
    reg btnac; 
    reg btnl;  
    reg btnr;  
    reg btnd;  
    reg [15:0] sw; 

    wire [15:0] led; 

    calc uut (
        .clk(clk),
        .btnc(btnc),
        .btnac(btnac),
        .btnl(btnl),
        .btnr(btnr),
        .btnd(btnd),
        .sw(sw),
        .led(led)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $display("----------------------------------------------------------");
        $display("Time | L R D | Switch (Op2) | Operation | Exp Result | LED ");
        $display("----------------------------------------------------------");

        // 1. Reset
        btnl=0; btnr=0; btnd=0; sw=0; btnc=0; btnac=1; 
        #10 btnac=0; 
        #10 check_result(16'h0000, "Reset");

        // 2. ADD: 0 + 0x285a
        btnl=0; btnr=1; btnd=0; 
        sw = 16'h285a;
        #10 btnc=1; #10 btnc=0; 
        #10 check_result(16'h285a, "ADD");

        // 3. XOR: 0x285a ^ 0x04c8
        btnl=1; btnr=1; btnd=1;
        sw = 16'h04c8;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'h2c92, "XOR"); 

        // 4. Logical Shift Right (SRL): 0x2c92 >> 5
        btnl=0; btnr=0; btnd=0;
        sw = 16'h0005;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'h0164, "Shift Right"); 

        // 5. NOR: ~(0x0164 | 0xa085)
        btnl=1; btnr=0; btnd=1;
        sw = 16'ha085;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'h5e1a, "NOR");

        // 6. MULT: 0x5e1a * 0x07fe
        btnl=1; btnr=0; btnd=0;
        sw = 16'h07fe;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'h13cc, "MULT");

        // 7. Logical Shift Left: 0x13cc << 4
        btnl=0; btnr=0; btnd=1;
        sw = 16'h0004;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'h3cc0, "Shift Left"); 

        // 8. NAND: ~(0x3cc0 & 0xfa65)
        btnl=1; btnr=1; btnd=0;
        sw = 16'hfa65;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'hc7bf, "NAND");

        // 9. SUB: 0xc7bf - 0xb2e4
        btnl=0; btnr=1; btnd=1;
        sw = 16'hb2e4;
        #10 btnc=1; #10 btnc=0;
        #10 check_result(16'h14db, "SUB");

        $display("----------------------------------------------------------");
        $display("Simulation Finished.");
        $finish;
    end

    task check_result;
        input [15:0] expected;
        input [8*20:1] op_name;
        begin
            if (led === expected) begin
                $display("%4dns | %b%b%b |    %h    | %s |    %h    | %h | PASS", 
                         $time, btnl, btnr, btnd, sw, op_name, expected, led);
            end else begin
                $display("%4dns | %b%b%b |    %h    | %s |    %h    | %h | FAIL", 
                         $time, btnl, btnr, btnd, sw, op_name, expected, led);
            end
        end
    endtask
endmodule
