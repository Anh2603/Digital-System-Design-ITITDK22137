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
-- B6 - Moore "1101" sequence detector (overlapping), z = 1 in the cycle after ...1101
--   S0 none, S1 "1", S2 "11", S3 "110", S4 "1101" (z = 1)
--   one-hot: n0 = x'(s0+s1+s3+s4)  n1 = x.s0  n2 = x(s1+s2+s4)  n3 = x'.s2  n4 = x.s3  z = s4
library ieee;
use ieee.std_logic_1164.all;

entity det1101 is                          -- z = 1 for one clock after ...1101 was received
  port (clk, rst, x : in std_logic; z : out std_logic);
end entity det1101;

-- structural: one-hot, dffs for S0, dffr for S1..S4
architecture structural of det1101 is
  signal xn, s0, s1, s2, s3, s4, n0, n1, n2, n3, n4, t0, t2 : std_logic;
begin
  g0: entity work.inv  port map (x, xn);
  g1: entity work.or4  port map (s0, s1, s3, s4, t0);
  g2: entity work.and2 port map (xn, t0, n0);
  g3: entity work.and2 port map (x, s0, n1);
  g4: entity work.or3  port map (s1, s2, s4, t2);
  g5: entity work.and2 port map (x, t2, n2);
  g6: entity work.and2 port map (xn, s2, n3);
  g7: entity work.and2 port map (x, s3, n4);
  f0: entity work.dffs port map (n0, clk, rst, s0);     -- reset state S0 = 1
  f1: entity work.dffr port map (n1, clk, rst, s1);
  f2: entity work.dffr port map (n2, clk, rst, s2);
  f3: entity work.dffr port map (n3, clk, rst, s3);
  f4: entity work.dffr port map (n4, clk, rst, s4);
  z <= s4;
end architecture structural;

-- dataflow: binary code S0 = 000 ... S4 = 100, chain of when ... else, register block
architecture dataflow of det1101 is
  signal st, st_n : std_logic_vector(2 downto 0);
begin
  st_n <= "001" when (st = "000" and x = '1') else
          "000" when (st = "000") else
          "010" when (st = "001" and x = '1') else
          "000" when (st = "001") else
          "010" when (st = "010" and x = '1') else
          "011" when (st = "010") else
          "100" when (st = "011" and x = '1') else
          "000" when (st = "011") else
          "010" when (st = "100" and x = '1') else
          "000";
  process (clk, rst)
  begin
    if rst = '1' then st <= "000";
    elsif rising_edge(clk) then st <= st_n;
    end if;
  end process;
  z <= '1' when st = "100" else '0';
end architecture dataflow;

-- behavioral: enumerated type, state register process + next-state case process
architecture behavioral of det1101 is
  type state_t is (S0, S1, S2, S3, S4);
  signal st, nx : state_t;
begin
  process (clk, rst)                       -- state register
  begin
    if rst = '1' then st <= S0;
    elsif rising_edge(clk) then st <= nx;
    end if;
  end process;

  process (all)                            -- next-state logic and Moore output
  begin
    nx <= S0; z <= '0';
    case st is
      when S0 => if x = '1' then nx <= S1; else nx <= S0; end if;
      when S1 => if x = '1' then nx <= S2; else nx <= S0; end if;
      when S2 => if x = '1' then nx <= S2; else nx <= S3; end if;
      when S3 => if x = '1' then nx <= S4; else nx <= S0; end if;
      when S4 => z <= '1';
                 if x = '1' then nx <= S2; else nx <= S0; end if;
    end case;
  end process;
end architecture behavioral;
