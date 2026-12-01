-- Le Doan Minh Ngoc - ITITDK23023
-- B5 testbench: 100 MHz clock, reset, 15 shifts, hold, load+shift, lock-up, async reset between edges.
-- A reference model written in the testbench is compared with the 3 architectures on every falling edge.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst, load, en : std_logic := '0';
  signal d : std_logic_vector(3 downto 0) := "0000";
  signal q_str, q_df, q_beh : std_logic_vector(3 downto 0);
  signal rq : integer range 0 to 15 := 0;        -- reference model (integer arithmetic)
  signal phase : string(1 to 8) := "RESET   ";
  signal chk_err  : natural := 0;                -- errors found by the falling-edge checker
  signal stim_err : natural := 0;                -- errors found by the stimulus process
  signal done : boolean := false;
begin
  u1: entity work.lfsr4(structural) port map (clk, rst, load, en, d, q_str);
  u2: entity work.lfsr4(dataflow)   port map (clk, rst, load, en, d, q_df);
  u3: entity work.lfsr4(behavioral) port map (clk, rst, load, en, d, q_beh);

  clk <= not clk after 5 ns when not done else clk;      -- 10 ns period = 100 MHz

  -- reference model
  refm: process (clk, rst)
    variable v : integer;
  begin
    if rst = '1' then
      rq <= 1;
    elsif rising_edge(clk) then
      if load = '1' then
        rq <= to_integer(unsigned(d));
      elsif en = '1' then
        v := (rq * 2) mod 16 + (((rq / 8) + (rq / 4)) mod 2);   -- shift left + (q3 xor q2)
        rq <= v;
      end if;
    end if;
  end process;

  -- check on the falling edge
  chk: process (clk)
    variable L : line;
    variable e : std_logic_vector(3 downto 0);
  begin
    if falling_edge(clk) then
      e := std_logic_vector(to_unsigned(rq, 4));
      write(L, now, right, 8, ns);
      write(L, " | " & phase & " | rst=" & to_string(rst) & " load=" & to_string(load) & " en=" & to_string(en)
               & " d=" & to_hstring(d) & " | q(str df beh)=" & to_hstring(q_str) & " " & to_hstring(q_df)
               & " " & to_hstring(q_beh) & " | ref=" & to_hstring(e));
      if q_str = e and q_df = e and q_beh = e then
        write(L, string'(" | PASS"));
      else
        write(L, string'(" | FAIL"));
        chk_err <= chk_err + 1;
      end if;
      writeline(output, L);
    end if;
  end process;

  stim: process
    variable nerr : natural;
    procedure tick is begin wait until rising_edge(clk); wait for 1 ns; end procedure;
  begin
    rst <= '0'; load <= '0'; en <= '0'; d <= "0000"; phase <= "RESET   ";
    wait for 2 ns;  rst <= '1';                 -- asynchronous reset
    wait for 10 ns; rst <= '0';                 -- released between clock edges
    -- 1) 15 shifts: q must return to 0001 after exactly 15
    phase <= "SHIFT15 "; en <= '1';
    for i in 1 to 15 loop
      tick;
      if i < 15 and q_str = "0001" then
        write(output, "ERROR: q returned to 0001 too early" & LF);
        stim_err <= stim_err + 1;
      end if;
    end loop;
    if q_str = "0001" then
      write(output, "q is back at 0001 after exactly 15 shifts: PASS" & LF);
    else
      write(output, "ERROR: q is not 0001 after 15 shifts" & LF);
      stim_err <= stim_err + 1;
    end if;
    -- 2) shift 3 more, then hold with en = 0
    tick; tick; tick;
    phase <= "HOLD    "; en <= '0';
    for i in 1 to 4 loop tick; end loop;
    -- 3) load 1010 and shift (load has priority over en)
    phase <= "LOAD    "; load <= '1'; en <= '1'; d <= "1010";
    tick; load <= '0';
    phase <= "SHIFT   ";
    for i in 1 to 6 loop tick; end loop;
    -- 4) load 0000: lock-up state
    phase <= "LOCKUP  "; load <= '1'; d <= "0000";
    tick; load <= '0';
    for i in 1 to 4 loop tick; end loop;
    -- 5) asynchronous reset between clock edges
    phase <= "ASYNCRST";
    wait until rising_edge(clk); wait for 3 ns; rst <= '1'; wait for 3 ns; rst <= '0';
    for i in 1 to 4 loop tick; end loop;
    wait until falling_edge(clk); wait for 1 ns;
    write(output, "checked reset, 15 shifts, hold, load, lock-up and asynchronous reset" & LF);
    write(output, "Errors = " & integer'image(chk_err + stim_err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
