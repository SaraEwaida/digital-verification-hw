# =============================================================================
# Makefile for HW4 — Synopsys VCS flow
#   make             -> compile + run
#   make compile     -> compile only
#   make run         -> run the already-compiled simv
#   make waves       -> open DVE on waves.vpd (needs X11)
#   make verdi       -> open Verdi on waves.fsdb (needs FSDB enabled in top.sv)
#   make clean       -> remove all build/sim products
# =============================================================================

VCS_FLAGS = -full64 -sverilog -timescale=1ns/1ps \
            -debug_access+all -kdb \
            -assert svaext \
            +vcs+lic+wait \
            -l compile.log

SIM_FLAGS = -l sim.log

all: run

compile:
	vcs $(VCS_FLAGS) -f filelist.f -o simv

run: compile
	./simv $(SIM_FLAGS)

waves:
	dve -vpd waves.vpd &

verdi:
	verdi -ssf waves.fsdb &

clean:
	rm -rf simv simv.daidir csrc ucli.key \
	       *.vpd *.fsdb *.vcd \
	       compile.log sim.log \
	       DVEfiles AN.DB novas.* verdiLog
