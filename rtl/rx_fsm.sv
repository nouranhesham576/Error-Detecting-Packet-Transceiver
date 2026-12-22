

module rx_fsm
  import transceiver_pkg::*;
(
    input  logic [CODEWORD_W-1:0] rx_link,
    input  logic                  clock,
    input  logic                  rst_n,
    input  logic                  hdr_ok,
    input  logic                  hdr_err,
    input  logic                  syn_ok,
    output logic [    DATA_W-1:0] rx_data,
    output logic                  rx_valid,
    output logic                  rx_RX_ERROR
);



  // 1. State Register
  rx_state_t cs, ns;
  always @(posedge clock or negedge rst_n) begin
    if (!rst_n) begin
      cs <= RX_IDLE;
    end else begin
      cs <= ns;
    end
  end

  // 2. Next-State Logic
  always @(*) begin
    ns = cs;
    case (cs)
      RX_IDLE: begin
        if (rx_link == '0) begin
          ns = RX_IDLE;
        end else if (hdr_ok) begin
          ns = RX_RECEIVE;
        end else if (hdr_err) begin
          ns = RX_ERROR;
        end
      end
      RX_RECEIVE: begin
        ns = RX_IDLE;
      end
      RX_ERROR: begin
        ns = RX_IDLE;
      end
      default: ns = RX_IDLE;
    endcase
  end

  // 3. Registered Output Logic
  always @(posedge clock or negedge rst_n) begin
    if (!rst_n) begin
      rx_valid <= 1'b0;
      rx_RX_ERROR <= 1'b0;
      rx_data <= '0;
    end else begin
      rx_valid <= 1'b0;
      rx_RX_ERROR <= 1'b0;

      case (cs)
        RX_IDLE: begin
          if (rx_link != '0) begin
            if (hdr_ok) begin
              rx_valid <= 1'b1;
            end else if (hdr_err) begin
              rx_RX_ERROR <= 1'b1;
            end
          end
        end

        RX_RECEIVE: begin
          if (syn_ok) begin
            rx_valid <= 1'b1;
            rx_data  <= rx_link[CODEWORD_W-1:4];  // Data bits [14:4]
          end else begin
            rx_RX_ERROR <= 1'b1;
          end
        end
        default: ;
      endcase
    end
  end
endmodule
