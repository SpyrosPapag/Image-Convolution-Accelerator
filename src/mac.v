module mac #(
  parameter activation_width = 9,
  parameter weight_width = 9,
  parameter sum_width = 32
)(
  input clk, rstn, new_weights,
  input signed  [weight_width-1:0]     w_i,
  input signed  [activation_width-1:0] act_i,
  input signed  [sum_width-1:0]        prev_sum,

  output signed [weight_width-1:0]     w_o,
  output signed [activation_width-1:0] act_o,
  output signed [sum_width-1:0]        next_sum
);
  localparam prod_width = 2*activation_width - 1; // 17-bits

  // regs
  reg signed [weight_width-1:0] w_reg;
  reg signed [activation_width-1:0] act_reg;
  reg signed [sum_width-1:0] next_sum_reg;

  // wires
  wire signed [prod_width-1:0] prod_w;
  wire signed [sum_width-1:0] next_sum_w;

  // MAC
  assign prod_w = w_reg * act_i;
  assign next_sum_w = {{sum_width-prod_width{prod_w[prod_width-1]}}, prod_w} + prev_sum;

  // capture activation and sum to transmit
  always @ (posedge clk or negedge rstn) begin
    if (!rstn) begin
      act_reg <= {activation_width{1'b0}};
      next_sum_reg <= {sum_width{1'b0}};
    end 
    else begin
      act_reg <= act_i;
      next_sum_reg <= next_sum_w;
    end
  end
  
  // get new weights
  always @ (posedge clk or negedge rstn) begin
    if (!rstn)
      w_reg <= {weight_width{1'b0}}; 
    else 
      if(new_weights) w_reg <= w_i;
  end

  // transmit activation
  assign act_o = act_reg;
  // transmit sum
  assign next_sum = next_sum_reg;
  // transmit weight
  assign w_o = w_reg;
endmodule