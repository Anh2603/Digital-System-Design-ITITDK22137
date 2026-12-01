-- Le Doan Minh Ngoc - ITITDK23023
-- B3 testbench: check the 10 valid digits (expected = b + 3), print 10..15 as "don't care"
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal b : std_logic_vector(3 downto 0) := "0000";   -- initial value avoids a 'U' metavalue warning at 0 ns
  signal x_str, x_df, x_beh : std_logic_vector(3 downto 0);
begin
  u1: entity work.bcd2xs3(structural) port map (b, x_str);
  u2: entity work.bcd2xs3(dataflow)   port map (b, x_df);
  u3: entity work.bcd2xs3(behavioral) port map (b, x_beh);

  stim: process
    variable e   : std_logic_vector(3 downto 0);
    variable err : natural := 0;
  begin
    write(output, "b(dec) b3b2b1b0 | x(str) x(df) x(beh) | expected" & LF);
    for i in 0 to 15 loop
      b <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
      if i <= 9 then
        e := std_logic_vector(to_unsigned(i + 3, 4));
        if x_str = e and x_df = e and x_beh = e then
          write(output, "  " & integer'image(i) & "     " & to_string(b) & "  |  " & to_string(x_str) & "  "
                & to_string(x_df) & "  " & to_string(x_beh) & "  |  " & to_string(e) & "  PASS" & LF);
        else
          write(output, "  " & integer'image(i) & "     " & to_string(b) & "  |  " & to_string(x_str) & "  "
                & to_string(x_df) & "  " & to_string(x_beh) & "  |  " & to_string(e) & "  FAIL" & LF);
          err := err + 1;
        end if;
      else
        write(output, "  " & integer'image(i) & "     " & to_string(b) & "  |  " & to_string(x_str) & "  "
              & to_string(x_df) & "  " & to_string(x_beh) & "  |  dddd  don't care (not checked)" & LF);
      end if;
    end loop;
    write(output, "checked 10 valid BCD digits" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
