`timescale 1ns/1ps
module tb;
  logic clk=0;
  always #5 clk=~clk;
  add_if vif(clk);
`ifdef USE_MODPORT
  adder_reg_modport dut(.bus(vif));
`else
  adder_reg dut(.clk(clk),.rst_n(vif.rst_n),.in_valid(vif.in_valid),
                .a(vif.a),.b(vif.b),.sum(vif.sum),.out_valid(vif.out_valid));
`endif
  int errors=0;
  int expected;
  initial begin
    $timeformat(-9,0," ns",0);
    $display("E04 CLOCKING BLOCK (default output skew = 2ns)");
    vif.rst_n=0;
    vif.in_valid=0; vif.a=0; vif.b=0;
    #12; vif.rst_n=1;
    for (int k=0;k<5;k++) begin
      expected=70*k+7;
      @(vif.cb);
      vif.cb.a <= 8'(50*k);
      vif.cb.b <= 8'(20*k+7);
      vif.cb.in_valid <= 1;
      @(vif.cb);
      vif.cb.in_valid <= 0;
`ifndef EARLY_CHECK
      @(vif.cb); // sample the settled registered output
`endif
      if (vif.cb.out_valid !== 1'b1 || vif.cb.sum !== 9'(expected)) begin
        $display("E04 CHECK ERROR k=%0d time=%0t got=(%0d,valid=%b) expected=%0d",
                 k,$time,vif.cb.sum,vif.cb.out_valid,expected);
        errors++;
      end else $display("E04 k=%0d t=%0t sum=%0d valid=%b PASS", k,$time,vif.cb.sum,vif.cb.out_valid);
    end
    $display("E04 SUMMARY errors=%0d %s",errors,errors?"FAIL":"PASS");
    $finish;
  end
endmodule
