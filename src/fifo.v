module fifo #(
    parameter width = 32,
    parameter length = 2
)(
    input clk, rstn,
    input [width-1:0] tail,
    output [width-1:0] head
);

    wire [width-1:0] nums [length:0];
    assign nums[0] = tail;
    assign head = nums[length];

    genvar i;
    generate
        for (i = 0; i < length; i = i + 1) begin: regs
            register #(width) regi (
                                    .clk(clk),
                                    .rstn(rstn),
                                    .in(nums[i]),
                                    .out(nums[i+1])    
                                );
        end
    endgenerate
endmodule

module register #(
    parameter width = 32
)(
    input clk, rstn,
    input [width-1:0] in,
    output [width-1:0] out
);
    reg [width-1:0] out_reg;
    assign out = out_reg;
    always @(posedge clk or negedge rstn) begin
        if(!rstn)
            out_reg <= {width{1'b0}};
        else
            out_reg <= in;
    end
endmodule