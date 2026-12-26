set power_enable_analysis true
set design transceiver_top
set lib_path /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM
set_app_var search_path ". $lib_path"
sh mkdir -p report_power

foreach {corner rc} {
    ss0p95v125c  max
    ss0p95vn40c  max
    tt1p1v25c    max
    ff1p25v0c    min
    ff1p25vn40c  min
} {
    remove_design -all
    set_app_var link_path "* NangateOpenCellLibrary_$corner.db"
    read_verilog ../pnr/output/${design}_icc_nopg.v
    current_design $design
    link_design
    read_parasitics -format spef ../pnr/output/$design.spef.$rc

    # same chip, three clock speeds
    foreach period {3.42 10 100} {
        create_clock -name clk -period $period [get_ports clk]
        set_propagated_clock [all_clocks]
        redirect report_power/${corner}_${period}ns.rpt { report_power }
    }
}
