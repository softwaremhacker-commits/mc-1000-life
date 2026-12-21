# PL48 — relatório de hardware (rev C)

Placa única de expansão para o CCE MC-1000: RAM 48 KiB (16 KiB internos +
32 KiB externos), ROM MC-1000B paginada de 64 KiB (4 bancos de 16 KiB) em
flash SST39SF040 PLCC-32 em soquete, módulo CH376S pronto com USB-A e slot
SD em header 2×8, RS-232 (UART 16C550 DIP-40 em soquete + 2× MAX232, DB9
macho DTE), Centronics (DB25 fêmea) e PS/2 (mini-DIN6 genérico). Sem
jumper: conectada, a placa é sempre 48 KiB com a ROM B; para 16 KiB com a
ROM A interna, retira-se a expansão com o micro desligado. ~ROMCS fixo em
+5V, DSB64 desligado (pull-down 10 kΩ), /INT do conector não ligado
(polling em tudo).

Preparado por Marcelo Coelho Silva.

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `pl48.kicad_pro/.kicad_sch/.kicad_pcb` | Projeto KiCad 7.0.11 (esquemático A0 por labels globais; símbolos customizados em `pl48.kicad_sym`, footprint mini-DIN6 em `pl48.pretty/`) |
| `pl48-schematic.pdf` / `.svg` | Esquemático exportado |
| `gerbers/` | Gerbers RS-274X + drill Excellon |
| `bom.csv` | BOM agrupada por valor/footprint |
| `bom-compra.csv` | Lista de compra com loja, link e custo estimado p/ 1/5/10 conjuntos |
| `pick-place.csv` | Posições (origem no canto superior esquerdo, mm) |
| `pl48-board.svg` / `.png` | Renderização da placa |
| `erc-report.txt`, `drc-report.txt`, `routing-report.txt` | Verificações |
| `pl48-rom-b.bin` | Imagem da ROM B (65.536 bytes) p/ gravar nos primeiros 64 KiB da flash |
| `tools/` | Geradores: `circuit.py` (netlist única), `gen_sch.py`, `gen_pcb.py`, `make_outputs.py`, `finish.py` |
| `hardware.md`, `software.md`, `manual-montagem.md` | Documentação |

Placa: **140 × 105 mm, 2 camadas**, furos M3 nos cantos, plano GND nas
duas faces. DB25 e DB9 na borda norte, PS/2 na borda leste, módulo CH376S
em header na borda leste (corpo do módulo para fora da placa, USB-A e slot
SD acessíveis pela lateral), conector de expansão de 50 vias na borda sul.
Regras: trilha 0,18 mm, clearance 0,13 mm, via 0,5/0,25 mm, alimentação
0,40 mm.

## 1. Mapa de portas de E/S ($08–$0F)

Decodificação: U17 74HC688 compara A7–A3 = `00001` (bloco $08–$0F) com
enable /IORQ → /IOSEL; U18 74HC138 seleciona por A2–A0: /Y3=$0B, /Y4=$0C,
/Y5=$0D, /Y6=$0E, /Y7=$0F. $08/$09 CH376S e $0A banco têm comparadores
próprios (U10/U14). Só bits A3–A0 acendem (anti-alias).

| Porta | Escrita | Leitura |
|---|---|---|
| $08/$09 | Módulo CH376S dados/comando (via 74LVC245/125) | idem |
| $0A | Banco da ROM D1D0 | — (não ler) |
| $0B PS/2 | D0=1 puxa DATA p/ baixo, D1=1 puxa CLK (latch U23, Q1/Q2 2N7002 open-drain) | D0=DATA, D1=CLK, D2–D7=0 (U28) |
| $0C Centronics | Latch U24 → 47 Ω → DB25 pinos 2–9 | Status (U27): D7=BUSY, D6=/ACK, D5=PE, D4=SELECT, D3=/ERROR, D2=UART_INT, D1=D0=0 |
| $0D Centronics controle | Latch U25 + U26: D0=/STROBE, D1=/AUTOFD, D2=/INIT, D3=/SELECTIN (bit=1 afirma), via 47 Ω. Reset ⇒ inativos | Mesmo status de $0C |
| $0E UART índice | D2–D0 = registrador do 16C550 (latch U29, reset ⇒ 0) | D2–D0 = índice, D7 = UART_INT (U28) |
| $0F UART registrador | 16C550: A2–A0 do latch, /CS2=/Y7, /WR1, /RD1 (WR2/RD2=GND, CS0=CS1=+5V, /ADS=GND) | idem |

INTRPT do UART não vai ao /INT do conector: polling via D2 de $0C/$0D ou
D7 de $0E, com pull-down 10 kΩ. OUT1/OUT2/DDIS//TXRDY//RXRDY não ligados.
BAUDOUT ligado a RCLK. MR = ¬/RESET.

## 2. Componentes e escolhas

- **UART 16C550 DIP-40** (TL16C550CN ou PC16550D, pinagem idêntica) em
  soquete: D0–D7 pinos 1–8, RCLK 9, SIN 10, SOUT 11, CS0/CS1 12/13,
  /CS2 14, BAUDOUT 15, XIN/XOUT 16/17, /WR1 18, WR2 19, GND 20, /RD1 21,
  RD2 22, DDIS 23, /TXRDY 24, /ADS 25, A2/A1/A0 26/27/28, /RXRDY 29,
  INTRPT 30, /OUT2 31, /RTS 32, /DTR 33, /OUT1 34, MR 35, /CTS 36,
  /DSR 37, /DCD 38, /RI 39, VCC 40. Cristal SMD 5032 de **11,0592 MHz**
  (CL 15–20 pF) + 22 pF ×2: baud = 11059200/(16×divisor), todos os bauds
  padrão exatos (115200 → divisor 6; 9600 → 72). XIN máximo do
  TL16C550C é 16 MHz a 5 V e o do PC16550D, 24 MHz.
- **SRAM 62256 DIP-28 largo (600 mil)** em soquete, ≤100 ns, pinagem
  JEDEC (1 A14, 14 GND, 20 /CE, 22 /OE, 27 /WE, 28 VCC). Não montar a
  variante skinny de 300 mil nem a CY62256 (nomes de endereço permutados).
- **Flash SST39SF040 PLCC-32** (-55 ou -70) em soquete THT: A0–A13 da
  CPU, A14=BANKSEL0, A15=BANKSEL1, A16=A17=A18=GND (usa os primeiros
  64 KiB dos 512 KiB), /CE do decodificador, /OE=GND, /WE=+5V (só
  leitura; escrita inibida por hardware). Pinagem PLCC: 1 A18, 2 A16,
  3 A15, 4 A12, 5 A7, 6 A6, 7 A5, 8 A4, 9 A3, 10 A2, 11 A1, 12 A0,
  13 DQ0, 14 DQ1, 15 DQ2, 16 GND, 17 DQ3, 18 DQ4, 19 DQ5, 20 DQ6,
  21 DQ7, 22 /CE, 23 A10, 24 /OE, 25 A11, 26 A9, 27 A8, 28 A13,
  29 A14, 30 A17, 31 /WE, 32 VCC. Gravar `pl48-rom-b.bin` no início da
  flash antes de encaixar.
- **Módulo CH376S pronto** (USB-A + slot SD) em header fêmea 2×8:
  ímpares D0–D7; pares 2 GND, 4 GND, 6 +5V, 8 /INT, 10 A0, 12 /CS,
  14 /RD, 16 /WR. O módulo tem de expor a interface paralela completa e
  estar com o jumper de modo (P_S) em paralelo (TXD=GND na energização).
  Variantes só-USB sem slot SD e módulos só-UART/SPI de fileira única não
  servem. O chip do módulo pode estar a 3,3 V (regulador onboard) ou a
  5 V conforme o jumper de tensão: o barramento de dados passa pelo
  **74LVC245** (U33, VCC=3,3 V, DIR=/RD, /OE=/PCS, entradas tolerantes a
  5 V) e os controles /CS//RD//WR/A0 pelo **74LVC125** (U12, VCC=3,3 V),
  de modo que os níveis fecham nos dois casos. /INT com pull-up de
  4,7 kΩ para 3,3 V. O AMS1117-3.3 (U13) alimenta U12/U33.
- **Lógica 74HC em SOIC** (14/16 estreito, 20 wide), pinagem idêntica à
  dos DIP. Dois MAX232 genéricos SOIC-16 (4× 1 µF cada): TXD/RXD/RTS/CTS
  e DTR/DSR/DCD; RI por divisor 100 kΩ/47 kΩ + clamp BAV99 + Q3.
- **DB9 macho DTE**: 1 DCD, 2 RXD, 3 TXD, 4 DTR, 5 GND, 6 DSR, 7 RTS,
  8 CTS, 9 RI. **DB25 fêmea**: 1 /STROBE, 2–9 D0–D7, 10 /ACK, 11 BUSY,
  12 PE, 13 SELECT, 14 /AUTOFD, 15 /ERROR, 16 /INIT, 17 /SELECTIN,
  18–25 GND; série 47 Ω, pull-ups 4,7 kΩ no status.
- **PS/2**: mini-DIN6 genérico through-hole: 1 DATA, 3 GND, 4 +5V,
  5 CLK, blindagem ao GND; pull-ups 4,7 kΩ, clamps BAV99, bulk 10 µF,
  polyfuse F2 500 mA no +5V do teclado.
- **Conector de expansão**: modelado como pin socket 2×25 horizontal de
  2,54 mm, pino 1 marcado. O conector real é o edge fêmea estreito de
  50 vias serrado — a mecânica tem de ser conferida (§5).

## 3. Alimentação

Polyfuse principal F1 750 mA hold; F2 500 mA hold no PS/2. Bulk 100 µF
na entrada, 100 nF por CI, 10 µF no PS/2. Consumo típico estimado
130–230 mA com teclado, pico ≈375 mA. Meta: ≥4,75 V depois do F1 (TP5).

## 4. Roteamento e verificações

Posicionamento manual por blocos em 140 × 105 mm; roteamento com
Freerouting (clearance 0,13 mm, trilha 0,18 mm, via 0,5/0,25 mm,
alimentação 0,40 mm, GND em planos nas duas faces). Estado final e
contagens em `routing-report.txt` e `drc-report.txt`; ERC equivalente
(netlist do esquemático × `circuit.py`, tipos de pino) em
`erc-report.txt`.

Reprodução: `tools/gen_sch.py` gera o esquemático; `tools/gen_pcb.py`
gera posicionamento e DSN; Freerouting roteia o DSN para SES;
`PL48_SKIP_ROUTE=1 PL48_ROUTE_GND=1 python3 tools/gen_pcb.py` importa o
SES; `tools/finish.py` preenche planos, roda DRC e exporta
Gerbers/drill/render; `tools/make_outputs.py` regenera BOM, pick-place e
o relatório ERC.

## 5. Conferências antes de fabricar

1. **Conector de expansão 50 vias**: passo real do edge do MC-1000,
   fileira de cima, pino 1, altura/profundidade do fêmea serrado,
   entalhe 3/48. O footprint 2×25 é um modelo.
2. **Mini-DIN6 genérico**: medir o exemplar comprado (posições dos
   pinos, abas de blindagem, numeração) contra o footprint; imprimir
   1:1 e conferir o encaixe.
3. **DB25/DB9 90°**: modelo comprado × footprint `EdgePinOffset9.40mm`
   (offset da face; sem pads de parafuso, fixação pelos pinos).
4. **Módulo CH376S**: variante com slot SD e header paralelo completo,
   jumper P_S em paralelo, tensão do chip (3,3 V ou 5 V) e orientação
   do pino 1 do header; corpo do módulo para fora da borda leste.
5. **Alturas**: soquetes DIP-40/DIP-28/PLCC-32, módulo CH376S e
   conectores × caixa do micro e cabos.
6. **Cristal**: CL do exemplar × 22 pF montados; ajustar se preciso.
7. **Fonte do MC-1000**: +5V no conector e no TP5 com cartão escrevendo,
   teclado PS/2 e serial ativa.
