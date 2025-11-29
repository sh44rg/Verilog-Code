module implementation(
    input  [9:0] sw,
    output reg [6:0] b,
    output       d1EN,
    output       d2EN,
    output       d3EN,
    output       d4EN
);
    assign d1EN = 1'b0;
    assign d2EN = 1'b1;
    assign d3EN = 1'b1;
    assign d4EN = 1'b1;

    always @* begin
        if (sw[9])       b = 7'b0000100;
        else if (sw[8])  b = 7'b0000000;
        else if (sw[7])  b = 7'b0101101;
        else if (sw[6])  b = 7'b0010000;
        else if (sw[5])  b = 7'b0010100;
        else if (sw[4])  b = 7'b1000101;
        else if (sw[3])  b = 7'b0100100;
        else if (sw[2])  b = 7'b0100010;
        else if (sw[1])  b = 7'b1101101;
        else if (sw[0])  b = 7'b0001000;
        else             b = 7'b1111111;
    end
endmodule
