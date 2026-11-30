module risc_core_top (
    input  logic        clk,
    input  logic        rst_n,
    input  logic [31:0] instr_mem_rdata,
    output logic [31:0] instr_mem_addr,
    output logic [31:0] data_mem_addr,
    output logic [31:0] data_mem_wdata,
    input  logic [31:0] data_mem_rdata,
    output logic        data_mem_we,
    output logic        data_mem_re
);

    // Pipeline registers
    logic [31:0] pc_reg, pc_next;
    logic [31:0] instr;

    // Control signals
    logic        reg_write;
    logic        alu_src;
    logic        mem_read;
    logic        mem_write;
    logic        mem_to_reg;
    logic        branch;
    logic [1:0]  alu_op;

    // Register file signals
    logic [4:0]  rs1, rs2, rd;
    logic [31:0] rs1_data, rs2_data;
    logic [31:0] reg_write_data;

    // Immediate generation
    logic [31:0] imm;

    // ALU signals
    logic [31:0] alu_op1, alu_op2;
    logic [31:0] alu_result;
    logic        alu_zero;

    // Branch logic
    logic        branch_taken;
    logic [31:0] branch_target;

    // Program Counter
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc_reg <= 32'h0000_0000;
        else
            pc_reg <= pc_next;
    end

    assign instr_mem_addr = pc_reg;
    assign instr = instr_mem_rdata;

    // Instruction decode
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign rd  = instr[11:7];

    // Control Unit
    control_unit ctrl_u (
        .opcode     (instr[6:0]),
        .funct3     (instr[14:12]),
        .funct7     (instr[31:25]),
        .reg_write  (reg_write),
        .alu_src    (alu_src),
        .mem_read   (mem_read),
        .mem_write  (mem_write),
        .mem_to_reg (mem_to_reg),
        .branch     (branch),
        .alu_op     (alu_op)
    );

    // Register File
    reg_file rf (
        .clk        (clk),
        .rst_n      (rst_n),
        .reg_write  (reg_write),
        .rs1        (rs1),
        .rs2        (rs2),
        .rd         (rd),
        .write_data (reg_write_data),
        .rs1_data   (rs1_data),
        .rs2_data   (rs2_data)
    );

    // Immediate Generator
    imm_gen imm_g (
        .instr      (instr),
        .imm        (imm)
    );

    // ALU operand selection
    assign alu_op1 = rs1_data;
    assign alu_op2 = alu_src ? imm : rs2_data;

    // ALU
    alu alu_u (
        .op1        (alu_op1),
        .op2        (alu_op2),
        .alu_op     (alu_op),
        .result     (alu_result),
        .zero       (alu_zero)
    );

    // Branch decision
    assign branch_taken = branch & alu_zero;
    assign branch_target = pc_reg + imm;
    assign pc_next = branch_taken ? branch_target : pc_reg + 32'd4;

    // Memory interface
    assign data_mem_addr  = alu_result;
    assign data_mem_wdata = rs2_data;
    assign data_mem_we    = mem_write;
    assign data_mem_re    = mem_read;

    // Writeback mux
    assign reg_write_data = mem_to_reg ? data_mem_rdata : alu_result;

endmodule