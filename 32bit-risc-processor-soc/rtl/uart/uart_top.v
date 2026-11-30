module uart_top #(
    parameter int CLK_FREQ_HZ = 25_000_000,
    parameter int BAUD_RATE   = 115_200
) (
    input  logic        clk,
    input  logic        rst_n,
    // TX interface
    input  logic        tx_start,
    input  logic [7:0]  tx_data,
    output logic        tx_done,
    output logic        tx_serial,
    // RX interface
    input  logic        rx_serial,
    output logic        rx_done,
    output logic [7:0]  rx_data,
    // Status
    output logic        tx_busy,
    output logic        rx_ready
);

    logic baud_tick;

    // Baud rate generator
    baud_gen #(
        .CLK_FREQ_HZ (CLK_FREQ_HZ),
        .BAUD_RATE   (BAUD_RATE)
    ) baud_gen_inst (
        .clk        (clk),
        .rst_n      (rst_n),
        .baud_tick  (baud_tick)
    );

    // UART Transmitter
    uart_tx #(
        .BAUD_RATE (BAUD_RATE)
    ) uart_tx_inst (
        .clk        (clk),
        .rst_n      (rst_n),
        .baud_tick  (baud_tick),
        .tx_start   (tx_start),
        .tx_data    (tx_data),
        .tx_serial  (tx_serial),
        .tx_done    (tx_done),
        .tx_busy    (tx_busy)
    );

    // UART Receiver
    uart_rx #(
        .BAUD_RATE (BAUD_RATE)
    ) uart_rx_inst (
        .clk        (clk),
        .rst_n      (rst_n),
        .baud_tick  (baud_tick),
        .rx_serial  (rx_serial),
        .rx_data    (rx_data),
        .rx_done    (rx_done),
        .rx_ready   (rx_ready)
    );

endmodule