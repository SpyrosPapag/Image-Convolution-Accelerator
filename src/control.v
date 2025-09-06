module control #(
    parameter IMG_WIDTH = 128,
    parameter IMG_HEIGHT = 128,
    parameter padding = 1,
    parameter rows = 3,
    parameter[4:0] IDLE = 0, LOAD_WEIGHTS = 1, WEIGHTS_LOADED = 2, START_PROCESSING = 3, DONE = 4,
    parameter rows_log2 = $clog2(rows),
    parameter height_log2 = $clog2((IMG_HEIGHT-1)+2*padding),
    parameter widht_log2 = $clog2((IMG_WIDTH-1)+2*padding),
    parameter trgt_log2 = $clog2(IMG_WIDTH*IMG_HEIGHT)
)(
    input clk, rstn, load, start,
    output new_weights, done, zero_in, weights_loaded,
    output [1:0] get_prev,
    output [rows_log2-1:0] weight_idx,
    output [height_log2-1:0] row_idx,
    output [widht_log2-1:0] col_idx,
    output [trgt_log2-1:0] target_idx
);


reg[4:0] state, next;
//############################################################
// reg[31:0] cycles;
// always @(posedge clk or negedge rstn)begin
//     if(!rstn || (state[START_PROCESSING] != 1'b1))
//         cycles <= 32'd0;
//     else
//         cycles <= cycles + 32'd1;
// end
//############################################################
always @(posedge clk or negedge rstn)begin
    if(!rstn)
        state <= 5'b00001; // IDLE
    else
        state <= next;
end

// regs for outputs
reg new_weights_reg, done_reg, zero_in_reg, weights_loaded_reg;
assign new_weights = new_weights_reg;
assign weights_loaded = weights_loaded_reg;
assign done = done_reg;
assign zero_in = zero_in_reg;

reg [1:0] get_prev_reg;
assign get_prev = get_prev_reg;

reg [rows_log2-1:0] weight_idx_reg;
// assign weight_idx = weight_idx_reg;

reg [height_log2-1:0] row_idx_reg;
// assign row_idx = row_idx_reg;

reg [widht_log2-1:0] col_idx_reg;
// assign col_idx = col_idx_reg;

// counters
reg [rows_log2-1:0] w_count;
assign weight_idx = w_count;
always @(posedge clk) begin
    if(state[LOAD_WEIGHTS]) begin
        w_count <= w_count + 1;
    end
    else w_count <= {rows_log2{1'b0}}; // reset weight counter
end

reg [height_log2-1:0] row_count;
reg [widht_log2-1:0] col_count;
assign row_idx = row_count;
assign col_idx = col_count;
always @(posedge clk) begin
    if(state[START_PROCESSING] && (!start)) begin
        if(col_count == (IMG_WIDTH-1)+2*padding) begin // last column of row
            row_count <= row_count + 1;
            col_count <= {widht_log2{1'b0}};
        end
        else col_count <= col_count + 1;
    end
    else begin
        row_count <= {height_log2{1'b0}}; // reset row counter
        col_count <= {widht_log2{1'b0}}; // reset column counter
    end
end

reg start_write_reg;
reg [trgt_log2-1:0] target_idx_reg;
wire wr_wait;
assign wr_wait = (row_count > 0) && (col_count > 4) && (col_count < 7);
always @(posedge clk) begin
    if(start_write_reg) target_idx_reg <= {trgt_log2{1'b0}};
    else if((target_idx_reg != IMG_WIDTH*IMG_HEIGHT-1) && !wr_wait) target_idx_reg <= target_idx_reg + 1;
end
assign target_idx = target_idx_reg;

always @(state or load or start or w_count or row_count or col_count or target_idx_reg) begin
    next = 5'b00000;
    done_reg = 1'b0;
    zero_in_reg = 1'b0;
    start_write_reg = 1'b0;
    get_prev_reg = 2'b00;
    case (1'b1)
        state[IDLE]: begin
            new_weights_reg = 1'b0; // no new weights
            weights_loaded_reg = 1'b0; // no weights loaded
            if(load) next[LOAD_WEIGHTS] = 1'b1;
            else next[IDLE] = 1'b1;
        end
        
        state[LOAD_WEIGHTS]: begin
            new_weights_reg = 1'b1;
            weights_loaded_reg = 1'b0;
            // weight_idx_reg = w_count;
            if(w_count == rows - 1) next[WEIGHTS_LOADED] = 1'b1; // this is the last load
            else next[LOAD_WEIGHTS] = 1'b1; // more weights to come
        end

        state[WEIGHTS_LOADED]: begin
            weights_loaded_reg = 1'b1;
            new_weights_reg = 1'b0; // no new weights
            if(load) next[LOAD_WEIGHTS] = 1'b1;
            else if(start) next[START_PROCESSING] = 1'b1;
            else next[WEIGHTS_LOADED] = 1'b1;
        end

        state[START_PROCESSING]: begin
            weights_loaded_reg = 1'b1;
            new_weights_reg = 1'b0;
            // row_idx_reg = row_count;
            // col_idx_reg = col_count;
            // outputs logic
            if((col_count == 6) && (row_count == {height_log2{1'b0}})) begin
                start_write_reg = 1'b1;
            end
            
            // inputs logic
            if(col_count < {{widht_log2-2{1'b0}},2'b10}) begin // col_idx < 2
                
                if(row_count == {height_log2{1'b0}}) begin // first row
                    zero_in_reg = 1'b1;
                end
                else begin // other row
                    if(col_count == {widht_log2{1'b0}}) begin // first column
                        get_prev_reg = 2'd2;
                    end
                    else begin // second column
                        get_prev_reg = 2'd1;
                    end   
                end
            end

            // next state logic
            if(load) next[LOAD_WEIGHTS] = 1'b1;
            else if(start) next[START_PROCESSING] = 1'b1;
            else if(target_idx_reg == IMG_WIDTH*IMG_HEIGHT-1) next[DONE] = 1'b1;
            else next[START_PROCESSING] = 1'b1;
        end

        state[DONE]: begin
            done_reg = 1'b1;
            weights_loaded_reg = 1'b1;
            new_weights_reg = 1'b0; // no new weights
            if(load) next[LOAD_WEIGHTS] = 1'b1;
            else if(start) next[START_PROCESSING] = 1'b1;
            else next[DONE] = 1'b1;
        end

        default: begin
            new_weights_reg = 1'b0;
            weights_loaded_reg = 1'b0;
        end
    endcase
end
endmodule