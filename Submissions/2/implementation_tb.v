module implementation_tb();

    reg [9:0] sw;           // vector, not array
    wire [6:0] b;           // vector, not array
    wire d1EN, d2EN, d3EN, d4EN;  // outputs from UUT

    implementation UUT (
        .sw(sw),
        .b(b),
        .d1EN(d1EN),
        .d2EN(d2EN),
        .d3EN(d3EN),
        .d4EN(d4EN)
    );

    initial begin
        sw = 10'b0000000000;  #20;
        sw = 10'b0000000001;  #20;
        sw = 10'b0000000010;  #20;
        sw = 10'b0000000100;  #20;
        sw = 10'b0000001000;  #20;
        sw = 10'b0000010000;  #20;
        sw = 10'b0000100000;  #20;
        sw = 10'b0001000000;  #20;
        sw = 10'b0010000000;  #20;
        sw = 10'b0100000000;  #20;
        sw = 10'b1000000000;  #20;
    end

endmodule
