`timescale 1ns / 1ps

module DotProduct_tb;

    // Inputs
    reg [7:0] sw_inp;
    reg [1:0] sw_ind;
    reg [1:0] sw_r;
    reg [1:0] sw_w;
    reg       rst;
    reg       clk;

    // Outputs
    wire [15:0] led;
    wire [3:0]  ano;
    wire [6:0]  sevenseg;
    wire        dp;

    // Instantiate the Unit Under Test (UUT)
    DotProduct uut (
        .sw_inp(sw_inp), 
        .sw_ind(sw_ind), 
        .sw_r(sw_r), 
        .sw_w(sw_w), 
        .rst(rst), 
        .clk(clk), 
        .led(led), 
        .ano(ano), 
        .sevenseg(sevenseg), 
        .dp(dp)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns period, 100MHz clock
    end

    // Test sequence
    initial begin
        // For waveform viewing
        $dumpfile("DotProduct_tb.vcd");
        $dumpvars(0, DotProduct_tb);

        // 1. Initialize Inputs and Test Reset
        sw_inp = 8'h00;
        sw_ind = 2'b00;
        sw_r   = 2'b00;
        sw_w   = 2'b00;
        rst    = 1'b1;
        
        $display("T=%0t: Applying reset.", $time);
        #20; // Hold reset for 2 clock cycles
        
        rst = 1'b0;
        $display("T=%0t: Releasing reset.", $time);
        #10;

        // 2. Load Vector A = {10, 2, 8, 5}
        $display("T=%0t: Loading vector A.", $time);
        sw_w = 2'b01; // Enable write for vector A
        
        // Load A[0] = 10
        #40;
        sw_ind = 2'd0; sw_inp = 8'd10; #10;
        // Load A[1] = 2
        sw_ind = 2'd1; sw_inp = 8'd2; #10;
        // Load A[2] = 8
        sw_ind = 2'd2; sw_inp = 8'd8; #10;
        // Load A[3] = 5
        sw_ind = 2'd3; sw_inp = 8'd5; #10;
        
        sw_w = 2'b00; // Disable write
        #10;

        // 3. Load Vector B = {4, 15, 3, 7}
        $display("T=%0t: Loading vector B.", $time);
        sw_w = 2'b10; // Enable write for vector B
        
        // Load B[0] = 4
        sw_ind = 2'd0; sw_inp = 8'd4; #10;
        // Load B[1] = 15
        sw_ind = 2'd1; sw_inp = 8'd15; #10;
        // Load B[2] = 3
        sw_ind = 2'd2; sw_inp = 8'd3; #10;
        // Load B[3] = 7
        sw_ind = 2'd3; sw_inp = 8'd7; #10;

        sw_w = 2'b00; // Disable write
        
        // The MAC should start automatically now.
        $display("T=%0t: All vectors loaded. Waiting for dot product calculation.", $time);
        
        // The MAC takes 4 cycles to accumulate. Wait for it to finish.
        #100;

        // 4. Verification
        $display("T=%0t: Verification.", $time);
        if (led === 16'd129) begin
            $display("SUCCESS: Dot product is correct (129).");
        end else begin
            $display("FAILURE: Dot product is incorrect. Expected 129, got %d.", led);
        end

        #20;
        $display("T=%0t: Test finished.", $time);
        $finish;
    end

endmodule
