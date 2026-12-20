# Dicionário do BASIC do MC-1000A

*Verbetes, erros e palavras reservadas do CCE MC-1000 com a ROM A*

Preparado por Marcelo Coelho Silva

---

## Como usar este dicionário

Este volume é a referência rápida do BASIC da ROM A — a ROM que ao
ligar anuncia `MC-1000A CCE COLOR COMPUTER` e `14618 BYTES`. Ele não
ensina a programar; para isso existe o volume companheiro de curso.
Aqui, cada comando, função e cláusula da linguagem tem um verbete
próprio, em ordem alfabética, com quatro informações: a **sintaxe**
exata, **o que faz**, um **exemplo mínimo** e as **armadilhas** —
aquilo que costuma dar errado na prática.

Convenções de sintaxe:

- `expr` é uma expressão numérica qualquer; `a$` é uma expressão de
  string; `var` é uma variável.
- Colchetes `[ ]` indicam parte opcional.
- Itens marcados com **★ NOVO** são acréscimos da ROM A: oito comandos
  com código interno próprio (tokens `$E0` a `$E7`), somados aos 96
  originais sem alterar nenhum deles.
- Nos exemplos, a seta `→` mostra a saída na tela. Lembre que número
  impresso ganha um espaço antes, se positivo, e um depois; string
  não ganha espaço nenhum.
- Exemplos em bloco numerado são programas completos ou trechos que
  rodam como estão. Exemplo em linha solta é comando direto, digitado
  sem número e executado com RETURN.

Dois recursos da ROM A dependem de blocos carregados de fita na
primeira ativação: os inteiros exatos (ativados por `CLEAR2`) e os
modos de texto largos (ativados por `COLUMN`). Os verbetes
correspondentes descrevem o que eles fazem, mas **nenhum exemplo
deste dicionário depende deles**: todos os exemplos rodam só com a
ROM A e a própria fita do programa.

Ao fim dos verbetes há três apêndices de consulta: os códigos de erro
de duas letras, a lista completa de palavras reservadas e os
endereços de memória úteis ao programador BASIC, seguidos das tabelas
de operadores e de modos de tela.

### Regras gerais que valem para todos os verbetes

- **Nome de variável** começa com letra, segue com letras e dígitos,
  e só os **dois primeiros caracteres** são significativos: `PRECO` e
  `PREFEITURA` são a mesma variável. Nome terminado em `$` guarda
  texto; sem sufixo, guarda número. São variáveis distintas.
- **Nome não pode começar com palavra reservada.** `TOTAL=5` dá erro
  de sintaxe porque a máquina lê o comando `TO` seguido de `TAL`. O
  mesmo vale para os comandos novos: `BEEP=5` e `CIRCLE=5` não são
  variáveis.
- **Não há abreviatura de três letras** nem `?` no lugar de `PRINT`.
  Comando se escreve por extenso. Espaços fora das aspas são em geral
  ignorados.
- **Várias instruções por linha** se separam com `:`. Linha digitada
  aceita até 254 caracteres. Número de linha vai de 0 a 65535.
- **Número comum** é ponto flutuante de cerca de seis dígitos
  significativos impressos, faixa aproximada de ±2,9×10⁻³⁹ a
  ±1,7×10³⁸. Inteiros só são exatos até 16.777.216. Fora da faixa de
  impressão de 0,01 a 999999, a saída usa notação científica
  (`1.23457E+06`).
- **Comparação verdadeira vale -1**, falsa vale 0. Qualquer valor
  diferente de zero conta como verdadeiro num `IF`.
- **Não existem** nesta ROM: `ELSE`, `INKEY$` (o equivalente é
  `PEEK(285)`/`PEEK(283)`, ver verbete PEEK), `SCRN` e `SQRT` (a raiz
  quadrada é `SQR`).

---

## Verbetes

### ABS(x)

**Sintaxe:** `ABS(expr)` — função numérica.
**O que faz:** devolve o valor absoluto de x, isto é, x sem o sinal.
**Exemplo:** `PRINT ABS(-3);ABS(3)` → ` 3  3 `.
**Armadilhas:** nenhuma digna de nota. Combinada com `INT`, serve
para truncar em direção a zero: `SGN(X)*INT(ABS(X))`.

### AND

**Sintaxe:** `expr AND expr` — operador lógico.
**O que faz:** "e" bit a bit entre os dois operandos, convertidos
para inteiros de 16 bits. Combinando comparações (que valem -1 ou 0),
comporta-se como o "e" da lógica comum.
**Exemplo:** `PRINT (12 AND 10)` → ` 8 `. Em decisão:
`IF N>=7 AND N<=10 THEN PRINT "APROVADO"`.
**Armadilhas:** não é um "e" de curto-circuito: os dois lados são
sempre avaliados. `IF X<>0 AND 10/X>2 THEN ...` divide por zero
quando X é zero, apesar da primeira condição falsa. Separe em dois
`IF` quando o segundo lado depender do primeiro.

### ASC(a$)

**Sintaxe:** `ASC(a$)` — função numérica.
**O que faz:** devolve o código do primeiro caractere da string. A
letra A é 65, o dígito 0 é 48, o espaço é 32.
**Exemplo:** `PRINT ASC("A");ASC("0")` → ` 65  48 `.
**Armadilhas:** `ASC("")`, string vazia, dá erro `?PI` — não há
primeiro caractere. Confira `LEN` antes quando a string vier do
usuário. Só o primeiro caractere importa; o resto é ignorado.

### ATN(x)

**Sintaxe:** `ATN(expr)` — função numérica.
**O que faz:** arco-tangente de x, em radianos, entre -π/2 e π/2.
**Exemplo:** `PRINT ATN(1)` → ` .785398 `, que é π/4. Daí o truque
`4*ATN(1)` para obter pi sem decorar dígitos.
**Armadilhas:** o resultado é em radianos, como todas as
trigonométricas da máquina. Não há arco-seno nem arco-cosseno
prontos; eles saem daqui: arco-seno de x é `ATN(X/SQR(1-X*X))`.

### AUTO

**Sintaxe:** `AUTO`, `AUTO inicio`, `AUTO inicio-fim` — comando
direto.
**O que faz:** numera as linhas automaticamente, de dez em dez, a
partir de 10 ou do início indicado, até o teto indicado se houver.
Você digita só o conteúdo de cada linha.
**Exemplo:** `AUTO 100` apresenta 100, 110, 120... a cada RETURN.
Sai-se com `^C`.
**Armadilhas:** é só modo direto. Linha que já existe é substituída
se você digitar conteúdo nela; RETURN puro sobre linha existente a
apaga, como na digitação comum. Confira com `LIST` ao terminar.

### BEEP ★ NOVO

**Sintaxe:** `BEEP` — comando sem argumento.
**O que faz:** religa o bip ao apertar tecla, desligado por `NOBEEP`.
Vale no prompt, no editor, durante o `INPUT` e durante a execução.
**Exemplo:** `NOBEEP:PRINT PEEK(244)` → ` 0 `; depois,
`BEEP:PRINT PEEK(244)` → ` 1 `.
**Armadilhas:** governa **só** o bip de tecla. `PRINT CHR$(7)` bipa
sempre, ligado ou desligado o bip de tecla, e não altera o estado.
`SOUND`/`TEMPO` também não são afetados. `BEEP` é palavra reservada:
não serve como nome de variável. Ao ligar o micro, o bip nasce
ligado. Ver também NOBEEP e o endereço 244 no Apêndice C.

### CALL

**Sintaxe:** `CALL endereco` — comando.
**O que faz:** chama sub-rotina em linguagem de máquina no endereço
decimal dado. A rotina deve terminar com a instrução de retorno do
processador (código 201).
**Exemplo:**

```basic
10 POKE 12288,201
20 CALL 12288
30 PRINT "VOLTOU"
```

Grava um retorno solitário em 12288, chama e volta na hora.
**Armadilhas:** endereço errado é travamento ou comportamento
imprevisível, sem mensagem de erro que salve. Só chame endereço cuja
rotina você conhece. Ver também USR.

### CHR$(n)

**Sintaxe:** `CHR$(expr)` — função de string.
**O que faz:** devolve a string de um caractere cujo código é n, de 0
a 255. É o caminho inverso de `ASC`.
**Exemplo:** `PRINT CHR$(65);CHR$(66)` → `AB`.
**Armadilhas:** fora de 0 a 255, erro `?PI`. Códigos baixos são
controles, não desenho: `CHR$(7)` bipa (sempre, mesmo após
`NOBEEP`), `CHR$(13)` quebra a linha, `CHR$(26)` limpa a tela,
`CHR$(8)` recua o cursor. Imprimir controle é comandar o cursor.

### CIRCLE ★ NOVO

**Sintaxe:** `CIRCLE x,y,r` — comando gráfico, sem parênteses.
**O que faz:** desenha círculo de centro (x,y) e raio r, com a cor e
a paleta atuais, em `GR`, `GR6`, `HGR` ou `HGR2`. A parte do círculo
que passar da borda da tela é recortada, sem erro.
**Exemplo:**

```basic
10 GR6
20 COLOR=3:CIRCLE 64,96,60
30 GOTO 30
```

**Armadilhas:** o raio vai de 0 a 127; fora disso, erro `?FC`. Raio
zero plota só o centro. Em modo `TEXT`, erro `?TI`, como o `PLOT`.
`CIRCLE` é palavra reservada: não serve como nome de variável. Volte
ao texto com `TEXT` (digitado após `^C`, no exemplo acima).

### CLEAR

**Sintaxe:** `CLEAR`, `CLEAR strings`, `CLEAR strings,himem` —
comando.
**O que faz:** zera variáveis, strings e a leitura de `DATA`, e
invalida o `CONT`, sem apagar o programa. Com argumento, redefine o
espaço reservado para strings (padrão ao ligar: 512 bytes); com dois
argumentos, também redefine o teto de memória usado pelo BASIC.
**Exemplo:** `A=5:CLEAR:PRINT A` → ` 0 `. `CLEAR 1000` reserva 1000
bytes para strings.
**Armadilhas:** programa que monta texto longo em laço e falha sem
motivo aparente costuma precisar de `CLEAR 1000` no início — durante
a colagem com `+`, a string velha e a nova coexistem e consomem o
dobro. Atenção à grafia: `CLEAR 25`, com espaço, é o `CLEAR` comum
com 25 bytes de strings. Ver também CLEAR2.

### CLEAR2 ★ NOVO

**Sintaxe:** `CLEAR2`, `CLEAR2 strings`, `CLEAR2 strings,himem` —
comando.
**O que faz:** tudo o que o `CLEAR` faz e, além disso, ativa os
inteiros exatos de 16 e 32 bits. O código dos inteiros não mora na
ROM: na primeira ativação, ele é carregado de fita e guardado na
memória alta; nas ativações seguintes, sem nova carga, o comando só
limpa. Com os inteiros ativos, variáveis inteiras guardam valores
exatos até a última unidade, sem o arredondamento do ponto flutuante.
**Exemplo:** nenhum neste dicionário, por decisão de escopo: os
exemplos daqui rodam só com a ROM A e a própria fita do programa. O
uso é o do `CLEAR`, com os mesmos argumentos, precedido na primeira
vez pelo preparo da fita do bloco de inteiros.
**Armadilhas:** é palavra reservada. A grafia colada importa:
`CLEAR25` é lido como este comando com espaço de strings 5, enquanto
`CLEAR 25`, com espaço, é o `CLEAR` comum. Sem a ativação, variável
inteira em programa dá erro de sintaxe. Bloco de fita com defeito não
ativa nada e preserva o programa.

### COLOR=n

**Sintaxe:** `COLOR=expr` — comando gráfico, com sinal de igual.
**O que faz:** seleciona a cor de desenho n (0 a 3) da **paleta 1** —
verde, amarelo, azul, vermelho — nos modos `GR` e `GR6`. Em `HGR` e
`HGR2`, troca a tonalidade entre branco e verde sem apagar a imagem.
Em `TEXT`, guarda a escolha para o próximo modo gráfico.
**Exemplo:** `GR:COLOR=3:PLOT 0,0 TO 127,63` traça a diagonal em
vermelho. Volte com `TEXT`.
**Armadilhas:** sem o sinal de igual, `COLOR 3` é erro de sintaxe —
é a armadilha mais antiga desta máquina. Fora de 0 a 3, erro `?PI`.
Trocar de paleta recolore a tela inteira na hora, porque o que está
guardado é só o índice da cor. Ver também COLOR2.

### COLOR2=n ★ NOVO

**Sintaxe:** `COLOR2=expr` — comando gráfico, com sinal de igual.
**O que faz:** como `COLOR=n`, mas selecionando a cor n da **paleta
2** — bege, ciano, magenta, laranja — e forçando essa paleta para a
tela inteira.
**Exemplo:** `GR6:COLOR2=2:CIRCLE 64,96,20` desenha círculo em
magenta sobre fundo bege. Volte com `TEXT`.
**Armadilhas:** as mesmas do `COLOR=n`: sinal de igual obrigatório,
faixa de 0 a 3. Alternar `COLOR=n` e `COLOR2=n` com o mesmo índice
faz a tela inteira piscar entre as duas paletas sem redesenhar um
ponto — efeito útil e barato. É palavra reservada.

### COLUMN ★ NOVO (uso novo de comando existente)

**Sintaxe:** `COLUMN 80` ou `COLUMN 32` — comando.
**O que faz:** ativa modos de texto largos cujo código é carregado de
fita na primeira ativação e guardado na memória alta: texto
monocromático de 64 colunas por 32 linhas, e texto colorido de 32
colunas com minúsculas. `TEXT` sai para o texto comum de 32×16.
**Exemplo:** nenhum neste dicionário, pelo mesmo escopo do verbete
CLEAR2: os exemplos daqui não dependem de bloco carregado de fita.
**Armadilhas:** parâmetro diferente de 32 e 80 dá erro `?PI`. Não
confundir com `WIDTH`, que só define a largura da linha de saída e
não ativa modo nenhum. A primeira ativação pede a fita do bloco de
texto; alternar entre modos depois não pede fita de novo.

### CONT

**Sintaxe:** `CONT` — comando direto.
**O que faz:** retoma programa pausado por `STOP` ou por `^C`, do
ponto exato da pausa, com as variáveis como estavam.
**Exemplo:**

```basic
10 PRINT "ANTES":STOP
20 PRINT "DEPOIS"
```

Com `RUN`, imprime `ANTES` e pausa; `CONT` em modo direto imprime
`DEPOIS`.
**Armadilhas:** editar o programa depois da pausa invalida o `CONT`,
que passa a dar erro `?NC`. Examinar variáveis com `PRINT` em modo
direto durante a pausa é permitido e é a técnica clássica de
depuração; alterar variável em modo direto também vale e afeta a
retomada.

### COS(x)

**Sintaxe:** `COS(expr)` — função numérica.
**O que faz:** cosseno de x, com x em radianos.
**Exemplo:** `PRINT COS(0)` → ` 1 `.
**Armadilhas:** radianos, não graus. Para converter graus em
radianos, multiplique por π/180, com π obtido por `4*ATN(1)`.
Argumento de módulo enorme perde precisão na redução de faixa.

### DATA

**Sintaxe:** `DATA constante[,constante...]` — linha de programa.
**O que faz:** guarda constantes numéricas e de texto no próprio
programa, para serem distribuídas às variáveis pelo `READ`, na ordem
em que aparecem. Executado como comando, o `DATA` é pulado.
**Exemplo:**

```basic
10 READ A,B$:PRINT A;B$
20 DATA 42,"RESPOSTA"
```

**Armadilhas:** string em `DATA` pode ir sem aspas quando não tem
vírgula nem espaço significativo, mas aspas sempre são mais seguras.
Palavra de comando dentro de `DATA` vira texto. Ler além do último
valor dá erro `?FD` no `READ`. Ver também READ e RESTORE.

### DEBUG

**Sintaxe:** `DEBUG` — comando direto.
**O que faz:** entra no monitor de linguagem de máquina residente na
ROM, com comandos de uma letra para examinar e alterar memória,
preencher, mover, ver registradores e executar código, tudo em
hexadecimal. Sai-se de volta ao BASIC pelo comando de saída do
monitor.
**Exemplo:** digite `DEBUG` em modo direto para entrar; use o comando
de saída do monitor para voltar.
**Armadilhas:** é ferramenta de quem trabalha em código de máquina:
alterar memória pelo monitor não pede confirmação nem desfaz. Quem
programa só em BASIC não precisa dele.

### DEF FN

**Sintaxe:** `DEF FN nome(parametro)=expressao` — linha de programa.
Chama-se com `FN nome(valor)`.
**O que faz:** define função de um parâmetro, reutilizável em
qualquer expressão do programa.
**Exemplo:**

```basic
10 DEF FN Q(X)=X*X
20 PRINT FN Q(9)
```

→ ` 81 `.
**Armadilhas:** em modo direto dá erro `?DI`; a definição precisa
executar antes da primeira chamada, portanto ponha-a no início do
programa. O corpo pode usar outras variáveis, que valem pelo momento
da chamada. Para conta com desvio ou vários passos, use sub-rotina
(GOSUB). Ver também FN.

### DIM

**Sintaxe:** `DIM nome(limite[,limite...])[,nome(...)]` — comando.
**O que faz:** dimensiona matriz, reservando posições do índice 0 até
o limite dado, em cada dimensão. Vale para matriz numérica e de
texto.
**Exemplo:** `DIM A(3):A(3)=9:PRINT A(3)` → ` 9 `.
**Armadilhas:** sem `DIM`, o primeiro uso cria matriz de 0 a 10 — e o
erro de índice aparece depois, longe da causa. Redimensionar a mesma
matriz dá erro `?MR`; índice negativo, `?PI`; além do limite, `?II`;
matriz grande demais, `?FM`. Cada número guardado ocupa 4 bytes:
faça a conta antes de dimensionar grade grande.

### DRAW

**Sintaxe:** `DRAW dx,dy` — comando gráfico.
**O que faz:** traça linha do último ponto desenhado até o ponto
deslocado de (dx,dy), com a cor atual. Deslocamentos podem ser
negativos. O ponto final vira o novo "último ponto".
**Exemplo:** `GR:COLOR=3:PLOT 10,10:DRAW 20,0` traça segmento
horizontal de 20 pontos. Volte com `TEXT`.
**Armadilhas:** resultado fora da tela dá erro `?PI`; em modo `TEXT`,
`?TI`. Ver também PLOT, SET, UNDRAW e UNPLOT.

### EDIT

**Sintaxe:** `EDIT linha` — comando direto.
**O que faz:** entra no editor da linha indicada, para corrigir
caractere a caractere sem redigitar a linha inteira. Dentro dele,
teclas de uma letra comandam: espaço avança mostrando o caractere,
`L` mostra a linha toda, `I` insere, `D` apaga o caractere sob o
cursor, `S` substitui, `H` apaga do cursor ao fim e insere, `X`
mostra do cursor ao fim e insere, `Q` sai sem alterar, RETURN grava
e sai.
**Exemplo:** com a linha `10 PRINT "OLA"` no programa, `EDIT 10`,
avance com espaço até o O, tecle `I`, digite `MUNDO ` e RETURN: a
linha vira `10 PRINT "MUNDO OLA"`.
**Armadilhas:** só modo direto. Os atalhos de comando com SHIFT não
valem dentro do editor. Para correção pequena, redigitar a linha
costuma ser mais rápido; o editor compensa em linha longa.

### END

**Sintaxe:** `END` — comando.
**O que faz:** encerra o programa e devolve o prompt `OK`.
**Exemplo:**

```basic
10 PRINT "FIM":END
20 PRINT "NAO CHEGA"
```

**Armadilhas:** sem `END`, o programa termina ao acabar a última
linha. O `END` é indispensável para separar o trecho principal das
sub-rotinas que vêm depois dele; sem essa separação, a execução cai
nas sub-rotinas e o `RETURN` solto dá erro `?RG`.

### EXIT

**Sintaxe:** `EXIT` — comando direto.
**O que faz:** reinício quente por comando: restaura o estado da
máquina — modo texto, saída na tela, ritmo normal, som silenciado —
limpa as variáveis e **preserva o programa** na memória. Equivale a
SHIFT+RESET.
**Exemplo:** com um programa na memória, digite `EXIT`; as variáveis
somem e `LIST` mostra o programa intacto.
**Armadilhas:** não apaga o programa; para apagar, `NEW`. É a saída
limpa depois de jogo carregado por `TLOAD` ou de estado gráfico
confuso.

### EXP(x)

**Sintaxe:** `EXP(expr)` — função numérica.
**O que faz:** devolve e elevado a x, onde e é a base dos logaritmos
naturais (aproximadamente 2,71828). É a inversa de `LOG`.
**Exemplo:** `PRINT EXP(1)` → ` 2.71828 `.
**Armadilhas:** x grande estoura a faixa e dá erro `?SE`; x muito
negativo devolve zero, em silêncio.

### FAST

**Sintaxe:** `FAST` — comando.
**O que faz:** cancela a pausa entre comandos inserida pelo `SLOW`,
voltando à velocidade normal. O estado fica no endereço 864: 0 é
`FAST`, 1 é `SLOW`.
**Exemplo:** `SLOW:PRINT PEEK(864):FAST:PRINT PEEK(864)` imprime
` 1 ` e depois ` 0 `.
**Armadilhas:** nenhuma. Ver também SLOW.

### FN

**Sintaxe:** `FN nome(expr)` — função definida pelo usuário.
**O que faz:** chama a função definida por `DEF FN` com o valor dado
e devolve o resultado da expressão definida.
**Exemplo:**

```basic
10 DEF FN D(X)=2*X
20 PRINT FN D(21)
```

→ ` 42 `.
**Armadilhas:** chamar função ainda não definida, ou definida depois
no programa e ainda não executada, dá erro. Defina no início. Ver
também DEF FN.

### FOR ... TO ... STEP ... NEXT

**Sintaxe:** `FOR var=inicio TO fim [STEP passo]` ... `NEXT [var]` —
comandos de laço.
**O que faz:** repete o trecho entre `FOR` e `NEXT` com a variável de
controle avançando do início ao fim, de passo em passo (passo omitido
vale 1; pode ser fracionário ou negativo).
**Exemplo:** `FOR I=1 TO 3:PRINT I;:NEXT I` → ` 1  2  3 `.
**Armadilhas:** o teste é feito só no `NEXT`, portanto o corpo
executa ao menos uma vez, mesmo se o início já passou do fim:
`FOR I=3 TO 1` executa uma volta. `STEP 0` nunca termina. Reusar a
mesma variável num laço interno destrói o externo e o `NEXT` de fora
dá erro `?NF`. Ao sair do laço, a variável guarda o primeiro valor
que estourou o limite. Passo fracionário acumula erro de
arredondamento; para contagem exata, conte com inteiros e divida
dentro do corpo. Laços aninhados fecham de dentro para fora, sem
cruzar. Ver também NEXT, STEP e TO.

### FRE

**Sintaxe:** `FRE(0)` ou `FRE("")` — função numérica.
**O que faz:** `FRE(0)` devolve os bytes livres para programa e
variáveis numéricas; `FRE("")` devolve o espaço de strings livre. O
argumento é só um sinalizador de qual medida se quer.
**Exemplo:** sem programa, `PRINT FRE(0);FRE("")` → ` 14614  512 `.
**Armadilhas:** a medida muda conforme o programa cresce e as
matrizes são dimensionadas. Programa que dá erro `?FM` deve ser
medido com `FRE` antes e depois de cada `DIM` grande.

---

### GOSUB

**Sintaxe:** `GOSUB linha` — comando.
**O que faz:** chama a sub-rotina que começa na linha indicada. Ao
encontrar `RETURN`, a execução volta ao comando seguinte ao `GOSUB`.
Sub-rotina pode chamar outra sub-rotina.
**Exemplo:**

```basic
10 GOSUB 30:PRINT "VOLTOU":END
30 PRINT "SUB":RETURN
```

→ `SUB` e depois `VOLTOU`.
**Armadilhas:** não há variáveis locais: a sub-rotina enxerga e altera
as variáveis do programa inteiro. Combine e documente, num `REM`,
quais variáveis cada sub-rotina usa — em especial as de laço, que não
podem colidir com as do chamador. Recursão sem fim estoura com erro
`?FM`. Linha inexistente dá `?LI`. Ver também RETURN e ON.

### GOTO

**Sintaxe:** `GOTO linha` — comando.
**O que faz:** desvia a execução, sem condição, para a linha indicada.
**Exemplo:**

```basic
10 GOTO 30
20 PRINT "PULOU"
30 PRINT "CHEGOU"
```

**Armadilhas:** linha inexistente dá erro `?LI`, e só quando o desvio
acontece — apagar linha destino de algum `GOTO` é defeito que dorme
até ser exercitado. Para repetir com contador, prefira `FOR`/`NEXT`;
para trecho reutilizado, `GOSUB`. `GOTO` é para voltar ao menu,
repetir a pergunta e laço sem número conhecido de voltas.

### GR

**Sintaxe:** `GR` — comando gráfico.
**O que faz:** entra no modo gráfico colorido de 128×64 pontos em 4
cores, limpando a tela com a cor de fundo. Coordenadas: x de 0 a 127,
y de 0 a 63, origem no canto superior esquerdo, y crescendo para
baixo.
**Exemplo:** `GR:COLOR=3:PLOT 0,0 TO 127,63` traça a diagonal em
vermelho. Volte com `TEXT`.
**Armadilhas:** entrar em modo gráfico limpa a tela: desenhe depois
de entrar, não antes. `PRINT` em modo gráfico escreve por cima do
desenho de forma ilegível; texto pede `TEXT`. Para o dobro da altura
na mesma largura, ver GR6.

### GR6 ★ NOVO

**Sintaxe:** `GR6` — comando gráfico.
**O que faz:** entra no modo gráfico colorido de 128×192 pontos em 4
cores, limpando a tela com a cor de fundo. Coordenadas: x de 0 a 127,
y de 0 a 191. É o modo colorido de trabalho da ROM A: mesma largura
do `GR`, três vezes a altura.
**Exemplo:** `GR6:COLOR=3:CIRCLE 64,96,60` desenha um círculo
vermelho centrado. Volte com `TEXT`.
**Armadilhas:** as mesmas do `GR`: entrada limpa a tela, `PRINT`
gráfico é ilegível, coordenada fora da faixa dá erro `?PI`. É
palavra reservada. Cor se escolhe com `COLOR=n` ou `COLOR2=n`.

### HGR

**Sintaxe:** `HGR` — comando gráfico.
**O que faz:** entra na alta resolução de 256×192 pontos em **preto e
branco**, limpando a tela. Coordenadas: x de 0 a 255, y de 0 a 191.
**Exemplo:** `HGR:PLOT 0,0 TO 255,191` traça a diagonal. Volte com
`TEXT`.
**Armadilhas:** o `HGR` sempre foi preto e branco nesta máquina; o
espelho preto e verde é o comando novo `HGR2`. Não há cor de desenho
a escolher: ponto aceso é claro, ponto apagado é fundo. `COLOR=n` e
`COLOR2=n` neste modo alternam branco e verde sem apagar a imagem.

### HGR2 ★ NOVO

**Sintaxe:** `HGR2` — comando gráfico.
**O que faz:** alta resolução de 256×192 pontos em **preto e verde**,
limpando a tela. Mesmas coordenadas do `HGR`.
**Exemplo:** `HGR2:PLOT 0,191 TO 255,0` traça a diagonal ascendente
em verde. Volte com `TEXT`.
**Armadilhas:** o "2" não significa versão melhor: `HGR` é preto e
branco, `HGR2` é preto e verde. Alternar entre os dois com
`COLOR=n`/`COLOR2=n` troca a tonalidade sem redesenhar. É palavra
reservada.

### HOME

**Sintaxe:** `HOME` — comando.
**O que faz:** limpa a tela de texto e leva o cursor ao canto
superior esquerdo. Funciona em modo direto e em programa.
**Exemplo:** `HOME:PRINT "CANTO"` limpa a tela e escreve no canto.
**Armadilhas:** em animação, limpar a tela inteira a cada quadro
cintila; apague só o que mudou, reposicionando o cursor com `VTAB` e
`TAB` dentro do `PRINT`.

### IF

**Sintaxe:** `IF condicao THEN linha`, `IF condicao THEN comando` ou
`IF condicao GOTO linha` — comando.
**O que faz:** se a condição for diferente de zero, executa o comando
ou desvia para a linha; se for zero, ignora o resto da linha e segue
para a linha seguinte.
**Exemplo:** `A=7:IF A>5 THEN PRINT "MAIOR"` → `MAIOR`.
**Armadilhas:** não existe `ELSE`. Tudo o que vem depois do `THEN` na
mesma linha, inclusive após `:`, pertence ao `IF`. Comparação vale
-1 ou 0, e qualquer valor não nulo é verdadeiro: `IF X THEN ...`
testa "X diferente de zero". Ver também THEN, AND, OR e NOT.

### INP

**Sintaxe:** `INP(porta)` — função numérica.
**O que faz:** lê um byte da porta de entrada e saída indicada (0 a
255).
**Exemplo:** `PRINT INP(128)` mostra o byte lido da porta de vídeo.
**Armadilhas:** ler porta é inofensivo; o perigo está em escrever
(OUT) e em esperar (WAIT) sem saber o que há do outro lado. A porta
128 é a do vídeo, programada pelos comandos gráficos.

### INPUT

**Sintaxe:** `INPUT ["prompt";] var[,var...]` — comando de programa.
**O que faz:** para a execução, mostra o prompt (se dado) seguido de
`?`, e espera o usuário digitar os dados e apertar RETURN, guardando
cada dado na variável correspondente. Variável de texto recebe texto;
variável numérica recebe número.
**Exemplo:**

```basic
10 INPUT "IDADE";A
20 PRINT "DAQUI A 10 ANOS: ";A+10
```

**Armadilhas:** em modo direto dá erro `?DI`. Dado inválido para
variável numérica mostra `?REENTRE DADOS` e pede de novo, sem quebrar
o programa. Dado de menos mostra novo `?` de continuação; dado a
mais mostra `?IGNOROU EXTRA` e o excedente é descartado. `^C` aborta.
Texto digitado para variável de texto não deve conter vírgula, que é
o separador de dados.

### INT(x)

**Sintaxe:** `INT(expr)` — função numérica.
**O que faz:** maior inteiro menor ou igual a x — arredondamento para
baixo.
**Exemplo:** `PRINT INT(2.9);INT(-2.5)` → ` 2 -3 `.
**Armadilhas:** para negativos, não é truncamento: `INT(-2.5)` é -3,
não -2. Para truncar em direção a zero, `SGN(X)*INT(ABS(X))`. É a
peça central da receita de sorteio: `INT(RND(1)*N)+1` dá inteiro de
1 a N.

### INVERSE

**Sintaxe:** `INVERSE` — comando.
**O que faz:** inverte o vídeo de texto: caracteres escuros sobre
fundo claro. `NORMAL` desfaz.
**Exemplo:** `INVERSE:PRINT "INVERTIDO":NORMAL:PRINT "NORMAL"`.
**Armadilhas:** vale para o texto impresso dali em diante; lembre de
voltar com `NORMAL` antes de devolver a tela ao usuário, ou o prompt
fica invertido. Ver também NORMAL.

### LEFT$

**Sintaxe:** `LEFT$(a$,n)` — função de string.
**O que faz:** devolve os n primeiros caracteres da string.
**Exemplo:** `PRINT LEFT$("ABCDEF",2)` → `AB`.
**Armadilhas:** pedir mais caracteres do que a string tem devolve a
string inteira, sem erro; n igual a zero devolve string vazia. Ver
também RIGHT$ e MID$.

### LEN(a$)

**Sintaxe:** `LEN(a$)` — função numérica.
**O que faz:** devolve o comprimento da string, em caracteres,
espaços incluídos.
**Exemplo:** `PRINT LEN("MC-1000A")` → ` 8 `.
**Armadilhas:** string guarda no máximo 255 caracteres; literal maior
que isso dá erro `?FC`, e colagem com `+` além de 255 dá erro `?CL`.

### LET

**Sintaxe:** `LET var=expressao` — comando.
**O que faz:** atribui o valor da expressão à variável. A palavra
`LET` é opcional: `A=42` e `LET A=42` são a mesma coisa.
**Exemplo:** `LET A=6*7:PRINT A` → ` 42 `.
**Armadilhas:** o `=` da atribuição não é igualdade matemática:
`X=X+1` pega o valor atual, soma 1 e guarda de volta. Guardar texto
em variável numérica, ou número em variável de texto, dá erro `?TI`.

### LIST

**Sintaxe:** `LIST`, `LIST linha`, `LIST inicio-fim`, `LIST inicio-`,
`LIST -fim` — comando direto.
**O que faz:** lista o programa inteiro ou a faixa de linhas indicada.
Com a saída dirigida à impressora (`PR#1` ou `PR#2`), a listagem vai
para o papel.
**Exemplo:** `LIST 10-20` lista só as linhas de 10 a 20; `LIST` lista
tudo.
**Armadilhas:** durante a listagem, `^S` pausa e outra tecla continua;
`^C` interrompe. Tecla comum segurada não congela a listagem nesta
ROM.

### LOAD

**Sintaxe:** `LOAD nome` ou `LOAD* matriz` — comando.
**O que faz:** `LOAD nome` carrega da fita o programa gravado com
aquele nome de até cinco caracteres, pulando blocos de nome
diferente. `LOAD* matriz` carrega dados de matriz gravados com
`SAVE*`, numa matriz já dimensionada com as mesmas dimensões.
**Exemplo:** com a fita rebobinada e PLAY apertado, `LOAD JOGO`
carrega o programa de nome `JOGO`; matriz se recupera com o `DIM`
igual ao da gravação seguido de `LOAD*` da matriz.
**Armadilhas:** o nome é comparado nos cinco primeiros caracteres.
Erro de paridade pede rebobinar e tentar de novo; sem fita, a leitura
desiste depois de alguns segundos e avisa. `LOAD` consome o resto da
linha. Carregar programa apaga o que estava na memória: grave antes o
que não quer perder. Ver também SAVE, SAVE* no verbete SAVE, TLOAD e
TSAVE.

### LOG(x)

**Sintaxe:** `LOG(expr)` — função numérica.
**O que faz:** logaritmo natural de x (base e). É a inversa de `EXP`.
**Exemplo:** `PRINT LOG(10)` → ` 2.30259 `.
**Armadilhas:** é natural, não de base 10, apesar do nome sugerir o
contrário a quem vem de calculadora escolar. Logaritmo de base 10 é
`LOG(X)/LOG(10)`. x menor ou igual a zero dá erro `?PI`.

### MID$

**Sintaxe:** `MID$(a$,i[,n])` — função de string.
**O que faz:** devolve n caracteres da string a partir da posição i,
contando de 1. Sem o n, devolve da posição i até o fim.
**Exemplo:** `PRINT MID$("ABCDEF",3,2)` → `CD`;
`PRINT MID$("ABCDEF",4)` → `DEF`.
**Armadilhas:** a posição conta de 1, não de 0. Posição menor que 1
dá erro `?PI`. Passar do fim devolve o que restar, sem erro. É a
ferramenta de varrer texto caractere a caractere em laço. Ver também
LEFT$ e RIGHT$.

### NEW

**Sintaxe:** `NEW` — comando direto.
**O que faz:** apaga programa e variáveis, deixando a memória limpa
para começar outro programa.
**Exemplo:** digite `NEW` antes de começar programa novo.
**Armadilhas:** não pede confirmação e não tem desfazer. Sem `NEW`,
as linhas do programa anterior se misturam com as do novo. Para
limpar só variáveis preservando o programa, `CLEAR`; para restaurar
o estado da máquina preservando o programa, `EXIT`.

### NEXT

**Sintaxe:** `NEXT [var]` — comando de laço.
**O que faz:** fecha o laço aberto pelo `FOR` correspondente: soma o
passo à variável de controle e volta ao corpo se o limite ainda não
foi ultrapassado.
**Exemplo:** `FOR I=1 TO 2:PRINT I;:NEXT I` → ` 1  2 `.
**Armadilhas:** `NEXT` sem `FOR` correspondente dá erro `?NF` —
causa comum é reusar a variável do laço externo num laço interno. O
nome da variável pode ser omitido, mas escrevê-lo documenta qual laço
fecha. Ver também FOR.

### NOBEEP ★ NOVO

**Sintaxe:** `NOBEEP` — comando sem argumento.
**O que faz:** desliga só o bip ao apertar tecla — prompt, editor,
`INPUT` e tecla durante a execução. `BEEP` religa.
**Exemplo:** `NOBEEP:PRINT PEEK(244)` → ` 0 `.
**Armadilhas:** não cala a máquina: `PRINT CHR$(7)` bipa mesmo assim,
e `SOUND`/`TEMPO` continuam normais. O estado fica no endereço 244
(1 ligado, 0 desligado) e nasce ligado ao ligar o micro. É palavra
reservada. Ver também BEEP.

### NORMAL

**Sintaxe:** `NORMAL` — comando.
**O que faz:** desfaz o `INVERSE`, voltando o texto ao vídeo normal.
**Exemplo:** `NORMAL:PRINT "NORMAL"` volta ao normal depois de um
`INVERSE`.
**Armadilhas:** nenhuma. Ver também INVERSE.

### NOT

**Sintaxe:** `NOT expr` — operador lógico.
**O que faz:** negação bit a bit, sobre o operando convertido para
inteiro de 16 bits. Sobre comparação, inverte o resultado.
**Exemplo:** `PRINT NOT 0;NOT -1` → `-1  0 `.
**Armadilhas:** `NOT 5` não é 0: é o complemento bit a bit de 5. Para
testar "diferente de zero" use a comparação direta, e para negar
condição composta, parênteses: `IF NOT (A=1) THEN ...`.

### ON

**Sintaxe:** `ON expr GOTO linha[,linha...]` ou
`ON expr GOSUB linha[,linha...]` — comando.
**O que faz:** desvia para a linha cuja posição na lista é o valor da
expressão, ou chama a sub-rotina correspondente.
**Exemplo:**

```basic
10 A=2:ON A GOTO 30,40
30 PRINT "UM":END
40 PRINT "DOIS"
```

→ `DOIS`.
**Armadilhas:** valor fracionário trunca. Zero, ou valor maior que o
tamanho da lista, continua no comando seguinte — aproveite para
tratar escolha inválida logo depois do `ON`. Valor negativo ou acima
de 255 dá erro `?PI`.

### OR

**Sintaxe:** `expr OR expr` — operador lógico.
**O que faz:** "ou" bit a bit entre os operandos convertidos para
inteiros de 16 bits. Combinando comparações, comporta-se como o "ou"
da lógica comum.
**Exemplo:** `PRINT (12 OR 10)` → ` 14 `. Em decisão:
`IF E=1 OR E=2 THEN PRINT "VALIDO"`.
**Armadilhas:** os dois lados são sempre avaliados, como no `AND`.
Como máscara de bits, é o jeito de ligar bits; para desligar, combina
com `AND` e `NOT`.

### OUT

**Sintaxe:** `OUT porta,valor` — comando.
**O que faz:** escreve um byte na porta de entrada e saída indicada.
**Exemplo:** `OUT 128,PEEK(245)` regrava na porta de vídeo o valor
que o BASIC mantém guardado como sombra dela, sem mudar o modo de
tela.
**Armadilhas:** escrever na porta de vídeo por fora dos comandos
gráficos dessincroniza o que o BASIC pensa que a tela é. Porta e
valor fora de 0 a 255 são truncados para byte. Ver também INP e WAIT.

---

### PEEK

**Sintaxe:** `PEEK(endereco)` — função numérica.
**O que faz:** lê o byte guardado no endereço de memória indicado e
devolve seu valor, de 0 a 255. O endereço é considerado módulo
65536.
**Exemplo:** `PRINT PEEK(244);PEEK(262)` → ` 1  255 ` com o bip de
tecla ligado e a máquina em modo BASIC.
**Armadilhas:** ler é seguro em qualquer endereço; o perigo está no
`POKE`. Os endereços que importam ao programador BASIC estão no
Apêndice C. Dois deles fazem o papel da leitura instantânea de
teclado que outras máquinas chamam de `INKEY$`, função que não existe
nesta ROM: `PEEK(285)` diferente de zero indica tecla pressionada
agora, e `PEEK(283)` guarda o código da última tecla detectada.

```basic
10 I$=""
20 IF PEEK(285) THEN I$=CHR$(PEEK(283))
30 IF I$="Q" THEN END
40 IF I$<>"" THEN PRINT "TECLA: ";I$
50 GOTO 10
```

### PLOT

**Sintaxe:** `PLOT x,y`, `PLOT x1,y1 TO x2,y2 [TO ...]` ou
`PLOT TO x,y` — comando gráfico.
**O que faz:** acende um ponto com a cor atual; com `TO`, traça
linhas ligando os pontos em sequência; `PLOT TO x,y` continua do
último ponto traçado. Coordenadas conforme o modo: `GR` x 0–127,
y 0–63; `GR6` x 0–127, y 0–191; `HGR`/`HGR2` x 0–255, y 0–191.
**Exemplo:** `GR:COLOR=3:PLOT 10,10 TO 60,10 TO 60,50` traça um
"degrau" em vermelho. Volte com `TEXT`.
**Armadilhas:** em modo `TEXT`, erro `?TI`; coordenada fora da faixa
do modo, erro `?PI`; coordenada fracionária trunca. Origem no canto
superior esquerdo e y crescendo para baixo. Ver também UNPLOT, DRAW,
SET e CIRCLE.

### POKE

**Sintaxe:** `POKE endereco,valor` — comando.
**O que faz:** escreve um byte no endereço de memória indicado.
**Exemplo:** `POKE 12288,65:PRINT PEEK(12288)` → ` 65 `.
**Armadilhas:** sem validação além do truncamento para 16 bits no
endereço e para byte no valor — a responsabilidade é do programador.
`POKE` em ROM não faz nada; `POKE` em variável de sistema faz o que
ela manda, com o risco correspondente. Em especial, `POKE 262,0`
muda o modo da máquina e quebra editor e `INPUT`: não é atalho para
nada. Para o bip de tecla, `BEEP`/`NOBEEP`. Ver também PEEK e o
Apêndice C.

### POS

**Sintaxe:** `POS(0)` — função numérica.
**O que faz:** devolve a coluna atual de saída, isto é, onde o
próximo caractere impresso vai cair. O argumento é só um
sinalizador.
**Exemplo:** `PRINT "ABC";POS(0)` → `ABC 3 `.
**Armadilhas:** a coluna conta a partir de 0 neste retorno, enquanto
`TAB(n)` conta a partir de 1. Confira a convenção antes de misturar
os dois no mesmo cálculo de alinhamento.

### PR#

**Sintaxe:** `PR#0`, `PR#1` ou `PR#2` — comando.
**O que faz:** escolhe o destino da saída: `PR#0` só tela, `PR#1` só
impressora, `PR#2` tela e impressora. Vale para `PRINT` e `LIST`.
**Exemplo:** `PR#0:PRINT "SO NA TELA"`. Com impressora ligada,
`PR#2` manda a mesma saída para os dois destinos.
**Armadilhas:** valor acima de 2 dá erro `?PI`. `PR#1` e `PR#2`
voltam sozinhos para a tela quando o prompt reaparece. Sem impressora
ligada, a espera tem limite de tempo e o programa segue, em vez de
travar para sempre.

### PRINT

**Sintaxe:** `PRINT [item[;ou,item...][;ou,]]` — comando.
**O que faz:** imprime expressões numéricas, strings e resultados de
funções. Ponto e vírgula cola o item seguinte; vírgula avança ao
próximo campo de 14 caracteres; terminar a lista com `;` ou `,`
suprime a quebra de linha. `PRINT` sozinho imprime linha em branco.
Dentro da lista cabem as cláusulas `TAB(n)`, `SPC(n)` e `VTAB(n)`.
**Exemplo:** `PRINT "A=";6*7` → `A= 42 `.
**Armadilhas:** número positivo ganha espaço antes e depois; string
não ganha nenhum — o espaço de separação em frase montada precisa
estar dentro das aspas. Em modo gráfico, `PRINT` escreve por cima do
desenho de forma ilegível: texto pede `TEXT`. Não existe `?` como
abreviatura de `PRINT` nesta máquina. Destino da saída é o do `PR#`.
Ver também TAB, SPC e VTAB.

### READ

**Sintaxe:** `READ var[,var...]` — comando.
**O que faz:** distribui às variáveis, na ordem, os próximos valores
guardados nas linhas `DATA` do programa.
**Exemplo:**

```basic
10 READ A,B:PRINT A+B
20 DATA 20,22
```

→ ` 42 `.
**Armadilhas:** ler além do último `DATA` dá erro `?FD`. O tipo do
valor precisa casar com o da variável: texto em variável numérica dá
erro de tipo. `RESTORE` rebobina a leitura. Ver também DATA e
RESTORE.

### REM

**Sintaxe:** `REM comentario` — linha de programa.
**O que faz:** comentário: tudo até o fim da linha é ignorado na
execução e aparece no `LIST`.
**Exemplo:**

```basic
10 REM COMENTARIO
20 PRINT "OK"
```

**Armadilhas:** o comentário consome o resto da linha, inclusive
comandos depois de `:` — eles viram texto do comentário e não
executam. Comente o porquê, não o óbvio.

### RESTORE

**Sintaxe:** `RESTORE` ou `RESTORE linha` — comando.
**O que faz:** rebobina a leitura de `DATA` para o início, ou para o
`DATA` da linha indicada em diante, permitindo reler a mesma tabela.
**Exemplo:**

```basic
10 READ A:RESTORE:READ B:PRINT A;B
20 DATA 7
```

→ ` 7  7 `.
**Armadilhas:** linha indicada inexistente dá erro `?LI`. Sem
`RESTORE`, uma segunda passagem de `READ` sobre a mesma tabela
estoura o fim dos dados com erro `?FD`. Ver também DATA e READ.

### RETURN

**Sintaxe:** `RETURN` — comando.
**O que faz:** encerra a sub-rotina e devolve a execução ao comando
seguinte ao `GOSUB` que a chamou.
**Exemplo:**

```basic
10 GOSUB 30:END
30 PRINT "SUB":RETURN
```

**Armadilhas:** `RETURN` executado sem `GOSUB` correspondente dá erro
`?RG` — quase sempre porque a execução caiu na sub-rotina por falta
do `END` separando o trecho principal. Ver também GOSUB.

### RIGHT$

**Sintaxe:** `RIGHT$(a$,n)` — função de string.
**O que faz:** devolve os n últimos caracteres da string.
**Exemplo:** `PRINT RIGHT$("ABCDEF",2)` → `EF`.
**Armadilhas:** pedir mais do que a string tem devolve a string
inteira; n igual a zero devolve string vazia. Ver também LEFT$ e
MID$.

### RND(x)

**Sintaxe:** `RND(expr)` — função numérica.
**O que faz:** devolve número pseudoaleatório entre 0 (inclusive) e 1
(exclusive). O sinal do argumento comanda: positivo gera o próximo
número da sequência; negativo ressemeia a sequência e devolve sempre
o mesmo valor para a mesma semente; zero repete o último número
gerado.
**Exemplo:** `PRINT INT(RND(1)*6)+1` sorteia um dado de 1 a 6. A
receita geral para inteiro de 1 a N é `INT(RND(1)*N)+1`.
**Armadilhas:** a sequência é pseudoaleatória: sem ressemeadura, cada
execução continua a sequência de onde parou. Ressemear com o mesmo
valor negativo reproduz a mesma sequência — útil para depurar jogo,
péssimo para sortear de verdade. Não use `RND(0)` esperando número
novo: ele repete o anterior.

### RUN

**Sintaxe:** `RUN` ou `RUN linha` — comando direto.
**O que faz:** executa o programa do início, ou da linha indicada,
limpando as variáveis antes.
**Exemplo:** `RUN` executa do início; `RUN 100` começa na linha 100.
**Armadilhas:** variáveis são limpas a cada `RUN`: valor guardado em
sessão anterior de depuração não sobrevive. Linha indicada
inexistente dá erro `?LI`.

### SAVE

**Sintaxe:** `SAVE nome` ou `SAVE* matriz` — comando.
**O que faz:** `SAVE nome` grava o programa na fita com nome de até
cinco caracteres, que será a chave de busca do `LOAD`. `SAVE* matriz`
grava só os dados de uma matriz numérica dimensionada — repare no
espaço depois do asterisco.
**Exemplo:** com RECORD+PLAY apertados antes do RETURN, `SAVE JOGO`
grava o programa; matriz se grava com o `DIM` feito e `SAVE*` dela
numa linha própria.
**Armadilhas:** aperte RECORD+PLAY **antes** de dar o comando e espere
o `OK` antes de parar o gravador. Nome é guardado e comparado nos
cinco primeiros caracteres. `SAVE` consome o resto da linha. Matriz
de strings não é aceita no `SAVE*`. Grave duas cópias de tudo que
importa. Ver também LOAD, TLOAD e TSAVE.

### SET

**Sintaxe:** `SET x,y` — comando gráfico.
**O que faz:** redefine o ponto de partida gráfico para (x,y), sem
desenhar. O próximo `PLOT TO` ou `DRAW` parte daí.
**Exemplo:** `GR:COLOR=3:SET 64,32:PLOT TO 127,63` traça do ponto
(64,32) até (127,63). Volte com `TEXT`.
**Armadilhas:** coordenadas valem pelas faixas do modo gráfico atual;
em `TEXT`, erro `?TI`. Ver também PLOT e DRAW.

### SGN(x)

**Sintaxe:** `SGN(expr)` — função numérica.
**O que faz:** devolve o sinal de x: -1 se negativo, 0 se zero, 1 se
positivo.
**Exemplo:** `PRINT SGN(-9);SGN(0);SGN(9)` → `-1  0  1 `.
**Armadilhas:** nenhuma. Peça útil em truncamento em direção a zero e
em inverter direção de movimento conforme o sinal.

### SIN(x)

**Sintaxe:** `SIN(expr)` — função numérica.
**O que faz:** seno de x, com x em radianos.
**Exemplo:** `PRINT SIN(0)` → ` 0 `.
**Armadilhas:** radianos, não graus. Argumento de módulo enorme perde
a parte fracionária na redução de faixa e o resultado deixa de
significar qualquer coisa. Ver também COS, TAN e ATN.

### SLOW

**Sintaxe:** `SLOW` — comando.
**O que faz:** insere pausa breve entre comandos, para acompanhar
listagem e depurar passo a passo. `FAST` cancela. O estado fica no
endereço 864.
**Exemplo:** `SLOW:PRINT PEEK(864):FAST:PRINT PEEK(864)` imprime
` 1 ` e depois ` 0 `.
**Armadilhas:** em `SLOW`, segurar a barra de espaço não freia mais —
já está lento. Lembre de voltar com `FAST` antes de entregar o
programa ao usuário. Ver também FAST.

### SOUND

**Sintaxe:** `SOUND nota,duracao,canal` — comando.
**O que faz:** toca uma nota num dos três canais de som. A nota é um
código de 0 a 255 cobrindo 96 notas em oito oitavas — códigos maiores,
notas mais altas; cada oitava soma 12 códigos. A duração vai de 0
(curta) a 255 (longa); o canal, de 1 a 3. O canal deve ter sido
preparado com `TEMPO`.
**Exemplo:** `TEMPO 100,2,1:SOUND 87,15,1` toca uma nota no canal 1.
Na região dos exemplos usuais, 80, 82, 84, 85, 87, 89 e 91 sobem uma
escala maior.
**Armadilhas:** argumento fora da faixa dá erro `?PI`. Notas em
sequência sem pausa se atropelam: intercale laço vazio de espera
entre elas, ajustando o andamento junto com o compasso do `TEMPO`.
Ver também TEMPO.

### SPC

**Sintaxe:** `SPC(n)` — cláusula dentro do `PRINT`.
**O que faz:** imprime n espaços.
**Exemplo:** `PRINT "A";SPC(5);"B"` imprime A, cinco espaços e B.
**Armadilhas:** n negativo dá erro `?PI`. Para alinhar à direita,
combine com `LEN`: `SPC(32-LEN(NM$))` antes do nome. Ver também TAB
e VTAB.

### SQR(x)

**Sintaxe:** `SQR(expr)` — função numérica.
**O que faz:** raiz quadrada de x.
**Exemplo:** `PRINT SQR(144)` → ` 12 `.
**Armadilhas:** é `SQR`, não `SQRT` — `SQRT` não existe nesta ROM e
dá erro de sintaxe. x negativo dá erro `?PI`; confira o domínio
antes quando x vier de conta que pode negativar por arredondamento.

### STEP

**Sintaxe:** cláusula do `FOR`: `FOR var=inicio TO fim STEP passo`.
**O que faz:** define de quanto a variável de controle avança a cada
volta. Sem `STEP`, o passo é 1. Pode ser fracionário ou negativo
(contagem regressiva).
**Exemplo:** `FOR I=10 TO 0 STEP -5:PRINT I;:NEXT I` → ` 10  5  0 `.
**Armadilhas:** `STEP 0` é laço infinito. Passo fracionário acumula
erro de arredondamento e pode dar uma volta a mais ou a menos. Ver
também FOR.

### STOP

**Sintaxe:** `STOP` — comando.
**O que faz:** pausa o programa mostrando `PAUSA EM n`, com as
variáveis preservadas para exame em modo direto. `CONT` retoma.
**Exemplo:**

```basic
10 PRINT "ANTES":STOP
20 PRINT "DEPOIS"
```

Com `RUN`, pausa na linha 10; `CONT` imprime `DEPOIS`.
**Armadilhas:** editar o programa durante a pausa invalida o `CONT`.
`STOP` esquecido dentro de programa entregue ao usuário é pausa sem
explicação: retire os de depuração antes de gravar a versão final.
Ver também CONT.

### STR$(x)

**Sintaxe:** `STR$(expr)` — função de string.
**O que faz:** devolve o número x como string, no mesmo formato do
`PRINT`, inclusive o espaço inicial dos positivos.
**Exemplo:** `PRINT STR$(42)+"!"` → ` 42!`.
**Armadilhas:** o espaço inicial viaja junto: `"PONTOS:"+STR$(P)`
produz espaço entre os dois-pontos e o número. Se o espaço
incomodar, recorte com `MID$` a partir da posição 2 para positivos.
É a ponte para montar mensagem com número no meio. Ver também VAL.

### TAB

**Sintaxe:** `TAB(n)` — cláusula dentro do `PRINT`.
**O que faz:** avança a saída até a coluna n, contando a partir de 1.
Se a coluna já passou, avança até a mesma coluna da linha seguinte.
**Exemplo:** `PRINT TAB(5);"X"` põe o X na coluna 5.
**Armadilhas:** `TAB(0)` dá erro `?PI` — a contagem começa em 1.
Não confundir com `POS`, que devolve a coluna contando de 0. Ver
também SPC e VTAB.

### TAN(x)

**Sintaxe:** `TAN(expr)` — função numérica.
**O que faz:** tangente de x, com x em radianos.
**Exemplo:** `PRINT TAN(0)` → ` 0 `.
**Armadilhas:** perto de π/2 e múltiplos ímpares, a tangente explode
e pode dar erro de divisão por zero ou de estouro. Ver também SIN,
COS e ATN.

### TEMPO

**Sintaxe:** `TEMPO envelope,compasso,canal` — comando.
**O que faz:** prepara um canal de som: o envelope (0 a 255) molda o
volume da nota, com valor menor dando ciclo mais curto; o compasso
(0 a 3) regula a velocidade geral, de rápido a lento; o canal é 1, 2
ou 3. Prepare cada canal uma vez, salvo para mudar o compasso.
**Exemplo:** `TEMPO 100,2,1:SOUND 87,15,1` prepara o canal 1 e toca
uma nota.
**Armadilhas:** compasso ou canal fora da faixa dá erro `?PI`. Tocar
em canal não preparado produz resultado imprevisível: prepare antes
da primeira nota de cada canal. Ver também SOUND.

### TEXT

**Sintaxe:** `TEXT` — comando.
**O que faz:** volta ao modo texto comum de 32 colunas por 16 linhas,
saindo de qualquer modo gráfico ou de texto largo.
**Exemplo:** `TEXT:PRINT "TEXTO"` volta ao texto e escreve.
**Armadilhas:** o desenho gráfico se perde na troca de modo; não há
como "guardar" a tela gráfica enquanto se escreve texto. Planeje a
alternância: instruções em texto, desenho em gráfico, resultado em
texto.

### THEN

**Sintaxe:** cláusula do `IF`: `IF condicao THEN linha|comando`.
**O que faz:** separa a condição do que executar quando ela é
verdadeira.
**Exemplo:** `IF 2>1 THEN PRINT "SIM"` → `SIM`.
**Armadilhas:** tudo depois do `THEN` na linha pertence ao `IF`,
inclusive comandos após `:`. Não existe `ELSE`. Ver também IF.

### TLOAD

**Sintaxe:** `TLOAD` — comando.
**O que faz:** carrega da fita um bloco de código de máquina e o
executa a partir do endereço 512, no modo de jogo da máquina. É o
caminho dos jogos e programas em assembly gravados em fita.
**Exemplo:** com a fita do jogo rebobinada e PLAY apertado, digite
`TLOAD`: o bloco carrega e executa.
**Armadilhas:** o bloco assume a máquina; retorno ao BASIC ao fim do
jogo não é garantido pelo bloco, mas SHIFT+RESET volta ao BASIC
preservando o programa que estava na memória. A contraparte de
gravação é o comando novo `TSAVE`. Ver também TSAVE, LOAD e SAVE.

### TO

**Sintaxe:** cláusula do `FOR` (`FOR var=inicio TO fim`) e do `PLOT`
(`PLOT x1,y1 TO x2,y2`).
**O que faz:** no `FOR`, marca o limite da contagem; no `PLOT`, liga
os pontos da polilinha.
**Exemplo:** `FOR I=1 TO 3:PRINT I;:NEXT I` → ` 1  2  3 `.
**Armadilhas:** é palavra reservada: nome de variável não pode
começar com ela — `TOTAL` não é variável, é `TO` seguido de `TAL`.
Ver também FOR e PLOT.

### TROF / TRON

**Sintaxe:** `TRON` liga o rastreio; `TROF` desliga — comandos.
**O que faz:** com o rastreio ligado, cada linha executada é mostrada
entre colchetes, `[linha]`, antes de executar. É ferramenta de
depuração para descobrir por onde a execução realmente passa.
**Exemplo:**

```basic
10 TRON
20 PRINT "X"
30 TROF
```

Com `RUN`, sai `[10][20]X` e `[30]`.
**Armadilhas:** a saída fica ilegível para o usuário final: desligue
com `TROF` e retire os dois comandos antes de entregar o programa.

### TSAVE ★ NOVO

**Sintaxe:** `TSAVE "nome",endereco,tamanho` — comando.
**O que faz:** grava um trecho de memória na fita, no mesmo formato
que o `TLOAD` lê: nome, endereço de carga e dados. É a contraparte de
gravação do `TLOAD`, para guardar rotina ou jogo em código de máquina
e trazê-lo de volta executando.
**Exemplo:** com RECORD+PLAY apertados antes do RETURN,
`TSAVE "JOGO",512,2048` grava 2048 bytes a partir do endereço 512
com o nome `JOGO`; depois, `TLOAD` carrega e executa esse bloco.
**Armadilhas:** o nome é literal entre aspas, de 1 a 12 caracteres —
sem aspas, vazio ou maior dá erro de sintaxe; não aceita variável nem
expressão de string. Endereço e tamanho são expressões numéricas,
com endereço de 256 para cima, tamanho maior que zero e fim do bloco
antes do endereço 49152, onde começa a ROM; fora disso, erro `?PI` e
nada é gravado. O `TSAVE` encerra a linha: nada pode vir depois dele,
nem após `:`. É palavra reservada.

### UNDRAW / UNPLOT

**Sintaxe:** `UNDRAW dx,dy`; `UNPLOT x,y`, `UNPLOT x1,y1 TO x2,y2`,
`UNPLOT TO x,y` — comandos gráficos.
**O que faz:** apagam, voltando ao fundo, a linha relativa (`UNDRAW`)
ou o ponto e a polilinha (`UNPLOT`), com as mesmas formas e regras
do `DRAW` e do `PLOT`.
**Exemplo:** `GR:COLOR=3:PLOT 10,10 TO 60,10:UNPLOT 60,10` traça o
segmento e apaga o ponto final. Volte com `TEXT`.
**Armadilhas:** apagar com `UNPLOT`/`UNDRAW` restaura o fundo; apagar
desenhando com a cor 0 produz o mesmo efeito visual nos modos
coloridos e é a técnica usual de animação. Em `TEXT`, erro `?TI`;
fora da faixa, `?PI`.

### USR(x)

**Sintaxe:** `USR(expr)` — função numérica.
**O que faz:** chama rotina em linguagem de máquina apontada por um
vetor em memória, passando o argumento e devolvendo um número, como
uma função sua escrita em código de máquina.
**Exemplo:** sem rotina instalada, `PRINT USR(7)` dá erro `?PI` — é o
comportamento esperado até o vetor apontar para uma rotina válida,
instalada com `POKE`s por quem trabalha em código de máquina.
**Armadilhas:** o vetor nasce apontando para a rotina de erro; chamar
sem instalar é erro, não travamento. Instalar vetor errado, sim, é
travamento. Ver também CALL.

### VAL(a$)

**Sintaxe:** `VAL(a$)` — função numérica.
**O que faz:** lê um número do início da string e para no primeiro
caractere que não faz parte do número. Aceita sinal e parte
fracionária.
**Exemplo:** `PRINT VAL("42ABC");VAL("ABC");VAL("-3.5X")` →
` 42  0 -3.5`.
**Armadilhas:** texto sem número no começo vale zero, sem erro —
cômodo para entrada tolerante, perigoso quando zero não é resposta
aceitável: confira o primeiro caractere antes. Expoente absurdo no
texto dá erro de estouro, em vez de dar a volta silenciosamente. Ver
também STR$.

### VTAB

**Sintaxe:** `VTAB(n)` — cláusula dentro do `PRINT`.
**O que faz:** posiciona a saída na linha n da tela de texto (0 a 15),
preservando a coluna atual.
**Exemplo:** `HOME:PRINT VTAB(12);"LINHA 12"` escreve na linha 12.
**Armadilhas:** a linha conta de 0, enquanto `TAB` conta a coluna de
1. Combinado com `TAB`, posiciona texto em qualquer célula da tela —
a base de tela de apresentação e de jogo em modo texto. Ver também
TAB e SPC.

### WAIT

**Sintaxe:** `WAIT porta,mascara` ou `WAIT porta,mascara,xor` —
comando.
**O que faz:** espera até que os bits da máscara na porta indicada
fiquem ativos; com o terceiro argumento, espera sobre o valor da
porta combinado por ou-exclusivo com ele.
**Exemplo:** a forma é `WAIT 128,128`, que espera o bit alto da porta
de vídeo subir. Não execute sem saber que esse bit sobe: ver
armadilhas.
**Armadilhas:** **não tem limite de tempo**. Porta ou máscara errada
é travamento permanente, do qual só se sai com reset. Só use com
periférico concreto e condição conhecida. Ver também INP e OUT.

### WIDTH

**Sintaxe:** `WIDTH n` — comando.
**O que faz:** define a largura da linha de saída, isto é, em que
coluna o `PRINT` quebra automaticamente para a linha seguinte.
**Exemplo:** `WIDTH 29:PRINT "LINHA CURTA"` passa a quebrar a saída
em 29 colunas — útil se a TV corta a direita da tela; `WIDTH 32`
volta à largura cheia do texto comum.
**Armadilhas:** o valor é validado de 1 até a largura da tela; fora
disso, erro `?PI`. `WIDTH` não ativa modo de texto nenhum: quem ativa
os modos largos é o `COLUMN`. Ver também COLUMN.

---

## Apêndice A — Códigos de erro

Erro em modo direto aparece como `?XX ERRO`; em programa, como
`?XX ERRO EM n`, com o número da linha onde a execução parou. São 19
códigos:

| Código | Significado | Causas típicas |
|---|---|---|
| `?NF` | `NEXT` sem `FOR` | `NEXT` solto; variável de laço reusada por dentro |
| `?SN` | erro de sintaxe | comando malformado; nome começando com palavra reservada; nome do `TSAVE` sem aspas, vazio ou com mais de 12 caracteres; comando depois do `TSAVE` na mesma linha |
| `?RG` | `RETURN` sem `GOSUB` | `RETURN` solto ou queda dentro de sub-rotina |
| `?FD` | fim dos dados | `READ` além do último `DATA` |
| `?PI` | parâmetro inválido | coordenada, cor, canal ou porta fora da faixa; `SQR`/`LOG` fora do domínio; `TAB(0)`; `USR` sem rotina; `PR#` acima de 2; `WIDTH` fora da tela; `TSAVE` com endereço menor que 256, tamanho zero ou fim na ROM |
| `?SE` | estouro numérico | número além de aproximadamente 1,7×10³⁸; expoente absurdo |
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

Mensagens que não são erro: `OK` é o prompt, esperando comando;
`PAUSA EM n` indica pausa por `STOP` ou `^C`, retomável com `CONT`;
`?REENTRE DADOS` pede o dado de novo num `INPUT` com dado inválido;
`?IGNOROU EXTRA` avisa dado sobrando no `INPUT`; e o pedido de
rebobinar a fita e apertar PLAY é o cassete esperando a fita certa.

Método rápido diante de um erro: leia o código e a linha, liste a
linha com `LIST`, examine as variáveis suspeitas com `PRINT` em modo
direto (elas sobrevivem ao erro) e desconfie, nesta ordem, de nome de
variável colidindo nas duas primeiras letras, variável zerada por
erro de digitação, laço que não atualiza a variável testada, resto de
linha pertencendo ao `IF` sem você querer, matriz sem `DIM` e espaço
de strings pequeno demais.

## Apêndice B — Palavras reservadas

São 104 palavras-chave: as 96 originais, sem alteração, mais as 8
novas da ROM A. Nome de variável não pode começar com nenhuma delas.

**Comandos originais (54):**
`END` `FOR` `NEXT` `DATA` `EXIT` `INPUT` `DIM` `READ` `LET` `GOTO`
`RUN` `IF` `RESTORE` `GOSUB` `RETURN` `REM` `STOP` `OUT` `ON` `HOME`
`WAIT` `DEF` `POKE` `PRINT` `PR#` `SOUND` `GR` `HGR` `COLOR` `TEXT`
`PLOT` `TRO` `UNPLOT` `SET` `CALL` `DRAW` `UNDRAW` `TEMPO` `WIDTH`
`CONT` `LIST` `CLEAR` `LOAD` `SAVE` `NEW` `TLOAD` `COLUMN` `AUTO`
`FAST` `SLOW` `EDIT` `INVERSE` `NORMAL` `DEBUG`

**Cláusulas e operadores originais (18):**
`TAB(` `TO` `FN` `SPC(` `THEN` `NOT` `STEP` `VTAB(` `+` `-` `*` `/`
`^` `AND` `OR` `>` `=` `<`

**Funções originais (24):**
`SGN` `INT` `ABS` `USR` `FRE` `INP` `POS` `SQR` `RND` `LOG` `EXP`
`COS` `SIN` `TAN` `ATN` `PEEK` `LEN` `STR$` `VAL` `ASC` `CHR$`
`LEFT$` `RIGHT$` `MID$`

**Comandos novos da ROM A (8) ★**, cada um com código interno próprio
acrescentado sem alterar os 96 originais:

| Código | Palavra | Uso |
|---|---|---|
| `$E0` | `CIRCLE` | `CIRCLE x,y,r` |
| `$E1` | `BEEP` | liga o bip de tecla |
| `$E2` | `NOBEEP` | desliga o bip de tecla |
| `$E3` | `GR6` | gráfico colorido 128×192 |
| `$E4` | `COLOR2` | `COLOR2=n`, segunda paleta |
| `$E5` | `HGR2` | alta resolução preto e verde |
| `$E6` | `CLEAR2` | `CLEAR` mais inteiros exatos via fita |
| `$E7` | `TSAVE` | `TSAVE "nome",endereco,tamanho` |

Observações:

- Como as oito são reservadas, nenhuma serve como nome de variável
  nem no início de um nome. Programa antigo com variável chamada
  `CIRCLE` ou `BEEP` precisa renomear a variável para rodar nesta
  ROM.
- `CLEAR25` é lido como `CLEAR2` seguido de 5 (espaço de strings 5);
  `CLEAR 25`, com espaço, é o `CLEAR` comum com 25.
- `TRON` e `TROF` são o token `TRO` seguido de `N` ou `F`; digite por
  extenso.
- `COLUMN` já era comando original; os modos de texto largos que ele
  ativa são o acréscimo, com código carregado de fita.
- Não existem nesta ROM: `ELSE`, `INKEY$`, `SCRN`, `SQRT` e `?` como
  abreviatura de `PRINT`. Não há abreviatura de comando por três
  letras.

## Apêndice C — Endereços úteis e tabelas

### Endereços para PEEK e POKE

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

Leitura instantânea de teclado, o equivalente ao `INKEY$` de outras
máquinas, monta-se com 285 e 283 — ver o verbete PEEK. Não use
`POKE 262,0` como atalho: muda o modo da máquina, desliga o bip e
quebra editor e `INPUT`.

### Operadores e ordem de avaliação

Da maior para a menor prioridade; empate resolve da esquerda para a
direita.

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

Exemplo: `PRINT (12 AND 10);(12 OR 10);NOT 0` → ` 8  14 -1 `.
Comparação encadeada é aritmética, não lógica: `1<2<3` vale -1 e
`3>2>1` vale 0, porque a primeira comparação produz -1 ou 0 e esse
valor entra na segunda. Escreva as duas comparações ligadas por
`AND` quando quiser o sentido matemático.

### Modos de tela

| Comando | Tela | Cores | Coordenadas |
|---|---|---|---|
| `TEXT` | 32×16 caracteres | — | — |
| `GR` | 128×64 | 4 | x 0–127, y 0–63 |
| `GR6` ★ | 128×192 | 4 | x 0–127, y 0–191 |
| `HGR` | 256×192 | preto e branco | x 0–255, y 0–191 |
| `HGR2` ★ | 256×192 | preto e verde | x 0–255, y 0–191 |

Origem (0,0) no canto superior esquerdo, x para a direita, y para
baixo. Entrar em modo gráfico limpa a tela. Não há janela de texto
reservada nos modos gráficos.

### Paletas de cor

| Índice | `COLOR=n` (paleta 1) | `COLOR2=n` ★ (paleta 2) |
|---:|---|---|
| 0 | verde | bege |
| 1 | amarelo | ciano |
| 2 | azul | magenta |
| 3 | vermelho | laranja |

O que fica guardado na memória de vídeo é só o índice; trocar de
paleta recolore a tela inteira sem redesenhar.

### Memória, em resumo

São 16 KiB de RAM e 16 KiB de ROM. Ao ligar, o banner anuncia 14618
bytes e `FRE(0)` sem programa marca 14614. O programa BASIC, as
variáveis, as matrizes e as strings dividem a RAM com a memória de
vídeo dos modos gráficos; os blocos de fita dos recursos novos, quando
ativados, moram na memória alta e reduzem o espaço livre. A fita
cassete é o único armazenamento: programa com `SAVE`/`LOAD`, dados de
matriz com `SAVE*`/`LOAD*`, bloco de máquina com `TSAVE`/`TLOAD`.

---

*Dicionário do BASIC do MC-1000A — Preparado por Marcelo Coelho Silva.*
