`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/04/2025 01:16:18 PM
// Design Name: 
// Module Name: AND_gate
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
module main(input a, input b, input d, input e, input g, output c, output f, output h);
    AND_gate AND (
        .a(a),
        .b(b),
        .c(c));
    OR_gate OR(
        .d (d),
        .e (e),
        .f (f)
    );
    NOT_gate NOT(
        .g(g),
        .h(h)
    );
endmodule

module AND_gate(input a, input b, output c);
    assign c=a&b;
endmodule

module OR_gate(input d, input e, output f);
    assign f=d|e;
endmodule

module NOT_gate(input g, output h);
    assign h=~g;
endmodule