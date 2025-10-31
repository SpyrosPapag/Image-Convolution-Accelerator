# Image-Convolution-Accelerator

This repo contains the last lab exercise for the course *"Design of VLSI Systems*" of the **Department of Computer Engineering & Informatics** in **University of Patras**.

## Objective

The objective is to implement an image convolution accelerator and its testbench for the following problem:
*	Image dimensions are 128x128 pixels in grayscale.
*	 Kernel size is 3x3.
*	The input image is stored in a memory, image_mem and the output image is stored in a memory, out_mem. Both are implemented as register files.
*	The accelerator can read up to 3 pixels per clock cycle.
*	The accelerator can write just 1 pixel per clock cycle.
*	The testbench fills up image_mem with the input image and sends the kernel weights for the convolution.
*	The accelerator writes the output to out_mem.

After implementation the circuit was synthesized(with Synopsys Design Compiler) and post-synthesis timing simulation was performed(VCS & DVE).

As can be seen, the problem is not strictly defined so the following assumptions were made:
*	Output image has the same dimensions as input image, so the input image is padded by 1 pixel on all sides and the kernel stride is 1.
*	After exploring multiple architectures, a systolic MAC array seemed the most interesting one. The visualization of the thought process behind this choice can be seen(not very well explained) in the Excel file “pre-code system design thought process”.

## File explanation

1.	The folder *"images"* contains 3 image inputs for testing.
2.	The folder *"results_convolution"* contains the synthesis output reports, the delay file for post-synthesis timing simulation and the gate-level Verilog code.
3.	The folder *"scripts"* contains scripts in TCL and Python used for synthesis and simulation.
4.	The folder *"src"* contains all the Verilog code files of the implementation as well as the testbench.
5.	The folder *"syn_files"* contains the library for synthesis and the synthesis output files(not in the repo).
6.	The file *"fsm.jpg"* is an image of the FSM the control unit implements.
7.	The file *"image.hex"* contains the hex values of the input image(*"padded_input.hex*" is the same but with the padding).
8.	The file *"output.hex*" contains the hex values of the output image.
9.	The file *"result.png"* is the output image for a sharpen kernel.
10.	The file *"weights.hex*" contains the hex values of the kernel weights(from top to bottom and from left to right). The lines after the first 9 values are weights of different kernels(during simulation it throws a warning but it doesn’t matter).
11.	The file *"Makefile*" contains the rules for everything.

