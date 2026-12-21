# MC-1000A Domínio Imediato

*Guia rápido de referência prática para programar em BASIC no CCE MC-1000 com a ROM A*

Preparado por Marcelo Coelho Silva

---

## Para quem é este guia

Este é o livro para ficar aberto ao lado do teclado. Ele não ensina
BASIC do zero nem esgota cada comando: ele reúne, em forma de tabelas,
receitas e listas de conferência, aquilo de que quem já programa
precisa no meio do trabalho — a sintaxe exata, a faixa válida, o erro
que aparece quando se sai dela, o padrão pronto para copiar e adaptar.

Tudo aqui vale para o CCE MC-1000 com a ROM A (banner
`MC-1000A CCE COLOR COMPUTER`, 14618 bytes livres, 16 KiB de RAM),
incluindo os comandos novos dela: `GR6`, `COLOR2`, `HGR2`, `CIRCLE`,
`BEEP`, `NOBEEP` e `TSAVE`. Nenhuma receita depende de bloco carregado
de fita além da própria fita do programa: o que está aqui roda só com
a ROM A. Onde um recurso existe mas foge desse escopo, o guia diz que
existe e para por aí.

Convenções: listagens em maiúsculas sem acentos, como a máquina
aceita; `^C` é CTRL+C; "direto" é comando sem número de linha,
executado na hora. Número positivo impresso ganha espaço antes e
depois — lembre disso ao montar frases com `PRINT`.

## Sumário

1. Mapa da máquina em uma página
2. Editar, listar, rodar: o ciclo de trabalho
3. Sintaxe essencial
4. Receitas de entrada e validação
5. Padrões de laço e decisão
6. Receitas de texto
7. Receitas de matriz
8. Teclado sem espera
9. Gráfico sem tropeço
10. Som em três canais e o bip de tecla
11. Fita e memória
12. Erros: tabela e método
13. Armadilhas clássicas
14. Lista de conferência de projeto
15. Três receitas completas, para copiar e adaptar
Apêndices: funções, endereços, paletas, palavras reservadas

---

## 1. Mapa da máquina em uma página

| Item | Valor |
|---|---|
| RAM / ROM | 16 KiB / 16 KiB |
| Bytes livres ao ligar | 14618 no banner; `FRE(0)` sem programa marca 14614 |
| Tela de texto | 32 colunas × 16 linhas |
| Número comum | ponto flutuante, cerca de ±2,9×10⁻³⁹ a ±1,7×10³⁸, ~6 dígitos impressos |
| String | até 255 caracteres; espaço de strings padrão 512 bytes |
| Linha digitada | até 254 caracteres; números de linha 0–65535 |
| Variável | só os 2 primeiros caracteres do nome importam |
| Som | 3 canais, `TEMPO` + `SOUND` |
| Armazenamento | fita cassete: `SAVE`/`LOAD`, `SAVE*`/`LOAD*`, `TSAVE`/`TLOAD` |

Modos de tela:

| Comando | Tela | Cores | Coordenadas |
|---|---|---|---|
| `TEXT` | 32×16 caracteres | — | — |
| `GR` | 128×64 | 4 | x 0–127, y 0–63 |
| `GR6` (novo) | 128×192 | 4 | x 0–127, y 0–191 |
| `HGR` | 256×192 | preto e branco | x 0–255, y 0–191 |
| `HGR2` (novo) | 256×192 | preto e verde | x 0–255, y 0–191 |

(novo) = novo da ROM A. Origem (0,0) no canto superior esquerdo; x cresce
para a direita, y para baixo. Entrar em modo gráfico limpa a tela.
Não há janela de texto nos modos gráficos: `PRINT` gráfico escreve
por cima do desenho, ilegível. Planeje a alternância — instruções em
texto, desenho em gráfico, placar em texto.

Comandos novos da ROM A, cada um com código interno próprio (`$E0` a
`$E7`), sem alterar os 96 originais:

| Comando | Uso |
|---|---|
| `CIRCLE x,y,r` | círculo de centro (x,y) e raio r (0–127) |
| `BEEP` / `NOBEEP` | liga/desliga só o bip de tecla |
| `GR6` | gráfico colorido 128×192 |
| `COLOR2=n` | segunda paleta de cores |
| `HGR2` | alta resolução 256×192 preto e verde |
| `TSAVE "nome",endereco,tamanho` | grava bloco de memória em fita |

O oitavo comando novo ativa recursos cujo código vem em fita; como
nenhuma receita deste guia depende dele, ele fica fora das tabelas de
uso. As oito palavras são reservadas: nenhuma serve como nome de
variável nem no início de um nome.

O que **não** existe nesta ROM: `ELSE`, função pronta de leitura
instantânea de teclado (a receita com `PEEK` está no Capítulo 8),
`SCRN`, `SQRT` (é `SQR`), `?` como abreviatura de `PRINT` e
abreviatura de comando por três letras. Comando se escreve por
extenso; o atalho é SHIFT+letra, com a legenda impressa nas teclas.

## 2. Editar, listar, rodar: o ciclo de trabalho

| Tarefa | Comando |
|---|---|
| Apagar programa e variáveis | `NEW` |
| Executar | `RUN` (ou `RUN linha`) |
| Listar tudo / trecho | `LIST`, `LIST 10-20`, `LIST 100-`, `LIST -50` |
| Apagar uma linha | digitar só o número e RETURN |
| Corrigir uma linha | redigitar o número com o conteúdo novo |
| Editar linha longa | `EDIT linha` (espaço avança, `I` insere, `D` apaga, `S` substitui, `H` apaga até o fim e insere, `X` mostra até o fim e insere, `Q` sai sem alterar, RETURN grava) |
| Numerar automaticamente | `AUTO`, `AUTO 100`, `AUTO 100-200`; sai com `^C` |
| Interromper execução | `^C` mostra `PAUSA EM n`; retoma com `CONT` |
| Pausar execução/listagem | `^S`, continua com outra tecla apertada e solta |
| Frear passo a passo | segurar barra de espaço |
| Rastrear linhas executadas | `TRON` liga, `TROF` desliga |
| Parar em ponto escolhido | `STOP` no programa; examinar com `PRINT` direto; `CONT` retoma |
| Acompanhar devagar | `SLOW`; voltar com `FAST` |
| Limpar variáveis sem apagar programa | `CLEAR` (ver Capítulo 11) |
| Reinício quente preservando programa | `EXIT` (= SHIFT+RESET) |
| Saída para impressora | `PR#1` só impressora, `PR#2` tela e impressora, `PR#0` só tela |

Teclas de digitação: RETURN entrega a linha; RUBOUT apaga o caractere
à esquerda do cursor; `@` cancela a linha corrente do buffer. Editar
o programa depois de uma pausa invalida o `CONT` (erro `?NC`).

Hábitos que economizam tarde inteira:

- Comece programa novo com `NEW`, sempre.
- Numere de dez em dez; sub-rotinas em faixa própria (9000 em diante,
  por exemplo), dados em outra.
- Grave em fita a versão que funciona **antes** de melhorar. Melhoria
  que quebra se desfaz carregando a fita; sem fita, se desfaz de
  memória, que é o método lento.
- Depois de erro, as variáveis continuam na memória: `PRINT` direto
  nelas mostra o estado no momento da quebra. Use isso antes de mudar
  qualquer linha.
- `REM` no início dizendo o que o programa faz e qual tecla sai dele.

## 3. Sintaxe essencial

### 3.1 Nomes

- Variável numérica: letra seguida de letras/dígitos. Variável de
  texto: o mesmo, terminando em `$`. `NM` e `NM$` são variáveis
  diferentes.
- **Só os dois primeiros caracteres importam.** `CASA` e `CABO` são a
  mesma variável (`CA`). Nome longo é documentação, não distinção.
- Nome não pode começar com palavra reservada: `TOTAL` é lido como
  `TO` + `TAL`; `NOTA` começa com `NOT`; `CONTA` começa com `CONT`;
  `LISTA` começa com `LIST`; `VALOR` começa com `VAL`. Na dúvida, nome
  de uma ou duas letras.
- Variável nunca atribuída vale 0 (número) ou string vazia. Erro de
  digitação no nome não dá erro: cria outra variável zerada.
- `LET` é opcional: `A=42` e `LET A=42` são o mesmo. `X=X+1` pega o
  valor atual, soma 1 e guarda de volta.
- Várias instruções por linha, separadas por `:`. Tudo depois de
  `THEN` na linha pertence ao `IF`, inclusive após `:`.

### 3.2 Operadores, na ordem de avaliação

| Prioridade | Operação |
|---|---|
| 1 | parênteses |
| 2 | `^` potência |
| 3 | `-` negação |
| 4 | `*` `/` |
| 5 | `+` `-` (e colagem de strings com `+`) |
| 6 | relações `=` `<>` `<` `>` `<=` `>=` |
| 7 | `NOT` |
| 8 | `AND` |
| 9 | `OR` |

Comparação verdadeira vale **-1**; falsa, **0**. Qualquer valor não
nulo é verdadeiro para o `IF`. `AND`/`OR`/`NOT` operam bit a bit
sobre inteiros de 16 bits convertidos: `12 AND 10` vale 8,
`12 OR 10` vale 14, `NOT 0` vale -1. Comparação encadeada é
aritmética, não lógica: `1<2<3` vale -1 e `3>2>1` vale 0, porque a
primeira comparação produz -1 ou 0 e esse valor entra na segunda.
Escreva as duas ligadas por `AND` quando quiser o sentido matemático.

Potência de base negativa só com expoente inteiro. Divisão por zero é
erro `?DZ`, inclusive `0/0`. Valor entre 0,01 e 999999 imprime do
jeito comum; fora disso, notação científica (`1.23457E+06`, `1E-05`).

### 3.3 PRINT

```basic
10 PRINT "A=";6*7
20 PRINT "UM","DOIS","TRES"
30 PRINT "SEM QUEBRA ";
40 PRINT "CONTINUA AQUI"
50 PRINT
60 PRINT TAB(10);"CENTRO"
70 PRINT "A";SPC(5);"B"
80 PRINT VTAB(12);"QUASE NO FIM"
RUN
```

- `;` cola o item seguinte; `,` avança ao próximo campo de 14
  caracteres (tabela simples sem esforço).
- Terminar a lista com `;` ou `,` suprime a quebra de linha.
- `PRINT` sozinho imprime linha em branco.
- `TAB(n)` avança à coluna n contando de 1; `TAB(0)` é erro.
  `SPC(n)` imprime n espaços. `VTAB(n)` salta à linha n (0–15)
  mantendo a coluna. `POS(0)` devolve a coluna atual contando de 0 —
  confira a convenção antes de misturar com `TAB`.
- `HOME` limpa a tela de texto. `INVERSE` inverte o vídeo do texto;
  `NORMAL` desfaz — lembre de desfazer antes de devolver a tela.
- `WIDTH n` define em que coluna a saída quebra (1 até a largura da
  tela); útil se a TV corta a direita. `WIDTH 32` volta ao cheio.

## 4. Receitas de entrada e validação

`INPUT` só existe dentro de programa; em modo direto, erro `?DI`.
Forma com pergunta: `INPUT "TEXTO";VAR`. Várias variáveis pedem vários
dados separados por vírgula. Dado de menos: novo `?` esperando o
resto. Dado de mais: `?IGNOROU EXTRA` e segue. Texto onde se espera
número: `?REENTRE DADOS` e pede de novo — a máquina não quebra por
erro de digitação do usuário, mas também não valida faixa: isso é
trabalho seu.

**Repetir até valer** (o padrão básico de validação):

```basic
10 INPUT "NOTA DE 0 A 10";N
20 IF N<0 OR N>10 THEN PRINT "FORA DA FAIXA":GOTO 10
30 PRINT "ACEITA:";N
```

**Menu numerado com ON:**

```basic
10 HOME
20 PRINT "1 - SOMAR"
30 PRINT "2 - SUBTRAIR"
40 PRINT "3 - SAIR"
50 INPUT "ESCOLHA";E
60 IF E<1 OR E>3 THEN GOTO 10
70 ON E GOTO 100,200,300
100 PRINT "SOMAR":GOTO 10
200 PRINT "SUBTRAIR":GOTO 10
300 PRINT "ATE LOGO":END
```

`ON E GOTO` desvia para a E-ésima linha da lista; `ON E GOSUB` chama a
E-ésima sub-rotina. Valor fracionário trunca. Fora da lista, a
execução simplesmente segue para a linha seguinte — por isso a
validação da linha 60 vem antes, sempre.

**Sim ou não tolerante** (aceita S, s não existe — teclado é só
maiúscula —, SIM, e trata o resto como não):

```basic
10 INPUT "CONTINUA (S/N)";R$
20 IF LEFT$(R$,1)="S" THEN PRINT "SEGUE":GOTO 10
30 PRINT "PAROU"
```

**Número lido como texto e conferido** (quando zero não é resposta
aceitável, `VAL` sozinho não basta, porque texto sem número vale 0):

```basic
10 INPUT "VALOR";V$
20 IF V$="" THEN GOTO 10
30 C=ASC(LEFT$(V$,1))
40 IF (C<48 OR C>57) AND C<>45 THEN PRINT "NAO E NUMERO":GOTO 10
50 V=VAL(V$)
60 PRINT "VALOR LIDO:";V
```

Códigos úteis: dígito `0`–`9` é 48–57; `-` é 45; espaço é 32; `A` é
65, `Z` é 90; RETURN é 13; o bip é `CHR$(7)`.

**Entrada sem bip de tecla** (sala silenciosa, ditado longo):

```basic
10 NOBEEP
20 INPUT "SEU NOME";NM$
30 BEEP
40 PRINT "OLA, ";NM$
```

`NOBEEP`/`BEEP` governam só o bip de tecla — no prompt, no editor, no
`INPUT` e na execução. Não calam `SOUND`, nem o bip de fim de linha,
nem `PRINT CHR$(7)`, que bipa sempre e não altera o estado. Estado
consultável: `PEEK(244)` vale 1 ligado, 0 desligado; ao ligar o micro,
o bip nasce ligado.

## 5. Padrões de laço e decisão

### 5.1 FOR/NEXT

```basic
10 FOR I=1 TO 5:PRINT I;:NEXT I:PRINT
20 FOR I=10 TO 0 STEP -2:PRINT I;:NEXT I:PRINT
30 FOR X=0 TO 1 STEP .25:PRINT X;:NEXT X:PRINT
RUN
```

Saem ` 1  2  3  4  5 `, ` 10  8  6  4  2  0 ` e ` 0 .25 .5 .75 1 `.
Regras que evitam surpresa:

- O teste é só no `NEXT`: `FOR I=3 TO 1` executa o corpo **uma vez**.
  Se o laço pode não dever executar, proteja com `IF` antes.
- Ao sair, a variável vale o primeiro valor fora da faixa.
- `STEP 0` é laço infinito.
- Passo fracionário acumula erro de ponto flutuante: para contar
  décimos, conte inteiros e divida dentro do corpo.
- Reusar a variável do laço externo num laço interno destrói o
  externo. Um nome por laço aninhado, sempre.
- Escreva o nome no `NEXT`. Omitir é permitido e ilegível.

### 5.2 Acumulador, contador, campeão

```basic
10 SM=0:CT=0:MA=-1E38
20 FOR I=1 TO 5
30 INPUT "VALOR";V
40 SM=SM+V
50 IF V>100 THEN CT=CT+1
60 IF V>MA THEN MA=V
70 NEXT I
80 PRINT "SOMA";SM;"MEDIA";SM/5
90 PRINT "ACIMA DE 100:";CT;" MAIOR:";MA
RUN
```

Soma começa em 0; contador começa em 0 e soma 1 por ocorrência;
campeão (maior) começa abaixo de qualquer valor possível, ou no
primeiro valor lido. Para o menor, espelhe: comece alto e troque com
`<`.

### 5.3 Repetir até acontecer (sem contador)

```basic
10 N=INT(RND(1)*100)+1
20 CT=0
30 INPUT "SEU PALPITE";P
40 CT=CT+1
50 IF P<N THEN PRINT "MAIOR":GOTO 30
60 IF P>N THEN PRINT "MENOR":GOTO 30
70 PRINT "ACERTOU EM";CT;"TENTATIVAS"
RUN
```

Laço com `IF`/`GOTO` pede condição de saída visível e variável
atualizada dentro do laço. Laço que nunca atualiza a variável testada
é o travamento mais comum de quem começa — e `^C` é a saída.

### 5.4 Espera

Laço vazio consome tempo: `FOR I=1 TO 600:NEXT I` é a pausa clássica,
ajustável pelo limite. A duração depende da máquina e do tamanho do
laço; calibre no uso, não no papel. Para ritmo de jogo, prefira contar
voltas do laço principal a pausas separadas.

### 5.5 Sub-rotinas e função definida

```basic
10 DEF FN Q(X)=X*X
20 PRINT FN Q(9)
30 GOSUB 100
40 PRINT "DE VOLTA"
50 END
100 PRINT "NA SUB-ROTINA"
110 RETURN
RUN
```

- `DEF FN nome(parametro)=expressao` fica em linha de programa (direto
  dá `?DI`) e precisa **executar** antes da primeira chamada: ponha no
  início. Chamada: `FN nome(valor)`. Um parâmetro só; o corpo pode
  usar outras variáveis, valendo pelo momento da chamada.
- `GOSUB linha` chama, `RETURN` volta para depois da chamada.
  Sub-rotina pode chamar sub-rotina. Não há variáveis locais: tudo é
  global, inclusive a variável do laço que chamou. Reserve nomes para
  sub-rotina e não os reuse fora.
- `END` antes das sub-rotinas, sempre: cair nelas sem chamar dá
  `?RG` no `RETURN` solto.
- Desviar para linha inexistente dá `?LI`. Ao apagar linha, procure
  quem desviava para ela.

### 5.6 DATA/READ/RESTORE

```basic
10 FOR I=1 TO 7
20 READ N:PRINT N;
30 NEXT I
40 PRINT
50 RESTORE
60 READ N:PRINT "DE NOVO:";N
70 DATA 80,82,84,85,87,89,91
RUN
```

`DATA` pode ficar em qualquer lugar e dividido em várias linhas;
`READ` consome na ordem, atravessando linhas. Ler além do último
`DATA` dá `?FD`. String em `DATA` pode ir sem aspas se não contiver
vírgula nem espaço significativo; com vírgula, aspas obrigatórias.
`RESTORE` rebobina para o primeiro `DATA`; `RESTORE linha` rebobina
para a linha indicada. Tipo precisa casar: texto em variável numérica
dá erro de tipo.

## 6. Receitas de texto

String guarda até 255 caracteres. `+` cola; comparação com `=`, `<>`,
`<`, `>` vale pela ordem dos códigos, caractere a caractere — maiúscula
é o que há, então a ordem é a do alfabeto sem acento.

| Função | Devolve |
|---|---|
| `LEN(a$)` | comprimento, espaços incluídos |
| `LEFT$(a$,n)` | n primeiros caracteres (n=0: vazia; n maior que o tamanho: tudo) |
| `RIGHT$(a$,n)` | n últimos caracteres |
| `MID$(a$,i[,n])` | n caracteres a partir da posição i (conta de 1); sem n, até o fim |
| `CHR$(n)` | caractere de código n (`CHR$(7)` bipa) |
| `ASC(a$)` | código do primeiro caractere |
| `STR$(x)` | número virado texto, com o espaço de sinal dos positivos |
| `VAL(a$)` | número lido do início do texto; sem número no início, 0 |

Colagem acima de 255 caracteres: erro `?CL`. Literal acima de 255:
`?FC`. Expressão de string complexa demais, com temporários esgotados:
`?CC` — quebre em passos com variável intermediária. Programa que
monta texto longo em laço e falha sem motivo aparente costuma precisar
de espaço de strings maior: `CLEAR 1000` no início (Capítulo 11).
Durante a colagem, a string velha e a nova coexistem e consomem o
dobro.

**Varrer caractere a caractere** (contar vogais):

```basic
10 INPUT "FRASE";F$
20 CT=0
30 FOR I=1 TO LEN(F$)
40 C$=MID$(F$,I,1)
50 IF C$="A" OR C$="E" OR C$="I" OR C$="O" OR C$="U" THEN CT=CT+1
60 NEXT I
70 PRINT "VOGAIS:";CT
RUN
```

**Inverter texto:**

```basic
10 INPUT "PALAVRA";P$
20 R$=""
30 FOR I=LEN(P$) TO 1 STEP -1
40 R$=R$+MID$(P$,I,1)
50 NEXT I
60 PRINT R$
RUN
```

**Centrar numa linha de 32:**

```basic
10 T$="TITULO"
20 PRINT TAB(INT((32-LEN(T$))/2)+1);T$
RUN
```

**Alinhar número à direita em campo de largura L** (para tabela de
preços; `STR$` de positivo traz espaço inicial, que aqui ajuda):

```basic
10 V=42.5:L=10
20 S$=STR$(V)
30 PRINT SPC(L-LEN(S$));S$
RUN
```

**Procurar trecho** (posição da primeira ocorrência, 0 se não há):

```basic
10 A$="O MC-1000A DESENHA CIRCULOS"
20 B$="CIRCULOS"
30 PS=0
40 FOR I=1 TO LEN(A$)-LEN(B$)+1
50 IF MID$(A$,I,LEN(B$))=B$ THEN PS=I:I=LEN(A$)
60 NEXT I
70 PRINT "POSICAO:";PS
RUN
```

Sair do laço mexendo na variável de controle (linha 50) funciona,
porque o teste é só no `NEXT` — mas documente com `REM`, ou o próximo
leitor não entende. Se `B$` for maior que `A$`, o limite do `FOR` fica
negativo e o corpo executa uma vez mesmo assim: proteja com
`IF LEN(B$)<=LEN(A$)` antes quando os tamanhos não forem conhecidos.

**Trocar caractere** (espaço por ponto, por exemplo):

```basic
10 INPUT "FRASE";F$
20 R$=""
30 FOR I=1 TO LEN(F$)
40 C$=MID$(F$,I,1)
50 IF C$=" " THEN C$="."
60 R$=R$+C$
70 NEXT I
80 PRINT R$
RUN
```

## 7. Receitas de matriz

`DIM nome(limite)` reserva índices de 0 até o limite; duas dimensões,
`DIM nome(l1,l2)`. Vale para número e texto. Sem `DIM`, o primeiro uso
cria 0–10 — dimensione sempre. Redimensionar: `?MR`. Índice além do
limite: `?II`. Índice negativo: `?PI`. Grande demais: `?FM`. Cada
número ocupa 4 bytes; matriz de texto guarda referência, e as strings
moram no espaço de strings.

**Contadores por índice** (o índice é o significado):

```basic
10 DIM CT(12)
20 FOR I=1 TO 1000
30 D=INT(RND(1)*6)+1+INT(RND(1)*6)+1
40 CT(D)=CT(D)+1
50 NEXT I
60 FOR S=2 TO 12:PRINT "SOMA";S,CT(S):NEXT S
RUN
```

**Ordenar** (bolha simples, suficiente para dezenas de itens):

```basic
10 DIM A(5)
20 DATA 42,7,19,3,25,11
30 FOR I=0 TO 5:READ A(I):NEXT I
40 FOR I=0 TO 4
50 FOR J=0 TO 4-I
60 IF A(J)>A(J+1) THEN T=A(J):A(J)=A(J+1):A(J+1)=T
70 NEXT J
80 NEXT I
90 FOR I=0 TO 5:PRINT A(I);:NEXT I:PRINT
RUN
```

**Procurar** (primeira posição, -1 se não há):

```basic
10 DIM A(4)
20 DATA 10,20,30,40,50
30 FOR I=0 TO 4:READ A(I):NEXT I
40 INPUT "PROCURAR";P
50 PS=-1
60 FOR I=0 TO 4
70 IF A(I)=P AND PS<0 THEN PS=I
80 NEXT I
90 PRINT "POSICAO:";PS
RUN
```

**Grade bidimensional** (tabuleiro, mapa): `DIM G(7,7)`, acesso
`G(L,C)`. Para imprimir grade de texto, laço de linhas com laço de
colunas imprimindo sem quebra, e `PRINT` vazio ao fim de cada linha.

**Nomes e valores juntos:** duas matrizes paralelas, `NM$(I)` e
`VL(I)`, ordenadas juntas — ao trocar posições na ordenação, troque nas
duas. É o cadastro mínimo desta máquina.

## 8. Teclado sem espera

Não há função pronta de leitura instantânea nesta ROM. O que há são
dois endereços que a varredura de teclado mantém atualizados:

- `PEEK(285)` é diferente de zero quando há tecla pressionada agora.
- `PEEK(283)` guarda o código da última tecla detectada.

```basic
10 I$=""
20 IF PEEK(285) THEN I$=CHR$(PEEK(283))
30 IF I$="Q" THEN END
40 IF I$<>"" THEN PRINT "TECLA: ";I$
50 GOTO 10
RUN
```

Comparar o código direto é um pouco mais rápido:
`IF PEEK(285) AND PEEK(283)=81 THEN END` sai com Q (código 81).
Códigos: `A`–`Z` 65–90, `0`–`9` 48–57, espaço 32, RETURN 13.

Comportamento que importa em jogo:

- Tecla segurada **não congela** a execução nesta ROM: é percebida uma
  vez e o programa segue. Movimento contínuo se faz lendo a cada volta
  do laço principal.
- A checagem acontece uma vez por comando executado. Laço de comandos
  curtos percebe a tecla quase na hora; comando longo, com muita
  conta, só percebe ao terminar. Laço principal enxuto, sempre.
- Os controles do sistema continuam valendo durante a execução: `^C`
  interrompe (`PAUSA EM n`, `CONT` retoma), `^S` pausa até outra tecla
  ser apertada e solta, barra de espaço segurada freia comando a
  comando.

**Mover objeto em modo texto** (o esqueleto de todo jogo de texto):

```basic
10 HOME
20 X=16:Y=8
30 PRINT VTAB(Y);TAB(X);"*";
40 I$=""
50 IF PEEK(285) THEN I$=CHR$(PEEK(283))
60 IF I$="Q" THEN END
70 NX=X:NY=Y
80 IF I$="A" THEN NX=X-1
90 IF I$="D" THEN NX=X+1
100 IF I$="W" THEN NY=Y-1
110 IF I$="S" THEN NY=Y+1
120 IF NX<1 THEN NX=1
130 IF NX>32 THEN NX=32
140 IF NY<0 THEN NY=0
150 IF NY>15 THEN NY=15
160 IF NX=X AND NY=Y THEN GOTO 40
170 PRINT VTAB(Y);TAB(X);" ";
180 X=NX:Y=NY
190 GOTO 30
RUN
```

Estrutura: guardar posição, ler tecla, calcular posição nova, conferir
limites, apagar só a célula antiga (limpar a tela inteira com `HOME` a
cada quadro cintila), desenhar na nova.

## 9. Gráfico sem tropeço

Comandos de desenho, válidos em qualquer modo gráfico; em `TEXT`,
erro `?TI`. Coordenada fora da faixa do modo: `?PI`. Coordenada
fracionária trunca.

| Comando | O que faz |
|---|---|
| `COLOR=n` | cor n (0–3) da paleta 1 |
| `COLOR2=n` (novo) | cor n (0–3) da paleta 2 |
| `PLOT x,y` | acende um ponto com a cor atual |
| `PLOT x1,y1 TO x2,y2 TO ...` | polilinha ligando os pontos |
| `PLOT TO x,y` | continua do último ponto traçado |
| `UNPLOT ...` | apaga, nas mesmas formas do `PLOT` |
| `DRAW dx,dy` | linha relativa ao último ponto (aceita negativo) |
| `UNDRAW dx,dy` | apaga do mesmo jeito |
| `SET x,y` | redefine o ponto de partida sem desenhar |
| `CIRCLE x,y,r` (novo) | círculo de centro (x,y), raio r de 0 a 127 |

Sintaxe que morde: é `COLOR=3`, com igual; `COLOR 3` é erro de
sintaxe. `CIRCLE` é sem parênteses, com vírgulas, nessa ordem; raio
fora de 0–127 dá `?FC`; raio 0 plota só o centro; círculo que passa da
borda é recortado sem erro.

Paletas — o que fica na memória de vídeo é só o índice 0–3; a paleta é
chave da tela inteira, e trocar recolore tudo na hora, sem redesenhar:

| Índice | `COLOR=n` (paleta 1) | `COLOR2=n` (paleta 2) |
|---:|---|---|
| 0 | verde | bege |
| 1 | amarelo | ciano |
| 2 | azul | magenta |
| 3 | vermelho | laranja |

Nos modos `HGR`/`HGR2` não há cor de desenho a escolher: ponto aceso é
claro, apagado é fundo; `COLOR=n` e `COLOR2=n` alternam branco e verde
sem apagar a imagem. Escolha do modo: cor e altura no `GR6`, finura no
`HGR`/`HGR2`, rapidez e blocos grandes no `GR`.

**Moldura e diagonais:**

```basic
10 GR6
20 COLOR=3:PLOT 0,0 TO 127,0 TO 127,191 TO 0,191 TO 0,0
30 COLOR=1:PLOT 0,0 TO 127,191
40 COLOR=2:PLOT 127,0 TO 0,191
50 GOTO 50
RUN
```

**Piscar trocando de paleta** (animação quase de graça):

```basic
10 GR6
20 COLOR=3:CIRCLE 64,96,60
30 FOR I=1 TO 400:NEXT I
40 COLOR2=3
50 FOR I=1 TO 400:NEXT I
60 COLOR=3
70 GOTO 30
RUN
```

**Gráfico de função** (escale a matemática para a tela; y cresce para
baixo, então some ou subtraia conforme o sentido desejado):

```basic
10 GR6
20 COLOR=2:PLOT 0,96 TO 127,96
30 COLOR=3
40 FOR X=0 TO 127
50 Y=96+INT(80*SIN(X/10))
60 PLOT X,Y
70 NEXT X
80 GOTO 80
RUN
```

**Animação:** desenhar, esperar, apagar desenhando o mesmo com a cor 0
(fundo), deslocar, repetir. Apagar exatamente o desenho antigo, na
posição antiga, antes de mudar a posição — inverter a ordem deixa
rastro.

```basic
10 GR6
20 X=10:Y=10:DX=2:DY=3
30 COLOR=3:CIRCLE X,Y,6
40 FOR I=1 TO 60:NEXT I
50 COLOR=0:CIRCLE X,Y,6
60 X=X+DX:Y=Y+DY
70 IF X<8 OR X>119 THEN DX=-DX
80 IF Y<8 OR Y>183 THEN DY=-DY
90 GOTO 30
RUN
```

Programa gráfico que termina deve devolver a tela: `TEXT` antes do
`END`, ou o usuário fica olhando o desenho sem prompt visível. E
desenho que espera tecla usa a leitura instantânea do Capítulo 8, não
`INPUT`.

## 10. Som em três canais e o bip de tecla

Dois comandos comandam tudo:

- `TEMPO envelope,compasso,canal` prepara um canal: envelope 0–255
  molda o volume (menor, ciclo mais curto); compasso 0–3 regula a
  velocidade geral, de rápido a lento; canal 1, 2 ou 3. Prepare cada
  canal uma vez, salvo para mudar o compasso.
- `SOUND nota,duracao,canal` toca: nota é código de 0 a 255 cobrindo
  96 notas em oito oitavas — código maior, nota mais alta, cada
  oitava soma 12; duração 0 (curta) a 255 (longa); canal 1 a 3. Fora
  das faixas, `?PI`. Tocar em canal não preparado: resultado
  imprevisível.

Na região dos exemplos usuais, 80, 82, 84, 85, 87, 89 e 91 sobem uma
escala maior. Notas em sequência sem pausa se atropelam: intercale
laço vazio de espera, ajustando o andamento junto com o compasso.

**Escala com acompanhamento uma oitava abaixo:**

```basic
10 TEMPO 100,2,1
20 TEMPO 100,2,2
30 FOR I=1 TO 7
40 READ N
50 SOUND N,5,1
60 SOUND N-12,5,2
70 FOR J=1 TO 300:NEXT J
80 NEXT I
90 DATA 80,82,84,85,87,89,91
RUN
```

Disparar os canais em sequência rápida faz o ouvido ouvir acorde, pois
cada canal sustenta a sua nota. Melodia em `DATA` com `RESTORE` repete
sem redigitar.

**Efeitos de jogo:** notas curtas em varredura rápida — descida de
códigos para queda, subida para prêmio, alternância rápida para
alarme:

```basic
10 TEMPO 60,1,1
20 FOR N=110 TO 60 STEP -2
30 SOUND N,2,1
40 NEXT N
RUN
```

**Bip de tecla:** `NOBEEP` desliga, `BEEP` religa — só o bip de tecla,
no prompt, no editor, no `INPUT` e na execução. Não calam `SOUND`, o
bip de fim de linha nem `PRINT CHR$(7)`. São palavras reservadas, sem
argumento. Estado em `PEEK(244)`: 1 ligado, 0 desligado; ao ligar,
ligado. Programa que desliga o bip deve religar antes de terminar —
devolver a máquina como encontrou é etiqueta e evita chamado de
suporte doméstico.

## 11. Fita e memória

### 11.1 Programa em fita

`SAVE nome` grava, `LOAD nome` carrega. O nome tem até cinco
caracteres alfanuméricos e é a chave de busca: ao carregar, a máquina
pula blocos de nome diferente e carrega o que casa. Nome com mais de
cinco caracteres é comparado só nos cinco primeiros — use nomes curtos
e distintos desde o início. `SAVE` e `LOAD` consomem o resto da linha:
nada de outro comando depois deles na mesma linha. Carregar programa
apaga o que estava na memória: grave antes o que não quer perder.

Ritual: posicione a fita num trecho livre, aperte RECORD+PLAY **antes**
do comando, digite `SAVE JOGO` e RETURN, espere o `OK` voltar antes de
parar o gravador. Para carregar: rebobine até antes do bloco, PLAY,
`LOAD JOGO` e RETURN. Listras coloridas na tela durante a carga são
normais. Volume em torno de três quartos do máximo e tom no meio
costumam ser o ponto certo; carga que falha repetidamente pede ajuste
de volume antes de qualquer outra providência. Erro de paridade pede
rebobinar e tentar de novo; sem fita, a leitura desiste depois de
alguns segundos e avisa.

Grave sempre **duas cópias**, em trechos diferentes. E mantenha, no
papel da caixinha, o índice: nome de cinco caracteres de cada bloco,
na ordem, com a posição do contador se o gravador tiver contador.

### 11.2 Dados em fita

Matriz numérica dimensionada se grava com `SAVE* nome` — repare no
espaço depois do asterisco — e volta com `LOAD* nome`, numa matriz já
dimensionada com as mesmas dimensões. Matriz de strings não é aceita.
É o mecanismo para recordes e estado de jogo entre sessões, sem gravar
o programa junto.

```basic
10 DIM PT(5)
20 FOR I=1 TO 5:PT(I)=I*100:NEXT I
30 SAVE* PT
RUN
```

### 11.3 Bloco de máquina

`TLOAD` carrega da fita um bloco de código de máquina e o executa a
partir do endereço 512. `TSAVE "nome",endereco,tamanho` é a
contraparte de gravação: nome literal entre aspas, de 1 a 12
caracteres (sem aspas, vazio ou maior é erro de sintaxe; não aceita
variável); endereço de 256 para cima; tamanho maior que zero; fim do
bloco antes de 49152, onde começa a ROM — fora disso, `?PI` e nada é
gravado. `TSAVE` encerra a linha: nada depois dele, nem após `:`. Ao
sair de jogo carregado por `TLOAD`, SHIFT+RESET (ou `EXIT`) volta ao
BASIC preservando o programa que estava na memória.

### 11.4 Memória: medir e limpar

- `FRE(0)` devolve os bytes livres para programa e variáveis
  numéricas; `FRE("")`, o espaço de strings livre. Sem programa,
  `FRE(0)` marca 14614.
- Programa que começa a dar `?FM` deve ser medido com `FRE` antes e
  depois de dimensionar matrizes, para saber quem come a memória.
- `CLEAR` zera variáveis, strings e a leitura de `DATA`, e invalida o
  `CONT`, sem apagar o programa. `CLEAR n` redefine o espaço de
  strings (padrão 512) — `CLEAR 1000` é o remédio clássico para
  programa que monta texto longo em laço. Atenção à grafia: `CLEAR 25`,
  com espaço, é o `CLEAR` comum com 25 bytes de strings.
- `POKE endereco,valor` escreve um byte; `PEEK(endereco)` lê. Só
  escreva em endereço que você sabe o que é. `POKE` em ROM não faz
  nada; em variável de sistema, faz o que ela manda, com o risco
  correspondente. Endereços úteis estão no Apêndice B.
- `CALL endereco` chama rotina em linguagem de máquina terminada em
  retorno (código 201); `USR(x)` chama a rotina apontada por um vetor
  e devolve número — sem rotina instalada, `?PI`. Endereço errado em
  `CALL` é travamento sem mensagem que salve.
- Portas: `INP(porta)` lê byte, `OUT porta,valor` escreve,
  `WAIT porta,mascara` espera bits ativos **sem limite de tempo** —
  porta errada é travamento do qual só se sai com reset. A porta 128 é
  a do vídeo, programada pelos comandos gráficos; prefira os comandos.

## 12. Erros: tabela e método

Erro em modo direto: `?XX ERRO`. Em programa: `?XX ERRO EM n`, com a
linha onde a execução parou. São 19 códigos:

| Código | Significado | Causas típicas |
|---|---|---|
| `?NF` | `NEXT` sem `FOR` | `NEXT` solto; variável de laço reusada por dentro |
| `?SN` | sintaxe | comando malformado; nome começando com palavra reservada; nome do `TSAVE` sem aspas, vazio ou com mais de 12 caracteres; comando depois do `TSAVE` na mesma linha |
| `?RG` | `RETURN` sem `GOSUB` | `RETURN` solto ou queda dentro de sub-rotina |
| `?FD` | fim dos dados | `READ` além do último `DATA` |
| `?PI` | parâmetro inválido | coordenada, cor, canal ou porta fora da faixa; `SQR`/`LOG` fora do domínio; `TAB(0)`; `USR` sem rotina; `PR#` acima de 2; `WIDTH` fora da tela; `TSAVE` com endereço menor que 256, tamanho zero ou fim na ROM |
| `?SE` | estouro numérico | número além de cerca de 1,7×10³⁸; expoente absurdo |
| `?FM` | falta memória | programa, matriz ou recursão grandes demais |
| `?LI` | linha inexistente | `GOTO`, `GOSUB`, `RUN` ou `RESTORE` para linha que não existe |
| `?II` | índice fora da faixa | acesso além do dimensionado no `DIM` |
| `?MR` | redimensionamento | `DIM` repetido na mesma matriz |
| `?DZ` | divisão por zero | inclusive `0/0` |
| `?DI` | só em programa | `INPUT` ou `DEF FN` em modo direto |
| `?TI` | tipo incompatível | texto em variável numérica e vice-versa; desenhar em modo `TEXT` |
| `?FC` | função inválida | raio de `CIRCLE` fora de 0 a 127; literal de string acima de 255 caracteres |
| `?CL` | string longa demais | colagem com `+` acima de 255 caracteres |
| `?CC` | expressão de string complexa demais | temporários de string esgotados numa expressão só |
| `?NC` | não pode continuar | `CONT` sem pausa válida, ou após editar o programa |
| `?FI` | recurso indisponível | bloco de fita de recurso novo com defeito de carga |
| `?FO` | falta operando | expressão ou comando incompleto |

Mensagens que não são erro: `OK` (prompt), `PAUSA EM n` (pausa por
`STOP` ou `^C`, retomável com `CONT`), `?REENTRE DADOS` (dado inválido
no `INPUT`, pede de novo), `?IGNOROU EXTRA` (dado sobrando no `INPUT`)
e o pedido de rebobinar a fita e apertar PLAY.

**Método de conserto:**

1. Leia o código e a linha. `?II ERRO EM 120` já diz: índice fora da
   faixa, na linha 120. Liste a linha com `LIST 120`.
2. Confira os valores. As variáveis sobrevivem ao erro: `PRINT` direto
   nas suspeitas mostra o estado no momento da quebra.
3. Reproduza pequeno. Isole o trecho que falha num programa mínimo;
   metade dos defeitos se revela ao tentar isolá-los.
4. Rastreie. `TRON` mostra as linhas executadas; `STOP` estratégico
   congela no ponto de interesse para exame com `PRINT` e retomada com
   `CONT`; `SLOW` acompanha passo a passo.
5. Desconfie dos clássicos, nesta ordem: nome de variável colidindo
   nas duas primeiras letras; variável zerada por erro de digitação no
   nome; laço que nunca atualiza a variável testada; resto da linha
   pertencendo ao `IF` sem você querer; matriz sem `DIM` usando só
   0–10; espaço de strings pequeno demais para texto montado em laço.

**Erros silenciosos** são os piores: o programa roda até o fim e
entrega resposta errada. Contra eles, teste com caso conhecido —
alimente o programa com dados cuja resposta você já sabe (área de raio
1, média de números redondos, fatorial de 5, 0 °C = 32 °F) e confira.
Teste também as bordas: zero, negativo, lista vazia, resposta fora do
menu, primeiro e último item.

## 13. Armadilhas clássicas

Lista para reler quando o programa "não faz sentido":

- **Dois primeiros caracteres.** `CASA` e `CABO` são a mesma variável.
  Nome longo não distingue; só documenta — e pode colidir.
- **Nome começando com reservada.** `TOTAL` (`TO`), `NOTA` (`NOT`),
  `CONTA` (`CONT`), `LISTA` (`LIST`), `VALOR` (`VAL`), `SENHA` é
  seguro, `SETOR` (`SET`) não. Na dúvida, uma ou duas letras.
- **Variável zerada em silêncio.** Nome digitado errado cria variável
  nova valendo 0. Sem erro, com resposta errada.
- **Tudo depois do `THEN` é do `IF`**, inclusive após `:`. O segundo
  comando da linha não é incondicional.
- **Não há `ELSE`.** Senão se faz desviando por cima.
- **`FOR` executa uma vez** mesmo se já começar fora da faixa, porque
  o teste é no `NEXT`. Proteja com `IF` quando o zero de voltas for
  possível.
- **Variável de laço reusada por dentro** destrói o laço de fora,
  inclusive via sub-rotina chamada de dentro do laço. Não há variáveis
  locais.
- **Queda em sub-rotina.** Sem `END` antes delas, a execução principal
  cai nas sub-rotinas e o `RETURN` solto dá `?RG`. O mesmo vale para
  trecho "protegido" depois de senha ou menu.
- **`COLOR 3` sem igual** é erro de sintaxe; é `COLOR=3`/`COLOR2=3`.
- **`CIRCLE` com parênteses** não existe; é `CIRCLE x,y,r`, raio
  0–127.
- **`PRINT` em modo gráfico** escreve por cima do desenho, ilegível.
  Texto pede `TEXT`; desenho que termina devolve `TEXT` antes do `END`.
- **y cresce para baixo** nos modos gráficos. Gráfico de função pede
  sinal trocado em relação ao papel.
- **Apagar animação na posição nova** deixa rastro. Apague o desenho
  antigo, na posição antiga, antes de deslocar.
- **Número impresso tem espaços** antes (se positivo) e depois. Frase
  montada com `;` precisa dos espaços dentro das aspas — ou de
  `STR$` tratado.
- **`TAB` conta de 1, `VTAB` e `POS` contam de 0.** Misturar sem
  conferir desloca tudo de um.
- **`INT` arredonda para baixo**: `INT(-2.5)` é -3, não -2. Para
  truncar em direção a zero: `SGN(X)*INT(ABS(X))`.
- **`LOG` é natural.** Base 10 é `LOG(X)/LOG(10)`. Ângulo é radiano.
  Raiz é `SQR`.
- **`VAL` de texto sem número é 0**, sem erro. Confira o primeiro
  caractere quando zero não for resposta aceitável.
- **Comparação encadeada é aritmética**: `3>2>1` vale 0. Ligue com
  `AND`.
- **Matriz sem `DIM`** nasce 0–10 e o `?II` aparece longe da causa.
  Dimensione sempre; cada número, 4 bytes.
- **`READ` além do `DATA`** é `?FD`. Conte os dados ou guarde a
  quantidade como primeiro valor.
- **`DEF FN` precisa executar** antes da chamada. Defina no início.
- **Nome de fita compara 5 caracteres.** `SAVE PROGRAMA` e `LOAD
  PROGR` casam. Nomes curtos e distintos.
- **`SAVE`/`LOAD`/`TSAVE` encerram a linha.** Nada depois deles, nem
  após `:`.
- **Bip de tecla desligado e não religado** confunde o próximo usuário.
  Quem desliga com `NOBEEP` religa com `BEEP` antes de terminar.
- **`WAIT` sem condição conhecida** é travamento permanente. Só com
  periférico concreto.
- **Editar depois da pausa** invalida o `CONT` (`?NC`).

## 14. Lista de conferência de projeto

Antes de considerar um programa pronto — e antes de gravá-lo como
versão definitiva —, passe por esta lista:

**Estrutura**

- [ ] Começa com `NEW` na digitação e `REM` dizendo o que faz e como
      sai.
- [ ] Trecho principal primeiro, `END`, sub-rotinas depois em faixa
      própria, `DATA` em faixa própria.
- [ ] Nenhum nome de variável colide nas duas primeiras letras com
      outro; nenhum começa com palavra reservada.
- [ ] Variáveis de sub-rotina documentadas; nenhuma reutiliza a
      variável do laço que a chama.

**Entrada e bordas**

- [ ] Toda entrada validada em faixa, com repetição da pergunta.
- [ ] Menu valida antes do `ON`; opção de sair existe e funciona.
- [ ] Testado com zero, negativo, lista vazia, primeiro e último item,
      resposta fora do menu.
- [ ] Divisão protegida contra denominador zero; `SQR`/`LOG` dentro do
      domínio; índice dentro do `DIM`; `READ` dentro do `DATA`.

**Tela, som e teclado**

- [ ] Instruções em texto, desenho em gráfico, resultado em texto.
- [ ] Programa gráfico devolve `TEXT` antes de terminar; quem desligou
      o bip religa com `BEEP`; `INVERSE` desfeito com `NORMAL`;
      `SLOW` desfeito com `FAST`; `TRON` retirado.
- [ ] Laço principal de jogo enxuto; tecla lida a cada volta com
      `PEEK(285)`/`PEEK(283)`; saída por tecla documentada na tela.
- [ ] Animação apaga na posição antiga antes de deslocar.

**Memória e fita**

- [ ] `FRE(0)` e `FRE("")` conferidos com o programa carregado e as
      matrizes dimensionadas.
- [ ] Texto montado em laço com espaço de strings folgado
      (`CLEAR 1000` quando preciso).
- [ ] Gravado em duas cópias, nome de até cinco caracteres, índice
      anotado na caixinha; carga conferida depois de `NEW`.
- [ ] Versão que funciona gravada **antes** da próxima melhoria.

**Teste**

- [ ] Casos conhecidos conferidos à mão.
- [ ] Erros provocados de propósito nos pontos de risco, para ver a
      mensagem e a linha.
- [ ] Rodado do início ao fim pelo caminho normal e por cada saída.

## 15. Três receitas completas, para copiar e adaptar

As receitas dos capítulos anteriores são fragmentos. Estas três são
programas inteiros, pequenos, que combinam vários padrões de uma vez —
o formato em que o domínio imediato realmente se usa: copiar o
esqueleto, trocar o miolo.

### 15.1 Cadastro mínimo com ordenação

Matrizes paralelas, entrada até palavra combinada, ordenação por valor
trocando nas duas matrizes, listagem com total. É a base de estoque,
notas e coleção.

```basic
10 REM CADASTRO MINIMO
20 DIM NM$(30),VL(30)
30 N=0
40 HOME
50 INPUT "NOME (FIM ENCERRA)";I$
60 IF I$="FIM" THEN GOTO 110
70 INPUT "VALOR";V
80 N=N+1:NM$(N)=I$:VL(N)=V
90 IF N<30 THEN GOTO 50
100 PRINT "LISTA CHEIA"
105 IF N<2 THEN GOTO 180
110 FOR I=1 TO N-1
120 FOR J=1 TO N-I
130 IF VL(J)<=VL(J+1) THEN GOTO 160
140 T=VL(J):VL(J)=VL(J+1):VL(J+1)=T
150 T$=NM$(J):NM$(J)=NM$(J+1):NM$(J+1)=T$
160 NEXT J
170 NEXT I
180 HOME:TT=0
190 FOR I=1 TO N
200 PRINT NM$(I),VL(I)
210 TT=TT+VL(I)
220 NEXT I
230 PRINT "TOTAL:",TT
RUN
```

Repare nas proteções: a lista tem teto e o programa respeita o próprio
limite (linha 90) em vez de estourar o índice; e a linha 105 pula a
ordenação quando há menos de dois itens — sem ela, com um item só, o
laço executaria uma vez mesmo assim (o teste do `FOR` é só no `NEXT`) e
trocaria o item com a posição vazia seguinte. É o tipo de borda que a
lista de conferência do Capítulo 14 manda testar.
Adaptações: ordenar por nome trocando a comparação da linha 130 para
`NM$(J)<=NM$(J+1)`; gravar os valores com `SAVE*` numa matriz
numérica; procurar um nome varrendo `NM$`.

### 15.2 Reflexo com som, placar e bip governado

Espera aleatória, leitura instantânea, tempo medido em voltas de laço,
`NOBEEP` para o bip de tecla não entregar o momento do aperto e `BEEP`
devolvendo o estado ao fim.

```basic
10 REM REFLEXO
20 HOME:NOBEEP
30 PRINT "APERTE UMA TECLA QUANDO OUVIR O BIP"
40 PT=0
50 FOR R=1 TO 5
60 PRINT "RODADA";R;"... PREPARE"
70 FOR I=1 TO 500+INT(RND(1)*1500):NEXT I
80 TEMPO 100,2,1:SOUND 91,10,1
90 T=0
100 T=T+1
110 IF PEEK(285)=0 THEN GOTO 100
120 PRINT "TEMPO:";T
130 PT=PT+T
140 FOR I=1 TO 800:NEXT I
150 NEXT R
160 BEEP
170 PRINT "TOTAL (MENOR E MELHOR):";PT
RUN
```

O tempo é medido em voltas de laço, não em segundos — para comparar
jogadores na mesma máquina, volta de laço basta. Adaptações: penalizar
quem apertar antes do bip (ler a tecla durante a espera da linha 70,
em vez de laço vazio cego); mostrar o resultado em tela gráfica com
círculos proporcionais ao tempo; guardar o recorde entre sessões.

### 15.3 Desenho generativo com paleta

Círculos concêntricos sorteados no `GR6`, cor sorteada, troca de
paleta ao fim. Cada execução é um quadro diferente; a tecla encerra
pela leitura instantânea, devolvendo texto e bip.

```basic
10 REM FLORES
20 HOME:NOBEEP
30 PRINT "APERTE Q PARA SAIR"
40 FOR I=1 TO 800:NEXT I
50 GR6
60 FOR F=1 TO 12
70 CX=20+INT(RND(1)*88)
80 CY=20+INT(RND(1)*152)
90 CR=1+INT(RND(1)*3)
100 FOR R=4 TO 20 STEP 4
110 COLOR=CR:CIRCLE CX,CY,R
120 NEXT R
130 IF PEEK(285) AND PEEK(283)=81 THEN GOTO 170
140 NEXT F
150 COLOR2=3
160 GOTO 160
170 TEXT:BEEP
180 PRINT "FIM"
RUN
```

A margem de 20 pontos nas linhas 70–80 mantém o centro longe o bastante
da borda para a flor de raio 20 caber quase inteira; o que passar, o
`CIRCLE` recorta sem erro. A linha 150 troca a paleta do quadro pronto
— recolore tudo sem redesenhar — e a linha 160 segura a imagem; saia
com `^C` e `TEXT`, ou aperte Q durante o desenho. Adaptações: flores
crescendo uma de cada vez com pausa; apagar e recomeçar ao apertar
espaço; o mesmo desenho no `HGR2`, com coordenadas dobradas na largura
e sem cor, para comparar finura e cor.

## Apêndice A — Funções

| Função | Resultado | Armadilha |
|---|---|---|
| `ABS(x)` | valor absoluto | — |
| `ASC(a$)` | código do 1º caractere | string vazia não tem primeiro caractere |
| `ATN(x)` | arco-tangente, radianos | `4*ATN(1)` e aproximadamente pi |
| `CHR$(n)` | caractere de código n | `CHR$(7)` bipa sempre |
| `COS(x)` `SIN(x)` `TAN(x)` | trigonométricas, radianos | argumento enorme perde sentido |
| `EXP(x)` | e elevado a x | x grande: `?SE`; muito negativo: 0 |
| `FRE(0)` / `FRE("")` | bytes livres / espaço de strings | sem programa, `FRE(0)` = 14614 |
| `INP(porta)` | byte da porta | ler é inofensivo; escrever, não |
| `INT(x)` | maior inteiro menor ou igual a x | `INT(-2.5)` = -3 |
| `LEFT$(a$,n)` `RIGHT$(a$,n)` | fatias das pontas | n além do tamanho devolve tudo |
| `LEN(a$)` | comprimento | máximo 255 |
| `LOG(x)` | logaritmo natural | base 10: `LOG(X)/LOG(10)`; x<=0: `?PI` |
| `MID$(a$,i[,n])` | fatia a partir de i | i conta de 1; i<1: `?PI` |
| `PEEK(end)` | byte do endereço | ver Apêndice B |
| `POS(0)` | coluna atual, de 0 | `TAB` conta de 1 |
| `RND(1)` | pseudoaleatório em [0,1) | inteiro 1–N: `INT(RND(1)*N)+1` |
| `SGN(x)` | -1, 0 ou 1 | truncar p/ zero: `SGN(X)*INT(ABS(X))` |
| `SQR(x)` | raiz quadrada | não é `SQRT`; negativo: `?PI` |
| `STR$(x)` | número como texto | positivo traz espaço inicial |
| `USR(x)` | rotina de máquina via vetor | sem rotina: `?PI` |
| `VAL(a$)` | número do início do texto | sem número: 0, sem erro |
| `FN nome(x)` | função do `DEF FN` | definir (executar) antes de chamar |

Receitas numéricas: arredondar positivo `INT(X+.5)`; resto positivo
`A-INT(A/B)*B`; inteiro de A a B `INT(RND(1)*(B-A+1))+A`; distância ao
quadrado sem raiz, comparando quadrados.

## Apêndice B — Endereços úteis

Endereços decimais. Só os que o programador BASIC tem motivo para
tocar; o restante da memória de sistema é estado interno.

| Endereço | Uso |
|---:|---|
| 244 | bip de tecla: 1 ligado (`BEEP`), 0 desligado (`NOBEEP`) |
| 262 | modo da máquina: 255 é BASIC, 0 é jogo, 1 é carregamento |
| 283 | código da última tecla detectada |
| 285 | em BASIC, diferente de zero se há tecla pressionada |
| 304 | cursor: `POKE 304,201` fixa, `POKE 304,195` pisca |
| 349 | coluna atual do cursor |
| 864 | ritmo: 0 é `FAST`, 1 é `SLOW` |

Não use `POKE 262,0` como atalho para nada: muda o modo da máquina
para jogo, desliga o bip e quebra editor e `INPUT`, porque a
decodificação do teclado muda junto. Para calar o bip de tecla, o
comando é `NOBEEP`.

## Apêndice C — Paletas e modos, para colar na parede

| Índice | `COLOR=n` | `COLOR2=n` (novo) |
|---:|---|---|
| 0 | verde | bege |
| 1 | amarelo | ciano |
| 2 | azul | magenta |
| 3 | vermelho | laranja |

| Modo | Tela | x | y |
|---|---|---|---|
| `TEXT` | 32×16 caracteres | — | — |
| `GR` | 128×64, 4 cores | 0–127 | 0–63 |
| `GR6` (novo) | 128×192, 4 cores | 0–127 | 0–191 |
| `HGR` | 256×192, preto e branco | 0–255 | 0–191 |
| `HGR2` (novo) | 256×192, preto e verde | 0–255 | 0–191 |

## Apêndice D — Palavras reservadas, em resumo

São 104 palavras-chave: as 96 originais, sem alteração, mais as 8
novas da ROM A. Nome de variável não pode começar com nenhuma delas.

**Comandos originais:** `END` `FOR` `NEXT` `DATA` `EXIT` `INPUT` `DIM`
`READ` `LET` `GOTO` `RUN` `IF` `RESTORE` `GOSUB` `RETURN` `REM` `STOP`
`OUT` `ON` `HOME` `WAIT` `DEF` `POKE` `PRINT` `PR#` `SOUND` `GR` `HGR`
`COLOR` `TEXT` `PLOT` `TRO` `UNPLOT` `SET` `CALL` `DRAW` `UNDRAW`
`TEMPO` `WIDTH` `CONT` `LIST` `CLEAR` `LOAD` `SAVE` `NEW` `TLOAD`
`COLUMN` `AUTO` `FAST` `SLOW` `EDIT` `INVERSE` `NORMAL` `DEBUG`

**Cláusulas e operadores originais:** `TAB(` `TO` `FN` `SPC(` `THEN`
`NOT` `STEP` `VTAB(` `+` `-` `*` `/` `^` `AND` `OR` `>` `=` `<`

**Funções originais:** `SGN` `INT` `ABS` `USR` `FRE` `INP` `POS` `SQR`
`RND` `LOG` `EXP` `COS` `SIN` `TAN` `ATN` `PEEK` `LEN` `STR$` `VAL`
`ASC` `CHR$` `LEFT$` `RIGHT$` `MID$`

**Novos da ROM A (novo):** `CIRCLE` `BEEP` `NOBEEP` `GR6` `COLOR2` `HGR2`
`TSAVE` e o oitavo, que ativa recursos cujo código vem em fita e fica
fora do escopo deste guia. `TRON`/`TROF` são o token `TRO` seguido de
`N` ou `F`; digite por extenso.

Não existem: `ELSE`, função pronta de leitura instantânea de teclado,
`SCRN`, `SQRT`, `?` por `PRINT`, abreviatura de comando por três
letras.

## Apêndice E — Roteiro de domínio em uma tarde

Para transformar referência em reflexo, uma tarde de exercícios curtos,
na ordem, sem consultar os capítulos antes de tentar:

1. **Edição (20 min).** Digite um programa de 15 linhas com `AUTO`,
   corrija três linhas redigitando, uma com `EDIT`, apague uma,
   insira duas nos buracos e liste trechos com `LIST` parcial.
2. **Entrada (20 min).** Menu de quatro opções com validação e `ON`,
   cada opção uma sub-rotina que só imprime o próprio nome. Depois,
   entrada numérica lida como texto e conferida caractere a caractere.
3. **Laços (30 min).** Soma, média, maior, menor e contagem de uma
   condição sobre valores digitados até zero; ordenação de dez números
   sorteados; procura com posição -1 para "não achei".
4. **Texto (20 min).** Inverter, contar vogais, centrar título,
   procurar trecho e alinhar preços à direita em campo fixo.
5. **Teclado vivo (20 min).** Objeto movido com W/A/S/D em modo texto,
   parede que bloqueia, saída com Q e placar de passos.
6. **Gráfico (30 min).** Casa no `GR6`, anéis com `CIRCLE`, piscada de
   paleta com `COLOR2`, bola quicando e o mesmo desenho no `HGR2`.
7. **Som (20 min).** Escala em dois canais, melodia em `DATA` com
   sentinela e `RESTORE`, efeito de queda e de prêmio, entrada longa
   com `NOBEEP` e religamento com `BEEP`.
8. **Fita e erro (20 min).** Grave o programa do item 3 em duas cópias,
   confira a carga depois de `NEW`, provoque de propósito `?SN`,
   `?LI`, `?DZ`, `?II` e `?TI` e conserte cada um pelo método do
   Capítulo 12.

Quem faz esse roteiro sem travar domina a máquina para o trabalho
comum; o resto é projeto, não sintaxe.

---

*MC-1000A Domínio Imediato — Preparado por Marcelo Coelho Silva.*
