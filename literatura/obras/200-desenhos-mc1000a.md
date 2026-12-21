# 200 Desenhos para o MC-1000A

Preparado por Marcelo Coelho Silva

## Apresentação

Duzentos desenhos gerados por programas curtos em BASIC, escritos para o
CCE MC-1000 com a ROM A (MC-1000A) e a memória de 16 KiB da máquina sem
expansão. Cada desenho é uma listagem completa e independente: digite,
rode e veja a tela se encher — sem nenhum bloco carregado de fita, só a
ROM A e o programa. O modo de trabalho é o `GR6`, gráfico colorido de
128 por 192 pontos em quatro cores, com o `CIRCLE` desenhando círculos
de raio até 127 e o `COLOR2` trocando a paleta da tela inteira num
instante; quando o desenho pede largura, entra o `HGR2`, alta resolução
de 256 por 192 em preto e verde.

Os desenhos estão agrupados em dez capítulos de vinte: linhas e grades,
círculos e anéis, espirais e curvas, polígonos e estrelas, simetrias e
caleidoscópios, paisagens, objetos, letras grandes, fractais e, por
fim, desenhos que se mexem. Cada um traz uma explicação curta da ideia,
a listagem numerada e uma sugestão de variação — mudar um número,
trocar uma frequência, inverter um sinal. É assim que se aprende
gráfico em BASIC: primeiro o desenho aparece, depois se entende a
equação que o fez, depois se mexe nela.

## Como usar este livro

- Antes de digitar um desenho, dê `NEW` para apagar o programa anterior.
  Digite cada linha com o seu número, confira e aperte RETURN. Para
  desenhar, `RUN`. Para parar no meio, CTRL+C.
- Para guardar um desenho em fita, use `SAVE` com um nome de até cinco
  caracteres, por exemplo `SAVE ROSA`; para carregá-lo depois,
  `LOAD ROSA`.
- A tela de texto tem 32 colunas por 16 linhas e só mostra letras
  maiúsculas. Por isso as listagens não usam acentos: o `REM` de cada
  programa traz o nome do desenho sem acento, e o texto do livro traz o
  nome completo.
- Nome de variável tem no máximo dois caracteres que contam, e não pode
  começar com palavra do BASIC. Nas listagens, os nomes são curtos de
  propósito: `CX`, `CY`, `GX`, `GY`.
- Não existe abreviação de comando neste BASIC: `PRINT` se digita
  inteiro. Também não há `ELSE` nem `INKEY$`. A tecla se lê com
  `PEEK(285)`, diferente de zero enquanto há uma tecla apertada, e
  `PEEK(283)`, que guarda o código da última tecla. É com `PEEK(285)`
  que os desenhos esperam: os parados ficam na tela até você apertar
  uma tecla; os animados do capítulo 10 rodam até o aperto.
- `NOBEEP` no começo de cada desenho desliga o bip de tecla; `BEEP` no
  fim religa.
- No `GR6`, a cor se escolhe com sinal de igual: `COLOR=3` é vermelho
  na primeira paleta e `COLOR2=3` é laranja na segunda. As cores são:
  na paleta 1, verde, amarelo, azul e vermelho; na paleta 2, bege,
  ciano, magenta e laranja, sempre nos índices 0, 1, 2 e 3. O que fica
  guardado na memória de vídeo é só o índice: trocar de paleta recolore
  a tela inteira na hora, sem redesenhar um ponto — os desenhos 100 e
  200 vivem disso. Apagar um traço é desenhá-lo de novo com a cor de
  índice 0, a do fundo.
- Coordenadas: no `GR6`, x de 0 a 127 e y de 0 a 191; no `HGR2`, x de 0
  a 255 e y de 0 a 191. A origem é o canto superior esquerdo e o y
  cresce para baixo. Coordenada fora da faixa dá erro, por isso as
  curvas que podem passar da borda conferem x e y antes de plotar; já
  o `CIRCLE` recorta sozinho a parte que passar da tela.
- Entrar num modo gráfico limpa a tela: desenhe depois de entrar, não
  antes. Em modo gráfico não se imprime texto legível; os desenhos
  voltam com `TEXT` ao terminar.
- Vários desenhos sorteiam posições com `RND` de semente fixa (argumento
  negativo): a chuva, as estrelas e os caleidoscópios saem iguais a
  cada execução, como uma figura impressa. Trocar a semente troca a
  figura, e as variações de cada desenho dizem onde mexer.
- Cada listagem também acompanha a obra em arquivo de texto puro, na
  pasta `200-desenhos-mc1000a/`, com o nome indicado no fim de cada
  desenho, para carregar ou converter sem digitar.

## Os duzentos desenhos

**Capítulo 1 — Linhas e grades**

1. Leque do canto
2. Cortina cruzada
3. Grade que entorta
4. Perspectiva do corredor
5. Telhado de palha
6. Escada para o céu
7. Mapa de ruas
8. Teia de aranha
9. Arcos da ponte
10. Chuva de traços
11. Grade de pontos
12. Zigue-zague duplo
13. Moldura trançada
14. Horizonte em faixas
15. Feixes cruzados
16. Tabuleiro torto
17. Linhas do caderno
18. Vento nas palmeiras
19. Cerca de ripas
20. Diagonais do vitral

**Capítulo 2 — Círculos e anéis**

221. Alvo de festa
222. Bolhas subindo
223. Flor de círculos
224. Eclipse
225. Olho que observa
226. Anéis do lago
227. Relógio de parede
228. Rodas da bicicleta
229. Planeta com anel
230. Botões da camisa
231. Círculos que se abraçam
232. Lua cheia e crateras
233. Engrenagem
234. Guarda-chuva de círculos
235. Espiral de anéis
236. Selo postal
237. Tampa de panela
238. Óculos de leitura
239. Bola de bilhar
240. Corneta de círculos

**Capítulo 3 — Espirais e curvas**

441. Espiral de Arquimedes
442. Espiral quadrada
443. Rosa de três pétalas
444. Rosa de oito pétalas
445. Figura de Lissajous 3:2
446. Figura de Lissajous 5:4
447. Coração paramétrico
448. Epitrocoide da engrenagem
449. Hipotrocoide do espirógrafo
450. Cardioide
451. Lemniscata
452. Espiral logarítmica
453. Ondas que se encontram
454. Cicloide da roda
455. Borboleta matemática
456. Estrela de fios
457. Envelope de parábolas
458. Espiral de Fermat
459. Três espirais entrelaçadas
460. Grade polar

**Capítulo 4 — Polígonos e estrelas**

661. Triângulo dentro do triângulo
662. Quadrados que giram
663. Pentágono e pentagrama
664. Estrela de sete pontas
665. Estrela de nove pontas
666. Octógono da placa de pare
667. Favo de mel
668. Estrela de Natal
669. Losangos em fileira
670. Cubo em perspectiva
671. Pirâmide de degraus
672. Seta que aponta
673. Coração de polígono
674. Bandeira triangular de festa
675. Torre de triângulos
676. Engrenagem de polígono
677. Sol de triângulos
678. Mosaico de triângulos
679. Estrela cadente poligonal
680. Polígono que encolhe girando

**Capítulo 5 — Simetrias e caleidoscópios**

881. Caleidoscópio de pontos
882. Espelho de curvas
883. Renda de círculos espelhados
884. Mandala de pétalas
885. Floco de neve
886. Simetria de borboleta
887. Tapete de simetria quádrupla
888. Flor de simetria radial
889. Grade de espelhos
890. Coração espelhado
891. Estrela de simetria oito
892. Caleidoscópio de retas
893. Mandala de anéis e pontos
894. Simetria de translação
895. Espelho diagonal
896. Rosácea de catedral
897. Padrão de escamas simétrico
898. Borboleta de Lissajous
899. Simetria do X e do O
900. Caleidoscópio animado de paleta

**Capítulo 6 — Paisagens**

1101. Sol nascendo no mar
1102. Montanhas em camadas
1103. Campo de girassóis
1104. Noite estrelada
1105. Rio entre margens
1106. Deserto e dunas
1107. Floresta de pinheiros
1108. Praia com guarda-sol
1109. Cidade ao entardecer
1110. Vale com cachoeira
1111. Estrada na planície
1112. Ilha com palmeira
1113. Montanha nevada
1114. Lago espelhado
1115. Campo arado
1116. Farol na costa
1117. Vila de casinhas
1118. Aurora boreal
1119. Ponte sobre o rio
1120. Jardim de tulipas

**Capítulo 7 — Objetos**

1321. Casa com jardim
1322. Barco a vela
1323. Foguete
1324. Luminária de mesa
1325. Guarda-chuva aberto
1326. Peixe
1327. Pássaro no galho
1328. Carro
1329. Trem
1330. Castelo
1331. Pipa de papel
1332. Balão de ar quente
1333. Farol de mesa antigo
1334. Ponte de arco
1335. Moinho de vento
1336. Árvore frondosa
1337. Vaso de flores
1338. Chave antiga
1339. Relógio de bolso
1340. Televisão antiga

**Capítulo 8 — Letras e números grandes**

1541. Letra A em blocos cheios
1542. Letra B em círculos
1543. Letra C em contorno
1544. Letra D em pontos grandes
1545. Letra E em listras
1546. Letra F em blocos cheios
1547. Letra G em círculos
1548. Letra H em contorno
1549. Letra I em pontos grandes
1550. Letra J em listras
1551. Letra K em blocos cheios
1552. Letra L em círculos
1553. Letra M em contorno
1554. Letra N em pontos grandes
1555. Letra O em listras
1556. Letra P em blocos cheios
1557. Letra Q em círculos
1558. Letra R em contorno
1559. Letra S em pontos grandes
1560. Letra T em listras

**Capítulo 9 — Fractais e repetições**

1761. Triângulo de Sierpinski pelo AND
1762. Tapete de Sierpinski
1763. Jogo do caos
1764. Árvore que se bifurca
1765. Samambaia de Barnsley
1766. Conjunto de Mandelbrot
1767. Conjunto de Julia
1768. Curva C de Lévy
1769. Floco de Koch
1770. Autômato da regra 30
1771. Espiral de quadrados de Fibonacci
1772. Círculos dentro de círculos
1773. Montanha fractal do ponto médio
1774. Relâmpago fractal
1775. Bifurcação logística
1776. Poeira de Cantor
1777. Árvore de Pitágoras
1778. Espiral de Teodoro
1779. Grade de Ulam
1780. Fractal de Newton

**Capítulo 10 — Céu, mar e movimento**

1981. Bola quicando
1982. Onda do mar animada
1983. Chuva caindo
1984. Neve descendo
1985. Fogos de artifício
1986. Pêndulo
1987. Órbita com lua
1988. Bandeira tremulando
1989. Coração pulsando
1990. Espiral girando
1991. Estrelas cadentes
1992. Relógio andando
1993. Peixe nadando
1994. Sol e lua trocando
1995. Cata-vento
1996. Onda de pontos
1997. Túnel de anéis
1998. Letreiro de luzes
1999. Barco no balanço
2000. Paleta que pisca

## Capítulo 1 — Linhas e grades

### 1. Leque do canto

Retas que partem do canto superior esquerdo e pousam, espaçadas, na base e na lateral direita. O espaçamento igual nos dois lados cria a ilusão de curvas onde só há retas.

```basic
10 REM LEQUE DO CANTO
20 NOBEEP
30 GR6:COLOR=3
40 FOR I=0 TO 127 STEP 8
50 PLOT 0,0 TO I,191
60 NEXT I
70 FOR I=0 TO 191 STEP 12
80 PLOT 0,0 TO 127,I
90 NEXT I
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Troque os passos 8 e 12 por 4 e 6 para um leque mais fechado.

Arquivo: `200-desenhos-mc1000a/001-leque-do-canto.bas`

### 2. Cortina cruzada

Duas famílias de diagonais paralelas, uma descendo e outra subindo, tecem uma rede de losangos sobre a tela inteira.

```basic
10 REM CORTINA CRUZADA
20 NOBEEP
30 GR6:COLOR2=1
40 FOR I=0 TO 127 STEP 10
50 PLOT I,0 TO 0,I*3/2
60 PLOT I,191 TO 127,191-I*3/2
70 NEXT I
80 COLOR2=2
90 FOR I=0 TO 127 STEP 10
100 PLOT I,0 TO 127,I*3/2
110 PLOT I,191 TO 0,191-I*3/2
120 NEXT I
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Mude o passo 10 para 6 ou 16 e veja o tamanho do losango mudar.

Arquivo: `200-desenhos-mc1000a/002-cortina-cruzada.bas`

### 3. Grade que entorta

Uma grade regular cujas linhas verticais ondulam com o seno da altura. A grade continua reconhecível, mas parece vista através de vidro.

```basic
10 REM GRADE QUE ENTORTA
20 NOBEEP
30 GR6:COLOR=1
40 FOR GX=8 TO 120 STEP 16
50 FOR Y=0 TO 191 STEP 4
60 X=GX+INT(6*SIN(Y/18))
70 PLOT X,Y
80 NEXT Y:NEXT GX
90 COLOR=2
100 FOR Y=8 TO 184 STEP 16
110 PLOT 0,Y TO 127,Y
120 NEXT Y
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Aumente o 6 para 12: a ondulação dobra e as colunas se encostam.

Arquivo: `200-desenhos-mc1000a/003-grade-que-entorta.bas`

### 4. Perspectiva do corredor

Retângulos concêntricos ligados pelos cantos simulam um corredor visto de frente, com o fundo deslocado para o alto.

```basic
10 REM PERSPECTIVA DO CORREDOR
20 NOBEEP
30 GR6:COLOR=3
40 FOR I=0 TO 5
50 X=6+I*10:Y=6+I*14
60 PLOT X,Y TO 127-X,Y TO 127-X,191-Y TO X,191-Y TO X,Y
70 NEXT I
80 PLOT 6,6 TO 56,76
90 PLOT 121,6 TO 71,76
100 PLOT 121,185 TO 71,115
110 PLOT 6,185 TO 56,115
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Desloque o fundo mudando os 56, 71, 76 e 115 das quatro últimas retas.

Arquivo: `200-desenhos-mc1000a/004-perspectiva-do-corredor.bas`

### 5. Telhado de palha

Fileiras de traços curtos e inclinados, deslocados a cada fileira, imitam a textura de um telhado de palha ou de escamas.

```basic
10 REM TELHADO DE PALHA
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 14
50 Y=4+R*12
60 FOR X=0 TO 7
70 A=X*15+(R-INT(R/2)*2)*7
80 PLOT A,Y TO A+10,Y+9
90 NEXT X:NEXT R
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Inverta a inclinação trocando A+10 por A-10 nos traços.

Arquivo: `200-desenhos-mc1000a/005-telhado-de-palha.bas`

### 6. Escada para o céu

Degraus que sobem da esquerda para a direita e voltam em zigue-zague, como a escada de um farol desenhada de lado.

```basic
10 REM ESCADA PARA O CEU
20 NOBEEP
30 HGR2
40 X=8:Y=180
50 FOR I=1 TO 12
60 PLOT X,Y TO X+16,Y TO X+16,Y-13
70 X=X+16:Y=Y-13
80 NEXT I
90 PLOT 8,191 TO 200,191
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Troque 12 por 8 e os degraus 16/13 por 24/20 para uma escada mais larga.

Arquivo: `200-desenhos-mc1000a/006-escada-para-o-ceu.bas`

### 7. Mapa de ruas

Ruas horizontais e verticais em espaçamentos irregulares, dados por DATA, formam a planta de um bairro com quarteirões desiguais.

```basic
10 REM MAPA DE RUAS
20 NOBEEP
30 GR6:COLOR=2
40 FOR I=1 TO 7:READ Y
50 PLOT 0,Y TO 127,Y:NEXT I
60 COLOR=3
70 FOR I=1 TO 6:READ X
80 PLOT X,0 TO X,191:NEXT I
90 DATA 12,38,61,97,124,158,183
100 DATA 9,31,58,84,103,121
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com os espaçamentos da sua rua.

Arquivo: `200-desenhos-mc1000a/007-mapa-de-ruas.bas`

### 8. Teia de aranha

Círculos concêntricos ligados por raios: a teia clássica, com os anéis cada vez mais afastados perto da borda.

```basic
10 REM TEIA DE ARANHA
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=10 TO 88 STEP 13
50 CIRCLE 64,96,R
60 NEXT R
70 FOR A=0 TO 11
80 T=A*3.14159/6
90 PLOT 64,96 TO 64+INT(58*COS(T)),96+INT(88*SIN(T))
100 NEXT A
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Use passo de ângulo menor (A até 17, divisor 9) para mais raios.

Arquivo: `200-desenhos-mc1000a/008-teia-de-aranha.bas`

### 9. Arcos da ponte

Arcos semicirculares lado a lado sustentam um tabuleiro reto: a ponte de pedra reduzida ao essencial.

```basic
10 REM ARCOS DA PONTE
20 NOBEEP
30 HGR2
40 PLOT 0,70 TO 255,70
50 FOR C=0 TO 3
60 CX=32+C*64
70 FOR A=0 TO 40
80 T=3.14159*A/40
90 X=CX+INT(30*COS(T)):Y=150-INT(78*SIN(T))
100 PLOT X,Y
110 NEXT A:NEXT C
120 PLOT 0,150 TO 255,150
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Faça 6 arcos com C até 5, CX=21+C*43 e raio horizontal 20.

Arquivo: `200-desenhos-mc1000a/009-arcos-da-ponte.bas`

### 10. Chuva de traços

Traços curtos e inclinados em posições sorteadas com semente fixa: chuva forte vista contra a luz, igual a cada execução.

```basic
10 REM CHUVA DE TRACOS
20 NOBEEP
30 GR6:COLOR=2
40 X=RND(-41)
50 FOR I=1 TO 220
60 X=INT(RND(1)*118):Y=INT(RND(1)*180)
70 PLOT X,Y TO X+4,Y+10
80 NEXT I
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Troque a semente -41 por outro número negativo para outra chuva.

Arquivo: `200-desenhos-mc1000a/010-chuva-de-tracos.bas`

### 11. Grade de pontos

Pontos em grade, mas o tamanho do ponto cresce com a distância ao centro: um relevo feito só de pontos.

```basic
10 REM GRADE DE PONTOS
20 NOBEEP
30 GR6
40 FOR GY=0 TO 15
50 FOR GX=0 TO 15
60 X=4+GX*8:Y=6+GY*12
70 D=SQR((GX-7.5)*(GX-7.5)+(GY-7.5)*(GY-7.5))
80 COLOR=1+INT(D/4)
90 IF D>3 THEN PLOT X,Y
100 IF D>6 THEN CIRCLE X,Y,2
110 NEXT GX:NEXT GY
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Inverta a regra: pontos grandes no centro e pequenos na borda.

Arquivo: `200-desenhos-mc1000a/011-grade-de-pontos.bas`

### 12. Zigue-zague duplo

Duas linhas quebradas em espelho, uma em cada cor, cruzam a tela como raios gêmeos.

```basic
10 REM ZIGUE-ZAGUE DUPLO
20 NOBEEP
30 GR6:COLOR=3
40 Y=40
50 FOR X=0 TO 96 STEP 16
60 PLOT X,Y TO X+8,86 TO X+16,Y
70 NEXT X
80 COLOR=1
90 Y=152
100 FOR X=0 TO 96 STEP 16
110 PLOT X,Y TO X+8,106 TO X+16,Y
120 NEXT X
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Aproxime as duas linhas mudando 86 e 106 para 92 e 100.

Arquivo: `200-desenhos-mc1000a/012-zigue-zague-duplo.bas`

### 13. Moldura trançada

Quatro fileiras de losangos encadeados formam uma moldura decorativa em volta da tela vazia, pronta para receber outro desenho dentro.

```basic
10 REM MOLDURA TRANCADA
20 NOBEEP
30 GR6:COLOR2=3
40 FOR I=0 TO 7
50 X=10+I*15
60 PLOT X,4 TO X+8,12 TO X,20 TO X-8,12 TO X,4
70 PLOT X,172 TO X+8,180 TO X,188 TO X-8,180 TO X,172
80 NEXT I
90 FOR I=0 TO 9
100 Y=28+I*16
110 PLOT 4,Y TO 12,Y+8 TO 4,Y+16 TO 4,Y
120 PLOT 123,Y TO 115,Y+8 TO 123,Y+16 TO 123,Y
130 NEXT I
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:BEEP:END
```

**Mexa aqui.** Ponha um CIRCLE 64,96,40 antes dos laços e a moldura ganha um medalhão.

Arquivo: `200-desenhos-mc1000a/013-moldura-trancada.bas`

### 14. Horizonte em faixas

Faixas horizontais de alturas crescentes, alternando cores, dão a sensação de planície até o horizonte.

```basic
10 REM HORIZONTE EM FAIXAS
20 NOBEEP
30 GR6
40 Y=0:H=4
50 FOR I=0 TO 11
60 COLOR=1+(I-INT(I/3)*3)
70 FOR J=0 TO H
80 IF Y+J<=191 THEN PLOT 0,Y+J TO 127,Y+J
90 NEXT J
100 Y=Y+H+2:H=H+3
110 NEXT I
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Comece com H=14 e some 1: as faixas engrossam devagar.

Arquivo: `200-desenhos-mc1000a/014-horizonte-em-faixas.bas`

### 15. Feixes cruzados

Dois feixes de retas partem de cantos opostos e se cruzam no meio, como holofotes de festa junina.

```basic
10 REM FEIXES CRUZADOS
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 127 STEP 16
50 PLOT 0,191 TO I,0
60 NEXT I
70 COLOR=3
80 FOR I=0 TO 127 STEP 16
90 PLOT 127,191 TO I,0
100 NEXT I
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Faça os feixes partirem dos cantos de cima trocando 191 por 0 e 0 por 191.

Arquivo: `200-desenhos-mc1000a/015-feixes-cruzados.bas`

### 16. Tabuleiro torto

Um tabuleiro de xadrez em que cada casa é deslocada um pouco mais que a anterior: o tabuleiro derrete para a direita.

```basic
10 REM TABULEIRO TORTO
20 NOBEEP
30 GR6
40 FOR R=0 TO 11
50 FOR C=0 TO 7
60 X=C*13+R:Y=R*16
70 COLOR=1+((R+C)-INT((R+C)/2)*2)*2
80 FOR J=0 TO 14
90 PLOT X,Y+J TO X+11,Y+J
100 NEXT J:NEXT C:NEXT R
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Tire o R*2 e o tabuleiro volta ao normal; ponha R*4 e ele desaba.

Arquivo: `200-desenhos-mc1000a/016-tabuleiro-torto.bas`

### 17. Linhas do caderno

Pauta de caderno com margem vermelha e furos de fichário: a tela vira folha pautada esperando texto.

```basic
10 REM LINHAS DO CADERNO
20 NOBEEP
30 HGR2
40 FOR Y=24 TO 184 STEP 16
50 PLOT 0,Y TO 255,Y
60 NEXT Y
70 PLOT 36,0 TO 36,191
80 FOR I=0 TO 3
90 CIRCLE 14,28+I*48,6
100 NEXT I
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Diminua o passo para 12 e a pauta fica de caderno de caligrafia.

Arquivo: `200-desenhos-mc1000a/017-linhas-do-caderno.bas`

### 18. Vento nas palmeiras

Curvas de seno com amplitude crescente para a direita imitam copas dobradas pelo vento, em quatro alturas.

```basic
10 REM VENTO NAS PALMEIRAS
20 NOBEEP
30 GR6
40 FOR F=0 TO 3
50 COLOR=1+F-INT(F/3)*3
60 FOR X=0 TO 127
70 Y=30+F*44+INT((4+X/9)*SIN(X/11+F))
80 PLOT X,Y
90 NEXT X:NEXT F
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Troque X/9 por X/5 e o vento sopra mais forte.

Arquivo: `200-desenhos-mc1000a/018-vento-nas-palmeiras.bas`

### 19. Cerca de ripas

Ripas verticais de alturas alternadas, ligadas por duas travessas: a cerca do quintal em vista frontal.

```basic
10 REM CERCA DE RIPAS
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 9
50 X=4+I*12:H=110+(I-INT(I/2)*2)*26
60 PLOT X,180 TO X,180-H TO X+6,172-H TO X+12,180-H TO X+12,180
70 NEXT I
80 COLOR=3
90 PLOT 0,84 TO 127,84
100 PLOT 0,140 TO 127,140
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Alterne três alturas usando o resto da divisão por 3.

Arquivo: `200-desenhos-mc1000a/019-cerca-de-ripas.bas`

### 20. Diagonais do vitral

Retas de um ponto central para pontos igualmente espaçados da borda dividem a tela em triângulos, como um vitral de igreja.

```basic
10 REM DIAGONAIS DO VITRAL
20 NOBEEP
30 GR6
40 FOR I=0 TO 15
50 COLOR=1+(I-INT(I/3)*3)
60 X=I*8
70 PLOT 64,96 TO X,0
80 PLOT 64,96 TO 127-X,191
90 NEXT I
100 COLOR=3:CIRCLE 64,96,14
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Some os lados: retas também para (0,I*12) e (127,191-I*12).

Arquivo: `200-desenhos-mc1000a/020-diagonais-do-vitral.bas`

## Capítulo 2 — Círculos e anéis

### 221. Alvo de festa

Anéis concêntricos alternando cores, do maior para o menor: o alvo da barraca de tiro ao alvo.

```basic
10 REM ALVO DE FESTA
20 NOBEEP
30 GR6
40 FOR R=90 TO 6 STEP -12
50 COLOR=1+INT(R/12)-INT(INT(R/12)/3)*3
60 CIRCLE 64,96,R
70 NEXT R
80 IF PEEK(285)=0 THEN GOTO 80
90 TEXT:BEEP:END
```

**Mexa aqui.** Use passo -6 para anéis finos como os de um tronco cortado.

Arquivo: `200-desenhos-mc1000a/221-alvo-de-festa.bas`

### 222. Bolhas subindo

Círculos de tamanhos variados sobem em coluna ondulante, como bolhas num copo de refrigerante.

```basic
10 REM BOLHAS SUBINDO
20 NOBEEP
30 GR6:COLOR2=1
40 X=RND(-7)
50 FOR I=1 TO 26
60 Y=184-I*7
70 X=64+INT(26*SIN(I/3))+INT(RND(1)*9)-4
80 CIRCLE X,Y,3+INT(RND(1)*7)
90 NEXT I
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Espalhe as bolhas trocando 26*SIN(I/3) por 44*SIN(I/2).

Arquivo: `200-desenhos-mc1000a/222-bolhas-subindo.bas`

### 223. Flor de círculos

Seis círculos em volta de um centro, cada um tangente aos vizinhos: a flor geométrica do compasso escolar.

```basic
10 REM FLOR DE CIRCULOS
20 NOBEEP
30 GR6:COLOR=3
40 FOR A=0 TO 5
50 T=A*3.14159/3
60 CIRCLE 64+INT(38*COS(T)),96+INT(38*SIN(T)),38
70 NEXT A
80 COLOR=1:CIRCLE 64,96,38
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Com 8 pétalas (A até 7, divisor 4) a flor vira rosácea.

Arquivo: `200-desenhos-mc1000a/223-flor-de-circulos.bas`

### 224. Eclipse

Um círculo cheio de traços horizontais é mordido por outro círculo da cor do fundo: o eclipse parcial.

```basic
10 REM ECLIPSE
20 NOBEEP
30 GR6:COLOR=1
40 FOR Y=36 TO 156
50 D=60*60-(Y-96)*(Y-96)
60 W=INT(SQR(D))
70 PLOT 64-W,Y TO 64+W,Y
80 NEXT Y
90 COLOR=0
100 FOR Y=20 TO 140
110 D=52*52-(Y-80)*(Y-80)
120 IF D>=0 THEN W=INT(SQR(D)):B=92+W:IF B>127 THEN B=127:PLOT 92-W,Y TO B,Y
130 NEXT Y
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:BEEP:END
```

**Mexa aqui.** Afaste a sombra mudando o centro 92 para 104: eclipse mais fino.

Arquivo: `200-desenhos-mc1000a/224-eclipse.bas`

### 225. Olho que observa

Elipse desenhada ponto a ponto, íris e pupila: um olho aberto no meio da tela.

```basic
10 REM OLHO QUE OBSERVA
20 NOBEEP
30 GR6:COLOR=1
40 FOR A=0 TO 90
50 T=2*3.14159*A/90
60 PLOT 64+INT(58*COS(T)),96+INT(30*SIN(T))
70 NEXT A
80 COLOR=2:CIRCLE 64,96,24
90 COLOR=3:CIRCLE 64,96,10
100 COLOR=1:CIRCLE 70,88,3
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Desloque íris e pupila para 84 e o olho olha de lado.

Arquivo: `200-desenhos-mc1000a/225-olho-que-observa.bas`

### 226. Anéis do lago

Elipses achatadas e concêntricas imitam as ondulações de uma pedra caindo no lago, vistas de viés.

```basic
10 REM ANEIS DO LAGO
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=8 TO 60 STEP 8
50 FOR A=0 TO 60
60 T=2*3.14159*A/60
70 PLOT 64+INT(R*COS(T)),110+INT(R*SIN(T)/3)
80 NEXT A:NEXT R
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Divida por 2 em vez de 3 e o lago fica menos achatado.

Arquivo: `200-desenhos-mc1000a/226-aneis-do-lago.bas`

### 227. Relógio de parede

Mostrador com marcas de hora, ponteiros e centro: o relógio marcando dez e dez, como nos anúncios.

```basic
10 REM RELOGIO DE PAREDE
20 NOBEEP
30 GR6:COLOR=1
40 CIRCLE 64,96,86
50 CIRCLE 64,96,80
60 FOR A=0 TO 11
70 T=A*3.14159/6
80 PLOT 64+INT(48*COS(T)),96+INT(70*SIN(T)) TO 64+INT(56*COS(T)),96+INT(80*SIN(T))
90 NEXT A
100 COLOR=3
110 PLOT 64,96 TO 30,58
120 PLOT 64,96 TO 104,62
130 CIRCLE 64,96,4
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:BEEP:END
```

**Mexa aqui.** Mude os ponteiros para a hora do seu aniversário.

Arquivo: `200-desenhos-mc1000a/227-relogio-de-parede.bas`

### 228. Rodas da bicicleta

Duas rodas com raios e o quadro triangular entre elas: a bicicleta reduzida a geometria.

```basic
10 REM RODAS DA BICICLETA
20 NOBEEP
30 HGR2
40 CIRCLE 52,140,44
50 CIRCLE 204,140,44
60 FOR A=0 TO 7
70 T=A*3.14159/4
80 PLOT 52,140 TO 52+INT(44*COS(T)),140+INT(44*SIN(T))
90 PLOT 204,140 TO 204+INT(44*COS(T)),140+INT(44*SIN(T))
100 NEXT A
110 PLOT 52,140 TO 118,86 TO 204,140
120 PLOT 118,86 TO 128,140 TO 52,140
130 PLOT 106,80 TO 132,80
140 PLOT 196,78 TO 214,86
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Abaixe o selim trocando 86 por 96 nas retas do quadro.

Arquivo: `200-desenhos-mc1000a/228-rodas-da-bicicleta.bas`

### 229. Planeta com anel

Um planeta cheio cortado por um anel elíptico inclinado: Saturno em quatro cores.

```basic
10 REM PLANETA COM ANEL
20 NOBEEP
30 GR6:COLOR=3
40 FOR Y=56 TO 136
50 D=40*40-(Y-96)*(Y-96)
60 W=INT(SQR(D))
70 PLOT 64-W,Y TO 64+W,Y
80 NEXT Y
90 COLOR=1
100 FOR A=0 TO 90
110 T=2*3.14159*A/90
120 X=64+INT(62*COS(T)):Y=96+INT(16*SIN(T))+INT(10*COS(T))
130 PLOT X,Y
140 NEXT A
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Tire o termo 10*COS(T) e o anel fica sem inclinação.

Arquivo: `200-desenhos-mc1000a/229-planeta-com-anel.bas`

### 230. Botões da camisa

Quatro botões grandes, cada um com quatro furos, enfileirados como numa camisa de flanela.

```basic
10 REM BOTOES DA CAMISA
20 NOBEEP
30 GR6
40 FOR B=0 TO 3
50 CY=28+B*46
60 COLOR=2:CIRCLE 64,CY,20
70 COLOR=1:CIRCLE 64,CY,16
80 COLOR=3
90 CIRCLE 58,CY-6,2:CIRCLE 70,CY-6,2
100 CIRCLE 58,CY+6,2:CIRCLE 70,CY+6,2
110 NEXT B
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Faça seis botões menores: B até 5, CY=18+B*32, raio 13.

Arquivo: `200-desenhos-mc1000a/230-botoes-da-camisa.bas`

### 231. Círculos que se abraçam

Círculos de centros sobre uma reta, cada um passando pelo centro do vizinho: a cadeia de abraços do compasso.

```basic
10 REM CIRCULOS QUE SE ABRACAM
20 NOBEEP
30 HGR2
40 FOR I=0 TO 6
50 CIRCLE 28+I*34,96,34
60 NEXT I
70 IF PEEK(285)=0 THEN GOTO 70
80 TEXT:BEEP:END
```

**Mexa aqui.** Sobreponha mais: passo 22 e raio 34 vira trança.

Arquivo: `200-desenhos-mc1000a/231-circulos-que-se-abracam.bas`

### 232. Lua cheia e crateras

Disco cheio com crateras de tamanhos diferentes desenhadas por cima em outra cor.

```basic
10 REM LUA CHEIA E CRATERAS
20 NOBEEP
30 GR6:COLOR=1
40 FOR Y=26 TO 166
50 D=1-((Y-96)/70)*((Y-96)/70)
60 W=INT(58*SQR(D))
70 PLOT 64-W,Y TO 64+W,Y
80 NEXT Y
90 COLOR=2
100 CIRCLE 44,70,12:CIRCLE 82,112,16
110 CIRCLE 58,130,8:CIRCLE 88,62,7
120 CIRCLE 38,108,6
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Apague uma faixa com COLOR=0 para virar quarto crescente.

Arquivo: `200-desenhos-mc1000a/232-lua-cheia-e-crateras.bas`

### 233. Engrenagem

Dentes retangulares em volta de um disco, com furo central: a engrenagem do relógio da torre.

```basic
10 REM ENGRENAGEM
20 NOBEEP
30 GR6:COLOR=1
40 CIRCLE 64,96,52
50 CIRCLE 64,96,18
60 FOR A=0 TO 11
70 T=A*3.14159/6
80 X=64+INT(62*COS(T)):Y=96+INT(62*SIN(T))
90 PLOT 64+INT(50*COS(T)),96+INT(50*SIN(T)) TO X,Y
100 CIRCLE X,Y,9
110 NEXT A
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Com 18 dentes (A até 17, divisor 9) a engrenagem fica fina.

Arquivo: `200-desenhos-mc1000a/233-engrenagem.bas`

### 234. Guarda-chuva de círculos

Semicírculos empilhados e deslocados formam a copa listrada de um guarda-chuva de praia.

```basic
10 REM GUARDA-CHUVA DE CIRCULOS
20 NOBEEP
30 GR6
40 FOR R=62 TO 14 STEP -12
50 COLOR=1+INT(R/12)-INT(INT(R/12)/3)*3
60 FOR A=0 TO 50
70 T=3.14159*A/50
80 PLOT 64+INT(R*COS(T)),92-INT(R*SIN(T))
90 NEXT A:NEXT R
100 COLOR=3
110 PLOT 64,92 TO 64,160 TO 78,168
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Desenhe também a metade de baixo e vira um balão listrado.

Arquivo: `200-desenhos-mc1000a/234-guarda-chuva-de-circulos.bas`

### 235. Espiral de anéis

Anéis pequenos cujos centros seguem uma espiral que se abre: um colar de contas enrolado.

```basic
10 REM ESPIRAL DE ANEIS
20 NOBEEP
30 GR6
40 FOR I=0 TO 40
50 T=I/4:R=4+I*2
60 X=64+INT(R*COS(T)):Y=96+INT(R*SIN(T))
70 COLOR=1+(I-INT(I/3)*3)
80 CIRCLE X,Y,5
90 NEXT I
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Aumente o raio das contas com I: CIRCLE X,Y,2+INT(I/8).

Arquivo: `200-desenhos-mc1000a/235-espiral-de-aneis.bas`

### 236. Selo postal

Moldura picotada de semicírculos em volta de um círculo central: o selo da carta para a avó.

```basic
10 REM SELO POSTAL
20 NOBEEP
30 HGR2
40 PLOT 48,28 TO 208,28 TO 208,164 TO 48,164 TO 48,28
50 FOR I=0 TO 9
60 CIRCLE 56+I*16,28,6:CIRCLE 56+I*16,164,6
70 NEXT I
80 FOR I=0 TO 7
90 CIRCLE 48,44+I*16,6:CIRCLE 208,44+I*16,6
100 NEXT I
110 CIRCLE 128,96,44
120 CIRCLE 128,96,36
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Ponha uma estrela do capítulo 4 dentro do círculo central.

Arquivo: `200-desenhos-mc1000a/236-selo-postal.bas`

### 237. Tampa de panela

Círculos concêntricos achatados e a alça no topo: a tampa vista de frente, pendurada na parede da cozinha.

```basic
10 REM TAMPA DE PANELA
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=58 TO 14 STEP -11
50 FOR A=0 TO 70
60 T=2*3.14159*A/70
70 PLOT 64+INT(R*COS(T)),112+INT(R*SIN(T)/2)
80 NEXT A:NEXT R
90 COLOR2=3:CIRCLE 64,74,10
100 PLOT 64,84 TO 64,96
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Achatamento maior: divida o seno por 3.

Arquivo: `200-desenhos-mc1000a/237-tampa-de-panela.bas`

### 238. Óculos de leitura

Duas lentes ligadas por uma ponte e hastes para os lados: os óculos pousados sobre a mesa.

```basic
10 REM OCULOS DE LEITURA
20 NOBEEP
30 HGR2
40 CIRCLE 70,100,46
50 CIRCLE 186,100,46
60 PLOT 116,88 TO 140,88
70 PLOT 24,92 TO 4,76
80 PLOT 232,92 TO 252,76
90 CIRCLE 70,100,40
100 CIRCLE 186,100,40
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Lentes quadradas: troque os CIRCLE por retângulos com PLOT TO.

Arquivo: `200-desenhos-mc1000a/238-oculos-de-leitura.bas`

### 239. Bola de bilhar

Disco cheio com faixa branca e número sugerido por um círculo menor: a bola 8 esperando a tacada.

```basic
10 REM BOLA DE BILHAR
20 NOBEEP
30 GR6:COLOR=2
40 FOR Y=36 TO 156
50 D=60*60-(Y-96)*(Y-96)
60 W=INT(SQR(D))
70 PLOT 64-W,Y TO 64+W,Y
80 NEXT Y
90 COLOR=1
100 FOR Y=76 TO 116
110 D=60*60-(Y-96)*(Y-96)
120 W=INT(SQR(D))
130 PLOT 64-W,Y TO 64+W,Y
140 NEXT Y
150 COLOR=3:CIRCLE 64,96,17
160 IF PEEK(285)=0 THEN GOTO 160
170 TEXT:BEEP:END
```

**Mexa aqui.** Mude a cor da bola e a faixa vira a de outra bola do jogo.

Arquivo: `200-desenhos-mc1000a/239-bola-de-bilhar.bas`

### 240. Corneta de círculos

Círculos de raio crescente com centros em curva: a boca da corneta se abrindo para o leitor.

```basic
10 REM CORNETA DE CIRCULOS
20 NOBEEP
30 GR6
40 FOR I=0 TO 9
50 COLOR=1+(I-INT(I/3)*3)
60 CIRCLE 24+I*8,96+INT(20*SIN(I/2)),6+I*6
70 NEXT I
80 IF PEEK(285)=0 THEN GOTO 80
90 TEXT:BEEP:END
```

**Mexa aqui.** Endireite a corneta tirando o termo do seno.

Arquivo: `200-desenhos-mc1000a/240-corneta-de-circulos.bas`

## Capítulo 3 — Espirais e curvas

### 441. Espiral de Arquimedes

O raio cresce em proporção ao ângulo: a espiral da concha e do caracol, desenhada ponto a ponto.

```basic
10 REM ESPIRAL DE ARQUIMEDES
20 NOBEEP
30 GR6:COLOR=3
40 P=3.14159
50 FOR T=0 TO 17 STEP 0.04
60 X=INT(64+3.4*T*COS(T)):Y=INT(96+3.4*T*SIN(T))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Troque 3.4 por 2.2 e dê mais voltas com T até 26.

Arquivo: `200-desenhos-mc1000a/441-espiral-de-arquimedes.bas`

### 442. Espiral quadrada

A espiral feita só de retas horizontais e verticais, crescendo um degrau a cada giro, como o meandro grego.

```basic
10 REM ESPIRAL QUADRADA
20 NOBEEP
30 HGR2
40 X=128:Y=96:L=6
50 FOR I=1 TO 11
60 PLOT X,Y TO X+L,Y
70 X=X+L
80 PLOT X,Y TO X,Y+L
90 Y=Y+L:L=L+6
100 PLOT X,Y TO X-L,Y
110 X=X-L
120 PLOT X,Y TO X,Y-L
130 Y=Y-L:L=L+6
140 NEXT I
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Diminua o crescimento para L=L+4 e caibam mais voltas.

Arquivo: `200-desenhos-mc1000a/442-espiral-quadrada.bas`

### 443. Rosa de três pétalas

A curva polar r = cos(3t) desenha uma flor de três pétalas perfeitas com uma só equação.

```basic
10 REM ROSA DE TRES PETALAS
20 NOBEEP
30 GR6:COLOR2=2
40 P=3.14159
50 FOR T=0 TO 3.14159 STEP 0.02
60 X=INT(64+58*COS(3*T)*COS(T)):Y=INT(96+58*COS(3*T)*SIN(T))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Com COS(5*T) nascem cinco pétalas; com COS(2*T), quatro.

Arquivo: `200-desenhos-mc1000a/443-rosa-de-tres-petalas.bas`

### 444. Rosa de oito pétalas

Com o dobro da frequência dentro do cosseno, a rosa ganha oito pétalas finas e simétricas.

```basic
10 REM ROSA DE OITO PETALAS
20 NOBEEP
30 GR6:COLOR=1
40 P=3.14159
50 FOR T=0 TO 6.28318 STEP 0.015
60 X=INT(64+58*COS(4*T)*COS(T)):Y=INT(96+58*COS(4*T)*SIN(T))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** COS(6*T) dá doze pétalas; o passo do T precisa acompanhar.

Arquivo: `200-desenhos-mc1000a/444-rosa-de-oito-petalas.bas`

### 445. Figura de Lissajous 3:2

Um ponto que oscila três vezes na horizontal enquanto oscila duas na vertical traça a figura do osciloscópio.

```basic
10 REM FIGURA DE LISSAJOUS 3:2
20 NOBEEP
30 HGR2:COLOR=1
40 P=3.14159
50 FOR T=0 TO 6.28318 STEP 0.02
60 X=INT(128+112*SIN(3*T)):Y=INT(96+84*SIN(2*T+1.57))
70 IF X>=0 AND X<=255 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Troque a fase 1.57 por 0 e a figura se fecha numa grade.

Arquivo: `200-desenhos-mc1000a/445-figura-de-lissajous-3-2.bas`

### 446. Figura de Lissajous 5:4

Frequências vizinhas produzem uma rede quase fechada, que parece tecido de tear.

```basic
10 REM FIGURA DE LISSAJOUS 5:4
20 NOBEEP
30 GR6:COLOR2=1
40 P=3.14159
50 FOR T=0 TO 6.28318 STEP 0.012
60 X=INT(64+56*SIN(5*T+0.8)):Y=INT(96+86*SIN(4*T))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Some 0.1 à fase a cada execução e veja a rede girar.

Arquivo: `200-desenhos-mc1000a/446-figura-de-lissajous-5-4.bas`

### 447. Coração paramétrico

Duas equações com senos e cossenos de potências diferentes desenham o coração dos cartões, sem um único traço à mão.

```basic
10 REM CORACAO PARAMETRICO
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 6.28318 STEP 0.03
50 X=INT(64+3.4*16*SIN(T)*SIN(T)*SIN(T))
60 Y=INT(92-3.4*(13*COS(T)-5*COS(2*T)))
70 Y=Y+INT(3.4*(2*COS(3*T)+COS(4*T)))
80 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
90 NEXT T
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Aperte o coração trocando 3.4 da primeira equação por 2.6.

Arquivo: `200-desenhos-mc1000a/447-coracao-parametrico.bas`

### 448. Epitrocoide da engrenagem

Um ponto preso a um círculo que rola por fora de outro desenha a curva das engrenagens de brinquedo de desenhar.

```basic
10 REM EPITROCOIDE DA ENGRENAGEM
20 NOBEEP
30 GR6:COLOR=1
40 P=3.14159
50 FOR T=0 TO 18.85 STEP 0.03
60 X=INT(64+44*COS(T)-26*COS(11*T/3)):Y=INT(96+44*SIN(T)-26*SIN(11*T/3))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Mude 11/3 para 7/2 e conte as pontas da estrela resultante.

Arquivo: `200-desenhos-mc1000a/448-epitrocoide-da-engrenagem.bas`

### 449. Hipotrocoide do espirógrafo

O círculo rolando por dentro produz a rosácea dos brinquedos de engrenagem dentada, aqui sem plástico nenhum.

```basic
10 REM HIPOTROCOIDE DO ESPIROGRAFO
20 NOBEEP
30 GR6:COLOR2=3
40 P=3.14159
50 FOR T=0 TO 12.57 STEP 0.025
60 X=INT(64+40*COS(T)+24*COS(5*T/2)):Y=INT(96+40*SIN(T)-24*SIN(5*T/2))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Troque 5/2 por 8/3 para uma rosácea mais fechada.

Arquivo: `200-desenhos-mc1000a/449-hipotrocoide-do-espirografo.bas`

### 450. Cardioide

Um círculo rolando em volta de outro do mesmo tamanho gera a curva em forma de coração arredondado, a cardioide.

```basic
10 REM CARDIOIDE
20 NOBEEP
30 GR6:COLOR=3
40 P=3.14159
50 FOR T=0 TO 6.28318 STEP 0.03
60 X=INT(64+30*(2*COS(T)-COS(2*T))):Y=INT(96+30*(2*SIN(T)-SIN(2*T)))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Gire a cardioide somando 1.57 ao T dentro dos cossenos.

Arquivo: `200-desenhos-mc1000a/450-cardioide.bas`

### 451. Lemniscata

A curva do infinito: r ao quadrado proporcional ao cosseno do dobro do ângulo desenha o oito deitado.

```basic
10 REM LEMNISCATA
20 NOBEEP
30 HGR2:COLOR=1
40 P=3.14159
50 FOR T=0 TO 6.28318 STEP 0.02
60 X=INT(128+150*COS(T)/(1+SIN(T)*SIN(T))):Y=INT(96+150*SIN(T)*COS(T)/(1+SIN(T)*SIN(T)))
70 IF X>=0 AND X<=255 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Diminua 150 para 110 e o infinito encolhe sem deformar.

Arquivo: `200-desenhos-mc1000a/451-lemniscata.bas`

### 452. Espiral logarítmica

O raio multiplica a cada volta em vez de somar: a espiral das galáxias e das conchas verdadeiras.

```basic
10 REM ESPIRAL LOGARITMICA
20 NOBEEP
30 GR6:COLOR=1
40 P=3.14159
50 FOR T=0 TO 20 STEP 0.05
60 X=INT(64+2*EXP(0.16*T)*COS(T)):Y=INT(96+2*EXP(0.16*T)*SIN(T))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Com 0.12 no expoente a espiral abre mais devagar.

Arquivo: `200-desenhos-mc1000a/452-espiral-logaritmica.bas`

### 453. Ondas que se encontram

A soma de dois senos de frequências diferentes, desenhada como linha, mostra o batimento das ondas do mar.

```basic
10 REM ONDAS QUE SE ENCONTRAM
20 NOBEEP
30 HGR2:COLOR=1
40 P=3.14159
50 FOR T=0 TO 31.4 STEP 0.06
60 X=INT(T*8):Y=INT(96+52*SIN(T)+30*SIN(2.7*T))
70 IF X>=0 AND X<=255 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Aproxime as frequências: 2.7 vira 1.15 e o batimento fica lento.

Arquivo: `200-desenhos-mc1000a/453-ondas-que-se-encontram.bas`

### 454. Cicloide da roda

O ponto na borda de uma roda que rola desenha arcos repetidos: a cicloide, curva dos tobogãs mais rápidos.

```basic
10 REM CICLOIDE DA RODA
20 NOBEEP
30 HGR2:COLOR=1
40 P=3.14159
50 FOR T=0 TO 12.57 STEP 0.05
60 X=INT(16+34*(T-SIN(T))):Y=INT(150-34*(1-COS(T)))
70 IF X>=0 AND X<=255 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Com raio 22 cabem três arcos; ajuste o 16 inicial.

Arquivo: `200-desenhos-mc1000a/454-cicloide-da-roda.bas`

### 455. Borboleta matemática

Uma equação polar com exponencial e cossenos em camadas desenha asas de borboleta surpreendentemente fiéis.

```basic
10 REM BORBOLETA MATEMATICA
20 NOBEEP
30 GR6:COLOR2=2
40 P=3.14159
50 FOR T=0 TO 25.13 STEP 0.04
60 X=INT(64+22*SIN(T)*(EXP(COS(T))-2*COS(4*T))):Y=INT(96-22*COS(T)*(EXP(COS(T))-2*COS(4*T)))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Tire o termo -2*COS(4*T) e veja o que sobra da asa.

Arquivo: `200-desenhos-mc1000a/455-borboleta-matematica.bas`

### 456. Estrela de fios

Retas ligando pontos de um círculo a pontos adiantados do mesmo círculo tecem a estrela dos quadros de pregos e linha colorida.

```basic
10 REM ESTRELA DE FIOS
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 35
50 T=2*3.14159*I/36
60 U=2*3.14159*(I+13)/36
70 PLOT 64+INT(58*COS(T)),96+INT(86*SIN(T)) TO 64+INT(58*COS(U)),96+INT(86*SIN(U))
80 NEXT I
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Troque o adiantamento 13 por 7 ou 17 e a estrela muda de desenho.

Arquivo: `200-desenhos-mc1000a/456-estrela-de-fios.bas`

### 457. Envelope de parábolas

Retas ligando os lados de um ângulo reto, ponto a ponto, fazem aparecer uma curva que ninguém desenhou: o envelope.

```basic
10 REM ENVELOPE DE PARABOLAS
20 NOBEEP
30 GR6:COLOR=3
40 FOR I=0 TO 20
50 PLOT 4,188-I*9 TO 4+I*6,188
60 NEXT I
70 COLOR=1
80 FOR I=0 TO 20
90 PLOT 124,4+I*9 TO 124-I*6,4
100 NEXT I
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Junte quatro envelopes nos cantos e nasce uma estrela de quatro pontas curvas.

Arquivo: `200-desenhos-mc1000a/457-envelope-de-parabolas.bas`

### 458. Espiral de Fermat

O raio cresce com a raiz do ângulo: as voltas ficam cada vez mais juntas, como os sulcos de um disco.

```basic
10 REM ESPIRAL DE FERMAT
20 NOBEEP
30 GR6:COLOR2=1
40 P=3.14159
50 FOR T=0 TO 40 STEP 0.06
60 X=INT(64+13*SQR(T)*COS(T)):Y=INT(96+13*SQR(T)*SIN(T))
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Some a espiral espelhada trocando o sinal do seno.

Arquivo: `200-desenhos-mc1000a/458-espiral-de-fermat.bas`

### 459. Três espirais entrelaçadas

Três espirais defasadas de um terço de volta, cada uma de uma cor, enrolam-se juntas sem se tocar.

```basic
10 REM TRES ESPIRAIS ENTRELACADAS
20 NOBEEP
30 GR6
40 FOR B=0 TO 2
50 COLOR=1+B
60 FOR T=0 TO 16 STEP 0.05
70 X=INT(64+3.2*T*COS(T+B*2.09))
80 Y=INT(96+3.2*T*SIN(T+B*2.09))
90 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
100 NEXT T:NEXT B
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Com quatro braços (B até 3, defasagem 1.57) vira cata-vento.

Arquivo: `200-desenhos-mc1000a/459-tres-espirais-entrelacadas.bas`

### 460. Grade polar

Círculos e raios em coordenadas polares: o papel milimetrado de quem desenha rosas e espirais.

```basic
10 REM GRADE POLAR
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=12 TO 60 STEP 12
50 CIRCLE 64,96,R
60 NEXT R
70 FOR A=0 TO 23
80 T=A*3.14159/12
90 PLOT 64,96 TO 64+INT(60*COS(T)),96+INT(60*SIN(T))
100 NEXT A
110 COLOR2=3:CIRCLE 64,96,3
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Estique a grade usando raio vertical maior que o horizontal nos raios.

Arquivo: `200-desenhos-mc1000a/460-grade-polar.bas`

## Capítulo 4 — Polígonos e estrelas

### 661. Triângulo dentro do triângulo

Triângulos encolhendo e girando um pouco a cada passo formam um túnel que gira para dentro da tela.

```basic
10 REM TRIANGULO DENTRO DO TRIANGULO
20 NOBEEP
30 GR6:COLOR=3
40 FOR K=0 TO 9
50 R=88-K*9:A=K*0.18
60 FOR I=0 TO 2
70 T=A+2*3.14159*I/3
80 U=A+2*3.14159*(I+1)/3
90 PLOT 64+INT(R*0.66*COS(T)),96+INT(R*SIN(T)) TO 64+INT(R*0.66*COS(U)),96+INT(R*SIN(U))
100 NEXT I:NEXT K
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Gire mais rápido com A=K*0.35: o túnel vira redemoinho.

Arquivo: `200-desenhos-mc1000a/661-triangulo-dentro-do-triangulo.bas`

### 662. Quadrados que giram

Quadrados do mesmo tamanho, cada um girado um pouco mais, tecem uma flor de pétalas retas.

```basic
10 REM QUADRADOS QUE GIRAM
20 NOBEEP
30 GR6:COLOR=1
40 FOR K=0 TO 11
50 A=K*3.14159/24
60 FOR I=0 TO 3
70 T=A+3.14159/2*I
80 U=A+3.14159/2*(I+1)
90 PLOT 64+INT(56*COS(T)),96+INT(84*SIN(T)) TO 64+INT(56*COS(U)),96+INT(84*SIN(U))
100 NEXT I:NEXT K
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Com K até 5 a flor fica rala; até 23, vira renda.

Arquivo: `200-desenhos-mc1000a/662-quadrados-que-giram.bas`

### 663. Pentágono e pentagrama

O pentágono regular e, dentro dele, a estrela de cinco pontas traçada ligando vértices alternados.

```basic
10 REM PENTAGONO E PENTAGRAMA
20 NOBEEP
30 GR6:COLOR=3
40 FOR I=0 TO 4
50 T=2*3.14159*I/5:U=2*3.14159*(I+2)/5
60 PLOT 64+INT(58*COS(T)),96+INT(86*SIN(T)) TO 64+INT(58*COS(U)),96+INT(86*SIN(U))
70 NEXT I
80 IF PEEK(285)=0 THEN GOTO 80
90 TEXT:BEEP:END
```

**Mexa aqui.** Troque o salto 2 por 1 e sobra só o pentágono.

Arquivo: `200-desenhos-mc1000a/663-pentagono-e-pentagrama.bas`

### 664. Estrela de sete pontas

Ligar cada vértice ao terceiro seguinte num heptágono produz a estrela {7/3}, de traço único e pontas finas.

```basic
10 REM ESTRELA DE SETE PONTAS
20 NOBEEP
30 GR6:COLOR2=3
40 FOR I=0 TO 6
50 T=2*3.14159*I/7:U=2*3.14159*(I+3)/7
60 PLOT 64+INT(58*COS(T)),96+INT(86*SIN(T)) TO 64+INT(58*COS(U)),96+INT(86*SIN(U))
70 NEXT I
80 IF PEEK(285)=0 THEN GOTO 80
90 TEXT:BEEP:END
```

**Mexa aqui.** Com salto 2 nasce a estrela {7/2}, mais aberta.

Arquivo: `200-desenhos-mc1000a/664-estrela-de-sete-pontas.bas`

### 665. Estrela de nove pontas

A estrela {9/4} é quase um círculo de pontas: nove vértices ligados de quatro em quatro.

```basic
10 REM ESTRELA DE NOVE PONTAS
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 8
50 T=2*3.14159*I/9:U=2*3.14159*(I+4)/9
60 PLOT 64+INT(58*COS(T)),96+INT(86*SIN(T)) TO 64+INT(58*COS(U)),96+INT(86*SIN(U))
70 NEXT I
80 IF PEEK(285)=0 THEN GOTO 80
90 TEXT:BEEP:END
```

**Mexa aqui.** Salto 2 dá três triângulos sobrepostos; compare.

Arquivo: `200-desenhos-mc1000a/665-estrela-de-nove-pontas.bas`

### 666. Octógono da placa de pare

O octógono regular em dois tamanhos, com as letras sugeridas por barras: a placa de pare sem tinta vermelha de verdade, só índice 3.

```basic
10 REM OCTOGONO DA PLACA DE PARE
20 NOBEEP
30 GR6:COLOR=3
40 FOR S=0 TO 1
50 R=88-S*10
60 FOR I=0 TO 7
70 T=3.14159/8+2*3.14159*I/8
80 U=3.14159/8+2*3.14159*(I+1)/8
90 PLOT 64+INT(R*0.66*COS(T)),96+INT(R*SIN(T)) TO 64+INT(R*0.66*COS(U)),96+INT(R*SIN(U))
100 NEXT I:NEXT S
110 COLOR=1
120 FOR J=0 TO 3
130 PLOT 34,84+J*8 TO 94,84+J*8
140 NEXT J
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Tire as barras e ponha um círculo central: vira medalha.

Arquivo: `200-desenhos-mc1000a/666-octogono-da-placa-de-pare.bas`

### 667. Favo de mel

Hexágonos encaixados em três fileiras, como o favo da colmeia visto de frente.

```basic
10 REM FAVO DE MEL
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 2
50 FOR C=0 TO 2
60 CX=24+C*34+(R-INT(R/2)*2)*17
70 CY=52+R*52
80 FOR I=0 TO 5
90 T=2*3.14159*I/6:U=2*3.14159*(I+1)/6
100 PLOT CX+INT(18*COS(T)),CY+INT(30*SIN(T)) TO CX+INT(18*COS(U)),CY+INT(30*SIN(U))
110 NEXT I:NEXT C:NEXT R
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Pinte um hexágono do meio com outra cor antes dos laços.

Arquivo: `200-desenhos-mc1000a/667-favo-de-mel.bas`

### 668. Estrela de Natal

A estrela de cinco pontas clássica, com o miolo marcado e raios curtos saindo das pontas.

```basic
10 REM ESTRELA DE NATAL
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 4
50 T=-1.57+2*3.14159*I/5
60 U=-1.57+2*3.14159*(I+2)/5
70 PLOT 64+INT(54*COS(T)),92+INT(80*SIN(T)) TO 64+INT(54*COS(U)),92+INT(80*SIN(U))
80 NEXT I
90 COLOR=3:CIRCLE 64,92,12
100 PLOT 64,168 TO 64,186
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Alongue a ponta de cima usando raio vertical 92 só no primeiro vértice.

Arquivo: `200-desenhos-mc1000a/668-estrela-de-natal.bas`

### 669. Losangos em fileira

Losangos deitados em três fileiras desencontradas: o padrão do tecido de tear e do piso de cerâmica.

```basic
10 REM LOSANGOS EM FILEIRA
20 NOBEEP
30 GR6
40 FOR R=0 TO 5
50 FOR C=0 TO 3-(R-INT(R/2)*2)
60 CX=16+C*32+(R-INT(R/2)*2)*16
70 CY=18+R*30
80 COLOR=1+((R+C)-INT((R+C)/3)*3)
90 PLOT CX,CY-13 TO CX+15,CY TO CX,CY+13 TO CX-15,CY TO CX,CY-13
100 NEXT C:NEXT R
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Losangos em pé: troque 15 por 10 e 13 por 18.

Arquivo: `200-desenhos-mc1000a/669-losangos-em-fileira.bas`

### 670. Cubo em perspectiva

Dois quadrados deslocados e ligados pelos cantos: o cubo transparente das aulas de desenho.

```basic
10 REM CUBO EM PERSPECTIVA
20 NOBEEP
30 HGR2
40 PLOT 70,60 TO 170,60 TO 170,160 TO 70,160 TO 70,60
50 PLOT 110,30 TO 210,30 TO 210,130 TO 110,130 TO 110,30
60 PLOT 70,60 TO 110,30
70 PLOT 170,60 TO 210,30
80 PLOT 170,160 TO 210,130
90 PLOT 70,160 TO 110,130
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Desloque o quadrado de trás para o outro lado e o cubo vira do avesso.

Arquivo: `200-desenhos-mc1000a/670-cubo-em-perspectiva.bas`

### 671. Pirâmide de degraus

Retângulos empilhados e cada vez mais estreitos formam a pirâmide asteca vista de frente, com a escada central.

```basic
10 REM PIRAMIDE DE DEGRAUS
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 7
50 W=60-I*7:Y=178-I*19
60 PLOT 64-W,Y TO 64+W,Y TO 64+W,Y-17 TO 64-W,Y-17 TO 64-W,Y
70 NEXT I
80 COLOR=3
90 PLOT 58,178 TO 58,44
100 PLOT 70,178 TO 70,44
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Faça 5 degraus mais altos: passo de Y igual a 28.

Arquivo: `200-desenhos-mc1000a/671-piramide-de-degraus.bas`

### 672. Seta que aponta

A seta grossa de placa de estrada, desenhada como polígono único de sete vértices dados em DATA.

```basic
10 REM SETA QUE APONTA
20 NOBEEP
30 GR6:COLOR=3
40 READ X,Y:PLOT X,Y
50 FOR I=1 TO 6
60 READ X,Y:PLOT TO X,Y
70 NEXT I
80 DATA 14,78,70,78,70,44,116,96
90 DATA 70,148,70,114,14,114
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Aponte para cima reescrevendo os DATA com x e y trocados de papel.

Arquivo: `200-desenhos-mc1000a/672-seta-que-aponta.bas`

### 673. Coração de polígono

Um coração feito só de retas curtas ligando pontos calculados: o mesmo coração do capítulo 3, agora facetado como joia.

```basic
10 REM CORACAO DE POLIGONO
20 NOBEEP
30 GR6:COLOR=3
40 FOR I=0 TO 23
50 T=2*3.14159*I/24
60 U=2*3.14159*(I+1)/24
70 X=64+54*SIN(T)*SIN(T)*SIN(T)
80 Y=92-54*(13*COS(T)-5*COS(2*T)-2*COS(3*T)-COS(4*T))/16
90 A=64+54*SIN(U)*SIN(U)*SIN(U)
100 B=92-54*(13*COS(U)-5*COS(2*U)-2*COS(3*U)-COS(4*U))/16
110 PLOT X,Y TO A,B
120 NEXT I
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Com I até 11 o coração vira pedra lapidada de 12 lados.

Arquivo: `200-desenhos-mc1000a/673-coracao-de-poligono.bas`

### 674. Bandeira triangular de festa

Bandeirinhas triangulares penduradas num fio curvo, alternando cores: a rua enfeitada para a festa junina.

```basic
10 REM BANDEIRA TRIANGULAR DE FESTA
20 NOBEEP
30 HGR2
40 FOR X=0 TO 255 STEP 4
50 Y=18+INT(26*SIN(3.14159*X/255))
60 PLOT X,Y
70 NEXT X
80 FOR I=0 TO 7
90 X=6+I*31:Y=18+INT(26*SIN(3.14159*(X+12)/255))
100 PLOT X,Y TO X+24,Y TO X+12,Y+34 TO X,Y
110 NEXT I
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Um segundo fio mais abaixo dobra a festa.

Arquivo: `200-desenhos-mc1000a/674-bandeira-triangular-de-festa.bas`

### 675. Torre de triângulos

Triângulos empilhados ponta a ponta, alternando a orientação, sobem como torre de cartas.

```basic
10 REM TORRE DE TRIANGULOS
20 NOBEEP
30 GR6
40 FOR I=0 TO 5
50 Y=182-I*30
60 COLOR=1+(I-INT(I/3)*3)
70 IF I-INT(I/2)*2=0 THEN PLOT 24,Y TO 104,Y TO 64,Y-28 TO 24,Y
80 IF I-INT(I/2)*2=1 THEN PLOT 24,Y-28 TO 104,Y-28 TO 64,Y TO 24,Y-28
90 NEXT I
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Estreite os triângulos a cada andar para a torre afunilar.

Arquivo: `200-desenhos-mc1000a/675-torre-de-triangulos.bas`

### 676. Engrenagem de polígono

Um polígono de muitos lados com raio alternado entre dois valores vira engrenagem de dentes retos.

```basic
10 REM ENGRENAGEM DE POLIGONO
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 47
50 T=2*3.14159*I/48
60 U=2*3.14159*(I+1)/48
70 R=52+(I-INT(I/2)*2)*14
80 S=52+((I+1)-INT((I+1)/2)*2)*14
90 PLOT 64+INT(R*0.72*COS(T)),96+INT(R*SIN(T)) TO 64+INT(S*0.72*COS(U)),96+INT(S*SIN(U))
100 NEXT I
110 CIRCLE 64,96,20
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Dentes mais fundos: troque 14 por 24.

Arquivo: `200-desenhos-mc1000a/676-engrenagem-de-poligono.bas`

### 677. Sol de triângulos

Triângulos longos em volta de um disco formam o sol das bandeiras e dos desenhos de criança, com geometria exata.

```basic
10 REM SOL DE TRIANGULOS
20 NOBEEP
30 GR6:COLOR=1
40 CIRCLE 64,96,34
50 FOR A=0 TO 11
60 T=A*3.14159/6
70 X=64+INT(26*COS(T-0.16)):Y=96+INT(36*SIN(T-0.16))
80 U=64+INT(60*COS(T)):V=96+INT(84*SIN(T))
90 PLOT X,Y TO U,V
100 PLOT U,V TO 64+INT(26*COS(T+0.16)),96+INT(36*SIN(T+0.16))
110 NEXT A
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Raios alternados longos e curtos: some (A resto 2)*20 ao 84.

Arquivo: `200-desenhos-mc1000a/677-sol-de-triangulos.bas`

### 678. Mosaico de triângulos

Triângulos retângulos encaixados em grade, cada um virado para um lado conforme a soma das coordenadas.

```basic
10 REM MOSAICO DE TRIANGULOS
20 NOBEEP
30 GR6
40 FOR R=0 TO 7
50 FOR C=0 TO 7
60 X=C*16:Y=R*24
70 COLOR=1+((R*3+C)-INT((R*3+C)/3)*3)
80 IF (R+C)-INT((R+C)/2)*2=0 THEN PLOT X,Y TO X+15,Y TO X,Y+23 TO X,Y
90 IF (R+C)-INT((R+C)/2)*2=1 THEN PLOT X+15,Y+23 TO X+15,Y TO X,Y+23 TO X+15,Y+23
100 NEXT C:NEXT R
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Use só duas cores e o mosaico vira tabuleiro diagonal.

Arquivo: `200-desenhos-mc1000a/678-mosaico-de-triangulos.bas`

### 679. Estrela cadente poligonal

Uma estrela de quatro pontas bem alongadas, como o brilho desenhado nas histórias em quadrinhos.

```basic
10 REM ESTRELA CADENTE POLIGONAL
20 NOBEEP
30 GR6:COLOR=1
40 PLOT 64,8 TO 74,82 TO 122,96 TO 74,110 TO 64,184 TO 54,110 TO 6,96 TO 54,82 TO 64,8
50 COLOR=3:CIRCLE 64,96,8
60 IF PEEK(285)=0 THEN GOTO 60
70 TEXT:BEEP:END
```

**Mexa aqui.** Encurte as pontas laterais para 100 e 28: brilho mais discreto.

Arquivo: `200-desenhos-mc1000a/679-estrela-cadente-poligonal.bas`

### 680. Polígono que encolhe girando

Um hexágono que encolhe e gira ao mesmo tempo desenha a espiral de lados retos do capítulo 3, agora com seis lados.

```basic
10 REM POLIGONO QUE ENCOLHE GIRANDO
20 NOBEEP
30 GR6:COLOR2=1
40 FOR K=0 TO 14
50 R=90-K*6:A=K*0.22
60 FOR I=0 TO 5
70 T=A+2*3.14159*I/6
80 U=A+2*3.14159*(I+1)/6
90 PLOT 64+INT(R*0.68*COS(T)),96+INT(R*SIN(T)) TO 64+INT(R*0.68*COS(U)),96+INT(R*SIN(U))
100 NEXT I:NEXT K
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Troque o hexágono por pentágono: I até 4, divisor 5.

Arquivo: `200-desenhos-mc1000a/680-poligono-que-encolhe-girando.bas`

## Capítulo 5 — Simetrias e caleidoscópios

### 881. Caleidoscópio de pontos

Um ponto sorteado é espelhado nos dois eixos e nas diagonais: oito cópias de cada sorteio fazem a renda.

```basic
10 REM CALEIDOSCOPIO DE PONTOS
20 NOBEEP
30 GR6
40 X=RND(-13)
50 FOR I=1 TO 160
60 A=INT(RND(1)*56):B=INT(RND(1)*56)
70 COLOR=1+INT(RND(1)*3)
80 PLOT 64+A,96+B:PLOT 64-A,96+B
90 PLOT 64+A,96-B:PLOT 64-A,96-B
100 PLOT 64+B,96+A:PLOT 64-B,96+A
110 PLOT 64+B,96-A:PLOT 64-B,96-A
120 NEXT I
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Limite B a 30 e a renda ganha um vazio em cruz no meio.

Arquivo: `200-desenhos-mc1000a/881-caleidoscopio-de-pontos.bas`

### 882. Espelho de curvas

Uma curva de seno desenhada e depois espelhada na horizontal e na vertical: quatro ondas viram flor.

```basic
10 REM ESPELHO DE CURVAS
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 6.28 STEP 0.05
50 X=INT(34+30*SIN(3*T)):Y=INT(50+40*COS(2*T))
60 PLOT X,Y:PLOT 127-X,Y
70 PLOT X,191-Y:PLOT 127-X,191-Y
80 NEXT T
90 IF PEEK(285)=0 THEN GOTO 90
100 TEXT:BEEP:END
```

**Mexa aqui.** Mude as frequências 3 e 2 para 5 e 3: flor mais miúda.

Arquivo: `200-desenhos-mc1000a/882-espelho-de-curvas.bas`

### 883. Renda de círculos espelhados

Círculos sorteados num quarto da tela e repetidos nos outros três quartos formam a toalha de renda da avó.

```basic
10 REM RENDA DE CIRCULOS ESPELHADOS
20 NOBEEP
30 GR6:COLOR2=1
40 X=RND(-29)
50 FOR I=1 TO 22
60 A=10+INT(RND(1)*44):B=12+INT(RND(1)*80)
70 R=3+INT(RND(1)*9)
80 CIRCLE A,B,R:CIRCLE 127-A,B,R
90 CIRCLE A,191-B,R:CIRCLE 127-A,191-B,R
100 NEXT I
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Sorteie também a cor de cada círculo.

Arquivo: `200-desenhos-mc1000a/883-renda-de-circulos-espelhados.bas`

### 884. Mandala de pétalas

Elipses giradas em torno do centro, cada uma desenhada ponto a ponto com a rotação aplicada às coordenadas.

```basic
10 REM MANDALA DE PETALAS
20 NOBEEP
30 GR6:COLOR=1
40 FOR P=0 TO 7
50 A=P*3.14159/4
60 FOR T=0 TO 6.28 STEP 0.12
70 U=34+26*COS(T):V=11*SIN(T)
80 X=64+INT(U*COS(A)-V*SIN(A)*0.72)
90 Y=96+INT((U*SIN(A)+V*COS(A))*1.35)
100 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
110 NEXT T:NEXT P
120 COLOR=3:CIRCLE 64,96,12
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Com 12 pétalas (P até 11, passo de ângulo menor) a mandala fecha.

Arquivo: `200-desenhos-mc1000a/884-mandala-de-petalas.bas`

### 885. Floco de neve

Seis braços com galhos laterais em ângulo, desenhados por rotação das coordenadas de um braço só.

```basic
10 REM FLOCO DE NEVE
20 NOBEEP
30 GR6:COLOR2=1
40 FOR B=0 TO 5
50 A=B*3.14159/3
60 FOR L=0 TO 80 STEP 4
70 X=64+INT(L*COS(A)*0.72):Y=96+INT(L*SIN(A))
80 PLOT X,Y
90 IF L>16 AND L-INT(L/16)*16=0 THEN GOSUB 120
100 NEXT L:NEXT B
110 GOTO 200
120 REM GALHOS
130 FOR S=-1 TO 1 STEP 2
140 FOR J=1 TO 22
150 U=L+J*0.7:V=S*J*0.7
160 X=64+INT((U*COS(A)-V*SIN(A))*0.72)
170 Y=96+INT(U*SIN(A)+V*COS(A))
180 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
190 NEXT J:NEXT S:RETURN
200 IF PEEK(285)=0 THEN GOTO 200
210 TEXT:BEEP:END
```

**Mexa aqui.** Galhos mais longos: J até 30.

Arquivo: `200-desenhos-mc1000a/885-floco-de-neve.bas`

### 886. Simetria de borboleta

Uma asa desenhada com curvas é espelhada para o outro lado do corpo: a borboleta simétrica por construção.

```basic
10 REM SIMETRIA DE BORBOLETA
20 NOBEEP
30 GR6:COLOR=2
40 FOR T=0 TO 6.28 STEP 0.06
50 X=INT(64+52*ABS(SIN(T))*(0.6+0.4*COS(2*T)))
60 Y=INT(96+78*SIN(T)*COS(T/2))
70 PLOT X,Y:PLOT 127-X,Y
80 NEXT T
90 COLOR=3
100 PLOT 64,40 TO 64,152
110 CIRCLE 64,34,6
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Troque ABS(SIN(T)) por SIN(T)*SIN(T) e a asa muda de contorno.

Arquivo: `200-desenhos-mc1000a/886-simetria-de-borboleta.bas`

### 887. Tapete de simetria quádrupla

Um motivo de retas num canto é copiado girando 90 graus de cada vez: o tapete persa reduzido a quatro giros.

```basic
10 REM TAPETE DE SIMETRIA QUADRUPLA
20 NOBEEP
30 GR6
40 FOR G=0 TO 3
50 COLOR=1+G-INT(G/3)*3
60 FOR I=0 TO 5
70 A=10+I*9:B=10+I*5
80 IF G=0 THEN PLOT A,B TO A+30,B+18
90 IF G=1 THEN PLOT 127-B,A TO 109-B,A+30
100 IF G=2 THEN PLOT 127-A,191-B TO 97-A,173-B
110 IF G=3 THEN PLOT B,191-A TO B+18,161-A
120 NEXT I:NEXT G
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Some um segundo motivo com outros deslocamentos.

Arquivo: `200-desenhos-mc1000a/887-tapete-de-simetria-quadrupla.bas`

### 888. Flor de simetria radial

Pétalas em forma de gota, repetidas doze vezes em volta do centro com rotação de coordenadas.

```basic
10 REM FLOR DE SIMETRIA RADIAL
20 NOBEEP
30 GR6:COLOR2=2
40 FOR P=0 TO 11
50 A=P*3.14159/6
60 FOR T=0 TO 3.14 STEP 0.1
70 U=16+58*SIN(T):V=13*SIN(2*T)
80 X=64+INT((U*COS(A)-V*SIN(A))*0.72)
90 Y=96+INT(U*SIN(A)+V*COS(A))
100 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
110 NEXT T:NEXT P
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Pétalas mais largas: V=20*SIN(2*T).

Arquivo: `200-desenhos-mc1000a/888-flor-de-simetria-radial.bas`

### 889. Grade de espelhos

Cada célula da grade guarda o mesmo desenho de diagonais, espelhado conforme a paridade da célula: o azulejo português.

```basic
10 REM GRADE DE ESPELHOS
20 NOBEEP
30 GR6:COLOR=2
40 FOR R=0 TO 5
50 FOR C=0 TO 3
60 X=C*32:Y=R*32
70 IF (R+C)-INT((R+C)/2)*2=0 THEN PLOT X,Y TO X+31,Y+31
80 IF (R+C)-INT((R+C)/2)*2=1 THEN PLOT X+31,Y TO X,Y+31
90 CIRCLE X+16,Y+16,7
100 NEXT C:NEXT R
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Troque o círculo por um losango em cada célula.

Arquivo: `200-desenhos-mc1000a/889-grade-de-espelhos.bas`

### 890. Coração espelhado

Metade de um coração desenhada com arcos e espelhada: a simetria garante o coração perfeito.

```basic
10 REM CORACAO ESPELHADO
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 3.14 STEP 0.05
50 X=INT(64+52*SIN(T)*SIN(T))
60 Y=INT(60+44*COS(T)-30*SIN(T))
70 PLOT X,Y:PLOT 127-X,Y
80 NEXT T
90 PLOT 12,92 TO 64,172 TO 115,92
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Ajuste os coeficientes e o coração engorda ou afina.

Arquivo: `200-desenhos-mc1000a/890-coracao-espelhado.bas`

### 891. Estrela de simetria oito

Um traço curvo repetido em oito direções por espelhos e trocas de eixo: a estrela de oito pontas da renda.

```basic
10 REM ESTRELA DE SIMETRIA OITO
20 NOBEEP
30 GR6:COLOR=1
40 FOR T=0 TO 1.57 STEP 0.04
50 A=INT(58*SIN(T)):B=INT(58*COS(T)*COS(T))
60 PLOT 64+A,96+B:PLOT 64-A,96+B
70 PLOT 64+A,96-B:PLOT 64-A,96-B
80 PLOT 64+B,96+A:PLOT 64-B,96+A
90 PLOT 64+B,96-A:PLOT 64-B,96-A
100 NEXT T
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Troque COS(T)*COS(T) por COS(2*T) e a ponta se bifurca.

Arquivo: `200-desenhos-mc1000a/891-estrela-de-simetria-oito.bas`

### 892. Caleidoscópio de retas

Retas sorteadas num triângulo e espelhadas seis vezes: o caleidoscópio de verdade, com sorteio de semente fixa.

```basic
10 REM CALEIDOSCOPIO DE RETAS
20 NOBEEP
30 GR6
40 X=RND(-53)
50 FOR I=1 TO 30
60 A=INT(RND(1)*54):B=INT(RND(1)*54)
70 C=INT(RND(1)*54):E=INT(RND(1)*54)
80 COLOR=1+INT(RND(1)*3)
90 PLOT 64+A,96+B TO 64+C,96+E
100 PLOT 64-A,96+B TO 64-C,96+E
110 PLOT 64+A,96-B TO 64+C,96-E
120 PLOT 64-A,96-B TO 64-C,96-E
130 NEXT I
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:BEEP:END
```

**Mexa aqui.** Outra semente, outro caleidoscópio: troque -53.

Arquivo: `200-desenhos-mc1000a/892-caleidoscopio-de-retas.bas`

### 893. Mandala de anéis e pontos

Anéis concêntricos com pontos sobre eles, em quantidades que dobram a cada anel: a mandala contada.

```basic
10 REM MANDALA DE ANEIS E PONTOS
20 NOBEEP
30 GR6
40 FOR R=1 TO 5
50 COLOR=1+(R-INT(R/3)*3)
60 CIRCLE 64,96,R*16
70 N=4*R
80 FOR I=0 TO N-1
90 T=2*3.14159*I/N
100 CIRCLE 64+INT(R*16*COS(T)),96+INT(R*16*SIN(T)),3
110 NEXT I:NEXT R
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Pontos viram círculos maiores nos anéis externos: raio R.

Arquivo: `200-desenhos-mc1000a/893-mandala-de-aneis-e-pontos.bas`

### 894. Simetria de translação

O mesmo motivo de arco repetido em fileira, deslocado sem girar: a barra decorativa das cerâmicas.

```basic
10 REM SIMETRIA DE TRANSLACAO
20 NOBEEP
30 HGR2
40 FOR I=0 TO 5
50 X=24+I*42
60 FOR T=0 TO 3.14 STEP 0.1
70 PLOT X+INT(19*COS(T)),120-INT(60*SIN(T))
80 NEXT T
90 PLOT X-19,120 TO X+19,120
100 CIRCLE X,140,8
110 NEXT I
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Alterne o arco para cima e para baixo: vira onda de arcos.

Arquivo: `200-desenhos-mc1000a/894-simetria-de-translacao.bas`

### 895. Espelho diagonal

Uma espiral desenhada e refletida na diagonal principal da tela: duas espirais se abraçando.

```basic
10 REM ESPELHO DIAGONAL
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 15 STEP 0.05
50 A=INT(4*T*COS(T)):B=INT(4*T*SIN(T))
60 X=64+A:Y=96+B
70 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
80 X=64+B:Y=96+A
90 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
100 NEXT T
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Reflexão no eixo vertical: troque o segundo X para 64-A.

Arquivo: `200-desenhos-mc1000a/895-espelho-diagonal.bas`

### 896. Rosácea de catedral

Círculos pequenos sobre um círculo grande, ligados ao centro: a rosácea gótica em versão de bolso.

```basic
10 REM ROSACEA DE CATEDRAL
20 NOBEEP
30 GR6:COLOR=2
40 CIRCLE 64,96,86
50 CIRCLE 64,96,76
60 FOR A=0 TO 11
70 T=A*3.14159/6
80 CX=64+INT(52*COS(T)):CY=96+INT(52*SIN(T))
90 CIRCLE CX,CY,20
100 PLOT 64,96 TO CX,CY
110 NEXT A
120 COLOR=1:CIRCLE 64,96,22
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Com 8 círculos maiores (raio 27) a rosácea fica românica.

Arquivo: `200-desenhos-mc1000a/896-rosacea-de-catedral.bas`

### 897. Padrão de escamas simétrico

Fileiras de semicírculos desencontradas e espelhadas no eixo vertical: escamas de peixe em ordem.

```basic
10 REM PADRAO DE ESCAMAS SIMETRICO
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=0 TO 7
50 Y=20+R*22
60 FOR C=0 TO 3-(R-INT(R/2)*2)
70 CX=16+C*32+(R-INT(R/2)*2)*16
80 FOR T=0 TO 3.14 STEP 0.15
90 PLOT CX+INT(15*COS(T)),Y+INT(15*SIN(T))
100 NEXT T:NEXT C:NEXT R
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Semicírculos para cima viram telhas de barro.

Arquivo: `200-desenhos-mc1000a/897-padrao-de-escamas-simetrico.bas`

### 898. Borboleta de Lissajous

A figura de Lissajous 1:2 com fase certa desenha uma borboleta de asas simétricas sem espelho nenhum.

```basic
10 REM BORBOLETA DE LISSAJOUS
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 6.28 STEP 0.03
50 X=INT(64+56*SIN(T))
60 Y=INT(96+80*SIN(2*T)*COS(T))
70 PLOT X,Y
80 NEXT T
90 PLOT 64,44 TO 64,148
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Some um segundo traço defasado para engrossar a asa.

Arquivo: `200-desenhos-mc1000a/898-borboleta-de-lissajous.bas`

### 899. Simetria do X e do O

Letras X e O alternadas em grade, cada uma simétrica nos dois eixos: o jogo da velha virado padrão de tecido.

```basic
10 REM SIMETRIA DO X E DO O
20 NOBEEP
30 GR6
40 FOR R=0 TO 3
50 FOR C=0 TO 3
60 X=16+C*32:Y=24+R*44
70 IF (R+C)-INT((R+C)/2)*2=0 THEN COLOR=3:PLOT X-11,Y-16 TO X+11,Y+16
80 IF (R+C)-INT((R+C)/2)*2=0 THEN PLOT X+11,Y-16 TO X-11,Y+16
90 IF (R+C)-INT((R+C)/2)*2=1 THEN COLOR=1:CIRCLE X,Y,15
100 NEXT C:NEXT R
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Troque o X por sinal de mais e o padrão acalma.

Arquivo: `200-desenhos-mc1000a/899-simetria-do-x-e-do-o.bas`

### 900. Caleidoscópio animado de paleta

Um caleidoscópio parado que troca de paleta a cada instante: a simetria é do desenho, o movimento é da cor. Aperte uma tecla para sair.

```basic
10 REM CALEIDOSCOPIO ANIMADO DE PALETA
20 NOBEEP
30 GR6
40 X=RND(-71)
50 FOR I=1 TO 90
60 A=INT(RND(1)*56):B=INT(RND(1)*80)
70 COLOR=1+INT(RND(1)*3)
80 CIRCLE 64+A,96+B,4:CIRCLE 64-A,96+B,4
90 CIRCLE 64+A,96-B,4:CIRCLE 64-A,96-B,4
100 NEXT I
110 FOR I=1 TO 400:NEXT I
120 COLOR2=1
130 FOR I=1 TO 400:NEXT I
140 COLOR=1
150 IF PEEK(285)=0 THEN GOTO 110
160 TEXT:BEEP:END
```

**Mexa aqui.** Acelere a troca diminuindo as esperas de 400 para 120.

Arquivo: `200-desenhos-mc1000a/900-caleidoscopio-animado-de-paleta.bas`

## Capítulo 6 — Paisagens

### 1101. Sol nascendo no mar

Sol semicircular sobre o horizonte, com o reflexo tremulando em traços curtos sobre a água.

```basic
10 REM SOL NASCENDO NO MAR
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 3.14 STEP 0.06
50 PLOT 64+INT(40*COS(T)),104-INT(40*SIN(T))
60 NEXT T
70 COLOR=2
80 PLOT 0,104 TO 127,104
90 X=RND(-3)
100 FOR I=1 TO 60
110 Y=110+INT(RND(1)*76)
120 W=6+INT(RND(1)*22)
130 X=64-W+INT(RND(1)*13)-6
140 PLOT X,Y TO X+W,Y
150 NEXT I
160 IF PEEK(285)=0 THEN GOTO 160
170 TEXT:BEEP:END
```

**Mexa aqui.** Sol se pondo: troque a paleta com COLOR2=3 no início.

Arquivo: `200-desenhos-mc1000a/1101-sol-nascendo-no-mar.bas`

### 1102. Montanhas em camadas

Três cordilheiras de senos somados, cada uma mais baixa e de outra cor: a profundidade feita de camadas.

```basic
10 REM MONTANHAS EM CAMADAS
20 NOBEEP
30 HGR2
40 FOR F=0 TO 2
50 B=58+F*36
60 FOR X=0 TO 255
70 Y=B+INT(22*SIN(X/23+F*2)+10*SIN(X/9+F))
80 PLOT X,Y
90 IF F=2 THEN PLOT X,Y+24
100 NEXT X:NEXT F
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Some um quarto seno de frequência alta para a serra ficar áspera.

Arquivo: `200-desenhos-mc1000a/1102-montanhas-em-camadas.bas`

### 1103. Campo de girassóis

Fileiras de girassóis cada vez menores rumo ao horizonte, com o sol no canto.

```basic
10 REM CAMPO DE GIRASSOIS
20 NOBEEP
30 GR6:COLOR=1:CIRCLE 108,26,14
40 FOR R=0 TO 4
50 Y=70+R*24:S=4+R*2
60 FOR C=0 TO 4
70 X=12+C*24+(R-INT(R/2)*2)*11
80 COLOR=2:PLOT X,Y+S*2 TO X,Y
90 COLOR=1:CIRCLE X,Y-S,S
100 COLOR=3:CIRCLE X,Y-S,2
110 NEXT C:NEXT R
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Troque o girassol por tulipa: círculo vira triângulo.

Arquivo: `200-desenhos-mc1000a/1103-campo-de-girassois.bas`

### 1104. Noite estrelada

Estrelas sorteadas com semente fixa, lua crescente e a silhueta de um morro com uma casinha acesa.

```basic
10 REM NOITE ESTRELADA
20 NOBEEP
30 GR6:COLOR=1
40 X=RND(-17)
50 FOR I=1 TO 130
60 PLOT INT(RND(1)*128),INT(RND(1)*120)
70 NEXT I
80 CIRCLE 100,34,16
90 COLOR=0:CIRCLE 108,28,14
100 COLOR=2
110 FOR X=0 TO 127
120 Y=150+INT(18*SIN(X/19))
130 PLOT X,Y TO X,191
140 NEXT X
150 COLOR=3
160 PLOT 24,138 TO 44,138 TO 44,154 TO 24,154 TO 24,138
170 PLOT 21,138 TO 34,126 TO 47,138
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Mais estrelas: I até 260, metade no alto da tela.

Arquivo: `200-desenhos-mc1000a/1104-noite-estrelada.bas`

### 1105. Rio entre margens

Um rio de curvas senoidais desce a tela entre margens de árvores pontilhadas.

```basic
10 REM RIO ENTRE MARGENS
20 NOBEEP
30 GR6:COLOR2=1
40 FOR Y=0 TO 191
50 X=64+INT(30*SIN(Y/26))
60 PLOT X-13,Y:PLOT X+13,Y
70 IF Y-INT(Y/6)*6=0 THEN PLOT X,Y
80 NEXT Y
90 COLOR2=2
100 X=RND(-23)
110 FOR I=1 TO 70
120 A=INT(RND(1)*128):B=INT(RND(1)*192)
130 IF ABS(A-(64+30*SIN(B/26)))>20 THEN CIRCLE A,B,3
140 NEXT I
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Rio mais largo: margens em X-20 e X+20.

Arquivo: `200-desenhos-mc1000a/1105-rio-entre-margens.bas`

### 1106. Deserto e dunas

Dunas de senos suaves, um cacto solitário e o sol a pino: o deserto em quatro cores.

```basic
10 REM DESERTO E DUNAS
20 NOBEEP
30 GR6:COLOR=1:CIRCLE 26,28,15
40 COLOR=3
50 FOR F=0 TO 2
60 B=104+F*30
70 FOR X=0 TO 127
80 Y=B+INT(12*SIN(X/17+F*2.4))
90 PLOT X,Y
100 NEXT X:NEXT F
110 COLOR=2
120 PLOT 92,168 TO 92,116
130 PLOT 92,138 TO 78,138 TO 78,122
140 PLOT 92,128 TO 106,128 TO 106,112
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Um segundo cacto menor ao fundo dá escala à cena.

Arquivo: `200-desenhos-mc1000a/1106-deserto-e-dunas.bas`

### 1107. Floresta de pinheiros

Pinheiros triangulares em três fileiras, os de trás menores: a floresta de cartão de Natal.

```basic
10 REM FLORESTA DE PINHEIROS
20 NOBEEP
30 GR6
40 FOR R=0 TO 2
50 B=78+R*44:H=44+R*16
60 FOR C=0 TO 3
70 X=16+C*28+(R-INT(R/2)*2)*12
80 COLOR=2
90 PLOT X-INT(H/5),B TO X,B-H TO X+INT(H/5),B TO X-INT(H/5),B
100 COLOR=3:PLOT X,B TO X,B+10
110 NEXT C:NEXT R
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Neve nos pinheiros: um triângulo menor em COLOR=1 no topo de cada um.

Arquivo: `200-desenhos-mc1000a/1107-floresta-de-pinheiros.bas`

### 1108. Praia com guarda-sol

Areia em faixa, mar com ondas e o guarda-sol listrado fincado na areia.

```basic
10 REM PRAIA COM GUARDA-SOL
20 NOBEEP
30 GR6:COLOR2=1
40 FOR Y=118 TO 191 STEP 7
50 FOR X=0 TO 127
60 PLOT X,Y+INT(3*SIN(X/8+Y))
70 NEXT X:NEXT Y
80 COLOR2=3
90 PLOT 0,104 TO 127,104
100 FOR R=40 TO 10 STEP -10
110 COLOR2=1+INT(R/10)-INT(INT(R/10)/3)*3
120 FOR T=0 TO 3.14 STEP 0.08
130 PLOT 44+INT(R*COS(T)),78-INT(R*SIN(T))
140 NEXT T:NEXT R
150 COLOR2=3:PLOT 44,78 TO 54,112
160 IF PEEK(285)=0 THEN GOTO 160
170 TEXT:BEEP:END
```

**Mexa aqui.** Ponha um barquinho no horizonte com dois triângulos.

Arquivo: `200-desenhos-mc1000a/1108-praia-com-guarda-sol.bas`

### 1109. Cidade ao entardecer

Prédios de alturas sorteadas com janelas acesas ao acaso: a cidade vista da janela do ônibus.

```basic
10 REM CIDADE AO ENTARDECER
20 NOBEEP
30 GR6
40 X=RND(-31)
50 X0=0
60 FOR B=1 TO 8
70 W=12+INT(RND(1)*10):H=50+INT(RND(1)*110):IF X0+W>126 THEN W=126-X0
80 COLOR=2
90 PLOT X0,191 TO X0,191-H TO X0+W,191-H TO X0+W,191
100 COLOR=1
110 FOR J=1 TO 14
120 A=X0+2+INT(RND(1)*(W-4))
130 Y=196-H+INT(RND(1)*(H-10))
140 IF Y<188 THEN PLOT A,Y
150 NEXT J
160 X0=X0+W+2
170 IF X0>112 THEN B=8
180 NEXT B
190 COLOR=3:CIRCLE 112,24,12
200 IF PEEK(285)=0 THEN GOTO 200
210 TEXT:BEEP:END
```

**Mexa aqui.** Janelas em grade regular em vez de sorteadas: cidade mais ordeira.

Arquivo: `200-desenhos-mc1000a/1109-cidade-ao-entardecer.bas`

### 1110. Vale com cachoeira

Dois morros e, entre eles, a cachoeira caindo em linhas verticais tremulantes até o lago.

```basic
10 REM VALE COM CACHOEIRA
20 NOBEEP
30 GR6:COLOR=2
40 FOR X=0 TO 44
50 Y=40+INT(70*SIN(3.14159*X/88))
60 PLOT X,Y TO X,191
70 NEXT X
80 FOR X=84 TO 127
90 Y=40+INT(70*SIN(3.14159*(127-X)/88))
100 PLOT X,Y TO X,191
110 NEXT X
120 COLOR=1
130 X=RND(-37)
140 FOR I=1 TO 46
150 A=50+INT(RND(1)*28)
160 PLOT A,58+INT(RND(1)*20) TO A,158
170 NEXT I
180 FOR Y=162 TO 186 STEP 6
190 PLOT 34,Y TO 94,Y
200 NEXT Y
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Espuma no pé da queda: círculos pequenos sorteados em y perto de 160.

Arquivo: `200-desenhos-mc1000a/1110-vale-com-cachoeira.bas`

### 1111. Estrada na planície

A estrada em perspectiva foge para o ponto de fuga, com postes diminuindo dos dois lados.

```basic
10 REM ESTRADA NA PLANICIE
20 NOBEEP
30 HGR2
40 PLOT 108,84 TO 30,191
50 PLOT 148,84 TO 226,191
60 PLOT 0,84 TO 255,84
70 FOR I=0 TO 6
80 Y=92+I*15:W=4+I*3
90 PLOT 128-W/4,Y TO 128+W/4,Y
100 NEXT I
110 FOR I=0 TO 4
120 Y=88+I*24:H=8+I*9
130 PLOT 96-I*16,Y TO 96-I*16,Y-H
140 PLOT 160+I*16,Y TO 160+I*16,Y-H
150 NEXT I
160 IF PEEK(285)=0 THEN GOTO 160
170 TEXT:BEEP:END
```

**Mexa aqui.** Curva na estrada: desloque o ponto de fuga para x=80.

Arquivo: `200-desenhos-mc1000a/1111-estrada-na-planicie.bas`

### 1112. Ilha com palmeira

Uma ilha de areia, o tronco curvo da palmeira e as folhas em arcos: o cartão-postal do náufrago.

```basic
10 REM ILHA COM PALMEIRA
20 NOBEEP
30 GR6:COLOR2=1
40 FOR T=0 TO 3.14 STEP 0.07
50 PLOT 64+INT(52*COS(T)),150+INT(18*SIN(T))
60 NEXT T
70 COLOR2=3
80 FOR I=0 TO 40
90 X=58+INT(I*I/60):Y=148-I
100 PLOT X,Y:PLOT X+2,Y
110 NEXT I
120 COLOR2=2
130 FOR A=0 TO 5
140 F=A*3.14159/3.4
150 FOR J=0 TO 34
160 X=84+INT(J*COS(F)):Y=106+INT(J*SIN(F))-INT(J*J/38)
170 IF X>=0 AND X<=127 AND Y>=0 THEN PLOT X,Y
180 NEXT J:NEXT A
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Um coco: dois círculos pequenos junto ao topo do tronco.

Arquivo: `200-desenhos-mc1000a/1112-ilha-com-palmeira.bas`

### 1113. Montanha nevada

O pico triangular com a neve desenhada em zigue-zague e pinheiros na base.

```basic
10 REM MONTANHA NEVADA
20 NOBEEP
30 GR6:COLOR=2
40 PLOT 8,182 TO 64,34 TO 120,182 TO 8,182
50 COLOR=1
60 PLOT 44,84 TO 54,72 TO 62,84 TO 70,70 TO 84,84
70 PLOT 64,34 TO 44,84
80 PLOT 64,34 TO 84,84
90 COLOR=3
100 FOR I=0 TO 5
110 X=12+I*21
120 PLOT X-7,188 TO X,168 TO X+7,188
130 NEXT I
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:BEEP:END
```

**Mexa aqui.** Um segundo pico menor atrás, deslocado para a esquerda.

Arquivo: `200-desenhos-mc1000a/1113-montanha-nevada.bas`

### 1114. Lago espelhado

Montanhas desenhadas e depois refletidas na água com tremulação: o espelho do lago ao amanhecer.

```basic
10 REM LAGO ESPELHADO
20 NOBEEP
30 GR6:COLOR=2
40 FOR X=0 TO 127
50 Y=88-INT(38*ABS(SIN(X/21)))
60 PLOT X,Y
70 NEXT X
80 COLOR=1
90 PLOT 0,92 TO 127,92
100 FOR X=0 TO 127 STEP 2
110 Y=96+INT(30*ABS(SIN(X/21))+3*SIN(X/3))
120 PLOT X,Y
130 NEXT X
140 COLOR=3:CIRCLE 104,26,13
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Reflexo mais fiel: tire o termo 3*SIN(X/3).

Arquivo: `200-desenhos-mc1000a/1114-lago-espelhado.bas`

### 1115. Campo arado

Sulcos em perspectiva convergindo para o horizonte, com o celeiro ao fundo.

```basic
10 REM CAMPO ARADO
20 NOBEEP
30 GR6:COLOR=3
40 FOR I=-4 TO 4
50 PLOT 64+I*3,86 TO 64+I*15,191
60 NEXT I
70 PLOT 0,86 TO 127,86
80 COLOR=1
90 PLOT 88,86 TO 88,62 TO 112,62 TO 112,86
100 PLOT 85,62 TO 100,48 TO 115,62
110 COLOR=3:CIRCLE 24,26,13
120 IF PEEK(285)=0 THEN GOTO 120
130 TEXT:BEEP:END
```

**Mexa aqui.** Fileiras de plantinhas sobre os sulcos: pontos ao longo das retas.

Arquivo: `200-desenhos-mc1000a/1115-campo-arado.bas`

### 1116. Farol na costa

O farol listrado sobre as pedras, com o feixe de luz varrendo o mar em leque.

```basic
10 REM FAROL NA COSTA
20 NOBEEP
30 GR6:COLOR=1
40 FOR I=0 TO 4
50 Y=150-I*22:W=17-I*2
60 COLOR=1+(I-INT(I/2)*2)*2
70 PLOT 30-W,Y TO 30+W,Y TO 30+W-2,Y-20 TO 30-W+2,Y-20 TO 30-W,Y
80 NEXT I
90 COLOR=3:CIRCLE 30,34,8
100 COLOR=1
110 FOR A=-3 TO 3
120 PLOT 38,34 TO 127,34+A*11
130 NEXT A
140 COLOR=2
150 FOR Y=160 TO 186 STEP 8
160 FOR X=0 TO 127 STEP 3
170 PLOT X,Y+INT(2*SIN(X/7+Y))
180 NEXT X:NEXT Y
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Feixe para o outro lado: troque o destino x=127 por x=0 e a origem.

Arquivo: `200-desenhos-mc1000a/1116-farol-na-costa.bas`

### 1117. Vila de casinhas

Casinhas de tamanhos e cores variados ao longo de uma rua, com fumaça saindo das chaminés em espiral.

```basic
10 REM VILA DE CASINHAS
20 NOBEEP
30 GR6
40 X=RND(-43)
50 FOR I=0 TO 3
60 X=4+I*31:H=34+INT(RND(1)*22)
70 COLOR=1+(I-INT(I/3)*3)
80 PLOT X,168 TO X,168-H TO X+26,168-H TO X+26,168
90 PLOT X-3,168-H TO X+13,148-H TO X+29,168-H
100 COLOR=3
110 PLOT X+10,168 TO X+10,150 TO X+17,150 TO X+17,168
120 NEXT I
130 COLOR=2
140 FOR T=0 TO 9 STEP 0.2
150 PLOT INT(26+2.2*T*COS(T)),INT(104-7*T)
160 NEXT T
170 PLOT 0,168 TO 127,168
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Janelas acesas: quadradinhos em COLOR=1 dentro de cada casa.

Arquivo: `200-desenhos-mc1000a/1117-vila-de-casinhas.bas`

### 1118. Aurora boreal

Cortinas de luz ondulantes descendo do céu sobre a neve: senos de amplitude variável em três camadas.

```basic
10 REM AURORA BOREAL
20 NOBEEP
30 GR6
40 FOR F=0 TO 2
50 COLOR=1+F
60 FOR X=0 TO 127
70 Y=26+F*26+INT(16*SIN(X/13+F*2))
80 FOR J=0 TO 26 STEP 3
90 PLOT X,Y+J
100 NEXT J:NEXT X:NEXT F
110 COLOR=1
120 PLOT 0,178 TO 127,178
130 FOR I=0 TO 4
140 X=12+I*26
150 PLOT X-8,178 TO X,152 TO X+8,178
160 NEXT I
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:BEEP:END
```

**Mexa aqui.** Cortinas mais transparentes: passo vertical 5 em vez de 3.

Arquivo: `200-desenhos-mc1000a/1118-aurora-boreal.bas`

### 1119. Ponte sobre o rio

A ponte suspensa com torres e cabos em catenária aproximada por parábola, sobre o rio de traços.

```basic
10 REM PONTE SOBRE O RIO
20 NOBEEP
30 HGR2
40 PLOT 0,120 TO 255,120
50 PLOT 52,120 TO 52,36
60 PLOT 204,120 TO 204,36
70 FOR X=52 TO 204
80 Y=36+INT(58*((X-128)/76)*((X-128)/76))
90 PLOT X,Y
100 IF X-INT(X/16)*16=0 THEN PLOT X,Y TO X,120
110 NEXT X
120 FOR X=0 TO 52
130 PLOT X,64+INT(56*(1-X/52)*(1-X/52))
140 NEXT X
150 FOR X=204 TO 255
160 PLOT X,64+INT(56*((X-204)/51)*((X-204)/51))
170 NEXT X
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Um barquinho passando sob o vão central.

Arquivo: `200-desenhos-mc1000a/1119-ponte-sobre-o-rio.bas`

### 1120. Jardim de tulipas

Tulipas em três fileiras com caules curvos e folhas: o jardim holandês em versão de bolso.

```basic
10 REM JARDIM DE TULIPAS
20 NOBEEP
30 GR6
40 FOR R=0 TO 2
50 B=176-R*34
60 FOR C=0 TO 3
70 X=16+C*30+(R-INT(R/2)*2)*14
80 COLOR=2
90 FOR J=0 TO 26
100 PLOT X+INT(4*SIN(J/7)),B-J
110 NEXT J
120 COLOR=1+(C-INT(C/3)*3)
130 PLOT X-7,B-26 TO X-7,B-42 TO X,B-34 TO X+7,B-42 TO X+7,B-26 TO X-7,B-26
140 NEXT C:NEXT R
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Tulipas de uma cor só por fileira: use R no lugar de C.

Arquivo: `200-desenhos-mc1000a/1120-jardim-de-tulipas.bas`

## Capítulo 7 — Objetos

### 1321. Casa com jardim

A casa de desenho infantil levada a sério: telhado, porta, janelas, chaminé e a cerca do jardim.

```basic
10 REM CASA COM JARDIM
20 NOBEEP
30 GR6:COLOR=1
40 PLOT 28,168 TO 28,92 TO 100,92 TO 100,168 TO 28,168
50 COLOR=3
60 PLOT 20,92 TO 64,48 TO 108,92
70 PLOT 84,66 TO 84,44 TO 96,44 TO 96,78
80 COLOR=2
90 PLOT 56,168 TO 56,128 TO 72,128 TO 72,168
100 PLOT 36,106 TO 50,106 TO 50,120 TO 36,120 TO 36,106
110 PLOT 78,106 TO 92,106 TO 92,120 TO 78,120 TO 78,106
120 COLOR=1
130 FOR I=0 TO 9
140 X=4+I*13
150 PLOT X,186 TO X,174
160 NEXT I
170 PLOT 0,180 TO 127,180
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Fumaça na chaminé com a espiral do desenho 97.

Arquivo: `200-desenhos-mc1000a/1321-casa-com-jardim.bas`

### 1322. Barco a vela

Casco em trapézio, mastro e duas velas triangulares sobre ondas curtas.

```basic
10 REM BARCO A VELA
20 NOBEEP
30 GR6:COLOR=3
40 PLOT 24,140 TO 104,140 TO 90,164 TO 38,164 TO 24,140
50 COLOR=1
60 PLOT 64,140 TO 64,36
70 PLOT 64,40 TO 64,132 TO 100,132 TO 64,40
80 COLOR=2
90 PLOT 60,52 TO 60,132 TO 30,132 TO 60,52
100 COLOR=1
110 FOR Y=174 TO 188 STEP 7
120 FOR X=0 TO 127 STEP 4
130 PLOT X,Y+INT(2*SIN(X/6+Y))
140 NEXT X:NEXT Y
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Uma bandeirinha no topo do mastro.

Arquivo: `200-desenhos-mc1000a/1322-barco-a-vela.bas`

### 1323. Foguete

Corpo em ogiva desenhado com arcos, janela redonda, aletas e a chama em zigue-zague.

```basic
10 REM FOGUETE
20 NOBEEP
30 GR6:COLOR=1
40 FOR T=0 TO 3.14 STEP 0.08
50 PLOT 64+INT(22*SIN(T)),30+INT(96*(1-COS(T))/2)
60 PLOT 64-INT(22*SIN(T)),30+INT(96*(1-COS(T))/2)
70 NEXT T
80 PLOT 42,126 TO 42,142 TO 86,142 TO 86,126
90 COLOR=2:CIRCLE 64,74,11
100 COLOR=3
110 PLOT 42,118 TO 24,152 TO 42,152
120 PLOT 86,118 TO 104,152 TO 86,152
130 FOR I=0 TO 4
140 Y=148+I*8
150 PLOT 52,Y TO 64,Y+7 TO 76,Y
160 NEXT I
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:BEEP:END
```

**Mexa aqui.** Estrelas ao redor com pontos sorteados de semente fixa.

Arquivo: `200-desenhos-mc1000a/1323-foguete.bas`

### 1324. Luminária de mesa

Abajur em trapézio, haste, base e os raios de luz saindo em leque para baixo.

```basic
10 REM LUMINARIA DE MESA
20 NOBEEP
30 GR6:COLOR=1
40 PLOT 38,66 TO 90,66 TO 78,30 TO 50,30 TO 38,66
50 COLOR=3
60 PLOT 64,66 TO 64,150
70 PLOT 40,162 TO 88,162 TO 78,150 TO 50,150 TO 40,162
80 COLOR=1
90 FOR A=-3 TO 3
100 PLOT 64+A*8,72 TO 64+A*17,128
110 NEXT A
120 CIRCLE 64,52,7
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Abajur de outro formato: troque o trapézio por semicírculo.

Arquivo: `200-desenhos-mc1000a/1324-luminaria-de-mesa.bas`

### 1325. Guarda-chuva aberto

Copa em arcos de festão, cabo curvo e gotas de chuva em volta.

```basic
10 REM GUARDA-CHUVA ABERTO
20 NOBEEP
30 GR6:COLOR=3
40 FOR T=0 TO 3.14 STEP 0.06
50 PLOT 64+INT(56*COS(T)),84-INT(52*SIN(T))
60 NEXT T
70 FOR I=0 TO 3
80 CX=22+I*28
90 FOR T=0 TO 3.14 STEP 0.2
100 PLOT CX+INT(14*COS(T)),84+INT(9*SIN(T))
110 NEXT T:NEXT I
120 COLOR=1
130 PLOT 64,32 TO 64,148
140 FOR T=0 TO 3.14 STEP 0.2
150 PLOT 64+INT(12*COS(T)),148+INT(12*SIN(T))
160 NEXT T
170 COLOR=2
180 X=RND(-47)
190 FOR I=1 TO 40
200 A=INT(RND(1)*120):B=100+INT(RND(1)*84)
210 PLOT A,B TO A+2,B+7
220 NEXT I
230 IF PEEK(285)=0 THEN GOTO 230
240 TEXT:BEEP:END
```

**Mexa aqui.** Copa listrada com arcos internos de raio menor.

Arquivo: `200-desenhos-mc1000a/1325-guarda-chuva-aberto.bas`

### 1326. Peixe

Corpo em duas curvas que se encontram, cauda triangular, olho e bolhas subindo.

```basic
10 REM PEIXE
20 NOBEEP
30 GR6:COLOR=1
40 FOR T=0 TO 6.28 STEP 0.07
50 X=INT(58+44*COS(T))
60 Y=INT(100+30*SIN(T)*(0.55+0.45*COS(T)))
70 PLOT X,Y
80 NEXT T
90 COLOR=3
100 PLOT 100,100 TO 122,74 TO 122,126 TO 100,100
110 COLOR=2:CIRCLE 34,92,4
120 FOR I=0 TO 3
130 CIRCLE 26-I*3,72-I*16,3+I
140 NEXT I
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Escamas: arcos pequenos repetidos dentro do corpo.

Arquivo: `200-desenhos-mc1000a/1326-peixe.bas`

### 1327. Pássaro no galho

Corpo oval inclinado, cabeça, bico, asa em arco e o galho com folhas.

```basic
10 REM PASSARO NO GALHO
20 NOBEEP
30 GR6:COLOR=2
40 FOR T=0 TO 6.28 STEP 0.08
50 X=INT(58+34*COS(T)):Y=INT(104+24*SIN(T)-10*COS(T))
60 PLOT X,Y
70 NEXT T
80 CIRCLE 92,78,15
90 COLOR=1
100 PLOT 106,78 TO 122,84 TO 106,88
110 CIRCLE 96,74,3
120 COLOR=3
130 FOR T=0 TO 3.14 STEP 0.12
140 PLOT 58+INT(24*COS(T)),104-INT(15*SIN(T))
150 NEXT T
160 PLOT 8,150 TO 120,132
170 PLOT 52,128 TO 48,142
180 PLOT 76,122 TO 74,136
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Um segundo pássaro menor, espelhado, no mesmo galho.

Arquivo: `200-desenhos-mc1000a/1327-passaro-no-galho.bas`

### 1328. Carro

Carroceria em polígono, janelas, rodas com calotas e a estrada embaixo.

```basic
10 REM CARRO
20 NOBEEP
30 HGR2
40 PLOT 26,128 TO 26,104 TO 66,100 TO 92,70 TO 160,70 TO 190,100 TO 230,106 TO 230,128
50 PLOT 26,128 TO 62,128
60 PLOT 98,128 TO 158,128
70 PLOT 194,128 TO 230,128
80 CIRCLE 80,128,18:CIRCLE 176,128,18
90 CIRCLE 80,128,8:CIRCLE 176,128,8
100 PLOT 100,78 TO 100,98 TO 150,98 TO 128,78 TO 100,78
110 PLOT 0,148 TO 255,148
120 FOR X=8 TO 240 STEP 32
130 PLOT X,160 TO X+18,160
140 NEXT X
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Farol aceso: leque de retas saindo da frente.

Arquivo: `200-desenhos-mc1000a/1328-carro.bas`

### 1329. Trem

Locomotiva com chaminé soltando fumaça, vagão e trilhos com dormentes.

```basic
10 REM TREM
20 NOBEEP
30 HGR2
40 PLOT 30,122 TO 30,84 TO 120,84 TO 120,122
50 PLOT 120,122 TO 120,62 TO 164,62 TO 164,122
60 PLOT 44,84 TO 44,58 TO 62,58 TO 62,84
70 CIRCLE 56,130,14:CIRCLE 96,130,14:CIRCLE 142,130,14
80 PLOT 176,122 TO 176,78 TO 238,78 TO 238,122
90 CIRCLE 196,130,12:CIRCLE 222,130,12
100 PLOT 0,146 TO 255,146
110 FOR X=6 TO 250 STEP 18
120 PLOT X,152 TO X,140
130 NEXT X
140 FOR I=0 TO 3
150 CIRCLE 53-I*6,44-I*11,6+I*3
160 NEXT I
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:BEEP:END
```

**Mexa aqui.** Mais vagões, cada vez menores, fugindo para a direita.

Arquivo: `200-desenhos-mc1000a/1329-trem.bas`

### 1330. Castelo

Torres com ameias, portão em arco, bandeiras e a ponte levadiça sobre o fosso.

```basic
10 REM CASTELO
20 NOBEEP
30 GR6:COLOR=2
40 PLOT 34,168 TO 34,84 TO 94,84 TO 94,168
50 PLOT 14,168 TO 14,64 TO 34,64
60 PLOT 94,64 TO 114,64 TO 114,168
70 FOR I=0 TO 4
80 X=16+I*24
90 PLOT X,64 TO X,52 TO X+10,52 TO X+10,64
100 NEXT I
110 COLOR=3
120 PLOT 52,168 TO 52,132
130 FOR T=0 TO 3.14 STEP 0.15
140 PLOT 64+INT(12*COS(T)),132-INT(12*SIN(T))
150 NEXT T
160 PLOT 76,132 TO 76,168
170 PLOT 24,52 TO 24,34 TO 40,39 TO 24,44
180 PLOT 104,52 TO 104,34 TO 120,39 TO 104,44
190 COLOR=1
200 PLOT 0,180 TO 127,180
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Janelinhas estreitas nas torres, em COLOR=1.

Arquivo: `200-desenhos-mc1000a/1330-castelo.bas`

### 1331. Pipa de papel

Losango da pipa com a cruz das varetas e a rabiola ondulante com lacinhos.

```basic
10 REM PIPA DE PAPEL
20 NOBEEP
30 GR6:COLOR=3
40 PLOT 64,18 TO 102,66 TO 64,118 TO 26,66 TO 64,18
50 COLOR=1
60 PLOT 64,18 TO 64,118
70 PLOT 26,66 TO 102,66
80 COLOR=2
90 FOR J=0 TO 66
100 X=64+INT(16*SIN(J/8)):Y=118+J
110 PLOT X,Y
120 IF J-INT(J/12)*12=0 AND J>0 THEN PLOT X-7,Y-4 TO X+7,Y+4:PLOT X+7,Y-4 TO X-7,Y+4
130 NEXT J
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:BEEP:END
```

**Mexa aqui.** Pipa de outro formato: losango mais largo que largo.

Arquivo: `200-desenhos-mc1000a/1331-pipa-de-papel.bas`

### 1332. Balão de ar quente

Envelope em faixas verticais curvas, cesto e cordas: o balão sobre o campo.

```basic
10 REM BALAO DE AR QUENTE
20 NOBEEP
30 GR6
40 FOR I=-3 TO 3
50 COLOR=1+ABS(I)-INT(ABS(I)/3)*3
60 FOR T=0 TO 6.28 STEP 0.09
70 X=64+INT((14+ABS(I)*13)*SIN(T)*0.9)
80 Y=70+INT(52*COS(T))
90 IF I=0 OR X>=64 THEN PLOT 64+(X-64)*SGN(I+0.1),Y
100 NEXT T:NEXT I
110 COLOR=3
120 PLOT 48,116 TO 56,140
130 PLOT 80,116 TO 72,140
140 PLOT 54,140 TO 74,140 TO 74,156 TO 54,156 TO 54,140
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Faixas horizontais em vez de verticais: troque o laço externo.

Arquivo: `200-desenhos-mc1000a/1332-balao-de-ar-quente.bas`

### 1333. Farol de mesa antigo

O lampião de querosene: vidro em curva, chama, alça e base larga.

```basic
10 REM FAROL DE MESA ANTIGO
20 NOBEEP
30 GR6:COLOR=1
40 FOR T=0 TO 6.28 STEP 0.08
50 X=INT(64+26*SIN(T)*(0.7+0.3*COS(T)))
60 Y=INT(92+44*COS(T))
70 PLOT X,Y
80 NEXT T
90 COLOR=3
100 FOR T=0 TO 6.28 STEP 0.15
110 PLOT 64+INT(8*SIN(T)),100+INT(18*COS(T))
120 NEXT T
130 COLOR=2
140 PLOT 44,140 TO 84,140 TO 90,160 TO 38,160 TO 44,140
150 PLOT 52,48 TO 52,34 TO 76,34 TO 76,48
160 FOR T=0 TO 3.14 STEP 0.12
170 PLOT 64+INT(24*COS(T)),34-INT(20*SIN(T))
180 NEXT T
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Raios de luz em volta do vidro, como na luminária.

Arquivo: `200-desenhos-mc1000a/1333-farol-de-mesa-antigo.bas`

### 1334. Ponte de arco

Um arco único de pedra com o tabuleiro e os postes, sobre o rio.

```basic
10 REM PONTE DE ARCO
20 NOBEEP
30 HGR2
40 PLOT 0,92 TO 255,92
50 FOR T=0 TO 3.14 STEP 0.05
60 PLOT 128+INT(96*COS(T)),150-INT(52*SIN(T))
70 PLOT 128+INT(78*COS(T)),150-INT(40*SIN(T))
80 NEXT T
90 FOR I=0 TO 6
100 X=44+I*28
110 PLOT X,92 TO X,76
120 NEXT I
130 PLOT 36,76 TO 220,76
140 FOR Y=162 TO 184 STEP 8
150 FOR X=0 TO 255 STEP 5
160 PLOT X,Y+INT(2*SIN(X/9+Y))
170 NEXT X:NEXT Y
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Um barquinho sob o arco, como no desenho da ponte suspensa.

Arquivo: `200-desenhos-mc1000a/1334-ponte-de-arco.bas`

### 1335. Moinho de vento

Torre afunilada, quatro pás em X com grades e a porta na base.

```basic
10 REM MOINHO DE VENTO
20 NOBEEP
30 GR6:COLOR=1
40 PLOT 44,180 TO 54,84 TO 74,84 TO 84,180 TO 44,180
50 COLOR=3
60 FOR A=0 TO 3
70 T=0.78+A*1.57
80 X=64+INT(52*COS(T)):Y=66+INT(52*SIN(T))
90 PLOT 64,66 TO X,Y
100 PLOT X,Y TO X+INT(16*COS(T+1.57)),Y+INT(16*SIN(T+1.57))
110 NEXT A
120 CIRCLE 64,66,6
130 COLOR=2
140 PLOT 58,180 TO 58,152 TO 70,152 TO 70,180
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Pás giradas de outro ângulo: some 0.4 ao T inicial.

Arquivo: `200-desenhos-mc1000a/1335-moinho-de-vento.bas`

### 1336. Árvore frondosa

Tronco que se bifurca em galhos calculados e a copa em círculos sobrepostos.

```basic
10 REM ARVORE FRONDOSA
20 NOBEEP
30 GR6:COLOR=3
40 PLOT 60,186 TO 62,128
50 PLOT 68,186 TO 66,128
60 PLOT 63,140 TO 38,104
70 PLOT 65,136 TO 92,100
80 PLOT 64,128 TO 64,92
90 COLOR=2
100 CIRCLE 64,72,36:CIRCLE 36,96,24
110 CIRCLE 92,96,24:CIRCLE 64,104,28
120 COLOR=1
130 X=RND(-59)
140 FOR I=1 TO 26
150 A=30+INT(RND(1)*68):B=44+INT(RND(1)*76)
160 CIRCLE A,B,3
170 NEXT I
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Frutas vermelhas: os círculos pequenos em COLOR=3.

Arquivo: `200-desenhos-mc1000a/1336-arvore-frondosa.bas`

### 1337. Vaso de flores

Vaso em trapézio curvo, caules e três flores de pétalas em círculo.

```basic
10 REM VASO DE FLORES
20 NOBEEP
30 GR6:COLOR=3
40 PLOT 44,128 TO 84,128 TO 78,178 TO 50,178 TO 44,128
50 PLOT 40,118 TO 88,118 TO 88,128 TO 40,128
60 COLOR=2
70 PLOT 64,118 TO 40,66
80 PLOT 64,118 TO 64,52
90 PLOT 64,118 TO 88,66
100 FOR F=0 TO 2
110 CX=40+F*24:CY=60-ABS(F-1)*-6
120 COLOR=1+(F-INT(F/3)*3)
130 FOR A=0 TO 5
140 T=A*3.14159/3
150 CIRCLE CX+INT(11*COS(T)),CY+INT(11*SIN(T)),8
160 NEXT A
170 COLOR=3:CIRCLE CX,CY,5
180 NEXT F
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Cinco flores menores em leque.

Arquivo: `200-desenhos-mc1000a/1337-vaso-de-flores.bas`

### 1338. Chave antiga

O anel, o cano e os dentes da chave de porta de fazenda, em tamanho de cartaz.

```basic
10 REM CHAVE ANTIGA
20 NOBEEP
30 HGR2
40 CIRCLE 62,96,44
50 CIRCLE 62,96,32
60 PLOT 102,88 TO 226,88
70 PLOT 102,104 TO 226,104
80 PLOT 196,104 TO 196,136 TO 212,136 TO 212,104
90 PLOT 220,104 TO 220,128 TO 234,128
100 PLOT 234,128 TO 234,104
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Dentes dos dois lados: chave de cofre.

Arquivo: `200-desenhos-mc1000a/1338-chave-antiga.bas`

### 1339. Relógio de bolso

Caixa redonda, coroa e argola no topo, mostrador com marcas e ponteiros.

```basic
10 REM RELOGIO DE BOLSO
20 NOBEEP
30 GR6:COLOR=1
40 CIRCLE 64,108,66
50 CIRCLE 64,108,58
60 CIRCLE 64,30,12
70 PLOT 56,42 TO 56,50
80 PLOT 72,42 TO 72,50
90 FOR A=0 TO 11
100 T=A*3.14159/6
110 PLOT 64+INT(48*COS(T)),108+INT(48*SIN(T)) TO 64+INT(56*COS(T)),108+INT(56*SIN(T))
120 NEXT A
130 COLOR=3
140 PLOT 64,108 TO 64,66
150 PLOT 64,108 TO 94,122
160 CIRCLE 64,108,4
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:BEEP:END
```

**Mexa aqui.** Corrente saindo da argola em arcos pequenos.

Arquivo: `200-desenhos-mc1000a/1339-relogio-de-bolso.bas`

### 1340. Televisão antiga

Caixa com tela, antenas em V, botões e a imagem de um círculo de teste na tela.

```basic
10 REM TELEVISAO ANTIGA
20 NOBEEP
30 GR6:COLOR=2
40 PLOT 18,64 TO 110,64 TO 110,156 TO 18,156 TO 18,64
50 COLOR=1
60 PLOT 28,74 TO 88,74 TO 88,146 TO 28,146 TO 28,74
70 CIRCLE 58,110,26
80 PLOT 28,110 TO 88,110
90 COLOR=3
100 CIRCLE 99,84,5:CIRCLE 99,102,5
110 PLOT 94,122 TO 104,122
120 PLOT 94,132 TO 104,132
130 COLOR=1
140 PLOT 64,64 TO 30,16
150 PLOT 64,64 TO 98,16
160 PLOT 38,168 TO 90,168
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:BEEP:END
```

**Mexa aqui.** Na tela, a paisagem do desenho 81 em miniatura.

Arquivo: `200-desenhos-mc1000a/1340-televisao-antiga.bas`

## Capítulo 8 — Letras e números grandes

### 1541. Letra A em blocos cheios

A letra A ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em blocos cheios. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA A EM BLOCOS CHEIOS
20 NOBEEP
30 GR6:COLOR=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 10
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "01110"
160 DATA "10001"
170 DATA "10001"
180 DATA "11111"
190 DATA "10001"
200 DATA "10001"
210 DATA "10001"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1541-letra-a-em-blocos-cheios.bas`

### 1542. Letra B em círculos

A letra B ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em círculos. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA B EM CIRCULOS
20 NOBEEP
30 GR6:COLOR2=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 CIRCLE X+6,Y+6,7
120 CIRCLE X+6,Y+6,3
130 RETURN
140 DATA "11110"
150 DATA "10001"
160 DATA "10001"
170 DATA "11110"
180 DATA "10001"
190 DATA "10001"
200 DATA "11110"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1542-letra-b-em-circulos.bas`

### 1543. Letra C em contorno

A letra C ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em contorno. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA C EM CONTORNO
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 PLOT X,Y TO X+12,Y TO X+12,Y+12 TO X,Y+12 TO X,Y
120 PLOT X+3,Y+3 TO X+9,Y+9
130 RETURN
140 DATA "01110"
150 DATA "10001"
160 DATA "10000"
170 DATA "10000"
180 DATA "10000"
190 DATA "10001"
200 DATA "01110"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1543-letra-c-em-contorno.bas`

### 1544. Letra D em pontos grandes

A letra D ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em pontos grandes. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA D EM PONTOS GRANDES
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 3
120 PLOT X,Y+J:PLOT X+6,Y+J:PLOT X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "11100"
160 DATA "10010"
170 DATA "10001"
180 DATA "10001"
190 DATA "10001"
200 DATA "10010"
210 DATA "11100"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1544-letra-d-em-pontos-grandes.bas`

### 1545. Letra E em listras

A letra E ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em listras. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA E EM LISTRAS
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 4
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "11111"
160 DATA "10000"
170 DATA "10000"
180 DATA "11110"
190 DATA "10000"
200 DATA "10000"
210 DATA "11111"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1545-letra-e-em-listras.bas`

### 1546. Letra F em blocos cheios

A letra F ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em blocos cheios. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA F EM BLOCOS CHEIOS
20 NOBEEP
30 GR6:COLOR=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 10
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "11111"
160 DATA "10000"
170 DATA "10000"
180 DATA "11110"
190 DATA "10000"
200 DATA "10000"
210 DATA "10000"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1546-letra-f-em-blocos-cheios.bas`

### 1547. Letra G em círculos

A letra G ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em círculos. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA G EM CIRCULOS
20 NOBEEP
30 GR6:COLOR2=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 CIRCLE X+6,Y+6,7
120 CIRCLE X+6,Y+6,3
130 RETURN
140 DATA "01110"
150 DATA "10001"
160 DATA "10000"
170 DATA "10111"
180 DATA "10001"
190 DATA "10001"
200 DATA "01111"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1547-letra-g-em-circulos.bas`

### 1548. Letra H em contorno

A letra H ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em contorno. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA H EM CONTORNO
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 PLOT X,Y TO X+12,Y TO X+12,Y+12 TO X,Y+12 TO X,Y
120 PLOT X+3,Y+3 TO X+9,Y+9
130 RETURN
140 DATA "10001"
150 DATA "10001"
160 DATA "10001"
170 DATA "11111"
180 DATA "10001"
190 DATA "10001"
200 DATA "10001"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1548-letra-h-em-contorno.bas`

### 1549. Letra I em pontos grandes

A letra I ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em pontos grandes. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA I EM PONTOS GRANDES
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 3
120 PLOT X,Y+J:PLOT X+6,Y+J:PLOT X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "01110"
160 DATA "00100"
170 DATA "00100"
180 DATA "00100"
190 DATA "00100"
200 DATA "00100"
210 DATA "01110"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1549-letra-i-em-pontos-grandes.bas`

### 1550. Letra J em listras

A letra J ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em listras. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA J EM LISTRAS
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 4
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "00111"
160 DATA "00010"
170 DATA "00010"
180 DATA "00010"
190 DATA "00010"
200 DATA "10010"
210 DATA "01100"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1550-letra-j-em-listras.bas`

### 1551. Letra K em blocos cheios

A letra K ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em blocos cheios. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA K EM BLOCOS CHEIOS
20 NOBEEP
30 GR6:COLOR=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 10
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "10001"
160 DATA "10010"
170 DATA "10100"
180 DATA "11000"
190 DATA "10100"
200 DATA "10010"
210 DATA "10001"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1551-letra-k-em-blocos-cheios.bas`

### 1552. Letra L em círculos

A letra L ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em círculos. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA L EM CIRCULOS
20 NOBEEP
30 GR6:COLOR2=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 CIRCLE X+6,Y+6,7
120 CIRCLE X+6,Y+6,3
130 RETURN
140 DATA "10000"
150 DATA "10000"
160 DATA "10000"
170 DATA "10000"
180 DATA "10000"
190 DATA "10000"
200 DATA "11111"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1552-letra-l-em-circulos.bas`

### 1553. Letra M em contorno

A letra M ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em contorno. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA M EM CONTORNO
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 PLOT X,Y TO X+12,Y TO X+12,Y+12 TO X,Y+12 TO X,Y
120 PLOT X+3,Y+3 TO X+9,Y+9
130 RETURN
140 DATA "10001"
150 DATA "11011"
160 DATA "10101"
170 DATA "10101"
180 DATA "10001"
190 DATA "10001"
200 DATA "10001"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1553-letra-m-em-contorno.bas`

### 1554. Letra N em pontos grandes

A letra N ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em pontos grandes. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA N EM PONTOS GRANDES
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 3
120 PLOT X,Y+J:PLOT X+6,Y+J:PLOT X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "10001"
160 DATA "11001"
170 DATA "10101"
180 DATA "10011"
190 DATA "10001"
200 DATA "10001"
210 DATA "10001"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1554-letra-n-em-pontos-grandes.bas`

### 1555. Letra O em listras

A letra O ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em listras. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA O EM LISTRAS
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 4
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "01110"
160 DATA "10001"
170 DATA "10001"
180 DATA "10001"
190 DATA "10001"
200 DATA "10001"
210 DATA "01110"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1555-letra-o-em-listras.bas`

### 1556. Letra P em blocos cheios

A letra P ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em blocos cheios. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA P EM BLOCOS CHEIOS
20 NOBEEP
30 GR6:COLOR=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 10
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "11110"
160 DATA "10001"
170 DATA "10001"
180 DATA "11110"
190 DATA "10000"
200 DATA "10000"
210 DATA "10000"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1556-letra-p-em-blocos-cheios.bas`

### 1557. Letra Q em círculos

A letra Q ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em círculos. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA Q EM CIRCULOS
20 NOBEEP
30 GR6:COLOR2=3
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 CIRCLE X+6,Y+6,7
120 CIRCLE X+6,Y+6,3
130 RETURN
140 DATA "01110"
150 DATA "10001"
160 DATA "10001"
170 DATA "10001"
180 DATA "10101"
190 DATA "10010"
200 DATA "01101"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1557-letra-q-em-circulos.bas`

### 1558. Letra R em contorno

A letra R ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em contorno. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA R EM CONTORNO
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 210
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 PLOT X,Y TO X+12,Y TO X+12,Y+12 TO X,Y+12 TO X,Y
120 PLOT X+3,Y+3 TO X+9,Y+9
130 RETURN
140 DATA "11110"
150 DATA "10001"
160 DATA "10001"
170 DATA "11110"
180 DATA "10100"
190 DATA "10010"
200 DATA "10001"
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1558-letra-r-em-contorno.bas`

### 1559. Letra S em pontos grandes

A letra S ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em pontos grandes. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA S EM PONTOS GRANDES
20 NOBEEP
30 GR6:COLOR=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 3
120 PLOT X,Y+J:PLOT X+6,Y+J:PLOT X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "01111"
160 DATA "10000"
170 DATA "10000"
180 DATA "01110"
190 DATA "00001"
200 DATA "00001"
210 DATA "11110"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1559-letra-s-em-pontos-grandes.bas`

### 1560. Letra T em listras

A letra T ampliada de uma matriz de 5 por 7 guardada em DATA, desenhada em listras. Cada '1' da matriz vira um bloco na tela; mudar a matriz muda a letra sem tocar no resto do programa.

```basic
10 REM LETRA T EM LISTRAS
20 NOBEEP
30 GR6:COLOR2=1
40 FOR R=0 TO 6:READ A$
50 FOR C=1 TO 5
60 IF MID$(A$,C,1)="1" THEN GOSUB 90
70 NEXT C:NEXT R
80 GOTO 220
90 REM BLOCO
100 X=8+(C-1)*24:Y=14+R*25
110 FOR J=0 TO 12 STEP 4
120 PLOT X,Y+J TO X+12,Y+J
130 NEXT J
140 RETURN
150 DATA "11111"
160 DATA "00100"
170 DATA "00100"
180 DATA "00100"
190 DATA "00100"
200 DATA "00100"
210 DATA "00100"
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Reescreva os DATA com outra letra ou com um desenho seu de 5 por 7.

Arquivo: `200-desenhos-mc1000a/1560-letra-t-em-listras.bas`

## Capítulo 9 — Fractais e repetições

### 1761. Triângulo de Sierpinski pelo AND

Um ponto acende quando x AND y é zero: a regra mais curta do livro desenha o triângulo de Sierpinski inteiro.

```basic
10 REM TRIANGULO DE SIERPINSKI PELO AND
20 NOBEEP
30 GR6:COLOR=1
40 FOR Y=0 TO 127
50 FOR X=0 TO 127
60 IF (X AND Y)=0 THEN PLOT X,32+Y
70 NEXT X:NEXT Y
80 IF PEEK(285)=0 THEN GOTO 80
90 TEXT:BEEP:END
```

**Mexa aqui.** Troque AND por OR e compare o desenho.

Arquivo: `200-desenhos-mc1000a/1761-triangulo-de-sierpinski-pelo-and.bas`

### 1762. Tapete de Sierpinski

O tapete aparece quando, em base 3, x e y nunca têm o dígito 1 na mesma casa: o teste é feito casa a casa.

```basic
10 REM TAPETE DE SIERPINSKI
20 NOBEEP
30 GR6:COLOR=3
40 FOR Y=0 TO 80
50 FOR X=0 TO 80
60 A=X:B=Y:F=1
70 FOR K=1 TO 4
80 IF A-INT(A/3)*3=1 AND B-INT(B/3)*3=1 THEN F=0
90 A=INT(A/3):B=INT(B/3)
100 NEXT K
110 IF F THEN PLOT 24+X,56+Y
120 NEXT X:NEXT Y
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Com 5 casas e faixa até 120 o tapete ganha um nível.

Arquivo: `200-desenhos-mc1000a/1762-tapete-de-sierpinski.bas`

### 1763. Jogo do caos

Um ponto salta sempre para o meio do caminho até um vértice sorteado do triângulo: o acaso desenha o Sierpinski.

```basic
10 REM JOGO DO CAOS
20 NOBEEP
30 GR6:COLOR=1
40 X=RND(-61)
50 A=64:B=90
60 FOR I=1 TO 2600
70 V=INT(RND(1)*3)
80 IF V=0 THEN A=(A+64)/2:B=(B+14)/2
90 IF V=1 THEN A=(A+8)/2:B=(B+178)/2
100 IF V=2 THEN A=(A+120)/2:B=(B+178)/2
110 PLOT A,B
120 NEXT I
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Quatro vértices de um quadrado e salto de um terço: outro fractal.

Arquivo: `200-desenhos-mc1000a/1763-jogo-do-caos.bas`

### 1764. Árvore que se bifurca

Cada galho gera dois galhos menores e girados, guardados numa pilha em matrizes: a árvore fractal sem recursão.

```basic
10 REM ARVORE QUE SE BIFURCA
20 NOBEEP
30 HGR2
40 DIM X(140),Y(140),A(140),L(140)
50 N=1:X(1)=128:Y(1)=188:A(1)=-1.57:L(1)=52
60 FOR I=1 TO 127
70 U=X(I)+L(I)*COS(A(I)):V=Y(I)+L(I)*SIN(A(I))
80 PLOT X(I),Y(I) TO U,V
90 IF L(I)>10 THEN GOSUB 120
100 NEXT I
110 GOTO 190
120 REM FILHOS
130 N=N+2
140 X(N-1)=U:Y(N-1)=V:A(N-1)=A(I)-0.42
150 L(N-1)=L(I)*0.74
160 X(N)=U:Y(N)=V:A(N)=A(I)+0.42
170 L(N)=L(I)*0.74
180 RETURN
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Ângulo de abertura maior (0.6) faz a copa abrir como leque.

Arquivo: `200-desenhos-mc1000a/1764-arvore-que-se-bifurca.bas`

### 1765. Samambaia de Barnsley

Quatro transformações sorteadas com probabilidades diferentes desenham a samambaia: o fractal mais famoso dos livros.

```basic
10 REM SAMAMBAIA DE BARNSLEY
20 NOBEEP
30 GR6:COLOR=2
40 X=RND(-67)
50 A=0:B=0
60 FOR I=1 TO 3200
70 R=RND(1)
80 IF R<0.01 THEN U=0:V=0.16*B
90 IF R>=0.01 AND R<0.86 THEN U=0.85*A+0.04*B:V=-0.04*A+0.85*B+1.6
100 IF R>=0.86 AND R<0.93 THEN U=0.2*A-0.26*B:V=0.23*A+0.22*B+1.6
110 IF R>=0.93 THEN U=-0.15*A+0.28*B:V=0.26*A+0.24*B+0.44
120 A=U:B=V
130 PLOT 64+A*11,186-B*17
140 NEXT I
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Mude um coeficiente de cada vez e veja a samambaia murchar.

Arquivo: `200-desenhos-mc1000a/1765-samambaia-de-barnsley.bas`

### 1766. Conjunto de Mandelbrot

Para cada ponto da tela, iterar z = z² + c e pintar conforme a rapidez da fuga: o mapa mais famoso da matemática, em versão grossa.

```basic
10 REM CONJUNTO DE MANDELBROT
20 NOBEEP
30 GR6
40 FOR Y=0 TO 95
50 FOR X=0 TO 127
60 A=-2.2+X/40:B=-1.2+Y/40
70 U=0:V=0:K=0
80 FOR I=1 TO 24
90 T=U*U-V*V+A:V=2*U*V+B:U=T
100 IF U*U+V*V>4 THEN K=I:I=24
110 NEXT I
120 COLOR=1+(K-INT(K/3)*3)
130 IF K>0 THEN PLOT X,Y*2
140 NEXT X:NEXT Y
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Amplie uma região mudando a origem -2.2/-1.2 e o divisor 40.

Arquivo: `200-desenhos-mc1000a/1766-conjunto-de-mandelbrot.bas`

### 1767. Conjunto de Julia

Com c fixo e o ponto inicial variando, nasce o conjunto de Julia: uma renda simétrica em torno da origem.

```basic
10 REM CONJUNTO DE JULIA
20 NOBEEP
30 GR6
40 FOR Y=0 TO 95
50 FOR X=0 TO 127
60 U=-1.6+X/40:V=-1.2+Y/40
70 K=0
80 FOR I=1 TO 28
90 T=U*U-V*V-0.7:V=2*U*V+0.27:U=T
100 IF U*U+V*V>4 THEN K=I:I=28
110 NEXT I
120 COLOR=1+(K-INT(K/3)*3)
130 IF K>0 THEN PLOT X,Y*2
140 NEXT X:NEXT Y
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:BEEP:END
```

**Mexa aqui.** Troque c=-0.7+0.27i por c=-0.8+0.16i: outra renda.

Arquivo: `200-desenhos-mc1000a/1767-conjunto-de-julia.bas`

### 1768. Curva C de Lévy

Cada segmento é substituído por dois segmentos em ângulo reto, com o bico sempre para o mesmo lado: a curva C de Lévy, que depois de nove gerações parece uma nuvem de renda.

```basic
10 REM CURVA C DE LEVY
20 NOBEEP
30 HGR2
40 DIM X(600),Y(600),U(600),V(600)
50 X(1)=70:Y(1)=150:X(2)=186:Y(2)=150
60 N=2
70 FOR G=1 TO 9
80 M=1
90 FOR I=2 TO N
100 DX=X(I)-X(I-1):DY=Y(I)-Y(I-1)
110 U(M)=X(I-1):V(M)=Y(I-1)
120 U(M+1)=X(I-1)+DX/2+DY/2:V(M+1)=Y(I-1)+DY/2-DX/2
130 M=M+2
140 NEXT I
150 U(M)=X(N):V(M)=Y(N):N=M
160 FOR I=1 TO N:X(I)=U(I):Y(I)=V(I):NEXT I
170 NEXT G
180 FOR I=2 TO N
190 PLOT X(I-1),Y(I-1) TO X(I),Y(I)
200 NEXT I
210 IF PEEK(285)=0 THEN GOTO 210
220 TEXT:BEEP:END
```

**Mexa aqui.** Alterne o lado do bico conforme a paridade de I e nasce a curva do dragão.

Arquivo: `200-desenhos-mc1000a/1768-curva-c-de-levy.bas`

### 1769. Floco de Koch

Cada segmento vira quatro, com um bico no meio: três repetições sobre um triângulo fazem o floco de neve de Koch, guardado em matrizes.

```basic
10 REM FLOCO DE KOCH
20 NOBEEP
30 HGR2
40 DIM X(300),Y(300),U(300),V(300)
50 X(1)=38:Y(1)=132:X(2)=218:Y(2)=132
60 X(3)=128:Y(3)=28:X(4)=38:Y(4)=132
70 N=4
80 FOR G=1 TO 3
90 M=1
100 FOR I=2 TO N
110 DX=X(I)-X(I-1):DY=Y(I)-Y(I-1)
120 U(M)=X(I-1):V(M)=Y(I-1)
130 U(M+1)=X(I-1)+DX/3:V(M+1)=Y(I-1)+DY/3
140 U(M+2)=X(I-1)+DX/2-DY*0.289:V(M+2)=Y(I-1)+DY/2+DX*0.289
150 U(M+3)=X(I-1)+2*DX/3:V(M+3)=Y(I-1)+2*DY/3
160 M=M+4
170 NEXT I
180 U(M)=X(N):V(M)=Y(N):N=M
190 FOR I=1 TO N:X(I)=U(I):Y(I)=V(I):NEXT I
200 NEXT G
210 FOR I=2 TO N
220 PLOT X(I-1),Y(I-1) TO X(I),Y(I)
230 NEXT I
240 IF PEEK(285)=0 THEN GOTO 240
250 TEXT:BEEP:END
```

**Mexa aqui.** Só o lado de baixo, com mais gerações, vira a costa de Koch.

Arquivo: `200-desenhos-mc1000a/1769-floco-de-koch.bas`

### 1770. Autômato da regra 30

Um autômato celular: cada linha nasce da anterior pela regra 30, em que a célula acende conforme os três vizinhos de cima. De uma única célula inicial nasce um desenho que nunca se repete.

```basic
10 REM AUTOMATO DA REGRA 30
20 NOBEEP
30 GR6:COLOR=1
40 DIM A(128)
50 X=RND(-103)
60 FOR C=0 TO 127:A(C)=0:NEXT C
70 A(64)=1
80 FOR Y=0 TO 95
90 FOR C=1 TO 126
100 IF A(C) THEN PLOT C,Y*2
110 NEXT C
120 DIM B(128)
130 FOR C=1 TO 126
140 B(C)=0
150 IF A(C-1)=1 AND A(C)=0 AND A(C+1)=0 THEN B(C)=1
160 IF A(C-1)=0 AND A(C)=0 AND A(C+1)=1 THEN B(C)=1
170 IF A(C-1)=1 AND A(C)=1 AND A(C+1)=1 THEN B(C)=1
180 IF A(C-1)=1 AND A(C)=0 AND A(C+1)=1 THEN B(C)=1
190 NEXT C
200 FOR C=1 TO 126:A(C)=B(C):NEXT C
210 NEXT Y
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Troque as condições para a regra 90 (só os vizinhos das pontas) e nasce o triângulo de Sierpinski.

Arquivo: `200-desenhos-mc1000a/1770-automato-da-regra-30.bas`

### 1771. Espiral de quadrados de Fibonacci

Quadrados de lados 128, 80, 48, 32, 16 e 16 encaixados sem sobra formam o retângulo da proporção áurea subdividido: cada lado é a soma dos dois seguintes, como na sequência de Fibonacci.

```basic
10 REM ESPIRAL DE QUADRADOS DE FIBONACCI
20 NOBEEP
30 HGR2
40 FOR I=1 TO 6
50 READ X,Y,S
60 PLOT X,Y TO X+S,Y TO X+S,Y+S TO X,Y+S TO X,Y
70 NEXT I
80 DATA 24,32,128,152,32,80,184,112,48
90 DATA 152,112,32,152,144,16,168,144,16
100 IF PEEK(285)=0 THEN GOTO 100
110 TEXT:BEEP:END
```

**Mexa aqui.** Desenhe um quarto de círculo dentro de cada quadrado e nasce a espiral áurea.

Arquivo: `200-desenhos-mc1000a/1771-espiral-de-quadrados-de-fibonacci.bas`

### 1772. Círculos dentro de círculos

Cada círculo gera três círculos menores tangentes por dentro, em pilha: a espuma fractal.

```basic
10 REM CIRCULOS DENTRO DE CIRCULOS
20 NOBEEP
30 GR6:COLOR=1
40 DIM X(120),Y(120),R(120)
50 N=1:X(1)=64:Y(1)=96:R(1)=88
60 FOR I=1 TO 40
70 CIRCLE X(I),Y(I),R(I)
80 IF R(I)>14 THEN GOSUB 110
90 NEXT I
100 GOTO 190
110 REM FILHOS
120 N=N+3
130 FOR J=0 TO 2
140 T=J*2.09+I
150 X(N-2+J)=X(I)+INT(R(I)*0.5*COS(T))
160 Y(N-2+J)=Y(I)+INT(R(I)*0.5*SIN(T))
170 R(N-2+J)=R(I)*0.48
180 NEXT J:RETURN
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:BEEP:END
```

**Mexa aqui.** Quatro filhos por círculo enchem a espuma mais rápido.

Arquivo: `200-desenhos-mc1000a/1772-circulos-dentro-de-circulos.bas`

### 1773. Montanha fractal do ponto médio

Deslocar o ponto médio ao acaso, repetidas vezes, gera a silhueta de uma cordilheira convincente.

```basic
10 REM MONTANHA FRACTAL DO PONTO MEDIO
20 NOBEEP
30 HGR2
40 DIM Y(129)
50 X=RND(-73)
60 Y(1)=110:Y(129)=110
70 S=128:H=64
80 FOR G=1 TO 7
90 FOR I=1+S/2 TO 129 STEP S
100 Y(I)=(Y(I-S/2)+Y(I+S/2))/2+(RND(1)-0.5)*H
110 NEXT I
120 S=S/2:H=H/2
130 NEXT G
140 FOR I=2 TO 129
150 PLOT INT((I-2)*255/128),Y(I-1) TO INT((I-1)*255/128),Y(I)
160 NEXT I
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:BEEP:END
```

**Mexa aqui.** Outra semente, outra cordilheira: troque -73.

Arquivo: `200-desenhos-mc1000a/1773-montanha-fractal-do-ponto-medio.bas`

### 1774. Relâmpago fractal

O mesmo ponto médio, agora na vertical e com deslocamento lateral: o raio que desce em zigue-zague cada vez mais fino.

```basic
10 REM RELAMPAGO FRACTAL
20 NOBEEP
30 GR6:COLOR=1
40 DIM X(65)
50 X=RND(-79)
60 X(1)=64:X(65)=58
70 S=64:H=44
80 FOR G=1 TO 6
90 FOR I=1+S/2 TO 65 STEP S
100 X(I)=(X(I-S/2)+X(I+S/2))/2+(RND(1)-0.5)*H
110 NEXT I
120 S=S/2:H=H/1.8
130 NEXT G
140 COLOR=3
150 FOR I=2 TO 65
160 PLOT X(I-1),INT((I-2)*2.9) TO X(I),INT((I-1)*2.9)
170 NEXT I
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:BEEP:END
```

**Mexa aqui.** Dois raios: rode o cálculo outra vez com outra semente.

Arquivo: `200-desenhos-mc1000a/1774-relampago-fractal.bas`

### 1775. Bifurcação logística

O mapa logístico x = r·x·(1-x) desenhado para cada r: a estrada do caos, com as bifurcações em cascata.

```basic
10 REM BIFURCACAO LOGISTICA
20 NOBEEP
30 HGR2
40 FOR PX=0 TO 255
50 R=2.6+PX/190
60 A=0.5
70 FOR I=1 TO 90
80 A=R*A*(1-A)
90 IF I>50 THEN PLOT PX,180-INT(A*160)
100 NEXT I:NEXT PX
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:BEEP:END
```

**Mexa aqui.** Amplie a região do caos: R=3.4+PX/400.

Arquivo: `200-desenhos-mc1000a/1775-bifurcacao-logistica.bas`

### 1776. Poeira de Cantor

Segmentos que perdem o terço do meio, fileira após fileira: o conjunto de Cantor em construção.

```basic
10 REM POEIRA DE CANTOR
20 NOBEEP
30 HGR2
40 DIM X(200),W(200)
50 N=1:X(1)=14:W(1)=228
60 FOR G=0 TO 5
70 Y=24+G*28
80 FOR I=1 TO N
90 PLOT X(I),Y TO X(I)+W(I),Y
100 NEXT I
110 M=N
120 FOR I=1 TO M
130 N=N+1:X(N)=X(I)+2*W(I)/3:W(N)=W(I)/3
140 W(I)=W(I)/3
150 NEXT I:NEXT G
160 IF PEEK(285)=0 THEN GOTO 160
170 TEXT:BEEP:END
```

**Mexa aqui.** Mais uma geração e os traços viram pontos.

Arquivo: `200-desenhos-mc1000a/1776-poeira-de-cantor.bas`

### 1777. Árvore de Pitágoras

Quadrados sobre os catetos de um triângulo retângulo, repetidos: a árvore que Pitágoras desenharia.

```basic
10 REM ARVORE DE PITAGORAS
20 NOBEEP
30 HGR2
40 DIM X(64),Y(64),S(64),A(64)
50 N=1:X(1)=110:Y(1)=178:S(1)=36:A(1)=0
60 FOR I=1 TO 31
70 C=COS(A(I)):D=SIN(A(I)):S=S(I)
80 PLOT X(I),Y(I) TO X(I)+S*C,Y(I)+S*D
90 PLOT TO X(I)+S*C+S*D,Y(I)+S*D-S*C
100 PLOT TO X(I)+S*D,Y(I)-S*C TO X(I),Y(I)
110 IF S>9 THEN GOSUB 140
120 NEXT I
130 GOTO 220
140 REM FILHOS
150 N=N+2
160 X(N-1)=X(I)+S*D:Y(N-1)=Y(I)-S*C
170 S(N-1)=S*0.8:A(N-1)=A(I)-0.64
180 X(N)=X(N-1)+S(N-1)*COS(A(N-1))
190 Y(N)=Y(N-1)+S(N-1)*SIN(A(N-1))
200 S(N)=S*0.6:A(N)=A(I)+0.93
210 RETURN
220 IF PEEK(285)=0 THEN GOTO 220
230 TEXT:BEEP:END
```

**Mexa aqui.** Triângulo isósceles: fatores 0.71 e ângulos de 0.79.

Arquivo: `200-desenhos-mc1000a/1777-arvore-de-pitagoras.bas`

### 1778. Espiral de Teodoro

Triângulos retângulos de cateto 1 encadeados: a espiral das raízes quadradas dos números naturais.

```basic
10 REM ESPIRAL DE TEODORO
20 NOBEEP
30 GR6:COLOR=1
40 A=0
50 FOR N=1 TO 17
60 R=SQR(N)*13
70 X=70+INT(R*COS(A)):Y=120-INT(R*SIN(A))
80 PLOT 70,120 TO X,Y
90 A=A+ATN(1/SQR(N))
100 U=70+INT(SQR(N+1)*13*COS(A)):V=120-INT(SQR(N+1)*13*SIN(A))
110 PLOT X,Y TO U,V
120 NEXT N
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:BEEP:END
```

**Mexa aqui.** Continue até N=30 com escala 13: a espiral fecha a volta.

Arquivo: `200-desenhos-mc1000a/1778-espiral-de-teodoro.bas`

### 1779. Grade de Ulam

Os números primos marcados numa espiral quadrada revelam diagonais misteriosas: a espiral de Ulam.

```basic
10 REM GRADE DE ULAM
20 NOBEEP
30 GR6:COLOR=3
40 X=64:Y=96:N=1:D=0
50 FOR S=1 TO 30
60 FOR R=1 TO 2
70 FOR J=1 TO S
80 GOSUB 190
90 IF F THEN PLOT X,Y
100 IF D=0 THEN X=X+4
110 IF D=1 THEN Y=Y-4
120 IF D=2 THEN X=X-4
130 IF D=3 THEN Y=Y+4
140 N=N+1
150 NEXT J
160 D=D+1:IF D>3 THEN D=0
170 NEXT R:NEXT S
180 GOTO 260
190 REM PRIMO
200 F=1
210 IF N<2 THEN F=0:RETURN
220 FOR K=2 TO SQR(N)
230 IF N-INT(N/K)*K=0 THEN F=0
240 NEXT K
250 RETURN
260 IF PEEK(285)=0 THEN GOTO 260
270 TEXT:BEEP:END
```

**Mexa aqui.** Confira as diagonais: nelas moram muitos primos.

Arquivo: `200-desenhos-mc1000a/1779-grade-de-ulam.bas`

### 1780. Fractal de Newton

Iterar o método de Newton para z³=1 e pintar pela raiz encontrada: três bacias entrelaçadas em renda.

```basic
10 REM FRACTAL DE NEWTON
20 NOBEEP
30 GR6
40 FOR Y=0 TO 63
50 FOR X=0 TO 127
60 A=-1.4+X/45:B=-1.05+Y/30
70 FOR I=1 TO 14
80 D=A*A+B*B
90 U=2*A/3+(A*A-B*B)/(3*D*D+0.001)
100 V=2*B/3-2*A*B/(3*D*D+0.001)
110 A=U:B=V
120 NEXT I
130 K=0
140 IF A>0.5 THEN K=1
150 IF A<=-0.5 AND B>0 THEN K=2
160 IF A<=-0.5 AND B<=0 THEN K=3
170 COLOR=K
180 PLOT X,Y*3
190 NEXT X:NEXT Y
200 IF PEEK(285)=0 THEN GOTO 200
210 TEXT:BEEP:END
```

**Mexa aqui.** Pinte também pela rapidez da convergência, como no Mandelbrot.

Arquivo: `200-desenhos-mc1000a/1780-fractal-de-newton.bas`

## Capítulo 10 — Céu, mar e movimento

### 1981. Bola quicando

Uma bola atravessa a tela quicando nas bordas, apagando o rastro com a cor do fundo. Aperte uma tecla para parar.

```basic
10 REM BOLA QUICANDO
20 NOBEEP
30 GR6
40 X=20:Y=30:U=3:V=4
50 COLOR=3:CIRCLE X,Y,9
60 IF PEEK(285) THEN GOTO 140
70 COLOR=0:CIRCLE X,Y,9
80 X=X+U:Y=Y+V
90 IF X<12 OR X>115 THEN U=-U:X=X+U
100 IF Y<12 OR Y>179 THEN V=-V:Y=Y+V
110 COLOR=3:CIRCLE X,Y,9
120 FOR I=1 TO 90:NEXT I
130 GOTO 60
140 TEXT:BEEP:END
```

**Mexa aqui.** Duas bolas: some um segundo par de coordenadas.

Arquivo: `200-desenhos-mc1000a/1981-bola-quicando.bas`

### 1982. Onda do mar animada

A onda senoidal desliza para a esquerda mudando a fase a cada quadro: o mar em movimento com uma equação só.

```basic
10 REM ONDA DO MAR ANIMADA
20 NOBEEP
30 GR6:COLOR2=1
40 F=0
50 FOR X=0 TO 127
60 Y=96+INT(38*SIN(X/13+F))
70 PLOT X,Y
80 NEXT X
90 FOR I=1 TO 160:NEXT I
100 COLOR2=0
110 FOR X=0 TO 127
120 Y=96+INT(38*SIN(X/13+F))
130 PLOT X,Y
140 NEXT X
150 F=F+0.35
160 IF PEEK(285)=0 THEN GOTO 50
170 TEXT:BEEP:END
```

**Mexa aqui.** Duas ondas somadas fazem o mar mais natural.

Arquivo: `200-desenhos-mc1000a/1982-onda-do-mar-animada.bas`

### 1983. Chuva caindo

Gotas sorteadas caem e renascem no topo: a chuva da janela do ônibus, em laço até apertar uma tecla.

```basic
10 REM CHUVA CAINDO
20 NOBEEP
30 GR6:COLOR=2
40 DIM X(28),Y(28)
50 S=RND(-83)
60 FOR I=1 TO 28
70 X(I)=INT(RND(1)*124):Y(I)=INT(RND(1)*192)
80 NEXT I
90 FOR I=1 TO 28
100 COLOR=0:PLOT X(I),Y(I) TO X(I)+2,Y(I)+8
110 Y(I)=Y(I)+11
120 IF Y(I)>182 THEN Y(I)=0:X(I)=INT(RND(1)*124)
130 COLOR=2:PLOT X(I),Y(I) TO X(I)+2,Y(I)+8
140 NEXT I
150 IF PEEK(285)=0 THEN GOTO 90
160 TEXT:BEEP:END
```

**Mexa aqui.** Vento: some 2 ao X de cada gota a cada quadro.

Arquivo: `200-desenhos-mc1000a/1983-chuva-caindo.bas`

### 1984. Neve descendo

Flocos que descem balançando com o seno do tempo: neve lenta sobre a tela vazia.

```basic
10 REM NEVE DESCENDO
20 NOBEEP
30 GR6:COLOR2=1
40 DIM X(24),Y(24)
50 S=RND(-89)
60 FOR I=1 TO 24
70 X(I)=8+INT(RND(1)*112):Y(I)=INT(RND(1)*192)
80 NEXT I
90 T=T+1
100 FOR I=1 TO 24
110 COLOR2=0:CIRCLE X(I)+INT(5*SIN(T/6+I)),Y(I),2
120 Y(I)=Y(I)+2
130 IF Y(I)>188 THEN Y(I)=2
140 COLOR2=1:CIRCLE X(I)+INT(5*SIN(T/6+I)),Y(I),2
150 NEXT I
160 FOR I=1 TO 120:NEXT I
170 IF PEEK(285)=0 THEN GOTO 90
180 TEXT:BEEP:END
```

**Mexa aqui.** Flocos de tamanhos diferentes: raio guardado em outra matriz.

Arquivo: `200-desenhos-mc1000a/1984-neve-descendo.bas`

### 1985. Fogos de artifício

Explosões sorteadas abrem em raios e apagam: a festa de ano-novo em quatro cores, até apertar uma tecla.

```basic
10 REM FOGOS DE ARTIFICIO
20 NOBEEP
30 GR6
40 S=RND(-97)
50 CX=44+INT(RND(1)*40):CY=46+INT(RND(1)*100)
60 COLOR=1+INT(RND(1)*3)
70 FOR R=6 TO 42 STEP 9
80 FOR A=0 TO 15
90 T=A*3.14159/8
100 PLOT CX+INT(R*COS(T)),CY+INT(R*SIN(T))
110 NEXT A
120 FOR I=1 TO 260:NEXT I
130 NEXT R
140 COLOR=0
150 FOR R=6 TO 42 STEP 9
160 FOR A=0 TO 15
170 T=A*3.14159/8
180 PLOT CX+INT(R*COS(T)),CY+INT(R*SIN(T))
190 NEXT A:NEXT R
200 IF PEEK(285)=0 THEN GOTO 50
210 TEXT:BEEP:END
```

**Mexa aqui.** Raios em vez de pontos: ligue o centro a cada ponto.

Arquivo: `200-desenhos-mc1000a/1985-fogos-de-artificio.bas`

### 1986. Pêndulo

O pêndulo oscila com o seno do tempo e deixa o rastro apagado a cada quadro: o relógio da sala da avó.

```basic
10 REM PENDULO
20 NOBEEP
30 GR6:COLOR=1
40 T=0
50 A=0.75*SIN(T/9)
60 X=64+INT(84*SIN(A)):Y=16+INT(84*COS(A))
70 COLOR=0:PLOT 64,16 TO X,Y:CIRCLE X,Y,10
80 T=T+1
90 A=0.75*SIN(T/9)
100 X=64+INT(84*SIN(A)):Y=16+INT(84*COS(A))
110 COLOR=1:PLOT 64,16 TO X,Y
120 COLOR=3:CIRCLE X,Y,10
130 FOR I=1 TO 70:NEXT I
140 IF PEEK(285)=0 THEN GOTO 50
150 TEXT:BEEP:END
```

**Mexa aqui.** Amplitude menor (0.4) e o pêndulo acalma.

Arquivo: `200-desenhos-mc1000a/1986-pendulo.bas`

### 1987. Órbita com lua

Um planeta gira em volta do sol e a lua gira em volta do planeta: duas órbitas encaixadas.

```basic
10 REM ORBITA COM LUA
20 NOBEEP
30 GR6
40 COLOR=1:CIRCLE 64,96,12
50 T=T+0.09
60 COLOR=0:CIRCLE X,Y,7:CIRCLE A,B,3
70 X=64+INT(46*COS(T)):Y=96+INT(66*SIN(T))
80 A=X+INT(15*COS(T*4)):B=Y+INT(15*SIN(T*4))
90 COLOR=3:CIRCLE X,Y,7
100 COLOR=2:CIRCLE A,B,3
110 FOR I=1 TO 90:NEXT I
120 IF PEEK(285)=0 THEN GOTO 50
130 TEXT:BEEP:END
```

**Mexa aqui.** Órbita elíptica de verdade: raios bem diferentes em x e y.

Arquivo: `200-desenhos-mc1000a/1987-orbita-com-lua.bas`

### 1988. Bandeira tremulando

A bandeira listrada ondula com a fase avançando: cada coluna é deslocada pelo seno da posição mais o tempo.

```basic
10 REM BANDEIRA TREMULANDO
20 NOBEEP
30 GR6
40 T=T+0.3
50 COLOR=0
60 FOR X=34 TO 124
70 Y=30+INT(9*SIN(X/11+T-0.3))
80 PLOT X,Y TO X,Y+64
90 NEXT X
100 FOR X=34 TO 124 STEP 3
110 Y=30+INT(9*SIN(X/11+T))
120 COLOR=1+INT((X-34)/31)
130 PLOT X,Y TO X,Y+64
140 NEXT X
150 COLOR=1:PLOT 32,16 TO 32,182
160 FOR I=1 TO 110:NEXT I
170 IF PEEK(285)=0 THEN GOTO 40
180 TEXT:BEEP:END
```

**Mexa aqui.** Listras horizontais: a cor depende de Y em vez de X.

Arquivo: `200-desenhos-mc1000a/1988-bandeira-tremulando.bas`

### 1989. Coração pulsando

O coração paramétrico cresce e encolhe com o seno do tempo: o coração batendo na tela.

```basic
10 REM CORACAO PULSANDO
20 NOBEEP
30 GR6:COLOR=3
40 T=T+0.25
50 S=3+0.55*ABS(SIN(T))
60 COLOR=0
70 FOR A=0 TO 6.28 STEP 0.14
80 X=INT(64+S0*16*SIN(A)*SIN(A)*SIN(A))
90 Y=INT(92-S0*(13*COS(A)-5*COS(2*A)-2*COS(3*A)-COS(4*A)))
100 PLOT X,Y
110 NEXT A
120 S0=S
130 COLOR=3
140 FOR A=0 TO 6.28 STEP 0.14
150 X=INT(64+S*16*SIN(A)*SIN(A)*SIN(A))
160 Y=INT(92-S*(13*COS(A)-5*COS(2*A)-2*COS(3*A)-COS(4*A)))
170 PLOT X,Y
180 NEXT A
190 FOR I=1 TO 130:NEXT I
200 IF PEEK(285)=0 THEN GOTO 40
210 TEXT:BEEP:END
```

**Mexa aqui.** Batida dupla: some um segundo seno de frequência maior.

Arquivo: `200-desenhos-mc1000a/1989-coracao-pulsando.bas`

### 1990. Espiral girando

Uma espiral cuja fase avança a cada quadro parece girar sem sair do lugar.

```basic
10 REM ESPIRAL GIRANDO
20 NOBEEP
30 GR6:COLOR2=2
40 T=T+0.22
50 COLOR2=0
60 FOR A=0 TO 15 STEP 0.12
70 X=INT(64+3.6*A*COS(A+T-0.22))
80 Y=INT(96+3.6*A*SIN(A+T-0.22))
90 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
100 NEXT A
110 COLOR2=2
120 FOR A=0 TO 15 STEP 0.12
130 X=INT(64+3.6*A*COS(A+T))
140 Y=INT(96+3.6*A*SIN(A+T))
150 IF X>=0 AND X<=127 AND Y>=0 AND Y<=191 THEN PLOT X,Y
160 NEXT A
170 FOR I=1 TO 90:NEXT I
180 IF PEEK(285)=0 THEN GOTO 40
190 TEXT:BEEP:END
```

**Mexa aqui.** Girar ao contrário: T=T-0.22.

Arquivo: `200-desenhos-mc1000a/1990-espiral-girando.bas`

### 1991. Estrelas cadentes

Estrelas fixas e, de vez em quando, uma cadente cruza o céu em diagonal deixando rastro curto.

```basic
10 REM ESTRELAS CADENTES
20 NOBEEP
30 GR6:COLOR=1
40 S=RND(-101)
50 FOR I=1 TO 110
60 PLOT INT(RND(1)*128),INT(RND(1)*150)
70 NEXT I
80 X=INT(RND(1)*70):Y=INT(RND(1)*60)
90 COLOR=3
100 FOR J=0 TO 26
110 PLOT X+J*2,Y+J
120 FOR I=1 TO 40:NEXT I
130 NEXT J
140 COLOR=0
150 FOR J=0 TO 26
160 PLOT X+J*2,Y+J
170 NEXT J
180 COLOR=1
190 IF PEEK(285)=0 THEN GOTO 80
200 TEXT:BEEP:END
```

**Mexa aqui.** Cadentes mais frequentes: encurte a espera entre elas.

Arquivo: `200-desenhos-mc1000a/1991-estrelas-cadentes.bas`

### 1992. Relógio andando

O relógio do capítulo 2 com o ponteiro dos segundos andando de verdade, contado pelos giros do laço.

```basic
10 REM RELOGIO ANDANDO
20 NOBEEP
30 GR6:COLOR=1
40 CIRCLE 64,96,86
50 FOR A=0 TO 11
60 T=A*3.14159/6
70 PLOT 64+INT(48*COS(T)),96+INT(74*SIN(T)) TO 64+INT(56*COS(T)),96+INT(84*SIN(T))
80 NEXT A
90 S=0
100 A=-1.57+S*3.14159/30
110 COLOR=0:PLOT 64,96 TO 64+INT(46*COS(A0)),96+INT(72*SIN(A0))
120 A0=A
130 COLOR=3:PLOT 64,96 TO 64+INT(46*COS(A)),96+INT(72*SIN(A))
140 FOR I=1 TO 900:NEXT I
150 S=S+1
160 IF PEEK(285)=0 THEN GOTO 100
170 TEXT:BEEP:END
```

**Mexa aqui.** Ajuste a espera de 900 para o segundo da sua máquina.

Arquivo: `200-desenhos-mc1000a/1992-relogio-andando.bas`

### 1993. Peixe nadando

O peixe do capítulo 7 atravessa a tela balançando a cauda, e volta pelo outro lado.

```basic
10 REM PEIXE NADANDO
20 NOBEEP
30 GR6:X=30:X0=30
40 X=X+3
50 COLOR=0
60 FOR T=0 TO 6.28 STEP 0.25
70 PLOT INT(X0+22*COS(T)),INT(100+15*SIN(T)*(0.55+0.45*COS(T)))
80 NEXT T
90 PLOT X0+22,100 TO X0+34,86 TO X0+34,114 TO X0+22,100
100 X0=X
110 IF X>90 THEN X=24
120 COLOR=1
130 FOR T=0 TO 6.28 STEP 0.25
140 PLOT INT(X+22*COS(T)),INT(100+15*SIN(T)*(0.55+0.45*COS(T)))
150 NEXT T
160 COLOR=3
170 W=INT(7*SIN(X/6))
180 PLOT X+22,100 TO X+34,86+W TO X+34,114+W TO X+22,100
190 FOR I=1 TO 80:NEXT I
200 IF PEEK(285)=0 THEN GOTO 40
210 TEXT:BEEP:END
```

**Mexa aqui.** Bolhas subindo do peixe a cada volta.

Arquivo: `200-desenhos-mc1000a/1993-peixe-nadando.bas`

### 1994. Sol e lua trocando

Sol e lua se revezam no arco do céu enquanto a paleta troca: o dia inteiro em poucos segundos.

```basic
10 REM SOL E LUA TROCANDO
20 NOBEEP
30 GR6
40 T=T+0.06
50 COLOR=0:CIRCLE X,Y,15
60 X=64+INT(52*COS(T)):Y=150-INT(118*ABS(SIN(T)))
70 IF SIN(T)>=0 THEN COLOR=1
80 IF SIN(T)<0 THEN COLOR=2
90 CIRCLE X,Y,15
100 COLOR=2:PLOT 0,152 TO 127,152
110 FOR I=1 TO 110:NEXT I
120 IF PEEK(285)=0 THEN GOTO 40
130 TEXT:BEEP:END
```

**Mexa aqui.** Estrelas que só aparecem na metade da lua.

Arquivo: `200-desenhos-mc1000a/1994-sol-e-lua-trocando.bas`

### 1995. Cata-vento

Quatro pás triangulares giram em torno do eixo: o cata-vento da cerca do jardim.

```basic
10 REM CATA-VENTO
20 NOBEEP
30 GR6
40 T=T+0.16
50 COLOR=0
60 FOR A=0 TO 3
70 U=T-0.16+A*1.57
80 PLOT 64,84 TO 64+INT(54*COS(U)),84+INT(54*SIN(U))
90 PLOT TO 64+INT(54*COS(U+0.7)),84+INT(54*SIN(U+0.7)) TO 64,84
100 NEXT A
110 FOR A=0 TO 3
120 COLOR=1+A-INT(A/3)*3
130 U=T+A*1.57
140 PLOT 64,84 TO 64+INT(54*COS(U)),84+INT(54*SIN(U))
150 PLOT TO 64+INT(54*COS(U+0.7)),84+INT(54*SIN(U+0.7)) TO 64,84
160 NEXT A
170 COLOR=3:PLOT 64,84 TO 64,182
180 FOR I=1 TO 80:NEXT I
190 IF PEEK(285)=0 THEN GOTO 40
200 TEXT:BEEP:END
```

**Mexa aqui.** Vento forte: passo de giro 0.3 e espera menor.

Arquivo: `200-desenhos-mc1000a/1995-cata-vento.bas`

### 1996. Onda de pontos

Pontos em grade sobem e descem com a distância ao centro: a superfície da água vista de cima.

```basic
10 REM ONDA DE PONTOS
20 NOBEEP
30 GR6
40 T=T+0.3
50 FOR GY=0 TO 11
60 FOR GX=0 TO 11
70 X=10+GX*10:Y=22+GY*14
80 D=SQR((GX-5.5)*(GX-5.5)+(GY-5.5)*(GY-5.5))
90 COLOR=0:PLOT X,Y+INT(5*SIN(D-T+0.3))
100 COLOR=1+INT(1.5+1.4*SIN(D-T))
110 PLOT X,Y+INT(5*SIN(D-T))
120 NEXT GX:NEXT GY
130 FOR I=1 TO 70:NEXT I
140 IF PEEK(285)=0 THEN GOTO 40
150 TEXT:BEEP:END
```

**Mexa aqui.** Onda que nasce na borda e morre no centro: troque o sinal de T.

Arquivo: `200-desenhos-mc1000a/1996-onda-de-pontos.bas`

### 1997. Túnel de anéis

Anéis que nascem no centro e crescem até sair da tela: a viagem pelo túnel dos filmes de ficção.

```basic
10 REM TUNEL DE ANEIS
20 NOBEEP
30 GR6
40 R=R+4
50 IF R>96 THEN R=4
60 COLOR=0:CIRCLE 64,96,R0
70 COLOR=1+INT(R/24)-INT(INT(R/24)/3)*3
80 CIRCLE 64,96,R
90 R0=R
100 FOR I=1 TO 90:NEXT I
110 IF PEEK(285)=0 THEN GOTO 40
120 TEXT:BEEP:END
```

**Mexa aqui.** Vários anéis ao mesmo tempo, defasados de 24.

Arquivo: `200-desenhos-mc1000a/1997-tunel-de-aneis.bas`

### 1998. Letreiro de luzes

Lâmpadas em volta de uma moldura acendem em sequência, como a marquise do cinema antigo.

```basic
10 REM LETREIRO DE LUZES
20 NOBEEP
30 GR6
40 N=N+1
50 FOR I=0 TO 35
60 IF I<10 THEN X=8+I*12:Y=12
70 IF I>=10 AND I<18 THEN X=116:Y=12+(I-9)*20
80 IF I>=18 AND I<28 THEN X=116-(I-17)*12:Y=180
90 COLOR=1+((I+N)-INT((I+N)/3)*3)
100 CIRCLE X,Y,5
110 NEXT I
120 FOR I=1 TO 220:NEXT I
130 IF I>=28 THEN X=8:Y=180-(I-27)*20
140 IF PEEK(285)=0 THEN GOTO 40
150 TEXT:BEEP:END
```

**Mexa aqui.** Duas fileiras de lâmpadas, uma dentro da outra.

Arquivo: `200-desenhos-mc1000a/1998-letreiro-de-luzes.bas`

### 1999. Barco no balanço

O barquinho balança sobre as ondas com o ângulo do seno do tempo: desenho e movimento com a mesma equação.

```basic
10 REM BARCO NO BALANCO
20 NOBEEP
30 GR6
40 T=T+0.12
50 COLOR=0
60 GOSUB 180
70 A=0.14*SIN(T):B=INT(6*SIN(T*0.8))
80 COLOR=3
90 GOSUB 180
100 COLOR=2
110 FOR Y=156 TO 184 STEP 9
120 FOR X=0 TO 127 STEP 4
130 PLOT X,Y+INT(2*SIN(X/7+T*3))
140 NEXT X:NEXT Y
150 FOR I=1 TO 90:NEXT I
160 IF PEEK(285)=0 THEN GOTO 40
170 GOTO 230
180 REM BARCO
190 PLOT 34,132+B TO 94,132+B TO 82,150+B TO 46,150+B TO 34,132+B
200 PLOT 64,132+B TO 64,52+B
210 PLOT 64,56+B TO 64,126+B TO 90,126+B TO 64,56+B
220 RETURN
230 TEXT:BEEP:END
```

**Mexa aqui.** Some a vela menor do outro lado do mastro.

Arquivo: `200-desenhos-mc1000a/1999-barco-no-balanco.bas`

### 2000. Paleta que pisca

Um desenho parado — a flor de círculos — enquanto a paleta alterna: todo o movimento é da cor, nenhum ponto se mexe.

```basic
10 REM PALETA QUE PISCA
20 NOBEEP
30 GR6:COLOR=3
40 FOR A=0 TO 5
50 T=A*3.14159/3
60 CIRCLE 64+INT(38*COS(T)),96+INT(38*SIN(T)),38
70 NEXT A
80 CIRCLE 64,96,38
90 FOR I=1 TO 500:NEXT I
100 COLOR2=3
110 FOR I=1 TO 500:NEXT I
120 COLOR=3
130 IF PEEK(285)=0 THEN GOTO 90
140 TEXT:BEEP:END
```

**Mexa aqui.** Alterne também o índice: COLOR=1 contra COLOR2=2.

Arquivo: `200-desenhos-mc1000a/2000-paleta-que-pisca.bas`

## Para continuar desenhando

Quem chegou até aqui já tem o repertório inteiro: retas e grades,
círculos e elipses, curvas paramétricas, polígonos por vértices,
simetrias por espelho e rotação, paisagens por camadas, objetos por
contorno, letras por matriz, fractais por iteração e movimento por
apagar e redesenhar. Os desenhos novos nascem combinando essas peças:
a paisagem do capítulo 6 com a simetria do capítulo 5 vira cartão de
Natal; a letra do capítulo 8 desenhada com a espiral do capítulo 3
vira monograma; o fractal do capítulo 9 animado como no capítulo 10
vira protetor de tela.

Guarde os seus desenhos em fita com `SAVE` e anote, num caderno, o
número que você mudou e o que aconteceu. É esse caderno, mais do que
qualquer livro, que transforma duzentos desenhos em desenho seu.

---

*200 Desenhos para o MC-1000A — Preparado por Marcelo Coelho Silva.*
