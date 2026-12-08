-------------------------------------------------------------------------------
-- Title      : tb_ram_init_bfm_pkg
-- Project    : ram
-------------------------------------------------------------------------------
-- File       : tb_ram_init_bfm_pkg.vhd
-- Author     : mrosiere
-------------------------------------------------------------------------------
-- Description: Helpers of the tb_ram_init scenarios.
--              Every read port of every RAM (C_PORTS) exists in 3 instances
--              (C_INSTANCES) : 0 and 1 with SIM_RANDOM_INIT = true, 2 with
--              SIM_RANDOM_INIT = false. Their read data are rdata(idx(port,
--              instance)). All the ports read the same address (addr) on
--              every cycle, nothing is written.
-------------------------------------------------------------------------------
-- Copyright (c) 2026
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author   Description
-- 2026-12-08  1.0      mrosiere Created
-------------------------------------------------------------------------------

library ieee;
use     ieee.std_logic_1164.all;
use     ieee.numeric_std.all;

library uvvm_util;
context uvvm_util.uvvm_util_context;

library asylum;
use     asylum.string_pkg.all;
use     asylum.ram_pkg.all;

package tb_ram_init_bfm_pkg is

  constant C_TB_SCOPE     : string  := "TB_RAM_INIT_BFM";
  constant C_CLK_PERIOD   : time    := 10 ns;

  -- Read ports, in the order of their index
  constant C_PORT_NAMES   : string  := "ram_1r1w,ram_2r1w port 0,ram_2r1w port 1,ram_1rw,ram_1r1w_2c,ram_2rw_2c port 0,ram_2rw_2c port 1,sbi_ram";
  constant C_PORTS        : natural := 8;
  -- Instances of each RAM : 0 and 1 SIM_RANDOM_INIT = true, 2 false
  constant C_INSTANCES    : natural := 3;
  constant C_RANDOM_INST  : natural := 2;   -- Instances 0 to C_RANDOM_INST-1 : SIM_RANDOM_INIT = true
  constant C_DEFAULT_INST : natural := 2;   -- Instance with SIM_RANDOM_INIT = false

  -- Read data of every port of every instance, index idx(port, instance)
  type t_words    is array (natural range <>) of std_logic_vector;
  -- Content expected for each read data (ram_init of its RAM)
  type t_contents is array (natural range <>) of ram_array_t;

  -- Index of the read data of a port of an instance
  function idx
    (constant port_i   : in    natural
    ;constant inst     : in    natural
    ) return natural;

  -- "<port> (<instance>)" for the messages
  function port_name
    (constant port_i   : in    natural
    ;constant inst     : in    natural
    ) return string;

  -- Read of address a by every port : addr set on the falling edge, read
  -- data (combinational or registered) sampled a quarter period after the
  -- next rising edge
  procedure read_word
    (constant a        : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    );

  -- Reset pulse (sbi_ram), released on a falling edge
  procedure do_reset
    (signal   clk      : in    std_logic
    ;signal   arst_b   : out   std_logic
    );

end package tb_ram_init_bfm_pkg;

package body tb_ram_init_bfm_pkg is

  function idx
    (constant port_i   : in    natural
    ;constant inst     : in    natural
    ) return natural is
  begin
    return port_i*C_INSTANCES + inst;
  end function;

  function port_name
    (constant port_i   : in    natural
    ;constant inst     : in    natural
    ) return string is
  begin
    return list_item(C_PORT_NAMES, port_i+1) & " (" & integer'image(inst) & ")";
  end function;

  procedure read_word
    (constant a        : in    natural
    ;signal   clk      : in    std_logic
    ;signal   addr     : out   std_logic_vector
    ) is
  begin
    wait until falling_edge(clk);
    addr <= std_logic_vector(to_unsigned(a, addr'length));
    wait until rising_edge(clk);
    wait for C_CLK_PERIOD/4;
  end procedure;

  procedure do_reset
    (signal   clk      : in    std_logic
    ;signal   arst_b   : out   std_logic
    ) is
  begin
    arst_b <= '0';
    wait for 5*C_CLK_PERIOD;
    wait until falling_edge(clk);
    arst_b <= '1';
    wait until rising_edge(clk);
  end procedure;

end package body tb_ram_init_bfm_pkg;
