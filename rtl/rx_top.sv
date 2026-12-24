module rx_top
  import transceiver_pkg::*;

(
    input logic [CODEWORD_W-1:0] rx_link_in,
    input clock,
    rst_n,
    output logic [DATA_W-1:0] rx_data,
    output logic rx_valid,
    rx_error
);

  logic hdr_ok, hdr_err, syn_ok;

  rx_checker check (
      .rx_link_in(rx_link_in),
      .hdr_ok(hdr_ok),
      .hdr_err(hdr_err),
      .syn_ok(syn_ok)
  );

  rx_fsm fsm (
      .rx_link(rx_link_in),
      .clock(clock),
      .rst_n(rst_n),
      .hdr_err(hdr_err),
      .hdr_ok(hdr_ok),
      .syn_ok(syn_ok),
      .rx_data(rx_data),
      .rx_valid(rx_valid),
      .rx_ERROR(rx_error)
  );

endmodule
