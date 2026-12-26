# Other corners tried :
# set corner ss0p95vn40c
# set period 1.68

# set corner tt1p1v25c
# set period 1.75

# set corner ff1p25v0c
# set period 1.46

# set corner ff1p25vn40c
# set period 1.35

# Final run: worst corner
set corner ss0p95v125c
set period 3.42
set lib_path /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM
set_app_var search_path ". $lib_path"
set_app_var target_library "NangateOpenCellLibrary_$corner.db"
set_app_var link_library "* NangateOpenCellLibrary_$corner.db"

set design transceiver_top
sh mkdir -p report output
set_svf output/${design}.svf
sh mkdir -p work
define_design_lib work -path ./work


set_app_var hdlin_sverilog_std 2009
analyze -library work -format sverilog ../rtl/transceiver_pkg.sv
analyze -library work -format sverilog ../rtl/hamming_parity.sv
analyze -library work -format sverilog ../rtl/tx_fsm.sv
analyze -library work -format sverilog ../rtl/tx_top.sv
analyze -library work -format sverilog ../rtl/rx_checker.sv
analyze -library work -format sverilog ../rtl/rx_fsm.sv
analyze -library work -format sverilog ../rtl/rx_top.sv
analyze -library work -format sverilog ../rtl/transceiver_top.sv

elaborate $design -library work
current_design $design
link
check_design

create_clock -name clk -period $period [get_ports clk]

set half [expr $period / 2.0]
set_input_delay  $half -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay $half -clock clk [all_outputs]

set_clock_uncertainty -setup 0.35 [get_clocks clk]
set_max_area 0
check_timing

#report_lib NangateOpenCellLibrary_ss0p95vn40c
#report_design
compile -map_effort high
report_timing


sh mkdir -p report output
report_area > ./report/synth_area.rpt
report_cell > ./report/synth_cells.rpt
report_qor > ./report/synth_qor.rpt
report_resources > ./report/synth_resources.rpt
report_timing -max_paths 10 > ./report/synth_timing.rpt
report_timing -delay_type min > ./report/synth_hold.rpt
report_power > ./report/synth_power.rpt

define_name_rules no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri true
set verilogout_equation false

write -hierarchy -format verilog -output output/${design}.v
write -hierarchy -format ddc -output output/${design}.ddc
write_sdc output/${design}.sdc
write_sdf output/${design}.sdf

set_svf -off
