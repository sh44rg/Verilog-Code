`timescale 1ns / 1ps



module controller(
    input  [3:0] sw_values,    // SW3-SW0: 4-bit input for writing to RAM B
    input  [9:0] sw_address,   // SW13-SW4: 10-bit address from user
    input  [1:0] sw_mode,      // SW15-SW14: 2-bit mode selection
    input  btnc,           // Center button for reset
    input  clk,            // System clock 
    output [6:0] sevenseg,     // 7-segment display segments
    output [3:0] ano,          // 4-bit anode control for the 7-segment display
    output dp              // Decimal point control
);

    // Internal Wires and Registers
    wire debounced_rst;      // Debounced reset signal from BTNC
    reg  [9:0] calc_addr = 0; // Address for background A+B=C calculation
    wire [9:0] address;        // Final address bus to memories

    wire [3:0] data_out_A;     // 4-bit data from ROM A
    reg  [3:0] data_in_B;      // 4-bit data to be written into RAM B
    wire [3:0] data_out_B;     // 4-bit data from RAM B
    wire [4:0] data_in_C;      // 5-bit data to be written into RAM C (result)
    wire [4:0] data_out_C;     // 5-bit data from RAM C

    wire we_ram_b;           // Write enable for RAM B
    wire we_ram_c;           // Write enable for RAM C

    wire [15:0] display_vals; // 16-bit value to be shown on the display
    wire blank_display;      // Signal to tell the sevenseg module to turn off

    reg [1:0] sw_mode_prev;   // Register to store the previous mode
    always @(posedge clk) begin
        sw_mode_prev <= sw_mode;
    end

    wire single_shot_write = (sw_mode == 2'b10) && (sw_mode_prev != 2'b10);
    wire single_shot_increment = (sw_mode == 2'b11) && (sw_mode_prev != 2'b11);

    // Logic Assignments

    assign address = (sw_mode == 2'b01 || sw_mode == 2'b10 || sw_mode == 2'b11) ? sw_address : calc_addr;

    assign we_ram_b = single_shot_write || single_shot_increment;


    assign we_ram_c = (sw_mode == 2'b00) || (sw_mode == 2'b01);

    assign data_in_C = {1'b0, data_out_A} + {1'b0, data_out_B};


    assign display_vals = { {12'b0, data_out_C[4]}, data_out_C[3:0], data_out_B, data_out_A };

    assign blank_display = (sw_mode == 2'b00);
    assign dp = 1'b1; // Off


    always @(posedge clk) begin
        if (debounced_rst) begin
            calc_addr <= 0;
        end else begin
            calc_addr <= (calc_addr == 1023) ? 0 : calc_addr + 1;
        end
    end

    always @(posedge clk) begin
        if (single_shot_write) begin
            data_in_B <= sw_values;       // Latch switch value on write pulse
        end else if (single_shot_increment) begin
            data_in_B <= data_out_B + 1;  // Latch incremented value on increment pulse
        end
    end

    // Module Instantiations

    dist_mem_gen_0 A ( .clk(clk), .a(address), .qspo(data_out_A) );
    dist_mem_gen_1 B ( .clk(clk), .we(we_ram_b), .a(address), .d(data_in_B), .qspo(data_out_B) );
    dist_mem_gen_2 C ( .clk(clk), .we(we_ram_c), .a(address), .d(data_in_C), .qspo(data_out_C) );

    // Seven-segment display driver
    sevenseg display (
        .clk(clk),
        .rst(debounced_rst),
        .blank(blank_display), // New input to control blanking
        .vals(display_vals),
        .ano(ano),
        .sevenseg(sevenseg)
    );

    // Push-button debouncer
    debounce debounce_mod (
        .clk(clk),
        .sw_raw(btnc),
        .pulse_wire(debounced_rst)
    );

endmodule


module debounce(
  input  wire clk,
  input  wire sw_raw,
  output wire  pulse_wire
);
  reg sw_meta = 1'b0, sw_sync = 1'b0;
    reg pulse;
  assign pulse_wire = pulse;
  always @(posedge clk) begin
    sw_meta <= sw_raw;
    sw_sync <= sw_meta;
  end

//sw_meta and sw_sync are 2 clock cycle values of sw_raw apart

  reg [3:0] cnt = 4'b0;
  reg stable = 1'b0;

  always @(posedge clk) begin
    if (sw_sync == stable) begin
      cnt <= 4'd0;
    end else begin
      cnt <= cnt + 4'b1;
      if (cnt==4'b0101) begin //waits for 5 clock cycles to ensure stability of the input
        stable <= sw_sync;  //Sets stable to the synchronized value of sw12
        cnt <= 4'd0;
      end
    end
  end

  reg stable_d = 1'b0;
  always @(posedge clk) begin
    stable_d <= stable;
    pulse <= (stable & ~stable_d);
  end
  //Generates a 1 cycle wide pulse when the "true" positive edge of clock is detected after all the bounces
endmodule


module sevenseg(
    input clk,
    input rst,            // Debounced reset signal
    input blank,          // Signal to turn off the display
    input [15:0] vals,    // 16-bit value to display (4x 4-bit nibbles)
    output reg [3:0] ano, // Anode control (active low)
    output reg [6:0] sevenseg // Segment control (active low)
);

    wire [6:0] map [0:15];
    assign map[0]  = 7'b1000000; // 0
    assign map[1]  = 7'b1111001; // 1
    assign map[2]  = 7'b0100100; // 2
    assign map[3]  = 7'b0110000; // 3
    assign map[4]  = 7'b0011001; // 4
    assign map[5]  = 7'b0010010; // 5
    assign map[6]  = 7'b0000010; // 6
    assign map[7]  = 7'b1111000; // 7
    assign map[8]  = 7'b0000000; // 8
    assign map[9]  = 7'b0010000; // 9
    assign map[10] = 7'b0001000; // A
    assign map[11] = 7'b0000011; // b
    assign map[12] = 7'b1000110; // C
    assign map[13] = 7'b0100001; // d
    assign map[14] = 7'b0000110; // E
    assign map[15] = 7'b0001110; // F

    reg [1:0] current_digit_idx = 0;


    reg [35:0] reset_timer = 64'd0;
    reg rst_display_active = 0;

    reg [15:0] refresh_counter = 0;

    // Reset timer logic
    always @(posedge clk) begin
        if (rst) begin
            rst_display_active <= 1;
            reset_timer <= 0;
        end else if (rst_display_active && reset_timer < 64'd500000000) begin
            reset_timer <= reset_timer + 1;
        end else begin
            rst_display_active <= 0;
        end
    end

    // Display multiplexing logic
    always @(posedge clk) begin
        refresh_counter <= refresh_counter + 1;
        if (refresh_counter == 0) begin
             current_digit_idx <= current_digit_idx + 1;
        end

        if (rst_display_active) begin
            case (current_digit_idx)
                2'd0: begin ano <= 4'b1110; sevenseg <= 7'b0000111; end
                2'd1: begin ano <= 4'b1101; sevenseg <= 7'b0010010; end
                2'd2: begin ano <= 4'b1011; sevenseg <= 7'b0101111; end
                2'd3: begin ano <= 4'b0111; sevenseg <= 7'b0111111; end
            endcase

        end else if (blank) begin
            ano <= 4'b1111; // All anodes off
            sevenseg <= 7'b1111111; // All segments off
   
        end else begin
            case (current_digit_idx)
                2'd0: begin ano <= 4'b1110; sevenseg <= map[vals[3:0]]; end
                2'd1: begin ano <= 4'b1101; sevenseg <= map[vals[7:4]]; end
                2'd2: begin ano <= 4'b1011; sevenseg <= map[vals[11:8]]; end
                2'd3: begin ano <= 4'b0111; sevenseg <= map[vals[15:12]]; end
            endcase
        end
    end

endmodule          