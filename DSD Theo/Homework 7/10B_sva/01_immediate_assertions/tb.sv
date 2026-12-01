`timescale 1ns/1ps
module tb;
  logic a,b,sel, y_inv,y_mux;
  logic [3:0] x,y;
  logic [4:0] sum;
  logic eq,gt,lt;
  logic [7:0] p,q,r;
  logic [2:0] op;
  int checks=0, errors=0;
  inv1 u_inv(.a(a),.y(y_inv));
  mux2 u_mux(.a(a),.b(b),.sel(sel),.y(y_mux));
  add4 u_add(.a(x),.b(y),.sum(sum));
  cmp4 u_cmp(.a(x),.b(y),.eq(eq),.gt(gt),.lt(lt));
  alu8 u_alu(.p(p),.q(q),.op(op),.r(r));

  function automatic logic [7:0] alu_ref(logic [7:0] u,v, logic [2:0] opcode);
    case (opcode)
      3'd0: return u+v;
      3'd1: return u-v;
      3'd2: return u&v;
      3'd3: return u|v;
      3'd4: return u^v;
      default: return 8'h00;
    endcase
  endfunction

  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    $display("E01: Immediate assertions, %s", "correct or +define+BUG");
    for (int i=0;i<8;i++) begin
      {a,b,sel}=3'(i); #1;
      INV: assert (y_inv === ~a) else begin errors++; $display("ERROR INV a=%b y=%b",a,y_inv); end
      MUX: assert (y_mux === (sel ? b : a)) else begin errors++; $display("ERROR MUX"); end
      checks+=2;
    end
    for (int i=0;i<16;i++) begin
      for (int j=0;j<16;j++) begin
        x=4'(i); y=4'(j); #1;
        ADD: assert (sum === (5'(i)+5'(j))) else begin errors++; $display("ERROR ADD"); end
        CMP: assert ($onehot({eq,gt,lt}) && eq==(i==j) && gt==(i>j) && lt==(i<j))
          else begin errors++; $display("ERROR CMP"); end
        checks+=2;
      end
    end
    for (int k=0;k<200;k++) begin
      p=8'($urandom()); q=8'($urandom()); op=3'($urandom()); #1;
      ALU: assert (r === alu_ref(p,q,op)) checks++;
        else begin
          checks++; errors++;
          // $display is deliberately nonfatal so all failing op=5 cases are logged.
          $display("ERROR ALU k=%0d op=%0d p=%0d q=%0d result=%0d expected=%0d",
                   k,op,p,q,r,alu_ref(p,q,op));
        end
    end
    assert (checks>500) else $warning("only %0d checks were done",checks);
    $display("SUMMARY: checks=%0d errors=%0d",checks,errors);
    $finish;
  end
endmodule
