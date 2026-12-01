-- Le Doan Minh Ngoc - ITITDK23023
-- B1 testbench: all 16 inputs, expected p by trial division
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal n : std_logic_vector(3 downto 0);
  signal p_str, p_df, p_beh : std_logic;
begin
  u1: entity work.prime4(structural) port map (n, p_str);
  u2: entity work.prime4(dataflow)   port map (n, p_df);
  u3: entity work.prime4(behavioral) port map (n, p_beh);

  stim: process
    variable e   : std_logic;
    variable err : natural := 0;
  begin
    write(output, " n  n3n2n1n0 | str df beh | exp" & LF);
    for i in 0 to 15 loop
      n <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      -- trial division
      if i >= 2 then e := '1'; else e := '0'; end if;
      for d in 2 to 15 loop
        if d < i and (i mod d) = 0 then e := '0'; end if;
      end loop;
      if p_str = e and p_df = e and p_beh = e then
        write(output, integer'image(i) & "  " & to_string(n) & "  |  " & to_string(p_str) & "  "
              & to_string(p_df) & "  " & to_string(p_beh) & "  |  " & to_string(e) & "  PASS" & LF);
      else
        write(output, integer'image(i) & "  " & to_string(n) & "  |  " & to_string(p_str) & "  "
              & to_string(p_df) & "  " & to_string(p_beh) & "  |  " & to_string(e) & "  FAIL" & LF);
        err := err + 1;
      end if;
    end loop;
    write(output, "checked 16 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
