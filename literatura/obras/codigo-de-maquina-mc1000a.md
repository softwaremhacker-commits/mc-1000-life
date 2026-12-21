# Código de Máquina no MC-1000A

Preparado por Marcelo Coelho Silva

Este livro é uma oficina. Ele não ensina a linguagem de máquina
instrução por instrução — para isso há o curso *Programando em
Assembly Z80 no MC-1000A* — nem é um repertório de rotinas prontas,
como as *40 Rotinas em Linguagem de Máquina para o MC-1000A*. O
assunto aqui é a **prática**: como embutir código de máquina nos seus
programas BASIC do dia a dia, onde guardar cada bloco, como passar
parâmetros com o `POKE` e com o `USR`, como carregar, conferir,
gravar em fita, depurar com o monitor `DEBUG` e sair do aperto
quando algo trava.

O leitor imaginado já programa em BASIC e já viu assembly alguma
vez. As rotinas são novas e comentadas, pensadas como ferramentas de
bancada: analisar um vetor, trocar dois blocos, procurar uma
sequência, contar letras de um texto, desenhar um retângulo cheio,
rolar a tela de texto, tocar uma sequência de notas. Cada uma vem
com interface declarada e programa BASIC completo que a carrega e
executa.

Convenções de toda a coleção, mantidas aqui: caixa postal em **12032**
(`$2F00`), rotina em **12288** (`$3000`), buffers em **12544**
(`$3100`) e **12800** (`$3200`), proteção com `CLEAR 256,12031` na
primeira linha. Valores de dois bytes entram e saem com o byte menor
primeiro. Tudo roda só com a ROM A e a própria fita; os comandos
novos da ROM A usados nas listagens — `GR6`, `COLOR2`, `CIRCLE`,
`BEEP`, `NOBEEP` — são declarados onde aparecem. As listagens foram
montadas e conferidas byte a byte, e os bytes das linhas `DATA` são
os bytes montados.

## Capítulo 1 — Quando o código de máquina vale a pena

Nem todo programa precisa de linguagem de máquina, e embutir código
onde o BASIC bastava só acrescenta risco. A decisão prática passa
por três perguntas.

**O laço é o gargalo?** Se o programa passa a maior parte do tempo
num laço apertado — percorrer uma tabela, mover pontos na tela,
procurar um nome numa lista —, esse laço em linguagem de máquina
roda dezenas de vezes mais rápido. Se o tempo vai em `INPUT`,
`PRINT` e espera de tecla, acelerar o laço não muda nada que se
note.

**O BASIC não alcança?** Há coisas que os comandos não fazem:
escrever direto na memória de vídeo sem mover o cursor, ler o
teclado sem bloquear, programar um canal do chip de som com período
exato, trocar a paleta da tela inteira num instante. Aí o código de
máquina não é otimização: é a única porta.

**O tamanho importa?** Uma rotina de 30 bytes substitui, às vezes,
uma página de BASIC — mas os bytes dela moram num `DATA` que ninguém
lê com prazer. Em programa para guardar e reler daqui a meses, a
legibilidade do BASIC pode valer mais que a economia.

A regra de bolso desta oficina: **BASIC para a estrutura, código de
máquina para o trabalho pesado e para o acesso direto.** Menu,
entrada de dados, relatórios e lógica de negócio ficam no BASIC,
onde errar é barato. O laço quente e o byte de hardware vão para a
rotina, com interface pequena e declarada. Quase todo programa
híbrido bem-feito que você encontrar segue esse desenho.

Um aviso de método: meça antes de otimizar. Rode o programa BASIC
puro, sinta onde ele demora, e só então desça ao código de máquina
naquele ponto. Otimizar o trecho errado é o erro mais caro da
prática — custa o risco do código de máquina sem entregar a
velocidade.

## Capítulo 2 — O mapa de memória de quem embute código

Você não precisa do mapa inteiro da máquina; precisa saber onde pode
pisar. A RAM vai de `$0000` a `$3FFF` (0 a 16383). A ROM, com o
interpretador e os serviços, mora de `$C000` a `$FFFF`. A memória de
vídeo aparece a partir de `$8000` quando a janela está aberta
(Capítulo 6).

| Faixa | O que há | Pode usar? |
|---|---|---|
| `$0000`–`$00FF` | página zero: vetor de interrupção, sombras de porta, estado do bip em `$00F4` | ler sombras; escrever só sabendo |
| `$0100`–`$01FF` | sistema e modo de jogo: última tecla `$011B`, tecla apertada `$011D`, hooks, sombra do mixer `$0150`, nome de fita `$018D` | ler; hooks com cuidado |
| `$0200`–`$02FF` | buffer do editor; no modo de jogo, início do programa de fita | não, em modo BASIC |
| `$0300`–`$03D4` | área do BASIC: vetor `USR` em `$0303`, acumulador float em `$03BF` | vetor `USR` sim; o resto, não |
| `$03D5` em diante | programa BASIC, variáveis, área livre, pilha, strings | é do BASIC |
| acima do teto do `CLEAR` | a sua região protegida | sim: é para isso |
| `$8000`–`$97FF` | memória de vídeo (6 KiB), visível conforme a janela | sim, abrindo e fechando a janela |
| `$C000`–`$FFFF` | ROM e tabela de saltos em `$C000` | chamar pelos vetores; nunca escrever |

### Escolher os endereços

A convenção da coleção reserva a partir de 12032: caixa postal
(12032), rotina (12288), dois buffers (12544 e 12800). Sobram, entre
a caixa postal e a rotina, 256 bytes de folga para parâmetros e
tabelas curtas; acima de 12800, até 16383, há mais de 3,5 KiB para
buffers grandes, segunda rotina ou dados de nível.

Quando um programa precisa de mais de uma rotina ao mesmo tempo, o
desenho prático é um **mapa próprio**, anotado no início da listagem
BASIC em linhas `REM`:

```basic
10 CLEAR 256,11000
20 REM 11001-11255 caixa postal e tabelas
30 REM 11264 rotina de busca
40 REM 11520 rotina de tela
50 REM 12288 buffer de dados (4 KiB)
```

Três cuidados valem para qualquer mapa:

1. **O teto do `CLEAR` fica abaixo de tudo o que é seu.** Se a caixa
   postal desce, o teto desce junto.
2. **Buffers grandes pedem conta.** Um buffer de 4 KiB a partir de
   12288 termina em 16383, o último byte da RAM. Um byte a mais e a
   escrita cai fora da memória de trabalho.
3. **A pilha do BASIC desce do teto.** Com o teto em 12031, pilha e
   strings ocupam o espaço logo abaixo dele. Programa com muitas
   strings pede mais espaço de strings no `CLEAR` — e esse espaço
   sai da área livre, não da sua região.

### Endereços que o BASIC já expõe

Alguns endereços são úteis sem rotina nenhuma, só com `PEEK`:

| Endereço | Leitura |
|---:|---|
| 244 | bip de tecla: 1 ligado, 0 desligado (`BEEP`/`NOBEEP`) |
| 283 | código da última tecla detectada |
| 285 | diferente de zero enquanto há tecla apertada |
| 245 | sombra da porta de vídeo (o valor que o BASIC mantém) |

A leitura instantânea de teclado é o par 283/285: 285 diz se há
tecla, 283 diz qual. É a leitura de jogo, que não bloqueia. Para
esperar uma tecla com calma — menu, "aperte uma tecla" — o serviço
KEY da tabela de saltos (Capítulo 7) ou um laço sobre o 285
resolvem.

## Capítulo 3 — Carregadores: do DATA à memória, com conferência

A rotina nasce como bytes num `DATA` e precisa chegar à memória sem
erro de digitação. O carregador básico da coleção lê até o −1:

```basic
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
```

Ele é curto e funciona, mas tem um defeito de oficina: se um número
do `DATA` for digitado errado, a rotina carrega errada em silêncio,
e o defeito aparece só no `CALL` — longe da causa. O carregador com
**conferência** soma os bytes ao carregar e compara com uma soma
esperada, guardada no próprio programa:

```basic
10 CLEAR 256,12031
20 AD=12288:S=0
30 READ B:IF B<0 THEN 60
40 POKE AD,B:AD=AD+1:S=S+B:GOTO 30
60 READ E
70 IF S<>E THEN PRINT "ERRO DE DIGITACAO NO DATA":END
80 PRINT "ROTINA CARREGADA E CONFERIDA"
900 DATA 62,42,50,0,47,201,-1,462
```

A soma dos seis bytes (62+42+50+0+47+201) é 462. Se qualquer número
for trocado na digitação, a soma muda e o programa avisa antes de
chamar. Não é prova absoluta — duas trocas poderiam se compensar —
mas pega o erro comum, que é um dígito só. Para rotinas longas, some
também a quantidade de bytes e confira os dois números.

Outras formas de carregar, e quando cada uma serve:

- **`POKE` direto, byte a byte.** Para rotinas de até uns seis bytes
  (um `RET`, um desvio), dispensa o `DATA`. Acima disso, vira
  listagem ilegível.
- **`DATA` decimal.** O padrão da coleção: qualquer pessoa digita e
  confere, sem precisar converter nada.
- **`DATA` com texto hexadecimal.** Compacta a listagem, mas exige
  uma rotina BASIC de conversão e esconde erros de leitura. Vale
  para rotinas grandes distribuídas em papel; para uso próprio, o
  decimal é mais honesto.
- **Bloco de fita com `TSAVE`.** A rotina montada vira arquivo
  (Capítulo 8). É o caminho quando a rotina passa de algumas
  centenas de bytes ou quando vários programas compartilham a mesma.

### Relocação: a rotina pode morar em outro endereço?

Se a rotina só usa desvios relativos (`JR`, `DJNZ`) para os próprios
rótulos e endereços fixos para caixa postal, buffers e serviços da
ROM, ela funciona carregada em qualquer endereço, sem remontar. É o
caso das rotinas deste livro: mude o 12288 do carregador e o `CALL`
para outro endereço livre, e tudo continua igual. O que **não** se
move é a caixa postal nem os buffers declarados na interface —
quem quiser outra caixa postal troca os endereços `$2Fxx` na
listagem assembly e remonta, ou ajusta os bytes correspondentes no
`DATA` sabendo exatamente quais são.

Duas coisas quebram a relocação: `CALL` ou `JP` para rótulo interno
(endereço absoluto gravado na instrução) e tabela de endereços
dentro da rotina. Ao escrever rotina para embutir, prefira `JR` e
`CALL` apenas para serviços da ROM e sub-rotinas suas chamadas por
desvio relativo com retorno arranjado — ou aceite o endereço fixo e
declare-o na interface. Endereço fixo declarado é melhor que
relocação presumida.

## Capítulo 4 — Passar parâmetros: caixa postal e USR

### A caixa postal, com desenho

A caixa postal é um contrato: tantos bytes de entrada, tantos de
saída, nesta ordem, com estes significados. Desenhe o contrato antes
de escrever a rotina, e anote-o em `REM` no programa BASIC:

```basic
100 REM ENTRADA: 12032=quantidade  SAIDA: 12033=maior 12034=posicao
```

Regras práticas do contrato:

- **Quantidade zero é um caso, não um acidente.** Toda rotina que
  percorre um bloco decide o que faz com bloco vazio — em geral,
  devolve zero e volta. Contador que começa em zero e gira 256 vezes
  é o defeito clássico.
- **Palavra vai com o byte menor primeiro**, na entrada e na saída.
  No BASIC: `POKE 12032,V-256*INT(V/256):POKE 12033,INT(V/256)` para
  gravar, `PEEK(12032)+256*PEEK(12033)` para ler.
- **Erro volta pela caixa postal**, não por travamento: um byte de
  estado (0 = bem, 1 = parâmetro fora da faixa) custa pouco e salva
  o programa chamador de adivinhar.
- **A rotina não guarda estado escondido** entre chamadas, salvo
  quando o contrato diz. Rotina que lembra da chamada anterior sem
  declarar é fonte de defeito intermitente.

### USR: a rotina como função

O `USR(x)` chama uma rotina apontada pelo vetor em 771 (`$0303`),
passando `x` pelo acumulador float da ROM (o FAC, em `$03BF`–`$03C2`,
quatro bytes) e devolvendo como resultado o que estiver no FAC na
volta. Instalar são três `POKE`s: 195 é o código do salto `JP`,
seguido do endereço da rotina, byte menor primeiro. Para a rotina
em 12288:

```basic
POKE 771,195:POKE 772,0:POKE 773,48
```

Sem instalar, `USR(x)` dá erro — é o comportamento esperado.

O formato do número no FAC é o ponto flutuante de 32 bits da ROM: o
último byte (`$03C2`) é o expoente com viés de 128; zero é expoente
zero. Isso permite funções úteis sem tocar na mantissa. **Dobrar** um
número é somar 1 ao expoente; **dividir por dois** é subtrair 1.
Duas rotinas mínimas:

```asm
        ORG $3000
; USR que dobra o argumento: expoente + 1.
; Zero continua zero; expoente maximo nao e tocado.
        LD A,($03C2)    ; expoente do FAC
        OR A
        RET Z           ; zero: devolve zero
        CP 255
        RET Z           ; no limite: devolve como esta
        INC A
        LD ($03C2),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 771,195:POKE 772,0:POKE 773,48
110 PRINT USR(21);USR(0.5);USR(0);USR(-3)
900 DATA 58,194,3,183,200,254,255,200,60,50,194,3
910 DATA 201,-1
```

Saída: 42, 1, 0, −6. Repare que o sinal mora na mantissa e não é
tocado: dobrar funciona igual para negativos. A metade é o espelho:

```asm
        ORG $3000
; USR que divide o argumento por dois: expoente - 1.
; Expoente 1 vira 0, ou seja, o resultado e zero.
        LD A,($03C2)
        OR A
        RET Z
        DEC A
        LD ($03C2),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 771,195:POKE 772,0:POKE 773,48
110 PRINT USR(84);USR(1);USR(0)
900 DATA 58,194,3,183,200,61,50,194,3,201,-1
```

Saída: 42, 0,5, 0.

Uma terceira função de bolso: o **sinal** do argumento, devolvendo
−1, 0 ou 1 como número de verdade. O sinal é o bit alto do terceiro
byte do FAC (`$03C1`); a rotina monta o resultado escrevendo os
quatro bytes de −1, 0 ou 1:

```asm
        ORG $3000
; USR sinal: devolve -1, 0 ou 1 conforme o argumento.
        LD A,($03C2)    ; expoente
        OR A
        JR Z,ZERO
        LD A,($03C1)    ; byte com o bit de sinal
        AND $80
        JR Z,UM         ; sinal desligado: positivo
        LD A,$80        ; mantissa de -1
        JR GRAVA
UM:     XOR A           ; mantissa de 1
GRAVA:  LD ($03C1),A
        XOR A
        LD ($03BF),A
        LD ($03C0),A
        LD A,129        ; expoente de 1 (128 de vies + 1)
        LD ($03C2),A
        RET
ZERO:   XOR A
        LD ($03BF),A
        LD ($03C0),A
        LD ($03C1),A
        LD ($03C2),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 771,195:POKE 772,0:POKE 773,48
110 PRINT USR(7.5);USR(0);USR(-2)
900 DATA 58,194,3,183,40,28,58,193,3,230,128,40
910 DATA 4,62,128,24,1,175,50,193,3,175,50,191
920 DATA 3,50,192,3,62,129,50,194,3,201,175,50
930 DATA 191,3,50,192,3,50,193,3,50,194,3,201
940 DATA -1
```

Saída: 1, 0, −1.

### CALL ou USR?

| Situação | Porta |
|---|---|
| vários parâmetros, tabelas, blocos | `CALL` + caixa postal |
| um número entra, um número sai, dentro de expressão | `USR` |
| rotina de efeito (tela, som, tecla) | `CALL` |
| função usada muitas vezes numa conta | `USR` |

Para dois parâmetros no `USR`, o costume é chamar duas vezes: a
primeira guarda o valor na caixa postal, a segunda calcula. Funciona,
mas se a expressão ficar ilegível, volte ao `CALL` — clareza também
é desempenho, o do programador.

## Capítulo 5 — Ferramentas de bancada: vetores, blocos e textos

Cinco rotinas de uso geral, diferentes do repertório das *40
Rotinas*: aqui o foco é o que o programa BASIC de todo dia pede —
resumo de uma lista, soma larga, troca de blocos, procura de uma
sequência e contagem de um texto.

### 5.1 Maior, menor e onde estão

**Interface.** Entrada: quantidade em 12032 (1 a 255); bytes no
buffer 12544. Saída: maior em 12033, posição do maior em 12034,
menor em 12035, posição do menor em 12036. Posições contam de 0.
Quantidade zero devolve zeros. Empate fica com a primeira ocorrência.

```asm
        ORG $3000
        LD A,($2F00)    ; quantidade
        OR A
        JR Z,ZERA
        LD B,A          ; contador
        LD HL,$3100     ; buffer
        LD A,(HL)       ; primeiro byte e maior e menor
        LD ($2F01),A
        LD ($2F03),A
        XOR A
        LD ($2F02),A    ; posicoes iniciais: 0
        LD ($2F04),A
        LD C,0          ; posicao corrente
        DEC B
        RET Z           ; um byte so: ja esta respondido
LACO:   INC HL
        INC C
        LD A,(HL)
        LD D,A          ; candidato
        LD A,($2F01)
        CP D
        JR NC,NAOMAIOR  ; maior atual >= candidato
        LD A,D
        LD ($2F01),A
        LD A,C
        LD ($2F02),A
NAOMAIOR:
        LD A,($2F03)
        CP D
        JR C,NAOMENOR   ; menor atual < candidato
        JR Z,NAOMENOR   ; igual: fica a primeira ocorrencia
        LD A,D
        LD ($2F03),A
        LD A,C
        LD ($2F04),A
NAOMENOR:
        DJNZ LACO
        RET
ZERA:   XOR A
        LD ($2F01),A
        LD ($2F02),A
        LD ($2F03),A
        LD ($2F04),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 9:READ V:POKE 12544+I,V:NEXT
110 POKE 12032,10
120 CALL 12288
130 PRINT "MAIOR ";PEEK(12033);" NA POSICAO ";PEEK(12034)
140 PRINT "MENOR ";PEEK(12035);" NA POSICAO ";PEEK(12036)
150 DATA 12,7,99,7,40,99,3,58,21,64
900 DATA 58,0,47,183,40,59,71,33,0,49,126,50
910 DATA 1,47,50,3,47,175,50,2,47,50,4,47
920 DATA 14,0,5,200,35,12,126,87,58,1,47,186
930 DATA 48,8,122,50,1,47,121,50,2,47,58,3
940 DATA 47,186,56,10,40,8,122,50,3,47,121,50
950 DATA 4,47,16,220,201,175,50,1,47,50,2,47
960 DATA 50,3,47,50,4,47,201,-1
```

Resultado: maior 99 na posição 2 (a primeira das duas ocorrências),
menor 3 na posição 6.

### 5.2 Soma de um vetor em 16 bits

Somar bytes num acumulador de um byte dá a volta a cada 256. Para
total de verdade — soma de notas, de preços em centavos pequenos, de
contagens — acumule em dois bytes: some o byte na parte baixa e
propague o vai-um para a parte alta com `ADC`.

**Interface.** Entrada: quantidade em 12032; bytes no buffer 12544.
Saída: soma de dois bytes em 12033 (menor primeiro).

```asm
        ORG $3000
        LD HL,0         ; soma de 16 bits
        LD A,($2F00)
        OR A
        JR Z,FIM
        LD B,A
        LD DE,$3100     ; dedo no buffer
LACO:   LD A,(DE)
        ADD A,L         ; parte baixa
        LD L,A
        LD A,0
        ADC A,H         ; vai-um para a parte alta
        LD H,A
        INC DE
        DJNZ LACO
FIM:    LD ($2F01),HL
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 99:POKE 12544+I,200:NEXT
110 POKE 12032,100
120 CALL 12288
130 PRINT "SOMA=";PEEK(12033)+256*PEEK(12034)
900 DATA 33,0,0,58,0,47,183,40,14,71,17,0
910 DATA 49,26,133,111,62,0,140,103,19,16,246,34
920 DATA 1,47,201,-1
```

Resultado: 20000, sem dar volta — é o que a soma em um byte não
conseguia dizer.

### 5.3 Trocar dois blocos de lugar

Trocar o conteúdo de dois trechos de memória, byte a byte: salvar
tela e restaurar depois, alternar dois mapas de nível, permutar
registros. **Interface.** Entrada: endereço do bloco 1 em 12032
(palavra), endereço do bloco 2 em 12034, quantidade em 12036
(palavra). Os blocos não devem se sobrepor.

```asm
        ORG $3000
        LD HL,($2F00)   ; bloco 1
        LD DE,($2F02)   ; bloco 2
        LD BC,($2F04)   ; quantidade
        LD A,B
        OR C
        RET Z           ; nada a trocar
LACO:   LD A,(HL)
        LD (HL),0       ; marca temporaria nao e necessaria:
        PUSH AF         ; guarda o byte do bloco 1
        LD A,(DE)
        LD (HL),A       ; bloco 1 recebe o byte do bloco 2
        POP AF
        LD (DE),A       ; bloco 2 recebe o byte guardado
        INC HL
        INC DE
        DEC BC
        LD A,B
        OR C
        JR NZ,LACO
        RET
```

O `PUSH AF`/`POP AF` guarda o byte em trânsito na pilha — é o
"terceiro copo" da troca, sem gastar um registrador que o laço
precisa. (A linha `LD (HL),0` é desnecessária e está aí só para
você removê-la no exercício: código de oficina também se revisa.)

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="PRIMEIRO":B$="SEGUNDO!"
110 FOR I=1 TO 8:POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 FOR I=1 TO 8:POKE 12799+I,ASC(MID$(B$,I,1)):NEXT
130 POKE 12032,0:POKE 12033,49:REM 12544
140 POKE 12034,0:POKE 12035,50:REM 12800
150 POKE 12036,8:POKE 12037,0
160 CALL 12288
170 FOR I=0 TO 7:PRINT CHR$(PEEK(12544+I));:NEXT:PRINT
180 FOR I=0 TO 7:PRINT CHR$(PEEK(12800+I));:NEXT:PRINT
900 DATA 42,0,47,237,91,2,47,237,75,4,47,120
910 DATA 177,200,126,54,0,245,26,119,241,18,35,19
920 DATA 11,120,177,32,241,201,-1
```

Resultado: o primeiro buffer passa a dizer SEGUNDO! e o segundo,
PRIMEIRO.

### 5.4 Procurar uma sequência de dois bytes

Procurar um byte só é fácil; procurar um par — as iniciais de um
nome, um código de dois dígitos, um marcador — pede olhar o byte e
o vizinho. **Interface.** Entrada: tamanho do bloco em 12032
(palavra; bloco no buffer 12544), primeiro byte do par em 12034,
segundo em 12035. Saída: posição em 12036 (palavra, contando de 0),
ou 65535 se não achou.

```asm
        ORG $3000
        LD BC,($2F00)   ; tamanho do bloco
        LD A,B
        OR C
        JR Z,NAOACHOU
        DEC BC          ; pares possiveis: tamanho - 1
        LD A,B
        OR C
        JR Z,NAOACHOU   ; bloco de 1 byte nao tem par
        LD HL,$3100
        LD DE,0         ; posicao corrente
LACO:   LD A,($2F02)    ; primeiro byte do par
        CP (HL)
        JR NZ,PROXIMO
        INC HL
        LD A,($2F03)    ; segundo byte do par
        CP (HL)
        DEC HL
        JR Z,ACHOU
PROXIMO:
        INC HL
        INC DE
        DEC BC
        LD A,B
        OR C
        JR NZ,LACO
NAOACHOU:
        LD HL,65535
        LD ($2F04),HL
        RET
ACHOU:  LD ($2F04),DE
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="O FAROL DO PORTO ACENDEU"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,LEN(A$):POKE 12033,0
130 POKE 12034,ASC("P"):POKE 12035,ASC("O")
140 CALL 12288
150 P=PEEK(12036)+256*PEEK(12037)
160 IF P=65535 THEN PRINT "NAO ACHOU":END
170 PRINT "PO NA POSICAO ";P
900 DATA 237,75,0,47,120,177,40,32,11,120,177,40
910 DATA 27,33,0,49,17,0,0,58,2,47,190,32
920 DATA 8,35,58,3,47,190,43,40,14,35,19,11
930 DATA 120,177,32,235,33,255,255,34,4,47,201,237
940 DATA 83,4,47,201,-1
```

Resultado: posição 11, o "PO" de PORTO. Troque o par para "ZZ" e
confira o 65535.

### 5.5 Contar letras, dígitos e espaços de um texto

A base de qualquer analisador de texto: percorrer o texto terminado
em zero classificando cada caractere. **Interface.** Entrada: texto
no buffer 12544, terminado com byte zero. Saída: letras em 12032,
dígitos em 12033, espaços em 12034 (contadores de um byte; textos
de até 255 caracteres de cada tipo).

```asm
        ORG $3000
        LD HL,$3100
        LD B,0          ; letras
        LD C,0          ; digitos
        LD D,0          ; espacos
LACO:   LD A,(HL)
        OR A
        JR Z,FIM
        CP 32
        JR Z,ESPACO
        CP '0'
        JR C,OUTRO      ; abaixo de '0'
        CP '9'+1
        JR C,DIGITO
        CP 'A'
        JR C,OUTRO
        CP 'Z'+1
        JR C,LETRA
        CP 'a'
        JR C,OUTRO
        CP 'z'+1
        JR NC,OUTRO
LETRA:  INC B
        JR PROXIMO
DIGITO: INC C
        JR PROXIMO
ESPACO: INC D
PROXIMO:
OUTRO:  INC HL
        JR LACO
FIM:    LD A,B
        LD ($2F00),A
        LD A,C
        LD ($2F01),A
        LD A,D
        LD ($2F02),A
        RET
```

A classificação é uma escada de comparações: cada `CP` com o limite
seguinte separa uma faixa de códigos. Repare no padrão `CP '9'+1`
com `JR C`: "menor que o código depois do 9" é o mesmo que "no
máximo 9", sem precisar de desvio de maior-ou-igual.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="TURMA 7 DO FAROL 2026"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12544+LEN(A$),0
130 CALL 12288
140 PRINT "LETRAS ";PEEK(12032);" DIGITOS ";PEEK(12033);" ESPACOS ";PEEK(12034)
900 DATA 33,0,49,6,0,14,0,22,0,126,183,40
910 DATA 38,254,32,40,30,254,48,56,27,254,58,56
920 DATA 19,254,65,56,19,254,91,56,8,254,97,56
930 DATA 11,254,123,48,7,4,24,4,12,24,1,20
940 DATA 35,24,214,120,50,0,47,121,50,1,47,122
950 DATA 50,2,47,201,-1
```

Resultado: 12 letras, 5 dígitos, 4 espaços.

## Capítulo 6 — Tela na prática: janela, retângulo e rolagem

A memória de vídeo mora a partir de `$8000`, com 32 bytes por linha
em todos os modos. No texto, são 32×16 células; no `GR6` (comando
novo da ROM A), 128×192 pontos em 4 cores, quatro pontos por byte.
A pegadinha prática é a **janela**: conforme o bit 0 da porta `$80`,
a faixa `$8000`–`$9FFF` mostra ou não a memória de vídeo para o
processador. Em `GR` e `GR6` ela já nasce aberta; em texto, não. A
ROM guarda uma sombra do valor da porta em `$00F5` (endereço 245): o
procedimento seguro é limpar o bit 0 a partir da sombra, escrever, e
restaurar a sombra ao sair — nunca montar um valor de porta do zero,
sob pena de trocar o modo de vídeo sem querer.

### 6.1 Retângulo cheio no GR6

Preencher uma área retangular byte a byte: o fundo de um placar, uma
barra, uma parede. Trabalhando em colunas de byte (cada uma vale
quatro pontos), o preenchimento é cópia de um padrão repetido: cor 0
é padrão 0, cor 1 é 85 (`$55`), cor 2 é 170 (`$AA`), cor 3 é 255
(`$FF`) — o índice da cor repetido nos quatro pares de bits.

**Interface.** Pressupõe `GR6` ativado. Entrada: coluna de byte em
12032 (0 a 31), linha em 12033 (0 a 191), largura em bytes em 12034,
altura em linhas em 12035, padrão em 12036.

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
        ADD HL,DE       ; inicio do retangulo
        LD A,($2F03)    ; altura
        OR A
        RET Z
        LD B,A          ; linhas restantes
LINHA:  PUSH HL         ; guarda o inicio da linha
        PUSH BC
        LD A,($2F02)    ; largura em bytes
        OR A
        JR Z,PROXIMA
        LD C,A
        LD A,($2F04)    ; padrao
COLUNA: LD (HL),A
        INC HL
        DEC C
        JR NZ,COLUNA
PROXIMA:
        POP BC
        POP HL
        LD DE,32
        ADD HL,DE       ; linha seguinte
        DJNZ LINHA
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6
110 POKE 12032,4:POKE 12033,40:POKE 12034,24:POKE 12035,60:POKE 12036,255
120 CALL 12288
130 POKE 12032,8:POKE 12033,60:POKE 12034,16:POKE 12035,20:POKE 12036,85
140 CALL 12288
150 COLOR2=1:CIRCLE 64,70,18
160 IF PEEK(285)=0 THEN 160
170 TEXT
900 DATA 58,1,47,38,0,111,41,41,41,41,41,58
910 DATA 0,47,95,22,0,25,17,0,128,25,58,3
920 DATA 47,183,200,71,229,197,58,2,47,183,40,9
930 DATA 79,58,4,47,119,35,13,32,251,193,225,17
940 DATA 32,0,25,16,231,201,-1
```

(Comandos novos da ROM A nesta listagem: `GR6`, `COLOR2` e
`CIRCLE`.)

Um retângulo da cor 3, outro da cor 1 por cima, e um círculo na
segunda paleta: a rotina faz o trabalho de área, o BASIC faz o
detalhe.

### 6.2 Rolar a tela de texto para a esquerda

Letreiro, linha de status, texto que anda: rolar a tela de texto uma
coluna para a esquerda é copiar cada linha sobre si mesma deslocada
de um, com `LDIR`, e limpar a última coluna. A janela da memória de
vídeo é aberta e fechada pelo procedimento da sombra.

```asm
        ORG $3000
        LD A,($00F5)    ; sombra da porta de video
        AND $FE         ; bit 0 = 0: janela aberta
        OUT ($80),A
        LD HL,$8001     ; origem: segunda coluna
        LD DE,$8000     ; destino: primeira coluna
        LD B,16         ; 16 linhas de texto
LINHA:  PUSH BC
        LD BC,31        ; 31 celulas por linha
        LDIR
        INC HL          ; proxima origem
        INC DE          ; proximo destino
        POP BC
        DJNZ LINHA
        LD HL,$801F     ; ultima coluna
        LD DE,32
        LD B,16
LIMPA:  LD (HL),32      ; espaco
        ADD HL,DE
        DJNZ LIMPA
        LD A,($00F5)    ; restaura a porta como estava
        OUT ($80),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME
110 PRINT "LETREIRO DO PORTO - "
120 PRINT "A MARE SOBE AS SEIS"
130 FOR I=1 TO 40
140 CALL 12288
150 FOR J=1 TO 120:NEXT
160 NEXT
900 DATA 58,245,0,230,254,211,128,33,1,128,17,0
910 DATA 128,6,16,197,1,31,0,237,176,35,19,193
920 DATA 16,245,33,31,128,17,32,0,6,16,54,32
930 DATA 25,16,251,58,245,0,211,128,201,-1
```

O texto anda para a esquerda e sai pela borda. Para um letreiro de
verdade, o BASIC escreve a próxima letra na última coluna depois de
cada rolagem — a rotina move a tela, o BASIC alimenta o texto.

### 6.3 Limpar uma faixa de linhas do texto

Limpar só a área de mensagens, preservando o cabeçalho: **entrada**,
linha inicial em 12032 (0 a 15), quantidade de linhas em 12033.

```asm
        ORG $3000
        LD A,($2F01)    ; quantidade de linhas
        OR A
        RET Z
        LD B,A
        LD A,($2F00)    ; linha inicial
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; linha x 32
        LD DE,$8000
        ADD HL,DE
        LD A,($00F5)
        AND $FE
        OUT ($80),A     ; janela aberta
LINHA:  PUSH BC
        LD B,32
        LD A,32         ; espaco
CELULA: LD (HL),A
        INC HL
        DJNZ CELULA
        POP BC
        DJNZ LINHA
        LD A,($00F5)
        OUT ($80),A     ; janela como estava
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "CABECALHO FIXO"
110 PRINT "MENSAGEM UM":PRINT "MENSAGEM DOIS":PRINT "MENSAGEM TRES"
120 FOR I=1 TO 600:NEXT
130 POKE 12032,1:POKE 12033,3
140 CALL 12288
150 PRINT VTAB(5);"FAIXA LIMPA, CABECALHO INTACTO"
900 DATA 58,1,47,183,200,71,58,0,47,38,0,111
910 DATA 41,41,41,41,41,17,0,128,25,58,245,0
920 DATA 230,254,211,128,197,6,32,62,32,119,35,16
930 DATA 252,193,16,244,58,245,0,211,128,201,-1
```

### 6.4 Trocar a paleta sem redesenhar

O bit 1 da porta `$80` escolhe a paleta da tela inteira: os índices
de cor guardados na memória de vídeo são os mesmos, as cores que
eles representam trocam. Alternar o bit a partir da sombra é o
efeito de piscar mais barato da máquina — e o mesmo que o BASIC faz
alternando `COLOR=` e `COLOR2=` (este, comando novo da ROM A).

```asm
        ORG $3000
        LD A,($00F5)    ; sombra da porta
        XOR $02         ; inverte o bit da paleta
        LD ($00F5),A    ; sombra e porta juntas, sempre
        OUT ($80),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6:COLOR=3:CIRCLE 64,96,70
110 FOR I=1 TO 20
120 CALL 12288
130 FOR J=1 TO 200:NEXT
140 NEXT
150 TEXT
900 DATA 58,245,0,238,2,50,245,0,211,128,201,-1
```

(Comandos novos da ROM A nesta listagem: `GR6` e `CIRCLE`.)

Vinte trocas de paleta, número par: a tela termina na paleta em que
começou. Quem troca paleta por fora do BASIC deve lembrar que a
sombra foi atualizada junto — é ela que mantém BASIC e rotina de
acordo sobre o estado da tela.

## Capítulo 7 — Teclado e som na prática

### 7.1 Três jeitos de ler o teclado

| Jeito | Como | Quando |
|---|---|---|
| leitura instantânea | `PEEK(285)` e `PEEK(283)` no BASIC | jogo: o programa não pode parar |
| espera completa | serviço KEY em `$C006` | menu, "aperte uma tecla" |
| pergunta sem espera | serviço KEY? em `$C009` | laço em linguagem de máquina |

O KEY espera apertar **e soltar** e volta com o código em A; em modo
BASIC, emite o bip de tecla se ele estiver ligado (endereço 244;
comandos novos da ROM A `BEEP` e `NOBEEP` governam o bip). O KEY? não
bloqueia: volta com A diferente de zero se há tecla estável, e o
código fica em `$011B` (283). O joystick é lido como tecla, porque
está ligado em paralelo a uma linha da matriz: jogo que lê teclado
lê joystick sem código extra.

Um incômodo prático: depois de detectar a tecla pelo `PEEK(285)`, o
dedo continua no botão, e a próxima leitura detecta a mesma tecla de
novo. A rotina de **esperar soltar** resolve, perguntando ao KEY? em
laço até não haver tecla:

```asm
        ORG $3000
LACO:   CALL $C009      ; KEY?: ha tecla agora?
        OR A
        JR NZ,LACO      ; sim: continua esperando soltar
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "APERTE TECLAS. Q SAI."
110 IF PEEK(285)=0 THEN 110
120 C=PEEK(283)
130 PRINT "TECLA ";CHR$(C)
140 CALL 12288:REM espera soltar
150 IF C<>81 THEN 110
900 DATA 205,9,192,183,32,250,201,-1
```

Compare com o laço `IF PEEK(285)<>0 THEN ...` em BASIC: o efeito é
o mesmo, mas a rotina libera o BASIC de girar e concentra a espera
num lugar só, reutilizável em qualquer programa.

### 7.2 Som direto: a sequência indivisível

O chip de som AY-3-8910 é comandado pelas portas `$20` (escolher o
registrador), `$40` (ler o escolhido) e `$60` (gravar no escolhido).
Como a escolha não pode ser lida de volta, e a interrupção de música
da ROM também escreve no chip, toda sequência própria no AY pede
`DI` antes e `EI` depois. A sombra do registrador 7 (mixer e direção
das portas) fica em `$0150`: altere a sombra e grave o valor dela.

Em vez de uma nota só, a ferramenta prática é tocar uma **sequência
descrita em tabela**: pares de período (palavra) e duração (byte),
terminados por período zero. O BASIC monta a tabela no buffer; a
rotina toca no canal 0 e silencia ao fim.

**Interface.** Tabela no buffer 12544: para cada nota, período menor
primeiro (2 bytes) e duração (1 byte, unidade aproximada de pausa);
período zero encerra. Volume fixo 12.

```asm
        ORG $3000
        LD HL,$3100     ; tabela de notas
NOTA:   LD A,(HL)
        INC HL
        LD C,A          ; periodo, byte baixo
        LD A,(HL)
        INC HL
        LD B,A          ; periodo, byte alto
        OR C
        JR Z,FIM        ; periodo zero: acabou
        PUSH HL
        DI
        LD A,0
        OUT ($20),A     ; periodo fino do canal 0
        LD A,C
        OUT ($60),A
        LD A,1
        OUT ($20),A     ; periodo grosso
        LD A,B
        AND $0F
        OUT ($60),A
        LD A,8
        OUT ($20),A     ; volume do canal 0
        LD A,12
        OUT ($60),A
        LD A,($0150)    ; sombra do mixer
        AND $FE         ; abre o tom do canal 0
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        POP HL
        LD A,(HL)       ; duracao
        INC HL
        OR A
        JR Z,NOTA
        LD B,A
ESPERA: PUSH BC
        LD BC,2500      ; pausa de uma unidade
PAUSA:  DEC BC
        LD A,B
        OR C
        JR NZ,PAUSA
        POP BC
        DJNZ ESPERA
        JR NOTA
FIM:    DI
        LD A,8
        OUT ($20),A
        XOR A
        OUT ($60),A     ; volume zero: silencio
        EI
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM tabela: periodo baixo, periodo alto, duracao
110 FOR I=0 TO 14:READ V:POKE 12544+I,V:NEXT
120 CALL 12288
130 PRINT "SEQUENCIA TOCADA"
140 DATA 0,2,6, 128,1,6, 0,1,6, 128,0,6, 0,0,0
900 DATA 33,0,49,126,35,79,126,35,71,177,40,64
910 DATA 229,243,62,0,211,32,121,211,96,62,1,211
920 DATA 32,120,230,15,211,96,62,8,211,32,62,12
930 DATA 211,96,58,80,1,230,254,50,80,1,79,62
940 DATA 7,211,32,121,211,96,251,225,126,35,183,40
950 DATA 198,71,197,1,196,9,11,120,177,32,251,193
960 DATA 16,244,24,183,243,62,8,211,32,175,211,96
970 DATA 251,201,-1
```

Quatro notas subindo de oitava em oitava (períodos 512, 384, 256,
128), cada uma com duração 6. Para uma melodia, monte a tabela com
períodos da escala: dobrar o período desce uma oitava; a razão entre
semitons vizinhos é a raiz décima segunda de 2, cerca de 1,0595 —
divida o período por ela a cada semitom que sobe.

Efeitos curtos são tabelas curtas: dois períodos alternados fazem
sirene; período crescendo depressa com durações mínimas faz queda;
períodos curtos e secos fazem clique de confirmação. Guarde as
tabelas dos efeitos junto do programa, como dados, e a rotina vira a
biblioteca sonora da casa.

Cuidado permanente: nota direta não tem duração própria. Quem abre
um canal fecha — volume zero — em todos os caminhos de saída,
inclusive o de erro e o de tecla de interrupção.

## Capítulo 8 — Fita: guardar a rotina e os dados

### 8.1 TSAVE e TLOAD

O comando novo da ROM A `TSAVE "NOME",endereco,tamanho` grava um
trecho de memória em fita, no formato que o `TLOAD` lê: nome,
endereço de carga e dados. É assim que uma rotina montada vira
arquivo:

```basic
TSAVE "BUSCA",12288,64
```

Prepare o gravador (RECORD+PLAY) antes do RETURN. O `TLOAD` carrega
o bloco para o endereço gravado e, no uso comum, coloca a máquina em
**modo de jogo** e executa a partir de `$0200`, com a tabela de
saltos em `$C000` como biblioteca de serviços. É o formato dos jogos
em linguagem de máquina desta máquina: programa a partir de `$0200`,
variáveis na página `$0100`–`$01FF`, serviços pelo `$C000`, retorno
ao BASIC ao fim do jogo conforme o programa.

Para a rotina embutida em programa BASIC, o caminho de guarda mais
simples continua sendo salvar o próprio programa com `SAVE`: os
bytes moram no `DATA` e o carregador reconstrói a rotina a cada
`RUN`. O `TSAVE` entra quando a rotina é grande, compartilhada entre
programas, ou é ela o programa inteiro (jogo em modo de jogo).

### 8.2 Salvar e restaurar a tela de texto

Guardar a tela antes de um aviso e restaurá-la depois é a operação
de bloco mais pedida em programa de menu. A rotina copia os 512
bytes da tela de texto de e para o buffer, conforme o comando na
caixa postal — abrindo e fechando a janela da memória de vídeo pelo
procedimento da sombra.

**Interface.** Entrada: 0 em 12032 salva a tela no buffer 12544;
1 restaura do buffer para a tela.

```asm
        ORG $3000
        LD A,($00F5)
        AND $FE
        OUT ($80),A     ; janela aberta
        LD A,($2F00)
        OR A
        JR NZ,RESTAURA
        LD HL,$8000     ; salva: tela -> buffer
        LD DE,$3100
        JR COPIA
RESTAURA:
        LD HL,$3100     ; restaura: buffer -> tela
        LD DE,$8000
COPIA:  LD BC,512
        LDIR
        LD A,($00F5)
        OUT ($80),A     ; janela como estava
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "TELA ORIGINAL"
110 PRINT "COM DUAS LINHAS"
120 POKE 12032,0:CALL 12288
130 HOME:PRINT "AVISO TEMPORARIO"
140 FOR I=1 TO 800:NEXT
150 POKE 12032,1:CALL 12288
160 PRINT VTAB(4);"TELA DE VOLTA"
900 DATA 58,245,0,230,254,211,128,58,0,47,183,32
910 DATA 8,33,0,128,17,0,49,24,6,33,0,49
920 DATA 17,0,128,1,0,2,237,176,58,245,0,211
930 DATA 128,201,-1
```

A mesma forma serve para guardar um placar, um mapa de nível ou um
registro de dados em fita: bloco na memória, nome, tamanho e — para
conferência na volta — uma soma de verificação gravada junto. Quem
grava dados sem conferência descobre a fita defeituosa tarde demais;
a soma simples do Capítulo 3, aplicada ao bloco inteiro, já separa
leitura boa de leitura duvidosa.

### 8.3 Versão e nome

Rotina guardada sem identificação vira mistério em três meses.
Costume barato: os primeiros bytes do bloco são um nome e uma versão
em texto (`DB "BUSCA V2",0`), e o código começa depois deles. O
programa BASIC confere o nome com `PEEK` antes do primeiro `CALL` e
avisa se a fita é de outra rotina. Em modo de jogo, o nome do bloco
na fita já cumpre esse papel; dentro do `DATA`, um `REM` com nome,
versão e interface cumpre o mesmo.

## Capítulo 9 — O monitor DEBUG como bancada

O `DEBUG` é o monitor de linguagem de máquina residente na ROM:
prompt próprio, tudo em hexadecimal, comandos de uma letra. Digite
`DEBUG` no BASIC para entrar; `Q` volta, com programa e variáveis
intactos.

| Comando | Efeito |
|---|---|
| `Dinicio fim` | mostra os bytes do intervalo |
| `Finicio fim valor` | preenche o intervalo com o byte |
| `Minicio fim destino` | copia o bloco para o destino |
| `Sendereco` | substitui bytes um a um (RETURN mantém, espaço sai) |
| `X` / `R` | mostra e altera registradores principais / alternativos |
| `Gendereco` | executa a partir do endereço, com a imagem de registradores |
| `Q` | volta ao BASIC |

O `G` aceita até dois pontos de parada depois do endereço, separados
por espaço: o monitor grava um `RST $30` (byte `$F7`) no ponto,
guarda o byte original e, ao chegar lá, para com os registradores
salvos para exame com `X`. Ponto de parada é de uso único. Um `$F7`
escrito na própria rotina também para — é o término certo de rotina
executada pelo monitor, já que não há endereço de retorno esperando
um `RET`.

Não há desmontador nem passo a passo: lê-se byte com `D` e
desmonta-se à mão, com a listagem ao lado. E não há proteção: `F`,
`M` e `S` escrevem em qualquer RAM, inclusive sobre o programa
BASIC. Salve antes de experimentar, e confira endereços duas vezes —
no monitor, tudo é hexadecimal, e `3000` ali é o nosso 12288 decimal.

Roteiro de bancada para uma rotina nova:

1. Carregue ou digite os bytes; confira com `D` contra a listagem.
2. Prepare a caixa postal com valores de teste conhecidos.
3. Execute com `G` e ponto de parada no fim; examine registradores
   com `X` e a caixa postal com `D`.
4. Corrija com `S`, repita. Só depois ligue a rotina ao programa
   BASIC pelo `CALL`.

O defeito mais comum de bancada é testar com a caixa postal vazia e
concluir que a rotina não faz nada. Prepare a entrada como o
programa chamador prepararia — inclusive os casos de borda:
quantidade zero, quantidade um, valor máximo.

## Capítulo 10 — Erros, sintomas e recuperação

Código de máquina não tem mensagem de erro: tem sintoma. A tabela
abaixo liga os sintomas mais comuns às causas mais prováveis, na
ordem em que vale conferir.

| Sintoma | Causas prováveis, nesta ordem |
|---|---|
| trava no primeiro `CALL` | `DATA` digitado errado; rotina sem `RET`; `CALL` para endereço errado |
| funciona no programa pequeno, enlouquece no grande | faltou o `CLEAR` com teto; strings ou variáveis atropelaram a rotina |
| resultado certo uma vez, errado na seguinte | estado escondido na rotina; caixa postal não preparada de novo; contador que não zera |
| resultado deslocado de um | posição contada de 1 em vez de 0; laço que inclui o terminador; quantidade e último índice confundidos |
| tela gráfica com cores trocadas | paleta trocada sem atualizar a sombra; `COLOR=` e `COLOR2=` alternados sem querer |
| texto some ou cursor se perde | escrita direta na memória de vídeo sem restaurar a janela; rotina mexeu no cursor do BASIC |
| som não para | canal aberto sem fechar: volume não zerado na saída |
| som sai no registrador errado | sequência no AY sem `DI`/`EI`; interrupção entrou no meio |
| tecla conta duas vezes | faltou esperar soltar; leitura instantânea sem trava |
| volta ao BASIC com variáveis trocadas | pilha desequilibrada: `PUSH` sem `POP` (ou o contrário) no caminho tomado |

Recuperação é sempre a mesma: desligar e ligar devolve a máquina
limpa; o programa salvo recarrega; a conferência do `DATA` pelo
carregador com soma (Capítulo 3) separa erro de digitação de erro de
lógica. Depois, reduza o caso: a menor entrada que ainda falha é a
que ensina. Teste quantidade zero, um e máximo antes de testar o
caso "normal" — é nas bordas que as rotinas quebram.

Dois hábitos evitam a maior parte da tabela: declarar a interface
antes de escrever o código, e guardar o que funciona com nome e
versão antes de melhorar. Rotina "quase pronta" sobrescrevendo a que
funcionava é o clássico prejuízo de oficina.

## Capítulo 11 — Projeto híbrido: analisador de texto

Um programa completo no desenho deste livro: o BASIC recebe o texto,
a rotina classifica os caracteres (a ferramenta 5.5), o BASIC
apresenta o relatório e calcula as proporções. Nenhuma das metades
faria o trabalho tão bem sozinha.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "ANALISADOR DE TEXTO"
110 INPUT "DIGITE O TEXTO";A$
120 IF LEN(A$)>200 THEN PRINT "TEXTO LONGO DEMAIS":GOTO 110
130 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
140 POKE 12544+LEN(A$),0
150 CALL 12288
160 L=PEEK(12032):D=PEEK(12033):E=PEEK(12034)
170 T=LEN(A$)
180 PRINT "CARACTERES ";T
190 PRINT "LETRAS ";L;" (";INT(100*L/T);"%)"
200 PRINT "DIGITOS ";D;" (";INT(100*D/T);"%)"
210 PRINT "ESPACOS ";E;" (";INT(100*E/T);"%)"
220 PRINT "OUTROS ";T-L-D-E
230 INPUT "OUTRO TEXTO (S/N)";R$
240 IF R$="S" THEN 100
900 DATA 33,0,49,6,0,14,0,22,0,126,183,40
910 DATA 38,254,32,40,30,254,48,56,27,254,58,56
920 DATA 19,254,65,56,19,254,91,56,8,254,97,56
930 DATA 11,254,123,48,7,4,24,4,12,24,1,20
940 DATA 35,24,214,120,50,0,47,121,50,1,47,122
950 DATA 50,2,47,201,-1
```

A rotina é a de contagem do Capítulo 5, sem mudar um byte: é assim
que ferramenta de bancada vira peça de programa. Repare no limite
declarado — texto de até 200 caracteres, contadores de um byte — e
na conferência feita pelo BASIC antes de chamar. Interface honesta
inclui o limite.

Melhorias naturais, na ordem: contar também vogais (outra faixa na
escada de comparações); contar palavras (transições de espaço para
letra); aceitar texto vindo de fita em blocos, somando os relatórios
parciais no BASIC. Cada uma mexe numa metade só do programa — sinal
de que a fronteira foi bem desenhada.

## Apêndice A — Mapa de bolso

**Endereços:** caixa postal 12032 (`$2F00`), rotina 12288 (`$3000`),
buffers 12544 (`$3100`) e 12800 (`$3200`), proteção com
`CLEAR 256,12031`. Vetor `USR` em 771, FAC em `$03BF`–`$03C2`.
Bip de tecla 244, sombra da porta de vídeo 245 (`$00F5`), última
tecla 283, tecla apertada 285, sombra do mixer do AY `$0150`, nome
de fita `$018D`, memória de vídeo `$8000`.

**Portas:** AY escolher registrador `$20`, ler `$40`, gravar `$60`;
vídeo `$80` (bit 7 gráfico, bits 4–2 modo, bit 1 paleta, bit 0
janela da memória de vídeo); impressora `$04`/`$05`.

**Vetores da tabela de saltos mais usados:** `$C006` KEY (espera
tecla, código em A), `$C009` KEY? (não bloqueia), `$C00C` PUTCHAR
(caractere em C), `$C012` CAS_SAVE (grava bloco), `$C015` CAS_DATA
(lê bloco), `$C018` PRINT_STR (texto terminado em zero em HL),
`$C021` HOME, `$C027` KEY_SCAN, `$C048` DELAY, `$C060` BEEP. Chame
sempre pelo vetor, nunca pelo destino interno da ROM.

**Modos de tela:** texto 32×16; `GR` 128×64 e `GR6` 128×192
coloridos, 2 bits por ponto; `HGR` 256×192 preto/branco e `HGR2`
preto/verde, 1 bit por ponto; sempre 32 bytes por linha. Paleta 1:
verde, amarelo, azul, vermelho. Paleta 2: bege, ciano, magenta,
laranja. (`GR6`, `COLOR2`, `CIRCLE`, `BEEP` e `NOBEEP` são comandos
novos da ROM A.)

## Apêndice B — Lista de conferência antes do CALL

1. O `CLEAR` com teto executou antes do carregamento?
2. O carregador conferiu a soma dos bytes?
3. A caixa postal foi preparada por inteiro, inclusive o que a
   rotina só lê?
4. Quantidade zero e quantidade máxima têm comportamento definido?
5. A rotina termina com `RET` em todos os caminhos?
6. `PUSH` e `POP` se equilibram em todos os caminhos?
7. Janela de vídeo e sombra da porta voltam como estavam?
8. Sequência no AY está entre `DI` e `EI`, e o canal fecha ao sair?
9. O programa foi salvo antes do teste?

## Apêndice C — Exercícios

1. Retire a linha desnecessária da rotina de trocar blocos (5.3) e
   confira que os bytes do `DATA` mudam só onde deviam.
2. Adapte a busca de par (5.4) para procurar três bytes.
3. Faça o retângulo do `GR6` (6.1) desenhar só a moldura, com
   quatro chamadas da rotina.
4. Acrescente à tabela de notas (7.2) uma nota de volume menor,
   mudando a interface para incluir o volume por nota.
5. Instale o `USR` de dobrar e use-o dentro de um laço que imprime
   as potências de dois até passar de um milhão.
6. Salve a tela, desenhe um aviso em `GR6`, e restaure — repare no
   que acontece com o modo de vídeo e corrija o desenho do programa.

**Respostas comentadas.** 1) Saem os dois bytes de `LD (HL),0`; o
resto da rotina anda dois endereços para trás, e os desvios
relativos não mudam. 2) O laço passa a conferir também o terceiro
byte, e os pares possíveis viram tamanho − 2. 3) Topo e base são
retângulos de altura 1; laterais, de largura 1 byte. 4) A tabela
passa a ter quatro bytes por nota; a rotina lê o volume onde hoje
grava 12 fixo. 5) `X=1:FOR I=1 TO 20:X=USR(X):PRINT X:NEXT` — o
expoente sobe um a cada volta. 6) Salvar a tela de texto não salva o
modo: ao voltar do `GR6` com `TEXT`, a tela de texto é refeita pelo
BASIC; o aviso gráfico e a restauração pedem o mesmo modo, ou
guardar também o valor da sombra da porta e repô-lo.
