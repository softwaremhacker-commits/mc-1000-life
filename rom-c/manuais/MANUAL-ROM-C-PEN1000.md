# Manual da ROM C e da PEN1000

Preparado por Marcelo Coelho Silva.

A PEN1000 é a placa externa de pendrive do MC-1000. A ROM C mora na
flash da própria placa e assume o lugar da ROM interna ao ligar —
não há chip para trocar dentro do micro. A placa é alimentada pelo
próprio MC-1000, com fusível rearmável de 500 mA. Cartão SD entra
por adaptador USB de um slot, como pendrive comum.

## Ao ligar

O BASIC sobe com o banner `MC-1000C` e **todos os comandos prontos**:
inteiros (`CLEAR2`, `AB%`/`AB!`), gráficos e texto (`GR6`, `COLUMN`,
`CIRCLE`, `INPUT$`/`PUT$`), instruções expandidas (`INKEY$`, `BEEP`/
`NOBEEP`) e comandos de arquivo são residentes na flash. Não há
arquivo de payload para copiar para o pendrive nem carga no boot;
o pendrive guarda só os seus arquivos. A memória livre é a da
máquina (em 16 KB, `FRE(0)` = 14.614), sem desconto de payload.

**Trava gráfica.** `CIRCLE`, `HGR2` e `COLOR2` — e também
`INPUT$`/`PUT$` — sinalizam `?FUNCAO INVALIDA ERRO` até a escrita
gráfica ser habilitada pelo `COLUMN` ou pelo `GR6`. O estado fica
em `GFXACT`, lido por `PEEK(257)`: 0 no boot frio, 1 após
`COLUMN`/`GR6`; `NEW` e warm preservam e `COLUMN` já no modo
pedido reafirma a habilitação. `POKE 257,0` religa a trava até um
novo `COLUMN`/`GR6`. Os comandos originais `GR`, `HGR`, `COLOR` e
`PLOT` não travam nem habilitam. Nenhum comando original foi
sacrificado nesta ROM, e os valores lidos por `PEEK` são os mesmos
das ROMs A, B e original (`PEEK(256)` = 57, tudo residente;
`PEEK(244)` beep, `PEEK(864)` `FAST`/`SLOW`).

Na escrita gráfica, o cursor pisca alterando **só a última
linha da célula do caractere, um só byte**: no colorido, XOR
`$FF` no byte inteiro; no mono de 64 colunas, XOR só no nibble
do cursor (`$F0` na coluna par, `$0F` na ímpar), com a célula
vizinha intacta. Ao sair da posição — mover, escrever, rolar ou
trocar de modo — o desenho normal da célula é restaurado
(reaplicando o XOR se o cursor estiver na fase invertida).

Sem pendrive conectado, tudo que não é arquivo funciona normalmente
e comando de arquivo falha com erro limpo, sem travar. Inserir o
pendrive depois funciona sem reset: o próximo comando tenta de novo.

Imagem da ROM C deste manual: `mc1000c-512k.bin`, 524.288 bytes,
CRC32 `5373d16b`. O desenho de linha (`PLOT ... TO`, `DRAW`/
`UNDRAW` e o vetor `LINE_DRAW`) abre a VRAM uma vez por linha,
como na ROM A: mesmos pixels, bem mais rápido (linha GR6
(0,0)–(65,100) em 47.581 ciclos, HGR (0,0)–(133,100) em
57.106). Ponto isolado (`PLOT x,y`, `PLOT_POINT`) não muda.

## FAST e SLOW — velocidade e teclado

`FAST` é o modo normal ao ligar (`PEEK(864)=0`): entre comandos
do BASIC a leitura de teclado é rareada (1 em 8 comandos), o
programa roda mais rápido e **o espaço apertado ou segurado não
tem efeito nenhum sobre a execução**. `SLOW` (`PEEK(864)=1`) lê
o teclado a cada comando — é a pausa breve inerente dessa
leitura — e, com o espaço apertado, provoca a pausa breve
antiga a cada comando enquanto ele estiver apertado; sem espaço,
não há pausa automática adicional entre comandos. Nos dois
modos, `CTRL-S` coloca a execução em pausa até outra tecla ser
apertada e solta, e `CTRL-C` interrompe. Em `FAST`, `CTRL-C`/
`CTRL-S` são percebidos em no máximo 8 comandos; em `SLOW`, no
comando seguinte. O `LIST` lê o teclado a cada linha nos dois
modos (espaço em `SLOW` dá a pausa breve por linha; em `FAST`,
sem efeito).

`INKEY$` lê o teclado na hora em que é avaliado, nos dois
modos: devolve `" "` com o espaço apertado, `""` sem tecla e
não entrega `CTRL-C`/`CTRL-S` (quem trata é o laço de comandos,
pausando ou interrompendo). Avaliações repetidas do `INKEY$` no
mesmo comando veem o mesmo estado. `PEEK(283)`/`PEEK(285)`/
`PEEK(286)` refletem a última leitura e não forçam uma nova;
`PEEK(220)` é reservado ao contador interno do teclado.

O rareamento vale só na checagem entre comandos do
interpretador BASIC: rotinas em linguagem de máquina chamadas
por `CALL`/`USR` e os vetores de teclado (`KEY` `$C006`,
`KEY_POLL` `$C009`, `KEY_SCAN` `$C027`) leem o teclado
diretamente, sem rareamento, nos dois modos. Editor, `INPUT` e
`DEBUG` também leem continuamente.

## Mensagens de erro

Os erros do BASIC são impressos por extenso, no formato
`?NOME ERRO` em modo direto e `?NOME ERRO EM n` em programa
(`n` é a linha). Os códigos internos de duas letras não
mudaram — só o texto impresso:

| Código | Mensagem |
|---|---|
| `NF` | `?NEXT SEM FOR ERRO` |
| `SN` | `?SINTAXE ERRO` |
| `RG` | `?RETURN SEM GOSUB ERRO` |
| `FD` | `?SEM DADOS ERRO` |
| `PI` | `?PARAMETRO INVALIDO ERRO` |
| `SE` | `?ESTOURO NUMERICO ERRO` |
| `FM` | `?SEM MEMORIA ERRO` |
| `LI` | `?LINHA INEXISTENTE ERRO` |
| `II` | `?INDICE FORA DA FAIXA ERRO` |
| `MR` | `?ARRAY REDIMENSIONADO ERRO` |
| `DZ` | `?DIVISAO POR ZERO ERRO` |
| `DI` | `?SO EM PROGRAMA ERRO` |
| `TI` | `?TIPO INCOMPATIVEL ERRO` |
| `FC` | `?FUNCAO INVALIDA ERRO` |
| `CL` | `?STRING LONGA ERRO` |
| `CC` | `?STRING COMPLEXA ERRO` |
| `NC` | `?NAO PODE CONTINUAR ERRO` |
| `FI` | `?RECURSO INDISPONIVEL ERRO` |
| `FO` | `?FALTA OPERANDO ERRO` |

## Fita × pendrive

- `SAVE` e `LOAD` de programa **sem nome** funcionam com **fita**,
  como na ROM original.
- `SAVE "NOME.BAS"`, `LOAD "NOME.BAS"` e as formas por expressão
  string vão ao **pendrive**, idênticas às da ROM B, com diretórios
  (`SAVE "/NOME"` cria, `LOAD "/NOME"` entra, `LOAD ".."` sobe),
  `SAVE*`/`LOAD*`, `TLOAD`/`TSAVE` com nome, `LIST ""` e com filtro,
  `KILL`/`RENAME`/`COPY`/`MOVE` (destino existente nunca é
  sobrescrito), `FORMAT` (abaixo), `PR#3`/`PR#4` sequenciais,
  `FRE(1)`–`FRE(5)` e `EXIT [N]`.
- Depois de um `FORMAT` não há nada para recopiar: os comandos
  moram na flash da placa, não no pendrive.

## FORMAT — formatar o pendrive

`FORMAT`, `FORMAT "ROTULO"` ou `FORMAT A$` (com o rótulo numa
variável string) formata o pendrive de verdade, como na ROM B
(MBR + FAT12/FAT16/FAT32, conforme o tamanho, até 32 GiB) e
**apaga tudo**.

| Tamanho do pendrive | Formato |
|---|---|
| 8 MiB a cerca de 16 MiB | FAT12 |
| Acima de cerca de 16 MiB até 2 GiB | FAT16 |
| Acima de 2 GiB até 32 GiB | FAT32, usando a capacidade inteira |
| Acima de 32 GiB | FAT32 com partição de 32 GiB; o resto fica sem uso |

Pendrive menor que 8 MiB é recusado sem apagar nada. Em
pendrive grande a formatação demora um pouco: as tabelas FAT
são zeradas por inteiro. Antes de apagar, a tela
pergunta `FORMATAR O PENDRIVE? APAGA TUDO (S/N)`; só a tecla `S`
prossegue — qualquer outra tecla cancela sem apagar nada. Sem
pendrive conectado, o comando falha com erro limpo (código 1 em
`PEEK(241)`) sem fazer a pergunta; com arquivo aberto em
`PR#3`/`PR#4`, é recusado (código 6) também sem perguntar.

O rótulo é opcional e fica gravado no volume: até 11 caracteres
(letras, dígitos, espaço, `_` e `-`; minúsculas viram
maiúsculas). Sem rótulo, ou com `FORMAT ""`, o volume se chama
`MC1000`. Rótulo inválido ou com mais de 11 caracteres é recusado
antes de qualquer pergunta e nada é apagado.

## Limites do hardware

A PEN1000 é só pendrive: sem a SRAM de 48 KB, a RS-232, a PS/2 e a
Centronics da PL48. Os comandos dessas funções (`PR#1`, `PR#2`,
`PR#5`, `PR#6`, `INP`/`OUT`/`WAIT` com porta negativa, caixa de
correio avançada) são reconhecidos e falham com
`?RECURSO INDISPONIVEL ERRO` (código `FI`), sem travar
e sem alterar o canal de saída vigente.
PEN1000 e PL48 não devem ser conectadas ao mesmo tempo.

## Cuidados com a placa

Conectar e retirar a PEN1000 só com o micro desligado. Pendrive que
consome demais abre o fusível rearmável e pode derrubar a
alimentação: desligar, retirar o pendrive, aguardar o fusível
esfriar e religar; não trocar o fusível por um maior.
