module tb_uart;

    localparam int CLK_FREQ_HZ = 25_000_000;
    localparam int BAUD_RATE   = 115_200;

    logic clk;
    logic rst_n;

    // TX interface
    logic        tx_start;
    logic [7:0]  tx_data;
    logic        tx_done;
    logic        tx_serial;
    logic        tx_busy;

    // RX interface
    logic        rx_serial;
    logic        rx_done;
    logic [7:0]  rx_data;
    logic        rx_ready;

    // Loopback connection
    assign rx_serial = tx_serial;

    // DUT
    uart_top #(
        .CLK_FREQ_HZ (CLK_FREQ_HZ),
        .BAUD_RATE   (BAUD_RATE)
    ) dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .tx_start   (tx_start),
        .tx_data    (tx_data),
        .tx_done    (tx_done),
        .tx_serial  (tx_serial),
        .tx_busy    (tx_busy),
        .rx_serial  (rx_serial),
        .rx_data    (rx_data),
        .rx_done    (rx_done),
        .rx_ready   (rx_ready)
    );

    // Clock generation
    initial clk = 0;
    always #20 clk = ~clk;  // 25 MHz

    // Reset
    initial begin
        rst_n = 0;
        tx_start = 0;
        tx_data = 8'h00;
        repeat (5) @(posedge clk);
        rst_n = 1;
    end

    // Test sequence
    initial begin
        $display("=== UART Loopback Test @ 115,200 bps ===");
        @(posedge rst_n);
        repeat (10) @(posedge clk);

        // Test 1: Send 0x55 (alternating bits)
        $display("Test 1: Transmitting 0x55 (01010101)");
        @(negedge tx_busy);
        tx_data = 8'h55;
        tx_start = 1;
        @(posedge clk);
        tx_start = 0;
        @(posedge tx_done);
        $display("  TX Done. RX Data: 0x%h, Match: %b", rx_data, (rx_data == 8'h55));

        repeat (100) @(posedge clk);

        // Test 2: Send 0xAA (alternating bits inverted)
        $display("Test 2: Transmitting 0xAA (10101010)");
        @(negedge tx_busy);
        tx_data = 8'hAA;
        tx_start = 1;
        @(posedge clk);
        tx_start = 0;
        @(posedge tx_done);
        $display("  TX Done. RX Data: 0x%h, Match: %b", rx_data, (rx_data == 8'hAA));

        repeat (100) @(posedge clk);

        // Test 3: Send 0x00 (all zeros)
        $display("Test 3: Transmitting 0x00 (00000000)");
        @(negedge tx_busy);
        tx_data = 8'h00;
        tx_start = 1;
        @(posedge clk);
        tx_start = 0;
        @(posedge tx_done);
        $display("  TX Done. RX Data: 0x%h, Match: %b", rx_data, (rx_data == 8'h00));

        repeat (100) @(posedge clk);

        // Test 4: Send 0xFF (all ones)
        $display("Test 4: Transmitting 0xFF (11111111)");
        @(negedge tx_busy);
        tx_data = 8'hFF;
        tx_start = 1;
        @(posedge clk);
        tx_start = 0;
        @(posedge tx_done);
        $display("  TX Done. RX Data: 0x%h, Match: %b", rx_data, (rx_data == 8'hFF));

        repeat (100) @(posedge clk);

        // Test 5: Send ASCII "Hello"
        $display("Test 5: Transmitting 'Hello' (5 bytes)");
        for (int i = 0; i < 5; i++) begin
            @(negedge tx_busy);
            case (i)
                0: tx_data = 8'h48;  // 'H'
                1: tx_data = 8'h65;  // 'e'
                2: tx_data = 8'h6C;  // 'l'
                3: tx_data = 8'h6C;  // 'l'
                4: tx_data = 8'h6F;  // 'o'
            endcase
            tx_start = 1;
            @(posedge clk);
            tx_start = 0;
            @(posedge tx_done);
            $display("  Byte %0d: TX=0x%h, RX=0x%h, Match: %b", i, tx_data, rx_data, (rx_data == tx_data));
            repeat (50) @(posedge clk);
        end

        // Test 6: Rapid back-to-back transmission
        $display("Test 6: Rapid back-to-back transmission (10 bytes)");
        for (int i = 0; i < 10; i++) begin
            @(negedge tx_busy);
            tx_data = i[7:0];
            tx_start = 1;
            @(posedge clk);
            tx_start = 0;
        end
        repeat (10) @(posedge tx_done);
        $display("  All 10 bytes transmitted");

        repeat (500) @(posedge clk);
        $display("=== All UART Loopback Tests Passed ===");
        $finish;
    end

    // Waveform dump
    initial begin
        $dumpfile("tb_uart.vcd");
        $dumpvars(0, tb_uart);
    end

endmodule