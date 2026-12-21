# Primeiros Passos em Linguagem de Máquina no MC-1000A

Preparado por Marcelo Coelho Silva

Este livro é para quem nunca escreveu uma instrução de linguagem de
máquina — e talvez tenha digitado só alguns `PRINT` em BASIC. Não é
preciso saber hexadecimal, nem eletrônica, nem matemática além de
somar e contar. Cada lição apresenta **uma** ideia nova, mostra um
programa pequeno que funciona, e pede que você preveja o resultado
antes de rodar. Se a previsão falhar, ótimo: é aí que o aprendizado
acontece.

O computador é o CCE MC-1000 com a ROM A, a edição do sistema
identificada pela letra A no nome MC-1000A. Tudo o que você digitar
aqui roda só com essa ROM e com a sua própria fita, sem nenhum bloco
extra carregado antes. Os comandos novos da ROM A que aparecem —
`GR6`, `COLOR2`, `CIRCLE`, `BEEP` e `NOBEEP` — são declarados em cada
listagem que os usa.

## Como usar este livro

- **Digite tudo.** Ler sem digitar não fixa nada nesta matéria. Os
  programas são curtos de propósito.
- **Preveja antes de rodar.** Antes de apertar RETURN no `RUN`, diga
  em voz alta o que vai acontecer. Depois confira.
- **Um caderno ao lado.** Anote o que cada número fez. Nas primeiras
  lições, o caderno vale mais que a memória.
- **Salve antes de experimentar.** Linguagem de máquina não tem rede
  de proteção: um número trocado pode travar a máquina, e o programa
  BASIC que estava na memória se perde. Salve em fita (ou anote a
  listagem) antes de mudar qualquer byte por curiosidade. Travar não
  estraga o computador: desliga, liga, e ele volta como novo. Só se
  perde o que não foi salvo.

Duas palavras vão acompanhar você o livro inteiro:

- **Byte** — um número guardado numa posição de memória. Vale de 0 a
  255. Nem mais, nem menos: é o tamanho da "gaveta".
- **Endereço** — o número da gaveta. A memória é uma rua comprida de
  gavetas numeradas: endereço 0, endereço 1, endereço 2, e assim por
  diante. Nesta máquina, a memória de trabalho (a RAM) vai do
  endereço 0 ao 16383.

E um acordo que vale para todas as lições: a nossa **caixa postal**
fica no endereço **12032**, e a nossa **rotina** (o pedacinho de
linguagem de máquina) mora no endereço **12288**. O BASIC deixa
recados na caixa postal, chama a rotina, e depois lê a resposta na
mesma caixa. Simples assim, do começo ao fim.

As listagens em assembly (a escrita legível da linguagem de máquina)
foram montadas e conferidas byte a byte, e os números que aparecem
nas linhas `DATA` dos programas BASIC são exatamente os bytes
montados. Você não precisa de montador nenhum: basta digitar os
números.

## Lição 1 — O que é linguagem de máquina?

Quando você escreve `PRINT 2+3` em BASIC, acontece uma tradução:
o interpretador BASIC lê o seu texto, entende o pedido e manda o
processador — o chip Z80, o cérebro da máquina — fazer a conta.
O BASIC é um intérprete paciente entre você e o processador.

**Linguagem de máquina** é falar com o processador sem intérprete.
Cada ordem é um número (ou alguns números) guardado na memória, e o
processador executa as ordens na sequência em que elas aparecem.
Uma ordem faz uma coisa bem pequena: "guarde 42 no registrador A",
"some 3", "volte para quem chamou". Um programa é uma fila dessas
ordens pequenas, na ordem exata.

Por que alguém faria isso, se o BASIC é tão mais confortável? Por
três motivos:

1. **Velocidade.** Sem intérprete no meio, um laço em linguagem de
   máquina roda dezenas de vezes mais rápido. Jogos e desenhos
   sentem a diferença.
2. **Acesso direto.** A tela, o som e o teclado podem ser comandados
   byte a byte, sem passar pelos comandos do BASIC.
3. **Entendimento.** Depois de escrever algumas rotinas, o BASIC
   deixa de ser mágica: você sabe o que acontece por baixo.

E o preço: o processador obedece qualquer número, certo ou errado.
Ele não pergunta "tem certeza?". Por isso começamos devagar, com
rotinas de um, três, cinco bytes, sempre sabendo o que cada número
faz antes de executá-lo.

**Experimente.** Ligue a máquina e digite:

```basic
PRINT 2+3
```

O 5 que aparece foi calculado pelo processador, a pedido do
interpretador. Nas próximas lições, quem pede é você.

## Lição 2 — Olhar a memória com PEEK

O comando `PEEK(endereco)` lê o byte guardado num endereço e mostra
o valor. Ler é sempre seguro: olhar não muda nada.

Digite, um de cada vez:

```basic
PRINT PEEK(244)
PRINT PEEK(283)
PRINT PEEK(285)
```

O endereço 244 guarda o estado do bip de tecla: 1 significa bip
ligado. (Os comandos novos da ROM A `NOBEEP` e `BEEP` desligam e
religam esse bip; experimente `NOBEEP:PRINT PEEK(244)` e depois
`BEEP:PRINT PEEK(244)`.)

O endereço 283 guarda o código da última tecla detectada, e o 285
vale diferente de zero enquanto uma tecla estiver apertada. São os
dois endereços da leitura instantânea de teclado nesta máquina.
Este programinha mostra isso funcionando:

```basic
10 PRINT "APERTE TECLAS. Q SAI."
20 IF PEEK(285)=0 THEN 20
30 C=PEEK(283)
40 PRINT "TECLA ";C;" ";CHR$(C)
50 IF C=81 THEN END
60 IF PEEK(285)<>0 THEN 60
70 GOTO 20
```

A linha 20 espera uma tecla ser apertada. A 30 lê o código. A 60
espera a tecla ser solta, para a mesma tecla não contar duas vezes.
Aperte A: aparece `TECLA 65 A`. O 65 é o código da letra A — cada
caractere tem um número, e é esse número que viaja pela memória.

**Experimente.**

1. Aperte as teclas de 0 a 9 e anote os códigos. Depois as vogais.
   Você percebe um padrão? (Os códigos das letras seguem a ordem do
   alfabeto, e os dos algarismos também.)
2. Tire a linha 60 do programa e rode. O que acontece quando você
   segura uma tecla? Por quê?

## Lição 3 — Escrever na memória com POKE

O `POKE endereco,valor` grava um byte num endereço. É o caminho de
volta do `PEEK`:

```basic
POKE 12288,65
PRINT PEEK(12288)
```

Aparece 65: você gravou e leu de volta. O endereço 12288 é onde as
nossas rotinas vão morar. Antes de usar essa região, porém, é
preciso avisar o BASIC para não usar aqueles endereços para as
variáveis dele. O aviso é este comando, que abre todos os programas
do livro:

```basic
10 CLEAR 256,12031
```

Leia assim: "BASIC, guarde 256 bytes para textos e não passe do
endereço 12031". Tudo acima de 12031 — a caixa postal em 12032, a
rotina em 12288 — fica só para nós. Sem esse aviso, um programa
BASIC grande acabaria escrevendo por cima da rotina, e o estrago só
apareceria quando o programa crescesse. Com o aviso, a fronteira é
respeitada sempre.

Guarde a regra: **primeiro o `CLEAR`, depois qualquer `POKE` na
nossa região.**

**Experimente.**

1. Grave os códigos de "OLA" (79, 76, 65) nos endereços 12288,
   12289 e 12290, e leia de volta com `PEEK`, imprimindo também
   `CHR$` de cada um.
2. Grave 300 num endereço e leia de volta. O que aparece? (A gaveta
   só cabe de 0 a 255; o valor é cortado para caber: 300 vira 44,
   porque 300 − 256 = 44.)

## Lição 4 — Bytes, contagem e o apelido hexadecimal

Um byte tem 256 valores possíveis: 0 a 255. Para entender o porquê,
pense em oito interruptores enfileirados, cada um desligado (0) ou
ligado (1). O byte é o desenho dos oito interruptores. Contando os
desenhos possíveis: 2×2×2×2×2×2×2×2 = 256. Cada interruptor é um
**bit**. O interruptor da direita vale 1, o seguinte vale 2, depois
4, 8, 16, 32, 64 e 128. O valor do byte é a soma dos interruptores
ligados.

Exemplo: o número 65 é 64 + 1, ou seja, interruptores de 64 e de 1
ligados, os outros desligados: `01000001`. Não por acaso, 65 é o
código da letra A que você viu na Lição 2.

Escrever oito zeros e uns é cansativo, então usa-se um apelido: o
**hexadecimal**. Ele agrupa os bits de quatro em quatro. Cada grupo
de quatro bits vale de 0 a 15, e os valores de 10 a 15 ganham
letras: A=10, B=11, C=12, D=13, E=14, F=15. Assim, um byte vira dois
símbolos hexadecimais. O 65 decimal é `0100 0001` em bits, ou seja,
4 e 1: escreve-se `$41`. O cifrão avisa "isto é hexadecimal".

| Decimal | Hexadecimal | Decimal | Hexadecimal |
|---:|---:|---:|---:|
| 0 | $00 | 128 | $80 |
| 9 | $09 | 200 | $C8 |
| 10 | $0A | 255 | $FF |
| 15 | $0F | 256 | $0100 |
| 16 | $10 | 1000 | $03E8 |
| 65 | $41 | 12032 | $2F00 |
| 100 | $64 | 12288 | $3000 |

Repare nas duas últimas linhas: a caixa postal, 12032, é `$2F00` em
hexadecimal, e a rotina, 12288, é `$3000`. Nas listagens em
assembly, os endereços aparecem em hexadecimal porque os números
redondos da máquina são redondos em hexadecimal. Você não precisa
decorar a tabela; basta saber que `$3000` e 12288 são o mesmo
endereço escrito de dois jeitos.

Um detalhe que vai importar: um número maior que 255 ocupa **duas**
gavetas, e a ordem é "primeiro a parte pequena". O 1000 é `$03E8`:
na primeira gaveta vai `$E8` (232), na seguinte `$03` (3). Para
gravar 1000 na caixa postal pelo BASIC:

```basic
POKE 12032,232:POKE 12033,3
PRINT PEEK(12032)+256*PEEK(12033)
```

Aparece 1000 de volta. Essa ordem — byte menor primeiro — é o jeito
do Z80 guardar números de dois bytes, e metade dos enganos de quem
começa mora aqui. Anote no caderno: **menor primeiro**.

**Experimente.**

1. Quanto é 42 em hexadecimal? E `$2A` em decimal? (Confira na
   Lição 6, onde o 42 aparece.)
2. Grave 5000 na caixa postal com dois `POKE` e leia de volta.
   (5000 = 19×256 + 136.)

## Lição 5 — A primeira instrução: voltar

Toda rotina nossa é chamada pelo BASIC com o comando `CALL
endereco`, e precisa terminar com a instrução de retorno, que em
assembly se escreve `RET` e cujo byte é **201**. A menor rotina do
mundo é só isso: um `RET` solitário.

```basic
10 CLEAR 256,12031
20 POKE 12288,201
30 CALL 12288
40 PRINT "VOLTOU"
```

Rode: aparece `VOLTOU`. Parece pouco, mas aconteceu algo novo: o
processador saiu do interpretador, executou um byte que **você**
colocou na memória, e voltou. Todo o resto do livro é colocar bytes
mais interessantes antes desse 201.

E se o 201 não estiver lá? O processador continua executando o que
houver nos endereços seguintes, como se fosse código — porque, para
ele, tudo na memória pode ser código. O resultado costuma ser
travar. Não teste isso agora; só guarde a lição: **rotina chamada
com `CALL` termina com `RET` (201), sempre.**

**Experimente.**

1. Mude a linha 30 para chamar o endereço 12289 em vez de 12288 —
   mas antes grave 201 também em 12289. Funciona? Por quê?
2. Coloque dois `CALL 12288` seguidos no programa. Algum problema?

## Lição 6 — Guardar um valor: o registrador A

O processador tem algumas gavetinhas internas, rapidíssimas,
chamadas **registradores**. A mais usada chama-se **A**, o
acumulador: quase toda conta de um byte passa por ela. A instrução
`LD A,42` significa "carregue 42 no registrador A" (LD vem de
*load*, carregar). A instrução `LD ($2F00),A` significa "grave o
conteúdo de A no endereço `$2F00`" — a nossa caixa postal.

A rotina completa, em assembly:

```asm
        ORG $3000       ; a rotina mora em 12288
        LD A,42         ; A recebe 42
        LD ($2F00),A    ; grava A na caixa postal (12032)
        RET             ; volta ao BASIC
```

A linha `ORG $3000` não é instrução: é um aviso de onde a rotina
mora, para quem monta os bytes. As instruções viram estes bytes:

- `LD A,42` → 62, 42 (62 é o código da ordem "carregue em A o
  número seguinte"; 42 é o número)
- `LD ($2F00),A` → 50, 0, 47 (50 é a ordem; depois vem o endereço
  12032 com o byte menor primeiro: 0, depois 47 — porque
  12032 = 47×256 + 0)
- `RET` → 201

O programa BASIC carrega os bytes com `READ`/`DATA` e chama:

```basic
10 CLEAR 256,12031
20 FOR I=0 TO 5:READ B:POKE 12288+I,B:NEXT
30 CALL 12288
40 PRINT PEEK(12032)
50 DATA 62,42,50,0,47,201
```

Preveja e rode: imprime 42. Você escreveu, montou e executou a sua
primeira rotina de verdade.

Repare no carregador das linhas 20: ele lê seis números do `DATA` e
grava um a um a partir de 12288. Esse carregador vai se repetir o
livro inteiro, só mudando a quantidade de bytes e o conteúdo do
`DATA`. Nas próximas lições, usaremos uma versão um pouco mais
esperta, que lê até encontrar −1:

```basic
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM aqui o programa usa a rotina
```

Assim, não é preciso contar os bytes: o −1 no fim do `DATA` marca o
fim da rotina.

**Experimente.**

1. Troque o 42 por 200 no `DATA` (o segundo número) e preveja a
   saída antes de rodar. Qual byte mudou, e por que só ele?
2. Faça a rotina gravar 7 na caixa postal **e** 9 no endereço
   seguinte (12033). Dica: depois de gravar o primeiro valor,
   carregue outro em A e grave em `$2F01` (bytes 50, 1, 47).

## Lição 7 — Somar: a primeira conta

A instrução `ADD A,n` soma n ao registrador A. E `ADD A,(HL)` soma o
byte que está no endereço guardado no par de registradores HL — por
enquanto, pense no HL como um dedo apontando para uma gaveta.

Vamos somar os dois números que o BASIC deixar na caixa postal
(12032 e 12033) e devolver a soma em 12034:

```asm
        ORG $3000
        LD A,($2F00)    ; A = primeiro numero
        LD HL,$2F01     ; o dedo HL aponta para o segundo
        ADD A,(HL)      ; A = A + byte apontado
        LD ($2F02),A    ; guarda a soma em 12034
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,30:POKE 12033,12
110 CALL 12288
120 PRINT PEEK(12034)
900 DATA 58,0,47,33,1,47,134,50,2,47,201,-1
```

Preveja: 30 + 12 = 42. Rode e confira.

Agora o teste importante: troque os números para 200 e 100. A soma
verdadeira é 300, mas a gaveta só cabe até 255. O que aparece?
Aparece 44, porque 300 − 256 = 44: a soma "deu a volta", como um
conta-quilômetros que passa do fim e recomeça. O processador não
avisa nada — ele guarda os oito bits que cabem. Quem programa
precisa lembrar que byte soma módulo 256. (Existe um sinal interno,
o *carry*, que registra a volta; ele aparece na Lição 10.)

**Experimente.**

1. Some três números: o BASIC deixa três valores na caixa postal e
   a rotina soma todos. (Aponte o dedo para o segundo, some, avance
   o dedo com `INC HL`, some de novo.)
2. Faça uma rotina que dobre o valor da caixa postal: carregue,
   some o valor com ele mesmo, grave de volta.

## Lição 8 — Repetir: o contador

Somar 1+2+3+4+5 na mão, instrução por instrução, seria tedioso.
Para repetir, usa-se um contador. O registrador B é o contador
natural do Z80, por causa da instrução `DJNZ`: "decremente B e
desvie de volta se B ainda não zerou" (*decrement and jump if not
zero*).

A rotina abaixo soma de 1 até N, onde N é o valor que o BASIC
deixar em 12032, e devolve a soma em 12033:

```asm
        ORG $3000
        LD A,($2F00)    ; A = N
        OR A            ; N e zero?
        JR Z,FIM        ; se for, a soma e zero
        LD B,A          ; B = contador, de N ate 1
        XOR A           ; A = 0 (a soma comeca zerada)
LACO:   ADD A,B         ; soma o contador
        DJNZ LACO       ; B = B-1; se nao zerou, repete
FIM:    LD ($2F01),A    ; guarda a soma em 12033
        RET
```

Três novidades, uma de cada vez:

- `OR A` testa se A é zero, sem mudar A. É o jeito curto de
  perguntar "é zero?".
- `JR Z,FIM` desvia para o rótulo FIM **se** a resposta foi "sim,
  zero". Sem esse cuidado, N=0 faria o contador começar em 0, e o
  `DJNZ` daria a volta completa: 256 repetições. Contador que começa
  em zero é a armadilha clássica desta instrução.
- `XOR A` zera o A. Parece truque, mas é o jeito normal: qualquer
  número combinado consigo mesmo por XOR dá zero, e a instrução é
  curta.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 INPUT "SOMAR DE 1 ATE";N
110 POKE 12032,N
120 CALL 12288
130 PRINT "SOMA=";PEEK(12033)
900 DATA 58,0,47,183,40,5,71,175,128,16,253,50
910 DATA 1,47,201,-1
```

Preveja para N=5: 1+2+3+4+5 = 15. Para N=10: 55. Para N=100: a soma
verdadeira é 5050, mas a gaveta guarda só o resto da divisão por
256 — preveja esse resto antes de rodar. (5050 = 19×256 + 186;
aparece 186.)

**Experimente.**

1. Mude a rotina para somar só os pares até N, ou só os ímpares.
   (Some de dois em dois com outro registrador, ou some o contador
   duas vezes quando ele for par — pense antes de digitar.)
2. Faça um contador regressivo na tela: a rotina devolve N, N−1,
   ..., mas quem imprime é o BASIC, chamando a rotina a cada passo
   para diminuir o valor da caixa postal de 1.

## Lição 9 — Percorrer a memória com o dedo HL

Na Lição 7, o HL apontou para um endereço fixo. Agora ele vai andar:
`INC HL` move o dedo para a gaveta seguinte. Com isso, a rotina
percorre uma fila de bytes somando todos.

O BASIC prepara a fila no endereço 12544 (o nosso **buffer**, área
de trabalho) e deixa a quantidade de bytes em 12032. A rotina
devolve a soma em 12033:

```asm
        ORG $3000
        LD A,($2F00)    ; quantos bytes somar
        OR A
        JR Z,ZERO       ; nenhum byte: soma zero
        LD B,A          ; contador
        LD HL,$3100     ; dedo no inicio do buffer (12544)
        XOR A           ; soma = 0
LACO:   ADD A,(HL)      ; soma o byte apontado
        INC HL          ; dedo avanca
        DJNZ LACO
        JR FIM
ZERO:   XOR A
FIM:    LD ($2F01),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 9:POKE 12544+I,I+1:NEXT
110 POKE 12032,10
120 CALL 12288
130 PRINT "SOMA DE 1 A 10=";PEEK(12033)
900 DATA 58,0,47,183,40,11,71,33,0,49,175,134
910 DATA 35,16,252,24,1,175,50,1,47,201,-1
```

Preveja: 55, o mesmo da lição passada — mas agora os números vieram
da memória, não do contador. Troque o `FOR` para gravar outros
valores e preveja de novo.

Este padrão — dedo apontando, contador contando, `INC HL` avançando
— é o esqueleto de metade das rotinas úteis: copiar, procurar,
contar, limpar. Guarde-o.

**Experimente.**

1. Em vez de somar, conte quantos bytes da fila são maiores que 5.
   (Você vai precisar comparar: a próxima lição ensina. Tente antes
   com o que já sabe — ou pule e volte.)
2. Preencha o buffer com o valor 65 ("A") em 32 posições usando uma
   rotina parecida, e depois leia com `PEEK` e `CHR$` para ver a
   fila de letras.

## Lição 10 — Comparar e decidir

A instrução `CP n` compara A com n sem mudar A: ela faz a conta
A − n só para acender sinais internos, as **flags**. Dois sinais
importam agora:

- **Z** (zero): acesa quando A é igual a n.
- **C** (carry): acesa quando A é menor que n (a subtração precisou
  "pedir emprestado").

Os desvios leem esses sinais: `JR Z` desvia se igual, `JR NZ` se
diferente, `JR C` se menor, `JR NC` se maior ou igual.

Rotina: o maior de dois números. Entradas em 12032 e 12033, resposta
em 12034:

```asm
        ORG $3000
        LD A,($2F00)    ; primeiro numero
        LD B,A          ; guarda em B
        LD A,($2F01)    ; segundo numero em A
        CP B            ; compara A com B
        JR NC,FIM       ; se A >= B, A ja e o maior
        LD A,B          ; senao, o maior e B
FIM:    LD ($2F02),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 INPUT "PRIMEIRO";X:INPUT "SEGUNDO";Y
110 POKE 12032,X:POKE 12033,Y
120 CALL 12288
130 PRINT "MAIOR=";PEEK(12034)
900 DATA 58,0,47,71,58,1,47,184,48,1,120,50
910 DATA 2,47,201,-1
```

Teste com (30, 12), (12, 30) e (25, 25). Nos três casos, preveja
qual caminho a rotina toma: desvia ou não desvia?

Repare que a comparação trata os bytes como números de 0 a 255, sem
sinal. Para os nossos fins de agora, é o que basta.

**Experimente.**

1. Faça a rotina do **menor** de dois números, mudando uma única
   instrução.
2. Volte ao exercício 1 da Lição 9 (contar bytes maiores que 5)
   e resolva com `CP` e desvio.

## Lição 11 — Escrever na tela

Até aqui, a rotina só conversou com a caixa postal. Agora ela
escreve na tela, usando um serviço pronto da ROM: a **tabela de
saltos** em `$C000` reúne endereços fixos de serviços do sistema.
O serviço de imprimir um caractere chama-se PUTCHAR, fica em
`$C00C`, e recebe o código do caractere no registrador C.

Rotina: imprime o caractere cujo código o BASIC deixar em 12032:

```asm
        ORG $3000
        LD A,($2F00)    ; codigo do caractere
        LD C,A          ; PUTCHAR recebe em C
        CALL $C00C      ; imprime
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME
110 FOR C=65 TO 90
120 POKE 12032,C
130 CALL 12288
140 NEXT
150 PRINT
900 DATA 58,0,47,79,205,12,192,201,-1
```

Aparece o alfabeto inteiro, letra a letra, impresso pela sua
rotina. O `CALL $C00C` dentro da rotina é uma chamada de sub-rotina:
o processador vai ao serviço, o serviço termina com `RET`, e a
execução continua na instrução seguinte da sua rotina. É o mesmo
mecanismo do `CALL` do BASIC, um nível abaixo.

Agora um texto inteiro, guardado dentro da própria rotina. O texto
termina com um byte zero, que marca o fim — convenção que você vai
ver em todo lugar:

```asm
        ORG $3000
        LD HL,TEXTO     ; dedo no texto
LACO:   LD A,(HL)       ; proximo caractere
        OR A            ; e o zero final?
        RET Z           ; se for, volta ao BASIC
        LD C,A
        PUSH HL         ; guarda o dedo
        CALL $C00C      ; imprime (pode mexer nos registradores)
        POP HL          ; recupera o dedo
        INC HL
        JR LACO
TEXTO:  DB "OLA, MUNDO",13,0
```

Novidades: `RET Z` é "volte, se o sinal Z estiver aceso" — retorno
condicional, que dispensa um desvio. `PUSH HL`/`POP HL` guardam e
recuperam o dedo numa pilha de salvamento, porque o serviço de
impressão pode usar os registradores para o trabalho dele. E `DB`
grava bytes de dados na rotina: o texto, o 13 (quebra de linha) e o
zero final. Dados e código moram juntos na memória; quem decide o
que é o quê é o caminho da execução — repare que o `RET Z` impede o
processador de tentar executar o texto como se fosse instrução.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME
110 CALL 12288
120 PRINT "FIM"
900 DATA 33,15,48,126,183,200,79,229,205,12,192,225
910 DATA 35,24,244,79,76,65,44,32,77,85,78,68
920 DATA 79,13,0,-1
```

**Experimente.**

1. Troque o texto por uma frase sua, mantendo o `,13,0` no fim.
   Os bytes do `DATA` mudam — monte-os à mão: cada letra é o código
   dela (Lição 2), e as instruções são as mesmas. Confira o
   resultado rodando.
2. Faça a rotina imprimir o texto três vezes. (Um contador em B e
   um desvio de volta ao início, sem recarregar o dedo à toa.)

## Lição 12 — Ler o teclado pela rotina

O serviço KEY, em `$C006`, espera uma tecla ser apertada e solta, e
volta com o código dela no registrador A. Rotina de eco: espera a
tecla, guarda o código na caixa postal e imprime a tecla:

```asm
        ORG $3000
        CALL $C006      ; espera tecla; codigo volta em A
        LD ($2F00),A    ; guarda na caixa postal
        LD C,A
        CALL $C00C      ; imprime a tecla
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "APERTE TECLAS. Q SAI."
110 CALL 12288
120 IF PEEK(12032)=81 THEN END
130 GOTO 110
900 DATA 205,6,192,50,0,47,79,205,12,192,201,-1
```

Compare com o programa da Lição 2, que fazia o mesmo só com `PEEK`:
lá, o BASIC ficava girando num laço esperando; aqui, quem espera é
a rotina, e o BASIC só é chamado quando há tecla. Para esperar uma
tecla, tanto faz. Para um jogo, onde o programa precisa continuar
se mexendo enquanto nenhuma tecla vem, a leitura sem espera dos
endereços 283/285 é a ferramenta certa — você já a conhece.

**Experimente.**

1. Faça o programa contar quantas teclas foram apertadas até o Q, e
   mostrar o total no fim.
2. Imprima também o código numérico de cada tecla, ao lado dela.

## Lição 13 — Esperar: a rotina de atraso

O processador executa milhões de instruções por segundo. Para
esperar um tempo visível, basta fazê-lo contar até um número grande.
A rotina abaixo recebe em 12032 uma contagem de dois bytes (menor
primeiro, como sempre) e gira até zerar:

```asm
        ORG $3000
        LD BC,($2F00)   ; contagem de 16 bits da caixa postal
LACO:   DEC BC          ; diminui a contagem
        LD A,B
        OR C            ; B e C zeraram juntos?
        JR NZ,LACO      ; se nao, continua
        RET
```

O par BC conta de 65535 até 0. O teste "zerou?" precisa olhar os
dois bytes: `LD A,B` seguido de `OR C` acende o sinal Z só quando
ambos são zero. E atenção à armadilha: contagem inicial zero não
significa "não espera" — significa 65536 voltas, a espera máxima.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME
110 FOR I=1 TO 5
120 PRINT "TIC ";I
130 POKE 12032,0:POKE 12033,80
140 CALL 12288
150 NEXT
900 DATA 237,75,0,47,11,120,177,32,251,201,-1
```

A contagem é 80×256 = 20480 voltas. Cada volta leva alguns
microssegundos; o efeito é uma pausa curta entre os TICs. Aumente o
80 para 200 e sinta a diferença. Diminua para 10: a pausa quase
some. Você está calibrando tempo com os dedos — é assim que se faz
nesta máquina.

**Experimente.**

1. Faça um semáforo de texto: "VERMELHO", pausa longa, "VERDE",
   pausa curta, repetindo até apertar Q (leitura sem espera,
   Lição 2).
2. Meça, com relógio na mão, quantas chamadas com contagem 65535
   cabem em dez segundos. Anote: esse número é a sua régua de tempo
   para os próximos programas.

## Lição 14 — Desenhar e inverter a tela gráfica

A ROM A tem um modo gráfico colorido de 128×192 pontos chamado
`GR6` (comando novo da ROM A). O BASIC desenha nele com `COLOR=`,
`PLOT` e o comando novo `CIRCLE`. A imagem mora na memória de vídeo,
a partir do endereço `$8000`, com 32 bytes por linha de pontos —
6144 bytes no total. Cada byte guarda quatro pontos, dois bits por
ponto.

A nossa rotina inverte todos esses bytes: cada bit 0 vira 1 e cada
bit 1 vira 0, com a instrução `XOR $FF`. O desenho vira o negativo
dele mesmo. Chamando a rotina duas vezes, volta o original.

```asm
        ORG $3000
        LD HL,$8000     ; inicio da memoria de video
        LD BC,6144      ; 32 bytes x 192 linhas
LACO:   LD A,(HL)
        XOR $FF         ; inverte os oito bits
        LD (HL),A
        INC HL
        DEC BC
        LD A,B
        OR C
        JR NZ,LACO
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6
110 COLOR=3:CIRCLE 64,96,60
120 COLOR=2:CIRCLE 64,96,30
130 CALL 12288
140 FOR I=1 TO 300:NEXT
150 CALL 12288
160 FOR I=1 TO 300:NEXT
170 IF PEEK(285)=0 THEN 130
180 TEXT
900 DATA 33,0,128,1,0,24,126,238,255,119,35,11
910 DATA 120,177,32,246,201,-1
```

(Comandos novos da ROM A nesta listagem: `GR6` e `CIRCLE`.)

Dois círculos concêntricos piscando em negativo, até apertar uma
tecla. Repare na divisão de trabalho: o BASIC desenha (confortável),
a rotina inverte 6144 bytes num piscar de olhos (rápido). Esse
casamento — BASIC para a estrutura, linguagem de máquina para o
trabalho pesado — é o jeito mais produtivo de usar o que você está
aprendendo.

A cor também pode trocar sem redesenhar: o comando novo `COLOR2=n`
seleciona a segunda paleta de cores da tela inteira. Alternar
`COLOR=3` e `COLOR2=3` faz a imagem piscar de paleta. Experimente
combinar os dois efeitos.

**Experimente.**

1. Inverta só metade da tela: mude a contagem para 3072 e preveja
   qual metade inverte.
2. Desenhe uma casa simples com `PLOT ... TO` e faça-a piscar em
   negativo, com pausa da rotina da Lição 13 entre as inversões —
   mas repare: as duas rotinas moram no mesmo endereço. Como
   resolver? (Uma ideia: a pausa pode ser o laço `FOR` do BASIC,
   como no exemplo. Outra: juntar as duas rotinas numa só.)

## Lição 15 — Guardar a rotina em fita e olhar com o DEBUG

Uma rotina digitada some ao desligar. Para guardá-la, o comando
novo da ROM A `TSAVE` grava um trecho de memória em fita:

```basic
TSAVE "ROTINA",12288,64
```

Isso grava 64 bytes a partir de 12288, com o nome ROTINA. O caminho
de volta dos blocos de código é o `TLOAD`, que carrega o bloco e o
executa no modo de jogo da máquina — assunto para quando as rotinas
crescerem. Por enquanto, o jeito de não perder trabalho é salvar o
**programa BASIC carregador** com `SAVE`, como qualquer programa:
os bytes da rotina estão no `DATA`, e rodar o programa a reconstrói
na memória. Simples e suficiente para tudo neste livro.

A ROM também tem uma bancada de exame, o monitor `DEBUG`: digite
`DEBUG` no BASIC e você entra num ambiente só de hexadecimal, com
comandos de uma letra. Dois comandos bastam por agora:

- `D3000 300F` mostra os 16 bytes a partir de `$3000` — confira se
  são os bytes da sua rotina.
- `Q` volta ao BASIC, com programa e variáveis intactos.

Olhar com o `D` é seguro. Os outros comandos do monitor escrevem na
memória sem pedir confirmação; deixe-os para depois de salvar o
programa, e confira cada endereço duas vezes — no monitor, tudo é
hexadecimal, e `3000` ali é o nosso 12288.

**Experimente.**

1. Carregue a rotina da Lição 6, entre no `DEBUG`, mostre os bytes
   com `D3000 3005` e compare com o `DATA`. Volte com `Q`.
2. Salve em fita o programa da Lição 11, desligue, ligue, carregue
   de volta e rode. O texto impresso é a prova de que a rotina
   viajou dentro do `DATA`.

## Lição 16 — Fazer som direto no chip

O BASIC toca notas com `TEMPO` e `SOUND`. Por baixo, quem produz o
som é um chip chamado AY-3-8910, com três canais. Falar direto com
ele ensina uma ideia nova: as **portas**. Além da memória, o
processador conversa com chips por portas numeradas, com as
instruções `OUT (porta),A` (escrever) e `IN A,(porta)` (ler). Para
o chip de som, a porta `$20` escolhe qual registrador interno dele
vamos ajustar, e a porta `$60` grava o valor escolhido.

Cada canal tem um **período**: quanto menor, mais agudo o som;
dobrar o período desce uma oitava. Tem também volume, de 0 a 15. E
um registrador chamado *mixer* (o de número 7) abre e fecha cada
canal: bit zerado, canal aberto. A ROM guarda uma cópia do mixer no
endereço `$0150`; mexemos na cópia e gravamos o valor dela, para não
desfazer o que o sistema configurou.

A rotina recebe o período em 12032 (dois bytes, menor primeiro) e o
volume em 12034, e toca no canal 0:

```asm
        ORG $3000
        DI              ; ninguem interrompe a sequencia
        LD A,0          ; registrador 0: periodo, parte baixa
        OUT ($20),A     ; escolhe o registrador
        LD A,($2F00)
        OUT ($60),A     ; grava o valor
        LD A,1          ; registrador 1: periodo, parte alta
        OUT ($20),A
        LD A,($2F01)
        AND $0F         ; so os 4 bits baixos contam
        OUT ($60),A
        LD A,8          ; registrador 8: volume do canal 0
        OUT ($20),A
        LD A,($2F02)
        AND $0F
        OUT ($60),A
        LD A,($0150)    ; copia do mixer guardada pela ROM
        AND $FE         ; abre o tom do canal 0 (bit 0 zerado)
        LD ($0150),A
        LD C,A
        LD A,7          ; registrador 7: o mixer
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI              ; interrupcoes de volta
        RET
```

Duas instruções novas cercam a sequência: `DI` desliga as
interrupções (os chamados periódicos que a ROM usa para a música do
`SOUND`) e `EI` religa. Sem isso, a interrupção poderia entrar no
meio da sequência e trocar o registrador escolhido, e a gravação
seguinte cairia no lugar errado. Sequência curta e indivisível pede
`DI` antes e `EI` depois — anote a regra.

Repare também no `AND $0F`: ele apaga os quatro bits altos do byte,
deixando só a parte que o registrador aceita. Apagar bits escolhidos
com `AND` chama-se **máscara**, e você vai usá-la a vida toda.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,0:POKE 12033,1:REM periodo 256
110 POKE 12034,12:REM volume 12
120 CALL 12288
130 FOR I=1 TO 800:NEXT
140 POKE 12034,0:REM volume 0: silencio
150 CALL 12288
160 PRINT "FIM"
900 DATA 243,62,0,211,32,58,0,47,211,96,62,1
910 DATA 211,32,58,1,47,230,15,211,96,62,8,211
920 DATA 32,58,2,47,230,15,211,96,58,80,1,230
930 DATA 254,50,80,1,79,62,7,211,32,121,211,96
940 DATA 251,201,-1
```

A nota soa até a segunda chamada baixar o volume: som direto no
chip não tem duração própria, quem manda parar é você. Todo
programa que abre um canal deve fechá-lo ao sair — inclusive quando
sai por erro ou por tecla. Experimente períodos 128, 256 e 512 e
ouça a oitava descer a cada dobra.

**Experimente.**

1. Toque três notas seguidas mudando só o período entre chamadas,
   com pausa de laço `FOR` entre elas.
2. Faça uma sirene: alterne os períodos 200 e 300 dez vezes, com
   pausas curtas, e silencie no fim.

## Lição 17 — Projeto final: o farol que responde

Juntando as peças: um farol gráfico que pisca em negativo, acelera
a cada tecla apertada e apaga quando você aperta Q. O BASIC cuida
do desenho e das teclas; a rotina inverte a tela.

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6
110 COLOR=3:CIRCLE 64,70,45
120 PLOT 44,150 TO 84,150 TO 74,115 TO 54,115 TO 44,150
130 V=400
140 CALL 12288
150 FOR I=1 TO V:NEXT
160 IF PEEK(285)=0 THEN 140
170 C=PEEK(283)
180 IF C=81 THEN 220
190 V=V-60:IF V<40 THEN V=40
200 IF PEEK(285)<>0 THEN 200
210 GOTO 140
220 TEXT:PRINT "FAROL APAGADO"
900 DATA 33,0,128,1,0,24,126,238,255,119,35,11
910 DATA 120,177,32,246,201,-1
```

(Comandos novos da ROM A nesta listagem: `GR6` e `CIRCLE`. A rotina
é a de inverter a tela, da Lição 14.)

Preveja o comportamento antes de rodar: o que acontece a cada tecla
que não é Q? E quando V chega ao mínimo? Depois rode e confira.

Você chegou ao fim dos primeiros passos sabendo: olhar e escrever
memória, proteger a sua região, carregar bytes, chamar e voltar,
somar, repetir, percorrer, comparar, imprimir, ler tecla, esperar,
inverter a tela gráfica, tocar som direto no chip e guardar
o trabalho. Isso já é programar
em linguagem de máquina — o resto é repertório.

**Para onde ir.** Quem quiser o curso completo, instrução por
instrução, tem *Programando em Assembly Z80 no MC-1000A*. Quem
quiser rotinas prontas para chamar, tem *40 Rotinas em Linguagem de
Máquina para o MC-1000A*. E quem quiser a prática de embutir código
de máquina nos próprios programas BASIC tem *Código de Máquina no
MC-1000A*. Todos usam a mesma caixa postal e o mesmo endereço de
rotina que você já conhece.

## Lição 18 — Ler uma rotina desconhecida

A última habilidade dos primeiros passos é ler código que você não
escreveu. O método é sempre o mesmo: ache onde a rotina começa,
siga instrução por instrução anotando o que cada registrador guarda,
marque os desvios e pergunte, em cada um, "quando é que ele desvia?".
No fim, diga com uma frase o que a rotina faz — e confira a frase
rodando com valores conhecidos.

Leia esta, sem rodar primeiro:

```asm
        ORG $3000
        LD HL,$3100
        LD B,16
        LD A,65
LACO:   LD (HL),A
        INC HL
        INC A
        DJNZ LACO
        RET
```

Perguntas de leitura: onde o dedo HL começa? Quantas voltas o laço
dá? O que acontece com A a cada volta? Que letras ficam no buffer,
da primeira à última? Se você respondeu "começa em 12544, dezesseis
voltas, A sobe de 65 a 80, ficam as letras de A a P", você leu a
rotina. Confira com o programa:

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 CALL 12288
110 FOR I=0 TO 15:PRINT CHR$(PEEK(12544+I));:NEXT
120 PRINT
900 DATA 33,0,49,6,16,62,65,119,35,60,16,251
910 DATA 201,-1
```

Rotina lida é rotina dominada: a partir daqui, listagem de livro
nenhum é caixa-preta para você. É o ponto exato em que os primeiros
passos terminam e o estudo de verdade começa.

## Desafios de revisão

Dez tarefas curtas, em ordem de dificuldade. Faça sem olhar as
lições; volte a elas só para conferir.

1. Grave 99 na caixa postal com uma rotina de três instruções.
2. Some os valores de 12032 e 12033 e devolva em 12032 mesmo.
3. Conte de 20 até 1 guardando cada valor, um a um, no buffer.
4. Ache o maior byte de uma fila de 16 bytes no buffer.
5. Imprima o seu nome com uma rotina de texto terminado em zero.
6. Espere uma tecla e imprima o código dela em decimal, pelo BASIC.
7. Pisque a tela gráfica invertida cinco vezes e pare sozinho.
8. Toque uma nota, espere, e silencie — tudo com uma rotina só
   chamada duas vezes.
9. Some uma fila de bytes e devolva também quantos eram zero.
10. Junte teclado e som: cada tecla apertada toca uma nota de
    período menor que a anterior, até apertar Q.

Se os dez saírem, você não é mais iniciante absoluto: é um
programador de linguagem de máquina em formação, com as ferramentas
certas na mão.

## Apêndice A — As instruções que você aprendeu

| Instrução | O que faz |
|---|---|
| `LD A,n` | A recebe o número n |
| `LD A,(endereço)` | A recebe o byte do endereço |
| `LD (endereço),A` | o byte do endereço recebe A |
| `LD B,A` / `LD C,A` | copia A para B ou C |
| `LD HL,endereço` | o dedo HL aponta para o endereço |
| `LD BC,(endereço)` | BC recebe o número de dois bytes do endereço |
| `ADD A,n` / `ADD A,B` / `ADD A,(HL)` | soma a A |
| `INC HL` | o dedo avança uma gaveta |
| `DEC BC` | a contagem de dois bytes diminui 1 |
| `CP B` | compara A com B (acende Z se igual, C se A menor) |
| `OR A` | testa se A é zero |
| `OR C` | combina A com C (para testar BC zerado) |
| `XOR A` | zera A |
| `XOR $FF` | inverte os bits de A |
| `JR Z,rótulo` / `JR NZ` / `JR NC` / `JR` | desvia conforme o sinal |
| `DJNZ rótulo` | B diminui 1; se não zerou, desvia |
| `CALL endereço` | chama sub-rotina |
| `RET` / `RET Z` | volta; volta se Z aceso |
| `PUSH HL` / `POP HL` | guarda e recupera HL |

Serviços da ROM usados: `$C006` espera tecla (código volta em A);
`$C00C` imprime o caractere cujo código está em C.

Endereços do livro: caixa postal 12032 (`$2F00`), rotina 12288
(`$3000`), buffer 12544 (`$3100`), memória de vídeo `$8000`, bip de
tecla 244, última tecla 283, tecla apertada 285. Proteção sempre
com `CLEAR 256,12031` antes de carregar.

Códigos de caracteres mais usados: espaço 32, algarismos de 48
(`0`) a 57 (`9`), letras maiúsculas de 65 (`A`) a 90 (`Z`), quebra
de linha 13. Somar 1 ao código anda uma letra no alfabeto, como na
Lição 18.

## Apêndice B — Se travar

Travar é normal e não estraga nada. O roteiro é sempre o mesmo:

1. Desligue e ligue a máquina. O BASIC volta limpo.
2. Recarregue o programa salvo e confira o `DATA` número a número
   contra o livro. Um dígito trocado é a causa mais comum.
3. Confira se o `CLEAR 256,12031` é a primeira linha executada.
4. Confira se a rotina termina com 201 (`RET`) no `DATA`.
5. Mude uma coisa de cada vez. Se funcionava antes da mudança, a
   mudança é a suspeita.

## Apêndice C — Respostas comentadas

**Lição 2.** 1) Algarismos: 48 a 57; letras maiúsculas: 65 a 90.
2) Sem a espera de soltar, a mesma tecla é lida muitas vezes
seguidas, porque o laço gira rápido enquanto o dedo está no botão.

**Lição 3.** 2) Aparece 44: o valor é cortado para caber no byte.

**Lição 4.** 1) 42 = `$2A`; `$2A` = 42. 2) 5000 = 19×256 + 136:
`POKE 12032,136:POKE 12033,19`.

**Lição 5.** 1) Funciona: o `CALL` executa a partir do endereço
dado; havendo um `RET` lá, volta. 2) Nenhum: chamar de novo é só
executar de novo.

**Lição 6.** 1) Só muda o segundo byte do `DATA` (o número
carregado); a saída passa a ser 200. 2) Bytes: 62,7,50,0,47,
62,9,50,1,47,201.

**Lição 7.** 1) Acrescente `INC HL` e outro `ADD A,(HL)` antes de
guardar. 2) `LD A,($2F00)` / `ADD A,A` — mas repare: somar A com A
depois de carregar dobra o valor; grave com `LD ($2F00),A`.

**Lição 8.** 2) A rotina é `LD A,($2F00)` / `DEC A` /
`LD ($2F00),A` / `RET`; o BASIC imprime e chama até chegar a zero.

**Lição 9.** 2) A rotina de preenchimento troca a soma por
`LD (HL),65` dentro do laço, sem o acumulador.

**Lição 10.** 1) Troque `JR NC,FIM` por `JR C,FIM`: se A é menor,
ele já é o menor e fica; senão, entra B. 2) No laço: `LD A,(HL)` /
`CP 6` / `JR C,PROXIMO` / `INC` do contador — maior que 5 é o mesmo
que maior ou igual a 6, e o carry de `CP 6` separa os dois lados.

**Lição 11.** 2) Contador em B valendo 3, dedo recarregado a cada
volta com `LD HL,TEXTO`, `DJNZ` no fim — cuidado para o `CALL` de
impressão não estragar o B: guarde-o com `PUSH BC`/`POP BC` ao
redor da chamada, como fizemos com o HL.

**Lição 12.** 1) Um contador no BASIC, incrementado a cada chamada
que não seja Q. 2) `PRINT PEEK(12032)` depois da chamada — mas o
cursor já andou; organize a saída com `PRINT` na mesma linha usando
ponto e vírgula.

**Lição 14.** 1) Inverte a metade de cima da tela: os primeiros
3072 bytes são as primeiras 96 linhas de pontos. 2) Juntar as duas
rotinas numa só é o caminho que os próximos livros ensinam: uma
rotina pode conter trechos que se chamam.

## Glossário

- **Assembly** — a escrita legível da linguagem de máquina:
  `LD A,42` em vez de 62, 42.
- **Bit** — um interruptor do byte: 0 ou 1.
- **Buffer** — área de trabalho combinada; aqui, a partir de 12544.
- **Byte** — número de 0 a 255 guardado numa posição de memória.
- **Caixa postal** — endereço combinado onde BASIC e rotina trocam
  valores; aqui, a partir de 12032.
- **Carry** — sinal interno que acende quando uma soma passa de 255
  ou uma comparação encontra A menor.
- **Flag** — sinal interno de um bit; Z (zero) e C (carry) são as
  que você usou.
- **Hexadecimal** — escrita dos bytes com dígitos 0–9 e A–F,
  marcada com `$`.
- **Registrador** — gavetinha interna do processador: A, B, C, HL.
- **Rótulo** — nome dado a um ponto da rotina, para desviar até ele.
- **Rotina** — pedacinho de linguagem de máquina chamado com `CALL`
  e terminado com `RET`.
