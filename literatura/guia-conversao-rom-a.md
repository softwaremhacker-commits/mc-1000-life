# Guia de conversão — dos livros ZX81/TK para o MC-1000 com ROM A

Guia original, escrito para esta pasta. Não reproduz texto nem listagens
das obras catalogadas; serve para adaptar, programa a programa, o material
de estudo obtido nos acervos de preservação.

## Princípios

1. **Só ROM A e a própria fita.** Nada de payload: sem `CLEAR2` (sem
   inteiros `AB%`/`AB!`) e sem `COLUMN 80`/`COLUMN 32`.
2. **Melhorar onde a ROM A ajuda:** `GR6` (gráfico colorido), `COLOR2`,
   `HGR2`, `CIRCLE X,Y,R` (raio 0–127) e `BEEP`/`NOBEEP`, declarando por
   programa os comandos exclusivos usados.
3. **Listável e testável:** BASIC em texto (`.bas`), fita WAV/CAS gerada da
   listagem, teste em emulador com a ROM A vigente antes de publicar.
4. **Adaptações declaradas:** cada conversão registra o que mudou em
   relação ao original (tela, teclado, som, temporização) e por quê.

## Diferenças que mais aparecem

- **Tela:** o ZX81/TK trabalha com 32×24 caracteres e blocos semigráficos
  64×48 monocromáticos. No MC-1000, texto é 32 colunas e o gráfico da
  ROM A chega a `GR6`; desenhos de blocos devem ser redesenhados, não
  transcritos célula a célula. `PLOT`/`UNPLOT` do Sinclair viram desenho
  em modo gráfico, e círculos desenhados por laço podem virar `CIRCLE`.
- **Strings:** o Sinclair BASIC fatia strings com `A$(TO n)`, `A$(n TO)`
  e `A$(n TO m)`; no MC-1000 usam-se `LEFT$`, `RIGHT$` e `MID$`. Não há
  `READ`/`DATA` no Sinclair clássico — os livros emulam com strings ou
  `VAL`; no MC-1000, `READ`/`DATA`/`RESTORE` existem e simplificam.
- **Funções:** `VAL`, `STR$`, `CHR$`, `CODE` (Sinclair) correspondem a
  `VAL`, `STR$`, `CHR$`, `ASC` no MC-1000. `RND` no Sinclair é função sem
  argumento; no MC-1000, `RND(n)`.
- **Teclado e temporização:** `INKEY$` existe nos dois, mas os códigos e o
  ritmo diferem; laços de espera calibrados para o Z80 a 3,25 MHz do
  ZX81 precisam de recalibragem, e o modo SLOW/FAST do Sinclair não tem
  equivalente — no MC-1000 o programa roda sempre em velocidade cheia.
- **Som:** o ZX81 original é mudo; rotinas de som por software dos livros
  podem virar `BEEP`/`CHR$(7)` ou ficar como estão, declarando a escolha.
- **Memória:** programas de 1K/2K do TK cabem com folga; os de 16K devem
  ser conferidos contra a RAM livre da ROM A sem payload.

## Assembler Z80

- O Z80 é o mesmo; o que muda é o entorno: mapa de memória, vídeo
  (MC6847 no MC-1000 contra o display file do ZX81), teclado, som e
  rotinas da ROM. Rotina dos livros só entra adaptada e comentada, com os
  endereços de chamada da ROM A conferidos na documentação de rotinas do
  projeto — nunca com endereços do ZX81 transplantados sem conferência.
- Código relocável e rotinas de cálculo puro (multiplicação, conversão
  decimal/hexadecimal, ordenação) tendem a portar quase sem mudança;
  rotinas de tela, teclado e fita são reescritas para o MC-1000.

## Ordem sugerida

1. `30 Jogos para TK82 e CP200` e `45 Programas Prontos` — listagens
   curtas e completas, boas para validar o fluxo.
2. `Programas para Jovens Programadores` — programas de iniciante, tela
   simples.
3. `200 Desenhos` — redesenho em `GR6`/`CIRCLE`.
4. Demais títulos de BASIC, do mais curto ao mais longo.
5. Rotinas de `Código de Máquina para TK e CP 200` e `40 Rotinas`,
   selecionadas pelo que faz sentido no MC-1000.
