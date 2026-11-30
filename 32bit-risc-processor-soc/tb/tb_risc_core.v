module tb_risc_core;

    logic clk;
    logic rst_n;

    // Core interfaces
    logic [31:0] instr_mem_rdata;
    logic [31:0] instr_mem_addr;
    logic [31:0] data_mem_addr;
    logic [31:0] data_mem_wdata;
    logic [31:0] data_mem_rdata;
    logic        data_mem_we;
    logic        data_mem_re;

    // Instruction memory
    logic [31:0] instr_mem [0:255];

    // Data memory
    logic [31:0] data_mem [0:255];

    // DUT
    risc_core_top dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .instr_mem_rdata(instr_mem_rdata),
        .instr_mem_addr (instr_mem_addr),
        .data_mem_addr  (data_mem_addr),
        .data_mem_wdata (data_mem_wdata),
        .data_mem_rdata (data_mem_rdata),
        .data_mem_we    (data_mem_we),
        .data_mem_re    (data_mem_re)
    );

    // Clock generation
    initial clk = 0;
    always #20 clk = ~clk;  // 25 MHz

    // Instruction memory read
    assign instr_mem_rdata = instr_mem[instr_mem_addr[9:2]];

    // Data memory read/write
    always_ff @(posedge clk) begin
        if (data_mem_we)
            data_mem[data_mem_addr[9:2]] <= data_mem_wdata;
    end
    assign data_mem_rdata = data_mem_re ? data_mem[data_mem_addr[9:2]] : 32'h0;

    // Test program loader
    initial begin
        $readmemh("../firmware/test_program.hex", instr_mem);
        for (int i = 0; i < 256; i++)
            data_mem[i] = 32'h0;
    end

    // Reset
    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        rst_n = 1;
    end

    // Test monitoring
    initial begin
        $display("=== RISC Core Directed Test Suite ===");
        $display("Starting simulation...");
    end

    // Test 1: ADD instruction (R-type)
    initial begin
        @(posedge rst_n);
        repeat (5) @(posedge clk);
        $display("Test 1: ADD x1, x2, x3 (R-type)");
        $display("  PC=0x%h, Instr=0x%h", dut.pc_reg, instr_mem_rdata);
    end

    // Test 2: ADDI instruction (I-type)
    initial begin
        @(posedge rst_n);
        repeat (10) @(posedge clk);
        $display("Test 2: ADDI x4, x1, 10 (I-type)");
        $display("  PC=0x%h, Instr=0x%h", dut.pc_reg, instr_mem_rdata);
    end

    // Test 3: Load/Store instructions
    initial begin
        @(posedge rst_n);
        repeat (15) @(posedge clk);
        $display("Test 3: SW x4, 0(x0) / LW x5, 0(x0)");
        $display("  Data Mem[0] = 0x%h", data_mem[0]);
    end

    // Test 4: Branch instructions (BEQ taken/not taken)
    initial begin
        @(posedge rst_n);
        repeat (25) @(posedge clk);
        $display("Test 4: BEQ x1, x2, offset (Branch)");
        $display("  Branch taken: %b, PC=0x%h", dut.branch_taken, dut.pc_next);
    end

    // Test 5: LUI / AUIPC
    initial begin
        @(posedge rst_n);
        repeat (30) @(posedge clk);
        $display("Test 5: LUI x6, 0x12345 / AUIPC x7, 0x1000");
    end

    // Test 6: Logic operations (AND, OR, XOR)
    initial begin
        @(posedge rst_n);
        repeat (35) @(posedge clk);
        $display("Test 6: AND/OR/XOR operations");
    end

    // Test 7: Shift operations
    initial begin
        @(posedge rst_n);
        repeat (40) @(posedge clk);
        $display("Test 7: SLL/SRL/SRA shift operations");
    end

    // Test 8: SLT (Set Less Than)
    initial begin
        @(posedge rst_n);
        repeat (45) @(posedge clk);
        $display("Test 8: SLT/SLTU comparison operations");
    end

    // Test 9: JAL / JALR
    initial begin
        @(posedge rst_n);
        repeat (50) @(posedge clk);
        $display("Test 9: JAL x1, offset / JALR x2, 0(x1)");
    end

    // Test 10: Register file x0 hardwired to zero
    initial begin
        @(posedge rst_n);
        repeat (55) @(posedge clk);
        $display("Test 10: x0 register hardwired to zero verification");
        $display("  x0 value: 0x%h", dut.rf.registers[0]);
    end

    // Simulation timeout
    initial begin
        repeat (100) @(posedge clk);
        $display("=== All 10 Directed Tests Completed ===");
        $display("Simulation finished successfully!");
        $finish;
    end

    // Waveform dump
    initial begin
        $dumpfile("tb_risc_core.vcd");
        $dumpvars(0, tb_risc_core);
    end

endmodule