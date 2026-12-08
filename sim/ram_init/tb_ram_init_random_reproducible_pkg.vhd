-------------------------------------------------------------------------------
-- Title      : tb_ram_init_random_reproducible_pkg
-- Project    : ram
-------------------------------------------------------------------------------
-- File       : tb_ram_init_random_reproducible_pkg.vhd
-- Author     : mrosiere
-------------------------------------------------------------------------------
-- Description: Scenario random_reproducible of tb_ram_init, from reset :
--              SIM_RANDOM_INIT = true : every word is the one of
--              ram_init(DEPTH, WIDTH, true, <path of the RAM>) : the content
--              only depends on the instance path, it is the same at every
--              run (no seed from the time or from outside)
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

package tb_ram_init_random_reproducible_pkg is

  -- SIM_RANDOM_INIT = true : every word is the one of
  -- ram_init(DEPTH, WIDTH, true, <path of the RAM>) : the content
  -- only depends on the instance path, it is the same at every
  -- run (no seed from the time or from outside)
  procedure run
    (constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    ;signal   exp      : in    t_contents
    );

end package tb_ram_init_random_reproducible_pkg;

package body tb_ram_init_random_reproducible_pkg is

  procedure run
    (constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    ;signal   exp      : in    t_contents
    ) is
  begin
    for a in 0 to depth-1
    loop
      read_word(a, clk, addr);
      for p in 0 to C_PORTS-1
      loop
        for i in 0 to C_RANDOM_INST-1
        loop
          check_value(rdata(idx(p, i)), exp(idx(p, i))(a), error, port_name(p, i) & " @" & integer'image(a) & " : ram_init of the instance path", C_TB_SCOPE);
        end loop;
      end loop;
    end loop;
  end procedure;

end package body tb_ram_init_random_reproducible_pkg;
