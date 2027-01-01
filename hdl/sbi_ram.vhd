-------------------------------------------------------------------------------
-- Title      : sbi_ram
-- Project    : PicoSOC
-------------------------------------------------------------------------------
-- File       : sbi_ram.vhd
-- Author     : Mathieu Rosiere
-- Company    : 
-- Created    : 2026-05-16
-- Last update: 2027-01-01
-- Platform   : 
-- Standard   : VHDL'87
-------------------------------------------------------------------------------
-- Description:
-------------------------------------------------------------------------------
-- Copyright (c) 2026
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2026-05-16  1.0      mrosiere Created
-- 2026-10-05  1.1      mrosiere Assert DEPTH is a power of 2 (rounded down)
-- 2026-12-08  1.2      mrosiere SIM_RANDOM_INIT forwarded to ram_1rw
-- 2027-01-01  1.3      mrosiere SYNC_READ = false : ready always 1 (does not depend on cs)
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library asylum;
use asylum.sbi_pkg.all;
use asylum.ram_pkg.all;
use asylum.math_pkg.all;
use asylum.sbi_pkg.all;

-- RAM wrapper entity with SBI interface
entity sbi_ram is
    generic (
        NAME            : string  := "";
        DEPTH           : natural := 256;
        SYNC_READ       : boolean := false;
        SIM_RANDOM_INIT : boolean := false  -- Simulation only : pseudo-random initial content of the RAM (else 'U')
    );
    port (
    clk_i            : in    std_logic;
    arst_b_i         : in    std_logic; -- asynchronous reset

    -- Bus
    sbi_ini_i        : in    sbi_ini_t;
    sbi_tgt_o        : out   sbi_tgt_t
    );
end entity sbi_ram;

architecture rtl of sbi_ram is

    constant ADDR_WIDTH : natural := log2(DEPTH);

    signal ready_r : std_logic;
    signal ready   : std_logic;

begin

    -- -------------------------------------------------------------------------
    -- Single Port RAM Instance: Maps SBI bus signals to the generic RAM core
    -- -------------------------------------------------------------------------
    u_ram_1rw : ram_1rw
        generic map (
            DEPTH           => 2**ADDR_WIDTH,
            WIDTH           => sbi_ini_i.wdata'length,
            SYNC_READ       => SYNC_READ,
            SIM_RANDOM_INIT => SIM_RANDOM_INIT
        )
        port map (
            clk_i   => clk_i,
            cke_i   => '1', -- always enabled
            cs_i    => sbi_ini_i.cs,
            we_i    => sbi_ini_i.we,
            addr_i  => sbi_ini_i.addr(ADDR_WIDTH-1 downto 0),
            wdata_i => sbi_ini_i.wdata,

            -- Read data output
            rdata_o => sbi_tgt_o.rdata
        );

    -- -------------------------------------------------------------------------        
    -- Ready signal generation
    -- -------------------------------------------------------------------------

    --  for synchronous read mode
    gen_sync_ready: if SYNC_READ = true
    generate
        process (clk_i, arst_b_i)
        begin
            if arst_b_i = '0' then
                ready_r <= '0';
            elsif rising_edge(clk_i) then
                ready_r <= sbi_ini_i.cs and not ready_r; -- ready goes high one cycle after cs is asserted
            end if;
        end process;

        ready <= ready_r;
    end generate gen_sync_ready;

    -- for asynchronous read mode : always ready, no path from cs to ready
    gen_async_ready: if SYNC_READ = false
    generate
        ready <= '1';
    end generate gen_async_ready; 

    sbi_tgt_o.ready <= ready; 

    -- -------------------------------------------------------------------------
    -- Target information
    -- -------------------------------------------------------------------------
    gen_info: if NAME /= "" 
    generate
        sbi_tgt_o.info.name <= to_sbi_name(NAME);
    end generate gen_info;

    gen_info_default: if NAME = "" 
    generate
        sbi_tgt_o.info.name <= to_sbi_name("RAM"&to_string(DEPTH)&"B");
    end generate gen_info_default;

    -- -------------------------------------------------------------------------
    -- Configuration check
    -- -------------------------------------------------------------------------
-- pragma translate_off
    -- The RAM has 2**log2(DEPTH) words (DEPTH rounded down to a power of 2,
    -- to match the address width): with a DEPTH that is not a power of 2 the
    -- words 2**log2(DEPTH) to DEPTH-1 do not exist
    assert 2**ADDR_WIDTH = DEPTH
        report "sbi_ram: DEPTH (" & integer'image(DEPTH) & ") is not a power of 2, the RAM is rounded down to " & integer'image(2**ADDR_WIDTH) & " words"
        severity error;
-- pragma translate_on

end architecture rtl;