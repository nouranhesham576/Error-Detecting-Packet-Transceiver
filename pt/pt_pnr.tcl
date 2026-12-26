set period 3.42
set design transceiver_top
set lib_path /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM
set_app_var search_path ". $lib_path"
sh mkdir -p report_pnr sdf_pnr

foreach {corner rc} {
    ss0p95v125c  max
    ss0p95vn40c  max
    tt1p1v25c    max
    ff1p25v0c    min
    ff1p25vn40c  min
} {
    remove_design -all
    set_app_var link_path "* NangateOpenCellLibrary_$corner.db"

    # netlist after layout, with the real wires
    read_verilog ../pnr/output/${design}_icc_nopg.v
    current_design $design
    link_design
    read_parasitics -format spef ../pnr/output/$design.spef.$rc

    # same constraints as before layout, with the real clock tree
    create_clock -name clk -period $period [get_ports clk]
    set half [expr $period / 2.0]
    set_input_delay  $half -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
    set_output_delay $half -clock clk [all_outputs]
    set_clock_uncertainty -setup 0.35 [get_clocks clk]
    set_propagated_clock [all_clocks]

    # save the results of this corner
    redirect report_pnr/${corner}_wires.rpt { report_annotated_parasitics -check }
    redirect report_pnr/${corner}_check.rpt { check_timing -verbose }
    redirect report_pnr/${corner}_setup.rpt { report_timing -delay_type max -max_paths 10 -slack_lesser_than 10 -significant_digits 4 }
    redirect report_pnr/${corner}_hold.rpt { report_timing -delay_type min -max_paths 10 -slack_lesser_than 10 -significant_digits 4 }
    write_sdf sdf_pnr/${corner}.sdf
}
