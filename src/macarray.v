module macarray #(
    parameter rows = 3,
    parameter columns = 3,
    parameter activation_width = 8,
    parameter weight_width = 8,
    parameter acc_width = 32
)(
    input clk, rstn, new_weights,
    input [weight_width*columns-1:0] weight_i,
    input [activation_width*columns-1:0] act_i,
    output [acc_width*rows-1:0] out
);
    wire signed [activation_width:0] activation_w [1:rows+1]  [1:columns]; // 9-bits
    wire signed [weight_width:0]     weight_w     [1:rows+1]  [1:columns]; // 9-bits
    wire signed [acc_width-1:0]      accumulate_w [1:rows]    [1:columns+1];

    genvar gi, gj;
    generate
        // first column zero in
        for (gi = 1; gi <= rows; gi = gi + 1) begin: first_column
            assign accumulate_w[gi][1] = {acc_width{1'b0}};
        end

        for (gj = 1; gj <= columns; gj = gj + 1) begin: first_act_line
            // activations
            assign activation_w[1][gj] = $signed({1'b0, act_i[activation_width*gj-1:activation_width*(gj-1)]}); // extend act to 9 bits and keep it positive
            // weights
            assign weight_w[1][gj] = $signed({weight_i[weight_width*gj-1], weight_i[weight_width*gj-1:weight_width*(gj-1)]}); // sign extention to 9 bits
        end

        // macs
        for (gi = 1; gi <= rows; gi = gi + 1) begin: lines
            for (gj = 1; gj <= columns; gj = gj + 1) begin: cols 
                mac #(
                        .activation_width(activation_width + 1),
                        .weight_width(weight_width + 1),
                        .sum_width(acc_width)
                     )
                     PE
                     (
                        .clk(clk),
                        .rstn(rstn),
                        .new_weights(new_weights),
                        .w_i(weight_w[gi][gj]),
                        .act_i(activation_w[gi][gj]),
                        .prev_sum(accumulate_w[gi][gj]),
                        .w_o(weight_w[gi+1][gj]),
                        .act_o(activation_w[gi+1][gj]),
                        .next_sum(accumulate_w[gi][gj+1])
                     );
            end
        end

        // output
        for (gi = 1; gi <= rows; gi = gi + 1) begin: outputs
            assign out[acc_width*gi-1:acc_width*(gi-1)] = accumulate_w[gi][columns+1];
        end
    endgenerate

    
endmodule