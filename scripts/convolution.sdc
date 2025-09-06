## timing contstraints

set clk_port clk
set reset_port rstn
set clk_period 520
create_clock -name $clk_port -period $clk_period [get_ports $clk_port]
set_false_path -from $reset_port

set_input_delay 0.00 -clock  $clk_port [all_inputs]
set_output_delay 0.00 -clock  $clk_port [all_outputs]

set_clock_uncertainty 0.00  [get_clocks $clk_port]

set_max_delay -from [get_clocks $clk_port] -to [get_clocks $clk_port] $clk_period