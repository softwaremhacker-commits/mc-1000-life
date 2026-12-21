# Linguagem de Máquina Aplicada: Assembly Z80 no MC-1000A

Preparado por Marcelo Coelho Silva

Este livro é de aplicações. Em vez de ensinar instrução por instrução
— trabalho do curso *Programando em Assembly Z80 no MC-1000A* — ou de
catalogar rotinas soltas, ele monta **coisas completas**: moldura e
barra de progresso na tela de texto, sprite que se move no modo
gráfico, campo de estrelas, linha em alta resolução, leitura de
teclado para jogo, biblioteca de efeitos sonoros, melodia em três
canais, registro de recorde para fita, peças de jogo (colisão,
placar, acaso) e, no fim, um jogo inteiro em assembly chamado de um
programa BASIC, mais um editor de sprites híbrido.

Cada aplicação vem com interface declarada, listagem comentada e
programa BASIC completo que a carrega e executa. As convenções são as
da coleção: caixa postal em 12032 (`$2F00`), rotina em 12288
(`$3000`), buffers em 12544 (`$3100`) e 12800 (`$3200`), proteção com
`CLEAR 256,12031`. Valores de dois bytes vão com o byte menor
primeiro. Tudo roda só com a ROM A e a própria fita; os comandos
novos da ROM A usados — `GR6`, `HGR2`, `COLOR2`, `CIRCLE`, `BEEP`,
`NOBEEP` — são declarados em cada listagem. As listagens foram
montadas e conferidas byte a byte; os bytes das linhas `DATA` são os
bytes montados.

## Capítulo 1 — Arquitetura de uma aplicação em linguagem de máquina

Uma aplicação, mesmo pequena, tem sempre as mesmas quatro partes:

1. **Estado** — os dados que mudam: posição, placar, tabela, semente
   do acaso. Estado mora em lugar declarado: caixa postal, buffer ou
   área própria da rotina. Estado escondido em registrador entre
   chamadas não existe: registrador é bancada, não prateleira.
2. **Laço principal** — repetir: ler entrada, atualizar estado,
   desenhar, esperar o tempo certo. Em aplicação chamada pelo BASIC,
   o laço pode ser do BASIC (que chama a rotina a cada quadro) ou da
   rotina (que só volta no fim). Laço no BASIC é mais fácil de
   depurar; laço na rotina é mais rápido e concentra o jogo inteiro
   num bloco só, como no Capítulo 9.
3. **Desenho** — escrever na memória de vídeo o que o estado manda.
   A regra de ouro da animação: apagar só o que mudou. Limpar a tela
   inteira a cada quadro cintila e custa tempo.
4. **Tempo** — sem regulação, a aplicação roda na velocidade do
   processador, rápida demais para o olho e para o dedo. Atraso por
   laço contado, ou contagem de quadros, põe o ritmo onde o projeto
   quer — e um parâmetro de velocidade na caixa postal deixa o
   jogador ajustar.

Duas decisões de desenho aparecem em todo o livro. A primeira é
**alinhar ao byte** sempre que possível: no `GR6`, um byte guarda
quatro pontos; sprite, bloco e retângulo alinhados à coluna de byte
são cópias de bytes, rápidas e simples. Ponto a ponto, com máscara,
fica para onde a precisão manda (estrelas, linha). A segunda é
**interface pequena**: a aplicação conversa com o BASIC por poucos
bytes declarados. Quem chama não precisa saber como ela funciona por
dentro — e quem escreve pode trocar o interior sem quebrar o
programa chamador.

## Capítulo 2 — Tela de texto aplicada

A tela de texto tem 32 colunas por 16 linhas, 512 células a partir de
`$8000`. Escrever direto nela, abrindo e fechando a janela da
memória de vídeo pelo procedimento da sombra (porta `$80`, sombra em
`$00F5`), dá controle célula a célula sem mover o cursor do BASIC —
ideal para molduras, barras e placares fixos enquanto o `PRINT`
cuida do resto.

### 2.1 Moldura de janela

Desenhar a moldura de uma janela de menu ou de aviso. **Interface.**
Entrada: coluna em 12032 (0 a 31), linha em 12033 (0 a 15), largura
em 12034 (2 a 32), altura em 12035 (2 a 16). A moldura usa `#` nas
bordas; o interior não é tocado.

```asm
        ORG $3000
        LD A,($00F5)
        AND $FE
        OUT ($80),A     ; janela da memoria de video aberta
        LD A,($2F01)    ; linha
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; linha x 32
        LD A,($2F00)    ; coluna
        LD E,A
        LD D,0
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; HL = canto superior esquerdo
        PUSH HL         ; guarda o canto
        LD A,($2F02)    ; largura
        LD B,A
        LD A,'#'
SUPERIOR:
        LD (HL),A
        INC HL
        DJNZ SUPERIOR
        POP HL
        PUSH HL
        LD A,($2F03)    ; altura - 1 descidas
        DEC A
        LD B,A
        LD DE,32
DESCE:  ADD HL,DE
        DJNZ DESCE      ; HL = inicio da borda inferior
        LD A,($2F02)
        LD B,A
        LD A,'#'
INFERIOR:
        LD (HL),A
        INC HL
        DJNZ INFERIOR
        POP HL          ; canto de novo
        LD A,($2F03)
        SUB 2           ; linhas do meio
        JR Z,FIM
        LD B,A
        LD DE,32
        ADD HL,DE       ; primeira linha do meio
LADO:   LD (HL),'#'     ; lado esquerdo
        PUSH HL
        LD A,($2F02)
        DEC A
        LD E,A
        LD D,0
        ADD HL,DE
        LD (HL),'#'     ; lado direito
        POP HL
        LD DE,32
        ADD HL,DE       ; linha seguinte
        DJNZ LADO
FIM:    LD A,($00F5)
        OUT ($80),A     ; janela como estava
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME
110 POKE 12032,4:POKE 12033,3:POKE 12034,24:POKE 12035,9
120 CALL 12288
130 PRINT VTAB(5);TAB(8);"MENU DO PORTO"
140 PRINT VTAB(7);TAB(8);"1 - PARTIDAS"
150 PRINT VTAB(8);TAB(8);"2 - CHEGADAS"
160 PRINT VTAB(9);TAB(8);"3 - SAIR"
900 DATA 58,245,0,230,254,211,128,58,1,47,38,0
910 DATA 111,41,41,41,41,41,58,0,47,95,22,0
920 DATA 25,17,0,128,25,229,58,2,47,71,62,35
930 DATA 119,35,16,252,225,229,58,3,47,61,71,17
940 DATA 32,0,25,16,253,58,2,47,71,62,35,119
950 DATA 35,16,252,225,58,3,47,214,2,40,25,71
960 DATA 17,32,0,25,54,35,229,58,2,47,61,95
970 DATA 22,0,25,54,35,225,17,32,0,25,16,236
980 DATA 58,245,0,211,128,201,-1
```

A moldura é desenhada pela rotina; o texto, pelo `PRINT` posicionado
com `VTAB` e `TAB`. Cada um faz o que faz melhor, e o cursor do
BASIC não é perturbado pela escrita direta.

### 2.2 Barra de progresso

Mostrar andamento sem redesenhar a tela: uma linha de células, parte
cheia, parte vazia. **Interface.** Entrada: linha em 12032 (0 a 15),
total de células em 12033 (1 a 32), células cheias em 12034. A barra
começa na coluna 0; cheia é `#`, vazia é `.`.

```asm
        ORG $3000
        LD A,($00F5)
        AND $FE
        OUT ($80),A
        LD A,($2F00)    ; linha
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        LD DE,$8000
        ADD HL,DE       ; inicio da linha da barra
        LD A,($2F01)    ; total de celulas
        LD B,A
        LD A,($2F02)    ; celulas cheias
        LD C,A
CELULA: LD A,C
        OR A
        JR Z,VAZIA
        DEC C
        LD A,'#'
        JR GRAVA
VAZIA:  LD A,'.'
GRAVA:  LD (HL),A
        INC HL
        DJNZ CELULA
        LD A,($00F5)
        OUT ($80),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "CARREGANDO O MAPA..."
110 POKE 12032,3:POKE 12033,32
120 FOR I=0 TO 32
130 POKE 12034,I
140 CALL 12288
150 FOR J=1 TO 80:NEXT
160 NEXT
170 PRINT VTAB(5);"PRONTO"
900 DATA 58,245,0,230,254,211,128,58,0,47,38,0
910 DATA 111,41,41,41,41,41,17,0,128,25,58,1
920 DATA 47,71,58,2,47,79,121,183,40,5,13,62
930 DATA 35,24,2,62,46,119,35,16,241,58,245,0
940 DATA 211,128,201,-1
```

A barra anda célula a célula, chamada pelo BASIC a cada passo. Em
programa de verdade, o passo vem do trabalho sendo feito — cada
bloco lido, cada registro processado — e a barra é só o retrato.

## Capítulo 3 — GR6 aplicado: sprite e estrelas

No `GR6` (comando novo da ROM A), a tela tem 128×192 pontos em 4
cores, quatro pontos por byte, 32 bytes por linha, memória de vídeo
em `$8000` já visível para o processador. Sprite alinhado à coluna
de byte é cópia de bytes; sprite desenhado com **XOR** tem a
propriedade de se apagar desenhando de novo no mesmo lugar — o
fundo volta exatamente como era, sem guardar cópia.

### 3.1 Sprite 8×8 com XOR

**Interface.** Pressupõe `GR6`. Entrada: coluna de byte em 12032
(0 a 30), linha em 12033 (0 a 184), endereço do desenho em 12034
(palavra). O desenho tem 8 linhas de 2 bytes, no formato da memória
de vídeo (dois bits por ponto). Desenhar duas vezes no mesmo lugar
apaga.

```asm
        ORG $3000
        LD A,($2F01)    ; linha y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x 32
        LD A,($2F00)    ; coluna de byte
        LD E,A
        LD D,0
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; destino na tela
        LD DE,($2F02)   ; desenho
        LD B,8          ; 8 linhas
LINHA:  PUSH BC
        PUSH HL
        LD A,(DE)
        XOR (HL)        ; primeiro byte da linha
        LD (HL),A
        INC HL
        INC DE
        LD A,(DE)
        XOR (HL)        ; segundo byte
        LD (HL),A
        INC DE
        POP HL
        LD BC,32
        ADD HL,BC       ; linha seguinte da tela
        POP BC
        DJNZ LINHA
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM desenho da nave: 8 linhas de 2 bytes no buffer
110 FOR I=0 TO 15:READ V:POKE 12544+I,V:NEXT
120 GR6
130 COLOR=2:CIRCLE 20,20,12
140 POKE 12034,0:POKE 12035,49:REM desenho em 12544
150 FOR X=0 TO 28
160 POKE 12032,X:POKE 12033,90
170 CALL 12288:REM desenha
180 FOR J=1 TO 60:NEXT
190 CALL 12288:REM apaga (XOR de novo)
200 NEXT
210 TEXT
220 DATA 0,0, 0,192, 3,240, 15,252, 63,255, 15,252, 3,240, 0,0
900 DATA 58,1,47,38,0,111,41,41,41,41,41,58
910 DATA 0,47,95,22,0,25,17,0,128,25,237,91
920 DATA 2,47,6,8,197,229,26,174,119,35,19,26
930 DATA 174,119,19,225,1,32,0,9,193,16,237,201
940 DATA -1
```

(Comandos novos da ROM A nesta listagem: `GR6` e `CIRCLE`.)

A nave atravessa a tela desenhando e apagando a cada passo, sem
deixar rastro e sem guardar fundo. O desenho em bytes usa os índices
de cor: 192 é `11000000`, um ponto da cor 3 seguido de três da cor
0; como o desenho é por XOR, os pontos de cor 0 do desenho não
mexem no fundo. É o truque clássico do sprite barato — com o limite
de que, sobre fundo colorido, as cores se misturam por XOR em vez
de cobrir. Para sprite que cobre, guarde o fundo antes e restaure
depois (a troca de blocos é a ferramenta), pagando memória e tempo.

### 3.2 Campo de estrelas

Pontos esparsos em posições pseudoaleatórias: o fundo de qualquer
jogo espacial. Aqui o ponto é desenhado com máscara, ponto a ponto,
porque estrela não se alinha a byte. O acaso vem de um gerador de
deslocamento (LFSR) de 16 bits guardado na caixa postal.

**Interface.** Pressupõe `GR6`. Entrada: quantidade de estrelas em
12032, semente em 12033 (palavra, diferente de zero). Saída: a
semente avança — chamar de novo continua o campo de onde parou.

```asm
        ORG $3000
        LD A,($2F00)
        OR A
        RET Z
        LD B,A          ; estrelas restantes
ESTRELA:
        PUSH BC
        CALL ACASO      ; HL = numero pseudoaleatorio
        LD A,L
        AND 127         ; x de 0 a 127
        LD ($2F03),A    ; guarda x
        CALL ACASO
        LD A,L
        CP 192
        JR C,YBOM
        SUB 192         ; y de 0 a 191 (dobra a faixa alta)
YBOM:   LD ($2F04),A    ; guarda y
        CALL PONTO
        POP BC
        DJNZ ESTRELA
        RET
ACASO:  LD HL,($2F01)   ; estado do gerador
        XOR A           ; carry limpo para o deslocamento
        LD A,H
        RRA             ; desloca o estado para a direita
        LD H,A
        LD A,L
        RRA
        LD L,A
        JR NC,SEM      ; bit que saiu era 0: nada a misturar
        LD A,H
        XOR $B4
        LD H,A
SEM:    LD ($2F01),HL
        RET
PONTO:  LD A,($2F04)    ; y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x 32
        LD A,($2F03)    ; x
        SRL A
        SRL A           ; coluna de byte
        LD E,A
        LD D,0
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; byte do ponto
        LD A,($2F03)
        AND 3           ; posicao dentro do byte
        LD B,A
        LD A,$C0        ; mascara da cor 3 na primeira posicao
        INC B
        DEC B
        JR Z,APLICA     ; posicao 0: mascara pronta
DESCE:  SRL A
        SRL A           ; desce dois bits por posicao
        DJNZ DESCE
APLICA: OR (HL)         ; acende os dois bits da estrela
        LD (HL),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6
110 POKE 12032,120
120 POKE 12033,77:POKE 12034,33:REM semente
130 CALL 12288
140 COLOR2=3:CIRCLE 100,30,14
150 IF PEEK(285)=0 THEN 150
160 TEXT
900 DATA 58,0,47,183,200,71,197,205,36,48,125,230
910 DATA 127,50,3,47,205,36,48,125,254,192,56,2
920 DATA 214,192,50,4,47,205,56,48,193,16,227,201
930 DATA 42,1,47,175,124,31,103,125,31,111,48,4
940 DATA 124,238,180,103,34,1,47,201,58,4,47,38
950 DATA 0,111,41,41,41,41,41,58,3,47,203,63
960 DATA 203,63,95,22,0,25,17,0,128,25,58,3
970 DATA 47,230,3,71,62,192,4,5,40,6,203,63
980 DATA 203,63,16,250,182,119,201,-1
```

(Comandos novos da ROM A nesta listagem: `GR6`, `COLOR2` e
`CIRCLE`.)

Duas observações de método. A primeira: o gerador é determinístico —
mesma semente, mesmo céu. Isso é defeito para sorteio e virtude para
jogo: o campo de estrelas de um nível pode ser refeito igual a cada
partida, guardando só a semente. A segunda: a rotina guarda x e y
em bytes de trabalho da caixa postal (12035 e 12036) porque as
sub-rotinas internas destroem registradores; declarar a área de
trabalho na interface evita surpresa em quem chama.

## Capítulo 4 — HGR2 aplicado: linha em alta resolução

O `HGR2` (comando novo da ROM A) é o modo de 256×192 pontos em preto
e verde, um bit por ponto: 32 bytes por linha, o ponto da esquerda
no bit alto do byte. O BASIC traça linhas com `PLOT ... TO`; a
aplicação em linguagem de máquina traça a mesma linha sem sair da
rotina — útil dentro de desenho maior, onde chamar o BASIC a cada
segmento quebraria o ritmo.

O algoritmo é o de Bresenham: andar pelo eixo maior e decidir, com
aritmética inteira e um erro acumulado, quando dar o passo no eixo
menor. Sem divisão, sem ponto flutuante, um ponto por passo.

**Interface.** Pressupõe `HGR2` (ou `HGR`, mesmo formato). Entrada:
x inicial em 12032, y inicial em 12033, x final em 12034, y final
em 12035. Trabalho em 12038–12047.

```asm
        ORG $3000
; trabalho: DX $2F06, DY $2F08 (negativo), SX $2F0A, SY $2F0B,
; ERR $2F0C, X $2F0E, Y $2F0F
        LD A,($2F00)
        LD ($2F0E),A    ; X = x inicial
        LD A,($2F01)
        LD ($2F0F),A    ; Y = y inicial
        LD A,($2F02)
        LD B,A
        LD A,($2F00)
        CP B
        JR C,XSOBE      ; x inicial < x final
        JR Z,XIGUAL
        SUB B           ; DX = x inicial - x final
        LD C,$FF        ; SX = -1
        JR XGRAVA
XSOBE:  LD A,($2F00)
        LD C,A
        LD A,B
        SUB C           ; DX = x final - x inicial
        LD C,1          ; SX = +1
        JR XGRAVA
XIGUAL: XOR A
        LD C,1
XGRAVA: LD L,A
        LD H,0
        LD ($2F06),HL   ; DX
        LD A,C
        LD ($2F0A),A    ; SX
        LD A,($2F03)
        LD B,A
        LD A,($2F01)
        CP B
        JR C,YSOBE
        JR Z,YIGUAL
        SUB B
        LD C,$FF        ; SY = -1
        JR YGRAVA
YSOBE:  LD A,($2F01)
        LD C,A
        LD A,B
        SUB C
        LD C,1          ; SY = +1
        JR YGRAVA
YIGUAL: XOR A
        LD C,1
YGRAVA: LD L,A
        LD H,0
        XOR A
        SUB L
        LD L,A
        LD A,0
        SBC A,H
        LD H,A          ; HL = -abs(y final - y inicial)
        LD ($2F08),HL   ; DY (negativo, como pede o algoritmo)
        LD A,C
        LD ($2F0B),A    ; SY
        LD HL,($2F06)
        LD DE,($2F08)
        ADD HL,DE
        LD ($2F0C),HL   ; ERR = DX + DY
LACO:   CALL PONTO
        LD A,($2F0E)
        LD B,A
        LD A,($2F02)
        CP B
        JR NZ,SEGUE
        LD A,($2F0F)
        LD B,A
        LD A,($2F03)
        CP B
        RET Z           ; chegou ao destino
SEGUE:  LD HL,($2F0C)
        ADD HL,HL       ; E2 = 2 x ERR
        PUSH HL         ; guarda E2
        LD DE,($2F08)
        OR A
        SBC HL,DE       ; E2 - DY
        JP M,NAOX       ; E2 < DY: nao anda em x
        LD HL,($2F0C)
        LD DE,($2F08)
        ADD HL,DE
        LD ($2F0C),HL   ; ERR += DY
        LD A,($2F0A)
        LD B,A
        LD A,($2F0E)
        ADD A,B
        LD ($2F0E),A    ; X += SX
NAOX:   POP HL          ; E2 de volta
        LD DE,($2F06)
        OR A
        SBC HL,DE       ; E2 - DX
        JP M,ANDA_Y     ; E2 < DX: anda em y
        JR Z,ANDA_Y     ; E2 = DX: anda tambem
        JR LACO
ANDA_Y: LD HL,($2F0C)
        LD DE,($2F06)
        ADD HL,DE
        LD ($2F0C),HL   ; ERR += DX
        LD A,($2F0B)
        LD B,A
        LD A,($2F0F)
        ADD A,B
        LD ($2F0F),A    ; Y += SY
        JR LACO
PONTO:  LD A,($2F0F)    ; Y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; Y x 32
        LD A,($2F0E)    ; X
        SRL A
        SRL A
        SRL A           ; coluna de byte
        LD E,A
        LD D,0
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; byte do ponto
        LD A,($2F0E)
        AND 7           ; posicao dentro do byte
        LD B,A
        LD A,$80        ; mascara da primeira posicao
        INC B
        DEC B
        JR Z,MASCARA
DESCE:  SRL A
        DJNZ DESCE
MASCARA:
        OR (HL)
        LD (HL),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HGR2
110 FOR I=0 TO 12
120 POKE 12032,0:POKE 12033,I*16
130 POKE 12034,255:POKE 12035,191-I*16
140 CALL 12288
150 NEXT
160 CIRCLE 128,96,60
170 IF PEEK(285)=0 THEN 170
180 TEXT
900 DATA 58,0,47,50,14,47,58,1,47,50,15,47
910 DATA 58,2,47,71,58,0,47,184,56,7,40,15
920 DATA 144,14,255,24,13,58,0,47,79,120,145,14
930 DATA 1,24,3,175,14,1,111,38,0,34,6,47
940 DATA 121,50,10,47,58,3,47,71,58,1,47,184
950 DATA 56,7,40,15,144,14,255,24,13,58,1,47
960 DATA 79,120,145,14,1,24,3,175,14,1,111,38
970 DATA 0,175,149,111,62,0,156,103,34,8,47,121
980 DATA 50,11,47,42,6,47,237,91,8,47,25,34
990 DATA 12,47,205,208,48,58,14,47,71,58,2,47
1000 DATA 184,32,9,58,15,47,71,58,3,47,184,200
1010 DATA 42,12,47,41,229,237,91,8,47,183,237,82
1020 DATA 250,169,48,42,12,47,237,91,8,47,25,34
1030 DATA 12,47,58,10,47,71,58,14,47,128,50,14
1040 DATA 47,225,237,91,6,47,183,237,82,250,184,48
1050 DATA 40,2,24,182,42,12,47,237,91,6,47,25
1060 DATA 34,12,47,58,11,47,71,58,15,47,128,50
1070 DATA 15,47,24,158,58,15,47,38,0,111,41,41
1080 DATA 41,41,41,58,14,47,203,63,203,63,203,63
1090 DATA 95,22,0,25,17,0,128,25,58,14,47,230
1100 DATA 7,71,62,128,4,5,40,4,203,63,16,252
1110 DATA 182,119,201,-1
```

(Comandos novos da ROM A nesta listagem: `HGR2` e `CIRCLE`.)

Um feixe de linhas cruzadas desenhado pela rotina, com um círculo do
BASIC por cima. A mesma rotina, com a máscara trocada para dois bits
por ponto, desenha no `GR6`; e com `AND` do complemento da máscara
em vez de `OR`, apaga. Linha que desenha e apaga é a base de
animação por fio de arame.

## Capítulo 5 — Teclado de jogo: direção sem bloquear

Jogo não espera tecla: pergunta, a cada quadro, se há tecla e qual.
A aplicação aqui traduz a tecla em **direção codificada**, para o
laço principal não precisar conhecer códigos de letra: 1 esquerda,
2 direita, 3 cima, 4 baixo, 5 tiro (espaço), 6 sair (Q), 0 nenhuma
ou outra. As teclas são A, D, W, S, espaço e Q; o joystick, ligado
em paralelo à matriz, entra pelo mesmo caminho.

**Interface.** Saída: direção em 12032. Não bloqueia.

```asm
        ORG $3000
        CALL $C009      ; KEY?: ha tecla estavel?
        OR A
        JR Z,NENHUMA
        LD A,($011B)    ; codigo da tecla
        CP 'A'
        JR Z,ESQUERDA
        CP 'D'
        JR Z,DIREITA
        CP 'W'
        JR Z,CIMA
        CP 'S'
        JR Z,BAIXO
        CP 32
        JR Z,TIRO
        CP 'Q'
        JR Z,SAIR
NENHUMA:
        XOR A
        JR GRAVA
ESQUERDA:
        LD A,1
        JR GRAVA
DIREITA:
        LD A,2
        JR GRAVA
CIMA:   LD A,3
        JR GRAVA
BAIXO:  LD A,4
        JR GRAVA
TIRO:   LD A,5
        JR GRAVA
SAIR:   LD A,6
GRAVA:  LD ($2F00),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "A/D/W/S MOVEM, ESPACO ATIRA, Q SAI"
110 X=16:Y=8
120 CALL 12288
130 D=PEEK(12032)
140 IF D=1 AND X>0 THEN X=X-1
150 IF D=2 AND X<31 THEN X=X+1
160 IF D=3 AND Y>1 THEN Y=Y-1
170 IF D=4 AND Y<15 THEN Y=Y+1
180 IF D=6 THEN END
190 PRINT VTAB(Y);TAB(X+1);"*"
200 FOR J=1 TO 60:NEXT
210 PRINT VTAB(Y);TAB(X+1);" "
220 GOTO 120
900 DATA 205,9,192,183,40,27,58,27,1,254,65,40
910 DATA 23,254,68,40,23,254,87,40,23,254,83,40
920 DATA 23,254,32,40,23,254,81,40,23,175,24,22
930 DATA 62,1,24,18,62,2,24,14,62,3,24,10
940 DATA 62,4,24,6,62,5,24,2,62,6,50,0
950 DATA 47,201,-1
```

Uma estrela que anda pela tela de texto seguindo as teclas, com o
laço no BASIC e a leitura traduzida pela rotina. Repare no desenho:
apagar a posição antiga e desenhar a nova, nunca limpar a tela.
Segurar a tecla faz a estrela andar sem parar — em jogo, é o
comportamento esperado; em menu, combine com a espera de soltar.

## Capítulo 6 — Som aplicado: efeitos e melodia

O chip AY-3-8910 tem três canais de tom, um gerador de ruído,
mixer que abre e fecha tom e ruído por canal, volumes e envelope.
Comandado pelas portas `$20` (escolher registrador) e `$60` (gravar
no escolhido), sempre entre `DI` e `EI`, e respeitando a sombra do
mixer em `$0150`.

### 6.1 Biblioteca de efeitos

Quatro efeitos pelo código: 1 laser (período subindo depressa, som
descendo), 2 salto (período descendo, som subindo), 3 moeda (duas
notas curtas), 4 explosão (ruído com volume caindo). **Interface.**
Entrada: código do efeito em 12032. O canal 0 volta silencioso.

```asm
        ORG $3000
        LD A,($2F00)
        CP 1
        JR Z,LASER
        CP 2
        JR Z,SALTO
        CP 3
        JR Z,MOEDA
        CP 4
        JR Z,EXPLOSAO
        RET
LASER:  LD HL,120       ; periodo inicial (agudo)
        LD B,40
LACO1:  PUSH BC
        PUSH HL
        CALL TOM0
        POP HL
        LD DE,18
        ADD HL,DE       ; periodo cresce: som desce
        LD BC,900
        CALL PAUSA
        POP BC
        DJNZ LACO1
        JR SILENCIO
SALTO:  LD HL,700       ; periodo inicial (grave)
        LD B,40
LACO2:  PUSH BC
        PUSH HL
        CALL TOM0
        POP HL
        LD DE,-15
        ADD HL,DE       ; periodo diminui: som sobe
        LD BC,900
        CALL PAUSA
        POP BC
        DJNZ LACO2
        JR SILENCIO
MOEDA:  LD HL,214
        CALL TOM0
        LD BC,6000
        CALL PAUSA
        LD HL,160
        CALL TOM0
        LD BC,12000
        CALL PAUSA
        JR SILENCIO
EXPLOSAO:
        DI
        LD A,6
        OUT ($20),A     ; periodo do ruido
        LD A,18
        OUT ($60),A
        LD A,($0150)
        AND $F7         ; abre o ruido do canal 0 (bit 3)
        OR $01          ; fecha o tom do canal 0
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        LD B,16         ; volume de 15 ate 0
VOLUME: LD A,B
        DEC A
        PUSH BC
        DI
        LD C,A
        LD A,8
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        LD BC,5000
        CALL PAUSA
        POP BC
        DJNZ VOLUME
        DI
        LD A,($0150)
        OR $08          ; fecha o ruido de novo
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        RET
SILENCIO:
        DI
        LD A,8
        OUT ($20),A
        XOR A
        OUT ($60),A     ; volume zero
        EI
        RET
TOM0:   DI              ; periodo em HL, canal 0, volume 12
        LD A,0
        OUT ($20),A
        LD A,L
        OUT ($60),A
        LD A,1
        OUT ($20),A
        LD A,H
        AND $0F
        OUT ($60),A
        LD A,8
        OUT ($20),A
        LD A,12
        OUT ($60),A
        LD A,($0150)
        AND $FE         ; abre o tom do canal 0
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        RET
PAUSA:  DEC BC
        LD A,B
        OR C
        JR NZ,PAUSA
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "1 LASER  2 SALTO  3 MOEDA  4 EXPLOSAO  Q SAI"
110 IF PEEK(285)=0 THEN 110
120 C=PEEK(283)
130 IF C=81 THEN END
140 IF C>=49 AND C<=52 THEN POKE 12032,C-48:CALL 12288
150 IF PEEK(285)<>0 THEN 150
160 GOTO 110
900 DATA 58,0,47,254,1,40,13,254,2,40,35,254
910 DATA 3,40,57,254,4,40,79,201,33,120,0,6
920 DATA 40,197,229,205,179,48,225,17,18,0,25,1
930 DATA 132,3,205,222,48,193,16,237,24,123,33,188
940 DATA 2,6,40,197,229,205,179,48,225,17,241,255
950 DATA 25,1,132,3,205,222,48,193,16,237,24,97
960 DATA 33,214,0,205,179,48,1,112,23,205,222,48
970 DATA 33,160,0,205,179,48,1,224,46,205,222,48
980 DATA 24,71,243,62,6,211,32,62,18,211,96,58
990 DATA 80,1,230,247,246,1,50,80,1,79,62,7
1000 DATA 211,32,121,211,96,251,6,16,120,61,197,243
1010 DATA 79,62,8,211,32,121,211,96,251,1,136,19
1020 DATA 205,222,48,193,16,234,243,58,80,1,246,8
1030 DATA 50,80,1,79,62,7,211,32,121,211,96,251
1040 DATA 201,243,62,8,211,32,175,211,96,251,201,243
1050 DATA 62,0,211,32,125,211,96,62,1,211,32,124
1060 DATA 230,15,211,96,62,8,211,32,62,12,211,96
1070 DATA 58,80,1,230,254,50,80,1,79,62,7,211
1080 DATA 32,121,211,96,251,201,11,120,177,32,251,201
1090 DATA -1
```

Cada efeito é uma varredura de período ou de volume com pausas
curtas — a receita de quase todo som de jogo desta geração de
máquinas. Ajuste os passos e as pausas de ouvido: efeito sonoro se
afina escutando, não calculando.

### 6.2 Melodia em três canais

Tabela de passos: para cada passo, três períodos (palavras, um por
canal; zero silencia o canal naquele passo) e uma duração (byte).
Período zero nos três canais encerra. **Interface.** Tabela no
buffer 12544. Volumes fixos em 10.

```asm
        ORG $3000
        LD HL,$3100     ; tabela de passos
PASSO:  LD A,(HL)
        INC HL
        LD C,A
        LD A,(HL)
        INC HL
        OR C
        JR NZ,TOCA
        LD A,(HL)       ; confere o segundo canal
        INC HL
        LD C,A
        LD A,(HL)
        INC HL
        OR C
        JR NZ,TOCA2
        LD A,(HL)       ; e o terceiro
        INC HL
        LD C,A
        LD A,(HL)
        INC HL
        OR C
        JR Z,FIM        ; tres zeros: acabou
        JR TOCA3
TOCA:   DEC HL
        DEC HL
        JR PROGRAMA
TOCA2:  DEC HL
        DEC HL
        DEC HL
        DEC HL
        JR PROGRAMA
TOCA3:  DEC HL
        DEC HL
        DEC HL
        DEC HL
        DEC HL
        DEC HL
PROGRAMA:
        LD B,0          ; canal corrente
CANAL:  PUSH BC
        PUSH HL
        LD A,(HL)
        INC HL
        LD E,A
        LD A,(HL)
        LD D,A          ; DE = periodo do canal
        LD A,B
        ADD A,A         ; registrador do periodo fino
        DI
        OUT ($20),A
        LD A,E
        OUT ($60),A
        LD A,B
        ADD A,A
        INC A
        OUT ($20),A     ; periodo grosso
        LD A,D
        AND $0F
        OUT ($60),A
        LD A,B
        ADD A,8         ; volume do canal
        OUT ($20),A
        LD A,D
        OR E
        LD A,10
        JR NZ,VOLUME
        XOR A           ; periodo zero: canal mudo no passo
VOLUME: OUT ($60),A
        EI
        POP HL
        POP BC
        INC HL
        INC HL
        INC B
        LD A,B
        CP 3
        JR NZ,CANAL
        DI              ; abre os tres tons no mixer
        LD A,($0150)
        AND $F8
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        LD A,(HL)       ; duracao do passo
        INC HL
        OR A
        JP Z,PASSO
        LD B,A
ESPERA: PUSH BC
        LD BC,3000
PAUSA:  DEC BC
        LD A,B
        OR C
        JR NZ,PAUSA
        POP BC
        DJNZ ESPERA
        JP PASSO
FIM:    DI
        LD B,3
        LD A,8
MUDO:   OUT ($20),A
        PUSH AF
        XOR A
        OUT ($60),A
        POP AF
        INC A
        DJNZ MUDO
        EI
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM passos: canal0, canal1, canal2 (palavras), duracao
110 FOR I=0 TO 34:READ V:POKE 12544+I,V:NEXT
120 CALL 12288
130 PRINT "MELODIA TOCADA"
140 DATA 0,1,0,2,0,0,8
150 DATA 0,1,128,1,0,0,8
160 DATA 170,0,0,1,0,0,8
170 DATA 128,0,170,0,0,1,12
180 DATA 0,0,0,0,0,0,0
900 DATA 33,0,49,126,35,79,126,35,177,32,18,126
910 DATA 35,79,126,35,177,32,14,126,35,79,126,35
920 DATA 177,40,110,24,10,43,43,24,12,43,43,43
930 DATA 43,24,6,43,43,43,43,43,43,6,0,197
940 DATA 229,126,35,95,126,87,120,135,243,211,32,123
950 DATA 211,96,120,135,60,211,32,122,230,15,211,96
960 DATA 120,198,8,211,32,122,179,62,10,32,1,175
970 DATA 211,96,251,225,193,35,35,4,120,254,3,32
980 DATA 206,243,58,80,1,230,248,50,80,1,79,62
990 DATA 7,211,32,121,211,96,251,126,35,183,202,3
1000 DATA 48,71,197,1,184,11,11,120,177,32,251,193
1010 DATA 16,244,195,3,48,243,6,3,62,8,211,32
1020 DATA 245,175,211,96,241,60,16,246,251,201,-1
```

Quatro passos de harmonia simples. A tabela é dado, não código:
trocar a melodia é trocar os números, sem tocar na rotina. É o mesmo
desenho da sequência de notas de um canal, crescido para três.

## Capítulo 7 — Fita aplicada: o registro de recorde

Recorde que some ao desligar não é recorde. O formato de registro
deste capítulo guarda nome, placar e uma soma de verificação, pronto
para gravar em fita como bloco e conferir na volta:

| Bytes | Conteúdo |
|---|---|
| 0–9 | nome, completado com espaços |
| 10–11 | placar, byte menor primeiro |
| 12 | soma de verificação dos bytes 0–11 |
| 13 | marca de formato: 165 |

A rotina gera ou confere a soma. **Interface.** Registro no buffer
12544. Entrada: 0 em 12032 gera a marca e a soma; 1 confere.
Saída: estado em 12033 (0 = válido, 1 = inválido).

```asm
        ORG $3000
        LD HL,$3100
        LD B,12
        XOR A           ; soma
SOMA:   ADD A,(HL)
        INC HL
        DJNZ SOMA       ; HL aponta para a soma guardada
        LD C,A          ; soma calculada
        LD A,($2F00)
        OR A
        JR NZ,CONFERE
        LD A,C
        LD (HL),A       ; grava a soma
        INC HL
        LD (HL),165     ; marca de formato
        XOR A
        LD ($2F01),A    ; estado: valido
        RET
CONFERE:
        LD A,(HL)
        CP C
        JR NZ,INVALIDO
        INC HL
        LD A,(HL)
        CP 165
        JR NZ,INVALIDO
        XOR A
        LD ($2F01),A
        RET
INVALIDO:
        LD A,1
        LD ($2F01),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="MARCELO   "
110 FOR I=1 TO 10:POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12554,232:POKE 12555,3:REM placar 1000
130 POKE 12032,0:CALL 12288
140 PRINT "REGISTRO PRONTO, ESTADO ";PEEK(12033)
150 PRINT "PREPARE O GRAVADOR E APERTE RETURN"
160 INPUT Z$
170 TSAVE "RECORDE",12544,14
180 POKE 12032,1:CALL 12288
190 PRINT "CONFERENCIA: ";PEEK(12033)
900 DATA 33,0,49,6,12,175,134,35,16,252,79,58
910 DATA 0,47,183,32,10,121,119,35,54,165,175,50
920 DATA 1,47,201,126,185,32,11,35,126,254,165,32
930 DATA 5,175,50,1,47,201,62,1,50,1,47,201
940 DATA -1
```

O bloco gravado com `TSAVE` é lido de volta pelo programa que
conhece o formato — o jogo em modo de jogo, que carrega o bloco e
confere a soma antes de aceitar o recorde. Leitura com soma errada é
fita defeituosa ou bloco trocado: o programa mantém o recorde
anterior e avisa, em vez de aceitar número inventado pelo ruído.
Formato com marca e soma é o mínimo de educação de qualquer dado que
viaja em fita.

## Capítulo 8 — Peças de jogo

### 8.1 Colisão entre retângulos

Dois retângulos colidem quando se sobrepõem nos dois eixos. A conta
é quatro comparações: a esquerda de um é menor que a direita do
outro, e vice-versa, em x e em y. **Interface.** Entrada: caixa A em
12032–12035 (x, y, largura, altura), caixa B em 12036–12039.
Saída: 1 em 12040 se colidem, 0 se não. Coordenadas e tamanhos
pequenos, sem passar de 255 nas somas.

```asm
        ORG $3000
        LD A,($2F04)    ; B.x
        LD B,A
        LD A,($2F06)    ; B.largura
        ADD A,B         ; B direita
        LD B,A
        LD A,($2F00)    ; A.x
        CP B
        JR NC,NAO       ; A.x >= B direita: separados
        LD A,($2F00)
        LD B,A
        LD A,($2F02)    ; A.largura
        ADD A,B         ; A direita
        LD B,A
        LD A,($2F04)    ; B.x
        CP B
        JR NC,NAO
        LD A,($2F05)    ; B.y
        LD B,A
        LD A,($2F07)    ; B.altura
        ADD A,B         ; B base
        LD B,A
        LD A,($2F01)    ; A.y
        CP B
        JR NC,NAO
        LD A,($2F01)
        LD B,A
        LD A,($2F03)    ; A.altura
        ADD A,B         ; A base
        LD B,A
        LD A,($2F05)    ; B.y
        CP B
        JR NC,NAO
        LD A,1
        JR GRAVA
NAO:    XOR A
GRAVA:  LD ($2F08),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM nave em (60,180) tamanho 8x6; bloco desce em x=64
110 POKE 12032,60:POKE 12033,180:POKE 12034,8:POKE 12035,6
120 POKE 12036,64:POKE 12037,0:POKE 12038,4:POKE 12039,6
130 FOR Y=0 TO 190 STEP 10
140 POKE 12037,Y
150 CALL 12288
160 PRINT "Y=";Y;" COLISAO=";PEEK(12040)
170 NEXT
900 DATA 58,4,47,71,58,6,47,128,71,58,0,47
910 DATA 184,48,49,58,0,47,71,58,2,47,128,71
920 DATA 58,4,47,184,48,34,58,5,47,71,58,7
930 DATA 47,128,71,58,1,47,184,48,19,58,1,47
940 DATA 71,58,3,47,128,71,58,5,47,184,48,4
950 DATA 62,1,24,1,175,50,8,47,201,-1
```

A colisão acende quando o bloco alcança a faixa da nave. Repare que
encostar não é colidir: se a base do bloco é exatamente o topo da
nave, as caixas só se tocam, e a resposta é 0 — a comparação com
`JR NC` trata a borda como separação, que é o comportamento que o
jogador espera.

### 8.2 Placar em BCD

Placar que nasce decimal e se mostra decimal pode viver em BCD: cada
byte guarda dois dígitos, e a instrução `DAA` corrige a soma para
voltar ao formato. **Interface.** Entrada: placar de três bytes
(seis dígitos) em 12032–12034, byte menor primeiro; pontos a somar,
em BCD de um byte (00 a 99), em 12035. Saída: placar atualizado no
mesmo lugar; vai-um além de 999999 em 12036.

```asm
        ORG $3000
        LD A,($2F00)
        LD B,A
        LD A,($2F03)    ; pontos
        ADD A,B
        DAA             ; volta ao BCD
        LD ($2F00),A
        LD A,($2F01)
        ADC A,0
        DAA
        LD ($2F01),A
        LD A,($2F02)
        ADC A,0
        DAA
        LD ($2F02),A
        LD A,0
        ADC A,0         ; vai-um final
        LD ($2F04),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,153:POKE 12033,153:POKE 12034,9:REM 099999
110 POKE 12035,1:REM mais 1 ponto
120 CALL 12288
130 FOR I=12034 TO 12032 STEP -1
140 B=PEEK(I):PRINT INT(B/16);B-16*INT(B/16);
150 NEXT:PRINT
160 PRINT "VAI-UM ";PEEK(12036)
900 DATA 58,0,47,71,58,3,47,128,39,50,0,47
910 DATA 58,1,47,206,0,39,50,1,47,58,2,47
920 DATA 206,0,39,50,2,47,62,0,206,0,50,4
930 DATA 47,201,-1
```

De 099999 mais 1 para 100000, sem conversão nenhuma: os bytes já são
os dígitos, prontos para imprimir nibble a nibble. Atenção ao
`ADC A,0` seguido de `DAA`: o vai-um da soma BCD anterior entra na
conta e o ajuste se repete — é a soma larga em BCD, byte a byte,
como a soma binária larga usa o carry.

### 8.3 Acaso com estado declarado

O gerador das estrelas, isolado como peça: estado de dois bytes na
caixa postal, cada chamada avança o estado e devolve um byte.
**Interface.** Entrada e estado: semente em 12032 (palavra, diferente
de zero). Saída: byte pseudoaleatório em 12034.

```asm
        ORG $3000
        LD HL,($2F00)
        XOR A
        LD A,H
        RRA
        LD H,A
        LD A,L
        RRA
        LD L,A
        JR NC,SEM
        LD A,H
        XOR $B4         ; mistura quando o bit que saiu era 1
        LD H,A
SEM:    LD ($2F00),HL
        LD A,L
        XOR H           ; combina as metades para a saida
        LD ($2F02),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,77:POKE 12033,33
110 FOR I=1 TO 20
120 CALL 12288
130 PRINT PEEK(12034);" ";
140 NEXT
150 PRINT
900 DATA 42,0,47,175,124,31,103,125,31,111,48,4
910 DATA 124,238,180,103,34,0,47,125,172,50,2,47
920 DATA 201,-1
```

Mesma semente, mesma sequência — para o jogo, isso é recurso: nível
refeito igual, partida reproduzível, defeito repetível. Para variar
a cada partida, semeie com algo que muda, como o tempo que o jogador
demorou no menu, contado em laço de espera de tecla.

## Capítulo 9 — Projeto completo: Desvie dos blocos

Um jogo inteiro em assembly, chamado de um programa BASIC que só
prepara a tela, entrega velocidade e semente, e lê o resultado.
Seis blocos caem em colunas de byte no `GR6`; a nave, de três bytes
de largura, anda com A e D; bloco que passa vira ponto; bloco que
alcança a nave encerra a partida; Q sai a qualquer momento.

Repare na arquitetura, que é a do Capítulo 1 em tamanho real:
**estado** dentro da rotina (nave, placar, semente, tabela de
blocos, com modelo inicial copiado a cada partida), **laço de
quadro** (apagar, atualizar, ler tecla, desenhar, esperar),
**desenho** por retângulos alinhados ao byte — apagar é desenhar com
padrão zero — e **tempo** regulado por unidades de pausa vindas da
caixa postal. A colisão é a comparação de coluna e faixa do
Capítulo 8, simplificada pelo alinhamento.

**Interface.** Pressupõe `GR6` ativado pelo BASIC. Entrada:
velocidade em 12035 (unidades de pausa por quadro; maior, mais
lento), semente em 12036 (palavra; zero usa a padrão). Saída: placar
em 12032 (palavra), motivo em 12034 (0 = saiu com Q, 1 = colidiu).
Endereço fixo: 12288 — a rotina guarda estado e tabelas próprios e
não é relocável.

```asm
        ORG $3000
; Desvie dos blocos - jogo completo no GR6.
; Entrada: velocidade em 12035, semente em 12036 (palavra).
; Saida: placar em 12032 (palavra), motivo em 12034
; (0 = saiu com Q, 1 = colidiu). Endereco fixo: 12288.
INICIO: LD A,14
        LD (NAVE),A
        LD HL,0
        LD (PLACAR),HL
        LD HL,($2F04)   ; semente
        LD A,H
        OR L
        JR NZ,SEMEIA
        LD HL,$214D
SEMEIA: LD (SEMENTE),HL
        LD HL,MODELO
        LD DE,BLOCOS
        LD BC,18
        LDIR            ; estado inicial dos 6 blocos
QUADRO: XOR A
        CALL DESENHA_BLOCOS   ; apaga blocos (padrao 0)
        XOR A
        CALL DESENHA_NAVE     ; apaga a nave
        CALL ATUALIZA         ; move blocos; pode colidir
        LD A,($2F02)
        CP 1
        RET Z           ; colidiu: motivo ja gravado
        CALL TECLA
        CP 1
        RET Z           ; Q: motivo 0 ja gravado
        LD A,$FF
        CALL DESENHA_BLOCOS   ; desenha blocos (cor 3)
        LD A,$55
        CALL DESENHA_NAVE     ; desenha a nave (cor 1)
        LD A,($2F03)    ; velocidade: unidades de pausa
        OR A
        JR NZ,PAUSA_Q
        LD A,1
PAUSA_Q:
        LD B,A
ESPERA: PUSH BC
        LD BC,600
PAUSA:  DEC BC
        LD A,B
        OR C
        JR NZ,PAUSA
        POP BC
        DJNZ ESPERA
        JR QUADRO
DESENHA_BLOCOS:
        LD (PADRAO),A
        LD IX,BLOCOS
        LD B,6
DB_LACO:
        PUSH BC
        LD D,(IX+0)     ; coluna
        LD E,(IX+1)     ; linha
        LD B,6          ; altura
        LD C,1          ; largura em bytes
        LD A,(PADRAO)
        CALL RETANG
        INC IX
        INC IX
        INC IX
        POP BC
        DJNZ DB_LACO
        RET
DESENHA_NAVE:
        LD (PADRAO),A
        LD A,(NAVE)
        LD D,A          ; coluna da nave
        LD E,186        ; linha da nave
        LD B,4          ; altura
        LD C,3          ; largura em bytes
        LD A,(PADRAO)
        JP RETANG
RETANG: LD (PADRAO),A
        PUSH BC
        LD H,0
        LD L,E
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x 32
        LD E,D
        LD D,0
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE
        POP BC
R_LINHA:
        PUSH HL
        PUSH BC
R_COL:  LD A,(PADRAO)
        LD (HL),A
        INC HL
        DEC C
        JR NZ,R_COL
        POP BC
        POP HL
        LD DE,32
        ADD HL,DE
        DJNZ R_LINHA
        RET
ATUALIZA:
        LD IX,BLOCOS
        LD B,6
AT_LACO:
        PUSH BC
        LD A,(IX+1)
        ADD A,(IX+2)    ; y += velocidade
        LD (IX+1),A
        CP 180
        JR C,AT_PROX    ; ainda nao alcancou a nave
        LD A,(IX+0)     ; coluna do bloco
        LD C,A
        LD A,(NAVE)
        CP C
        JR Z,COLIDIU
        INC A
        CP C
        JR Z,COLIDIU
        INC A
        CP C
        JR Z,COLIDIU
        LD A,(IX+1)
        CP 186
        JR C,AT_PROX    ; passou ao lado, ainda caindo
        LD (IX+1),0     ; renasce no topo
        CALL ACASO
        AND 31
        LD (IX+0),A     ; coluna nova
        LD HL,(PLACAR)
        INC HL
        LD (PLACAR),HL
        LD ($2F00),HL
AT_PROX:
        INC IX
        INC IX
        INC IX
        POP BC
        DJNZ AT_LACO
        XOR A
        LD ($2F02),A    ; motivo 0 por enquanto
        RET
COLIDIU:
        POP BC
        LD HL,(PLACAR)
        LD ($2F00),HL
        LD A,1
        LD ($2F02),A    ; motivo 1: colidiu
        RET
TECLA:  CALL $C009      ; KEY?
        OR A
        JR Z,SEM_TECLA
        LD A,($011B)
        CP 'Q'
        JR Z,SAI
        CP 'A'
        JR Z,ESQUERDA
        CP 'D'
        JR Z,DIREITA
SEM_TECLA:
        XOR A
        RET
SAI:    XOR A
        LD ($2F02),A    ; motivo 0: saiu com Q
        LD HL,(PLACAR)
        LD ($2F00),HL
        LD A,1
        RET
ESQUERDA:
        LD A,(NAVE)
        OR A
        JR Z,SEM_TECLA
        DEC A
        LD (NAVE),A
        XOR A
        RET
DIREITA:
        LD A,(NAVE)
        CP 29
        JR NC,SEM_TECLA
        INC A
        LD (NAVE),A
        XOR A
        RET
ACASO:  LD HL,(SEMENTE)
        XOR A
        LD A,H
        RRA
        LD H,A
        LD A,L
        RRA
        LD L,A
        JR NC,SEM_MISTURA
        LD A,H
        XOR $B4
        LD H,A
SEM_MISTURA:
        LD (SEMENTE),HL
        LD A,L
        XOR H
        RET
NAVE:   DB 14
PLACAR: DW 0
SEMENTE:
        DW $214D
PADRAO: DB 0
MODELO: DB 3,0,2, 9,30,3, 15,60,2, 21,90,3, 27,120,2, 6,150,3
BLOCOS: DS 18
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "DESVIE DOS BLOCOS"
110 PRINT "A E D MOVEM A NAVE. Q SAI."
120 INPUT "VELOCIDADE (2 RAPIDO, 8 LENTO)";V
130 GR6
140 POKE 12035,V
150 POKE 12036,77:POKE 12037,33
160 CALL 12288
170 TEXT
180 PRINT "PLACAR: ";PEEK(12032)+256*PEEK(12033)
190 IF PEEK(12034)=1 THEN PRINT "UM BLOCO ALCANCOU A NAVE."
200 IF PEEK(12034)=0 THEN PRINT "PARTIDA ENCERRADA PELO JOGADOR."
900 DATA 62,14,50,107,49,33,0,0,34,108,49,42
910 DATA 4,47,124,181,32,3,33,77,33,34,110,49
920 DATA 33,113,49,17,131,49,1,18,0,237,176,175
930 DATA 205,91,48,175,205,127,48,205,186,48,58,2
940 DATA 47,254,1,200,205,24,49,254,1,200,62,255
950 DATA 205,91,48,62,85,205,127,48,58,3,47,183
960 DATA 32,2,62,1,71,197,1,88,2,11,120,177
970 DATA 32,251,193,16,244,24,200,50,112,49,221,33
980 DATA 131,49,6,6,197,221,86,0,221,94,1,6
990 DATA 6,14,1,58,112,49,205,146,48,221,35,221
1000 DATA 35,221,35,193,16,230,201,50,112,49,58,107
1010 DATA 49,87,30,186,6,4,14,3,58,112,49,195
1020 DATA 146,48,50,112,49,197,38,0,107,41,41,41
1030 DATA 41,41,90,22,0,25,17,0,128,25,193,229
1040 DATA 197,58,112,49,119,35,13,32,248,193,225,17
1050 DATA 32,0,25,16,238,201,221,33,131,49,6,6
1060 DATA 197,221,126,1,221,134,2,221,119,1,254,180
1070 DATA 56,47,221,126,0,79,58,107,49,185,40,51
1080 DATA 60,185,40,47,60,185,40,43,221,126,1,254
1090 DATA 186,56,22,221,54,1,0,205,85,49,230,31
1100 DATA 221,119,0,42,108,49,35,34,108,49,34,0
1110 DATA 47,221,35,221,35,221,35,193,16,186,175,50
1120 DATA 2,47,201,193,42,108,49,34,0,47,62,1
1130 DATA 50,2,47,201,205,9,192,183,40,15,58,27
1140 DATA 1,254,81,40,10,254,65,40,19,254,68,40
1150 DATA 27,175,201,175,50,2,47,42,108,49,34,0
1160 DATA 47,62,1,201,58,107,49,183,40,235,61,50
1170 DATA 107,49,175,201,58,107,49,254,29,48,222,60
1180 DATA 50,107,49,175,201,42,110,49,175,124,31,103
1190 DATA 125,31,111,48,4,124,238,180,103,34,110,49
1200 DATA 125,172,201,14,0,0,77,33,0,3,0,2
1210 DATA 9,30,3,15,60,2,21,90,3,27,120,2
1220 DATA 6,150,3,0,0,0,0,0,0,0,0,0
1230 DATA 0,0,0,0,0,0,0,0,0,-1
```

(Comando novo da ROM A nesta listagem: `GR6`.)

Melhorias na ordem em que um jogo pede: acelerar os blocos a cada
dez pontos (a velocidade de cada bloco já está na tabela); tiro com
espaço, apagando o bloco atingido e somando mais pontos; vidas, com
pausa e redesenho após a colisão; recorde gravado no formato do
Capítulo 7; efeito sonoro de colisão da biblioteca do Capítulo 6,
chamado como sub-rotina interna. Cada melhoria entra num lugar só do
laço de quadro — é para isso que a arquitetura serve.

## Capítulo 10 — Projeto híbrido: editor de sprite

Nem toda aplicação pede rotina nova: às vezes o BASIC, com leitura
instantânea de teclado e desenho por `PLOT`, é a ferramenta certa, e
a linguagem de máquina entra só no uso do resultado. Este editor
desenha um sprite monocromático de 8×8 numa grade ampliada no `GR6`
e exporta os oito bytes prontos para colar num `DATA`.

```basic
10 CLEAR 256,12031
20 DIM P(7,7)
30 X=0:Y=0
40 GR6
50 GOSUB 300
60 IF PEEK(285)=0 THEN 60
70 C=PEEK(283)
80 IF C=81 THEN 200
90 IF C=65 AND X>0 THEN X=X-1
100 IF C=68 AND X<7 THEN X=X+1
110 IF C=87 AND Y>0 THEN Y=Y-1
120 IF C=83 AND Y<7 THEN Y=Y+1
130 IF C=32 THEN P(X,Y)=1-P(X,Y)
140 GOSUB 300
150 IF PEEK(285)<>0 THEN 150
160 GOTO 60
200 TEXT
210 PRINT "BYTES DO SPRITE:"
220 FOR J=0 TO 7
230 V=0
240 FOR I=0 TO 7
250 V=V*2+P(I,J)
260 NEXT
270 PRINT V;
280 NEXT
290 PRINT:END
300 REM desenha a grade 8x8 ampliada
310 FOR J=0 TO 7
320 FOR I=0 TO 7
330 IF P(I,J)=1 THEN COLOR=3
340 IF P(I,J)=0 THEN COLOR=0
350 FOR K=0 TO 7
360 PLOT I*12+16,J*12+16+K TO I*12+23,J*12+16+K
370 NEXT
380 NEXT
390 NEXT
400 COLOR2=2
410 PLOT X*12+14,Y*12+14 TO X*12+25,Y*12+14 TO X*12+25,Y*12+25 TO X*12+14,Y*12+25 TO X*12+14,Y*12+14
420 RETURN
```

(Comandos novos da ROM A nesta listagem: `GR6` e `COLOR2`.)

A grade é redesenhada inteira a cada tecla — em editor, onde o ritmo
é o do dedo, isso basta e simplifica. Os bytes exportados são um por
linha, bit alto à esquerda: o formato de um sprite de um bit por
ponto, pronto para a rotina de desenho que o leitor escrever a
partir da do Capítulo 3, trocando os dois bytes de cor por um byte
monocromático.

## Capítulo 11 — Distribuir a aplicação

Aplicação pronta pede forma de entrega. Três degraus, do mais simples
ao mais completo:

1. **Programa BASIC com `DATA`**, salvo com `SAVE`. A rotina viaja
   dentro da listagem; quem recebe roda e pronto. É a forma de tudo
   neste livro.
2. **Bloco com `TSAVE`** para a rotina ou para os dados (recorde,
   nível, tabela de melodia), com nome, marca de formato e soma de
   verificação, como no Capítulo 7.
3. **Programa em modo de jogo**: bloco carregado pelo `TLOAD`,
   executando a partir de `$0200`, variáveis na página
   `$0100`–`$01FF`, serviços pela tabela de saltos em `$C000`. É a
   forma do jogo que assume a máquina inteira — sem BASIC em volta,
   o laço de quadro, a leitura de teclado e a saída para o sistema
   são todos responsabilidade do programa.

Em qualquer degrau, entregue junto: nome e versão, interface
declarada, teclas de comando, e o que acontece ao sair. Aplicação
que não diz como sai, não está terminada.

## Apêndice A — Peças e onde foram usadas

| Peça | Capítulo | Reuso natural |
|---|---|---|
| escrita direta na tela de texto | 2 | menu, placar fixo, aviso |
| sprite XOR alinhado ao byte | 3 | personagem, cursor gráfico |
| acaso LFSR com estado declarado | 3, 8 | nível reproduzível, sorteio |
| linha de Bresenham | 4 | desenho, mira, fio de arame |
| direção codificada sem bloquear | 5 | qualquer jogo |
| efeitos por varredura | 6 | confirmação, erro, prêmio |
| tabela de melodia | 6 | tema, jingle de fim |
| registro com soma de verificação | 7 | recorde, nível, configuração |
| colisão de retângulos | 8 | jogo, editor, seleção |
| placar BCD | 8 | pontos, relógio, contagem decimal |
| laço de quadro completo | 9 | o esqueleto de qualquer jogo |

## Apêndice B — Exercícios

1. Na moldura (2.1), desenhe uma segunda moldura dentro da primeira
   com outra chamada, e escreva o título sobre a borda superior.
2. No sprite XOR (3.1), faça a nave andar também na vertical com W
   e S, lendo a direção da rotina do Capítulo 5.
3. Nas estrelas (3.2), chame a rotina de novo com a mesma semente
   continuada e veja o céu engrossar sem repetir pontos.
4. Na linha (4), desenhe um polígono fechado ligando os vértices de
   uma estrela de cinco pontas.
5. Nos efeitos (6.1), crie o efeito 5: dois cliques secos de
   confirmação.
6. No jogo (9), acelere os blocos a cada dez pontos mexendo na
   velocidade da tabela, e declare a mudança na interface.
7. No editor (10), exporte também o sprite invertido (bits
   trocados) para uso como máscara.

**Respostas comentadas.** 1) A segunda chamada usa coluna, linha,
largura e altura menores; o título é `PRINT` posicionado sobre a
borda. 2) A direção codificada entra no laço do BASIC; a rotina do
sprite não muda, só os parâmetros. 3) A semente avança a cada
estrela; a segunda chamada continua a sequência, sem repetir o céu.
4) Cinco chamadas da rotina, cada uma do vértice ao seguinte,
fechando no primeiro. 5) Dois períodos curtos com pausa entre eles,
volume fechando no fim — a receita do efeito de moeda, mais seca.
6) Ao renascer um bloco, se o placar é múltiplo de dez, some 1 à
velocidade dele até um teto declarado. 7) O byte invertido é
255 menos o byte exportado, linha a linha.
