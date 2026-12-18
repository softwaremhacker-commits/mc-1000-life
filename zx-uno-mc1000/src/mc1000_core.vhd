-- Nucleo MC-1000 para o ZX-Uno -- glue proprio do projeto MC 1000 Life.
--
-- Maquina: Z80A a 3,579545 MHz, MC6847 com 6 KiB de VRAM em
-- $8000-$97FF, AY-3-8910 (som + matriz de teclado/joystick +
-- cassete), IRQ periodica de ~367 Hz (NE555), RAM interna de
-- 16 KiB (48 KiB com o generico EXPAND48), ROM A de 16 KiB em
-- $C000-$FFFF embutida em BRAM, sobreposta em $0000 no boot ate o
-- primeiro acesso a $C000+.
--
-- Componentes externos (caixas-pretas, ver README/licencas):
--   T80se   -- CPU Z80 (Daniel Wallner / MikeJ / Sorgelig, BSD)
--   mc6847  -- video (David Banks/hoglet67, Apache-2.0) + CharRom
-- Componentes proprios: ay8910, ps2_keyboard, rom_a.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mc1000_core is
  generic (
    EXPAND48 : boolean := false;  -- true: RAM ate $BFFF (como expansao)
    PL48     : boolean := false   -- true: portas da PL48 (parcial, ver README)
  );
  port (
    clk50     : in  std_logic;
    reset     : in  std_logic;    -- frio, ativo alto
    warm      : in  std_logic;    -- pulso: EXIT ($C003)
    -- SRAM externa (RAM da CPU)
    sram_addr : out std_logic_vector(18 downto 0);
    sram_data : inout std_logic_vector(7 downto 0);
    sram_we_n : out std_logic;
    -- teclado PS/2
    ps2_clk   : in  std_logic;
    ps2_data  : in  std_logic;
    -- joystick DB9 (ativo baixo)
    joy_up    : in  std_logic;
    joy_down  : in  std_logic;
    joy_left  : in  std_logic;
    joy_right : in  std_logic;
    joy_fire  : in  std_logic;
    joy_fire2 : in  std_logic;
    -- cassete
    ear       : in  std_logic;    -- entrada de audio (fita)
    mic       : out std_logic;    -- saida MIC (bit7 do reg 14 do AY)
    -- video RGB 3:3:3 + syncs (VGA 31 kHz do mc6847)
    vga_r     : out std_logic_vector(2 downto 0);
    vga_g     : out std_logic_vector(2 downto 0);
    vga_b     : out std_logic_vector(2 downto 0);
    vga_hsync : out std_logic;
    vga_vsync : out std_logic;
    -- audio PWM (sigma-delta de 1 bit, mono nos dois canais)
    audio_l   : out std_logic;
    audio_r   : out std_logic;
    -- SD (reservado: instalacao do core pela BIOS; PL48 parcial)
    sd_cs_n   : out std_logic;
    sd_clk    : out std_logic;
    sd_mosi   : out std_logic;
    sd_miso   : in  std_logic
  );
end mc1000_core;

architecture rtl of mc1000_core is
  component T80se is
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
  end component;

  component mc6847 is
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
  end component;

  component CharRom is
    port (
      clk : in std_logic;
      addr : in std_logic_vector(10 downto 0);
      data : out std_logic_vector(7 downto 0));
  end component;

  -- clocks
  signal ce_cpu : std_logic := '0';   -- 3,579545 MHz (fracionario)
  signal ce_ay  : std_logic := '0';   -- CPU/2
  signal ce_vid : std_logic := '0';   -- 25 MHz (50/2)
  signal cpu_phase : std_logic := '0';

  -- CPU
  signal cpu_a : std_logic_vector(15 downto 0);
  signal cpu_di, cpu_do : std_logic_vector(7 downto 0);
  signal mreq_n, iorq_n, rd_n, wr_n, m1_n : std_logic;
  signal int_n : std_logic := '1';
  signal cpu_reset_n : std_logic := '0';
  signal warm_req : std_logic := '0';

  -- memoria
  signal boot_overlay : std_logic := '1';
  signal rom_data : std_logic_vector(7 downto 0);
  signal port80 : std_logic_vector(7 downto 0) := x"01";
  signal bank : std_logic_vector(1 downto 0) := "00";

  type vram_t is array (0 to 8191) of std_logic_vector(7 downto 0);
  signal vram : vram_t;
  signal vram_cpu_q, vram_vid_q : std_logic_vector(7 downto 0);
  signal vid_addr : std_logic_vector(12 downto 0);

  -- AY / teclado
  signal ay_sel_wr, ay_data_wr : std_logic := '0';
  signal ay_do, ay_ioa, ay_iob : std_logic_vector(7 downto 0);
  signal ay_audio : std_logic_vector(9 downto 0);
  signal keys : std_logic_vector(47 downto 0);
  signal key_shift, key_ctrl : std_logic;
  signal req_reset, req_warm : std_logic;

  -- video
  signal vid_r, vid_g, vid_b : std_logic_vector(7 downto 0);
  signal char_a : std_logic_vector(10 downto 0);
  signal char_d : std_logic_vector(7 downto 0);
  signal vblank : std_logic;

  -- decodificacao
  signal mem_rd, mem_wr, io_rd, io_wr : std_logic;
  signal sel_rom, sel_vram, sel_ram : std_logic;
  signal io_port : std_logic_vector(7 downto 0);
begin
  ------------------------------------------------------------------
  -- Geracao de clocks a partir de 50 MHz
  -- CPU: acumulador fracionario 3579545/50000000
  ------------------------------------------------------------------
  process (clk50)
    variable acc : unsigned(25 downto 0) := (others => '0');
    variable vid_div : std_logic := '0';
  begin
    if rising_edge(clk50) then
      acc := acc + 3579545;
      if acc >= 50000000 then
        acc := acc - 50000000;
        ce_cpu <= '1';
        cpu_phase <= not cpu_phase;
        ce_ay <= cpu_phase;      -- metade da CPU
      else
        ce_cpu <= '0';
        ce_ay <= '0';
      end if;
      vid_div := not vid_div;
      ce_vid <= vid_div;
    end if;
  end process;

  ------------------------------------------------------------------
  -- Reset frio/quente e IRQ de ~367 Hz
  ------------------------------------------------------------------
  process (clk50)
    variable rst_cnt : integer range 0 to 500000 := 0;
    variable irq_cnt : integer range 0 to 136239 := 0;  -- 50MHz/367
    variable warm_cnt : integer range 0 to 1000 := 0;
  begin
    if rising_edge(clk50) then
      if reset = '1' or req_reset = '1' then
        rst_cnt := 0;
        cpu_reset_n <= '0';
        boot_overlay <= '1';
        port80 <= x"01";
        bank <= "00";
      elsif rst_cnt < 500000 then
        rst_cnt := rst_cnt + 1;
        cpu_reset_n <= '0';
      else
        cpu_reset_n <= '1';
      end if;

      -- quente: NMI nao existe na ROM; EXIT e salto p/ $C003.
      -- Aqui o pedido apenas reinicia a CPU com overlay desligado
      -- e PC forcado via vetor: nao ha como forcar PC no T80, logo
      -- o quente vira reset com overlay desligado (BASIC volta pelo
      -- cold start). Declarado no README.
      if warm = '1' or req_warm = '1' then
        warm_cnt := 1000;
        boot_overlay <= '0';
      end if;
      if warm_cnt > 0 then
        warm_cnt := warm_cnt - 1;
        cpu_reset_n <= '0';
      end if;

      if cpu_a(15 downto 14) = "11" and mreq_n = '0' then
        boot_overlay <= '0';
      end if;

      -- IRQ periodica: pulso curto, sem acumular
      if irq_cnt = 136239 then
        irq_cnt := 0;
        int_n <= '0';
      else
        irq_cnt := irq_cnt + 1;
        if irq_cnt = 2000 then
          int_n <= '1';
        end if;
      end if;
    end if;
  end process;

  ------------------------------------------------------------------
  -- CPU
  ------------------------------------------------------------------
  cpu : T80se
    generic map (Mode => 0, T2Write => 0, IOWait => 1)
    port map (
      RESET_n => cpu_reset_n, CLK_n => not clk50, CLKEN => ce_cpu,
      WAIT_n => '1', INT_n => int_n, NMI_n => '1', BUSRQ_n => '1',
      M1_n => m1_n, MREQ_n => mreq_n, IORQ_n => iorq_n,
      RD_n => rd_n, WR_n => wr_n, RFSH_n => open,
      HALT_n => open, BUSAK_n => open,
      A => cpu_a, DI => cpu_di, DO => cpu_do);

  mem_rd <= '1' when mreq_n = '0' and rd_n = '0' else '0';
  mem_wr <= '1' when mreq_n = '0' and wr_n = '0' else '0';
  io_rd  <= '1' when iorq_n = '0' and rd_n = '0' and m1_n = '1' else '0';
  io_wr  <= '1' when iorq_n = '0' and wr_n = '0' else '0';
  io_port <= cpu_a(7 downto 0);

  sel_rom <= '1' when cpu_a(15 downto 14) = "11" or
                      (boot_overlay = '1' and cpu_a(15 downto 14) = "00")
             else '0';
  sel_vram <= '1' when cpu_a(15 downto 13) = "100" and
                       port80(0) = '0' and boot_overlay = '0'
              else '0';
  sel_ram <= '1' when sel_rom = '0' and sel_vram = '0' and
                      (cpu_a(15 downto 14) = "00" or EXPAND48 or PL48)
             else '0';

  -- SRAM: RAM da CPU em $00000-$0FFFF; com PL48, bancos da ROM B
  -- (a carregar) em $20000+ (parcial: sem loader, ver README)
  sram_addr <= "000" & cpu_a when sel_ram = '1' else
               "010" & bank & cpu_a(13 downto 0) when
                 (PL48 and sel_rom = '1' and boot_overlay = '0') else
               (others => '0');
  sram_data <= cpu_do when (mem_wr = '1' and sel_ram = '1') else
               (others => 'Z');
  sram_we_n <= '0' when (mem_wr = '1' and sel_ram = '1') else '1';

  rom_inst : entity work.rom_a
    port map (clk => clk50, addr => cpu_a(13 downto 0), data => rom_data);

  -- VRAM dual-port em BRAM (CPU + video)
  process (clk50)
  begin
    if rising_edge(clk50) then
      if mem_wr = '1' and sel_vram = '1' then
        vram(to_integer(unsigned(cpu_a(12 downto 0)))) <= cpu_do;
      end if;
      vram_cpu_q <= vram(to_integer(unsigned(cpu_a(12 downto 0))));
      vram_vid_q <= vram(to_integer(unsigned(vid_addr)));
    end if;
  end process;

  cpu_di <= rom_data when (mem_rd = '1' and sel_rom = '1' and
                           not (PL48 and boot_overlay = '0')) else
            sram_data when (mem_rd = '1' and
                            (sel_ram = '1' or (PL48 and sel_rom = '1'))) else
            vram_cpu_q when (mem_rd = '1' and sel_vram = '1') else
            ay_do when (io_rd = '1' and io_port = x"40") else
            x"FF";  -- demais portas (incl. $04 impressora ausente:
                    -- busy=1) leem $FF, como no hardware sem expansao

  ------------------------------------------------------------------
  -- Portas de E/S
  ------------------------------------------------------------------
  process (clk50)
    variable io_wr_d : std_logic := '0';
  begin
    if rising_edge(clk50) then
      ay_sel_wr <= '0';
      ay_data_wr <= '0';
      -- pulso unico por ciclo de escrita de E/S
      if io_wr = '1' and io_wr_d = '0' then
        case io_port is
          when x"20" => ay_sel_wr <= '1';
          when x"60" => ay_data_wr <= '1';
          when x"80" => port80 <= cpu_do;
          when x"0A" => if PL48 then bank <= cpu_do(1 downto 0); end if;
          when others => null;
        end case;
      end if;
      io_wr_d := io_wr;
    end if;
  end process;

  -- matriz: AY reg14 seleciona linhas (0 = selecionada); reg15 le
  -- colunas (0 = pressionada), shift bit6, ctrl/EAR bit7
  process (keys, ay_ioa, key_shift, key_ctrl, ear,
           joy_up, joy_down, joy_left, joy_right, joy_fire)
    variable cols : std_logic_vector(5 downto 0);
    variable row_keys : std_logic_vector(5 downto 0);
  begin
    cols := (others => '1');
    for row in 0 to 7 loop
      if ay_ioa(row) = '0' then
        row_keys := keys(row*6+5 downto row*6);
        -- joystick 1 em paralelo a linha 1 (I/Q/Y/1/9)
        if row = 1 then
          if joy_up = '0'    then row_keys(1) := '1'; end if;
          if joy_down = '0'  then row_keys(2) := '1'; end if;
          if joy_left = '0'  then row_keys(3) := '1'; end if;
          if joy_right = '0' then row_keys(4) := '1'; end if;
          if joy_fire = '0'  then row_keys(5) := '1'; end if;
        end if;
        cols := cols and not row_keys;
      end if;
    end loop;
    ay_iob <= (not (key_ctrl or not ear)) & (not key_shift) & cols;
  end process;

  ay_inst : entity work.ay8910
    port map (
      clk => clk50, ce => ce_ay, reset => not cpu_reset_n,
      sel_wr => ay_sel_wr, data_wr => ay_data_wr, di => cpu_do,
      do => ay_do, ioa_out => ay_ioa, iob_in => ay_iob,
      audio => ay_audio);
  mic <= ay_ioa(7);

  kb_inst : entity work.ps2_keyboard
    port map (
      clk => clk50, reset => not cpu_reset_n,
      ps2_clk => ps2_clk, ps2_data => ps2_data,
      keys => keys, key_shift => key_shift, key_ctrl => key_ctrl,
      req_reset => req_reset, req_warm => req_warm);

  ------------------------------------------------------------------
  -- Video MC6847: porta $80 bit7 A/G, bit6 A/S, bit5 INT/EXT,
  -- bits4-2 GM, bit1 CSS; INV vem do bit7 do byte da VRAM (o
  -- mc6847 recebe inv por pino; aqui aproximado pelo bit7 do
  -- byte corrente -- declarado no README)
  ------------------------------------------------------------------
  vid_inst : mc6847
    generic map (T1_VARIANT => false, CVBS_NOT_VGA => false)
    port map (
      clk => clk50, clk_ena => ce_vid, reset => not cpu_reset_n,
      da0 => open, videoaddr => vid_addr, dd => vram_vid_q,
      hs_n => open, fs_n => open,
      an_g => port80(7), an_s => port80(6), intn_ext => port80(5),
      gm => port80(4 downto 2), css => port80(1),
      inv => vram_vid_q(7),
      red => vid_r, green => vid_g, blue => vid_b,
      hsync => vga_hsync, vsync => vga_vsync,
      hblank => open, vblank => vblank,
      artifact_en => '0', artifact_set => '0', artifact_phase => '0',
      black_backgnd => '0',
      char_a => char_a, char_d_o => char_d);

  char_inst : CharRom
    port map (clk => clk50, addr => char_a, data => char_d);

  vga_r <= vid_r(7 downto 5);
  vga_g <= vid_g(7 downto 5);
  vga_b <= vid_b(7 downto 5);

  ------------------------------------------------------------------
  -- Audio: sigma-delta de 1 bit; MIC misturado em nivel baixo
  -- para permitir gravar a fita pela saida de audio
  ------------------------------------------------------------------
  process (clk50)
    variable acc : unsigned(10 downto 0) := (others => '0');
    variable level : unsigned(9 downto 0);
  begin
    if rising_edge(clk50) then
      level := unsigned(ay_audio);
      if ay_ioa(7) = '1' then
        level := level + 64;
      end if;
      acc := acc + ('0' & level);
      audio_l <= acc(10);
      audio_r <= acc(10);
      if acc(10) = '1' then
        acc := acc - 1024;
      end if;
    end if;
  end process;

  -- SD nao usado pelo core v1 (a BIOS usa o SD p/ instalar cores)
  sd_cs_n <= '1';
  sd_clk <= '0';
  sd_mosi <= '1';
end rtl;
