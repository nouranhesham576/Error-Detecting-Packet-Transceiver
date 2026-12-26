set design transceiver_top
set sc_dir "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
sh mkdir -p report output

# timing library (worst corner)
set_app_var search_path ". $sc_dir/lib/Front_End/Liberty/NLDM"
set_app_var link_library "* NangateOpenCellLibrary_ss0p95v125c.db"
set_app_var target_library "NangateOpenCellLibrary_ss0p95v125c.db"

# layout library: metal rules + gate shapes
sh rm -rf ./${design}_mw
create_mw_lib ./${design}_mw -technology $sc_dir/tech/techfile/milkyway/FreePDK45_10m.tf -mw_reference_library $sc_dir/lib/Back_End/mdb -open

# wire resistance and capacitance
set_tlu_plus_files -max_tluplus $sc_dir/tech/rcxt/FreePDK45_10m_Cmax.tlup -min_tluplus $sc_dir/tech/rcxt/FreePDK45_10m_Cmin.tlup -tech2itf_map $sc_dir/tech/rcxt/FreePDK45_10m.map

# netlist and constraints from synthesis
import_designs ../syn/output/${design}.v -format verilog -top ${design} -cel ${design}
read_sdc ../syn/output/${design}.sdc
set_propagated_clock [get_clocks clk]
save_mw_cel -as ${design}_1_imported


# floorplan (same numbers as LAB5)
create_floorplan -core_utilization 0.70 -start_first_row -flip_first_row -left_io2core 5 -bottom_io2core 5 -right_io2core 5 -top_io2core 5
save_mw_cel -as ${design}_2_fp

# power network
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS

# two rings around the core: VSS inside, VDD outside
create_rectangular_rings -nets {VSS} -left_offset 0.8 -left_segment_layer metal8 -left_segment_width 1 -right_offset 0.8 -right_segment_layer metal8 -right_segment_width 1 -bottom_offset 0.8 -bottom_segment_layer metal7 -bottom_segment_width 1 -top_offset 0.8 -top_segment_layer metal7 -top_segment_width 1
create_rectangular_rings -nets {VDD} -left_offset 0.8 -left_segment_layer metal8 -left_segment_width 1 -right_offset 0.8 -right_segment_layer metal8 -right_segment_width 1 -bottom_offset 0.8 -bottom_segment_layer metal7 -bottom_segment_width 1 -top_offset 0.8 -top_segment_layer metal7 -top_segment_width 1

# 3 pairs of straps in each direction
create_power_straps -direction vertical -nets {VDD VSS} -layer metal8 -width 0.8 -start_at 10 -configure groups_and_step -num_groups 2 -step 10 -pitch_within_group 2
create_power_straps -direction horizontal -nets {VDD VSS} -layer metal9 -width 0.8 -start_at 10 -configure groups_and_step -num_groups 2 -step 10 -pitch_within_group 2

# thin rails along the rows
set_preroute_drc_strategy -max_layer metal8
preroute_standard_cells -fill_empty_rows -remove_floating_pieces

create_fp_placement -incremental all
add_tap_cell_array -master TAP -distance 30 -pattern stagger_every_other_row
save_mw_cel -as ${design}_3_power


# placement
set_clock_uncertainty -setup 0.37 [get_clocks clk]
report_ignored_layers
check_physical_design -stage pre_place_opt
check_physical_constraints
place_opt
psynopt
check_legality
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
save_mw_cel -as ${design}_4_placed
report_timing

# clock tree
remove_input_delay [get_ports clk]
check_physical_design -stage pre_clock_opt
check_clock_tree
set_driving_cell -lib_cell BUF_X16 -pin Z [get_ports clk]
set_clock_tree_options -clock_trees clk -target_early_delay 0 -target_skew 0.05 -max_capacitance 300 -max_fanout 10 -max_transition 0.3
set_clock_tree_options -clock_trees clk -buffer_relocation true -buffer_sizing true -gate_relocation true -gate_sizing true
set_clock_tree_references -references [get_lib_cells */CLKBUF*]
define_routing_rule my_route_rule -widths {metal3 0.14 metal4 0.28 metal5 0.28} -spacings {metal3 0.14 metal4 0.28 metal5 0.28}
set_clock_tree_options -clock_trees clk -routing_rule my_route_rule -layer_list "metal3 metal4 metal5"
set_clock_tree_options -use_default_routing_for_sinks 1

# build the tree, fix timing, then route the clock
clock_opt -only_cts -no_clock_route
clock_opt -only_psyn -no_clock_route
route_group -all_clock_nets
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
save_mw_cel -as ${design}_5_cts

report_clock_tree -summary
report_timing
report_timing -delay_type min

# routing
insert_spare_cells -lib_cell {NOR2_X4 NAND2_X4} -num_instances 2 -cell_name SPARE_PREFIX_NAME -tie
check_physical_design -stage pre_route_opt
check_routeability
set_delay_calculation_options -arnoldi_effort low
set_route_options -groute_timing_driven true -groute_incremental true -track_assign_timing_driven true -same_net_notch check_and_fix
set_si_options -route_xtalk_prevention true -delta_delay true -min_delta_delay true -static_noise true -timing_window true
set_fix_hold [all_clocks]
set_prefer -min [get_lib_cells "*/BUF_X2 */BUF_X1"]
set_fix_hold_options -preferred_buffer
route_opt
psynopt -only_hold_time -congestion
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
save_mw_cel -as ${design}_6_routed
report_timing
report_timing -delay_type min


## finishing
set_clock_uncertainty -setup 0.35 [get_clocks clk]
insert_stdcell_filler -cell_without_metal {FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1} -connect_to_power VDD -connect_to_ground VSS
derive_pg_connection -power_net VDD -ground_net VSS -power_pin VDD -ground_pin VSS
route_zrt_eco -open_net_driven true
insert_zrt_redundant_vias
verify_zrt_route
route_zrt_detail -incremental true -initial_drc_from_input true

# final checks
redirect -tee report/pnr_drc.rpt { verify_zrt_route }
redirect -tee report/pnr_lvs.rpt { verify_lvs -ignore_floating_port -ignore_floating_net -check_open_locator -check_short_locator }
redirect -tee report/pnr_pg.rpt { verify_pg_nets }
check_legality -verbose

# reports
report_timing -delay_type max -max_paths 10 > ./report/pnr_timing_setup.rpt
report_timing -delay_type min -max_paths 10 > ./report/pnr_timing_hold.rpt
report_qor > ./report/pnr_qor.rpt
report_design -physical > ./report/pnr_physical.rpt
report_congestion > ./report/pnr_congestion.rpt
save_mw_cel -as ${design}_7_signoff_final

# outputs
set_write_stream_options -map_layer $sc_dir/tech/strmout/FreePDK45_10m_gdsout.map -output_filling fill -child_depth 20 -output_outdated_fill -output_pin {text geometry}
write_stream -lib ${design}_mw -format gds -cells ${design}_7_signoff_final ./output/${design}.gds
define_name_rules no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri true
set verilogout_equation false
write_verilog -pg -no_physical_only_cells ./output/${design}_icc.v
write_verilog -no_physical_only_cells ./output/${design}_icc_nopg.v
extract_rc
write_parasitics -output ./output/${design}.spef
sh ls -l output report
redirect -tee report/pnr_power.rpt { report_power }
