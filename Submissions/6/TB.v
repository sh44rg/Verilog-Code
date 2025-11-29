`timescale 1ns / 1ps

module controller_tb();

    // Inputs
    reg clk;
    reg rst_btn;
    reg [1:0] sw_mode;
    reg [3:0] sw_values;
    reg [9:0] sw_address;

    // Outputs
    wire [6:0] seg;
    wire [3:0] an;
    wire [15:0] vals;

    // Instantiate the Unit Under Test (UUT)
    controller UUT (
        .clk(clk),
        .rst_btn(rst_btn),
        .sw_mode(sw_mode),
        .sw_values(sw_values),
        .sw_address(sw_address),
        .seg(seg),
        .an(an),
        .vals(vals)
    );

    // Clock generation: 100MHz equivalent
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin
        // Initialize inputs
        rst_btn = 0;
        sw_mode = 2'b00;   // idle
        sw_values = 4'b0000;
        sw_address = 10'b0;


        // ---- Test 2: Default vector addition (ROM + RAM default) ----
        // let it run automatically in mode 00
        sw_mode = 2'b00;
        #500;

        // ---- Test 3: Manual write using switches ----
        sw_address = 10'd3;
        sw_values  = 4'b1010;
        sw_mode = 2'b10;  // write
        #20;
        sw_mode = 2'b01;  // back to read mode
        #50;

        // check next address
        sw_address = 10'd4;
        sw_values  = 4'b1100;
        sw_mode = 2'b10;
        #20;
        sw_mode = 2'b01;
        #50;

        // ---- Test 4: Increment operation ----
        sw_mode = 2'b11;  // increment B and update C
        #20;
        sw_mode = 2'b01;  // back to read mode
        #50;

        // ---- Test 5: Observe display blanking in idle ----
        sw_mode = 2'b00;
        #200;

    end

endmodule