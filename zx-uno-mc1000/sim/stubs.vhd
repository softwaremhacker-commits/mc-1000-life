-- Stubs de simulacao (so para o testbench, nao sintetizar):
-- T80se, mc6847 e CharRom simplificados para validar o glue.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity T80se is
  generic (Mode : integer := 0; T2Write : integer := 0;
           IOWait : integer := 1);
  port (
    RESET_n : in std_logic; CLK_n : in std_logic;
    CLKEN : in std_logic; WAIT_n : in std_logic;
    INT_n : in std_logic; NMI_n : in std_logic;
    BUSRQ_n : in std_logic;
    M1_n : out std_logic; MREQ_n : out std_logic;
    IORQ_n : out std_logic; RD_n : out std_logic;
    WR_n : out std_logic; RFSH_n : out std_logic;
    HALT_n : out std_logic; BUSAK_n : out std_logic;
    A : out std_logic_vector(15 downto 0);
    DI : in std_logic_vector(7 downto 0);
    DO : out std_logic_vector(7 downto 0));
end T80se;

architecture stub of T80se is
begin
  -- CPU falsa: sequencia fixa de ciclos de barramento apos o reset
  process
    procedure cycle(addr : std_logic_vector(15 downto 0);
                    data : std_logic_vector(7 downto 0);
                    is_io : boolean; is_wr : boolean) is
    begin
      A <= addr; DO <= data;
      M1_n <= '1'; RFSH_n <= '1';
      if is_io then IORQ_n <= '0'; MREQ_n <= '1';
      else MREQ_n <= '0'; IORQ_n <= '1'; end if;
      if is_wr then WR_n <= '0'; RD_n <= '1';
      else RD_n <= '0'; WR_n <= '1'; end if;
      wait for 200 ns;
      MREQ_n <= '1'; IORQ_n <= '1'; RD_n <= '1'; WR_n <= '1';
      wait for 200 ns;
    end procedure;
  begin
    A <= (others => '0'); DO <= (others => '0');
    M1_n <= '1'; MREQ_n <= '1'; IORQ_n <= '1'; RD_n <= '1';
    WR_n <= '1'; RFSH_n <= '1'; HALT_n <= '1'; BUSAK_n <= '1';
    wait until RESET_n = '1';
    wait for 1 us;
    -- le ROM sobreposta em $0000 e ROM em $C000 (desliga overlay)
    cycle(x"0000", x"00", false, false);
    cycle(x"C000", x"00", false, false);
    -- escreve RAM $0200 = $5A e le de volta
    cycle(x"0200", x"5A", false, true);
    cycle(x"0200", x"00", false, false);
    -- porta $80 = $01 (texto, VRAM visivel) e escreve VRAM $8000='A'
    cycle(x"0080", x"01", true, true);
    cycle(x"8000", x"01", false, true);
    -- AY: seleciona reg 14, escreve $FE (linha 0), le reg 15
    cycle(x"0020", x"0E", true, true);
    cycle(x"0060", x"FE", true, true);
    cycle(x"0020", x"0F", true, true);
    cycle(x"0040", x"00", true, false);
    wait;
  end process;
end stub;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mc6847 is
  generic (T1_VARIANT : boolean := false;
           CVBS_NOT_VGA : boolean := false);
  port (
    clk : in std_logic; clk_ena : in std_logic;
    reset : in std_logic;
    da0 : out std_logic;
    videoaddr : out std_logic_vector(12 downto 0);
    dd : in std_logic_vector(7 downto 0);
    hs_n : out std_logic; fs_n : out std_logic;
    an_g : in std_logic; an_s : in std_logic;
    intn_ext : in std_logic;
    gm : in std_logic_vector(2 downto 0);
    css : in std_logic; inv : in std_logic;
    red : out std_logic_vector(7 downto 0);
    green : out std_logic_vector(7 downto 0);
    blue : out std_logic_vector(7 downto 0);
    hsync : out std_logic; vsync : out std_logic;
    hblank : out std_logic; vblank : out std_logic;
    artifact_en : in std_logic; artifact_set : in std_logic;
    artifact_phase : in std_logic;
    black_backgnd : in std_logic;
    char_a : out std_logic_vector(10 downto 0);
    char_d_o : in std_logic_vector(7 downto 0));
end mc6847;

architecture stub of mc6847 is
  signal cnt : unsigned(12 downto 0) := (others => '0');
begin
  da0 <= '0'; hs_n <= '1'; fs_n <= '1';
  hsync <= '1'; vsync <= '1'; hblank <= '0'; vblank <= '0';
  char_a <= (others => '0');
  videoaddr <= std_logic_vector(cnt);
  red <= dd; green <= dd; blue <= dd;
  process (clk)
  begin
    if rising_edge(clk) and clk_ena = '1' then
      cnt <= cnt + 1;
    end if;
  end process;
end stub;

library ieee;
use ieee.std_logic_1164.all;

entity CharRom is
  port (
    CLK : in std_logic;
    ADDR : in std_logic_vector(10 downto 0);
    DATA : out std_logic_vector(7 downto 0));
end CharRom;

architecture stub of CharRom is
begin
  DATA <= (others => '0');
end stub;
