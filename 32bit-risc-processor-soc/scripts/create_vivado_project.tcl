# Vivado Project Creation Script for 32-Bit RISC Processor SoC
# Run with: vivado -mode batch -source scripts/create_vivado_project.tcl
# Or source in Vivado Tcl Console: source scripts/create_vivado_project.tcl

# =============================================================================
# CONFIGURATION - Modify these for your target board
# =============================================================================
set project_name "risc_soc"
set project_dir "./vivado_project"
# Artix-7 100T (Arty A7-100T): xc7a100tcsg324-1
# Artix-7 35T (Arty A7-35T): xc7a35ticsg324-1L
# Kintex-7 325T (KC705): xc7k325tffg900-2
# Virtex-7 485T (VC707): xc7vx485tffg1761-2
set part "xc7a100tcsg324-1"
set top_module "soc_top"
set target_board "arty_a7_100t"  # Options: arty_a7_100t, arty_a7_35t, kc705, vc707, custom

# =============================================================================
# PROJECT CREATION
# =============================================================================
puts "Creating Vivado project: $project_name"
puts "Target part: $part"
puts "Top module: $top_module"

create_project -force $project_name $project_dir -part $part

# =============================================================================
# ADD RTL SOURCES
# =============================================================================
puts "Adding RTL sources..."

# Core RTL
add_files -norecurse {
    ../rtl/core/risc_core_top.v
    ../rtl/core/control_unit.v
    ../rtl/core/reg_file.v
    ../rtl/core/alu.v
    ../rtl/core/imm_gen.v
}

# UART RTL
add_files -norecurse {
    ../rtl/uart/uart_top.v
    ../rtl/uart/baud_gen.v
    ../rtl/uart/uart_tx.v
    ../rtl/uart/uart_rx.v
}

# Peripheral RTL
add_files -norecurse {
    ../rtl/peripherals/mux_4to1.v
    ../rtl/peripherals/demux_1to4.v
    ../rtl/peripherals/ascii_encoder.v
    ../rtl/peripherals/ascii_decoder.v
    ../rtl/peripherals/barrel_shifter_4bit.v
    ../rtl/peripherals/lfsr_4bit.v
    ../rtl/peripherals/sync_fifo.v
    ../rtl/peripherals/bin_to_bcd.v
}

# SoC Top
add_files -norecurse {
    ../rtl/soc_top.v
}

# =============================================================================
# ADD CONSTRAINTS
# =============================================================================
puts "Adding constraints..."
add_files -fileset constrs_1 ../constraints/fpga_pinout.xdc

# =============================================================================
# SET TOP MODULE
# =============================================================================
set_property top $top_module [current_fileset]

# =============================================================================
# BOARD-SPECIFIC CONFIGURATION
# =============================================================================
if {$target_board == "arty_a7_100t"} {
    puts "Configuring for Arty A7-100T..."
    # Board files will be auto-detected if installed
    # set_property board_part digilentinc.com:arty-a7-100t:part0:1.0 [current_project]
} elseif {$target_board == "arty_a7_35t"} {
    puts "Configuring for Arty A7-35T..."
    # set_property board_part digilentinc.com:arty-a7-35t:part0:1.0 [current_project]
} elseif {$target_board == "kc705"} {
    puts "Configuring for KC705..."
    # set_property board_part xilinx.com:kc705:part0:0.9 [current_project]
} elseif {$target_board == "vc707"} {
    puts "Configuring for VC707..."
    # set_property board_part xilinx.com:vc707:part0:0.9 [current_project]
}

# =============================================================================
# SYNTHESIS SETTINGS
# =============================================================================
puts "Configuring synthesis settings..."
set_property STEPS.SYNTH_DESIGN.ARGS.MORE_OPTIONS {-retiming -no_srlextract} [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY full [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.GATED_CLOCK_CONVERSION off [get_runs synth_1]
set_property STEPS.SYNTH_DESIGN.ARGS.DIRECTIVE RuntimeOptimized [get_runs synth_1]

# =============================================================================
# IMPLEMENTATION SETTINGS
# =============================================================================
puts "Configuring implementation settings..."
set_property STEPS.OPT_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.PLACE_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE Explore [get_runs impl_1]

# =============================================================================
# BITSTREAM SETTINGS
# =============================================================================
puts "Configuring bitstream settings..."
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 66 [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

# =============================================================================
# SIMULATION SETTINGS
# =============================================================================
puts "Configuring simulation settings..."
# Add simulation sources
add_files -fileset sim_1 -norecurse {
    ../tb/tb_risc_core.v
    ../tb/tb_uart.v
    ../tb/tb_soc_top.v
}

set_property TOP tb_soc_top [get_filesets sim_1]
set_property xsim.simulate.runtime {-all} [get_filesets sim_1]

# =============================================================================
# MARK DEBUG SIGNALS (for ILA)
# =============================================================================
# Uncomment to enable debug on key signals
# set_property MARK_DEBUG true [get_nets -hierarchical *core_inst/pc_reg*]
# set_property MARK_DEBUG true [get_nets -hierarchical *core_inst/instr*]
# set_property MARK_DEBUG true [get_nets -hierarchical *uart_inst/tx_serial*]
# set_property MARK_DEBUG true [get_nets -hierarchical *uart_inst/rx_serial*]
# set_property MARK_DEBUG true [get_nets -hierarchical *gpio_out*]

# =============================================================================
# SAVE PROJECT
# =============================================================================
save_project
puts ""
puts "=========================================="
puts "Project created successfully!"
puts "=========================================="
puts "Project: $project_dir/$project_name.xpr"
puts ""
puts "Next steps:"
puts "1. Run Synthesis:     launch_runs synth_1"
puts "2. Run Implementation: launch_runs impl_1"
puts "3. Generate Bitstream: launch_runs impl_1 -to_step write_bitstream"
puts "4. Or run all:        make vivado_all"
puts ""
puts "For simulation:"
puts "  Open Simulation:    open_project $project_dir/$project_name.xpr"
puts "  Run Behavioral Sim: launch_simulation -simset sim_1 -mode behavioral"
puts "=========================================="