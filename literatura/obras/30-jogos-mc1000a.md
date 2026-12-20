# 30 Jogos para o MC-1000A

Preparado por Marcelo Coelho Silva

## Apresentação

Trinta jogos curtos em BASIC, escritos para o CCE MC-1000 com a ROM A (MC-1000A) e a memória de 16 KiB da máquina sem expansão. Cada jogo é uma listagem completa e independente: digite, rode e jogue, sem precisar de nenhum outro programa nem de bloco carregado de fita. Há adivinhação, reflexo, labirinto, memória, cartas, dados, apostas de fichas, ação em texto e desenho no modo gráfico novo da ROM A, o `GR6` de 128 por 192 pontos em quatro cores, com o comando `CIRCLE` desenhando círculos de raio até 127.

As listagens foram feitas para serem lidas e mexidas. Cada jogo traz uma apresentação curta, o modo de jogar, a listagem numerada e ideias de variação: mudar um número, trocar as palavras de um `DATA`, apertar uma espera. É assim que se aprende BASIC jogando — primeiro roda, depois entende, depois muda.

## Como usar este livro

- Antes de digitar um jogo, dê `NEW` para apagar o programa anterior. Digite cada linha com o seu número, confira e aperte RETURN. Para jogar, `RUN`. Para parar no meio, CTRL+C.
- Para guardar um jogo em fita, use `SAVE` com um nome de até cinco caracteres, por exemplo `SAVE COFRE`; para carregá-lo depois, `LOAD COFRE`.
- A tela de texto tem 32 colunas por 16 linhas e só mostra letras maiúsculas. Por isso as listagens não usam acentos: `MACAS` na tela é "maçãs" no texto do livro. Nas respostas digitadas, use maiúsculas e sem acento, como o jogo pede.
- Nome de variável tem no máximo dois caracteres que contam: `PT` e `SC` são nomes bons; um nome comprido é cortado nos dois primeiros caracteres e pode colidir com outro. Nome também não pode começar com palavra do BASIC — `TOTAL`, por exemplo, começa com `TO` e dá erro. Nos jogos, os nomes são curtos de propósito.
- Não existe abreviação de comando neste BASIC: `PRINT` se digita inteiro, e não há `?` no lugar dele. Também não há `ELSE` nem `INKEY$`.
- A tecla durante o jogo se lê com dois endereços: `PEEK(285)` é diferente de zero enquanto há uma tecla apertada, e `PEEK(283)` guarda o código da última tecla. É com eles que os jogos de reflexo e de ação percebem o jogador sem travar o programa. Segurar a tecla não congela mais a execução.
- Quase todo jogo começa pedindo para apertar uma tecla. Não é enfeite: o programa conta os giros de um laço até o aperto e usa essa contagem como semente do sorteio, com `RND` de argumento negativo. Sem isso, a sequência de números sorteados se repetiria igual a cada vez que a máquina ligasse.
- `NOBEEP` no começo de cada jogo desliga o bip de tecla, para o jogo ficar quieto; `BEEP` no fim religa. O bip de `PRINT CHR$(7)` é outra coisa e continua soando, como no Reflexo do Farol.
- No `GR6`, a cor se escolhe com sinal de igual: `COLOR=3` é vermelho na primeira paleta e `COLOR2=3` é laranja na segunda. Trocar de paleta recolore a tela inteira na hora, sem redesenhar nada — a Aposta na Cor e o Pintor de Círculos brincam com isso. As cores são: na paleta 1, verde, amarelo, azul e vermelho; na paleta 2, bege, ciano, magenta e laranja, sempre nos índices 0, 1, 2 e 3. Em modo gráfico não se imprime texto legível: os jogos voltam com `TEXT` para mostrar o placar.
- Vários jogos de ação regulam a velocidade com uma espera do tipo `FOR I=1 TO 60:NEXT I`. Se um jogo parecer rápido ou lento demais para o seu gosto, esse número é o primeiro a ajustar — as variações de cada jogo dizem qual linha mexer.
- Cada listagem também acompanha a obra em arquivo de texto puro, na pasta `30-jogos-mc1000a/`, com o nome indicado no fim de cada jogo, para carregar ou converter sem digitar.

## Os trinta jogos

| Nº | Jogo | Gênero | Arquivo |
|---:|---|---|---|
| 1 | Cofre de Três Dígitos | adivinhação e lógica | `01-cofre-de-tres-digitos.bas` |
| 2 | Número Escondido | adivinhação | `02-numero-escondido.bas` |
| 3 | Reflexo do Farol | reflexo | `03-reflexo-do-farol.bas` |
| 4 | Labirinto de Salas | labirinto em texto | `04-labirinto-de-salas.bas` |
| 5 | Alvo Circular | gráfico GR6 com CIRCLE | `05-alvo-circular.bas` |
| 6 | Dados do Porto | dados e aposta de fichas | `06-dados-do-porto.bas` |
| 7 | Vinte e Um | cartas | `07-vinte-e-um.bas` |
| 8 | Memória de Cores | memória visual no GR6 | `08-memoria-de-cores.bas` |
| 9 | Tiro ao Alvo | reflexo e mira em texto | `09-tiro-ao-alvo.bas` |
| 10 | Corrida de Caracteres | corrida de tecla | `10-corrida-de-caracteres.bas` |
| 11 | Palavra Embaralhada | palavras | `11-palavra-embaralhada.bas` |
| 12 | Forca do Faroleiro | palavras | `12-forca-do-faroleiro.bas` |
| 13 | Nim das Conchas | estratégia | `13-nim-das-conchas.bas` |
| 14 | Pedra, Papel, Tesoura | duelo de escolhas | `14-pedra-papel-tesoura.bas` |
| 15 | Batalha de Navios | grade e tiros | `15-batalha-de-navios.bas` |
| 16 | Sequência Sonora | memória auditiva | `16-sequencia-sonora.bas` |
| 17 | Cálculo Relâmpago | contas de cabeça | `17-calculo-relampago.bas` |
| 18 | Maior ou Menor | cartas e sequência | `18-maior-ou-menor.bas` |
| 19 | Caça ao Tesouro | grade quente e frio | `19-caca-ao-tesouro.bas` |
| 20 | Raquete no GR6 | ação gráfica | `20-raquete-gr6.bas` |
| 21 | Chuva de Pedras | ação em texto | `21-chuva-de-pedras.bas` |
| 22 | Colete as Maçãs | coleta em grade | `22-colete-as-macas.bas` |
| 23 | Pintor de Círculos | desenho livre no GR6 | `23-pintor-de-circulos.bas` |
| 24 | Corrida de Cavalos | corrida e aposta | `24-corrida-de-cavalos.bas` |
| 25 | Ordene os Números | ordenação | `25-ordene-os-numeros.bas` |
| 26 | Torre de Hanói | estratégia e recursão | `26-torre-de-hanoi.bas` |
| 27 | Jogo da Velha | tabuleiro contra o computador | `27-jogo-da-velha.bas` |
| 28 | Aposta na Cor | aposta visual no GR6 | `28-aposta-na-cor.bas` |
| 29 | Quiz do Mapa | perguntas e respostas | `29-quiz-do-mapa.bas` |
| 30 | Fuga do Castelo | aventura de escolhas | `30-fuga-do-castelo.bas` |

## 1. Cofre de Três Dígitos

Um cofre guarda um código de três dígitos diferentes. A cada tentativa, o programa diz quantos dígitos estão no lugar certo e quantos fazem parte do código, mas estão fora do lugar. Com dez tentativas e um pouco de método, o cofre abre.

**Como jogar.** Aperte uma tecla para começar (o tempo até apertar sorteia o código). Digite três dígitos e RETURN. Use dígitos diferentes no palpite, como no código. "No lugar" conta acertos de posição; "fora" conta dígitos do código em posição trocada.

```basic
10 REM COFRE DE TRES DIGITOS
20 HOME:NOBEEP:PRINT "COFRE DE TRES DIGITOS"
30 PRINT "ACHE O CODIGO DE 3"
40 PRINT "DIGITOS DIFERENTES."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 A$="0123456789":C$=""
80 FOR I=1 TO 3
90 P=INT(RND(1)*LEN(A$))+1
100 C$=C$+MID$(A$,P,1)
110 A$=LEFT$(A$,P-1)+MID$(A$,P+1,10)
120 NEXT I
130 T=0
140 T=T+1:IF T>10 THEN GOTO 300
150 PRINT "TENTATIVA";T;"DE 10"
160 INPUT "CODIGO (3 DIGITOS) ";G$
170 IF LEN(G$)<>3 THEN GOTO 160
180 P=0:Q=0
190 FOR I=1 TO 3
200 IF MID$(G$,I,1)=MID$(C$,I,1) THEN P=P+1
210 FOR J=1 TO 3
220 IF I<>J AND MID$(G$,I,1)=MID$(C$,J,1) THEN Q=Q+1
230 NEXT J
240 NEXT I
250 PRINT "NO LUGAR:";P;" FORA:";Q
260 IF P=3 THEN GOTO 320
270 GOTO 140
300 PRINT "O COFRE FICOU FECHADO."
310 PRINT "O CODIGO ERA ";C$:BEEP:END
320 PRINT "COFRE ABERTO EM";T;"TENTATIVAS!"
330 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Aumente para quatro dígitos: troque o 3 dos laços e o limite do `LEN`.
- Reduza as tentativas de 10 para 7 para um cofre mais teimoso.
- Mostre também a soma dos três dígitos como pista extra.

Arquivo: `30-jogos-mc1000a/01-cofre-de-tres-digitos.bas`

## 2. Número Escondido

O clássico palpite com pista de "maior" ou "menor", em versão curta: um número de 1 a 100, sete tentativas e pontos que valem mais quanto mais cedo você acertar. Quem divide o intervalo sempre pela metade acerta dentro do limite.

**Como jogar.** Aperte uma tecla para sortear e digite um palpite por vez. O programa responde se o número escondido é maior ou menor que o palpite. No fim, responda S para jogar de novo.

```basic
10 REM NUMERO ESCONDIDO
20 HOME:NOBEEP:PRINT "NUMERO ESCONDIDO"
30 PRINT "PENSEI NUM NUMERO DE"
40 PRINT "1 A 100. VOCE TEM 7"
50 PRINT "TENTATIVAS."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 N=INT(RND(1)*100)+1:T=0
90 T=T+1:IF T>7 THEN GOTO 200
100 PRINT "TENTATIVA";T;"DE 7"
110 INPUT "SEU PALPITE ";G
120 IF G=N THEN GOTO 220
130 IF G<N THEN PRINT "MAIOR QUE ISSO."
140 IF G>N THEN PRINT "MENOR QUE ISSO."
150 GOTO 90
200 PRINT "ACABARAM AS TENTATIVAS."
210 PRINT "ERA O NUMERO";N:GOTO 240
220 PRINT "ACERTOU!"
230 PRINT "PONTOS:";(8-T)*10
240 INPUT "JOGAR DE NOVO (S/N) ";A$
250 IF A$="S" THEN GOTO 80
260 BEEP:PRINT "ATE LOGO!":END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Troque o limite 100 por 1000 e as tentativas para 10.
- Conte os pontos como 100 menos 10 por tentativa gasta.
- Esconda também um número negativo, de -50 a 50.

Arquivo: `30-jogos-mc1000a/02-numero-escondido.bas`

## 3. Reflexo do Farol

O farol acende de surpresa, com bip, e o programa conta quantos giros de laço você levou para apertar uma tecla. Apertar antes da hora é falta. É o jogo mais curto do livro e o que mais rende revanche.

**Como jogar.** Aperte uma tecla para começar, solte e espere o aviso em vídeo invertido. Aperte qualquer tecla o mais rápido que puder. A contagem é em giros do laço das linhas 180-190: quanto menor, mais rápido.

```basic
10 REM REFLEXO DO FAROL
20 HOME:NOBEEP:PRINT "REFLEXO DO FAROL"
30 PRINT "QUANDO O FAROL ACENDER,"
40 PRINT "APERTE QUALQUER TECLA"
50 PRINT "O MAIS RAPIDO QUE PUDER."
60 PRINT "SE APERTAR ANTES, FALTA!"
70 PRINT "APERTE UMA TECLA..."
80 GOSUB 900
90 PRINT "PREPARE-SE..."
100 IF PEEK(285) THEN GOTO 100
110 W=400+INT(RND(1)*1200):I=0
120 I=I+1:IF I>W THEN GOTO 160
130 IF PEEK(285) THEN GOTO 300
140 GOTO 120
160 INVERSE:PRINT "  FAROL ACESO!  ":NORMAL
170 PRINT CHR$(7);
180 C=0
190 C=C+1:IF PEEK(285)=0 THEN GOTO 190
200 PRINT "TEMPO:";C;"CONTAGENS"
210 IF C<40 THEN PRINT "REFLEXO DE GATO!"
220 IF C>=40 AND C<100 THEN PRINT "MUITO BOM."
230 IF C>=100 AND C<200 THEN PRINT "BOM, MAS DA PARA MELHORAR."
240 IF C>=200 THEN PRINT "O FAROL QUASE APAGOU..."
250 INPUT "DE NOVO (S/N) ";A$
260 IF A$="S" THEN GOTO 90
270 BEEP:END
300 PRINT "FALTA! APERTOU ANTES."
310 GOTO 250
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Ajuste as faixas de elogio (linhas 210 a 240) ao seu ritmo.
- Some cinco rodadas e mostre a melhor contagem.
- Troque o aviso por um círculo no `GR6` e meça do mesmo jeito.

Arquivo: `30-jogos-mc1000a/03-reflexo-do-farol.bas`

## 4. Labirinto de Salas

Um labirinto desenhado com caracteres, guardado em linhas de `DATA`. Você é o `@`, a chave é o `K` e a saída é o `E` — mas a porta só abre com a chave na mão. O mapa inteiro cabe na tela de 32 colunas.

**Como jogar.** Mova-se com W (cima), S (baixo), A (esquerda) e D (direita), um passo por tecla apertada. Q desiste. Pegue a chave antes de tentar a saída e conte os movimentos no topo da tela.

```basic
10 REM LABIRINTO DE SALAS
20 DIM M$(9)
30 FOR I=1 TO 9:READ M$(I):NEXT I
40 HOME:NOBEEP:PRINT "LABIRINTO DE SALAS"
50 PRINT "PEGUE A CHAVE K E SAIA"
60 PRINT "PELO E. TECLAS: W A S D"
70 PRINT "Q DESISTE. APERTE TECLA"
80 GOSUB 900
90 X=2:Y=2:H=0:V=0
100 HOME:PRINT "MOVIMENTOS:";V;" CHAVE:";H
110 FOR R=1 TO 9
120 IF R=Y THEN GOTO 150
130 PRINT M$(R):GOTO 160
150 PRINT LEFT$(M$(R),X-1);"@";MID$(M$(R),X+1,12)
160 NEXT R
170 GOSUB 900
180 U=X:W=Y
190 IF A$="W" THEN W=Y-1
200 IF A$="S" THEN W=Y+1
210 IF A$="A" THEN U=X-1
220 IF A$="D" THEN U=X+1
230 IF A$="Q" THEN GOTO 400
240 C$=MID$(M$(W),U,1)
250 IF C$="#" THEN GOTO 100
260 IF C$="E" AND H=0 THEN GOTO 350
270 X=U:Y=W:V=V+1
280 IF C$="K" THEN GOSUB 430
290 IF C$="E" THEN GOTO 380
300 GOTO 100
350 PRINT "A PORTA PEDE A CHAVE K!"
360 FOR I=1 TO 600:NEXT I:GOTO 100
380 HOME:PRINT "VOCE SAIU DO LABIRINTO!"
390 PRINT "MOVIMENTOS:";V:BEEP:END
400 BEEP:PRINT "FICOU PARA OUTRO DIA.":END
430 H=1:M$(Y)=LEFT$(M$(Y),X-1)+"."+MID$(M$(Y),X+1,12):RETURN
500 DATA "############"
510 DATA "#S....#....#"
520 DATA "#.##..#..#.#"
530 DATA "#..#.....#.#"
540 DATA "##.#.#####.#"
550 DATA "#....#...K.#"
560 DATA "#.####.###.#"
570 DATA "#......#..E#"
580 DATA "############"
900 IF PEEK(285) THEN GOTO 900
910 IF PEEK(285)=0 THEN GOTO 910
920 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Desenhe seu próprio mapa nas linhas de `DATA`, mantendo 12 colunas e as bordas fechadas.
- Esconda a chave em outro canto e compare os caminhos.
- Some um limite de movimentos e feche a porta quando ele acabar.

Arquivo: `30-jogos-mc1000a/04-labirinto-de-salas.bas`

## 5. Alvo Circular

Um anel laranja espera no `GR6` e um círculo ciano cresce a partir do centro. Aperte uma tecla no instante em que os dois se tocarem: o erro é medido em pontos de raio, em cinco rodadas.

**Como jogar.** Aperte uma tecla para começar cada rodada e outra para parar o círculo que cresce. O anel alvo muda de tamanho a cada rodada. Erro total abaixo de 15 é mira de relojoeiro.

```basic
10 REM ALVO CIRCULAR
20 HOME:NOBEEP:PRINT "ALVO CIRCULAR"
30 PRINT "UM CIRCULO VAI CRESCER."
40 PRINT "APERTE UMA TECLA QUANDO"
50 PRINT "ELE TOCAR O ANEL LARANJA."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 DEF FN D(X)=ABS(X-T)
90 S=0
100 FOR N=1 TO 5
110 T=20+INT(RND(1)*51)
120 GR6:COLOR2=3:CIRCLE 64,96,T
130 COLOR2=2:CIRCLE 64,96,3
140 IF PEEK(285) THEN GOTO 140
150 R=4
160 COLOR2=1:CIRCLE 64,96,R
170 FOR I=1 TO 60:NEXT I
180 IF PEEK(285) THEN GOTO 240
190 COLOR2=0:CIRCLE 64,96,R
200 COLOR2=3:CIRCLE 64,96,T
210 R=R+2:IF R>90 THEN GOTO 260
220 GOTO 160
240 F=FN D(R):S=S+F:GOTO 280
260 F=40:S=S+F
280 TEXT:HOME:PRINT "RODADA";N;"DE 5"
290 IF R>90 THEN PRINT "PASSOU DO ALVO!"
300 IF R<=90 THEN PRINT "ERRO DE";F;"PONTOS."
310 PRINT "ERRO TOTAL:";S
320 PRINT "APERTE UMA TECLA..."
330 GOSUB 950
340 NEXT N
350 HOME:PRINT "FIM! ERRO TOTAL:";S
360 IF S<15 THEN PRINT "MIRA DE RELOGIO!"
370 IF S>=15 AND S<40 THEN PRINT "MUITO BEM."
380 IF S>=40 THEN PRINT "TREINE MAIS UM POUCO."
390 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
950 IF PEEK(285) THEN GOTO 950
960 IF PEEK(285)=0 THEN GOTO 960
970 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Acelere o crescimento: diminua a espera da linha 150 ou some 3 ao raio.
- Mova o centro do alvo para um ponto sorteado da tela.
- Desenhe um segundo anel valendo bônus para quem parar entre os dois.

Arquivo: `30-jogos-mc1000a/05-alvo-circular.bas`

## 6. Dados do Porto

Dois dados, cem fichas e uma aposta simples: a soma vem menor que sete, igual a sete ou maior que sete? O sete paga melhor porque aparece menos. As fichas são de mentira; a teimosia, nem sempre.

**Como jogar.** Informe a aposta (0 para sair do porto) e a escolha: 1 para menor que 7, 2 para igual a 7, 3 para maior que 7. Acerto fora do sete lucra o valor da aposta; acerto no sete lucra o triplo.

```basic
10 REM DADOS DO PORTO
20 HOME:NOBEEP:PRINT "DADOS DO PORTO"
30 PRINT "APOSTE NA SOMA DE 2 DADOS:"
40 PRINT "1 MENOR QUE 7, 2 IGUAL A 7"
50 PRINT "3 MAIOR QUE 7."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 F=100
90 PRINT "FICHAS:";F
100 INPUT "APOSTA (0 SAI) ";B
110 IF B=0 THEN GOTO 300
120 IF B<0 OR B>F THEN GOTO 100
130 INPUT "ESCOLHA 1, 2 OU 3 ";C
140 IF C<1 OR C>3 THEN GOTO 130
150 D=INT(RND(1)*6)+1:E=INT(RND(1)*6)+1
160 S=D+E
170 PRINT "DADOS: [";D;"] [";E;"] SOMA";S
180 W=0
190 IF C=1 AND S<7 THEN W=1
200 IF C=2 AND S=7 THEN W=3
210 IF C=3 AND S>7 THEN W=1
220 IF W=0 THEN GOTO 260
230 F=F+B*W
240 PRINT "GANHOU";B*W;"FICHAS!"
250 GOTO 90
260 F=F-B
270 PRINT "PERDEU A APOSTA."
280 IF F<=0 THEN GOTO 320
290 GOTO 90
300 PRINT "SAIU COM";F;"FICHAS.":BEEP:END
320 PRINT "FICOU SEM FICHAS NO PORTO."
330 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Jogue com três dados e aposte em soma par ou ímpar.
- Desenhe as faces dos dados com pontos em vez de números.
- Limite a aposta máxima a 20 fichas para a partida durar mais.

Arquivo: `30-jogos-mc1000a/06-dados-do-porto.bas`

## 7. Vinte e Um

Cartas de 1 a 11, uma de cada vez: peça outra ou fique com o que tem. Passar de 21 perde na hora; a banca compra até chegar a 17. É a versão de bolso do jogo de cartas, sem baralho para embaralhar.

**Como jogar.** Digite P para pedir carta e F para ficar. Depois da sua vez, a banca joga sozinha. O placar conta suas vitórias e as da banca; responda S para outra mão.

```basic
10 REM VINTE E UM
20 HOME:NOBEEP:PRINT "VINTE E UM"
30 PRINT "CARTAS DE 1 A 11."
40 PRINT "P PEDE CARTA, F FICA."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 V=0:D=0
80 P=0:B=0
90 C=INT(RND(1)*11)+1:P=P+C
100 PRINT "CARTA";C;"- SUA MAO:";P
110 IF P>21 THEN GOTO 200
120 INPUT "P PEDE, F FICA ";A$
130 IF LEFT$(A$,1)="P" THEN GOTO 90
140 C=INT(RND(1)*11)+1:B=B+C
150 PRINT "BANCA TIRA";C;"- MAO:";B
160 IF B<17 THEN GOTO 140
170 IF B>21 THEN GOTO 220
180 IF P>B THEN GOTO 220
190 IF P<B THEN GOTO 200
195 PRINT "EMPATE NESTA MAO.":GOTO 240
200 PRINT "A BANCA LEVA ESTA.":D=D+1:GOTO 240
220 PRINT "VOCE LEVA ESTA!":V=V+1
240 PRINT "PLACAR: VOCE";V;"BANCA";D
250 INPUT "OUTRA MAO (S/N) ";A$
260 IF A$="S" THEN GOTO 80
270 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Dê fichas e uma aposta por mão, como nos Dados do Porto.
- Faça o 11 valer 1 quando a mão passaria de 21.
- Mostre a primeira carta da banca antes da sua decisão.

Arquivo: `30-jogos-mc1000a/07-vinte-e-um.bas`

## 8. Memória de Cores

Um disco colorido pisca no centro da tela: amarelo, azul ou vermelho. A sequência cresce um passo por nível, e você repete apertando 1, 2 ou 3. Errar encerra a partida com o nível alcançado.

**Como jogar.** Observe a sequência inteira e depois repita na mesma ordem, uma tecla por cor. O disco também acende para mostrar a cor que você apertou. Chegar ao nível 10 é vitória completa.

```basic
10 REM MEMORIA DE CORES
20 DIM S(10)
30 HOME:NOBEEP:PRINT "MEMORIA DE CORES"
40 PRINT "VEJA A SEQUENCIA E REPITA"
50 PRINT "COM AS TECLAS 1, 2 E 3:"
60 PRINT "1 AMARELO 2 AZUL 3 VERMELHO"
70 PRINT "APERTE UMA TECLA..."
80 GOSUB 900
90 FOR I=1 TO 10:S(I)=INT(RND(1)*3)+1:NEXT I
100 L=1
110 GR6
120 FOR I=1 TO L
130 C=S(I):GOSUB 800
140 FOR J=1 TO 350:NEXT J
150 C=0:GOSUB 800
160 FOR J=1 TO 150:NEXT J
170 NEXT I
180 FOR I=1 TO L
190 GOSUB 950
200 K=VAL(A$)
210 IF K<1 OR K>3 THEN GOTO 190
220 C=K:GOSUB 800
230 FOR J=1 TO 200:NEXT J
240 C=0:GOSUB 800
250 IF K<>S(I) THEN GOTO 320
260 NEXT I
270 L=L+1:IF L>10 THEN GOTO 350
280 TEXT:HOME:PRINT "CERTO! NIVEL";L
290 PRINT "APERTE UMA TECLA..."
300 GOSUB 950
310 GOTO 110
320 TEXT:HOME:PRINT "ERROU NO NIVEL";L
330 PRINT "A COR ERA";S(I):BEEP:END
350 TEXT:HOME:PRINT "MEMORIA PERFEITA!"
360 BEEP:END
800 IF C=0 THEN COLOR=0
810 IF C=1 THEN COLOR=1
820 IF C=2 THEN COLOR=2
830 IF C=3 THEN COLOR=3
840 FOR R=6 TO 18 STEP 4:CIRCLE 64,96,R:NEXT R
850 RETURN
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
950 IF PEEK(285) THEN GOTO 950
960 IF PEEK(285)=0 THEN GOTO 960
970 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Acelere o pisca diminuindo as esperas das linhas 140 e 230.
- Use quatro posições na tela, uma para cada cor, além do número.
- Some um som diferente para cada cor com `SOUND`.

Arquivo: `30-jogos-mc1000a/08-memoria-de-cores.bas`

## 9. Tiro ao Alvo

O alvo fica parado no alto da tela e a mira corre de um lado para o outro, sem parar. Aperte espaço para atirar: acerto cheio vale 100, e passar raspando também rende pontos.

**Como jogar.** Espere a mira `^` passar sob o alvo `*` e aperte espaço. São cinco tiros; depois de cada um, o alvo muda de lugar e a mira volta a correr.

```basic
10 REM TIRO AO ALVO
20 HOME:NOBEEP:PRINT "TIRO AO ALVO"
30 PRINT "A MIRA CORRE SEM PARAR."
40 PRINT "APERTE ESPACO PARA ATIRAR"
50 PRINT "QUANDO ELA PASSAR SOB O *"
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 S=0
90 FOR N=1 TO 5
100 T=2+INT(RND(1)*30)
110 HOME:PRINT "TIRO";N;"DE 5  PONTOS:";S
115 PRINT:PRINT:PRINT:PRINT
120 PRINT TAB(T);"*"
130 X=1:D=1
140 IF PEEK(285) THEN GOTO 140
150 PRINT CHR$(27);"=";CHR$(42);CHR$(X+32);"^";
160 FOR I=1 TO 40:NEXT I
170 IF PEEK(285) AND PEEK(283)=32 THEN GOTO 240
180 PRINT CHR$(27);"=";CHR$(42);CHR$(X+32);" ";
190 X=X+D
200 IF X>31 THEN D=-1
205 IF X>31 THEN X=31
210 IF X<2 THEN D=1
220 GOTO 150
240 FOR R=9 TO 6 STEP -1
250 PRINT CHR$(27);"=";CHR$(R+32);CHR$(X+32);"|";
260 FOR I=1 TO 80:NEXT I
270 NEXT R
280 F=ABS(X-T)
290 IF F=0 THEN S=S+100
300 IF F=1 THEN S=S+50
310 IF F=2 THEN S=S+25
320 PRINT CHR$(27);"=";CHR$(46);CHR$(33);"DISTANCIA:";F;" PONTOS:";S;
330 FOR I=1 TO 900:NEXT I
340 NEXT N
350 HOME:PRINT "FIM DOS TIROS!"
360 PRINT "PONTOS:";S
370 IF S>=400 THEN PRINT "MIRA DE CAMPEAO!"
380 IF S>=200 AND S<400 THEN PRINT "BOA MIRA."
390 IF S<200 THEN PRINT "O ALVO AGRADECE."
400 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Acelere a mira diminuindo a espera da linha 200.
- Faça o alvo andar também, em sentido contrário ao da mira.
- Some vento: o tiro desvia uma coluna para o lado sorteado.

Arquivo: `30-jogos-mc1000a/09-tiro-ao-alvo.bas`

## 10. Corrida de Caracteres

Dois corredores de um caractere só disputam a pista: você é o `@` e o computador é o `#`. Cada aperto de espaço, com soltura entre um e outro, anda uma casa. Segurar a tecla não adianta.

**Como jogar.** Aperte e solte o espaço o mais rápido que puder até cruzar a linha de chegada. O computador avança por sorteio a cada giro do laço, então a corrida muda sempre.

```basic
10 REM CORRIDA DE CARACTERES
20 HOME:NOBEEP:PRINT "CORRIDA DE CARACTERES"
30 PRINT "VOCE E O @, O COMPUTADOR"
40 PRINT "E O #. APERTE E SOLTE O"
50 PRINT "ESPACO PARA CORRER!"
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 HOME:PRINT "CORRIDA DE CARACTERES"
90 PRINT "VOCE"
100 PRINT TAB(29);"|"
110 PRINT
120 PRINT "COMPUTADOR"
125 PRINT TAB(29);"|"
130 P=1:C=1:H=0
140 IF PEEK(285)=0 THEN H=0
150 IF PEEK(285)=0 THEN GOTO 190
160 IF PEEK(283)<>32 THEN GOTO 190
170 IF H=1 THEN GOTO 190
180 P=P+1:H=1
190 IF RND(1)<0.18 THEN C=C+1
200 PRINT CHR$(27);"=";CHR$(34);CHR$(33);SPC(P-1);"@ ";
210 PRINT CHR$(27);"=";CHR$(37);CHR$(33);SPC(C-1);"# ";
220 IF P>=29 THEN GOTO 260
230 IF C>=29 THEN GOTO 290
240 FOR I=1 TO 60:NEXT I
250 GOTO 140
260 PRINT CHR$(27);"=";CHR$(40);CHR$(33);"VOCE VENCEU A CORRIDA!";
270 BEEP:END
290 PRINT CHR$(27);"=";CHR$(40);CHR$(33);"O COMPUTADOR VENCEU.";
300 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Ajuste a chance do computador na linha 170 para deixar a corrida justa no seu ritmo.
- Corra em melhor de três e some os tempos de cada chegada.
- Ponha obstáculos: em certas casas, o corredor tropeça e espera.

Arquivo: `30-jogos-mc1000a/10-corrida-de-caracteres.bas`

## 11. Palavra Embaralhada

Uma palavra conhecida aparece com as letras trocadas, junto de uma dica curta e das letras inicial e final. Três palpites para desembaralhar; acertar de primeira vale mais.

**Como jogar.** Leia a dica, olhe as letras embaralhadas e digite a palavra em maiúsculas, sem acento. O programa mostra a primeira e a última letra como ajuda.

```basic
10 REM PALAVRA EMBARALHADA
20 DIM W$(8),H$(8)
30 FOR I=1 TO 8:READ W$(I),H$(I):NEXT I
40 HOME:NOBEEP:PRINT "PALAVRA EMBARALHADA"
50 PRINT "DESEMBARALHE A PALAVRA."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 N=INT(RND(1)*8)+1
90 A$=W$(N):S$=""
100 IF LEN(A$)=0 THEN GOTO 150
110 P=INT(RND(1)*LEN(A$))+1
120 S$=S$+MID$(A$,P,1)
130 A$=LEFT$(A$,P-1)+MID$(A$,P+1,20)
140 GOTO 100
150 PRINT "DICA: ";H$(N)
160 PRINT "LETRAS: ";S$
170 PRINT "COMECA COM ";LEFT$(W$(N),1);" E TERMINA COM ";RIGHT$(W$(N),1)
180 T=0
190 T=T+1:IF T>3 THEN GOTO 260
200 INPUT "SUA PALAVRA ";G$
210 IF G$=W$(N) THEN GOTO 240
220 PRINT "NAO E ESSA."
230 GOTO 190
240 PRINT "ACERTOU! PONTOS:";(4-T)*10
250 BEEP:END
260 PRINT "ERA ";W$(N):BEEP:END
500 DATA "JANELA","ABRE PARA A RUA"
510 DATA "CASTELO","MORADA DO REI"
520 DATA "BICICLETA","TEM DUAS RODAS"
530 DATA "GIRASSOL","FLOR AMARELA"
540 DATA "MONTANHA","BEM ALTA"
550 DATA "CHOCOLATE","DOCE DE CACAU"
560 DATA "FAROL","GUIA OS NAVIOS"
570 DATA "TESOURO","OURO ESCONDIDO"
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Troque as palavras e dicas das linhas de `DATA` pelas suas.
- Jogue uma rodada de cinco palavras somando os pontos.
- Esconda a dica e mostre só depois do primeiro erro.

Arquivo: `30-jogos-mc1000a/11-palavra-embaralhada.bas`

## 12. Forca do Faroleiro

A forca desenhada com caracteres: cada letra errada põe um pedaço no boneco, e seis erros apagam a luz do farol. As palavras vêm de `DATA` e podem ser trocadas pelas suas.

**Como jogar.** Digite uma letra por vez, em maiúscula. Letra repetida não conta erro. A palavra aparece com traços onde ainda não foi revelada, e as letras já tentadas ficam listadas.

```basic
10 REM FORCA DO FAROLEIRO
20 DIM W$(6)
30 FOR I=1 TO 6:READ W$(I):NEXT I
40 HOME:NOBEEP:PRINT "FORCA DO FAROLEIRO"
50 PRINT "ADIVINHE A PALAVRA LETRA"
60 PRINT "A LETRA. SEIS ERROS E A"
70 PRINT "LUZ DO FAROL APAGA."
80 PRINT "APERTE UMA TECLA..."
90 GOSUB 900
100 W$=W$(INT(RND(1)*6)+1)
110 U$="":E=0
120 HOME:PRINT "FORCA DO FAROLEIRO"
130 PRINT "  +---+"
140 H$="":IF E>=1 THEN H$="O"
150 PRINT "  |   ";H$
160 B$="":IF E>=2 THEN B$="|"
170 PRINT "  |  ";B$
180 L$="":IF E>=3 THEN L$="/ |"
190 IF E>=4 THEN L$="/|"
200 PRINT "  | ";L$
210 F$="":IF E>=5 THEN F$="/"
220 IF E>=6 THEN F$="/ /"
230 PRINT "  | ";F$
240 PRINT "-----"
250 D$="":R=0
260 FOR I=1 TO LEN(W$)
270 C$=MID$(W$,I,1):K=0
280 FOR J=1 TO LEN(U$)
290 IF MID$(U$,J,1)=C$ THEN K=1
300 NEXT J
310 IF K=1 THEN D$=D$+C$+" "
320 IF K=0 THEN D$=D$+"_ "
330 R=R+K
340 NEXT I
350 PRINT D$
360 PRINT "LETRAS: ";U$
370 IF R=LEN(W$) THEN GOTO 540
380 IF E>=6 THEN GOTO 550
390 INPUT "LETRA ";G$
400 G$=LEFT$(G$,1)
410 IF G$="" THEN GOTO 390
420 K=0
430 FOR J=1 TO LEN(U$)
440 IF MID$(U$,J,1)=G$ THEN K=1
450 NEXT J
460 IF K=1 THEN GOTO 390
470 U$=U$+G$
480 K=0
490 FOR I=1 TO LEN(W$)
500 IF MID$(W$,I,1)=G$ THEN K=1
510 NEXT I
520 IF K=0 THEN E=E+1
530 GOTO 120
540 PRINT "VOCE SALVOU O FAROL!":BEEP:END
550 PRINT "A LUZ APAGOU. ERA ";W$:BEEP:END
600 DATA "NAVIO","ANCORA","MARINHEIRO"
610 DATA "TEMPESTADE","ILHA","COMPASSO"
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Monte uma lista de palavras de um tema só: rios, bichos, profissões.
- Desenhe a forca com mais detalhes a cada erro.
- Dê uma dica da palavra depois do terceiro erro.

Arquivo: `30-jogos-mc1000a/12-forca-do-faroleiro.bas`

## 13. Nim das Conchas

Quinze conchas na areia. Na sua vez, pegue uma, duas ou três; quem pegar a última concha vence. O computador joga com método: sempre que pode, deixa um múltiplo de quatro para você.

**Como jogar.** Digite quantas conchas quer pegar (1, 2 ou 3) e observe a resposta. Para vencer, tente ser você a deixar 12, 8 ou 4 conchas na areia.

```basic
10 REM NIM DAS CONCHAS
20 HOME:NOBEEP:PRINT "NIM DAS CONCHAS"
30 PRINT "PEGUE 1, 2 OU 3 CONCHAS."
40 PRINT "QUEM PEGAR A ULTIMA VENCE."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 N=15
80 PRINT "CONCHAS:";N
90 PRINT LEFT$("***************",N)
100 INPUT "QUANTAS VOCE PEGA ";P
110 IF P<1 OR P>3 OR P>N THEN GOTO 100
120 N=N-P
130 IF N=0 THEN GOTO 220
140 R=N-INT(N/4)*4
150 C=R
160 IF R=0 THEN C=1+INT(RND(1)*3)
170 IF C>N THEN C=N
180 N=N-C
190 PRINT "O COMPUTADOR PEGA";C
200 IF N=0 THEN GOTO 240
210 GOTO 80
220 PRINT "VOCE PEGOU A ULTIMA!"
230 PRINT "VITORIA SUA.":BEEP:END
240 PRINT "O COMPUTADOR PEGOU A ULTIMA."
250 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Comece com 21 conchas e permita pegar até 4.
- Inverta a regra: quem pegar a última perde.
- Deixe o computador começar e veja se a vantagem muda de lado.

Arquivo: `30-jogos-mc1000a/13-nim-das-conchas.bas`

## 14. Pedra, Papel, Tesoura

O duelo de mãos em números: pedra quebra tesoura, tesoura corta papel, papel embrulha pedra. Vence a partida quem ganhar três rodadas primeiro; empate não conta para ninguém.

**Como jogar.** Digite 1 para pedra, 2 para papel ou 3 para tesoura. O computador escolhe por sorteio e o placar aparece a cada rodada.

```basic
10 REM PEDRA PAPEL TESOURA
20 DIM N$(3)
30 FOR I=1 TO 3:READ N$(I):NEXT I
40 HOME:NOBEEP:PRINT "PEDRA, PAPEL, TESOURA"
50 PRINT "1 PEDRA 2 PAPEL 3 TESOURA"
60 PRINT "QUEM GANHAR 3 RODADAS"
70 PRINT "VENCE A PARTIDA."
80 PRINT "APERTE UMA TECLA..."
90 GOSUB 900
100 V=0:D=0
110 INPUT "SUA ESCOLHA ";G
120 IF G<1 OR G>3 THEN GOTO 110
130 C=INT(RND(1)*3)+1
140 PRINT "VOCE: ";N$(G);"  COMPUTADOR: ";N$(C)
150 IF G=C THEN PRINT "EMPATE."
160 IF G=1 AND C=3 THEN V=V+1
170 IF G=2 AND C=1 THEN V=V+1
180 IF G=3 AND C=2 THEN V=V+1
190 IF G=1 AND C=2 THEN D=D+1
200 IF G=2 AND C=3 THEN D=D+1
210 IF G=3 AND C=1 THEN D=D+1
220 PRINT "PLACAR: VOCE";V;"COMPUTADOR";D
230 IF V>=3 THEN GOTO 260
240 IF D>=3 THEN GOTO 280
250 GOTO 110
260 PRINT "VOCE VENCEU A PARTIDA!"
270 BEEP:END
280 PRINT "O COMPUTADOR VENCEU."
290 BEEP:END
500 DATA "PEDRA","PAPEL","TESOURA"
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Jogue até cinco vitórias para uma partida mais longa.
- Some um quarto gesto inventado por você e as regras dele.
- Faça o computador repetir a sua última jogada de vez em quando.

Arquivo: `30-jogos-mc1000a/14-pedra-papel-tesoura.bas`

## 15. Batalha de Navios

Quatro navios escondidos numa grade de 5 por 5. Você tem dez tiros, indicados por linha e coluna: `X` marca acerto, `o` marca água e o ponto é mar ainda não explorado.

**Como jogar.** Digite a linha e a coluna do tiro, de 1 a 5, separadas por vírgula. Não atire duas vezes no mesmo lugar. Acerte os quatro navios antes de acabarem os tiros.

```basic
10 REM BATALHA DE NAVIOS
20 DIM B(25),D(25)
30 HOME:NOBEEP:PRINT "BATALHA DE NAVIOS"
40 PRINT "4 NAVIOS NUMA GRADE 5X5."
50 PRINT "VOCE TEM 10 TIROS."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 FOR I=1 TO 25:B(I)=0:D(I)=0:NEXT I
90 H=0
100 IF H>=4 THEN GOTO 140
110 P=INT(RND(1)*25)+1
120 IF B(P)=1 THEN GOTO 110
130 B(P)=1:H=H+1:GOTO 100
140 H=0:T=10
150 HOME:PRINT "TIROS:";T;" ACERTOS:";H;"DE 4"
160 PRINT "  1 2 3 4 5"
170 FOR R=1 TO 5
180 PRINT R;" ";
190 FOR C=1 TO 5
200 P=(R-1)*5+C
210 A$=". "
220 IF D(P)=1 THEN A$="o "
230 IF D(P)=2 THEN A$="X "
240 PRINT A$;
250 NEXT C
260 PRINT
270 NEXT R
280 INPUT "LINHA E COLUNA ";R,C
290 IF R<1 OR R>5 OR C<1 OR C>5 THEN GOTO 280
300 P=(R-1)*5+C
310 IF D(P)<>0 THEN GOTO 280
320 T=T-1
330 IF B(P)=0 THEN D(P)=1
340 IF B(P)=1 THEN D(P)=2
350 IF B(P)=1 THEN H=H+1
360 IF H>=4 THEN GOTO 400
370 IF T<=0 THEN GOTO 420
380 GOTO 150
400 HOME:PRINT "FROTA AFUNDADA!"
410 PRINT "SOBRARAM";T;"TIROS.":BEEP:END
420 HOME:PRINT "ACABARAM OS TIROS."
430 PRINT "ACERTOS:";H;"DE 4":BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Aumente a grade para 8 por 8 e os navios para seis.
- Navios de duas casas, na horizontal ou na vertical.
- Diga a distância até o navio mais próximo a cada tiro na água.

Arquivo: `30-jogos-mc1000a/15-batalha-de-navios.bas`

## 16. Sequência Sonora

Quatro notas do canal de som, quatro teclas. O programa toca a sequência, que cresce a cada nível, e você repete de ouvido. É a prima sonora da Memória de Cores, para jogar sem olhar a tela.

**Como jogar.** Ouça a sequência e aperte as teclas 1, 2, 3 e 4 na mesma ordem; cada tecla toca a sua nota. Errar encerra a partida no nível alcançado.

```basic
10 REM SEQUENCIA SONORA
20 DIM S(10),N(4)
30 FOR I=1 TO 4:READ N(I):NEXT I
40 HOME:NOBEEP:PRINT "SEQUENCIA SONORA"
50 PRINT "OUCA AS NOTAS E REPITA"
60 PRINT "COM AS TECLAS 1 A 4."
70 PRINT "APERTE UMA TECLA..."
80 GOSUB 900
90 TEMPO 100,2,1
100 FOR I=1 TO 10:S(I)=INT(RND(1)*4)+1:NEXT I
110 L=1
120 PRINT "NIVEL";L;"- OUCA..."
130 FOR I=1 TO L
140 SOUND N(S(I)),8,1
150 FOR J=1 TO 350:NEXT J
160 NEXT I
170 PRINT "SUA VEZ."
180 FOR I=1 TO L
190 GOSUB 950
200 K=VAL(A$)
210 IF K<1 OR K>4 THEN GOTO 190
220 SOUND N(K),8,1
230 IF K<>S(I) THEN GOTO 300
240 NEXT I
250 L=L+1:IF L>10 THEN GOTO 330
260 PRINT "CERTO!"
270 GOTO 120
300 PRINT "NOTA ERRADA NO NIVEL";L
310 PRINT "ERA A TECLA";S(I):BEEP:END
330 PRINT "OUVIDO PERFEITO!"
340 BEEP:END
500 DATA 80,84,87,91
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
950 IF PEEK(285) THEN GOTO 950
960 IF PEEK(285)=0 THEN GOTO 960
970 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Troque os códigos de nota do `DATA` e monte outra escala.
- Acelere o andamento mudando o compasso do `TEMPO`.
- Toque a sequência duas vezes antes de pedir a repetição.

Arquivo: `30-jogos-mc1000a/16-sequencia-sonora.bas`

## 17. Cálculo Relâmpago

Dez contas sorteadas — soma, subtração e multiplicação — com pontos por acerto e bônus para quem emenda acertos seguidos. A subtração nunca pede resultado negativo, para a disputa ser de rapidez, não de sinal.

**Como jogar.** Digite o resultado de cada conta e RETURN. Acerto vale 10 pontos, mais 2 por acerto seguido além do primeiro. Errar zera a sequência, mas mostra a resposta certa.

```basic
10 REM CALCULO RELAMPAGO
20 HOME:NOBEEP:PRINT "CALCULO RELAMPAGO"
30 PRINT "DEZ CONTAS DE CABECA."
40 PRINT "APERTE UMA TECLA..."
50 GOSUB 900
60 S=0:K=0
70 FOR N=1 TO 10
80 O=INT(RND(1)*3)+1
90 A=INT(RND(1)*20)+2
100 B=INT(RND(1)*20)+2
110 IF O=3 THEN B=INT(RND(1)*9)+2
120 IF O=1 THEN R=A+B
130 IF O=2 THEN R=ABS(A-B)
140 IF O=3 THEN R=A*B
150 C$="+"
160 IF O=2 THEN C$="-"
170 IF O=3 THEN C$="X"
180 U=A:V=B
190 IF O=2 AND B>A THEN U=B
200 IF O=2 AND B>A THEN V=A
210 PRINT "CONTA";N;": ";U;" ";C$;" ";V;" = ?"
220 INPUT "RESPOSTA ";G
230 IF G<>R THEN GOTO 290
240 K=K+1
250 S=S+10+(K-1)*2
260 PRINT "CERTO! PONTOS:";S
270 GOTO 320
290 PRINT "ERA";R
300 K=0
320 NEXT N
330 PRINT "FIM! PONTOS:";S
340 IF S>=120 THEN PRINT "CABECA DE CALCULADORA!"
350 IF S>=70 AND S<120 THEN PRINT "MUITO BEM."
360 IF S<70 THEN PRINT "TREINE MAIS UM POUCO."
370 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Some divisão exata: sorteie o quociente e monte a conta ao contrário.
- Aumente os números conforme a sequência de acertos cresce.
- Meça o tempo de cada resposta com um laço de contagem.

Arquivo: `30-jogos-mc1000a/17-calculo-relampago.bas`

## 18. Maior ou Menor

Uma carta virada, um palpite: a próxima vem maior ou menor? Cada acerto alonga a sequência; um erro encerra a partida. Você pode parar a qualquer momento e guardar a sequência como recorde da casa.

**Como jogar.** Digite M para maior, N para menor ou S para parar e ficar com a sequência. Cartas vão de 2 a 14, com 11 valete, 12 dama, 13 rei e 14 ás. Carta igual à anterior não quebra a sequência.

```basic
10 REM MAIOR OU MENOR
20 HOME:NOBEEP:PRINT "MAIOR OU MENOR"
30 PRINT "A PROXIMA CARTA VEM"
40 PRINT "MAIOR OU MENOR?"
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 C=INT(RND(1)*13)+2:S=0
80 PRINT "CARTA ATUAL:";C;" SEQUENCIA:";S
90 INPUT "M MAIOR, N MENOR, S PARA ";A$
100 IF A$="S" THEN GOTO 220
110 IF A$<>"M" AND A$<>"N" THEN GOTO 90
120 D=INT(RND(1)*13)+2
130 PRINT "VEIO A CARTA";D
140 IF D=C THEN GOTO 190
150 IF A$="M" AND D>C THEN GOTO 200
160 IF A$="N" AND D<C THEN GOTO 200
170 PRINT "ERROU. SEQUENCIA FINAL:";S
180 BEEP:END
190 PRINT "IGUAL! SEGUE O JOGO."
195 C=D:GOTO 80
200 S=S+1:C=D
210 GOTO 80
220 PRINT "PAROU COM SEQUENCIA DE";S
230 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Dê pontos dobrados quando a carta atual for 8, a mais incerta.
- Jogue com um baralho que acaba: sem repetir cartas.
- Some fichas e dobre a aposta a cada acerto.

Arquivo: `30-jogos-mc1000a/18-maior-ou-menor.bas`

## 19. Caça ao Tesouro

Um tesouro enterrado numa grade de 10 por 10 e doze escavações para achá-lo. Cada buraco vazio rende uma pista de temperatura conforme a distância até o tesouro, medida em passos.

**Como jogar.** Digite a coluna e a linha onde quer cavar, de 1 a 10, separadas por vírgula. "Pegando fogo" é distância 2 ou menos; "frio", mais de 7. Use as pistas para cercar o ponto certo.

```basic
10 REM CACA AO TESOURO
20 HOME:NOBEEP:PRINT "CACA AO TESOURO"
30 PRINT "UM TESOURO NUMA GRADE"
40 PRINT "10X10. VOCE TEM 12"
50 PRINT "ESCAVACOES."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 X=INT(RND(1)*10)+1
90 Y=INT(RND(1)*10)+1
100 T=12
110 PRINT "ESCAVACOES RESTANTES:";T
120 INPUT "COLUNA E LINHA ";A,B
130 IF A<1 OR A>10 OR B<1 OR B>10 THEN GOTO 120
140 D=ABS(A-X)+ABS(B-Y)
150 IF D=0 THEN GOTO 240
160 IF D<=2 THEN PRINT "PEGANDO FOGO!"
170 IF D>2 AND D<=4 THEN PRINT "QUENTE."
180 IF D>4 AND D<=7 THEN PRINT "MORNO."
190 IF D>7 THEN PRINT "FRIO..."
200 T=T-1
210 IF T<=0 THEN GOTO 270
220 GOTO 110
240 PRINT "TESOURO ENCONTRADO!"
250 PRINT "SOBRARAM";T;"ESCAVACOES."
260 BEEP:END
270 PRINT "O TESOURO FICOU ENTERRADO."
280 PRINT "ESTAVA NA COLUNA";X;"LINHA";Y
290 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Diga também a direção: mais para o norte, sul, leste ou oeste.
- Enterre três tesouros e conte quantos foram achados.
- Reduza as escavações para 8 numa grade de 8 por 8.

Arquivo: `30-jogos-mc1000a/19-caca-ao-tesouro.bas`

## 20. Raquete no GR6

Uma bola quica nas paredes do `GR6` e a sua raquete guarda a parte de baixo da tela. Cada rebatida soma um ponto; deixar a bola passar custa uma das três vidas. Segurar a tecla move a raquete sem parar.

**Como jogar.** Mova a raquete com A (esquerda) e D (direita), segurando a tecla. A espera da linha 330 regula a velocidade da bola: diminua para um jogo mais rápido, aumente para treinar.

```basic
10 REM RAQUETE NO GR6
20 HOME:NOBEEP:PRINT "RAQUETE NO GR6"
30 PRINT "GUARDE A PARTE DE BAIXO"
40 PRINT "COM AS TECLAS A E D."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 S=0:V=3
80 GR6:COLOR=2
90 PLOT 0,0 TO 127,0
100 PLOT 0,0 TO 0,191
110 PLOT 127,0 TO 127,191
120 P=54:X=64:Y=30
130 DX=2:DY=3
140 COLOR=3:PLOT P,185 TO P+20,185
150 K$=""
160 IF PEEK(285) THEN K$=CHR$(PEEK(283))
170 Q=P
180 IF K$="A" THEN P=P-4
190 IF K$="D" THEN P=P+4
200 IF P<1 THEN P=1
210 IF P>106 THEN P=106
220 IF P<>Q THEN COLOR=0
230 IF P<>Q THEN PLOT Q,185 TO Q+20,185
240 IF P<>Q THEN COLOR=3
250 IF P<>Q THEN PLOT P,185 TO P+20,185
260 UNPLOT X,Y TO X+1,Y+1
270 X=X+DX:Y=Y+DY
280 IF X<=2 OR X>=124 THEN DX=-DX
290 IF Y<=2 THEN DY=-DY
300 IF Y>=182 AND X>=P AND X<=P+20 THEN GOSUB 400
310 IF Y>190 THEN GOTO 450
320 COLOR=1:PLOT X,Y TO X+1,Y+1
330 FOR I=1 TO 25:NEXT I
340 GOTO 150
400 DY=-DY:S=S+1:Y=182:RETURN
450 V=V-1
460 TEXT:HOME:PRINT "A BOLA PASSOU!"
470 PRINT "PONTOS:";S;" VIDAS:";V
480 IF V<=0 THEN GOTO 520
490 PRINT "APERTE UMA TECLA..."
500 GOSUB 950
510 GOTO 80
520 PRINT "FIM DE JOGO. PONTOS:";S
530 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
950 IF PEEK(285) THEN GOTO 950
960 IF PEEK(285)=0 THEN GOTO 960
970 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Diminua a espera da linha 300 para uma bola mais rápida.
- Encurte a raquete a cada cinco rebatidas.
- Ponha um bloco no meio da tela para a bola quicar também nele.

Arquivo: `30-jogos-mc1000a/20-raquete-gr6.bas`

## 21. Chuva de Pedras

Pedras caem uma de cada vez e a sua nave, um simples `^`, desliza pela base da tela. Desviar rende ponto; ser atingido encerra a partida. A cada cinco pedras, a chuva aperta.

**Como jogar.** Mova a nave com A e D, segurando a tecla para deslizar. Fique de olho na coluna da pedra que está caindo e saia de baixo dela antes que chegue à base.

```basic
10 REM CHUVA DE PEDRAS
20 HOME:NOBEEP:PRINT "CHUVA DE PEDRAS"
30 PRINT "DESVIE DAS PEDRAS COM"
40 PRINT "AS TECLAS A E D."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 HOME:PRINT "CHUVA DE PEDRAS"
80 X=16:S=0:W=70
90 R=2+INT(RND(1)*29):Y=2
100 PRINT CHR$(27);"=";CHR$(46);CHR$(X+32);"^";
110 PRINT CHR$(27);"=";CHR$(Y+32);CHR$(R+32);"*";
120 FOR I=1 TO W:NEXT I
130 K$=""
140 IF PEEK(285) THEN K$=CHR$(PEEK(283))
150 PRINT CHR$(27);"=";CHR$(Y+32);CHR$(R+32);" ";
160 PRINT CHR$(27);"=";CHR$(46);CHR$(X+32);" ";
170 IF K$="A" THEN X=X-1
180 IF K$="D" THEN X=X+1
190 IF X<1 THEN X=1
200 IF X>31 THEN X=31
210 Y=Y+1
220 IF Y<14 THEN GOTO 100
230 IF R=X THEN GOTO 300
240 S=S+1
250 PRINT CHR$(27);"=";CHR$(33);CHR$(45);"PONTOS:";S;
260 IF S-INT(S/5)*5=0 AND W>25 THEN W=W-8
270 GOTO 90
300 PRINT CHR$(27);"=";CHR$(46);CHR$(X+32);"X";
310 PRINT CHR$(27);"=";CHR$(47);CHR$(33);"A PEDRA ACERTOU! PONTOS:";S;
330 BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Faça cair duas pedras ao mesmo tempo, em colunas diferentes.
- Some um escudo que aguenta uma pedra por partida.
- Acelere mais depressa: diminua a espera a cada três pedras.

Arquivo: `30-jogos-mc1000a/21-chuva-de-pedras.bas`

## 22. Colete as Maçãs

Um cercado, cinco maçãs aparecendo uma de cada vez e sessenta passos para colher todas. O desenho fica parado na tela e só o seu `@` e a maçã `*` se movem, sem redesenhar o cercado inteiro.

**Como jogar.** Mova-se com W, A, S e D, um passo por tecla. Cada maçã colhida faz nascer outra em lugar sorteado. Q abandona a colheita.

```basic
10 REM COLETE AS MACAS
20 HOME:NOBEEP:PRINT "COLETE AS MACAS"
30 PRINT "COLHA 5 MACAS EM 60"
40 PRINT "PASSOS. TECLAS W A S D."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 HOME:PRINT "MACAS:0 PASSOS:60"
80 PRINT "######################"
90 FOR I=1 TO 10
100 PRINT "#                    #"
110 NEXT I
120 PRINT "######################"
130 X=11:Y=7:M=0:T=60
140 GOSUB 500
150 PRINT CHR$(27);"=";CHR$(Y+32);CHR$(X+32);"@";
160 GOSUB 950
170 U=X:V=Y
180 IF A$="W" THEN V=Y-1
190 IF A$="S" THEN V=Y+1
200 IF A$="A" THEN U=X-1
210 IF A$="D" THEN U=X+1
220 IF A$="Q" THEN GOTO 420
230 IF U<2 OR U>21 OR V<2 OR V>11 THEN GOTO 160
240 PRINT CHR$(27);"=";CHR$(Y+32);CHR$(X+32);" ";
250 X=U:Y=V:T=T-1
260 PRINT CHR$(27);"=";CHR$(Y+32);CHR$(X+32);"@";
270 PRINT CHR$(27);"=";CHR$(32);CHR$(33);"MACAS:";M;" PASSOS:";T;"   ";
280 IF X<>A OR Y<>B THEN GOTO 340
290 M=M+1
300 PRINT CHR$(27);"=";CHR$(32);CHR$(33);"MACAS:";M;" PASSOS:";T;"   ";
310 IF M>=5 THEN GOTO 400
320 GOSUB 500
340 IF T<=0 THEN GOTO 440
350 GOTO 160
400 PRINT CHR$(27);"=";CHR$(46);CHR$(33);"COLHEITA COMPLETA!";
410 BEEP:END
420 PRINT CHR$(27);"=";CHR$(46);CHR$(33);"COLHEITA ABANDONADA.";
430 BEEP:END
440 PRINT CHR$(27);"=";CHR$(46);CHR$(33);"ACABARAM OS PASSOS.";
450 BEEP:END
500 A=2+INT(RND(1)*20):B=2+INT(RND(1)*10)
510 IF A=X AND B=Y THEN GOTO 500
520 PRINT CHR$(27);"=";CHR$(B+32);CHR$(A+32);"*";
530 RETURN
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
950 IF PEEK(285) THEN GOTO 950
960 IF PEEK(285)=0 THEN GOTO 960
970 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Ponha pedras fixas dentro do cercado para desviar.
- Diminua os passos para 40 e veja se ainda dá tempo.
- Maçãs douradas valem por duas e somem depressa.

Arquivo: `30-jogos-mc1000a/22-colete-as-macas.bas`

## 23. Pintor de Círculos

Um pincel que pisca no `GR6`, três cores em duas paletas e um carimbo de círculo de raio ajustável. Não há placar: o jogo é encher a tela de anéis e descobrir o que a troca de paleta faz com o desenho pronto.

**Como jogar.** Mova o pincel com W, A, S e D segurando a tecla. Espaço carimba um círculo, Z e X diminuem e aumentam o raio, 1, 2 e 3 trocam a cor, P troca a paleta inteira, C limpa a tela e Q encerra. O pincel pisca no ponto onde está e apaga esse ponto ao piscar; carimbe ao lado do desenho pronto, não sobre ele.

```basic
10 REM PINTOR DE CIRCULOS
20 HOME:NOBEEP:PRINT "PINTOR DE CIRCULOS"
30 PRINT "W A S D MOVE O PINCEL."
40 PRINT "ESPACO CARIMBA CIRCULO."
50 PRINT "Z/X RAIO, 1/2/3 COR,"
60 PRINT "P PALETA, C LIMPA, Q SAI."
70 PRINT "APERTE UMA TECLA..."
80 GOSUB 900
90 GR6:X=64:Y=96:R=14:C=3:P=1
100 GOSUB 700
110 GOSUB 700:PLOT X,Y
120 FOR I=1 TO 60:NEXT I
130 UNPLOT X,Y
140 K$=""
150 IF PEEK(285) THEN K$=CHR$(PEEK(283))
160 IF K$="W" THEN Y=Y-3
170 IF K$="S" THEN Y=Y+3
180 IF K$="A" THEN X=X-3
190 IF K$="D" THEN X=X+3
200 IF X<3 THEN X=3
210 IF X>124 THEN X=124
220 IF Y<3 THEN Y=3
230 IF Y>188 THEN Y=188
240 IF K$=" " THEN GOSUB 700
250 IF K$=" " THEN CIRCLE X,Y,R
260 IF K$="Z" AND R>3 THEN R=R-2
270 IF K$="X" AND R<60 THEN R=R+2
280 IF K$="1" THEN C=1
290 IF K$="2" THEN C=2
300 IF K$="3" THEN C=3
310 IF K$="P" THEN P=3-P
315 IF K$="P" THEN GOSUB 700
320 IF K$="C" THEN GR6
330 IF K$="Q" THEN GOTO 400
340 GOTO 110
400 TEXT:HOME:PRINT "QUADRO TERMINADO."
410 BEEP:END
700 IF P=1 AND C=1 THEN COLOR=1
710 IF P=1 AND C=2 THEN COLOR=2
720 IF P=1 AND C=3 THEN COLOR=3
730 IF P=2 AND C=1 THEN COLOR2=1
740 IF P=2 AND C=2 THEN COLOR2=2
750 IF P=2 AND C=3 THEN COLOR2=3
760 RETURN
900 IF PEEK(285) THEN GOTO 900
910 IF PEEK(285)=0 THEN GOTO 910
920 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Carimbe também quadrados com a tecla B, usando `PLOT` em quatro lados.
- Faça o raio crescer sozinho enquanto o espaço estiver apertado.
- Guarde o desenho desenhando moldura e assinatura com `PLOT`.

Arquivo: `30-jogos-mc1000a/23-pintor-de-circulos.bas`

## 24. Corrida de Cavalos

Quatro cavalos de um caractere, cem fichas e uma aposta por corrida. A cada giro, um cavalo sorteado avança uma casa, e a pista se redesenha no lugar, sem rolar a tela.

**Como jogar.** Escolha o cavalo de 1 a 4 e a aposta (0 para sair). Se o seu cavalo vencer, o lucro é o triplo da aposta. As corridas se repetem até você sair ou ficar sem fichas.

```basic
10 REM CORRIDA DE CAVALOS
20 DIM H(4)
30 HOME:NOBEEP:PRINT "CORRIDA DE CAVALOS"
40 PRINT "APOSTE NUM CAVALO DE 1 A 4."
50 PRINT "VITORIA LUCRA O TRIPLO."
60 PRINT "APERTE UMA TECLA..."
70 GOSUB 900
80 F=100
90 PRINT "FICHAS:";F
100 INPUT "CAVALO (0 SAI) ";C
110 IF C=0 THEN GOTO 390
120 IF C<1 OR C>4 THEN GOTO 100
130 INPUT "APOSTA ";B
140 IF B<=0 OR B>F THEN GOTO 130
150 FOR I=1 TO 4:H(I)=1:NEXT I
160 HOME:PRINT "CORRIDA! SEU CAVALO:";C
170 FOR I=1 TO 4
180 PRINT CHR$(27);"=";CHR$(I+34);CHR$(33);I;":";SPC(H(I));">";
190 NEXT I
200 N=INT(RND(1)*4)+1
210 H(N)=H(N)+1
220 FOR I=1 TO 4
230 PRINT CHR$(27);"=";CHR$(I+34);CHR$(33);I;":";SPC(H(I));">  ";
240 NEXT I
250 FOR I=1 TO 120:NEXT I
260 IF H(N)<24 THEN GOTO 200
270 PRINT CHR$(27);"=";CHR$(42);CHR$(33);"VENCEU O CAVALO";N;"!";
280 IF N=C THEN F=F+B*3
290 IF N=C THEN PRINT CHR$(27);"=";CHR$(43);CHR$(33);"LUCRO DE";B*3;"FICHAS.";
300 IF N<>C THEN F=F-B
310 IF N<>C THEN PRINT CHR$(27);"=";CHR$(43);CHR$(33);"PERDEU A APOSTA.";
320 IF F<=0 THEN GOTO 370
330 PRINT CHR$(27);"=";CHR$(44);CHR$(33);"APERTE UMA TECLA...";
340 GOSUB 950
350 HOME:GOTO 90
370 PRINT CHR$(27);"=";CHR$(44);CHR$(33);"FICOU SEM FICHAS.";
380 BEEP:END
390 PRINT "SAIU COM";F;"FICHAS.":BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
950 IF PEEK(285) THEN GOTO 950
960 IF PEEK(285)=0 THEN GOTO 960
970 A$=CHR$(PEEK(283)):RETURN
```

**Variações.**

- Dê vantagem inicial ao cavalo mais fraco e pague menos por ele.
- Corridas em pista mais longa, até a coluna 30.
- Um cavalo tropeça de vez em quando e fica um giro parado.

Arquivo: `30-jogos-mc1000a/24-corrida-de-cavalos.bas`

## 25. Ordene os Números

Cinco números fora de ordem e uma única operação: trocar dois de lugar. Ordene a fileira do menor para o maior no menor número de trocas que conseguir — três trocas bem pensadas costumam bastar.

**Como jogar.** Digite as duas posições que quer trocar, de 1 a 5, separadas por vírgula. O programa mostra a fileira depois de cada troca e conta os movimentos. Digite 0 e 0 para desistir.

```basic
10 REM ORDENE OS NUMEROS
20 DIM A(5)
30 HOME:NOBEEP:PRINT "ORDENE OS NUMEROS"
40 PRINT "TROQUE DOIS NUMEROS DE"
50 PRINT "LUGAR ATE A FILEIRA FICAR"
60 PRINT "DO MENOR PARA O MAIOR."
70 PRINT "APERTE UMA TECLA..."
80 GOSUB 900
90 FOR I=1 TO 5
100 A(I)=INT(RND(1)*20)+1
110 K=0
120 IF I>1 THEN GOSUB 400
150 IF K=1 THEN GOTO 100
160 NEXT I
170 M=0
180 PRINT "POSICOES: 1  2  3  4  5"
190 PRINT "NUMEROS: ";
200 FOR I=1 TO 5:PRINT A(I);:NEXT I
210 PRINT
220 K=1
230 FOR I=1 TO 4
240 IF A(I)>A(I+1) THEN K=0
250 NEXT I
260 IF K=1 AND M=0 THEN GOTO 90
265 IF K=1 THEN GOTO 340
270 INPUT "TROCAR POSICOES ";P,Q
280 IF P=0 AND Q=0 THEN GOTO 380
290 IF P<1 OR P>5 OR Q<1 OR Q>5 THEN GOTO 270
300 T=A(P):A(P)=A(Q):A(Q)=T
310 M=M+1
320 GOTO 180
340 PRINT "FILEIRA ORDENADA EM";M;"TROCAS!"
350 IF M<=3 THEN PRINT "MAO DE CIRURGIAO!"
360 BEEP:END
380 PRINT "FICOU PARA OUTRO DIA."
390 BEEP:END
400 FOR J=1 TO I-1
410 IF A(I)=A(J) THEN K=1
420 NEXT J
430 RETURN
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Jogue com sete números de 1 a 30.
- Ordene do maior para o menor.
- Some um limite de trocas e uma nota no fim.

Arquivo: `30-jogos-mc1000a/25-ordene-os-numeros.bas`

## 26. Torre de Hanói

Três discos em três pinos: passe a torre inteira do pino 1 para o pino 3, um disco por vez, sem nunca pôr um disco maior sobre um menor. Sete movimentos é o mínimo — o programa conta os seus.

**Como jogar.** Digite o pino de origem e o de destino, separados por vírgula. O programa move o disco do topo da origem, se a jogada for permitida, e mostra os pinos com os discos de baixo para cima.

```basic
10 REM TORRE DE HANOI
20 DIM P(3)
30 HOME:NOBEEP:PRINT "TORRE DE HANOI"
40 PRINT "PASSE OS 3 DISCOS DO PINO"
50 PRINT "1 PARA O PINO 3, SEM POR"
60 PRINT "DISCO MAIOR SOBRE MENOR."
70 P(1)=1:P(2)=1:P(3)=1:M=0
80 FOR G=1 TO 3
90 PRINT "PINO";G;":";
100 FOR D=3 TO 1 STEP -1
110 IF P(D)=G THEN PRINT D;
120 NEXT D
130 PRINT
140 NEXT G
150 IF P(1)=3 AND P(2)=3 AND P(3)=3 THEN GOTO 330
160 INPUT "DE QUE PINO PARA QUE PINO ";A,B
170 IF A<1 OR A>3 OR B<1 OR B>3 OR A=B THEN GOTO 160
180 D=0
190 FOR I=1 TO 3
200 IF P(I)=A AND D=0 THEN D=I
210 NEXT I
220 IF D=0 THEN GOTO 300
230 K=1
240 FOR I=1 TO D-1
250 IF P(I)=B THEN K=0
260 NEXT I
270 IF K=0 THEN GOTO 300
280 P(D)=B:M=M+1
290 GOTO 80
300 PRINT "JOGADA NAO PERMITIDA."
310 GOTO 80
330 PRINT "TORRE PRONTA EM";M;"MOVIMENTOS!"
340 IF M=7 THEN PRINT "O MINIMO POSSIVEL!"
350 BEEP:END
```

**Variações.**

- Jogue com quatro discos: o mínimo sobe para quinze movimentos.
- Conte também as jogadas recusadas.
- Resolva sozinho com uma sub-rotina recursiva e veja a sequência.

Arquivo: `30-jogos-mc1000a/26-torre-de-hanoi.bas`

## 27. Jogo da Velha

O tabuleiro de nove casas contra um computador que joga com método: primeiro tenta vencer, depois bloqueia a sua vitória, depois ocupa o centro. Ganhar dele pede uma armadilha de duas ameaças ao mesmo tempo.

**Como jogar.** Digite o número da casa, de 1 a 9, contando da esquerda para a direita, de cima para baixo. Você é o X e começa a partida.

```basic
10 REM JOGO DA VELHA
20 DIM B(9)
30 HOME:NOBEEP:PRINT "JOGO DA VELHA"
40 PRINT "VOCE E O X. CASAS DE 1 A 9,"
50 PRINT "DA ESQUERDA P/ DIREITA. TECLA...":GOSUB 950
60 FOR I=1 TO 9:B(I)=0:NEXT I
70 GOSUB 700
80 INPUT "SUA CASA ";P
90 IF P<1 OR P>9 THEN GOTO 80
100 IF B(P)<>0 THEN GOTO 80
110 B(P)=1:GOSUB 820
120 IF W=1 THEN GOTO 400
130 GOSUB 650:IF F=1 THEN GOTO 440
140 GOSUB 500
160 B(P)=2:GOSUB 700:GOSUB 820
170 IF W=2 THEN GOTO 420
180 GOSUB 650:IF F=1 THEN GOTO 440
190 GOTO 80
400 GOSUB 700:PRINT "VOCE VENCEU!":BEEP:END
420 PRINT "O COMPUTADOR VENCEU.":BEEP:END
440 GOSUB 700:PRINT "EMPATE.":BEEP:END
500 FOR I=1 TO 9
510 IF B(I)<>0 THEN GOTO 540
520 B(I)=2:GOSUB 820:B(I)=0:P=I
530 IF W=2 THEN RETURN
540 NEXT I
550 FOR I=1 TO 9
560 IF B(I)<>0 THEN GOTO 590
570 B(I)=1:GOSUB 820:B(I)=0:P=I
580 IF W=1 THEN RETURN
590 NEXT I
600 P=5:IF B(5)=0 THEN RETURN
610 P=INT(RND(1)*9)+1
620 IF B(P)<>0 THEN GOTO 610
630 RETURN
650 F=1
660 FOR I=1 TO 9
670 IF B(I)=0 THEN F=0
680 NEXT I
690 RETURN
700 HOME:PRINT "JOGO DA VELHA"
710 FOR R=0 TO 2
720 FOR C=1 TO 3
730 P=R*3+C:A$=STR$(P)+" "
740 IF B(P)=1 THEN A$=" X "
750 IF B(P)=2 THEN A$=" O "
760 PRINT A$;
770 NEXT C:PRINT:NEXT R
780 RETURN
820 W=0:RESTORE 900
830 FOR U=1 TO 8
840 READ V,Z,Q
850 IF B(V)<>0 AND B(V)=B(Z) AND B(Z)=B(Q) THEN W=B(V)
860 NEXT U
870 RETURN
900 DATA 1,2,3,4,5,6,7,8,9,1,4,7
910 DATA 2,5,8,3,6,9,1,5,9,3,5,7
950 Z=0
960 Z=Z+1:IF PEEK(285)=0 THEN GOTO 960
970 X=RND(-Z):RETURN
```

**Variações.**

- Deixe o computador começar e sinta a diferença.
- Some um placar de várias partidas seguidas.
- Ensine o computador a ocupar os cantos antes das laterais.

Arquivo: `30-jogos-mc1000a/27-jogo-da-velha.bas`

## 28. Aposta na Cor

Um disco grande acende no `GR6` numa de três cores, e a sua aposta é dizer qual. A troca de paleta no fim faz o disco mudar de tom sem redesenhar nada — o truque favorito da ROM A.

**Como jogar.** Escolha a cor (1 amarelo, 2 azul, 3 vermelho) e a aposta; 0 na aposta sai do jogo. Acerto lucra o dobro do apostado. Começa com cem fichas.

```basic
10 REM APOSTA NA COR
20 HOME:NOBEEP:PRINT "APOSTA NA COR"
30 PRINT "1 AMARELO 2 AZUL 3 VERMELHO"
40 PRINT "ACERTO LUCRA O DOBRO."
50 PRINT "APERTE UMA TECLA..."
60 GOSUB 900
70 F=100
80 PRINT "FICHAS:";F
90 INPUT "COR (0 SAI) ";C
100 IF C=0 THEN GOTO 350
110 IF C<1 OR C>3 THEN GOTO 90
120 INPUT "APOSTA ";B
130 IF B<=0 OR B>F THEN GOTO 120
140 R=INT(RND(1)*3)+1
150 GR6
160 IF R=1 THEN COLOR=1
170 IF R=2 THEN COLOR=2
180 IF R=3 THEN COLOR=3
190 FOR I=10 TO 46 STEP 6:CIRCLE 64,96,I:NEXT I
200 FOR I=1 TO 700:NEXT I
210 IF R=1 THEN COLOR2=1
220 IF R=2 THEN COLOR2=2
230 IF R=3 THEN COLOR2=3
240 FOR I=1 TO 700:NEXT I
250 TEXT:HOME
260 PRINT "SAIU A COR";R
270 IF R<>C THEN GOTO 310
280 F=F+B*2
290 PRINT "ACERTOU! LUCRO DE";B*2
300 GOTO 80
310 F=F-B
320 PRINT "NAO FOI DESSA VEZ."
330 IF F>0 THEN GOTO 80
340 PRINT "FICOU SEM FICHAS.":BEEP:END
350 PRINT "SAIU COM";F;"FICHAS.":BEEP:END
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Aposte também no tamanho do disco: pequeno, médio ou grande.
- Dois discos seguidos: acerte as duas cores para lucrar mais.
- Use a segunda paleta nas cores da aposta: ciano, magenta e laranja.

Arquivo: `30-jogos-mc1000a/28-aposta-na-cor.bas`

## 29. Quiz do Mapa

Cinco perguntas sorteadas de uma lista de oito, sobre capitais, rios, planetas e o próprio computador. As respostas são curtas, em maiúsculas e sem acento, como a tela de texto gosta.

**Como jogar.** Leia a pergunta e digite a resposta. O programa mostra a resposta certa quando você erra e soma os acertos no fim. Troque as perguntas nas linhas de `DATA` para montar o seu quiz.

```basic
10 REM QUIZ DO MAPA
20 DIM Q$(8),A$(8),U(8)
30 FOR I=1 TO 8:READ Q$(I),A$(I):NEXT I
40 HOME:NOBEEP:PRINT "QUIZ DO MAPA"
50 PRINT "CINCO PERGUNTAS, RESPOSTAS"
60 PRINT "CURTAS EM MAIUSCULAS."
70 PRINT "APERTE UMA TECLA..."
80 GOSUB 900
90 FOR I=1 TO 8:U(I)=0:NEXT I
100 S=0
110 FOR N=1 TO 5
120 P=INT(RND(1)*8)+1
130 IF U(P)=1 THEN GOTO 120
140 U(P)=1
150 PRINT "PERGUNTA";N;": ";Q$(P)
160 INPUT "RESPOSTA ";G$
170 IF G$=A$(P) THEN GOTO 200
180 PRINT "ERA ";A$(P)
190 GOTO 220
200 PRINT "CERTO!"
210 S=S+1
220 NEXT N
230 PRINT "ACERTOS:";S;"DE 5"
240 IF S=5 THEN PRINT "GABARITOU O QUIZ!"
250 IF S>=3 AND S<5 THEN PRINT "MUITO BEM."
260 IF S<3 THEN PRINT "O MAPA PEDE REVISAO."
270 BEEP:END
500 DATA "CAPITAL DO ESPIRITO SANTO?","VITORIA"
510 DATA "MAIOR RIO DO BRASIL?","AMAZONAS"
520 DATA "PLANETA VERMELHO?","MARTE"
530 DATA "CAPITAL DA FRANCA?","PARIS"
540 DATA "OCEANO DO LITORAL DO BRASIL?","ATLANTICO"
550 DATA "MAIOR PLANETA DO SISTEMA SOLAR?","JUPITER"
560 DATA "CAPITAL DO JAPAO?","TOQUIO"
570 DATA "QUANTAS CORES TEM O GR6?","4"
900 Z=0
910 Z=Z+1:IF PEEK(285)=0 THEN GOTO 910
920 X=RND(-Z):RETURN
```

**Variações.**

- Escreva perguntas sobre a sua cidade e jogue com a família.
- Dê três alternativas por pergunta e peça só o número.
- Some pontos extras para quem responder sem errar nenhuma.

Arquivo: `30-jogos-mc1000a/29-quiz-do-mapa.bas`

## 30. Fuga do Castelo

Você acorda numa cela, com um corredor, uma cozinha, um salão com guarda dormindo e uma porta trancada. A aventura é curta e se resolve com atenção: cada sala oferece escolhas numeradas, e nem toda pressa ajuda.

**Como jogar.** Digite o número da escolha em cada sala. Pegue o que for útil pelo caminho, não acorde o guarda e só tente a porta quando tiver como abri-la.

```basic
10 REM FUGA DO CASTELO
20 HOME:NOBEEP:PRINT "FUGA DO CASTELO"
30 PRINT "VOCE ACORDA NUMA CELA."
40 PRINT "SAIA DO CASTELO SEM"
50 PRINT "ACORDAR O GUARDA."
60 H=0:S=1
70 ON S GOTO 100,200,300,400,500
80 GOTO 70
100 PRINT "A CELA: PORTA ABERTA PARA"
110 PRINT "O CORREDOR."
120 PRINT "1 SAIR  2 GRITAR POR AJUDA"
130 INPUT "ESCOLHA ";C
140 IF C=1 THEN S=2
150 IF C=2 THEN GOTO 600
160 GOTO 70
200 PRINT "O CORREDOR: COZINHA DE UM"
210 PRINT "LADO, SALAO DO OUTRO."
220 PRINT "1 COZINHA  2 SALAO  3 CELA"
230 INPUT "ESCOLHA ";C
240 IF C=1 THEN S=3
250 IF C=2 THEN S=4
260 IF C=3 THEN S=1
270 GOTO 70
300 PRINT "A COZINHA: SOBRE A MESA,"
310 PRINT "UMA CHAVE DE FERRO."
320 PRINT "1 PEGAR A CHAVE  2 VOLTAR"
330 INPUT "ESCOLHA ";C
340 IF C=1 THEN H=1
350 IF C=1 THEN PRINT "CHAVE NO BOLSO."
360 S=2
370 GOTO 70
400 PRINT "O SALAO: O GUARDA DORME"
410 PRINT "NA CADEIRA. A PORTA FICA"
420 PRINT "DO OUTRO LADO."
430 PRINT "1 ANDAR DEVAGAR  2 CORRER"
440 PRINT "3 VOLTAR AO CORREDOR"
450 INPUT "ESCOLHA ";C
460 IF C=1 THEN S=5
470 IF C=2 THEN GOTO 620
480 IF C=3 THEN S=2
490 GOTO 70
500 PRINT "A PORTA DO CASTELO,"
510 PRINT "TRANCADA A CHAVE."
520 IF H=0 THEN PRINT "SEM CHAVE, NAO ABRE."
530 IF H=0 THEN S=4
540 IF H=0 THEN GOTO 70
550 PRINT "A CHAVE GIRA. VOCE ESTA"
560 PRINT "LIVRE, SOB AS ESTRELAS!"
570 BEEP:END
600 PRINT "O GUARDA ACORDA E TRANCA"
610 PRINT "A CELA. FIM DA FUGA."
615 BEEP:END
620 PRINT "O BARULHO ACORDA O GUARDA."
630 PRINT "DE VOLTA PARA A CELA."
640 BEEP:END
```

**Variações.**

- Some uma sala nova, como a torre, com um atalho arriscado.
- Ponha um cachorro no corredor que late se você correr.
- Esconda uma segunda chave e uma porta falsa.

Arquivo: `30-jogos-mc1000a/30-fuga-do-castelo.bas`

## Apêndice — comandos e truques usados nos jogos

| Recurso | Onde aparece | Para quê |
|---|---|---|
| `PEEK(285)` e `PEEK(283)` | reflexo, ação, labirinto | ler a tecla sem travar o programa |
| `RND` com semente negativa | quase todos | sortear diferente a cada partida |
| `GR6`, `COLOR=`, `COLOR2=` | Alvo Circular, Memória de Cores, Raquete, Pintor, Aposta na Cor | gráfico 128×192 em quatro cores e duas paletas |
| `CIRCLE X,Y,R` | Alvo Circular, Memória de Cores, Pintor, Aposta na Cor | círculos de raio 0 a 127, recortados nas bordas |
| `PLOT` e `UNPLOT` | Raquete, Pintor | desenhar e apagar pontos e linhas |
| `BEEP` e `NOBEEP` | todos | bip de tecla desligado durante o jogo |
| `INVERSE` e `NORMAL` | Reflexo do Farol | aviso em vídeo invertido |
| `CHR$(27);"="` | Tiro ao Alvo, corridas, Chuva de Pedras, Colete as Maçãs | posicionar o cursor e redesenhar só o que mudou |
| `READ` e `DATA` | labirinto, palavras, quiz, velha | guardar mapa, palavras e perguntas dentro do programa |
| `LEFT$`, `MID$`, `RIGHT$`, `LEN` | cofre, forca, palavra embaralhada | montar e desmontar textos |
| `SOUND` e `TEMPO` | Sequência Sonora | as quatro notas do jogo de ouvido |
| `DEF FN` | Alvo Circular | uma função própria para medir o erro |
| `ON ... GOTO` | Fuga do Castelo | escolher a sala pelo número do estado |

Três ideias para continuar depois do trigésimo jogo: junte dois jogos num só programa com um menu de escolha; troque os `DATA` de palavras e perguntas pelos temas da sua casa; e pegue um jogo de ação e regule as esperas até ele ficar do seu jeito, anotando os números que funcionaram. Programa de BASIC bom é o que o dono consegue abrir, entender e mudar — estes trinta foram escritos para isso.

## Nota de conferência

Cada listagem desta obra foi conferida por tokenização: o texto de cada jogo foi convertido para a forma tokenizada do BASIC da ROM A e convertido de volta, e as duas formas tokenizadas conferem byte a byte. Também foram verificados os alvos de todos os desvios, o equilíbrio dos laços `FOR`/`NEXT` e a ausência de recursos que dependam de bloco carregado de fita: cada jogo roda só com a ROM A e a própria listagem.
