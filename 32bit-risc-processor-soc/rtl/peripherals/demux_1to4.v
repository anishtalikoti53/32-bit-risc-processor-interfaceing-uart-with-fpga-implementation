module demux_1to4 #(
    parameter int DATA_WIDTH = 32
) (
    input  logic [DATA_WIDTH-1:0] in,
    input  logic [1:0]            sel,
    input  logic                  en,
    output logic [DATA_WIDTH-1:0] out0,
    output logic [DATA_WIDTH-1:0] out1,
    output logic [DATA_WIDTH-1:0] out2,
    output logic [DATA_WIDTH-1:0] out3
);

    always_comb begin
        out0 = '0;
        out1 = '0;
        out2 = '0;
        out3 = '0;
        if (en) begin
            case (sel)
                2'b00: out0 = in;
                2'b01: out1 = in;
                2'b10: out2 = in;
                2'b11: out3 = in;
                default: ;
            endcase
        end
    end

endmodule