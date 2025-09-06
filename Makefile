SHELL = /bin/bash
VCS = vcs
VCS_OPTS = -full64 -q -debug_access+all -timescale=1ns/1ns
GUI_OPTS = -gui=dve #-i ./scripts/waves.tcl
TSIM_OPTS = -timescale=1ps/1ps -full64 -debug_access+r

image  = "images/lenna.png"
outhex = "output.hex"
outimage = "result.png"

DBG?=0
ifeq ($(DBG),1)
    GUI = $(GUI_OPTS)
    RM =
else
    GUI =
    RM = rm input.hex $(outhex)
endif

pre_syn: compile_pre_syn run_sim_pre_syn

compile_pre_syn:
	$(VCS) $(VCS_OPTS) -o simv_convolution -f src/convolution.f | tee compile_pre_syn.log

run_sim_pre_syn: simv_convolution
	./scripts/img_to_hex.py $(image)
	./simv_convolution $(GUI) | tee run.log
	./scripts/hex_to_img.py $(outhex) $(outimage)
	

post_syn: compile_post_syn run_sim_post_syn

compile_post_syn:
	vcs $(TSIM_OPTS) -sdf max:convolution_tb.dut:results_convolution/convolution.sdf  +neg_tchk src/convolution_tb.v results_convolution/convolution_compiled.v \
	/usr/local/eda/synLibs/asap7/7nm/verilog/*.v -o convolution_timing | tee compile_post_syn.log

run_sim_post_syn:
	./convolution_timing +vcs+init+memfile+convolution_tb.image_mem=./input.hex \
	+vcs+init+memfile+convolution_tb.weight_array=./weights.hex $(GUI)

synthesis:
	cd ./syn_files/ && \
	dc_shell -f ../scripts/convolution.tcl | tee ../syn.log

clean:
	rm -rf convolution_timing ./syn_files/*.mr ./syn_files/*.syn ./syn_files/*.pvl ./syn_files/*.svf ./syn_files/*.log ./results_convolution ./*.daidir ./*.key ./*.out ./*.vpd ./*.log csrc sreg DVEfiles simv_convolution $(outimage)