# Vivado Implementation Script for 32-Bit RISC Processor SoC
# Run with: vivado -mode batch -source scripts/vivado_impl.tcl

# Project settings
set project_name "risc_soc"
set project_dir "./vivado_project"

# Open synthesized project
open_project $project_dir/$project_name.xpr

# Open synthesized design
open_run synth_1 -name netlist_1

# Implementation settings
set_property STEPS.OPT_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.PLACE_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]

# Run implementation
launch_runs impl_1 -jobs 4
wait_on_run impl_1

# Report timing
open_run impl_1
report_timing_summary -file ../reports/impl_timing.rpt
report_utilization -file ../reports/impl_util.rpt
report_power -file ../reports/impl_power.rpt
report_drc -file ../reports/impl_drc.rpt

# Save checkpoint
write_checkpoint -force ../checkpoints/impl.dcp

# Close project
close_project

puts "Implementation completed successfully!"
puts "Check reports in ../reports/ and checkpoint in ../checkpoints/"