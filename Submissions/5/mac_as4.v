module MAC(
    input wire rst,
    input  wire        clk,
    input  wire        initiate_mac,
    input  wire [7:0]  b,
    input  wire [7:0]  c,
    output wire [15:0] a,
    output reg         overflow
);
    reg [15:0] a_reg;
    assign a = a_reg;
    // FIX 1: Use a 17-bit wire to capture the carry-out for overflow detection.
    wire [15:0] product = b * c;
    wire [16:0] sum = {1'b0, a_reg} + {1'b0, product};

    always @(posedge clk) begin
        if (initiate_mac) begin
            // This is the first operation, it resets the state.
            a_reg    <= product;
            overflow <= 1'b0; // Reset overflow on initiation
        end else begin
            // This is a subsequent accumulation.
            a_reg <= sum[15:0]; // FIX 2: Update the accumulator from the 17-bit sum.
            
            // FIX 3: Make the overflow flag "sticky".
            // If the current sum overflows OR if overflow was already high, keep it high.
            if (sum[16]) begin
                overflow <= 1'b1;
            end
        end
        if(rst) a_reg <= 16'd0;
    end
endmodule