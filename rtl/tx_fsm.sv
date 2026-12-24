
module tx_fsm
  import transceiver_pkg::*;
(
    input  logic              clk,
    input  logic              rst_n,
    input  logic              tx_start,
    input  logic [DATA_W-1:0] tx_data,
    output logic              tx_busy,
    output logic [DATA_W-1:0] data_reg
);

  tx_state_t CS, NS;
  reg [DATA_W-1:0] payload_reg;
  always @(posedge clk, negedge rst_n) begin
    if (!rst_n) CS <= TX_IDLE;
    else CS <= NS;
  end

  always @(*) begin
    case (CS)
      TX_IDLE: begin
        if (tx_start == 1'b1) begin
          NS = TX_START;
        end else NS = TX_IDLE;
      end
      TX_START: begin
        NS = TX_PAYLOAD;
      end
      TX_PAYLOAD: begin
        if (tx_start == 1) begin
          NS = TX_START;
        end else begin
          NS = TX_IDLE;
        end
      end
      default: NS = TX_IDLE;
    endcase
  end

  always @(*) begin
    tx_busy  = 0;
    data_reg = 0;
    if (CS == TX_IDLE) begin
      tx_busy  = 0;
      data_reg = 0;
    end else if (CS == TX_START) begin
      tx_busy  = 1'b1;
      data_reg = HDR_DATA;
    end else if (CS == TX_PAYLOAD) begin
      tx_busy  = 1'b1;
      data_reg = payload_reg;
    end

  end

  always @(posedge clk, negedge rst_n) begin
    if (!rst_n) payload_reg <= 0;
    else if (tx_start == 1 && (CS == TX_IDLE || CS == TX_PAYLOAD)) begin
      payload_reg <= tx_data;
    end
  end
endmodule
