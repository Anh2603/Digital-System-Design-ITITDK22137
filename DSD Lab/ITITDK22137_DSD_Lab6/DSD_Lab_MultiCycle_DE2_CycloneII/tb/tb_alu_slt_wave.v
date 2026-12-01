`timescale 1ns/1ps

module tb_alu_slt_wave;
    reg [31:0] a, b;
    reg [2:0] alucontrol;
    wire [31:0] result;
    wire zero;

    alu dut(a, b, alucontrol, result, zero);

    initial begin
        $dumpfile("sim/alu_slt_wave.vcd");
        $dumpvars(0, tb_alu_slt_wave);

        alucontrol = 3'b111; // SLT

        // Negative overflow: -2147483648 < 1
        a = 32'h80000000;
        b = 32'h00000001;
        #10;

        // Positive overflow: 2147483647 > -1
        a = 32'h7FFFFFFF;
        b = 32'hFFFFFFFF;
        #10;

        // Normal SLT: 5 < 7
        a = 32'h00000005;
        b = 32'h00000007;
        #10;

        // Normal SLT: 9 > 4
        a = 32'h00000009;
        b = 32'h00000004;
        #10;

        $finish;
    end
endmodule
