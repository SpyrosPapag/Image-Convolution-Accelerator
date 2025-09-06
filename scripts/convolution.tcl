set DESIGN_NAME convolution
set compile_command "compile_ultra"
set resultdir "../results_$DESIGN_NAME"
exec mkdir -p -- $resultdir

analyze -format verilog {
                        ../src/convolution.v \
                        ../src/datapath.v    \
                        ../src/macarray.v    \
                        ../src/mac.v         \
                        ../src/fifo.v        \
                        ../src/control.v     
                        }   
elaborate $DESIGN_NAME
link
check_design
read_sdc ../scripts/convolution.sdc
set_max_area 0

eval $compile_command

report_timing  > $resultdir/timing_report.rpt
report_qor > $resultdir/qor_report.rpt
report_area -hierarchy > $resultdir/area_report.rpt
report_power -hierarchy > $resultdir/power_report.rpt

change_names -h -rules verilog
write -h -f verilog -output $resultdir/${DESIGN_NAME}_compiled.v
write_sdf $resultdir/${DESIGN_NAME}.sdf

quit