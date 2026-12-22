
module hamming_parity
  import transceiver_pkg::*;
(
    input  logic [  DATA_W-1:0] data,
    output logic [PARITY_W-1:0] parity
);
  assign parity[3] = data[0] ^ data[1] ^ data[2] ^ data[4] ^ data[6] ^ data[7] ^ data[10];
  assign parity[2] = data[2] ^ data[3] ^ data[4] ^ data[5] ^ data[7] ^ data[9] ^ data[10];
  assign parity[1] = data[1] ^ data[2] ^ data[3] ^ data[4] ^ data[6] ^ data[8] ^ data[9];
  assign parity[0] = data[0] ^ data[1] ^ data[2] ^ data[3] ^ data[5] ^ data[7] ^ data[8];

endmodule
