-- Le Doan Minh Ngoc - ITITDK23023
-- B2 testbench: all 64 combinations of (g1, g2a_n, g2b_n, a); expected built bit by bit
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a : std_logic_vector(2 downto 0);
  signal g1, g2a_n, g2b_n : std_logic;
  signal y_str, y_df, y_beh : std_logic_vector(7 downto 0);
begin
  u1: entity work.dec138(structural) port map (a, g1, g2a_n, g2b_n, y_str);
  u2: entity work.dec138(dataflow)   port map (a, g1, g2a_n, g2b_n, y_df);
  u3: entity work.dec138(behavioral) port map (a, g1, g2a_n, g2b_n, y_beh);

  stim: process
    variable v   : std_logic_vector(5 downto 0);
    variable e   : std_logic_vector(7 downto 0);
    variable en  : boolean;
    variable err : natural := 0;
  begin
    write(output, "g1 g2a_n g2b_n a   | y_n(str)  y_n(df)   y_n(beh)  expected" & LF);
    for i in 0 to 63 loop
      v := std_logic_vector(to_unsigned(i, 6));
      g1 <= v(5); g2a_n <= v(4); g2b_n <= v(3); a <= v(2 downto 0);
      wait for 10 ns;
      en := (v(5) = '1') and (v(4) = '0') and (v(3) = '0');
      for k in 0 to 7 loop
        if en and (to_integer(unsigned(v(2 downto 0))) = k) then e(k) := '0'; else e(k) := '1'; end if;
      end loop;
      if y_str = e and y_df = e and y_beh = e then
        if en or v(2 downto 0) = "000" then
          write(output, " " & to_string(v(5)) & "   " & to_string(v(4)) & "     " & to_string(v(3))
                & "    " & to_string(v(2 downto 0)) & " | " & to_string(y_str) & "  " & to_string(y_df)
                & "  " & to_string(y_beh) & "  " & to_string(e) & "  PASS" & LF);
        end if;
      else
        write(output, " " & to_string(v(5)) & "   " & to_string(v(4)) & "     " & to_string(v(3))
              & "    " & to_string(v(2 downto 0)) & " | " & to_string(y_str) & "  " & to_string(y_df)
              & "  " & to_string(y_beh) & "  " & to_string(e) & "  FAIL" & LF);
        err := err + 1;
      end if;
    end loop;
    write(output, "checked 64 input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
