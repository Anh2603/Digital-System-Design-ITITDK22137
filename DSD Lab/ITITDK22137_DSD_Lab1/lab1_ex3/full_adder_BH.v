module full_adder_BH(
    input a, b, c,
    output reg sum, carry
);

    always @(*) begin
        sum = a ^ b ^ c;
        carry = (a & b) | (b & c) | (c & a);
    end

endmodule