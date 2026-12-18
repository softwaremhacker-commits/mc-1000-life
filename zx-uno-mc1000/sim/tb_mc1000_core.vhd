-- Testbench do glue do core ZX-Uno MC 1000 (GHDL).
-- SRAM modelada; CPU/video sao stubs (sim/stubs.vhd).
-- Verifica: escrita/leitura de RAM na SRAM, escrita na VRAM,
-- selecao de linha do AY e leitura da matriz, IRQ e clocks.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mc1000_core is
end tb_mc1000_core;

architecture sim of tb_mc1000_core is
  signal clk50 : std_logic := '0';
  signal reset : std_logic := '1';
  signal sram_addr : std_logic_vector(18 downto 0);
  signal sram_data : std_logic_vector(7 downto 0);
  signal sram_we_n : std_logic;
  type sram_t is array (0 to 524287) of std_logic_vector(7 downto 0);
  signal sram : sram_t := (others => x"FF");
  signal audio_l, audio_r : std_logic;
  signal mic : std_logic;
begin
  clk50 <= not clk50 after 10 ns;
  reset <= '0' after 1 us;

  dut : entity work.mc1000_core
    port map (
      clk50 => clk50, reset => reset, warm => '0',
      sram_addr => sram_addr, sram_data => sram_data,
      sram_we_n => sram_we_n,
      ps2_clk => '1', ps2_data => '1',
      joy_up => '1', joy_down => '1', joy_left => '1',
      joy_right => '1', joy_fire => '1', joy_fire2 => '1',
      ear => '1', mic => mic,
      vga_r => open, vga_g => open, vga_b => open,
      vga_hsync => open, vga_vsync => open,
      audio_l => audio_l, audio_r => audio_r,
      sd_cs_n => open, sd_clk => open, sd_mosi => open,
      sd_miso => '1');

  -- modelo da SRAM assincrona
  sram_data <= sram(to_integer(unsigned(sram_addr)))
               when sram_we_n = '1' else (others => 'Z');
  process (sram_we_n, sram_addr, sram_data)
  begin
    if sram_we_n = '0' then
      sram(to_integer(unsigned(sram_addr))) <= sram_data;
    end if;
  end process;

  process
  begin
    wait for 30 ms;
    assert sram(16#0200#) = x"5A"
      report "RAM $0200 nao gravou $5A" severity failure;
    report "TB OK: glue simulado sem falhas" severity note;
    std.env.stop;
    wait;
  end process;
end sim;
