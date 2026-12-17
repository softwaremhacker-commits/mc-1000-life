# PL48 E/S — software: Centronics, RS-232 (16C550) e teclado PS/2

Rotinas Z80 na ROM B, banco 1, integradas ao BASIC. Imagem
`pl48-27c512.bin` regenerada pelo build existente e testada em
emulador com as portas simuladas. Sem teste em hardware.

## Decisões de integração

- **PR#1/PR#2 imprimem na Centronics da PL48** (portas
  `$0C`/`$0D`), substituindo a impressora original `$04`/`$05`:
  a PL48 ocupa a única porta de expansão, onde a impressora
  original ligaria. PR#0 tela, PR#3/PR#4 arquivos SD e PR#5
  continua `?PI` — nenhum token novo foi inventado. A rotina
  original de impressora continua na ROM (tabela de saltos
  `$C05A` etc.), só o caminho PR#1/PR#2 mudou: `char_prn`
  (banco 0) grava função 0 na mailbox e salta ao stub de E/S.
- **Serial e PS/2 por mailbox + USR**: um único stub residente
  no banco 0, `stub_io` em **$CF6F (53103)**, atravessa o gate
  para `io_entry` ($C000, banco 1). O BASIC escreve função e
  argumentos na mailbox `$02D0`–`$02D6` (720–726) e chama
  `USR(0)` com o vetor USR apontando para o stub. Registradores
  BC/DE/HL/IX/IY são preservados; A devolve o resultado.
- **Teclado PS/2 no editor**: GETKEY (`$C31B`) foi redirecionado
  ao mesmo stub (função `$FF`). Com o editor PS/2 desligado
  (padrão), o comportamento é o original (matriz). Ligando
  (função 19, arg=1), GETKEY alterna fila/poll PS/2 e varredura
  da matriz — os dois teclados funcionam juntos, e o blink do
  cursor do modo texto (JOBM, chamado pela varredura) continua.
  Provado com `INPUT A` em programa, com correção por backspace.
- Código no banco 1, área livre antes do bootstrap SD:
  **2.322 B em $C000–$C911**. Residente banco 0: stub de 6 B na
  folga do frag_act + char_prn 1 B maior; folga fragmentada do
  residente caiu de 53 B para **46 B** (774/820).

## Portas e polaridades (para o hardware)

| Porta | Uso |
|---|---|
| `$0B` leitura | PS/2: D0=DATA, D1=CLK (níveis da linha, repouso 1) |
| `$0B` escrita | PS/2: bit=1 puxa a linha para baixo (D0 DATA, D1 CLK), 0 solta (coletor aberto) |
| `$0C` escrita | Centronics: latch de dados D0–D7 |
| `$0C` leitura | Centronics status, níveis como no conector, **sem inversão**: D7 BUSY (1=ocupada), D6 /ACK, D5 PE (1=sem papel), D4 SELECT (1=selecionada), D3 /ERROR (0=erro). Pronta típica = `$58` |
| `$0D` escrita | Centronics controle: **bit=1 gera nível baixo no pino** — D0 /STROBE, D1 /AUTOFD, D2 /INIT, D3 /SELECTIN. Repouso = `$08` (só SELECTIN acionado; AUTOFD desligado) |
| `$0E` escrita | UART: índice do registrador 16C550 (D2–D0) |
| `$0F` R/W | UART: registrador selecionado |

Pressupostos de hardware: status Centronics com pull-ups e
SELECT/PE//ERROR dirigidos pela impressora (impressora ausente
lê `$FF` e o envio dá timeout); linhas PS/2 em coletor aberto
com pull-up; índice UART com latch próprio; interrupção da
UART não é usada (polling, IER=0, MCR=$03 DTR+RTS, OUT2 baixo).

## Centronics

- Init (automático no primeiro caractere PR#1/PR#2, ou função
  1): pulso /INIT de ~116 µs com SELECTIN acionado, depois
  espera BUSY=0.
- Enviar caractere: espera BUSY=0 com timeout de ~1,4 s;
  BUSY=0 com PE=1, SELECT=0 ou /ERROR=0 devolve erro imediato
  sem strobe. Dados no latch, /STROBE acionado por ~3 µs
  (a própria instrução OUT leva ~3,1 µs a 3,57 MHz), repouso.
  Não espera /ACK: o BUSY do próximo caractere sincroniza.
- Sem impressora, cada caractere PR#1/PR#2 espera o timeout
  (~1,4 s), como a rotina original; nada é impresso e o BASIC
  continua. O resultado fica na mailbox (res/val).

## UART 16C550

Init 8N1, FIFO ligado e limpo (FCR=$C7, trigger 14), IER=0,
MCR=$03. Cristal 1,8432 MHz: baud = 1843200/(16×divisor),
todos exatos:

| idx | baud | divisor | | idx | baud | divisor |
|---:|---:|---:|---|---:|---:|---:|
| 0 | 300 | 384 | | 5 | 9600 | 12 |
| 1 | 600 | 192 | | 6 | 19200 | 6 |
| 2 | 1200 | 96 | | 7 | 38400 | 3 |
| 3 | 2400 | 48 | | 8 | 57600 | 2 |
| 4 | 4800 | 24 | | 9 | 115200 | 1 |

Enviar espera THRE (timeout ~1 s; não usa a FIFO de TX além de
um byte por vez). Receber: poll ou espera com timeout em
décimos de segundo; erro de linha (OE/PE/FE/BI no LSR) devolve
res=2 com o byte. Sem init prévio, enviar/receber inicializa
9600 8N1 sozinho. Divisor arbitrário pela função 20.

## PS/2

Recepção por polling de CLK: frame de 11 bits (start 0, 8 bits
LSB, paridade ímpar, stop 1), DATA amostrado na descida de
CLK, timeout de ~2,5 ms por borda. Frame inválido inibe CLK
por ~116 µs para o teclado abandonar o frame e ressincronizar.
Decodificação set 2 com fila circular de 32 (útil 31) em RAM:

- letras, dígitos e pontuação; **layout ABNT2 por padrão**
  (função 18 troca: arg 0=US, 1=ABNT2). ABNT2: `ç`=$87,
  `Ç`=$80 (CP437), `;:` na posição US do `/?`, `/?` na tecla
  extra ($73 — no ABNT2 ela tem prioridade sobre o 5 do
  keypad, que só volta no layout US), `\|` extra ($61),
  acentos como caracteres soltos (´=$B4, `, ~, ^, trema=$A8),
  sem composição de tecla morta;
- shift (dois lados), caps lock (só letras), ctrl+letra =
  1–26, ctrl+espaço=0, ctrl+[=27, ctrl+]=29; alt/altgr são
  rastreados mas não alteram o caractere;
- enter=13, backspace=8, tab=9, esc=27;
- setas $91–$94 (cima/baixo/esquerda/direita), home/end/
  pgup/pgdn/insert $95–$99, delete=$7F, F1–F12=$A1–$AC;
- keypad com numlock (ligado por padrão) dígitos e `.`;
  sem numlock, navegação; `+ - *` e enter/`/` do keypad
  sempre; Pause é engolida; ACK/BAT do teclado são especiais
  (res=3), não caracteres.
- Envio ao teclado (função 15): inibe CLK ~116 µs, start,
  8 bits + paridade + stop, lê o bit ACK. Função 16 faz
  flush + `$F4` (habilita) e espera a resposta `$FA`.
  LEDs: enviar `$ED` e depois o byte de LEDs, lendo cada
  `$FA` com a função 17 (cru) ou 9/10.

## Mailbox e funções

RAM `$02D0`–`$02FF` (720–767), segunda metade do buffer de
linha do editor: estado inicializado sob demanda (magic
`$A5` em 720, limpo no boot frio). Linha de editor/INPUT com
mais de ~208 caracteres sobrescreve a área — o magic cai e o
estado reinicializa na próxima chamada (fila e flags se
perdem; documentado, não corrompe o BASIC).

| End. | Nome | Uso |
|---:|---|---|
| 720 | magic | `$A5` = estado válido |
| 721 | func | função (abaixo); `$FF` = GETKEY |
| 722 | arg | argumento |
| 723 | arg2 | segundo argumento |
| 724 | res | 0 ok, 1 timeout/sem dado, 2 erro, 3 arg. inválido, 4 fila cheia |
| 725 | val | byte/status/caractere devolvido |
| 726 | val2 | segundo valor (LSR/MSR/status) |
| 727–735 | estado | flags, fila head/tail, último status |
| 736–767 | fila | caracteres PS/2 (32, útil 31) |

| func | Ação | arg → res/val |
|---:|---|---|
| 0 | imprime C (interno PR#1/PR#2) | res 0/1/2 |
| 1 | Centronics init | res 0/1/2, val2=status |
| 2 | Centronics status | val=status; res 0 pronta, 1 busy, 2 erro |
| 3 | Centronics envia byte | arg=byte |
| 4 | UART init | arg=idx baud (tabela) |
| 5 | UART envia byte | arg=byte |
| 6 | UART recebe (poll) | val=byte, val2=LSR; res 1 sem dado |
| 7 | UART recebe (espera) | arg=décimos (0=1 s) |
| 8 | UART status | val=LSR, val2=MSR |
| 9 | PS/2 poll (1 frame → fila) | res 0 entrou, 1 sem frame, 2 inválido, 3 modificador/especial, 4 fila cheia |
| 10 | PS/2 pega caractere | val=caractere; res 1 vazio |
| 11 | PS/2 pega (espera) | arg=décimos (0=5 s) |
| 12 | PS/2 flush (fila/modificadores) | |
| 13 | init geral (Centronics+UART 9600+flush) | res = Centronics |
| 14 | Centronics controle cru | arg=bits de `$0D` |
| 15 | PS/2 envia byte ao teclado | arg=byte; res 2 sem ACK |
| 16 | PS/2 init (`$F4` + ACK) | val=resposta |
| 17 | PS/2 frame cru | val=scancode |
| 18 | layout | arg 0=US, 1=ABNT2 |
| 19 | editor PS/2 | arg 0 desliga, 1 liga |
| 20 | UART divisor arbitrário | arg/arg2 = divisor lo/hi |

Com o editor ligado, func volta a `$FF` depois de qualquer
chamada mailbox (GETKEY continua sendo o destino); PR#1/PR#2
também preservam o editor.

## BASIC

```basic
10 POKE 771,195:POKE 772,111:POKE 773,207  : REM vetor USR -> stub $CF6F
20 POKE 721,13:X=USR(0)                    : REM init geral
30 REM serial: envia "OLA" e le um byte com espera de 1s
40 A$="OLA":FOR I=1 TO LEN(A$):POKE 721,5:POKE 722,ASC(MID$(A$,I,1)):X=USR(0):NEXT
50 POKE 721,7:POKE 722,10:X=USR(0):IF PEEK(724)=0 THEN PRINT CHR$(PEEK(725))
60 REM PS/2 sem editor: espera tecla
70 POKE 721,11:POKE 722,50:X=USR(0):IF PEEK(724)=0 THEN PRINT PEEK(725)
80 REM editor PS/2 ligado: INPUT/LIST/edição pelo teclado PS/2
90 POKE 721,19:POKE 722,1:X=USR(0)
```

Acesso cru também funciona: `PRINT INP(12)` lê o status
Centronics (88 = pronta), `OUT 13,8` põe o controle em
repouso, `INP(11)` lê DATA/CLK do PS/2. UART crua exige o
índice: `OUT 14,5:PRINT INP(15)` lê o LSR.

## Ocupação e CRCs

| Banco | Conteúdo novo | Livre (trechos grandes) | CRC32 |
|---:|---|---:|---|
| 0 | stub_io $CF6F, char_prn→Centronics, GETKEY→stub (18 B mudados) | folga residente 46 B | `19fe39d1` |
| 1 | **E/S 2.322 B $C000–$C911** + bootstrap SD 888+573 B (com SAVE/LOAD por expressão string) | 12.504 B ($C912–$F1BC 10.411, $F535–$F625 241, $F863–$FF9E 1.852) | `58c01937` |
| 2 | driver SD 3.524 B + texto | 11.311 B | `a0f6236b` |
| 3 | inteiros (inalterado) | 13.932 B | `88160564` |

Imagem `pl48-27c512.bin` 65.536 B, CRC32 **`5e9f6ca8`**,
SHA256 `3b68e46b91a9479b0273a2ad6292574017e8b44adff35612ac51d5e3fc928a4e`.
Bloco comum $FF9F–$FFFF idêntico nos 4 bancos (95 B), como
antes. FRE inalterado: 47.382 no boot.

## Arquivos e testes

- `io_inc.asm` — fonte das rotinas (org $C000, banco 1);
  `io_inc.bin` — binário montado (2.322 B).
- Integração: `residente8.asm` (stub_io, char_prn),
  `bootstrap_inc.asm` (magic limpo no boot frio) e
  `build_inc.py` (monta a E/S, aplica no banco 1, patch
  GETKEY) em `~/workspace/projects/pl48-incorporada/`;
  imagem copiada para `~/workspace/your_files/pl48-27c512.bin`
  pelo build, como antes.
- `test_io.py` — simula Centronics (BUSY/ACK/PE/timeout),
  UART 16550 (registradores, divisor, THRE, erro de linha) e
  teclado PS/2 (frames, paridade/stop errados, host→teclado
  com ACK) em nível de porta, com BASIC de verdade:
  **57/57** (PR#1/PR#2, POKE+USR, baud 300–115200, sequência
  PS/2 conhecida ABNT2/US, fila cheia, INPUT pelo editor).
- Suítes existentes, sem regressão: `test_inc.py` **93/93**
  (expectativa PR#1/PR#2 atualizada para Centronics),
  `test_inc2.py` **31/31** (faixas livres do banco 1
  atualizadas), `test_regressao_inc.py` **30/30**.

Comandos:

```sh
cd ~/workspace/projects/pl48-incorporada && python3 build_inc.py
~/workspace/projects/mc1000-rom-analise/.venv/bin/python ~/workspace/projects/pl48-io/test_io.py
```

## Limitações

- Sem teste em hardware: temporizações (strobe ~3 µs, INIT
  ~116 µs, inibição PS/2, timeouts) são calculadas para
  3,57 MHz e provadas só contra a simulação de portas.
- Polling em tudo: sem interrupção de UART/PS/2. Frame PS/2
  que começa enquanto o BASIC não está em GETKEY/poll é
  perdido ou ressincronizado pelo próximo; com o editor
  ligado, GETKEY faz poll contínuo enquanto espera tecla.
  Durante frame PS/2 as interrupções ficam desligadas
  (~1 ms); nas esperas longas (Centronics/UART) ficam ligadas.
- Mailbox/fila na segunda metade do buffer de linha
  ($02D0–$02FF): linha muito longa de editor/INPUT apaga o
  estado (reinicializa sozinho). Não há RAM de sistema livre
  persistente sobrando para alojar a fila em outro lugar sem
  baixar o himem.
- UART: envio espera THRE byte a byte (FIFO de TX subutilizada,
  teto prático bem abaixo de 115200 sustentado); sem controle
  de fluxo por hardware além de DTR/RTS fixos; formatos além de
  8N1 só por acesso cru aos registradores.
- PS/2: sem composição de acentos, sem LEDs automáticos de
  caps/numlock (enviar `$ED` pela função 15), alt não gera
  códigos, e no layout ABNT2 o 5 do keypad vira `/?`.
- Centronics: sem leitura de /ACK nem modo bidirecional;
  impressora que não dirija SELECT/PE//ERROR conforme o
  pressuposto pode ser recusada como erro.
