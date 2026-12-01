-- Le Doan Minh Ngoc - ITITDK23023
-- Bonus testbench: 8 numbers, LSB first; z sampled 1 ns after x changes (before the next rising edge)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal clk : std_logic := '0';
  signal rst, x : std_logic := '0';
  signal z_str, z_df, z_beh : std_logic;
  type num_array is array (0 to 7) of integer;
  constant nums : num_array := (16#01#, 16#05#, 16#14#, 16#80#, 16#00#, 16#FF#, 16#6C#, 16#37#);
begin
  u1: entity work.tc(structural) port map (clk, rst, x, z_str);
  u2: entity work.tc(dataflow)   port map (clk, rst, x, z_df);
  u3: entity work.tc(behavioral) port map (clk, rst, x, z_beh);

  clk <= not clk after 5 ns;

  stim: process
    variable n_v, e_v       : std_logic_vector(7 downto 0);
    variable o_str, o_df, o_beh : std_logic_vector(7 downto 0);
    variable err : natural := 0;
  begin
    write(output, "   n   | out(str) out(df) out(beh) | expected (256-n) mod 256" & LF);
    for k in 0 to 7 loop
      n_v := std_logic_vector(to_unsigned(nums(k), 8));
      wait until falling_edge(clk);
      rst <= '1'; x <= '0'; wait for 2 ns; rst <= '0';          -- rst pulsed before each number
      for j in 0 to 7 loop
        if j > 0 then wait until falling_edge(clk); end if;
        x <= n_v(j);                                            -- LSB first
        wait for 1 ns;                                          -- sample 1 ns after x changes
        o_str(j) := z_str; o_df(j) := z_df; o_beh(j) := z_beh;
        wait until rising_edge(clk);                            -- state updates here
      end loop;
      e_v := std_logic_vector(to_unsigned((256 - nums(k)) mod 256, 8));
      if o_str = e_v and o_df = e_v and o_beh = e_v then
        write(output, " $" & to_hstring(n_v) & "  |   $" & to_hstring(o_str) & "      $" & to_hstring(o_df)
              & "     $" & to_hstring(o_beh) & "    |  $" & to_hstring(e_v) & "  PASS" & LF);
      else
        write(output, " $" & to_hstring(n_v) & "  |   $" & to_hstring(o_str) & "      $" & to_hstring(o_df)
              & "     $" & to_hstring(o_beh) & "    |  $" & to_hstring(e_v) & "  FAIL" & LF);
        err := err + 1;
      end if;
    end loop;
    write(output, "checked 8 numbers" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
