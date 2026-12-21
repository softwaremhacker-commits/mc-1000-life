# O Microprocessador Z80 no MC-1000A — Volume 2: Software e Instruções

Preparado por Marcelo Coelho Silva

Este é o segundo volume da obra sobre o Z80 no CCE MC-1000 com a ROM
A. O **volume 1** descreveu o hardware e a arquitetura; este volume é
a referência de software: modos de endereçamento, flags, o conjunto
de instruções grupo a grupo — com tamanho em bytes e tempo em ciclos
T —, o mapa de opcodes, as armadilhas clássicas, as expressões
idiomáticas e as convenções de chamada usadas nesta máquina.

Não é um curso: quem está aprendendo tem *Programando em Assembly
Z80 no MC-1000A*, e quem está começando do zero tem *Primeiros
Passos em Linguagem de Máquina no MC-1000A*. Aqui, a organização é a
de consulta: cada grupo de instruções numa tabela, cada tabela com o
que o programador precisa decidir — sintaxe, bytes, tempo, flags
afetadas. Os exemplos são curtos, montados e conferidos byte a byte.
Convenções da coleção: caixa postal em 12032 (`$2F00`), rotina em
12288 (`$3000`), buffers em 12544 e 12800, proteção com
`CLEAR 256,12031`. Tudo roda só com a ROM A e a própria fita.

Nas tabelas, `r` é registrador de 8 bits (`B`, `C`, `D`, `E`, `H`,
`L`, `A`), `rr` é par de 16 bits (`BC`, `DE`, `HL`, `SP`), `n` é
valor imediato de 8 bits, `nn` é valor ou endereço de 16 bits, `d` é
deslocamento indexado com sinal, `e` é deslocamento relativo com
sinal, `cc` é condição. Tempos em T, com o relógio a cerca de
3,58 MHz (1 T ≈ 279 ns).

## Capítulo 1 — Modos de endereçamento

O modo de endereçamento diz onde o operando mora. O Z80 tem oito
formas que importam na prática:

| Modo | Exemplo | Onde o operando está |
|---|---|---|
| imediato | `LD A,42` | dentro da própria instrução |
| registrador | `LD B,A` | num registrador |
| indireto por registrador | `LD A,(HL)` | na memória, no endereço guardado no par |
| direto | `LD A,($2F00)` | na memória, no endereço escrito na instrução |
| indexado | `LD A,(IX+5)` | na memória, no endereço de IX mais deslocamento |
| relativo | `JR LACO` | destino a uma distância com sinal da instrução seguinte |
| pilha | `PUSH HL` | no topo da pilha, apontado por SP |
| implícito | `RET`, `DAA`, `EXX` | subentendido na instrução |

Observações que decidem código:

- Só `A` tem as formas diretas de byte (`LD A,(nn)` e `LD (nn),A`).
  Para outro registrador em endereço fixo, aponte `HL` para lá ou
  passe por `A`. Os pares têm direto de palavra: `LD HL,(nn)`,
  `LD (nn),HL` e as formas com `BC`, `DE`, `SP`, `IX`, `IY`.
- `(BC)` e `(DE)` só trocam byte com `A`. O ponteiro completo, que
  serve em quase toda instrução, é `(HL)`.
- O deslocamento indexado é um byte com sinal, de −128 a 127,
  somado ao índice sem mover o índice. É o modo das estruturas:
  registro de jogador com posição, energia e estado em
  deslocamentos fixos a partir de `IX`.
- O desvio relativo alcança de −128 a 127 bytes a partir da
  instrução seguinte. É o que torna código relocável: desvios
  internos relativos funcionam em qualquer endereço de carga.
- Palavras na memória e nas instruções vão com o byte menor
  primeiro (*little-endian*), sempre.

## Capítulo 2 — Flags e condições

O registrador `F` guarda o resultado do último teste. Seis flags têm
significado; os bits 3 e 5 são cópias internas sem uso programável
confiável.

| Flag | Bit | Significado |
|---|---:|---|
| `S` | 7 | sinal: o resultado tem o bit 7 ligado |
| `Z` | 6 | zero: o resultado foi zero |
| `H` | 4 | vai-um de nibble (meio-carry), para o `DAA` |
| `P/V` | 2 | paridade em operações lógicas; estouro com sinal em aritmética |
| `N` | 1 | a última operação foi subtração (para o `DAA`) |
| `C` | 0 | carry: vai-um ou empréstimo para fora do byte |

As condições dos desvios e chamadas condicionais:

| Condição | Testa | Leitura após `CP n` |
|---|---|---|
| `NZ` | Z desligada | A ≠ n |
| `Z` | Z ligada | A = n |
| `NC` | C desligado | A ≥ n (sem sinal) |
| `C` | C ligado | A < n (sem sinal) |
| `PO` | P/V desligada | paridade ímpar, ou sem estouro |
| `PE` | P/V ligada | paridade par, ou estouro |
| `P` | S desligada | resultado positivo (bit 7 desligado) |
| `M` | S ligada | resultado negativo (bit 7 ligado) |

Nos desvios relativos (`JR cc`) só cabem `NZ`, `Z`, `NC` e `C`. As
oito condições cabem em `JP cc`, `CALL cc` e `RET cc`.

Três regras de bolso governam metade do código:

- `LD` **não** mexe em flag nenhuma. Carregar não testa.
- `INC` e `DEC` de 8 bits mexem em tudo **menos** no carry — é o que
  permite contar voltas no meio de uma soma com vai-um. `INC`/`DEC`
  de par de 16 bits não mexem em flag nenhuma.
- `DJNZ` não mexe em flag nenhuma: olha para `B`, não para `F`.

Para testar sem alterar: `OR A` liga `Z` se A é zero e limpa o
carry; `CP n` subtrai `n` de A só para as flags. Comparação com
sinal pede cuidado com o estouro: o sinal do resultado de `CP` só
decide ordem com sinal quando não houve estouro (`P/V` desligada) —
na prática desta máquina, quase toda comparação é sem sinal, de
coordenadas, contadores e códigos.

## Capítulo 3 — Carga e troca

| Instrução | Bytes | T | Flags |
|---|---:|---:|---|
| `LD r,r` | 1 | 4 | — |
| `LD r,n` | 2 | 7 | — |
| `LD r,(HL)` / `LD (HL),r` | 1 | 7 | — |
| `LD (HL),n` | 2 | 10 | — |
| `LD A,(BC)` / `LD A,(DE)` / `LD (BC),A` / `LD (DE),A` | 1 | 7 | — |
| `LD A,(nn)` / `LD (nn),A` | 3 | 13 | — |
| `LD rr,nn` | 3 | 10 | — |
| `LD HL,(nn)` / `LD (nn),HL` | 3 | 16 | — |
| `LD rr,(nn)` / `LD (nn),rr` (BC, DE, SP) | 4 | 20 | — |
| `LD SP,HL` | 1 | 6 | — |
| `LD IX,nn` / `LD IY,nn` | 4 | 14 | — |
| `LD IX,(nn)` / `LD (nn),IX` (e IY) | 4 | 20 | — |
| `LD r,(IX+d)` / `LD (IX+d),r` | 3 | 19 | — |
| `LD (IX+d),n` | 4 | 19 | — |
| `PUSH rr` | 1 | 11 | — |
| `POP rr` | 1 | 10 | — |
| `PUSH IX` / `POP IX` (e IY) | 2 | 15/14 | — |
| `EX DE,HL` | 1 | 4 | — |
| `EX AF,AF'` | 1 | 4 | — |
| `EXX` | 1 | 4 | — |
| `EX (SP),HL` | 1 | 19 | — |
| `EX (SP),IX` (e IY) | 2 | 23 | — |

`LD` copia sem destruir a origem. Não existe `LD` de memória para
memória (fora as instruções de bloco), nem `LD` de par para par fora
`LD SP,HL` e as trocas: copiar `HL` para `DE` é `LD D,H` / `LD E,L`,
ou `PUSH HL` / `POP DE`, conforme o que estiver livre.

## Capítulo 4 — Aritmética

### 4.1 Oito bits

| Instrução | Bytes | T | Flags |
|---|---:|---:|---|
| `ADD A,r` / `ADC A,r` / `SUB r` / `SBC A,r` / `CP r` | 1 | 4 | todas |
| `ADD A,n` e congêneres imediatas | 2 | 7 | todas |
| `ADD A,(HL)` e congêneres | 1 | 7 | todas |
| `ADD A,(IX+d)` e congêneres | 3 | 19 | todas |
| `INC r` / `DEC r` | 1 | 4 | todas menos C |
| `INC (HL)` / `DEC (HL)` | 1 | 11 | todas menos C |
| `INC (IX+d)` / `DEC (IX+d)` | 3 | 23 | todas menos C |
| `DAA` | 1 | 4 | S, Z, H, P/V, C |
| `NEG` | 2 | 8 | todas |
| `CPL` | 1 | 4 | H, N |

`ADD` soma; `ADC` soma incluindo o carry — a peça que encadeia
bytes numa soma larga. `SUB` subtrai de A; `SBC` subtrai incluindo
o empréstimo. Antes do primeiro `ADC` ou `SBC` de uma conta larga,
limpe o carry (`OR A`). `CP` é subtração só para as flags: depois
de `CP n`, carry ligado significa A < n, Z ligada significa A = n.

`DAA` reajusta A para BCD válido depois de soma ou subtração de
bytes BCD, usando as flags `H` e `N` deixadas pela operação. Só faz
sentido imediatamente depois da conta BCD — `DAA` sobre valor
qualquer produz lixo educado. `NEG` troca o sinal de A em
complemento de dois; `CPL` só inverte os bits, sem o +1.

### 4.2 Dezesseis bits

| Instrução | Bytes | T | Flags |
|---|---:|---:|---|
| `ADD HL,rr` | 1 | 11 | H, N, C |
| `ADC HL,rr` / `SBC HL,rr` | 2 | 15 | todas |
| `ADD IX,rr` / `ADD IY,rr` | 2 | 15 | H, N, C |
| `INC rr` / `DEC rr` | 1 | 6 | — |
| `INC IX` / `DEC IX` (e IY) | 2 | 10 | — |

A armadilha conhecida: `ADD HL,rr` **não** atualiza `Z`. Para testar
se HL zerou depois de uma soma, examine as metades: `LD A,H` /
`OR L`. Já `ADC HL,rr` e `SBC HL,rr` atualizam todas as flags,
inclusive `Z` — subtrair 16 bits é `OR A` seguido de `SBC HL,DE`, e
o `Z` resultante diz se os valores eram iguais.

Dobrar é somar consigo mesmo: `ADD HL,HL`. Multiplicar por potência
de dois é dobrar repetido; multiplicar por 10 é `x8 + x2`, três
dobras e uma soma com cópia guardada.

## Capítulo 5 — Lógica, deslocamentos e bits

| Instrução | Bytes | T | Flags |
|---|---:|---:|---|
| `AND r` / `OR r` / `XOR r` | 1 | 4 | S, Z, H, P/V, N, C |
| `AND n` / `OR n` / `XOR n` | 2 | 7 | idem |
| `AND (HL)` e congêneres | 1 | 7 | idem |
| `SCF` / `CCF` | 1 | 4 | H, N, C |
| `RLCA` / `RRCA` / `RLA` / `RRA` | 1 | 4 | H, N, C |
| `RLC r` / `RRC r` / `RL r` / `RR r` | 2 | 8 | todas |
| `SLA r` / `SRA r` / `SRL r` | 2 | 8 | todas |
| deslocamentos sobre `(HL)` | 2 | 15 | todas |
| deslocamentos sobre `(IX+d)` | 4 | 23 | todas |
| `BIT n,r` | 2 | 8 | S, Z, H, P/V, N |
| `BIT n,(HL)` | 2 | 12 | idem |
| `BIT n,(IX+d)` | 4 | 20 | idem |
| `RES n,r` / `SET n,r` | 2 | 8 | — |
| `RES n,(HL)` / `SET n,(HL)` | 2 | 15 | — |
| `RES n,(IX+d)` / `SET n,(IX+d)` | 4 | 23 | — |

`AND` com máscara isola bits; `OR` liga; `XOR` inverte — e `XOR A`
zera A, a forma curta consagrada. Operações lógicas limpam `N` e
`C`; `AND` liga `H`, `OR` e `XOR` limpam `H`. A flag `P/V` nelas é
paridade: ligada quando o número de bits ligados do resultado é par.

Deslocar para a esquerda dobra; para a direita, divide por dois. As
variantes: `SLA` entra zero pela direita; `SRL` entra zero pela
esquerda (divisão sem sinal); `SRA` repete o bit de sinal (divisão
com sinal); `RL`/`RR` rodam através do carry — a forma de deslocar
números largos byte a byte; `RLC`/`RRC` rodam o byte em si, com o
bit que sai entrando do outro lado e também no carry. As formas de
um byte sobre A (`RLCA`, `RRCA`, `RLA`, `RRA`) são mais curtas e
rápidas, mas só mexem em H, N e C — não servem para testar zero do
resultado.

`BIT n,x` testa o bit n e põe o resultado em `Z` (ligada = bit
zerado), sem alterar o valor. `RES` desliga o bit, `SET` liga, sem
mexer em flag nenhuma. São as instruções de mexer num bit só de um
byte de estado — sombra de porta, por exemplo — sem perturbar os
vizinhos.

## Capítulo 6 — Desvios, chamadas e pilha

| Instrução | Bytes | T | Observação |
|---|---:|---:|---|
| `JP nn` | 3 | 10 | desvio absoluto |
| `JP cc,nn` | 3 | 10 | oito condições |
| `JR e` | 2 | 12 | relativo, −128 a 127 |
| `JR cc,e` | 2 | 12/7 | só NZ, Z, NC, C; 7 se não desvia |
| `DJNZ e` | 2 | 13/8 | B diminui; desvia se B ≠ 0 |
| `JP (HL)` | 1 | 4 | desvia para o endereço em HL |
| `JP (IX)` / `JP (IY)` | 2 | 8 | idem, pelo índice |
| `CALL nn` | 3 | 17 | empilha o retorno e desvia |
| `CALL cc,nn` | 3 | 17/10 | 10 se não chama |
| `RET` | 1 | 10 | volta ao endereço empilhado |
| `RET cc` | 1 | 11/5 | 5 se não volta |
| `RST n` | 1 | 11 | chama vetor da página zero |

`JR` é o desvio do código relocável e do laço curto; `JP` é o do
salto longo e das oito condições. `JP (HL)` é a base da decisão por
tabela: montar o endereço do destino em HL, lido de uma tabela de
palavras, e saltar — com conferência de faixa antes, porque índice
fora da tabela salta para o lixo.

A pilha guarda retornos e valores, crescendo para baixo. `PUSH` e
`POP` andam em pares e na ordem inversa: o último empilhado é o
primeiro recuperado. Desequilibrar a pilha — `PUSH` sem `POP` no
caminho tomado — faz o `RET` saltar para o valor guardado como se
fosse endereço de retorno: o sintoma clássico de travamento "sem
motivo". Nesta máquina, os vetores `RST` têm dono (interrupção em
`$0038`, ponto de parada do monitor em `$0030`); código de usuário
não usa `RST` por conta própria.

## Capítulo 7 — Instruções de bloco

As instruções de bloco repetem uma operação elementar até o contador
`BC` zerar, avançando os ponteiros sozinhas:

| Instrução | Bytes | T | Efeito |
|---|---:|---:|---|
| `LDI` / `LDD` | 2 | 16 | copia um byte de (HL) para (DE), avança/recua, BC−1 |
| `LDIR` / `LDDR` | 2 | 21/16 por byte | repete até BC zerar |
| `CPI` / `CPD` | 2 | 16 | compara A com (HL), avança/recua, BC−1 |
| `CPIR` / `CPDR` | 2 | 21/16 por byte | repete até achar ou BC zerar |

`LDIR` copia para a frente; `LDDR`, para trás — a escolha decide a
cópia com sobreposição: bloco que anda para endereço maior copia de
trás para a frente (`LDDR`, começando dos fins), senão borra a
origem antes de lê-la. `CPIR` procura um byte: para quando acha
(`Z` ligada) ou quando `BC` zera; a posição achada é o comprimento
inicial menos o `BC` restante menos um.

A armadilha de bloco: `BC` começando em zero não significa "nada a
fazer" — significa 65536 voltas. Quem chama confere a quantidade
antes, ou aceita a volta completa de propósito. As flags de bloco:
`H` e `N` limpas; `P/V` ligada enquanto `BC` não zerou; em `CPI` e
família, `S`, `Z` e `H` refletem a comparação.

## Capítulo 8 — Entrada, saída e controle

| Instrução | Bytes | T | Observação |
|---|---:|---:|---|
| `IN A,(n)` | 2 | 11 | lê a porta n para A |
| `OUT (n),A` | 2 | 11 | escreve A na porta n |
| `IN r,(C)` | 2 | 12 | lê a porta endereçada por BC |
| `OUT (C),r` | 2 | 12 | escreve na porta endereçada por BC |
| `NOP` | 1 | 4 | nada, por 4 T |
| `DI` / `EI` | 1 | 4 | desliga/liga interrupções mascaráveis |
| `HALT` | 1 | 4 | espera a próxima interrupção |
| `IM 0` / `IM 1` / `IM 2` | 2 | 8 | modo de interrupção |
| `RETI` | 2 | 14 | volta de interrupção |
| `RETN` | 2 | 14 | volta de NMI |

Nas formas `IN A,(n)` e `OUT (n),A`, o byte alto do endereço da
porta é o conteúdo de A — detalhe que a decodificação parcial das
portas desta máquina torna irrelevante no uso normal, mas que explica
por que a forma com `(C)`, que põe o endereço inteiro em `BC`, é a
geral. As portas desta máquina estão no volume 1: AY em `$20`/`$40`/
`$60`, vídeo em `$80`, impressora em `$04`/`$05`.

`EI` tem um adiamento de uma instrução: a interrupção só é aceita
depois da instrução seguinte ao `EI`. É o que torna segura a
sequência `EI` / `RETI` e a troca de pilha com interrupções ligadas.
`HALT` com interrupções desligadas espera para sempre — salvo NMI,
que nesta máquina não faz parte do uso documentado.

## Capítulo 9 — O mapa de opcodes

O primeiro byte da instrução, o **opcode**, segue um desenho regular
que vale conhecer, porque explica a família inteira de uma vez.
Dividindo o byte em três campos — dois bits altos, três do meio,
três baixos —, os padrões aparecem:

| Faixa | Família |
|---|---|
| `$40`–`$7F` | `LD r,r` (com `$76` sendo `HALT`, a exceção famosa) |
| `$80`–`$BF` | aritmética e lógica sobre A: operação nos bits 5–3, origem nos bits 2–0 |
| `$00`–`$3F` | cargas imediatas, incrementos, desvios relativos, operações sobre A de um byte |
| `$C0`–`$FF` | retornos, chamadas e saltos condicionais, pilha, imediatas de aritmética, `RST` |

Dentro de `LD r,r`, os bits 5–3 são o destino e os bits 2–0, a
origem, com a numeração `B=0, C=1, D=2, E=3, H=4, L=5, (HL)=6, A=7`.
Assim, `LD A,B` é `01 111 000` = `$78`, e `LD (HL),A` é
`01 110 111` = `$77`. Na faixa aritmética, os bits 5–3 escolhem a
operação (`ADD=0, ADC=1, SUB=2, SBC=3, AND=4, XOR=5, OR=6, CP=7`) e
os bits 2–0, a origem na mesma numeração: `CP (HL)` é
`10 111 110` = `$BE`. Quem entende o padrão lê byte de instrução sem
tabela — a habilidade de bancada de desmontar à mão o que o monitor
`DEBUG` mostra.

Quatro **prefixos** abrem famílias:

| Prefixo | Família |
|---|---|
| `$CB` | deslocamentos, rotações e bits (`BIT`, `RES`, `SET`) |
| `$DD` | instruções com `IX` no lugar de `HL` |
| `$FD` | instruções com `IY` no lugar de `HL` |
| `$ED` | aritmética de 16 bits com carry, bloco, E/S por `(C)`, `IM`, `RETI`, `NEG` |

`$DD` e `$FD` seguidos de `$CB` formam as instruções de bit sobre
`(IX+d)` e `(IY+d)`, com o deslocamento antes do opcode final — a
ordem dos bytes é prefixo, `$CB`, deslocamento, opcode.

Existem ainda instruções não documentadas pelo fabricante — metades
dos registradores índice (`IXH`, `IXL`, `IYH`, `IYL`), um
deslocamento que entra 1 (`SLL`) e outras. Elas existem no silício,
mas não fazem parte do uso desta coleção: código que depende delas
é código que uma revisão do chip ou um emulador pode não acompanhar.
A regra da casa é programar no conjunto documentado.

## Capítulo 10 — Tempos essenciais

A tabela de bolso, com os tempos que decidem laço:

| Instrução | T | Instrução | T |
|---|---:|---|---:|
| `NOP` | 4 | `LD A,(HL)` | 7 |
| `LD r,r` | 4 | `LD (HL),A` | 7 |
| `LD r,n` | 7 | `LD A,(nn)` | 13 |
| `INC r` / `DEC r` | 4 | `LD HL,nn` | 10 |
| `ADD A,r` | 4 | `ADD HL,HL` | 11 |
| `ADD A,(HL)` | 7 | `INC HL` | 6 |
| `CP n` | 7 | `PUSH rr` / `POP rr` | 11/10 |
| `JR e` | 12 | `CALL nn` | 17 |
| `JR cc,e` | 12/7 | `RET` | 10 |
| `DJNZ e` | 13/8 | `LDIR` | 21/16 por byte |
| `IN A,(n)` / `OUT (n),A` | 11 | `HALT` | 4 até a interrupção |

Contar o corpo do laço e multiplicar pelas voltas dá o tempo. Um
laço de preenchimento ingênuo, com endereço e limite conferidos a
cada volta, custa umas 40 T por byte; o mesmo laço com contador em
`B`, ponteiro em `HL` e `DJNZ` custa umas 17 T. A diferença entre
programa que responde e programa que arrasta mora nesses fatores,
não em microajustes de uma instrução.

## Capítulo 11 — Armadilhas clássicas

1. **`LD` não testa.** `LD A,0` seguido de `JR Z` desvia conforme a
   flag deixada pela operação anterior, qualquer que ela seja. Para
   testar, `OR A` ou `CP 0` antes do desvio.
2. **`ADD HL,rr` não atualiza `Z`.** Teste `H` e `L` com `OR`, ou
   use `ADC`/`SBC HL,rr` quando o zero importa.
3. **Contador em zero gira a volta completa.** `DJNZ` com `B=0` roda
   256 vezes; `LDIR` com `BC=0`, 65536. Confira a quantidade antes,
   ou trate zero como caso declarado.
4. **`INC`/`DEC` de par não mexem em flags.** Laço contado de 16 bits
   testa `B` e `C` com `LD A,B` / `OR C` depois do `DEC BC`.
5. **Carry esquecido.** Soma e subtração largas começam limpando o
   carry; `ADC` e `SBC` incluem o que estiver lá, inclusive lixo de
   uma comparação anterior.
6. **`DAA` fora de hora.** Só depois de soma ou subtração BCD. Sobre
   valor qualquer, o ajuste não significa nada.
7. **Comparação com sinal pelo sinal só.** `CP` com estouro inverte a
   leitura do sinal. Coordenadas e contadores são sem sinal: use
   `C`/`NC`.
8. **Desvio relativo fora de alcance.** `JR` alcança −128 a 127
   bytes. Montador avisa; montagem à mão, confira a distância — ou
   use `JP`, que alcança tudo e custa um byte a mais.
9. **Pilha desequilibrada.** `PUSH` sem `POP` em algum caminho faz o
   `RET` saltar para o valor guardado. Confira todos os caminhos,
   inclusive os de erro e os condicionais.
10. **`EXX` dentro de `EXX`.** A bancada alternativa é uma só:
    rotina que troca dentro de outra que trocou desfaz a guarda da
    primeira.
11. **Cópia com sobreposição na direção errada.** Bloco que anda
    para cima copia de trás para a frente (`LDDR`); para baixo, da
    frente para trás (`LDIR`).
12. **Sequência no AY sem `DI`.** A interrupção de música troca o
    registrador selecionado no meio da sequência, e a gravação cai
    no lugar errado.
13. **Janela de vídeo esquecida aberta ou fechada.** Escrever na
    memória de vídeo sem abrir a janela escreve no vazio; não
    restaurar a sombra dessincroniza o BASIC.
14. **Canal de som aberto ao sair.** Nota direta não tem duração:
    volume zero em todos os caminhos de saída.
15. **`HALT` com interrupções desligadas.** Espera para sempre.
    `DI` longo e `HALT` não combinam.

## Capítulo 12 — Expressões idiomáticas

Formas curtas que o programador de Z80 reconhece de relance:

```asm
        ORG $3000
; Zerar A e testar zero sao a mesma instrucao:
        XOR A           ; A = 0, carry limpo, Z ligada
; Testar se HL e zero:
        LD A,H
        OR L            ; Z ligada se HL = 0
; Dobrar HL e multiplicar por 10:
        ADD HL,HL       ; x2
        LD D,H
        LD E,L          ; copia o dobro
        ADD HL,HL       ; x4
        ADD HL,HL       ; x8
        ADD HL,DE       ; x10
; Trocar os nibbles de A (quatro rotacoes):
        RLCA
        RLCA
        RLCA
        RLCA
        RET
```

Outras de uso diário, em palavras:

- **Valor absoluto de byte com sinal**: `OR A` / `JP P,PRONTO` /
  `NEG` / `PRONTO:`.
- **Limitar a um teto**: `CP teto+1` / `JR C,PRONTO` /
  `LD A,teto` / `PRONTO:`.
- **Laço de 16 bits**: contador em `BC`, corpo, `DEC BC`,
  `LD A,B`, `OR C`, `JR NZ,LACO`.
- **Somar uma constante a HL**: `LD DE,constante` / `ADD HL,DE` —
  ou, para constante pequena, `INC HL` repetido, se forem poucos.
- **Guardar a bancada ao redor de uma chamada**: `PUSH` do que
  importa antes, `POP` na ordem inversa depois — ou `EXX`, se a
  rotina chamada não usa a bancada alternativa.
- **Retorno condicional como saída antecipada**: `RET Z`, `RET C`
  no ponto do teste, em vez de desvio para um `RET` no fim.

## Capítulo 13 — Convenções de chamada nesta máquina

A coleção inteira usa o mesmo contrato, e ele é a convenção
recomendada para código próprio:

- **Caixa postal em 12032** (`$2F00`): parâmetros de entrada e
  resultados, declarados por rotina; palavras com o byte menor
  primeiro; erro volta como byte de estado, não como travamento.
- **Rotina em 12288** (`$3000`), buffers em 12544 e 12800, proteção
  com `CLEAR 256,12031` antes de carregar.
- **Registradores destruídos declarados.** Depois de um `CALL`, não
  confie em registrador nenhum; confie na caixa postal. Quem chama
  de outra rotina e precisa preservar valores empilha antes.
- **Serviços da ROM pela tabela de saltos** em `$C000` — `$C006`
  KEY, `$C009` KEY?, `$C00C` PUTCHAR, `$C012` CAS_SAVE, `$C015`
  CAS_DATA, `$C018` PRINT_STR, `$C021` HOME, `$C027` KEY_SCAN,
  `$C048` DELAY, `$C060` BEEP — nunca pelo destino interno, que pode
  mudar de edição para edição da ROM.
- **`USR` pelo vetor em 771**, com o argumento e o resultado no
  acumulador float em `$03BF`–`$03C2`, para a função de um número
  que entra e um que sai.
- **Relocação declarada**: rotina só com desvios internos relativos
  é relocável; rotina com estado e tabelas próprias declara endereço
  fixo. Endereço fixo declarado é melhor que relocação presumida.
- **Sombras respeitadas**: porta de vídeo pela sombra em `$00F5`,
  mixer do AY pela sombra em `$0150`, sequências no AY entre `DI` e
  `EI`, canal fechado ao sair.

Quem segue o contrato escreve rotina que qualquer programa da
coleção chama sem adaptação — e que o leitor reconhece de relance,
que é metade do valor de uma convenção.

## Capítulo 14 — Instruções em uso: quatro estudos

Referência se fixa em uso. Quatro rotinas curtas, cada uma exercitando
um grupo de instruções, com a interface da coleção.

### 14.1 Contar os bits ligados de um byte

Deslocar o byte para a direita oito vezes, somando o carry que sai a
cada deslocamento. Entrada em 12032, contagem em 12033.

```asm
        ORG $3000
        LD A,($2F00)
        LD B,8
        LD C,0          ; contagem
LACO:   SRL A           ; bit baixo sai pelo carry
        JR NC,PROXIMO
        INC C
PROXIMO:
        DJNZ LACO
        LD A,C
        LD ($2F01),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR V=0 TO 255 STEP 51
110 POKE 12032,V:CALL 12288
120 PRINT V;" TEM ";PEEK(12033);" BITS LIGADOS"
130 NEXT
900 DATA 58,0,47,6,8,14,0,203,63,48,1,12
910 DATA 16,249,121,50,1,47,201,-1
```

### 14.2 Somar uma tabela de palavras com IX

O endereçamento indexado percorrendo registros de dois bytes: a
tabela fica no buffer, a quantidade em 12032, a soma de dois bytes
em 12033.

```asm
        ORG $3000
        LD IX,$3100
        LD HL,0         ; soma
        LD A,($2F00)
        OR A
        JR Z,FIM
        LD B,A
LACO:   LD E,(IX+0)
        LD D,(IX+1)
        ADD HL,DE
        INC IX
        INC IX
        DJNZ LACO
FIM:    LD ($2F01),HL
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 4:READ V
110 POKE 12544+2*I,V-256*INT(V/256):POKE 12545+2*I,INT(V/256)
120 NEXT
130 POKE 12032,5:CALL 12288
140 PRINT "SOMA=";PEEK(12033)+256*PEEK(12034)
150 DATA 1000,2000,3000,4000,5000
900 DATA 221,33,0,49,33,0,0,58,0,47,183,40
910 DATA 14,71,221,94,0,221,86,1,25,221,35,221
920 DATA 35,16,243,34,1,47,201,-1
```

### 14.3 Decisão por tabela com JP (HL)

Quatro ações escolhidas por um código de 0 a 3 na caixa postal, cada
uma gravando uma letra diferente em 12033. A conferência de faixa
vem antes do salto — índice fora da tabela é erro declarado, não
salto para o lixo.

```asm
        ORG $3000
        LD A,($2F00)
        CP 4
        JR NC,ERRO
        ADD A,A         ; cada endereco tem 2 bytes
        LD E,A
        LD D,0
        LD HL,TABELA
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        EX DE,HL
        JP (HL)
ERRO:   LD A,'?'
        JR GRAVA
ACAO0:  LD A,'A'
        JR GRAVA
ACAO1:  LD A,'B'
        JR GRAVA
ACAO2:  LD A,'C'
        JR GRAVA
ACAO3:  LD A,'D'
GRAVA:  LD ($2F01),A
        RET
TABELA: DW ACAO0,ACAO1,ACAO2,ACAO3
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 5
110 POKE 12032,I:CALL 12288
120 PRINT I;" -> ";CHR$(PEEK(12033))
130 NEXT
900 DATA 58,0,47,254,4,48,13,135,95,22,0,33
910 DATA 42,48,25,94,35,86,235,233,62,63,24,14
920 DATA 62,65,24,10,62,66,24,6,62,67,24,2
930 DATA 62,68,50,1,47,201,24,48,28,48,32,48
940 DATA 36,48,-1
```

Esta rotina não é relocável — a tabela guarda endereços absolutos —,
e declara endereço fixo, como manda a convenção. É o preço da
decisão por tabela, pago conscientemente.

### 14.4 Procurar com CPIR

O bloco de procura fazendo o trabalho: texto no buffer, quantidade
em 12032 (palavra), byte procurado em 12034, posição em 12035
(palavra) ou 65535 se não achou.

```asm
        ORG $3000
        LD BC,($2F00)   ; quantidade
        LD A,B
        OR C
        JR Z,NAOACHOU
        LD HL,$3100
        LD A,($2F02)    ; byte procurado
        CPIR            ; procura; Z ligada se achou
        JR NZ,NAOACHOU
        LD HL,($2F00)   ; posicao = quantidade - BC - 1
        OR A
        SBC HL,BC
        DEC HL
        LD ($2F03),HL
        RET
NAOACHOU:
        LD HL,65535
        LD ($2F03),HL
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="O FAROL DO PORTO"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,LEN(A$):POKE 12033,0
130 POKE 12034,ASC("P"):CALL 12288
140 PRINT "P NA POSICAO ";PEEK(12035)+256*PEEK(12036)
900 DATA 237,75,0,47,120,177,40,21,33,0,49,58
910 DATA 2,47,237,177,32,11,42,0,47,183,237,66
920 DATA 43,34,3,47,201,33,255,255,34,3,47,201
930 DATA -1
```

## Apêndice A — Flags por grupo, em resumo

| Grupo | S | Z | H | P/V | N | C |
|---|---|---|---|---|---|---|
| carga, troca, pilha | — | — | — | — | — | — |
| aritmética 8 bits | sim | sim | sim | estouro | sim | sim |
| lógica | sim | sim | sim | paridade | 0 | 0 |
| `INC`/`DEC` 8 bits | sim | sim | sim | estouro | sim | — |
| `ADD HL,rr` | — | — | sim | — | 0 | sim |
| `ADC`/`SBC HL,rr` | sim | sim | sim | estouro | sim | sim |
| deslocamentos | sim | sim | 0 | paridade | 0 | sim |
| `BIT` | sim | sim | 1 | = Z | 0 | — |
| `RES`/`SET` | — | — | — | — | — | — |
| bloco (`LDI` etc.) | — | — | 0 | BC≠0 | 0 | — |
| `IN r,(C)` | sim | sim | 0 | paridade | 0 | — |

## Apêndice B — Glossário de software

- **Carry** — flag do vai-um ou empréstimo; a ponte entre os bytes
  de uma conta larga.
- **Complemento de dois** — representação de negativos: inverter os
  bits e somar 1.
- **Deslocamento** — mover os bits de um valor; para a esquerda
  dobra, para a direita divide por dois.
- **Endereçamento** — o modo de indicar onde o operando mora.
- **Flag** — sinal de um bit no registrador `F` contando como foi a
  última operação.
- **Idiomática** — forma curta e consagrada de escrever uma operação
  comum.
- **Little-endian** — ordem de guardar palavras com o byte menor
  primeiro.
- **Máscara** — valor usado com `AND`/`OR`/`XOR` para isolar, ligar
  ou inverter bits escolhidos.
- **Opcode** — o byte (ou bytes) que codifica uma instrução.
- **Prefixo** — byte que anuncia uma família de instruções:
  `$CB`, `$DD`, `$ED`, `$FD`.
- **Relocável** — código que funciona em qualquer endereço de carga,
  por só usar desvios internos relativos.
- **T** — um ciclo de relógio; a unidade de tempo das instruções.
