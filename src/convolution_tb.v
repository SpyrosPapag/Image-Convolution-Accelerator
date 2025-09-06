module convolution_tb;

    parameter IMG_WIDTH = 128;
    parameter IMG_HEIGHT = 128;
    parameter padding = 1;
    parameter kernel_rows = 3;
    parameter kernel_columns = 3;
    parameter weight_width = 8;
    parameter activation_width = 8;

    reg clk, rst, start, load;
    reg [kernel_rows*kernel_columns*weight_width-1:0] weights_i;
    reg [weight_width-1:0] weight_array [0:kernel_rows*kernel_columns-1];
    reg [activation_width-1:0] image_input_mem [IMG_HEIGHT-1:0][IMG_WIDTH-1:0];
    wire done;
    wire [$clog2(IMG_HEIGHT+2*padding)-1:0] row_idx;
    wire [$clog2(IMG_WIDTH+2*padding)-1:0] col_idx;

    integer i, j;

    // memories
    reg [activation_width-1:0] image_mem [0:IMG_HEIGHT*IMG_WIDTH-1];
    reg [activation_width-1:0] padded_image_mem [0:(IMG_HEIGHT-1)+2*padding][0:(IMG_WIDTH-1)+2*padding];
    reg [activation_width-1:0] out_mem   [0:IMG_HEIGHT-1][0:IMG_WIDTH-1];

    always@(*) begin
        for (i = 0; i <= (IMG_HEIGHT-1)+2*padding; i = i + 1)
            for (j = 0; j <= (IMG_WIDTH-1)+2*padding; j = j + 1)
                if (i > padding-1 && i <= (IMG_HEIGHT-1)+padding && j > padding-1 && j <= (IMG_WIDTH-1)+padding)
                    padded_image_mem[i][j] = image_mem[(i-padding)*IMG_WIDTH+j-padding];
                else
                    padded_image_mem[i][j] = {activation_width{1'b0}};
    end

    // Connect to image_input

    wire zero_in;
    wire [1:0] get_prev;
    wire [activation_width*kernel_columns-1:0] image_input;
    assign image_input = (get_prev == 2'd1)? {padded_image_mem[row_idx][col_idx], padded_image_mem[row_idx + 1][col_idx - 1]                 , padded_image_mem[row_idx + 1][(IMG_WIDTH-1)+2*padding]     }:
                         (get_prev == 2'd2)? {padded_image_mem[row_idx][col_idx], padded_image_mem[row_idx]    [(IMG_WIDTH-1)+2*padding]     , padded_image_mem[row_idx + 1][(IMG_WIDTH-1)+2*padding-1]   }:
                                             {padded_image_mem[row_idx][col_idx], padded_image_mem[row_idx + 1][(zero_in)?{(IMG_WIDTH-1)+2*padding{1'b0}}:(col_idx - 1)], padded_image_mem[row_idx + 2][(zero_in)?{(IMG_WIDTH-1)+2*padding{1'b0}}:(col_idx - 2)]};

    wire [activation_width-1:0] probe;
    assign probe = padded_image_mem[1][127];


    // write output pixel
    localparam og_width_log2 = $clog2(IMG_WIDTH);
    localparam og_height_log2 = $clog2(IMG_HEIGHT);
    localparam trgt_log2 = $clog2(IMG_WIDTH*IMG_HEIGHT);
    
    wire [(weight_width + activation_width) * 2-1:0] pixel_value;
    wire [trgt_log2-1:0] target_idx;
    reg [trgt_log2-1:0] target_idx_reg;

    always@(posedge clk) begin
        if(!done) begin
            target_idx_reg <= target_idx;
            out_mem[target_idx[trgt_log2-1 : og_width_log2]][target_idx[og_height_log2-1 : 0]] <= pixel_value;
            //$display("pixel: %h\t\t\t\t\n", pixel_value);
        end
    end

    convolution #(
        .IMG_WIDTH(IMG_WIDTH),
        .IMG_HEIGHT(IMG_HEIGHT),
        .padding(padding),
        .kernel_rows(kernel_rows),
        .kernel_columns(kernel_columns),
        .weight_width(weight_width),
        .activation_width(activation_width)
    ) dut (
        .clk(clk),
        .rstn(rst),
        .start(start),
        .load(load),
        .image_input(image_input),
        .weights_i(weights_i),
        .weights_loaded(weights_loaded),
        .done(done),
        .image_row(row_idx),
        .image_col(col_idx),
        .write_idx(target_idx),
        .write_val(pixel_value),
        .output_zero_in(zero_in),
        .output_get_prev(get_prev)
    );

    // Clock generation
    always #5 clk = ~clk;

    integer row, col, idx;
    integer file;
    initial begin
        // idle
        $readmemh("./input.hex", image_mem);

        clk = 0; rst = 0; start = 0;
        #20 rst = 1;

        // load weights
        $readmemh("./weights.hex", weight_array);
        weights_i = 0;
        for (i = 0; i < kernel_rows*kernel_columns; i = i + 1) begin
            weights_i = weights_i | weight_array[i] << (i * weight_width);
            // $display("array: %h\tweights_i: %h",weight_array[i], weights_i);
        end
        load = 1'b1;

        // weights loaded
        wait(weights_loaded);
        load = 1'b0;
        
        // start processing
        start = 1'b1;
        @(posedge clk) start = 1'b0;

        // done
        wait(done);
        $display("done\n");

        file = $fopen("output.hex", "w");
        for (row = 0; row < IMG_HEIGHT; row = row + 1) begin
            for (col = 0; col < IMG_WIDTH; col = col + 1) begin
                idx = row * IMG_WIDTH + col;
                $fwrite(file, "%02h\n", out_mem[idx[trgt_log2-1 : og_width_log2]][idx[og_height_log2-1 : 0]]);
            end
        end
        $writememh("./output.hex", out_mem);
        #20 $finish;
    end

endmodule

