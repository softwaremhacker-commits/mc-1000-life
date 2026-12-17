# PL48 — relatório de hardware (rev B, projeto teórico, sem teste físico)

Placa única: RAM 48 KiB, ROM MC-1000B paginada
27C512/W27C512/SST27SF512 em soquete DIP-28, CH376S/microSD, RS-232
(TL16C550C + 2× MAX232, DB9 macho DTE), Centronics (DB25 fêmea) e PS/2
(mini-DIN6). Montagem SMD: lógica 74HC em SOIC, SRAM em TSOP-I-28,
UART em TQFP-48, MAX232 em SOIC, cristais SMD, passivos 0805; o único
CI em soquete é a ROM. Sem jumper,
como decidido: ~ROMCS fixo em +5V, DSB64 desligado (pull-down 10 kΩ),
/INT do conector não ligado (polling em tudo).

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `pl48.kicad_pro/.kicad_sch/.kicad_pcb` | Projeto KiCad 7.0.11 (esquemático A0 por labels globais, símbolos das bibliotecas instaladas; CH376S/DB9/mini-DIN6/BAV99/SRAM-TSOP/UART-TQFP customizados em `pl48.kicad_sym`, footprint mini-DIN6 em `pl48.pretty/`) |
| `pl48-schematic.pdf` / `.svg` | Esquemático exportado |
| `gerbers/` | Gerbers RS-274X (F/B Cu, máscara, pasta, serigrafia, Edge.Cuts) + drill Excellon |
| `bom.csv` | BOM agrupada (51 linhas, 142 itens incl. 4 furos M3) |
| `pick-place.csv` | Posições (origem no canto superior esquerdo da placa, mm) |
| `pl48-board.svg` / `.png`, `pl48-placa.jpg` | Renderização da placa para conferência |
| `erc-report.txt`, `drc-report.txt`, `routing-report.txt` | Verificações (ver §7) |
| `tools/` | Geradores: `circuit.py` (netlist única), `gen_sch.py`, `gen_pcb.py`, `make_outputs.py` |

Placa: **140 × 105 mm, 2 camadas**, furos M3 nos cantos, plano GND nas
duas faces (clearance do plano 0,15 mm, conexão plena aos pads, ilhas
removidas, vias de stitching entre as faces), serigrafia com referência
de cada componente, pino 1 e rótulos dos blocos/portas. DB25, DB9 e
microSD na borda norte, PS/2 na borda leste, conector de expansão
50 vias na borda sul. Regras: trilha 0,18 mm, clearance 0,13 mm, via
0,5/0,25 mm, alimentação 0,40 mm — dentro do padrão econômico das
fabricantes de 2 camadas.

## 1. Mapa de portas de E/S ($08–$0F)

Decodificação: **U17 74HC688** compara A7–A3 = `00001` (bloco
$08–$0F) com enable /IORQ → /IOSEL; **U18 74HC138** seleciona por
A2–A0: /Y3=$0B, /Y4=$0C, /Y5=$0D, /Y6=$0E, /Y7=$0F (/Y0–/Y2 não usados;
$08/$09 CH376S e $0A banco seguem com os comparadores próprios U10/U14).
Só bits A3–A0 acendem, mesmo critério anti-alias do projeto original.

| Porta | Escrita | Leitura |
|---|---|---|
| $08/$09 | CH376S dados/comando (existente) | idem |
| $0A | Banco da ROM D1D0 (existente) | — (não ler) |
| **$0B PS/2** | D0=1 puxa DATA p/ baixo, D1=1 puxa CLK p/ baixo (latch U23 74HC74, reset solta as linhas; Q1/Q2 2N7002 open-drain) | D0 = nível DATA, D1 = nível CLK, D2–D7 = 0 (buffer U28) |
| **$0C Centronics** | Latch de dados U24 74HC374 → resistores série 47 Ω → DB25 pinos 2–9 (D0–D7) | Status (buffer U27): D7=BUSY (1=ocupada), D6=/ACK (nível do pino 10), D5=PE, D4=SELECT, D3=/ERROR (nível do pino 15), D2=UART_INT (1=IRQ pendente no 16550), D1=D0=0 |
| **$0D Centronics controle** | Latch U25 74HC175 + inversores U26: D0=1 afirma /STROBE (pino 1), D1=/AUTOFD (14), D2=/INIT (16), D3=/SELECTIN (17), via 47 Ω. Reset ⇒ todos inativos (alto) | Mesmo status de $0C (OE do U27 = AND dos enables de leitura de $0C/$0D, U21+U22) |
| **$0E UART índice** | D2–D0 = registrador do 16550 (latch U29 74HC175, reset ⇒ índice 0) | D2–D0 = índice atual, D7 = UART_INT, demais 0 (buffer U28) |
| **$0F UART registrador** | Acesso ao TL16C550C: A2–A0 do latch de índice, /CS2=/Y7 (pino 11), /WR1 pino 16, /RD1 pino 19 (WR2/RD2 ao GND, CS0=CS1=+5V, /ADS pino 24 ao GND) | idem |

Clocks dos latches de escrita: borda de subida de `NOT(/Yx OR /WR)`
(U19 74HC32 + U20 74HC04), mesmo arranjo dos latches existentes —
captura na queda de /WR com dado válido. Enables de leitura:
`OR(/Yx,/RD)` (U21). INTRPT do UART (pino 30) **não** vai ao /INT do
conector: polling via D2 de $0C/$0D ou D7 de $0E, com pull-down 10 kΩ.
OUT1/OUT2/TXRDY/RXRDY/DDIS não ligados.

Sequência típica Centronics: escrever dado em $0C, aguardar BUSY=0
(lendo $0C), pulsar D0 de $0D (1 depois 0, ≥0,5 µs), aguardar /ACK.
PS/2: bit-bang open-collector clássico (soltar = escrever 0 no bit;
ler níveis em $0B). UART: escrever índice em $0E, acessar $0F;
registradores padrão 16550 (DLAB etc.), FIFO de 16 bytes.

## 2. Escolhas e justificativas

- **UART TL16C550C em TQFP/LQFP-48** (TL16C550CPTR ou TL16C550CPFBR,
  passo 0,5 mm; pinagem remapeada por sinal, §4). Cristal SMD Micro
  Crystal **CC1V de 1,8432 MHz** (CL=10 pF) + 15 pF ×2 — cristal SMD
  comum de 5032 não desce a essa frequência; o CC1V é a opção SMD que
  preserva o circuito. Divisor 12 = 9600, 1 = 115200. BAUDOUT→RCLK.
  MR = RST_H (¬/RESET, do U4), reset junto com a máquina.
- **SRAM IS62C256AL-45TLI em TSOP-I-28** (11,8×8 mm, passo 0,55 mm,
  pinagem idêntica à do DIP-28). Atenção: SRAM 62256 TSOP de outros
  fabricantes pode ter numeração deslocada — só monte o part number
  indicado ou equivalente com pinagem conferida pino a pino.
- **Lógica 74HC em SOIC** (14/16 pinos estreito; 20 pinos wide
  7,5×12,8 mm): pinagem idêntica à dos DIP. Sufixos: Nexperia **D**,
  TI **D** (14/16) / **DW** (20). O 74HC688D é o menos comum — comprar
  com sobressalente.
- **Dois MAX232 SOIC-16 estreito** (MAX232DR; 4× 1 µF cerâmico cada):
  o primeiro cobre TXD/RXD/RTS/CTS; o segundo, DTR (driver), DSR e
  DCD (receivers). **RI** (DB9 pino 9) entra por divisor 100 kΩ/47 kΩ
  + clamp BAV99 + inversor Q3 2N7002 → /RI do UART (pull-up 10 kΩ).
  T2 do segundo MAX232 livre (entrada ao GND).
- **DB9 macho DTE**: 1 DCD, 2 RXD, 3 TXD, 4 DTR, 5 GND, 6 DSR,
  7 RTS, 8 CTS, 9 RI.
- **DB25 fêmea Centronics** pinagem PC: 1 /STROBE, 2–9 D0–D7,
  10 /ACK, 11 BUSY, 12 PE, 13 SELECT, 14 /AUTOFD, 15 /ERROR,
  16 /INIT, 17 /SELECTIN, 18–25 GND. Série 47 Ω em dados e
  controles (limita corrente/ringing em cabo longo); pull-ups
  4,7 kΩ nas 5 entradas de status (ACK/ERROR são open-collector em
  muitas impressoras).
- **PS/2**: mini-DIN6 fêmea de placa (padrão MD-60SM): 1 DATA,
  2 NC, 3 GND, 4 +5V, 5 CLK, 6 NC, blindagem ao GND. Pull-ups
  4,7 kΩ DATA/CLK para o +5V do PS/2, clamps BAV99 para GND/+5V
  (ESD), bulk 10 µF no conector, **polyfuse próprio F2 500 mA hold**
  em série com o +5V do teclado.
- **Lógica toda 74HC comum**, nenhum chip programável. Símbolos
  74HC32/08/30/175 derivados dos 74LS equivalentes da biblioteca
  (mesma pinagem), embutidos no esquemático.
- **Conector de expansão**: modelado como **pin socket 2×25 horizontal
  de 2,54 mm** (footprint da biblioteca), pinagem 1–50 pino 1 marcado na serigrafia. O conector real é o edge
  fêmea estreito de 50 vias serrado — **a mecânica tem de ser
  conferida** (§8): passo, orientação pino 1 × fileiras, altura e o
  entalhe dos pinos 3/48 não estão modelados.
- **microSD**: footprint Hirose DM3AT-SF-PEJM5 da biblioteca
  (push-push); contatos 1–8, detect/blindagem
  ao GND.

### Custos estimados (Brasil, varejo on-line, faixas)

| Item | Faixa R$ |
|---|---:|
| TL16C550C TQFP-48 (cut-tape de distribuidor) | 30–70 |
| 2× MAX232DR SOIC-16 | 8–20 |
| SRAM IS62C256AL-45TLI TSOP-I-28 | 15–35 |
| 74HC SOIC (24 CIs) + 74LVC125 | 35–80 |
| Cristais SMD (12 MHz 5032 + 1,8432 MHz CC1V) | 15–60 |
| DB25 fêmea 90° + DB9 macho 90° + mini-DIN6 + microSD | 20–45 |
| CH376S, AMS1117, passivos 0805, SOTs, polyfuses, LED, soquete ROM | 30–70 |
| Placa 140×105 2 camadas (lote de 5, sem frete/imposto) | 65–150 o lote |

## 3. Alimentação e orçamento de corrente

| Bloco | Típico | Pico/pior caso |
|---|---:|---:|
| RAM+ROM+lógica+SD+cartão | 85–115 mA | ~215 mA |
| UART 16C550 CMOS | 3–8 mA | 15 mA |
| 2× MAX232 (com carga RS-232) | 10–20 mA | 30 mA |
| Lógica 74HC + pull-ups Centronics | 3–8 mA | 15 mA |
| Teclado PS/2 | 30–80 mA | 100 mA (limite usual; F2 corta em ~1 A) |
| **Total** | **≈ 130–230 mA** | **≈ 375 mA** |

Polyfuse principal **F1 de 750 mA hold** (1812, baixa resistência):
o pico de ~375 mA é metade da retenção, sem disparo indevido em caixa
fechada; disparo ~1,5 A ainda protege a placa-mãe.
Meta: ≥4,75 V depois do F1 em operação — medir no TP5. F2 do PS/2:
500 mA hold. Bulk 100 µF na entrada, 100 nF por CI (33×), 10 µF no
PS/2 e no microSD.

## 4. Pinagens de referência rápida

- **U30 TL16C550C TQFP-48**: 2 D5, 3 D6, 4 D7, 5 RCLK, 7 SIN,
  8 SOUT, 9 CS0, 10 CS1, 11 /CS2, 12 BAUDOUT, 14 XIN, 15 XOUT,
  16 /WR1, 17 WR2, 18 VSS, 19 /RD1, 20 RD2, 22 DDIS, 23 /TXRDY,
  24 /ADS, 26 A2, 27 A1, 28 A0, 29 /RXRDY, 30 INTRPT, 31 /OUT2,
  32 /RTS, 33 /DTR, 34 /OUT1, 35 MR, 38 /CTS, 39 /DSR, 40 /DCD,
  41 /RI, 42 VCC, 43–47 D0–D4. NC: 1, 6, 13, 21, 25, 36, 37, 48.
  (TI SLLS177I, Tabela 4-1.)
- **U1 IS62C256AL-45TLI TSOP-I-28**: pinagem igual à do DIP-28
  (1 A14, 14 GND, 20 /CE, 22 /OE, 27 /WE, 28 VCC).
- **MAX232 SOIC-16** (MAX232DR): 1 C1+, 2 V+, 3 C1−, 4 C2+, 5 C2−,
  6 V−, 7 T2OUT, 8 R2IN, 9 R2OUT, 10 T2IN, 11 T1IN, 12 R1OUT,
  13 R1IN, 14 T1OUT, 15 GND, 16 VCC. Capacitores 1 µF: C1+–C1−,
  C2+–C2−, V+–GND, V−–GND.
- **BAV99 SOT-23**: 1 = ânodo diodo 1 (GND), 2 = cátodo diodo 2
  (+5V), 3 = junção (linha protegida).
- **2N7002 SOT-23**: 1 G, 2 S (GND), 3 D (linha).
- **AMS1117-3.3 SOT-223**: 1 GND, 2 VOUT (aba), 3 VIN.

## 5. Roteamento — fechado (100%, 2 camadas)

Posicionamento manual por blocos em 140 × 105 mm: DB25/DB9/microSD na
borda norte, PS/2 na borda leste, expansão 50 vias na borda sul, ROM
DIP-28 e SRAM TSOP na coluna oeste, UART/MAX232 a noroeste, lógica
74HC SOIC em grade central, CH376S a leste. Todos os 142 footprints
posicionados sem sobreposição de pads.

Roteamento com Freerouting 2.6 (DSN/SES via pcbnew; clearance
0,13 mm, trilha 0,18 mm, via 0,5/0,25 mm; alimentação
+5V/+5V_IN/+5V_PS2/+3V3 em classe própria de 0,40 mm; GND roteado
como rede e reforçado por planos nas duas faces, clearance do plano
0,15 mm, conexão plena, ilhas removidas). Três trechos curtos de
fanout têm largura de 0,09–0,11 mm (neck junto ao pad); o restante é
≥0,18 mm.

**Estado final: 179/179 redes ligadas, 0 itens desconectados,
4.439 segmentos, 644 vias.** Gerbers RS-274X, drill Excellon,
pick-place e render regenerados deste estado, prontos para
fabricação, ressalvadas as conferências físicas do §7.

Reprodução: `tools/gen_sch.py` gera o esquemático;
`tools/gen_pcb.py` gera posicionamento e DSN (com
`PL48_SKIP_ROUTE=1 PL48_ROUTE_GND=1` importa o `pl48.ses` entregue,
sem rerotear); `tools/finish.py` preenche os planos, roda o DRC e
exporta Gerbers/drill/render; `tools/make_outputs.py` regenera BOM,
pick-place e o relatório ERC-equivalente.

## 6. Verificações (ERC/DRC)

O `kicad-cli` 7.0.11 **não tem** `sch erc` nem `pcb drc` (só export).
Substitutos executados:

- **ERC equivalente**: netlist exportada do esquemático e comparada
  pino a pino com a definição do circuito (`tools/circuit.py`):
  todas as 179 redes conferem exatamente; pinos NC aparecem como
  `unconnected-*` na netlist. Checagem de tipos de pino (saída×saída,
  power) sem conflitos; nenhum pino de entrada/alimentação solto
  (`erc-report.txt`). Exceção declarada: pads 10/11 de blindagem do
  soquete microSD não existem no símbolo — na PCB estão ao GND.
- **DRC** (`drc-report.txt`, via API pcbnew `WriteDRCReport`, regras:
  clearance 0,13 mm, trilha mín. 0,09 mm, via 0,5/0,25 mm):
  **0 `unconnected_items`, 0 `clearance`, 0 violações de largura de
  trilha/via, furo ou keepout.** Restam apenas avisos (warning):
  17 `courtyards_overlap` (courtyards vizinhos em área densa, pads sem
  sobreposição — conferir folga de montagem dos pares listados no
  relatório), serigrafia (15 overlap, 73 sobre cobre, 47 de borda —
  em grande parte o silk do conector de expansão J1, cujo corpo
  avança além da borda sul por construção) e 141
  `lib_footprint_issues` (a API standalone não resolve as bibliotecas
  do sistema; os footprints estão embutidos na placa e a tabela do
  projeto aponta para elas).
- **Conectividade**: 0 itens desconectados, 179 redes
  (`routing-report.txt`).

## 7. O que depende de conferência física antes de fabricar

1. **Conector de expansão 50 vias** (o item crítico): passo real do
   edge macho do MC-1000, qual fileira é a de cima, onde fica o
   pino 1, altura/profundidade do conector fêmea serrado, entalhe
   3/48. O footprint 2×25 de 2,54 mm é um modelo — se o passo não for
   2,54 mm, o footprint muda e a placa deve ser reroteada.
2. **Mini-DIN6**: footprint customizado a partir das dimensões do
   MD-60SM (colunas a 5,5 mm, fileiras a 2,6 mm, abas de blindagem a
   ±5,5 mm). Conferir com o datasheet do conector comprado e a
   orientação (abertura para a borda leste) antes de fabricar.
3. **DB25/DB9 90°**: footprint `EdgePinOffset9.40mm` da biblioteca;
   conferir o modelo comprado (offset da face, furos de fixação —
   os footprints usados não têm pads de parafuso; a fixação mecânica
   é só pelos pinos).
4. **Alturas**: soquete da ROM com etiqueta, DB25/DB9/microSD na
   borda norte e PS/2 na borda leste × caixa do micro e cabos.
5. **Aliases $08–$0F na placa-mãe**: decodificação parcial não
   confirmada (risco registrado no documento de expansão). Teste de bancada: escrever/ler $0B–$0F observando
   vídeo/AY/impressora interna, e vice-versa.
6. **Fonte do MC-1000**: medir +5V no conector e no TP5 com cartão
   escrevendo + teclado PS/2 + serial ativa (orçamento §3).
7. **Cristais**: CL dos cristais comprados × capacitores montados
   (12 MHz 5032/15 pF, 1,8432 MHz CC1V CL=10 pF/15 pF); ajustar se preciso.
8. **AMS1117**: capacitor de saída 22 µF tântalo conforme datasheet
   típico; conferir o exemplar (ESR/estabilidade).
9. **CH376S/SRAM/ROM**: procedência e pinagem do exemplar exato —
   SRAM só a IS62C256AL-45TLI ou equivalente de pinagem conferida
   (há 62256 TSOP com numeração deslocada), ROM falsificada etc.
10. Nenhum teste em hardware foi feito: temporização dos latches,
    níveis PS/2 com teclado real, handshake Centronics com
    impressora real e baud rates da UART são para a bancada.
