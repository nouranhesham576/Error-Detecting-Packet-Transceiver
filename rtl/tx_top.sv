module tx_top
  import transceiver_pkg::*;
(
    input logic clk,
    input logic rst_n,
    input logic tx_start,
    input logic [DATA_W-1:0] data_in,
    output logic tx_busy,
    output logic [CODEWORD_W-1:0] tx_link_out
);

  logic [  DATA_W-1:0] data_reg;
  logic [PARITY_W-1:0] parity;
  tx_fsm TX_FSM (
      .clk(clk),
      .rst_n(rst_n),
      .tx_start(tx_start),
      .tx_data(data_in),
      .tx_busy(tx_busy),
      .data_reg(data_reg)
  );
  hamming_parity HAMM_PAR (
      .data  (data_reg),
      .parity(parity)
  );
  assign tx_link_out = {data_reg, parity};

endmodule
