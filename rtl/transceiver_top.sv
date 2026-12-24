module transceiver_top
  import transceiver_pkg::*;
(
    input logic clk,
    input logic rst_n,
    input logic tx_start,
    input logic [DATA_W-1:0] tx_data,
    input logic [CODEWORD_W-1:0] rx_link_in,
    output logic tx_busy,
    output logic rx_valid,
    output logic rx_error,
    output logic [DATA_W-1:0] rx_data,
    output logic [CODEWORD_W-1:0] tx_link_out
);

  tx_top tx (
      .clk        (clk),
      .rst_n      (rst_n),
      .tx_start   (tx_start),
      .data_in    (tx_data),
      .tx_busy    (tx_busy),
      .tx_link_out(tx_link_out)
  );

  rx_top rx (
      .clock     (clk),
      .rst_n     (rst_n),
      .rx_data   (rx_data),
      .rx_valid  (rx_valid),
      .rx_error  (rx_error),
      .rx_link_in(rx_link_in)
  );

endmodule
