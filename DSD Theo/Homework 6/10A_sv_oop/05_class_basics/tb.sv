`timescale 1ns/1ps
class Packet;
  bit [7:0] addr;
  bit [31:0] data;
  bit [7:0] payload[];
  function new(bit [7:0] addr=0, bit [31:0] data=0);
    this.addr=addr; this.data=data;
    payload=new[3];
    payload[0]=8'haa; payload[1]=8'hbb; payload[2]=8'hcc;
  endfunction
  function bit [7:0] checksum();
    return addr ^ data[31:24] ^ data[23:16] ^ data[15:8] ^ data[7:0];
  endfunction
  function Packet copy();
    Packet p;
    p=new(addr,data);
    p.payload=new[payload.size()](payload);
    return p;
  endfunction
  function void display(string label="packet");
    $display("%s: addr=%02h data=%08h payload[0]=%02h checksum=%02h",
             label,addr,data,payload[0],checksum());
  endfunction
endclass
module tb;
  Packet p1,p2,p3,pdeep;
  initial begin
    $display("E05 CLASS BASICS AND COPYING");
    p1=new(8'h10,32'hcafe0001);
    p1.display("p1 initial");
    p2=p1;
    p2.addr=8'h20;
    p1.display("p1 (p2.addr changed!)");
    p3=new p1; // built-in shallow copy: new Packet object
    pdeep=p1.copy(); // explicit deep copy
    pdeep.payload[0]=0;
    p1.display("p1 after deep copy changed");
    pdeep.display("deep copy");
`ifdef SHALLOW_EXPERIMENT
    p3.payload[0]=8'h11;
    p1.display("p1 after shallow");
    p3.display("p3 after shallow");
`endif
    p1=null;
    p2.display("p2 after p1=null");
    $finish;
  end
endmodule
