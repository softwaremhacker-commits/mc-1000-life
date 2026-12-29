# Referência de Palavras do MCS-FORTH

Glossário das palavras do MCS-FORTH das ROMs B e C do MC-1000,
chamado do BASIC com `LING FORTH`. Convenção de efeito na pilha:
`( antes -- depois )`, topo à direita.

Preparado por Marcelo Coelho Silva.

> Nota de estado: o conjunto abaixo é o núcleo clássico previsto para a
> implementação residente nas B/C. Conferir contra o relatório da
> implementação antes de tratar como definitivo; palavras de arquivo e
> de blocos de memória entram conforme o fechamento da rodada.

## Pilha

| Palavra | Efeito | Descrição |
|---|---|---|
| `DUP` | `( a -- a a )` | duplica o topo |
| `DROP` | `( a -- )` | descarta o topo |
| `SWAP` | `( a b -- b a )` | troca os dois do topo |
| `OVER` | `( a b -- a b a )` | copia o segundo para o topo |
| `ROT` | `( a b c -- b c a )` | gira três valores |
| `DEPTH` | `( -- n )` | quantidade de valores na pilha |
| `.S` | `( -- )` | mostra a pilha sem alterá-la |

## Aritmética e lógica (inteiros de 16 bits)

| Palavra | Efeito | Descrição |
|---|---|---|
| `+` `-` `*` `/` | `( a b -- r )` | soma, subtração, multiplicação, divisão inteira |
| `MOD` | `( a b -- r )` | resto da divisão |
| `/MOD` | `( a b -- resto quociente )` | resto e quociente |
| `NEGATE` | `( a -- -a )` | troca o sinal |
| `ABS` | `( a -- \|a\| )` | valor absoluto |
| `MAX` `MIN` | `( a b -- r )` | maior / menor |
| `1+` `1-` | `( a -- r )` | incrementa / decrementa |
| `AND` `OR` `XOR` | `( a b -- r )` | operações bit a bit |
| `INVERT` | `( a -- r )` | inverte os bits |
| `=` `<` `>` | `( a b -- flag )` | comparações, −1 verdadeiro, 0 falso |
| `0=` `0<` | `( a -- flag )` | zero? negativo? |

## Definição e dicionário

| Palavra | Descrição |
|---|---|
| `: NOME ... ;` | define a palavra NOME |
| `VARIABLE NOME` | cria variável de uma célula; NOME empilha o endereço |
| `CONSTANT NOME` | cria constante com o valor do topo |
| `CREATE NOME` | cria palavra que empilha o endereço da área seguinte |
| `WORDS` | lista as palavras do dicionário |
| `FORGET NOME` | apaga NOME e tudo o que foi definido depois |
| `( comentário )` | comentário até o `)` |

## Controle

| Palavra | Descrição |
|---|---|
| `IF ... ELSE ... THEN` | decisão pelo topo (consome a flag) |
| `BEGIN ... UNTIL` | repete até a flag ser verdadeira |
| `BEGIN ... WHILE ... REPEAT` | repete enquanto a flag for verdadeira |
| `DO ... LOOP` | laço contado: `( limite início -- )`, índice em `I` |
| `DO ... +LOOP` | laço com passo no topo |
| `I` `J` | índice do laço interno / externo |
| `EXIT` | sai da palavra corrente |
| `RECURSE` | chama a própria palavra em definição |

## Memória

| Palavra | Efeito | Descrição |
|---|---|---|
| `@` | `( end -- valor )` | lê célula de 16 bits |
| `!` | `( valor end -- )` | guarda célula |
| `C@` | `( end -- byte )` | lê byte |
| `C!` | `( byte end -- )` | guarda byte |
| `+!` | `( valor end -- )` | soma ao conteúdo da célula |
| `HERE` | `( -- end )` | próximo endereço livre do dicionário |
| `ALLOT` | `( n -- )` | reserva n bytes no dicionário |
| `,` | `( valor -- )` | compila célula no dicionário |

## Entrada e saída

| Palavra | Efeito | Descrição |
|---|---|---|
| `.` | `( n -- )` | imprime número com sinal e espaço |
| `U.` | `( u -- )` | imprime sem sinal |
| `CR` | `( -- )` | nova linha |
| `SPACE` / `SPACES` | `( -- )` / `( n -- )` | um / n espaços |
| `EMIT` | `( código -- )` | imprime caractere |
| `KEY` | `( -- código )` | espera tecla |
| `." texto"` | `( -- )` | imprime texto (em definição) |
| `TYPE` | `( end n -- )` | imprime n caracteres da memória |
| `HEX` / `DECIMAL` | `( -- )` | base de entrada/saída |

## Sistema

| Palavra | Descrição |
|---|---|
| `BASIC` | encerra o MCS-FORTH e reinicia no BASIC |
| `ABORT` | esvazia a pilha e volta ao prompt |
| `QUIT` | volta ao interpretador |
