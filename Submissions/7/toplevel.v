module top_level
#(
    parameter MAX_NODES = 32,
    parameter ADDRESS_WIDTH = 6
)
(
    input [7:0] sw_vals,
    input [2:0] sw_ops,
    input btnc,
    input clk,
    output dp,
    output [1:0] led,
    output [6:0] sevenseg,
    output [3:0] ano
);
    assign dp=1;
    reg [7:0] data [MAX_NODES:0];

    reg [ADDRESS_WIDTH:0] next_node_ptr [MAX_NODES-1:0];
    reg [MAX_NODES-1:0] free;
    reg [ADDRESS_WIDTH-1:0] num_nodes;

    reg [ADDRESS_WIDTH-1:0] head_add;
    reg [ADDRESS_WIDTH-1:0] tail_add;
    wire [ADDRESS_WIDTH-1:0] next_free_add;
    reg [ADDRESS_WIDTH-1:0] current_value_add;
    reg [ADDRESS_WIDTH-1:0] parent_current_value_add;
    reg oflo;
    reg uflo;

    assign led[0] = uflo;
    assign led[1] = oflo;
    next_free_address nfa_inst(
      .free(free),
      .nfa(next_free_add)
    );
/*
    current_value_address cva_inst(
      .value(sw_vals),
      .data(data),
      .next_node_ptr(next_node_ptr),
      .clk(clk),
      .head_add(head_add),

      .current_value_add(current_value_add),
      .parent_current_value_add(parent_current_value_add)
    );

    tail_address ta_inst(
      .head_add(head_add),
      .next_node_ptr(next_node_ptr),
      .clk(clk),
      .tail_add(tail_add)
    );
*/
    wire debounced_rst;



/*
    debounce debounce_mod (
        .clk(clk),
        .sw_raw(btnc),
        .pulse_wire(debounced_rst)
    );
*/
    reg [2:0] sw_ops_stag;
    reg [2:0] sw_ops_edge;
    reg [7:0] sw_vals_edge;
    reg [7:0] sw_vals_stag;

    assign debounced_rst = btnc;

    reg [ADDRESS_WIDTH-1:0] curr_add;

//------------------------------------------------
//    always @(posedge clk) begin
//        if(next_node_ptr[curr_add]) begin
//          curr_add <= next_node_ptr[curr_add];
//        end
//        else begin
//          tail_add <= curr_add;
//          curr_add <= head_add;
//        end
//    end
//--------------------------------------------------
  reg [ADDRESS_WIDTH:0] current_node;
  reg [ADDRESS_WIDTH:0] parent_current_node;
    reg [ADDRESS_WIDTH-1:0] temp;
    reg [26:0] cnt;
    reg [7:0] vals;
    integer i;
    reg blank_reg=1;
    assign blank = blank_reg;
    reg foundelem=0;

//----------------------------------------------------

    always @(posedge clk) begin
        if(sw_ops_edge || sw_vals_edge) begin
            case(sw_ops)
                3'd0, 3'd1, 3'd2, 3'd3: begin
                    //Default
                    //flag <= 0;
                end
                3'd4: begin
                    //insert at head
                    current_node <= head_add;
                    if(next_free_add == MAX_NODES) begin
                      oflo<=1;
                    end
                    else if(num_nodes == 0) begin
                      free[0]<=0;
                      data[1] <= sw_vals;
                      head_add <= 0;
                      num_nodes <= 1;
                    end
                    else begin
                      num_nodes <= num_nodes+1;
                      head_add <= next_free_add;
                      next_node_ptr[next_free_add] <= head_add;
                      free[next_free_add] <= 0;
                      data[next_free_add + 1] <= sw_vals;
                    end

                end
                3'd5: begin
                    //insert at tail
                    current_node <= head_add;
                    if(next_free_add == MAX_NODES) begin
                      oflo<=1;
                    end
                    else if(num_nodes == 0) begin
                      free[0]<=0;
                      data[1] <= sw_vals;
                      head_add <= 1;
                      num_nodes <= 1;
                    end
                    else begin
                      num_nodes <= num_nodes+1;
                      next_node_ptr[tail_add] <= next_free_add;
                      free[next_free_add] <= 0;
                      data[next_free_add + 1] <= sw_vals;
                    end

                end
                3'd6: begin
                    //delete
                    if( num_nodes == 0) begin
                      uflo <= 1;
                    end
                    else if (current_value_add == MAX_NODES+1) begin
                        //EXIT
                    end
                    else begin
                      num_nodes <= num_nodes-1;
                      if(current_value_add == head_add) begin
                        head_add <= next_node_ptr[head_add];
                        free[head_add] <= 1;
                        data[head_add] <= 0;
                      end
                      else begin
                        data[current_value_add+1] <= 0;
                        free[current_value_add] <= 1;
                        next_node_ptr[parent_current_value_add] <= next_node_ptr[current_value_add];
                      end
                      //curr_state <= IDLE;
                    end

                end
                3'd7: begin
                    //traverse
                    blank_reg <=0;
                    cnt<=cnt+1;
                    if(temp != tail_add && cnt == (1<<25)) begin
                       vals <= data[temp+1];
                       temp<=next_node_ptr[temp];
                    end
                    else begin
                        //curr_state<=IDLE;
                        temp <= head_add;
                    end

                end
            endcase
        end
        else begin
            // flag <=0 ;
            //if(flag^flag_offset) current_node <= head_add;
            if((current_node == tail_add && data[current_node+1]!=sw_vals) || current_node == MAX_NODES+1) begin
                current_node <= MAX_NODES+1;
            end
            else if(data[current_node+1] == sw_vals) begin
                parent_current_value_add <= parent_current_node;
                current_value_add <= current_node;
                current_node <= head_add;
            end
            else begin
              current_node <= next_node_ptr[current_node];
              parent_current_node <= current_node;
            end

            //flag_offset <= flag;
        end
        if (debounced_rst) begin
            // reset all arrays and pointers
            blank_reg <= 0;
            head_add <= 1;
            num_nodes <= 0;
            oflo <= 0;
            uflo <= 0;
            temp <= 0;
            cnt <= 0;
            for (i = 0; i < MAX_NODES; i = i + 1) begin
                free[i] <= 1;
                data[i+1] <= 0;
                next_node_ptr[i] <= 0;
            end
        end
    end

// TODO: if the next free address is determined via clock cycles then change the frequency at which FSM operates as NFA/TA/CVA may not be updated


    always @(posedge clk) begin

        sw_ops_stag <= sw_ops;
        sw_ops_edge <= sw_ops_stag^sw_ops;
        sw_vals_stag <= sw_vals;
        sw_vals_edge <= sw_vals_stag^sw_vals;

                if(next_node_ptr[curr_add]) begin
                        curr_add <= next_node_ptr[curr_add];
                end
                else begin
                tail_add <= curr_add;
                curr_add <= head_add;
                end

    end
sevenseg ssg(
    .clk(clk),
    .rst(debounced_rst),
    .blank(blank),
    .vals(vals),
    .ano(ano),
    .sevenseg(sevenseg)
);


endmodule
/*

 input clk,
    input rst,            // Debounced reset signal
    input blank,          // Signal to turn off the display
    input [15:0] vals,    // 16-bit value to display (4x 4-bit nibbles)
    output reg [3:0] ano, // Anode control (active low)
    output reg [6:0] sevenseg
*/


module next_free_address #(
    parameter MAX_NODES = 32,
    parameter ADDRESS_WIDTH = 6
)
(
    input  wire [MAX_NODES-1:0] free,
    output reg [ADDRESS_WIDTH-1:0] nfa
);

    integer i;
    always @(*) begin
        nfa = MAX_NODES;
        for (i = 0; i < MAX_NODES; i = i + 1) begin

            if (free[i] == 1 && nfa == MAX_NODES) begin
                nfa = i;
            end
        end
    end
endmodule
/*
module tail_address #(
    parameter MAX_NODES = 32,
    parameter ADDRESS_WIDTH = 6
)
(
    input wire [ADDRESS_WIDTH-1:0] head_add,
    input  wire [ADDRESS_WIDTH-1:0] next_node_ptr [MAX_NODES-1:0],
    input  wire clk,
    output wire [ADDRESS_WIDTH-1:0] tail_add
);
    reg [ADDRESS_WIDTH-1:0] curr_add;

    always @(posedge clk) begin
        if(next_node_ptr[curr_add]) begin
          curr_add <= next_node_ptr[curr_add];
        end
        else begin
          tail_add <= curr_add;
          curr_add <= head_add;
        end
    end

endmodule

module current_value_address #(
  parameter MAX_NODES = 32,
  parameter ADDRESS_WIDTH = 6
)
(
  input wire [7:0] value,
  input wire [7:0] data [MAX_NODES:0],
  // [8*MAX_NODES-1:0]
  input wire [ADDRESS_WIDTH-1:0] next_node_ptr [MAX_NODES-1:0],
  input wire [ADDRESS_WIDTH-1:0] head_add,
  input wire clk,
  output wire [ADDRESS_WIDTH-1:0] current_value_add,
  output wire [ADDRESS_WIDTH-1:0] parent_current_value_add
);
  reg [ADDRESS_WIDTH-1:0] current_node;
  reg [ADDRESS_WIDTH-1:0] parent_current_node;

  always @(posedge clk) begin
    if(data[current_node+1] == value) begin
        parent_current_value_add <= parent_current_node;
        current_value_add <= current_node;
        current_node <= head_add;
    end
    else begin
      current_node <= next_node_ptr[current_node];
      parent_current_node <= current_node;
    end
  end

endmodule

*/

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
    input [7:0] vals,    // 16-bit value to display (4x 4-bit nibbles)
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
//                2'd2: begin ano <= 4'b1011; sevenseg <= map[vals[11:8]]; end
//                2'd3: begin ano <= 4'b0111; sevenseg <= map[vals[15:12]]; end
            endcase
        end
    end

endmodule