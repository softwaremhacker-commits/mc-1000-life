# BASIC do MC-1000A em Lições

*Vinte lições curtas, uma ideia de cada vez, para o CCE MC-1000 com a ROM A*

Preparado por Marcelo Coelho Silva

---

## Como usar estas lições

Este curso foi feito para ser seguido com a máquina ligada e o livro
ao lado do teclado. São vinte lições em ordem: cada uma apresenta uma
ideia nova, mostra um programa curto para digitar na hora, explica o
que aconteceu e termina com exercícios. Nenhuma lição supõe a
seguinte, e todas supõem as anteriores. Se uma lição parecer fácil,
faça mesmo assim os exercícios dela: é neles que a ideia vira hábito.

Ao ligar, a ROM A anuncia:

```
MC-1000A CCE COLOR COMPUTER
14618 BYTES
OK
```

Os 14618 bytes são o espaço livre para programa e variáveis numa
máquina de 16 KiB de RAM. Parece pouco, e é: por isso os programas
deste curso são curtos de propósito. Quem aprende a dizer muito com
poucas linhas programa bem em qualquer máquina.

Três combinados valem do começo ao fim:

1. As listagens vêm em maiúsculas e sem acentos, como a máquina
   aceita. Digite exatamente o que está escrito, apertando RETURN ao
   fim de cada linha.
2. Linha com número é guardada como parte do programa. Linha sem
   número é comando direto: executa na hora e some.
3. Tudo aqui roda só com a ROM A. Os comandos novos dela — `GR6`,
   `COLOR2`, `HGR2`, `CIRCLE`, `BEEP` e `NOBEEP` — entram nas lições
   finais, quando você já tiver base para aproveitá-los. Nenhum
   programa depende de bloco carregado de fita além da própria fita
   em que você o gravar.

Não tenha medo de errar. Erro nesta máquina não quebra nada: ela
mostra um código curto, de duas letras, e espera a correção. A Lição
20 ensina a ler esses códigos; até lá, se algo der errado, confira a
digitação linha por linha contra a listagem.

## Sumário das lições

1. A máquina responde: comandos diretos
2. Guardando ordens: o primeiro programa
3. Contas: operadores e ordem
4. PRINT com apresentação
5. Variáveis: nomes que guardam valores
6. Perguntando: INPUT
7. Decidindo: IF
8. Desvios e menus: GOTO e ON
9. Repetindo com contagem: FOR e NEXT
10. Acumulando: soma, média, maior e menor
11. Sub-rotinas: GOSUB e RETURN
12. Dados no programa: DATA, READ e RESTORE
13. Funções prontas e o acaso: RND
14. Texto: strings e suas funções
15. Matrizes: muitos valores, um nome
16. Ordenar e procurar
17. Teclado sem espera: PEEK(285) e PEEK(283)
18. Desenho colorido: GR6, COLOR2 e CIRCLE
19. Som e o bip de tecla: TEMPO, SOUND, BEEP e NOBEEP
20. Fita, erros e projeto final

---

## Lição 1 — A máquina responde: comandos diretos

**Objetivo:** conversar com a máquina e usar o `PRINT` como
calculadora.

O `OK` na tela, com o cursor piscando, é o convite: a máquina espera
uma ordem. Enquanto você digita, nada acontece; a ordem só é entregue
quando você aperta **RETURN**. Experimente:

```basic
PRINT "BOM DIA"
```

A máquina imprime o texto entre aspas e devolve o `OK`. Isso foi um
**comando direto**: instrução sem número de linha, executada
imediatamente e esquecida em seguida. Agora uma conta:

```basic
PRINT 17+25
PRINT 17*25
PRINT 100/8
```

Saem ` 42 `, ` 425 ` e ` 12.5 `. Repare nos espaços em volta dos
números: número positivo impresso ganha um espaço antes e um depois.
É comportamento da máquina, não defeito. O asterisco multiplica, a
barra divide, e o sinal `^` eleva a potência: `PRINT 2^10` mostra
1024.

O teclado só escreve maiúsculas. As teclas que importam desde já:

- **RETURN** entrega a linha digitada.
- **RUBOUT** apaga o caractere à esquerda do cursor enquanto você
  ainda está digitando.
- **@** cancela a linha corrente inteira do que foi digitado; ela
  continua visível, mas vale só o que vier depois.
- **CTRL** com outra tecla produz controles: neste livro, `^C`
  significa CTRL e C juntos.
- Cada tecla produz um bip curto. Existe comando para desligar esse
  bip — `NOBEEP`, novo da ROM A —, mas ele fica para a Lição 19.

Comando se escreve por extenso nesta máquina. Não há abreviatura de
três letras, nem `?` no lugar de `PRINT`. Em compensação, combinar
**SHIFT** com uma letra produz de uma vez alguns comandos frequentes;
a legenda está impressa nas teclas. Usar o atalho é opcional, e o
curso inteiro escreve tudo por extenso.

**O que aconteceu:** você já sabe o essencial do diálogo — digitar,
apertar RETURN, ler a resposta. `PRINT` seguido de texto mostra o
texto; seguido de conta, mostra o resultado. Essa é a ferramenta que
você mais vai usar para conferir o que um programa está fazendo por
dentro.

**Exercícios**

1. Calcule em modo direto: 365 dividido por 7; 15 ao quadrado usando
   `^`; a soma de 1, 2, 3, ..., 10 escrevendo a conta inteira.
2. Imprima três frases suas, uma por comando.
3. Digite `PRINT 10/0` e anote a mensagem. Não se preocupe: é só a
   máquina dizendo que divisão por zero não existe. O código dela
   aparece de novo na Lição 20.

## Lição 2 — Guardando ordens: o primeiro programa

**Objetivo:** escrever, listar, corrigir e executar um programa
numerado.

Comando direto some depois de executado. Para guardar uma sequência de
ordens e repeti-la quando quiser, numere as linhas:

```basic
NEW
10 PRINT "PRIMEIRA"
20 PRINT "SEGUNDA"
30 PRINT "TERCEIRA"
RUN
```

O `NEW`, direto, apaga qualquer programa anterior. Crie o hábito:
todo programa novo começa com `NEW`, ou linhas velhas se misturam com
as novas e o resultado é uma bagunça difícil de enxergar. As linhas
numeradas foram apenas guardadas — nada aconteceu na tela além do eco
da digitação. O `RUN` executou o programa na ordem dos números.

Numerar de dez em dez deixa buracos para inserir linhas depois.
Digite `15 PRINT "INSERIDA"` e rode de novo: a linha nova entra no
lugar certo sozinha. Os números vão de 0 a 65535 e podem ser digitados
fora de ordem; a máquina ordena.

Para ver o que está guardado, `LIST`. Para ver só um trecho,
`LIST 10-20`. Para apagar uma linha, digite só o número dela e RETURN.
Para corrigir, redigite o número com o conteúdo certo: a versão nova
substitui a velha. Em linha longa, o comando direto `EDIT 20` abre o
editor da linha 20, onde espaço avança mostrando caracteres, `I`
insere, `D` apaga, RETURN grava e `Q` sai sem alterar. E `AUTO`
numera as linhas por você, de dez em dez, até você sair com `^C` —
útil ao digitar listagem longa deste livro.

Várias instruções cabem numa linha, separadas por dois-pontos:

```basic
10 PRINT "UM":PRINT "DOIS":PRINT "TRES"
```

Economiza memória, mas linha com seis comandos é difícil de corrigir.
Use com moderação. O limite é 254 caracteres por linha digitada.

Duas instruções de organização:

- `REM` faz a máquina ignorar o resto da linha. Serve de comentário:
  `10 REM TESTE DE TELA`. O comentário aparece no `LIST` e não
  executa. Comente o que o programa faz; daqui a três meses, você é
  outra pessoa.
- `END` encerra o programa. Sem ele, o programa termina na última
  linha, o que quase sempre basta. Ele se torna obrigatório quando há
  sub-rotinas depois do trecho principal (Lição 11).

Por fim, `HOME` limpa a tela de texto e põe o cursor no canto
superior esquerdo. Quase todo programa que conversa com o usuário
começa com ele. A tela de texto tem 32 colunas por 16 linhas; texto
mais comprido que 32 caracteres quebra sozinho para a linha seguinte.

```basic
NEW
10 REM CARTAO DE VISITA
20 HOME
30 PRINT "MARCELO"
40 PRINT "ESPIRITO SANTO"
50 PRINT "MC-1000A"
RUN
```

**Exercícios**

1. Escreva um programa que imprima seu nome, sua cidade e o ano, um
   por linha, começando com a tela limpa.
2. Digite as linhas fora de ordem (30, 10, 20), liste e confira.
3. Apague a linha do meio digitando só o número dela, rode, e depois
   insira uma linha nova no buraco.
4. Junte os três `PRINT` do cartão numa linha só, com `:`, e compare
   o `LIST` das duas versões.

## Lição 3 — Contas: operadores e ordem

**Objetivo:** dominar as cinco operações e a ordem em que a máquina
as resolve.

Os operadores são `+`, `-`, `*`, `/` e `^`. Quando vários aparecem
juntos, a máquina resolve nesta ordem: parênteses; potência; sinal de
menos na frente de um número; multiplicação e divisão; soma e
subtração. Empate se resolve da esquerda para a direita.

```basic
PRINT 2+3*4
PRINT (2+3)*4
PRINT 2^3*2
PRINT 20-6-4
```

Respostas: 14, 20, 16 e 10. Se a ordem natural não for a que você
quer, parênteses mandam — e parêntese a mais nunca fez mal. Na
dúvida, parentize: o programa fica mais claro e a máquina não cobra
por isso.

O número comum do BASIC é de **ponto flutuante**: guarda de cerca de
±2,9×10⁻³⁹ até ±1,7×10³⁸, com uns seis dígitos significativos
impressos. Para contas, contadores, coordenadas e preços, sobra.
Duas consequências práticas:

- Valores entre 0,01 e 999999 saem do jeito comum. Fora disso, a
  máquina usa notação científica: `1234567` imprime `1.23457E+06`, e
  `0.00001` imprime `1E-05`. O `E+06` quer dizer "vezes dez elevado a
  seis".
- Acima de 16.777.216, nem todo inteiro é representável exatamente:
  somar 1 pode andar de 2 em 2. Para o dia a dia, saiba do limite e
  siga em frente.

Dividir por zero é erro, inclusive `0/0`. Número grande demais para a
faixa também é erro. Número pequeno demais, ao contrário, vira zero
em silêncio. Potência de base negativa só aceita expoente inteiro:
`(-2)^3` vale -8.

Um programa que usa contas para alguma coisa:

```basic
NEW
10 HOME
20 PRINT "AREA DO RETANGULO"
30 PRINT "LARGURA 7, ALTURA 5"
40 PRINT "AREA =";7*5
50 PRINT "PERIMETRO =";2*(7+5)
RUN
```

Repare na linha 50: sem os parênteses, `2*7+5` daria 19, não 24.

**Exercícios**

1. Preveja antes de executar: `PRINT 1+2^3*2`, `PRINT (1+2)^3*2`,
   `PRINT 100/10/2`, `PRINT 100/(10/2)`. Confira.
2. Escreva um programa que calcule a área de um círculo de raio 5,
   usando 3.14159 como pi, e o comprimento da circunferência.
3. Quanto dá `PRINT 1/3`? E `PRINT 2/3`? Quantos dígitos a máquina
   mostra?

## Lição 4 — PRINT com apresentação

**Objetivo:** controlar espaçamento, colunas e posição na tela.

O `PRINT` aceita uma lista de itens, e o separador decide o
espaçamento:

- **Ponto e vírgula** cola o item seguinte logo após o anterior.
- **Vírgula** avança até o próximo campo de 14 caracteres — ótimo para
  tabelas simples.
- Terminar a lista com `;` ou `,` **suprime a quebra de linha**: o
  próximo `PRINT` continua na mesma linha.
- `PRINT` sozinho imprime uma linha em branco.

```basic
NEW
10 PRINT "A=";6*7
20 PRINT "UM","DOIS","TRES"
30 PRINT "SEM QUEBRA ";
40 PRINT "CONTINUA AQUI"
50 PRINT
60 PRINT "DEPOIS DA LINHA EM BRANCO"
RUN
```

Na linha 30, o espaço dentro das aspas é o que separa as duas frases.
Texto entre aspas sai exatamente como digitado; número ganha espaço
antes (se positivo) e depois, sempre. É por isso que a linha 10 mostra
`A= 42 `.

Dentro do `PRINT` moram três cláusulas de posicionamento: `TAB(n)`
avança até a coluna n, contando a partir de 1 (`TAB(0)` é erro);
`SPC(n)` imprime n espaços; `VTAB(n)` salta para a linha n da tela, de
0 a 15, mantendo a coluna.

```basic
NEW
10 HOME
20 PRINT TAB(10);"CENTRO"
30 PRINT "A";SPC(5);"B"
40 PRINT VTAB(12);"QUASE NO FIM DA TELA"
RUN
```

Com `HOME`, `TAB` e `VTAB` você monta telas de apresentação decentes
sem nenhum gráfico. Guarde a técnica: ela volta no projeto final.
Duas cláusulas vizinhas: `INVERSE` inverte o vídeo do texto impresso
dali em diante e `NORMAL` desfaz — lembre de desfazer antes de
devolver a tela, ou o prompt fica invertido. E `WIDTH n` define em que
coluna a saída quebra automaticamente; se a sua TV corta a direita da
tela, `WIDTH 29` resolve, e `WIDTH 32` volta à largura cheia.

**Exercícios**

1. Imprima os números de 1 a 5 separados por vírgula; depois, por
   ponto e vírgula. Compare.
2. Monte uma tela com seu nome no centro aproximado, com `HOME`,
   `VTAB` e `TAB`.
3. Imprima uma moldura de asteriscos de 32 colunas por 16 linhas,
   usando `VTAB` para a última linha. Cuidado: escrever no último
   caractere da tela rola tudo uma linha para cima.

## Lição 5 — Variáveis: nomes que guardam valores

**Objetivo:** guardar valores em nomes e reutilizá-los.

Uma **variável** é um nome que guarda um valor. Atribuir é escrever o
nome, o sinal `=` e o valor:

```basic
NEW
10 RA=5
20 AR=3.14159*RA*RA
30 PRINT "RAIO";RA;"AREA";AR
RUN
```

A palavra `LET` pode aparecer antes (`LET RA=5`), mas é opcional. O
`=` da atribuição não é igualdade: `X=X+1` pega o valor atual de X,
soma 1 e guarda de volta. É assim que contador anda.

Regras de nome, para não tropeçar:

- O nome começa com letra e continua com letras e dígitos.
- **Só os dois primeiros caracteres importam.** `CASA` e `CABO` são a
  mesma variável. Nome comprido serve de documentação, não de
  distinção — e pode virar armadilha se dois nomes começarem iguais.
- Nome não pode começar com palavra reservada da linguagem. `TOTAL`
  é lido como `TO` seguido de `TAL`; `NOTA` começa com `NOT`;
  `CONTA` começa com `CONT`; `LISTA` começa com `LIST`. Na dúvida,
  use nome de uma ou duas letras.
- Variável nunca atribuída vale zero. Cômodo e perigoso: digitar o
  nome errado não dá erro, cria outra variável zerada, e o programa
  entrega resposta errada em silêncio.

Nome terminado em `$` guarda texto — uma **string**:

```basic
NEW
10 NM$="MC-1000A"
20 PRINT "OLA, ";NM$
30 NM$=NM$+" E COMPANHIA"
40 PRINT NM$
RUN
```

O `+` entre strings **cola** uma na outra. Uma string guarda até 255
caracteres; colar além disso é erro. `NM$` e `NM` são variáveis
diferentes: uma guarda texto, a outra, número. Guardar texto em
variável numérica, ou número em variável de texto, é erro de tipo.

Espaços na digitação são ignorados fora das aspas, com uma exceção que
importa: dentro de nome, espaço separa. `PRINT X` imprime a variável
X; `PRINTX` é outra coisa — nome começando com palavra reservada, e
dá erro de sintaxe.

**Exercícios**

1. Guarde preço e quantidade em variáveis e imprima o total da compra
   com uma frase.
2. Faça `A=5`, depois `B=A`, depois `A=9`, e imprima A e B. O que
   aconteceu com B? Por quê?
3. Cole seu nome e sobrenome com um espaço no meio, usando três
   strings.

## Lição 6 — Perguntando: INPUT

**Objetivo:** receber dados de quem usa o programa.

Programa que só imprime cansa depressa. O `INPUT` para a execução,
mostra um `?` e espera o usuário digitar e apertar RETURN:

```basic
NEW
10 HOME
20 INPUT "SEU NOME";NM$
30 INPUT "SUA IDADE";ID
40 PRINT "OLA, ";NM$;". VOCE TEM";ID;"ANOS"
50 PRINT "DAQUI A 10 ANOS, TERA";ID+10
RUN
```

O texto entre aspas é a pergunta mostrada antes do `?`. Sem ele, o
`INPUT` mostra só o `?`, e o usuário adivinha o que responder.
Pergunte sempre com texto.

Várias variáveis numa linha de `INPUT` pedem vários dados, separados
por vírgula na digitação: `INPUT "LARGURA, ALTURA";L,A`. Se o usuário
digitar dados de menos, a máquina mostra outro `?` e espera o resto.
Se digitar dados de mais, ela avisa que ignorou o excesso e segue. Se
digitar texto onde se espera número, ela pede os dados de novo, em vez
de quebrar o programa por um erro de digitação alheio. Repare: o
`INPUT` só existe dentro de programa; digitado em modo direto, dá
erro.

Um programa que conversa de verdade:

```basic
NEW
10 HOME
20 PRINT "CONVERSOR DE MOEDA"
30 INPUT "QUANTOS REAIS";R
40 INPUT "COTACAO DO DOLAR";C
50 PRINT R;"REAIS VALEM";R/C;"DOLARES"
RUN
```

**Exercícios**

1. Pergunte largura e altura e imprima área e perímetro.
2. Pergunte três notas e imprima a média — sem laço ainda, somando na
   mão.
3. Rode o conversor digitando texto no lugar do número e veja a
   máquina pedir de novo. Depois digite dois números separados por
   vírgula num `INPUT` só e veja o aviso de excesso.

## Lição 7 — Decidindo: IF

**Objetivo:** fazer o programa escolher caminho conforme uma condição.

Comparar é produzir um valor: nesta máquina, comparação verdadeira
vale **-1** e falsa vale **0**.

```basic
PRINT 3>2
PRINT 3<2
PRINT 5=5
PRINT 5<>5
```

Saem -1, 0, -1, 0. Os sinais são `=`, `<>` (diferente), `<`, `>`,
`<=` e `>=`. Os conectivos lógicos são `NOT` (negação), `AND` (e) e
`OR` (ou), e operam bit a bit sobre inteiros: `12 AND 10` vale 8,
`NOT 0` vale -1. Para o uso comum — juntar condições —, leia `AND`
como "e" e `OR` como "ou" que funciona.

A forma básica da decisão é `IF condição THEN comando` ou
`IF condição THEN linha`. Se a condição for diferente de zero,
executa; se for zero, ignora o resto da linha e segue para a seguinte.

```basic
NEW
10 HOME
20 INPUT "SUA NOTA";N
30 IF N>=7 THEN PRINT "APROVADO":GOTO 50
40 PRINT "RECUPERACAO"
50 PRINT "FIM"
RUN
```

Não existe `ELSE` nesta máquina. O "senão" se faz desviando por cima,
como na linha 30: aprovado imprime e pula a linha 40. E atenção à
armadilha clássica: **tudo** o que vem depois do `THEN` na mesma
linha, inclusive após os dois-pontos, pertence ao `IF`. Na linha 30,
o `GOTO 50` só acontece se a nota for maior ou igual a 7 — que é
exatamente o que queremos, mas é preciso saber que é assim.

Também existe a forma curta `IF condição GOTO linha`, sem `THEN`.
Equivalente; escolha uma e seja consistente.

Validar entrada é o uso mais importante do `IF` no começo:

```basic
NEW
10 INPUT "NOTA DE 0 A 10";N
20 IF N<0 OR N>10 THEN PRINT "FORA DA FAIXA":GOTO 10
30 PRINT "NOTA ACEITA:";N
RUN
```

**Exercícios**

1. Pergunte a idade e diga se a pessoa já pode votar (16 anos ou
   mais), usando o desvio por cima.
2. Pergunte um número e diga se é positivo, negativo ou zero — três
   `IF` seguidos resolvem.
3. Valide um mês digitado (1 a 12), repetindo a pergunta enquanto
   estiver fora da faixa.

## Lição 8 — Desvios e menus: GOTO e ON

**Objetivo:** repetir trechos e oferecer escolhas numeradas.

`GOTO linha` manda a execução para a linha indicada, sempre, sem
condição. Combinado com `IF`, é o laço de quem não sabe quantas voltas
vai dar; sozinho, é o caminho de volta ao menu. Desviar para linha que
não existe dá erro — se você apagar uma linha, procure quem desviava
para ela.

Quando a escolha é um número pequeno que seleciona entre vários
caminhos, `ON` resolve numa linha só:

```basic
NEW
10 HOME
20 PRINT "1 - SOMAR"
30 PRINT "2 - SUBTRAIR"
40 PRINT "3 - SAIR"
50 INPUT "ESCOLHA";E
60 IF E<1 OR E>3 THEN GOTO 10
70 ON E GOTO 100,200,300
100 PRINT "VOCE ESCOLHEU SOMAR":GOTO 10
200 PRINT "VOCE ESCOLHEU SUBTRAIR":GOTO 10
300 PRINT "ATE LOGO":END
RUN
```

`ON E GOTO` desvia para a E-ésima linha da lista. Valor fracionário
trunca: 2.9 escolhe a segunda. E atenção: se E estiver fora da lista,
a execução simplesmente segue para a linha seguinte, sem erro — por
isso a validação da linha 60 vem antes, sempre. Existe também
`ON E GOSUB`, que chama a E-ésima sub-rotina em vez de desviar;
sub-rotina é a Lição 11.

Repare na estrutura do programa: menu, leitura, validação, desvio,
cada opção termina voltando ao menu, menos a de sair. Esse esqueleto
serve para quase todo programa interativo que você escrever nesta
máquina. Guarde-o.

Um aviso sobre `GOTO`: ele é ferramenta, não estilo de vida. Programa
que desvia para todo lado vira novelo. Use `GOTO` para voltar ao menu
e para repetir até uma condição, e prefira laço contado (próxima
lição) quando o número de voltas é conhecido.

**Exercícios**

1. Acrescente a opção 4, multiplicar, ao menu.
2. Faça um programa que pergunte "CONTINUA (S/N)" e repita enquanto a
   resposta for S. Dica: leia a resposta numa variável de texto e
   compare com `"S"`.
3. O que acontece se, no menu, você apagar a linha 60 e digitar 9?
   Preveja, rode e confira.

## Lição 9 — Repetindo com contagem: FOR e NEXT

**Objetivo:** repetir um trecho um número conhecido de vezes.

O par `FOR`/`NEXT` é o laço contado:

```basic
NEW
10 FOR I=1 TO 5
20 PRINT "VOLTA";I
30 NEXT I
40 PRINT "ACABOU. I VALE";I
RUN
```

A linha 10 cria a variável de controle `I` valendo 1 e marca o início
do trecho. O corpo executa, o `NEXT I` soma 1 ao `I` e volta enquanto
`I` não passar de 5. Ao sair, `I` vale 6 — o primeiro valor fora da
faixa, como mostra a linha 40. Escreva sempre o nome depois do
`NEXT`: pode omitir, mas o nome deixa claro qual laço está fechando.

`STEP` muda o incremento. Pode ser maior que 1, fracionário ou
negativo:

```basic
NEW
10 FOR I=10 TO 0 STEP -2:PRINT I;:NEXT I:PRINT
20 FOR X=0 TO 1 STEP .25:PRINT X;:NEXT X:PRINT
RUN
```

Saem ` 10  8  6  4  2  0 ` e ` 0 .25 .5 .75 1 `. Três comportamentos
herdados que surpreendem quem vem de outras máquinas:

- O teste é feito só no `NEXT`. Portanto `FOR I=3 TO 1`, sem passo
  negativo, executa o corpo **uma vez** antes de perceber que já
  passou. Se o laço pode não dever executar, proteja com `IF` antes.
- `STEP 0` nunca termina: a variável nunca avança. É laço infinito, e
  a saída é `^C`.
- Reusar a mesma variável num laço interno destrói o laço externo.
  Cada laço aninhado, um nome.

Laço dentro de laço desenha e enumera:

```basic
NEW
10 HOME
20 FOR L=1 TO 5
30 FOR C=1 TO L
40 PRINT "*";
50 NEXT C
60 PRINT
70 NEXT L
RUN
```

O laço interno depende do externo: na linha L, imprime L asteriscos.
Sai um triângulo. O `PRINT` vazio da linha 60 fecha cada fileira —
sem ele, os asteriscos sairiam todos numa linha só, porque o `PRINT`
da linha 40 termina com `;`.

**Exercícios**

1. Imprima a tabuada de um número pedido, de 1 a 10, com laço.
2. Some os números pares de 2 a 100 usando `STEP 2` e um acumulador
   (próxima lição, mas tente já: comece a soma em zero antes do laço).
3. Desenhe um retângulo de asteriscos de 20 por 6. Depois, um
   triângulo de cabeça para baixo.

## Lição 10 — Acumulando: soma, média, maior e menor

**Objetivo:** os quatro padrões que resolvem metade dos programas de
conta.

O padrão mais útil do BASIC inteiro é o **acumulador**: uma variável
que começa em zero e recebe, a cada volta do laço, mais um pedaço do
total.

```basic
NEW
10 SM=0
20 FOR I=1 TO 100
30 SM=SM+I
40 NEXT I
50 PRINT "SOMA DE 1 A 100:";SM
RUN
```

Sai 5050. Variações do mesmo padrão: **contar** quantos valores atendem
a uma condição (some 1 em vez do valor), tirar **média** (soma
dividida pela quantidade) e achar o **maior** ou o **menor** — o
padrão do campeão provisório, desafiado um a um:

```basic
NEW
10 HOME
20 INPUT "QUANTOS VALORES";Q
30 SM=0:CT=0
40 FOR I=1 TO Q
50 INPUT "VALOR";V
60 SM=SM+V
70 IF I=1 THEN MA=V:ME=V
80 IF V>MA THEN MA=V
90 IF V<ME THEN ME=V
100 IF V>100 THEN CT=CT+1
110 NEXT I
120 PRINT "MEDIA:";SM/Q
130 PRINT "MAIOR:";MA;" MENOR:";ME
140 PRINT "ACIMA DE 100:";CT
RUN
```

Repare na linha 70: o campeão começa no primeiro valor lido, não em
zero — se todos os valores forem negativos, começar o maior em zero
daria um maior que nunca foi digitado. E proteja a divisão: se Q for
zero, a linha 120 divide por zero. Valide Q antes do laço, como na
Lição 7.

Laço sem contador também existe: repetir até acontecer. Para essas
repetições, o par `IF`/`GOTO` continua sendo a ferramenta:

```basic
NEW
10 N=INT(RND(1)*100)+1
20 CT=0
30 INPUT "SEU PALPITE (1 A 100)";P
40 CT=CT+1
50 IF P<N THEN PRINT "MAIOR":GOTO 30
60 IF P>N THEN PRINT "MENOR":GOTO 30
70 PRINT "ACERTOU EM";CT;"TENTATIVAS"
RUN
```

Aqui aparece `RND(1)`, que devolve um número pseudoaleatório entre 0
(inclusive) e 1 (exclusive). A receita para inteiro de 1 a N é
`INT(RND(1)*N)+1`. O `RND` é assunto da Lição 13; por ora, use a
receita. Laço sem contador pede cuidado redobrado com a condição de
saída: confira se a variável testada muda dentro do laço, ou ele nunca
termina.

Por fim, o laço vazio: `FOR I=1 TO 600:NEXT I` não faz nada, só
consome tempo. É a pausa clássica desta máquina, ajustável pelo
limite. Use para ritmo de contagem regressiva e animação simples.

**Exercícios**

1. Receba 10 notas e mostre média, maior e menor.
2. Conte quantos números de 1 a 1000 são divisíveis por 7. Dica: o
   resto da divisão é `N-INT(N/7)*7`.
3. No jogo do palpite, limite a 7 tentativas e revele o número se o
   jogador não acertar.

## Lição 11 — Sub-rotinas: GOSUB e RETURN

**Objetivo:** dar nome a um trecho que se repete e chamá-lo de vários
pontos.

Quando um trecho se repete em vários pontos do programa, ele merece
virar **sub-rotina**: `GOSUB linha` chama, `RETURN` volta para depois
da chamada.

```basic
NEW
10 HOME
20 GOSUB 100
30 PRINT "MEIO DO PROGRAMA"
40 GOSUB 100
50 END
100 PRINT "----------------"
110 RETURN
RUN
```

A máquina lembra de onde cada `GOSUB` foi chamado; sub-rotina pode
chamar sub-rotina. O `END` da linha 50 é indispensável: sem ele, a
execução principal cairia na sub-rotina sem ser chamada, e o `RETURN`
solto daria erro. Organize o programa com o trecho principal primeiro,
`END`, e as sub-rotinas depois, numa faixa de linhas própria — 9000 em
diante, por exemplo.

Não há variáveis locais: a sub-rotina enxerga e altera as mesmas
variáveis do programa inteiro. Se o trecho principal está num laço
`FOR I` e a sub-rotina também usa `I`, um destrói o outro. Reserve
nomes para as sub-rotinas e não os reuse fora delas — ou, melhor,
documente com `REM` quais variáveis cada sub-rotina usa e quais ela
altera.

Para conta curta que se repete, existe função definida pelo usuário:

```basic
NEW
10 DEF FN Q(X)=X*X
20 PRINT FN Q(9);FN Q(12)
30 DEF FN C(X)=X*9/5+32
40 PRINT "25C EM F:";FN C(25)
RUN
```

`DEF FN nome(parametro)=expressao` define a função numa linha de
programa — em modo direto dá erro — e a chamada é `FN nome(valor)`. A
definição precisa **executar** antes da primeira chamada, portanto
ponha as definições no início do programa. O corpo pode usar outras
variáveis, que valem pelo momento da chamada. Um parâmetro só: para
conta com desvio ou vários passos, sub-rotina.

**Exercícios**

1. Faça uma sub-rotina que imprima uma moldura de título e chame-a
   três vezes com títulos diferentes guardados numa variável de texto.
2. Defina `FN` para área do círculo e use-a para raios 1, 2 e 3.
3. Escreva um programa com menu (Lição 8) em que cada opção é uma
   sub-rotina chamada com `ON E GOSUB`.

## Lição 12 — Dados no programa: DATA, READ e RESTORE

**Objetivo:** guardar tabelas de constantes dentro do programa.

Tabela de constantes — notas de uma música, coordenadas de um desenho,
nomes e preços — não deve ser digitada pelo usuário toda vez. Ela mora
no programa, em linhas `DATA`, e o `READ` distribui os valores às
variáveis, na ordem:

```basic
NEW
10 FOR I=1 TO 5
20 READ NM$,PR
30 PRINT NM$,PR
40 NEXT I
50 DATA LAPIS,2, CADERNO,15, BORRACHA,3
60 DATA REGUA,6, MOCHILA,120
RUN
```

O `DATA` pode ficar em qualquer lugar do programa e dividido em várias
linhas; o `READ` consome os valores na ordem em que aparecem,
atravessando linhas. String em `DATA` pode ir sem aspas quando não
contém vírgula nem espaço significativo; com vírgula, aspas
obrigatórias. Ler além do último `DATA` dá erro de fim de dados. O
tipo precisa casar: texto em variável numérica dá erro de tipo.

`RESTORE` rebobina a leitura para o primeiro `DATA`; `RESTORE linha`
rebobina para a linha indicada. É o que permite tocar a melodia de
novo, ou reler a tabela numa segunda passada:

```basic
NEW
10 FOR I=1 TO 7
20 READ N:PRINT N;
30 NEXT I
40 PRINT
50 RESTORE
60 READ N:PRINT "PRIMEIRO DE NOVO:";N
70 DATA 80,82,84,85,87,89,91
RUN
```

Esses números são códigos de nota musical — eles voltam na Lição 19.
Guarde a ideia: `DATA` é a memória de longo prazo do programa, e
`READ` com laço é como se lê uma tabela inteira sem escrever uma linha
por item.

**Exercícios**

1. Guarde em `DATA` os nomes e as populações aproximadas de cinco
   cidades e imprima a tabela com vírgula alinhando as colunas.
2. Leia dez números de `DATA` e mostre soma e média, sem pedir nada
   ao usuário.
3. Provoque o erro de fim de dados lendo um valor a mais, e anote o
   código.

## Lição 13 — Funções prontas e o acaso: RND

**Objetivo:** usar as funções numéricas da ROM e sortear com controle.

Além das que você define, a ROM traz funções prontas. Ângulos são em
radianos, não em graus.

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

Detalhes que evitam surpresa: `INT` arredonda para baixo, não para
zero — `INT(-2.5)` vale -3. `SQR` de negativo e `LOG` de zero ou
negativo dão erro de parâmetro. `LOG` é natural, apesar do nome; log
de base 10 é `LOG(X)/LOG(10)`. Não há arco-seno nem arco-cosseno
prontos, mas eles saem do `ATN`, e `4*ATN(1)` é uma aproximação de pi
boa o bastante para desenho.

Arredondar para o inteiro mais próximo não tem função própria; a
receita é `INT(X+.5)` para positivo. Truncar em direção a zero é
`SGN(X)*INT(ABS(X))`. Resto da divisão de A por B, para positivos, é
`A-INT(A/B)*B` — você já usou isso para par ou ímpar.

O `RND` merece parágrafo próprio. `RND(1)` devolve o próximo número
pseudoaleatório entre 0 (inclusive) e 1 (exclusive). As receitas:

- Inteiro de 1 a N: `INT(RND(1)*N)+1`.
- Inteiro de A a B: `INT(RND(1)*(B-A+1))+A`.
- Escolher um item de uma lista de N: sorteie o índice e leia a
  matriz ou o `DATA` correspondente.

```basic
NEW
10 HOME
20 FOR I=1 TO 20
30 PRINT INT(RND(1)*6)+1;
40 NEXT I
50 PRINT
RUN
```

Vinte jogadas de dado. Rode várias vezes: cada execução é uma sequência
diferente, porque a semente do gerador avança com o uso da máquina.
Argumento zero ou negativo do `RND` tem comportamento próprio de
semente; para o uso comum, `RND(1)` sempre.

**Exercícios**

1. Imprima uma tabela de raízes quadradas de 1 a 20, com o número e a
   raiz alinhados por vírgula.
2. Simule 1000 jogadas de um dado e conte quantas vezes saiu cada
   face. (Matriz é a Lição 15; por ora, seis contadores servem, ou
   tente adivinhar a matriz.)
3. Calcule pi por `4*ATN(1)` e compare com 3.14159.

## Lição 14 — Texto: strings e suas funções

**Objetivo:** cortar, medir, converter e varrer texto.

String guarda até 255 caracteres. O `+` cola, e a comparação com `=`,
`<>`, `<`, `>` vale pela ordem dos códigos, caractere a caractere —
como só há maiúsculas, a ordem é a do alfabeto sem acento. As funções:

| Função | Devolve |
|---|---|
| `LEN(a$)` | comprimento, espaços incluídos |
| `LEFT$(a$,n)` | os n primeiros caracteres |
| `RIGHT$(a$,n)` | os n últimos caracteres |
| `MID$(a$,i[,n])` | n caracteres a partir da posição i, contando de 1 |
| `CHR$(n)` | o caractere de código n |
| `ASC(a$)` | o código do primeiro caractere |
| `STR$(x)` | o número virado texto |
| `VAL(a$)` | o número lido do início do texto |

Detalhes: pedir a `LEFT$` mais caracteres do que a string tem devolve
a string inteira, sem erro; n igual a zero devolve string vazia.
`MID$` sem o n devolve da posição i até o fim; posição menor que 1 é
erro. `VAL` para no primeiro caractere que não faz parte do número, e
texto sem número no começo vale zero, sem erro — cômodo para entrada
tolerante, perigoso quando zero não é resposta aceitável. `STR$` de
positivo traz o espaço de sinal junto. E `CHR$(7)` bipa, sempre —
guarde para a Lição 19.

A ferramenta de varrer texto é o laço com `MID$` de um caractere:

```basic
NEW
10 INPUT "FRASE";F$
20 CT=0
30 FOR I=1 TO LEN(F$)
40 C$=MID$(F$,I,1)
50 IF C$="A" OR C$="E" OR C$="I" OR C$="O" OR C$="U" THEN CT=CT+1
60 NEXT I
70 PRINT "VOGAIS:";CT
RUN
```

E inverter um texto é o mesmo laço de trás para frente, colando:

```basic
NEW
10 INPUT "PALAVRA";P$
20 R$=""
30 FOR I=LEN(P$) TO 1 STEP -1
40 R$=R$+MID$(P$,I,1)
50 NEXT I
60 PRINT R$
RUN
```

Programa que monta texto longo em laço e falha sem motivo aparente
costuma precisar de mais espaço de strings: o comando `CLEAR 1000` no
início reserva 1000 bytes para strings (o padrão ao ligar é 512).
Durante a colagem, a string velha e a nova coexistem e consomem o
dobro — é por isso que montar texto grande pede folga.

**Exercícios**

1. Peça um nome completo e imprima só o primeiro nome (procure o
   espaço varrendo com `MID$`).
2. Conte quantos espaços há numa frase.
3. Centralize um título numa linha de 32 colunas usando `LEN` e `TAB`:
   a coluna de início é `INT((32-LEN(T$))/2)+1`.

## Lição 15 — Matrizes: muitos valores, um nome

**Objetivo:** guardar coleções de valores e percorrê-las com laço.

Até aqui, cada valor tinha seu nome. Para cem notas, cem nomes não
servem. A **matriz** guarda muitos valores sob um nome só, cada um com
um índice:

```basic
NEW
10 DIM NT(5)
20 FOR I=1 TO 5
30 PRINT "NOTA";I;
40 INPUT NT(I)
50 NEXT I
60 SM=0
70 FOR I=1 TO 5:SM=SM+NT(I):NEXT I
80 PRINT "MEDIA:";SM/5
90 PRINT "NOTAS:";
100 FOR I=1 TO 5:PRINT NT(I);:NEXT I
110 PRINT
RUN
```

`DIM NT(5)` reserva as posições de índice 0 a 5 — seis posições; usamos
de 1 a 5 por clareza, e a posição 0 fica de sobra. Sem `DIM`, o
primeiro uso cria matriz de 0 a 10, e o erro de índice aparece depois,
longe da causa. Dimensione sempre. Redimensionar a mesma matriz é
erro; índice além do limite é erro; índice negativo é erro. Cada
número guardado ocupa 4 bytes: faça a conta antes de dimensionar grade
grande — `DIM G(50,50)` são 2601 números, mais de 10 KB dos seus 14.

Matriz de texto funciona igual, com `$`: `DIM NM$(20)`. E duas
dimensões servem para grade — tabuleiro, mapa, tabela:

```basic
NEW
10 DIM G(3,3)
20 FOR L=1 TO 3
30 FOR C=1 TO 3
40 G(L,C)=L*10+C
50 PRINT G(L,C),
60 NEXT C
70 PRINT
80 NEXT L
RUN
```

Nomes e valores juntos pedem duas matrizes paralelas, `NM$(I)` e
`VL(I)`, percorridas pelo mesmo índice. É o cadastro mínimo desta
máquina, e a próxima lição ordena um deles.

**Exercícios**

1. Guarde 10 números sorteados de 1 a 100 numa matriz e imprima só os
   maiores que 50.
2. Faça uma matriz de 7 posições com os dias da semana vindos de
   `DATA` e pergunte um número de 1 a 7 para mostrar o dia.
3. Monte uma grade 8×8 de zeros e um de uns na diagonal principal, e
   imprima a grade.

## Lição 16 — Ordenar e procurar

**Objetivo:** pôr uma matriz em ordem e achar um valor nela.

Ordenar é a operação que todo cadastro pede mais cedo ou mais tarde. O
método mais simples de entender é o da bolha: percorrer a matriz
comparando vizinhos e trocando os que estiverem fora de ordem,
repetindo até uma passada inteira não trocar nada. Na forma com
contagem fixa de passadas:

```basic
NEW
10 DIM A(5)
20 DATA 42,7,19,3,25,11
30 FOR I=0 TO 5:READ A(I):NEXT I
40 FOR I=0 TO 4
50 FOR J=0 TO 4-I
60 IF A(J)>A(J+1) THEN T=A(J):A(J)=A(J+1):A(J+1)=T
70 NEXT J
80 NEXT I
90 FOR I=0 TO 5:PRINT A(I);:NEXT I:PRINT
RUN
```

A troca da linha 60 usa uma variável temporária `T`: sem ela, guardar
`A(J+1)` em `A(J)` destruiria o valor que ainda precisa ir para
`A(J+1)`. Cada passada empurra o maior restante para o fim, por isso o
laço interno encolhe (`4-I`). Para dezenas de itens, a bolha basta;
para centenas, ela demora — mas cem itens já são 400 bytes de matriz,
e nesta máquina o tamanho do problema costuma ser honesto.

Ordenar nomes com valores pede trocar nas duas matrizes paralelas ao
mesmo tempo:

```basic
NEW
10 DIM NM$(4),VL(4)
20 DATA ANA,30, BIA,10, CAIO,50, DUDA,20, ELI,40
30 FOR I=0 TO 4:READ NM$(I),VL(I):NEXT I
40 FOR I=0 TO 3
50 FOR J=0 TO 3-I
60 IF VL(J)<=VL(J+1) THEN GOTO 80
70 T=VL(J):VL(J)=VL(J+1):VL(J+1)=T
75 T$=NM$(J):NM$(J)=NM$(J+1):NM$(J+1)=T$
80 NEXT J
90 NEXT I
100 FOR I=0 TO 4:PRINT NM$(I),VL(I):NEXT I
RUN
```

Procurar é varrer até achar, guardando a posição:

```basic
NEW
10 DIM A(4)
20 DATA 10,20,30,40,50
30 FOR I=0 TO 4:READ A(I):NEXT I
40 INPUT "PROCURAR";P
50 PS=-1
60 FOR I=0 TO 4
70 IF A(I)=P AND PS<0 THEN PS=I
80 NEXT I
90 IF PS<0 THEN PRINT "NAO ACHEI":GOTO 110
100 PRINT "POSICAO:";PS
110 PRINT "FIM"
RUN
```

A posição começa em -1, valor impossível de índice, que significa "não
achei". A condição `PS<0` na linha 70 faz guardar só a primeira
ocorrência. Se a matriz estiver ordenada, dá para procurar mais rápido
dividindo o intervalo ao meio a cada passo — exercício para quando a
varredura simples ficar lenta, o que nesta máquina acontece com
matrizes de centenas de itens.

**Exercícios**

1. Ordene dez números sorteados e mostre antes e depois.
2. No cadastro de nomes e valores, ordene por nome em vez de valor.
   O que muda na linha 60?
3. Procure um nome numa matriz de nomes e mostre o valor dele.

## Lição 17 — Teclado sem espera: PEEK(285) e PEEK(283)

**Objetivo:** ler o teclado sem parar o programa — a base de todo jogo.

O `INPUT` espera o usuário digitar e apertar RETURN. Para formulário,
perfeito. Para jogo — mover uma nave enquanto o programa desenha,
desvia e conta pontos —, é inútil: o programa precisa *espiar* o
teclado sem parar.

Nesta ROM não há função pronta de leitura instantânea. O que existe é
melhor de entender: dois endereços de memória que a varredura de
teclado mantém atualizados, legíveis com `PEEK` — função que lê o byte
guardado num endereço:

- `PEEK(285)` é diferente de zero quando há uma tecla pressionada
  agora.
- `PEEK(283)` guarda o código da última tecla detectada.

Combinando os dois, monta-se a leitura instantânea:

```basic
NEW
10 I$=""
20 IF PEEK(285) THEN I$=CHR$(PEEK(283))
30 IF I$="Q" THEN END
40 IF I$<>"" THEN PRINT "TECLA: ";I$
50 GOTO 10
RUN
```

Rode e aperte teclas: cada uma aparece na tela sem o programa parar
para esperar. Segure uma tecla: ela é percebida uma vez e o programa
segue rodando — nesta ROM, tecla segurada não congela a execução.
Aperte Q para sair. O código da tecla é o código do caractere: `CHR$`
transforma código em caractere e `ASC` faz o caminho inverso. Comparar
o código direto, sem converter, também funciona e é um pouco mais
rápido: `IF PEEK(285) AND PEEK(283)=81 THEN END` sai com a tecla Q,
cujo código é 81. Códigos úteis: letras de 65 (`A`) a 90 (`Z`),
dígitos de 48 (`0`) a 57 (`9`), espaço 32, RETURN 13.

Com leitura instantânea e posicionamento de cursor, já dá para mover
um objeto:

```basic
NEW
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
principal enxuto. E os controles do sistema continuam valendo durante
a execução: `^C` interrompe (mostra `PAUSA EM n` e aceita `CONT` para
retomar), `^S` pausa até outra tecla ser apertada e solta, e segurar a
barra de espaço freia a execução comando a comando. Editar o programa
depois de uma pausa invalida o `CONT`.

**Exercícios**

1. Faça um programa que conte quantas vezes a tecla de espaço foi
   apertada enquanto um laço conta até um limite grande, e mostre o
   total ao fim.
2. No programa do asterisco, acrescente uma parede de `#` numa coluna
   e impeça o asterisco de atravessá-la.
3. Faça um cronômetro de reflexo: espere um tempo aleatório com laço
   vazio, mostre "AGORA!" e conte voltas de laço até o usuário apertar
   uma tecla.

## Lição 18 — Desenho colorido: GR6, COLOR2 e CIRCLE

**Objetivo:** desenhar com os modos gráficos, incluindo os novos da
ROM A.

Além do texto de 32×16, a máquina tem quatro modos gráficos. Entrar num
modo gráfico limpa a tela; `TEXT` volta ao texto. A origem (0,0) fica
no canto superior esquerdo, x cresce para a direita e y cresce para
baixo — atenção, é o contrário do gráfico de matemática.

| Comando | Resolução | Cores |
|---|---|---|
| `GR` | 128×64 | 4 cores |
| `GR6` | 128×192 | 4 cores |
| `HGR` | 256×192 | preto e branco |
| `HGR2` | 256×192 | preto e verde |

`GR6` e `HGR2` são novos da ROM A. O `GR6` é o modo colorido de
trabalho deste curso: 128 pontos de largura por 192 de altura, quatro
cores ao mesmo tempo. O `HGR` original sempre foi preto e branco; o
espelho novo, `HGR2`, é preto e verde — o "2" não quer dizer "melhor",
quer dizer "o outro". Não há janela de texto reservada nos modos
gráficos: `PRINT` em modo gráfico escreve por cima do desenho, com
resultado ilegível. Planeje a alternância: instruções em texto, jogo
em gráfico, placar final em texto.

A cor de desenho se escolhe com sinal de igual — `COLOR=3`, e não
`COLOR 3`, que é erro de sintaxe. O número vai de 0 a 3 e escolhe, ao
mesmo tempo, uma de duas paletas inteiras:

| Índice | `COLOR=n` (paleta 1) | `COLOR2=n` (paleta 2) |
|---:|---|---|
| 0 | verde | bege |
| 1 | amarelo | ciano |
| 2 | azul | magenta |
| 3 | vermelho | laranja |

`COLOR=n` seleciona a cor n da paleta 1; `COLOR2=n`, comando novo,
seleciona a cor n da paleta 2. O que fica guardado na memória de vídeo
é só o índice de 0 a 3; a paleta é uma chave da tela inteira. Trocar
de paleta, portanto, **recolore tudo na hora, sem redesenhar nada** —
efeito de piscada e animação praticamente de graça:

```basic
NEW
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

O retângulo alterna entre vermelho e laranja, e o fundo entre verde e
bege. Aperte `^C` para parar e digite `TEXT` para voltar.

`PLOT x,y` acende um ponto com a cor atual; a forma com `TO` traça
linhas ligando os pontos em sequência. `PLOT TO x,y`, sem ponto
inicial, continua do último ponto traçado. `UNPLOT` apaga, com as
mesmas formas. `DRAW dx,dy` traça linha relativa ao último ponto
(deslocamentos podem ser negativos) e `UNDRAW` apaga do mesmo jeito.
`SET x,y` redefine o ponto de partida sem desenhar. Coordenada fora da
faixa do modo dá erro; desenhar em modo `TEXT` também; coordenada
fracionária trunca.

Desenhar círculo ponto a ponto com trigonometria é lento e sai torto.
A ROM A traz o comando pronto, novo: `CIRCLE X,Y,R` desenha o círculo
de centro (X,Y) e raio R, com a cor e a paleta atuais, em qualquer
modo gráfico. Sem parênteses, com vírgulas, nessa ordem. O raio vai de
0 a 127; raio zero plota só o centro; círculo que passa da borda é
recortado sem erro.

```basic
NEW
10 GR6
20 COLOR=3:CIRCLE 64,96,60
30 COLOR=1:CIRCLE 64,96,40
40 COLOR2=2:CIRCLE 64,96,20
50 GOTO 50
RUN
```

Combinando `CIRCLE` com laço e com matemática, saem padrões que à mão
levariam a tarde inteira. E animar é desenhar, esperar um pouco,
apagar desenhando o mesmo com a cor 0 (a cor do fundo) e desenhar
deslocado — a posição só muda depois de apagar, senão sobra rastro.

**Exercícios**

1. Desenhe uma casa: quadrado, telhado triangular e porta, com
   `PLOT ... TO ...` no `GR6`, cada parte numa cor.
2. Desenhe círculos de raios crescentes encostados na borda esquerda,
   alternando as duas paletas.
3. Plote a senoide `Y=96+INT(80*SIN(X/10))` para X de 0 a 127, com um
   eixo horizontal antes. Depois troque `SIN` por `COS` e some as
   duas.

## Lição 19 — Som e o bip de tecla: TEMPO, SOUND, BEEP e NOBEEP

**Objetivo:** tocar notas em três canais e governar o bip do teclado.

O som tem três canais independentes, que podem tocar ao mesmo tempo.
Dois comandos comandam tudo:

- `TEMPO envelope,compasso,canal` prepara um canal: o envelope (0 a
  255) molda o volume da nota — valor menor, ciclo mais curto; o
  compasso (0 a 3) regula a velocidade geral, de rápido a lento; o
  canal é 1, 2 ou 3. Prepare cada canal uma vez, salvo para mudar o
  compasso.
- `SOUND nota,duracao,canal` toca: a nota é um código de 0 a 255,
  cobrindo 96 notas em oito oitavas; a duração vai de 0 (curta) a 255
  (longa); o canal, 1 a 3. Fora dessas faixas, erro de parâmetro.
  Tocar em canal não preparado produz resultado imprevisível.

Os códigos de nota sobem com a altura: na região dos exemplos deste
curso, 80, 82, 84, 85, 87, 89 e 91 sobem uma escala maior. Cada oitava
soma 12 códigos. Uma sirene de dois tons, o programa de som mais curto
que existe:

```basic
NEW
10 TEMPO 150,2,1
20 SOUND 87,15,1
30 SOUND 96,15,1
40 GOTO 20
RUN
```

`^C` para. E a escala, com as notas vindas de `DATA` — os números da
Lição 12, finalmente com som:

```basic
NEW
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
abaixo. Disparar as notas dos canais em sequência rápida faz o ouvido
ouvir acorde, porque cada canal sustenta a sua nota. A pausa entre
notas é o laço vazio da linha 70: sem ela, as notas se atropelam.
Ajuste o limite do laço ao andamento desejado, junto com o compasso do
`TEMPO`. Efeitos sonoros de jogo são notas curtas em sequência rápida:
descida de códigos para queda, subida para prêmio, alternância rápida
para alarme.

Cada tecla apertada produz um bip. Em programa longo de digitação,
numa sala silenciosa, o bip cansa. Os comandos novos `NOBEEP` e `BEEP`
desligam e religam **só o bip de tecla** — no prompt, no editor,
durante o `INPUT` e durante a execução. São palavras únicas, sem
argumento, e são palavras reservadas: não servem como nome de
variável.

```basic
NEW
10 NOBEEP
20 INPUT "SEU NOME (SEM BIP AO DIGITAR)";NM$
30 BEEP
40 PRINT "OLA, ";NM$
RUN
```

O que o `NOBEEP` **não** desliga: o `SOUND`/`TEMPO`, o bip de fim de
linha ao digitar além da largura da tela e o `PRINT CHR$(7)`, que bipa
sempre, com o bip de tecla ligado ou desligado. E bipar pelo `CHR$(7)`
também não muda o estado do bip de tecla. São dois mecanismos
independentes: `NOBEEP` cala o teclado, não a máquina. O estado pode
ser consultado: `PEEK(244)` vale 1 com o bip ligado e 0 com ele
desligado. Ao ligar o micro, o bip nasce ligado. Programa que desliga
o bip deve religar antes de terminar — devolver a máquina como
encontrou é etiqueta.

**Exercícios**

1. Toque a escala descendo, do código 91 ao 80.
2. Faça um alarme alternando dois códigos bem distantes, dez vezes.
3. Componha uma melodia curta de oito notas em `DATA`, toque-a com
   acompanhamento uma oitava abaixo e repita com `RESTORE`.
4. Escreva um programa que desligue o bip de tecla, peça três dados e
   religue o bip antes de mostrar o resultado. Confira `PEEK(244)`
   antes e depois.

## Lição 20 — Fita, erros e projeto final

**Objetivo:** guardar o trabalho, ler mensagens de erro e juntar o
curso inteiro num programa só.

### Guardando o trabalho

O armazenamento do MC-1000A é a fita cassete. Programa se grava com
`SAVE nome` e se carrega com `LOAD nome`, onde o nome tem até cinco
caracteres alfanuméricos e é a chave de busca na fita: ao carregar, a
máquina pula os blocos de nome diferente e carrega o que casa. Nome
com mais de cinco caracteres é comparado só nos cinco primeiros — use
nomes curtos e distintos desde o início. `SAVE` e `LOAD` consomem o
resto da linha: nada de outro comando depois deles na mesma linha.
Carregar programa apaga o que estava na memória: grave antes o que não
quer perder.

O ritual de gravação: posicione a fita num trecho livre, aperte
RECORD+PLAY no gravador **antes** de dar o comando, digite `SAVE JOGO`
e aperte RETURN, e espere o `OK` voltar antes de parar o gravador.
Para carregar: rebobine até antes do bloco, aperte PLAY, digite
`LOAD JOGO` e RETURN. Durante a carga, listras coloridas na tela são
normais. Volume em torno de três quartos do máximo e controle de tom
no meio costumam ser o ponto certo; carga que falha repetidamente pede
ajuste de volume antes de qualquer outra providência. Erro de paridade
faz a máquina pedir para rebobinar e tentar de novo. Grave sempre
**duas cópias**, em trechos diferentes da fita, e mantenha no papel da
caixinha o índice do que foi gravado, na ordem, com o nome de cinco
caracteres de cada bloco.

Além do programa inteiro, dá para gravar só os dados de uma matriz
numérica dimensionada, com `SAVE* nome` — repare no espaço depois do
asterisco — e trazê-los de volta com `LOAD* nome`, numa matriz já
dimensionada com as mesmas dimensões. Matriz de strings não é aceita.
É o mecanismo para guardar recordes entre sessões.

E há o bloco de máquina: `TLOAD` carrega da fita um bloco de código de
máquina e o executa a partir do endereço 512; o comando novo `TSAVE`
grava um trecho de memória nesse formato, com nome entre aspas de 1 a
12 caracteres. Para quem programa só em BASIC, é assunto de
curiosidade e compatibilidade com jogos em código de máquina. Ao sair
de um jogo carregado por `TLOAD`, SHIFT+RESET volta ao BASIC
preservando o programa que estava na memória.

Para medir memória: `FRE(0)` devolve os bytes livres para programa e
variáveis numéricas, e `FRE("")` o espaço de strings livre. Sem
programa, `FRE(0)` marca 14614. E `CLEAR` zera variáveis e strings sem
apagar o programa; `CLEAR 1000` reserva 1000 bytes para strings, o
remédio clássico para programa que monta texto longo em laço.

### Quando dá erro

Erro em modo direto aparece como `?XX ERRO`; em programa, como
`?XX ERRO EM n`, com a linha onde a execução parou. Os mais frequentes:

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
`STOP` ou `^C`), `?REENTRE DADOS` (dado inválido no `INPUT`, a máquina
pede de novo) e `?IGNOROU EXTRA` (dado sobrando no `INPUT`).

O método que funciona diante de um erro: leia o código e a linha;
liste a linha; confira os valores das variáveis suspeitas com `PRINT`
em modo direto — elas continuam na memória depois do erro; reproduza o
defeito num programa mínimo; rastreie com `TRON` ou congele com `STOP`
estratégico e retome com `CONT`. E desconfie dos clássicos, nesta
ordem: nome de variável colidindo nas duas primeiras letras; variável
zerada por erro de digitação no nome; laço que nunca atualiza a
variável testada; resto da linha pertencendo ao `IF` sem você querer;
matriz sem `DIM`; espaço de strings pequeno demais.

Os piores defeitos são os silenciosos: o programa roda até o fim e
entrega resposta errada. Contra eles, teste com caso conhecido —
alimente o programa com dados cuja resposta você já sabe e confira —
e grave a versão que funciona antes de "melhorar" o programa.

### Projeto final: quiz com placar, desenho e som

Este programa junta o curso: menu, dados em `DATA`, matriz de
perguntas, validação, leitura de tecla sem espera, desenho no `GR6`
com `CIRCLE` e `COLOR2`, som nos canais e bip de tecla governado.
Digite, rode e depois melhore.

```basic
NEW
10 REM QUIZ DO MC-1000A
20 HOME:NOBEEP
30 PRINT "QUIZ - 5 PERGUNTAS"
40 PRINT "RESPONDA COM A, B OU C"
50 PRINT "APERTE UMA TECLA PARA COMECAR"
60 IF PEEK(285)=0 THEN GOTO 60
70 PT=0
80 FOR Q=1 TO 5
90 READ P$,A$,B$,C$,CR$
100 HOME
110 PRINT "PERGUNTA";Q
120 PRINT P$
130 PRINT "A) ";A$
140 PRINT "B) ";B$
150 PRINT "C) ";C$
160 INPUT "RESPOSTA";R$
170 IF R$<>CR$ THEN PRINT "ERRADO. ERA ";CR$:GOTO 200
180 PT=PT+1
190 PRINT "CERTO!"
200 FOR I=1 TO 700:NEXT I
210 NEXT Q
220 HOME
230 PRINT "VOCE ACERTOU";PT;"DE 5"
240 TEMPO 100,2,1
245 IF PT=0 THEN GOTO 290
250 FOR I=1 TO PT
260 SOUND 79+I*2,8,1
270 FOR J=1 TO 300:NEXT J
280 NEXT I
290 PRINT "APERTE UMA TECLA PARA O TROFEU"
300 IF PEEK(285)=0 THEN GOTO 300
310 GR6
320 FOR R=10 TO 10+PT*10 STEP 10
330 COLOR=1+INT(R/10)-INT(R/20)*2
340 CIRCLE 64,96,R
350 NEXT R
360 COLOR2=3:CIRCLE 64,96,5
370 FOR I=1 TO 1500:NEXT I
380 TEXT:BEEP
390 PRINT "FIM DO QUIZ. ATE LOGO"
400 DATA "QUANTAS CORES TEM O GR6","2","4","16","B"
410 DATA "QUAL COMANDO DESENHA CIRCULO","CIRCLE","PLOT","HOME","A"
420 DATA "QUANTOS CANAIS DE SOM","1","2","3","C"
430 DATA "QUAL TECLA SAI DO PROGRAMA DO ASTERISCO","W","Q","S","B"
440 DATA "O QUE PEEK(285) INDICA","ERRO","TECLA PRESSIONADA","COR","B"
RUN
```

Repare nas peças: o `NOBEEP` da linha 20 cala o bip durante o jogo e o
`BEEP` da linha 380 devolve o estado normal; as linhas 60 e 300 esperam
tecla com a leitura instantânea, sem `INPUT`; as perguntas moram em
`DATA` e são lidas uma a uma; o troféu é um conjunto de círculos
concêntricos cujo tamanho depende do placar, com o centro na segunda
paleta; e a fanfarra toca uma nota por acerto. Expansões: mais
perguntas, embaralhar a ordem sorteando índices, guardar o recorde
numa matriz gravada com `SAVE*`, penalizar resposta fora de A/B/C
repetindo a pergunta em vez de contar como erro.

### Para onde ir depois

Você já tem o essencial: entrada, decisão, repetição, organização,
texto, matrizes, teclado vivo, gráfico, som, fita e diagnóstico de
erro. O que falta é prática com problema seu — o cadastro que você
precisa, o jogo que você imaginou, a conta que você faz toda semana.
Escolha um, escreva a versão mais simples que funciona, grave em fita
em duas cópias e melhore em camadas. É assim que se programa nesta
máquina: uma linha de cada vez, com o `OK` esperando a próxima.

---

*BASIC do MC-1000A em Lições — Preparado por Marcelo Coelho Silva.*
