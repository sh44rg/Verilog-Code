module implementation(
  input  wire [9:0] sw,
  input  wire       sw12_raw,
  input  wire       rst,
  output wire [15:0] led,
  input  wire       clk,
  output wire [3:0]  ano,
  output wire [6:0]  sevenseg,
  output wire        dp
);

  reg  [7:0]  b;
  reg  [7:0]  c;
  reg  [15:0] a;

  //Reset and Overflow flags (triggered when HIGH)
  reg  reset;
  reg  overflow;

//Anode values(triggered when LOW) and used for display
  wire [3:0]  an_val;
  wire [6:0]  sevenseg_val;
// Debounced pulse value from sw12_raw
  wire accumulator_pulse;

  assign sevenseg = sevenseg_val;
  assign ano = an_val;
  assign led = a;

//Flag to activate the display
  assign dp = 1'b1;

  //Using concatenation operator ({.}) to create a 17 bit wire that can be used to check for overflows.
  wire [16:0] next_sum = {1'b0, a} + (b * c);


  always @(posedge clk) begin
    if (rst) begin
      reset <= 1'b1;
      a <= 16'd0;
      b <= 8'd0;
      c <= 8'd0;
      overflow <= 1'b0;
    end else begin
      reset <= 1'b0;

//Assigns input to b when SW10 is toggled ON
      if (sw[8]) b <= sw[7:0];
//Assigns input to c when SW11 is toggled ON
      if (sw[9]) c <= sw[7:0];

      if (accumulator_pulse) begin
        a <= next_sum[15:0];

        overflow <= overflow | next_sum[16]; //Sticky value, stays until RESET
        if(overflow==1) begin
            a<=16'b0;
        end
      end
    end
  end

//Instatiates display_reset_and_overflow and debounce modules

  display_reset_and_overflow (
    .clk(clk),
    .reset(reset),
    .overflow(overflow),
    .sevenseg_val(sevenseg_val),
    .an_val(an_val)
  );
  debounce (
    .clk(clk),
    .sw_raw(sw12_raw),
    .pulse(accumulator_pulse)
  );

endmodule


module display_reset_and_overflow (
  input  wire clk,
  input  wire reset,
  input  wire overflow,
  output reg [6:0] sevenseg_val,
  output reg [3:0] an_val
);

  reg [31:0] reset_timer = 0;

  always @(posedge clk) begin
    if (reset) begin
      reset_timer <= 33'd5000000000; //Sets timer for 5 seconds
    end else if (reset_timer != 0) begin
      reset_timer <= reset_timer - 1; //Decrements by 1 each clock cycle
    end
  end

  reg [16:0] scan_cnt = 17'd0;
  reg [1:0] active_anode = 2'd0;

  always @(posedge clk) begin
    scan_cnt <= scan_cnt + 1'b1;

    if (scan_cnt == 17'd99_999) begin //changes the active anode after a fixed time
      scan_cnt <= 17'd0;
      active_anode <= (active_anode == 2'd3) ? 2'd0 : (active_anode + 2'd1); 
    end
  end

  always @(posedge clk) begin
    an_val <= 4'b1111;
    an_val[active_anode] <= 1'b0;
  end

  always @* begin
    if (reset_timer != 0) begin
      case (active_anode) // NOT(~) operator used as anodes are activated when LOW
        2'd0: sevenseg_val = ~(7'b0101101); //t
        2'd1: sevenseg_val = ~(7'b1101011); //S
        2'd2: sevenseg_val = ~(7'b0001100); //r 
        2'd3: sevenseg_val = ~(7'b0001000); //-
        default: sevenseg_val = ~(7'b000_0000);
      endcase
    end else if (overflow) begin
      case (active_anode)
    2'd0: sevenseg_val = ~7'b1110111; //O
    2'd1: sevenseg_val = ~7'b0100101; //L
    2'd2: sevenseg_val = ~7'b1101100; //F
    2'd3: sevenseg_val = ~7'b1110111; //O
      endcase
    end else begin
      sevenseg_val = ~7'b000_0000; //Blank
    end
  end
endmodule


module debounce(
  input  wire clk,
  input  wire sw_raw,
  output reg  pulse
);
  reg sw_meta = 1'b0, sw_sync = 1'b0;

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