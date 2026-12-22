module rx_checker import transceiver_pkg::*; (
    input logic [CODEWORD_W-1:0] rx_link_in,
    output logic hdr_ok, hdr_err, syn_ok
);
logic [PARITY_W-1:0] out_from_hamming;
logic [PARITY_W-1:0] SYNDROME;

hamming_parity hamming(rx_link_in[CODEWORD_W-1:4],out_from_hamming);
assign SYNDROME[0] = out_from_hamming[0] ^ rx_link_in[0];
assign SYNDROME[1] = out_from_hamming[1] ^ rx_link_in[1];
assign SYNDROME[2] = out_from_hamming[2] ^ rx_link_in[2];
assign SYNDROME[3] = out_from_hamming[3] ^ rx_link_in[3];

if(SYNDROME == 4'b0) begin 
    syn_ok = 1;
    hdr_ok = 1;
    hdr_err = 0;
end
else begin
    syn_ok = 0;
    hdr_ok = 0;
    hdr_err = 1;
end
endmodule
