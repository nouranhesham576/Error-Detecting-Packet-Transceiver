
module tx_fsm ( clk, rst_n, tx_start, tx_data, tx_busy, data_reg );
  input [10:0] tx_data;
  output [10:0] data_reg;
  input clk, rst_n, tx_start;
  output tx_busy;
  wire   CS_1_, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15,
         n16, n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29,
         n30, n31, n32, n33, n34, n35, n36, n37, n38, n40, n41, n42, n43;
  wire   [10:0] payload_reg;

  DFFR_X1 CS_reg_0_ ( .D(n13), .CK(clk), .RN(rst_n), .Q(n42), .QN(n14) );
  DFFR_X1 payload_reg_reg_10_ ( .D(n12), .CK(clk), .RN(rst_n), .Q(
        payload_reg[10]), .QN(n15) );
  DFFR_X1 payload_reg_reg_9_ ( .D(n11), .CK(clk), .RN(rst_n), .Q(
        payload_reg[9]), .QN(n16) );
  DFFR_X1 payload_reg_reg_8_ ( .D(n10), .CK(clk), .RN(rst_n), .Q(
        payload_reg[8]), .QN(n17) );
  DFFR_X1 payload_reg_reg_7_ ( .D(n9), .CK(clk), .RN(rst_n), .Q(payload_reg[7]), .QN(n18) );
  DFFR_X1 payload_reg_reg_6_ ( .D(n8), .CK(clk), .RN(rst_n), .Q(payload_reg[6]), .QN(n19) );
  DFFR_X1 payload_reg_reg_5_ ( .D(n7), .CK(clk), .RN(rst_n), .Q(payload_reg[5]), .QN(n20) );
  DFFR_X1 payload_reg_reg_4_ ( .D(n6), .CK(clk), .RN(rst_n), .Q(payload_reg[4]), .QN(n21) );
  DFFR_X1 payload_reg_reg_3_ ( .D(n5), .CK(clk), .RN(rst_n), .Q(payload_reg[3]), .QN(n22) );
  DFFR_X1 payload_reg_reg_2_ ( .D(n4), .CK(clk), .RN(rst_n), .Q(payload_reg[2]), .QN(n23) );
  DFFR_X1 payload_reg_reg_1_ ( .D(n3), .CK(clk), .RN(rst_n), .Q(payload_reg[1]), .QN(n24) );
  DFFR_X1 payload_reg_reg_0_ ( .D(n2), .CK(clk), .RN(rst_n), .Q(payload_reg[0]), .QN(n25) );
  SDFFR_X1 CS_reg_1_ ( .D(1'b1), .SI(1'b0), .SE(n41), .CK(clk), .RN(rst_n), 
        .Q(CS_1_), .QN(n43) );
  NOR2_X1 U3 ( .A1(n23), .A2(n26), .ZN(data_reg[2]) );
  OAI21_X1 U4 ( .B1(n18), .B2(n26), .A(n41), .ZN(data_reg[7]) );
  NAND2_X2 U7 ( .A1(CS_1_), .A2(n14), .ZN(n40) );
  NAND2_X1 U8 ( .A1(CS_1_), .A2(n14), .ZN(n26) );
  NAND2_X2 U9 ( .A1(n42), .A2(n43), .ZN(n41) );
  INV_X1 U10 ( .A(n28), .ZN(n13) );
  NAND2_X1 U11 ( .A1(n41), .A2(n40), .ZN(tx_busy) );
  NAND2_X1 U12 ( .A1(tx_start), .A2(n14), .ZN(n28) );
  OAI21_X1 U13 ( .B1(n15), .B2(n40), .A(n41), .ZN(data_reg[10]) );
  OAI21_X1 U14 ( .B1(n17), .B2(n40), .A(n41), .ZN(data_reg[8]) );
  OAI21_X1 U15 ( .B1(n22), .B2(n40), .A(n41), .ZN(data_reg[3]) );
  OAI21_X1 U16 ( .B1(n16), .B2(n40), .A(n41), .ZN(data_reg[9]) );
  OAI21_X1 U17 ( .B1(n25), .B2(n40), .A(n41), .ZN(data_reg[0]) );
  NOR2_X1 U18 ( .A1(n21), .A2(n40), .ZN(data_reg[4]) );
  OAI21_X1 U19 ( .B1(n24), .B2(n26), .A(n41), .ZN(data_reg[1]) );
  OAI21_X1 U20 ( .B1(n19), .B2(n40), .A(n41), .ZN(data_reg[6]) );
  OAI21_X1 U21 ( .B1(n20), .B2(n40), .A(n41), .ZN(data_reg[5]) );
  INV_X1 U22 ( .A(n27), .ZN(n2) );
  AOI22_X1 U23 ( .A1(n13), .A2(tx_data[0]), .B1(n28), .B2(payload_reg[0]), 
        .ZN(n27) );
  INV_X1 U24 ( .A(n29), .ZN(n3) );
  AOI22_X1 U25 ( .A1(n13), .A2(tx_data[1]), .B1(n28), .B2(payload_reg[1]), 
        .ZN(n29) );
  INV_X1 U26 ( .A(n30), .ZN(n4) );
  AOI22_X1 U27 ( .A1(n13), .A2(tx_data[2]), .B1(n28), .B2(payload_reg[2]), 
        .ZN(n30) );
  INV_X1 U28 ( .A(n31), .ZN(n5) );
  AOI22_X1 U29 ( .A1(n13), .A2(tx_data[3]), .B1(n28), .B2(payload_reg[3]), 
        .ZN(n31) );
  INV_X1 U30 ( .A(n32), .ZN(n6) );
  AOI22_X1 U31 ( .A1(n13), .A2(tx_data[4]), .B1(n28), .B2(payload_reg[4]), 
        .ZN(n32) );
  INV_X1 U32 ( .A(n33), .ZN(n7) );
  AOI22_X1 U33 ( .A1(n13), .A2(tx_data[5]), .B1(n28), .B2(payload_reg[5]), 
        .ZN(n33) );
  INV_X1 U34 ( .A(n34), .ZN(n8) );
  AOI22_X1 U35 ( .A1(n13), .A2(tx_data[6]), .B1(n28), .B2(payload_reg[6]), 
        .ZN(n34) );
  INV_X1 U36 ( .A(n35), .ZN(n9) );
  AOI22_X1 U37 ( .A1(n13), .A2(tx_data[7]), .B1(n28), .B2(payload_reg[7]), 
        .ZN(n35) );
  INV_X1 U38 ( .A(n36), .ZN(n10) );
  AOI22_X1 U39 ( .A1(n13), .A2(tx_data[8]), .B1(n28), .B2(payload_reg[8]), 
        .ZN(n36) );
  INV_X1 U40 ( .A(n37), .ZN(n11) );
  AOI22_X1 U41 ( .A1(n13), .A2(tx_data[9]), .B1(n28), .B2(payload_reg[9]), 
        .ZN(n37) );
  INV_X1 U42 ( .A(n38), .ZN(n12) );
  AOI22_X1 U43 ( .A1(n13), .A2(tx_data[10]), .B1(n28), .B2(payload_reg[10]), 
        .ZN(n38) );
endmodule


module hamming_parity_0 ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   n1, n3, n4, n6, n7, n8, n9, n11, n12, n14, n2, n5, n10, n13, n15, n16
;

  XOR2_X1 U7 ( .A(data[2]), .B(data[10]), .Z(n7) );
  XOR2_X1 U8 ( .A(data[4]), .B(n8), .Z(n4) );
  XOR2_X1 U9 ( .A(data[9]), .B(data[7]), .Z(n8) );
  XOR2_X1 U12 ( .A(data[4]), .B(data[6]), .Z(n1) );
  XOR2_X1 U13 ( .A(data[3]), .B(n12), .Z(n9) );
  XOR2_X1 U14 ( .A(data[9]), .B(data[8]), .Z(n12) );
  XOR2_X1 U18 ( .A(data[3]), .B(data[5]), .Z(n6) );
  OAI21_X1 U1 ( .B1(n11), .B2(n14), .A(n2), .ZN(n3) );
  INV_X1 U2 ( .A(n5), .ZN(n11) );
  NAND2_X1 U3 ( .A1(n14), .A2(n11), .ZN(n2) );
  XNOR2_X1 U4 ( .A(data[1]), .B(data[2]), .ZN(n5) );
  XNOR2_X1 U5 ( .A(n6), .B(n10), .ZN(parity[0]) );
  XNOR2_X1 U6 ( .A(data[8]), .B(n3), .ZN(n10) );
  XNOR2_X1 U10 ( .A(n13), .B(n1), .ZN(parity[3]) );
  XNOR2_X1 U11 ( .A(data[10]), .B(n3), .ZN(n13) );
  XNOR2_X1 U15 ( .A(data[7]), .B(data[0]), .ZN(n14) );
  XNOR2_X1 U16 ( .A(n9), .B(n15), .ZN(parity[1]) );
  XNOR2_X1 U17 ( .A(n11), .B(n1), .ZN(n15) );
  XNOR2_X1 U19 ( .A(n4), .B(n16), .ZN(parity[2]) );
  XNOR2_X1 U20 ( .A(n6), .B(n7), .ZN(n16) );
endmodule


module tx_top ( clk, rst_n, tx_start, data_in, tx_busy, tx_link_out );
  input [10:0] data_in;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;


  tx_fsm TX_FSM ( .clk(clk), .rst_n(rst_n), .tx_start(tx_start), .tx_data(
        data_in), .tx_busy(tx_busy), .data_reg(tx_link_out[14:4]) );
  hamming_parity_0 HAMM_PAR ( .data(tx_link_out[14:4]), .parity(
        tx_link_out[3:0]) );
endmodule


module hamming_parity_1 ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   net747, net912, net913, n1, n2, n3, n4, n6, n7, n8, n9, n10, n11, n12,
         n13, n14, n15, n16, n17, n18, n19, n20;

  XNOR2_X1 U1 ( .A(data[9]), .B(data[7]), .ZN(n12) );
  XNOR2_X1 U2 ( .A(n11), .B(n12), .ZN(net912) );
  INV_X1 U3 ( .A(data[4]), .ZN(n11) );
  XOR2_X1 U4 ( .A(data[0]), .B(data[7]), .Z(n4) );
  INV_X1 U5 ( .A(data[0]), .ZN(n15) );
  XNOR2_X1 U6 ( .A(data[2]), .B(data[1]), .ZN(n1) );
  XNOR2_X1 U7 ( .A(data[2]), .B(data[1]), .ZN(net747) );
  XOR2_X1 U8 ( .A(data[3]), .B(data[5]), .Z(n2) );
  XOR2_X1 U9 ( .A(data[3]), .B(data[5]), .Z(n18) );
  XNOR2_X1 U10 ( .A(n1), .B(n14), .ZN(n3) );
  XNOR2_X1 U11 ( .A(n6), .B(n10), .ZN(net913) );
  XNOR2_X1 U12 ( .A(n10), .B(data[10]), .ZN(n13) );
  XNOR2_X1 U13 ( .A(n15), .B(data[7]), .ZN(n14) );
  XNOR2_X1 U14 ( .A(data[2]), .B(data[1]), .ZN(n6) );
  XNOR2_X1 U15 ( .A(n18), .B(data[8]), .ZN(n17) );
  XNOR2_X1 U16 ( .A(n4), .B(n16), .ZN(n7) );
  XNOR2_X1 U17 ( .A(data[10]), .B(data[2]), .ZN(n9) );
  XNOR2_X1 U18 ( .A(data[3]), .B(n8), .ZN(n19) );
  XNOR2_X1 U19 ( .A(data[9]), .B(data[8]), .ZN(n8) );
  INV_X1 U20 ( .A(net747), .ZN(n16) );
  XNOR2_X1 U21 ( .A(n2), .B(n9), .ZN(n20) );
  XNOR2_X2 U22 ( .A(data[4]), .B(data[6]), .ZN(n10) );
  XNOR2_X1 U23 ( .A(n7), .B(n13), .ZN(parity[3]) );
  XNOR2_X1 U24 ( .A(net913), .B(n19), .ZN(parity[1]) );
  XNOR2_X1 U25 ( .A(n20), .B(net912), .ZN(parity[2]) );
  XNOR2_X1 U26 ( .A(n3), .B(n17), .ZN(parity[0]) );
endmodule


module rx_checker ( rx_link_in, hdr_ok, hdr_err, syn_ok );
  input [14:0] rx_link_in;
  output hdr_ok, hdr_err, syn_ok;
  wire   n1, n2, n3, n4, n6, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17,
         n18, n19, n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n31,
         n32;
  wire   [3:0] out_from_hamming;

  hamming_parity_1 hamming ( .data(rx_link_in[14:4]), .parity(out_from_hamming) );
  AND4_X1 U1 ( .A1(n25), .A2(n26), .A3(rx_link_in[1]), .A4(n24), .ZN(n4) );
  OR2_X1 U2 ( .A1(rx_link_in[10]), .A2(rx_link_in[9]), .ZN(n21) );
  AOI22_X1 U3 ( .A1(syn_ok), .A2(n2), .B1(n32), .B2(n31), .ZN(hdr_err) );
  AND3_X1 U4 ( .A1(rx_link_in[9]), .A2(n30), .A3(n29), .ZN(n1) );
  AND2_X2 U5 ( .A1(syn_ok), .A2(n3), .ZN(hdr_ok) );
  AND2_X1 U6 ( .A1(n4), .A2(n1), .ZN(n2) );
  AND2_X1 U7 ( .A1(n4), .A2(n1), .ZN(n3) );
  AND4_X4 U8 ( .A1(n14), .A2(n12), .A3(n13), .A4(n15), .ZN(syn_ok) );
  NOR2_X1 U9 ( .A1(n22), .A2(n21), .ZN(n31) );
  NOR2_X1 U10 ( .A1(n20), .A2(n19), .ZN(n32) );
  AND2_X1 U11 ( .A1(rx_link_in[7]), .A2(rx_link_in[10]), .ZN(n29) );
  OR3_X1 U12 ( .A1(rx_link_in[0]), .A2(rx_link_in[6]), .A3(rx_link_in[8]), 
        .ZN(n23) );
  INV_X1 U13 ( .A(rx_link_in[7]), .ZN(n16) );
  NOR2_X1 U14 ( .A1(rx_link_in[2]), .A2(rx_link_in[3]), .ZN(n17) );
  OR3_X1 U15 ( .A1(n6), .A2(rx_link_in[13]), .A3(rx_link_in[11]), .ZN(n22) );
  OR2_X1 U16 ( .A1(rx_link_in[12]), .A2(rx_link_in[14]), .ZN(n6) );
  NOR2_X1 U17 ( .A1(n28), .A2(n27), .ZN(n30) );
  NAND2_X1 U18 ( .A1(rx_link_in[11]), .A2(rx_link_in[12]), .ZN(n28) );
  NAND2_X1 U19 ( .A1(rx_link_in[13]), .A2(rx_link_in[14]), .ZN(n27) );
  OR2_X1 U20 ( .A1(rx_link_in[5]), .A2(rx_link_in[4]), .ZN(n19) );
  AND2_X1 U21 ( .A1(rx_link_in[4]), .A2(rx_link_in[5]), .ZN(n26) );
  AND2_X1 U22 ( .A1(rx_link_in[3]), .A2(rx_link_in[2]), .ZN(n25) );
  XNOR2_X1 U23 ( .A(out_from_hamming[0]), .B(rx_link_in[0]), .ZN(n14) );
  INV_X1 U24 ( .A(n23), .ZN(n24) );
  NOR2_X1 U25 ( .A1(n23), .A2(rx_link_in[1]), .ZN(n18) );
  XNOR2_X1 U26 ( .A(out_from_hamming[2]), .B(rx_link_in[2]), .ZN(n12) );
  XNOR2_X1 U27 ( .A(out_from_hamming[1]), .B(rx_link_in[1]), .ZN(n15) );
  NAND2_X1 U28 ( .A1(out_from_hamming[3]), .A2(rx_link_in[3]), .ZN(n10) );
  NAND2_X1 U29 ( .A1(n9), .A2(n8), .ZN(n11) );
  NAND2_X1 U30 ( .A1(n11), .A2(n10), .ZN(n13) );
  INV_X1 U31 ( .A(rx_link_in[3]), .ZN(n8) );
  INV_X1 U32 ( .A(out_from_hamming[3]), .ZN(n9) );
  NAND3_X1 U33 ( .A1(n18), .A2(n17), .A3(n16), .ZN(n20) );
endmodule


module rx_fsm ( rx_link, clock, rst_n, hdr_ok, hdr_err, syn_ok, rx_data, 
        rx_valid, rx_ERROR );
  input [14:0] rx_link;
  output [10:0] rx_data;
  input clock, rst_n, hdr_ok, hdr_err, syn_ok;
  output rx_valid, rx_ERROR;
  wire   cs_0_, N35, N36, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n19,
         n20, n21, n22, n23, n24, n25, n26, n27, n28, n29, n30, n34, n350,
         n360, n37, n38, n39, n40, n41, n42, n43, n44, n45, n46, n47, n48, n1,
         n2, n3, n15, n16, n17, n18, n31, n32, n33, n49, n50, n51, n52, n53;

  DFFR_X1 cs_reg_1_ ( .D(n17), .CK(clock), .RN(rst_n), .QN(n31) );
  DFFR_X1 rx_data_reg_10_ ( .D(n48), .CK(clock), .RN(rst_n), .Q(rx_data[10])
         );
  DFFR_X1 cs_reg_0_ ( .D(n2), .CK(clock), .RN(rst_n), .Q(cs_0_), .QN(n32) );
  DFFR_X1 rx_data_reg_6_ ( .D(n44), .CK(clock), .RN(rst_n), .Q(rx_data[6]) );
  DFFR_X1 rx_data_reg_7_ ( .D(n45), .CK(clock), .RN(rst_n), .Q(rx_data[7]) );
  DFFR_X1 rx_data_reg_4_ ( .D(n42), .CK(clock), .RN(rst_n), .Q(rx_data[4]) );
  DFFR_X1 rx_data_reg_3_ ( .D(n41), .CK(clock), .RN(rst_n), .Q(rx_data[3]) );
  DFFR_X1 rx_data_reg_2_ ( .D(n40), .CK(clock), .RN(rst_n), .Q(rx_data[2]) );
  DFFR_X1 rx_data_reg_8_ ( .D(n46), .CK(clock), .RN(rst_n), .Q(rx_data[8]) );
  DFFR_X1 rx_data_reg_9_ ( .D(n47), .CK(clock), .RN(rst_n), .Q(rx_data[9]) );
  DFFR_X1 rx_data_reg_5_ ( .D(n43), .CK(clock), .RN(rst_n), .Q(rx_data[5]) );
  DFFR_X1 rx_data_reg_1_ ( .D(n39), .CK(clock), .RN(rst_n), .Q(rx_data[1]) );
  DFFR_X1 rx_data_reg_0_ ( .D(n38), .CK(clock), .RN(rst_n), .Q(rx_data[0]) );
  DFFR_X1 rx_valid_reg ( .D(N35), .CK(clock), .RN(rst_n), .Q(rx_valid) );
  DFFR_X1 rx_ERROR_reg ( .D(N36), .CK(clock), .RN(rst_n), .Q(rx_ERROR) );
  AND3_X1 U3 ( .A1(n33), .A2(n32), .A3(n31), .ZN(n1) );
  AND2_X1 U4 ( .A1(n3), .A2(n1), .ZN(n2) );
  NAND2_X1 U5 ( .A1(n3), .A2(n1), .ZN(n53) );
  BUF_X1 U6 ( .A(hdr_ok), .Z(n3) );
  NAND2_X2 U7 ( .A1(syn_ok), .A2(n52), .ZN(n15) );
  OR2_X1 U8 ( .A1(syn_ok), .A2(n51), .ZN(n16) );
  NAND2_X1 U9 ( .A1(n50), .A2(n16), .ZN(N36) );
  NAND2_X2 U10 ( .A1(syn_ok), .A2(n52), .ZN(n18) );
  AND3_X1 U11 ( .A1(n49), .A2(hdr_err), .A3(n1), .ZN(n17) );
  NOR4_X1 U12 ( .A1(rx_link[1]), .A2(rx_link[14]), .A3(rx_link[13]), .A4(
        rx_link[12]), .ZN(n350) );
  NOR4_X1 U13 ( .A1(rx_link[5]), .A2(rx_link[4]), .A3(rx_link[3]), .A4(
        rx_link[2]), .ZN(n360) );
  NOR3_X1 U14 ( .A1(rx_link[0]), .A2(rx_link[11]), .A3(rx_link[10]), .ZN(n34)
         );
  NAND2_X1 U15 ( .A1(rx_data[2]), .A2(n15), .ZN(n22) );
  INV_X1 U16 ( .A(rx_link[14]), .ZN(n4) );
  NAND2_X1 U17 ( .A1(rx_data[10]), .A2(n18), .ZN(n30) );
  OAI21_X1 U18 ( .B1(n18), .B2(n13), .A(n21), .ZN(n39) );
  INV_X1 U19 ( .A(rx_link[5]), .ZN(n13) );
  NAND2_X1 U20 ( .A1(rx_data[1]), .A2(n19), .ZN(n21) );
  OAI21_X1 U21 ( .B1(n15), .B2(n11), .A(n23), .ZN(n41) );
  INV_X1 U22 ( .A(rx_link[7]), .ZN(n11) );
  NAND2_X1 U23 ( .A1(rx_data[3]), .A2(n19), .ZN(n23) );
  OAI21_X1 U24 ( .B1(n18), .B2(n9), .A(n25), .ZN(n43) );
  INV_X1 U25 ( .A(rx_link[9]), .ZN(n9) );
  NAND2_X1 U26 ( .A1(rx_data[5]), .A2(n19), .ZN(n25) );
  OAI21_X1 U27 ( .B1(n15), .B2(n7), .A(n27), .ZN(n45) );
  INV_X1 U28 ( .A(rx_link[11]), .ZN(n7) );
  NAND2_X1 U29 ( .A1(rx_data[7]), .A2(n19), .ZN(n27) );
  OAI21_X1 U30 ( .B1(n18), .B2(n5), .A(n29), .ZN(n47) );
  INV_X1 U31 ( .A(rx_link[13]), .ZN(n5) );
  NAND2_X1 U32 ( .A1(rx_data[9]), .A2(n19), .ZN(n29) );
  OAI21_X1 U33 ( .B1(n18), .B2(n14), .A(n20), .ZN(n38) );
  INV_X1 U34 ( .A(rx_link[4]), .ZN(n14) );
  NAND2_X1 U35 ( .A1(rx_data[0]), .A2(n19), .ZN(n20) );
  OAI21_X1 U36 ( .B1(n15), .B2(n10), .A(n24), .ZN(n42) );
  INV_X1 U37 ( .A(rx_link[8]), .ZN(n10) );
  NAND2_X1 U38 ( .A1(rx_data[4]), .A2(n19), .ZN(n24) );
  OAI21_X1 U39 ( .B1(n19), .B2(n8), .A(n26), .ZN(n44) );
  INV_X1 U40 ( .A(rx_link[10]), .ZN(n8) );
  NAND2_X1 U41 ( .A1(rx_data[6]), .A2(n18), .ZN(n26) );
  OAI21_X1 U42 ( .B1(n15), .B2(n6), .A(n28), .ZN(n46) );
  INV_X1 U43 ( .A(rx_link[12]), .ZN(n6) );
  NAND2_X1 U44 ( .A1(rx_data[8]), .A2(n15), .ZN(n28) );
  OAI21_X1 U45 ( .B1(n18), .B2(n4), .A(n30), .ZN(n48) );
  OAI21_X1 U46 ( .B1(n15), .B2(n12), .A(n22), .ZN(n40) );
  INV_X1 U47 ( .A(rx_link[6]), .ZN(n12) );
  NOR4_X1 U48 ( .A1(rx_link[9]), .A2(rx_link[8]), .A3(rx_link[7]), .A4(
        rx_link[6]), .ZN(n37) );
  NAND3_X1 U49 ( .A1(n49), .A2(hdr_err), .A3(n1), .ZN(n50) );
  NAND2_X2 U50 ( .A1(syn_ok), .A2(n52), .ZN(n19) );
  NAND4_X1 U51 ( .A1(n360), .A2(n37), .A3(n34), .A4(n350), .ZN(n33) );
  INV_X1 U52 ( .A(hdr_ok), .ZN(n49) );
  NAND2_X1 U53 ( .A1(n31), .A2(cs_0_), .ZN(n51) );
  INV_X1 U54 ( .A(n51), .ZN(n52) );
  NAND2_X1 U55 ( .A1(n15), .A2(n53), .ZN(N35) );
endmodule


module rx_top ( rx_link_in, clock, rst_n, rx_data, rx_valid, rx_error );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clock, rst_n;
  output rx_valid, rx_error;
  wire   hdr_ok, hdr_err, syn_ok;

  rx_checker check ( .rx_link_in(rx_link_in), .hdr_ok(hdr_ok), .hdr_err(
        hdr_err), .syn_ok(syn_ok) );
  rx_fsm fsm ( .rx_link(rx_link_in), .clock(clock), .rst_n(rst_n), .hdr_ok(
        hdr_ok), .hdr_err(hdr_err), .syn_ok(syn_ok), .rx_data(rx_data), 
        .rx_valid(rx_valid), .rx_ERROR(rx_error) );
endmodule


module transceiver_top ( clk, rst_n, tx_start, tx_data, rx_link_in, tx_busy, 
        rx_valid, rx_error, rx_data, tx_link_out );
  input [10:0] tx_data;
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy, rx_valid, rx_error;


  tx_top tx ( .clk(clk), .rst_n(rst_n), .tx_start(tx_start), .data_in(tx_data), 
        .tx_busy(tx_busy), .tx_link_out(tx_link_out) );
  rx_top rx ( .rx_link_in(rx_link_in), .clock(clk), .rst_n(rst_n), .rx_data(
        rx_data), .rx_valid(rx_valid), .rx_error(rx_error) );
endmodule

