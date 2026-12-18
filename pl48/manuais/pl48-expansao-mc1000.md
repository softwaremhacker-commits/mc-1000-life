# PL48 — Expansão externa de 48 KiB + ROM MC-1000B paginada de 64 KiB (4 bancos) + cartão SD (CH376S) para o CCE MC-1000

Projeto teórico, sem teste em hardware. Aproveita os 16 KiB internos e
acrescenta 32 KiB externos na porta de expansão, totalizando 48 KiB de RAM
endereçável pela CPU em `$0000–$BFFF`. Um chip de ROM de 64 KiB em DIP-28
na placa — **27C512 (EPROM UV) ou equivalente apagável eletricamente de
mesma pinagem, W27C512 (EEPROM) ou SST27SF512 (flash), §4.4** — contém
**quatro bancos de 16 KiB** na janela `$C000–$FFFF`, trocados por software
pela porta de E/S `$0A` com um latch de 2 bits (§4.5):

| Banco | `OUT ($0A),n` | A15/A14 do chip | Offset no chip | Conteúdo |
|---:|---:|---|---:|---|
| 0 | 0 | 0/0 | `$0000–$3FFF` | MC-1000B principal, com o monitor `DEBUG` integral |
| 1 | 1 | 0/1 | `$4000–$7FFF` | Extensão SD / bootstrap do cartão (só o bootstrap; resto livre `$FF` para rotinas novas) |
| 2 | 2 | 1/0 | `$8000–$BFFF` | Driver SD + texto `COLUMN`, executando no lugar (XIP) |
| 3 | 3 | 1/1 | `$C000–$FFFF` | Inteiros exatos `CLEAR2`, executando no lugar (XIP) |

Um **bloco comum de troca de 97 bytes em `$FF9F–$FFFF`**, duplicado byte a
byte idêntico nos **quatro** bancos, faz a travessia entre eles por um gate
genérico (banco de destino + endereço, com pilha de bancos para chamadas
aninhadas, §4.5). Driver SD, inteiros e texto moram em ROM e executam
no lugar (XIP): `CLEAR2`, `COLUMN` e as operações de cartão ativam
direto da ROM, e o cartão microSD serve só aos arquivos do usuário.
Só o estado mutável das rotinas (~550 bytes: buffers e slots do
driver, geometria do texto) mora em RAM, em área de sistema, sem
baixar o himem do BASIC (§6). A ROM da placa responde no lugar da ROM
interna desde o instante em que o micro é ligado, nascendo no banco 0:
conectada, a PL48 é sempre 48 KiB de RAM com a ROM B. Quem quiser só
os 16 KiB originais retira a expansão e usa o MC-1000 normal, com a
ROM A instalada internamente. A mesma placa
leva ainda um **CH376S em interface paralela (portas `$08`/`$09`) com
soquete microSD** (§10): o chip cuida do sistema de arquivos FAT12/16/32 e
o BASIC ganha SAVE/LOAD/TLOAD em cartão, dois arquivos sequenciais
simultâneos (`PR#3`/`PR#4`) e leitura com quantidade (`INPUT A$,n`), sem
perder a fita nem o `DEBUG`. Diagrama de blocos em
`pl48-diagrama.svg`, ao lado deste documento.

## 1. A ideia em uma frase

A expansão oficial EM-1000 punha 64 KiB fora e desligava a RAM interna
(sinal DSB64 sempre alto). Esta faz o contrário: **não toca no DSB64**, deixa
a RAM interna servindo `$0000–$3FFF` e responde só em `$4000–$BFFF`, que são
exatamente 32 KiB — um único chip SRAM 62256 (32K×8). E, ao contrário da
EM-1000, ela observa as escritas na porta `$80` (COL32) e sai da frente da
VRAM quando o bit 0 mostra a janela de vídeo, corrigindo o defeito conhecido
da expansão original (a RAM externa virava cópia fantasma da VRAM).

A ROM externa usa o mecanismo que a própria placa-mãe oferece para
a placa CP/M: o sinal **~ROMCS** (pino 18) — apesar da barra no nome, é
**ativo em alto**: alto, suprime a ativação da ROM interna. A PL48 mantém
esse pino alto (ligação fixa ao +5V) e responde ela mesma em
`$C000–$FFFF` com a ROM de 64 KiB. Como a ligação é fixa e já está posta antes
de o reset ser liberado, não há instante em que as duas ROMs respondam
juntas nem instante sem ROM: o primeiro fetch do Z80 já cai na MC-1000B.

## 2. Mapa de memória resultante

| Faixa | Quem responde | Tamanho |
|---|---|---:|
| `$0000–$3FFF` | RAM interna original (8× 4116) | 16 KiB |
| `$4000–$7FFF` | SRAM externa (metade baixa do 62256) | 16 KiB |
| `$8000–$9FFF` | Janela comutada: VRAM (bit 0 da porta `$80` = 0) ou SRAM externa (bit 0 = 1) | 8 KiB |
| `$A000–$BFFF` | SRAM externa (metade alta) | 8 KiB |
| `$C000–$FFFF` | ROM externa paginada da placa: 4 bancos de 16 KiB (tabela da abertura); a ROM interna fica sempre suprimida com a PL48 encaixada | 16 KiB por banco |

Total de RAM: 16 + 32 = **48 KiB**, contíguos de `$0000` a `$BFFF` sempre que
a janela mostra RAM (modo texto e rotinas fora de desenho). Durante o desenho
gráfico (`GR`/`GR6`/`HGR` escrevendo na VRAM), os 8 KiB da janela ficam
temporariamente escondidos atrás da VRAM — é o comportamento normal da
máquina com 64 KiB internos, não uma limitação nova.

O estado da placa são dois latches: o do bit 0 da porta `$80`, que espelha
o que a placa-mãe já faz internamente com o sinal /BANK (não oferecido no
conector), e o **latch de banco de 2 bits** (§4.5), escrito pela porta
`$0A` (D1D0 = número do banco) e limpo pelo /RESET para o banco 0. O
banco 0 é a ROM principal, com o `DEBUG`; o banco 1 contém o bootstrap
SD; o banco 2, o driver SD e o texto `COLUMN`; o banco 3, os inteiros
`CLEAR2` — os bancos 1 a 3 com área livre preenchida com `$FF` e sem
ser ROMs de boot. O que os quatro têm em comum, byte a byte, é o bloco
comum `$FF9F–$FFFF` (gate genérico + stubs de troca), para a instrução
seguinte à troca ser os mesmos bytes em qualquer banco.

## 3. Conector de expansão (pinagem confirmada)

Conector de borda macho de 50 vias na traseira. Pinagem levantada pela
comunidade (ver Fontes). Os pinos usados por esta placa:

| Sinal | Pino | Sinal | Pino |
|---|---:|---|---:|
| +5V | 1 | GND | 46 e 50 |
| A0 | 37 | A8 | 5 |
| A1 | 38 | A9 | 47 |
| A2 | 39 | A10 | 49 |
| A3 | 40 | A11 | 2 |
| A4 | 41 | A12 | 4 |
| A5 | 42 | A13 | 6 |
| A6 | 43 | A14 | 7 |
| A7 | 44 | A15 | 8 |
| D0 | 19 | D4 | 10 |
| D1 | 20 | D5 | 12 |
| D2 | 14 | D6 | 13 |
| D3 | 11 | D7 | 15 |
| /MREQ (~MRQ) | 24 | /IORQ | 25 |
| /RD | 26 | /WR | 27 |
| /RESET | 31 | /RFSH | 36 |
| /INT | 21 (não ligar — CH376S por polling, §10.1) | | |
| CLOCK (φ) | 9 | DSB64 | 34 (não ligar) |
| ~ROMCS | 18 (ligado fixo ao +5V: suprime a ROM interna) | ~ROMCE | 45 (trava de intertravamento) |
| +9V | 33 (não ligar) | CORTE | 3 e 48 (chave mecânica) |

Sinais próprios do MC-1000 no conector:

- **DSB64** (pino 34, entrada): alto suprime a RAM interna. A EM-1000 o
  mantém alto. **Nesta placa ele fica desligado** — é isso que aproveita os
  16 KiB internos. Se a placa-mãe não tiver pull-down interno, um resistor de
  10 kΩ do pino 34 ao GND garante o nível baixo; conferir com multímetro
  antes (ver §9).
- **~ROMCS** (pino 18, entrada): **alto** suprime a ROM interna — é o sinal
  previsto para a placa CP/M, que precisava de RAM em todo o espaço. A
  barra no nome é armadilha: a documentação da comunidade é explícita que o
  nível que suprime é o alto. Na PL48 o pino 18 é ligado fixo ao +5V (§4.4).
- **~ROMCE** (pino 45, saída): baixo quando a circuitaria interna concluiu
  que vai ativar a ROM interna, já levando em conta o ~ROMCS. A EM-1000 o
  usava para a RAM externa se abster. Na PL48 ele entra como
  **intertravamento** na decodificação da ROM externa (§4.4) e na trava da
  SRAM (§4.3): se, por qualquer motivo, a ROM interna for responder, a
  placa sai da frente do barramento de dados.

O conector fêmea: a sugestão documentada é um conector edge fêmea estreito de
50 vias com as laterais serradas. Os pinos 3 e 48 são o "corte" (chave de
polarização) — a placa deve ter o entalhe correspondente para não encaixar
invertida.

## 4. Circuito

Componentes ativos: uma SRAM 62256, uma ROM de 64 KiB DIP-28 (27C512 /
W27C512 / SST27SF512, §4.4), a lógica 74HC de decodificação (incluindo o
latch de banco de 2 bits da porta `$0A`, §4.5) e o bloco SD do §10
(CH376S, um 74LVC125 de deslocamento de nível e o regulador de 3,3 V do
cartão). São três 74HC688 no total: porta `$80` (U2), portas `$08`/`$09`
do CH376S (U10) e porta `$0A` do banco (U14). O latch de banco usa os
dois flip-flops do 74HC74 (U15), com as saídas ligadas direto aos
pinos A14/A15 do chip de ROM.
Sem DRAM, sem refresh, sem buffers de barramento (entradas CMOS de carga
leve, placa encaixada direto no conector, sem cabo).

### 4.1 SRAM (U1 — 62256, 32K×8, DIP-28)

Use um 62256 de pinagem padrão JEDEC (HM62256, AS6C62256, BS62LV256 e
equivalentes; **atenção**: alguns CY62256 em DIP têm pinagem diferente —
conferir o datasheet do chip exato antes de soldar). Tempo de acesso de
100 ns ou menos sobra para o Z80 a 3,57 MHz (ciclo de memória ≈ 840 ns).

Ligações (pinagem padrão):

| Pino U1 | Sinal | Pino U1 | Sinal |
|---:|---|---:|---|
| 1 | A14 | 15 | D3 |
| 2 | A12 | 16 | D4 |
| 3 | A7 | 17 | D5 |
| 4 | A6 | 18 | D6 |
| 5 | A5 | 19 | D7 |
| 6 | A4 | 20 | /CS (da decodificação, §4.3) |
| 7 | A3 | 21 | A10 |
| 8 | A2 | 22 | /OE = /RD (pino 26 do conector) |
| 9 | A1 | 23 | A11 |
| 10 | A0 | 24 | A9 |
| 11 | D0 | 25 | A8 |
| 12 | D1 | 26 | A13 |
| 13 | D2 | 27 | /WE = /WR (pino 27 do conector) |
| 14 | GND | 28 | +5V |

Endereços e dados ligam direto, pino a pino, aos sinais homônimos do
conector. A15 não entra na SRAM: ele só participa da decodificação, e é o
A14 da CPU que escolhe a metade do chip (`$4000–$7FFF` → A14=1... atenção:
em `$4000–$7FFF` A14=1 e em `$8000–$BFFF` A14=0; as metades ficam trocadas
dentro do chip, o que é irrelevante para RAM).

### 4.2 Latch do bit 0 da porta $80 (U2 74HC688 + U3 74HC74)

A placa precisa saber se a janela `$8000–$9FFF` mostra VRAM (bit 0 = 0) ou
RAM (bit 0 = 1). Ela espiona as escritas de E/S na porta `$80`:

- **U2 (74HC688, comparador de 8 bits):** entradas P = A7..A0 do barramento
  (P7=A7 no pino 17, P6=A6 pino 15, P5=A5 pino 13, P4=A4 pino 11, P3=A3
  pino 8, P2=A2 pino 6, P1=A1 pino 4, P0=A0 pino 2); entradas Q fixas em
  `$80` (Q7=+5V pino 18; Q6..Q0=GND pinos 16, 14, 12, 9, 7, 5, 3); enable
  (pino 1) = /IORQ. A saída P=Q (pino 19), chamemos **/EQ80**, vai a baixo
  só durante um ciclo de E/S com endereço baixo `$80`. (O Z80 põe o endereço
  da porta em A7..A0 tanto em `OUT (n),A` quanto em `OUT (C),r`; A15..A8
  carregam o registrador A ou B e são ignorados, como na placa-mãe.)
- **U3 (74HC74, flip-flop D):** D = D0 do barramento; clock = borda de subida
  de `NOT (/EQ80 OR /WR)` — ou seja, captura D0 no instante em que /WR cai
  numa escrita à porta `$80`, quando o dado já está válido no barramento.
  /PRE (pino 4) = /RESET do conector: ao ligar/resetar, Q nasce em **1**
  (janela mostrando RAM), que é o estado em que a sonda de RAM do boot
  precisa encontrar a memória externa para detectá-la. /CLR = +5V.
  A saída Q é o sinal **BANK** (1 = RAM na janela, 0 = VRAM na janela),
  espelho do bit 0 da porta `$80` e da sombra `$00F5` da ROM.
- O segundo flip-flop do U3 fica ocioso: D e clock ao GND, /PRE e /CLR ao +5V.

### 4.3 Decodificação do /CS (U4 74HC86, U5 74HC00, U6 74HC32, U7 74HC04)

Equações (sinais ativos em alto, exceto os com barra):

```
FAIXA  = A15 XOR A14                       ; $4000–$7FFF ou $8000–$BFFF
JANELA = A15 AND (NOT A14) AND (NOT A13)   ; $8000–$9FFF
INIBE  = JANELA AND (NOT BANK)             ; VRAM visível: sair da frente
SEL    = FAIXA AND (NOT INIBE)
 /CS   = /MREQ OR (NOT SEL) OR (NOT /RFSH) ; só em ciclo de memória, sem refresh
```

Tabela-verdade resumida:

| Endereço | BANK | Quem responde |
|---|---:|---|
| `$0000–$3FFF` | — | RAM interna |
| `$4000–$7FFF` | — | SRAM externa |
| `$8000–$9FFF` | 0 | VRAM interna |
| `$8000–$9FFF` | 1 | SRAM externa |
| `$A000–$BFFF` | — | SRAM externa |
| `$C000–$FFFF` | — | ROM paginada da placa (ROM interna suprimida) |

Implementação com portas (uma atribuição possível; qualquer equivalente
serve):

- U4 (74HC86 XOR): porta 1: A15, A14 → FAIXA. Portas 2 e 3 viram inversores
  (uma entrada ao +5V) para gerar ¬/MREQ e ¬/RD, usados na decodificação
  da ROM externa (§4.4). Porta 4 vira o inversor do /RESET que gera o RSTI
  ativo em alto do CH376S (§10.4): uma entrada ao +5V, a outra ao /RESET do
  conector, saída = ¬/RESET.
- U7 (74HC04 inversores): /A14, /A13, /BANK, /SEL, NOT /RFSH, e o inversor do
  clock do latch (§4.2) — os seis inversores têm uso.
- U5 (74HC00 NAND): JANELA = NOT NAND(A15, /A14) combinada com /A13 numa
  segunda porta NAND seguida de inversor, ou use um 74HC10 (NAND de 3
  entradas) no lugar de uma das portas. INIBE e SEL saem de NANDs com
  inversores conforme as equações.
- U6 (74HC32 OR): /EQ80 OR /WR (para o clock) e a OR final do /CS
  (/MREQ, /SEL, NOT /RFSH, NOT /ROMCE — três portas OR em cascata; as
  quatro portas do U6 ficam usadas).

Trava com o ~ROMCE (pino 45): incluir `(NOT /ROMCE)` na OR final do /CS —
`/CS = /MREQ OR /SEL OR NOT /RFSH OR (NOT /ROMCE)` — garante que a SRAM
nunca responda junto com a ROM interna mesmo se a decodificação falhar. É o
que a EM-1000 fazia; na PL48 é parte do projeto, não opção, porque a placa
também dirige o ~ROMCS.


### 4.4 ROM externa paginada de 64 KiB (U8 — 27C512/W27C512/SST27SF512, U9 — 74HC30)

**Ocupação.** São 4 bancos de 16 KiB: banco 0 principal com o
`DEBUG`, banco 1 com E/S Centronics/RS-232/PS/2 (2.322 B), os tokens
novos `$E0–$E7` (`CIRCLE`/`BEEP`/`NOBEEP`/`GR6`/`COLOR2`/`HGR2`/
`CLEAR2`/`TSAVE`, 347 B) e o bootstrap SD (872 + 591 B), banco 2
com driver SD (3.524 B) + texto `COLUMN` (1.452 B) e banco 3 com os
inteiros `CLEAR2` (2.355 B), além do bloco comum de 97 B em cada
banco. A área livre para rotinas novas é de 37.398 B no total
(12.155 B no banco 1, 11.311 B no banco 2 e 13.932 B no banco 3;
ocupação detalhada no §10.8).

**Pinagem do chip (DIP-28).** 27C512, W27C512 e SST27SF512 seguem a
pinagem JEDEC de memória byte-wide: A0–A13, D0–D7, /CE (pino 20; em
alguns fabricantes, /CE-/PGM, pois o pulso de gravação entra por ele),
/OE/VPP (pino 22), A14 (pino 27), A15 (pino 1), VCC (pino 28) e GND
(pino 14) — ligações completas na tabela do U8, abaixo. **Não há pino
/PGM separado** no DIP-28: a gravação é feita no gravador com VPP
aplicado ao pino 22 (/OE/VPP) e pulso de programação no /CE (pino 20).
Na placa, o pino 22 fica amarrado ao GND (/OE sempre ativo) e nunca vê
tensão de programação; o /CE é gated pela decodificação (abaixo), de
modo que nenhum ciclo do Z80 grava, apaga ou perturba o chip: sem VPP
não há programação, e escrita em `$C000–$FFFF` nem seleciona o chip
(/RD alto). Montagem dos pinos de banco e de seleção:

- **Pino 1 (A15 do chip)** recebe direto o bit alto do banco
  (BANKSEL1, §4.5);
- **Pino 27 (A14 do chip)** recebe direto o bit baixo do banco
  (BANKSEL0) — nenhum dos dois pinos vai ao +5V;
- Pino 22 ao GND, como /OE/VPP em nível de leitura;
- Soquete DIP-28 de 600 mil, com serigrafia "27C512 / W27C512 /
  SST27SF512 — não montar chip de 32 KiB" (§9).

**Qual chip montar — comparação e recomendação.** Os três candidatos de
64 KiB têm a **mesma pinagem DIP-28** e são
intercambiáveis no soquete desta placa sem mudar um fio; o que muda é
como se apaga/regrava e a disponibilidade:

| Chip | Tecnologia | Apagar/regravar | Acesso | Corrente ativa | Observações |
|---|---|---|---|---|---|
| **W27C512** (Winbond) | EEPROM ("electrically erasable EPROM") | Elétrico, chip inteiro em ~100 ms no gravador (14 V em /OE/VPP e A9; gravar a 12 V) | 45/70/90/120 ns | máx. 30 mA leitura; standby máx. 1 mA | DIP-28 plástico, sem janela. É o substituto elétrico direto do 27C512 |
| **SST27SF512** (SST/Microchip) | Flash MTP (SuperFlash) | Elétrico, chip inteiro em ~100 ms no gravador (12 V em /OE/VPP e A9) | 70/90 ns | típ. 20 mA; standby típ. 10 µA | DIP-28 (sufixo -NHE), ≥1.000 ciclos de apagamento |
| 27C512 (vários: M27C512, AM27C512, TMS27C512, MX27C512…) | EPROM UV (cerâmica com janela) ou OTP (plástico, sem janela) | UV de 253,7 nm, dose mínima de 15 W·s/cm² — ~15–21 min a ~2,5 cm de lâmpada de 12 mW/cm²; OTP **não apaga** | 45–250 ns conforme o sufixo | típ. ~8–20 mA, máx. ~20–30 mA | Janela precisa de etiqueta opaca depois de gravado; exige apagador UV para regravar |
| 28C512 (CAT28C512, X28C512) | EEPROM paralela clássica | Elétrico, byte/página, 5 V | 120/150 ns | — | **DIP-32, não DIP-28**: pinagem JEDEC de 32 pinos (NC/NC/A15…/WE no 31/VCC no 32). Não cabe neste soquete sem redesenhar a placa; peça rara e cara. Não montar |

**Recomendação: montar W27C512 ou SST27SF512** (o que se encontrar em
DIP-28 de procedência confiável), com o 27C512 UV como alternativa
equivalente em funcionamento. Motivo: a ROM B é um projeto vivo, com
revisões frequentes; apagar eletricamente em 100 ms no próprio gravador
dispensa apagador UV, janela/etiqueta e o ciclo de ~20 min por revisão. O
27C512 UV funciona igual na placa — mesmo soquete, mesma imagem — e é a
opção se os outros dois não aparecerem; nesse caso, comprar a versão
**cerâmica com janela** (sufixos variam por fabricante), nunca a OTP
plástica, que grava uma única vez. Em qualquer caso, conferir o
datasheet do exemplar exato (sufixo de velocidade e de encapsulamento)
antes de gravar: há 27C512 falsificados/remarkados no mercado de
reposição, e o teste é gravar, verificar e reler no gravador.

- **Velocidade**: qualquer versão serve. O Z80 a 3,57 MHz tem ciclo de
  280 ns e a leitura de memória dura 3 ciclos; /RD fica baixo por cerca
  de 2 ciclos (≈560 ns). Mesmo um 27C512-20 (200 ns) ou -25 (250 ns)
  sobra; os W27C512/SST27SF512 correntes são de 45–120 ns. Evitar só
  peças sem sufixo de velocidade identificável.
- **Alimentação única de 5 V** na leitura, mesma do conector (VPP só
  existe no gravador). Consumo ativo típico de ~8–20 mA, máximo de
  datasheet de ~20–30 mA (§4.6). Standby com /CE alto: µA a 1 mA
  conforme o chip.
- **Não montar chip de 32 KiB (27C256/28C256) nem DIP-32 (28C512)**
  neste soquete: o projeto usa os 4 bancos do chip de 64 KiB DIP-28
  (§9).

Ligações do U8 (pinagem DIP-28 comum aos três chips):

| Pino U8 | Sinal | Pino U8 | Sinal |
|---:|---|---:|---|
| 1 | A15 do chip = BANKSEL1, direto do latch (§4.5) | 15 | D3 |
| 2 | A12 | 16 | D4 |
| 3 | A7 | 17 | D5 |
| 4 | A6 | 18 | D6 |
| 5 | A5 | 19 | D7 |
| 6 | A4 | 20 | /CE (da decodificação abaixo; /CE-/PGM em alguns fabricantes) |
| 7 | A3 | 21 | A10 |
| 8 | A2 | 22 | /OE/VPP = GND (nível de leitura; VPP só no gravador) |
| 9 | A1 | 23 | A11 |
| 10 | A0 | 24 | A9 |
| 11 | D0 | 25 | A8 |
| 12 | D1 | 26 | A13 |
| 13 | D2 | 27 | A14 do chip = BANKSEL0, direto do latch (§4.5) |
| 14 | GND | 28 | +5V |

A0–A13 do chip ligam aos A0–A13 da CPU; A14/A15 da CPU **não** entram no
chip, só na decodificação (são eles que dizem "endereço em
`$C000–$FFFF`"). Os A14/A15 **do chip** são os bits de banco vindos do
latch de banco — não confundir com os homônimos da CPU. /OE/VPP ao GND é
seguro porque o /CE já é gated por /RD: o chip só dirige D0–D7 durante
leitura de memória na faixa da ROM, e em leitura o pino 22 em 0 V é
exatamente o /OE ativo especificado.

**Decodificação (U9 — 74HC30, NAND de 8 entradas):**

```
/CE_ROM = NAND( A15, A14, ¬/MREQ, ¬/RD, /RFSH, ~ROMCE, +5V, +5V )
```

(A15/A14 aqui são os da CPU.) Ou seja, a ROM externa só é selecionada
quando **todas** as condições valem:

- `A15=A14=1` — endereço em `$C000–$FFFF`;
- `/MREQ` baixo e `/RD` baixo — ciclo de leitura de memória (fetch ou dado);
- `/RFSH` alto — não é ciclo de refresh;
- `~ROMCE` alto — a placa-mãe **não** vai ativar a ROM interna
  (intertravamento: se ela for responder, a externa se cala).

¬/MREQ e ¬/RD vêm das portas XOR livres do U4 (§4.3). As duas entradas
restantes do 74HC30 vão ao +5V.

**Ligação do ~ROMCS.** O pino 18 do conector é ligado **fixo ao +5V**
na placa, sem jumper: com a PL48 encaixada, a ROM interna está sempre
suprimida e quem responde em `$C000–$FFFF` é a ROM B paginada,
nascendo no banco 0 pelo /RESET. Para usar o MC-1000 com os 16 KiB
originais e a ROM A interna, retira-se a expansão, com o micro
desligado. Nunca encaixe ou retire a placa com o micro ligado.

**Comportamento por tipo de ciclo:**

| Ciclo | ROM interna | ROM externa | Quem dirige D0–D7 |
|---|---|---|---|
| Fetch/leitura `$C000–$FFFF` | suprimida (~ROMCS alto, ~ROMCE alto) | /CE baixo | ROM da placa, banco selecionado |
| Escrita `$C000–$FFFF` | suprimida | /CE alto (/RD alto) | CPU (dado ignorado; sem VPP, nada grava) |
| Leitura/escrita `$0000–$BFFF` | suprimida | /CE alto (A15/A14 da CPU) | RAM interna/SRAM/VRAM |
| Refresh (IR em qualquer faixa) | suprimida | /CE alto (/RFSH baixo, /RD alto) | ninguém (barramento livre) |
| E/S (`/IORQ`), incl. ack de IRQ e `OUT ($0A),n` | suprimida | /CE alto (/MREQ alto) | dispositivo de E/S |

Dois cintos e um suspensório contra conflito: (1) o ~ROMCS fixo em +5V
suprime a interna desde a energização; (2) o intertravamento por ~ROMCE cala a
externa se a interna for responder mesmo assim; (3) /CE gated por /RD e
/RFSH garante saída em alta impedância fora de leitura de memória.

**Imagem para gravar:** `pl48-27c512.bin` (65.536 bytes) — banco 0
(offset `$0000–$3FFF` do chip) = MC-1000B principal com `DEBUG`
integral, banco 1 (offset `$4000–$7FFF`) = extensão SD/bootstrap,
banco 2 (offset `$8000–$BFFF`) = driver SD + texto `COLUMN`,
banco 3 (offset `$C000–$FFFF`) = inteiros `CLEAR2`. Cada banco é a
imagem de 16 KiB na ordem `$C000→$FFFF`, e os últimos 97 bytes de cada banco (`$FF9F–$FFFF`, bloco comum de troca)
são byte a byte idênticos **nos quatro** — conferir essa igualdade
antes de gravar: é ela que torna a troca de banco segura (§4.5). Área
não usada dos bancos 2/3 preenchida com `$FF` (estado apagado), nunca
com `$00`. Gravar com o gravador configurado para o chip exato
(27C512, W27C512 ou SST27SF512), offset 0, apagando antes conforme o
tipo (UV, ou apagamento elétrico no gravador) e verificando (verify)
depois; em 27C512 UV, cobrir a janela com etiqueta opaca ao terminar.
O `DEBUG` mora no banco 0, o bootstrap SD no banco 1, driver/texto no
banco 2 e inteiros no banco 3, e o gate do bloco comum atravessa
entre todos.

### 4.5 Paginação da ROM: latch de 2 bits da porta $0A (U14 74HC688 + U15 74HC74 + U16 74HC00)

**Os bits de banco.** `OUT ($0A),A` com **D1D0 = número do banco**
seleciona o banco: `0` = principal/`DEBUG`, `1` = extensão SD, `2` =
driver SD + texto, `3` = inteiros. D0 dirige o A14 do chip (bit baixo)
e D1 dirige o A15 do chip (bit alto), de modo que o valor escrito é
literalmente o índice do banco e o offset no chip é `banco × 16 KiB`.
D2–D7 são ignorados. A porta é só de escrita: ler `$0A` não devolve o
latch (ninguém dirige o barramento nessa leitura) e não deve ser usado.
Por que `$0A`: as portas conhecidas da máquina são `$04`/`$05`
(impressora), `$10–$12` (80 colunas), `$20`/`$40`/`$60` (AY-3-8910) e
`$80` (vídeo/banco), e o CH376S desta placa usa `$08`/`$09` (§10.2).
`$0A` só acende A3+A1, nenhum bit de seleção conhecido, e fica ao lado
das portas do SD sem colidir com elas — o A1 é justamente o que separa
`$0A` de `$08`/`$09` na decodificação completa abaixo. Como em
`$08`/`$09`, os aliases da placa-mãe se conferem em bancada (§10.7,
passo 4) antes de fechar o layout.

**Decodificação completa da escrita (U14 — 74HC688), mesmo truque dos
latches da porta `$80` (§4.2) e do SD (§10.2):**

- Entradas **P = A7..A0** do barramento (P7=A7 pino 17, P6=A6 pino 15,
  P5=A5 pino 13, P4=A4 pino 11, P3=A3 pino 8, P2=A2 pino 6, P1=A1 pino 4,
  P0=A0 pino 2); entradas **Q fixas em `$0A`** (Q3 pino 9 e Q1 pino 5 ao
  +5V; Q7/Q6/Q5/Q4/Q2/Q0 pinos 18, 16, 14, 12, 7, 3 ao GND); enable
  (pino 1) = /IORQ do conector (pino 25).
- A saída P=Q (pino 19, ativa baixa), chamemos **/EQ0A**, cai só durante
  um ciclo de E/S com endereço baixo exatamente `$0A` — nem `$08`/`$09`
  (SD), nem `$0B`, nem `$8A`. Como a comparação olha só A7–A0,
  `OUT ($0A),A` e `OUT (C),r` com C=`$0A` funcionam igual (A15–A8
  carregam A ou B e são ignorados, como na placa-mãe).
- Num reconhecimento de interrupção (/IORQ baixo com /M1 baixo) o endereço
  poderia coincidir com `$0A` e derrubar o /EQ0A por um instante —
  inofensivo, porque /WR está alto e o clock do latch (abaixo) exige os
  dois baixos.

**Latch de 2 bits (U15 — 74HC74, os dois flip-flops) e clock (U16 —
74HC00):**

- O clock é a borda de subida de `NOT (/EQ0A OR /WR)` — captura D1D0 no
  instante em que /WR cai numa escrita à porta `$0A`, quando o dado já
  está válido no barramento (mesmo arranjo do latch da porta `$80`). As
  quatro NANDs do U16 fazem exatamente isso: porta 1 inverte /EQ0A
  (entradas amarradas), porta 2 inverte /WR, porta 3 é NAND dos dois
  invertidos (= `/EQ0A OR /WR`) e porta 4 inverte o resultado
  (= `EQ0A AND escrita ativa`). Nenhuma porta sobra. A saída da porta 4
  do U16 liga aos **dois** clocks do U15 (pinos 3 e 11): os dois bits
  trocam no mesmo instante, sem estado intermediário de banco.
- **U15, primeiro flip-flop (bit baixo):** D (pino 2) = D0 do
  barramento; clock (pino 3) = clock comum; **/CLR (pino 1) = /RESET do
  conector** (pino 31); /PRE (pino 4) = +5V. A saída Q (pino 5) é
  **BANKSEL0**, com ponto de teste (TP); /Q (pino 6) sem ligação.
- **U15, segundo flip-flop (bit alto):** D (pino 12) = D1 do
  barramento; clock (pino 11) = clock
  comum; **/CLR (pino 13) = /RESET do conector**; /PRE (pino 10) = +5V.
  A saída Q (pino 9) é **BANKSEL1**, também com ponto de teste; /Q
  (pino 8) sem ligação. (Pinagem do 74HC74: 1=/CLR1, 2=D1, 3=CLK1,
  4=/PRE1, 5=Q1, 6=/Q1, 7=GND, 8=/Q2, 9=Q2, 10=/PRE2, 11=CLK2, 12=D2,
  13=/CLR2, 14=VCC.)
- **Reset = banco 0:** os dois /CLR ligados ao /RESET fazem BANKSEL1=
  BANKSEL0=0 ao ligar/resetar, e a máquina boota sempre no banco 0, a
  ROM principal — qualquer que tenha sido o banco em uso antes do
  reset, e sem depender de software para "voltar". É também o que torna
  o warm reset seguro com `CLEAR2`/`COLUMN`/arquivos ativos: o reset
  cai no banco 0 e a inicialização de lá desfaz o estado das rotinas.
- Temporização: A14/A15 do chip mudam ainda durante o `OUT`, com
  /CE_ROM alto (ciclo de E/S não tem /MREQ) e a CPU dirigindo o
  barramento de dados — a ROM não dirige nada nesse instante, e quando
  o próximo fetch chega (no bloco comum, §4.4) o acesso por mudança de
  endereço do chip (≤250 ns no pior caso) já assentou há muito: o
  `OUT (n),A` inteiro leva ~3,07 µs. Não há instante de conflito nem de
  ROM ausente, nem banco intermediário: os dois bits têm o mesmo clock
  e o mesmo /CLR.

Equações do latch:

```
CLK_BANCO = NOT (/EQ0A OR /WR)     ; borda de subida captura
BANKSEL0  = D0  na borda, 0 se /RESET baixo   ; → A14 do chip, direto
BANKSEL1  = D1  na borda, 0 se /RESET baixo   ; → A15 do chip, direto
banco     = 2×BANKSEL1 + BANKSEL0  = valor escrito em $0A (D1D0)
```

**Ligação dos bits de banco.** BANKSEL0 liga direto ao pino 27 do U8
(A14 do chip) e BANKSEL1 direto ao pino 1 (A15 do chip), sem jumper,
sem header e sem pull-down: as saídas Q do 74HC74 dirigem os pinos o
tempo todo, e o /RESET garante o banco 0 ao ligar. O teste de bancada
da paginação se faz simulando `OUT ($0A),n` fora do micro (§7) e lendo
BANKSEL0/BANKSEL1 nos pontos de teste.

**O lado do software:**
a troca só acontece dentro do bloco comum `$FF9F–$FFFF`, idêntico nos
quatro bancos, com **interrupções desligadas durante a travessia** (gate
DI/EI — um tick de IRQ no meio chamaria handler do banco errado) e usando
os **registradores alternativos EXX/EX AF** como área de trabalho do
gate; só o `DEBUG` usa os alternativos, e ele roda em banco 0 sem gate,
então não há colisão. O gate é **genérico**: recebe banco de destino e
endereço, empilha o banco de retorno (pilha de bancos em RAM de
sistema) e volta para ele — necessário porque as chamadas se aninham
(ex.: `PRINT` para arquivo SD dentro do modo texto chama o texto do
banco 2 e o driver também do banco 2 em sequência; operação de arquivo
chama bootstrap do banco 1 e driver do banco 2; hook de inteiro chama o
banco 3 a partir do banco 0). Stubs residentes no banco 0 (um `CALL`
por hook/entrada) apontam para o gate; as tabelas de dispatch
stub→handler moram nos bancos de rotina, onde há folga. Código em RAM
que escreva direto na porta `$0A` fora do gate assume o risco: a
instrução seguinte e todos os retornos empilhados passam a apontar para
outro banco.

### 4.6 Alimentação e desacoplamento

- +5V do pino 1 do conector, GND dos pinos 46 e 50 (ligar os dois).
- Consumo estimado sem o bloco SD: SRAM CMOS ativa ~15–30 mA, ROM de
  64 KiB ativa tipicamente ~8–20 mA (máximo de datasheet ~20–30 mA
  conforme o chip, §4.4), lógica HC ~5 mA — abaixo de ~65 mA no pior
  caso. Com o SD (§10.5):
  CH376S ~12 mA típicos, 30 mA máx.; cartão microSD com picos de
  ~50–100 mA em leitura/escrita; regulador de 3,3 V com ~5–10 mA de
  corrente quiescente; 74LVC125 abaixo de 1 mA. **Total da placa:
  tipicamente ~85–115 mA, pico de pior caso ~215 mA** sobre o +5V do
  pino 1 do conector. A fonte original (9V/600 mA) já sustentava a
  EM-1000 de época, que era DRAM e consumia mais, mas o +5V interno
  também alimenta a máquina: medir a tensão no conector com a placa
  encaixada e o cartão escrevendo (§10.7) antes de confiar. O pino 33
  (+9V) não é usado.
- Capacitor cerâmico de 100 nF junto a cada CI (15×, contando U10–U12 do
  bloco SD e U14–U16 da paginação), mais um na saída do regulador de
  3,3 V e um no soquete microSD (17× no total), um eletrolítico de 10–47 µF na entrada da placa (100 µF se
  couber: ajuda nos picos do cartão), e um **polyfuse de 500 mA de
  retenção (hold) em série com o +5V**: o pico
  de ~215 mA fica abaixo da metade da retenção, então não há disparo
  indevido nem com a redução térmica da retenção em caixa fechada; o
  disparo (~1 A, tipicamente o dobro da retenção) continua protegendo a
  placa-mãe de um curto na expansão. Especificar um modelo de **baixa
  resistência inicial (≤0,25 Ω)**: a queda fica ≤~55 mV no pico e ~25 mV no
  consumo típico — conferir medindo o +5V depois do polyfuse em operação
  (meta: ≥4,75 V na placa). Polyfuse de 500 mA genérico pode ter ~1 Ω e
  derrubar 0,2 V ou mais; esse não serve, mesmo com a corrente nominal
  certa.
- Pull-down de 10 kΩ: só o do DSB64 (pino 34) ao GND, se a placa-mãe
  não tiver o seu (§9). O ~ROMCS (pino 18) vai fixo ao +5V e os bits de
  banco são dirigidos direto pelo latch: o /RESET limpa os dois bits e
  o boot é sempre no banco 0, com a ROM B.

## 5. Lista de componentes (BOM)

| Qtd | Componente | Observações |
|---:|---|---|
| 1 | SRAM 62256 32K×8 DIP-28, ≤100 ns | HM62256, AS6C62256, BS62LV256; conferir pinagem do exemplar |
| 1 | ROM 64K×8 DIP-28: **W27C512** (EEPROM Winbond) ou **SST27SF512** (flash SST), ou 27C512 UV com janela | Mesma pinagem nos três (§4.4); banco 0 MC-1000B principal com `DEBUG`, banco 1 extensão SD, banco 2 driver SD + texto, banco 3 inteiros, bloco comum `$FF9F–$FFFF` idêntico nos quatro. Não montar 28C256/27C256 (32 KiB) nem 28C512 (DIP-32) |
| 1 | 74HC30 | NAND de 8 entradas da decodificação da ROM |
| 3 | 74HC688 | comparadores da porta `$80` (U2), das portas `$08/$09` do CH376S (U10, §10.2) e da porta `$0A` do banco (U14, §4.5) |
| 2 | 74HC74 | latch do BANK (U3) e latch de banco de 2 bits da ROM (U15, os dois flip-flops, §4.5) |
| 1 | 74HC86 | XOR da faixa |
| 2 | 74HC00 | NANDs da janela/inibição (U5; ou 74HC10 nesse lugar) e clock do latch de banco (U16, §4.5) |
| 1 | 74HC32 | ORs do clock e do /CS |
| 1 | 74HC04 | inversores |
| 1 | CH376S SOP-28 | controlador SD/FAT em interface paralela (§10); **não** serve o CH376T SSOP-20 (só SPI/UART) |
| 1 | 74LVC125 SOIC-14 | deslocamento de nível 5 V↔3,3 V do lado do cartão (§10.5) |
| 1 | AMS1117-3.3 SOT-223 | regulador de 3,3 V do microSD (ou LDO 3,3 V ≥500 mA equivalente; conferir pinagem/capacitores do exemplar) |
| 1 | Soquete microSD (push-push ou dobradiça) | 8 contatos + chave de presença opcional (§10.6) |
| 1 | Cristal 12 MHz | relógio do CH376S; escolher CL compatível com os capacitores (§10.4) |
| 1 | Conector edge fêmea 50 vias estreito | laterais serradas, entalhe nos pinos 3/48 |
| 17 | Capacitor cerâmico 100 nF | um por CI (15×, inclui CH376S, 74LVC125 e U14–U16 da paginação) + saída do regulador de 3,3 V + soquete microSD |
| 1 | Capacitor eletrolítico 10–47 µF (100 µF se couber) | entrada +5V |
| 1 | Capacitor cerâmico 10 nF | pino V3 do CH376S ao GND (§10.4) |
| 2 | Capacitor cerâmico 15 pF | cristal de 12 MHz; ajustar ao CL do cristal escolhido |
| 1 | Capacitor 10 µF | entrada do regulador de 3,3 V |
| 1 | Capacitor 22 µF (tântalo ou conforme o datasheet do regulador) | saída do regulador de 3,3 V |
| 1 | Capacitor 10 µF cerâmico | junto ao soquete microSD (picos de escrita do cartão; o 100 nF do soquete está na contagem acima) |
| 1 | Polyfuse 500 mA hold, resistência inicial ≤0,25 Ω | série com +5V (§4.6) |
| 7 | Resistor 10 kΩ | pull-down do DSB64; pull-up do RXD do CH376S ao +5V; pull-ups de DAT3/CS, CMD, DAT0, DAT1 e DAT2 do microSD ao +3,3 V |
| 2 | Resistor 4,7 kΩ | pull-up do INT# do CH376S ao +5V e do SD_CS (lado do chip) ao +3,3 V |
| 1 | Resistor 1 kΩ + 1 LED | LED de atividade no ACT# do CH376S |
| 13 | Soquetes DIP (28×2, 20×3, 14×8) | recomendado; o da ROM é essencial para regravar. CH376S/74LVC125/regulador são SMD, soldados direto (ou adaptador SOP-28→DIP para o CH376S em protótipo) |
| 1 | Placa (universal ou PCB) + caixa | formato cartucho atrás do micro, como a EM-1000 |
| — | Gravador compatível com o chip escolhido (ex.: família TL866/T48) e, só se montar 27C512 UV, apagador UV de 253,7 nm | W27C512/SST27SF512 apagam eletricamente no gravador; 27C512 UV pede ~15–21 min de UV por regravação (§4.4). Ferramenta de bancada, não vai na placa |

Alternativas: duas SRAM 6264 (8K×8) + uma 62256 não faz sentido; duas
6116/6264 só cobrem 16 KiB. Um único 628128 (128K×8) com A15 ligado ao pino
extra também serve e deixa caminho para paginação futura, mas o 62256 é o
tamanho exato do projeto. Lógica 74LS funciona, mas consome mais e as
entradas TTL carregam mais o barramento; 74HC é a escolha certa. Um GAL16V8
poderia fazer U4–U7 inteiros, ao custo de precisar gravar o chip. A
lógica da paginação (U14–U16) é toda 74HC comum, sem chip programável.

## 6. O que o BASIC enxerga

A sonda de RAM do boot (`RAM_SIZE`, `$C2FD`) testa a memória por complemento
a partir de `$0438` até falhar. Com a expansão, ela atravessa `$4000`, a
janela (BANK nasce em 1 pelo /PRE ligado ao /RESET, e o modo texto mantém o
bit 0 em 1) e `$A000`, parando em `$C000` (ROM). Resultado esperado, igual
ao da modificação interna de 64 KiB documentada pela comunidade:

- **Banner: `47386 BYTES`** (14618 + 32768)
- **`FRE(0)` = 47382** sem programa no boot, com `COLUMN 80/32` e depois
  de operações de cartão; **47356 com `CLEAR2`** ativo (26 bytes a menos:
  a avaliação de `FRE` atravessa o gate dos inteiros e a pilha fica 13
  palavras mais funda — nenhuma rotina mora em RAM de programa, abaixo)
- himem do boot ≈ `$BEFF`, pilha e espaço de strings (512 bytes padrão) no
  topo, junto a `$BFFF`, sem teto imposto pelas rotinas da ROM

O /RESET limpa os dois bits do latch de banco e o banner completo ao
ligar é o do banco 0: `MC-1000B CCE COLOR COMPUTER` / `47386 BYTES`,
com o `DEBUG` disponível e SD, inteiros e texto a uma travessia de gate
de distância. Nenhuma modificação de ROM é necessária para a RAM ser detectada
— a sonda é a mesma na ROM original, na MC-1000A e na MC-1000B.
Ressalvas de uso, próprias de qualquer configuração de 48/64 KiB nesta
máquina:

- Programa BASIC grande o bastante para crescer além de `$8000` tem variáveis
  e arrays dentro da janela. Ao entrar em `GR`/`GR6` (bit 0 = 0), essa faixa
  some atrás da VRAM enquanto o modo gráfico durar; o interpretador continua
  rodando e enxerga VRAM no lugar dos dados. É o comportamento da máquina
  expandida de fábrica. Quem for usar gráficos com programa grande deve
  limitar o himem abaixo da janela, ex.: `CLEAR 512,32767`, e usar
  `$A000–$BFFF` por `POKE`/`PEEK` ou LM.
- Programas em modo de jogo (TLOAD, origem `$0100`, entrada `$0200`) ganham
  32 KiB a mais de RAM de trabalho sem mudar nada; os que testam o tamanho
  da memória passam a ver 48 KiB.

### CLEAR2, COLUMN e driver SD na ROM

Na MC-1000B desta placa, inteiros, texto e driver SD **moram nos
bancos 2 e 3 da ROM e executam no lugar** (XIP, §4.5): `CLEAR2` ativa
os inteiros exatos `AB%`/`AB!` de imediato, `COLUMN 80`/`COLUMN 32`
ativam os modos de texto de imediato e a primeira operação de cartão
já encontra o driver pronto; o cartão contém só arquivos do usuário.
A ativação é trabalho de poucos milhares de ciclos (instalar
vetores/stubs, zerar o estado em RAM), instantânea para o usuário, e
não limpa variáveis. RAM livre para o BASIC, sem programa:

| Situação | `FRE(0)` |
|---|---:|
| Ao iniciar | **47.382** |
| Após `CLEAR2` | **47.370** |
| Após `COLUMN 80` | **47.382** |
| Após os dois | **47.370** |
| Com driver SD em uso | **47.382** (47.370 com `CLEAR2`) |

O **estado mutável** das rotinas (~550 bytes no total: buffer de
256 B, nome, diretório atual e os dois slots de arquivo do driver;
~10 B de geometria/cursor do texto; os inteiros praticamente não têm
estado) mora em endereços fixos de área de sistema, fora do espaço do
programa — por isso o himem não cai. Comportamento: `CLEAR2` retorna
ao ponto de chamada, `COLUMN 80` monocromático 64×32, `GR`/`GR6` +
`COLUMN 32` colorido, transição direta do mono ao colorido, `TEXT`
sai, `WIDTH` só largura, `USR` livre, variáveis preservadas ao
alternar modos e warm reset preservando o estado (o /RESET volta ao
banco 0 pelo hardware, §4.5). Cada hook de inteiro, cada caractere de
`PRINT`/`INPUT` em modo texto e cada operação de arquivo atravessa o
gate (custo no §10.8) — perceptível só em laços apertados de
aritmética inteira ou de impressão, sem mudança de sintaxe nem de
resultado.

A ROM B só existe nesta placa: conectada a PL48, a RAM é sempre de
48 KiB. Se o banner não mostrar `47386 BYTES`, a expansão de RAM não
está respondendo (placa mal encaixada ou solda): é falha de montagem
a diagnosticar pela bancada do §7. Para usar só os 16 KiB originais,
retira-se a PL48 (micro desligado) e o MC-1000 volta ao normal, com a
ROM A instalada internamente.

## 7. Montagem

1. Monte a placa sem os CIs nos soquetes. Confira continuidade do conector:
   cada sinal do §3 até o destino, sem curtos entre pinos vizinhos
   (principalmente +5V pino 1 contra A11 pino 2, e +9V pino 33 contra
   DSB64 pino 34 e /M1 pino 32). Confira em especial o soquete da ROM:
   pino 1 só para BANKSEL1, pino 27 só para BANKSEL0
   (**nenhum dos dois ao +5V**), pino 22 ao GND, pino 20 só para a
   saída do U9 e o pino 18 do conector (~ROMCS) ligado ao +5V da placa.
2. Com a placa **desligada do micro**, alimente-a com 5V de bancada e
   verifique: consumo em repouso baixo, /CS em alto, BANK (Q do U3) em 1
   e BANKSEL0/BANKSEL1 (Q do U15, pontos de teste) em 0 após um pulso de
   /RESET a baixo — o latch da janela nasce em 1 e o de banco nasce em
   00, de propósito.
3. Teste a decodificação fora do micro, com chaves/LEDs ou analisador:
   /CS da SRAM só cai com /MREQ baixo, /RFSH alto e endereço em
   `$4000–$BFFF`, exceto `$8000–$9FFF` com BANK=0; escrever `OUT $80,0`
   (simule /IORQ, /WR, A=$80, D0=0) derruba o BANK; `OUT $80,1` o levanta.
4. Teste a paginação fora do micro (§4.5): simule `OUT ($0A),n` para
   n=0,1,2,3 (/IORQ e /WR baixos, A7–A0=`$0A`, D1D0=n) e confirme
   BANKSEL1/BANKSEL0 assumindo n na queda do /WR, os dois bits juntos,
   sem passar por banco intermediário; D2–D7 em qualquer valor não
   mudam o resultado. Não pode togglar com endereço `$08`, `$09`, `$0B`
   nem `$8A`, nem com /RD no lugar do /WR (leitura), nem em ciclo de
   memória. Pulso de /RESET a baixo limpa os dois bits para 00, venha
   de qualquer banco. O pino 27 do U8 segue BANKSEL0 e o pino 1 segue
   BANKSEL1, direto, sem header nem pull-down no caminho; confira que
   nenhum dos dois está em curto com GND/+5V.
5. Teste a ROM fora do micro, ainda na bancada: o pino 18 do conector
   (~ROMCS) deve estar em nível alto (≈+5V), ligado fixo;
   /CE_ROM (pino 20 do U8) só cai com A15=A14=1 (da CPU), /MREQ e
   /RD baixos, /RFSH alto **e** ~ROMCE alto — force ~ROMCE a baixo e
   confirme que /CE_ROM volta a alto (intertravamento); com /WR baixo no
   lugar de /RD, /CE_ROM não pode cair. Leia alguns endereços de cada
   banco pelo barramento simulado (`OUT ($0A),n` simulado para
   n=0,1,2,3) e confira contra
   `pl48-27c512.bin`: offset `$0000` do banco 0 = byte em `$C000`, o
   banner `MC-1000B` no offset `$1542` do banco 0, e os últimos 97
   bytes (`$FF9F–$FFFF`) idênticos nos quatro bancos. Confira também
   que o pino 22 do U8 está em 0 V e que nenhum pino do soquete recebe
   tensão acima de 5 V em operação.
6. Grave a ROM **antes** de encaixá-la (apagando conforme o tipo: UV ou
   elétrico no gravador, §4.4), verifique no gravador e só então ponha
   no soquete, conferindo o pino 1 e a etiqueta da janela, se UV.
7. Bloco SD ainda na bancada (§10.7): sem cartão, meça +5V no pino 28 do
   CH376S, 3,3 V no contato 4 do soquete microSD e **nenhum** sinal de
   5 V nos contatos do soquete; confira /PCS caindo só em `$08/$09` com
   /IORQ, RSTI alto só durante o /RESET e TXD do CH376S em 0 V (ligado fixo ao GND).
8. Primeiro encaixe no MC-1000 **desligado**, com a ROM gravada e
   verificada no soquete: ligue e o banner deve ser
   `MC-1000B CCE COLOR COMPUTER` / `47386 BYTES` (banco 0). Confira, sem
   cartão e sem fita: `CLEAR2` e `COLUMN 80` ativando de imediato
   (travessias aos bancos 3 e 2), `TEXT` voltando, o `DEBUG` entrando e
   saindo (banco 0) e, com cartão, uma operação SD simples (`LIST ""`)
   — travessia aos bancos 1 e 2 e volta. Se não subir, desligue,
   retire a PL48 e confirme que o MC-1000 normal (ROM A interna, 16 KiB)
   está bem; depois investigue a placa na bancada — nunca insista
   ligando e desligando sem saber por quê.

## 8. Teste no micro

```basic
10 PRINT FRE(0)
20 FOR A=16384 TO 49151 STEP 4096
30 POKE A,165:PRINT A,PEEK(A)
40 NEXT
50 GR6:COLOR=3:CIRCLE 64,96,60
60 TEXT:PRINT "OK"
```

Esperado: banner MC-1000B; `FRE(0)` perto
de 47382; todos os `PEEK` devolvendo 165, inclusive em 32768–40959 (a
janela, em modo texto); o círculo desenhado sem sujeira (prova de que a
SRAM saiu da frente da VRAM) e o valor em 32768 intacto ao voltar ao
texto. Um teste de memória completo (padrões $00/$FF/$AA/$55 e
endereço-como-dado em `$4000–$BFFF`, com o bit 0 em 1) é o passo seguinte
antes de confiar programas grandes à placa.

Teste das rotinas da ROM, **sem cartão e sem fita**: `CLEAR2` retorna
de imediato e uma conta com inteiros exatos confere; `COLUMN 80` entra
no texto monocromático 64×32, `PRINT`/`LIST`/edição funcionam, `TEXT`
volta; `FRE(0)` continua perto de 47382 depois dos dois. `DEBUG` entra
no monitor (banco 0) e volta.

Teste da paginação e dos dois arquivos, já no micro com cartão (só
arquivos do usuário no cartão): `LIST ""`
lista o cartão (travessia aos bancos 1/2 e volta); depois a cópia entre
arquivos —

```basic
PR#3
LOAD "ORIGEM.TXT"
PR#4
SAVE "COPIA.TXT"
10 PR#3
20 INPUT N$,A,B
30 IF PEEK(240)=0 THEN 60
40 PR#4:PRINT N$;A;B
50 GOTO 10
60 PR#3:EXIT
70 PR#4:EXIT
80 PR#0
```

— confere `PR#3` lendo e `PR#4` gravando ao mesmo tempo (o driver reabre
e faz seek a cada troca de `PR#`, transparente) e o `EXIT` fechando só o
arquivo do `PR#` ativo. Compare `COPIA.TXT` com o original no PC. E a
leitura com quantidade, num arquivo qualquer de leitura aberto no
`PR#3`: `INPUT A$,4` lê 4 bytes crus para `A$`, com a quantidade efetiva
em `PEEK(240)`/`PEEK(242)`; `EXIT` de novo num `PR#3`/`PR#4` sem arquivo
dá código 3 em `PEEK(241)` e não para nem reseta. Por fim, o aninhamento:
com `COLUMN 80` ativo, `PR#4` + `SAVE "LOG.TXT"` + `PRINT` gravando em
arquivo dentro do modo texto, e inteiros ativos durante operações de
cartão — tudo tem de voltar ao banco certo (pilha de bancos do gate).

## 9. Riscos e o que conferir antes de ligar

- **Projeto teórico.** Nenhuma placa foi montada ou medida. As equações e a
  pinagem vêm da documentação da comunidade, dos datasheets dos chips e
  do comportamento conhecido da ROM; a temporização (captura de D1D0 na
  queda de /WR, /CS combinacional) é folgada para 3,57 MHz, mas só o
  osciloscópio confirma num exemplar real.
- **Conferir na placa-mãe, com multímetro, antes do primeiro encaixe:**
  +5V no pino 1, GND nos pinos 46/50, +9V no pino 33; DSB64 (34) e ~ROMCS
  (18) em nível baixo sem nada encaixado (se flutuarem, os pull-downs de
  10 kΩ da placa resolvem; se algum estiver alto, pare e investigue).
  Atenção à polaridade do ~ROMCS: apesar do nome, **alto é que suprime** a
  ROM interna. Se num exemplar específico o comportamento medido for o
  contrário do documentado, não encaixe a PL48 até entender o porquê —
  o ~ROMCS dela é fixo em +5V.
- **Conflito de barramento** é o risco principal, em duas frentes: a
  SRAM respondendo fora de `$4000–$BFFF` ou na janela com a VRAM visível, e
  a ROM da placa respondendo junto com a ROM interna. As defesas são o
  ~ROMCS fixo em +5V suprimindo a interna, o intertravamento por ~ROMCE nas duas
  decodificações e o teste de bancada do §7 — inclusive forçar ~ROMCE a
  baixo e ver a ROM se calar. Com osciloscópio, no primeiro uso,
  confira ~ROMCE permanentemente alto e D0–D7 sem níveis intermediários
  (sinal de dois chips brigando) durante o boot. Nunca encaixe ou retire
  a placa com o micro ligado.
- **Sem ROM no soquete** (ou com a ROM apagada/gravada errada) = micro
  sem ROM, porque a interna está sempre suprimida com a placa encaixada:
  tela morta, sem dano esperado, mas não insista. Retire a PL48
  (desligado) para confirmar que o MC-1000 normal está bem.
- **Chip errado no soquete da ROM.** 27C512, W27C512 e SST27SF512 são
  intercambiáveis entre si nesta placa. **Não montar chip de 32 KiB
  (27C256/28C256)**: neles o pino 27 é /WE (aqui dirigido pelo
  BANKSEL0) e o pino 1 é A14 (aqui dirigido pelo BANKSEL1), e faltam
  os bancos 2/3. E 28C512 nem cabe: é DIP-32 (§4.4). Etiqueta no
  soquete e no chip, conferindo a gravação no gravador antes de
  encaixar.
- **OTP e janela UV.** 27C512 plástico sem janela é OTP: grava uma vez
  e não apaga — imagem errada, chip perdido. 27C512 UV com janela
  descoberta apaga devagar com luz ambiente/solar: etiqueta opaca sobre
  a janela depois de gravar e verificar. W27C512/SST27SF512 não têm
  esse problema, mas apagam/gravam com 12–14 V no gravador: selecionar
  o modelo exato no software do gravador, nunca gravar "como 27C512" um
  W27C512 nem vice-versa sem conferir o algoritmo.
- **Fonte:** a placa soma tipicamente ~85–115 mA ao +5V interno, com picos
  de ~215 mA escrevendo no cartão (§4.6). Se a fonte/regulação do exemplar
  estiver cansada (capacitores de 1985), o sintoma é instabilidade geral;
  meça o +5V no conector com a placa encaixada e o cartão em escrita.
- **Aliases das portas `$08/$09`/`$0A` não confirmados**
  (§4.5/§10.2/§10.7): a decodificação parcial da placa-mãe não está
  documentada no projeto. Antes de confiar, escrever/ler em `$08`/`$09` e
  escrever em `$0A` observando vídeo, AY (som/teclado/joystick/cassete) e
  impressora — e o inverso: usar esses dispositivos e confirmar que nem
  o /PCS nem o latch de banco reage. O teste do `$0A` no micro se faz
  escrevendo `OUT 10,0` (banco 0, sem trocar a ROM) observando os
  mesmos dispositivos e BANKSEL0/BANKSEL1 nos pontos de teste, que têm
  de continuar em 00; bancos diferentes de 0 só se exercitam na bancada,
  com o barramento simulado (§7), nunca por `OUT` direto fora do gate. Se A3 selecionar algo
  desconhecido na placa-mãe, as portas do CH376S e do banco têm de
  mudar de endereço; não é ajuste de software.
- **Banco travado ou trocado fora do gate:** quem manda nos pinos
  27/1 do U8 é só o latch da porta `$0A`. Se BANKSEL0/1
  não assumirem o valor escrito na bancada (§7) ou o /RESET não os
  limpar, é falha de solda/latch — comandos SD, `CLEAR2`/`COLUMN` e o
  `DEBUG` dependem da travessia completa entre os bancos.
- **Nível de tensão no cartão** (§10.5): microSD é 3,3 V e não tolera os
  5 V do CH376S alimentado em 5 V. Os três sinais chip→cartão passam pelo
  74LVC125 alimentado em 3,3 V; montar o soquete direto nos pinos do chip
  (erro clássico dos módulos de 5 V sem deslocamento) pode destruir o
  cartão. E o inverso: módulo CH376S pronto de 3,3 V **não** pode ligar
  D0–D7//RD//WR direto neste barramento de 5 V (§10.5).
- **Aquecimento:** SRAM CMOS, ROM CMOS e lógica HC esquentam pouco; caixa
  fechada sem ventilação, como a da EM-1000, é aceitável.
- A ROM é regravável, mas não pelo MC-1000: o pino 22 (/OE/VPP) está
  amarrado ao GND de propósito e não há tensão de programação na placa.
  Atualizar a MC-1000B é tirar o chip, apagar/gravar no gravador e
  recolocar — daí o soquete ser essencial.
- A placa ocupa a única porta de expansão: impressora IP-1000, BlueDrive e
  afins ficam de fora enquanto ela estiver encaixada. Um conector de
  passagem (pass-through) é possível em tese, mas DSB64 de outra expansão de
  memória brigaria com esta — não combine duas expansões de RAM.

## 10. Cartão SD com CH376S (portas `$08`/`$09`; banco na porta `$0A`)

Bloco também **teórico, sem teste em hardware**: tempos, pinagem e
sequências vêm do datasheet WCH CH376DS1 (levantamento em
`~/workspace/projects/pl48-ch376/pesquisa-ch376.md`). O CH376S é um
controlador de armazenamento com firmware FAT12/16/32 embutido: o Z80
conversa com ele por duas portas de E/S e o chip cuida de cartão, FAT,
diretórios e arquivos 8.3. Na PL48 ele serve **só ao cartão microSD**;
os pinos USB (UD+/UD−) ficam desligados e não há conector USB nem VBUS
— acrescentar pendrive depois reabre o orçamento de corrente e o
polyfuse (§4.6), porque um pendrive pode pedir 100–500 mA. O software
do cartão mora na ROM: bootstrap no banco 1 e driver no banco 2
(§4.4); o cartão contém só arquivos do usuário.

### 10.1 Chip, portas e polling

- **U11 — CH376S, SOP-28.** É a única variante com interface paralela de
  8 bits; o CH376T (SSOP-20) só tem SPI/UART e não serve aqui.
- **Porta do banco: `$0A`** (latch de 2 bits do §4.5): é por ela que o
  gate do bloco comum `$FF9F–$FFFF` atravessa para o banco 1 (extensão
  SD/bootstrap) e para o banco 2 (driver) e volta ao banco 0. O BASIC
  em si roda no banco 0; cada operação de cartão é uma travessia pelo
  gate genérico, com interrupções desligadas durante a troca e pilha de
  bancos para o retorno.
- **Portas do chip: `$08` = dados, `$09` = comando/status.** É o A0 do barramento,
  ligado direto ao A0 do chip, que escolhe: A0=0 dados, A0=1
  comando/status. Escrever em `$09` envia um comando; ler `$09` lê o status
  da interface (bit 7 = pedido de interrupção, ativo baixo, espelho do
  pino INT#; bit 4 = busy, ativo alto); ler/escrever `$08` move os bytes de
  entrada/saída do comando.
- **Polling, sem interrupção:** o INT# (pino 1) **não** liga ao /INT do
  conector (pino 21). Ligar brigaria com a IRQ de música do IM1 (vetor
  `$0038`): o handler teria de distinguir a fonte e o INT# fica baixo até
  o software ler o status com CMD_GET_STATUS, gerando interrupções
  repetidas. Operação de arquivo é síncrona por natureza; esperar o bit 7
  do status em loop, **sempre com timeout** (cartão ausente ou chip
  ausente não pode virar loop infinito), é simples e determinístico. O
  INT# ganha só um pull-up de 4,7 kΩ ao +5V e um ponto de teste (TP), útil
  na bancada para ver o chip pedir atenção mesmo sem IRQ.
- **Tempos folgados, sem /WAIT:** o chip pede pulsos /WR ≥30 ns e /RD
  ≥40 ns (a 5 V) e intervalos comando→dado ≥1,5 µs, dado→dado ≥0,6 µs. No
  Z80 a 3,579545 MHz, `OUT (n),A`/`IN A,(n)` levam ~3,07 µs por byte e
  `OTIR`/`INIR` ~4,47 µs/byte — margem de sobra, sem atrasos por software
  entre bytes.

### 10.2 Decodificação das portas (U10 — 74HC688)

Mesmo truque do latch da porta `$80` (§4.2), um segundo comparador:

- Entradas **P = A7..A1** do barramento (P7=A7 pino 17, P6=A6 pino 15,
  P5=A5 pino 13, P4=A4 pino 11, P3=A3 pino 8, P2=A2 pino 6, P1=A1 pino 4)
  e **P0 (pino 2) ao GND** — A0 não entra na comparação, porque é ele que
  separa dados de comando dentro do próprio chip.
- Entradas **Q fixas em `0000100`** para A7..A1, ou seja o endereço-base
  `$08`: Q3 (pino 9) ao +5V; Q7/Q6/Q5/Q4/Q2/Q1 (pinos 18, 16, 14, 12, 7, 5)
  e Q0 (pino 3) ao GND.
- **Enable (pino 1) = /IORQ** do conector (pino 25). Fora de ciclo de E/S o
  comparador está desligado e a saída fica em alto.
- **Saída P=Q (pino 19, ativa baixa) = /PCS** do CH376S (pino 27). /RD e
  /WR do conector (pinos 26/27) vão direto aos pinos RD#/WR# do chip, e
  D0–D7 direto ao barramento. VCC (pino 20) ao +5V com 100 nF, GND
  (pino 10) ao GND.

Como a comparação olha só A7–A0, `OUT ($08),A`, `IN A,($09)` e
`OTIR`/`INIR` com C=`$08` funcionam igual (A15–A8 carregam A ou B nos
ciclos de E/S e são ignorados, como na placa-mãe). Num reconhecimento de
interrupção (/IORQ baixo com /M1 baixo) o endereço poderia, em tese,
coincidir com `$08/$09` e derrubar o /PCS por um instante — inofensivo,
porque /RD e /WR estão altos e o chip não dirige o barramento sem /RD.

Por que `$08/$09`: as portas conhecidas da máquina são `$04/$05`
(impressora), `$10–$12` (80 colunas), `$20/$40/$60` (AY-3-8910) e `$80`
(vídeo/banco). O padrão sugere **decodificação parcial por bits altos na
placa-mãe, mas isso não está confirmado** em nenhum documento do projeto —
o emulador mapeia só os endereços exatos, o que não prova o hardware.
`$08/$09` só acendem A3 (mais o A0 seletor), nenhum bit de seleção
conhecido, então não colidem com dispositivo algum mesmo sob decodificação
parcial por bit. A porta do banco, `$0A` (§4.5, latch de 2 bits), segue o mesmo critério
(A3+A1) e a decodificação completa dos dois comparadores separa `$08`,
`$09` e `$0A` sem ambiguidade. Endereços como `$A0/$A1` só seriam seguros com
decodificação completa confirmada: se o latch de vídeo responder a
qualquer escrita com A7=1, cada comando ao CH376S trocaria o modo de
vídeo. Fica `$08/$09`, e os aliases se conferem em bancada (§10.7) antes
de fechar o layout.

### 10.3 Ligação pino a pino do CH376S (U11, SOP-28)

Pinos do conector entre parênteses. D0–D7 e A0–A7 são os sinais homônimos
do barramento.

| Pino | Sinal | Ligação |
|---:|---|---|
| 1 | INT# | Não ligar ao /INT (21). Pull-up 4,7 kΩ ao +5V + ponto de teste (§10.1) |
| 2 | RSTI | Saída do inversor de /RESET (U4 porta 4, §10.4). Ativo em **alto** |
| 3 | WR# | /WR do conector (27), direto |
| 4 | RD# | /RD do conector (26), direto |
| 5 | TXD | Ligado **fixo ao GND** — seleciona o modo paralelo no reset (§10.4); sem jumper |
| 6 | RXD | Pull-up 10 kΩ ao +5V (garante nível 1 na amostragem do reset); sem uso depois |
| 7 | SD_DI | Saída Y4 do 74LVC125 (U12 pino 11), vinda do DAT0 do cartão (§10.5) |
| 8 | A0 | A0 do barramento (37), direto |
| 9 | V3 | Capacitor de 10 nF ao GND, junto ao pino. **Não** ligar ao trilho de 3,3 V (§10.4) |
| 10 | UD+ | Não ligar (sem USB) |
| 11 | UD− | Não ligar |
| 12 | GND | GND (46/50) |
| 13 | XI | Cristal de 12 MHz + capacitor de 15 pF ao GND (§10.4) |
| 14 | XO | Outro terminal do cristal + capacitor de 15 pF ao GND |
| 15–22 | D0–D7 | D0 (19), D1 (20), D2 (14), D3 (11), D4 (10), D5 (12), D6 (13), D7 (15), direto |
| 23 | SD_CS | Entrada A1 do 74LVC125 (U12 pino 2); pull-up externo 4,7 kΩ ao +3,3 V (a saída é open-drain, §10.5) |
| 24 | ACT# | LED de atividade: +5V → resistor 1 kΩ → LED (ânodo) → ACT# (cátodo). Baixo = comunicação SD ok |
| 25 | SD_DO | Entrada A3 do 74LVC125 (U12 pino 9) → CMD/DI do cartão |
| 26 | SD_CK | Entrada A2 do 74LVC125 (U12 pino 5) → CLK do cartão (clock SPI interno de 6 MHz) |
| 27 | PCS# | Saída P=Q do U10 (§10.2) |
| 28 | VCC | **+5V** da placa (depois do polyfuse), 100 nF junto ao pino |

### 10.4 Modo paralelo, reset, cristal e V3

- **O modo paralelo é amostrado no reset** (power-on ou RSTI): TXD=0,
  WR#=1, RXD=1 (RD#/PCS#/A0 indiferentes). Na placa: TXD ligado fixo
  ao GND, soldado, sem jumper; RXD com pull-up externo de 10 kΩ ao
  +5V (além do interno); WR# é o /WR do barramento, alto durante o reset, e a
  decodificação não pode derrubá-lo porque o enable do U10 é o /IORQ,
  também alto no reset. TXD fora do GND = modo UART e as portas
  `$08/$09` não respondem: confira a solda na bancada.
- **RSTI (pino 2) é ativo em alto** — alto segura o chip em reset; ao
  voltar a baixo, ~35 ms até operar. ⚠️ O datasheet é **inconsistente**: a
  tabela de pinos diz "ativo baixo", mas o texto funcional (§6.5/§8.1) e o
  pull-down interno do pino dizem ativo em alto; vale o texto funcional.
  Não amarrar o RSTI ao +5V "para funcionar": isso segura o chip em reset
  para sempre. Na PL48 quem dirige o RSTI é a porta XOR livre do U4
  (§4.3) como inversor do /RESET do conector (pino 31): RSTI = ¬/RESET, ou
  seja, todo reset do MC-1000 reseta também o CH376S, já com o modo
  paralelo amostrado nas condições acima, e o software reinicializa o chip
  (modo SD + mount) a cada boot — comportamento limpo, ao custo de esperar
  os ~35 ms. Arquivo aberto não sobrevive a reset, como não sobrevive no
  resto da máquina. Alternativa aceitável em protótipo: omitir a ligação,
  deixar o RSTI aberto (pull-down interno) e sincronizar por software com
  CMD_RESET_ALL (`$05`) + espera de 35 ms no início da rotina; o desenho
  da placa é com o inversor.
- **Cristal de 12 MHz** entre XI/XO (pinos 13/14), com um capacitor de
  15 pF de cada terminal ao GND, trilhas curtas e longe do soquete do
  cartão. O datasheet admite 0–22 pF conforme o cristal: escolher um
  cristal cuja capacitância de carga (CL) case com os capacitores
  montados (CL ≈ metade da capacitância de cada lado mais a parasita da
  placa) e conferir a frequência na bancada (§10.7) em vez de tratar
  15 pF como número mágico.
- **V3 (pino 9)** é o nó interno de 3,3 V do chip. Com VCC=5 V, ele leva
  **só** um capacitor de 4,7–20 nF ao GND (montado: 10 nF, junto ao pino).
  Ligar o V3 ao trilho de 3,3 V do cartão é erro: essa ligação é da
  configuração com VCC=3,3 V, que não é a desta placa (§10.5).

### 10.5 Alimentação: chip em 5 V, cartão em 3,3 V (a armadilha)

Há duas maneiras de casar o CH376S com um barramento de 5 V e um cartão de
3,3 V, e a escolha errada destrói hardware:

1. **Módulo pronto típico (chip em 3,3 V):** os módulos CH376S comuns
   trazem regulador de 3,3 V, cristal e header paralelo, com o chip
   rodando em 3,3 V fixo. Ligar D0–D7, /RD, /WR, /CS e A0 desse módulo
   direto no barramento de 5 V do MC-1000 viola o máximo absoluto das
   entradas do chip (VCC+0,5 V = 3,8 V) — o datasheet manda que os
   circuitos ligados não passem de 3,3 V. Muita placa de Arduino faz isso
   e sobrevive pelos diodos de clamp internos, mas não é o especificado e
   não é o desenho desta placa. Para usar um módulo desses seria preciso
   um transceptor bidirecional 74LVC245 no barramento de dados (com
   controle de direção derivado de /RD e /PCS, fonte clássica de glitch e
   conflito) mais deslocamento de /CS//RD//WR/A0 — mais chips, mais risco,
   justamente no barramento que a PL48 já protege com intertravamentos.
2. **Chip em 5 V na própria placa (escolhida):** o CH376S aceita VCC de
   4,3–5,3 V. Alimentado em **5 V**, D0–D7/A0//PCS//RD//WR ligam direto no
   barramento, com lógica 74HC comum e nenhum transceptor: VIH ≥2,0 V e
   VOH ≥ VCC−0,5 V casam com o Z80 e com o resto da PL48. O deslocamento
   de nível fica só onde ele é unidirecional e pequeno — os sinais do
   lado do cartão:
   - SD_CS, SD_CK e SD_DO saem do chip em 5 V e **não** podem ir direto ao
     soquete: o cartão é 3,3 V. Passam por buffers **74LVC125 (U12)
     alimentado em 3,3 V**, cujas entradas toleram 5 V e cujas saídas são
     3,3 V limpos, inclusive o clock SPI de 6 MHz (divisor resistivo
     também deslocaria, mas degrada a borda do clock; não usar).
   - SD_DI (cartão→chip) também passa pelo quarto buffer do U12, embora
     3,3 V já satisfizesse o VIH de 2,0 V do chip: o SD_DI tem pull-up
     interno para o VCC de 5 V do chip, e ligado direto ele puxaria o
     DAT0 do cartão acima de 3,3 V sempre que o cartão estivesse em alta
     impedância. Através do buffer, o lado do cartão nunca vê 5 V.
   - O SD_CS do chip é open-drain com pull-up interno fraco; o pull-up
     externo de 4,7 kΩ ao +3,3 V no lado do chip firma a subida sem
     apresentar 5 V à entrada do buffer.

É a opção mais segura para um barramento de 5 V: nenhum pino de nenhum
chip recebe tensão acima do seu VCC, não há direção de transceptor para
errar, e o único trilho novo é o de 3,3 V do cartão.

**U12 — 74LVC125 (SOIC-14), VCC (pino 14) = +3,3 V, GND (pino 7):**

| Canal | /OE | Entrada | Saída |
|---|---|---|---|
| 1 | pino 1 = GND | pino 2 (A1) = SD_CS do chip (23) | pino 3 (Y1) → DAT3/CS do soquete |
| 2 | pino 4 = GND | pino 5 (A2) = SD_CK do chip (26) | pino 6 (Y2) → CLK do soquete |
| 3 | pino 10 = GND | pino 9 (A3) = SD_DO do chip (25) | pino 8 (Y3) → CMD/DI do soquete |
| 4 | pino 13 = GND | pino 12 (A4) = DAT0 do soquete | pino 11 (Y4) → SD_DI do chip (7) |

Os quatro canais sempre habilitados (/OE ao GND): quem manda no repouso
são os pull-ups do lado do cartão (§10.6). 100 nF entre os pinos 14 e 7,
junto ao chip. Não substituir por 74HC125 alimentado em 3,3 V (entradas
HC não toleram 5 V acima do VCC) nem por 74LVC125 alimentado em 5 V
(saídas de 5 V no cartão — o erro que o buffer existe para evitar).

**Regulador de 3,3 V (U13 — AMS1117-3.3, SOT-223):** entrada (pino 3) no
+5V da placa, depois do polyfuse, com 10 µF ao GND; saída (pino 2 e aba)
é o trilho +3,3 V, com 22 µF ao GND (tântalo, ou o que o datasheet do
exemplar exato pedir para estabilidade) mais 100 nF; pino 1 ao GND. O
trilho alimenta só o soquete microSD, o U12 e os pull-ups do lado do
cartão. Um LDO de 3,3 V para ≥500 mA equivalente serve, conferindo
pinagem e capacitores do substituto — AMS1117 e MCP1700/AP2112 não têm a
mesma pinagem. Dissipação no pior caso: (5−3,3) V × ~100 mA ≈ 0,17 W,
tranquila no SOT-223 com um pouco de cobre na aba.

**Consumo e polyfuse:** ver §4.6 — bloco SD com CH376S ~12 mA típicos
(30 mA máx.), cartão com picos de ~50–100 mA, regulador com ~5–10 mA
quiescentes e U12 abaixo de 1 mA; placa inteira tipicamente ~90–120 mA,
pico de pior caso ~230 mA sobre o +5V do conector. O polyfuse (500 mA hold, baixa resistência) e a meta de ≥4,75 V depois dele estão no
§4.6. Sem conector USB, não há carga de pendrive neste orçamento.

### 10.6 Soquete microSD

Soquete microSD comum (push-push ou de dobradiça), modo SPI, contatos:

| Contato | Sinal do cartão | Ligação |
|---:|---|---|
| 1 | DAT2 | Pull-up 10 kΩ ao +3,3 V (não usado em SPI; não deixar flutuando) |
| 2 | DAT3/CS | Y1 do U12 (CS já em 3,3 V) + pull-up 10 kΩ ao +3,3 V |
| 3 | CMD/DI (MOSI) | Y3 do U12 + pull-up 10 kΩ ao +3,3 V |
| 4 | VDD | +3,3 V do U13, com 10 µF cerâmico + 100 nF junto ao soquete |
| 5 | CLK | Y2 do U12 |
| 6 | VSS | GND |
| 7 | DAT0 (MISO) | Entrada A4 do U12 + pull-up 10 kΩ ao +3,3 V |
| 8 | DAT1 | Pull-up 10 kΩ ao +3,3 V (não usado em SPI) |

A chave de presença do soquete (card detect), se o modelo tiver, fica sem
ligação ou num ponto de teste: o CH376S não tem entrada para ela, e a
presença do cartão se descobre tentando montar (falha = sem cartão ou
cartão ilegível). MicroSD não tem trava de escrita. Formato esperado:
**FAT32** (o chip também lê FAT12/16), partição comum de PC, setor de
512 bytes, cartão de até 32 GB, nomes 8.3 em maiúsculas — é o que o
firmware do chip entende; nome longo criado no PC aparece pelo alias 8.3.

### 10.7 Testes de bancada do bloco SD

Na ordem; não pular para o cartão antes dos níveis. Tudo com a placa
desligada ao encaixar/desencaixar cartão.

1. **Sem energia:** continuidade do §10.3/§10.6 ponto a ponto; nenhum curto
   entre +5V, +3,3 V e GND; TXD do CH376S em continuidade com o GND;
   conferir que nenhum contato
   do soquete microSD tem continuidade com o +5V — os únicos caminhos para
   o soquete são o trilho de 3,3 V e as saídas do U12. Conferir também o
   soquete da ROM (§7, passo 1): pinos 1/27 só para BANKSEL1/BANKSEL0,
   pino 22 ao GND.
2. **Trilhos, ainda sem cartão:** alimentar a placa na bancada e medir: +5V no pino 28 do CH376S; 3,3 V
   (3,2–3,4 V) no contato 4 do soquete e no pino 14 do U12; V3 (pino 9)
   em torno de 3,3 V sem carga; consumo em repouso compatível com §4.6.
3. **Decodificação:** com chaves/LEDs, analisador ou osciloscópio, /PCS
   (pino 19 do U10 / pino 27 do U11) só cai com /IORQ baixo **e**
   A7–A1=`0000100`, igual para A0=0 e A0=1 (`$08` e `$09`); não cai em
   `$00`, `$0A`, `$0C`, `$18`, `$28`, `$48`, `$88` nem em ciclo de memória.
   E o inverso: o /EQ0A do latch de banco (§4.5) só cai em escrita a
   `$0A` exato — não em `$08`/`$09`/`$0B`, não em leitura, não em ciclo
   de memória; `OUT ($0A),n` simulado para n=0..3 põe
   BANKSEL1/BANKSEL0=n, o /RESET limpa os dois bits e os pinos 27/1 do
   U8 seguem BANKSEL0/BANKSEL1 direto.
   Conferir RSTI alto só enquanto /RESET estiver baixo e baixo em operação
   (se ficar alto, o chip está preso em reset — rever §10.4, não amarrar
   ao +5V); TXD em 0, RXD em 1 e /WR em 1 no instante em que o reset é
   liberado (condições de amostragem do modo paralelo).
4. **Aliases da placa-mãe (o ponto não confirmado):** já no micro, escrever
   e ler padrões em `$08/$09` observando a tela (modo/borda não podem
   mudar), o AY (sem som espúrio, teclado/joystick/cassete normais) e a
   impressora (sem strobe). Escrever `OUT 10,0` em `$0A` (banco 0, sem
   trocar a ROM no meio do teste) observando os mesmos dispositivos e
   BANKSEL0/BANKSEL1 nos pontos de teste: eles têm de continuar em 00 e
   só podem responder ao `$0A`. E o inverso: usar vídeo
   (`OUT $80`), AY e impressora normalmente e confirmar no osciloscópio
   que o /PCS não cai e os BANKSEL não toggla. Se qualquer acesso a
   `$08/$09`/`$0A` perturbar outro dispositivo, A3 seleciona algo
   desconhecido na placa-mãe: parar e mudar o endereço das portas no
   desenho (U10/U14 e software), não contornar por software.
5. **Níveis:** no osciloscópio, D0–D7, A0, /PCS, /RD e /WR com excursão de
   0 a ~5 V; do lado do cartão, CS/CLK/CMD/DAT0 com excursão de 0 a
   ~3,3 V e **nunca** acima disso, primeiro sem cartão e depois com cartão
   (inserido com o micro desligado). Clock de ~6 MHz no contato 5 durante
   uma operação; cristal de 12 MHz oscilando (ponta 10× no XO, sabendo que
   a ponta carrega o oscilador — o teste de presença do passo 6 é a prova
   funcional).
6. **Primeiro teste de presença — CMD_CHECK_EXIST:** sem cartão mesmo, no
   BASIC:
   `OUT 9,6:OUT 8,87:PRINT INP(8)` deve imprimir **168** (`$06` = comando,
   `$57`=87 entra, o complemento `$A8`=168 sai). Repetir com outros valores
   (`OUT 8,0` → 255; `OUT 8,255` → 0) para provar que não é leitura presa.
   Se falhar: TXD soldado ao GND? RSTI baixo em operação? /PCS caindo? cristal
   oscilando? Sem a placa, a leitura tende a flutuar/255 e o teste reprova
   — é assim que o software detecta a expansão.
7. **Cartão:** microSD formatado em **FAT32** no PC, com um arquivo
   conhecido de nome 8.3 — **só arquivos do usuário**. Inserir com o
   micro desligado,
   ligar e exercitar pelo BASIC (§10.8): `LIST ""` mostra o diretório;
   salvar um programa pequeno com `SAVE "TESTE.BAS"`, desligar, conferir
   o arquivo no PC (tamanho e conteúdo), religar e `LOAD "TESTE.BAS"` de
   volta. Medir o +5V no conector e o 3,3 V no soquete durante uma
   escrita longa, e a queda no polyfuse (§4.6). Conferir que `FRE(0)`
   não cai depois da primeira operação de cartão (driver em ROM, §6).
8. **Regressão e paginação:** repetir o teste do §8 (RAM, janela/VRAM,
   banner, `CLEAR2`/`COLUMN`, cópia `PR#3`→`PR#4`,
   `INPUT A$,n`, `PRINT` em arquivo dentro do modo texto) e usar
   teclado, som, joystick e impressora com o cartão presente — nada
   pode ter mudado fora das portas `$08`/`$09`/`$0A`. No osciloscópio,
   durante operações de cartão, texto e inteiros, os pinos 27/1 do U8
   (A14/A15 do chip) alternam entre os bancos 0–3 com /CE_ROM alto no
   instante da troca e D0–D7 sem níveis intermediários; o `DEBUG` entra
   e sai (banco 0) depois de operações de cartão, e entrar nele fecha
   os dois arquivos sequenciais antes do monitor.
9. **Regra de uso, desde o primeiro teste: nunca trocar o cartão com
   arquivo aberto** (nem durante escrita, nem com `PR#3`/`PR#4` ativo).
   Fechar os dois arquivos antes (`EXIT` em cada `PR#`); o procedimento
   seguro é desligar o micro para trocar o cartão e deixar o boot
   remontar. Trocar com arquivo aberto corrompe o FAT — o chip
   mantém um único arquivo aberto por vez (o driver reabre e faz seek
   ao alternar entre os dois arquivos do BASIC) e o tamanho só é
   gravado no fechamento.

### 10.8 O que o BASIC enxerga (resumo das sintaxes)

Sintaxes do SD e das rotinas da ROM. A regra é uma
só: **nome entre aspas ou expressão string = cartão SD; nome nu sem
aspas = fita**, como sempre foi. A expressão string vale em todos
os contextos do literal: `SAVE A$`, `SAVE "PROG"+".BAS"`,
`LOAD N$`, `SAVE* AB,M$`, abertura `PR#3`/`PR#4` por expressão e
diretório por expressão (`SAVE D$` com `D$="/PASTA"`, `LOAD N$`
com `N$=".."`). Nome avaliado inválido/vazio/longo não para o
BASIC (`PEEK(240)` = 0; código 6 arquivo, 8 diretório/caminho);
expressão não-string dá `?TI` sem operar. E `PR#` escolhe o dispositivo: `PR#0` tela, `PR#1` impressora,
`PR#2` tela + impressora, **`PR#3` arquivo SD 1** e **`PR#4` arquivo
SD 2**; acima de 4, `?PI ERRO`. `PR#0`/`PR#1`/`PR#2` **não fecham** os
arquivos; `PR#3`/`PR#4` persistem no prompt. O detalhe completo está nos
manuais do BASIC e de referência da ROM; aqui fica só o resumo que
interessa ao hardware:

| Sintaxe | Efeito |
|---|---|
| `PR#3`/`PR#4` + `SAVE "NOME"` | Cria/trunca o arquivo daquele `PR#` e deixa aberto para saída; `PRINT` e `LIST` numérico gravam nele, byte a byte como iriam para a tela |
| `PR#3`/`PR#4` + `LOAD "NOME"` | Abre o arquivo daquele `PR#` para leitura; `INPUT` lê os campos dele |
| `INPUT A$,n` / `INPUT A$,(N*2)` | Com `PR#3`/`PR#4`, lê `n` bytes do arquivo ativo para a string `A$` (binário, inclusive zero); `INPUT A$,B` continua sendo duas variáveis |
| `EXIT` (com `PR#3`/`PR#4`) | Fecha só o arquivo do `PR#` ativo, volta ao `PR#0` e a execução continua; sem arquivo nesse `PR#`, código 3 em `PEEK(241)`, sem parar. `EXIT` sem `PR#3`/`PR#4` é o warm reset de sempre |
| `SAVE "NOME.BAS"` / `LOAD "NOME.BAS"` (sem `PR#3`/`PR#4`) | Grava/lê o programa BASIC no cartão, no diretório atual |
| `SAVE A$` / `LOAD N$` / `SAVE "PROG"+".BAS"` | Idem ao literal, com o nome vindo da expressão string (variável, concatenação, função); também com `PR#3`/`PR#4` e para diretório (`SAVE D$`, `LOAD N$` com `".."`) |
| `SAVE NOME` / `LOAD NOME` (nome nu, sem aspas) | Fita, sem mudança (nome de até 5 caracteres) |
| `SAVE* AB,"ARQ.BIN"` / `LOAD* AB,"ARQ.BIN"` / `SAVE* AB,M$` | Grava/lê dados de matriz no cartão (nome literal ou expressão) |
| `TLOAD "JOGO.BIN"` | Carrega bloco binário do cartão (cabeçalho com início `$0100`) e executa em `$0200`, como o TLOAD de fita |
| `TSAVE "ARQ.BIN",endereço,tamanho` | Grava bloco binário no cartão; nome literal entre aspas (não expressão string), endereço e tamanho são expressões; último comando da linha |
| `TLOAD` (sem aspas) | Fita, sem mudança |
| `LIST ""` / `LIST "*"` | Lista o diretório atual na tela, subdiretórios com `<DIR>`; `PEEK(240)` = quantidade de entradas. Padrão como `"*.BAS"` dá `?SN ERRO` |
| `SAVE "/PASTA"` (sem `PR#3`/`PR#4`) | Cria o subdiretório `PASTA` no diretório atual, sem entrar |
| `LOAD "/PASTA"` / `LOAD ".."` (sem `PR#3`/`PR#4`) | Entra no subdiretório / sobe ao diretório pai (um nível por vez) |
| `CLEAR2` / `COLUMN 80` / `COLUMN 32` | Ativam inteiros/texto **da ROM** (bancos 3/2), de imediato; não baixam o himem (§6) |
| `DEBUG` | Monitor integral do banco 0; fecha os dois arquivos sequenciais antes de entrar |

**Dois arquivos ao mesmo tempo:** um lendo e outro gravando (cópia
`PR#3`→`PR#4`, §8). O CH376 mantém um único arquivo aberto por vez; ao
alternar de `PR#`, o driver (banco 2) fecha, reabre o outro e faz seek
para a posição salva — transparente para o programa. Operações SD não
sequenciais (programa, matriz, `TSAVE`/`TLOAD`, `LIST` de diretório,
criar/entrar em diretório) **fecham os dois arquivos antes** de
executar; o `DEBUG` também. `CLEAR2`/`COLUMN` não são operações de
cartão e não fecham arquivo nenhum.

**O cartão contém só programas, dados e arquivos do usuário**, em
qualquer diretório: driver, inteiros e texto estão na ROM, e a
primeira operação de cartão não limpa variáveis.

**Erro de SD não para o BASIC**: sem placa, sem cartão, arquivo não
encontrado etc. apenas atualizam **`PEEK(240)`** (`$00F0`,
resultado/quantidade: 1 = sucesso, 0 = falha/não encontrado; no
`LIST ""` e no `INPUT A$,n`, a quantidade), **`PEEK(241)`** (`$00F1`,
código 0–8: 0 sem erro, 1 sem cartão/chip, 2 não encontrado,
3 sem arquivo aberto ou modo errado, 4 EOF/campo de `INPUT`
inválido, 5 já existe, 6 arquivo inválido ou quantidade negativa no
`INPUT A$,n`, 7 erro genérico de leitura/escrita/timeout/fechamento,
8 diretório inválido/sem pai/caminho longo) e **`PEEK(242)`/`PEEK(243)`**
(`$00F2`/`$00F3`, quantidade de bytes lida na última operação, byte
baixo/alto), e a execução continua — nunca trava, porque todo polling
do driver tem timeout (§10.1). E vale a regra do §10.7: cartão só se
troca com os dois arquivos fechados, de preferência com o micro
desligado.

### Ocupação de cada página da EEPROM (27C512, 4 × 16.384 B = 65.536 B)

Imagem `pl48-27c512.bin`: CRC32 `f854b6fe`, SHA-256
`8036c09ac94be9cc0279c29ea9b3845e1040180ee2e27d2f8465df4fa06dd107`.
Os quatro bancos são a ROM B. O bloco comum `$FF9F–$FFFF` (gate/IRQ,
95 B usados de 97) é idêntico nos quatro bancos e contado em cada
página. Os bancos 1 a 3 contêm o bootstrap/driver/texto/inteiros, o
tokens novos `$E0–$E7`, o bloco comum e área livre apagada (`$FF`)
para rotinas novas — 37.398 B livres no total. Toda chamada de extensão ao interpretador/ROM
principal atravessa o gate para o banco 0 e retorna pelo mesmo gate.

| Página/banco | Conteúdo | Janela | Chip | Bytes |
|---|---|---|---|---:|
| 0 (principal) | MC-1000B principal + `DEBUG` + gráficos/`CIRCLE` + residente 779/820 (folga fragmentada 41) + hooks + stub `KEY_BEEP` | `$C000–$FF9E` | `$0000–$3F9E` | 16.287 |
| 0 | bloco comum (gate/IRQ) | `$FF9F–$FFFF` | `$3F9F–$3FFF` | 97 |
| 0 | **total / livre** | | | **16.384 / 0** (folga interna: residente 41 + stubs de token 15 + comum 2) |
| 1 (E/S + extensão SD) | rotinas Centronics/RS-232/PS/2 | `$C000–$C911` | `$4000–$4911` | 2.322 |
| 1 | tokens novos `$E0–$E7` (matcher/`LIST`/despacho) | `$D000–$D15A` | `$5000–$515A` | 347 |
| 1 | bootstrap SD (hooks, classificação/avaliação de nome por expressão) | `$F1BD–$F524` | `$71BD–$7524` | 872 |
| 1 | bootstrap SD, parte na área gráfica | `$F626–$F874` | `$7626–$7874` | 591 |
| 1 | livre `$FF` p/ rotinas novas | `$C912–$CFFF`, `$D15B–$F1BC`, `$F525–$F625`, `$F875–$FF9E` | trechos | 12.155 |
| 1 | bloco comum | `$FF9F–$FFFF` | `$7F9F–$7FFF` | 97 |
| 1 | **total / livre** | | | **16.384 / 12.155** |
| 2 (driver + texto) | driver SD CH376 XIP | `$C000–$CDC3` | `$8000–$8DC3` | 3.524 |
| 2 | texto `COLUMN` XIP | `$CDC4–$D36F` | `$8DC4–$936F` | 1.452 |
| 2 | livre `$FF` p/ rotinas novas | `$D370–$FF9E` | `$9370–$BF9E` | 11.311 |
| 2 | bloco comum | `$FF9F–$FFFF` | `$BF9F–$BFFF` | 97 |
| 2 | **total / livre** | | | **16.384 / 11.311** |
| 3 (inteiros) | inteiros `CLEAR2` XIP | `$C000–$C932` | `$C000–$C932` | 2.355 |
| 3 | livre `$FF` p/ rotinas novas | `$C933–$FF9E` | `$C933–$FF9E` | 13.932 |
| 3 | bloco comum | `$FF9F–$FFFF` | `$FF9F–$FFFF` | 97 |
| 3 | **total / livre** | | | **16.384 / 13.932** |
| **Chip inteiro** | | | `$0000–$FFFF` | **65.536** |

CRC32 por banco: 0 `b4d30a38`, 1 `1170cc7c`, 2 `a0f6236b`,
3 `85253b76`. Conta do residente: 779 B usados de 820 B de capacidade
fragmentada (folga 41 B), mais 15 B fragmentados nos stubs de token do
banco 0; bloco comum 95/97 (folga 2 B). Livre para
rotinas novas: 12.155 + 11.311 + 13.932 = **37.398 B**. Rotina nova em
banco de extensão entra pelo gate genérico e volta ao banco 0 pelo
mesmo gate para chamar o interpretador; o limite prático é o bloco
comum (folga de 2 B), não a EEPROM.

### Desempenho: custo do gate e onde ele aparece

Uma travessia completa do gate (ida e volta, sem o handler) custa
**302 ciclos** — stub, `gate_in`, retorno e `gate_ret` — contra 27
ciclos de um `CALL`+`RET` direto: **275 ciclos a mais por travessia**
(~77 µs a 3,57 MHz). BASIC comum no banco 0 não atravessa o gate.
Travessias por operação: `PR#`, 1 por comando; prompt `PR#1`/`PR#2`, 1
por prompt; boot, 1; operação inteira `AB%`/`AB!` e comando SD, 1–2
por operação; `INPUT A$,n`, em bloco, sem travessia por byte;
caractere de `PRINT` para arquivo, 1 por caractere (driver, buffer de
16 B com flush por linha); caractere para tela `COLUMN`, 1 por
caractere (texto). O despacho tela/impressora/arquivo do caractere de
`PRINT` mora no residente do banco 0 (`char_fast`, 29 B).

### Compatibilidade com a ROM A e divergências conhecidas

Programas BASIC escritos para a ROM A rodam na B com a mesma saída
(bateria A→B nos testes: laços, strings, arrays, `DATA/READ`, `GOSUB`,
`ON GOTO`, funções, zonas/`TAB`); tokens, tabela de saltos `$C000`,
pontos de chamada, hooks `JOB/JOBM`, modo de jogo/`TLOAD`, formato de
fita, `PR#0/1/2`, `DEBUG`, warm reset e `USR` livre preservados.
Extensões (`PR#3/PR#4`, `CLEAR2`, `COLUMN`, SD) não alteram programa
que não as usa. Divergências conhecidas, declaradas:

- `FRE(0)` com `CLEAR2` ativo mede 47.370, não 47.382 (pilha do gate
  na avaliação; himem e variáveis intactos).
- Registradores alternativos (`EXX`/`EX AF,AF'`) são área de trabalho
  do gate/trampolins: código de máquina chamado via `USR`/`CALL` não
  deve contar com eles preservados através de chamadas à ROM que
  atravessem bancos.
- Trampolins em RAM `$00D2–$00DE` e continuação `$00DF–$00EA` são
  sobrescritos transitoriamente durante `INPUT`/operadores; estado em
  `$006B–$006F`, `$019B–$01FA` e buffers SD são área de sistema da B.
- `CLEAR` sem argumento e `CLEAR:` seguem a semântica da ROM base
  (`?FO`); `CLEAR2:` consome o resto da linha.


## Fontes

- Pinagem da porta de expansão e sinais DSB64, ~ROMCS (alto suprime a ROM
  interna, uso pela placa CP/M) e ~ROMCE:
  https://ccemc1000.blogspot.com/2022/06/porta-de-expansao.html e
  https://sites.google.com/site/ccemc1000/hardware/porta-de-expans%C3%A3o
- EM-1000 e o defeito de não honrar a comutação VRAM/RAM da porta `$80`:
  https://sites.google.com/site/ccemc1000/hardware/perif%C3%A9ricos
- Modificação interna de 64 KiB, banner de 47386 bytes, VRAM de 8 KiB:
  https://sites.google.com/site/ccemc1000/hardware/mods e
  https://www.victortrucco.com/Diversos/MC1000/MC1000
- Mapa de memória, porta `$80`, sonda de RAM do boot: análise da ROM
  MC-1000A (manual de referência da ROM, capítulo 1).
- 27C512 (pinagem DIP-28: A15 no pino 1, A14 no pino 27, /OE/VPP no pino
  22, /CE no pino 20; acesso, correntes, apagamento UV de 2537 Å com
  dose mínima de 15 W·s/cm², ~15–21 min): datasheets AT27C512R (Atmel,
  OTP), AM27C512 (AMD), M27C512 (ST) e TMS27C512 (TI):
  https://eu.mouser.com/datasheet/2/268/doc0015-1280148.pdf e
  https://www.dessy.ru/include/images/ware/pdf/2/27c512.pdf e
  https://radioizba.ru/cat/PIC/410N1057000.pdf
- W27C512 (Winbond, EEPROM 64K×8 de mesma pinagem, apagamento elétrico
  do chip inteiro em ~100 ms com 14 V em /OE/VPP e A9, gravação a 12 V,
  acesso de 45–120 ns, leitura máx. 30 mA): datasheet Winbond:
  https://radiolux.com.ua/files/pdf/W27C512.pdf
- SST27SF512 (SST, flash MTP 64K×8 DIP-28 de mesma pinagem, apagamento
  elétrico em ~100 ms, acesso de 70/90 ns, ativa típ. 20 mA):
  datasheet SST S71152:
  https://media.ic-find.com/datasheets/6ab93b68a6e8818b78f02f2a600cbcbe.pdf
- CAT28C512/X28C512 (EEPROM 64K×8 em DIP-32; não montar, §4.4):
  datasheet Catalyst/ON Semiconductor:
  <https://www.mouser.com/datasheet/2/308/on semiconductor_cat28c512-d-1194844.pdf>
- Gravadores da família TL866 (suporte a 27C512, SST27SF512 e família
  W27C de apagamento elétrico, tempos de gravação): manual do TL866:
  http://atari8.us/Atari%208-bit%20Computers/Collections/Utilities/Roms/TL866_Instructions.pdf
- CH376S: WCH, *CH376 Datasheet (I)* (CH376DS1) versão 1A — pinagem
  SOP-28, interface paralela, seleção de modo no reset, comandos FAT,
  tempos e circuitos de aplicação 5 V/3,3 V. Levantamento completo em
  `~/workspace/projects/pl48-ch376/pesquisa-ch376.md`.

## 11. RS-232, Centronics e teclado PS/2 (portas $0B–$0F)

Bloco de E/S da placa, decodificado por comparador 74HC688
(A7–A3=`00001`, enable /IORQ) + 74HC138 (A2–A0): só bits A3–A0
acendem, mesmo critério anti-alias das portas $08–$0A.

- **PS/2 ($0B)**: mini-DIN6 fêmea (1 DATA, 3 GND, 4 +5V, 5 CLK,
  blindagem ao GND), linhas open-collector com pull-ups de
  4,7 kΩ, 2N7002 puxando DATA/CLK para baixo sob comando do
  latch de escrita, clamps BAV99, +5V do teclado com polyfuse
  próprio de 500 mA. Leitura devolve os níveis DATA/CLK.
- **Centronics ($0C/$0D)**: DB25 fêmea pinagem PC (1 /STROBE,
  2–9 D0–D7, 10 /ACK, 11 BUSY, 12 PE, 13 SELECT, 14 /AUTOFD,
  15 /ERROR, 16 /INIT, 17 /SELECTIN, 18–25 GND), latch de dados
  74HC374, controle por latch + inversores (bit=1 afirma o
  pino), status por buffer 74HC244 sem inversão, série de 47 Ω
  e pull-ups de 4,7 kΩ no status. `PR#1`/`PR#2` imprimem nela.
  Cabo para a impressora: DB25 macho × Centronics 36 macho,
  padrão de PC (15→32, 16→31, 17→36, demais pino a pino),
  blindado, 1,5–2 m — montagem no manual de montagem.
- **RS-232 ($0E/$0F)**: UART TL16C550C TQFP-48 com cristal SMD de
  1,8432 MHz (300–115200 baud exatos), acesso indexado ($0E
  índice, $0F registrador), dois MAX232 cobrindo TXD/RXD/RTS/CTS
  e DTR/DSR/DCD, RI por divisor + clamp, DB9 macho DTE
  (1 DCD, 2 RXD, 3 TXD, 4 DTR, 5 GND, 6 DSR, 7 RTS, 8 CTS,
  9 RI). Interrupção da UART não ligada: polling, como o SD.

Software na ROM: rotinas de 2.322 B no banco 1 ($C000–$C911),
mailbox em $02D0–$02FF via USR, editor PS/2 opcional. Consumo do
bloco: UART ~3–8 mA, MAX232 ~10–20 mA, lógica ~3–8 mA, teclado
30–80 mA; placa inteira tipicamente 130–230 mA, pico ~375 mA —
polyfuse principal de 750 mA hold. Placa de 140 × 105 mm, 2 camadas,
montagem SMD (lógica 74HC em SOIC, SRAM TSOP-I-28, UART TQFP-48,
MAX232 SOIC, cristais SMD, passivos 0805), ROM DIP-28 em soquete;
DB25/DB9/microSD na borda norte, PS/2 na borda leste, expansão na
borda sul. Montagem, testes e cabo:
`pl48-manual-montagem.md`. Esquemático, layout e arquivos de
fabricação: pacote `pl48-fabricacao.zip`.
