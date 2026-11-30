module soc_top #(
    parameter int CLK_FREQ_HZ = 25_000_000,
    parameter int BAUD_RATE   = 115_200
) (
    input  logic        clk,
    input  logic        rst_n,
    // UART external interface
    input  logic        uart_rx,
    output logic        uart_tx,
    // GPIO for peripheral status/debug
    output logic [7:0]  gpio_out,
    input  logic [7:0]  gpio_in
);

    // Internal buses
    logic [31:0] core_instr_addr;
    logic [31:0] core_instr_rdata;
    logic [31:0] core_data_addr;
    logic [31:0] core_data_wdata;
    logic [31:0] core_data_rdata;
    logic        core_data_we;
    logic        core_data_re;

    // UART signals
    logic        uart_tx_start;
    logic [7:0]  uart_tx_data;
    logic        uart_tx_done;
    logic        uart_tx_busy;
    logic [7:0]  uart_rx_data;
    logic        uart_rx_done;
    logic        uart_rx_ready;

    // Peripheral select signals
    logic        uart_sel, periph_sel;
    logic [31:0] uart_rdata, periph_rdata;

    // Peripheral interface
    logic [31:0] periph_addr;
    logic [31:0] periph_wdata;
    logic        periph_we;
    logic [31:0] periph_rdata_int;

    // Instantiate RISC Core
    risc_core_top core_inst (
        .clk            (clk),
        .rst_n          (rst_n),
        .instr_mem_rdata(core_instr_rdata),
        .instr_mem_addr (core_instr_addr),
        .data_mem_addr  (core_data_addr),
        .data_mem_wdata (core_data_wdata),
        .data_mem_rdata (core_data_rdata),
        .data_mem_we    (core_data_we),
        .data_mem_re    (core_data_re)
    );

    // Instruction Memory (ROM) - 256 x 32-bit
    logic [31:0] instr_mem [0:255];
    initial begin
        $readmemh("../../firmware/test_program.hex", instr_mem);
    end
    assign core_instr_rdata = instr_mem[core_instr_addr[9:2]];

    // Data Memory (RAM) - 1KB
    logic [31:0] data_mem [0:255];
    always_ff @(posedge clk) begin
        if (core_data_we)
            data_mem[core_data_addr[9:2]] <= core_data_wdata;
    end
    assign core_data_rdata = (core_data_re) ? data_mem[core_data_addr[9:2]] : 32'h0;

    // Memory-mapped address decoding
    assign uart_sel   = (core_data_addr >= 32'h0000_2000) && (core_data_addr < 32'h0000_3000);
    assign periph_sel = (core_data_addr >= 32'h0000_3000) && (core_data_addr < 32'h0000_4000);

    // UART Subsystem
    uart_top #(
        .CLK_FREQ_HZ (CLK_FREQ_HZ),
        .BAUD_RATE   (BAUD_RATE)
    ) uart_inst (
        .clk        (clk),
        .rst_n      (rst_n),
        .tx_start   (uart_tx_start),
        .tx_data    (uart_tx_data),
        .tx_done    (uart_tx_done),
        .tx_serial  (uart_tx),
        .tx_busy    (uart_tx_busy),
        .rx_serial  (uart_rx),
        .rx_data    (uart_rx_data),
        .rx_done    (uart_rx_done),
        .rx_ready   (uart_rx_ready)
    );

    // UART Memory-Mapped Registers
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_tx_start <= 1'b0;
            uart_tx_data  <= 8'h00;
        end else begin
            uart_tx_start <= 1'b0;
            if (uart_sel && core_data_we) begin
                case (core_data_addr[3:0])
                    4'h0: begin  // TX Data Register (0x2000)
                        uart_tx_start <= 1'b1;
                        uart_tx_data  <= core_data_wdata[7:0];
                    end
                    default: ;
                endcase
            end
        end
    end

    // UART Readback
    always_comb begin
        uart_rdata = 32'h0;
        if (uart_sel && core_data_re) begin
            case (core_data_addr[3:0])
                4'h0: uart_rdata = {24'h0, uart_tx_data};      // TX Data Register (echo)
                4'h4: uart_rdata = {24'h0, uart_rx_data};      // RX Data Register (0x2004)
                4'h8: uart_rdata = {30'h0, uart_tx_busy, uart_rx_ready};  // Status Register (0x2008)
                default: uart_rdata = 32'h0;
            endcase
        end
    end

    // Peripheral Address Mapping
    assign periph_addr  = core_data_addr;
    assign periph_wdata = core_data_wdata;
    assign periph_we    = periph_sel && core_data_we;

    // Peripheral Block Integration
    // 4:1 Mux (0x3000)
    logic [31:0] mux_out;
    logic [1:0]  mux_sel;
    mux_4to1 #(.DATA_WIDTH(32)) mux_inst (
        .in0  (periph_wdata),
        .in1  (32'hAAAA_AAAA),
        .in2  (32'h5555_5555),
        .in3  (gpio_in),
        .sel  (mux_sel),
        .out  (mux_out)
    );

    // 1:4 Demux (0x3000)
    logic [31:0] demux_out0, demux_out1, demux_out2, demux_out3;
    demux_1to4 #(.DATA_WIDTH(32)) demux_inst (
        .in   (periph_wdata),
        .sel  (periph_addr[1:0]),
        .en   (periph_we && (periph_addr[15:4] == 12'h300)),
        .out0 (demux_out0),
        .out1 (demux_out1),
        .out2 (demux_out2),
        .out3 (demux_out3)
    );

    // ASCII Encoder/Decoder (0x3004)
    logic [7:0] ascii_enc_out, ascii_dec_out;
    logic       ascii_enc_valid, ascii_dec_valid;
    ascii_encoder ascii_enc_inst (
        .bin_in    (periph_wdata[7:0]),
        .encode_en (periph_we && (periph_addr[15:0] == 16'h3004)),
        .ascii_out (ascii_enc_out),
        .valid     (ascii_enc_valid)
    );
    ascii_decoder ascii_dec_inst (
        .ascii_in  (periph_wdata[15:0]),
        .decode_en (periph_we && (periph_addr[15:0] == 16'h3004)),
        .bin_out   (ascii_dec_out),
        .valid     (ascii_dec_valid)
    );

    // 4-bit Barrel Shifter (0x3008)
    logic [3:0] shifter_out;
    barrel_shifter_4bit shifter_inst (
        .data_in    (periph_wdata[3:0]),
        .shift_amt  (periph_wdata[5:4]),
        .dir_right  (periph_wdata[6]),
        .circular   (periph_wdata[7]),
        .data_out   (shifter_out)
    );

    // 4-bit LFSR (0x300C)
    logic [3:0] lfsr_out;
    logic       lfsr_max;
    lfsr_4bit lfsr_inst (
        .clk         (clk),
        .rst_n       (rst_n),
        .load_seed   (periph_we && (periph_addr[15:0] == 16'h300C) && periph_wdata[8]),
        .seed        (periph_wdata[3:0]),
        .enable      (periph_we && (periph_addr[15:0] == 16'h300C) && ~periph_wdata[8]),
        .lfsr_out    (lfsr_out),
        .max_reached (lfsr_max)
    );

    // Synchronous FIFO (0x3010)
    logic [31:0] fifo_out;
    logic        fifo_full, fifo_empty;
    sync_fifo #(.DATA_WIDTH(32), .DEPTH(16)) fifo_inst (
        .clk      (clk),
        .rst_n    (rst_n),
        .push     (periph_we && (periph_addr[15:0] == 16'h3010)),
        .pop      (core_data_re && (core_data_addr[15:0] == 16'h3010)),
        .data_in  (periph_wdata),
        .data_out (fifo_out),
        .full     (fifo_full),
        .empty    (fifo_empty)
    );

    // Binary-to-BCD Converter (0x3014)
    logic [15:0] bcd_out;
    logic        bcd_done;
    bin_to_bcd #(.BIN_WIDTH(12), .BCD_DIGITS(4)) bcd_inst (
        .clk        (clk),
        .rst_n      (rst_n),
        .bin_in     (periph_wdata[11:0]),
        .convert_en (periph_we && (periph_addr[15:0] == 16'h3014)),
        .bcd_out    (bcd_out),
        .done       (bcd_done)
    );

    // Peripheral Readback Mux
    always_comb begin
        periph_rdata_int = 32'h0;
        if (periph_sel && core_data_re) begin
            case (periph_addr[15:0])
                16'h3000: periph_rdata_int = mux_out;                      // Mux output
                16'h3004: periph_rdata_int = {16'h0, ascii_dec_out, ascii_enc_out}; // ASCII Enc/Dec
                16'h3008: periph_rdata_int = {28'h0, shifter_out};         // Barrel Shifter
                16'h300C: periph_rdata_int = {28'h0, lfsr_out};            // LFSR
                16'h3010: periph_rdata_int = fifo_out;                     // FIFO
                16'h3014: periph_rdata_int = {16'h0, bcd_out};             // BCD Converter
                default:  periph_rdata_int = 32'h0;
            endcase
        end
    end

    // Combine read data from all memory-mapped regions
    assign core_data_rdata = uart_rdata | periph_rdata_int;

    // GPIO output for debug
    assign gpio_out = {fifo_full, fifo_empty, uart_tx_busy, uart_rx_ready, lfsr_out, bcd_done};

    // Mux select register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            mux_sel <= 2'b00;
        else if (periph_we && (periph_addr[15:0] == 16'h3000))
            mux_sel <= periph_wdata[1:0];
    end

endmodule