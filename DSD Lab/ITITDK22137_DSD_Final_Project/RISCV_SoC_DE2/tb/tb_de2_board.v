`timescale 1ns/1ps
module tb_de2_board;
    parameter LAB=0;
    reg clk=0;
    always #10 clk=~clk;
    reg [0:0] key=1'b1;
    reg [15:0] sw=16'ha5c0;
    wire [17:0] led;
    wire [8:0] ledg;
    wire tx;
    top_de2 dut(clk,key,sw,led,ledg,tx);
    initial begin
        #1 key=0; #120 key=1;
    end
    initial begin
        #40000000;
        $fatal(1,"DE2 Lab %0d timed out",LAB);
    end
    task pass;
      begin
        $display("PASS DE2 Lab %0d",LAB);
        $finish;
      end
    endtask
    generate
      if (LAB==0) begin
        initial begin
          #200;
          if(led[14:0]!==sw[14:0]) $fatal(1,"lab00 mapping");
          sw=16'h1248; #20;
          if(led[14:0]!==sw[14:0] || tx!==1'b1) $fatal(1,"lab00 outputs");
          pass;
        end
      end else if (LAB==1) begin
        initial begin
          sw=16'h0023; #200;
          if({led[15],led[7:0]}!==9'h005) $fatal(1,"ADD");
          sw=16'h0833; #20;
          if({led[15],led[7:0]}!==9'h100) $fatal(1,"SUB and ZERO");
          pass;
        end
      end else if (LAB==7) begin
        initial begin
          wait(led[15:0]===sw);
          wait(led[15:0]===16'h0001);
          pass;
        end
      end else if (LAB==8) begin
        reg [31:0] first_compare;
        initial begin
          wait(dut.hw.g_lab8.soc.tim.compare<32'd26000000);
          first_compare=dut.hw.g_lab8.soc.tim.compare;
          if(first_compare-dut.hw.g_lab8.soc.tim.count<32'd24999000) $fatal(1,"Lab08 not configured for 50 MHz");
          // Skip the idle wait, preserving timer compare and IRQ behavior.
          @(negedge clk);
          dut.hw.g_lab8.soc.tim.count=first_compare-32'd2;
          wait(led[0]===1'b1);
          if(led[15:1]!==sw[15:1]) $fatal(1,"switch mirroring");
          if(dut.hw.g_lab8.soc.tim.compare-first_compare!==32'd25000000) $fatal(1,"half-period");
          pass;
        end
      end else begin
        localparam BIT_TIME=8680;
        reg [7:0] c;
        integer i,bytes=0;
        string line="";
        initial forever begin
          @(negedge tx);
          #(BIT_TIME+BIT_TIME/2);
          for(i=0;i<8;i=i+1) begin c[i]=tx; #BIT_TIME; end
          if(tx!==1'b1) $fatal(1,"UART stop bit");
          bytes=bytes+1;
          if(c==8'h0a) begin
            $display("%s",line);
            if(LAB==9 && line=="done") begin
              if(bytes!=134) $fatal(1,"UART byte count %0d",bytes);
              pass;
            end
            if(LAB==10 && line=="mismatches = 0") pass;
            if(LAB==11 && line=="RESULT OK") begin
              #100000;
              if(led[15:0]!==sw) $fatal(1,"Lab11 final GPIO");
              pass;
            end
            if(LAB==13 && line=="errors = 0") pass;
            line="";
          end else line=$sformatf("%s%c",line,c);
        end
      end
    endgenerate
endmodule
