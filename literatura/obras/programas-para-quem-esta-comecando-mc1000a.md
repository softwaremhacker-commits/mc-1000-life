# Programas para Quem Está Começando no MC-1000A

*Vinte e quatro programas curtos, comentados linha a linha, para digitar, rodar e mudar*

Preparado por Marcelo Coelho Silva

---

## Antes do primeiro programa

Este livro não é um curso: é uma caixa de programas. Cada capítulo
traz um programa completo e curto — nenhum passa de umas trinta linhas
—, explica o que ele faz, comenta a listagem trecho a trecho e termina
sugerindo mudanças para você fazer. A ideia é aprender programando:
digite, rode, mexa, quebre, conserte. Quem só lê listagem não aprende;
quem muda a listagem e vê o efeito, aprende.

Todos os programas rodam no CCE MC-1000 com a ROM A, aquela que ao
ligar anuncia `MC-1000A CCE COLOR COMPUTER` e `14618 BYTES`. Os
comandos novos dessa ROM — `GR6` e `COLOR2` para desenho colorido,
`HGR2` para alta resolução em preto e verde, `CIRCLE` para círculos
prontos, `BEEP` e `NOBEEP` para o bip de tecla — aparecem nos
programas finais, sempre explicados onde aparecem. Nenhum programa
depende de bloco carregado de fita: cada um roda só com a ROM A e,
quando você quiser guardá-lo, com a própria fita dele.

### Como digitar

1. Ligue a máquina e espere o `OK`.
2. Digite `NEW` e RETURN, para apagar qualquer programa anterior.
3. Digite as linhas numeradas, uma por vez, com RETURN ao fim de
   cada uma. As listagens estão em maiúsculas e sem acentos porque é
   assim que a máquina aceita o texto.
4. Digite `RUN` e RETURN para executar. `LIST` mostra o que foi
   guardado; para corrigir uma linha, redigite o número com o
   conteúdo certo.

Errou uma linha? Nada quebra. A máquina mostra um código de erro de
duas letras e o número da linha, e espera. Confira a linha contra a
listagem, corrija e rode de novo. Durante a execução, `^C` (CTRL e C
juntos) interrompe o programa; `^S` pausa até outra tecla ser apertada
e solta. Vários programas de desenho e de som rodam sem parar de
propósito — é com `^C` que você sai deles, e com `TEXT` que volta do
modo gráfico para o texto.

### Como ler os comentários

Depois de cada listagem vem a explicação em blocos: "linhas 10–30"
quer dizer que aquelas linhas são comentadas juntas. Não é preciso
decorar nada. Se uma palavra nova aparecer — variável, laço, matriz —,
ela é explicada no programa em que aparece pela primeira vez, e os
programas seguintes a usam sem cerimônia. Por isso a ordem importa um
pouco: os oito primeiros são de aquecimento, os do meio fazem contas
úteis e joguinhos, e os últimos desenham, tocam e leem o teclado sem
parar o programa.

Uma observação de leitura: número impresso ganha um espaço antes (se
for positivo) e um depois. Quando a saída esperada aparece neste
livro como ` 42 `, os espaços fazem parte da saída de verdade.

## Sumário dos programas

**Aquecimento**

1. Cartão de visita
2. Idade em dias
3. Troco da padaria
4. Tabuada completa
5. Contagem do foguete
6. Média de notas
7. O maior de três
8. Par ou ímpar

**Contas e jogos de texto**

9. Soma até zero
10. Adivinhe o número
11. Dois dados
12. Cara ou coroa com placar
13. Conversor de temperatura
14. Juros simples
15. Lista de compras
16. Nome ao contrário
17. Conta as vogais
18. Senha de entrada

**Desenho, som e teclado vivo**

19. Casa no GR6
20. Círculos que trocam de paleta
21. Bola quicando
22. Piano de teclas
23. Melodia guardada em DATA
24. Alvo que se move

---

## Programa 1 — Cartão de visita

**O que faz:** limpa a tela e apresenta um nome com moldura de
asteriscos. É o programa mais simples do livro — e já ensina tela,
texto e apresentação.

```basic
10 REM CARTAO DE VISITA
20 HOME
30 PRINT "****************************"
40 PRINT "*                          *"
50 PRINT "*        MARCELO           *"
60 PRINT "*     ESPIRITO SANTO       *"
70 PRINT "*                          *"
80 PRINT "****************************"
RUN
```

**Linha a linha.** A linha 10 é comentário: `REM` faz a máquina
ignorar o resto da linha, e o texto fica guardado para quem listar o
programa depois. A 20, `HOME`, limpa a tela de texto (32 colunas por
16 linhas) e leva o cursor ao canto superior esquerdo. As linhas
30–80 imprimem a moldura. Repare que a moldura tem 28 asteriscos de
largura, menos que as 32 colunas da tela: sobra margem dos dois lados
e nada quebra para a linha seguinte. Texto entre aspas sai exatamente
como foi digitado, espaços incluídos — é assim que o nome fica
centrado: contando espaços à mão.

**Experimente mudar.** Troque o nome e a cidade pelos seus, ajustando
os espaços para centrar. Troque os asteriscos por `#` ou por `=`.
Acrescente uma linha com o ano. Se o nome for comprido demais e a
linha passar de 32 caracteres, a máquina quebra o texto sozinha e a
moldura desmonta — encurte até caber.

## Programa 2 — Idade em dias

**O que faz:** pergunta a idade em anos e responde quantos dias de
vida isso representa, mais ou menos.

```basic
10 REM IDADE EM DIAS
20 HOME
30 PRINT "QUANTOS ANOS VOCE TEM?"
40 INPUT ID
50 DI=ID*365
60 PRINT "SAO CERCA DE";DI;"DIAS DE VIDA"
70 PRINT "E";DI*24;"HORAS ACORDADO OU NAO"
RUN
```

**Linha a linha.** A linha 40 é a novidade: `INPUT ID` para o
programa, mostra um `?` e espera você digitar um número e apertar
RETURN. O número digitado vai parar na **variável** `ID` — um nome que
guarda um valor. A linha 50 cria outra variável, `DI`, guardando a
conta `ID*365`. O sinal `=` aqui não é igualdade de matemática: é
"guarde o resultado da direita no nome da esquerda". Nas linhas 60 e
70, o `PRINT` mistura texto e número com ponto e vírgula, que cola um
item no outro sem pular de linha. O espaço entre "DE" e o número vem
do próprio número impresso; o espaço depois dele também.

Variável nunca atribuída vale zero. Isso é cômodo e perigoso: se você
digitar `DI` errado numa linha e `DJ` na outra, a máquina não reclama
— usa zero e o programa entrega resposta errada sem dar erro. Confira
os nomes com carinho.

**Experimente mudar.** Some os anos bissextos: `DI=ID*365+INT(ID/4)`.
Pergunte também o mês de nascimento e refine a conta. Imprima os
minutos e os segundos de vida — repare quando a máquina passa a usar
notação científica, com `E+` no meio do número.

## Programa 3 — Troco da padaria

**O que faz:** pergunta o valor da compra e o dinheiro entregue, e
calcula o troco — avisando se faltar dinheiro.

```basic
10 REM TROCO
20 HOME
30 INPUT "VALOR DA COMPRA";VC
40 INPUT "DINHEIRO ENTREGUE";DE
50 TR=DE-VC
60 IF TR<0 THEN PRINT "FALTA DINHEIRO!":GOTO 90
70 IF TR=0 THEN PRINT "PAGOU EXATO. OBRIGADO!":GOTO 90
80 PRINT "TROCO:";TR
90 PRINT "VOLTE SEMPRE"
RUN
```

**Linha a linha.** Nas linhas 30 e 40 o `INPUT` ganha um texto entre
aspas antes do ponto e vírgula: é a pergunta mostrada ao usuário,
seguida do `?`. Bem melhor que um `?` mudo. A linha 50 calcula o
troco. As linhas 60 e 70 decidem: `IF condição THEN comando` executa
o comando só se a condição for verdadeira. Repare no `GOTO 90` depois
dos dois-pontos — tudo o que vem depois do `THEN` na mesma linha,
inclusive após o `:`, pertence ao `IF`. Ou seja: se faltar dinheiro,
imprime o aviso **e** desvia para o fim, pulando o cálculo do troco.
Não existe `ELSE` nesta máquina; o "senão" se faz desviando por cima,
como aqui.

**Experimente mudar.** Pergunte quantos pães e o preço de cada um, e
calcule a compra antes do troco. Faça o programa repetir para o
próximo cliente com um `GOTO 20` no fim — e pense em como sair dele
(`^C` sempre funciona).

## Programa 4 — Tabuada completa

**O que faz:** pergunta um número e imprime a tabuada dele, de 1 a 10,
em colunas alinhadas.

```basic
10 REM TABUADA
20 HOME
30 INPUT "TABUADA DE QUE NUMERO";N
40 FOR I=1 TO 10
50 PRINT N;"X";I;"=";N*I
60 NEXT I
70 PRINT "FIM DA TABUADA DO";N
RUN
```

**Linha a linha.** O par `FOR`/`NEXT` é o **laço contado**: a linha 40
cria a variável `I` valendo 1 e marca o início do trecho que repete;
a linha 50 imprime uma linha da tabuada; a linha 60, `NEXT I`, soma 1
ao `I` e volta ao corpo enquanto `I` não passar de 10. Ao sair do
laço, `I` vale 11. Escreva sempre o nome depois do `NEXT`: pode
omitir, mas o nome deixa claro qual laço está fechando, e laço dentro
de laço sem nome vira confusão.

Na linha 50, tudo é colado com `;`. A saída fica ` 7 X 3 = 21 `, com
os espaços que os números ganham sozinhos. Para alinhar em colunas de
verdade, a vírgula no `PRINT` avança até o próximo campo de 14
caracteres — experimente trocar os `;` por `,` e comparar.

**Experimente mudar.** Tabuada de 1 a 20. Tabuada de todos os números
de 2 a 9, com um laço dentro do outro (um `FOR` para o número, outro
para o multiplicador) e uma pausa entre uma tabuada e outra. Some
`STEP` ao laço: `FOR I=10 TO 1 STEP -1` conta de trás para frente.

## Programa 5 — Contagem do foguete

**O que faz:** conta de 10 até 0, com pausa entre os números, e
anuncia a decolagem.

```basic
10 REM FOGUETE
20 HOME
30 PRINT "PREPARAR PARA DECOLAR"
40 FOR I=10 TO 0 STEP -1
50 PRINT I;"..."
60 FOR J=1 TO 600:NEXT J
70 NEXT I
80 PRINT "DECOLOU!"
RUN
```

**Linha a linha.** A linha 40 usa `STEP -1`: o passo do laço é -1, e a
contagem desce. Sem `STEP`, o passo é 1. A linha 60 é um **laço
vazio**: repete 600 vezes sem fazer nada, só para gastar tempo. É a
maneira clássica de esperar nesta máquina — a duração depende da
velocidade dela e do tamanho do laço, então ajuste o 600 ao seu gosto:
maior, mais lento. Repare que o laço vazio usa a variável `J`, e não
`I`: reusar a variável do laço de fora dentro do laço de dentro
destrói a contagem externa, defeito clássico e silencioso.

Três comportamentos de laço que surpreendem: o teste é feito só no
`NEXT`, portanto `FOR I=3 TO 1` sem passo negativo executa o corpo uma
vez antes de perceber; `STEP 0` nunca termina, porque a variável
nunca avança; e, ao sair, a variável guarda o primeiro valor fora da
faixa.

**Experimente mudar.** Contagem de 5 em 5 descendo de 100. Acrescente
um bip a cada número com `PRINT CHR$(7);` — o caractere de código 7
bipa sempre. Faça a pausa acelerar conforme a contagem desce, usando
o próprio `I` no limite do laço vazio.

## Programa 6 — Média de notas

**O que faz:** pergunta quantas notas são, recebe uma a uma, e mostra
a média com a situação do aluno.

```basic
10 REM MEDIA
20 HOME
30 INPUT "QUANTAS NOTAS";Q
40 SM=0
50 FOR I=1 TO Q
60 PRINT "NOTA";I;
70 INPUT N
80 SM=SM+N
90 NEXT I
100 MD=SM/Q
110 PRINT "MEDIA:";MD
120 IF MD>=7 THEN PRINT "APROVADO":GOTO 140
130 PRINT "RECUPERACAO"
140 PRINT "FIM"
RUN
```

**Linha a linha.** O padrão central é o **acumulador**: `SM` começa em
zero (linha 40) e cada volta do laço soma a nota nova nele (linha 80,
`SM=SM+N` — pegue o valor atual, some, guarde de volta). Quase todo
programa de conta usa esse padrão: soma, contagem, total de vendas.
Na linha 60, o `PRINT` termina com `;`, então o `?` do `INPUT` da
linha seguinte aparece na mesma linha, depois de "NOTA 1". A média sai
na linha 100, e a decisão das linhas 120–130 é o desvio por cima do
Programa 3.

Repare que o programa não sabe de antemão quantas notas são: o limite
do laço é a variável `Q`. Laço com limite variável é o que separa
programa de exercício de programa de verdade.

**Experimente mudar.** Guarde também a maior nota: comece com `MA=0` e,
dentro do laço, `IF N>MA THEN MA=N`. Mostre maior e menor no fim.
Valide cada nota entre 0 e 10, repetindo a pergunta se vier fora da
faixa. E se `Q` for zero? A divisão da linha 100 dá erro — proteja com
um `IF` antes.

## Programa 7 — O maior de três

**O que faz:** recebe três números e diz qual é o maior, sem guardar
os três ao mesmo tempo.

```basic
10 REM MAIOR DE TRES
20 HOME
30 INPUT "PRIMEIRO NUMERO";A
40 MA=A
50 INPUT "SEGUNDO NUMERO";A
60 IF A>MA THEN MA=A
70 INPUT "TERCEIRO NUMERO";A
80 IF A>MA THEN MA=A
90 PRINT "O MAIOR E";MA
RUN
```

**Linha a linha.** A ideia é a do "campeão até agora": `MA` guarda o
maior visto até o momento. O primeiro número vira campeão por falta de
concorrente (linha 40); cada número seguinte só toma o lugar se for
maior (linhas 60 e 80). A variável `A` é reusada para cada entrada,
porque o valor antigo não interessa mais depois de comparado. Esse
padrão — campeão provisório desafiado um a um — aparece em qualquer
programa que procura máximo, mínimo, recorde ou vencedor.

**Experimente mudar.** Ache o menor em vez do maior. Receba dez
números com um laço, em vez de três na mão. Conte quantos números
foram maiores que 100, com um contador que soma 1 a cada vez:
`IF A>100 THEN CT=CT+1`.

## Programa 8 — Par ou ímpar

**O que faz:** diz se um número inteiro é par ou ímpar, e repete a
pergunta até você digitar zero.

```basic
10 REM PAR OU IMPAR
20 HOME
30 PRINT "DIGITE ZERO PARA SAIR"
40 INPUT "NUMERO INTEIRO";N
50 IF N=0 THEN PRINT "ATE LOGO":END
60 M=N-INT(N/2)*2
70 IF M=0 THEN PRINT N;"E PAR":GOTO 40
80 PRINT N;"E IMPAR"
90 GOTO 40
RUN
```

**Linha a linha.** A linha 60 calcula o resto da divisão por 2 sem
operador de resto: `INT(N/2)` é a metade arredondada para baixo
(`INT` devolve o maior inteiro menor ou igual ao valor), multiplicada
por 2 e subtraída do número. Se sobra 0, é par; se sobra 1, é ímpar.
A estrutura geral é o **laço de pergunta**: pergunta, trata, volta a
perguntar com `GOTO 40`, e a saída é um valor combinado — zero, aqui.
A linha 50 usa `END` para encerrar; sem ele, o programa cairia na
linha 60 com N=0 e diria que zero é par, o que é verdade, mas não é a
despedida que queremos.

Atenção ao `INT` com negativos: `INT(-2.5)` vale -3, porque arredonda
para baixo, não para zero. Para o resto de número negativo, o
resultado da linha 60 pode ser -1 em vez de 1 — mas o teste `M=0`
continua separando par de ímpar corretamente.

**Experimente mudar.** Diga também se o número é múltiplo de 3 e de 5.
Troque a saída: sair quando o usuário responder "S" a uma pergunta de
"CONTINUA (S/N)", lendo a resposta numa variável de texto.

## Programa 9 — Soma até zero

**O que faz:** recebe valores um a um, somando e contando, até você
digitar zero; então mostra total, quantidade e média.

```basic
10 REM SOMA ATE ZERO
20 HOME
30 SM=0:CT=0
40 INPUT "VALOR (0 ENCERRA)";V
50 IF V=0 THEN GOTO 90
60 SM=SM+V:CT=CT+1
70 GOTO 40
90 PRINT "TOTAL:";SM
100 PRINT "VALORES:";CT
110 IF CT>0 THEN PRINT "MEDIA:";SM/CT
RUN
```

**Linha a linha.** Nem toda repetição tem número conhecido de voltas.
Aqui quem decide o fim é o usuário, com um valor combinado: zero. A
estrutura é pergunta (40), teste de saída (50), tratamento (60) e volta
(70). Repare que o zero de encerramento **não** entra na soma nem na
contagem, porque o teste vem antes do tratamento. Inverter essas duas
linhas é o erro clássico deste padrão: o encerramento contaminaria a
média. A linha 110 protege a divisão: se o primeiro valor já for zero,
não há média para mostrar, e dividir por `CT=0` daria erro.

Este é o esqueleto de caixa registradora, lista de compras e qualquer
entrada de tamanho desconhecido. Guarde-o.

**Experimente mudar.** Encerre com valor negativo em vez de zero, para
poder somar zeros de verdade. Mostre também o maior valor digitado.
Pergunte preço e quantidade de cada item e some o produto.

## Programa 10 — Adivinhe o número

**O que faz:** a máquina sorteia um número de 1 a 100 e você tenta
adivinhar, com dicas de "maior" e "menor".

```basic
10 REM ADIVINHE
20 HOME
30 N=INT(RND(1)*100)+1
40 CT=0
50 INPUT "SEU PALPITE (1 A 100)";P
60 CT=CT+1
70 IF P<N THEN PRINT "MAIOR":GOTO 50
80 IF P>N THEN PRINT "MENOR":GOTO 50
90 PRINT "ACERTOU EM";CT;"TENTATIVAS"
100 INPUT "DE NOVO (S/N)";R$
110 IF R$="S" THEN GOTO 30
120 PRINT "ATE LOGO"
RUN
```

**Linha a linha.** A linha 30 sorteia: `RND(1)` devolve um número
pseudoaleatório entre 0 (inclusive) e 1 (exclusive); multiplicar por
100 dá de 0 a quase 100; `INT` corta a parte fracionária, dando de 0 a
99; somar 1 desloca para 1 a 100. A receita geral para inteiro de 1 a
N é `INT(RND(1)*N)+1` — decore esta, ela serve para dado, carta,
posição e qualquer sorteio. O resto é o laço de pergunta do Programa
8, com contador de tentativas e a pergunta de revanche na linha 100,
lida numa variável de texto e comparada com `"S"`.

Estratégia para o jogador: chutar sempre o meio do intervalo restante
acerta em no máximo 7 tentativas. Se você sempre passa disso, está
chutando mal, não tendo azar.

**Experimente mudar.** Limite a 7 tentativas e revele o número ao
esgotar. Sorteie de 1 a 1000. Inverta o jogo: você pensa o número e a
máquina adivinha, perguntando se é maior, menor ou igual — a máquina
chutando o meio do intervalo é um programa curto e muito instrutivo.

## Programa 11 — Dois dados

**O que faz:** joga dois dados mil vezes e conta quantas vezes cada
soma, de 2 a 12, aparece. Mostra por que o 7 é a soma mais provável.

```basic
10 REM DOIS DADOS
20 HOME
30 DIM CT(12)
40 FOR I=1 TO 1000
50 D=INT(RND(1)*6)+1+INT(RND(1)*6)+1
60 CT(D)=CT(D)+1
70 NEXT I
80 FOR S=2 TO 12
90 PRINT "SOMA";S;":",CT(S)
100 NEXT S
RUN
```

**Linha a linha.** A novidade é a **matriz**: `DIM CT(12)` reserva
treze posições numeradas de 0 a 12 sob o nome `CT`, e `CT(D)` é a
posição de índice D. Aqui cada posição conta quantas vezes a soma
correspondente saiu — o índice **é** o significado, truque que dispensa
procurar onde guardar. A linha 50 joga os dois dados com a receita do
programa anterior. A linha 60 soma 1 no contador da soma sorteada.
Sem `DIM`, o primeiro uso cria matriz de 0 a 10 — e o erro de índice
aparece depois, longe da causa, quando a soma 11 ou 12 sair.
Dimensionar sempre, com folga consciente, é o hábito certo. Cada
número guardado ocupa 4 bytes: faça a conta antes de dimensionar grade
grande.

A vírgula na linha 90 alinha as contagens em campo de 14 caracteres.

**Experimente mudar.** Um dado só, 600 jogadas: as seis faces devem
sair parecidas. Três dados, somas de 3 a 18. Desenhe um gráfico de
barras com asteriscos proporcionais à contagem — um `FOR` interno
imprimindo `*` sem quebra de linha resolve.

## Programa 12 — Cara ou coroa com placar

**O que faz:** você escolhe cara ou coroa, a máquina joga a moeda, e o
placar acumula até você sair.

```basic
10 REM CARA OU COROA
20 HOME
30 VC=0:VM=0
40 INPUT "CARA OU COROA (C/K, 0 SAI)";R$
50 IF R$="0" THEN GOTO 120
60 IF R$<>"C" AND R$<>"K" THEN PRINT "DIGITE C OU K":GOTO 40
70 M=INT(RND(1)*2)
80 IF M=0 THEN PRINT "SAIU CARA"
90 IF M=1 THEN PRINT "SAIU COROA"
100 IF (M=0 AND R$="C") OR (M=1 AND R$="K") THEN VC=VC+1:PRINT "VOCE GANHOU":GOTO 40
110 VM=VM+1:PRINT "A MAQUINA GANHOU":GOTO 40
120 PRINT "VOCE";VC;"X";VM;"MAQUINA"
RUN
```

**Linha a linha.** Coroa virou K porque C já é cara — decisão de
interface que o prompt explica, como deve ser. A linha 60 valida a
resposta antes de jogar: entrada inválida não consome jogada. A moeda
é `INT(RND(1)*2)`, que dá 0 ou 1 com igual chance. A linha 100 junta
as duas maneiras de ganhar com `AND` e `OR`, entre parênteses para a
leitura não depender da ordem de avaliação. E repare, de novo: tudo
depois do `THEN` pertence ao `IF`, inclusive o `GOTO 40` — quem ganha
volta a jogar sem passar pela linha 110.

**Experimente mudar.** Melhor de cinco: encerre quando alguém chegar a
3. Apostas com fichas: comece com 100, aposte antes de cada jogada,
dobre ou perca. Valide a aposta contra o saldo, como a linha 60 valida
a escolha.

## Programa 13 — Conversor de temperatura

**O que faz:** converte entre Celsius e Fahrenheit, nos dois sentidos,
com menu.

```basic
10 REM TEMPERATURA
20 HOME
30 PRINT "1 - CELSIUS PARA FAHRENHEIT"
40 PRINT "2 - FAHRENHEIT PARA CELSIUS"
50 PRINT "3 - SAIR"
60 INPUT "ESCOLHA";E
70 IF E<1 OR E>3 THEN GOTO 20
80 ON E GOTO 100,200,300
100 INPUT "GRAUS CELSIUS";C
110 PRINT C;"C =";C*9/5+32;"F"
120 GOTO 20
200 INPUT "GRAUS FAHRENHEIT";F
210 PRINT F;"F =";(F-32)*5/9;"C"
220 GOTO 20
300 PRINT "ATE LOGO"
RUN
```

**Linha a linha.** É o esqueleto de menu: opções impressas, leitura,
validação (linha 70), desvio com `ON` (linha 80), cada opção termina
voltando ao menu. O `ON E GOTO` desvia para a E-ésima linha da lista;
fora da lista, seguiria para a linha seguinte sem erro — por isso a
validação vem antes. Nas contas, repare nos parênteses da linha 210:
`(F-32)*5/9` subtrai antes de multiplicar; sem eles, `F-32*5/9`
multiplicaria primeiro e daria outro resultado. A ordem de avaliação é
parênteses, potência, multiplicação e divisão, soma e subtração.

Confira com valores conhecidos: 0 °C são 32 °F; 100 °C são 212 °F;
-40 é igual nos dois. Programa que acerta os casos conhecidos está a
meio caminho de estar certo.

**Experimente mudar.** Acrescente Kelvin (C + 273.15). Imprima uma
tabela de conversão de 0 a 100 °C, de 10 em 10, com laço. Arredonde o
resultado para uma casa decimal: `INT(X*10+.5)/10` para positivo.

## Programa 14 — Juros simples

**O que faz:** dado capital, taxa mensal e meses, mostra o montante
mês a mês.

```basic
10 REM JUROS
20 HOME
30 INPUT "CAPITAL";CP
40 INPUT "TAXA AO MES (POR CENTO)";TX
50 INPUT "MESES";MS
60 PRINT "MES","MONTANTE"
70 FOR I=1 TO MS
80 MT=CP*(1+TX/100*I)
90 PRINT I,MT
100 NEXT I
RUN
```

**Linha a linha.** A fórmula do juro simples é capital vezes (1 + taxa
× tempo), com a taxa dividida por 100 porque foi digitada em por
cento. A tabela usa a vírgula do `PRINT` para alinhar as colunas em
campos de 14 caracteres. Repare que o montante é calculado do capital
original a cada mês — é isso que "simples" quer dizer: o juro não
rende juro.

**Experimente mudar.** Juros compostos: `MT=CP*(1+TX/100)^I`, e compare
as duas tabelas para 24 meses — a diferença é a lição. Mostre só o
montante final. Pergunte o montante desejado e descubra, com laço sem
contador, em quantos meses ele é alcançado.

## Programa 15 — Lista de compras

**O que faz:** recebe itens com nome, preço e quantidade, guarda tudo
em matrizes e mostra a lista com o total.

```basic
10 REM COMPRAS
20 HOME
30 DIM NM$(20),PR(20),QT(20)
40 N=0
50 INPUT "ITEM (FIM ENCERRA)";I$
60 IF I$="FIM" THEN GOTO 110
70 INPUT "PRECO";P
80 INPUT "QUANTIDADE";Q
90 N=N+1
100 NM$(N)=I$:PR(N)=P:QT(N)=Q
105 IF N<20 THEN GOTO 50
110 HOME
120 TT=0
130 FOR I=1 TO N
140 PRINT NM$(I),PR(I)*QT(I)
150 TT=TT+PR(I)*QT(I)
160 NEXT I
170 PRINT "TOTAL:",TT
RUN
```

**Linha a linha.** Três matrizes paralelas guardam nome, preço e
quantidade; o mesmo índice é o mesmo item. `N` conta quantos itens
entraram, e a entrada encerra com a palavra combinada, FIM — ou quando
a lista enche, na linha 105: matriz tem tamanho, e programa bom
respeita o próprio limite em vez de estourar o índice. A listagem
final percorre de 1 a N, imprime o subtotal de cada item e acumula o
total. É o cadastro mínimo desta máquina, e o padrão serve para
estoque, notas, coleção e qualquer lista com campos.

**Experimente mudar.** Permita apagar um item pelo número, deslocando
os seguintes uma posição para trás. Ordene a lista por nome antes de
imprimir (trocar posições pede trocar nas três matrizes). Mostre o
item mais caro.

## Programa 16 — Nome ao contrário

**O que faz:** lê uma palavra e a imprime de trás para frente, dizendo
se é palíndromo.

```basic
10 REM AO CONTRARIO
20 HOME
30 INPUT "PALAVRA";P$
40 R$=""
50 FOR I=LEN(P$) TO 1 STEP -1
60 R$=R$+MID$(P$,I,1)
70 NEXT I
80 PRINT "AO CONTRARIO: ";R$
90 IF R$=P$ THEN PRINT "E PALINDROMO!"
100 INPUT "OUTRA (S/N)";S$
110 IF S$="S" THEN GOTO 30
RUN
```

**Linha a linha.** `LEN(P$)` é o comprimento do texto. `MID$(P$,I,1)`
pega um caractere só, o da posição I contando de 1. O laço desce da
última posição até a primeira, colando cada caractere no fim de `R$`
com o `+` de colagem. No fim, `R$` é a palavra invertida, e comparar
com a original decide o palíndromo — OVO, ARARA, RADAR. String guarda
até 255 caracteres; colar além disso é erro, mas palavra de 255 letras
não é problema de quem está começando.

**Experimente mudar.** Inverta uma frase inteira, com espaços. Conte
quantas letras a palavra tem sem contar espaços. Imprima a palavra em
escada: primeira letra, depois as duas primeiras, e assim por diante,
com `LEFT$`.

## Programa 17 — Conta as vogais

**O que faz:** lê uma frase e conta vogais, consoantes e espaços.

```basic
10 REM VOGAIS
20 HOME
30 INPUT "FRASE";F$
40 VG=0:ES=0
50 FOR I=1 TO LEN(F$)
60 C$=MID$(F$,I,1)
70 IF C$="A" OR C$="E" OR C$="I" OR C$="O" OR C$="U" THEN VG=VG+1
80 IF C$=" " THEN ES=ES+1
90 NEXT I
100 PRINT "LETRAS E ESPACOS:";LEN(F$)
110 PRINT "VOGAIS:";VG;" ESPACOS:";ES
120 PRINT "RESTO:";LEN(F$)-VG-ES
RUN
```

**Linha a linha.** É a varredura caractere a caractere do programa
anterior, agora classificando cada um. A linha 70 junta cinco
comparações com `OR`: se o caractere for qualquer vogal, conta. O
"resto" da linha 120 sai por subtração — consoantes, dígitos e
pontuação juntos. Repare que vogal acentuada não existe neste teclado:
a frase é digitada em maiúsculas sem acento, e é assim que o programa
a enxerga.

**Experimente mudar.** Conte também os dígitos, testando se o
caractere está entre `"0"` e `"9"` — comparação de texto vale pela
ordem dos códigos, então `C$>="0" AND C$<="9"` funciona. Ache a vogal
mais frequente, com um contador para cada uma.

## Programa 18 — Senha de entrada

**O que faz:** pede uma senha e só deixa passar quem acertar, com três
tentativas.

```basic
10 REM SENHA
20 HOME
30 SN$="MC1000"
40 FOR T=1 TO 3
50 INPUT "SENHA";E$
60 IF E$=SN$ THEN GOTO 100
70 PRINT "SENHA ERRADA"
80 NEXT T
90 PRINT "ACESSO NEGADO":END
100 HOME
110 PRINT "BEM-VINDO AO CLUBE"
120 PRINT "O SEGREDO E: PROGRAMAR TODO DIA"
RUN
```

**Linha a linha.** A senha mora numa variável de texto e a comparação
é igualdade exata: maiúsculas são o que há, então não existe problema
de caixa. O laço conta as tentativas; acertar desvia para dentro,
esgotar cai na negação. Repare no `END` da linha 90: sem ele, quem
errasse três vezes cairia na linha 100 e entraria do mesmo jeito —
defeito clássico de programa com trecho "protegido" depois do trecho
principal. Segurança de verdade isto não é (quem listar o programa lê
a senha na linha 30), mas como exercício de estrutura, é perfeito.

**Experimente mudar.** Troque a senha e o segredo. Avise quantas
tentativas restam. Peça a senha sem mostrar o que é digitado — isso
pede leitura tecla a tecla, que é o Programa 22; volte aqui depois
dele.

## Programa 19 — Casa no GR6

**O que faz:** desenha uma casa colorida com telhado, porta, janela e
sol — o primeiro programa gráfico do livro.

```basic
10 REM CASA NO GR6
20 GR6
30 COLOR=3
40 PLOT 30,90 TO 90,90 TO 90,150 TO 30,150 TO 30,90
50 COLOR=1
60 PLOT 25,90 TO 60,55 TO 95,90
70 COLOR=2
80 PLOT 52,150 TO 52,120 TO 68,120 TO 68,150
90 PLOT 36,105 TO 46,105 TO 46,115 TO 36,115 TO 36,105
100 COLOR2=3
110 CIRCLE 108,28,14
120 GOTO 120
RUN
```

**Linha a linha.** A linha 20 entra no `GR6`, modo gráfico colorido
novo da ROM A: 128 pontos de largura por 192 de altura, quatro cores.
Entrar no modo limpa a tela. A origem (0,0) é o canto superior
esquerdo; x cresce para a direita e y para **baixo** — por isso o
telhado, que fica "em cima", tem y menor (55) que a base da casa (150).
A cor se escolhe com igual: `COLOR=3` é vermelho da paleta 1;
`COLOR 3`, sem igual, é erro de sintaxe. `PLOT` com `TO` liga os
pontos em sequência, formando a polilinha das paredes, do telhado, da
porta e da janela. Na linha 100, `COLOR2=3` troca para a segunda
paleta — comando novo da ROM A — e o sol sai laranja em vez de
vermelho; repare que trocar de paleta recolore a tela inteira na hora,
porque o que fica guardado é só o índice da cor. A linha 110 usa outro
comando novo, `CIRCLE X,Y,R`: centro (108,28), raio 14, sem parênteses
e com vírgulas. A linha 120 segura o desenho na tela; saia com `^C` e
volte ao texto com `TEXT`.

Não há janela de texto no modo gráfico: `PRINT` aqui escreveria por
cima do desenho, ilegível. Texto pede `TEXT`.

**Experimente mudar.** Acrescente chaminé, cerca e nuvens de círculos.
Desenhe a mesma casa no `HGR2` (256×192 em preto e verde, também novo):
as coordenadas dobram na largura e a cor some — compare o resultado.
Faça o sol crescer e encolher num laço, apagando com a cor 0.

## Programa 20 — Círculos que trocam de paleta

**O que faz:** desenha círculos concêntricos e faz a tela inteira
trocar de paleta, piscando entre dois esquemas de cor.

```basic
10 REM CIRCULOS E PALETA
20 GR6
30 FOR R=60 TO 10 STEP -10
40 COLOR=1+INT(R/10)-INT(R/20)*2
50 CIRCLE 64,96,R
60 NEXT R
70 FOR I=1 TO 500:NEXT I
80 COLOR2=3
90 FOR I=1 TO 500:NEXT I
100 COLOR=3
110 GOTO 70
RUN
```

**Linha a linha.** O laço desce o raio de 60 a 10, de 10 em 10, e a
linha 40 faz a cor oscilar entre 1 e 2 conforme o raio diminui — conta
de resto disfarçada: `INT(R/10)` vale 6,5,4,3,2,1 e subtrair o dobro
de `INT(R/20)` deixa só a paridade. O desenho sai em anéis alternados
de amarelo e azul sobre fundo verde. Depois, o truque da paleta:
`COLOR2=3` e `COLOR=3` alternam a chave da tela inteira entre a paleta
2 (bege, ciano, magenta, laranja) e a paleta 1 (verde, amarelo, azul,
vermelho), sem redesenhar um ponto sequer. É animação praticamente de
graça, e só existe porque a ROM A tem a segunda paleta.

O raio do `CIRCLE` vai de 0 a 127; fora disso, erro. Raio zero plota só
o centro. Círculo que passa da borda é recortado sem erro: centro
perto do canto e raio grande desenha o arco que couber.

**Experimente mudar.** Centros sorteados a cada círculo, como flores.
Paleta trocando a cada volta de um laço curto, para piscar mais rápido.
Círculos crescendo um a um com pausa, em vez de todos de uma vez.

## Programa 21 — Bola quicando

**O que faz:** uma bola atravessa a tela do GR6 quicando nas paredes,
sem parar.

```basic
10 REM BOLA QUICANDO
20 GR6
30 X=10:Y=10:DX=2:DY=3
40 COLOR=3:CIRCLE X,Y,6
50 FOR I=1 TO 60:NEXT I
60 COLOR=0:CIRCLE X,Y,6
70 X=X+DX:Y=Y+DY
80 IF X<8 OR X>119 THEN DX=-DX
90 IF Y<8 OR Y>183 THEN DY=-DY
100 GOTO 40
RUN
```

**Linha a linha.** `X` e `Y` são a posição; `DX` e `DY`, a velocidade em
cada eixo. O ciclo de animação é desenhar (40), esperar (50), apagar
(60), deslocar (70) e conferir as paredes (80–90). Apagar é desenhar
exatamente o mesmo círculo com a cor 0, a cor do fundo — e repare que
a posição só muda **depois** de apagar: apagar na posição nova deixaria
a bola antiga na tela para sempre, virando rastro. Quicar é inverter o
sinal da velocidade do eixo que bateu. Os limites 8, 119 e 183 deixam
folga para o raio 6 não sair da tela de 128×192. A pausa da linha 50
regula a velocidade: diminua o limite para acelerar.

Saia com `^C` e volte com `TEXT`. Tecla segurada não congela a
execução nesta ROM — detalhe que muda a vida de quem escreve jogo.

**Experimente mudar.** Duas bolas com velocidades diferentes no mesmo
programa. Bola que troca de cor a cada quique. Bola que acelera um
pouco a cada parede, com teto para não atravessar a tela num passo só.

## Programa 22 — Piano de teclas

**O que faz:** as teclas A, S, D, F, G, H, J, K viram um piano de uma
oitava, sem o programa parar para esperar.

```basic
10 REM PIANO
20 HOME:NOBEEP
30 PRINT "PIANO - TECLAS A S D F G H J K"
40 PRINT "Q PARA SAIR"
50 TEMPO 100,2,1
60 I$=""
70 IF PEEK(285) THEN I$=CHR$(PEEK(283))
80 IF I$="Q" THEN GOTO 140
90 IF I$="" THEN GOTO 60
100 READ N
110 IF N=0 THEN RESTORE:GOTO 60
120 IF CHR$(N)=I$ THEN READ NT:SOUND NT,10,1:RESTORE:GOTO 60
130 READ NT:GOTO 100
140 BEEP
150 PRINT "ATE LOGO"
160 DATA 65,80,83,82,68,84,70,85
170 DATA 71,87,72,89,74,91,75,92,0
RUN
```

**Linha a linha.** O coração é a leitura instantânea das linhas 60–70:
`PEEK(285)` é diferente de zero quando há tecla pressionada agora, e
`PEEK(283)` guarda o código da última tecla. Não há função pronta de
leitura instantânea nesta ROM — monta-se com esses dois endereços, e
é assim que todo jogo lê o teclado sem congelar. Tecla segurada não
congela a execução: é percebida uma vez e o programa segue. O `NOBEEP`
da linha 20 desliga só o bip de tecla, para ele não desafinar o piano;
o `BEEP` da linha 140 religa antes de sair. `SOUND` não é afetado pelo
bip de tecla: são mecanismos independentes, e `PRINT CHR$(7)` bipa
sempre, com o bip ligado ou desligado.

A tabela de notas mora em `DATA`, em pares código-da-tecla,
código-da-nota: A é 65 e toca 80, S é 83 e toca 82, e assim por diante
subindo a escala. O laço das linhas 100–130 procura a tecla na tabela;
o zero no fim marca que acabou, e `RESTORE` rebobina a leitura para a
próxima tecla. Procurar em tabela assim, com sentinela no fim, é
padrão que serve para qualquer correspondência tecla–ação.

**Experimente mudar.** Segunda oitava nas teclas numéricas. Acorde:
toque também a nota 12 códigos abaixo no canal 2, preparando-o com
`TEMPO`. Grave a sequência tocada numa matriz e reproduza depois — o
piano que lembra.

## Programa 23 — Melodia guardada em DATA

**O que faz:** toca uma melodia curta com acompanhamento, repetindo até
você interromper.

```basic
10 REM MELODIA
20 HOME
30 PRINT "TOCANDO - ^C PARA PARAR"
40 TEMPO 100,2,1
50 TEMPO 100,2,2
60 READ N
70 IF N=0 THEN RESTORE:GOTO 60
80 SOUND N,6,1
90 SOUND N-12,6,2
100 FOR J=1 TO 350:NEXT J
110 GOTO 60
120 DATA 80,80,87,87,89,89,87
130 DATA 85,85,84,84,82,82,80,0
RUN
```

**Linha a linha.** `TEMPO envelope,compasso,canal` prepara cada canal
uma vez: envelope molda o volume, compasso regula a velocidade geral.
`SOUND nota,duracao,canal` toca. A melodia mora em `DATA` como códigos
de nota — 80, 82, 84, 85, 87, 89, 91 sobem uma escala maior, e cada
oitava soma 12 códigos, por isso o acompanhamento é a mesma nota menos
12 no canal 2. Disparar os dois canais em sequência rápida faz o
ouvido ouvir acorde, porque cada canal sustenta a sua nota. A pausa da
linha 100 é o laço vazio de espera: sem ela, as notas se atropelam.
Ajuste o 350 ao andamento que você quer, junto com o compasso do
`TEMPO`. O zero no fim dos dados é a sentinela que manda rebobinar com
`RESTORE` e repetir.

**Experimente mudar.** Componha a sua melodia: oito notas bastam para
começar, usando só os códigos da escala. Durações variadas: guarde
pares nota, duração em `DATA` e leia dois valores por vez. Terceiro
canal com uma nota grave sustentada a cada compasso.

## Programa 24 — Alvo que se move

**O que faz:** um alvo circular aparece em posição sorteada no GR6 e
você o acerta movendo a mira com W/A/S/D e atirando com espaço.

```basic
10 REM ALVO
20 HOME:NOBEEP
30 PRINT "MOVA A MIRA COM W A S D"
40 PRINT "ESPACO ATIRA, Q SAI"
50 PRINT "APERTE UMA TECLA"
60 IF PEEK(285)=0 THEN GOTO 60
70 PT=0:TI=0
80 GR6
90 AX=20+INT(RND(1)*88):AY=20+INT(RND(1)*152)
100 COLOR=3:CIRCLE AX,AY,10
110 COLOR=1:CIRCLE AX,AY,5
120 X=64:Y=96
130 COLOR=2:CIRCLE X,Y,3
140 I$=""
150 IF PEEK(285) THEN I$=CHR$(PEEK(283))
160 IF I$="Q" THEN GOTO 260
170 IF I$=" " THEN GOTO 210
180 NX=X:NY=Y
190 IF I$="A" THEN NX=X-4
200 IF I$="D" THEN NX=X+4
205 IF I$="W" THEN NY=Y-4
206 IF I$="S" THEN NY=Y+4
207 IF NX<4 OR NX>123 OR NY<4 OR NY>187 THEN GOTO 140
208 IF NX=X AND NY=Y THEN GOTO 140
209 COLOR=0:CIRCLE X,Y,3:X=NX:Y=NY:GOTO 130
210 TI=TI+1
220 DX=X-AX:DY=Y-AY
230 IF DX*DX+DY*DY<=100 THEN PT=PT+1:TEMPO 60,1,1:SOUND 100,8,1:GOTO 80
240 TEMPO 60,1,1:SOUND 60,8,1
250 GOTO 140
260 TEXT:BEEP
270 PRINT "ACERTOS:";PT;" TIROS:";TI
RUN
```

**Linha a linha.** Este programa junta o livro inteiro: tela de
instruções em texto, jogo em gráfico, placar em texto — a alternância
que o modo gráfico pede, já que `PRINT` em gráfico é ilegível. O alvo
nasce sorteado com margem das bordas (linha 90) e é desenhado com dois
`CIRCLE` concêntricos. A mira é um círculo pequeno que se move de 4 em
4 pontos: apagar desenhando com a cor 0 na posição antiga, deslocar,
desenhar na nova — a ordem importa, ou sobra rastro. A leitura de
tecla é a instantânea do Programa 22, dentro do laço principal enxuto.
O tiro confere distância ao quadrado contra o raio ao quadrado
(linha 230): sem raiz quadrada, porque comparar quadrados basta e é
mais rápido. Acerto toca nota aguda e sorteia alvo novo; erro toca
nota grave e o jogo continua. `Q` sai devolvendo a tela com `TEXT` e o
bip com `BEEP` — programa educado devolve a máquina como encontrou.

**Experimente mudar.** Alvo menor a cada acerto. Tempo limite contado
em voltas do laço principal. Alvo que se move sozinho, um passo a cada
tantas voltas. Placar também em desenho: um círculo por acerto na tela
final.

---

## Apêndice A — Guardando seus programas em fita

Programa digitado mora na memória e some quando a máquina desliga. O
armazenamento do MC-1000A é a fita cassete: `SAVE nome` grava o
programa e `LOAD nome` o traz de volta. O nome tem até cinco
caracteres e é a chave de busca na fita — ao carregar, a máquina pula
os blocos de nome diferente e carrega o que casa. Nome com mais de
cinco caracteres é comparado só nos cinco primeiros, então use nomes
curtos e distintos desde o início: `PIANO`, `ALVO`, `QUIZ` servem;
`PROGRAMA1` e `PROGRAMA2` viram o mesmo `PROGR` e se confundem.

O ritual de gravação: posicione a fita num trecho livre, aperte
RECORD+PLAY no gravador **antes** de dar o comando, digite `SAVE
PIANO` e aperte RETURN, e espere o `OK` voltar antes de parar o
gravador. Para carregar: rebobine até antes do bloco, aperte PLAY,
digite `LOAD PIANO` e RETURN, e depois `RUN`. Durante a carga,
listras coloridas na tela são normais: é a máquina mostrando que está
ouvindo a fita. Volume do gravador em torno de três quartos do máximo
e controle de tom no meio costumam ser o ponto certo; carga que falha
repetidamente pede ajuste de volume antes de qualquer outra
providência. Se der erro de paridade, a máquina pede para rebobinar e
tentar de novo — obedeça, sem vergonha: fita é assim mesmo.

Três hábitos que salvam programa:

1. **Grave duas cópias**, em trechos diferentes da fita. Fita falha, e
   a segunda cópia é a diferença entre aborrecimento e desastre.
2. **Confira a carga**: depois de gravar, dê `NEW`, confirme com
   `LIST` que a memória está vazia, carregue de volta e rode. Só
   confie na fita depois desse teste.
3. **Anote o índice** no papel da caixinha: o nome de cinco caracteres
   de cada programa, na ordem em que foram gravados. Fita sem índice
   é fita perdida, e procurar programa de ouvido no alto-falante é o
   passatempo mais triste da retrocomputação.

Detalhes práticos: `SAVE` e `LOAD` consomem o resto da linha — nada de
outro comando depois deles na mesma linha. Carregar um programa apaga
o que estava na memória, então grave antes o que você não quer perder.
E grave a versão que funciona **antes** de melhorar o programa:
melhoria que quebra tudo se desfaz carregando a fita; sem fita, se
desfaz de memória, que é o método lento e doloroso.

Também dá para guardar só dados: uma matriz numérica dimensionada se
grava com `SAVE* nome` — repare no espaço depois do asterisco — e
volta com `LOAD* nome`, numa matriz já dimensionada com as mesmas
dimensões. É assim que um recorde de jogo sobrevive ao desligar da
máquina, sem gravar o programa junto.

## Apêndice B — Quando dá erro

Erro em modo direto aparece como `?XX ERRO`; em programa, como `?XX
ERRO EM n`, com o número da linha onde a execução parou. As duas
letras são o código do erro. Os que você vai encontrar primeiro:

| Código | Significado | Causa típica |
|---|---|---|
| `?SN` | sintaxe | comando malformado; nome começando com palavra reservada |
| `?LI` | linha inexistente | `GOTO` para linha apagada |
| `?NF` | `NEXT` sem `FOR` | variável de laço reusada por dentro |
| `?RG` | `RETURN` sem `GOSUB` | caiu em trecho sem ser chamado |
| `?FD` | fim dos dados | `READ` além do último `DATA` |
| `?PI` | parâmetro inválido | coordenada, cor ou canal fora da faixa |
| `?TI` | tipo incompatível | texto em variável numérica; desenhar em `TEXT` |
| `?DZ` | divisão por zero | denominador zerado |
| `?II` | índice fora da faixa | matriz menor que o uso |
| `?FM` | falta memória | programa ou matriz grandes demais |
| `?DI` | só em programa | `INPUT` digitado em modo direto |
| `?FC` | função inválida | raio de `CIRCLE` fora de 0 a 127 |

Mensagens que não são erro: `OK` é o prompt esperando comando;
`PAUSA EM n` é pausa por `^C`, retomável com `CONT`; `?REENTRE DADOS`
pede o dado de novo quando o `INPUT` recebe texto onde espera número;
`?IGNOROU EXTRA` avisa que sobrou dado no `INPUT`.

O método de conserto que funciona:

1. **Leia o código e a linha.** `?II ERRO EM 120` já diz: índice fora
   da faixa, na linha 120. Liste a linha com `LIST 120`.
2. **Confira os valores.** As variáveis continuam na memória depois do
   erro. Em modo direto, `PRINT` nas variáveis suspeitas mostra o
   estado no momento da quebra.
3. **Confira a digitação** contra a listagem, caractere a caractere.
   Metade dos erros de quem começa é linha digitada com um sinal
   trocado — e nome de variável digitado errado não dá erro nenhum:
   cria outra variável valendo zero e o programa responde errado em
   silêncio. Desconfie de nome parecido.
4. **Reproduza pequeno.** Se o programa é grande, isole o trecho que
   falha num programa mínimo. O defeito costuma se revelar ao tentar
   isolá-lo.

E os defeitos silenciosos, os piores: o programa roda até o fim e
entrega resposta errada. Contra eles, teste com caso conhecido —
alimente o programa com dados cuja resposta você já sabe (tabuada do
7, média de números redondos, 0 grau Celsius igual a 32 Fahrenheit) e
confira. Programa que acerta os casos conhecidos e trata as bordas —
zero, valor negativo, lista vazia, resposta fora do menu — está a meio
caminho de estar certo.

## Apêndice C — Glossário mínimo

- **Comando direto:** instrução sem número de linha, executada na hora
  e esquecida em seguida (`RUN`, `LIST`, `NEW`).
- **Variável:** nome que guarda um valor. Só os dois primeiros
  caracteres do nome importam, e nome não pode começar com palavra
  reservada — `TOTAL` é lido como `TO` mais `TAL`.
- **String:** texto guardado em variável terminada em `$`, até 255
  caracteres. O `+` cola duas strings.
- **Laço:** trecho que repete. Contado, com `FOR`/`NEXT`; até
  acontecer, com `IF`/`GOTO`.
- **Acumulador:** variável que começa em zero e soma um pedaço a cada
  volta do laço. O padrão mais útil do BASIC.
- **Matriz:** muitos valores sob um nome só, cada um com um índice,
  reservados com `DIM`.
- **Sub-rotina:** trecho chamado com `GOSUB` e encerrado com `RETURN`,
  reutilizável de vários pontos do programa.
- **Modo gráfico:** tela de pontos em vez de caracteres — `GR6`
  colorido de 128×192, `HGR2` em preto e verde de 256×192. Volta-se
  com `TEXT`.
- **Paleta:** o conjunto de quatro cores em vigor. `COLOR=n` escolhe
  da primeira, `COLOR2=n` da segunda; trocar de paleta recolore a
  tela inteira sem redesenhar.
- **Leitura instantânea:** espiar o teclado sem parar o programa, com
  `PEEK(285)` (há tecla?) e `PEEK(283)` (qual tecla?).

## Apêndice D — Ideias para continuar, em ordem de dificuldade

Terminados os vinte e quatro, estes projetos usam só o que o livro
ensinou. Faça um de cada vez, grave em fita a versão que funciona e só
então melhore.

1. **Calculadora de gorjeta.** Conta, percentual e número de pessoas;
   mostra gorjeta, total e parte de cada um. (Programas 2 e 3.)
2. **Contador de dias para uma data.** Dia e mês de hoje e do evento,
   com os dias de cada mês em `DATA`. (Programas 6 e 23.)
3. **Jogo de memória de números.** A máquina mostra uma sequência
   crescente de dígitos, apaga a tela com `HOME` e pede a sequência de
   volta. (Programas 10 e 16.)
4. **Forca simples.** Palavra sorteada de uma lista em `DATA`, letras
   lidas uma a uma, desenho da forca em texto com `VTAB` e `TAB`.
   (Programas 16, 17 e 22.)
5. **Gráfico de barras das suas notas.** Matriz de notas, barras de
   asteriscos proporcionais, maior e menor destacados. (Programas 11
   e 15.)
6. **Relógio de estudo.** Contagem regressiva em minutos com bip ao
   fim e pausa por tecla. (Programas 5 e 22.)
7. **Desenho com o teclado.** Mira que se move no `GR6` deixando
   rastro de pontos com `PLOT`, cor trocada pelas teclas numéricas,
   paleta trocada com espaço. (Programas 19, 20 e 24.)
8. **Quiz seu.** Perguntas em `DATA`, placar, fanfarra de acertos e
   troféu de círculos. Troque as perguntas pelas da sua matéria, do
   seu time, da sua cidade. (Programas 18, 21 e 23.)

Regra para todos: escreva primeiro a versão mais simples que funciona,
mesmo feia. Programa feio que roda vale mais que programa bonito na
cabeça — e é sobre o que roda que se melhora.

## E agora?

Você digitou, rodou e — se fez as mudanças sugeridas — quebrou e
consertou vinte e quatro programas — e repare no caminho que eles
fizeram: começaram imprimindo um cartão de visita, passaram por contas
do dia a dia, jogos de texto, listas e palavras, e terminaram
desenhando, tocando e lendo o teclado sem parar. Nenhum passo foi
grande; cada programa usou o anterior e acrescentou uma ideia só. É
assim que se aprende uma máquina destas: não decorando a lista de
comandos, mas acumulando programas que funcionam e que você entende
linha a linha, porque foi você quem os digitou, mudou e consertou.

Guarde também o hábito que os apêndices ensinaram: gravar em fita em
duas cópias, anotar o índice, testar com caso conhecido e desconfiar
de nome de variável parecido. Metade do ofício de programar é esse
cuidado; a outra metade é a ideia. Já conhece, na prática, variável,
laço, decisão, matriz, texto, sorteio, desenho colorido com `GR6`,
`COLOR2` e `CIRCLE`, som em canais, bip de tecla com `BEEP`/`NOBEEP` e
leitura de teclado sem espera. O passo seguinte é escrever o programa
que você quer, não o que o livro sugere: escolha um problema seu,
escreva a versão mais simples que funciona, grave em fita com `SAVE`
nome de até cinco caracteres — duas cópias, em trechos diferentes — e
melhore em camadas. Quando travar, o método é o de sempre: leia a
mensagem de erro, liste a linha, confira os valores das variáveis e
isole o trecho que falha num programa mínimo. E quando o programa
finalmente rodar, não apague o aprendizado junto com o erro: anote, no
papel da caixinha da fita ou num caderno ao lado do teclado, qual era o
defeito e como ele foi encontrado. Essa anotação vale mais que o
programa, porque o próximo defeito vai ser parecido com ele.

---

*Programas para Quem Está Começando no MC-1000A — Preparado por Marcelo Coelho Silva.*
