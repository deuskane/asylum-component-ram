-------------------------------------------------------------------------------
-- Title      : tb_ram_init_random_instances_differ_pkg
-- Project    : ram
-------------------------------------------------------------------------------
-- File       : tb_ram_init_random_instances_differ_pkg.vhd
-- Author     : mrosiere
-------------------------------------------------------------------------------
-- Description: Scenario random_instances_differ of tb_ram_init, from reset :
--              SIM_RANDOM_INIT = true : the two instances of a RAM (same
--              generics) have different contents (at least one word)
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

package tb_ram_init_random_instances_differ_pkg is

  -- SIM_RANDOM_INIT = true : the two instances of a RAM (same
  -- generics) have different contents (at least one word)
  procedure run
    (constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    );

end package tb_ram_init_random_instances_differ_pkg;

package body tb_ram_init_random_instances_differ_pkg is

  procedure run
    (constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    ) is
    variable v_differ : boolean_vector(0 to C_PORTS-1) := (others => false);
  begin
    for a in 0 to depth-1
    loop
      read_word(a, clk, addr);
      for p in 0 to C_PORTS-1
      loop
        v_differ(p) := v_differ(p) or (rdata(idx(p, 0)) /= rdata(idx(p, 1)));
      end loop;
    end loop;

    for p in 0 to C_PORTS-1
    loop
      check_value(v_differ(p), error, port_name(p, 0) & " and " & port_name(p, 1) & " : different contents", C_TB_SCOPE);
    end loop;
  end procedure;

end package body tb_ram_init_random_instances_differ_pkg;
