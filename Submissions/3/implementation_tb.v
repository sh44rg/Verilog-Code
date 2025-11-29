module implementation_tb();
    reg  clk;
    reg [9:0] sw;           // vector, not array
    wire [6:0] b;           // vector, not array
    wire an0, an1, an2, an3;  // outputs from UUT
    wire dp;
    reg sw10, sw11, sw12, sw13;

    implementation UUT (
        .sw(sw),
        .b(b),
        .an0(an0),
        .an1(an1),
        .an2(an2),
        .an3(an3),
        .dp(dp),
        .clk(clk),
        .sw10(sw10),
        .sw11(sw11),
        .sw12(sw12),
        .sw13(sw13)
    );
    always begin
        #5 clk = 0;
        #5 clk = 1;
    end
    initial begin
        sw10 = 1; sw11 = 0; sw12 = 0; sw13 = 0;
        sw = 10'b0000001000;  #20;
        sw10 = 0; sw11 = 1; sw12 = 0; sw13 = 1;
        sw = 10'b0000010000;  #20;
        sw10 = 0; sw11 = 0; sw12 = 1; sw13 = 0;
        sw = 10'b0010000000;  #20;
        sw10 = 0; sw11 = 0; sw12 = 0; sw13 = 1;
        sw = 10'b1000000000;  #20;
    end

endmodule
