module uart_rx #(
    parameter int BAUD_RATE = 115_200
) (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        baud_tick,
    input  logic        rx_serial,
    output logic [7:0]  rx_data,
    output logic        rx_done,
    output logic        rx_ready
);

    typedef enum logic [2:0] {
        S_IDLE     = 3'd0,
        S_START    = 3'd1,
        S_DATA     = 3'd2,
        S_STOP     = 3'd3,
        S_CHECK    = 3'd4
    } state_t;

    state_t state, next_state;
    logic [3:0] bit_cnt;
    logic [3:0] sample_cnt;
    logic [7:0] shift_reg;
    logic       rx_sync1, rx_sync2;
    logic       start_detected;

    // Synchronize RX input to clk domain
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx_serial;
            rx_sync2 <= rx_sync1;
        end
    end

    // Start bit detection (falling edge)
    assign start_detected = rx_sync2 & ~rx_sync1;

    // State register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= S_IDLE;
        else
            state <= next_state;
    end

    // Next state logic with oversampling (16x)
    always_comb begin
        next_state = state;
        unique case (state)
            S_IDLE:    if (start_detected)                    next_state = S_START;
            S_START:   if (baud_tick && sample_cnt == 4'd7)   next_state = S_DATA;
            S_DATA:    if (baud_tick && sample_cnt == 4'd15 && bit_cnt == 4'd7) next_state = S_STOP;
                        else if (baud_tick && sample_cnt == 4'd15) next_state = S_DATA;
            S_STOP:    if (baud_tick && sample_cnt == 4'd15)   next_state = S_CHECK;
            S_CHECK:                                         next_state = S_IDLE;
            default:                                         next_state = S_IDLE;
        endcase
    end

    // Sample counter (16 samples per bit)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sample_cnt <= '0;
        else if (baud_tick) begin
            if (state == S_START || state == S_DATA || state == S_STOP) begin
                if (sample_cnt == 4'd15)
                    sample_cnt <= '0;
                else
                    sample_cnt <= sample_cnt + 1'b1;
            end else
                sample_cnt <= '0;
        end
    end

    // Bit counter for data bits
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            bit_cnt <= '0;
        else if (state == S_DATA && baud_tick && sample_cnt == 4'd15)
            bit_cnt <= bit_cnt + 1'b1;
        else if (state == S_IDLE)
            bit_cnt <= '0;
    end

    // Shift register - sample at middle of bit (sample_cnt == 7)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            shift_reg <= '0;
        else if (state == S_DATA && baud_tick && sample_cnt == 4'd7)
            shift_reg <= {rx_sync2, shift_reg[7:1]};
    end

    // Output data and done pulse
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_data  <= '0;
            rx_done  <= 1'b0;
            rx_ready <= 1'b0;
        end else begin
            rx_done  <= 1'b0;
            if (state == S_CHECK) begin
                rx_data  <= shift_reg;
                rx_done  <= 1'b1;
                rx_ready <= 1'b1;
            end else if (state == S_IDLE) begin
                rx_ready <= 1'b0;
            end
        end
    end

endmodule