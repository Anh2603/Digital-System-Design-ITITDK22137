`timescale 1ns/1ps
interface stream_if(input logic clk,rst_n);
  logic valid=0,ready=0;
  logic [7:0] data=0;
  property p_valid_hold; valid && !ready |=> valid; endproperty
  property p_data_stable; valid && !ready |=> $stable(data); endproperty
  property p_no_x; valid |-> !$isunknown(data); endproperty
  property p_bounded; $rose(valid) |-> ##[0:8] ready; endproperty
  int stalls=0,failures=0;
  A_HOLD: assert property (@(posedge clk) disable iff (!rst_n) p_valid_hold)
    else begin failures++; $display("%0t A_HOLD: valid dropped before ready",$time); end
  A_STABLE: assert property (@(posedge clk) disable iff (!rst_n) p_data_stable)
    else begin failures++; $display("%0t A_STABLE: data changed while waiting",$time); end
  A_NOX: assert property (@(posedge clk) disable iff (!rst_n) p_no_x)
    else begin failures++; $display("%0t A_NOX: X on data while valid",$time); end
  A_BOUND: assert property (@(posedge clk) disable iff (!rst_n) p_bounded)
    else begin failures++; $display("%0t A_BOUND: no ready within 8 cycles",$time); end
  C_STALL: cover property (@(posedge clk) disable iff (!rst_n)
                           (valid && !ready)[*3] ##1 ready) stalls++;
endinterface

module sink(stream_if bus);
  int received=0,clock_count=0;
  // Ready once every four cycles: bounded wait (at most 3 low cycles).
  always @(negedge bus.clk) begin
    if (!bus.rst_n) begin bus.ready=0; clock_count=0; end
    else begin
      clock_count++;
      bus.ready=((clock_count%4)==0);
    end
  end
  always @(posedge bus.clk)
    if (bus.rst_n && bus.valid && bus.ready) begin
      received++;
      $display("%0t SINK transfer #%0d data=%0d",$time,received,bus.data);
    end
endmodule

module source(stream_if bus);
  bit bad=0;
  bit source_done=0;
  int sent=0;
  task automatic send_one(int idx);
    int waited;
    bit completed;
    @(negedge bus.clk);bus.valid=1;bus.data=8'(idx+10);
    waited=0;completed=0;
    while (!completed) begin
      @(posedge bus.clk);
      if (bus.ready && bus.valid) begin completed=1;sent++; end
      else begin
        @(negedge bus.clk);
        waited++;
        if (bad && idx==4 && waited==1) bus.data=bus.data+1'b1; // violate STABLE
        if (bad && idx==7 && waited==1) begin
          bus.valid=0;completed=1; // violate HOLD; transfer is lost
          $display("%0t SOURCE intentionally dropped transfer 8",$time);
        end
      end
    end
    @(negedge bus.clk);bus.valid=0;
  endtask
  initial begin
    bad=$test$plusargs("BAD");
    wait(bus.rst_n);
    for (int i=0;i<12;i++) send_one(i);
    source_done=1;
  end
endmodule

module tb;
  logic clk=0,rst_n=0;
  stream_if bus(clk,rst_n);
  source u_source(bus);
  sink u_sink(bus);
  always #5 clk=~clk;
  initial begin
    $dumpfile("wave.vcd");$dumpvars(0,tb);
    repeat(2) @(negedge clk);rst_n=1;
    wait(u_source.source_done);
    repeat(4) @(negedge clk);
    $display("SUMMARY: source_sent=%0d sink_received=%0d assertion_errors=%0d stalls=%0d BAD=%0b",
             u_source.sent,u_sink.received,bus.failures,bus.stalls,$test$plusargs("BAD"));
    $finish;
  end
endmodule
