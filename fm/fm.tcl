set design transceiver_top
set hdlin_sverilog_std 2009
set_app_var search_path ". /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM"
read_db -technology_library [list NangateOpenCellLibrary_ss0p95v125c.db]
set_svf ../syn/output/${design}.svf

read_sverilog -container r {../rtl/transceiver_pkg.sv ../rtl/hamming_parity.sv ../rtl/tx_fsm.sv ../rtl/tx_top.sv ../rtl/rx_checker.sv ../rtl/rx_fsm.sv ../rtl/rx_top.sv ../rtl/transceiver_top.sv}
set_top r:/WORK/${design}

read_verilog -container i ../syn/output/${design}.v
set_top i:/WORK/${design}

match
verify
report_status > formality_verification_result.rpt
