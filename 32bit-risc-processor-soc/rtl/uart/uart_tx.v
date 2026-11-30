module uart_tx #(
    parameter int BAUD_RATE = 115_200
) (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        baud_tick,
    input  logic        tx_start,
    input  logic [7:0]  tx_data,
    output logic        tx_serial,
    output logic        tx_done,
    output logic        tx_busy
);

    typedef enum logic [2:0] {
        S_IDLE    = 3'd0,
        S_START   = 3'd1,
        S_DATA    = 3'd2,
        S_STOP    = 3'd3,
        S_DONE    = 3'd4
    } state_t;

    state_t state, next_state;
    logic [3:0] bit_cnt;
    logic [9:0] shift_reg;  // 1 start + 8 data + 1 stop

    // State register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= S_IDLE;
        else
            state <= next_state;
    end

    // Next state logic
    always_comb begin
        next_state = state;
        unique case (state)
            S_IDLE:  if (tx_start)          next_state = S_START;
            S_START: if (baud_tick)         next_state = S_DATA;
            S_DATA:  if (baud_tick && bit_cnt == 4'd7) next_state = S_STOP;
                     else if (baud_tick)    next_state = S_DATA;
            S_STOP:  if (baud_tick)         next_state = S_DONE;
            S_DONE:                        next_state = S_IDLE;
            default:                       next_state = S_IDLE;
        endcase
    end

    // Bit counter
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            bit_cnt <= '0;
        else if (state == S_DATA && baud_tick)
            bit_cnt <= bit_cnt + 1'b1;
        else if (state == S_IDLE)
            bit_cnt <= '0;
    end

    // Shift register load/shift
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            shift_reg <= 10'h3FF;  // Line held high when idle
        else if (state == S_IDLE && tx_start)
            shift_reg <= {1'b1, tx_data, 1'b0};  // Stop bit, data, start bit (LSB first)
        else if ((state == S_START || state == S_DATA || state == S_STOP) && baud_tick)
            shift_reg <= {1'b1, shift_reg[9:1]};  // Right shift with line held high after frame
    end

    // Output serial line (LSB of shift_reg during transmission)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            tx_serial <= 1'b1;
        else if (state == S_START || state == S_DATA || state == S_STOP)
            tx_serial <= shift_reg[0];
        else
            tx_serial <= 1'b1;
    end

    // Done pulse
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            tx_done <= 1'b0;
        else
            tx_done <= (state == S_DONE);
    end

    // Busy flag
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            tx_busy <= 1'b0;
        else if (state == S_IDLE && tx_start)
            tx_busy <= 1'b1;
        else if (state == S_DONE)
            tx_busy <= 1'b0;
    end

endmodule