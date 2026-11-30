module alu (
    input  logic [31:0] op1,
    input  logic [31:0] op2,
    input  logic [1:0]  alu_op,
    output logic [31:0] result,
    output logic        zero
);

    logic [31:0] add_sub;
    logic [31:0] and_res, or_res, xor_res;
    logic [31:0] slt_res;
    logic [31:0] shift_res;

    // Addition/Subtraction
    assign add_sub = (alu_op == 2'b01) ? op1 - op2 : op1 + op2;

    // Logic operations
    assign and_res = op1 & op2;
    assign or_res  = op1 | op2;
    assign xor_res = op1 ^ op2;

    // Set Less Than (signed)
    assign slt_res = ($signed(op1) < $signed(op2)) ? 32'd1 : 32'd0;

    // Shift operations (using funct3 from instruction would be needed for full implementation)
    assign shift_res = op1 << op2[4:0];

    always_comb begin
        case (alu_op)
            2'b00: result = add_sub;      // ADD/SUB (for loads/stores/branches)
            2'b01: result = add_sub;      // Branch comparison (SUB)
            2'b10: begin                  // R-type / I-type ALU ops
                // Would need funct3 to decode specific operation
                result = add_sub;         // Default to ADD
            end
            2'b11: result = op2;          // LUI/AUIPC (pass immediate)
            default: result = 32'h0000_0000;
        endcase
    end

    assign zero = (result == 32'h0000_0000);

endmodule