-- Le Doan Minh Ngoc - ITITDK23023
-- B4 testbench: all 10 x 10 x 2 = 200 valid inputs; expected values with mod and / on integers
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb is end entity tb;

architecture sim of tb is
  signal a, b : std_logic_vector(3 downto 0) := "0000";
  signal cin  : std_logic := '0';
  signal s_str, s_df, s_beh : std_logic_vector(3 downto 0);
  signal c_str, c_df, c_beh : std_logic;
begin
  u1: entity work.bcdadd(structural) port map (a, b, cin, s_str, c_str);
  u2: entity work.bcdadd(dataflow)   port map (a, b, cin, s_df,  c_df);
  u3: entity work.bcdadd(behavioral) port map (a, b, cin, s_beh, c_beh);

  stim: process
    variable sum, es, ec : integer;
    variable es_v : std_logic_vector(3 downto 0);
    variable ec_v : std_logic;
    variable cnt, err : natural := 0;
  begin
    write(output, "a b cin | cout s (str df beh) | expected" & LF);
    for ia in 0 to 9 loop
      for ib in 0 to 9 loop
        for ic in 0 to 1 loop
          a <= std_logic_vector(to_unsigned(ia, 4));
          b <= std_logic_vector(to_unsigned(ib, 4));
          if ic = 1 then cin <= '1'; else cin <= '0'; end if;
          wait for 10 ns;
          sum := ia + ib + ic;
          es  := sum mod 10;
          ec  := sum / 10;
          es_v := std_logic_vector(to_unsigned(es, 4));
          if ec = 1 then ec_v := '1'; else ec_v := '0'; end if;
          cnt := cnt + 1;
          if s_str = es_v and s_df = es_v and s_beh = es_v and
             c_str = ec_v and c_df = ec_v and c_beh = ec_v then
            if ia = ib and ic = 0 then
              write(output, integer'image(ia) & " " & integer'image(ib) & " " & integer'image(ic)
                    & "  |  " & to_string(c_str) & " " & to_string(s_str) & " " & to_string(s_df) & " "
                    & to_string(s_beh) & "  |  " & integer'image(ec) & integer'image(es) & "  PASS" & LF);
            end if;
          else
            write(output, integer'image(ia) & " " & integer'image(ib) & " " & integer'image(ic)
                  & "  |  FAIL expected " & integer'image(ec) & integer'image(es) & LF);
            err := err + 1;
          end if;
        end loop;
      end loop;
    end loop;
    write(output, "checked " & integer'image(cnt) & " input combinations" & LF);
    write(output, "Errors = " & integer'image(err) & LF);
    std.env.finish;
  end process;
end architecture sim;
