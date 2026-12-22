module rx_checker
  import transceiver_pkg::*;
(
    input logic [CODEWORD_W-1:0] rx_link_in,
    output logic hdr_ok,
    hdr_err,
    syn_ok
);
  logic [PARITY_W-1:0] out_from_hamming;
  logic [PARITY_W-1:0] SYNDROME;

  hamming_parity hamming (
      .data  (rx_link_in[CODEWORD_W-1:4]),
      .parity(out_from_hamming)
  );
  logic hdr_match;

  assign SYNDROME  = out_from_hamming ^ rx_link_in[PARITY_W-1:0];
  assign syn_ok    = (SYNDROME == '0);
  assign hdr_match = (rx_link_in == HDR_WORD);

  assign hdr_ok    = (rx_link_in != '0) && hdr_match && syn_ok;
  assign hdr_err   = (rx_link_in != '0) && !hdr_ok;

endmodule
