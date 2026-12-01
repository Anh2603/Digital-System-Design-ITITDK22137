`timescale 1ns/1ps
module tb;
  logic clk=0,rst_n=0,vin=0;
  logic [7:0] din=0;
  logic vout;
  logic [9:0] dout;
  int transfers=0,errs=0,received=0;
  pipe dut(.*);
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction

  property p_data;
    logic [7:0] x;
    @(posedge clk) disable iff (!rst_n)
      (vin, x=din) |-> ##3 (vout && dout==10'(x)*3+1);
  endproperty
  A_DATA: assert property (p_data)
    else begin errs++; $display("cycle %2d: A_DATA pipeline output %0d wrong",cyc(),dout); end
  always @(posedge clk)
    if (rst_n && vout) begin received++; $display("cycle %2d: OUTPUT dout=%0d",cyc(),dout); end

  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    repeat(2) @(negedge clk); rst_n=1;
    for (int i=0;i<30;i++) begin
      @(negedge clk);
      vin=(i%3!=2);
      din=(i==7) ? 8'd100 : 8'($urandom());
      if (vin) transfers++;
    end
    @(negedge clk) vin=0;
    repeat(6) @(negedge clk);
    $display("SUMMARY: transfers=%0d outputs=%0d assertion_errors=%0d",transfers,received,errs);
    $finish;
  end
endmodule
