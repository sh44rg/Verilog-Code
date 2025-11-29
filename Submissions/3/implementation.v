`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/18/2025 01:05:33 PM
// Design Name: 
// Module Name: implementation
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


module implementation(
    input clk,
    input [9:0] sw,
    input sw10,
    input sw11,
    input sw12, 
    input sw13,
    output reg [6:0] b,
    output an0,
    output an1,
    output an2,
    output an3,
    output dp
    );
reg [9:0] dataout1, dataout2, dataout3, dataout4;
reg [16:0] counter = 0;
reg [1:0] active_anode = 0;
always @(posedge clk) begin
    if (sw10) begin
        dataout1[9:0]=sw[9:0];
    end
    if (sw11) begin
        dataout2[9:0] = sw[9:0];
    end
    if (sw12) begin
        dataout3[9:0] = sw[9:0];
    end
    if (sw13) begin
        dataout4[9:0] = sw[9:0];
    end
end


always @(posedge clk) begin
    counter <= counter + 1;
    if (counter == 17'd99999) begin
        counter <= 0;
        active_anode <= (active_anode == 2'd3) ? 2'd0 : active_anode + 1;
    end
end
assign an0 = ~(active_anode == 2'd0);
assign an1 = ~(active_anode == 2'd1);
assign an2 = ~(active_anode == 2'd2);
assign an3 = ~(active_anode == 2'd3);
always @(*) begin
    case (active_anode)
        2'd0: begin
            if (dataout1[9])       b = 7'b0000100;
            else if (dataout1[8])  b = 7'b0000000;
            else if (dataout1[7])  b = 7'b0101101;
            else if (dataout1[6])  b = 7'b0010000;
            else if (dataout1[5])  b = 7'b0010100;
            else if (dataout1[4])  b = 7'b1000101;
            else if (dataout1[3])  b = 7'b0100100;
            else if (dataout1[2])  b = 7'b0100010;
            else if (dataout1[1])  b = 7'b1101101;
            else if (dataout1[0])  b = 7'b0001000;
            else                   b = 7'b1111111;
        end
        2'd1: begin
            if (dataout2[9])       b = 7'b0000100;
            else if (dataout2[8])  b = 7'b0000000;
            else if (dataout2[7])  b = 7'b0101101;
            else if (dataout2[6])  b = 7'b0010000;
            else if (dataout2[5])  b = 7'b0010100;
            else if (dataout2[4])  b = 7'b1000101;
            else if (dataout2[3])  b = 7'b0100100;
            else if (dataout2[2])  b = 7'b0100010;
            else if (dataout2[1])  b = 7'b1101101;
            else if (dataout2[0])  b = 7'b0001000;
            else                   b = 7'b1111111;
        end
        2'd2: begin
            if (dataout3[9])       b = 7'b0000100;
            else if (dataout3[8])  b = 7'b0000000;
            else if (dataout3[7])  b = 7'b0101101;
            else if (dataout3[6])  b = 7'b0010000;
            else if (dataout3[5])  b = 7'b0010100;
            else if (dataout3[4])  b = 7'b1000101;
            else if (dataout3[3])  b = 7'b0100100;
            else if (dataout3[2])  b = 7'b0100010;
            else if (dataout3[1])  b = 7'b1101101;
            else if (dataout3[0])  b = 7'b0001000;
            else                   b = 7'b1111111;
        end
        2'd3: begin
            if (dataout4[9])       b = 7'b0000100;
            else if (dataout4[8])  b = 7'b0000000;
            else if (dataout4[7])  b = 7'b0101101;
            else if (dataout4[6])  b = 7'b0010000;
            else if (dataout4[5])  b = 7'b0010100;
            else if (dataout4[4])  b = 7'b1000101;
            else if (dataout4[3])  b = 7'b0100100;
            else if (dataout4[2])  b = 7'b0100010;
            else if (dataout4[1])  b = 7'b1101101;
            else if (dataout4[0])  b = 7'b0001000;
            else                   b = 7'b1111111;
        end
    endcase
end


endmodule