module comparator4(input [3:0] a,b, output eq,gt,lt);
    wire [4:0] diff;
    assign diff={1'b0,a}-{1'b0,b};
    assign lt=diff[4];
    assign eq=(diff==5'd0);
    assign gt=~lt & ~eq;
endmodule
