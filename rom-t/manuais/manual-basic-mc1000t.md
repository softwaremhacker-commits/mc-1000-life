# Manual do BASIC MC-1000T

Preparado por Marcelo Coelho Silva.

A ROM T é uma ROM A otimizada, sem recurso de payload e com
somente algumas instruções novas em relação à original de fábrica.
O banner exibido é `MC-1000T ` seguido de `CCE COLOR COMPUTER`
(caractere de versão: espaço), mas o endereço da string não é
garantido nesta ROM: `PEEK(54601)` não serve como detecção da
variante. `FRE(0)` no boot vale 14.614. Imagem deste manual:
`mc1000t-16k.bin`, 16.384 bytes, CRC32 `b909b304` (folga de 97
bytes em 40 fragmentos).

Residentes na T: `GR6`, `COLOR2`, `HGR2`, `CIRCLE`, `INKEY$`,
`BEEP`/`NOBEEP`, `TSAVE`, `WAIT` com timeout e os vetores
gráficos próprios em `$C063`–`$C072` (`PLOT_POINT`, `LINE_DRAW`,
`GFX_CLEAR`, `VRAM_SHOW`, `VRAM_HIDE`, `PRINT_INT` sem sinal).
Em `FAST`, a varredura de teclado no laço de comandos é rareada
1 em 8, com `INKEY$` fresco e latência máxima de 8 comandos para
`^C`/`^S`; o espaço não tem efeito sobre a execução. Em `SLOW`, a
leitura é feita a cada comando, sem pausa automática adicional
entre comandos, e o espaço apertado provoca a pausa breve a cada
comando enquanto segurado. Quem coloca a execução em pausa é o
^S, nos dois modos; a flag é `PEEK(864)` (`FAST` = 0, `SLOW` = 1).
O rareamento vale só para a checagem entre comandos do BASIC:
rotinas em linguagem de máquina chamadas por `CALL`/`USR` e os
vetores de teclado (`KEY`, `KEY_SCAN`) leem o teclado diretamente,
sem rareamento, nos dois modos.

**Trava gráfica.** `CIRCLE`, `COLOR2` e `HGR2` dão `?FC` sem
efeito colateral até o `GR6` residente habilitar a escrita
gráfica — na T não há `COLUMN`, e o `GR6` é o único ativador. O
estado fica em `GFXACT`, lido por `PEEK(257)`: 0 no boot frio, 1
após `GR6` válido (`GR6` com sintaxe inválida não ativa); warm,
`NEW` e `DEBUG` preservam, `POKE 257,1` ativa e `POKE 257,0`
desativa. `GR`, `HGR`, `COLOR`, `PLOT`, `DRAW`, `SET`, `TEXT` e
`HOME` funcionam antes do `GR6` e não habilitam. Depois do `GR6`
os três comandos funcionam e os erros próprios voltam (por
exemplo `CIRCLE` em `TEXT` dá `?TI`).

Sem payload na T: `CLEAR2` dá `?FI`; `COLUMN 32`, `COLUMN 80`,
`INPUT$` em expressão e `PUT$` dão `?FC` (e não ativam a trava). Instruções de
armazenamento e da PL48 são reconhecidas e falham por limitação
de hardware: `KILL`, `RENAME`, `COPY`, `MOVE`, `FORMAT` e
`PR#3`–`PR#6` dão `?FI`. `PR#0` funciona; `PR#1` e `PR#2` dão
`?PI`, assim como `PR#7` em diante. Os tokens são os mesmos das
outras ROMs: `KILL` `$E9`, `RENAME` `$EA`, `COPY` `$EB`, `MOVE`
`$EC`, `INPUT$` `$ED`, `PUT$` `$EE` e `FORMAT` `$EF`.

## Desempenho

Na bancada de 13 casos (FOR, GOTO, `PEEK`, `INKEY$`, `PRINT` com
rolagem, `PLOT_POINT`/`LINE_DRAW`/`CIRCLE` em `GR6` e `HGR`,
`GFX_CLEAR`; `FAST`, preparação fora da conta), a T soma
121.680.183 ciclos, +0,13% na soma ponderada contra a ROM A.
Contra a ROM original, no subconjunto só de BASIC sem comandos
novos (método diferente, não comparável direto), a soma do
subconjunto cai de 164.636.316 para 114.656.194 ciclos
(+30,36%).
