# Makefile for 32-Bit RISC Processor SoC
# Compatible with ModelSim/QuestaSim and Xilinx Vivado

# Simulator settings
SIMULATOR ?= vsim
VLOG_FLAGS = -sv -timescale 1ns/1ps
VLOG_CORE = rtl/core/risc_core_top.v rtl/core/control_unit.v rtl/core/reg_file.v rtl/core/alu.v rtl/core/imm_gen.v
VLOG_UART = rtl/uart/uart_top.v rtl/uart/baud_gen.v rtl/uart/uart_tx.v rtl/uart/uart_rx.v
VLOG_PERIPH = rtl/peripherals/mux_4to1.v rtl/peripherals/demux_1to4.v rtl/peripherals/ascii_encoder.v rtl/peripherals/ascii_decoder.v rtl/peripherals/barrel_shifter_4bit.v rtl/peripherals/lfsr_4bit.v rtl/peripherals/sync_fifo.v rtl/peripherals/bin_to_bcd.v
VLOG_SOC = rtl/soc_top.v
VLOG_ALL = $(VLOG_CORE) $(VLOG_UART) $(VLOG_PERIPH) $(VLOG_SOC)

# Testbench files
TB_CORE = tb/tb_risc_core.v
TB_UART = tb/tb_uart.v
TB_SOC = tb/tb_soc_top.v

# Default target
all: sim_core sim_uart sim_soc

# Compile core RTL
compile_core:
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(VLOG_CORE); quit"

# Compile UART RTL
compile_uart:
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(VLOG_UART); quit"

# Compile peripheral RTL
compile_periph:
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(VLOG_PERIPH); quit"

# Compile SoC top
compile_soc:
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(VLOG_ALL); quit"

# Run core testbench
sim_core: compile_core
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(TB_CORE); vsim -c tb_risc_core -do \"run -all; quit\""

# Run UART testbench
sim_uart: compile_uart
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(TB_UART); vsim -c tb_uart -do \"run -all; quit\""

# Run SoC integration testbench
sim_soc: compile_soc
	$(SIMULATOR) -c -do "vlog $(VLOG_FLAGS) $(TB_SOC); vsim -c tb_soc_top -do \"run -all; quit\""

# Run all simulations sequentially
sim_all: sim_core sim_uart sim_soc

# Run with GUI for debugging
gui_core: compile_core
	$(SIMULATOR) -do "vlog $(VLOG_FLAGS) $(TB_CORE); vsim tb_risc_core; add wave *; run -all"

gui_uart: compile_uart
	$(SIMULATOR) -do "vlog $(VLOG_FLAGS) $(TB_UART); vsim tb_uart; add wave *; run -all"

gui_soc: compile_soc
	$(SIMULATOR) -do "vlog $(VLOG_FLAGS) $(TB_SOC); vsim tb_soc_top; add wave *; run -all"

# Vivado synthesis (requires Vivado in PATH)
vivado_synth:
	vivado -mode batch -source scripts/vivado_synth.tcl

# Vivado implementation
vivado_impl:
	vivado -mode batch -source scripts/vivado_impl.tcl

# Vivado bitstream generation
vivado_bitstream:
	vivado -mode batch -source scripts/vivado_bitstream.tcl

# Full Vivado flow
vivado_all: vivado_synth vivado_impl vivado_bitstream

# Lint check (using verilator if available)
lint:
	verilator --lint-only -Wall -Wno-UNUSED -Wno-UNOPTFLAT -Wno-PINCONNECTEMPTY \
		$(VLOG_ALL) --top-module soc_top

# Clean simulation files
clean_sim:
	rm -f *.vcd *.wlf *.log transcript vsim.wlf work/ -rf

# Clean Vivado project
clean_vivado:
	rm -rf vivado_project/ *.log *.jou *.str *.bit *.bin *.ltx *.dcp *.xml *.html *.txt

# Clean everything
clean: clean_sim clean_vivado

# Help
help:
	@echo "32-Bit RISC Processor SoC - Makefile Targets"
	@echo ""
	@echo "Simulation:"
	@echo "  make sim_core     - Run RISC core testbench (10 directed tests)"
	@echo "  make sim_uart     - Run UART loopback testbench"
	@echo "  make sim_soc      - Run full SoC integration testbench"
	@echo "  make sim_all      - Run all testbenches sequentially"
	@echo "  make gui_core     - Run core testbench with GUI"
	@echo "  make gui_uart     - Run UART testbench with GUI"
	@echo "  make gui_soc      - Run SoC testbench with GUI"
	@echo ""
	@echo "Vivado (requires Vivado in PATH):"
	@echo "  make vivado_synth      - Run synthesis only"
	@echo "  make vivado_impl       - Run implementation"
	@echo "  make vivado_bitstream  - Generate bitstream"
	@echo "  make vivado_all        - Full synthesis -> implementation -> bitstream"
	@echo ""
	@echo "Utilities:"
	@echo "  make lint        - Run Verilator lint check"
	@echo "  make clean       - Clean all generated files"
	@echo "  make clean_sim   - Clean simulation files only"
	@echo "  make clean_vivado - Clean Vivado project files only"
	@echo "  make help        - Show this help"

.PHONY: all compile_core compile_uart compile_periph compile_soc \
        sim_core sim_uart sim_soc sim_all \
        gui_core gui_uart gui_soc \
        vivado_synth vivado_impl vivado_bitstream vivado_all \
        lint clean clean_sim clean_vivado help