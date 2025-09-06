module datapath #(
    parameter weight_width = 8,
    parameter activation_width = 8,
    parameter rows = 3,
    parameter columns = 3,
    parameter acc_width = (weight_width + activation_width) * 2 // 32
)(
    input clk, rstn, new_weights,
    input [weight_width*columns-1:0] weight_i,
    input [activation_width*columns-1:0] act_i,
    output [acc_width-1:0] pixel_value
);
    

    wire [acc_width*rows-1:0] array_out;
    
    // mac array
    macarray #(
        .rows(3),
        .columns(3),
        .activation_width(8),
        .weight_width(8),
        .acc_width(32)
    )
    arr
    (
        .clk(clk),
        .rstn(rstn),
        .new_weights(new_weights),
        .weight_i(weight_i),
        .act_i(act_i),
        .out(array_out)
    );

    // fifo
    wire signed [acc_width-1:0] head;
    fifo #(
        .width(acc_width),
        .length(2)
    )
    FIFO_0
    (
        .clk(clk),
        .rstn(rstn),
        .tail(array_out[acc_width-1:0]), // result of first row
        .head(head)
    );

    // extra adder 0
    wire signed [acc_width-1:0] add0;
    assign add0 = $signed(array_out[acc_width*2-1:acc_width]) + $signed(head);
    
    // extra fifo
    wire signed [acc_width-1:0] sum;
    fifo #(
        .width(acc_width),
        .length(2)
    )
    FIFO_1
    (
        .clk(clk),
        .rstn(rstn),
        .tail(add0),
        .head(sum)
    );

    // extra adder 1
    wire signed [acc_width-1:0] pixel_value_full;
    assign pixel_value_full = $signed(array_out[acc_width*3-1:acc_width*2]) + $signed(sum);
    
    assign pixel_value = ((pixel_value_full[acc_width-1] == 1'b0) && (pixel_value_full > {{acc_width-activation_width{1'b0}}, {activation_width{1'b1}}}))? {activation_width{1'b1}}:
                                                                                                                  (pixel_value_full[acc_width-1] == 1'b1)? {activation_width{1'b0}}:
                                                                                                                                                            pixel_value_full       ;
endmodule