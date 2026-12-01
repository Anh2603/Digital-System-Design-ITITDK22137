-- Le Doan Minh Ngoc - ITITDK23023
-- gates_hw4.vhd : gate and flip-flop library for the structural architectures
library ieee; use ieee.std_logic_1164.all;
entity inv is port (a : in std_logic; y : out std_logic); end entity;
architecture rtl of inv is begin y <= not a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of and2 is begin y <= a and b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity and3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of and3 is begin y <= a and b and c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of or2 is begin y <= a or b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or3 is port (a, b, c : in std_logic; y : out std_logic); end entity;
architecture rtl of or3 is begin y <= a or b or c; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity or4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of or4 is begin y <= a or b or c or d; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity nand4 is port (a, b, c, d : in std_logic; y : out std_logic); end entity;
architecture rtl of nand4 is begin y <= not (a and b and c and d); end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xor2 is begin y <= a xor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity xnor2 is port (a, b : in std_logic; y : out std_logic); end entity;
architecture rtl of xnor2 is begin y <= a xnor b; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity mux21 is port (a, b, s : in std_logic; y : out std_logic); end entity; -- s=0 -> a, s=1 -> b
architecture rtl of mux21 is begin y <= b when s = '1' else a; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffr is                       -- D flip-flop, async reset to 0
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffr is begin
  process (clk, rst) begin if rst = '1' then q <= '0'; elsif rising_edge(clk) then q <= d; end if; end process; end architecture;

library ieee; use ieee.std_logic_1164.all;
entity dffs is                       -- D flip-flop, async set to 1
  port (d, clk, rst : in std_logic; q : out std_logic); end entity;
architecture rtl of dffs is begin
  process (clk, rst) begin if rst = '1' then q <= '1'; elsif rising_edge(clk) then q <= d; end if; end process; end architecture;

-- Le Doan Minh Ngoc - ITITDK23023
-- Bonus - Mealy serial two's complementer (LSB first)
--   state q: 0 = A (no 1 seen yet, copy x), 1 = B (invert x)
--   z = x xor q ;  q_next = q or x ;  rst (async) -> A
library ieee;
use ieee.std_logic_1164.all;

entity tc is
  port (clk, rst, x : in std_logic; z : out std_logic);
end entity tc;

-- structural: one dffr + XOR + OR
architecture structural of tc is
  signal q, qn : std_logic;
begin
  g1: entity work.xor2 port map (x, q, z);
  g2: entity work.or2  port map (q, x, qn);
  f0: entity work.dffr port map (qn, clk, rst, q);
end architecture structural;

architecture dataflow of tc is
  signal q, q_next : std_logic;
begin
  q_next <= q or x;
  process (clk, rst)
  begin
    if rst = '1' then q <= '0';
    elsif rising_edge(clk) then q <= q_next;
    end if;
  end process;
  z <= x xor q;
end architecture dataflow;

-- behavioral: two states A / B with a case
architecture behavioral of tc is
  type state_t is (A, B);
  signal st, nx : state_t;
begin
  process (clk, rst)
  begin
    if rst = '1' then st <= A;
    elsif rising_edge(clk) then st <= nx;
    end if;
  end process;

  process (all)
  begin
    nx <= A; z <= '0';
    case st is
      when A => z <= x;                                 -- copy up to and including the first 1
                if x = '1' then nx <= B; else nx <= A; end if;
      when B => z <= not x; nx <= B;                    -- invert everything after it
    end case;
  end process;
end architecture behavioral;
