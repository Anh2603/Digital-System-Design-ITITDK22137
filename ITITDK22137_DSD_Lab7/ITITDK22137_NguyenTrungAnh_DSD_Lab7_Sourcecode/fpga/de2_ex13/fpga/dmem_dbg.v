// dmem_dbg: FPGA-safe 64 x 32 word data memory with a debug read port.
// Hardware repair for original Terasic DE2 Cyclone II (EP2C35F672C6).
//
// Quartus II 13.0 originally inferred an M4K with a clocked read address.
// That cannot faithfully represent the combinational read path expected by
// this pipelined CPU when WB captures ReadDataM on the next rising edge.
//
// Explicit per-word flip-flops force truly combinational reads on both ports.
// This memory is small (64 words), so it fits comfortably in Cyclone II LEs.
module dmem_dbg (
    input             clk, we,
    input      [31:0] a, wd,
    output     [31:0] rd,
    input      [5:0]  dbg_wa,
    output     [31:0] dbg_rd
);
    wire [31:0] memword [0:63];
    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : dmem_bank
            localparam [5:0] INDEX = i;
            reg [31:0] data = 32'b0;
            always @(posedge clk) begin
                if (we && (a[7:2] == INDEX))
                    data <= wd;
            end
            assign memword[i] = data;
        end
    endgenerate
    assign rd = memword[a[7:2]];
    assign dbg_rd = memword[dbg_wa];
endmodule
