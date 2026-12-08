-------------------------------------------------------------------------------
-- Title      : tb_ram_init_random_defined_pkg
-- Project    : ram
-------------------------------------------------------------------------------
-- File       : tb_ram_init_random_defined_pkg.vhd
-- Author     : mrosiere
-------------------------------------------------------------------------------
-- Description: Scenario random_defined of tb_ram_init, from reset :
--              SIM_RANDOM_INIT = true : every word of every read port, read
--              before any write, is made of '0' and '1' only (no 'U')
-------------------------------------------------------------------------------
-- Copyright (c) 2026
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author   Description
-- 2026-12-08  1.0      mrosiere Created
-------------------------------------------------------------------------------

library ieee;
use     ieee.std_logic_1164.all;

library uvvm_util;
context uvvm_util.uvvm_util_context;

library work;
use     work.tb_ram_init_bfm_pkg.all;

package tb_ram_init_random_defined_pkg is

  -- SIM_RANDOM_INIT = true : every word of every read port, read
  -- before any write, is made of '0' and '1' only (no 'U')
  procedure run
    (constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    );

end package tb_ram_init_random_defined_pkg;

package body tb_ram_init_random_defined_pkg is

  procedure run
    (constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    ) is
  begin
    for a in 0 to depth-1
    loop
      read_word(a, clk, addr);
      for p in 0 to C_PORTS-1
      loop
        for i in 0 to C_RANDOM_INST-1
        loop
          check_value(not is_x(rdata(idx(p, i))), error, port_name(p, i) & " @" & integer'image(a) & " = " & to_string(rdata(idx(p, i)), BIN, KEEP_LEADING_0) & " : defined", C_TB_SCOPE);
        end loop;
      end loop;
    end loop;
  end procedure;

end package body tb_ram_init_random_defined_pkg;
