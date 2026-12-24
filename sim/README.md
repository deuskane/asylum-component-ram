# Mutation testing of the RAM testbenches

The testbenches were checked by mutation: a small change of the RTL (a mutant) must make at least
one scenario fail. Each scenario was run alone, in the reference configuration (16 words of 8 bits,
clocks of 10 and 13 ns for the RAMs with two clocks).

## Table of Contents

1. [tb_ram_1r1w_2c](#tb_ram_1r1w_2c)
2. [tb_ram_2rw_2c](#tb_ram_2rw_2c)
3. [tb_ram_init](#tb_ram_init)

## tb_ram_1r1w_2c

7 mutants of `ram_1r1w_2c`, all killed:

- `we0_i` or `cke0_i` ignored;
- `re1_i` or `cke1_i` ignored;
- read port on `clk0_i`: killed by the monitor of the read data;
- write port on `clk1_i`;
- read at the write address.

## tb_ram_2rw_2c

11 mutants of `ram_2rw_2c`, all killed:

- a write of either port ignored, or an extra write;
- write-first, or a read during the port's own write;
- `cke1_i` or `cs0_i` ignored;
- address or read data of the other port, or an address bit dropped;
- port 1 on `clk0_i`: killed by the monitor of the read data.

## tb_ram_init

10 mutants, all killed:

- `ram_init`: never random, seed independent of the name, `'0'` instead of `'U'` when not random,
  only the first word random;
- `SIM_RANDOM_INIT` ignored by `ram_1r1w` or by `ram_1rw`, or not forwarded by `sbi_ram`;
- `ram_2rw_2c` always random;
- the same seed for every `ram_2r1w`;
- `ram_1r1w_2c` seeded by `'instance_name` instead of `'path_name`.
