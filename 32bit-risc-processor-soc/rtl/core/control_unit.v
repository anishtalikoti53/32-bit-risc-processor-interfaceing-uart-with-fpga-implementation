module control_unit (
    input  logic [6:0]   opcode,
    input  logic [2:0]   funct3,
    input  logic [6:0]   funct7,
    output logic         reg_write,
    output logic         alu_src,
    output logic         mem_read,
    output logic         mem_write,
    output logic         mem_to_reg,
    output logic         branch,
    output logic [1:0]   alu_op
);

    typedef enum logic [6:0] {
        OP_RTYPE    = 7'b0110011,
        OP_ITYPE    = 7'b0010011,
        OP_LOAD     = 7'b0000011,
        OP_STORE    = 7'b0100011,
        OP_BRANCH   = 7'b1100011,
        OP_LUI      = 7'b0110111,
        OP_AUIPC    = 7'b0010111,
        OP_JAL      = 7'b1101111,
        OP_JALR     = 7'b1100111
    } opcode_t;

    always_comb begin
        // Defaults
        reg_write   = 1'b0;
        alu_src     = 1'b0;
        mem_read    = 1'b0;
        mem_write   = 1'b0;
        mem_to_reg  = 1'b0;
        branch      = 1'b0;
        alu_op      = 2'b00;

        unique case (opcode_t'(opcode))
            OP_RTYPE: begin
                reg_write  = 1'b1;
                alu_src    = 1'b0;
                alu_op     = 2'b10;
            end
            OP_ITYPE: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                alu_op     = 2'b10;
            end
            OP_LOAD: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_read   = 1'b1;
                mem_to_reg = 1'b1;
                alu_op     = 2'b00;
            end
            OP_STORE: begin
                alu_src   = 1'b1;
                mem_write = 1'b1;
                alu_op    = 2'b00;
            end
            OP_BRANCH: begin
                branch = 1'b1;
                alu_op = 2'b01;
            end
            OP_LUI: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11;
            end
            OP_AUIPC: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11;
            end
            OP_JAL: begin
                reg_write = 1'b1;
                // Branch/Jump handled separately
            end
            OP_JALR: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
            end
            default: begin
                // Keep defaults
            end
        endcase
    end

endmodule