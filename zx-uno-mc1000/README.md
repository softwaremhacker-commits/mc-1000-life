# ZX-Uno MC 1000

Core para o **ZX-Uno** (placa oficial v4, Xilinx Spartan-6
XC6SLX9-2TQG144C) rodar o **CCE MC-1000**, quinto projeto do
conjunto **MC 1000 Life**, de Marcelo Coelho Silva.

## O que o core implementa

- Z80A a 3,579545 MHz (clock fracionário a partir dos 50 MHz da placa)
- Vídeo MC6847: texto 32×16, semigráfico e modos gráficos
  CG/RG (GR, GR6, HGR, HGR2 da ROM A), saída RGB/VGA pelo conector
  Molex de 9 pinos e composto NTSC pelo AD724 da placa
- VRAM de 6 KiB em BRAM dual-port, janela em `$8000–$97FF`
  comutada pelo bit 0 da porta `$80`
- RAM interna de 16 KiB na SRAM da placa (genérico `EXPAND48`
  libera até `$BFFF`, como expansão de 48 KiB)
- **ROM A embutida** em BRAM (`src/rom_a.vhd`, gerada das imagens
  vigentes `mc1000.ic17` + `mc1000.ic12` por
  `tools/gera_rom_a.py`), sobreposta em `$0000` no boot como no
  hardware
- AY-3-8910 próprio (`src/ay8910.vhd`): som de 3 canais +
  ruído + envelope, matriz de teclado/joystick e cassete
  (MIC/EAR), áudio por sigma-delta de 1 bit nos dois canais
- Teclado PS/2 mapeado para a matriz 8×6 do MC-1000
  (`src/ps2_keyboard.vhd`), setas como joystick 1, F12 = reset
  frio, F11 = reset (ver limites)
- Joystick DB9 (norma Atari) em paralelo à linha 1 da matriz
  (I/Q/Y/1/9), como no MC-1000
- Fita pela entrada EAR da placa (`LOAD`/`TLOAD`); o MIC sai
  misturado em nível baixo na saída de áudio para gravar
  (`SAVE`/`TSAVE`)
- IRQ periódica de ~367 Hz, como o NE555 do MC-1000
- Opção PL48 parcial (genérico `PL48`): 48 KiB e paginação da
  ROM B pela porta `$0A` a partir da SRAM — **sem** loader da
  ROM B, sem CH376/SD, sem RS-232/Centronics/PS/2 da PL48 nesta
  versão (ver limites)

## Componentes e licenças

O glue (top-level, núcleo, AY, teclado PS/2, ROM embutida,
testbench e ferramentas) é código próprio deste projeto.

Componentes externos são **caixas-pretas baixadas na compilação**
por `tools/busca_componentes.sh` para `src/vendor/` — não são
redistribuídos neste repositório:

| Componente | Origem | Licença |
|---|---|---|
| T80se (CPU Z80) | Daniel Wallner, correções MikeJ/Sorgelig — github.com/mist-devel/T80 | BSD (cabeçalhos dos arquivos) |
| mc6847 + CharRom (vídeo) | David Banks (hoglet67), AtomGodilVideo — github.com/hoglet67/AtomGodilVideo | Apache-2.0 |

Referências de placa e formato: projeto ZX-Uno
(github.com/zxdos/zxuno, CC BY-SA fora os cores; equipe Superfo,
AVillena, McLeod, Quest, Hark0 — zxuno.com). A pinagem do UCF
segue a dos cores existentes do ZX-Uno. Os cores de MSX1
(Fabio Belavenuto, GPL-3.0) e o TRS-80 do ZX-Uno serviram de
referência de estrutura; nenhum código deles foi copiado — o
TRS-80 do ZX-Uno é da linha Z80 e não usa MC6847, e o MC6847
aberto reaproveitável é o do AtomGodilVideo, acima.

## Como compilar

1. `tools/busca_componentes.sh` — baixa T80 e MC6847/CharRom.
2. Xilinx ISE 14.7: `xtclsh tools/sintetiza.tcl` gera o
   bitstream para o XC6SLX9-2TQG144.
3. Converta o `.bit` para `.zx1` com a ferramenta `bit2bin` do
   projeto ZX-Uno e instale pela BIOS (F2 → Upgrade) a partir
   do SD, num slot livre. Detalhes no manual de instalação.

Sem o ISE no ambiente de desenvolvimento, o glue foi validado
por simulação GHDL com stubs de CPU/vídeo (`sim/`):
`ghdl -a --std=08 src/*.vhd sim/*.vhd` e
`ghdl -r --std=08 tb_mc1000_core` — escrita/leitura de RAM,
VRAM, AY/matriz e clocks conferidos. **O `.bit`/`.zx1` ainda
não foi gerado nem testado em placa**; falta rodar o ISE 14.7
(Windows/Linux antigo) e o teste no ZX-Uno real.

## Limites declarados desta versão

- Sem bitstream publicado ainda (acima).
- `inv` do MC6847 aproximado pelo bit 7 do byte corrente da
  VRAM; o correto é o bit 7 sincronizado com o caractere —
  conferir na bancada se o vídeo inverso sair deslocado.
- Fonte de caracteres é a CharRom do AtomGodilVideo (padrão
  MC6847), não uma cópia medida da fonte do MC-1000.
- F11 (quente) reinicia a CPU sem overlay; não salta para
  `$C003` preservando o programa, porque o T80 não expõe
  forçar PC. O `EXIT` do BASIC continua valendo por software.
- PL48 parcial: só RAM/paginação; ROM B não é carregada, e
  CH376/SD, RS-232, Centronics e a PS/2 bit a bit da PL48 não
  estão implementados. O SD da placa serve à BIOS do ZX-Uno.
- Sem cartão de 80 colunas (MC6845): `COLUMN` usa o payload de
  fita, como na ROM A sem o cartão.
- Temporização de vídeo do mc6847 com `clk_ena` de 25 MHz
  (50/2) a confirmar na bancada (VGA 31 kHz e composto NTSC).

Manuais: `manuais/manual-instalacao-zxuno-mc1000.md` e
`manuais/manual-utilizacao-zxuno-mc1000.md`.
