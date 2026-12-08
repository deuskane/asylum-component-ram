-------------------------------------------------------------------------------
-- Title      : tb_ram_init
-- Project    : ram
-------------------------------------------------------------------------------
-- File       : tb_ram_init.vhd
-- Author     : mrosiere
-------------------------------------------------------------------------------
-- Description: Self-checking UVVM testbench of the initial content of the
--              RAMs (generic SIM_RANDOM_INIT) : ram_1r1w, ram_2r1w, ram_1rw,
--              ram_1r1w_2c, ram_2rw_2c and sbi_ram.
--              TESTS_LIST : scenarios run in sequence, separated by ','
--                           (tb_ram_init_tests_pkg), each one after a reset
--                           pulse ; "" : build and elaboration only
--              WIDTH, DEPTH : generics of the RAMs (sbi_ram : DEPTH, word
--                           of WIDTH bits)
--              Each RAM has 3 instances (gen_<ram>(0 to 2)) : 0 and 1 with
--              SIM_RANDOM_INIT = true, 2 with false. Nothing is written :
--              every read returns the initial content. exp holds, for each
--              read port, ram_init of the path of its RAM.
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
use     asylum.sbi_pkg.all;
use     asylum.string_pkg.all;
use     asylum.ram_pkg.all;

library work;
use     work.tb_ram_init_bfm_pkg.all;
use     work.tb_ram_init_tests_pkg.all;

entity tb_ram_init is
  generic (
    TESTS_LIST       : string  := ""      -- Scenarios, e.g. "random_defined,default_undefined"
   ;WIDTH            : natural := 8       -- Word width
   ;DEPTH            : natural := 16      -- Number of words, power of 2
  );
end entity tb_ram_init;

architecture sim of tb_ram_init is

  constant C_SCOPE         : string  := "TB_RAM_INIT";
  constant C_AW            : natural := asylum.math_pkg.log2(DEPTH);
  constant C_N             : natural := C_PORTS*C_INSTANCES;

  signal   clk             : std_logic := '0';
  signal   clk_ena         : boolean   := true;
  signal   arst_b          : std_logic := '0';

  -- Address read by every port, read data, expected contents
  signal   addr            : std_logic_vector(C_AW-1 downto 0) := (others => '0');
  signal   rdata           : t_words   (0 to C_N-1)(WIDTH-1 downto 0);
  signal   exp             : t_contents(0 to C_N-1)(DEPTH-1 downto 0)(WIDTH-1 downto 0);

  -- Read only : nothing is written
  constant C_WDATA         : std_logic_vector(WIDTH-1 downto 0) := (others => '0');

begin

  clock_generator(clk, clk_ena, C_CLK_PERIOD, "TB Clock");

  -----------------------------------------------------------------------------
  -- DUTs : 3 instances of each RAM, SIM_RANDOM_INIT = (instance < C_RANDOM_INST)
  -----------------------------------------------------------------------------
  gen_ram_1r1w : for i in 0 to C_INSTANCES-1
  generate
    dut : ram_1r1w
      generic map
      (WIDTH           => WIDTH
      ,DEPTH           => DEPTH
      ,SIM_RANDOM_INIT => i < C_RANDOM_INST
      )
      port map
      (clk_i           => clk
      ,cke_i           => '1'
      ,re_i            => '1'
      ,raddr_i         => addr
      ,rdata_o         => rdata(idx(0, i))
      ,we_i            => '0'
      ,waddr_i         => addr
      ,wdata_i         => C_WDATA
      );

    exp(idx(0, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
  end generate gen_ram_1r1w;

  gen_ram_2r1w : for i in 0 to C_INSTANCES-1
  generate
    dut : ram_2r1w
      generic map
      (WIDTH           => WIDTH
      ,DEPTH           => DEPTH
      ,SIM_RANDOM_INIT => i < C_RANDOM_INST
      )
      port map
      (clk_i           => clk
      ,cke_i           => '1'
      ,re0_i           => '1'
      ,raddr0_i        => addr
      ,rdata0_o        => rdata(idx(1, i))
      ,re1_i           => '1'
      ,raddr1_i        => addr
      ,rdata1_o        => rdata(idx(2, i))
      ,we_i            => '0'
      ,waddr_i         => addr
      ,wdata_i         => C_WDATA
      );

    exp(idx(1, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
    exp(idx(2, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
  end generate gen_ram_2r1w;

  gen_ram_1rw : for i in 0 to C_INSTANCES-1
  generate
    dut : ram_1rw
      generic map
      (WIDTH           => WIDTH
      ,DEPTH           => DEPTH
      ,SIM_RANDOM_INIT => i < C_RANDOM_INST
      )
      port map
      (clk_i           => clk
      ,cke_i           => '1'
      ,cs_i            => '1'
      ,we_i            => '0'
      ,addr_i          => addr
      ,wdata_i         => C_WDATA
      ,rdata_o         => rdata(idx(3, i))
      );

    exp(idx(3, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
  end generate gen_ram_1rw;

  gen_ram_1r1w_2c : for i in 0 to C_INSTANCES-1
  generate
    dut : ram_1r1w_2c
      generic map
      (WIDTH           => WIDTH
      ,DEPTH           => DEPTH
      ,SIM_RANDOM_INIT => i < C_RANDOM_INST
      )
      port map
      (clk0_i          => clk
      ,cke0_i          => '1'
      ,we0_i           => '0'
      ,waddr0_i        => addr
      ,wdata0_i        => C_WDATA
      ,clk1_i          => clk
      ,cke1_i          => '1'
      ,re1_i           => '1'
      ,raddr1_i        => addr
      ,rdata1_o        => rdata(idx(4, i))
      );

    exp(idx(4, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
  end generate gen_ram_1r1w_2c;

  gen_ram_2rw_2c : for i in 0 to C_INSTANCES-1
  generate
    dut : ram_2rw_2c
      generic map
      (WIDTH           => WIDTH
      ,DEPTH           => DEPTH
      ,SIM_RANDOM_INIT => i < C_RANDOM_INST
      )
      port map
      (clk0_i          => clk
      ,cke0_i          => '1'
      ,cs0_i           => '1'
      ,we0_i           => '0'
      ,addr0_i         => addr
      ,wdata0_i        => C_WDATA
      ,rdata0_o        => rdata(idx(5, i))
      ,clk1_i          => clk
      ,cke1_i          => '1'
      ,cs1_i           => '1'
      ,we1_i           => '0'
      ,addr1_i         => addr
      ,wdata1_i        => C_WDATA
      ,rdata1_o        => rdata(idx(6, i))
      );

    exp(idx(5, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
    exp(idx(6, i)) <= ram_init(DEPTH, WIDTH, true, dut'path_name);
  end generate gen_ram_2rw_2c;

  gen_sbi_ram : for i in 0 to C_INSTANCES-1
  generate
    signal sbi_ini : sbi_ini_t(addr (C_AW -1 downto 0),
                               wdata(WIDTH-1 downto 0));
    signal sbi_tgt : sbi_tgt_t(rdata(WIDTH-1 downto 0));
  begin
    -- Read access on every cycle (combinational read : no wait state)
    sbi_ini.cs    <= '1';
    sbi_ini.re    <= '1';
    sbi_ini.we    <= '0';
    sbi_ini.addr  <= addr;
    sbi_ini.wdata <= C_WDATA;

    dut : sbi_ram
      generic map
      (DEPTH           => DEPTH
      ,SYNC_READ       => false
      ,SIM_RANDOM_INIT => i < C_RANDOM_INST
      )
      port map
      (clk_i           => clk
      ,arst_b_i        => arst_b
      ,sbi_ini_i       => sbi_ini
      ,sbi_tgt_o       => sbi_tgt
      );

    rdata(idx(7, i)) <= sbi_tgt.rdata;
    -- The memory of sbi_ram is its ram_1rw u_ram_1rw
    exp(idx(7, i))   <= ram_init(DEPTH, WIDTH, true, dut'path_name & "u_ram_1rw:");
  end generate gen_sbi_ram;

  -----------------------------------------------------------------------------
  -- Sequencer
  -----------------------------------------------------------------------------
  p_sequencer : process
  begin
    log(ID_LOG_HDR, "WIDTH = " & to_string(WIDTH) & ", DEPTH = " & to_string(DEPTH) & ", TESTS_LIST : " & TESTS_LIST, C_SCOPE);

    -- Every name is checked before the first scenario
    for i in 1 to list_length(TESTS_LIST)
    loop
      if not list_contains(C_TESTS, list_item(TESTS_LIST, i))
      then
        alert(TB_ERROR, "Unknown test """ & list_item(TESTS_LIST, i) & """ (tests : " & C_TESTS & ")", C_SCOPE);
      end if;
    end loop;

    for i in 1 to list_length(TESTS_LIST)
    loop
      -- Reset pulse (sbi_ram) ; the RAMs are not reset : nothing is
      -- written, every scenario reads the initial content
      do_reset(clk, arst_b);

      log(ID_LOG_HDR, "TEST " & integer'image(i) & "/" & integer'image(list_length(TESTS_LIST)) & " : " & list_item(TESTS_LIST, i), C_SCOPE);
      run_test(list_item(TESTS_LIST, i), DEPTH, clk, addr, rdata, exp);
    end loop;

    report_alert_counters(FINAL);
    std.env.stop;
    wait;
  end process p_sequencer;

end architecture sim;
