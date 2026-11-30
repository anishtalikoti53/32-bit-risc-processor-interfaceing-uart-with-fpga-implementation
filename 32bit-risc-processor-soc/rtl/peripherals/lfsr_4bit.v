module lfsr_4bit (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        load_seed,
    input  logic [3:0]  seed,
    input  logic        enable,
    output logic [3:0]  lfsr_out,
    output logic        max_reached
);

    // Default polynomial: x^4 + x^3 + 1 (0b11001 = taps at bits 4,3,0)
    // For 4-bit LFSR: taps at bit 3 and bit 0 (x^4 + x + 1) or bit 3 and bit 1 (x^4 + x^3 + 1)
    logic [3:0] lfsr_reg;
    logic       feedback;

    // Using polynomial x^4 + x^3 + 1 (taps at bit 3 and bit 0)
    assign feedback = lfsr_reg[3] ^ lfsr_reg[0];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            lfsr_reg <= 4'h1;  // Non-zero initial state
        else if (load_seed)
            lfsr_reg <= (seed == 4'h0) ? 4'h1 : seed;  // Avoid all-zero state
        else if (enable)
            lfsr_reg <= {lfsr_reg[2:0], feedback};
    end

    assign lfsr_out = lfsr_reg;
    assign max_reached = (lfsr_reg == 4'hF) && enable;  // Maximum value reached

endmodule