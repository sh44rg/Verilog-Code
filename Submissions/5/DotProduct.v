// DotProduct.v
module DotProduct(
    input  wire [7:0] sw_inp,
    input  wire [1:0] sw_ind,
    input  wire [1:0] sw_r,
    input  wire [1:0] sw_w,
    input  wire       rst,
    input  wire       clk,
    output wire [15:0] led,
    output wire [3:0]  ano,
    output wire [6:0]  sevenseg,
    output wire        dp
);
     

    wire [31:0] A_vect_flat; // Flattened output for `A`
    wire [31:0] B_vect_flat; // Flattened output for `B`
    reg [7:0] A [3:0];       // 4 elements of 8 bits each
    reg [7:0] B [3:0];
    reg [3:0] A_written, B_written;
    reg [15:0] dotpdt;
    wire [15:0] dotpdt_wire;
    reg overflow;
    wire overflow_wire;
    reg [1:0] counter;
    reg dotpdt_computed;
    wire initiate_mac, mac_enable;
    reg [15:0] led_reg;
    assign led = led_reg;
    
    //Debouncing logic
    reg [19:0] debounce_counter = 20'd0;
    localparam DEBOUNCE_LIMIT = 20'd1;
    reg rst_synced1, rst_synced2;
    reg hard_reset; // reset signal that is debounced

    always @(posedge clk) begin
        rst_synced1 <= rst;
        rst_synced2 <= rst_synced1;
//        if(counter==0) dotpdt = 16'b

        if (rst_synced2 != hard_reset) begin
            debounce_counter <= 0;
        end else if (debounce_counter < DEBOUNCE_LIMIT) begin
            debounce_counter <= debounce_counter + 1;
        end

        if (debounce_counter == DEBOUNCE_LIMIT) begin
            hard_reset <= rst_synced2;
        end
    end

    // 2. Create a one-cycle trigger on the rising edge of the debounced reset.
    reg hard_reset_dly;
    wire rst_trigger;
    always @(posedge clk) begin
        hard_reset_dly <= hard_reset;
    end
    assign rst_trigger = hard_reset && ~hard_reset_dly;

    // 3. Use the trigger to start a 5-second timer for the display.
    reg [28:0] reset_timer;
    localparam TIMER_5_SECONDS = 29'd500_000_000;
    reg display_reset_active; // This signal is ONLY for the display module.

    always @(posedge clk) begin
        if (rst_trigger) begin
            display_reset_active <= 1'b1;
            reset_timer <= 0;
        end else if (display_reset_active) begin
            if (reset_timer < TIMER_5_SECONDS - 1) begin
                reset_timer <= reset_timer + 1;
            end else begin
                display_reset_active <= 1'b0; // Timer finished.
            end
        end
    end

    // Flatten arrays for output ports
    assign A_vect_flat = {A[3], A[2], A[1], A[0]};
    assign B_vect_flat = {B[3], B[2], B[1], B[0]};

    assign mac_enable = (A_written == 4'b1111) && (B_written == 4'b1111);

    wire is_computing = mac_enable && ~dotpdt_computed;
    wire [7:0] mac_inp_b = (is_computing) ? A[counter] : 8'b0;
    wire [7:0] mac_inp_c = (is_computing) ? B[counter] : 8'b0;
    assign initiate_mac = is_computing && (counter == 0);


    MAC U_MAC (
        .rst(rst),
        .clk(clk),
        .b(mac_inp_b),
        .c(mac_inp_c),
        .initiate_mac(initiate_mac),
        .a(dotpdt_wire),
        .overflow(overflow_wire)
    );

    integer i; // Declare integer for loop
    always @(posedge clk) begin
        if (hard_reset) begin // USE THE IMMEDIATE DEBOUNCED RESET
            A_written <= 4'b0;
            B_written <= 4'b0;
            dotpdt_computed <= 1'b0;
            dotpdt<=16'd0;
            counter <= 2'b00;
            // FIX: Reset unpacked arrays using a for loop
            for (i = 0; i < 4; i = i + 1) begin
                A[i] <= 8'b0;
                B[i] <= 8'b0;
            end
            dotpdt <= 16'b0;
        end else begin
            // Vector Write Logic
            if (sw_w[0]) begin 
                A_written[sw_ind] <= 1'b1; 
                A[sw_ind] <= sw_inp; 
                dotpdt_computed <= 1'b0;
            end
            if (sw_w[1]) begin 
                B_written[sw_ind] <= 1'b1; 
                B[sw_ind] <= sw_inp; 
                dotpdt_computed <= 1'b0;
            end

            // MAC Counter and State Logic
            if (is_computing) begin
                if (counter < 2'b11) begin
                    counter <= counter + 1;
                end else begin
                    counter <= 0; 
                    dotpdt <= 16'd0;
                    dotpdt_computed <= 1'b1;
                end
            end
        end
        if (hard_reset) begin // USE THE IMMEDIATE DEBOUNCED RESET
            dotpdt <= 16'b0;
            overflow <= 1'b0;
            led_reg <= 16'b0;
            dotpdt <= 16'b0;
        end else begin
            dotpdt <= dotpdt_wire;
            overflow <= overflow_wire;
            led_reg <= dotpdt;
        end
    end
     
    display DISPLAY(
        .sw_r(sw_r),
        .sw_ind(sw_ind),
        .A_written(A_written),
        .B_written(B_written),
        .rst(display_reset_active), // PASS THE TIMED 5-SECOND RESET TO DISPLAY
        .overflow(overflow),
        .A_vect_flat(A_vect_flat),
        .B_vect_flat(B_vect_flat),
        .dotpdt(dotpdt),
        .clk(clk),
        .ano(ano),
        .sevenseg(sevenseg)
    );

endmodule



// display.v
module display(
    input wire [1:0] sw_r,
    input wire [1:0] sw_ind,
    input wire [3:0] A_written,
    input wire [3:0] B_written,
    input wire rst,
    input wire overflow,
    input wire [31:0] A_vect_flat,
    input wire [31:0] B_vect_flat,
    input wire [15:0] dotpdt,
    input wire clk,
    output wire [3:0]  ano,
    output wire [6:0]  sevenseg
);

    reg [6:0] sevensegreg;
    assign sevenseg = sevensegreg;

    reg [16:0] counter = 17'b0;
    reg [1:0] active_anode = 0;
    
    // FIX 3: Add logic to drive the active-low anode outputs
    reg [3:0] ano_reg;
    assign ano = ano_reg;
    always @(*) begin
        case(active_anode)
            2'd0: ano_reg = 4'b1110; // Anode 0 ON
            2'd1: ano_reg = 4'b1101; // Anode 1 ON
            2'd2: ano_reg = 4'b1011; // Anode 2 ON
            2'd3: ano_reg = 4'b0111; // Anode 3 ON
            default: ano_reg = 4'b1111; // All OFF
        endcase
    end


    // Unflatten the 32-bit vector into 4 x 8-bit elements
    wire [7:0] vect_A [3:0];
    wire [7:0] vect_B [3:0];
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin: UNFLAT
            assign vect_A[i] = A_vect_flat[8*i +: 8];
            assign vect_B[i] = B_vect_flat[8*i +: 8];
        end
    endgenerate

    // Seven segment display code (simplified here for brevity)
    reg [6:0] map[15:0];


    always @(posedge clk) begin
        map[0] = 7'b0001000;  // 0
        map[1] = 7'b1101101;  // 1
        map[2] = 7'b0100010;  // 2 (corrected)
        map[3] = 7'b0100100;  // 3 (corrected)
        map[4] = 7'b1000101;  // 4 (corrected)
        map[5] = 7'b0010100;  // 5 (corrected)
        map[6] = 7'b0010000;  // 6 (corrected)
        map[7] = 7'b0101101;  // 7 (corrected)
        map[8] = 7'b0000000;  // 8
        map[9] = 7'b0000100;  // 9 (corrected)
        map[10] = 7'b0000001; // A (corrected)
        map[11] = 7'b1010000; // b (corrected)
        map[12] = 7'b0011010; // C (corrected)
        map[13] = 7'b1100000; // d (corrected)
        map[14] = 7'b0010010; // E (corrected)
        map[15] = 7'b0010011; // F (corrected)
     
        counter <= counter + 1;
        // FIX 2: Correctly cycle the active_anode using the high bits of the counter
        active_anode <= counter[16:15];

        if (~overflow && ~rst) begin
            case (sw_r)
            2'b11: // display dotpdt
                case (active_anode)
                3: sevensegreg = map[dotpdt[15:12]];
                2: sevensegreg = map[dotpdt[11:8]];
                1: sevensegreg = map[dotpdt[7:4]];
                0: sevensegreg = map[dotpdt[3:0]];
                endcase
            2'b10: // display vect_A
                case (active_anode)
                1: sevensegreg = map[vect_A[sw_ind][7:4]];
                0: sevensegreg = map[vect_A[sw_ind][3:0]];
                default: sevensegreg = 7'b1111111;
                endcase
            2'b01: // display vect_B
                case (active_anode)
                1: sevensegreg = map[vect_B[sw_ind][7:4]];
                0: sevensegreg = map[vect_B[sw_ind][3:0]];
                default: sevensegreg = 7'b1111111;
                endcase
            default: sevensegreg = 7'b1111111;
            endcase
        end else if (overflow && ~rst) begin
            case (active_anode)
            2'd0: sevensegreg = 7'b0001000; // O (corrected from active low)
            2'd1: sevensegreg = 7'b1011010; // L (corrected)
            2'd2: sevensegreg = 7'b0010011; // F (corrected)
            2'd3: sevensegreg = 7'b0001000; // O
            endcase       
        end else begin
            case (active_anode) // NOT(~) operator used as anodes are activated when 
        2'd0: sevensegreg= ~(7'b0101101); //t
        2'd1: sevensegreg = ~(7'b1101011); //S
        2'd2: sevensegreg= ~(7'b0001100); //r 
        2'd3: sevensegreg= ~(7'b0001000); //-
            default: sevensegreg = 7'b1111111; // blank
            endcase
        end
    end
endmodule