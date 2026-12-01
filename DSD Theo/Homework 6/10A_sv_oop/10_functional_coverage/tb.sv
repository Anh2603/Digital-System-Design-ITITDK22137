`timescale 1ns/1ps
package cov_pkg;
  typedef enum bit[1:0] {ADD,SUB,AND_OP,OR_OP} op_t;
  class AluTxn;
    rand bit [7:0] a,b;
    rand op_t op;
`ifdef WEIGHT_CORNERS
    // The exact weighting suggested by Example 10's experiment.
    constraint c_corner {
      a dist {0 := 1, 255 := 1, [1:254] :/ 8};
      b dist {0 := 1, 255 := 1, [1:254] :/ 8};
    }
`endif
  endclass
  class Coverage;
    covergroup alu_cg with function sample(bit [7:0] a, bit [7:0] b, op_t op);
      option.per_instance=1;
      cp_op: coverpoint op;
      cp_a: coverpoint a {
        bins zero={0}; bins low={[1:15]}; bins mid={[16:239]};
        bins high={[240:254]}; bins max={255};
      }
      cp_b: coverpoint b {
        bins zero={0}; bins max={255}; bins other=default;
      }
      op_x_a: cross cp_op,cp_a;
    endgroup
    function new(); alu_cg=new(); endfunction
    function void report(string step);
      $display("%s total=%0.2f%% op=%0.2f%% a=%0.2f%% b=%0.2f%% op_x_a=%0.2f%%",
          step,alu_cg.get_inst_coverage(),
          alu_cg.cp_op.get_inst_coverage(),alu_cg.cp_a.get_inst_coverage(),
          alu_cg.cp_b.get_inst_coverage(),alu_cg.op_x_a.get_inst_coverage());
    endfunction
  endclass
endpackage
module tb;
  import cov_pkg::*;
  AluTxn t;
  Coverage cv;
  initial begin
    $display("E10 FUNCTIONAL COVERAGE");
    t=new(); cv=new();
    for(int i=1;i<=400;i++) begin
      if(!t.randomize()) $fatal(1,"E10 randomize failed");
      cv.alu_cg.sample(t.a,t.b,t.op);
      if (i==10 || i==50 || i==100 || i==200 || i==400)
        cv.report($sformatf("random samples=%0d",i));
    end
    for(int k=0;k<4;k++) begin
      op_t selected;
      selected=op_t'(k);
      cv.alu_cg.sample(0,0,selected);
      cv.alu_cg.sample(255,255,selected);
    end
    cv.report("after eight directed corner samples");
    $finish;
  end
endmodule
