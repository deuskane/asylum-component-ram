library IEEE;
use     IEEE.STD_LOGIC_1164.ALL;
use     IEEE.NUMERIC_STD.ALL;
library asylum;
use     asylum.math_pkg.all;
use     asylum.sbi_pkg.all;

package ram_pkg is
-- [COMPONENT_INSERT][BEGIN]
component ram_1r1w is
  -- =====[ Interfaces ]==========================
  generic (
    WIDTH           : natural := 32;
    DEPTH           : natural := 32;
    SYNC_READ       : boolean := false;
    SIM_RANDOM_INIT : boolean := false  -- Simulation only : pseudo-random initial content (else 'U')
    );
  port (
    clk_i        : in  std_logic;
    cke_i        : in  std_logic;
    -- MEM_READ
    re_i         : in  std_logic;
    raddr_i      : in  std_logic_vector(log2(DEPTH) -1 downto 0);
    rdata_o      : out std_logic_vector(WIDTH       -1 downto 0);
    -- MEM_WRITE
    we_i         : in  std_logic;
    waddr_i      : in  std_logic_vector(log2(DEPTH) -1 downto 0);
    wdata_i      : in  std_logic_vector(WIDTH       -1 downto 0)    
    );
end component ram_1r1w;

component ram_1r1w_2c is
  generic (
    WIDTH           : natural := 32                                -- Word width
   ;DEPTH           : natural := 32                                -- Number of words (power of 2)
   ;SIM_RANDOM_INIT : boolean := false                             -- Simulation only : pseudo-random initial content (else 'U')
  );
  port (
    -- Write port
    clk0_i       : in  std_logic
   ;cke0_i       : in  std_logic
   ;we0_i        : in  std_logic
   ;waddr0_i     : in  std_logic_vector(log2(DEPTH) -1 downto 0)
   ;wdata0_i     : in  std_logic_vector(WIDTH       -1 downto 0)
    -- Read port
   ;clk1_i       : in  std_logic
   ;cke1_i       : in  std_logic
   ;re1_i        : in  std_logic
   ;raddr1_i     : in  std_logic_vector(log2(DEPTH) -1 downto 0)
   ;rdata1_o     : out std_logic_vector(WIDTH       -1 downto 0)
  );
end component ram_1r1w_2c;

component ram_1rw is
  -- =====[ Interfaces ]==========================
  generic (
    WIDTH           : natural := 32;
    DEPTH           : natural := 32;
    SYNC_READ       : boolean := false;
    SIM_RANDOM_INIT : boolean := false  -- Simulation only : pseudo-random initial content (else 'U')
    );
  port (
    clk_i        : in  std_logic;
    cke_i        : in  std_logic;
    -- MEM_ACCESS
    cs_i         : in  std_logic;
    we_i         : in  std_logic;
    addr_i       : in  std_logic_vector(log2(DEPTH) -1 downto 0);
    wdata_i      : in  std_logic_vector(WIDTH       -1 downto 0);
    rdata_o      : out std_logic_vector(WIDTH       -1 downto 0)
    );
end component ram_1rw;

component ram_2r1w is
  -- =====[ Interfaces ]==========================
  generic (
    WIDTH           : natural := 32;
    DEPTH           : natural := 32;
    SYNC_READ       : boolean := false;
    SIM_RANDOM_INIT : boolean := false  -- Simulation only : pseudo-random initial content (else 'U')
    );
  port (
    clk_i        : in  std_logic;
    cke_i        : in  std_logic;
    -- MEM_READ
    re0_i        : in  std_logic;
    raddr0_i     : in  std_logic_vector(log2(DEPTH) -1 downto 0);
    rdata0_o     : out std_logic_vector(WIDTH       -1 downto 0);

    re1_i        : in  std_logic;
    raddr1_i     : in  std_logic_vector(log2(DEPTH) -1 downto 0);
    rdata1_o     : out std_logic_vector(WIDTH       -1 downto 0);
    -- MEM_WRITE
    we_i         : in  std_logic;
    waddr_i      : in  std_logic_vector(log2(DEPTH) -1 downto 0);
    wdata_i      : in  std_logic_vector(WIDTH       -1 downto 0)    
    );
end component ram_2r1w;

component ram_2rw_2c is
  generic (
    WIDTH           : natural := 32                                -- Word width
   ;DEPTH           : natural := 32                                -- Number of words (power of 2)
   ;SIM_RANDOM_INIT : boolean := false                             -- Simulation only : pseudo-random initial content (else 'U')
  );
  port (
    -- Port 0
    clk0_i       : in  std_logic
   ;cke0_i       : in  std_logic
   ;cs0_i        : in  std_logic
   ;we0_i        : in  std_logic
   ;addr0_i      : in  std_logic_vector(log2(DEPTH) -1 downto 0)
   ;wdata0_i     : in  std_logic_vector(WIDTH       -1 downto 0)
   ;rdata0_o     : out std_logic_vector(WIDTH       -1 downto 0)
    -- Port 1
   ;clk1_i       : in  std_logic
   ;cke1_i       : in  std_logic
   ;cs1_i        : in  std_logic
   ;we1_i        : in  std_logic
   ;addr1_i      : in  std_logic_vector(log2(DEPTH) -1 downto 0)
   ;wdata1_i     : in  std_logic_vector(WIDTH       -1 downto 0)
   ;rdata1_o     : out std_logic_vector(WIDTH       -1 downto 0)
  );
end component ram_2rw_2c;

component sbi_ram is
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
end component sbi_ram;

-- [COMPONENT_INSERT][END]

  -----------------------------------------------------------------------------
  -- Initial content of the memories (simulation only)
  -----------------------------------------------------------------------------
  -- A RAM is not reset : its content at power-up is unknown. The memory
  -- array of each RAM starts with ram_init(DEPTH, WIDTH, SIM_RANDOM_INIT,
  -- <its 'path_name>), called between translate_off and translate_on :
  -- synthesis sees no initial value, whatever SIM_RANDOM_INIT.
  type ram_array_t is array (natural range <>) of std_logic_vector;

  -- depth words of width bits :
  -- * random = false : 'U' (a read of a word never written stays visible)
  -- * random = true  : pseudo-random bits seeded by name, the same at every
  --   run and different for each instance (an unknown content, but defined)
  function ram_init
    (depth  : natural
    ;width  : natural
    ;random : boolean
    ;name   : string
    ) return ram_array_t;

end ram_pkg;

package body ram_pkg is

  -- One step of the xorshift32 generator (G. Marsaglia) : unsigned
  -- arithmetic, no integer overflow
  function xorshift
    (x      : unsigned(32-1 downto 0)
    ) return unsigned is
    variable v : unsigned(32-1 downto 0) := x;
  begin
    v := v xor shift_left (v, 13);
    v := v xor shift_right(v, 17);
    v := v xor shift_left (v,  5);
    return v;
  end function;

  function ram_init
    (depth  : natural
    ;width  : natural
    ;random : boolean
    ;name   : string
    ) return ram_array_t is
    variable ram   : ram_array_t(depth-1 downto 0)(width-1 downto 0); -- 'U'
    variable state : unsigned(32-1 downto 0) := x"2545F491";          -- Any non-zero value
  begin
    if random
    then
      -- Seed : every character of name mixed into the state
      for i in name'range
      loop
        state := xorshift(state xor to_unsigned(character'pos(name(i)), 32));
      end loop;

      -- One step of the generator per bit
      for w in ram'range
      loop
        for b in ram(w)'range
        loop
          state     := xorshift(state);
          ram(w)(b) := state(0);
        end loop;
      end loop;
    end if;

    return ram;
  end function;

end package body ram_pkg;
