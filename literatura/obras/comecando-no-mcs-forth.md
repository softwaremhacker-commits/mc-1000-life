# Começando no MCS-FORTH

Manual de programação em FORTH para o CCE MC-1000 com as ROMs B e C

Preparado por Marcelo Coelho Silva.

## 1. O que é o MCS-FORTH

O MCS-FORTH é a linguagem FORTH residente nas ROMs B e C do MC-1000.
Ele é chamado do BASIC com o comando:

```
LING FORTH
```

A máquina passa a ser do FORTH: aparece o prompt da linguagem e tudo o
que for digitado é interpretado palavra a palavra. Para voltar ao BASIC,
digite a palavra `BASIC` — a máquina reinicia como ao ligar.

Nas ROMs A e T o comando `LING` é reconhecido, mas retorna erro: o
FORTH precisa da flash e da memória das placas PL48 e PEN1000.

O FORTH é diferente do BASIC em três pontos que mudam tudo:

1. **Ele trabalha com uma pilha.** Não há expressões com parênteses.
   Você coloca valores na pilha e aplica operações sobre o topo.
2. **Tudo é palavra.** Comandos, funções e estruturas de controle são
   palavras de um dicionário. Ao definir palavras novas, você amplia a
   própria linguagem.
3. **Ele compila.** O que você define com `: ... ;` vira código
   compacto e rápido, não texto interpretado linha a linha.

## 2. A pilha e a notação pós-fixa

Digite no prompt:

```
3 4 + .
```

O MCS-FORTH empilha o 3, empilha o 4, a palavra `+` soma os dois
valores do topo e empilha o resultado, e a palavra `.` retira o topo e
o imprime: `7`.

A ordem é sempre: primeiro os valores, depois a operação. É a notação
pós-fixa. Para calcular (3 + 4) × 5:

```
3 4 + 5 * .
```

Resultado: `35`. Repare que não foi preciso parêntese nenhum: a ordem
das operações é a ordem em que as palavras aparecem.

Para ver o conteúdo da pilha sem alterá-la, use `.S`:

```
10 20 30 .S
```

Mostra os três valores, do fundo para o topo. A pilha continua lá;
`DROP` descarta o topo:

```
DROP .S
```

### Manipulando a pilha

| Palavra | Efeito |
|---|---|
| `DUP` | duplica o topo: `a` vira `a a` |
| `DROP` | descarta o topo |
| `SWAP` | troca os dois do topo: `a b` vira `b a` |
| `OVER` | copia o segundo para o topo: `a b` vira `a b a` |
| `ROT` | gira três: `a b c` vira `b c a` |
| `DEPTH` | empilha a quantidade de valores na pilha |

Exercício: calcule 17 − 5 sem usar `SWAP`, e depois usando `SWAP` com
os valores empilhados na ordem contrária. Confira com `.`.

## 3. Aritmética inteira

Os números do MCS-FORTH são inteiros de 16 bits com sinal, de −32768 a
32767. As operações básicas:

```
7 2 + .     ( soma: 9 )
7 2 - .     ( subtração: 5 )
7 2 * .     ( multiplicação: 14 )
7 2 / .     ( divisão inteira: 3 )
7 2 MOD .   ( resto: 1 )
7 NEGATE .  ( troca o sinal: -7 )
-7 ABS .    ( valor absoluto: 7 )
7 2 MAX .   ( maior: 7 )
7 2 MIN .   ( menor: 2 )
```

O parêntese abre comentário até o `)` — repare no espaço depois do
`(`. Comentário é palavra como outra qualquer.

Comparações empilham verdadeiro (−1) ou falso (0):

```
7 2 > .     ( -1, verdadeiro )
7 2 < .     ( 0, falso )
7 7 = .     ( -1 )
```

E as palavras lógicas trabalham bit a bit: `AND`, `OR`, `XOR`, `INVERT`.

## 4. Definindo palavras

A definição é o coração do FORTH:

```
: QUADRADO  DUP * ;
5 QUADRADO .
```

Resultado: `25`. O `:` começa a definição, `QUADRADO` é o nome da
palavra nova, o corpo é `DUP *` e o `;` encerra. A partir daí,
`QUADRADO` é um comando da linguagem, igual aos nativos.

Palavras se constroem sobre palavras:

```
: CUBO  DUP QUADRADO * ;
3 CUBO .
```

Resultado: `27`. Programar em FORTH é isto: quebrar o problema em
palavras pequenas, testar cada uma no prompt e compor.

Convenção útil: ao definir, anote o efeito na pilha em comentário:

```
: QUADRADO  ( n -- n*n )  DUP * ;
```

Lê-se: consome um número, produz o quadrado dele. Esse comentário é a
documentação da palavra.

## 5. Decisão: IF ELSE THEN

```
: MAIOR-QUE-CEM  ( n -- )
   100 > IF ." MAIOR" ELSE ." MENOR OU IGUAL" THEN ;
150 MAIOR-QUE-CEM
50 MAIOR-QUE-CEM
```

`IF` consome o topo: se for verdadeiro, executa até o `ELSE` (ou até o
`THEN`, se não houver `ELSE`); se for falso, executa do `ELSE` ao
`THEN`. A palavra `."` imprime o texto até a aspa seguinte.

## 6. Repetição

### Contagem com DO LOOP

```
: CONTAGEM  11 1 DO I . LOOP ;
CONTAGEM
```

Imprime de 1 a 10. `DO` consome limite e início; `I` é o índice
corrente; `LOOP` incrementa e repete até o limite. Com passo diferente:

```
: PARES  21 0 DO I . 2 +LOOP ;
```

### Repetição condicional

```
: ATE-ZERO  ( n -- )
   BEGIN DUP . 1- DUP 0< UNTIL DROP ;
5 ATE-ZERO
```

`BEGIN ... UNTIL` repete até a condição ser verdadeira. A forma
`BEGIN ... WHILE ... REPEAT` testa no meio do laço.

## 7. Variáveis e memória

```
VARIABLE CONTADOR
0 CONTADOR !
CONTADOR @ .
1 CONTADOR +!
CONTADOR @ .
```

`VARIABLE` cria a palavra `CONTADOR`, que empilha o endereço da sua
célula. `!` guarda um valor no endereço, `@` lê, `+!` soma ao conteúdo.
Constantes:

```
100 CONSTANT LIMITE
LIMITE .
```

Memória byte a byte, para falar direto com o hardware do MC-1000:

```
C@   ( lê um byte de um endereço )
C!   ( guarda um byte )
```

Exemplo: ler a flag de blocos de memória em `PEEK(4)` do BASIC é, no
MCS-FORTH, `4 C@ .`.

## 8. Entrada e saída

```
CR          ( nova linha )
SPACE       ( um espaço )
EMIT        ( imprime o caractere do topo: 65 EMIT imprime A )
KEY         ( espera uma tecla e empilha o código dela )
." TEXTO"   ( imprime texto, dentro de definição )
```

Um programa completo pequeno — tabuada:

```
: TABUADA  ( n -- )
   11 1 DO DUP I * . LOOP DROP ;
7 TABUADA
```

## 9. Estilo: palavras curtas e testáveis

Três hábitos separam um programa FORTH legível de um emaranhado:

1. **Palavra curta.** Se uma definição passa de uma ou duas linhas,
   provavelmente ela faz duas coisas. Quebre.
2. **Nome que diz o que faz.** `TABUADA`, `CONTAGEM`, `MAIOR-QUE-CEM`
   dispensam comentário. Evite nomes como `CALC1`.
3. **Efeito na pilha documentado.** O comentário `( antes -- depois )`
   em cada definição é o contrato da palavra. Quem lê sabe o que
   empilhar e o que esperar.

E teste cada palavra no prompt assim que defini-la. No FORTH não há
compilação separada: definir e testar é o mesmo gesto.

## 10. Saindo e voltando

```
BASIC
```

encerra o MCS-FORTH e reinicia a máquina no BASIC, como ao ligar. As
palavras definidas na sessão se perdem — o dicionário do usuário vive
na RAM. Guarde suas definições em arquivo ou anote-as para redigitar.

## Exercícios

1. Defina `MEDIA` que recebe dois números e empilha a média inteira.
2. Defina `FATORIAL` com `DO LOOP` e teste com 5 (resultado 120).
3. Defina `PAR?` que empilha verdadeiro se o número for par
   (dica: `2 MOD 0=`).
4. Faça `LINHA` imprimir 32 asteriscos usando `42 EMIT` num laço.
5. Reescreva `TABUADA` imprimindo cada resultado em sua linha, com
   `CR`.
