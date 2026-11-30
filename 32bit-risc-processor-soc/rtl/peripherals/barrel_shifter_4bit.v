module barrel_shifter_4bit (
    input  logic [3:0]  data_in,
    input  logic [1:0]  shift_amt,
    input  logic        dir_right,   // 1 = right, 0 = left
    input  logic        circular,    // 1 = circular, 0 = logical
    output logic [3:0]  data_out
);

    logic [3:0] stage0, stage1;

    // Stage 0: shift by 1 or 0
    always_comb begin
        if (dir_right) begin
            if (circular)
                stage0 = shift_amt[0] ? {data_in[0], data_in[3:1]} : data_in;
            else
                stage0 = shift_amt[0] ? {1'b0, data_in[3:1]} : data_in;
        end else begin
            if (circular)
                stage0 = shift_amt[0] ? {data_in[2:0], data_in[3]} : data_in;
            else
                stage0 = shift_amt[0] ? {data_in[2:0], 1'b0} : data_in;
        end
    end

    // Stage 1: shift by 2 or 0
    always_comb begin
        if (dir_right) begin
            if (circular)
                data_out = shift_amt[1] ? {stage0[1:0], stage0[3:2]} : stage0;
            else
                data_out = shift_amt[1] ? {2'b00, stage0[3:2]} : stage0;
        end else begin
            if (circular)
                data_out = shift_amt[1] ? {stage0[1:0], stage0[3:2]} : stage0;
            else
                data_out = shift_amt[1] ? {stage0[1:0], 2'b00} : stage0;
        end
    end

endmodule