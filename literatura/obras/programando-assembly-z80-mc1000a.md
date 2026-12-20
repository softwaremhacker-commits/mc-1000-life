# Programando em Assembly Z80 no MC-1000A

Preparado por Marcelo Coelho Silva

Um curso completo de linguagem de máquina para o CCE MC-1000 com a
ROM A (MC-1000A): do primeiro byte gravado com `POKE` até projetos
inteiros com tela, teclado, som e interrupções. Nenhum conhecimento
prévio de assembly é pressuposto; basta programar em BASIC e ter
curiosidade pelo que acontece por baixo dele.

## Como usar este curso

Cada capítulo apresenta um grupo de ideias, mostra código comentado
e termina com exercícios. As respostas comentadas ficam no Apêndice
C — tente antes de olhar; em linguagem de máquina, errar uma vez no
papel ensina mais que acertar três vezes copiando.

Três convenções valem o curso inteiro:

- **Caixa postal em 12032 (`$2F00`)** e **rotina em 12288 (`$3000`)**,
  protegidos do BASIC com `CLEAR 256,12031`. É a mesma convenção do
  conjunto *40 Rotinas em Linguagem de Máquina para o MC-1000A*, que
  serve de repertório para este curso.
- Números com `$` são hexadecimais: `$3000` é 12288. Sem `$`, decimal.
- Toda rotina chamada do BASIC termina com `RET`. Rotina executada
  pelo monitor `DEBUG` termina com `RST $30` (byte `$F7`), que devolve
  o controle ao monitor.

Para carregar uma listagem do curso, use o carregador BASIC abaixo,
trocando as linhas `DATA` pelos bytes da rotina. Quem tiver um
montador Z80 pode montar a listagem com `ORG $3000` e gerar os bytes;
quem não tiver pode digitar os bytes pelo monitor `DEBUG` (Capítulo
14) ou montar à mão os exemplos curtos, como fazemos nos primeiros
capítulos.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM aqui entra o programa que chama a rotina
900 DATA -1
```

## Capítulo 1 — A máquina por dentro

### 1.1 O que há no MC-1000A

O coração da máquina é um processador **Z80A** rodando a cerca de
3,58 MHz — aproximadamente três milhões e meio de ciclos por segundo.
Ao redor dele:

- **16 KiB de RAM** interna (`$0000`–`$3FFF`), onde moram o programa
  BASIC, as variáveis e as suas rotinas;
- **16 KiB de ROM** (`$C000`–`$FFFF`) com o interpretador BASIC, a
  infraestrutura de jogos e o monitor `DEBUG`;
- o chip de vídeo **MC6847**, que lê a memória de tela (VRAM) a partir
  de `$8000` e produz a imagem, em texto e em vários modos gráficos;
- o chip de som **AY-3-8910**, com três canais de tom, ruído e
  envelope — e que também varre a matriz do teclado e comanda a
  interface do cassete;
- uma **interrupção periódica** de cerca de 367 vezes por segundo,
  que a ROM usa para avançar a música dos canais de som.

Programar em linguagem de máquina é falar diretamente com esse
hardware: cada instrução Z80 faz uma coisa pequena — somar um byte,
copiar um valor, desviar se um teste deu zero — e o programa é a
sequência dessas coisas pequenas, na ordem exata. Não há
interpretador no meio: por isso um laço em linguagem de máquina roda
dezenas de vezes mais rápido que o mesmo laço em BASIC, e por isso
também não há rede de proteção. Um endereço errado escreve onde não
deve, e a máquina não reclama; ela simplesmente obedece.

### 1.2 O mapa de memória que importa

| Faixa | Conteúdo |
|---|---|
| `$0000`–`$00FF` | página zero: vetores de interrupção, sombras de porta, estado do bip (`$00F4`, lido por `PEEK(244)`) |
| `$0100`–`$01FF` | variáveis do sistema e do modo de jogo: teclado (`$011B`–`$011D`), hooks, placares, som |
| `$0200`–`$02FF` | buffer de linha do editor; no modo de jogo, é onde o programa carregado por fita começa |
| `$0300`–`$03D4` | área do BASIC: vetor `USR` em `$0303`, acumulador float (FAC) em `$03BF` |
| `$03D5` em diante | programa BASIC, variáveis, área livre, pilha e espaço de strings |
| `$8000`–`$97FF` | VRAM do MC6847 (6 KiB), visível para a CPU conforme o bit 0 da porta `$80` |
| `$C000`–`$FFFF` | ROM: tabela de saltos em `$C000`, BASIC, monitor `DEBUG` |

Na máquina de 16 KiB, o topo da RAM é `$3FFF`. O BASIC usa a memória
de baixo para cima com o programa e as variáveis, e de cima para
baixo com a pilha e as strings. A nossa convenção reserva o trecho a
partir de 12032 com `CLEAR 256,12031`: o BASIC passa a enxergar o
teto em 12031, e tudo acima — caixa postal, rotina, buffers — fica
só para a linguagem de máquina.

### 1.3 A primeira rotina

A menor rotina útil grava um valor na caixa postal e volta:

```asm
        ORG $3000
        LD A,42         ; A recebe 42
        LD ($2F00),A    ; grava na caixa postal
        RET             ; volta ao BASIC
```

Montada à mão: `LD A,42` é `3E 2A`; `LD ($2F00),A` é `32 00 2F`
(repare: o endereço vai byte baixo primeiro, `00` depois `2F`); `RET`
é `C9`. O programa BASIC completo:

```basic
10 CLEAR 256,12031
20 FOR I=0 TO 5:READ B:POKE 12288+I,B:NEXT
30 CALL 12288
40 PRINT PEEK(12032)
50 DATA 62,42,50,0,47,201
```

Rode: imprime 42. Você acabou de executar código seu, fora do
interpretador. Todo o resto do curso é aprender a escrever sequências
mais interessantes que essa — e a prever exatamente o que elas fazem.

### 1.4 CALL, USR e a tabela de saltos

Há três portas de entrada da linguagem de máquina nesta ROM:

1. **`CALL endereco`** chama a rotina no endereço decimal dado; ela
   termina com `RET`. É a porta principal deste curso.
2. **`USR(x)`** chama a rotina apontada pelo vetor em `$0303`
   (decimal 771), passando `x` pelo acumulador float da ROM e
   devolvendo o que estiver nele na volta. O Capítulo 13 trata dele.
3. **A tabela de saltos em `$C000`** é a porta de saída: 33 vetores
   `JP` para serviços da ROM — ler tecla, imprimir caractere, gravar
   fita, emitir bip. Chame sempre pelo vetor (`CALL $C006` para
   esperar tecla), nunca pelo destino interno, que pode mudar de
   edição para edição da ROM.

### Exercícios do Capítulo 1

1. Altere a primeira rotina para gravar 200 na caixa postal e
   confira com `PEEK`. Quais bytes mudam?
2. O que acontece se a rotina não tiver o `RET` final? Preveja antes
   de testar — e salve o programa BASIC antes de testar.
3. Por que o endereço em `LD ($2F00),A` aparece nos bytes como
   `00 2F`, e não `2F 00`?

## Capítulo 2 — Números como a máquina os vê

### 2.1 Bits, bytes e hexadecimal

Um byte guarda 8 bits, cada um 0 ou 1: 256 valores possíveis, de 0 a
255. O hexadecimal é só uma escrita curta do binário: cada dígito
hexadecimal vale 4 bits. `$2F` é `0010 1111`; `$A5` é `1010 0101`.
Duas metades de byte chamam-se *nibbles*. Contar em hexadecimal é
contar em decimal com dígitos a mais: depois do 9 vêm A, B, C, D, E,
F, e só então o vai-um: `$0F + 1 = $10` (15 + 1 = 16).

Uma palavra de 16 bits guarda de 0 a 65535 e mora em dois bytes, o
menos significativo primeiro — a ordem chamada *little-endian*. O
valor 1000 (`$03E8`) na caixa postal é o byte `$E8` em 12032 e o byte
`$03` em 12033. Quem grava com `POKE` e lê com `PEEK` precisa dessa
ordem na ponta da língua; metade dos erros de iniciante mora aqui.

### 2.2 Sem sinal, com sinal, complemento de dois

O byte `$FF` pode ser 255 (sem sinal) ou -1 (com sinal). Quem decide
é o programa, não o hardware. A representação com sinal é o
**complemento de dois**: para negar um valor, invertem-se os bits e
soma-se 1. Assim, -1 é `$FF`, -2 é `$FE`, -128 é `$80` e o maior
positivo de 8 bits é 127 (`$7F`). A beleza do sistema é que somar e
subtrair funcionam igual com e sem sinal; só a interpretação do
resultado muda, e as flags (Capítulo 3) contam as duas histórias ao
mesmo tempo.

Em 16 bits vale o mesmo: -1 é `$FFFF`, a faixa com sinal vai de
-32768 a 32767. A rotina 4 do conjunto de rotinas nega 32 bits
exatamente assim, byte a byte, com o "+1" viajando pelo carry.

### 2.3 BCD: decimal empacotado

Quando cada nibble guarda um dígito decimal (0 a 9), o byte está em
**BCD**: `$59` representa 59. Placar, relógio e qualquer coisa que
nasce decimal e morre decimal pode viver em BCD e dispensar
conversão na hora de mostrar. O Z80 tem a instrução `DAA`, que
reajusta o acumulador depois de uma soma para o resultado voltar a
ser BCD válido — o Capítulo 5 mostra o uso.

### Exercícios do Capítulo 2

1. Escreva 4660 em hexadecimal e os dois bytes dele na memória, na
   ordem em que ficam.
2. Qual é o byte de -37 em complemento de dois? E a palavra de 16
   bits de -37?
3. Some `$7F + $01` interpretando com e sem sinal. Os dois resultados
   fazem sentido?


## Capítulo 3 — Registradores e flags

### 3.1 A bancada de trabalho do Z80

Registradores são as variáveis internas do processador: rápidas,
poucas e com papéis definidos por costume e pelas instruções que as
aceitam.

| Registrador | Papel típico |
|---|---|
| `A` | acumulador: quase toda aritmética de 8 bits passa por ele |
| `F` | flags: o resultado do último teste (abaixo) |
| `B`, `C` | contador (`B` com `DJNZ`) e uso geral; juntos, o par `BC` |
| `D`, `E` | uso geral; o par `DE` costuma ser origem ou destino de bloco |
| `H`, `L` | o par `HL` é o ponteiro principal: `(HL)` é o byte apontado |
| `IX`, `IY` | registradores índice: acessam memória com deslocamento, `(IX+5)` |
| `SP` | ponteiro de pilha (Capítulo 8) |
| `PC` | contador de programa: endereço da próxima instrução |

`BC`, `DE` e `HL` trabalham como pares de 16 bits para endereços,
contadores largos e aritmética de 16 bits. Existe ainda um jogo
alternativo de registradores (`A'`, `B'`, ..., `L'`), trocado pelas
instruções `EX AF,AF'` e `EXX` — útil em interrupções e em contas
que precisam de duas bancadas, como veremos no Capítulo 12.

### 3.2 As flags: o que a última operação contou

O registrador `F` guarda seis sinais relevantes:

| Flag | Significado |
|---|---|
| `S` | sinal: o resultado tem o bit 7 ligado (negativo em complemento de dois) |
| `Z` | zero: o resultado foi zero |
| `H` | vai-um de nibble, usado pelo `DAA` |
| `P/V` | paridade (em operações lógicas) ou estouro com sinal (em aritmética) |
| `N` | a última operação foi subtração (para o `DAA`) |
| `C` | carry: vai-um ou empréstimo para fora do byte |

Desvios condicionais leem essas flags: `JR Z,...` desvia se `Z` está
ligada, `JR NC,...` se o carry está desligado, e assim por diante. A
arte de programar em assembly é, em boa parte, saber quais instruções
mexem em quais flags — e quais não mexem. Três regras de bolso:

- `LD` **não** mexe em flag nenhuma. Carregar um valor não testa nada.
- `INC` e `DEC` mexem em tudo **menos** no carry. É o que permite
  contar voltas no meio de uma soma com vai-um.
- `DJNZ` não mexe em flag nenhuma — por isso serve de contador em
  laços de soma byte a byte.

Para testar um valor sem alterá-lo, usa-se `OR A` (liga `Z` se `A` é
zero e limpa o carry) ou `CP n` (subtrai `n` de `A` só para as flags,
sem gravar). `CP` é a comparação de todo dia: depois de `CP 10`, o
carry ligado significa `A < 10`, `Z` ligada significa `A = 10`.

### 3.3 Um primeiro laço com teste

Somar os números de 1 a 10 e guardar o total:

```asm
        ORG $3000
        LD A,0          ; total parcial
        LD B,10         ; quantos numeros somar
        LD C,1          ; proximo numero
LACO:   ADD A,C
        INC C
        DJNZ LACO       ; B-- e repete enquanto B nao zera
        LD ($2F00),A    ; 55
        RET
```

`DJNZ` decrementa `B` e desvia se o resultado não for zero: o laço
roda exatamente 10 vezes. Repare que `INC C` entre o `ADD` e o
`DJNZ` não atrapalha nada, porque `DJNZ` olha para `B`, não para as
flags.

### Exercícios do Capítulo 3

1. Reescreva o laço acima somando de 10 até 1, sem usar `C`.
2. Depois de `LD A,200` e `ADD A,100`, quais flags estão ligadas?
   Qual é o valor em `A`?
3. Por que `LD A,0` seguido de `JR Z,ALVO` **não** desvia sempre?

## Capítulo 4 — Mover dados: a instrução LD e os modos de endereçamento

### 4.1 As formas do LD

`LD destino,origem` copia sem destruir a origem e sem tocar nas
flags. As formas que você usará todos os dias:

```asm
        ORG $3000
        LD A,42         ; imediato: valor na propria instrucao
        LD B,A          ; registrador para registrador
        LD HL,$3100     ; par de 16 bits recebe endereco
        LD (HL),A       ; indireto: grava onde HL aponta
        LD C,(HL)       ; le de onde HL aponta
        LD A,($2F00)    ; direto: endereco na instrucao
        LD ($2F01),A    ; direto, gravando
        LD HL,($2F00)   ; palavra da caixa postal para HL
        LD ($2F02),HL   ; palavra de HL para a caixa postal
        RET
```

Só `A` tem as formas diretas de byte (`LD A,(endereço)` e
`LD (endereço),A`); para os pares, `LD HL,(endereço)`,
`LD (endereço),HL` e as equivalentes com `BC`, `DE` e `SP` existem.
Para um byte qualquer em endereço fixo, o caminho é apontar `HL` para
lá ou passar por `A`.

### 4.2 Ponteiros e o byte apontado

`(HL)` lê-se "o byte no endereço guardado em HL". É assim que se
percorre um bloco: `HL` aponta, a instrução usa `(HL)`, `INC HL`
avança. `BC` e `DE` também apontam, mas só para trocar byte com `A`:
`LD A,(BC)`, `LD (DE),A`. O ponteiro completo, que serve em quase
toda instrução, é `HL`.

Os registradores índice acrescentam deslocamento: `LD A,(IX+3)` lê o
byte três posições depois do endereço em `IX`, sem mover `IX`. São
ótimos para estruturas — um registro de jogador com posição, energia
e estado em deslocamentos fixos, por exemplo. O preço é instrução
mais longa e mais lenta; use quando a clareza pagar.

### 4.3 Trocar valores

`EX DE,HL` troca os dois pares de uma vez. Para trocar dois bytes na
memória, passa-se por registradores, como faz a rotina de inverter
bloco do conjunto de rotinas. E `EXX` troca a bancada inteira
(`BC`/`DE`/`HL` com os alternativos): quem chama uma rotina que
destrói tudo pode guardar a bancada com um `EXX` antes e outro depois
— desde que a rotina chamada não use `EXX` também.

### Exercícios do Capítulo 4

1. Escreva a sequência que copia o byte em `$3100` para `$3200` sem
   usar endereço direto de byte.
2. Com `HL = $3100`, qual a diferença entre `LD A,(HL)` e
   `LD A,HL`? A segunda forma existe?
3. Percorra 16 bytes a partir de `$3100` zerando todos, usando `HL`
   e `B`.

## Capítulo 5 — Aritmética

### 5.1 Oito bits: ADD, ADC, SUB, SBC, CP

A aritmética de byte gira em torno de `A`:

- `ADD A,x` soma; `ADC A,x` soma incluindo o carry — é a peça que
  encadeia bytes numa soma larga.
- `SUB x` subtrai de `A`; `SBC A,x` subtrai incluindo o empréstimo.
- `CP x` compara: subtrai só para as flags.
- `INC`/`DEC` somam ou tiram 1 de registrador ou de `(HL)`, sem
  mexer no carry.
- `NEG` troca o sinal de `A` (complemento de dois); `CPL` só inverte
  os bits.

Somar dois números de 32 bits é repetir `ADC` byte a byte, do menos
significativo para o mais — exatamente a rotina 3 do conjunto. O
padrão vale para qualquer largura: 5 bytes, 10 bytes, o que o
problema pedir. Antes do primeiro `ADC`, limpe o carry com `OR A`;
antes do primeiro `SBC`, idem.

### 5.2 Dezesseis bits

`ADD HL,BC` (e `DE`, `HL`, `SP`) soma pares e atualiza o carry, mas
não o `Z` — para testar se `HL` zerou depois de uma soma, examine
`H` e `L` com `LD A,H` / `OR L`. `ADC HL,rr` e `SBC HL,rr` incluem o
carry e atualizam todas as flags, inclusive `Z`. Subtrair 16 bits é
sempre `OR A` seguido de `SBC HL,DE`, como na rotina 2.

Dobrar um valor é somá-lo consigo mesmo: `ADD HL,HL`. Multiplicar
por 10 vira `x8 + x2` com três dobras e uma soma — o truque da rotina
de conversão decimal. Deslocar também dobra (Capítulo 6); escolha o
que deixar as flags do jeito que o resto do código espera.

### 5.3 BCD e o DAA

Depois de somar dois bytes BCD com `ADD`, o resultado pode sair do
formato: `$59 + $38 = $91`, mas 59 + 38 = 97, ou seja, `$97`. A
instrução `DAA` corrige `A` usando as flags `H` e `N` deixadas pela
soma:

```asm
        ORG $3000
        LD A,$59
        ADD A,$38
        DAA             ; A vira $97
        LD ($2F00),A
        RET
```

O mesmo vale para subtração BCD. Placar que soma pontos em BCD e
mostra os dígitos direto, sem conversão, é o uso clássico.

### Exercícios do Capítulo 5

1. Some 40000 + 40000 em 16 bits e diga o resultado guardado e o
   carry. Confira com a rotina 1 do conjunto.
2. Escreva a subtração de 24 bits entre dois números na caixa postal,
   resultado sobre o primeiro.
3. Some `$47 + $58` em BCD com `DAA`. Qual byte fica em `A` e o que
   ele significa?


## Capítulo 6 — Lógica, deslocamentos e bits

### 6.1 AND, OR, XOR: máscaras

As operações lógicas trabalham bit a bit e limpam o carry:

- `AND mascara` mantém só os bits da máscara: `AND $0F` isola o
  nibble baixo; `AND $FE` zera o bit 0.
- `OR mascara` liga os bits da máscara: `OR $80` liga o bit 7.
- `XOR mascara` inverte os bits da máscara: `XOR $FF` inverte tudo;
  `XOR A` zera `A` (e é mais curto que `LD A,0`).

Máscara é o idioma do hardware: ligar um bit da porta de vídeo sem
mexer nos outros, isolar a cor de um pixel, testar uma tecla. A
rotina do ponto no GR6, por exemplo, apaga os dois bits do pixel com
`AND` da máscara complementar e entra a cor nova com `OR`.

### 6.2 Deslocar e rodar

| Instrução | Efeito |
|---|---|
| `SLA r` | desloca para a esquerda; 0 entra no bit 0; bit 7 vai ao carry (dobra) |
| `SRL r` | desloca para a direita; 0 entra no bit 7; bit 0 vai ao carry (divide por 2) |
| `SRA r` | como `SRL`, mas o bit 7 se repete (divide mantendo o sinal) |
| `RL r` / `RR r` | roda através do carry: o carry entra por um lado, o bit que sai vira o novo carry |
| `RLC r` / `RRC r` | roda fechado: o bit que sai entra pelo outro lado (e também vai ao carry) |
| `RLCA`, `RRCA`, `RLA`, `RRA` | as versões curtas, só para `A` |

Deslocar um valor de vários bytes é encadear: `SLA` no byte baixo,
`RL` nos seguintes — o carry carrega o bit de um byte para o próximo,
como nas rotinas de multiplicação e divisão. Dividir por potências
de dois é deslocar para a direita; multiplicar, para a esquerda.
Quando o bit que sai importa — o próximo bit do multiplicador, por
exemplo — ele está no carry, pronto para um `JR C,...`.

### 6.3 BIT, RES, SET

`BIT n,r` testa o bit `n` sem alterar o valor: a flag `Z` diz se ele
está desligado. `RES n,r` desliga o bit; `SET n,r` liga. Valem para
registradores e para `(HL)`. Testar o bit 7 de um byte de estado,
marcar um objeto como já desenhado, desligar um canal no mixer do
som: tudo isso é `BIT`/`RES`/`SET` ou máscara — escolha a forma que
o leitor do código entende de primeira.

### Exercícios do Capítulo 6

1. Isole os bits 4 a 6 de um byte e traga-os para os bits 0 a 2.
2. Dobre um valor de 24 bits na caixa postal, no lugar.
3. Teste se o bit 3 do byte em `$3100` está ligado e grave 1 ou 0 na
   caixa postal conforme o resultado.

## Capítulo 7 — Desvios, laços e decisões

### 7.1 JR, JP e as condições

`JP endereco` salta para qualquer lugar; `JR rotulo` salta no máximo
127 bytes para a frente ou 128 para trás, com instrução mais curta —
e, por ser relativo, o código com `JR` pode mudar de endereço sem
remontar. Prefira `JR` dentro da rotina e reserve `JP` para longe ou
para tabelas de salto.

As condições combinam com as flags: `Z`/`NZ` (zero/não zero),
`C`/`NC` (carry/sem carry), `M`/`P` (negativo/positivo, pela flag
`S`), `PE`/`PO` (paridade par/ímpar ou estouro/sem estouro, pela
`P/V`). Depois de um `CP`, as leituras úteis são:

| Depois de `CP n` | Significa |
|---|---|
| `JR Z` | `A = n` |
| `JR NZ` | `A ≠ n` |
| `JR C` | `A < n` (sem sinal) |
| `JR NC` | `A ≥ n` (sem sinal) |

Com sinal, a comparação pede olhar `S` e `P/V` juntas — ou deslocar
os dois valores de 128 e comparar sem sinal, truque que aparece em
ordenação de bytes com sinal.

### 7.2 Laços

Três formatos cobrem quase tudo:

1. **Contado com `DJNZ`**: `B` guarda as voltas; o corpo não pode
   destruir `B` sem guardar antes.
2. **Contado largo**: contador de 16 bits decrementado com `DEC BC` e
   teste `LD A,B` / `OR C` / `JR NZ` — repare que `DEC BC` não mexe
   nas flags, por isso o teste explícito.
3. **Até condição**: repetir até um byte zero, até uma tecla, até o
   carry dizer que acabou. O teste pode ficar no início (pode rodar
   zero vezes) ou no fim (roda ao menos uma) — escolha conscientemente.

Laço dentro de laço pede cuidado com o contador de fora: guarde-o na
pilha (`PUSH BC`/`POP BC`) ou numa variável da caixa postal, como faz
a ordenação por bolha do conjunto de rotinas.

### 7.3 Decisão por tabela

Quando a decisão é "conforme o valor, vá para um de vários lugares",
uma tabela de endereços resolve sem cadeia de comparações:

```asm
        ORG $3000
        LD A,($2F00)    ; escolha 0, 1 ou 2
        ADD A,A         ; cada entrada tem 2 bytes
        LD E,A
        LD D,0
        LD HL,TABELA
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        JP (HL)         ; salta para o destino escolhido
TABELA: DW CASO0
        DW CASO1
        DW CASO2
CASO0:  LD A,10
        JR GRAVA
CASO1:  LD A,20
        JR GRAVA
CASO2:  LD A,30
GRAVA:  LD ($2F01),A
        RET
```

A tabela guarda endereços absolutos, então esta rotina não é
relocável sem remontar — o preço da tabela. Valide a escolha antes:
valor fora da faixa salta para o meio de qualquer coisa.

### Exercícios do Capítulo 7

1. Conte quantos bytes de um bloco de 100 são maiores que 200.
2. Reescreva um laço contado de 300 voltas usando contador de 16 bits.
3. Na decisão por tabela, o que acontece com escolha igual a 5? Como
   proteger?

## Capítulo 8 — Pilha e sub-rotinas

### 8.1 A pilha

A pilha é uma área de memória que cresce para baixo, apontada por
`SP`. `PUSH BC` guarda o par (byte alto primeiro, descendo);
`POP BC` recupera na ordem inversa. O `CALL` empilha o endereço de
retorno e salta; o `RET` desempilha e volta. Quem empilha tem de
desempilhar na mesma quantidade antes do `RET`, ou o retorno salta
para um valor qualquer — o erro mais comum e mais confuso de quem
começa, porque o programa "some" sem mensagem.

Usos de todo dia: guardar registradores antes de chamar outra rotina,
guardar o contador do laço externo, passar parâmetros, e trocar
valores (`PUSH HL` / `PUSH DE` / `POP HL` / `POP DE` troca os pares).

### 8.2 Sub-rotinas suas

Dividir o programa em sub-rotinas com interface declarada é o que
separa código que cresce de código que apodrece. A disciplina é a
mesma das rotinas do conjunto: declare entrada, saída e registradores
destruídos no comentário de abertura, e cumpra o contrato.

```asm
        ORG $3000
; DOBRA: entrada A, saida A = A x 2 (modulo 256). Destroi: flags.
DOBRA:  ADD A,A
        RET
INICIO: LD A,21
        CALL DOBRA
        CALL DOBRA
        LD ($2F00),A    ; 84
        RET
```

Note que o ponto de entrada chamado pelo BASIC aqui é `INICIO`, não o
primeiro byte: ou a rotina principal vem primeiro e as sub-rotinas
depois do `RET` dela, ou o BASIC chama o endereço certo. O costume é
principal primeiro.

`CALL` condicional (`CALL Z,...`, `CALL NC,...`) e `RET` condicional
(`RET Z`) encurtam decisões: `RET Z` no início de uma rotina é a
saída antecipada de quem já sabe que não há trabalho.

### 8.3 Relocação e código que muda de lugar

Código com desvios internos relativos e sem endereços absolutos para
si mesmo pode ser carregado em qualquer endereço: é **relocável**.
Endereços absolutos para a caixa postal, para a VRAM e para a ROM não
quebram a relocação, porque aqueles lugares não mudam. O que quebra é
`CALL`/`JP` para rótulo próprio e tabela de endereços próprios.
Quando precisar de sub-rotina interna relocável, o truque é embutir o
código dela no fluxo com `JR` por cima, ou aceitar remontar para o
endereço final — montar de novo é barato; depurar endereço errado,
não.

### Exercícios do Capítulo 8

1. Escreva uma sub-rotina que soma `B` a `A` preservando `B` e `C`, e
   chame-a três vezes.
2. O que acontece se uma sub-rotina faz `PUSH BC` e retorna sem
   `POP`? Desenhe a pilha antes e depois.
3. Torne relocável uma rotina que chama uma sub-rotina interna com
   `CALL`, sem usar `CALL`.


## Capítulo 9 — Blocos e textos

### 9.1 As instruções de bloco

O Z80 move e procura blocos com instruções próprias:

| Instrução | Efeito |
|---|---|
| `LDIR` | copia `BC` bytes de `(HL)` para `(DE)`, avançando os três |
| `LDDR` | copia de trás para frente (para sobreposição com destino acima) |
| `CPIR` | procura em `(HL)` o byte igual a `A`, até achar ou `BC` zerar |
| `CPI` | um passo da procura acima |

Duas armadilhas: com `BC = 0`, `LDIR` copia 65536 bytes — teste zero
antes, sempre. E copiar com sobreposição para cima usando `LDIR`
borra o bloco, porque relê bytes já copiados; esse caso pede `LDDR`
começando do fim.

### 9.2 Textos terminados em zero

A convenção de texto deste curso é o byte zero como terminador: o
comprimento não vai guardado, descobre-se percorrendo. É a convenção
das rotinas de comprimento, comparação e impressão do conjunto. A
alternativa — comprimento guardado antes do texto — dispensa o
terminador e aceita zero dentro do texto, ao custo de manter o
comprimento certo em toda operação. Para mensagens e nomes, o zero
terminador é mais simples; para dados binários, comprimento guardado.

### 9.3 Ordenar e buscar

Ordenar bytes por bolha e buscar por bissecção são os dois algoritmos
de bloco que mais aparecem. A bolha é quadrática e simples; a busca
binária é logarítmica e exige bloco ordenado. Juntos, resolvem o
problema clássico "tenho uma lista, preciso achar rápido": ordena-se
uma vez, procura-se muitas. As rotinas 24 e 25 do conjunto são as
implementações de referência; releia-as agora com os Capítulos 6 a 8
na cabeça e cada instrução terá um motivo visível.

### Exercícios do Capítulo 9

1. Copie um bloco de 200 bytes para 50 bytes acima do original, com
   sobreposição, sem borrar.
2. Procure o byte `$0D` num bloco usando `CPIR` e grave a posição.
3. Conte os espaços de um texto terminado em zero sem saber o
   comprimento antes.

## Capítulo 10 — Multiplicação e divisão por software

O Z80 não multiplica nem divide: quem faz é o programa, bit a bit.
Os algoritmos são os da escola primária, escritos em deslocamentos.

### 10.1 Multiplicar deslocando e somando

Para cada bit do multiplicador, do menos significativo para o mais:
se o bit é 1, soma o multiplicando ao acumulador; a cada volta, o
multiplicando dobra (desloca para a esquerda) e o multiplicador
desloca para a direita, trazendo o próximo bit para o carry. Oito
voltas para bytes, dezesseis para palavras, com acumulador do dobro
da largura. É a rotina 5 e, com acumulador de 32 bits na memória, a
rotina 6.

Quando um dos fatores é constante conhecida, multiplicar por
deslocamentos e somas diretos é mais rápido: ×10 é `x8 + x2`, ×100 é
`x64 + x32 + x4`. Tabela de consulta também multiplica: para valores
de um byte, uma tabela de 256 entradas com os produtos prontos troca
conta por memória.

### 10.2 Dividir pelo método restaurador

Dividir é subtrair com disciplina: desloca-se o resto parcial
trazendo o próximo bit do dividendo, tenta-se subtrair o divisor; se
coube, o bit do quociente é 1 e o resto fica com a subtração; se não
coube, o bit é 0 e o resto fica como estava ("restaura-se" o valor).
Dezesseis voltas para 16 bits, trinta e duas para 32 — rotinas 7 e 8.
Divisor zero não tem quociente: trate antes, sinalize erro e não
entre no laço.

Com sinal, o caminho curto é trabalhar com os valores absolutos e
ajustar o sinal do quociente no fim: negativo se os sinais diferem. O
resto acompanha o sinal do dividendo na convenção mais comum.

### 10.3 Raiz quadrada e outras contas

A raiz inteira por aproximações em potências de quatro (rotina 9)
mostra o padrão geral: quando não há instrução, há um algoritmo de
bits. Seno e cosseno para jogo fazem-se com tabela: 256 entradas de
um byte cobrem a volta inteira com precisão de sobra para mover um
sprite. Logaritmo, potência e raiz de float são território do BASIC
e do seu acumulador — linguagem de máquina entra onde o inteiro exato
e a velocidade mandam.

### Exercícios do Capítulo 10

1. Multiplique um byte por 25 usando só deslocamentos e somas.
2. Divida 1000 por 7 à mão, bit a bit, conferindo com a rotina 7.
3. Monte a tabela de senos de 0 a 90 graus em passos de 10, valores
   de 0 a 255, usando o BASIC para gerar os `DATA`.

## Capítulo 11 — Entrada e saída: as portas

### 11.1 IN e OUT

Além da memória, o Z80 fala com dispositivos por **portas**:
`OUT (porta),A` escreve, `IN A,(porta)` lê. Nesta máquina, as portas
que importam:

| Porta | Função |
|---|---|
| `$20` | AY-3-8910: selecionar registrador (escrita) |
| `$40` | AY-3-8910: ler o registrador selecionado |
| `$60` | AY-3-8910: escrever no registrador selecionado |
| `$80` | MC6847: modo de vídeo, paleta (CSS) e janela da VRAM |
| `$04`/`$05` | impressora: estado/strobe e dados |

A porta `$80` merece atenção: o bit 7 liga o modo gráfico, os bits
4–2 escolhem o modo (CG3, CG6, RG6), o bit 1 é a paleta (CSS) e o
bit 0 decide se a janela `$8000`–`$9FFF` mostra a VRAM para a CPU.
A ROM guarda uma sombra do valor em `$00F5`; quem escreve direto na
VRAM deve limpar o bit 0 a partir da sombra, escrever, e restaurar a
sombra ao sair — o padrão das rotinas 34 a 36. Em `GR` e `GR6` a VRAM
já nasce visível; em texto e nos modos de alta resolução, não.

### 11.2 O AY como porteiro

O AY-3-8910 concentra som, teclado e cassete. Seus registradores
0–13 são de som (períodos, ruído, mixer, volumes, envelope); o 14 e o
15 são portas de entrada/saída ligadas à matriz do teclado e ao
cassete. Como a seleção de registrador é só de escrita — não há como
ler qual estava selecionado —, sequências próprias no AY pedem
interrupções desligadas (`DI` ... `EI`) para não serem cortadas no
meio pela rotina de música, que também escreve no chip e termina com
o registrador 7 selecionado.

A sombra do registrador 7 (mixer e direção das portas) fica em
`$0150`: altere a sombra e grave o valor dela, em vez de montar um
byte do zero e desfazer o que a ROM tinha configurado.

### Exercícios do Capítulo 11

1. Troque a paleta da tela gráfica mexendo só no bit CSS da porta
   `$80`, a partir da sombra.
2. Por que uma sequência no AY sem `DI` pode gravar no registrador
   errado?
3. Leia a porta da impressora e grave o estado na caixa postal.

## Capítulo 12 — Teclado, hooks e interrupções

### 12.1 Ler o teclado

Três vetores da tabela de saltos cobrem a leitura:

- `CALL $C006` (**KEY**): espera apertar e soltar; volta com o código
  em `A`. Em modo BASIC, emite o bip de tecla se ele estiver ligado.
- `CALL $C009` (**KEY?**): não bloqueia; volta com `A` diferente de
  zero se há tecla estável, e o código em `$011B`.
- `CALL $C027` (**KEY_SCAN**): uma varredura crua, chamando os hooks.

Do BASIC, o mesmo efeito sem linguagem de máquina: `PEEK(285)`
diferente de zero indica tecla pressionada e `PEEK(283)` traz o
código. O joystick é lido como tecla, porque está ligado em paralelo
a uma linha da matriz — jogo que lê teclado lê joystick sem código
extra.

Dois **hooks** em RAM são chamados a cada varredura: `JOB` em `$0120`
e `JOBM` em `$0130` (o do cursor piscante). Instalar hook próprio é
gravar um `JP` para a sua rotina no lugar, preservando registradores
e terminando com `RET` — e encadeando o hook anterior, se havia um.

### 12.2 A interrupção periódica

Cerca de 367 vezes por segundo, o hardware interrompe o processador.
No modo IM1, a interrupção salta para `$0038`, onde a ROM instala um
`JP` para a sua rotina de música, que avança os três canais de som e
volta com `EI` e `RETI`. Para código seu rodar nesse ritmo — um
contador de tempo, animação, leitura de teclado de jogo — há dois
caminhos:

1. **Encadear**: apontar o vetor `$0038` para a sua rotina, que faz o
   trabalho dela e salta para a rotina da ROM. A música continua.
2. **Substituir**: apontar para a sua rotina e não chamar a da ROM. A
   música para de avançar; em jogo próprio, costuma ser o desejado.

```asm
        ORG $3000
; Instala contador de ticks em $2F00 (16 bits), substituindo a IRQ.
; Chamar uma vez pelo BASIC. A musica do SOUND para de avancar.
INSTALA: DI
        LD A,$C3        ; opcode de JP
        LD ($0038),A
        LD HL,TICK
        LD ($0039),HL
        LD HL,0
        LD ($2F00),HL
        EI
        RET
TICK:   PUSH AF
        PUSH HL
        LD HL,($2F00)
        INC HL
        LD ($2F00),HL
        POP HL
        POP AF
        EI
        RETI
```

Regras de interrupção que não se negociam: preserve todo registrador
que tocar, termine com `EI` + `RETI`, e seja breve — a interrupção
rouba tempo do programa principal 367 vezes por segundo. Instalar o
vetor pede `DI` durante a troca, para a interrupção não cair no meio
de um `JP` pela metade. E atenção: voltar ao BASIC com a sua
interrupção instalada é legítimo (o contador continua), mas o
`SOUND` deixa de avançar notas; restaure o vetor original quando
terminar, ou reinicie a máquina.

`DI` e `EI` também protegem sequências curtas que não podem ser
cortadas — a escrita no AY do Capítulo 11 é o exemplo. Não deixe
interrupções desligadas por tempo longo: música, e o que mais
depender do tick, congela junto.

### Exercícios do Capítulo 12

1. Faça um programa que espera a tecla Q usando só `KEY?` em laço.
2. Adapte o contador de ticks para encadear com a rotina da ROM em
   vez de substituí-la. O que muda?
3. Por que a rotina de interrupção precisa de `PUSH`/`POP` mesmo
   usando só `A` e `HL`?


## Capítulo 13 — A interface com o BASIC, a fundo

### 13.1 CALL e a caixa postal

O `CALL endereco` do BASIC chama a rotina e espera o `RET`. Nenhum
parâmetro viaja em registrador de forma documentada: a conversa é
pela memória, e a caixa postal em 12032 é a nossa convenção. O
programa BASIC prepara os parâmetros com `POKE`, chama, e lê os
resultados com `PEEK`. Simples, previsível e suficiente para tudo
neste curso.

Proteja a área com `CLEAR 256,12031` antes de carregar a rotina.
Sem proteção, variáveis e strings do BASIC crescem até atropelar o
código — e o sintoma é o programa "enlouquecer" só quando fica
grande, o pior tipo de defeito para caçar.

### 13.2 USR e o vetor 771

`USR(x)` é uma função do BASIC cuja conta quem faz é você. O vetor em
`$0303` (decimal 771) guarda um `JP` para a rotina; sem instalar,
`USR(x)` dá erro. Ao entrar, o argumento está no acumulador float da
ROM, o FAC, em `$03BF`–`$03C2` (4 bytes, formato de ponto flutuante
de 32 bits); ao sair com `RET`, o que estiver no FAC é o resultado.

Instalar são três `POKE`s — 195 é o opcode do `JP`, seguido do
endereço byte baixo e byte alto. Para uma rotina em 12288:
`POKE 771,195:POKE 772,0:POKE 773,48`.

Uma rotina `USR` honesta e útil para começar: copiar os 4 bytes do
FAC para a caixa postal e devolver o próprio argumento. Com ela, o
BASIC inspeciona a representação interna de qualquer número:

```asm
        ORG $3000
        LD HL,$03BF     ; FAC
        LD DE,$2F00     ; caixa postal
        LD BC,4
        LDIR
        RET             ; resultado = o proprio argumento
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 60
40 POKE AD,B:AD=AD+1:GOTO 30
60 POKE 771,195:POKE 772,0:POKE 773,48
70 PRINT USR(1)
80 FOR I=0 TO 3:PRINT PEEK(12032+I);:NEXT:PRINT
90 DATA 33,191,3,17,0,47,1,4,0,237,176,201,-1
```

Para 1, os bytes são 0, 0, 0 e 129: mantissa zerada e expoente 129
(128 de viés + 1). Experimente 0,5, 2, -1 e 100 e leia o formato com
os próprios olhos. Rotinas `USR` que calculam de verdade mexem nesses
bytes ou chamam as rotinas float da ROM — terreno para depois que o
inteiro estiver dominado. Para passar dois parâmetros, a convenção é
chamar duas vezes: a primeira guarda o valor, a segunda calcula.

### 13.3 Gravar e reler blocos: TSAVE, TLOAD e o modo de jogo

`TSAVE "NOME",endereco,tamanho` grava um bloco de memória em fita, no
formato que o `TLOAD` lê. É assim que uma rotina montada vira arquivo:
grave o bloco da rotina e, num programa BASIC, carregue-a de volta
para o endereço combinado antes do `CALL`.

O `TLOAD` sozinho tem outro papel: carrega o bloco para `$0100`,
coloca a máquina em **modo de jogo** e salta para `$0200`, com a
pilha em `$0200` e a tabela de saltos como biblioteca. É o formato
dos jogos em linguagem de máquina desta máquina: programa a partir de
`$0200`, variáveis na página `$0100`–`$01FF`, serviços pelo `$C000`.
Quem escreve jogo completo escreve para esse modo; quem acelera um
programa BASIC fica no `CALL` e na caixa postal.

### Exercícios do Capítulo 13

1. Instale uma rotina `USR` que só faz `RET` e confirme que
   `USR(7)` devolve 7.
2. Grave a rotina do Capítulo 1 com `TSAVE` e releia-a num programa
   novo.
3. Por que a caixa postal fica acima do teto do BASIC, e não no meio
   da área livre?

## Capítulo 14 — O monitor DEBUG

O `DEBUG` é a bancada de linguagem de máquina da ROM: prompt próprio,
tudo em hexadecimal, comandos de uma letra. Digite `DEBUG` no BASIC
para entrar e `Q` para voltar, com programa e variáveis intactos.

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
por espaço: o monitor grava `RST $30` (`$F7`) no ponto, guarda o byte
original e, ao chegar lá, para com os registradores salvos para
exame com `X`. Ponto de parada é de uso único. Um `$F7` escrito na
própria rotina também para — é o término certo de rotina executada
pelo monitor, já que não há endereço de retorno na pilha esperando um
`RET`.

Não há desmontador nem passo a passo: lê-se byte com `D` e desmonta-se
à mão, com a listagem ao lado. E não há proteção: `F`, `M` e `S`
escrevem em qualquer RAM, inclusive sobre o programa BASIC. Salve
antes de experimentar, e confira endereços duas vezes — no monitor,
tudo é hexadecimal, e `3000` ali é o nosso 12288 decimal.

Roteiro de bancada para uma rotina nova: carregue ou digite os bytes,
confira com `D`, execute com `G` e um ponto de parada no fim, examine
registradores com `X`, corrija com `S` e repita. Só depois ligue a
rotina ao programa BASIC pelo `CALL`.

### Exercícios do Capítulo 14

1. Digite pelo `S` a rotina do Capítulo 1 em `$3000`, confira com
   `D` e execute com `G3000` e ponto de parada no `RET`.
2. Preencha `$3100`–`$31FF` com `$AA` usando `F` e confira as pontas
   com `D`.
3. O que acontece se você executar com `G` uma rotina terminada em
   `RET` em vez de `$F7`?

## Capítulo 15 — Gráficos direto na VRAM

### 15.1 Os modos e o formato dos pixels

Todos os modos gráficos têm 32 bytes por linha e VRAM em `$8000`,
origem no canto superior esquerdo, `y` para baixo:

| Comando | Resolução | Cores | Bits por pixel |
|---|---|---|---|
| `GR` | 128×64 | 4 | 2 |
| `GR6` | 128×192 | 4 | 2 |
| `HGR` | 256×192 | preto/branco | 1 |
| `HGR2` | 256×192 | preto/verde | 1 |

Nos modos coloridos, cada byte guarda 4 pixels de 2 bits, o da
esquerda nos bits 7–6; o endereço do pixel é
`$8000 + y*32 + x/4`. Nos monocromáticos, 8 pixels por byte, o da
esquerda no bit 7; endereço `$8000 + y*32 + x/8`. O que a VRAM guarda
é o índice da cor (0 a 3), não a cor: o bit CSS da porta `$80`
escolhe a paleta da tela inteira na hora — paleta 1 (verde, amarelo,
azul, vermelho) ou paleta 2 (buff, ciano, magenta, laranja). Trocar
de paleta não redesenha nada e muda tudo: animação de graça, como
mostra o `COLOR=`/`COLOR2=` do BASIC.

### 15.2 Plotar, traçar, desenhar

A rotina 37 do conjunto plota um ponto no GR6; a 38 repete o ponto
para traçar a horizontal. Vertical é o mesmo laço variando `y`;
diagonal, variando os dois; linha qualquer pede o algoritmo de
Bresenham — o mesmo que o `PLOT ... TO` da ROM usa —, que decide a
cada passo se o próximo pixel sobe ou anda de lado, com aritmética
inteira e sem divisão.

Para desenhar formas, o caminho rápido é escrever bytes inteiros:
um sprite de 8×8 no GR6 são 8 linhas de 2 bytes, copiadas com passo
de 32. Guardar o fundo antes de desenhar e restaurá-lo depois é o
que separa sprite que se move de rastro que fica. E lembre da janela
da VRAM: em `GR`/`GR6` ela já está aberta para a CPU; nos demais
modos, abra e feche pela porta `$80` a partir da sombra `$00F5`.

### Exercícios do Capítulo 15

1. Plote os quatro cantos da tela GR6, um de cada cor.
2. Desenhe um quadrado de 32×32 pixels usando as linhas horizontal e
   vertical.
3. Faça a tela piscar entre as duas paletas mexendo só no bit CSS,
   com atraso entre as trocas.

## Capítulo 16 — Som pelo AY-3-8910

Os registradores do AY que fazem som: períodos de tom dos canais A,
B e C (0/1, 2/3, 4/5 — 12 bits por canal, menor período = som mais
agudo), período de ruído (6), mixer (7 — bits 0 a 5 ligam tom e ruído
por canal, em lógica invertida: bit zerado é canal aberto), volumes
(8, 9, 10 — 0 a 15, ou bit 4 para usar o envelope), período do
envelope (11, 12) e forma do envelope (13 — escrever nele redispara o
envelope).

A rotina 39 do conjunto programa um canal direto: período, volume e
mixer, com `DI`/`EI` ao redor e a sombra do registrador 7 respeitada.
A partir dela: sirene é alternar dois períodos com atraso; efeito de
explosão é ruído com volume caindo; melodia é tabela de períodos com
durações, lida em laço. O `SOUND`/`TEMPO` do BASIC faz o mesmo com
fila por canal e a interrupção avançando as notas — direto no chip,
quem manda no tempo é o seu laço ou a sua interrupção.

Cuidado com o canal que fica soando: nota direta não tem duração,
soa até alguém mudar volume ou mixer. Todo programa que abre um canal
deve fechá-lo ao sair — inclusive no caminho de erro.

### Exercícios do Capítulo 16

1. Toque a escala de dó maior no canal 0 com períodos calculados por
   você (dobre o período, desce uma oitava).
2. Faça um efeito de queda: período crescendo depressa, volume caindo.
3. Misture tom e ruído no mesmo canal e ouça a diferença.


## Capítulo 17 — Projetos finais

Três programas completos, cada um juntando peças dos capítulos
anteriores. Monte, carregue pelo programa BASIC que acompanha, rode —
e depois modifique: projeto bom é o que você desmonta para fazer o
seu.

### 17.1 Contador binário na tela

Um contador de 8 bits desenhado como oito células na tela de texto:
acesa é `#`, apagada é `.`. A cada passo, espera um tempo, redesenha
e pergunta pelo teclado; `Q` encerra. Junta escrita direta na VRAM,
atraso por contagem e leitura de tecla sem bloquear.

```asm
        ORG $3000
; Contador binario na tela de texto. Q encerra.
; Caixa postal: $2F00 = valor, $2F01 = atraso (unidades)
INICIO: XOR A
        LD ($2F00),A    ; contador comeca em zero
LACO:   CALL DESENHA
        CALL ESPERA
        CALL $C009      ; KEY?: ha tecla?
        OR A
        JR Z,AVANCA
        LD A,($011B)    ; codigo da tecla
        CP 'Q'
        RET Z           ; Q: volta ao BASIC
AVANCA: LD A,($2F00)
        INC A
        LD ($2F00),A
        JR LACO
DESENHA: LD A,($00F5)   ; abre a janela da VRAM
        AND $FE
        OUT ($80),A
        LD HL,$8000+32*7+12  ; linha 7, coluna 12
        LD A,($2F00)
        LD C,A
        LD B,8
BIT:    SLA C           ; bit mais alto primeiro
        LD A,'.'
        JR NC,GRAVA
        LD A,'#'
GRAVA:  LD (HL),A
        INC HL
        DJNZ BIT
        LD A,($00F5)    ; restaura a porta
        OUT ($80),A
        RET
ESPERA: LD A,($2F01)    ; unidades de atraso
        LD B,A
FORA:   LD DE,2000
DENTRO: DEC DE
        LD A,D
        OR E
        JR NZ,DENTRO
        DJNZ FORA
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 110
40 POKE AD,B:AD=AD+1:GOTO 30
110 POKE 12033,8:REM atraso
120 CALL 12288
900 DATA 175,50,0,47,205,31,48,205,65,48,205,9
910 DATA 192,183,40,6,58,27,1,254,81,200,58,0
920 DATA 47,60,50,0,47,24,229,58,245,0,230,254
930 DATA 211,128,33,236,128,58,0,47,79,6,8,203
940 DATA 33,62,46,48,2,62,35,119,35,16,244,58
950 DATA 245,0,211,128,201,58,1,47,71,17,208,7
960 DATA 27,122,179,32,251,16,246,201,-1
```

Experimente: mude o atraso na caixa postal e veja o ritmo; desenhe
dois contadores, um contando para cima e outro para baixo; troque
`#` e `.` por blocos cheios e espaços.

### 17.2 Sequenciador de notas

Uma tabela de pares (período, duração) tocada no canal 0 do AY, em
laço, até apertar `Q`. Período zero é pausa. Junta tabela, som direto
e teclado — a base de qualquer música de jogo.

```asm
        ORG $3000
; Sequenciador: tabela de (periodo, duracao) terminada em $FF.
; Periodo 0 = pausa. Q encerra e silencia o canal.
INICIO: LD HL,NOTAS
PROXIMA: LD A,(HL)
        CP $FF
        JR Z,INICIO     ; fim da tabela: recomeca
        LD C,A          ; periodo, byte baixo
        INC HL
        LD A,(HL)
        LD B,A          ; periodo, byte alto
        INC HL
        LD A,(HL)
        LD ($2F00),A    ; duracao guardada
        INC HL
        PUSH HL
        LD A,C
        OR B
        JR Z,PAUSA      ; periodo zero: silencio
        CALL TOCA
        JR ESPERA
PAUSA:  CALL SILENCIA
ESPERA: CALL ATRASO
        CALL $C009      ; KEY?
        OR A
        JR Z,CONTINUA
        LD A,($011B)
        CP 'Q'
        JR Z,SAI
CONTINUA: POP HL
        JR PROXIMA
SAI:    POP HL
        CALL SILENCIA
        RET
TOCA:   DI
        XOR A
        OUT ($20),A     ; registrador 0: periodo fino canal A
        LD A,C
        OUT ($60),A
        LD A,1
        OUT ($20),A     ; registrador 1: periodo grosso
        LD A,B
        AND $0F
        OUT ($60),A
        LD A,8
        OUT ($20),A     ; volume do canal A
        LD A,12
        OUT ($60),A
        LD A,($0150)    ; mixer: abre o tom do canal A
        AND $FE
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        RET
SILENCIA: DI
        LD A,8
        OUT ($20),A
        XOR A
        OUT ($60),A     ; volume zero
        EI
        RET
ATRASO: LD A,($2F00)    ; duracao em unidades
        LD B,A
FORA:   LD DE,3000
DENTRO: DEC DE
        LD A,D
        OR E
        JR NZ,DENTRO
        DJNZ FORA
        RET
NOTAS:  DW 254          ; la
        DB 4
        DW 254
        DB 4
        DW 190          ; mi
        DB 4
        DW 190
        DB 4
        DW 169          ; fa sustenido
        DB 4
        DW 169
        DB 4
        DW 190
        DB 8
        DW 0            ; pausa
        DB 4
        DB $FF
```

A tabela é uma sequência de trios: período em dois bytes (baixo
primeiro, como manda o `DW`) e duração em um byte. Período menor é
som mais agudo; dobrar o período desce uma oitava. Troque os períodos
e durações para compor a sua frase — o terminador `$FF` no lugar do
byte baixo de um período marca o fim e faz o laço recomeçar.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 110
40 POKE AD,B:AD=AD+1:GOTO 30
110 CALL 12288
900 DATA 33,122,48,126,254,255,40,248,79,35,126,71
910 DATA 35,126,50,0,47,35,229,121,176,40,5,205
920 DATA 55,48,24,3,205,97,48,205,107,48,205,9
930 DATA 192,183,40,7,58,27,1,254,81,40,3,225
940 DATA 24,209,225,205,97,48,201,243,175,211,32,121
950 DATA 211,96,62,1,211,32,120,230,15,211,96,62
960 DATA 8,211,32,62,12,211,96,58,80,1,230,254
970 DATA 50,80,1,79,62,7,211,32,121,211,96,251
980 DATA 201,243,62,8,211,32,175,211,96,251,201,58
990 DATA 0,47,71,17,184,11,27,122,179,32,251,16
1000 DATA 246,201,254,0,4,254,0,4,190,0,4,190
1010 DATA 0,4,169,0,4,169,0,4,190,0,8,0
1020 DATA 0,4,255,-1
```

### 17.3 Desenho diagonal no GR6 com troca de paleta

Uma diagonal de pontos coloridos atravessa a tela GR6; ao terminar, a
paleta troca algumas vezes antes de voltar ao BASIC. Junta plot
direto na VRAM, laço com coordenadas e o bit CSS da porta `$80`.

```asm
        ORG $3000
; Diagonal no GR6 (128x192) e piscada de paleta.
; Pressupoe GR6 ativado pelo BASIC.
INICIO: XOR A
        LD ($2F00),A    ; x = 0
        LD ($2F01),A    ; y = 0
LACO:   CALL PONTO
        LD A,($2F00)
        INC A
        LD ($2F00),A    ; x++
        LD A,($2F01)
        ADD A,2         ; y anda o dobro: diagonal inclinada
        LD ($2F01),A
        CP 192
        JR C,LACO       ; enquanto y < 192
        LD B,6          ; seis trocas de paleta
PISCA:  LD A,($00F5)
        XOR $02         ; inverte o bit CSS
        LD ($00F5),A
        OUT ($80),A
        PUSH BC
        CALL ATRASO
        POP BC
        DJNZ PISCA
        RET
PONTO:  LD A,($2F00)    ; x
        SRL A
        SRL A           ; x/4
        LD E,A
        LD D,0
        LD A,($2F01)    ; y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x32
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; byte do pixel
        LD A,($2F00)
        AND 3
        LD B,A          ; posicao no byte
        LD A,3          ; cor 3 nos bits 7-6
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        LD C,A
        LD A,$C0
        LD D,A          ; mascara
        LD A,B
        OR A
        JR Z,PRONTO
DESCE:  SRL D
        SRL D
        SRL C
        SRL C
        DJNZ DESCE
PRONTO: LD A,D
        CPL
        LD E,A
        LD A,(HL)
        AND E
        OR C
        LD (HL),A
        RET
ATRASO: LD BC,40
FORA:   LD DE,2000
DENTRO: DEC DE
        LD A,D
        OR E
        JR NZ,DENTRO
        DEC BC
        LD A,B
        OR C
        JR NZ,FORA
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 110
40 POKE AD,B:AD=AD+1:GOTO 30
110 GR6
120 CALL 12288
130 TEXT
900 DATA 175,50,0,47,50,1,47,205,49,48,58,0
910 DATA 47,60,50,0,47,58,1,47,198,2,50,1
920 DATA 47,254,192,56,234,6,6,58,245,0,238,2
930 DATA 50,245,0,211,128,197,205,121,48,193,16,239
940 DATA 201,58,0,47,203,63,203,63,95,22,0,58
950 DATA 1,47,38,0,111,41,41,41,41,41,25,17
960 DATA 0,128,25,58,0,47,230,3,71,62,3,203
970 DATA 39,203,39,203,39,203,39,203,39,203,39,79
980 DATA 62,192,87,120,183,40,10,203,58,203,58,203
990 DATA 57,203,57,16,246,122,47,95,126,163,177,119
1000 DATA 201,1,40,0,17,208,7,27,122,179,32,251
1010 DATA 11,120,177,32,243,201,-1
```

Atenção à sombra `$00F5` no fim da piscada: seis trocas devolvem a
paleta original. Número ímpar de trocas deixaria a tela na outra
paleta — e o BASIC seguinte herdaria a troca, porque a sombra é o
registro oficial do modo.

## Para onde ir depois

Com os capítulos e os projetos, você tem o repertório inteiro da
linguagem de máquina nesta máquina: registradores, memória, desvios,
pilha, blocos, contas, portas, teclado, interrupções, tela e som. O
passo seguinte é repertório de programas: pegue as quarenta rotinas
do conjunto que acompanha este curso, leia cada uma prevendo o efeito
de cada instrução antes de conferir o comentário, e monte programas
seus combinando as peças. Quando um programa seu rodar inteiro em
linguagem de máquina — jogo, utilitário, efeito —, grave-o com
`TSAVE`, anote a interface no cabeçalho e guarde: é assim que uma
biblioteca pessoal nasce.


## Capítulo 18 — Contar ciclos e otimizar

### 18.1 O relógio da máquina

A 3,58 MHz, cada ciclo de relógio (um "T") dura cerca de 0,28
microssegundo. Uma instrução simples leva de 4 a 11 T; um `CALL`, 17
T; um `LDIR` de 512 bytes, mais de 10 mil T — ainda assim, menos de
3 milissegundos. Otimizar em linguagem de máquina é contar esses
ciclos nos laços quentes, onde o programa passa a maior parte do
tempo, e ignorar o resto: código que roda uma vez não precisa ser
rápido, precisa ser certo e legível.

Tempos das instruções mais usadas (em T):

| Instrução | T | Instrução | T |
|---|---:|---|---:|
| `NOP`, `LD r,r` | 4 | `LD r,n` | 7 |
| `LD r,(HL)` | 7 | `LD A,(nn)` | 13 |
| `INC/DEC r` | 4 | `ADD A,r` | 4 |
| `ADD A,n` | 7 | `ADD HL,rr` | 11 |
| `JR e` | 12 | `JR cc,e` | 12 se desvia, 7 se não |
| `DJNZ e` | 13 se desvia, 8 se não | `CALL nn` | 17 |
| `RET` | 10 | `PUSH rr` / `POP rr` | 11 / 10 |
| `LDIR` | 21 por byte + 16 | `OUT (n),A` | 11 |

### 18.2 Onde o tempo vai

Um laço de cópia byte a byte com teste de comprimento custa umas 40 T
por byte; o `LDIR` faz o mesmo a 21 T por byte. Um laço de soma com
`DJNZ` custa cerca de 17 T por volta. Multiplicar 16×16 pelo método
de deslocar e somar leva algumas centenas de ciclos — contra as
dezenas de milhares que o interpretador BASIC gasta numa multiplicação
em ponto flutuante. É essa a ordem de grandeza do ganho: não é um
pouco mais rápido, é outra categoria.

Três otimizações que valem quase sempre:

1. **Tirar conta de dentro do laço.** Endereço que não muda, máscara
   que não muda, limite que não muda: calcule antes e guarde em
   registrador ou na caixa postal.
2. **Trocar multiplicação por deslocamento** quando o fator é
   potência de dois, e divisão idem. Linha de tela é `y*32`: cinco
   `ADD HL,HL`, como nas rotinas de vídeo.
3. **Desenrolar laço curto e fixo.** Somar 4 bytes com quatro `ADC`
   escritos por extenso dispensa contador, teste e desvio — a rotina
   de soma de 32 bits faz exatamente isso na cópia final.

E uma que quase nunca vale: trocar instrução legível por truque
obscuro para economizar 2 T fora de laço quente. O programa que você
não entende daqui a um mês custa mais caro que os ciclos economizados.

### 18.3 Medir em vez de adivinhar

O contador de ticks do Capítulo 12 é um cronômetro pronto: zere,
chame a rotina, leia quantos ticks passaram (cada um, cerca de 2,7
milissegundos). Para tempos menores, rode a rotina mil vezes dentro
de um laço e divida. Meça antes e depois de otimizar; otimização sem
medida é superstição com mnemônicos.

### Exercícios do Capítulo 18

1. Estime o tempo de limpar a tela de texto com a rotina 34 do
   conjunto e confira com o contador de ticks.
2. Reescreva um laço de soma de 100 bytes tirando dele tudo que não
   muda por volta. Quantos T por volta economizou?
3. Quanto tempo leva o atraso de 1000 unidades da rotina 30? Faça a
   conta pelos ciclos do laço interno.

## Capítulo 19 — Depurar sem desmontador

### 19.1 O método

Programa em linguagem de máquina errado não dá mensagem de erro: ele
trava, volta com lixo ou corrompe a memória em silêncio. Depurar é
reduzir o problema até ele caber num olhar:

1. **Reproduza com o menor caso.** Rotina que ordena falha com 6
   elementos? Teste com 2, depois 3. O menor caso que falha aponta o
   trecho culpado.
2. **Confira a interface antes do código.** Metade dos defeitos é
   parâmetro no endereço errado, byte alto e baixo trocados, ou
   comprimento que inclui o terminador. Leia a caixa postal com
   `PEEK` antes e depois da chamada.
3. **Pare no meio.** Com o `DEBUG`, ponto de parada na metade da
   rotina e exame dos registradores com `X`: o valor está como o
   esperado até aqui? A metade culpada é a outra.
4. **Desconfie da pilha.** `PUSH` sem `POP` no caminho de saída
   antecipada é o defeito clássico: a rotina volta para um endereço
   que era dado. Conte empilhamentos em cada caminho até cada `RET`.
5. **Desconfie das flags.** `LD` não testa nada; `DEC BC` não mexe em
   flag; `ADD HL,rr` não atualiza o `Z`. Teste explícito onde a
   dúvida mora.

### 19.2 Defeitos típicos e seus sintomas

| Sintoma | Suspeito provável |
|---|---|
| Volta ao BASIC com resultado zerado | rotina carregada em endereço diferente do `CALL`, ou `CLEAR` apagando a área |
| Trava sem voltar | laço sem condição de saída alcançável; contador que nunca zera; `DJNZ` com `B` começando em 0 (256 voltas) |
| Resultado certo para valores pequenos, errado para grandes | estouro de byte não tratado; carry perdido entre bytes; comparação com sinal feita sem sinal |
| Funciona uma vez, falha na segunda | estado que não é reiniciado: contador, ponteiro ou flag na caixa postal |
| Programa BASIC some ou enlouquece | escrita fora do bloco: comprimento maior que o buffer, ponteiro que passou do fim |
| Som ou tela estranhos depois da rotina | porta ou sombra não restaurada; canal do AY deixado aberto |

### 19.3 Guardar o que funciona

Cada versão que funciona merece ser gravada com `TSAVE` e anotada:
interface, tamanho, o que mudou. Voltar a uma versão boa conhecida e
comparar é mais rápido que depurar no escuro. E comente o porquê, não
o quê: `INC HL` qualquer um lê; "avança para o próximo byte do
bloco, o comprimento já foi conferido" é a informação que falta
quando o defeito aparece.

### Exercícios do Capítulo 19

1. Introduza de propósito um `PUSH BC` sem `POP` numa rotina sua e
   observe o sintoma. Depois corrija.
2. Uma rotina de cópia copia um byte a mais que o pedido. Liste três
   causas possíveis e como testar cada uma.
3. Monte um roteiro de bancada, com `DEBUG`, para conferir uma rotina
   nova antes de ligá-la ao BASIC.

## Capítulo 20 — Sua biblioteca pessoal

### 20.1 Convenções que escalam

Uma rotina solta vira biblioteca quando as convenções são estáveis:
mesma caixa postal, mesma declaração de interface, mesmos nomes de
rótulo para os mesmos papéis (`LACO`, `FIM`, `PROXIMO`), registradores
destruídos declarados e cumpridos. As quarenta rotinas do conjunto
que acompanha este curso seguem uma convenção só exatamente para
poderem ser combinadas sem surpresa — adote-a ou crie a sua, mas não
misture duas no mesmo programa.

### 20.2 O que guardar de cada rotina

Para cada rotina da biblioteca: listagem comentada, interface,
tamanho, um exemplo mínimo que a exercita e o resultado esperado.
Exemplo mínimo é teste de regressão: depois de qualquer mudança,
rode os exemplos e confira os resultados. Quem guarda só o binário
perde a rotina na primeira fita que falha; quem guarda só a listagem
sem exemplo perde a certeza de que ela um dia funcionou.

### 20.3 Do BASIC acelerado ao programa inteiro

Há um caminho natural de crescimento: primeiro o programa é BASIC com
uma rotina que acelera o laço quente; depois as rotinas assumem tela,
teclado e som, e o BASIC vira só o carregador; por fim, o programa
inteiro mora em linguagem de máquina e entra pelo `TLOAD` em modo de
jogo, com a tabela de saltos como biblioteca. Cada passo é opcional e
o anterior continua válido. O que não muda é o método: interface
declarada, laço conferido, resultado medido.

### Exercícios do Capítulo 20

1. Escolha três rotinas do conjunto e escreva, para cada uma, um
   exemplo mínimo diferente do que acompanha a rotina, com resultado
   esperado calculado à mão.
2. Combine duas rotinas numa terceira, com interface própria
   declarada, chamando as duas pela caixa postal.
3. Desenhe a convenção da sua biblioteca: caixa postal, área de
   código, buffers e o que cada rotina pode destruir.


---

## Apêndice A — Instruções essenciais

Resumo das instruções usadas no curso. `r` é registrador de 8 bits,
`rr` par de 16 bits, `n` valor imediato, `e` deslocamento relativo.

| Grupo | Instruções |
|---|---|
| Carga | `LD r,r` · `LD r,n` · `LD r,(HL)` · `LD (HL),r` · `LD A,(nn)` · `LD (nn),A` · `LD rr,nn` · `LD HL,(nn)` · `LD (nn),HL` · `LD A,(BC/DE)` · `LD (BC/DE),A` · `LD r,(IX+d)` |
| Troca | `EX DE,HL` · `EXX` · `EX AF,AF'` |
| Aritmética 8 | `ADD/ADC/SUB/SBC A,x` · `CP x` · `INC/DEC r` · `INC/DEC (HL)` · `NEG` · `DAA` |
| Aritmética 16 | `ADD HL,rr` · `ADC HL,rr` · `SBC HL,rr` · `INC/DEC rr` |
| Lógica | `AND/OR/XOR x` · `CPL` · `SCF` · `CCF` |
| Deslocamento | `SLA/SRL/SRA/RL/RR/RLC/RRC r` ou `(HL)` · `RLCA/RRCA/RLA/RRA` |
| Bits | `BIT n,r` · `RES n,r` · `SET n,r` |
| Desvio | `JP nn` · `JP cc,nn` · `JP (HL)` · `JR e` · `JR cc,e` · `DJNZ e` |
| Sub-rotina | `CALL nn` · `CALL cc,nn` · `RET` · `RET cc` · `RST n` |
| Pilha | `PUSH rr` · `POP rr` (inclusive `AF`) |
| Bloco | `LDIR` · `LDDR` · `CPIR` · `CPI` |
| E/S | `IN A,(n)` · `OUT (n),A` |
| Controle | `NOP` · `DI` · `EI` · `HALT` |

Condições `cc`: `NZ`, `Z`, `NC`, `C`, `PO`, `PE`, `P`, `M`. Nos
desvios relativos só cabem `NZ`, `Z`, `NC` e `C`.

## Apêndice B — Mapa rápido da máquina

**Memória:** página zero `$0000`–`$00FF` (vetor de interrupção em
`$0038`, bip em `$00F4`/`PEEK(244)`, sombra da porta de vídeo em
`$00F5`, cor atual em `$00F6`, início/fim de bloco de fita em
`$00FB`/`$00FD`); sistema e jogo `$0100`–`$01FF` (última tecla
`$011B`/`PEEK(283)`, tecla pressionada `$011D`/`PEEK(285)`, hooks
`$0120` e `$0130`, sombra do mixer do AY `$0150`, nome de fita
`$018D`); editor/modo de jogo `$0200`; BASIC `$0300`–`$03D4` (vetor
`USR` `$0303`/771, FAC `$03BF`); programa a partir de `$03D5`; VRAM
`$8000`–`$97FF`; ROM `$C000`–`$FFFF`.

**Portas:** AY selecionar `$20`, ler `$40`, escrever `$60`; vídeo
`$80` (bit 7 gráfico, bits 4–2 modo, bit 1 paleta CSS, bit 0 janela
da VRAM); impressora `$04`/`$05`.

**Vetores da tabela de saltos mais usados:** `$C006` KEY (espera
tecla), `$C009` KEY? (não bloqueia), `$C00C` PUTCHAR (caractere em
`C`), `$C012` CAS_SAVE (grava bloco), `$C015` CAS_DATA (lê bloco),
`$C018` PRINT_STR (texto terminado em zero em `HL`), `$C021` HOME,
`$C027` KEY_SCAN, `$C048` DELAY, `$C060` BEEP.

**Modos de tela:** texto 32×16 (512 bytes); `GR` 128×64 e `GR6`
128×192 coloridos, 2 bits por pixel; `HGR` 256×192 preto/branco e
`HGR2` preto/verde, 1 bit por pixel; sempre 32 bytes por linha,
VRAM em `$8000`. Paleta 1: verde, amarelo, azul, vermelho. Paleta 2:
buff, ciano, magenta, laranja.

**Convenção do curso:** caixa postal 12032 (`$2F00`), rotina 12288
(`$3000`), buffers 12544 (`$3100`) e 12800 (`$3200`), proteção com
`CLEAR 256,12031`.

## Apêndice C — Gabarito comentado

**Capítulo 1.** 1) Só muda o byte imediato: `3E C8` no lugar de
`3E 2A`; no BASIC, o `DATA` vira 62,200,... 2) Sem `RET`, o
processador continua executando o que houver depois da rotina na
memória, como se fosse código: em geral trava ou volta ao BASIC por
acidente, com a pilha desequilibrada. 3) O Z80 guarda palavras com o
byte baixo primeiro (little-endian), inclusive dentro das instruções.

**Capítulo 2.** 1) 4660 = `$1234`; na memória ficam `$34` e depois
`$12`. 2) -37 em 8 bits é `$DB` (256-37=219); em 16 bits, `$FFDB`.
3) `$7F+$01=$80`: sem sinal, 128, correto; com sinal, 127+1 deveria
ser 128, que não cabe — o resultado `$80` lê-se -128 e a flag `P/V`
sinaliza o estouro.

**Capítulo 3.** 1) `LD A,0` / `LD B,10` / laço: `ADD A,B` / `DJNZ`.
Cuidado: `DJNZ` decrementa depois de somar, então soma 10,9,...,1.
2) 200+100=300; em `A` fica 44, com carry ligado (passou de 255) e
`Z` desligada. 3) `LD` não altera flags: o `JR Z` lê a flag deixada
pela operação anterior, qualquer que ela seja. Para testar, `OR A`
ou `CP 0` antes do desvio.

**Capítulo 4.** 1) `LD HL,$3100` / `LD A,(HL)` / `LD HL,$3200` /
`LD (HL),A`. 2) `LD A,(HL)` lê o byte apontado; `LD A,HL` não existe
— registrador de 8 bits não recebe par de 16. 3) `LD HL,$3100` /
`LD B,16` / laço: `LD (HL),0` / `INC HL` / `DJNZ`.

**Capítulo 5.** 1) 80000 módulo 65536 = 14464, com carry 1. 2) Três
voltas de `SBC` byte a byte, com `OR A` antes da primeira, ponteiros
avançando — o esqueleto da soma de 32 bits com `SBC` no lugar do
`ADC`. 3) `$47+$58=$9F`; `DAA` corrige para `$05` com carry ligado:
47+58=105, ou seja, 05 com vai-um de centena.

**Capítulo 6.** 1) `AND $70` isola; quatro `SRL A` trazem para os
bits 0–2 (ou `RRCA` quatro vezes, se o carry não importar). 2) `SLA`
no byte baixo e `RL` nos dois seguintes, na ordem. 3) `LD HL,$3100`
/ `BIT 3,(HL)` / `JR Z,NAO` — e gravar 1 ou 0 conforme o caminho.

**Capítulo 7.** 1) Laço com `LD A,(HL)` / `CP 201` / `JR C,PROXIMO` /
incrementar contador — repare no 201: maior que 200 é `≥ 201`, e o
carry de `CP 201` separa. 2) `LD BC,300` e, no fim do laço,
`DEC BC` / `LD A,B` / `OR C` / `JR NZ`. 3) Escolha 5 lê endereço fora
da tabela e salta para o lixo; proteja com `CP 3` / `JR NC,ERRO`
antes de montar o índice.

**Capítulo 8.** 1) `PUSH BC` na entrada da sub-rotina, `POP BC` antes
do `RET` — ou simplesmente não tocar em `C` e declarar `B`
preservado, já que `ADD A,B` não altera `B`. 2) O `RET` desempilha o
valor guardado como se fosse endereço de retorno e salta para ele:
o programa se perde. 3) Embuta a sub-rotina no fluxo: `JR` por cima
dela na entrada, corpo dela com `RET` trocado por `JR` de volta —
ou replique o código nos pontos de chamada, se for curto.

**Capítulo 9.** 1) `LDDR` começando dos fins: origem no último byte,
destino 50 acima dele, `BC=200`. 2) `LD A,$0D` / `HL` no bloco /
`BC` no comprimento / `CPIR`; a posição é comprimento inicial menos
`BC` menos 1, se achou (flag `Z` ligada). 3) Laço até o zero,
contando quando o byte é 32; o comprimento nunca é necessário.

**Capítulo 10.** 1) ×25 = ×16 + ×8 + ×1: três deslocamentos com
cópias guardadas, ou ×5 (×4+×1) duas vezes. 2) Quociente 142, resto
6; confira bit a bit com a rotina 7 e os valores intermediários do
resto parcial. 3) No BASIC: `FOR I=0 TO 90 STEP 10:PRINT
INT(SIN(I*3.14159/180)*255+0.5);:NEXT` e anote os valores como
`DATA`.

**Capítulo 11.** 1) `LD A,($00F5)` / `XOR $02` / `LD ($00F5),A` /
`OUT ($80),A` — sombra e porta juntas, sempre. 2) A interrupção de
música pode entrar entre o `OUT ($20),A` que seleciona e o
`OUT ($60),A` que grava, mudando o registrador selecionado; a
gravação cai no registrador errado. 3) `IN A,($04)` e gravar em
`($2F00)`; o bit 0 indica impressora ocupada.

**Capítulo 12.** 1) Laço: `CALL $C009` / `OR A` / `JR Z,LAÇO` /
`LD A,($011B)` / `CP 'Q'` / `JR NZ,LAÇO` / `RET`. 2) A sua rotina,
depois do trabalho dela, salta para o destino original da ROM
(`$C55F`) em vez de terminar com `RETI` — quem faz `EI`/`RETI` é a
rotina da ROM. Guarde o destino antigo antes de instalar. 3) Porque
a interrupção pode cair no meio de qualquer conta do programa
principal que use `A` ou `HL`; sem preservar, o programa volta com
registradores trocados e erra de forma intermitente.

**Capítulo 13.** 1) `USR(7)` devolve 7: sem tocar no FAC, o
argumento é o resultado. 2) `TSAVE "ROTINA",12288,6` grava; a
releitura de bloco de dados pede programa próprio ou o monitor — o
`TLOAD` sozinho entra em modo de jogo. 3) Porque a área livre do
BASIC é dele: variáveis e strings crescem por ela. Acima do teto
fixado pelo `CLEAR`, ninguém escreve sem ser chamado.

**Capítulo 14.** 1) Bytes `3E 2A 32 00 2F C9` em `$3000`; `G3000`
com ponto de parada em `3005` para antes do `RET`, com `A=2A`. 2)
`F3100 31FF AA`. 3) O `RET` desempilha o que estiver no topo da pilha
da imagem de registradores e salta para lá — em geral, perde-se o
controle. Rotina de monitor termina com `$F7`.

**Capítulo 15.** 1) Quatro chamadas da rotina de ponto com
(0,0), (127,0), (0,191), (127,191) e cores 0 a 3. 2) Duas horizontais
e duas verticais; a vertical é o laço da horizontal variando `y` e
somando 32 ao endereço a cada passo. 3) Alternar o bit CSS da sombra
e da porta com atraso entre trocas, número par de trocas para voltar
à paleta original — como no projeto 17.3.

**Capítulo 16.** 1) Períodos aproximados para dó maior a partir de
261 Hz: 428, 381, 340, 321, 286, 255, 227, 214 — cada um é o
anterior dividido pela razão do semitom; confira de ouvido e ajuste.
2) Laço subindo o período de 100 a 1000 em passos, volume descendo
de 15 a 0. 3) No mixer, abrir tom e ruído do mesmo canal (bits 0 e 3
zerados para o canal A) e comparar com cada um sozinho.

**Capítulo 18.** 1) O laço de preenchimento custa umas 40 T por byte;
512 bytes ≈ 20 mil T ≈ 6 ms, ou seja, 2 a 3 ticks. 2) Endereço e
limite fora do laço, contador em `B` com `DJNZ`: de ~40 T para ~17 T
por volta. 3) O laço interno da rotina 30 custa 26 T por volta e roda
138 vezes por unidade: 3588 T ≈ 1 ms; 1000 unidades ≈ 1 segundo.

**Capítulo 19.** 1) A rotina salta para o valor empilhado ao retornar
e o controle se perde — trava ou volta ao BASIC por acidente. 2)
Comprimento contado incluindo o terminador; teste de fim depois de
copiar em vez de antes; contador começando em 0 com `DJNZ` (256
voltas). Teste cada uma com bloco de comprimento 1 e conferindo o
byte seguinte ao destino. 3) Carregar, conferir com `D`, executar
com `G` e ponto de parada no fim, examinar com `X`, só então ligar
ao BASIC.

**Capítulo 20.** Respostas abertas: o critério é exemplo com
resultado calculado à mão antes de rodar, interface declarada e
convenção única escrita. Se o exemplo só confere depois de ver a
saída, ele não testa nada.


## Apêndice D — Roteiro de estudos e glossário

### D.1 Um roteiro em quatro semanas

Quem estudar uma hora por dia pode atravessar o curso assim, sempre
digitando e rodando, nunca só lendo:

- **Semana 1 — fundamentos.** Capítulos 1 a 5. Meta: carregar uma
  rotina pelo BASIC, mudar valores na caixa postal e prever o
  resultado antes de rodar. Refaça as rotinas 1 a 5 do conjunto de
  rotinas a partir da interface, sem olhar a listagem, e compare.
- **Semana 2 — controle.** Capítulos 6 a 10. Meta: laços, desvios,
  pilha e blocos sem consultar a tabela. Refaça as rotinas 16 a 25
  do conjunto e os exercícios de ordenação e busca.
- **Semana 3 — hardware.** Capítulos 11 a 16. Meta: teclado, tela,
  som e interrupção trabalhando juntos. Rode as rotinas 31 a 40 e
  mude cada uma de um jeito visível: outra posição, outra cor, outra
  nota.
- **Semana 4 — projetos.** Capítulos 17 a 20. Meta: um programa seu,
  pequeno e terminado, usando pelo menos três peças do curso.
  Termine, grave com `TSAVE`, anote a interface. Programa terminado e
  pequeno ensina mais que programa ambicioso pela metade.

### D.2 Sinais de que aprendeu

Você dominou o essencial quando consegue, sem consultar: prever as
flags depois de uma soma e de uma comparação; escrever um laço
contado de 16 bits; guardar e recuperar registradores ao redor de um
`CALL`; copiar um bloco com sobreposição sem borrar; abrir e fechar
a janela da VRAM restaurando a sombra; programar um canal do AY sem
desfazer o mixer; e explicar por que uma rotina travou olhando só
para o sintoma e para a caixa postal. O resto é repertório, e
repertório se constrói programando.

### D.3 Glossário

- **Acumulador** — o registrador `A`, destino da aritmética de 8 bits.
- **Caixa postal** — área combinada de memória onde BASIC e rotina
  trocam parâmetros e resultados; aqui, a partir de 12032.
- **Carry** — flag do vai-um ou empréstimo para fora do byte ou da
  palavra; é a ponte entre os bytes de uma conta larga.
- **Checksum** — soma de conferência de um bloco, para perceber troca
  ou corrupção de dados.
- **Complemento de dois** — representação de negativos: inverter os
  bits e somar 1.
- **Deslocamento** — mover os bits de um valor para a esquerda
  (dobrar) ou para a direita (dividir por dois), com o bit que sai
  indo para o carry.
- **FAC** — acumulador de ponto flutuante da ROM, em `$03BF`, por onde
  o `USR` recebe e devolve valores.
- **Flag** — sinal de um bit no registrador `F` contando como foi a
  última operação: zero, carry, sinal, estouro.
- **Hook** — endereço em RAM com um salto que a ROM chama em momentos
  definidos, e que o programa pode redirecionar para código próprio.
- **Imediato** — valor que vem dentro da própria instrução, como o 42
  de `LD A,42`.
- **Indireto** — acesso à memória pelo endereço guardado num par de
  registradores, como `(HL)`.
- **Interrupção** — desvio forçado pelo hardware para uma rotina,
  aqui cerca de 367 vezes por segundo, retomando depois de onde parou.
- **Little-endian** — ordem de guardar palavras com o byte menos
  significativo primeiro.
- **Máscara** — valor usado com `AND`/`OR`/`XOR` para isolar, ligar ou
  inverter bits escolhidos sem tocar nos outros.
- **Mixer** — registrador 7 do AY, que abre e fecha tom e ruído de
  cada canal.
- **Nibble** — metade de um byte, 4 bits, um dígito hexadecimal.
- **Opcode** — o byte (ou bytes) que codifica uma instrução.
- **Paleta** — conjunto de cores que os índices guardados na VRAM
  representam; o bit CSS da porta `$80` escolhe entre as duas.
- **Pilha** — área de memória de acesso último-a-entrar,
  primeiro-a-sair, apontada por `SP`; guarda retornos e valores.
- **Ponto de parada** — endereço onde o monitor interrompe a execução
  para exame, gravando um `RST $30` temporário.
- **Relocável** — código que funciona carregado em qualquer endereço,
  por só usar desvios internos relativos.
- **Sombra** — cópia em RAM do valor de uma porta que não pode ser
  lida de volta, como a da porta `$80` em `$00F5`.
- **Terminador** — byte que marca o fim de um texto ou tabela; aqui,
  o zero nos textos e o `$FF` na tabela do sequenciador.
- **Tick** — cada ocorrência da interrupção periódica; contar ticks
  é medir tempo.
- **VRAM** — memória de vídeo lida pelo MC6847, a partir de `$8000`.
