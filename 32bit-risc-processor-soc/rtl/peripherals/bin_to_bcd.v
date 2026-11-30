module bin_to_bcd #(
    parameter int BIN_WIDTH = 12,
    parameter int BCD_DIGITS = 4
) (
    input  logic                   clk,
    input  logic                   rst_n,
    input  logic [BIN_WIDTH-1:0]   bin_in,
    input  logic                   convert_en,
    output logic [BCD_DIGITS*4-1:0] bcd_out,
    output logic                   done
);

    localparam int ITERATIONS = BIN_WIDTH;

    logic [BIN_WIDTH + BCD_DIGITS*4 - 1:0] shift_reg;
    logic [$clog2(ITERATIONS+1)-1:0] bit_cnt;
    logic                              converting;

    // Double-dabble algorithm (shift-and-add-3)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg  <= '0;
            bit_cnt    <= '0;
            converting <= 1'b0;
            done       <= 1'b0;
            bcd_out    <= '0;
        end else begin
            done <= 1'b0;

            if (convert_en && !converting) begin
                // Load binary into lower bits, clear BCD area
                shift_reg <= {{BCD_DIGITS*4{1'b0}}, bin_in};
                bit_cnt   <= '0;
                converting <= 1'b1;
            end else if (converting) begin
                // Add-3 to each BCD digit >= 5
                for (int i = 0; i < BCD_DIGITS; i++) begin
                    if (shift_reg[BIN_WIDTH + i*4 +: 4] >= 4'd5)
                        shift_reg[BIN_WIDTH + i*4 +: 4] <= shift_reg[BIN_WIDTH + i*4 +: 4] + 4'd3;
                end

                // Shift left by 1
                shift_reg <= shift_reg << 1;
                bit_cnt <= bit_cnt + 1'b1;

                if (bit_cnt == ITERATIONS - 1) begin
                    converting <= 1'b0;
                    done       <= 1'b1;
                    bcd_out    <= shift_reg[BIN_WIDTH + BCD_DIGITS*4 - 1:BIN_WIDTH];
                end
            end
        end
    end

endmodule