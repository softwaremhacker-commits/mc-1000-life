-- Top-level do core ZX-Uno MC 1000 para a placa ZX-Uno oficial
-- (Xilinx Spartan-6 XC6SLX9-2TQG144C, placa v4).
-- Nomes de sinais e pinos seguem o UCF dos cores existentes do
-- ZX-Uno (ex.: cores/JupiterAce/jupiter_ace_zxuno_v4.ucf do
-- repositorio zxdos/zxuno). Ver zxuno_mc1000_v4.ucf.
library ieee;
use ieee.std_logic_1164.all;

entity zxuno_mc1000_top is
  port (
    clk50mhz        : in  std_logic;
    -- video RGB (Molex 9 pinos / cabo VGA) e composto (AD724)
    r               : out std_logic_vector(2 downto 0);
    g               : out std_logic_vector(2 downto 0);
    b               : out std_logic_vector(2 downto 0);
    hsync           : out std_logic;
    vsync           : out std_logic;
    stdn            : out std_logic;  -- padrao composto: 0 = NTSC
    stdnb           : out std_logic;
    dr              : out std_logic_vector(2 downto 0);
    dg              : out std_logic_vector(2 downto 0);
    db              : out std_logic_vector(2 downto 0);
    dhsync          : out std_logic;
    dvsync          : out std_logic;
    -- audio e cassete
    audio_out_left  : out std_logic;
    audio_out_right : out std_logic;
    ear             : in  std_logic;
    -- PS/2
    clkps2          : inout std_logic;
    dataps2         : inout std_logic;
    -- SRAM
    sram_addr       : out std_logic_vector(20 downto 0);
    sram_data       : inout std_logic_vector(7 downto 0);
    sram_we_n       : out std_logic;
    -- SD
    sd_cs_n         : out std_logic;
    sd_clk          : out std_logic;
    sd_mosi         : out std_logic;
    sd_miso         : in  std_logic;
    -- joystick DB9
    joyup           : in  std_logic;
    joydown         : in  std_logic;
    joyleft         : in  std_logic;
    joyright        : in  std_logic;
    joyfire         : in  std_logic;
    joyfire2        : in  std_logic
  );
end zxuno_mc1000_top;

architecture rtl of zxuno_mc1000_top is
  signal core_addr : std_logic_vector(18 downto 0);
  signal vga_r, vga_g, vga_b : std_logic_vector(2 downto 0);
  signal hs, vs : std_logic;
  signal mic : std_logic;
  signal rst_cnt : integer range 0 to 5000000 := 0;
  signal reset : std_logic := '1';
begin
  -- reset de power-on (~100 ms); F12 no teclado PS/2 reinicia
  process (clk50mhz)
  begin
    if rising_edge(clk50mhz) then
      if rst_cnt < 5000000 then
        rst_cnt <= rst_cnt + 1;
        reset <= '1';
      else
        reset <= '0';
      end if;
    end if;
  end process;

  core : entity work.mc1000_core
    generic map (EXPAND48 => false, PL48 => false)
    port map (
      clk50 => clk50mhz, reset => reset, warm => '0',
      sram_addr => core_addr, sram_data => sram_data,
      sram_we_n => sram_we_n,
      ps2_clk => clkps2, ps2_data => dataps2,
      joy_up => joyup, joy_down => joydown, joy_left => joyleft,
      joy_right => joyright, joy_fire => joyfire,
      joy_fire2 => joyfire2,
      ear => ear, mic => mic,
      vga_r => vga_r, vga_g => vga_g, vga_b => vga_b,
      vga_hsync => hs, vga_vsync => vs,
      audio_l => audio_out_left, audio_r => audio_out_right,
      sd_cs_n => sd_cs_n, sd_clk => sd_clk, sd_mosi => sd_mosi,
      sd_miso => sd_miso);

  sram_addr <= "00" & core_addr;
  r <= vga_r; g <= vga_g; b <= vga_b;
  dr <= vga_r; dg <= vga_g; db <= vga_b;
  hsync <= hs; vsync <= vs;
  dhsync <= hs; dvsync <= vs;
  stdn <= '0';   -- NTSC (MC-1000 brasileiro, 60 Hz)
  stdnb <= '1';
end rtl;
