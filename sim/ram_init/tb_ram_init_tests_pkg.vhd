-------------------------------------------------------------------------------
-- Title      : tb_ram_init_tests_pkg
-- Project    : ram
-------------------------------------------------------------------------------
-- File       : tb_ram_init_tests_pkg.vhd
-- Author     : mrosiere
-------------------------------------------------------------------------------
-- Description: Scenarios of tb_ram_init : names (valid items of TESTS_LIST)
--              and dispatch (run_test) to the package of each scenario
--              (tb_ram_init_<name>_pkg)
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

library asylum;
use     asylum.string_pkg.all;

library work;
use     work.tb_ram_init_bfm_pkg.all;

package tb_ram_init_tests_pkg is

  -- Names of the scenarios (valid items of TESTS_LIST)
  constant C_TESTS : string := "random_defined,random_instances_differ,random_reproducible,default_undefined";

  -- Run the scenario name
  procedure run_test
    (constant name     : in    string
    ;constant depth    : in    natural   -- DEPTH
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    ;signal   exp      : in    t_contents
    );

end package tb_ram_init_tests_pkg;

package body tb_ram_init_tests_pkg is

  procedure run_test
    (constant name     : in    string
    ;constant depth    : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ;signal   rdata    : in    t_words
    ;signal   exp      : in    t_contents
    ) is
  begin
    if    string_eq(name, "random_defined")
    then
      work.tb_ram_init_random_defined_pkg.run(depth, clk, addr, rdata);
    elsif string_eq(name, "random_instances_differ")
    then
      work.tb_ram_init_random_instances_differ_pkg.run(depth, clk, addr, rdata);
    elsif string_eq(name, "random_reproducible")
    then
      work.tb_ram_init_random_reproducible_pkg.run(depth, clk, addr, rdata, exp);
    elsif string_eq(name, "default_undefined")
    then
      work.tb_ram_init_default_undefined_pkg.run(depth, clk, addr, rdata);
    else
      alert(TB_ERROR, "Unknown test " & name, C_TB_SCOPE);
    end if;
  end procedure;

end package body tb_ram_init_tests_pkg;
