create_clock -name clk -period 10.0 [get_ports clk]
set_clock_uncertainty 0.15 [get_clocks clk]
set_clock_transition 0.10 [get_clocks clk]

set_input_delay  1.0 -clock clk [get_ports {rst_n uart_rx cap_in adc_cmp}]
set_output_delay 1.0 -clock clk [all_outputs]

set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin Y [get_ports {rst_n uart_rx cap_in adc_cmp}]
set_load 0.03 [all_outputs]
set_max_fanout 12 [current_design]
