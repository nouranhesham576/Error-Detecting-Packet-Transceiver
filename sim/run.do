# =========================================================================
# QuestaSim Simulation Script (run.do)
# Place inside sim/ alongside tb_top.sv
# Usage (GUI)   : do run.do
# Usage (Batch) : vsim -c -do run.do
# =========================================================================

# Stop any active simulation and recreate the work library cleanly
quit -sim
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

# 1. Compile package first (required by all RTL and TB modules)
vlog -sv ../rtl/transceiver_pkg.sv

# 2. Compile RTL files (uses Tcl glob so wildcards expand safely in QuestaSim)
eval vlog -sv \
    [list ../rtl/hamming_parity.sv] \
    [glob -nocomplain ../rtl/tx_*.sv] \
    [glob -nocomplain ../rtl/rx_*.sv] \
    [list ../rtl/transceiver_top.sv]

# 3. Compile testbench
vlog -sv tb_top.sv

# 4. Launch simulation with full signal visibility
vsim -voptargs=+acc work.tb_top

# 5. Add organized waveforms only when running in GUI mode
if {![batch_mode]} {
    add wave -divider "Clock & Reset"
    add wave /tb_top/clk /tb_top/rst_n

    add wave -divider "TX Interface"
    add wave /tb_top/tx_start /tb_top/tx_busy
    add wave -radix hex /tb_top/tx_data /tb_top/tx_link_out

    add wave -divider "Channel Error Injection"
    add wave -radix hex /tb_top/err_mask /tb_top/rx_link_in

    add wave -divider "RX Interface"
    add wave /tb_top/rx_valid /tb_top/rx_error
    add wave -radix hex /tb_top/rx_data

    add wave -divider "Internal DUT Signals"
    add wave -r /tb_top/transceiver_dut/*
}

# 6. Run simulation to completion
run -all

if {![batch_mode]} {
    wave zoom full
} else {
    quit -f
}