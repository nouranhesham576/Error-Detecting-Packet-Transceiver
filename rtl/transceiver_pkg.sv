// ============================================================================
// Package: transceiver_pkg
// Description: Shared parameters, framing constants, and FSM state definitions
//              for the Hamming (15,11) Error-Detecting Packet Transceiver.
//              State names follow FSM for TX & RX.drawio.
// ============================================================================

package transceiver_pkg;

    // ------------------------------------------------------------------------
    // Bit-width parameters
    // ------------------------------------------------------------------------
    localparam int DATA_W     = 11;
    localparam int PARITY_W   = 4;
    localparam int CODEWORD_W = DATA_W + PARITY_W; // 15 bits: {DATA[10:0], PARITY[3:0]}

    // ------------------------------------------------------------------------
    // Framing constants
    // ------------------------------------------------------------------------
    localparam logic [CODEWORD_W-1:0] IDLE_WORD  = 15'h0000;
    localparam logic [DATA_W-1:0]     HDR_DATA   = 11'h7EB;
    localparam logic [PARITY_W-1:0]   HDR_PARITY = 4'hE;
    localparam logic [CODEWORD_W-1:0] HDR_WORD   = {HDR_DATA, HDR_PARITY}; // 15'h7EBE

    // ------------------------------------------------------------------------
    // TX FSM states (prefixes avoid IDLE name clash within the same package)
    // ------------------------------------------------------------------------
    typedef enum logic [1:0] {
        TX_IDLE    = 2'b00,
        TX_START   = 2'b01,
        TX_PAYLOAD = 2'b10
    } tx_state_t;

    // ------------------------------------------------------------------------
    // RX FSM states
    // ------------------------------------------------------------------------
    typedef enum logic [1:0] {
        RX_IDLE    = 2'b00,
        RX_RECEIVE = 2'b01,
        RX_ERROR   = 2'b10
    } rx_state_t;

endpackage : transceiver_pkg
