module mux8_tree(input [7:0] d, input [2:0] s, output y);
    wire [3:0] l1;
    wire [1:0] l2;
    assign l1[0]=s[0]?d[1]:d[0];
    assign l1[1]=s[0]?d[3]:d[2];
    assign l1[2]=s[0]?d[5]:d[4];
    assign l1[3]=s[0]?d[7]:d[6];
    assign l2[0]=s[1]?l1[1]:l1[0];
    assign l2[1]=s[1]?l1[3]:l1[2];
    assign y=s[2]?l2[1]:l2[0];
endmodule
