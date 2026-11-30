module baud_gen #(
    parameter int CLK_FREQ_HZ = 25_000_000,
    parameter int BAUD_RATE   = 115_200,
    parameter int OVERSAMPLE  = 16
) (
    input  logic clk,
    input  logic rst_n,
    output logic baud_tick
);

    localparam int DIVISOR = CLK_FREQ_HZ / (BAUD_RATE * OVERSAMPLE);
    localparam int CNT_W   = $clog2(DIVISOR);

    logic [CNT_W-1:0] counter;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter   <= '0;
            baud_tick <= 1'b0;
        end else if (counter == DIVISOR - 1) begin
            counter   <= '0;
            baud_tick <= 1'b1;
        end else begin
            counter   <= counter + 1'b1;
            baud_tick <= 1'b0;
        end
    end

endmodule