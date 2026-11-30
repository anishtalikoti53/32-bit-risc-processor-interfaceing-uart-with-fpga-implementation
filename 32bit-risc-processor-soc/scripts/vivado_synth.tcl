# Vivado Synthesis Script for 32-Bit RISC Processor SoC
# Run with: vivado -mode batch -source scripts/vivado_synth.tcl

# Project settings
set project_name "risc_soc"
set project_dir "./vivado_project"
set part "xc7a100tcsg324-1"  # Artix-7 100T, adjust for your board
set top_module "soc_top"

# Create project
create_project -force $project_name $project_dir -part $part

# Add RTL sources
add_files -norecurse {
    ../rtl/core/risc_core_top.v
    ../rtl/core/control_unit.v
    ../rtl/core/reg_file.v
    ../rtl/core/alu.v
    ../rtl/core/imm_gen.v
    ../rtl/uart/uart_top.v
    ../rtl/uart/baud_gen.v
    ../rtl/uart/uart_tx.v
    ../rtl/uart/uart_rx.v
    ../rtl/peripherals/mux_4to1.v
    ../rtl/peripherals/demux_1to4.v
    ../rtl/peripherals/ascii_encoder.v
    ../rtl/peripherals/ascii_decoder.v
    ../rtl/peripherals/barrel_shifter_4bit.v
    ../rtl/peripherals/lfsr_4bit.v
    ../rtl/peripherals/sync_fifo.v
    ../rtl/peripherals/bin_to_bcd.v
    ../rtl/soc_top.v
}

# Add constraints
add_files -fileset constrs_1 ../constraints/fpga_pinout.xdc

# Set top module
set_property top $top_module [current_fileset]

# Synthesis settings
set_property STEPS.SYNTH_DESIGN.ARGS.MORE_OPTIONS {-retiming -no_srlextract} [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY full [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.GATED_CLOCK_CONVERSION off [get_runs synth_1]

# Run synthesis
launch_runs synth_1 -jobs 4
wait_on_run synth_1

# Report timing
open_run synth_1 -name netlist_1
report_timing_summary -file ../reports/synth_timing.rpt
report_utilization -file ../reports/synth_util.rpt
report_power -file ../reports/synth_power.rpt

# Save checkpoint
write_checkpoint -force ../checkpoints/synth.dcp

# Close project
close_project

puts "Synthesis completed successfully!"
puts "Check reports in ../reports/ and checkpoint in ../checkpoints/"