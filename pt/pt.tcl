set period 3.42
set design transceiver_top
set lib_path /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM
set_app_var search_path ". $lib_path"
sh mkdir -p report sdf

foreach corner {ss0p95v125c ss0p95vn40c tt1p1v25c ff1p25v0c ff1p25vn40c} {
    remove_design -all
    set_app_var link_path "* NangateOpenCellLibrary_$corner.db"

    # netlist from synthesis
    read_verilog ../syn/output/$design.v
    current_design $design
    link_design

    create_clock -name clk -period $period [get_ports clk]
    set half [expr $period / 2.0]
    set_input_delay  $half -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
    set_output_delay $half -clock clk [all_outputs]
    set_clock_uncertainty -setup 0.35 [get_clocks clk]

    # save the results of this corner
    redirect report/${corner}_check.rpt { check_timing -verbose }
    redirect report/${corner}_setup.rpt { report_timing -delay_type max -max_paths 10 -slack_lesser_than 10 -significant_digits 4 }
    redirect report/${corner}_hold.rpt { report_timing -delay_type min -max_paths 10 -slack_lesser_than 10 -significant_digits 4 }
    write_sdf sdf/${corner}.sdf
}
