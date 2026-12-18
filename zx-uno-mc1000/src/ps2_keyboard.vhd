-- Teclado PS/2 -> matriz do MC-1000 (8 linhas x 6 colunas).
-- Implementacao propria do projeto MC 1000 Life.
-- Matriz (coluna: caracteres das linhas 0-7):
--   col0 @ABCDEFG  col1 HIJKLMNO  col2 PQRSTUVW
--   col3 XYZ[\]^_  col4 01234567  col5 89:;,-./
-- ([ = ENTER, \ = espaco, ] = DEL no MC-1000)
-- Shift e Ctrl sao sinais separados, como no hardware.
-- F12 pede reset frio; F11 pede reset quente (EXIT).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ps2_keyboard is
  port (
    clk       : in  std_logic;
    reset     : in  std_logic;
    ps2_clk   : in  std_logic;
    ps2_data  : in  std_logic;
    -- matriz: keys(linha)(coluna), 1 = pressionada
    keys      : out std_logic_vector(47 downto 0);
    key_shift : out std_logic;
    key_ctrl  : out std_logic;
    req_reset : out std_logic;  -- pulso F12
    req_warm  : out std_logic   -- pulso F11
  );
end ps2_keyboard;

architecture rtl of ps2_keyboard is
  signal clk_sync : std_logic_vector(2 downto 0) := (others => '1');
  signal data_sync : std_logic_vector(1 downto 0) := (others => '1');
  signal bit_cnt : integer range 0 to 10 := 0;
  signal shift_reg : std_logic_vector(10 downto 0) := (others => '0');
  signal break_code : std_logic := '0';
  signal extended : std_logic := '0';
  signal keys_r : std_logic_vector(47 downto 0) := (others => '0');

  -- scancode (conjunto 2) -> posicao na matriz (linha*6+coluna), -1 = fora
  function map_key(code : std_logic_vector(7 downto 0)) return integer is
  begin
    case code is
      -- letras
      when x"1C" => return 1*6+0;  -- A
      when x"32" => return 2*6+0;  -- B
      when x"21" => return 3*6+0;  -- C
      when x"23" => return 4*6+0;  -- D
      when x"24" => return 5*6+0;  -- E
      when x"2B" => return 6*6+0;  -- F
      when x"34" => return 7*6+0;  -- G
      when x"33" => return 0*6+1;  -- H
      when x"43" => return 1*6+1;  -- I
      when x"3B" => return 2*6+1;  -- J
      when x"42" => return 3*6+1;  -- K
      when x"4B" => return 4*6+1;  -- L
      when x"3A" => return 5*6+1;  -- M
      when x"31" => return 6*6+1;  -- N
      when x"44" => return 7*6+1;  -- O
      when x"4D" => return 0*6+2;  -- P
      when x"15" => return 1*6+2;  -- Q
      when x"2D" => return 2*6+2;  -- R
      when x"1B" => return 3*6+2;  -- S
      when x"2C" => return 4*6+2;  -- T
      when x"3C" => return 5*6+2;  -- U
      when x"2A" => return 6*6+2;  -- V
      when x"1D" => return 7*6+2;  -- W
      when x"22" => return 0*6+3;  -- X
      when x"35" => return 1*6+3;  -- Y
      when x"1A" => return 2*6+3;  -- Z
      -- digitos
      when x"45" => return 0*6+4;  -- 0
      when x"16" => return 1*6+4;  -- 1
      when x"1E" => return 2*6+4;  -- 2
      when x"26" => return 3*6+4;  -- 3
      when x"25" => return 4*6+4;  -- 4
      when x"2E" => return 5*6+4;  -- 5
      when x"36" => return 6*6+4;  -- 6
      when x"3D" => return 7*6+4;  -- 7
      when x"3E" => return 0*6+5;  -- 8
      when x"46" => return 1*6+5;  -- 9
      -- pontuacao e especiais
      when x"4C" => return 3*6+5;  -- ; (shift = :)
      when x"41" => return 4*6+5;  -- ,
      when x"4E" => return 5*6+5;  -- -
      when x"49" => return 6*6+5;  -- .
      when x"4A" => return 7*6+5;  -- /
      when x"54" => return 3*6+3;  -- [ (ENTER no MC-1000 usa a tecla ENTER)
      when x"5B" => return 5*6+3;  -- ]
      when x"5D" => return 4*6+3;  -- \ (espaco)
      when x"29" => return 4*6+3;  -- espaco -> \
      when x"5A" => return 3*6+3;  -- ENTER -> [
      when x"66" => return 5*6+3;  -- backspace -> ]
      when x"0E" => return 0*6+0;  -- ` -> @ (shift da o acento grave)
      when x"55" => return 5*6+5;  -- = e shift+- no MC-1000
      when x"52" => return 3*6+5;  -- ' -> ; com shift (:) aprox.
      when others => return -1;
    end case;
  end function;
begin
  keys <= keys_r;

  process (clk)
    variable code : std_logic_vector(7 downto 0);
    variable pos : integer;
  begin
    if rising_edge(clk) then
      req_reset <= '0';
      req_warm <= '0';
      clk_sync <= clk_sync(1 downto 0) & ps2_clk;
      data_sync <= data_sync(0) & ps2_data;
      if reset = '1' then
        bit_cnt <= 0;
        break_code <= '0';
        extended <= '0';
        keys_r <= (others => '0');
        key_shift <= '0';
        key_ctrl <= '0';
      elsif clk_sync(2 downto 1) = "10" then  -- borda de descida
        shift_reg <= data_sync(1) & shift_reg(10 downto 1);
        if bit_cnt = 10 then
          bit_cnt <= 0;
          code := shift_reg(8 downto 1);
          -- start=0 em shift_reg(0) apos o deslocamento final nao e
          -- conferido; paridade idem (teclados reais sao estaveis)
          if code = x"F0" then
            break_code <= '1';
          elsif code = x"E0" then
            extended <= '1';
          else
            if extended = '0' then
              case code is
                when x"12" | x"59" =>  -- shift esquerdo/direito
                  key_shift <= not break_code;
                when x"14" =>          -- ctrl esquerdo
                  key_ctrl <= not break_code;
                when x"07" =>          -- F12
                  if break_code = '0' then req_reset <= '1'; end if;
                when x"78" =>          -- F11
                  if break_code = '0' then req_warm <= '1'; end if;
                when others =>
                  pos := map_key(code);
                  if pos >= 0 then
                    keys_r(pos) <= not break_code;
                  end if;
              end case;
            else
              -- setas do teclado numerico/estendido -> joystick 1
              -- (linhas da matriz: cima=I, baixo=Q, esq=Y, dir=1)
              case code is
                when x"75" => keys_r(1*6+1) <= not break_code; -- cima=I
                when x"72" => keys_r(1*6+2) <= not break_code; -- baixo=Q
                when x"6B" => keys_r(1*6+3) <= not break_code; -- esq=Y
                when x"74" => keys_r(1*6+4) <= not break_code; -- dir=1
                when x"14" => key_ctrl <= not break_code;      -- ctrl dir
                when others => null;
              end case;
            end if;
            break_code <= '0';
            extended <= '0';
          end if;
        else
          bit_cnt <= bit_cnt + 1;
        end if;
      end if;
    end if;
  end process;
end rtl;
