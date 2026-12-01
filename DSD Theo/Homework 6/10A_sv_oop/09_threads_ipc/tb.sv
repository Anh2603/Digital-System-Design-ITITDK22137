`timescale 1ns/1ps
module tb;
`ifdef MORE_KEYS
  localparam int BUS_KEYS=2;
`else
  localparam int BUS_KEYS=1;
`endif
`ifdef SMALL_MAILBOX
  localparam int MBOX_DEPTH=1;
`else
  localparam int MBOX_DEPTH=2;
`endif
  mailbox #(int) mbx=new(MBOX_DEPTH);
  semaphore bus=new(BUS_KEYS);
  event done_ev;
  task automatic delay_print(string who,int d);
    #d; $display("t=%0t %s completed",$time,who);
  endtask
  task automatic take_bus(string who,int hold_ns,int start_ns);
    #start_ns;
    bus.get(1);
    $display("t=%0t %s acquired bus",$time,who);
    #hold_ns;
    bus.put(1);
    $display("t=%0t %s released bus",$time,who);
  endtask
  task automatic producer();
    for(int i=0;i<4;i++) begin
      mbx.put(i*100);
      $display("t=%0t producer put %0d (depth=%0d)",$time,i*100,mbx.num());
    end
  endtask
  task automatic consumer();
    int v;
    repeat(4) begin
      #7; mbx.get(v);
      $display("t=%0t consumer got %0d",$time,v);
    end
  endtask
  initial begin
    $timeformat(-9,0," ns",0);
    $display("E09 THREADS / IPC mailbox_depth=%0d keys=%0d",MBOX_DEPTH,BUS_KEYS);
    fork delay_print("A",5); delay_print("B",10); join
    $display("t=%0t after join",$time);
    fork delay_print("C",5); delay_print("D",10); join_any
    $display("t=%0t after join_any",$time);
    wait fork;
    $display("t=%0t after wait fork",$time);
    fork delay_print("E",5); join_none
    $display("t=%0t after join_none",$time);
    #6;
    $display("t=%0t after parent #6",$time);
    fork
      take_bus("T1",10,0);
      take_bus("T2",3,1);
    join
    $display("t=%0t after semaphore",$time);
    fork producer(); consumer(); join
    $display("t=%0t after mailbox",$time);
    fork
      begin #2; -> done_ev; $display("t=%0t done_ev triggered",$time); end
      begin wait(done_ev.triggered); $display("t=%0t event observed",$time); end
    join
    $finish;
  end
endmodule
