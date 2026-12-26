
export VCS_HOME = /usr/synopsys/H-2013.06
LIB_V = /home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Verilog/NangateOpenCellLibrary.v
VCS = $(VCS_HOME)/bin/vcs -sverilog -debug_all +neg_tchk -timescale=1ns/1ps
TB = ../rtl/transceiver_pkg.sv tb_gls.sv
SDF = max:tb_top.transceiver_dut:../pt

.PHONY: all syn pt fm gls pnr pt_pnr gls_pnr power clean

all: syn pt fm gls pnr pt_pnr gls_pnr power

# 1. synthesis
syn: ; cd syn && rm -rf work && echo exit | dc_shell -f syn.tcl | tee syn.log

# 2. PrimeTime before layout (5 corners)
pt: ; cd pt && echo exit | pt_shell -f pt.tcl | tee pt.log

# 3. formal verification
fm: ; cd fm && echo exit | fm_shell -f fm.tcl | tee fm.log

# 4. gate-level simulation before layout
gls: ; cd gls && $(VCS) -o simv -sdf $(SDF)/sdf/ss0p95v125c.sdf $(LIB_V) ../syn/output/transceiver_top.v $(TB) -l compile.log && ./simv -l sim_ss0p95v125c.log

# 5. place and route
pnr: ; cd pnr && echo exit | icc_shell -f pnr.tcl | tee pnr.log

# 6. PrimeTime after layout (5 corners)
pt_pnr: ; cd pt && echo exit | pt_shell -f pt_pnr.tcl | tee pt_pnr.log

# 7. gate-level simulation after layout
gls_pnr: ; cd gls && $(VCS) -Mdir=csrc_pnr -o simv_pnr -sdf $(SDF)/sdf_pnr/ss0p95v125c.sdf $(LIB_V) ../pnr/output/transceiver_top_icc_nopg.v $(TB) -l compile_pnr.log && ./simv_pnr -l sim_pnr_ss0p95v125c.log

# 8. power
power: ; cd pt && echo exit | pt_shell -f power.tcl | tee power.log

# delete temporary files only (reports and outputs stay)
clean: ; rm -rf syn/work syn/work_* gls/csrc* gls/simv* pnr/cpd_* pnr/pna_output
