`timescale 1ns/1ps
package rand_pkg;
  typedef enum bit [1:0] {ADD,SUB,AND_OP,OR_OP} op_t;
  class RandomTxn;
    rand bit [7:0] a,b;
    rand op_t op;
    randc bit [1:0] tag;
    rand int unsigned len;
    rand bit [3:0] data[];
    constraint c_range { a inside {[0:100]}; b inside {[0:100]}; }
    constraint c_dist { op dist { ADD := 4, SUB := 2, AND_OP := 1, OR_OP := 1 }; }
    constraint c_impl { (op==SUB) -> (a>=b); }
    // Prevent post_randomize() from turning b=100 into 101 for AND.
    constraint c_and_range { (op==AND_OP) -> (b<100); }
    constraint c_len { len inside {[1:4]}; data.size()==len; }
    constraint c_elems { foreach(data[i]) data[i]<10; }
    constraint c_order { solve op before a; }
    function void post_randomize();
      if (op==AND_OP) b |= 8'h01;
    endfunction
    function string data_text();
      string str="{";
      foreach(data[i]) str={str, i ? ",":"",$sformatf("%0d",data[i])};
      return {str,"}"};
    endfunction
    function void display(string note="txn");
      $display("%s op=%s a=%0d b=%0d tag=%0d len=%0d data=%s",note,op.name(),a,b,tag,len,data_text());
    endfunction
  endclass
endpackage
module tb;
  import rand_pkg::*;
  RandomTxn t;
  int count[4];
  int dice;
  int ok;
  int saved_a;
  initial begin
    $display("E08 CONSTRAINED RANDOMIZATION");
    t=new();
    for(int k=0;k<6;k++) begin
      if(!t.randomize()) $fatal(1,"randomize failed in first six");
      t.display($sformatf("sample %0d",k));
    end
    if(!t.randomize() with {op==SUB; a==50;}) $fatal(1,"directed SUB failed");
    t.display("inline SUB");
    for(int i=0;i<2000;i++) begin
      if(!t.randomize()) $fatal(1,"histogram randomize failed");
      count[int'(t.op)]++;
    end
    $display("HISTOGRAM (2000) ADD=%0d SUB=%0d AND=%0d OR=%0d",count[0],count[1],count[2],count[3]);
    ok=t.randomize() with {a>200;};
    $display("conflicting randomize with c_range ON -> %0d",ok);
    t.c_range.constraint_mode(0);
    ok=t.randomize() with {a>200;};
    $display("with c_range OFF -> %0d a=%0d",ok,t.a);
    t.c_range.constraint_mode(1);
    saved_a=t.a;
    ok=t.randomize() with {a>200;};
    $display("conflict again -> %0d, a before=%0d after=%0d",ok,saved_a,t.a);
    t.a.rand_mode(0); t.a=7;
    if(!t.randomize()) $fatal(1,"fixed a=7 failed");
    t.display("fixed a=7");
    if (!std::randomize(dice) with { dice inside {[1:6]}; }) $fatal(1,"dice failed");
    $display("std::randomize dice=%0d urandom_range=%0d",dice,$urandom_range(1,6));
    $finish;
  end
endmodule
