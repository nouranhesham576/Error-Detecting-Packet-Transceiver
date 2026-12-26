`timescale 1ns/1ps
import transceiver_pkg::*;
module tb_top();
bit clk;
bit rst_n;
logic tx_start;
logic [DATA_W-1:0] tx_data;
logic [DATA_W-1:0] rx_data;
logic [CODEWORD_W-1:0] rx_link_in;
logic [CODEWORD_W-1:0] tx_link_out;
logic [CODEWORD_W-1:0] err_mask; //from checker 
logic tx_busy, rx_valid, rx_error;


initial begin
    forever begin
        #1.71 clk = ~clk;
    end
end

transceiver_top transceiver_dut (.clk(clk),
    .rst_n(rst_n),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .rx_link_in(rx_link_in),
    .tx_busy(tx_busy),
    .rx_valid(rx_valid),
    .rx_error(rx_error),
    .rx_data(rx_data),
    .tx_link_out(tx_link_out));

assign rx_link_in = err_mask ^ tx_link_out;

//variables needed 
int fd = 0;
int testcase = 0;
int pass = 0, fail = 0;
logic [DATA_W-1:0] v_data;
logic [CODEWORD_W-1:0] v_hdr_mask, v_pay_mask, v_pay_cw;
logic v_hdr_err, v_pay_valid, v_pay_err;
bit ok;

initial begin
    //open matlab golden model
    fd = $fopen("../matlab/golden_vectors.txt", "r");
    if (fd == 0) begin
      $display("ERROR: Cannot open ../matlab/golden_vectors.txt");
      $finish;
    end

    //assert reset then deassert it 
    rst_n = 0; 
    tx_start = 0; tx_data = 0; err_mask = 0; //reset inputs 
    repeat (3) @(negedge clk);
    rst_n = 1;
    @(negedge clk);
    

     //test each then go to idle mno back-to-back transmission 
    // Run each vector from MATLAB
    while ($fscanf(fd, "%h %h %h %h %b %b %b\n",
                   v_data, v_hdr_mask, v_pay_mask, v_pay_cw,
                   v_hdr_err, v_pay_valid, v_pay_err) == 7) begin
                    //read all these 7 values for every line exists 
                    //already calculated by matlab as outputs 
      testcase++;
      ok = 1;

      // Cycle 0: Start TX
      @(negedge clk);
      tx_data  = v_data;
      tx_start = 1;
      err_mask = 0;
      @(posedge clk);

      // Cycle 1: Header on link
      @(negedge clk);
      tx_start = 0; //no tx_data read again after this latched one
      err_mask = v_hdr_mask;
      if (tx_link_out !== HDR_WORD) ok = 0;
      @(posedge clk);

      // Cycle 2: Payload on link, check RX header result
      @(negedge clk);
      err_mask = v_pay_mask;
      if (tx_link_out !== v_pay_cw) ok = 0;
      //check valid,error outputs for hdr the next cycle because their rx_fsm outputs are registered not combinational  
      if (rx_error !== v_hdr_err)  ok = 0; 
      if (rx_valid !== ~v_hdr_err) ok = 0; //opposite 
      @(posedge clk);

      // Cycle 3: Back to IDLE, check RX payload result
      @(negedge clk);
      err_mask = 0;
      //check valid,error outputs for payload the next cycle because their rx_fsm outputs are registered not combinational  
      if (rx_valid !== v_pay_valid) ok = 0;
      if (rx_error !== v_pay_err)   ok = 0;
      if (v_pay_valid && (rx_data !== v_data)) ok = 0; //rx_data out is now the tx_data (next cycle too)
      @(posedge clk);

      // Cycle 4: Idle check (verifies no false trigger when payload == 11'h7EB)
      @(negedge clk);
      if (rx_valid !== 0 || rx_error !== 0) ok = 0;

      if (ok) begin
        pass++;
        $display("[PASS] TC %0d | data=0x%03h hdr_err=0x%04h pay_err=0x%04h",
                 testcase, v_data, v_hdr_mask, v_pay_mask);
      end else begin
        fail++;
        $display("[FAIL] TC %0d | data=0x%03h hdr_err=0x%04h pay_err=0x%04h",
                 testcase, v_data, v_hdr_mask, v_pay_mask);
      end
    end

    $fclose(fd);
    $display("Summary: %0d PASSED, %0d FAILED", pass, fail);
    $finish;
end

endmodule
