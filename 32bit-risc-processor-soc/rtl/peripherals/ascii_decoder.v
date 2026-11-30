module ascii_decoder #(
    parameter int DATA_WIDTH = 8
) (
    input  logic [DATA_WIDTH-1:0] ascii_in,
    input  logic                  decode_en,
    output logic [DATA_WIDTH-1:0] bin_out,
    output logic                  valid
);

    function logic [3:0] ascii_to_nibble(input logic [7:0] ascii);
        case (ascii)
            8'h30: ascii_to_nibble = 4'h0;  // '0'
            8'h31: ascii_to_nibble = 4'h1;  // '1'
            8'h32: ascii_to_nibble = 4'h2;  // '2'
            8'h33: ascii_to_nibble = 4'h3;  // '3'
            8'h34: ascii_to_nibble = 4'h4;  // '4'
            8'h35: ascii_to_nibble = 4'h5;  // '5'
            8'h36: ascii_to_nibble = 4'h6;  // '6'
            8'h37: ascii_to_nibble = 4'h7;  // '7'
            8'h38: ascii_to_nibble = 4'h8;  // '8'
            8'h39: ascii_to_nibble = 4'h9;  // '9'
            8'h41, 8'h61: ascii_to_nibble = 4'hA;  // 'A' or 'a'
            8'h42, 8'h62: ascii_to_nibble = 4'hB;  // 'B' or 'b'
            8'h43, 8'h63: ascii_to_nibble = 4'hC;  // 'C' or 'c'
            8'h44, 8'h64: ascii_to_nibble = 4'hD;  // 'D' or 'd'
            8'h45, 8'h65: ascii_to_nibble = 4'hE;  // 'E' or 'e'
            8'h46, 8'h66: ascii_to_nibble = 4'hF;  // 'F' or 'f'
            default: ascii_to_nibble = 4'h0;
        endcase
    endfunction

    always_comb begin
        if (decode_en) begin
            bin_out = {ascii_to_nibble(ascii_in[15:8]), ascii_to_nibble(ascii_in[7:0])};
            valid = 1'b1;
        end else begin
            bin_out = '0;
            valid = 1'b0;
        end
    end

endmodule