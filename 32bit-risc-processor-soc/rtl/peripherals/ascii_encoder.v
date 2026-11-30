module ascii_encoder #(
    parameter int DATA_WIDTH = 8
) (
    input  logic [DATA_WIDTH-1:0] bin_in,
    input  logic                  encode_en,
    output logic [DATA_WIDTH-1:0] ascii_out,
    output logic                  valid
);

    logic [3:0] nibble_high, nibble_low;

    assign nibble_high = bin_in[7:4];
    assign nibble_low  = bin_in[3:0];

    function logic [7:0] nibble_to_ascii(input logic [3:0] nib);
        case (nib)
            4'h0: nibble_to_ascii = 8'h30;  // '0'
            4'h1: nibble_to_ascii = 8'h31;  // '1'
            4'h2: nibble_to_ascii = 8'h32;  // '2'
            4'h3: nibble_to_ascii = 8'h33;  // '3'
            4'h4: nibble_to_ascii = 8'h34;  // '4'
            4'h5: nibble_to_ascii = 8'h35;  // '5'
            4'h6: nibble_to_ascii = 8'h36;  // '6'
            4'h7: nibble_to_ascii = 8'h37;  // '7'
            4'h8: nibble_to_ascii = 8'h38;  // '8'
            4'h9: nibble_to_ascii = 8'h39;  // '9'
            4'hA: nibble_to_ascii = 8'h41;  // 'A'
            4'hB: nibble_to_ascii = 8'h42;  // 'B'
            4'hC: nibble_to_ascii = 8'h43;  // 'C'
            4'hD: nibble_to_ascii = 8'h44;  // 'D'
            4'hE: nibble_to_ascii = 8'h45;  // 'E'
            4'hF: nibble_to_ascii = 8'h46;  // 'F'
            default: nibble_to_ascii = 8'h3F; // '?'
        endcase
    endfunction

    always_comb begin
        if (encode_en) begin
            ascii_out = {nibble_to_ascii(nibble_high), nibble_to_ascii(nibble_low)};
            valid = 1'b1;
        end else begin
            ascii_out = '0;
            valid = 1'b0;
        end
    end

endmodule