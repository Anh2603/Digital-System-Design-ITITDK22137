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
-- B5 - 4-bit LFSR with load and enable  (x^4 + x^3 + 1)
--   rst (async): q = 0001 ; else on rising clk: load -> q = d ; en -> q = q(2 downto 0) & (q3 xor q2) ; else hold
library ieee;
use ieee.std_logic_1164.all;

entity lfsr4 is                                  -- rst: q = 0001; load > en > hold
  port (clk, rst, load, en : in std_logic;
        d : in  std_logic_vector(3 downto 0);
        q : out std_logic_vector(3 downto 0));
end entity lfsr4;

-- structural: xor + two mux21 per bit + dffs (q0) / dffr (q1..q3)
architecture structural of lfsr4 is
  signal q_s  : std_logic_vector(3 downto 0);    -- internal copy of q
  signal fb   : std_logic;
  signal shin : std_logic_vector(3 downto 0);    -- shift input of each bit
  signal t, n : std_logic_vector(3 downto 0);
begin
  gx: entity work.xor2 port map (q_s(3), q_s(2), fb);
  shin <= q_s(2 downto 0) & fb;                  -- plain wires
  gen: for i in 0 to 3 generate
    m1: entity work.mux21 port map (q_s(i), shin(i), en,   t(i));
    m2: entity work.mux21 port map (t(i),   d(i),    load, n(i));
  end generate;
  f0: entity work.dffs port map (n(0), clk, rst, q_s(0));          -- resets to 1
  gff: for i in 1 to 3 generate
    fi: entity work.dffr port map (n(i), clk, rst, q_s(i));        -- reset to 0
  end generate;
  q <= q_s;
end architecture structural;

-- dataflow: q_next with when ... else, plus a register process that only copies
architecture dataflow of lfsr4 is
  signal q_r, q_next : std_logic_vector(3 downto 0);
begin
  q_next <= d when load = '1' else
            q_r(2 downto 0) & (q_r(3) xor q_r(2)) when en = '1' else
            q_r;
  process (clk, rst)
  begin
    if rst = '1' then q_r <= "0001";
    elsif rising_edge(clk) then q_r <= q_next;
    end if;
  end process;
  q <= q_r;
end architecture dataflow;

-- behavioral: one clocked process with if ... elsif
architecture behavioral of lfsr4 is
  signal q_r : std_logic_vector(3 downto 0);
begin
  process (clk, rst)
  begin
    if rst = '1' then
      q_r <= "0001";
    elsif rising_edge(clk) then
      if load = '1' then
        q_r <= d;
      elsif en = '1' then
        q_r <= q_r(2 downto 0) & (q_r(3) xor q_r(2));
      end if;                                    -- else hold
    end if;
  end process;
  q <= q_r;
end architecture behavioral;
