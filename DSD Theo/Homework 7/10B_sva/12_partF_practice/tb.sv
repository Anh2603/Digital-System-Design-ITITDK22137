`timescale 1ns/1ps
// OPTIONAL study scaffold for Part F1. Edit stimuli and property definitions
// yourself to satisfy the report's request for a PASS and a FAIL for each P1-P6.
module tb;
  logic clk=0,rst=1;
  logic start=0,busy=0,done=0,req=0,ack=0;
  logic ready=0,write=0,irq=0;
  logic [1:0] state=0;
  logic [7:0] addr=0,result=0;
  logic valid_in=0,valid_out=0;
  int errors=0;
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction

  P1_NEXT: assert property (@(posedge clk) disable iff (rst) start |=> busy)
    else begin errors++; $display("cycle %0d: P1_NEXT FAIL",cyc()); end
  P1_HOLD: assert property (@(posedge clk) disable iff (rst)
                           busy && !done |=> (busy || done))
    else begin errors++; $display("cycle %0d: P1_HOLD FAIL",cyc()); end
  P2: assert property (@(posedge clk) disable iff (rst) ack |-> $past(req))
    else begin errors++; $display("cycle %0d: P2 FAIL",cyc()); end
  P3: assert property (@(posedge clk) disable iff (rst)
                      $fell(rst) |-> ##[1:10] $rose(ready))
    else begin errors++; $display("cycle %0d: P3 FAIL",cyc()); end
  P4: assert property (@(posedge clk) disable iff (rst) state!=2'b11)
    else begin errors++; $display("cycle %0d: P4 FAIL",cyc()); end
  P5: assert property (@(posedge clk) disable iff (rst)
                      write && addr==0 |-> ##2 irq ##1 !irq)
    else begin errors++; $display("cycle %0d: P5 FAIL",cyc()); end
  P6_VALID: assert property (@(posedge clk) disable iff (rst) valid_in |=> valid_out)
    else begin errors++; $display("cycle %0d: P6_VALID FAIL",cyc()); end
  P6_KNOWN: assert property (@(posedge clk) disable iff (rst)
                           valid_out |-> !$isunknown(result))
    else begin errors++; $display("cycle %0d: P6_KNOWN FAIL",cyc()); end

  task automatic t(); @(negedge clk); endtask
  initial begin
    $dumpfile("wave.vcd");$dumpvars(0,tb);
    t(); t(); rst=0;
    t(); start=1;req=1;write=1;addr=0;valid_in=1;
    t(); start=0;busy=1;req=0;ack=1;write=0;valid_in=0;valid_out=1;result=8'h23;
    t(); irq=1;ack=0;done=1;valid_out=0;
    t(); busy=0;done=0;irq=0;ready=1;
    repeat(12) t();
    $display("SUMMARY: Part F practice scaffold errors=%0d",errors);
    $finish;
  end
endmodule
