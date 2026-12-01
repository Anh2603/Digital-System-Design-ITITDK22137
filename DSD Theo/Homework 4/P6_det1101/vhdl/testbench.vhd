-- Le Doan Minh Ngoc - ITITDK23023
-- B6 testbench: 24-bit stream with overlapping patterns, reference = 4-bit history register
library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst, x : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  signal hist : std_logic_vector(3 downto 0) := "0000";   -- reference: last four input bits
  signal done : boolean := false;
  signal chk_err : natural := 0;
  signal det     : natural := 0;
  constant stream : std_logic_vector(23 downto 0) := "110110110101110111001101";
begin
  u1: entity work.det1101(structural) port map (clk, rst, x, z_str);
  u2: entity work.det1101(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.det1101(behavioral) port map (clk, rst, x, z_beh);

  clk <= not clk after 5 ns when not done else clk;

  refm: process (clk, rst)                 -- reference history register
  begin
    if rst = '1' then hist <= "0000";
    elsif rising_edge(clk) then hist <= hist(2 downto 0) & x;
    end if;
  end process;

  chk: process (clk)                       -- check on the falling edge
    variable L : line;
    variable e : std_logic;
  begin
    if falling_edge(clk) then
      if hist = "1101" then e := '1'; else e := '0'; end if;
      if z_str = e and z_df = e and z_beh = e then
        if e = '1' then
          det <= det + 1;
          write(L, now, right, 8, ns);
          write(L, " | x=" & to_string(x) & " hist=" & to_string(hist) & " | z(str df beh)="
                   & to_string(z_str) & to_string(z_df) & to_string(z_beh)
                   & " | detection #" & integer'image(det + 1) & "  PASS");
          writeline(output, L);
        end if;
      else
        write(L, now, right, 8, ns);
        write(L, " | x=" & to_string(x) & " hist=" & to_string(hist) & " | z(str df beh)="
                 & to_string(z_str) & to_string(z_df) & to_string(z_beh) & " | FAIL (expected " & to_string(e) & ")");
        writeline(output, L);
        chk_err <= chk_err + 1;
      end if;
    end if;
  end process;

  stim: process
    variable stim_err : natural := 0;
    procedure tick is begin wait until rising_edge(clk); wait for 1 ns; end procedure;
  begin
    rst <= '0'; x <= '0';
    wait for 2 ns;  rst <= '1';            -- asynchronous reset to S0
    wait for 10 ns; rst <= '0';
    for i in 23 downto 0 loop              -- apply the stream, MSB first
      x <= stream(i);
      tick;
    end loop;
    x <= '0';
    wait until falling_edge(clk); wait for 1 ns;
    write(output, "stream of 24 bits applied, detections = " & integer'image(det) & " (expected 5)" & LF);
    if det /= 5 then stim_err := stim_err + 1; end if;
    -- asynchronous reset in the middle of a pattern: 1 1 0 | reset | 1 must NOT be detected
    x <= '1'; tick; tick;
    x <= '0'; tick;
    wait for 1 ns; rst <= '1'; wait for 1 ns; rst <= '0';
    x <= '1'; tick;
    x <= '0'; for i in 1 to 3 loop tick; end loop;
    write(output, "pattern interrupted by an asynchronous reset: no extra detection, total = " & integer'image(det) & LF);
    if det /= 5 then stim_err := stim_err + 1; end if;
    write(output, "Errors = " & integer'image(chk_err + stim_err) & LF);
    done <= true;
    std.env.finish;
  end process;
end architecture sim;
