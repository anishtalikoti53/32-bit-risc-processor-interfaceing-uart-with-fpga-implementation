## FPGA Pinout and Timing Constraints for Xilinx Vivado 2025.2
## Target: 32-bit RISC Processor SoC @ 25 MHz
## Compatible with Xilinx Artix-7, Kintex-7, Virtex-7 series

###############################################################################
# Clock Constraint
###############################################################################
create_clock -period 40.000 -name sys_clk -waveform {0.000 20.000} [get_ports clk]

###############################################################################
# Input/Output Delay Constraints
###############################################################################
# UART RX input delay (relative to sys_clk)
set_input_delay -clock sys_clk -min -0.500 [get_ports uart_rx]
set_input_delay -clock sys_clk -max  2.000 [get_ports uart_rx]

# GPIO input delay
set_input_delay -clock sys_clk -min -0.500 [get_ports gpio_in[*] ]
set_input_delay -clock sys_clk -max  2.000 [get_ports gpio_in[*] ]

# UART TX output delay
set_output_delay -clock sys_clk -min -0.500 [get_ports uart_tx]
set_output_delay -clock sys_clk -max  2.000 [get_ports uart_tx]

# GPIO output delay
set_output_delay -clock sys_clk -min -0.500 [get_ports gpio_out[*] ]
set_output_delay -clock sys_clk -max  2.000 [get_ports gpio_out[*] ]

###############################################################################
# Pin Assignments (Example for Artix-7 AC701 / Arty A7-100T)
# Modify according to your target board
###############################################################################

# System Clock (200 MHz differential on AC701, 100 MHz on Arty)
# set_property -dict { PACKAGE_PIN E3   IOSTANDARD LVDS } [get_ports clk_p]
# set_property -dict { PACKAGE_PIN D3   IOSTANDARD LVDS } [get_ports clk_n]
# For single-ended clock input (e.g., Arty A7-100T pin H16):
set_property -dict { PACKAGE_PIN H16  IOSTANDARD LVCMOS33 } [get_ports clk]

# UART TX (Arty A7-100T: Pin A14 / JA1)
set_property -dict { PACKAGE_PIN A14  IOSTANDARD LVCMOS33 } [get_ports uart_tx]

# UART RX (Arty A7-100T: Pin B14 / JA2)
set_property -dict { PACKAGE_PIN B14  IOSTANDARD LVCMOS33 } [get_ports uart_rx]

# GPIO Output [7:0] (Arty A7-100T: Pmod JA/JB)
set_property -dict { PACKAGE_PIN C14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[0] }]
set_property -dict { PACKAGE_PIN D14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[1] }]
set_property -dict { PACKAGE_PIN E14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[2] }]
set_property -dict { PACKAGE_PIN F14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[3] }]
set_property -dict { PACKAGE_PIN G14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[4] }]
set_property -dict { PACKAGE_PIN H14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[5] }]
set_property -dict { PACKAGE_PIN J14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[6] }]
set_property -dict { PACKAGE_PIN K14  IOSTANDARD LVCMOS33 } [get_ports { gpio_out[7] }]

# GPIO Input [7:0] (Arty A7-100T: Pmod JC)
set_property -dict { PACKAGE_PIN L14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[0] }]
set_property -dict { PACKAGE_PIN M14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[1] }]
set_property -dict { PACKAGE_PIN N14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[2] }]
set_property -dict { PACKAGE_PIN P14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[3] }]
set_property -dict { PACKAGE_PIN R14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[4] }]
set_property -dict { PACKAGE_PIN T14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[5] }]
set_property -dict { PACKAGE_PIN U14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[6] }]
set_property -dict { PACKAGE_PIN V14  IOSTANDARD LVCMOS33 } [get_ports { gpio_in[7] }]

###############################################################################
# Timing Exception Constraints
###############################################################################
# Multi-cycle paths for slow peripherals (if needed)
# set_multicycle_path -from [get_pins -hierarchical *periph*] -to [get_pins -hierarchical *core*] 2
# set_multicycle_path -from [get_pins -hierarchical *core*] -to [get_pins -hierarchical *periph*] 2

# False paths between async clock domains (if any)
# set_false_path -from [get_clocks uart_baud_clk] -to [get_clocks sys_clk]
# set_false_path -from [get_clocks sys_clk] -to [get_clocks uart_baud_clk]

###############################################################################
# Physical Constraints (Optional - for floorplanning)
###############################################################################
# Place core near center
# create_pblock pblock_core
# add_cells_to_pblock [get_pblocks pblock_core] [get_cells -hierarchical *core_inst*]
# resize_pblock [get_pblocks pblock_core] -add { SLICE_X20Y50:SLICE_X40Y70 }

# Place UART near I/O
# create_pblock pblock_uart
# add_cells_to_pblock [get_pblocks pblock_uart] [get_cells -hierarchical *uart_inst*]
# resize_pblock [get_pblocks pblock_uart] -add { SLICE_X0Y50:SLICE_X10Y70 }

###############################################################################
# Synthesis Constraints
###############################################################################
# Prevent optimization of key signals
# set_property DONT_TOUCH true [get_nets -hierarchical *pc_reg*]
# set_property DONT_TOUCH true [get_nets -hierarchical *uart_tx_serial*]
# set_property DONT_TOUCH true [get_nets -hierarchical *uart_rx_serial*]

# Mark debug nets for ILA
# set_property MARK_DEBUG true [get_nets -hierarchical *core_inst/pc_reg*]
# set_property MARK_DEBUG true [get_nets -hierarchical *core_inst/instr*]
# set_property MARK_DEBUG true [get_nets -hierarchical *uart_tx_serial*]
# set_property MARK_DEBUG true [get_nets -hierarchical *uart_rx_serial*]

###############################################################################
# Bitstream Generation Settings
###############################################################################
# set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
# set_property CONFIG_VOLTAGE 3.3 [current_design]
# set_property CFGBVS VCCO [current_design]