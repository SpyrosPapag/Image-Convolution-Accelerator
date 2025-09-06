gui_open_window Wave
gui_sg_create General
gui_sg_create Control
gui_sg_create Datapath
gui_list_add_group -id Wave.1 {Datapath Control}

gui_sg_addsignal -group Control {
    convolution_tb.dut.cntrl.new_weights                    \
    convolution_tb.dut.cntrl.weights_loaded                 \
    convolution_tb.dut.cntrl.weight_idx                     \
    convolution_tb.dut.cntrl.w_count                        \
    convolution_tb.dut.cntrl.state                          \
    convolution_tb.dut.cntrl.next                           \
    convolution_tb.dut.cntrl.row_count                      \
    convolution_tb.dut.cntrl.col_count                      \
    convolution_tb.dut.cntrl.target_idx                     \
    convolution_tb.dut.zero_in_vec                          \
    convolution_tb.dut.get_prev                             \
    convolution_tb.dut.cntrl.done                                 
}

gui_set_radix -radix binary -signals {
    convolution_tb.dut.cntrl.state                          \
    convolution_tb.dut.cntrl.next                           \
    convolution_tb.dut.zero_in_vec                          \
    } -window Wave.1

gui_set_radix -radix decimal -signals {
    convolution_tb.dut.cntrl.row_count                      \
    convolution_tb.dut.cntrl.col_count                      \
    convolution_tb.dut.cntrl.weight_idx                     \
    convolution_tb.dut.cntrl.w_count                        \
    convolution_tb.dut.cntrl.target_idx                     \
    convolution_tb.dut.get_prev                             \
    } -window Wave.1

gui_sg_addsignal -group Datapath {
    convolution_tb.dut.data.weight_i[23:16]                 \
    convolution_tb.dut.data.weight_i[15:8]                  \
    convolution_tb.dut.data.weight_i[7:0]                   \
    convolution_tb.dut.data.act_i[23:16]                    \
    convolution_tb.dut.data.act_i[15:8]                     \
    convolution_tb.dut.data.act_i[7:0] 
    convolution_tb.image_input                     \
    convolution_tb.get_prev                     \
    convolution_tb.zero_in                     \
    convolution_tb.probe                   \
    convolution_tb.row_idx                     \
    convolution_tb.col_idx                     \
    convolution_tb.dut.data.FIFO_0.tail                     \
    convolution_tb.dut.data.FIFO_0.head                     \
    convolution_tb.dut.data.add0                            \
    convolution_tb.dut.data.FIFO_1.head                     \
    convolution_tb.dut.data.pixel_value                     \
    convolution_tb.dut.data.sum
}

gui_set_radix -radix decimal -signals {
    convolution_tb.dut.data.weight_i[23:16]                 \
    convolution_tb.dut.data.weight_i[15:8]                  \
    convolution_tb.dut.data.weight_i[7:0]                   
    } -window Wave.1

run