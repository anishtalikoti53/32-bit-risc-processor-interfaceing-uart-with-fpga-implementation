# Vivado Bitstream Generation Script for 32-Bit RISC Processor SoC
# Run with: vivado -mode batch -source scripts/vivado_bitstream.tcl

# Project settings
set project_name "risc_soc"
set project_dir "./vivado_project"

# Open implemented project
open_project $project_dir/$project_name.xpr

# Open implemented design
open_run impl_1

# Bitstream settings
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 66 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property BITSTREAM.CONFIG.SPI_FALL_EDGE YES [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

# Generate bitstream
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1

# Copy bitstream to output directory
file copy -force [glob $project_dir/$project_name.runs/impl_1/*.bit] ../outputs/risc_soc.bit

# Generate bin file for flash programming
write_bitstream -force -bin_file ../outputs/risc_soc.bin

# Report final timing
report_timing_summary -file ../reports/final_timing.rpt

# Close project
close_project

puts "Bitstream generation completed successfully!"
puts "Bitstream: ../outputs/risc_soc.bit"
puts "Binary:    ../outputs/risc_soc.bin"
puts "Timing:    ../reports/final_timing.rpt"