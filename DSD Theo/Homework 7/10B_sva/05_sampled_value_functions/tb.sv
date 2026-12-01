`timescale 1ns/1ps
module tb;
  logic clk=0,rst_n=0,car=0;
  logic [2:0] light;
  logic [3:0] timer;
  logic [2:0] previous_light=0;
  int fails=0;
  traffic_fsm dut(.*);
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction
  default clocking cb @(posedge clk); endclocking
  default disable iff (!rst_n);

  A_ONEHOT: assert property ($onehot(light))
    else begin fails++; $display("cycle %2d: A_ONEHOT FAILED light=%b",cyc(),light); end
  A_KNOWN: assert property (!$isunknown(light))
    else begin fails++; $display("cycle %2d: A_KNOWN FAILED",cyc()); end
  A_G2Y: assert property ($fell(light[0]) |-> light[1])
    else begin fails++; $display("cycle %2d: A_G2Y FAILED",cyc()); end
  A_YLEN: assert property ($rose(light[1]) |-> light[1] ##1 light[1] ##1 !light[1])
    else begin fails++; $display("cycle %2d: A_YLEN FAILED",cyc()); end
  A_STABLE: assert property (light[2] && timer<2 |=> $stable(light))
    else begin fails++; $display("cycle %2d: A_STABLE FAILED",cyc()); end
  A_TIMER: assert property ($stable(light) && $past(rst_n) |-> timer==4'($past(timer)+1))
    else begin fails++; $display("cycle %2d: A_TIMER FAILED timer=%0d",cyc(),timer); end
  A_COUNT: assert property ($countones(light)==1)
    else begin fails++; $display("cycle %2d: A_COUNT FAILED light=%b",cyc(),light); end
  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    repeat(2) @(negedge clk);
    rst_n=1;
    repeat(140) begin
      @(negedge clk);
      if (light != previous_light) begin
        $display("cycle %2d: LIGHT changed %b -> %b, timer=%0d",
                 cyc(),previous_light,light,timer);
        previous_light=light;
      end
      car=($urandom_range(0,3)==0);
      // Ensures the deliberately injected BUG is actually exercised.
      if (light==3'b010 && timer==1) car=1;
    end
    $display("SUMMARY: assertion failures=%0d",fails);
    $finish;
  end
endmodule
