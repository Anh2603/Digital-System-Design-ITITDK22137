`timescale 1ns/1ps

module tb_mux21_Behavioural;

    reg i0, i1, sel;
    wire y;

    mux21_Behavioural DUT(
        .i0(i0),
        .i1(i1),
        .sel(sel),
        .y(y)
    );

    initial begin
        i0=0; i1=0; sel=0; #10;
        i0=0; i1=0; sel=1; #10;
        i0=0; i1=1; sel=0; #10;
        i0=0; i1=1; sel=1; #10;
        i0=1; i1=0; sel=0; #10;
        i0=1; i1=0; sel=1; #10;
        i0=1; i1=1; sel=0; #10;
        i0=1; i1=1; sel=1; #10;
    end

endmodule