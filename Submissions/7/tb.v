`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 10/25/2025 12:13:17 AM
// Design Name:
// Module Name: tb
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


module tb();
    reg [7:0] sw_vals;
    reg[2:0] sw_ops;
    reg btnc;
    reg clk;
    wire dp;
    wire [6:0] sevenseg;
    wire [1:0] led;

    top_level uut(
        .sw_ops(sw_ops),
        .sw_vals(sw_vals),
        .btnc(btnc),
        .clk(clk),
        .dp(dp),
        .led(led),
        .sevenseg(sevenseg)
    );

always #1 clk = ~clk;



    initial begin
        $dumpfile("ass7_wave.vcd");   // name of the VCD file to generate
        $dumpvars(0, tb);            // dump all signals in testbench hierarchy

        clk = 0;
        btnc = 1;
        #50;
        btnc=0;

        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #30;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 4;
        #300;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
        sw_ops=0;
        #300;
        sw_vals=1;
        sw_ops = 6;
        #300;
    end

endmodule