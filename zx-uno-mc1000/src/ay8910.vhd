-- AY-3-8910 (som + portas de E/S) -- implementacao propria do projeto
-- MC 1000 Life, escrita para o core ZX-Uno MC 1000 a partir do
-- comportamento documentado do chip e do modelo do EMU1000.
-- Registradores 0-13: som. 14: porta A (saida: linhas do teclado
-- em nivel baixo + bit7 = MIC do cassete). 15: porta B (entrada:
-- colunas do teclado, shift, ctrl e EAR, fornecidos pelo glue).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ay8910 is
  port (
    clk      : in  std_logic;
    ce       : in  std_logic;   -- clock enable do AY (CPU/2)
    reset    : in  std_logic;
    -- barramento (decodificado pelo glue: $20 seleciona, $60 escreve,
    -- $40 le)
    sel_wr   : in  std_logic;   -- pulso: carrega registrador selecionado
    data_wr  : in  std_logic;   -- pulso: escreve no registrador
    di       : in  std_logic_vector(7 downto 0);
    do       : out std_logic_vector(7 downto 0);
    -- portas de E/S
    ioa_out  : out std_logic_vector(7 downto 0);
    iob_in   : in  std_logic_vector(7 downto 0);
    -- audio: soma dos 3 canais, 0..765
    audio    : out std_logic_vector(9 downto 0)
  );
end ay8910;

architecture rtl of ay8910 is
  type regfile is array (0 to 15) of std_logic_vector(7 downto 0);
  signal regs : regfile := (others => (others => '0'));
  signal sel  : std_logic_vector(3 downto 0) := (others => '0');

  type cnt3 is array (0 to 2) of unsigned(15 downto 0);
  signal tone_cnt : cnt3 := (others => (others => '0'));
  signal tone_out : std_logic_vector(2 downto 0) := (others => '0');
  signal noise_cnt : unsigned(9 downto 0) := (others => '0');
  signal lfsr : std_logic_vector(16 downto 0) := (0 => '1', others => '0');
  signal noise_out : std_logic := '0';
  signal env_cnt : unsigned(23 downto 0) := (others => '0');
  signal env_step : unsigned(3 downto 0) := (others => '0');
  signal env_hold : std_logic := '1';
  signal env_level : std_logic_vector(3 downto 0) := (others => '0');

  function vol_table(l : std_logic_vector(3 downto 0)) return integer is
  begin
    case l is
      when x"0" => return 0;   when x"1" => return 2;
      when x"2" => return 3;   when x"3" => return 4;
      when x"4" => return 6;   when x"5" => return 8;
      when x"6" => return 11;  when x"7" => return 16;
      when x"8" => return 23;  when x"9" => return 33;
      when x"A" => return 46;  when x"B" => return 66;
      when x"C" => return 93;  when x"D" => return 132;
      when x"E" => return 187; when others => return 255;
    end case;
  end function;
begin
  ioa_out <= regs(14);
  do <= iob_in when sel = x"F" else regs(to_integer(unsigned(sel)));

  process (clk)
    variable period : unsigned(15 downto 0);
    variable sum : integer;
    variable lvl : std_logic_vector(3 downto 0);
    variable shape : std_logic_vector(3 downto 0);
  begin
    if rising_edge(clk) then
      if reset = '1' then
        regs <= (others => (others => '0'));
        regs(7) <= x"FF";
        sel <= (others => '0');
        env_hold <= '1';
        env_level <= (others => '0');
      else
        if sel_wr = '1' then
          sel <= di(3 downto 0);
        end if;
        if data_wr = '1' then
          case sel is
            when x"1" | x"3" | x"5" | x"D" =>
              regs(to_integer(unsigned(sel))) <= "0000" & di(3 downto 0);
            when x"6" | x"8" | x"9" | x"A" =>
              regs(to_integer(unsigned(sel))) <= "000" & di(4 downto 0);
            when others =>
              regs(to_integer(unsigned(sel))) <= di;
          end case;
          if sel = x"D" then
            env_step <= (others => '0');
            env_hold <= '0';
            env_cnt <= (others => '0');
            if di(2) = '1' then env_level <= x"0";
            else env_level <= x"F"; end if;
          end if;
        end if;

        if ce = '1' then
          -- tons: periodo em ciclos do AY/16, como no chip
          for ch in 0 to 2 loop
            period := unsigned(regs(ch*2+1)(3 downto 0)) &
                      unsigned(regs(ch*2)) & "0000";
            if period = 0 then period := to_unsigned(16, 16); end if;
            if tone_cnt(ch) >= period - 1 then
              tone_cnt(ch) <= (others => '0');
              tone_out(ch) <= not tone_out(ch);
            else
              tone_cnt(ch) <= tone_cnt(ch) + 1;
            end if;
          end loop;
          -- ruido
          if noise_cnt >= (unsigned(regs(6)(4 downto 0)) & "0000") then
            noise_cnt <= (others => '0');
            lfsr <= (lfsr(0) xor lfsr(3)) & lfsr(16 downto 1);
            noise_out <= lfsr(0);
          else
            noise_cnt <= noise_cnt + 1;
          end if;
          -- envelope: periodo em ciclos do AY/256
          if env_cnt >= (unsigned(regs(12)) & unsigned(regs(11)) & x"00") then
            env_cnt <= (others => '0');
            if env_hold = '0' then
              shape := regs(13)(3 downto 0);
              if env_step = 15 then
                if shape(3) = '0' then
                  env_level <= x"0"; env_hold <= '1';
                elsif shape(0) = '1' then
                  if shape(1) = '1' then
                    if shape(2) = '1' then env_level <= x"0";
                    else env_level <= x"F"; end if;
                  else
                    if shape(2) = '1' then env_level <= x"F";
                    else env_level <= x"0"; end if;
                  end if;
                  env_hold <= '1';
                else
                  env_step <= (others => '0');
                  if shape(1) = '1' then
                    regs(13)(2) <= not regs(13)(2);
                  end if;
                end if;
              else
                env_step <= env_step + 1;
                if regs(13)(2) = '1' then
                  env_level <= std_logic_vector(env_step + 1);
                else
                  env_level <= std_logic_vector(14 - env_step);
                end if;
              end if;
            end if;
          else
            env_cnt <= env_cnt + 1;
          end if;
        end if;
      end if;

      -- mistura
      sum := 0;
      for ch in 0 to 2 loop
        if regs(8+ch)(4) = '1' then lvl := env_level;
        else lvl := regs(8+ch)(3 downto 0); end if;
        if (regs(7)(ch) = '1' or tone_out(ch) = '1') and
           (regs(7)(ch+3) = '1' or noise_out = '1') then
          sum := sum + vol_table(lvl);
        end if;
      end loop;
      audio <= std_logic_vector(to_unsigned(sum, 10));
    end if;
  end process;
end rtl;
