module imm_gen (
    input  logic [31:0] instr,
    output logic [31:0] imm
);

    logic [6:0] opcode;
    assign opcode = instr[6:0];

    always_comb begin
        unique case (opcode)
            7'b0010011,  // I-type (ADDI, ANDI, ORI, XORI, SLTI, etc.)
            7'b0000011,  // Load instructions (LB, LH, LW, LBU, LHU)
            7'b1100111:  // JALR
                imm = {{20{instr[31]}}, instr[31:20]};  // Sign-extend 12-bit immediate

            7'b0100011:  // S-type (SB, SH, SW)
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};  // Sign-extend 12-bit immediate

            7'b1100011:  // B-type (BEQ, BNE, BLT, BGE, BLTU, BGEU)
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};  // Sign-extend 13-bit immediate (<<1)

            7'b0110111:  // LUI
                imm = {instr[31:12], 12'b0};  // Upper 20 bits, lower 12 zeros

            7'b0010111:  // AUIPC
                imm = {instr[31:12], 12'b0};  // Upper 20 bits, lower 12 zeros

            7'b1101111:  // JAL
                imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};  // Sign-extend 21-bit immediate (<<1)

            default:
                imm = 32'h0000_0000;
        endcase
    end

endmodule