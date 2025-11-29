`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/27/2025 03:41:56 PM
// Design Name: 
// Module Name: Display_sprite_tb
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


module Display_sprite_tb();
    reg clk;
    wire HS,VS;
    wire [11:0] vgaRGB;

    Display_sprite UUT(
        .clk(clk),
        .HS(HS),
        .VS(VS),
        .vgaRGB(vgaRGB)
    );
    
    always begin
        #5 clk = ~clk;
    end
    
    
    initial begin
        clk=0;
    end
    
endmodule