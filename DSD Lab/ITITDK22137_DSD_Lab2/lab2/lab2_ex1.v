// DSD Lab 2 - Experiment 1
// Board: Terasic DE2, Cyclone II EP2C35F672C6
// Student ID: 22137 - display last four digits: 2137

module hex7seg (
    input      [3:0] hex,
    output reg [6:0] seg
);
    // Active low: 0 = ON, 1 = OFF
    // seg[0] = a, ..., seg[6] = g
    always @(*) begin
        case (hex) // gfedcba
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
            default: seg = 7'b1111111;
        endcase
    end
endmodule

module lab2_ex1 #(
    parameter [15:0] STUDENT_ID = 16'h2137
)(
    input         CLOCK_50,
    input  [3:0]  KEY,
    input  [17:0] SW,
    output [17:0] LEDR,
    output [8:0]  LEDG,
    output [6:0]  HEX0, HEX1, HEX2, HEX3,
    output [6:0]  HEX4, HEX5, HEX6, HEX7
);
    wire [6:0] s0, s1, s2, s3;

    assign LEDR = SW;
    assign LEDG = 9'b000000000;

    // HEX3..HEX0 display SW[15:0].
    hex7seg d0 (.hex(SW[3:0]),   .seg(s0));
    hex7seg d1 (.hex(SW[7:4]),   .seg(s1));
    hex7seg d2 (.hex(SW[11:8]),  .seg(s2));
    hex7seg d3 (.hex(SW[15:12]), .seg(s3));

    // HEX7..HEX4 display 2137 from left to right.
    hex7seg d4 (.hex(STUDENT_ID[3:0]),   .seg(HEX4));
    hex7seg d5 (.hex(STUDENT_ID[7:4]),   .seg(HEX5));
    hex7seg d6 (.hex(STUDENT_ID[11:8]),  .seg(HEX6));
    hex7seg d7 (.hex(STUDENT_ID[15:12]), .seg(HEX7));

    // SW17 = 1 blanks HEX3..HEX0.
    assign HEX0 = SW[17] ? 7'b1111111 : s0;
    assign HEX1 = SW[17] ? 7'b1111111 : s1;
    assign HEX2 = SW[17] ? 7'b1111111 : s2;
    assign HEX3 = SW[17] ? 7'b1111111 : s3;
endmodule