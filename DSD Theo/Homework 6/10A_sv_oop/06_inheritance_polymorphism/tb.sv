`timescale 1ns/1ps
class Transaction;
  static int count=0;
  int id;
  rand bit [7:0] a,b;
  function new(); id=count++; endfunction
`ifdef NONVIRTUAL_KIND
  function string kind(); return "Transaction"; endfunction
`else
  virtual function string kind(); return "Transaction"; endfunction
`endif
  virtual function bit [8:0] expected();
    return {1'b0,a}+{1'b0,b};
  endfunction
  function void print();
    $display("id=%0d kind=%s a=%0d b=%0d expected=%0d",id,kind(),a,b,expected());
  endfunction
endclass
class SubTransaction extends Transaction;
  constraint c_pos {a>=b;}
  function new(); super.new(); endfunction
  virtual function string kind(); return "SubTransaction"; endfunction
  virtual function bit [8:0] expected(); return {1'b0,a}-{1'b0,b}; endfunction
endclass
class ErrTransaction extends Transaction;
  // No explicit new(): inherits the base constructor call.
  bit inject_error=1;
  virtual function string kind(); return "ErrTransaction"; endfunction
  virtual function bit [8:0] expected();
    return super.expected() + (inject_error ? 9'd1 : 9'd0);
  endfunction
endclass
module tb;
  Transaction t;
  SubTransaction s;
  ErrTransaction e,downcast;
  Transaction list[$];
  initial begin
    $display("E06 INHERITANCE AND POLYMORPHISM");
    t=new(); s=new(); e=new();
    if (!t.randomize()) $fatal(1,"t randomize failed");
    if (!s.randomize()) $fatal(1,"s randomize failed");
    if (!e.randomize()) $fatal(1,"e randomize failed");
    list.push_back(t);list.push_back(s);list.push_back(e);
    foreach(list[i]) list[i].print();
    if ($cast(downcast,list[2])) $display("$cast(Err, list[2]) = SUCCESS");
    else $display("$cast(Err, list[2]) = FAILURE");
    if ($cast(downcast,list[1])) $display("$cast(Err, list[1]) = SUCCESS");
    else $display("$cast(Err, list[1]) = FAILURE (correct)");
    $finish;
  end
endmodule
