<!-- README model: https://github.com/deuskane/asylum-project/blob/main/doc/readme-model.md -->
[![Version](https://img.shields.io/github/v/tag/deuskane/asylum-component-ram?filter=asylum-component-ram-*&label=version&color=blue)](https://github.com/deuskane/asylum-component-ram/tags)
[![License](https://img.shields.io/github/license/deuskane/asylum-component-ram)](LICENSE)

[![CI](https://github.com/deuskane/asylum-component-ram/actions/workflows/ci.yml/badge.svg)](https://github.com/deuskane/asylum-component-ram/actions/workflows/ci.yml)
[![lint](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdeuskane%2Fasylum-component-ram%2Fbadges%2Flint.json)](https://github.com/deuskane/asylum-component-ram/actions/workflows/ci.yml)
[![sim](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdeuskane%2Fasylum-component-ram%2Fbadges%2Fsim.json)](https://github.com/deuskane/asylum-component-ram/actions/workflows/ci.yml)
[![syn](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fdeuskane%2Fasylum-component-ram%2Fbadges%2Fsyn.json)](https://github.com/deuskane/asylum-component-ram/actions/workflows/ci.yml)

# RAM

**A family of small, readable RAMs in VHDL, inferred by the synthesis tool: one or two read ports, a single port, one or two clocks, and a memory on the SBI bus.**

Part of the [Asylum project](https://github.com/deuskane/asylum-project), a collection of small IP cores, written to be read and learned from.

## Table of Contents

1. [Overview](#overview)
2. [Features](#features)
3. [Block Diagram](#block-diagram)
4. [Getting Started](#getting-started)
5. [Hardware Interfaces](#hardware-interfaces)
6. [Configuration](#configuration)
7. [Resources](#resources)
8. [Theory of Operation](#theory-of-operation)
9. [Registers](#registers)
10. [Programmer's Guide](#programmers-guide)
11. [Design Verification](#design-verification)
12. [Dependencies and Related IPs](#dependencies-and-related-ips)
13. [License](#license)

## Overview

This IP is a family of six RAMs, and each one can be used alone. They are plain VHDL arrays: the synthesis tool infers a block RAM or a distributed RAM on an FPGA, and flip-flops on an ASIC without SRAM macro. Five of them are building blocks for a design, for example the storage of a FIFO or a register file. The sixth, `sbi_ram`, is a data memory on the SBI bus. The first table of [Hardware Interfaces](#hardware-interfaces) helps to choose.

## Features

- Word width and number of words set by generics
- RAMs with one clock: combinational or registered read
- RAMs with one clock: a registered read during a write of the same address returns the old word
- RAMs with two clocks: unrelated clocks, registered read
- RAMs without bus: one access per port on every clock cycle, with a clock enable
- No reset of the memory, so that a block RAM can be inferred
- `sbi_ram`: zero or one wait state on the SBI bus
- Simulation: undefined or pseudo-random initial content

## Block Diagram

![Block diagram of sbi_ram, ram_1r1w, ram_2r1w, ram_1rw, ram_2rw_2c and ram_1r1w_2c](doc/ram-Overview.png)

## Getting Started

Add `asylum:component:ram` to the `depend` list of your core (FuseSoC setup: [using an Asylum IP](https://github.com/deuskane/asylum-project/blob/main/doc/using-an-ip.md)), then instantiate a RAM, for example `sbi_ram` or `ram_2r1w`:

```vhdl
library asylum;
use     asylum.sbi_pkg.all;
use     asylum.ram_pkg.all;

  -- Data memory: 128 bytes on the SBI bus
  ins_sbi_ram : sbi_ram
    generic map
    ( NAME      => "RAM0"
     ,DEPTH     => 128
     ,SYNC_READ => true
    )
    port map
    ( clk_i     => clk
     ,arst_b_i  => arst_b
     ,sbi_ini_i => sbi_ini           -- at least 7 address bits, 8-bit data
     ,sbi_tgt_o => sbi_tgt
    );

  -- Register file: 16 words of 8 bits, two combinational reads
  ins_regfile : ram_2r1w
    generic map
    ( WIDTH     => 8
     ,DEPTH     => 16
     ,SYNC_READ => false
    )
    port map
    ( clk_i     => clk
     ,cke_i     => '1'
     ,re0_i     => '1'
     ,raddr0_i  => rs1
     ,rdata0_o  => rs1_data
     ,re1_i     => '1'
     ,raddr1_i  => rs2
     ,rdata1_o  => rs2_data
     ,we_i      => rd_we
     ,waddr_i   => rd
     ,wdata_i   => rd_data
    );
```

## Hardware Interfaces

Choose a RAM:

| Unit | Ports | Clocks | Read | Typical use |
|------|-------|--------|------|-------------|
| `ram_1r1w` | 1 read, 1 write | 1 | Combinational or registered | FIFO, stack |
| `ram_2r1w` | 2 read, 1 write | 1 | Combinational or registered | Register file |
| `ram_1rw` | 1 read / write | 1 | Combinational or registered | Data memory |
| `sbi_ram` | 1 read / write, on the SBI bus | 1 | Combinational or registered | Data memory of a CPU |
| `ram_1r1w_2c` | 1 read, 1 write | 2 | Registered | FIFO between two clocks |
| `ram_2rw_2c` | 2 read / write | 2 | Registered | Memory shared by two writers on two clocks |

Top-level entity: **`sbi_ram`** ([hdl/sbi_ram.vhd](hdl/sbi_ram.vhd)).

| Group | Name | Direction | Type | Description |
|-------|------|-----------|------|-------------|
| Clock, reset | `clk_i` | in | std_logic | Clock, the only clock of `sbi_ram` |
| | `arst_b_i` | in | std_logic | Asynchronous reset, active low. It does not reset the memory |
| Bus | `sbi_ini_i` | in | sbi_ini_t | SBI request: at least `log2(DEPTH)` address bits. The width of `wdata` is the word width. `re` is not used |
| | `sbi_tgt_o` | out | sbi_tgt_t | SBI response |

The five other RAMs have no reset. Their addresses are `std_logic_vector(log2(DEPTH)-1 downto 0)`, their data `std_logic_vector(WIDTH-1 downto 0)`, and the other signals `std_logic`.

### ram_1r1w, ram_2r1w, ram_1rw: one clock

Sources: [hdl/ram_1r1w.vhd](hdl/ram_1r1w.vhd), [hdl/ram_2r1w.vhd](hdl/ram_2r1w.vhd), [hdl/ram_1rw.vhd](hdl/ram_1rw.vhd).

| Unit | Name | Direction | Description |
|------|------|-----------|-------------|
| All | `clk_i` | in | Clock |
| | `cke_i` | in | Clock enable of the write and of the registered read |
| `ram_1r1w` | `re_i`, `raddr_i`, `rdata_o` | in, in, out | Read port: enable, address, data |
| `ram_2r1w` | `re<p>_i`, `raddr<p>_i`, `rdata<p>_o` | in, in, out | Read port `<p>`, 0 or 1: enable, address, data |
| `ram_1r1w`, `ram_2r1w` | `we_i`, `waddr_i`, `wdata_i` | in | Write port: enable, address, data |
| `ram_1rw` | `cs_i`, `we_i` | in | Chip select, write enable. `cs_i = 1`: write if `we_i = 1`, else read |
| | `addr_i`, `wdata_i`, `rdata_o` | in, in, out | Address of the read and of the write, write data, read data |

A combinational read has no enable: `re_i`, `re<p>_i` and, for the read of `ram_1rw`, `cs_i` have no effect.

### ram_1r1w_2c, ram_2rw_2c: two clocks

Sources: [hdl/ram_1r1w_2c.vhd](hdl/ram_1r1w_2c.vhd), [hdl/ram_2rw_2c.vhd](hdl/ram_2rw_2c.vhd). The digit in a name is the port: port 0 is on `clk0_i`, port 1 on `clk1_i`.

| Unit | Name | Direction | Description |
|------|------|-----------|-------------|
| Both | `clk<p>_i`, `cke<p>_i` | in | Clock and clock enable of port `<p>`, 0 or 1 |
| `ram_1r1w_2c` | `we0_i`, `waddr0_i`, `wdata0_i` | in | Write port: enable, address, data |
| | `re1_i`, `raddr1_i`, `rdata1_o` | in, in, out | Read port: enable, address, data |
| `ram_2rw_2c` | `cs<p>_i`, `we<p>_i` | in | Chip select, write enable. `cs<p>_i = 1`: write if `we<p>_i = 1`, else read |
| | `addr<p>_i`, `wdata<p>_i`, `rdata<p>_o` | in, in, out | Address of the read and of the write, write data, read data |

With a single writer, use `ram_1r1w_2c`: it is simpler, and it is the usual template of a dual-port block RAM.

## Configuration

| Name | Type | Default | Description |
|------|------|---------|-------------|
| `WIDTH` | natural | `32` | Word width in bits. Not on `sbi_ram`: its words have the width of the bus |
| `DEPTH` | natural | `32`, `256` for `sbi_ram` | Number of words: a power of 2, 1 included. With another value, only the first `2**log2(DEPTH)` words can be used (`log2` rounds down): the simulation reports an error, but the synthesis does not |
| `SYNC_READ` | boolean | `false` | `false`: combinational read. `true`: registered read. Not on the RAMs with two clocks: their read is always registered |
| `NAME` | string | `""` | `sbi_ram` only: instance name, visible in `sbi_tgt_o.info`. `""` gives `RAM<DEPTH>B`, for example `RAM256B` |
| `SIM_RANDOM_INIT` | boolean | `false` | Simulation only: `true` starts with a pseudo-random content, see [Initial content](#initial-content) |

## Resources

**SkyWater sky130, version 1.4.1**

| Rule | Description | Objective | Area (µm²) | kGE | Fmax (MHz) |
|---|---|---|---|---|---|
| `syn_ram_1r1w_32x32b_read_async` | `ram_1r1w` | speed<br>area | 38626<br>37134 | 10.29<br>9.89 | 645.9<br>447.3 |
| `syn_ram_1r1w_256x8b_read_sync` | `ram_1r1w`, `WIDTH = 8`, `DEPTH = 256`, `SYNC_READ = true` | speed<br>area | 81129<br>78468 | 21.61<br>20.91 | 469.5<br>347.0 |
| `syn_ram_2r1w_32x32b_read_async` | `ram_2r1w` | speed<br>area | 46707<br>44006 | 12.44<br>11.72 | 619.9<br>447.6 |
| `syn_ram_2r1w_256x8b_read_sync` | `ram_2r1w`, `WIDTH = 8`, `DEPTH = 256`, `SYNC_READ = true` | speed<br>area | 99976<br>96068 | 26.64<br>25.59 | 462.8<br>341.7 |
| `syn_ram_1rw_32x32b_read_async` | `ram_1rw` | speed<br>area | 38785<br>37700 | 10.33<br>10.04 | 560.8<br>390.3 |
| `syn_ram_1rw_256x8b_read_sync` | `ram_1rw`, `WIDTH = 8`, `DEPTH = 256`, `SYNC_READ = true` | speed<br>area | 80171<br>78270 | 21.36<br>20.85 | 477.3<br>352.2 |
| `syn_ram_2rw_2c_32x32b` | `ram_2rw_2c` | speed<br>area | -<br>30 | -<br>0.01 | -<br>- |
| `syn_ram_2rw_2c_256x8b` | `ram_2rw_2c`, `WIDTH = 8`, `DEPTH = 256` | speed<br>area | -<br>30 | -<br>0.01 | -<br>- |
| `syn_ram_1r1w_2c_32x32b` | `ram_1r1w_2c` | speed<br>area | -<br>39520 | -<br>10.53 | -<br>- |
| `syn_ram_1r1w_2c_256x8b` | `ram_1r1w_2c`, `WIDTH = 8`, `DEPTH = 256` | speed<br>area | -<br>78492 | -<br>20.91 | -<br>- |
| `syn_sbi_ram_32x8b_read_async` | `sbi_ram`, `DEPTH = 32` | speed<br>area | 10095<br>9623 | 2.69<br>2.56 | 618.9<br>500.1 |
| `syn_sbi_ram_256x8b_read_sync` | `sbi_ram`, `SYNC_READ = true` | speed<br>area | 80274<br>78305 | 21.39<br>20.86 | 467.5<br>320.4 |

**Lattice ECP5, version 1.4.1**

| Rule | Description | Objective | LUT4 | FF | CCU2C | LUTRAM | MUX | BRAM | DSP | Fmax (MHz) |
|---|---|---|---|---|---|---|---|---|---|---|
| `syn_ram_1r1w_32x32b_read_async` | `ram_1r1w` | speed<br>area | 34<br>34 | 0<br>0 | 0<br>0 | 16<br>16 | 0<br>0 | 0<br>0 | 0<br>0 | 286.4<br>281.7 |
| `syn_ram_1r1w_256x8b_read_sync` | `ram_1r1w`, `WIDTH = 8`, `DEPTH = 256`, `SYNC_READ = true` | speed<br>area | 23<br>18 | 26<br>26 | 0<br>0 | 0<br>0 | 6<br>1 | 1<br>1 | 0<br>0 | 140.6<br>140.6 |
| `syn_ram_2r1w_32x32b_read_async` | `ram_2r1w` | speed<br>area | 66<br>66 | 0<br>0 | 0<br>0 | 32<br>32 | 0<br>0 | 0<br>0 | 0<br>0 | 256.8<br>265.2 |
| `syn_ram_2r1w_256x8b_read_sync` | `ram_2r1w`, `WIDTH = 8`, `DEPTH = 256`, `SYNC_READ = true` | speed<br>area | 42<br>36 | 35<br>35 | 0<br>0 | 0<br>0 | 9<br>2 | 2<br>2 | 0<br>0 | 138.2<br>140.6 |
| `syn_ram_1rw_32x32b_read_async` | `ram_1rw` | speed<br>area | 34<br>34 | 0<br>0 | 0<br>0 | 16<br>16 | 0<br>0 | 0<br>0 | 0<br>0 | 273.8<br>273.8 |
| `syn_ram_1rw_256x8b_read_sync` | `ram_1rw`, `WIDTH = 8`, `DEPTH = 256`, `SYNC_READ = true` | speed<br>area | 2<br>2 | 0<br>0 | 0<br>0 | 0<br>0 | 0<br>0 | 1<br>1 | 0<br>0 | 154.4<br>154.4 |
| `syn_ram_2rw_2c_32x32b` | `ram_2rw_2c` | speed<br>area | -<br>4 | -<br>0 | -<br>0 | -<br>0 | -<br>0 | -<br>2 | -<br>0 | -<br>- |
| `syn_ram_2rw_2c_256x8b` | `ram_2rw_2c`, `WIDTH = 8`, `DEPTH = 256` | speed<br>area | -<br>4 | -<br>0 | -<br>0 | -<br>0 | -<br>0 | -<br>1 | -<br>0 | -<br>- |
| `syn_ram_1r1w_2c_32x32b` | `ram_1r1w_2c` | speed<br>area | -<br>35 | -<br>32 | -<br>0 | -<br>16 | -<br>0 | -<br>0 | -<br>0 | -<br>- |
| `syn_ram_1r1w_2c_256x8b` | `ram_1r1w_2c`, `WIDTH = 8`, `DEPTH = 256` | speed<br>area | -<br>2 | -<br>0 | -<br>0 | -<br>0 | -<br>0 | -<br>1 | -<br>0 | -<br>- |
| `syn_sbi_ram_32x8b_read_async` | `sbi_ram`, `DEPTH = 32` | speed<br>area | 10<br>10 | 0<br>0 | 0<br>0 | 4<br>4 | 0<br>0 | 0<br>0 | 0<br>0 | 313.7<br>308.2 |
| `syn_sbi_ram_256x8b_read_sync` | `sbi_ram`, `SYNC_READ = true` | speed<br>area | 3<br>3 | 1<br>1 | 0<br>0 | 0<br>0 | 0<br>0 | 1<br>1 | 0<br>0 | 154.2<br>154.2 |

[How the figures are measured](https://github.com/deuskane/asylum-project/blob/main/doc/resources.md). The RAMs with two clocks have no `clk_i` port, so only their area is measured. On the ECP5, the flip-flops of `ram_1r1w` and `ram_2r1w` belong to the logic that Yosys adds around the block RAM to return the old word (see [Read during write](#read-during-write)).

> [!NOTE]
> The sky130 area of `ram_2rw_2c` does **not** include the memory. A memory written on two clocks cannot become flip-flops: on an ASIC, it needs a dual-port SRAM macro.

## Theory of Operation

| File | Unit | Role |
|------|------|------|
| [hdl/sbi_ram.vhd](hdl/sbi_ram.vhd) | `sbi_ram` | Top level: `ram_1rw` on the SBI bus, wait state, target name |
| [hdl/ram_1rw.vhd](hdl/ram_1rw.vhd) | `ram_1rw` | Single port |
| [hdl/ram_1r1w.vhd](hdl/ram_1r1w.vhd) | `ram_1r1w` | One read port, one write port |
| [hdl/ram_2r1w.vhd](hdl/ram_2r1w.vhd) | `ram_2r1w` | Two read ports, one write port |
| [hdl/ram_1r1w_2c.vhd](hdl/ram_1r1w_2c.vhd) | `ram_1r1w_2c` | One write port and one read port, each with its clock |
| [hdl/ram_2rw_2c.vhd](hdl/ram_2rw_2c.vhd) | `ram_2rw_2c` | Two read / write ports, each with its clock |
| [hdl/ram_pkg.vhd](hdl/ram_pkg.vhd) | `ram_pkg` | Components, and the initial content in simulation |

### Write and read

![Read during write and registered read](doc/ram-read.svg)

- **Write**: on the rising edge of the clock, when the clock enable and the write enable are 1.
- **Combinational read** (`SYNC_READ = false`): the data follow the address. A word is visible right after the edge that writes it.
- **Registered read** (`SYNC_READ = true`, and the RAMs with two clocks): the data are loaded on the rising edge, when the clock enable and the read enable are 1. Otherwise they keep their value. A write on `ram_1rw`, or on a port of `ram_2rw_2c`, does not change the read data of this port.

### Read during write

A registered read and a write of the same address on the same edge return the **old** word. This applies to `ram_1r1w` and `ram_2r1w`: `ram_1rw` never reads and writes in the same cycle.

> [!IMPORTANT]
> On an FPGA, check that the inferred block RAM also returns the old word: many dual-port block RAMs return the new word, or an undefined one.

A design that must not depend on it avoids this case, or adds its own bypass, as `fifo_sync` of [asylum-component-fifo](https://github.com/deuskane/asylum-component-fifo) does.

### Two clocks

Each port depends only on its own clock. A collision is an access to the **same address** by both ports at the same time, with at least one write:

| Collision | In simulation | In hardware |
|-----------|---------------|-------------|
| Read and write | The read returns the old word | The read data are undefined, and may be metastable. The written word is kept |
| Two writes (`ram_2rw_2c`) | Port 1 wins | The word is undefined |

> [!WARNING]
> The simulation does not show the undefined data of a collision. Avoid collisions, or discard the read data, as `fifo_async` of [asylum-component-fifo](https://github.com/deuskane/asylum-component-fifo) does.

The path from the memory to the read register goes from the clock of the write to the clock of the read. Give it a timing constraint: a maximum delay of one period of the read clock, or a false path when your protocol reads a word long enough after its write.

### SBI bus

- `SYNC_READ = false`: `ready` is always 1, so an access takes one cycle.
- `SYNC_READ = true`: `ready` is a register, set one cycle after `cs`, so an access takes two cycles.

`sbi_ram` decodes only the `log2(DEPTH)` low address bits: its content is repeated in the rest of the address space. The interconnect decodes the base address.

### Initial content

A RAM has no reset: its content is unknown until the first write.

- `SIM_RANDOM_INIT = false`: the memory starts at `'U'` in simulation. A read of a word that was never written is visible.
- `SIM_RANDOM_INIT = true`: the memory starts with pseudo-random bits, as on silicon. Use it when the design reads such words on purpose, for example a register file. The content depends on the path of the instance: it differs between two instances, and is the same at every run.

The synthesis ignores this generic and sees no initial value.

## Registers

This IP has no software-visible registers: every address of `sbi_ram` is a word of the memory.

## Programmer's Guide

`sbi_ram` is plain memory: software reads and writes it directly, one byte per address on an 8-bit bus. The memory is not initialized: write a word before you read it.

## Design Verification

[sim/ram/tb_ram.vhd](sim/ram/tb_ram.vhd) tests `ram_1r1w`, `ram_2r1w`, `ram_1rw` and `sbi_ram`. The RAMs without bus receive the same accesses and are compared with one reference model; the SBI BFM drives `sbi_ram`. It runs with 16 words of 8 bits and a registered read (`sim_16x8b_sync_read_<name>`), then with a combinational read and with 64 words of 32 bits.

Scenarios of `tb_ram`:

| Scenario | Checks |
|----------|--------|
| `write_read` | Write of every word, then read on every port; the idle cycles hold the registered read data |
| `read_during_write` | Read and write of the same address on the same edge: the old word, then the new one |
| `clock_enable` | `cke_i = 0` blocks the writes and the registered reads |
| `read_enable` | A read enable at 0, or a write of `ram_1rw`, holds the registered read data |
| `write_enable` | No write without `we_i`, or without `cs_i` on `ram_1rw` |
| `random` | 1000 random cycles of reads, writes and clock enable |
| `sbi_write_read` | `sbi_ram`: every word, then back-to-back accesses; wait states of each access |
| `sbi_aliasing` | `sbi_ram`: a word is read again every `DEPTH` addresses |
| `sbi_name` | `sbi_tgt_o.info` with and without `NAME` |

[sim/ram_1r1w_2c/tb_ram_1r1w_2c.vhd](sim/ram_1r1w_2c/tb_ram_1r1w_2c.vhd) tests `ram_1r1w_2c`. A monitor checks that the read data change only on a rising edge of the read clock. It runs with clocks of 10 and 13 ns (`sim_1r1w_2c_16x8b_<name>`), then with a faster write clock, a faster read clock, and two equal clocks.

Scenarios of `tb_ram_1r1w_2c`:

| Scenario | Checks |
|----------|--------|
| `write_read` | Every word written on `clk0_i`, then read on `clk1_i`, with two patterns |
| `concurrent` | One write and one read per clock cycle at the same time, each word read after its write |
| `read_during_write` | A word read on every cycle does not change while the other words are written |
| `enables` | `cke0_i = 0` or `we0_i = 0` blocks the write; `cke1_i = 0` or `re1_i = 0` holds the read data |

[sim/ram_2rw_2c/tb_ram_2rw_2c.vhd](sim/ram_2rw_2c/tb_ram_2rw_2c.vhd) tests `ram_2rw_2c`, with the same monitor on each port. It runs with clocks of 10 and 13 ns (`sim_2rw_2c_16x8b_<name>`), then with one port faster than the other, both ways, and two equal clocks.

Scenarios of `tb_ram_2rw_2c`:

| Scenario | Checks |
|----------|--------|
| `port0` | Port 0 alone: every word written, then read |
| `port1` | Port 1 alone: every word written, then read |
| `cross` | Words written by one port and read by the other, both ways |
| `concurrent` | Both ports write at the same time, then both read the words of the other port |
| `read_during_write` | A word read on every cycle by one port does not change while the other port writes the other words, both ways |
| `enables` | On each port, `cke` or `cs` at 0 blocks the access; a write holds the read data |

[sim/ram_init/tb_ram_init.vhd](sim/ram_init/tb_ram_init.vhd) tests the initial content of the six RAMs, with three instances of each one (`sim_init_16x8b_<name>`). It writes nothing: every read returns the initial content.

Scenarios of `tb_ram_init`:

| Scenario | Checks |
|----------|--------|
| `random_defined` | `SIM_RANDOM_INIT = true`: every bit is `'0'` or `'1'` |
| `random_instances_differ` | `SIM_RANDOM_INIT = true`: two instances have different contents |
| `random_reproducible` | `SIM_RANDOM_INIT = true`: the content depends only on the path of the instance |
| `default_undefined` | `SIM_RANDOM_INIT = false`: every word is `'U'` |

Not simulated: collisions on the RAMs with two clocks, and a `DEPTH` of 1 or that is not a power of 2. The last three testbenches were checked by mutation testing: see [sim/README.md](sim/README.md). How to run the targets or a list of scenarios, and the CI: [verification flow](https://github.com/deuskane/asylum-project/blob/main/doc/verification.md).

## Dependencies and Related IPs

| Core | Repository | Purpose |
|------|------------|---------|
| `asylum:utils:pkg` (>= 1.10.0 for the testbenches) | [asylum-utils-pkg](https://github.com/deuskane/asylum-utils-pkg) | `math_pkg`, `sbi_pkg`, `string_pkg` |
| `asylum:utils:ghdl_synth`, `asylum:utils:yosys_synth` (>= 1.1.1 for `ram_2rw_2c`) | [asylum-utils-generators](https://github.com/deuskane/asylum-utils-generators) | Scripts of the lint and syn targets |
| `bitvis:verification:uvvm` | [UVVM](https://github.com/UVVM/UVVM) | Verification library, SBI BFM |

Used by [FIFO](https://github.com/deuskane/asylum-component-fifo) (`ram_1r1w`, `ram_1r1w_2c`), [stack](https://github.com/deuskane/asylum-component-stack) (`ram_1r1w`), the register files of the [8-bit](https://github.com/deuskane/asylum-processor-OpenBlaze8) and [32-bit](https://github.com/deuskane/asylum-processor-WardRV) processors (`ram_1r1w`, `ram_2r1w`) and [PicoSoC](https://github.com/deuskane/asylum-soc-picosoc) (`sbi_ram`). All the IPs: [asylum-project](https://github.com/deuskane/asylum-project).

## License

Apache License 2.0, see [LICENSE](LICENSE).
