// regfile_dbg: FPGA-safe three-read-port register file (32 x 32).
// Hardware repair for original Terasic DE2 Cyclone II (EP2C35F672C6).
//
// The original unpacked RAM array was inferred as two dual-clock M4K RAMs by
// Quartus II 13.0. Quartus warned that their read-during-write behavior was
// undefined and might differ from RTL simulation (warning 276027).
//
// Here EACH architectural register is an explicitly instantiated flip-flop
// bank. Thus Quartus cannot turn asynchronous read ports into clocked block
// RAM read ports. Reads are combinational, and writes occur on falling edges.
// This preserves the lab's WB-to-Decode half-cycle behavior and store data.
// Register $0 is hardwired to zero, and all GPRs power up to zero.
module regfile_dbg (
    input             clk,
    input             we3,
    input      [4:0]  ra1, ra2, wa3,
    input      [31:0] wd3,
    output     [31:0] rd1, rd2,
    input      [4:0]  ra4,
    output     [31:0] rd4
);
    wire [31:0] gpr [0:31];
    assign gpr[0] = 32'b0;

    genvar i;
    generate
        for (i = 1; i < 32; i = i + 1) begin : gpr_bank
            localparam [4:0] INDEX = i;
            reg [31:0] data = 32'b0;
            always @(negedge clk) begin
                if (we3 && (wa3 == INDEX))
                    data <= wd3;
            end
            assign gpr[i] = data;
        end
    endgenerate

    assign rd1 = gpr[ra1];
    assign rd2 = gpr[ra2];
    assign rd4 = gpr[ra4];
endmodule
