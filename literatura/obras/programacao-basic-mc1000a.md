# Programação BASIC no MC-1000A

*Um curso prático para o CCE MC-1000 com a ROM A*

Preparado por Marcelo Coelho Silva

---

## Antes de começar

Este livro ensina a programar em BASIC no CCE MC-1000 equipado com a
ROM A, aquela que ao ligar anuncia na tela:

```
MC-1000A CCE COLOR COMPUTER
14618 BYTES
OK
```

O número 14618 é a quantidade de bytes livres para o seu programa e
para as variáveis dele, numa máquina de 16 KiB de memória RAM. É
pouco para os padrões de hoje e é exatamente aí que mora a graça:
com dezesseis mil bytes, cada linha precisa merecer o lugar que
ocupa, e o programador aprende depressa a pensar antes de digitar.

O método do livro é simples. Cada capítulo apresenta uma ideia nova,
mostra programas curtos que você pode digitar e executar na hora e
termina com exercícios. Não pule os exercícios: ler sobre laços não
ensina laços; escrever três laços seguidos, sim. Quando um programa
der erro — e vai dar —, leia a mensagem antes de corrigir. As
mensagens de erro desta máquina são curtas, de duas letras, mas dizem
muito a quem aprende a lê-las. O Capítulo 14 trata só delas.

Três convenções valem para o livro inteiro:

1. **Listagens** aparecem em blocos próprios, sempre em maiúsculas e
   sem acentos, porque é assim que a máquina aceita o texto. Digite
   exatamente como está, linha por linha, apertando RETURN ao fim de
   cada uma.
2. **Comandos diretos** — aqueles que você digita sem número de linha
   e a máquina executa na hora, como `RUN` ou `LIST` — aparecem
   mencionados no texto ou logo depois da listagem.
3. Quando uma saída esperada importa, ela vem descrita logo depois do
   programa. Repare que número impresso ganha um espaço antes (se for
   positivo) e um depois. Isso é comportamento da máquina, não erro
   de digitação seu.

Uma última observação de escopo. A ROM A conhece alguns recursos que
dependem de blocos carregados de fita: inteiros exatos de 16 e 32
bits e modos de texto mais largos. Eles são mencionados no
Capítulo 13, para você saber que existem, mas **nenhum exemplo deste
livro depende deles**. Tudo o que você digitar aqui roda só com a
ROM A e a própria fita do programa, se você quiser gravá-lo.

### O que a ROM A tem de novo

Quem já conhece o MC-1000 original vai notar, ao longo do livro, os
acréscimos da ROM A. São oito comandos novos, cada um com seu código
interno próprio (tokens `$E0` a `$E7`), sem alterar nenhum dos 96
comandos originais:

| Comando novo | Para que serve |
|---|---|
| `GR6` | gráfico colorido de 128×192 pontos em 4 cores |
| `COLOR2=n` | segunda paleta de cores |
| `HGR2` | alta resolução 256×192 em preto e verde |
| `CIRCLE X,Y,R` | desenha um círculo de centro (X,Y) e raio R |
| `BEEP` / `NOBEEP` | liga e desliga o bip ao apertar tecla |
| `TSAVE` | grava um bloco de memória em fita |
| `CLEAR2` | ativa, via fita, os inteiros exatos (Capítulo 13) |

Além disso, uma tecla segurada durante a execução não congela mais o
programa — detalhe que muda a vida de quem escreve jogo em BASIC,
como veremos no Capítulo 7.

## Sumário

1. Ligando a máquina e conversando com ela
2. Números, contas e o comando PRINT
3. Guardando valores: variáveis e entrada de dados
4. Decidindo: comparações, IF e desvios
5. Repetindo: laços com FOR e NEXT
6. Organizando: sub-rotinas e dados no programa
7. Lendo o teclado sem parar o programa
8. Texto: strings e suas funções
9. Matrizes: muitos valores sob um nome só
10. Desenhando: gráficos, cores e círculos
11. Som: três canais e o bip de tecla
12. Guardando o trabalho: a fita cassete
13. Espiando a memória: PEEK, POKE e recursos de fita
14. Quando dá erro: diagnóstico e conserto
15. Projetos finais

---

## Capítulo 1 — Ligando a máquina e conversando com ela

### 1.1 O primeiro sinal de vida

Ligue o micro e a TV. A tela mostra o nome da ROM, a memória livre e
a palavra `OK`, com um cursor piscando logo abaixo. Esse `OK` é o
convite da máquina: ela está esperando uma ordem. Enquanto o cursor
pisca, tudo o que você digitar aparece na tela, e nada acontece até
você apertar **RETURN**, a tecla que entrega a linha ao interpretador
BASIC.

Digite o seguinte e aperte RETURN:

```basic
PRINT "OLA, MC-1000A"
```

A máquina responde imprimindo o texto entre aspas e devolve o `OK`.
Você acabou de executar um **comando direto**: uma instrução sem
número de linha, executada imediatamente e esquecida em seguida.
Comandos diretos servem para experimentar, fazer contas rápidas e
controlar a máquina (`RUN`, `LIST`, `NEW`).

Agora experimente uma conta:

```basic
PRINT 6*7
```

Sai ` 42 `, com um espaço de cada lado. O asterisco é multiplicação;
a barra `/` divide; o sinal `^` eleva a potência. Guarde isto: no
BASIC, `PRINT` seguido de uma expressão mostra o valor da expressão.
É a sua janela para dentro da máquina, e você vai usá-la o tempo
todo para conferir o que o programa está fazendo.

### 1.2 O teclado

O teclado do MC-1000 só escreve maiúsculas. Combinando **SHIFT** com
uma letra, você obtém de uma vez alguns dos comandos mais usados —
a legenda está impressa nas próprias teclas. Não é obrigatório usar
esse atalho: digitar o comando por extenso funciona igual, e neste
livro tudo vem por extenso.

Teclas que importam desde já:

- **RETURN** entrega a linha digitada.
- **RUBOUT** apaga o caractere à esquerda do cursor, enquanto você
  ainda está digitando a linha.
- **@** apaga a linha corrente inteira do buffer de digitação. A
  linha continua visível na tela, mas o que vale é o que você digitar
  depois.
- **CTRL** combinado a outra tecla produz controles. Neste livro,
  `^C` significa apertar CTRL e C juntos.
- Cada tecla apertada produz um bip curto. Se o bip incomodar, o
  comando `NOBEEP` o desliga e `BEEP` o religa — são comandos novos
  da ROM A, tratados em detalhe no Capítulo 11. Por enquanto, saiba
  que existem.

Durante a execução de um programa, três controles têm papel próprio:
`^C` interrompe, `^S` pausa até outra tecla ser apertada e solta, e a
barra de espaço freia a execução passo a passo. Voltaremos a eles.

### 1.3 Do comando direto ao programa

Um **programa** é uma sequência de instruções numeradas, guardadas na
memória para serem executadas depois, quantas vezes você quiser.
Digite:

```basic
NEW
10 PRINT "PRIMEIRA LINHA"
20 PRINT "SEGUNDA LINHA"
30 PRINT "TERCEIRA LINHA"
RUN
```

O `NEW`, direto, apaga qualquer programa anterior — crie o hábito de
começar todo programa novo com `NEW`, ou as linhas velhas se misturam
com as novas. As três linhas numeradas foram apenas guardadas; nada
aconteceu na tela além do eco da digitação. O `RUN` executou o
programa do início ao fim, na ordem dos números.

Repare nos números: 10, 20, 30. Numerar de dez em dez deixa espaço
para inserir linhas depois (15, 17, 25...) sem renumerar nada. É um
costume antigo e sábio. Os números podem ir de 0 a 65535 e podem ser
digitados fora de ordem: a máquina ordena sozinha. Experimente
digitar a linha 15 agora e rodar de novo:

```basic
15 PRINT "LINHA INSERIDA"
RUN
```

Para ver o que está guardado, use `LIST`. Para apagar uma linha,
digite só o número dela e aperte RETURN. Para corrigir uma linha,
redigite o número com o conteúdo certo: a versão nova substitui a
velha.

Várias instruções cabem numa mesma linha, separadas por dois-pontos:

```basic
10 PRINT "UM":PRINT "DOIS":PRINT "TRES"
```

Isso economiza memória e, às vezes, deixa o programa mais legível —
outras vezes, menos. Use com moderação: linha com seis comandos é
difícil de depurar. O limite é de 254 caracteres por linha digitada.

### 1.4 Comentários e fim de programa

A instrução `REM` (de *remark*, observação) faz a máquina ignorar o
resto da linha. Serve para anotar o que o programa faz:

```basic
10 REM PROGRAMA DE TESTE
20 PRINT "FUNCIONA"
```

O comentário aparece no `LIST`, mas não executa. Comentar bem é
presente para o seu eu de daqui a três meses, que não vai lembrar por
que aquela linha existe.

A instrução `END` encerra o programa. Sem ela, o programa termina ao
acabar a última linha, o que na maioria dos casos basta. O `END` se
torna importante quando há sub-rotinas depois do trecho principal
(Capítulo 6): ele impede que a execução "caia" nelas sem ser chamada.

### 1.5 Limpando a tela

`HOME` limpa a tela de texto e leva o cursor ao canto superior
esquerdo. Quase todo programa que conversa com o usuário começa com
ele:

```basic
10 HOME
20 PRINT "TELA LIMPA, COMECO NOVO"
RUN
```

A tela de texto tem 32 colunas por 16 linhas. Linhas de texto mais
compridas que 32 caracteres quebram automaticamente para a linha
seguinte. Tenha esse formato em mente ao montar mensagens: 32
colunas é pouco, e texto bem quebrado à mão lê melhor que texto
quebrado pela máquina.

### Exercícios do Capítulo 1

1. Escreva um programa que imprima seu nome, sua cidade e o ano, um
   por linha, começando com a tela limpa.
2. Digite as linhas fora de ordem (30, 10, 20), liste com `LIST` e
   confira a ordem guardada.
3. Insira uma linha 15 num programa existente, rode, apague a linha
   15 digitando só o número dela e rode de novo.
4. Junte três `PRINT` numa linha só, separados por `:`, e compare o
   `LIST` com a versão em três linhas.

---

## Capítulo 2 — Números, contas e o comando PRINT

### 2.1 Como a máquina guarda números

O número comum do BASIC é um número de ponto flutuante: guarda
valores de aproximadamente ±2,9×10⁻³⁹ até ±1,7×10³⁸, com cerca de
seis dígitos significativos impressos. Para a imensa maioria dos
programas — contas, contadores, coordenadas, preços — isso sobra.

Duas consequências práticas merecem atenção desde cedo:

- **Inteiros grandes perdem o rabo.** Acima de 16.777.216, nem todo
  inteiro é representável exatamente, e somar 1 pode mudar o valor de
  2 em 2. Quem precisa de inteiro exato gigante tem recurso próprio,
  carregado de fita (Capítulo 13); para o dia a dia, saiba do limite.
- **A impressão muda de formato.** Valores entre 0,01 e 999999 saem
  do jeito comum. Fora dessa faixa, a máquina usa notação científica:
  `1234567` imprime `1.23457E+06` e `0.00001` imprime `1E-05`. O
  `E+06` quer dizer "vezes dez elevado a seis".

Dividir por zero é erro (`?DZ ERRO`), inclusive `0/0`. Número grande
demais para a faixa também é erro (`?SE ERRO`). Número pequeno
demais, ao contrário, vira zero em silêncio.

### 2.2 Operadores e ordem das contas

Os operadores aritméticos são `+`, `-`, `*`, `/` e `^` (potência).
Quando vários aparecem na mesma expressão, a máquina resolve nesta
ordem: primeiro parênteses, depois potência, depois o sinal de
menos unário, depois multiplicação e divisão, por fim soma e
subtração. Empates se resolvem da esquerda para a direita.

```basic
PRINT 2+3*4
PRINT (2+3)*4
PRINT 2^10
PRINT 10/4
```

As respostas são 14, 20, 1024 e 2.5. Se a ordem natural não for a que
você quer, parênteses mandam — e parêntese a mais nunca fez mal a
ninguém. Na dúvida, parentize: o programa fica mais claro para quem
lê, e a máquina não cobra por isso.

Potência com base negativa só aceita expoente inteiro: `(-2)^3` vale
-8, mas pedir a raiz cúbica de -8 por `(-8)^(1/3)` dá erro de
parâmetro. Para raiz quadrada existe função própria, `SQR`, que
aparece no Capítulo 6.

### 2.3 PRINT com jeito: ponto e vírgula, vírgula, TAB

O `PRINT` aceita uma lista de itens. O separador entre eles decide o
espaçamento:

- **Ponto e vírgula (`;`)** cola o item seguinte logo após o anterior.
- **Vírgula (`,`)** avança até o próximo campo de 14 caracteres —
  ótimo para tabelas simples.
- Terminar a lista com `;` ou `,` **suprime a quebra de linha**: o
  próximo `PRINT` continua na mesma linha.
- `PRINT` sozinho imprime uma linha em branco.

```basic
10 PRINT "A=";6*7
20 PRINT "UM","DOIS","TRES"
30 PRINT "SEM QUEBRA ";
40 PRINT "CONTINUA AQUI"
50 PRINT
60 PRINT "DEPOIS DA LINHA EM BRANCO"
RUN
```

Repare na linha 30: o espaço dentro das aspas é o que separa as duas
frases na tela. Texto entre aspas sai exatamente como foi digitado,
espaços incluídos; número ganha um espaço antes (se positivo) e um
depois, sempre. É por isso que `PRINT "A=";6*7` mostra `A= 42 `, com
espaço entre o sinal de igual e o número.

Dentro do `PRINT` moram três cláusulas de posicionamento:

- `TAB(n)` avança até a coluna n, contando a partir de 1. `TAB(0)` é
  erro.
- `SPC(n)` imprime n espaços.
- `VTAB(n)` salta para a linha n da tela (0 a 15), mantendo a coluna.

```basic
10 HOME
20 PRINT TAB(10);"CENTRO"
30 PRINT "A";SPC(5);"B"
40 PRINT VTAB(12);"QUASE NO FIM DA TELA"
RUN
```

Combinando `HOME`, `TAB` e `VTAB`, você monta telas de apresentação
decentes sem nenhum gráfico. Guarde a técnica: ela volta nos
projetos finais.

### 2.4 Uma tabela de verdade

Juntando laço (que o Capítulo 5 explica direito) e vírgula, sai uma
tabela de multiplicação:

```basic
10 HOME
20 PRINT "N","N*N","N*N*N"
30 FOR N=1 TO 8
40 PRINT N,N*N,N*N*N
50 NEXT N
RUN
```

Não se preocupe ainda com o `FOR`/`NEXT`; repare no alinhamento que
a vírgula produz sem esforço nenhum. Tabela é o exemplo clássico de
saída que a vírgula resolve sozinha.

### Exercícios do Capítulo 2

1. Calcule, em modo direto, a área de um círculo de raio 5 usando
   3.14159 como aproximação de pi. Depois faça o mesmo guardando o
   raio numa linha de programa (o Capítulo 3 mostra como guardar).
2. Imprima os números de 1 a 5 separados por vírgula e depois
   separados por ponto e vírgula. Compare.
3. Monte uma tela com seu nome no centro aproximado, usando `HOME`,
   `VTAB` e `TAB`.
4. O que imprime `PRINT 1+2^3*2`? Confira sua previsão executando.

---

## Capítulo 3 — Guardando valores: variáveis e entrada de dados

### 3.1 Variáveis numéricas

Uma **variável** é um nome que guarda um valor. Atribuir é escrever o
nome, um sinal de igual e o valor:

```basic
10 RAIO=5
20 AREA=3.14159*RAIO*RAIO
30 PRINT "AREA=";AREA
RUN
```

A palavra `LET` pode aparecer antes (`LET RAIO=5`), mas é opcional e
quase ninguém a usa. O que importa é entender que o `=` da atribuição
não é uma igualdade matemática: é uma ordem de guardar. Por isso
`X=X+1` faz sentido perfeito em BASIC — pegue o valor atual de X,
some 1 e guarde de volta no mesmo lugar. Contadores vivem disso.

Regras de nome, para não tropeçar:

- O nome começa com letra e continua com letras e dígitos.
- **Só os dois primeiros caracteres importam.** `TOTAL`, `TO`... —
  cuidado: `TOTAL` nem sequer é nome válido, como veremos já. Mas
  `PRECO` e `PREFEITURA` começam com as mesmas duas letras, `PR`, e
  são **a mesma variável** para a máquina. Escolha nomes cujas duas
  primeiras letras já distingam o que cada um guarda: `PR` para
  preço, `QT` para quantidade, `NM` para nome.
- Nome não pode começar com palavra reservada da linguagem. `TOTAL=5`
  dá erro de sintaxe porque a máquina lê o comando `TO` seguido de
  `TAL`. O mesmo vale para os comandos novos: `BEEP=5` e `CIRCLE=5`
  não são variáveis, são comandos. A lista completa de palavras
  reservadas está no dicionário que acompanha este livro; por
  enquanto, se um nome der erro estranho, troque o nome.
- Variável nunca atribuída vale zero. Isso é cômodo e perigoso:
  errar uma letra no nome não dá erro, só usa outra variável zerada.
  Quando um programa der resultado absurdo, confira os nomes antes
  de qualquer outra coisa.

Não existe abreviatura de comando por três letras nesta máquina, nem
`?` no lugar de `PRINT`. Comando se escreve por extenso. Espaços, em
compensação, são em geral ignorados fora das aspas: `PRINT X` e
`PRINTX`... não, esse segundo é outra coisa (começa com palavra
reservada e vira erro). Mas `FOR I=1 TO 3` e `FORI=1TO3` funcionam
igualmente. Escreva com espaços, pela leitura; a máquina perdoa,
quem lê agradece.

### 3.2 Variáveis de texto

Nome terminado em `$` guarda texto — uma **string**, na terminologia
usual:

```basic
10 NM$="MARCELO"
20 CD$="VITORIA"
30 PRINT NM$;" MORA EM ";CD$
RUN
```

`NM$` e `NM` são variáveis diferentes: uma guarda texto, a outra,
número. Somar strings com `+` cola uma na outra:

```basic
10 A$="MC"
20 PRINT A$+"-1000A"
RUN
```

Imprime `MC-1000A`. Uma string guarda até 255 caracteres. Colar além
disso dá erro `?CL`. Misturar tipos — guardar texto em variável
numérica ou número em variável de texto — dá erro `?TI`. As funções
que fatiam e convertem strings são o assunto do Capítulo 8.

### 3.3 Perguntando ao usuário: INPUT

Programa que só imprime cansa depressa. O `INPUT` para a execução,
mostra um ponto de interrogação e espera o usuário digitar um valor
e apertar RETURN:

```basic
10 INPUT "QUAL A SUA IDADE";ID
20 PRINT "DAQUI A DEZ ANOS: ";ID+10
RUN
```

O texto entre aspas é o **prompt**, a pergunta mostrada antes da
espera; repare que ele vem seguido de ponto e vírgula, e a máquina
acrescenta o `?` dela. Sem prompt, sai só o `?`:

```basic
10 INPUT NM$
20 PRINT "OLA, ";NM$
RUN
```

Várias variáveis numa linha de `INPUT` pedem vários dados, separados
por vírgula na digitação:

```basic
10 INPUT "DOIS NUMEROS";A,B
20 PRINT "SOMA=";A+B;" PRODUTO=";A*B
RUN
```

Se o usuário digitar dados de menos, a máquina mostra outro `?`
pedindo o restante. Se digitar dados a mais, ela avisa
`?IGNOROU EXTRA` e segue. Se digitar texto onde se espera número, ela
mostra `?REENTRE DADOS` e pede de novo — comportamento corrigido na
ROM A; em vez de quebrar o programa por um erro de digitação, ela dá
outra chance. Apertar `^C` durante o `INPUT` aborta a execução.

`INPUT` só existe dentro de programa: digitado em modo direto, dá
erro `?DI`. Faz sentido — em modo direto, quem conversa com a máquina
é você, sem intermediário.

### 3.4 Um programa que conversa

Junte o que já sabe: tela limpa, pergunta, conta, resposta.

```basic
10 REM CONVERSOR DE TEMPERATURA
20 HOME
30 PRINT "CELSIUS PARA FAHRENHEIT"
40 INPUT "TEMPERATURA EM CELSIUS";C
50 F=C*9/5+32
60 PRINT C;" C = ";F;" F"
70 INPUT "OUTRA? (S/N)";R$
80 IF R$="S" THEN GOTO 40
90 PRINT "ATE LOGO"
RUN
```

A linha 80 usa `IF`, assunto do próximo capítulo; por ora, leia-a
como "se a resposta for S, volte à linha 40". Note que a comparação
de texto é exata: responder `s` minúsculo não é possível (o teclado
só tem maiúsculas), mas responder `SIM` também não casa com `"S"`.
Programa robusto aceita as respostas que o usuário realmente dá —
voltaremos a isso.

### Exercícios do Capítulo 3

1. Peça o preço de um produto e a quantidade, e mostre o total.
2. Peça nome e sobrenome em dois `INPUT` e imprima o nome completo
   colado com um espaço no meio, usando uma terceira variável.
3. Converta Fahrenheit para Celsius (a fórmula inversa: subtraia 32,
   multiplique por 5, divida por 9).
4. Provoque de propósito: atribua texto a variável numérica e anote
   o erro. Depois tente usar `TOTAL` como nome e anote o erro.

---

## Capítulo 4 — Decidindo: comparações, IF e desvios

### 4.1 Comparações valem número

Comparar é produzir um valor: nesta máquina, comparação verdadeira
vale **-1** e falsa vale **0**. Os sinais são `=` (igual), `<>`
(diferente; também aceita `><`), `<`, `>`, `<=` e `>=`.

```basic
PRINT 3>2
PRINT 3<2
PRINT 5=5
PRINT 5<>5
```

Saem -1, 0, -1, 0. Guardar comparação em variável é legítimo e às
vezes elegante, mas o uso principal é decidir o rumo do programa.

Os conectivos lógicos são `NOT` (negação), `AND` (e) e `OR` (ou).
Eles operam bit a bit sobre inteiros de 16 bits convertidos do
número — detalhe que importa quando você os usa como máscara
(Capítulo 13) e que, combinando comparações, se comporta como a
lógica do dia a dia:

```basic
10 INPUT "NOTA DE 0 A 10";N
20 IF N>=7 AND N<=10 THEN PRINT "APROVADO"
30 IF N<7 OR N>10 THEN PRINT "REVER A NOTA"
RUN
```

### 4.2 IF ... THEN

A forma básica é `IF condição THEN comando` ou `IF condição THEN
número de linha`. Se a condição for diferente de zero, o comando
executa (ou o desvio acontece); se for zero, a execução segue para a
linha seguinte, ignorando o resto da linha do `IF`.

```basic
10 INPUT "UM NUMERO";X
20 IF X>0 THEN PRINT "POSITIVO"
30 IF X<0 THEN PRINT "NEGATIVO"
40 IF X=0 THEN PRINT "ZERO"
RUN
```

Não existe `ELSE` nesta máquina. Para o "senão", desvia-se por cima:

```basic
10 INPUT "UM NUMERO";X
20 IF X>=0 THEN GOTO 50
30 PRINT "NEGATIVO, VOU TROCAR O SINAL"
40 X=-X
50 PRINT "MODULO=";X
RUN
```

Também existe a forma curta `IF condição GOTO linha`, sem `THEN`.
As duas são equivalentes; escolha uma e seja consistente.

Armadilha clássica: tudo o que vem depois do `THEN` na mesma linha
pertence ao `IF`, inclusive comandos separados por `:`. Em
`IF X>0 THEN PRINT "POSITIVO":PRINT "FIM"`, o segundo `PRINT` também
só executa se X for positivo. Quem quer o `FIM` sempre, põe o `FIM`
na linha seguinte.

### 4.3 GOTO: desvio sem condição

`GOTO linha` manda a execução para a linha indicada, sempre. É a
ferramenta dos laços manuais e dos menus, e também a fonte da
maioria dos programas ilegíveis já escritos. Use quando o desvio é
genuinamente incondicional — voltar ao menu, repetir a pergunta —
e prefira `FOR`/`NEXT` para repetir com contador.

```basic
10 HOME
20 PRINT "1 - SOMAR"
30 PRINT "2 - MULTIPLICAR"
40 PRINT "3 - SAIR"
50 INPUT "ESCOLHA";E
60 IF E=3 THEN END
70 INPUT "DOIS NUMEROS";A,B
80 IF E=1 THEN PRINT "SOMA=";A+B
90 IF E=2 THEN PRINT "PRODUTO=";A*B
100 GOTO 20
RUN
```

Desviar para linha que não existe dá erro `?LI`. Se você apagar uma
linha que era destino de algum `GOTO`, o erro só aparece quando o
desvio acontece — mais um motivo para numerar de dez em dez e pensar
antes de apagar.

### 4.4 ON ... GOTO: desvio por número

Quando a escolha é um número pequeno que seleciona entre vários
destinos, `ON` resolve numa linha só:

```basic
10 INPUT "1, 2 OU 3";E
20 ON E GOTO 40,50,60
30 PRINT "FORA DA LISTA":END
40 PRINT "UM":END
50 PRINT "DOIS":END
60 PRINT "TRES"
RUN
```

`ON E GOTO` desvia para a E-ésima linha da lista. Valor fracionário
trunca (1,9 vira 1). Zero, ou valor maior que o tamanho da lista,
simplesmente continua no comando seguinte — é o que a linha 30
aproveita para tratar a escolha inválida. Valor negativo ou acima de
255 dá erro `?PI`. Existe também `ON E GOSUB`, para escolher
sub-rotina; ele aparece no Capítulo 6.

### 4.5 Validando entrada

Usuário digita qualquer coisa. Programa bom confere antes de usar:

```basic
10 INPUT "IDADE (0 A 120)";ID
20 IF ID<0 OR ID>120 THEN PRINT "IDADE IMPOSSIVEL, TENTE DE NOVO":GOTO 10
30 PRINT "IDADE ACEITA:";ID
RUN
```

Repare na linha 20: o `GOTO 10` está depois do `:` e portanto também
pertence ao `IF` — aqui é exatamente o que queremos. A técnica de
"perguntar, conferir, repetir se estiver errado" é o esqueleto de
quase toda entrada de dados bem-feita.

### Exercícios do Capítulo 4

1. Peça dois números e diga qual é o maior, ou se são iguais.
2. Peça um ano e diga se ele é bissexto pela regra simples: divisível
   por 4. (Dica: compare `INT(A/4)*4` com `A`.)
3. Monte um menu de três opções com `ON ... GOTO`, incluindo o
   tratamento da opção inválida.
4. Peça uma senha numérica; se errar, peça de novo; se acertar,
   cumprimente. Limite a três tentativas usando um contador.

---

## Capítulo 5 — Repetindo: laços com FOR e NEXT

### 5.1 O laço contado

Repetir um trecho um número conhecido de vezes é o trabalho do par
`FOR`/`NEXT`:

```basic
10 FOR I=1 TO 5
20 PRINT "VOLTA NUMERO ";I
30 NEXT I
40 PRINT "FIM DO LACO"
RUN
```

O `FOR` cria a variável de controle `I`, começando em 1; o corpo
(linhas entre `FOR` e `NEXT`) executa; o `NEXT` soma 1 a `I` e, se
`I` ainda não passou de 5, volta ao corpo. Ao sair, `I` vale 6 — o
primeiro valor que estourou o limite. Programas que dependem do
valor final da variável de controle devem contar com isso.

O nome depois do `NEXT` pode ser omitido, mas escrevê-lo deixa claro
qual laço está fechando, principalmente com laços dentro de laços.
Escreva sempre.

### 5.2 STEP: passo diferente de um

`STEP` muda o incremento. Pode ser maior que 1, fracionário ou
negativo (contagem regressiva):

```basic
10 FOR I=10 TO 0 STEP -2
20 PRINT I;
30 NEXT I
40 PRINT
50 FOR X=0 TO 1 STEP 0.25
60 PRINT X;
70 NEXT X
RUN
```

Saem `10 8 6 4 2 0` e depois `0 .25 .5 .75 1`. Passo fracionário
acumula o erro de arredondamento do ponto flutuante: contar de 0,1
em 0,1 até 1 pode executar uma volta a mais ou a menos do que o
esperado, porque 0,1 não tem representação exata. Para contagem
precisa, conte com inteiros e divida dentro do corpo.

Três comportamentos herdados que surpreendem quem vem de outras
linguagens:

- O teste é feito só no `NEXT`. Portanto `FOR I=3 TO 1` (sem passo
  negativo) executa o corpo **uma vez** antes de perceber que já
  passou. Se o laço pode começar "já acabado", confira antes com um
  `IF`.
- `STEP 0` nunca termina: a variável nunca avança. É laço infinito
  com cara de laço contado.
- Reusar a mesma variável num laço interno destrói o laço externo, e
  o `NEXT` de fora dá erro `?NF`. Cada laço, sua variável.

### 5.3 Laços dentro de laços

```basic
10 FOR L=1 TO 4
20 FOR C=1 TO L
30 PRINT "*";
40 NEXT C
50 PRINT
60 NEXT L
RUN
```

Isso desenha um triângulo de asteriscos. O laço interno depende do
externo (`TO L`), truque que produz padrões triangulares, tabelas e
muitas outras figuras de texto. Laços não podem se cruzar: o `NEXT`
do interno vem sempre antes do `NEXT` do externo, como parênteses
bem fechados.

### 5.4 Somando, contando, acumulando

O padrão mais útil do BASIC inteiro é o acumulador: uma variável que
começa zerada e recebe parcelas dentro do laço.

```basic
10 S=0
20 FOR I=1 TO 100
30 S=S+I
40 NEXT I
50 PRINT "SOMA DE 1 A 100=";S
RUN
```

Sai 5050. Variações do mesmo padrão: contar quantos valores atendem a
uma condição (`IF ... THEN C=C+1`), achar o maior valor visto
(`IF X>MA THEN MA=X`), multiplicar em vez de somar (fatorial, com o
acumulador começando em 1). Quem domina o acumulador domina metade da
programação desta máquina.

### 5.5 Laço sem contador: repetir até acontecer

Nem toda repetição tem número conhecido de voltas. Para essas, o par
`IF`/`GOTO` continua sendo a ferramenta:

```basic
10 N=INT(RND(1)*100)+1
20 T=0
30 INPUT "ADIVINHE (1 A 100)";P
40 T=T+1
50 IF P<N THEN PRINT "MAIOR"
60 IF P>N THEN PRINT "MENOR"
70 IF P<>N THEN GOTO 30
80 PRINT "ACERTOU EM ";T;" TENTATIVAS"
RUN
```

Aqui aparece `RND(1)`, que devolve um número pseudoaleatório entre 0
(inclusive) e 1 (exclusive). `INT(RND(1)*100)+1` transforma isso num
inteiro de 1 a 100 — a receita geral para sortear inteiro de 1 a N é
`INT(RND(1)*N)+1`. O `RND` aceita argumento: positivo gera o próximo
número da sequência; negativo ressemeia a sequência (mesma semente,
mesma sequência — útil para depurar jogo); zero repete o último
número gerado.

Laço sem contador pede cuidado redobrado com a condição de saída:
esquecer de atualizar a variável testada dentro do laço é o jeito
mais comum de travar um programa. Se travar, `^C` interrompe e devolve
o controle; o programa continua na memória para você consertar.

### 5.6 Esperando: o laço vazio

Um laço que não faz nada consome tempo, e às vezes é exatamente isso
que se quer — uma pausa entre uma tela e outra:

```basic
10 PRINT "PREPARE-SE"
20 FOR I=1 TO 1000:NEXT I
30 PRINT "JA!"
RUN
```

A duração depende da velocidade da máquina e do tamanho do laço;
ajuste o limite ao gosto. Pausas assim aparecem em animação, em som e
em qualquer programa que precise dar tempo de leitura ao usuário.

### Exercícios do Capítulo 5

1. Imprima a tabuada do 7, de 7×1 a 7×10, com `FOR`/`NEXT`.
2. Some os números pares de 2 a 200 usando `STEP 2`.
3. Calcule o fatorial de um número pedido ao usuário. Observe a
   partir de que valor a resposta passa a sair em notação científica.
4. Desenhe um retângulo de asteriscos com largura e altura pedidas
   ao usuário (laços aninhados).
5. Melhore o jogo de adivinhar: limite as tentativas a 7 e, se
   acabarem, revele o número.

---

## Capítulo 6 — Organizando: sub-rotinas e dados no programa

### 6.1 GOSUB e RETURN

Quando um trecho se repete em vários pontos do programa, ele merece
virar **sub-rotina**: um bloco chamado por `GOSUB linha` e encerrado
por `RETURN`, que devolve a execução ao ponto seguinte ao da chamada.

```basic
10 INPUT "NUMERO";X
20 GOSUB 100
30 PRINT "QUADRADO=";Y
40 INPUT "OUTRO NUMERO";X
50 GOSUB 100
60 PRINT "QUADRADO=";Y
70 END
100 REM SUB-ROTINA: Y = X AO QUADRADO
110 Y=X*X
120 RETURN
RUN
```

A máquina lembra de onde cada `GOSUB` foi chamado; sub-rotina pode
chamar outra sub-rotina, em profundidade razoável. Exagerar na
profundidade (sub-rotina que chama a si mesma sem parar) estoura a
memória com erro `?FM`, sem corromper o programa. `RETURN` executado
sem `GOSUB` correspondente dá erro `?RG` — quase sempre sinal de que
a execução caiu dentro da sub-rotina por falta do `END` que separa o
trecho principal, como na linha 70 acima.

Não há variáveis locais: sub-rotina enxerga e altera as mesmas
variáveis do programa inteiro. A disciplina, portanto, é combinar
quais variáveis são "entrada" e quais são "saída" de cada sub-rotina
e documentar isso num `REM`, como na linha 100. Variáveis de laço
merecem cuidado especial: se o trecho principal está dentro de um
`FOR I` e a sub-rotina também usa `I`, um destrói o outro. Reserve
letras para sub-rotinas (por exemplo, variáveis começando com `Z`) ou
documente as que cada uma usa.

`ON E GOSUB 200,300,400` escolhe a sub-rotina pelo valor de E, com as
mesmas regras do `ON ... GOTO` do Capítulo 4. É a forma limpa de
montar menu: cada opção é uma sub-rotina, e o programa principal só
pergunta e despacha.

### 6.2 Funções definidas: DEF FN

Para conta curta que se repete, `DEF FN` define uma função de um
parâmetro:

```basic
10 DEF FN Q(X)=X*X
20 PRINT FN Q(9);FN Q(12)
30 DEF FN F(C)=C*9/5+32
40 PRINT "25C=";FN F(25);"F"
RUN
```

A definição fica numa linha de programa (em modo direto dá erro
`?DI`) e a chamada é `FN nome(valor)`. O parâmetro é um nome de
variável comum, válido só dentro da definição; o corpo pode usar
outras variáveis do programa, que valem pelo que tiverem no momento
da chamada. Função definida é ideal para fórmula que aparece muitas
vezes: área, conversão, distância. Para qualquer coisa com mais de
um passo ou com desvio, sub-rotina é a ferramenta.

### 6.3 Funções numéricas da máquina

Além das que você define, a ROM traz funções prontas. Ângulos são
sempre em **radianos**.

| Função | Resultado |
|---|---|
| `SIN(x)`, `COS(x)`, `TAN(x)` | seno, cosseno, tangente |
| `ATN(x)` | arco-tangente, em radianos |
| `ABS(x)` | valor absoluto |
| `INT(x)` | maior inteiro menor ou igual a x |
| `SGN(x)` | -1, 0 ou 1 conforme o sinal |
| `SQR(x)` | raiz quadrada (é `SQR`, não `SQRT`) |
| `LOG(x)` | logaritmo natural (base e) |
| `EXP(x)` | e elevado a x |
| `RND(x)` | pseudoaleatório em [0,1) |

Detalhes que evitam surpresa:

- `INT` arredonda para baixo, não para zero: `INT(-2.5)` vale -3.
  Para truncar em direção a zero, use `SGN(X)*INT(ABS(X))`.
- `SQR` de número negativo e `LOG` de zero ou negativo dão erro
  `?PI`. Confira o domínio antes, ou o programa quebra na frente do
  usuário.
- `LOG` é natural, apesar do nome sugerir base 10 para quem vem de
  calculadora escolar. Logaritmo de base 10 é `LOG(X)/LOG(10)`.
- Não há arco-seno nem arco-cosseno prontos, mas eles saem do `ATN`:
  arco-seno de x é `ATN(X/SQR(1-X*X))`, válido para x entre -1 e 1.

```basic
10 PRINT SQR(144);ABS(-7);INT(9.99);SGN(-3)
20 PRINT SIN(0);COS(0);ATN(1)*4
30 INPUT "CATETO A";A
40 INPUT "CATETO B";B
50 PRINT "HIPOTENUSA=";SQR(A*A+B*B)
RUN
```

A linha 20 imprime, no fim, uma aproximação de pi: quatro vezes o
arco-tangente de 1. Guarde o truque; ele dispensa decorar dígitos.

### 6.4 Dados dentro do programa: DATA, READ, RESTORE

Tabela de constantes — notas de uma música, coordenadas de um
desenho, perguntas de um quiz — não precisa ser digitada pelo
usuário nem montada com dezenas de atribuições. Ela mora no programa,
em linhas `DATA`, e o comando `READ` a distribui às variáveis, na
ordem:

```basic
10 FOR I=1 TO 5
20 READ NM$,NT
30 PRINT NM$,NT
40 NEXT I
50 DATA "ANA",9,"BRUNO",7,"CARLA",10
60 DATA "DIEGO",6,"ELISA",8
RUN
```

O `DATA` pode ficar em qualquer lugar do programa e dividido em
várias linhas; executado como comando, ele é simplesmente pulado. O
`READ` consome os valores na ordem em que aparecem, atravessando
linhas de `DATA` sem se importar. Ler além do último valor dá erro
`?FD`. String em `DATA` pode ir sem aspas quando não contém vírgula
nem espaços significativos, mas usar aspas sempre é mais seguro e
mais legível.

`RESTORE` rebobina a leitura para o primeiro `DATA`; `RESTORE linha`
rebobina para o `DATA` daquela linha em diante. É o que permite reler
a mesma tabela numa segunda passagem — por exemplo, primeiro mostrar
os dados, depois calcular com eles.

```basic
10 S=0
20 FOR I=1 TO 4:READ V:S=S+V:NEXT I
30 PRINT "SOMA=";S
40 RESTORE
50 FOR I=1 TO 4:READ V:PRINT V;:NEXT I
60 PRINT
70 DATA 10,20,30,40
RUN
```

### Exercícios do Capítulo 6

1. Transforme o conversor de temperatura do Capítulo 3 numa
   sub-rotina chamada duas vezes com valores diferentes.
2. Defina `FN` para área do círculo e use-a para raios de 1 a 5.
3. Guarde em `DATA` os nomes e preços de cinco produtos e imprima a
   lista com o total no fim.
4. Escreva uma sub-rotina que imprima uma linha de 32 traços e use-a
   como moldura de um título.

---

## Capítulo 7 — Lendo o teclado sem parar o programa

### 7.1 O problema: INPUT congela

O `INPUT` espera o usuário digitar e apertar RETURN. Para formulário,
perfeito. Para jogo — mover uma nave enquanto o programa desenha,
desvia e conta pontos —, é inútil: o programa precisa *espiar* o
teclado sem parar.

Nesta ROM não existe função `INKEY$`. O que existe é melhor de
entender: dois endereços de memória que a varredura de teclado mantém
atualizados, legíveis com `PEEK` (o Capítulo 13 explica o `PEEK` em
geral; aqui basta o uso):

- `PEEK(285)` é diferente de zero quando há uma tecla pressionada
  agora.
- `PEEK(283)` guarda o código da última tecla detectada.

Combinando os dois, monta-se a leitura instantânea:

```basic
10 I$=""
20 IF PEEK(285) THEN I$=CHR$(PEEK(283))
30 IF I$="Q" THEN END
40 IF I$<>"" THEN PRINT "TECLA: ";I$
50 GOTO 10
RUN
```

Rode e aperte teclas: cada uma aparece na tela sem o programa parar
para esperar. Segure uma tecla: ela é percebida uma vez e o programa
segue rodando — na ROM A, tecla segurada não congela a execução.
Aperte Q para sair.

O código da tecla é o código do caractere: `CHR$` transforma código
em caractere (Capítulo 8) e `ASC` faz o caminho inverso. Comparar o
código direto, sem converter, também funciona e é um pouco mais
rápido: `IF PEEK(285) AND PEEK(283)=81 THEN END` sai com a tecla Q,
cujo código é 81.

### 7.2 Movendo um caractere na tela

Com leitura instantânea e posicionamento de cursor, já dá para mover
um objeto:

```basic
10 HOME
20 X=16:Y=8
30 PRINT VTAB(Y);TAB(X);"*";
40 I$=""
50 IF PEEK(285) THEN I$=CHR$(PEEK(283))
60 IF I$="Q" THEN END
70 NX=X:NY=Y
80 IF I$="A" THEN NX=X-1
90 IF I$="D" THEN NX=X+1
100 IF I$="W" THEN NY=Y-1
110 IF I$="S" THEN NY=Y+1
120 IF NX<1 THEN NX=1
130 IF NX>32 THEN NX=32
140 IF NY<0 THEN NY=0
150 IF NY>15 THEN NY=15
160 IF NX=X AND NY=Y THEN GOTO 40
170 PRINT VTAB(Y);TAB(X);" ";
180 X=NX:Y=NY
190 GOTO 30
RUN
```

W/A/S/D movem o asterisco; Q sai. Repare na estrutura, que é o
esqueleto de todo jogo em modo texto: guardar a posição, ler a tecla,
calcular a posição nova, conferir os limites da tela, apagar onde
estava, desenhar onde vai estar. Apagar só a célula antiga, em vez de
limpar a tela inteira com `HOME`, evita a cintilação que estraga
animação em BASIC.

A checagem de tecla acontece uma vez por comando executado. Laço de
comandos curtos percebe a tecla quase na hora; um comando longo, com
muita conta, só percebe ao terminar. Em jogo, mantenha o laço
principal enxuto.

### 7.3 Controles durante a execução

Mesmo com leitura instantânea, os controles do sistema continuam
valendo: `^C` interrompe o programa (mostra `PAUSA EM n` e aceita
`CONT` para retomar de onde parou), `^S` pausa até outra tecla ser
apertada e solta, e segurar a barra de espaço freia a execução
comando a comando. Editar o programa depois de uma pausa invalida o
`CONT`, que passa a dar erro `?NC`.

Existe também o par `STOP`/`CONT` dentro do programa: `STOP` pausa
com a mesma mensagem, e o usuário retoma com `CONT` em modo direto.
É ferramenta de depuração: ponha um `STOP` no ponto suspeito, rode,
examine variáveis em modo direto com `PRINT`, retome com `CONT`.
E o rastreio `TRON`/`TROF` mostra entre colchetes o número de cada
linha executada — feio, barulhento e, na hora do aperto, impagável
para descobrir por onde a execução realmente passou.

Dois comandos de ritmo completam o quadro: `SLOW` insere uma pausa
breve entre comandos (útil para acompanhar listagem e depurar) e
`FAST` volta ao normal.

### Exercícios do Capítulo 7

1. Faça um programa que conte quantas vezes a tecla de espaço foi
   apertada em dez segundos de laço (conte voltas do laço como
   relógio aproximado) e mostre o total ao fim.
2. No programa do asterisco, acrescente uma "parede" de `#` numa
   coluna e impeça o asterisco de atravessá-la.
3. Faça um cronômetro de reflexo: espere um tempo aleatório, mostre
   "AGORA!" e conte voltas de laço até o usuário apertar uma tecla.

---

## Capítulo 8 — Texto: strings e suas funções

### 8.1 O que se pode fazer com uma string

String é texto guardado em variável com `$`. As operações básicas são
guardar, colar com `+`, comparar com `=` e `<>` (e também com `<` e
`>`, em ordem alfabética pelo código dos caracteres) e medir com
`LEN`:

```basic
10 A$="PROGRAMACAO"
20 PRINT LEN(A$)
30 IF A$>"M" THEN PRINT "VEM DEPOIS DE M"
RUN
```

O comprimento máximo é 255 caracteres. O espaço reservado para
strings é, ao ligar, de 512 bytes; programa que monta texto longo em
laço pode estourá-lo e receber erro de memória. O remédio é o comando
`CLEAR` com argumento: `CLEAR 1000` reserva 1000 bytes para strings
(e zera as variáveis, como todo `CLEAR`). Se um programa de texto
começar a falhar sem motivo aparente, desconfie do espaço de strings.

### 8.2 Fatias: LEFT$, RIGHT$, MID$

Três funções recortam pedaços de string:

- `LEFT$(A$,N)` — os N primeiros caracteres.
- `RIGHT$(A$,N)` — os N últimos.
- `MID$(A$,I,N)` — N caracteres a partir da posição I, contando de 1.

```basic
10 A$="MC-1000A"
20 PRINT LEFT$(A$,2)
30 PRINT RIGHT$(A$,1)
40 PRINT MID$(A$,4,4)
RUN
```

Saem `MC`, `A` e `1000`. Pedir mais caracteres do que a string tem
não é erro: a função devolve o que existe. `MID$` com posição menor
que 1, sim, é erro `?PI`. Omitindo o terceiro argumento de `MID$`,
ela devolve do ponto indicado até o fim: `MID$(A$,4)` vale `1000A`.

Com fatias e laço, processa-se texto caractere a caractere — por
exemplo, contar quantas vogais há numa frase:

```basic
10 INPUT "UMA PALAVRA";P$
20 V=0
30 FOR I=1 TO LEN(P$)
40 C$=MID$(P$,I,1)
50 IF C$="A" OR C$="E" OR C$="I" OR C$="O" OR C$="U" THEN V=V+1
60 NEXT I
70 PRINT "VOGAIS: ";V
RUN
```

### 8.3 Códigos: CHR$ e ASC

Cada caractere tem um código numérico. `ASC(A$)` devolve o código do
primeiro caractere da string; `CHR$(N)` devolve o caractere de código
N. A letra A é 65, B é 66, e assim por diante; o espaço é 32; os
dígitos vão de 48 (`0`) a 57 (`9`).

```basic
10 FOR I=65 TO 90
20 PRINT CHR$(I);
30 NEXT I
40 PRINT
50 PRINT ASC("A");ASC("0");ASC(" ")
RUN
```

`ASC("")`, string vazia, dá erro `?PI` — não há primeiro caractere.
`CHR$` aceita códigos de 0 a 255; fora disso, erro `?PI`. Alguns
códigos baixos são controles, não caracteres visíveis: `CHR$(7)` toca
o bip (independentemente do `BEEP`/`NOBEEP`, que só governa o bip de
tecla), `CHR$(13)` quebra a linha, `CHR$(26)` limpa a tela. Imprimir
código de controle é um jeito rápido de comandar o cursor sem
cláusula especial.

Converter caixa, inverter texto, cifrar somando um número ao código
de cada letra: tudo isso é `ASC`, conta e `CHR$` em laço. É um
excelente campo de treino.

### 8.4 Número vira texto, texto vira número: STR$ e VAL

`STR$(X)` devolve o número X como string, no mesmo formato do
`PRINT` (inclusive o espaço inicial dos positivos). `VAL(A$)` lê um
número do começo da string e para no primeiro caractere que não faz
parte do número:

```basic
10 PRINT STR$(42)+" REAIS"
20 PRINT VAL("42ABC");VAL("ABC");VAL("-3.5X")
RUN
```

Saem ` 42 REAIS` e ` 42 0 -3.5`. `VAL` de texto sem número no começo
vale zero, sem erro — comportamento útil para entrada tolerante e
perigoso para entrada que precisa ser validada: quem digita `ABC`
num campo numérico via `VAL` vira zero silenciosamente. Confira o
primeiro caractere antes, se zero não for resposta aceitável.

O par `STR$`/`VAL` é a ponte entre os dois mundos: montar mensagem
com número no meio (`"PONTOS:"+STR$(P)`), guardar número como texto
para alinhar à direita, ler número de uma string vinda de `DATA` ou
de um arquivo de fita.

### 8.5 Alinhando texto

A tela tem 32 colunas; alinhar à direita é questão de contar espaços:

```basic
10 INPUT "NOME";NM$
20 PRINT SPC(32-LEN(NM$));NM$
RUN
```

E centralizar é metade da sobra de cada lado:
`SPC((32-LEN(T$))/2)`. Título centralizado com moldura de traços já
dá cara de programa acabado, e custa três linhas.

### Exercícios do Capítulo 8

1. Peça uma palavra e imprima-a invertida.
2. Peça uma frase e conte os espaços nela.
3. Cifre uma palavra somando 3 ao código de cada letra (A vira D) e
   depois decifre subtraindo.
4. Peça nome e nota de três alunos e imprima uma tabela com nomes à
   esquerda e notas alinhadas à direita.

---

## Capítulo 9 — Matrizes: muitos valores sob um nome só

### 9.1 Por que matriz

Guardar as notas de trinta alunos em trinta variáveis é inviável;
guardar em trinta posições de uma **matriz** (também chamada de
vetor, quando tem uma dimensão só) é o caminho. O comando `DIM`
reserva a matriz, e cada posição é acessada por um índice entre
parênteses:

```basic
10 DIM NT(30)
20 FOR I=1 TO 30
30 INPUT "NOTA";NT(I)
40 NEXT I
50 S=0
60 FOR I=1 TO 30:S=S+NT(I):NEXT I
70 PRINT "MEDIA=";S/30
RUN
```

O índice começa em **0**: `DIM NT(30)` cria as posições 0 a 30, ou
seja, 31 lugares. Quem prefere contar de 1 desperdiça a posição 0, o
que é perfeitamente aceitável e muitas vezes mais claro. Sem `DIM`,
o primeiro uso de uma matriz cria automaticamente as posições 0 a 10
— cômodo para matriz pequena, traiçoeiro quando você precisava de
mais e esqueceu o `DIM`: o erro de índice fora da faixa (`?II`)
aparece no meio da execução.

Erros de matriz para conhecer: índice negativo dá `?PI`; índice além
do dimensionado dá `?II`; dimensionar a mesma matriz duas vezes dá
`?MR`; matriz grande demais para a memória dá `?FM`. Índice
fracionário trunca: `NT(2.9)` é `NT(2)`.

### 9.2 Matrizes de texto e de duas dimensões

Matriz de strings guarda textos: `DIM NM$(30)` e `NM$(I)` é o nome do
aluno I. Nome e nota do mesmo aluno ficam em matrizes paralelas, com
o mesmo índice — o padrão clássico de cadastro em BASIC:

```basic
10 DIM NM$(5),NT(5)
20 FOR I=1 TO 5
30 INPUT "NOME";NM$(I)
40 INPUT "NOTA";NT(I)
50 NEXT I
60 HOME
70 FOR I=1 TO 5
80 PRINT NM$(I),NT(I)
90 NEXT I
RUN
```

Matriz de duas dimensões é uma grade: `DIM TB(3,4)` cria linhas 0 a 3
e colunas 0 a 4, acessadas como `TB(L,C)`. Serve para tabuleiro,
tabela de distâncias, mapa de jogo. Dimensões além de duas existem
(`DIM A(2,2,3)`), mas cada dimensão multiplica o consumo de memória:
um número guardado ocupa 4 bytes, mais a estrutura da matriz. Numa
máquina de 16 KiB, matriz 50×50 de números já passa de 10 mil bytes.
Dimensione com a conta feita.

### 9.3 Ordenando

Ordenar é a operação de matriz mais pedida. O método mais simples de
entender é o da bolha: comparar vizinhos e trocar os que estiverem
fora de ordem, repetindo até ninguém trocar mais.

```basic
10 DIM V(6)
20 FOR I=1 TO 6:READ V(I):NEXT I
30 DATA 42,7,19,73,3,58
40 REM BOLHA
50 TR=0
60 FOR I=1 TO 5
70 IF V(I)<=V(I+1) THEN GOTO 90
80 T=V(I):V(I)=V(I+1):V(I+1)=T:TR=1
90 NEXT I
100 IF TR THEN GOTO 50
110 FOR I=1 TO 6:PRINT V(I);:NEXT I
120 PRINT
RUN
```

A variável `TR` registra se houve troca na passagem; sem troca, está
ordenado. Para seis valores é instantâneo; para quinhentos, o método
da bolha em BASIC interpretado demora — mas quinhentos valores
raramente cabem no problema e na memória ao mesmo tempo. Trocar nome
junto com a nota, em matrizes paralelas, é só repetir a troca nas
duas matrizes.

### 9.4 Procurando

Procurar um valor é varrer a matriz até achar:

```basic
10 DIM NM$(5)
20 FOR I=1 TO 5:READ NM$(I):NEXT I
30 DATA "ANA","BRUNO","CARLA","DIEGO","ELISA"
40 INPUT "PROCURAR QUEM";P$
50 AC=0
60 FOR I=1 TO 5
70 IF NM$(I)=P$ THEN AC=I
80 NEXT I
90 IF AC THEN PRINT "ESTA NA POSICAO ";AC
100 IF AC=0 THEN PRINT "NAO ENCONTRADO"
RUN
```

A variável `AC` começa zerada ("não achei") e guarda a posição se
achar. Como as posições válidas começam em 1 aqui, zero serve de
sinal de ausência — truque que volta em todo programa de cadastro.

### Exercícios do Capítulo 9

1. Leia 10 números para uma matriz e mostre o maior, o menor e a
   média.
2. Ordene nomes de alunos em ordem alfabética com o método da bolha
   (comparação de strings funciona com `>`).
3. Monte uma matriz 3×3 com os números de 1 a 9 e imprima a soma de
   cada linha.
4. Conte quantas vezes cada face de um dado saiu em 100 lançamentos,
   usando uma matriz de seis contadores indexada pela face sorteada.

---

## Capítulo 10 — Desenhando: gráficos, cores e círculos

### 10.1 Os modos de tela

Além do texto de 32×16, a máquina tem quatro modos gráficos. Entrar
num modo gráfico limpa a tela; `TEXT` volta ao texto. A origem (0,0)
fica no canto superior esquerdo, x cresce para a direita e y cresce
para baixo — atenção, é o contrário do gráfico de matemática.

| Comando | Resolução | Cores |
|---|---|---|
| `GR` | 128×64 | 4 cores |
| `GR6` | 128×192 | 4 cores |
| `HGR` | 256×192 | preto e branco |
| `HGR2` | 256×192 | preto e verde |

`GR6` e `HGR2` são novos da ROM A. O `GR6` é o modo colorido de
trabalho deste livro: 128 pontos de largura por 192 de altura, quatro
cores ao mesmo tempo. O `HGR` original sempre foi preto e branco; o
espelho novo, `HGR2`, é preto e verde — repare que o "2" não quer
dizer "melhor", quer dizer "o outro".

Não há janela de texto reservada nos modos gráficos: `PRINT` em modo
gráfico escreve códigos de texto por cima do desenho, com resultado
ilegível. Para escrever texto, volte com `TEXT`. Planeje o programa
para alternar: tela de instruções em texto, jogo em gráfico, placar
final em texto.

### 10.2 Cor: COLOR=n e COLOR2=n

A cor de desenho se escolhe com sinal de igual — `COLOR=3`, e não
`COLOR 3`, que é erro de sintaxe. O número vai de 0 a 3 e escolhe,
ao mesmo tempo, uma de duas paletas inteiras:

| Índice | `COLOR=n` (paleta 1) | `COLOR2=n` (paleta 2) |
|---:|---|---|
| 0 | verde | bege |
| 1 | amarelo | ciano |
| 2 | azul | magenta |
| 3 | vermelho | laranja |

`COLOR=n` seleciona a cor n da paleta 1; `COLOR2=n`, comando novo,
seleciona a cor n da paleta 2. O que fica guardado na memória de
vídeo é só o índice de 0 a 3; a paleta é uma chave da tela inteira.
Trocar de paleta, portanto, **recolore tudo na hora, sem redesenhar
nada** — efeito de piscada e animação praticamente de graça:

```basic
10 GR6
20 COLOR=3
30 PLOT 10,10 TO 117,10 TO 117,181 TO 10,181 TO 10,10
40 COLOR2=3
50 FOR I=1 TO 400:NEXT I
60 COLOR=3
70 FOR I=1 TO 400:NEXT I
80 GOTO 40
RUN
```

O retângulo alterna entre vermelho e laranja, e o fundo entre verde
e bege. Aperte `^C` para parar e digite `TEXT` para voltar.

### 10.3 PLOT e família

`PLOT x,y` acende um ponto com a cor atual. A forma com `TO` traça
linhas ligando os pontos em sequência, formando polilinha:

```basic
10 GR6
20 COLOR=3:PLOT 0,0 TO 127,191
30 COLOR=1:PLOT 127,0 TO 0,191
40 COLOR=2:PLOT 0,96 TO 127,96
50 GOTO 50
RUN
```

`PLOT TO x,y`, sem ponto inicial, continua do último ponto traçado.
`UNPLOT` apaga, com as mesmas formas. `DRAW dx,dy` traça linha
relativa ao último ponto (deslocamentos podem ser negativos) e
`UNDRAW` apaga do mesmo jeito. `SET x,y` redefine o ponto de partida
sem desenhar. Coordenada fora da faixa do modo dá erro `?PI`;
desenhar em modo `TEXT` dá erro `?TI`; coordenada fracionária trunca.

```basic
10 GR6:COLOR=3
20 PLOT 10,10 TO 60,10
30 DRAW 0,40
40 UNDRAW 0,-40
50 SET 64,96:PLOT TO 127,191
60 GOTO 60
RUN
```

### 10.4 CIRCLE: o círculo pronto

Desenhar círculo ponto a ponto com trigonometria é lento e sai
torto. A ROM A traz o comando pronto, novo: `CIRCLE X,Y,R` desenha o
círculo de centro (X,Y) e raio R, com a cor e a paleta atuais, em
qualquer modo gráfico. Sem parênteses, com vírgulas, nessa ordem.

```basic
10 GR6
20 COLOR=3:CIRCLE 64,96,60
30 COLOR=1:CIRCLE 64,96,40
40 COLOR2=2:CIRCLE 64,96,20
50 GOTO 50
RUN
```

O raio vai de 0 a 127; fora disso, erro `?FC`. Raio zero plota só o
centro. Círculo que passa da borda da tela é recortado sem erro:
centro perto do canto e raio grande desenha o arco que couber. Em
modo `TEXT`, `CIRCLE` dá o mesmo erro `?TI` do `PLOT`.

Combinando `CIRCLE` com laço, saem padrões que à mão levariam a
tarde inteira:

```basic
10 GR6
20 FOR R=60 TO 5 STEP -5
30 COLOR=1+INT(R/5)-INT(R/10)*2
40 CIRCLE 64,96,R
50 NEXT R
60 GOTO 60
RUN
```

Círculos concêntricos alternando cores — a linha 30 faz a cor oscilar
entre 1 e 2 conforme o raio diminui. Experimente trocar o centro a
cada volta e veja o desenho virar espiral de círculos.

### 10.5 Desenhando com matemática

Gráfico de função é `PLOT` alimentado por conta. Uma senoide no
`GR6`:

```basic
10 GR6
20 COLOR=2:PLOT 0,96 TO 127,96
30 COLOR=3
40 FOR X=0 TO 127
50 Y=96+INT(80*SIN(X/10))
60 PLOT X,Y
70 NEXT X
80 GOTO 80
RUN
```

O eixo horizontal sai em azul (linha 20) e a curva em vermelho. O
fator 80 é a amplitude em pontos; o divisor 10 controla quantas
ondas cabem na tela. Troque `SIN` por `COS`, some as duas, mude os
fatores: gráfico de função é o laboratório mais barato que existe.

No `HGR`, com 256 pontos de largura, o mesmo desenho ganha detalhe;
em compensação, perde a cor. Escolha o modo pelo que o desenho pede:
cor e altura no `GR6`, finura no `HGR`/`HGR2`, rapidez e blocos
grandes no `GR`.

### 10.6 Animação simples

Animar é desenhar, esperar um pouco, apagar e desenhar deslocado. Uma
bola quicando nas paredes do `GR6`:

```basic
10 GR6
20 X=10:Y=10:DX=2:DY=3
30 COLOR=3:CIRCLE X,Y,6
40 FOR I=1 TO 60:NEXT I
50 COLOR=0:CIRCLE X,Y,6
60 X=X+DX:Y=Y+DY
70 IF X<8 OR X>119 THEN DX=-DX
80 IF Y<8 OR Y>183 THEN DY=-DY
90 GOTO 30
RUN
```

Apagar desenhando com a cor 0 (a cor do fundo) é o truque padrão.
Repare que o círculo apagado é exatamente o mesmo desenho, na posição
antiga: por isso a posição só muda depois de apagar. A pausa da linha
40 regula a velocidade; diminua o limite para acelerar.

### Exercícios do Capítulo 10

1. Desenhe uma casa: quadrado, telhado triangular e porta, com
   `PLOT ... TO ...` no `GR6`, cada parte numa cor.
2. Desenhe círculos de raios crescentes encostados na borda esquerda
   da tela, alternando as duas paletas.
3. Plote a parábola Y=X*X escalada para caber no `GR6`.
4. Faça duas bolas quicando com velocidades diferentes no mesmo
   programa.

---

## Capítulo 11 — Som: três canais e o bip de tecla

### 11.1 TEMPO e SOUND

O som tem três canais independentes, que podem tocar ao mesmo tempo.
Dois comandos comandam tudo:

- `TEMPO envelope,compasso,canal` prepara um canal: o envelope (0 a
  255) molda o volume da nota — valor menor, ciclo mais curto; o
  compasso (0 a 3) regula a velocidade geral, de rápido a lento; o
  canal é 1, 2 ou 3. Prepare cada canal uma vez, salvo para mudar o
  compasso.
- `SOUND nota,duracao,canal` toca: a nota é um código de 0 a 255,
  cobrindo 96 notas em oito oitavas; a duração vai de 0 (curta) a 255
  (longa); o canal, 1 a 3. Fora dessas faixas, erro `?PI`.

Os códigos de nota sobem com a altura: na região dos exemplos deste
livro, 80, 82, 84, 85, 87, 89 e 91 sobem uma escala maior. Uma sirene
de dois tons, o programa de som mais curto que existe:

```basic
10 TEMPO 150,2,1
20 SOUND 87,15,1
30 SOUND 96,15,1
40 GOTO 20
RUN
```

`^C` para. E a escala, com as notas vindas de `DATA`:

```basic
10 TEMPO 100,2,1
20 FOR I=1 TO 7
30 READ N
40 SOUND N,5,1
50 FOR J=1 TO 250:NEXT J
60 NEXT I
70 RESTORE
80 GOTO 20
90 DATA 80,82,84,85,87,89,91
RUN
```

A pausa entre notas é o laço vazio da linha 50: sem ela, as notas se
atropelam. Ajuste o limite do laço ao andamento desejado, junto com o
compasso do `TEMPO`.

### 11.2 Dois canais ao mesmo tempo

Preparando dois canais, toca-se melodia e acompanhamento juntos. O
truque é disparar as notas dos canais em sequência rápida; como cada
canal sustenta sua nota, o ouvido ouve acorde:

```basic
10 TEMPO 100,2,1
20 TEMPO 100,2,2
30 FOR I=1 TO 7
40 READ N
50 SOUND N,5,1
60 SOUND N-12,5,2
70 FOR J=1 TO 300:NEXT J
80 NEXT I
90 DATA 80,82,84,85,87,89,91
RUN
```

O canal 2 toca a mesma melodia doze códigos abaixo — uma oitava
abaixo, já que cada oitava soma 12 códigos. Experimente defasar: o
acompanhamento tocando só nas notas ímpares, ou segurando uma nota
grave enquanto a melodia anda.

Efeitos sonoros de jogo são notas curtas em sequência rápida:
descida de códigos para queda, subida para prêmio, alternância rápida
para alarme. Com duração pequena e sem pausa entre elas, `SOUND` em
laço vira sirene, tiro e explosão conforme a direção da varredura:

```basic
10 TEMPO 60,1,1
20 FOR N=110 TO 60 STEP -2
30 SOUND N,2,1
40 NEXT N
RUN
```

### 11.3 BEEP e NOBEEP: o bip de tecla

Cada tecla apertada produz um bip. Em programa longo de digitação,
numa sala silenciosa, o bip cansa. Os comandos novos `NOBEEP` e
`BEEP` desligam e religam **só o bip de tecla** — no prompt, no
editor, durante o `INPUT` e durante a execução. São palavras únicas,
sem argumento, e são palavras reservadas: não servem como nome de
variável.

```basic
10 NOBEEP
20 INPUT "SEU NOME (SEM BIP AO DIGITAR)";NM$
30 BEEP
40 PRINT "OLA, ";NM$
RUN
```

O que o `NOBEEP` **não** desliga: o `SOUND`/`TEMPO`, o bip de fim de
linha ao digitar além da largura da tela e o `PRINT CHR$(7)`, que
bipa sempre, com o bip de tecla ligado ou desligado. E bipar pelo
`CHR$(7)` também não muda o estado do bip de tecla. São dois
mecanismos independentes, e convém não confundi-los: `NOBEEP` cala o
teclado, não a máquina.

O estado pode ser consultado: `PEEK(244)` vale 1 com o bip ligado e 0
com ele desligado. Ao ligar o micro, o bip nasce ligado.

```basic
10 NOBEEP
20 PRINT "BIP DE TECLA: ";PEEK(244)
30 PRINT CHR$(7);"CHR$(7) BIPOU MESMO ASSIM"
40 BEEP
50 PRINT "BIP DE TECLA: ";PEEK(244)
RUN
```

### Exercícios do Capítulo 11

1. Toque a escala descendo, do código 91 ao 80.
2. Faça um alarme alternando dois códigos bem distantes, dez vezes.
3. Componha uma melodia curta de oito notas em `DATA` e toque-a com
   acompanhamento uma oitava abaixo.
4. Escreva um programa que desligue o bip de tecla, peça três dados
   e religue o bip antes de mostrar o resultado.

---

## Capítulo 12 — Guardando o trabalho: a fita cassete

### 12.1 SAVE e LOAD

O armazenamento do MC-1000A é a fita cassete. Programa se grava com
`SAVE nome` e se carrega com `LOAD nome`, onde o nome tem até cinco
caracteres alfanuméricos e é a chave de busca na fita: ao carregar, a
máquina pula os blocos de nome diferente e carrega o que casa.

O ritual de gravação: posicione a fita num trecho livre, aperte
RECORD+PLAY no gravador **antes** de dar o comando, digite `SAVE
JOGO` e aperte RETURN, e espere o `OK` voltar antes de parar o
gravador. Para carregar: rebobine até antes do bloco, aperte PLAY,
digite `LOAD JOGO` e RETURN. Durante a carga, listras coloridas na
tela são normais — é a máquina mostrando que está ouvindo a fita.

```basic
10 PRINT "PROGRAMA DE TESTE DE FITA"
20 PRINT "SE VOCE ESTA LENDO ISTO, CARREGOU"
SAVE TESTE
```

Depois de gravar, dê `NEW`, confira com `LIST` que a memória está
vazia e carregue de volta com `LOAD TESTE`, seguido de `RUN`. Faça
esse teste com programa descartável antes de confiar a fita a
programa importante. E grave sempre **duas cópias**, em trechos
diferentes da fita: fita falha, e a segunda cópia é a diferença entre
aborrecimento e desastre.

Detalhes práticos:

- Volume do gravador em torno de três quartos do máximo e controle
  de tom no meio costumam ser o ponto certo. Carga que falha
  repetidamente pede ajuste de volume antes de qualquer outra
  providência.
- Erro de paridade durante a carga faz a máquina pedir para rebobinar
  e tentar de novo. Sem fita, ou com fita parada, a leitura desiste
  depois de alguns segundos e avisa, em vez de esperar para sempre.
- `SAVE` e `LOAD` consomem o resto da linha: nada de outro comando
  depois deles na mesma linha.
- Nome com mais de cinco caracteres é comparado só nos cinco
  primeiros. `SAVE PROGRAMA` e `LOAD PROGR` casam, porque os dois
  viram `PROGR`. Use nomes curtos e distintos desde o início.

### 12.2 Gravando dados: SAVE* e LOAD*

Além do programa inteiro, dá para gravar só os dados de uma matriz
numérica dimensionada, com `SAVE* nome` — repare no espaço depois do
asterisco — e trazê-los de volta com `LOAD* nome`, numa matriz já
dimensionada com as mesmas dimensões. Matriz de strings não é
aceita.

```basic
10 DIM PT(5)
20 FOR I=1 TO 5:PT(I)=I*100:NEXT I
30 SAVE* PT
RUN
```

E, numa sessão seguinte, depois de dimensionar igual:

```basic
10 DIM PT(5)
20 LOAD* PT
30 FOR I=1 TO 5:PRINT PT(I);:NEXT I
40 PRINT
RUN
```

É o mecanismo para guardar recordes, cadastro ou estado de jogo entre
sessões, sem gravar o programa junto. O cuidado é o mesmo do programa:
duas cópias, e conferir a carga antes de confiar.

### 12.3 TSAVE e TLOAD: blocos de máquina

Programa em linguagem de máquina mora na fita em outro formato: o
bloco que o comando `TLOAD` carrega e executa a partir do endereço
512. O comando novo `TSAVE` é a contraparte de gravação: ele grava um
trecho de memória nesse formato.

```basic
TSAVE "JOGO",512,2048
```

Isso grava 2048 bytes a partir do endereço 512, com o nome `JOGO`
entre aspas. As regras: nome literal entre aspas, de 1 a 12
caracteres (sem aspas, vazio ou maior que isso é erro de sintaxe);
endereço de 256 para cima; tamanho maior que zero; o fim do bloco
antes do endereço 49152, onde começa a ROM — fora disso, erro `?PI` e
nada é gravado. O `TSAVE` encerra a linha: nada pode vir depois dele,
nem após dois-pontos.

Para quem programa só em BASIC, `TSAVE`/`TLOAD` são assunto de
curiosidade e de compatibilidade com jogos em código de máquina. Para
quem um dia escrever a própria rotina em assembly e quiser guardá-la,
o caminho de ida e volta está completo: grava com `TSAVE`, carrega e
executa com `TLOAD`. Ao sair de um jogo carregado por `TLOAD`,
SHIFT+RESET volta ao BASIC preservando o programa que estava na
memória.

### 12.4 Organização da fita

Fita sem índice é fita perdida. Mantenha, no papel que acompanha a
caixinha, a lista do que foi gravado, na ordem, com o nome de cinco
caracteres de cada bloco. Anote também a posição do contador do
gravador no início de cada programa, se o seu gravador tiver
contador. Cinco minutos de anotação economizam meia hora de procura
com o ouvido no alto-falante.

### Exercícios do Capítulo 12

1. Grave um programa curto, apague a memória com `NEW`, carregue de
   volta e rode.
2. Grave duas cópias seguidas do mesmo programa e carregue a segunda.
3. Guarde uma matriz de recordes com `SAVE*` e recupere-a numa
   sessão nova.

---

## Capítulo 13 — Espiando a memória: PEEK, POKE e recursos de fita

### 13.1 PEEK e POKE

`PEEK(endereco)` lê o byte guardado num endereço de memória;
`POKE endereco,valor` escreve um byte. Endereço e valor são números
comuns; o endereço é considerado módulo 65536 e o valor guardado é um
byte, de 0 a 255.

```basic
10 POKE 12288,65
20 PRINT PEEK(12288)
RUN
```

Imprime 65, o valor que acabamos de guardar num endereço alto da RAM,
longe do programa. `POKE` em endereço de ROM não faz nada (ROM não se
escreve). `POKE` em endereço de variável de sistema faz o que aquela
variável manda — com o risco correspondente. A regra de ouro: só
escreva em endereço que você sabe o que é.

### 13.2 Endereços úteis ao programador BASIC

Poucos endereços merecem visita regular, e todos já apareceram neste
livro:

| Endereço | O que é |
|---:|---|
| 244 | bip de tecla: 1 ligado, 0 desligado (`BEEP`/`NOBEEP`) |
| 262 | modo da máquina: 255 é BASIC, 0 é jogo |
| 283 | código da última tecla detectada |
| 285 | diferente de zero se há tecla pressionada |
| 304 | cursor: `POKE 304,201` fixa, `POKE 304,195` pisca |
| 864 | ritmo: 0 é `FAST`, 1 é `SLOW` |

```basic
10 PRINT "MODO=";PEEK(262);" BIP=";PEEK(244)
20 POKE 304,201
30 INPUT "CURSOR PARADO. APERTE RETURN";A$
40 POKE 304,195
RUN
```

Não use `POKE 262,0` como atalho para nada: ele muda o modo da
máquina para jogo, desliga o bip e quebra o editor e o `INPUT`,
porque a decodificação do teclado muda junto. Para calar o bip de
tecla, o comando é `NOBEEP`.

A função `FRE` mede a memória: `FRE(0)` devolve os bytes livres para
programa e variáveis numéricas, e `FRE("")` devolve o espaço de
strings livre. Sem programa, `FRE(0)` marca 14614. Programa grande
que começa a dar erro `?FM` deve ser medido com `FRE` antes e depois
de dimensionar matrizes, para saber quem está comendo a memória.

### 13.3 Portas: INP, OUT, WAIT

Além da memória, há as portas de entrada e saída. `INP(porta)` lê um
byte da porta; `OUT porta,valor` escreve; `WAIT porta,mascara` espera
até que os bits indicados da porta fiquem ativos — sem limite de
tempo, portanto porta errada é travamento garantido, do qual só se
sai com reset.

A porta 128 é a do vídeo: é ela que os comandos gráficos programam.
Lê-la é inofensivo; escrever nela por fora dos comandos dessincroniza
o que o BASIC pensa que a tela é. Prefira os comandos gráficos e
deixe as portas para quando houver um periférico concreto do outro
lado. Este livro não precisa delas para nada — ficam registradas para
você saber que existem.

### 13.4 Recursos que vêm em fita

A ROM A conhece dois recursos cujo código não mora na ROM: ele é
carregado de fita na primeira ativação e guardado na memória alta,
ficando disponível até desligar a máquina. São eles:

- **Inteiros exatos**, ativados pelo comando novo `CLEAR2`: variáveis
  inteiras de 16 bits e de 32 bits, exatas até a última unidade, para
  contagem grande e dinheiro sem erro de arredondamento.
- **Modos de texto largos**, ativados pelo comando `COLUMN`: texto
  monocromático de 64 colunas por 32 linhas e texto colorido de 32
  colunas com minúsculas.

Nenhum exemplo deste livro usa esses recursos, de propósito: tudo
aqui roda só com a ROM e a fita do próprio programa. Quando um
projeto seu pedir inteiro exato ou tela de texto larga, saiba que o
caminho existe e que a primeira ativação pede a fita do bloco
correspondente. Até lá, o BASIC comum dá conta — e é ele que este
livro ensina.

### 13.5 CALL e USR, em uma página

`CALL endereco` chama uma sub-rotina em linguagem de máquina guardada
naquele endereço; a rotina deve terminar com a instrução de retorno
do processador. `USR(x)` chama a rotina apontada por um vetor em
memória e devolve um número, como uma função sua escrita em código de
máquina; sem rotina instalada, dá erro `?PI`. O exemplo mínimo de
`CALL` grava um retorno solitário e chama:

```basic
10 POKE 12288,201
20 CALL 12288
30 PRINT "VOLTOU"
RUN
```

201 é o código da instrução de retorno. Linguagem de máquina é outro
livro; aqui fica o registro de que a porta existe e de que o BASIC
conversa com ela nos dois sentidos.

### Exercícios do Capítulo 13

1. Mostre `FRE(0)` e `FRE("")` sem programa, depois com um programa
   grande e uma matriz dimensionada. Anote as diferenças.
2. Fixe o cursor com `POKE`, peça um dado, e devolva o cursor
   piscante.
3. Leia `PEEK(244)` antes e depois de `NOBEEP` e de `BEEP`.

---

## Capítulo 14 — Quando dá erro: diagnóstico e conserto

### 14.1 Lendo a mensagem

Erro em modo direto aparece como `?XX ERRO`; em programa, como
`?XX ERRO EM n`, com o número da linha onde a execução parou. As duas
letras são o código do erro. Os mais frequentes no dia a dia:

| Código | Significado | Causa típica |
|---|---|---|
| `?SN` | sintaxe | comando malformado; nome começando com palavra reservada |
| `?LI` | linha inexistente | `GOTO`/`GOSUB` para linha apagada |
| `?NF` | `NEXT` sem `FOR` | variável de laço reusada por dentro |
| `?RG` | `RETURN` sem `GOSUB` | caiu na sub-rotina sem chamar |
| `?FD` | fim dos dados | `READ` além do último `DATA` |
| `?PI` | parâmetro inválido | coordenada, cor ou canal fora da faixa |
| `?TI` | tipo incompatível | texto em variável numérica; desenhar em `TEXT` |
| `?DZ` | divisão por zero | denominador zerado |
| `?II` | índice fora da faixa | matriz menor que o uso |
| `?MR` | redimensionamento | `DIM` repetido na mesma matriz |
| `?FM` | falta memória | programa ou matriz grandes demais |
| `?SE` | estouro numérico | número além da faixa representável |
| `?CL` | string longa demais | colagem acima de 255 caracteres |
| `?DI` | só em programa | `INPUT` ou `DEF FN` em modo direto |
| `?NC` | não pode continuar | `CONT` sem pausa válida |
| `?FC` | função inválida | raio de `CIRCLE` fora de 0 a 127 |
| `?FO` | falta operando | expressão incompleta |

Mensagens que não são erro: `OK` (o prompt), `PAUSA EM n` (pausa por
`STOP` ou `^C`), `?REENTRE DADOS` (dado inválido no `INPUT`, a
máquina pede de novo) e `?IGNOROU EXTRA` (dado sobrando no `INPUT`).

### 14.2 Método de conserto

Diante de um erro, resista ao impulso de sair mudando linhas. O
método que funciona:

1. **Leia o código e a linha.** `?II ERRO EM 120` já diz: índice fora
   da faixa, na linha 120. Liste a linha com `LIST 120`.
2. **Confira os valores.** As variáveis continuam na memória depois
   do erro. Em modo direto, `PRINT` nas variáveis suspeitas mostra o
   estado no momento da quebra.
3. **Reproduza pequeno.** Se o programa é grande, isole o trecho que
   falha num programa mínimo. Metade dos defeitos se revela ao tentar
   isolá-los.
4. **Rastreie.** `TRON` mostra as linhas executadas; `STOP` estratégico
   congela a execução no ponto de interesse para exame com `PRINT` e
   retomada com `CONT`.
5. **Desconfie dos clássicos**, nesta ordem: nome de variável com as
   duas primeiras letras iguais às de outra; variável zerada por erro
   de digitação no nome; laço que nunca atualiza a variável testada;
   `IF` cujo resto da linha pertence a ele sem você querer; matriz
   sem `DIM` usando só 0 a 10; espaço de strings pequeno demais para
   texto montado em laço.

### 14.3 Erros que não dão mensagem

Os piores defeitos são os silenciosos: o programa roda até o fim e
entrega resposta errada. Contra eles, o remédio é teste com caso
conhecido: alimente o programa com dados cuja resposta você já sabe
(área de raio 1, média de números redondos, fatorial de 5) e confira.
Programa que acerta os casos conhecidos e trata as bordas — zero,
valor negativo, lista vazia, resposta fora do menu — está a meio
caminho de estar certo.

Guarde também o hábito de gravar a versão que funciona antes de
"melhorar" o programa. Melhoria que quebra tudo se desfaz carregando a
fita; sem fita, se desfaz de memória, que é o método lento e
doloroso.

### Exercícios do Capítulo 14

1. Provoque, um de cada vez, os erros `?SN`, `?LI`, `?DZ`, `?II` e
   `?TI`, e anote a linha que os produziu.
2. Pegue um programa seu que funciona, introduza um defeito silencioso
   (troque um sinal) e encontre-o com caso de teste conhecido.

---

## Capítulo 15 — Projetos finais

Quatro projetos que juntam o livro inteiro. Digite, rode, e depois
melhore: cada um tem sugestões de expansão no fim. É melhorando
programa que funciona que se aprende o que o capítulo não ensinou.

### 15.1 Jogo da forca de palavras

```basic
10 REM FORCA SIMPLES
20 HOME
30 RESTORE
40 N=INT(RND(1)*5)+1
50 FOR I=1 TO N:READ P$:NEXT I
60 L=LEN(P$)
70 D$=""
80 FOR I=1 TO L:D$=D$+"_":NEXT I
90 ER=0
100 HOME
110 PRINT "PALAVRA: ";D$
120 PRINT "ERROS: ";ER;" DE 6"
130 IF D$=P$ THEN PRINT "VOCE VENCEU":END
140 IF ER>=6 THEN PRINT "PERDEU. ERA ";P$:END
150 INPUT "LETRA";L$
160 L$=LEFT$(L$,1)
170 AC=0
180 ND$=""
190 FOR I=1 TO L
200 C$=MID$(P$,I,1)
210 IF C$=L$ THEN ND$=ND$+C$:AC=1
220 IF C$<>L$ THEN ND$=ND$+MID$(D$,I,1)
230 NEXT I
240 D$=ND$
250 IF AC=0 THEN ER=ER+1
260 GOTO 100
270 DATA "COMPUTADOR","TECLADO","FITA","CIRCULO","PROGRAMA"
RUN
```

O coração do jogo é a reconstrução da palavra exibida, letra a letra,
a cada palpite. Expansões: mais palavras no `DATA` (ajuste o sorteio),
desenhar a forca com caracteres, impedir palpite repetido guardando as
letras já tentadas numa string.

### 15.2 Cadastro com média e ordenação

```basic
10 REM CADASTRO DE NOTAS
20 DIM NM$(20),NT(20)
30 Q=0
40 HOME
50 PRINT "1 - INCLUIR"
60 PRINT "2 - LISTAR"
70 PRINT "3 - MEDIA"
80 PRINT "4 - SAIR"
90 INPUT "ESCOLHA";E
100 IF E=4 THEN END
110 IF E=1 THEN GOSUB 200
120 IF E=2 THEN GOSUB 300
130 IF E=3 THEN GOSUB 400
140 GOTO 40
200 REM INCLUIR
210 IF Q>=20 THEN PRINT "CADASTRO CHEIO":RETURN
220 Q=Q+1
230 INPUT "NOME";NM$(Q)
240 INPUT "NOTA";NT(Q)
250 RETURN
300 REM LISTAR
310 IF Q=0 THEN PRINT "VAZIO":RETURN
320 FOR I=1 TO Q
330 PRINT NM$(I),NT(I)
340 NEXT I
350 INPUT "RETURN PARA VOLTAR";A$
360 RETURN
400 REM MEDIA
410 IF Q=0 THEN PRINT "VAZIO":RETURN
420 S=0
430 FOR I=1 TO Q:S=S+NT(I):NEXT I
440 PRINT "MEDIA=";S/Q
450 INPUT "RETURN PARA VOLTAR";A$
460 RETURN
RUN
```

Menu, sub-rotinas, matrizes paralelas e acumulador: o esqueleto de
qualquer programa de cadastro. Expansões: ordenar por nota antes de
listar (Capítulo 9), procurar por nome, gravar as notas com `SAVE*`
ao sair e recuperar ao entrar (Capítulo 12).

### 15.3 Desenho generativo

```basic
10 REM FLORES DE CIRCULOS
20 GR6
30 FOR F=1 TO 12
40 CX=INT(RND(1)*128)
50 CY=INT(RND(1)*192)
60 COLOR=INT(RND(1)*3)+1
70 FOR R=4 TO 20 STEP 4
80 CIRCLE CX,CY,R
90 NEXT R
100 NEXT F
110 GOTO 110
RUN
```

Doze flores de círculos concêntricos em posições e cores sorteadas.
Rode várias vezes: cada execução é um quadro diferente. Expansões:
trocar de paleta com `COLOR2` a cada flor, fazer as flores crescerem
uma de cada vez com pausa, apagar tudo e recomeçar ao apertar uma
tecla (leitura instantânea do Capítulo 7).

### 15.4 Jogo de reflexo com som e placar

```basic
10 REM REFLEXO
20 HOME:NOBEEP
30 PRINT "APERTE UMA TECLA QUANDO OUVIR O BIP"
40 PT=0
50 FOR R=1 TO 5
60 PRINT "RODADA ";R;"... PREPARE"
70 FOR I=1 TO 500+INT(RND(1)*1500):NEXT I
80 TEMPO 100,2,1:SOUND 91,10,1
90 T=0
100 T=T+1
110 IF PEEK(285)=0 THEN GOTO 100
120 PRINT "TEMPO: ";T
130 PT=PT+T
140 FOR I=1 TO 800:NEXT I
150 NEXT R
160 BEEP
170 PRINT "TOTAL (MENOR E MELHOR): ";PT
RUN
```

O tempo é medido em voltas de laço, não em segundos — mas para
comparar jogadores na mesma máquina, volta de laço basta. Repare no
`NOBEEP` para o bip de tecla não entregar o momento do aperto, e no
`BEEP` devolvendo o estado normal ao fim. Expansões: penalizar quem
apertar antes do bip, guardar o recorde numa matriz gravada em fita,
mostrar o resultado em tela gráfica com círculos proporcionais ao
tempo.

### Para onde ir depois

Você já tem o essencial: entrada, decisão, repetição, organização,
texto, matrizes, gráfico, som, fita e diagnóstico de erro. O que
falta é prática com problema seu — o cadastro que você precisa, o
jogo que você imaginou, a conta que você faz toda semana. Escolha um,
escreva a versão mais simples que funciona, grave em fita e melhore
em camadas. É assim que se programa nesta máquina desde sempre: uma
linha de cada vez, com o `OK` esperando a próxima.

---

*Programação BASIC no MC-1000A — Preparado por Marcelo Coelho Silva.*
