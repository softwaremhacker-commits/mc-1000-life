# ROM T (Turbo) do CCE MC-1000 — contrato da fase 1

Preparado por Marcelo Coelho Silva.

Contrato de comportamento da ROM T: ROM interna de 16 KiB
(`$C000–$FFFF`) que substitui a MC-1000A, sem PL48, reescrita em Z80
nativo priorizando velocidade. Este documento é a referência do que a
T **garante**, do que ela **deliberadamente não tem** e do que **não é
garantido**; o harness diferencial (`diferencial.py`, neste diretório)
verifica o contrato contra a ROM A em emulador.

Legenda de origem de cada regra:

- **[M]** decisão de Marcelo (2026-12-21), fechada, não rediscutir;
- **[A]** comportamento herdado da ROM A vigente
  (`correcoes/coluna-sem-usr/mc1000a-coluna-sem-usr-16k.bin`) e, onde
  indicado, da ROM original — conferido no README da A, no documento
  `rotinas-e-variaveis-rom-mc1000.md`, no mapa de rotinas e, nos pontos
  assinalados, em emulador nesta fase;
- **[C]** definição deste contrato (escolha minha onde Marcelo mandou
  definir, ou consequência necessária de uma decisão dele). Divergência
  de implementação contra um item [C] é bug até o contrato ser revisto.

Regra geral **[M]**: salvo as divergências exaustivas da seção 14, o
comportamento observável da T é o da A — mesmo BASIC, mesmos tokens,
mesmos pixels, mesmos erros, mesma fita, mesmo mapa de RAM/PEEK,
mesmos payloads de fita. Qualquer outra diferença observável é bug,
não liberdade de implementação.

---

## 1. Identidade e escopo

- **[M]** ROM interna única de 16 KiB em `$C000–$FFFF`, substituindo a
  A; sem PL48, sem paginação, RAM interna de 16 KiB (`$0000–$3FFF`),
  VRAM do MC6847 em `$8000–$97FF`.
- **[M]** Base de comportamento: a ROM A — 96 tokens originais + 9
  novos (seção 5), as 25 correções da A/B sobre a original (teclado,
  texto, gráficos, cassete, som/AY, núcleo, modo de jogo, init/reset;
  lista por área no documento de rotinas, seção 8), monitor `DEBUG`,
  modo de jogo, fita, som (AY, IRQ de música), gráficos
  GR/GR6/HGR/HGR2.
- **[M]** Fora da T: cartão SD/CH376, Centronics/RS-232/PS/2 da PL48,
  disquete (nunca existiu na A), suporte ao cartão de 80 colunas
  MC6845 e impressora original via `PR#1`/`PR#2`. Comportamento
  definido de cada exclusão: seção 7.
- **[M]** Dentro da T: `COLUMN 80`/`COLUMN 32` e o payload de texto
  `TXPRN` (mono 64×32 sobre o HGR + colorido 32 colunas), carregado
  de fita como na A; `CLEAR2` completo por fita (payload `INT32`),
  sem inteiros residentes. Sai só o suporte ao cartão MC6845, que não
  tem relação com o `COLUMN 80` do payload.
- **[M]** Sem meta mínima de ganho de velocidade. Critério de
  otimização: seção 12.
- **[M]** Crédito em qualquer publicação futura: só "Preparado por
  Marcelo Coelho Silva"; manuais não afirmam teste em hardware.

## 2. Invariantes gerais

- **[A]** Programa BASIC tokenizado, formato de fita e formato das
  variáveis/arrays/strings em memória idênticos aos da A/original:
  programa gravado numa ROM carrega e roda nas outras (ressalvas:
  palavras novas `$E0–$E8` não existem na original; `PR#1`/`PR#2` e
  cartão de 80 colunas, seção 7).
- **[A]** `FRE(0)` sem programa, logo após o boot frio: **14.614**
  (banner "14618 BYTES", como na A). Só `CLEAR2`: 12.822 (himem
  `$37FF`); só texto `COLUMN`: 11.392 (himem `$3269`);
  `CLEAR2`+texto: 11.392. **[M]** para o valor de boot.
- **[A]** `USR` livre: vetor em `$0303`, padrão `JP` para a rotina de
  erro `?PI`; nenhum payload (`INT32`, `TXPRN`) instala gancho no
  primário nem escreve no vetor `USR`, antes, durante ou depois dos
  modos de texto/inteiros. **[M]**
- **[A]** Hooks preservados (seção 9); erros de duas letras
  (seção 10); fita ida e volta com A/original (seção 8).
- **[A]** Ponto flutuante MBF32 com os mesmos resultados bit a bit
  nos caminhos do BASIC (soma, produto, funções, parse, impressão de
  número): otimizar não pode mudar arredondamento nem formato de
  saída. Idem pixels de `PLOT`/`DRAW`/`CIRCLE`/`SET` nos 4 modos,
  incluindo clipping e os extremos já corrigidos na A (diagonal de
  45° até x=255 termina).
- **[C]** Determinismo observável: mesma sequência de comandos a
  partir do boot frio produz mesma tela, mesma VRAM, mesmos `PEEK`
  garantidos e mesmos erros que na A, exceto seção 14. `RND` segue a
  sequência da A para a mesma semente/estado.

## 3. Tabela de vetores `$C000` — 39 entradas

**[M]** Compatibilidade de linguagem de máquina é só a prevista na
ROM original, estendida pelos 6 vetores novos em sequência: tabela
contínua de **39 vetores `JP` de 3 bytes, `$C000–$C074`**. Os 33
primeiros são os da original/A, nos mesmos endereços e com as mesmas
convenções de registradores **[A]**; os 6 últimos são os vetores que
na A/B eram avulsos, agora em sequência **[M]**. `RESET` **sai** do
`$C063`: reset é só pelo vetor `$C000` (programa que salta para
`$C063` esperando reset quebra — divergência declarada, seção 14).

Convenções abaixo: entrada → saída; registradores/flags não
mencionados na saída **não devem ser aproveitados** **[A]**.

### 3.1 Sistema, teclado e texto

| Vetor | Nome | O que faz | Entrada | Saída / retorno |
|---|---|---|---|---|
| `$C000` | RESET | Inicialização fria completa, banner e prompt do BASIC | — | Não retorna |
| `$C003` | EXIT | Warm reset: volta ao BASIC limpando variáveis, **preservando o programa** e restaurando IRQ/hooks/vídeo/AY e tetos de payload **[A]** | — | Não retorna |
| `$C006` | KEY | Espera apertar **e soltar** uma tecla (bip só em modo BASIC, conforme `PEEK(244)`) | — | A = código. Destrói A/flags; preserva HL/DE/BC |
| `$C009` | KEY_POLL | Leitura não bloqueante, debounce de 2 varreduras (~7 ms) | — | A = `$FF` e tecla estável em `KEY0` (`$011B`) e cópia `$011C`, `KEYSW=$FF`; ou A = 0 sem tecla. Preserva HL/DE/BC |
| `$C00C` | PUTCHAR | Imprime caractere/controle na tela de texto (32 colunas, ou modos do payload `COLUMN`) | C = caractere ou controle (7 bip, 8 BS, 10 LF, 11 VT, 12 avança, 13 CR, 26 limpa, 27 `ESC = linha coluna`, 30 home, 127 DEL) | Cursor atualizado. Preserva HL/DE/BC/AF |
| `$C018` | PRINT_STR | Imprime string via PUTCHAR | HL = string terminada em 0 | HL aponta o terminador, Z. Destrói A/C/flags; preserva DE |
| `$C01E` | LINE_EDITOR | Edita uma linha no buffer `$0200` (até 254 caracteres) | — | Linha terminada em 0, HL = `$01FF`; carry = 1 e Z = 1 se CTRL-C. Destrói A/C/DE |
| `$C021` | HOME | Inicializa o texto de 32 colunas, limpa e posiciona o cursor. **[C]** Ignora `$000F` (sem cartão de 80): força 32 colunas e põe `$000F=0` | — (na A/original, `$000F` escolhia 32/80) | Largura 32 em `$0113`, início/fim da VRAM e cursor atualizados. Destrói A/BC/DE/HL/flags |
| `$C024` | IRQ | Tick de música (~367 Hz), vetor IM1 em `$0038` | — (interrupção) | EI + RETI. Preserva AF/HL/DE/BC; restaura a direção das portas do AY **[A]** |
| `$C027` | KEY_SCAN | Varre a matriz, chama hooks JOB/JOBM, avança RANDOM | `$0106`: `$FF` = BASIC (1 tecla traduzida), 0 = jogo (até 4 cruas em `$011B–$011E`) | A = `$FF` com tecla em KEY0; A = 0 sem. Preserva HL/DE/BC; reconfigura a direção do AY |
| `$C048` | DELAY | Atraso ≈ BC × 210 × ~13T **[C: temporização preservada, seção 12]** | BC = contagem (0 = 65.536 voltas) | BC = 0. Destrói A/flags; DE/HL intactos |

### 3.2 Fita

| Vetor | Nome | O que faz | Entrada | Saída / retorno |
|---|---|---|---|---|
| `$C00F` | CAS_NAME | Lê líder e nome do bloco de fita | Nome esperado em `$018D` (comparação fora) | Nome lido em `$017F`. NZ = erro/repetir busca, EI na volta **[A]**. Destrói registradores |
| `$C012` | CAS_SAVE | Grava nome, cabeçalho e bloco de dados na fita | Nome em `$018D`; `($00FB)` = início, `($00FD)` = fim (exclusivo) | A = 1, carry = 0, EI se gravou; A = 0, carry = 1 sem tocar a fita se rejeitado na validação **[A]**. Destrói registradores |
| `$C015` | CAS_DATA | Lê cabeçalho e dados do bloco (usa só o comprimento) | `($00FB)` = destino | Dados em `($00FB)`. NZ = erro de leitura/validação (destino `< $0100`, fim ≤ início ou `> $C000` rejeitados sem escrever) **[A]**. Destrói registradores |
| `$C01B` | TLOAD | Carrega bloco para `$0100` e entra em modo de jogo | Fita montada | Não retorna: SP = `$0200`, `$0106` = 0 (jogo), JOBM = RET, KEY0 = 0, salta `$0200` com EI **[A]** |

### 3.3 Matemática, vídeo e modo de jogo

| Vetor | Nome | O que faz | Entrada | Saída / retorno |
|---|---|---|---|---|
| `$C02A` | MUL8 | Multiplica 8×8 | A × C | HL = produto; A volta ao valor original. Preserva BC/DE |
| `$C02D` | DIV16_8 | Divide 16÷8 | HL ÷ C (exige H < C) | Carry = 1: L = quociente, H = resto. Carry = 0: estouro (H ≥ C), HL intacto. Preserva BC; destrói A |
| `$C030` | VRAM_CLEAR | Preenche `$8000–$87FF` (2 KiB) | B = byte de preenchimento | HL = `$8800`. Preserva BC/DE; destrói A/HL/flags |
| `$C033` | VRAM_FILL | Preenche de HL até `$87FF` | HL = início, B = byte | HL = `$8800`. Preserva BC/DE; destrói A/HL/flags |
| `$C036` | DRAW_5LINES | Copia 5 bytes, um por linha da VRAM (passo 32) | DE = fonte (5 bytes), HL = destino na VRAM | DE = fonte+5, HL = destino+160, B = 0. Destrói A/B/DE/HL/flags |
| `$C039` | SCORE_SCREEN | Tela de placar do modo de jogo (força GR, limpa VRAM) | Valor em `$0104` | Número grande em `$8040`. Destrói registradores |
| `$C03C` | DRAW_NUMBER | Número de 2 dígitos grande em `$8040` | A = valor; C = byte somado (mód. 256) a cada byte do glifo | Dígitos desenhados. Preserva C; destrói A/B/DE/HL/flags |
| `$C03F` | DRAW_SCORE_NUM | Número de 2 dígitos, zero à esquerda suprimido | A = valor (limitado a 99 **[A]**), DE = destino na VRAM, C como acima | Dígitos desenhados. Preserva C; destrói A/B/DE/HL/flags |
| `$C042` | DRAW_DIGIT | Dígito 5 linhas × 2 bytes da fonte de dígitos grandes | B = dígito (14 = branco), C = byte somado a cada byte do glifo; B = 14 escreve C, DE = destino | Só escreve se couber em `$8000–$97FF` **[A]**. Preserva C; destrói A/B/DE/HL/flags |
| `$C045` | GAME_TOPIC | Trata tecla/tópico do modo de jogo (CTRL-H avança tópico) | A = tecla | A ≠ 8: retorna. A = 8 em modo jogo: não retorna, salta via tabela `$01FD+3n` com SP = `$0200` |
| `$C04B` | RECORD_SCREEN | Tela de recordes | Recordes em `$010B+`, contador `$0157` | Não retorna (laço esperando tecla) |
| `$C04E` | RECORD_ADD | Anexa placar aos recordes | `SCORE_A` `$0123`, `SCORE_B` `$0124`, ponteiro `($0109)` | Par gravado, ponteiro += 2, A = SCORE_B. Ponteiro fora de `$010B–$011B` ímpar é ignorado **[A]**. Destrói A/DE/HL/flags |
| `$C051` | SHAPE | Desenha lista de pares (delta com sinal, valor) terminada em `$FF` | HL = base na VRAM, DE = lista | A = `$FF`, Z. Só escreve em `$8000–$97FF`, teto de `$20xx` pares (xx = C de entrada, como na A corrigida). Preserva HL/DE/BC/IX |
| `$C054` | SHAPE_COLL | Idem, detectando colisão | HL = base, DE = lista | `COLLISION` (`$0125`) = 1 se algum byte diferia ou caiu fora da VRAM; mesmo teto `$20xx`; A = `$FF`, Z. Preserva HL/DE/BC |
| `$C057` | DRAW_NUMBER2 | Número de 2 dígitos com controle do zero à esquerda | A = valor (≤ 99 **[A]**), DE = destino, H ≠ 0 mostra zero à esquerda, C somado aos pixels | Dígitos desenhados. Destrói registradores |

Pressuposto dos vetores de vídeo/placar/shape **[A]**: VRAM visível à
CPU (bit 0 da porta `$80` = 0; ver `VRAM_SHOW`/`VRAM_HIDE`).

### 3.4 Impressora (excluída) e som

| Vetor | Nome | O que faz na T | Entrada | Saída / retorno |
|---|---|---|---|---|
| `$C05A` | PRN_SEND | **[C]** Impressora excluída: não envia nada e **não toca as portas `$04`/`$05`** | C = caractere | Carry = 1 (não enviou — mesmo sinal do timeout da A, mas imediato). Preserva A/C/BC/DE/HL; destrói flags |
| `$C05D` | PRN_STATUS | **[C]** Impressora excluída: sempre "ocupada/ausente", sem tocar a porta `$04` | — | Carry = 1, A = `$FF`. Preserva BC/DE/HL; destrói A/flags |
| `$C060` | BEEP (vetor) | Bip no canal C do AY. Não confundir com o token `BEEP` (flag do bip de tecla) | — | Salva/restaura AY 4/7/10/13, sombra e estado de interrupção **[A]**. Preserva HL/BC/AF |

Os vetores `$C05A`/`$C05D` continuam existindo como `JP` na tabela
(39 entradas contínuas **[M]**); o que sai é o hardware e o caminho
`PR#1`/`PR#2` (seção 7.1). Programa LM que chama `PRN_SEND` e trata
carry=1 como "não imprimiu" continua correto na T **[C]**.

### 3.5 Vetores novos em sequência **[M]**

Mesmas convenções dos vetores avulsos da A/B **[A]**; só os endereços
mudam (na A/B eram `$CCB7`/`$D48F`/`$D4D9`/`$DB39`/`$F8A4`/`$FCFD` —
esses endereços **não** são garantidos na T, seção 13).

| Vetor | Nome | Convenção |
|---|---|---|
| `$C063` | PLOT_POINT | A = x, B = y; modo gráfico em `$0358`, cor em `$00F6`, `$0354` 1 = desenha / 0 = apaga; **sem checagem de limites** (coordenada fora do modo escreve onde o cálculo cair, como na A). Preserva BC/DE/HL |
| `$C066` | LINE_DRAW | H = x1, L = y1, A = x2, B = y2; modo/cor/`$0354` em memória. Destrói AF/BC/DE/HL |
| `$C069` | GFX_CLEAR | Limpa os 6 KiB da VRAM (`$8000–$97FF`). Preserva HL/DE |
| `$C06C` | VRAM_SHOW | Porta `$80` = `($00F5) AND $FE`; sombra `$00F5` intacta. Preserva AF e demais registradores |
| `$C06F` | VRAM_HIDE | Porta `$12` = 0, porta `$80` = `($00F5)` (sombra, sem `OR 1`: repouso porta = sombra, como na A); sombra intacta. Preserva AF e demais registradores |
| `$C072` | PRINT_INT | HL impresso em decimal **sem sinal** (0–65535; HL = `$FFD6` imprime `65494`, não `-42`), sem CRLF, pela saída de texto corrente. Destrói A/BC/DE/HL/flags/FAC |

## 4. Banner e detecção

- **[M]** Texto exibido do banner: `MC-1000T CCE COLOR COMPUTER `
  + CR + LF, com espaço após o `T`; **nenhum dígito de versão**
  até Marcelo avisar que há versão — quando houver, o byte
  seguinte ao `T` vira o dígito e o layout é revisto por ele.
- **[M]** Endereço liberado (decisão de Marcelo em 27/12/2026):
  a string pode sair de `$D542` e `PEEK(54601)` **não garante
  mais a letra** na T (nem `PEEK(54602)` o espaço). Nesta imagem
  o banner continua em `$D542` porque mover não deu ganho, sem
  garantia para imagens futuras. Detecção da T não é por esse
  endereço.
- **[C]** Tela de boot idêntica à da A trocando a letra:
  linha em branco, `MC-1000T CCE COLOR COMPUTER `, `14618 BYTES`,
  linha em branco, prompt. Warm reset (`EXIT`) reimprime o banner da
  mesma forma que na A.

## 5. Tokens e sintaxe

- **[M/A]** 105 palavras: 96 originais (tokens `$80–$DF`, valores e
  ordem inalterados) + 9 novas, mesmos tokens e sintaxe da A:

| Token | Palavra | Sintaxe / comportamento **[A]** |
|---|---|---|
| `$E0` | `CIRCLE` | `CIRCLE X,Y,R` sem parênteses (com parênteses: `?SN`); R 0–127 (`?FC` fora), GR/GR6/HGR/HGR2, cor corrente, clipping por ponto, `?TI` em TEXT |
| `$E1` | `BEEP` | Liga o bip de tecla (`PEEK(244)=1`) |
| `$E2` | `NOBEEP` | Desliga o bip de tecla (`PEEK(244)=0`) |
| `$E3` | `GR6` | Modo CG 128×192, 4 cores |
| `$E4` | `COLOR2` | `COLOR2=n`, paleta 2 (CSS=1); `COLOR=` paleta 1 |
| `$E5` | `HGR2` | Modo RG 256×192, paleta 0 |
| `$E6` | `CLEAR2` | Reconhecido; na T classificada dá `?FI` (sem payload/inteiros) |
| `$E7` | `TSAVE` | `TSAVE "NOME",endereço,tamanho` em fita (seção 8) |
| `$E8` | `INKEY$` | Função de string **sem parênteses e sem argumento**, só em expressão; `INKEY$()` e comando solto dão `?SN` (seção 11) |

- **[A]** As 9 palavras são reservadas (variável escalar com esses
  nomes não é utilizável; dentro de string/`REM` intactas).
  `CLEAR25` tokeniza `CLEAR2+5` e `GR66` tokeniza `GR6+6`; com espaço
  (`CLEAR 25`) vale o comando original. `BEEP ON`/`BEEPOFF` não são
  sintaxe (`?SN`, sem mudar a flag).
- **[A]** Tokenização byte a byte idêntica à da A para qualquer
  linha (incluindo programas antigos sem as palavras novas, que
  tokenizam como na original), e `LIST`/`EDIT` expandem os tokens
  igual à A (espaços em volta de token como sempre). Sem abreviação
  de três letras **[M]** — não existe no MC-1000.
- **[A]** `COLUMN` é token original; na T classificada
  `COLUMN 80`/`COLUMN 32` dão `?FC` (sem payload, sem pedir
  fita) e não ativam a trava gráfica. `WIDTH n` valida
  1..largura da tela corrente (fora: `?PI`), só largura de
  impressão, nunca carrega nem ativa payload.
- **[M]** Trava gráfica (27/12/2026, precedente da B):
  `CIRCLE`, `COLOR2` e `HGR2` dão `?FC` antes de qualquer
  parse/efeito colateral até o `GR6` residente habilitar
  (`GFXACT`, seção 6); `GR6` com sintaxe inválida não ativa.
  Comandos originais (`GR`/`HGR`/`COLOR`/`PLOT`/`DRAW`/`SET`/
  `TEXT`/`HOME`) não são travados e não ativam. Depois do
  `GR6`, os três funcionam com os erros próprios de sempre
  (`?TI`/`?PI`/`?SN`/`?FC` de raio). Erros da T seguem códigos
  de duas letras.
- **[C]** Tokens `$E9–$EF` são reconhecidos na T classificada
  e dão `?FI` (`KILL`/`RENAME`/`COPY`/`MOVE`/`FORMAT` etc.),
  sem o hardware correspondente.

## 6. Mapa de RAM / PEEK garantido

**[M]** `PEEK`/`POKE` padrão idênticos aos da A: o mapa de variáveis
do sistema em RAM é o documentado para a A (documento de rotinas,
seção 10), com as exceções da seção 7. Em particular:

| Endereço | Dec. | Garantia |
|---|---:|---|
| `$00F4` | 244 | Flag do bip de tecla: 1 = ligado (boot frio), 0 = desligado; warm reset e `DEBUG` preservam; só o bip de tecla passa por ela — `CHR$(7)`, fim de linha, boot e `SOUND`/`TEMPO` independentes **[A]** |
| `$011B` | 283 | `KEY0`: código da última tecla varrida; base do `INKEY$` com 285. Em modo de jogo, `KEY0–KEY3` = até 4 teclas simultâneas **[A]** |
| `$011D` | 285 | Em modo BASIC: `$FF` = tecla pressionada na última checagem, `$00` = nenhuma; em modo de jogo é `KEY2`, intocado **[A]**. Cadência de atualização: seção 11 |
| `$011E` | 286 | Código da tecla já tratada (borda p/ bip e CTRL-C/S) em BASIC; `KEY3` em jogo **[A]** |
| `$00F0–$00F3` | 240–243 | **[M]** Reservados (contadores do SD na B): nascem **zerados** no boot frio e a ROM T **nunca escreve** neles **[C]** |
| `$01D5–$01D6` | 469–470 | **[M]** Idem: zerados no boot frio, ROM nunca escreve **[C]** |
| `$000F` | 15 | **[C]** Modo de texto: sempre 0 (32 colunas) após boot/`HOME`/`COLUMN`; sem cartão de 80 (seção 7.2) |
| `$012D` | 301 | **[C]** Bit 1 (cartão de 80 presente) sempre 0; demais bits (estado da sequência ESC) como na A |
| `$0128` | 296 | Destino `PR#`: sempre 0 na T (seção 7.1) **[C]** |
| `$00F5`/`$00F6` | 245/246 | Sombra da porta `$80` / cor de desenho corrente 0–3 **[A]** |
| `$0106` | 262 | Flag de modo: `$FF` = BASIC, `$00` = jogo, `$01` transitório de carga **[A]** |
| `$0113–$0114` | 275 | Largura da linha de texto: 32 fora dos modos do payload; nunca 80 pelo cartão **[C]** |
| `$0120`/`$0130` | 288/304 | Hooks JOB/JOBM (seção 9) **[A]** |
| `$0303` | 771 | Vetor `USR`, livre (seção 2) **[M/A]** |
| `$0342` | 834 | Largura de linha do `PRINT` (`WIDTH_CUR`, padrão 32) **[A]** |
| `$0353`/`$0354`/`$0358` | 851/852/856 | Paleta / desenha-apaga / modo gráfico (0 TEXT, 1 GR, 2 HGR/HGR2, 3 GR6) **[A]** |
| `$0360` | 864 | `SLOW_FLAG`: 0 = FAST, 1 = SLOW (corrigido na A) **[A]** |
| `$038C`/`$0390` | 908/912 | `TYPE` do valor no FAC / flag de string, inclusive com inteiros `CLEAR2` **[A]** |
| `$0392–$0393` | 914 | Himem (`MEMSIZ`) e tetos de payload (seção 8) **[A]** |
| `$03BF–$03C2` | 959 | FAC MBF32 (com inteiros ativos e `TYPE ≥ 2`, int32 cru little-endian) **[A]** |
| `$0070–$00C9` | 112–201 | Vetores V0–V29 dos inteiros: no boot, comportamento original; `CLEAR2` copia a tabela dos inteiros por cima. Destinos internos não garantidos (seção 13); `POKE` neles quebra os inteiros, como na A **[A]** |
| `$00CA` | 202 | Flag de inteiros ativos **[A]** |
| `$00D7`/`$00D8`/`$00DB` | 215/216/219 | Estado do payload de texto (modo pedido / carregado / modo ativo), como na A **[A]** |
| `$0101` | 257 | `GFXACT` da trava gráfica: 0 no boot frio, 1 após `GR6` válido; warm/`EXIT`, `NEW` e `DEBUG` preservam; `POKE 257,1` ativa e `POKE 257,0` desativa, como na B **[M]** |
| `$0100` | 256 | Flag de payload: 0 na T (sem payload) **[C]** |
| `$00DC` | 220 | **[C]** Reservado da T: contador/estado da varredura rareada (seção 11). Na A nasce zerado e a ROM nunca escreve; na T o valor **não é garantido** (contador 0–7 e bits internos) e `POKE` nele só afeta a fase do rareamento |

- **[A]** Boot frio zera `$0100–$01FF` inteiro (correção da A/B);
  warm reset preserva programa e estado conforme a A.
- **[C]** Conteúdo de RAM livre não listada acima (ex.: `$0040–$006F`,
  trechos de `$00CD–$00EF` fora do estado do payload) não é
  garantido nem deve ser usado como armazenamento pela ROM de forma
  observável entre comandos. O estado novo da T (contador da
  varredura rareada, seção 11) mora no endereço reservado `$00DC`
  da tabela acima — zerado no boot frio pelo mesmo laço que zera
  `$00CA–$00F4`, fora dos parâmetros dos payloads
  (`$00CD–$00D8`/`$00DB`), dentro da área que o `DEBUG`
  salva/restaura (`$0060–$00F6`) e sem colidir com
  240–244/283/285/469/470.

## 7. Exclusões e comportamento definido

### 7.1 Impressora original — `PR#1`/`PR#2` **[M]**

Na A, `PR#` aceita 0/1/2 (tela/impressora/ambos) e qualquer outro
valor dá `?PI` (conferido em emulador: `PR#3` e `PR#-1` → `?PI`;
`PR#0.9` trunca para 0; `PR#"X"` → `?TI`; `PR#` sem expressão →
`?FO`). Na T **[C, coerente com a A]**:

- `PR#0` é o único destino válido: tela, comportamento da A.
- `PR#1` e `PR#2` dão **`?PI`**, com a mesma forma de erro de
  qualquer comando (seção 10): a linha/programa para no comando,
  comandos seguintes na mesma linha não executam, destino `$0128`
  permanece 0.
- `PR#3`/`PR#4`/`PR#5` (arquivo SD/serial na B) também `?PI`, como
  já era na A. Expressão é avaliada e truncada como na A antes da
  validação (`PR#1.9` → `?PI`; `PR#0.9` → tela); string → `?TI`;
  sem expressão → `?FO`, como na A.
- Nenhum caminho da ROM T acessa as portas `$04`/`$05` (impressora),
  nem no boot, nem em `PRINT`/`LIST`, nem nos vetores
  `PRN_SEND`/`PRN_STATUS` (stubs da seção 3.4).

### 7.2 Cartão de 80 colunas MC6845 **[M]**

Sai o suporte ao cartão (rotinas e memórias dele); fica o
`COLUMN 80`/`32` do payload de texto. Na T **[C]**:

- A ROM nunca acessa as portas `$10`/`$11` (MC6845), nem na detecção
  do boot (na A o boot escreve uma vez em cada uma — divergência
  declarada). A porta `$12` (banco de vídeo do MC6847) continua em
  uso normal (`VRAM_HIDE` etc.).
- Texto é sempre o de 32 colunas do MC6847 (VRAM `$8000–$81FF`,
  largura 32) fora dos modos do payload; não há VRAM de texto em
  `$2000`, nem cursor/vetores de cursor de 80 colunas: os vetores em
  `$00F7`/`$00F9` apontam sempre para as rotinas de 32 colunas
  (destinos internos não garantidos).
- `$000F` = 0 e bit 1 de `$012D` = 0 sempre (seção 6); `POKE 15,1`
  seguido de `HOME` (comando ou vetor `$C021`) volta a 32 colunas e
  zera `$000F` — na A isso ligava o modo de 80 do cartão.
- `COLUMN 80`/`COLUMN 32`/`TEXT`/`WIDTH` têm exatamente a semântica
  da A com o payload `TXPRN` (seção 8): `COLUMN 80` = mono 64×32,
  `COLUMN 32` em GR/GR6 = colorido 32, transição direta entre eles
  sem fita, sair do mono é `TEXT`; `COLUMN` com valor fora de 32/80
  → `?PI`, string → `?TI` (como na A, conferido em emulador).
  `WIDTH` em texto comum valida 1..32.

### 7.3 SD, Centronics/RS-232/PS/2 da PL48, disquete **[M]**

Nunca existiram na A; na T continuam ausentes, com o comportamento
da A onde a sintaxe encosta **[C]**:

- Sem tokens `KILL`/`RENAME`/`COPY`/`MOVE` (seção 5); sem
  `PR#3`/`PR#4`/`PR#5` (`?PI`, seção 7.1); sem `EXIT [N]` da B —
  `EXIT` é o warm reset da A; sem `LIST` string (`LIST "X"` →
  `?SN`, como na A, conferido); sem `INPUT` de arquivo.
- `FRE(1)`–`FRE(5)` não são especiais: como na A/original, qualquer
  argumento numérico ≠ forma de string devolve a memória livre igual
  a `FRE(0)` (conferido: `FRE(1)` = `FRE(5)` = 14.614 no boot).
- `LOAD`/`SAVE`/`TLOAD`/`TSAVE` são só fita, com a sintaxe e os
  nomes da A (sem nome 8.3 de SD, sem diretórios).
- A ROM nunca acessa as portas `$08`/`$09` (CH376) nem `$0A`
  (paginação da PL48).
- O despachante `B_EXT` da B não existe na T: `$C14E` não é vetor
  nem ponto de entrada (endereço interno livre, seção 13).
  **[C]** O build não pode emitir em `$C14E` a assinatura de
  detecção da B (`CD A5 FF … C9` com ponteiro em faixa), para um
  programa que detecta a B não confundir a T com ela.
- Contadores do SD (240–243/469/470) reservados e zerados
  (seção 6).

## 8. Fita e payloads

- **[M/A]** Formato de bloco, núcleos (vetores `$C00F`/`$C012`/
  `$C015`), validação de cabeçalho/destino sem escrever em caso de
  rejeição, timeout de borda ~3,9 s/fase, retorno com EI, mensagem
  de rebobinar e repetição: idênticos aos da A. Fita gravada na T
  lê na A/original e vice-versa.
- **[M]** Temporização da fita **congelada ciclo a ciclo**: os
  laços de leitura/escrita de bit, calibração e tom guia mantêm os
  tempos da A; otimização não entra neles (seção 12).
- **[A]** `SAVE`/`LOAD` de programa, `TLOAD` (bloco para `$0100`,
  entrada `$0200`, modo de jogo) e `TSAVE "NOME",endereço,tamanho`
  (nome literal 1–12 caracteres, tamanho zero / endereço `< $0100` /
  fim `>= $C000` → `?PI`, linha encerra no comando) como na A.
- **[M/A]** `CLEAR2` completo por fita: payload `INT32` de 1.908 B
  em `$3800–$3F73`, himem limitado a `$3800`, inteiros exatos
  `AB%`/`AB!` com a semântica da A (trunca em direção a zero, fora
  da faixa `?SE` sem gravar, tipo errado `?TI`; antes de ativar,
  `AB%`/`AB!` dão `?SN`). Sem inteiros residentes na ROM.
- **[M/A]** Payload de texto `TXPRN` de 1.430 B em `$326A–$37FF`
  (magic `IA` em `$37F2`), carregado uma vez e alternado sem fita
  entre mono e colorido; blocos de outro nome são pulados pelo
  loader; payload corrompido recarrega; sem fita, repete pedindo.
  `CLEAR2` e texto coexistem nos dois sentidos sem recarga e sem
  tocar o vetor `USR`.
- **[A]** Endereços de RAM dos payloads, tetos (`$3269`/`$37FF`),
  entradas do `TXPRN` (`$326A` install, `$326D` deactivate,
  `$3270` activate, `$3273` putchar, `$3276` vtab) e valores de
  `FRE(0)` com payload são os da A — são interface com arquivos de
  fita existentes, não endereços internos livres.

## 9. Hooks e vetores em RAM

Preservados com a semântica da A **[M/A]**; destinos internos para
onde apontam não são garantidos (seção 13):

- `JOB` (`$0120`, padrão RET) e `JOBM` (`$0130`, padrão cursor
  piscante; `POKE 304,201` = cursor estável, `POKE 304,195` =
  piscante): chamados a cada varredura de teclado. **[C]** Como a
  varredura do laço de comandos é rareada (seção 11), a cadência de
  JOB/JOBM **durante `RUN`** acompanha a varredura (1 em 8 comandos);
  no editor, `INPUT`, `DEBUG`, pausa e vetores `KEY`/`KEY_POLL`/
  `KEY_SCAN`, cadência da A. (O hook JOB do Ensjo já era incompatível
  com a A/B.)
- `USR` (`$0303`): livre, padrão `?PI` (seção 2).
- IRQ IM1 (`$0038`): reset instala `JP` para a rotina de música;
  programa em modo de jogo pode substituí-lo como na original.
- `RST $30` (`$0030`): fora do `DEBUG`, RAM livre; o `DEBUG`
  instala o breakpoint.
- Trampolins `OUT` (`$0306`) e `INP` (`$033E`), vetores de cursor
  (`$00F7`/`$00F9`, sempre 32 colunas) e vetores V0–V29 dos
  inteiros (`$0070–$00C9`): comportamento da A.

## 10. Erros

- **[A]** Códigos de duas letras, mesmos significados e mesmas
  condições da A: `NF SN RG FD PI SE FM LI II MR DZ DI TI FC CL CC
  NC FI FO` (`FI` = payload de fita não confere, só A/T). Formato
  `?XX ERRO` e, em programa, `?XX ERRO EM n`, com os bips e a volta
  ao prompt da A. Nenhum código novo; exclusões reusam códigos
  existentes (`?PI` para `PR#1`/`PR#2`, seção 7.1) **[C]**.
- **[A]** Erro para a execução no comando que falhou; `CONT`,
  `ON ERROR` (não existe), trace `TRO` e demais semânticas como
  na A.

## 11. Teclado rareado e `INKEY$`

- **[M]** A varredura de teclado do laço de execução de comandos é
  rareada: **1 em cada 8 comandos**, em vez de a cada comando como
  na A. É a principal fonte de ganho em laços BASIC.
- **[M]** `INKEY$` força leitura fresca antes de responder: avalia
  o teclado na hora, sem esperar a próxima varredura do laço.
- **[C]** Escopo do rareamento: só a checagem entre comandos
  durante `RUN` (a que atualiza 283/285/286, trata CTRL-C/CTRL-S/
  espaço e chama JOB/JOBM). Editor de linha, modo direto, `INPUT`,
  pausa (`^S`), `DEBUG` e os vetores `KEY`/`KEY_POLL`/`KEY_SCAN`
  varrem como na A, sem rareamento.
- **[C]** Latência garantida: tecla pressionada e mantida durante
  `RUN` é percebida pela checagem do laço em no máximo 8 comandos;
  `INKEY$` a percebe na avaliação. `^C` quebra e `^S` pausa com
  essa latência máxima em FAST; em SLOW a leitura é a cada
  comando. Espaço em FAST não tem efeito; em SLOW provoca a
  pausa breve antiga por comando, sem pausa automática
  adicional; quem para é o ^S, nos dois modos. Bip continua 1×
  por tecla nova, conforme `PEEK(244)`.
- **[A/C]** Semântica do `INKEY$` igual à da A — não bloqueia, `""`
  sem tecla, 1 caractere com tecla, sem fila nem consumo, tecla
  segurada repete, joystick entra como tecla, `^C`/`^S` não são
  entregues como `CHR$(3)`/`CHR$(19)` em programa rodando, espaço
  segurado devolve `" "` — com uma diferença de fonte: na A ele lê
  o estado 283/285 da última checagem; na T ele **atualiza** esse
  estado com leitura fresca e responde dela. Avaliações repetidas
  no mesmo comando veem o mesmo estado atualizado **[C]**.
- **[C]** `PEEK(283)`/`PEEK(285)` **não** forçam varredura: leem o
  estado da última checagem (laço rareado, `INKEY$`, editor etc.).
  A equivalência da A "`INKEY$` = `IF PEEK(285) THEN
  CHR$(PEEK(283))`" vale quanto à fonte dos valores, não quanto ao
  instante: no mesmo comando, `INKEY$` pode ver tecla que o
  `PEEK(285)` anterior ainda não viu.
- **[C]** Implementação do contador: byte reservado `$00DC`
  (seção 6). Modo direto varre a cada comando e arma o contador
  para o primeiro comando do `RUN` varrer; o prompt faz o mesmo.
  Avaliações repetidas do `INKEY$` no mesmo comando leem o estado
  atualizado pela primeira (sem varrer de novo). `^C`/`^S` vistos
  pelo `INKEY$` devolvem `""` sem bipar no ato: quem bipa (1×) e
  quebra/pausa é a próxima varredura do laço, dentro da latência
  garantida; espaço devolve `" "` nos dois modos (em SLOW, a
  pausa breve sai na varredura do laço).
  A cadência de `RANDOM` e do piscamento do cursor acompanha a
  varredura, como a de JOB/JOBM (seção 9).

## 12. Critério de otimização

- **[M]** Z80 nativo (a ROM original é assembly 8080 disfarçado;
  a T usa o conjunto Z80 onde pagar). Velocidade primeiro onde o
  custo de memória é pequeno; `JR` só em caminho frio; `IX`/`IY`
  só onde pagar; registradores sombra (`AF'`/`BC'`/`DE'`/`HL'`)
  **não** são usados pela ROM (ficam livres para o programa do
  usuário, inclusive através de chamadas aos vetores — exceto onde
  a convenção da A já os destruía, ex.: breakpoint do `DEBUG`).
- **[M]** Fita congelada ciclo a ciclo (seção 8). **[C]** Também
  preservam temporização observável: `DELAY` (vetor `$C048`),
  durações de `SOUND`/`TEMPO`/bip, tempo da IRQ de música,
  debounce de teclado (~7 ms) e timeouts de fita. Fora isso,
  timing de laço **não** é garantido (seção 13) — programa que
  conta ciclos de instrução do interpretador muda de velocidade,
  que é o objetivo da T.
- **[M]** Sem meta mínima de ganho; ganho se mede (harness
  diferencial reporta ticks por caso) e se reporta, não se promete
  número.
- **[M]** Prioridade de otimização (determinação de 2026-12-21
  05:11): otimizar o que for possível, **principalmente a parte
  gráfica** — nesta ordem de impacto esperado **[C]**:
  `PLOT`/`UNPLOT` (ponto), linha incremental de `DRAW`/`UNDRAW` e
  `LINE_DRAW` com **pixels idênticos** aos da A, `CIRCLE`, `SET`,
  limpeza/preenchimento de VRAM (`LDIR`/laço com `PUSH` onde pagar),
  `PUTCHAR` e scroll de texto (inclusive nos modos `COLUMN`), e
  `SHAPE`/colisão se pagar. Otimizar gráfico nunca muda pixel, cor,
  clipping nem erro: a VRAM final byte a byte é o critério
  (seção 15).
- **[C]** Espaço liberado pelas exclusões (cartão de 80, impressora)
  e pela reescrita é da implementação: pode virar velocidade,
  tabelas ou folga; não vira recurso novo sem decisão de Marcelo,
  nem muda `FRE(0)`/mapa de RAM.

## 13. O que NÃO é garantido

- **[M]** Endereçamento (decisão de Marcelo em 27/12/2026):
  compatibilidade de endereços só dos bytes lidos no início da
  RAM (mapa/semântica `PEEK`/`POKE`/hooks, seção 6) e da tabela
  jumper ampliada pela A mantida na T: 33 vetores originais em
  `$C000–$C060` + 6 novos da A em sequência em `$C063–$C072`
  (`PLOT_POINT`, `LINE_DRAW`, `GFX_CLEAR`, `VRAM_SHOW`,
  `VRAM_HIDE`, `PRINT_INT`), convenções da A (seção 3). Todo o
  código das rotinas fora da tabela jumper — inclusive a string
  do banner (seção 4) — pode morar em outro endereço que na
  A/original, ser movido/reordenado/embutido inline/reescrito.
  Exemplos que **não** valem na T: PUTCHAR interno, tratador de
  erro, tokenizador, despacho de comandos/funções, handlers,
  matemática float, `DEBUG`, tabela de palavras-chave, destinos
  dos vetores em RAM (IRQ, cursor, V0–V29, JOBM padrão). Chame
  pelos vetores.
- **[M]** Endereços avulsos da A/B (`$CCB7`, `$D48F`, `$D4D9`,
  `$DB39`, `$F8A4`, `$FCFD`) e o `B_EXT` (`$C14E`): não são pontos
  de entrada na T; os 6 vetores novos moram em `$C063–$C072`.
  Sem compatibilidade dupla.
- **[M]** `RESET` em `$C063`: não existe; `$C063` é `PLOT_POINT`.
- **[C]** Timing de laço do interpretador, número de ciclos por
  comando, cadência exata de JOB/JOBM em `RUN` além do bound da
  seção 11, e registradores/flags fora das convenções da seção 3.
- **[C]** Conteúdo de RAM livre, bytes de ROM fora da tabela
  jumper lidos por `PEEK` (inclusive o banner, seção 4), e
  comportamento de `POKE` em ROM (não escreve, como sempre) ou
  nos vetores V0–V29/hooks além do documentado.
- **[C]** Os endereços internos que o harness diferencial usa como
  instrumentação (perfil da A: saída de caractere, erro, núcleos de
  fita, laço principal, tokenizador, entrada direta) são ferramenta
  de teste, **não** contrato: quando a T mover uma rotina interna,
  atualiza-se o perfil do harness, não a ROM.

## 14. Divergências esperadas em relação à A (lista exaustiva)

Só estas diferenças observáveis são permitidas; o harness as declara
caso a caso e qualquer outra é falha:

1. Banner/boot: `MC-1000T` em vez de `MC-1000A` na tela; o
   endereço da string não é garantido na T (seção 4), logo
   `PEEK(54601)` não é detecção garantida.
2. Vetores `$C063–$C072` novos (`PLOT_POINT`…`PRINT_INT`); `RESET`
   só em `$C000`.
3. `PR#1`/`PR#2` → `?PI`, destino sempre 0; vetores
   `PRN_SEND`/`PRN_STATUS` são stubs com carry=1; portas `$04`/`$05`
   nunca acessadas.
4. Sem cartão de 80 colunas: portas `$10`/`$11` nunca acessadas
   (inclusive no boot), `$000F`/bit 1 de `$012D` sempre 0, `HOME`
   sempre 32 colunas, largura de texto nunca 80 pelo cartão.
5. Varredura de teclado do laço de comandos 1 em 8, com a latência
   e a cadência de JOB/JOBM da seção 11; `INKEY$` com leitura
   fresca.
6. Velocidade/timing de laço (mais rápida onde otimizada), exceto
   os tempos preservados da seção 12.
7. Trava gráfica: `CIRCLE`/`COLOR2`/`HGR2` dão `?FC` até o
   `GR6` habilitar (`GFXACT` `$0101`/`PEEK(257)`), seção 5.
8. Classificação A/B/C/T: sem payload na T — `CLEAR2` `?FI`,
   `COLUMN 80/32` `?FC`, `INPUT$`/`PUT$` `?FC`, `PR#3–#6`
   `?FI`, tokens `$E9–$EF` `?FI`; `GR6` é residente direto.

## 15. Garantia funcional gráfica e COLUMN

> Atualização de 27/12/2026: na T classificada não há COLUMN
> nem payload (seção 5) — a subseção 15.1, da era do payload,
> não se aplica à T vigente; vale como registro do
> comportamento da A. Os comandos gráficos da 15.3 valem após
> a ativação pelo `GR6` (trava gráfica, seção 5); antes dela,
> `CIRCLE`/`COLOR2`/`HGR2` dão `?FC` sem efeito colateral.

Determinação de Marcelo (2026-12-21 05:11) **[M]**: "Otimizar o que
foi possível, principalmente na parte gráfica. Garantir que o column
chame o payload e as escritas e entradas no modo gráfico e seus
comandos gráficos, todos funcionem." Esta seção transforma isso em
garantia verificável; o comportamento de referência é o da A **[A]**,
conferido nas suítes da A e, nos limites abaixo, em emulador nesta
fase. Divergência aqui é bug, mesmo que o restante do BASIC passe.

### 15.1 COLUMN chama o payload

- **[A]** `COLUMN 80` chama/carrega o payload `TXPRN` de fita na
  primeira vez (blocos de outro nome pulados, payload corrompido
  recarrega, sem fita repete pedindo) e ativa o texto **mono
  64×32** sobre o HGR. `GR`/`GR6` + `COLUMN 32` carrega o mesmo
  payload e ativa o **colorido 32 colunas** (GR 32×10, GR6 32×32).
- **[A]** Alternâncias sem recarregar: mono → `COLUMN 32` vai direto
  ao colorido GR6; colorido → `COLUMN 80` volta ao mono; repetir o
  `COLUMN` do modo já ativo não faz nada (não limpa, não pede fita);
  sair de qualquer modo de texto do payload é `TEXT`; segunda
  chamada após `TEXT` reativa **sem fita** (payload íntegro em RAM),
  inclusive após warm reset. Variáveis e programa são preservados
  nas alternâncias; a carga inicial limpa variáveis como na A.
- **[A]** Matriz de transições da A vale inteira (a partir de TEXT,
  GR, GR6, HGR, HGR2, mono e colorido, `COLUMN 80`/`32`/`TEXT`
  chegam ao mesmo estado: modo, `GFX_MODE`, largura, himem
  `$3269`, estado `$00D7`/`$00D8`/`$00DB`). Nos modos do payload,
  `GR`/`GR6`/`HGR`/`HGR2` dão `?TI` (travados), mas
  `PLOT`/`CIRCLE` desenham sobre o texto.
- **[A]** Coexistência com `CLEAR2` nos dois sentidos, sem recarga
  de nenhum dos payloads: inteiros `AB%`/`AB!` funcionam dentro do
  mono e do colorido e após `TEXT`; ativar/desativar texto não
  altera o vetor `USR` `$0303` nem o primário dos inteiros;
  `FRE(0)` com os dois = 11.392 (teto do texto).

### 15.2 Escritas e entradas nos modos COLUMN e gráficos

- **[A]** `PRINT` funciona em TEXT, GR, GR6, HGR, HGR2, mono e
  colorido, com cursor, quebra de linha e scroll do modo corrente;
  `TAB(n)`, `SPC(n)` e `VTAB(n)` **dentro do `PRINT`** posicionam
  como na A (`VTAB` fora do `PRINT` é `?SN`; `VTAB(16)` em texto de
  16 linhas é `?PI`). `HOME` limpa e volta ao canto em todos os
  modos; `INVERSE`/`NORMAL` valem também nos modos do payload;
  controles `CHR$(8)` (BS), `CHR$(26)` (limpa) e a sequência
  `ESC = linha coluna` onde a A prevê, com a mesma codificação.
- **[A]** `INPUT` (numérico e string, com prompt) funciona nos
  modos mono e colorido e nos modos gráficos, com eco e edição da
  linha como na A; programa que alterna `COLUMN 80`/`32` entre
  `INPUT`s preserva as variáveis lidas. `LIST` imprime no modo
  corrente, inclusive mono/colorido. Edição de linha do editor e
  do `EDIT` nos modos do payload: comportamento da A.
- **[C]** A garantia acima é sobre o resultado observável (tela/
  VRAM, saída, variáveis, erros), não sobre o caminho interno:
  `PUTCHAR`/scroll podem ser reescritos e otimizados (seção 12)
  desde que a VRAM final e o cursor sejam os da A.

### 15.3 Comandos gráficos, limites e erros

Limites e erros da A **[A]** (conferidos em emulador):

| Comando | Modos / limites | Fora de faixa |
|---|---|---|
| `GR` | CG 128×64, 4 cores (`COLOR=0–3`) | nos modos COLUMN: `?TI` |
| `GR6` | CG 128×192, 4 cores | idem |
| `HGR` / `HGR2` | RG 256×192 (`HGR2` paleta 0, `COLOR2=n` paleta 2) | idem |
| `COLOR=n` / `COLOR2=n` | n = 0–3, troca de paleta na hora sem redesenhar | `?PI` |
| `PLOT x,y` / `UNPLOT x,y` | x/y dentro do modo (GR 0–127/0–63, GR6 0–127/0–191, HGR/HGR2 0–255/0–191); sobre texto COLUMN permitido | `?PI` (inclusive negativo); em TEXT `?TI` |
| `DRAW x,y` / `UNDRAW x,y` | linha do último ponto plotado até x,y, pixels idênticos aos da A (inclusive diagonais e reversas) | destino fora do modo: `?PI`; em TEXT `?TI` |
| `SET x,y` | célula de texto gráfico GR 0–63/0–31, origem do próximo `SET` | fora da faixa **não dá erro** na A (comportamento preservado, VRAM igual); em TEXT `?TI` |
| `CIRCLE X,Y,R` | GR/GR6/HGR/HGR2 e sobre texto COLUMN, clipping por ponto, R 0–127 | R fora: `?FC`; centro negativo: `?PI`; em TEXT `?TI`; parênteses: `?SN` |
| `TEXT` / `HOME` | sai do modo gráfico/COLUMN para o texto 32; `HOME` limpa no modo corrente | — |

- **[A]** Cantos e bordas de cada modo (0,0), (máx,0), (0,máx),
  (máx,máx), círculo centrado no canto com raio máximo e raio 0,
  diagonal de canto a canto: VRAM final byte a byte igual à da A.
- **[M/C]** É essa igualdade de VRAM — não a semelhança visual — o
  critério de aceite da otimização gráfica: linha incremental,
  ponto e círculo otimizados produzem exatamente os mesmos bytes.

## 16. Verificação

- `diferencial.py` (neste diretório) roda os mesmos programas
  BASIC e trechos LM via tabela nas ROMs A e T em emulador,
  comparando saída impressa capturada, erro, tela/VRAM, `PEEK`s
  selecionados, bytes tokenizados e portas das exclusões;
  divergências esperadas são declaradas por caso (seção 14), nunca
  escondidas. Sem imagem T, roda A×A como sanidade (zero
  divergência) e diz isso claramente.
- A matriz gráfica/COLUMN do harness cobre: desenho nos 4 modos
  (cantos, linhas, diagonais, `UNPLOT`/`UNDRAW`, `SET`, `CIRCLE`
  com clipping e bordas), fora de faixa e erros de cada comando,
  texto em modo gráfico (`TAB`/`SPC`/`VTAB`, `HOME`,
  `INVERSE`/`NORMAL`, `ESC=`, scroll), `COLUMN 80`/`32` com payload
  real de fita simulada (carga, segunda chamada sem fita,
  alternâncias, `HOME`/`TAB`/`INVERSE` no mono, `PLOT`/`CIRCLE`
  sobre o texto, modo travado `?TI`, `LIST` no mono), `INPUT` em
  programa nos modos COLUMN e gráfico (tecla injetada no KEY
  interno) e coexistência `CLEAR2`↔`COLUMN` nos dois sentidos —
  sempre comparando VRAM byte a byte, tela, saída, erro e PEEKs.
  Lacunas declaradas do harness: editor de linha/`EDIT` interativo,
  matriz AY/debounce real do teclado e forma de onda da fita não
  são provados aqui (seção 8); a garantia da seção 15.2 para
  edição vale pelo comportamento da A e pelas suítes dela.
- As suítes da A (`test_*.py` em `correcoes/coluna-sem-usr/`)
  continuam sendo a referência de comportamento detalhado dos
  recursos herdados; adaptá-las à T é trabalho das fases seguintes,
  atualizando o perfil de endereços internos quando necessário.
