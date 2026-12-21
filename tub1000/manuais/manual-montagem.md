# TUB1000 — Manual de montagem

Conversor de **teclado USB** para a porta **PS/2 da placa de expansão
PL48** do CCE MC-1000. Com o TUB1000, um teclado USB comum — com fio ou
sem fio com receptor USB dedicado — digita no MC-1000 como se fosse um
teclado PS/2: a ROM B recebe os scancodes do conjunto 2 e os decodifica
no layout ABNT2, e o editor de linha, o `INPUT`, o `LIST` e a edição de
programas funcionam pelo teclado USB, junto com o teclado nativo do
micro.

Nenhuma alteração é feita na ROM B nem na PL48. O TUB1000 é um acessório
externo, ligado por um cabo mini-DIN6 à porta PS/2 da PL48, e depende
dela: o MC-1000 de fábrica não tem porta PS/2.

Esta é a primeira versão do TUB1000, **só para teclado**. O mouse não
faz parte dela: a PL48 tem uma única porta PS/2 e a ROM B lê teclado
nessa porta.

## 1. Como funciona

O coração do conversor é uma placa **RP2040 em formato Pico** rodando o
firmware aberto **ps2x2pico**, de No0ne, sob licença MIT
(<https://github.com/No0ne/ps2x2pico>). O firmware faz os dois papéis ao
mesmo tempo:

- para o teclado, é um **host USB**: enumera o teclado (protocolo HID
  boot) e lê as teclas;
- para a PL48, é um **teclado PS/2**: gera os frames de 11 bits com os
  scancodes do conjunto 2 nos sinais DATA e CLK, responde aos comandos
  do hospedeiro (como o `$F4`, habilitar varredura) e mantém o estado
  das teclas.

A placa RP2040 trabalha em 3,3 V e a porta PS/2 em 5 V, por isso os
sinais DATA e CLK passam por um **conversor de nível bidirecional**
(módulo de 4 canais com BSS138/2N7002, usando 2 canais), que também
respeita o comportamento de coletor aberto da PS/2: qualquer lado pode
puxar a linha para baixo, e os pull-ups da PL48 a devolvem para cima.

A alimentação de todo o conjunto — placa, conversor e teclado — vem dos
**+5 V da porta PS/2 da PL48**, protegidos pelo polyfuse de 500 mA da
placa. Não há fonte separada no uso normal.

## 2. Antes de começar

- Ferro de solda de ponta fina, estanho, alicate de corte e
  decapador; multímetro com continuidade para conferir a pinagem do
  cabo mini-DIN.
- Um PC com porta USB para gravar o firmware na placa RP2040.
- Nunca ligue ou desligue o cabo mini-DIN com o MC-1000 ligado: a
  PS/2 não é hot-plug.
- **Nunca alimente o conversor ao mesmo tempo pelo USB do PC e pelos
  +5 V da PS/2 da PL48.** A gravação do firmware é feita com a placa
  desligada da PL48; no uso, a alimentação vem só da PL48.

## 3. Lista de compra

Preços típicos no Brasil em dezembro de 2026, sem o teclado:

| Item | Especificação | Preço típico |
|---|---|---|
| Placa RP2040 **formato Pico** | Raspberry Pi Pico original (micro-USB) ou clone em formato Pico com USB-C, por exemplo a YD-RP2040 | clone R$ 26–35; original ~R$ 65 |
| Conversor de nível bidirecional | Módulo de 4 canais tipo SparkFun (BSS138/2N7002); usam-se 2 canais | R$ 8–15 |
| Adaptador OTG | Micro-USB macho → USB-A fêmea para a Pico original, ou USB-C macho → USB-A fêmea para o clone USB-C. Tem que ser OTG de verdade, não adaptador só de carga | R$ 10–20 |
| Cabo/plugue mini-DIN6 macho | Cabo de extensão PS/2 cortado ou plugue mini-DIN6 para soldar | R$ 10–25 |
| Fios jumper | Para ligar placa, conversor de nível e cabo | — |
| (Opcional) Hub USB com fonte | Só se o teclado for de alto consumo, como os com iluminação RGB | — |

Total estimado: **R$ 55–95** com a placa clone, sem o teclado.

Atenção à placa: o firmware pronto foi feito para a **RP2040 em formato
Pico**. A RP2040-Zero tem outra pinagem e não serve para esta montagem
sem conferir o mapa de pinos do firmware; a Pico 2/RP2350 também não,
porque o arquivo `.uf2` pronto é para RP2040. A Pico W é desnecessária:
o Wi-Fi não é usado.

O teclado precisa falar o protocolo **HID boot**. Teclados comuns e
receptores USB dedicados de teclado sem fio falam; teclado gamer com
NKRO pode não falar — nesses, o modo BIOS/6KRO, quando existe, resolve.
Teclado Bluetooth puro, sem receptor USB, não entra: não há rádio
Bluetooth no conversor.

## 4. Ligação

São quatro fios entre a placa, o conversor de nível e o mini-DIN6,
mais o teclado no adaptador OTG:

| De | Conversor de nível | Para | Função |
|---|---|---|---|
| Pico GPIO11 | LV1 ↔ HV1 | PS/2 pino 1 | DATA |
| Pico GPIO12 | LV2 ↔ HV2 | PS/2 pino 5 | CLK |
| Pico GPIO13 | LV (referência 3,3 V) | — | referência do lado de baixa tensão |
| — | HV (referência 5 V) | PS/2 pino 4 e VBUS da Pico | +5 V: alimenta placa e teclado |
| Pico GND | GND ↔ GND | PS/2 pino 3 | terra comum |

Em texto:

```
Pico GPIO11 ── LV1   HV1 ── PS/2 pino 1 (DATA)
Pico GPIO12 ── LV2   HV2 ── PS/2 pino 5 (CLK)
Pico GPIO13 ── LV    HV  ── PS/2 pino 4 (+5 V) e VBUS do Pico
Pico GND    ── GND   GND ── PS/2 pino 3 (GND)
```

Diagrama completo: `diagrama-ligacao.svg`, na pasta do projeto.

![Diagrama de ligação do TUB1000](../diagrama-ligacao.svg)

Observações da ligação:

- GPIO14 e GPIO15 são os canais do mouse no firmware e ficam
  **desligados** nesta versão.
- Os pinos 2 e 6 do mini-DIN ficam livres.
- Não confie na cor dos fios de um cabo PS/2 cortado: confira a
  pinagem com o multímetro, pino a pino, antes de soldar.
- Confira o sentido do conversor de nível: o lado **LV** fica para a
  Pico (3,3 V) e o lado **HV** para a PS/2 (5 V). Invertido, o
  conversor não responde.
- Se a placa for a **YD-RP2040** e o teclado não tiver fonte própria,
  é preciso pontear os dois pads do par de diodos perto do conector
  USB-C, conforme o projeto do firmware; sem essa ponte não sai
  energia para o teclado.
- Mantenha os fios de DATA e CLK curtos e sem emendas frouxas: são
  sinais de coletor aberto com pull-up, sensíveis a mau contato.

## 5. Firmware

O firmware é o **ps2x2pico**, de No0ne, licença MIT. Ele não acompanha
este manual: baixe o arquivo `ps2x2pico.uf2` das releases oficiais em
<https://github.com/No0ne/ps2x2pico/releases>.

1. Com a placa **desligada da PL48**, baixe o `ps2x2pico.uf2`.
2. Segure o botão **BOOTSEL** da placa, ligue-a ao PC pelo USB e
   solte o botão: aparece um drive removível.
3. Copie o `ps2x2pico.uf2` para esse drive. A placa reinicia sozinha
   já com o firmware.
4. Desligue a placa do PC antes de ligá-la à PL48.

## 6. Uso

1. Com o MC-1000 **desligado**, ligue o teclado USB no adaptador OTG,
   o adaptador na placa RP2040 e o cabo mini-DIN na porta PS/2 da
   PL48.
2. Ligue o MC-1000. A alimentação do conjunto vem da porta PS/2:
   teclado comum consome de 50 a 100 mA, bem dentro dos 500 mA do
   polyfuse da PL48. Teclado com iluminação RGB pode passar disso e
   derrubar o conjunto; nesse caso, interponha um hub USB com fonte
   própria entre o adaptador OTG e o teclado.
3. Inicialize a PS/2 e ligue o editor pela ROM B, como no programa de
   teste da seção seguinte. Daí em diante, editor, `INPUT`, `LIST` e
   edição de linha funcionam pelo teclado USB, junto com o teclado
   nativo.

## 7. Teste na ROM B

O programa abaixo, também no arquivo `teste-teclado.bas` da pasta do
projeto, inicializa a porta PS/2, seleciona o layout ABNT2, liga o
editor PS/2 e lê uma linha pelo teclado USB:

```basic
10 POKE 771,195:POKE 772,111:POKE 773,207 : REM vetor USR -> stub $CF6F
20 POKE 721,16:X=USR(0)                   : REM init PS/2 ($F4 + ACK)
30 PRINT "RES=";PEEK(724);" VAL=";PEEK(725)
40 POKE 721,18:POKE 722,1:X=USR(0)        : REM layout ABNT2
50 POKE 721,19:POKE 722,1:X=USR(0)        : REM editor PS/2 ligado
60 INPUT "DIGITE ALGO: ";A$
70 PRINT "VOCE DIGITOU: ";A$
```

- `RES=0` na linha 30 significa que o conversor respondeu como
  teclado PS/2.
- No `INPUT` da linha 60, confira as teclas extras do ABNT2: Ç,
  `?/`, `\|`, os acentos mortos (´ ` ~ ^), o AltGr e as teclas de
  navegação (setas, Home, End, PgUp, PgDn).

## 8. Pontos de atenção

- **Depende da PL48**: o MC-1000 de fábrica não tem porta PS/2; o
  TUB1000 só tem onde ligar com a PL48 conectada.
- **Compra certa**: RP2040 em formato Pico; não RP2040-Zero, não
  Pico 2/RP2350, porque o firmware pronto é para RP2040 nesse formato.
- **Alimentação**: nunca PC e PL48 alimentando ao mesmo tempo. O
  polyfuse de 500 mA da PL48 alimenta placa e teclado juntos; teclado
  RGB pode estourar o limite, e hub com fonte própria resolve. Na
  YD-RP2040, a ponte nos pads do par de diodos é necessária para sair
  energia ao teclado.
- **Ligação**: pinagem do cabo mini-DIN conferida com multímetro, sem
  confiar em cor de fio; conversor de nível com LV/HV sem inverter;
  DATA e CLK sem trocar. Nada de ligar ou desligar o mini-DIN com o
  MC-1000 ligado.
- **Teclado**: precisa falar HID boot; gamer NKRO pode falhar, salvo
  no modo BIOS/6KRO. Sem fio só com receptor USB dedicado.
- **ABNT2**: Ç, `?/`, `\|`, acentos mortos, AltGr e navegação são a
  conferência principal do primeiro uso. Se alguma tecla cair errada,
  a correção é no mapa do firmware, sem tocar na ROM B.
- **Escopo**: só teclado. Mouse pediria outra versão, com mudança de
  firmware e da ROM B.

## 9. Se não funcionar

- **`RES` diferente de 0 (timeout)**: DATA e CLK trocados, conversor
  de nível com LV/HV invertidos, ou falta de +5 V no VBUS da placa
  (ver a ponte de diodos na YD-RP2040). Confira também se o firmware
  foi gravado e se o mini-DIN está bem encaixado.
- **Teclado não acende**: o adaptador não é OTG de verdade, falta a
  ponte de diodos na YD-RP2040, ou o consumo do teclado estourou o
  polyfuse da PL48 — teste com hub com fonte própria.
- **Algumas teclas erradas**: divergência entre o mapa ABNT2 do
  firmware e a tabela da ROM B. Anote quais teclas e o que saiu; o
  ajuste cabe no firmware, sem tocar na ROM.
- **Teclado gamer não responde**: provavelmente não fala HID boot.
  Teste outro teclado ou o modo BIOS/6KRO dele, se tiver.
- **Teclas repetindo ou presas**: mau contato nos fios de DATA/CLK ou
  cabo mini-DIN com fio rompido; confira a continuidade pino a pino.

## 10. Crédito e licença do firmware

O firmware ps2x2pico é obra de **No0ne**, distribuído sob a **licença
MIT**, e é baixado das releases oficiais do projeto:
<https://github.com/No0ne/ps2x2pico>. Este manual descreve a montagem
do conversor que o utiliza; o firmware não é redistribuído aqui.

Preparado por Marcelo Coelho Silva.
