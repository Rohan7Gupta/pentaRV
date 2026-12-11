# PentaRV simulation
#
#   make                       build the simulator (Icarus Verilog)
#   make run TEST=rv32ui-p-add run one test, write its commit log
#   make diff TEST=...         run one test and compare with the ISS log
#   make regress               run every test, compare every log, print a table
#   make wave TEST=...         run one test with a VCD and open GTKWave
#   make lint                  Verilator lint
#   make tests                 rebuild test programs (needs clang+lld or riscv gcc)
#   make clean

ROOT     := ..
RTL      := $(filter-out %/defines.v,$(wildcard $(ROOT)/rtl/*.v))
TB       := $(ROOT)/tb/tb_top.v
BUILD    := build
TESTDIR  := $(ROOT)/tests/build
VVP      := $(BUILD)/pentarv.vvp
TEST     ?= rv32ui-p-add
TIMEOUT  ?= 500000

IVERILOG ?= iverilog
VVPBIN   ?= vvp
PYTHON   ?= python3

all: $(VVP)

$(VVP): $(RTL) $(TB) $(ROOT)/rtl/defines.v | $(BUILD)
	$(IVERILOG) -g2012 -Wall -Wno-timescale -DPENTARV_ASSERTS -I $(ROOT)/rtl -s tb_top -o $@ $(TB) $(RTL)

$(BUILD):
	mkdir -p $(BUILD)

run: $(VVP)
	$(VVPBIN) -n $(VVP) +hex=$(TESTDIR)/$(TEST).hex +trace=$(BUILD)/$(TEST).rtl.log +timeout=$(TIMEOUT)

diff: run
	$(PYTHON) $(ROOT)/tools/tracediff.py $(TESTDIR)/$(TEST).iss.log $(BUILD)/$(TEST).rtl.log --dump $(TESTDIR)/$(TEST).dump

wave: $(VVP)
	$(VVPBIN) -n $(VVP) +hex=$(TESTDIR)/$(TEST).hex +trace=$(BUILD)/$(TEST).rtl.log +vcd=$(BUILD)/$(TEST).vcd +timeout=$(TIMEOUT)
	gtkwave $(BUILD)/$(TEST).vcd &

regress: $(VVP)
	$(PYTHON) $(ROOT)/tools/regress.py --vvp $(VVP) --tests $(TESTDIR) --out $(BUILD) --timeout $(TIMEOUT) --vvpbin $(VVPBIN)

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -I$(ROOT)/rtl --top-module pentarv_soc $(RTL)

tests:
	$(ROOT)/tools/build_tests.sh

clean:
	rm -rf $(BUILD)

.PHONY: all run diff wave regress lint tests clean
