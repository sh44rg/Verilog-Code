`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 08/25/2025 12:58:31 PM
// Design Name:
// Module Name: testbench_tb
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


module debouncing_tb();


reg clk;
reg sw12;
wire pulse;

debounce UUT (
    .sw_raw(sw12),
    .clk(clk),
    .pulse(pulse)
);

    initial begin
        clk = 0;
        forever #1 clk = ~clk;  
    end
    initial begin

        sw12 = 0;

        #20
//test case 1
        sw12 = 1;
        #5;
        sw12=0;
        #2;
        sw12=1;
        #30;
        sw12=0;
        #2;
        sw12=1;
        #5;
        sw12=0;
        #2;
        sw12=1;
        #5;
        sw12=0;


        #20;
//test case 2
        //ON Bounce #1
        sw12 = 1;
        #2;
        sw12=0;
        #5;
        //ON Bounce #2
        sw12=1;
        #2;
        sw12=0;
        #5;
        //Actual switch
        sw12=1;
        #30;

        //OFF Bounce #1
        sw12=0;
        #5;
        sw12=1;
        #2;
        //OFF Bounce #2
        sw12=0;
        #5;
        sw12=1;
        #2;
        sw12=0;

        #20;
//test case 3
        //ON Bounce #1
        sw12 = 1;
        #5;
        sw12=0;
        #5;
        //ON Bounce #2
        sw12=1;
        #5;
        sw12=0;
        #5;
        //Actual switch
        sw12=1;
        #40;

        //OFF Bounce #1
        sw12=0;
        #5;
        sw12=1;
        #5;
        //OFF Bounce #2
        sw12=0;
        #5;
        sw12=1;
        #5;
        sw12=0;

        #20;
//test case 4
        //ON Bounce #1
        sw12 = 1;
        #2;
        sw12=0;
        #2;
        //ON Bounce #2
        sw12=1;
        #2;
        sw12=0;
        #2;
        //ON Bounce #3
        sw12=1;
        #2;
        sw12=0;
        #2;
        //Actual switch
        sw12=1;
        #40;

        //OFF Bounce #1
        sw12=0;
        #2;
        sw12=1;
        #2;
        //OFF Bounce #2
        sw12=0;
        #2;
        sw12=1;
        #2;
        //OFF Bounce #3
        sw12=0;
        #2;
        sw12=1;
        #2;

        sw12=0;


    end



endmodule