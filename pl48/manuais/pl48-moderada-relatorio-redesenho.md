# PL48 rev C — relatório do redesenho moderado

Redesenho da placa de expansão do CCE MC-1000 no cenário moderado:
componentes baratos e soldáveis à mão. Publicado na release v0.05 do MC 1000 Life, junto do pacote de fabricação `pl48-moderada-fabricacao.zip`.
Preparado por Marcelo Coelho Silva.

## O que mudou

| Bloco | Rev C |
|---|---|
| UART | 16C550 **DIP-40 largo em soquete** (TL16C550CN ou PC16550D, pinagem idêntica conferida nos datasheets). Escolha DIP-40 sobre PLCC-44: soldabilidade, soquete permite trocar peça remarcada, lote AliExpress mais barato. CS0/CS1=+5V, /CS2=decode, /RD1//WR1 usados, RD2/WR2=GND, /ADS=GND, BAUDOUT→RCLK, MR=¬/RESET, DDIS sem uso (polaridade diverge entre datasheets) |
| Cristal UART | **11,0592 MHz SMD 5032** (CL 15–20 pF, carga 22 pF ×2). XIN dentro do especificado: TL16C550C máx. 16 MHz a 5 V, PC16550D máx. 24 MHz. Divisores ×6, bauds 300–115200 exatos |
| ROM | Flash **SST39SF040 PLCC-32** (-55/-70) em soquete THT. Primeiros 64 KiB: A0–A13 CPU, A14=BANKSEL0, A15=BANKSEL1 (4 bancos de 16 KiB preservados), A16=A17=A18=GND, /CE do decodificador, /OE=GND, /WE=+5V (write-inhibit confirmado no datasheet) |
| RAM | **62256 DIP-28 largo (600 mil) em soquete**, ≤100 ns, pinagem JEDEC. Evitar skinny 300 mil e CY62256 (endereços permutados). Risco de remarcação declarado: testar peça a peça |
| SD/USB | **Módulo CH376S pronto** em header fêmea 2×8 na borda leste, corpo para fora: ganha USB-A, somem chip, cristal 12 MHz e slot microSD da placa. Exige variante com **slot SD + interface paralela completa** no header e jumper P_S em paralelo (TXD=GND no power-on); HW-252A só-USB e módulos só-UART/SPI não servem |
| Níveis do módulo | Módulo pode rodar o chip a 3,3 V (entradas não toleram 5 V) ou 5 V conforme jumper. Barramento de dados via **74LVC245** (U33, VCC 3,3 V, DIR=/RD, /OE=/PCS, entradas toleram 5 V) e controles /CS//RD//WR/A0 via **74LVC125** (U12, VCC 3,3 V); /INT com pull-up 4,7 kΩ para 3,3 V; AMS1117-3.3 alimenta U12/U33. Funciona nos dois casos |
| PS/2 | Mini-DIN6 **genérico through-hole**, geometria de footprint mantida (colunas ±2,75 mm, fileiras 2,6 mm, abas ±5,5 mm) |
| RS-232 | MAX232 genérico (UMW SP232EEN/MAX232ESE) SOIC-16 ×2 |
| Lógica | 74HC SOIC inalterada; DB25/DB9 inalterados; conector 50 vias continua placeholder 2×25 |

## Tamanho final

**140 × 105 mm, 2 camadas.** A meta de 100 × 100 mm (promo JLCPCB) foi
tentada com posicionamento completo sem sobreposições, mas o roteamento
automático estabilizou em 14 itens sem rotear (0 violações) e não
fechou; a placa foi ampliada para 140 × 105 mm espalhando as colunas de
lógica, e o roteamento fechou nesse tamanho. DB25/DB9 na borda norte,
PS/2 e módulo CH376S na leste, expansão de 50 vias na sul, UART DIP-40
na coluna oeste, SRAM DIP-28, flash PLCC, lógica no centro/leste, furos
M3 nos cantos.

## Custo estimado recalculado (1 / 5 / 10 conjuntos)

**R$ 675 / R$ 977 / R$ 1.665**, sem o conector de 50 vias (detalhe por
item, lojas e links em `bom-compra.csv`; câmbio R$ 5,68/US$, pedidos
AliExpress ≤ US$ 50 no Remessa Conforme, fretes estimados para o CEP
29290-000). A placa de 140 × 105 mm sai da faixa promocional de
100 × 100 mm e entra estimada em R$ 110/110/160 com frete e impostos.
Comparativo: cenário moderado estimado na análise em R$ 585/885/1.556;
a diferença é a placa maior e o deslocamento de nível do módulo
(74LVC245/125).

## Verificações feitas

- Netlist: 124 componentes, 175 redes, nenhuma rede de pino único.
- Esquemático: ERC equivalente 0 conflitos de tipo de pino, 0 pinos de
  entrada/alimentação sem conexão; BOM 47 linhas/128 itens.
- Posicionamento: 0 sobreposições fixo-fixo e 0 móveis restantes.
- Roteamento (Freerouting): 0 itens sem rotear, 0 violações
  (passagem 8, score 1000); 4.292 trilhas, 3.762 vias de 0,5/0,25 mm
  (inclui costura densa dos pours GND nas duas faces), larguras
  0,18/0,30/0,40 mm.
- DRC final: 0 violações de clearance, largura, furo ou borda;
  restam avisos de serigrafia/courtyard/biblioteca (62/59/53/21/127)
  e **2 itens desconectados, ambos fragmentos do pour GND da face
  superior sem pad** — nenhum pad GND isolado; fragmentos
  eletricamente inertes, declarados.

## ROM B continua funcional e compatível com a nova placa

A imagem vigente da ROM B é `pl48-27c512.bin` CRC32 `3e3fb788`
(bancos `54882ee0`/`866d7183`/`49dc94ed`/`1a076367`, cristal UART
de 1,8432 MHz), já com a fila completa: `INKEY$` (`$E8`), 6 vetores
avulsos, `FRE(1)`–`FRE(5)`, LIST com filtro/nome exato,
`EXIT [N]`, `KILL`/`RENAME`/`COPY`/`MOVE` (`$E9`–`$EC`) e o
despachante `B_EXT`. Para o cristal novo da rev C, o único ajuste é
em `io_inc.asm`: tabela de divisores ×6 (`2304,1152,576,288,144,72,
36,18,12,6` para 300–115200), divisor padrão de 9600 de 12 para 72
nos dois pontos de init, e a **função 20 preserva a unidade
externa** (divisor como para 1,8432 MHz) multiplicando por 6
internamente — programas existentes não mudam. Geração
reproduzível: `build_inc.py --revc` no projeto `pl48-incorporada`
gera a variante `io_inc_revc.asm` de `io_inc.asm` por substituições
exatas conferidas (a fonte de 1,8432 MHz não é alterada e o build
sem argumentos continua gerando `3e3fb788`). Imagem rev C
`pl48-rom-b.bin`, 65.536 bytes, CRC32 **`68097ee8`**; bancos
0 `dd311900`, 1 `b0627fa5`, 2 `49dc94ed` e 3 `1a076367` — bancos
2 e 3 byte-idênticos aos da imagem padrão; a E/S do banco 1 ocupa
2.989 B na rev C (2.983 B na padrão). Bloco comum idêntico nos
4 bancos (95 de 97 B); livres nos bancos 1–3: 27.895 B na rev C
(27.901 B na padrão).

Testes em emulador sobre as duas imagens (portas simuladas, BASIC
de verdade), todos verdes: 1.259/1.259 checks por imagem, cobrindo
`INKEY$`, vetores avulsos, `FRE`/`LIST` com filtro/`EXIT [N]`/
`KILL`/`RENAME`/`COPY`/`MOVE`, `B_EXT`, E/S (Centronics, UART em
todos os índices de baud com divisores ×6 na rev C, PS/2 ABNT2),
`PR#5`, `INP`/`OUT`/`WAIT`, SD/FAT, paginação/`DEBUG`/`PR#3`/`PR#4`
e regressão (`FRE(0)` 47.382 no boot, 47.370 com `CLEAR2`).

Compatibilidade elétrica/lógica ROM B × placa nova:

- **Mapa de portas inalterado**: $08/$09 CH376, $0A banco, $0B PS/2,
  $0C/$0D Centronics, $0E/$0F UART (índice/registrador). Sintaxe
  `PR#3/PR#4/PR#5` e `INP/OUT -1` (RS-232) / `-2` (PS/2) inalteradas.
- **Flash × paginação**: A14/A15 = BANKSEL0/1 reproduzem os 4 bancos
  de 16 KiB da imagem; A16–A18 em GND fixam os primeiros 64 KiB;
  /WE em +5V inibe escrita; tempos -55/-70 ns folgados para o ciclo
  de 3,57 MHz.
- **SRAM DIP × mapa 48 KiB**: 62256 de 32 KiB no mesmo decode
  $4000–$BFFF somada aos 16 KiB internos; ≤100 ns folgado.
- **Módulo CH376S × driver**: interface paralela D0–D7/A0//CS//RD//WR/
  /INT é a mesma que o driver espera nas portas $08/$09; modo
  paralelo exige jumper P_S (TXD=GND) no power-on.
- **Níveis**: deslocamento 74LVC245/125 cobre módulo com chip a
  3,3 V ou 5 V; /INT com pull-up para 3,3 V.
- **Timing UART**: XIN 11,0592 MHz dentro do especificado dos dois
  chips; bauds exatos com divisores ×6.

Incompatibilidades encontradas e resolvidas no redesenho: (1) níveis
3,3 V do módulo → deslocadores LVC; (2) variante HW-252A sem slot SD
→ especificação de compra com slot SD + header paralelo completo,
identificada por foto; (3) cristal novo → divisores ×6 com unidade da
função 20 preservada; (4) flash regravável no circuito → /WE em +5V.
Nenhuma incompatibilidade restante conhecida entre a ROM B ajustada e
a placa nova. As imagens não se misturam: `pl48-rom-b.bin`
(`68097ee8`) é para a placa rev C (11,0592 MHz); a imagem
`pl48-27c512.bin` (`3e3fb788`) é para a placa com cristal de
1,8432 MHz.

## Pendências de conferência mecânica antes de fabricar

1. Conector edge de 50 vias: mecânica real (passo, entalhe, altura)
   contra o placeholder 2×25.
2. Mini-DIN6 genérico: medir o exemplar comprado / imprimir 1:1
   contra o footprint (genéricos variam; numeração espelhada).
3. Modelos DB25/DB9: offset 9,40 mm e furos de fixação contra os
   footprints.
4. Módulo CH376S: variante com slot SD, pinagem do header 2×8,
   jumper P_S em paralelo, tensão do chip (3,3 V/5 V) e altura do
   conjunto sobre a borda leste.
5. Alturas: soquetes DIP/PLCC + CIs e módulo, contra a caixa/uso.
6. Cristal 5032: CL do exemplar (carga de 22 pF assume CL 15–20 pF).

Nada foi comprado e nada foi publicado.
