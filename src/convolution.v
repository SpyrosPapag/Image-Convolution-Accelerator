module convolution #(
    parameter IMG_WIDTH = 128,
    parameter IMG_HEIGHT = 128,
    parameter padding = 1,
    parameter kernel_rows = 3,
    parameter kernel_columns = 3,
    parameter weight_width = 8,
    parameter activation_width = 8
)(
    input  clk, rstn, start, load,
    input [activation_width*kernel_columns-1:0] image_input,
    input [kernel_rows*kernel_columns*weight_width-1:0] weights_i,
    output weights_loaded, done,
    output [$clog2(IMG_HEIGHT+2*padding)-1:0] image_row,
    output [$clog2(IMG_WIDTH+2*padding)-1:0] image_col,
    output [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] write_idx,
    output [(weight_width + activation_width) * 2-1:0] write_val,
    output output_zero_in,
    output [1:0] output_get_prev
);
/*
    always@(*)
	    for (i=0; i<IMG_HEIGHT;i=i+1)
		    for (j=0; j<IMG_WIDTH;j=j+1)
			    out_mem[i][j]=image_mem[i][j];

    assign done =1'b1;
*/
    integer i, j;

    localparam rows_log2 = $clog2(kernel_rows);
    localparam height_log2 = $clog2((IMG_HEIGHT-1)+2*padding);
    localparam widht_log2 = $clog2((IMG_WIDTH-1)+2*padding);
    localparam trgt_log2 = $clog2(IMG_WIDTH*IMG_HEIGHT);

    // control
    wire new_weights, zero_in, start_write;
    wire [widht_log2-1:0] zero_in_vec;
    assign zero_in_vec = {widht_log2{zero_in}}; // extend zero_in to same size as col_idx
    assign output_zero_in = zero_in;
    wire [1:0] get_prev;
    assign output_get_prev = get_prev;
    wire [rows_log2-1:0] weight_idx;
    wire [height_log2-1:0] row_idx;
    wire [widht_log2-1:0] col_idx;
    wire [trgt_log2-1:0] target_idx;

    assign image_row = row_idx;
    assign image_col = col_idx;

    assign write_idx = target_idx;

    control #(
        .IMG_HEIGHT(IMG_HEIGHT),
        .IMG_WIDTH(IMG_WIDTH),
        .padding(padding),
        .rows(kernel_rows)
    )
    cntrl
    (
        .clk(clk),
        .rstn(rstn),
        .load(load),
        .start(start),
        .new_weights(new_weights),
        .done(done),
        .zero_in(zero_in),
        .get_prev(get_prev),
        .weight_idx(weight_idx),
        .weights_loaded(weights_loaded),
        .row_idx(row_idx),
        .col_idx(col_idx),
        .target_idx(target_idx)
    );

    // datapath
    localparam acc_width = (weight_width + activation_width) * 2; // 32
    wire [activation_width*kernel_columns-1:0] act_i;
    assign act_i = image_input;

    wire [acc_width-1:0] pixel_value;

    assign write_val = pixel_value;

    wire [weight_width-1:0] weights [1: kernel_rows*kernel_columns];
    genvar gi;
    generate
        for (gi = 1; gi <= kernel_rows*kernel_columns; gi = gi + 1) begin: unpacked
            assign weights[gi] = weights_i[weight_width*gi-1:weight_width*(gi-1)];
        end    
    endgenerate
    
    wire [weight_width*kernel_columns-1:0] weight_i;
    assign weight_i = {weights[kernel_rows*(kernel_columns - weight_idx)], weights[kernel_rows*(kernel_columns - weight_idx) - 1], weights[kernel_rows*(kernel_columns - weight_idx) - 2]};

    datapath #(
        .weight_width(weight_width),
        .activation_width(activation_width),
        .rows(kernel_rows),
        .columns(kernel_columns)
    )
    data
    (
        .clk(clk),
        .rstn(rstn),
        .new_weights(new_weights),
        .weight_i(weight_i), //weight_i(LSB)->7,8,9 ,, weight_i(MSB)->1,2,3
        .act_i(act_i),
        .pixel_value(pixel_value)
    );
endmodule