# 45 Programas Prontos para Rodar no MC-1000A

Preparado por Marcelo Coelho Silva

## Apresentação

Quarenta e cinco programas completos em BASIC, escritos para o CCE MC-1000 com a ROM A (MC-1000A) e a memória de 16 KiB da máquina sem expansão. Não são fragmentos nem exercícios pela metade: cada programa é uma listagem fechada, que se digita, roda e usa — conversor de medidas, agenda, calendário, estatística, cifra, letreiro, desenho no modo gráfico novo, piano no teclado e a conta da poupança. Utilidade, matemática, texto, gráfico e som se alternam ao longo do livro, para a máquina mostrar tudo o que sabe fazer sem sair do BASIC.

As listagens foram feitas para serem lidas e mexidas. Cada programa traz uma apresentação curta, o modo de usar, a listagem numerada e ideias de variação: trocar uma lista de `DATA`, apertar uma espera, acrescentar uma opção ao menu. Programa pronto, aqui, é ponto de partida — primeiro roda, depois entende, depois muda.

## Como usar este livro

- Antes de digitar um programa, dê `NEW` para apagar o anterior. Digite cada linha com o seu número, confira e aperte RETURN. Para rodar, `RUN`. Para parar no meio, CTRL+C.
- Para guardar um programa em fita, use `SAVE` com um nome de até cinco caracteres, por exemplo `SAVE GASTO`; para carregá-lo depois, `LOAD GASTO`.
- A tela de texto tem 32 colunas por 16 linhas e só mostra letras maiúsculas. Por isso as listagens não usam acentos: `POUPANCA` na tela é "poupança" no texto do livro. Nas respostas digitadas, use maiúsculas e sem acento, como cada programa pede.
- Nome de variável tem no máximo dois caracteres que contam: `VL` e `QT` são nomes bons; um nome comprido é cortado nos dois primeiros caracteres e pode colidir com outro. Nome também não pode começar com palavra do BASIC — `TOTAL`, por exemplo, começa com `TO` e dá erro. Nas listagens, os nomes são curtos de propósito.
- Não existe abreviação de comando neste BASIC: `PRINT` se digita inteiro, e não há `?` no lugar dele. Também não há `ELSE` nem `INKEY$`.
- A tecla durante o programa se lê com dois endereços: `PEEK(285)` é diferente de zero enquanto há uma tecla apertada, e `PEEK(283)` guarda o código da última tecla. É com eles que os programas percebem o usuário sem travar a execução.
- Nos programas de sorteio, o pedido inicial para apertar uma tecla não é enfeite: o programa conta os giros de um laço até o aperto e usa essa contagem como semente, com `RND` de argumento negativo. Sem isso, a sequência sorteada se repetiria igual a cada vez que a máquina ligasse.
- `NOBEEP` no começo de cada programa desliga o bip de tecla; `BEEP` no fim religa. O bip de `PRINT CHR$(7)` é outra coisa e continua soando.
- Valores com centavos se digitam com ponto decimal, como `4.50`, porque a vírgula separa dados no `INPUT`. Na impressão, os programas de contas mostram o dinheiro com vírgula e duas casas, pela sub-rotina de formatação.
- Nenhum programa deste livro depende de bloco carregado de fita: tudo roda só com a ROM A e a própria listagem. Os recursos novos da ROM A — `GR6`, `COLOR2`, `HGR2`, `CIRCLE` e `BEEP`/`NOBEEP` — entram onde melhoram o programa e são declarados na apresentação de cada um que os usa.
- Cada listagem também acompanha a obra em arquivo de texto puro, na pasta indicada no fim de cada programa, para carregar ou converter sem digitar.

## Os quarenta e cinco programas

| Nº | Programa | Gênero | Arquivo |
|---:|---|---|---|
| 1 | Conversor de Medidas | utilidade | `01-conversor-de-medidas.bas` |
| 2 | Calculadora de Porcentagem | utilidade e matemática | `02-calculadora-de-porcentagem.bas` |
| 3 | Temporizador de Cozinha | utilidade e som | `03-temporizador-de-cozinha.bas` |
| 4 | Cronômetro de Voltas | utilidade | `04-cronometro-de-voltas.bas` |
| 5 | Agenda de Telefones | utilidade e texto | `05-agenda-de-telefones.bas` |
| 6 | Lista de Compras com Soma | utilidade | `06-lista-de-compras.bas` |
| 7 | Sorteador de Nomes | utilidade | `07-sorteador-de-nomes.bas` |
| 8 | Gerador de Senhas | utilidade e texto | `08-gerador-de-senhas.bas` |
| 9 | Calendário do Mês | utilidade e matemática | `09-calendario-do-mes.bas` |
| 10 | Tabuada com Nota | matemática | `10-tabuada-com-nota.bas` |
| 11 | Primo ou Não | matemática | `11-primo-ou-nao.bas` |
| 12 | MDC e MMC | matemática | `12-mdc-e-mmc.bas` |
| 13 | Equação do Segundo Grau | matemática | `13-equacao-do-segundo-grau.bas` |
| 14 | Juros Simples e Compostos | matemática e finanças | `14-juros-simples-e-compostos.bas` |
| 15 | Estatística da Lista | matemática | `15-estatistica-da-lista.bas` |
| 16 | Conversor de Bases | matemática e utilidade | `16-conversor-de-bases.bas` |
| 17 | Frações: Simplificar e Somar | matemática | `17-fracoes.bas` |
| 18 | Fibonacci e a Razão Áurea | matemática | `18-fibonacci-e-razao-aurea.bas` |
| 19 | Contador de Palavras | texto | `19-contador-de-palavras.bas` |
| 20 | Inversor e Palíndromo | texto | `20-inversor-e-palindromo.bas` |
| 21 | Cifra de César | texto | `21-cifra-de-cesar.bas` |
| 22 | Letreiro Rolante | texto e tela | `22-letreiro-rolante.bas` |
| 23 | Embaralhador de Palavras | texto | `23-embaralhador-de-palavras.bas` |
| 24 | Formatador de Parágrafo | texto | `24-formatador-de-paragrafo.bas` |
| 25 | Busca e Troca numa Frase | texto | `25-busca-e-troca.bas` |
| 26 | Versos Sorteados | texto criativo | `26-versos-sorteados.bas` |
| 27 | Cartão de Visita na Tela | texto e tela | `27-cartao-de-visita.bas` |
| 28 | Espiral de Círculos no GR6 | gráfico GR6 e CIRCLE | `28-espiral-de-circulos.bas` |
| 29 | Paisagem no GR6 | gráfico GR6 e CIRCLE | `29-paisagem-no-gr6.bas` |
| 30 | Gráfico de Barras | gráfico GR6 | `30-grafico-de-barras.bas` |
| 31 | Gráfico da Função Seno no HGR2 | gráfico HGR2 | `31-grafico-da-funcao-seno.bas` |
| 32 | Mandala Geométrica | gráfico GR6 e CIRCLE | `32-mandala-geometrica.bas` |
| 33 | Bandeira Desenhada | gráfico GR6 e CIRCLE | `33-bandeira-desenhada.bas` |
| 34 | Relógio Analógico | gráfico GR6 e CIRCLE | `34-relogio-analogico.bas` |
| 35 | Arco-Íris de Arcos | gráfico GR6 e CIRCLE | `35-arco-iris-de-arcos.bas` |
| 36 | Céu Estrelado no HGR2 | gráfico HGR2 e CIRCLE | `36-ceu-estrelado.bas` |
| 37 | Piano de Uma Oitava | som | `37-piano-de-uma-oitava.bas` |
| 38 | Escala e Arpejo | som | `38-escala-e-arpejo.bas` |
| 39 | Metrônomo | som e utilidade | `39-metronomo.bas` |
| 40 | Efeitos Sonoros | som | `40-efeitos-sonoros.bas` |
| 41 | Melodia do Farol | som | `41-melodia-do-farol.bas` |
| 42 | IMC e Peso Ideal | utilidade e saúde | `42-imc-e-peso-ideal.bas` |
| 43 | Consumo do Carro | utilidade | `43-consumo-do-carro.bas` |
| 44 | Divisão de Conta | utilidade | `44-divisao-de-conta.bas` |
| 45 | Meta de Poupança | utilidade e finanças | `45-meta-de-poupanca.bas` |

## 1. Conversor de Medidas

Quilômetros para milhas, quilos para libras, Celsius para Fahrenheit: as conversões que aparecem em receita, viagem e manual de aparelho, reunidas num menu só. Cada conversão é uma multiplicação ou uma fórmula curta, e o programa mostra a conta de ida e a de volta, para conferir sem calculadora.

**Como usar.** Escolha o número da conversão no menu, digite o valor e RETURN. O resultado aparece com duas casas e, logo abaixo, o caminho inverso. Digite 0 no menu para sair.

```basic
10 REM CONVERSOR DE MEDIDAS
20 HOME:NOBEEP:PRINT "CONVERSOR DE MEDIDAS"
30 PRINT:PRINT "1 KM PARA MILHAS"
40 PRINT "2 METROS PARA PES"
50 PRINT "3 KG PARA LIBRAS"
60 PRINT "4 CELSIUS P/ FAHRENHEIT"
70 PRINT "5 LITROS PARA GALOES"
80 PRINT "0 SAIR"
90 INPUT "ESCOLHA ";OP
100 IF OP=0 THEN GOTO 300
110 IF OP<1 OR OP>5 THEN GOTO 20
120 INPUT "VALOR ";V
130 ON OP GOSUB 200,210,220,230,240
140 PRINT:PRINT V;U$;" =";R;W$
150 PRINT R;W$;" =";V;U$
160 PRINT:INPUT "OUTRA (S/N) ";A$
170 IF A$="S" THEN GOTO 20
180 GOTO 300
200 R=V*0.621371:U$=" KM":W$=" MILHAS":RETURN
210 R=V*3.28084:U$=" M":W$=" PES":RETURN
220 R=V*2.20462:U$=" KG":W$=" LIBRAS":RETURN
230 R=V*9/5+32:U$=" C":W$=" F":RETURN
240 R=V*0.264172:U$=" L":W$=" GALOES":RETURN
300 BEEP:PRINT "ATE LOGO!":END
```

**Variações.**

- Acrescente polegadas para centímetros (multiplique por 2,54) como opção 6.
- Arredonde o resultado com `INT(R*100+0.5)/100` antes de imprimir.
- Troque galões por onças fluidas, dividindo os litros por 0,0295735.

Arquivo: `45-programas-mc1000a/01-conversor-de-medidas.bas`

## 2. Calculadora de Porcentagem

Porcentagem é a conta que mais aparece fora da escola: desconto na loja, aumento no salário, quanto já foi pago de uma dívida. Este programa resolve os três formatos da pergunta — quanto é X% de um valor, X é quantos por cento de Y, e qual foi a variação entre dois valores.

**Como usar.** Escolha o tipo de conta no menu e digite os dois números pedidos. Para desconto, use a opção 1 e subtraia do preço; para saber se algo subiu ou desceu, a opção 3 responde com sinal.

```basic
10 REM CALCULADORA DE PORCENTAGEM
20 HOME:NOBEEP:PRINT "PORCENTAGEM"
30 PRINT:PRINT "1 QUANTO E X% DE Y"
40 PRINT "2 X E QTO % DE Y"
50 PRINT "3 VARIACAO DE X P/ Y"
60 PRINT "0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 260
90 IF OP<1 OR OP>3 THEN GOTO 20
100 INPUT "PRIMEIRO NUMERO ";X
110 INPUT "SEGUNDO NUMERO ";Y
120 IF OP=1 THEN GOTO 150
130 IF OP=2 THEN GOTO 180
140 GOTO 210
150 R=X*Y/100
160 PRINT X;"% DE";Y;"=";R
170 GOTO 240
180 IF Y=0 THEN PRINT "Y NAO PODE SER ZERO":GOTO 240
190 PRINT X;"E";X/Y*100;"% DE";Y
200 GOTO 240
210 IF X=0 THEN PRINT "X NAO PODE SER ZERO":GOTO 240
220 R=(Y-X)/X*100
230 PRINT "VARIACAO:";R;"%"
240 PRINT:INPUT "OUTRA (S/N) ";A$
250 IF A$="S" THEN GOTO 20
260 BEEP:PRINT "ATE LOGO!":END
```

**Variações.**

- Some uma opção 4: preço com desconto, já subtraindo o resultado.
- Imprima também o valor com aumento, somando a porcentagem ao preço.
- Guarde o último resultado e ofereça usá-lo como primeiro número.

Arquivo: `45-programas-mc1000a/02-calculadora-de-porcentagem.bas`

## 3. Temporizador de Cozinha

Um timer de fogão feito de laço de espera: você diz os minutos, o programa conta em blocos e, no fim, bipa várias vezes até você apertar uma tecla. A contagem é aproximada de propósito — o laço interno é o ajuste fino, e a variação abaixo ensina a calibrar com um relógio ao lado.

**Como usar.** Digite os minutos (aceita fração, como 1.5). A tela mostra os blocos restantes; qualquer tecla cancela. No fim, aperte uma tecla para calar os bips.

```basic
10 REM TEMPORIZADOR DE COZINHA
20 HOME:NOBEEP:PRINT "TEMPORIZADOR"
30 INPUT "MINUTOS ";M
40 IF M<=0 THEN GOTO 30
50 B=INT(M*10+0.5)
60 PRINT "CONTANDO... TECLA CANCELA"
70 FOR I=B TO 1 STEP -1
80 PRINT "FALTAM";I/10;"MIN   "
90 FOR J=1 TO 6000
100 IF PEEK(285) THEN GOTO 170
110 NEXT J
120 NEXT I
130 PRINT "PRONTO!"
140 PRINT CHR$(7);
150 FOR J=1 TO 800:NEXT J
160 IF PEEK(285)=0 THEN GOTO 140
170 BEEP:PRINT "FIM DO TEMPORIZADOR."
180 INPUT "OUTRO (S/N) ";A$
190 IF A$="S" THEN GOTO 20
200 END
```

**Variações.**

- Calibre: cronometre um bloco e ajuste o 6000 da linha 90 até cada bloco durar 6 segundos.
- Mostre também uma barra de asteriscos que encolhe com o tempo.
- Troque o bip por uma melodia curta com `SOUND` e `TEMPO`.

Arquivo: `45-programas-mc1000a/03-temporizador-de-cozinha.bas`

## 4. Cronômetro de Voltas

Cronômetro de contagens para treino, corrida de quintal e experiência de escola: aperte uma tecla para largar, aperte de novo a cada volta e veja os tempos parciais. Como no temporizador, a unidade é o giro do laço — o valor está em comparar voltas entre si, não em substituir o relógio oficial.

**Como usar.** Aperte uma tecla para largar. Cada aperto seguinte fecha uma volta, até oito. Aperte Q para encerrar antes e ver a volta mais rápida.

```basic
10 REM CRONOMETRO DE VOLTAS
20 HOME:NOBEEP:PRINT "CRONOMETRO DE VOLTAS"
30 PRINT "APERTE UMA TECLA P/ LARGAR"
40 GOSUB 300
50 DIM V(8):N=0:C=0
60 C=C+1
70 IF PEEK(285)=0 THEN GOTO 60
80 K$=CHR$(PEEK(283))
90 N=N+1:V(N)=C:C=0
100 PRINT "VOLTA";N;":";V(N)
110 IF K$="Q" THEN GOTO 150
120 IF N>=8 THEN GOTO 150
130 GOSUB 320
140 GOTO 60
150 M=V(1):F=1
160 FOR I=2 TO N
170 IF V(I)<M THEN M=V(I):F=I
180 NEXT I
190 PRINT "MAIS RAPIDA: VOLTA";F;"COM";M
200 BEEP:END
300 IF PEEK(285)=0 THEN GOTO 300
310 GOSUB 320:RETURN
320 IF PEEK(285) THEN GOTO 320
330 RETURN
```

**Variações.**

- Aumente o limite de voltas trocando o 8 das linhas 50 e 120.
- Mostre a soma das voltas como tempo total da prova.
- Calibre o laço com um relógio e converta contagens em segundos.

Arquivo: `45-programas-mc1000a/04-cronometro-de-voltas.bas`

## 5. Agenda de Telefones

Dez nomes e telefones guardados em duas matrizes, com busca por pedaço do nome: digite `MAR` e a agenda mostra Maria, Marcos e Marta. É o esqueleto de qualquer cadastro em BASIC — incluir, listar e procurar — no tamanho certo para entender inteiro.

**Como usar.** Menu: 1 inclui (nome e telefone), 2 lista tudo, 3 procura por trecho do nome, 0 sai. Os dados vivem na memória enquanto a máquina estiver ligada; anote os importantes ou imprima a lista com `PR#2` numa variação sua.

```basic
10 REM AGENDA DE TELEFONES
20 CLEAR 600:HOME:NOBEEP
30 DIM N$(10),T$(10):Q=0
40 PRINT "AGENDA DE TELEFONES"
50 PRINT "1 INCLUIR  2 LISTAR"
60 PRINT "3 PROCURAR 0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 300
90 IF OP=1 THEN GOTO 120
100 IF OP=2 THEN GOTO 180
110 IF OP=3 THEN GOTO 220
115 GOTO 40
120 IF Q>=10 THEN PRINT "AGENDA CHEIA.":GOTO 40
130 Q=Q+1
140 INPUT "NOME ";N$(Q)
150 INPUT "TELEFONE ";T$(Q)
160 PRINT "GUARDADO."
170 GOTO 40
180 FOR I=1 TO Q
190 PRINT I;N$(I);" - ";T$(I)
200 NEXT I
210 IF Q=0 THEN PRINT "VAZIA."
215 GOTO 40
220 INPUT "PROCURAR POR ";B$
230 F=0
240 FOR I=1 TO Q
250 IF LEN(B$)>LEN(N$(I)) THEN GOTO 280
260 FOR J=1 TO LEN(N$(I))-LEN(B$)+1
270 IF MID$(N$(I),J,LEN(B$))=B$ THEN PRINT N$(I);" - ";T$(I):F=1
275 NEXT J
280 NEXT I
290 IF F=0 THEN PRINT "NAO ACHEI."
295 GOTO 40
300 BEEP:PRINT "ATE LOGO!":END
```

**Variações.**

- Amplie para 30 nomes trocando o `DIM` e o limite da linha 120.
- Acrescente opção de apagar, deslocando os itens seguintes para cima.
- Ordene a lista por nome antes de imprimir, com troca de pares vizinhos.

Arquivo: `45-programas-mc1000a/05-agenda-de-telefones.bas`

## 6. Lista de Compras com Soma

Digite item, quantidade e preço; o programa guarda, soma e mostra a lista com subtotal de cada linha. Serve para a feira, para a papelaria e para conferir a conta do mercado antes do caixa — e mostra como matrizes paralelas guardam um cadastro simples.

**Como usar.** Informe quantos itens vai digitar (até 20) e depois nome, quantidade e preço de cada um. No fim, a lista completa e o total. Preço com centavos usa ponto: 4.50.

```basic
10 REM LISTA DE COMPRAS
20 CLEAR 800:HOME:NOBEEP
30 PRINT "LISTA DE COMPRAS"
40 INPUT "QUANTOS ITENS (1-20) ";Q
50 IF Q<1 OR Q>20 THEN GOTO 40
60 DIM N$(20),QT(20),PR(20)
70 FOR I=1 TO Q
80 PRINT "ITEM";I
90 INPUT " NOME ";N$(I)
100 INPUT " QUANTIDADE ";QT(I)
110 INPUT " PRECO ";PR(I)
120 NEXT I
130 HOME:PRINT "SUA LISTA"
140 S=0
150 FOR I=1 TO Q
160 PRINT N$(I);" X";QT(I);" =";QT(I)*PR(I)
170 S=S+QT(I)*PR(I)
180 NEXT I
190 PRINT "----------------"
200 PRINT "TOTAL:";S
210 INPUT "OUTRA LISTA (S/N) ";A$
220 IF A$="S" THEN RUN
230 BEEP:END
```

**Variações.**

- Acrescente um desconto percentual sobre o total no fim.
- Marque itens já comprados com um asterisco ao lado do nome.
- Imprima a lista na impressora com `PR#2` antes da linha 130 e `PR#0` depois.

Arquivo: `45-programas-mc1000a/06-lista-de-compras.bas`

## 7. Sorteador de Nomes

Rifa, amigo secreto, ordem de apresentação: digite os nomes, aperte uma tecla para sortear a semente e o programa embaralha a lista inteira, sem repetir ninguém. O embaralhamento troca cada nome com outro sorteado — o mesmo truque dos baralhos de cartas.

**Como usar.** Diga quantos nomes (até 30), digite um por linha e aperte uma tecla quando pedir. A lista embaralhada sai numerada: o primeiro é o sorteado, os demais são a ordem seguinte.

```basic
10 REM SORTEADOR DE NOMES
20 CLEAR 900:HOME:NOBEEP
30 PRINT "SORTEADOR DE NOMES"
40 INPUT "QUANTOS NOMES (2-30) ";Q
50 IF Q<2 OR Q>30 THEN GOTO 40
60 DIM N$(30)
70 FOR I=1 TO Q
80 PRINT "NOME";I;:INPUT " ";N$(I)
90 NEXT I
100 PRINT "APERTE UMA TECLA P/ SORTEAR"
110 GOSUB 300
120 FOR I=Q TO 2 STEP -1
130 J=INT(RND(1)*I)+1
140 T$=N$(I):N$(I)=N$(J):N$(J)=T$
150 NEXT I
160 HOME:PRINT "ORDEM SORTEADA"
170 FOR I=1 TO Q
180 PRINT I;"- ";N$(I)
190 NEXT I
200 BEEP:END
300 Z=0
310 Z=Z+1:IF PEEK(285)=0 THEN GOTO 310
320 X=RND(-Z):RETURN
```

**Variações.**

- Sorteie só um nome e pergunte se quer sortear outro dos restantes.
- Guarde também um número de rifa ao lado de cada nome.
- Repita o embaralhamento três vezes para a plateia ver a mistura.

Arquivo: `45-programas-mc1000a/07-sorteador-de-nomes.bas`

## 8. Gerador de Senhas

Senhas difíceis de adivinhar nascem de sorteio, não de data de aniversário. Este gerador monta senhas de letras e dígitos com o tamanho que você pedir, usando a contagem até o aperto de tecla como semente — cada execução produz senhas diferentes.

**Como usar.** Aperte uma tecla para semear o sorteio, escolha o tamanho (4 a 16) e quantas senhas quer ver. Anote a escolhida num lugar seguro; o programa não guarda nada.

```basic
10 REM GERADOR DE SENHAS
20 HOME:NOBEEP:PRINT "GERADOR DE SENHAS"
30 PRINT "APERTE UMA TECLA..."
40 GOSUB 300
50 INPUT "TAMANHO (4-16) ";T
60 IF T<4 OR T>16 THEN GOTO 50
70 INPUT "QUANTAS SENHAS ";Q
80 A$="ABCDEFGHJKLMNPQRSTUVWXYZ"
90 A$=A$+"23456789"
100 FOR I=1 TO Q
110 S$=""
120 FOR J=1 TO T
130 P=INT(RND(1)*LEN(A$))+1
140 S$=S$+MID$(A$,P,1)
150 NEXT J
160 PRINT I;S$
170 NEXT I
180 INPUT "MAIS (S/N) ";B$
190 IF B$="S" THEN GOTO 50
200 BEEP:END
300 Z=0
310 Z=Z+1:IF PEEK(285)=0 THEN GOTO 310
320 X=RND(-Z):RETURN
```

**Variações.**

- Retirei I, O, 0 e 1 do alfabeto para não confundir na leitura; devolva-os se quiser.
- Force pelo menos um dígito em cada senha, sorteando a posição dele.
- Gere senhas só de letras para decorar mais fácil, com tamanho maior.

Arquivo: `45-programas-mc1000a/08-gerador-de-senhas.bas`

## 9. Calendário do Mês

Um calendário de parede calculado na hora: dado o mês e o ano, o programa descobre em que dia da semana o mês começa e desenha a grade de 32 colunas. A conta do dia da semana usa a fórmula de Zeller adaptada, e os anos bissextos entram na regra do fevereiro.

**Como usar.** Digite o mês (1 a 12) e o ano com quatro dígitos. A grade sai com domingo na primeira coluna. Confira com um calendário conhecido antes de confiar no próximo ano.

```basic
10 REM CALENDARIO DO MES
20 HOME:NOBEEP:PRINT "CALENDARIO DO MES"
30 INPUT "MES (1-12) ";M
40 IF M<1 OR M>12 THEN GOTO 30
50 INPUT "ANO ";A
60 DIM D(12)
70 FOR I=1 TO 12:READ D(I):NEXT I
80 DATA 31,28,31,30,31,30,31,31,30,31,30,31
90 B=0
100 IF A/4=INT(A/4) THEN B=1
110 IF A/100=INT(A/100) THEN B=0
120 IF A/400=INT(A/400) THEN B=1
130 IF M=2 THEN D(2)=28+B
140 MM=M:AA=A
150 IF MM<3 THEN MM=MM+12:AA=AA-1
160 K=AA-INT(AA/100)*100
170 J=INT(AA/100)
180 H=1+INT(13*(MM+1)/5)+K+INT(K/4)+INT(J/4)+5*J
190 H=H-INT(H/7)*7
200 S=H-1:IF S<0 THEN S=S+7
210 HOME:PRINT "MES";M;"DE";A
220 PRINT "DOM SEG TER QUA QUI SEX SAB"
230 LN$=""
235 IF S>0 THEN FOR I=1 TO S*4:LN$=LN$+" ":NEXT I
240 FOR D=1 TO D(M)
250 T$=STR$(D):T$=RIGHT$(T$,LEN(T$)-1)
255 IF LEN(T$)=1 THEN T$=" "+T$
260 LN$=LN$+" "+T$+" "
270 S=S+1
280 IF S=7 THEN PRINT LN$:LN$="":S=0
290 NEXT D
295 IF LN$<>"" THEN PRINT LN$
300 PRINT:INPUT "OUTRO MES (S/N) ";A$
310 IF A$="S" THEN RUN
320 BEEP:END
```

**Variações.**

- Imprima o nome do mês por extenso com um `DATA` de nomes.
- Marque o dia de hoje com vídeo invertido, pedindo a data atual.
- Desenhe o ano inteiro, mês a mês, com pausa entre eles.

Arquivo: `45-programas-mc1000a/09-calendario-do-mes.bas`

## 10. Tabuada com Nota

Treino de multiplicação com correção imediata e nota no fim: dez contas sorteadas, dois fatores de 2 a 9, e o programa diz na hora se acertou — mostrando a resposta certa quando erra, que é quando se aprende. A semente vem do aperto de tecla, como nos jogos.

**Como usar.** Aperte uma tecla para começar e responda cada conta com RETURN. No fim, a nota de 0 a 10 e um comentário conforme o desempenho.

```basic
10 REM TABUADA COM NOTA
20 HOME:NOBEEP:PRINT "TABUADA COM NOTA"
30 PRINT "10 CONTAS. APERTE UMA TECLA"
40 GOSUB 300
50 P=0
60 FOR I=1 TO 10
70 A=INT(RND(1)*8)+2
80 B=INT(RND(1)*8)+2
90 PRINT "CONTA";I;":";A;"X";B;"=";
100 INPUT R
110 IF R=A*B THEN PRINT "CERTO!":P=P+1
120 IF R<>A*B THEN PRINT "ERA";A*B
130 NEXT I
140 PRINT "NOTA:";P;"DE 10"
150 IF P=10 THEN PRINT "PERFEITO!"
160 IF P>=7 AND P<10 THEN PRINT "MUITO BOM."
170 IF P<7 THEN PRINT "TREINE MAIS UM POUCO."
180 INPUT "DE NOVO (S/N) ";A$
190 IF A$="S" THEN GOTO 50
200 BEEP:END
300 Z=0
310 Z=Z+1:IF PEEK(285)=0 THEN GOTO 310
320 X=RND(-Z):RETURN
```

**Variações.**

- Suba os fatores até 12 trocando o 8 das linhas 70 e 80 por 11.
- Misture soma e subtração sorteando a operação a cada conta.
- Conte o tempo total com um laço e premie quem responde rápido.

Arquivo: `45-programas-mc1000a/10-tabuada-com-nota.bas`

## 11. Primo ou Não

Um número é primo quando só divide por 1 e por ele mesmo. O programa testa divisores até a raiz quadrada — além dela, os pares se repetem — e, se não for primo, mostra o menor divisor e o par que completa a multiplicação. Também lista todos os primos até um limite.

**Como usar.** Menu: 1 testa um número, 2 lista os primos até o limite que você der (até 1000 sai rápido). Números grandes demoram: o teste é divisão por divisão.

```basic
10 REM PRIMO OU NAO
20 NOBEEP:PRINT "PRIMO OU NAO"
30 PRINT "1 TESTAR  2 LISTAR  0 SAIR"
40 INPUT "ESCOLHA ";OP
50 IF OP=0 THEN GOTO 300
60 IF OP=1 THEN GOTO 90
70 IF OP=2 THEN GOTO 180
80 GOTO 20
90 INPUT "NUMERO ";N
100 IF N<2 THEN PRINT "NAO E PRIMO.":GOTO 20
110 D=2:F=0
120 IF D*D>N THEN GOTO 160
130 IF N/D=INT(N/D) THEN F=D:GOTO 160
140 D=D+1
150 GOTO 120
160 IF F=0 THEN PRINT N;"E PRIMO."
170 IF F>0 THEN PRINT N;"=";F;"X";N/F
175 GOTO 20
180 INPUT "LISTAR ATE ";L
190 C=0
200 FOR N=2 TO L
210 D=2:F=0
220 IF D*D>N THEN GOTO 260
230 IF N/D=INT(N/D) THEN F=1:GOTO 260
240 D=D+1:GOTO 220
260 IF F=0 THEN PRINT N;:C=C+1
270 NEXT N
280 PRINT:PRINT C;"PRIMOS ATE";L
290 GOTO 20
300 BEEP:END
```

**Variações.**

- Teste só divisores ímpares depois do 2, com `STEP 2`, e ganhe velocidade.
- Mostre os primos gêmeos da lista, pares que diferem de 2.
- Decomponha o número em fatores primos, dividindo até sobrar 1.

Arquivo: `45-programas-mc1000a/11-primo-ou-nao.bas`

## 12. MDC e MMC

O maior divisor comum pelo método de Euclides: divide, fica com o resto, repete até o resto zerar. Com o MDC na mão, o mínimo múltiplo comum sai de uma multiplicação e uma divisão. É a conta por trás de simplificar fração e de achar quando dois ciclos se encontram.

**Como usar.** Digite dois números inteiros positivos. O programa mostra os passos do método de Euclides e os dois resultados.

```basic
10 REM MDC E MMC
20 HOME:NOBEEP:PRINT "MDC E MMC"
30 INPUT "PRIMEIRO NUMERO ";A
40 INPUT "SEGUNDO NUMERO ";B
50 IF A<=0 OR B<=0 THEN GOTO 30
60 X=A:Y=B
70 R=X-INT(X/Y)*Y
80 PRINT X;"=";INT(X/Y);"X";Y;"+";R
90 IF R=0 THEN GOTO 120
100 X=Y:Y=R
110 GOTO 70
120 PRINT "MDC:";Y
130 PRINT "MMC:";A*B/Y
140 INPUT "OUTROS (S/N) ";A$
150 IF A$="S" THEN GOTO 20
160 BEEP:END
```

**Variações.**

- Aceite três números: o MDC dos dois primeiros com o terceiro.
- Use o MDC para simplificar uma fração digitada como numerador e denominador.
- Mostre os múltiplos comuns até o MMC, marcando o encontro.

Arquivo: `45-programas-mc1000a/12-mdc-e-mmc.bas`

## 13. Equação do Segundo Grau

Bhaskara sem sofrimento: digite os coeficientes a, b e c de ax²+bx+c=0 e o programa calcula o discriminante, diz se há raízes reais e mostra as duas. Quando o discriminante é negativo, ele avisa em vez de tentar raiz de número negativo e parar com erro.

**Como usar.** Digite a, b e c (a não pode ser zero; se for, a equação é do primeiro grau e o programa resolve essa também).

```basic
10 REM EQUACAO DO SEGUNDO GRAU
20 HOME:NOBEEP:PRINT "EQUACAO AX2+BX+C=0"
30 INPUT "A ";A
40 INPUT "B ";B
50 INPUT "C ";C
60 IF A=0 THEN GOTO 150
70 D=B*B-4*A*C
80 PRINT "DISCRIMINANTE:";D
90 IF D<0 THEN PRINT "SEM RAIZES REAIS.":GOTO 180
100 R=SQR(D)
110 X=(-B+R)/(2*A)
120 Y=(-B-R)/(2*A)
130 PRINT "X1=";X
140 PRINT "X2=";Y
145 GOTO 180
150 IF B=0 THEN PRINT "NADA A RESOLVER.":GOTO 180
160 PRINT "PRIMEIRO GRAU: X=";-C/B
180 INPUT "OUTRA (S/N) ";A$
190 IF A$="S" THEN GOTO 20
200 BEEP:END
```

**Variações.**

- Mostre também o vértice da parábola: x=-b/2a e o valor de y nele.
- Desenhe a parábola no `HGR2` plotando pontos da função.
- Confira as raízes substituindo de volta na equação.

Arquivo: `45-programas-mc1000a/13-equacao-do-segundo-grau.bas`

## 14. Juros Simples e Compostos

A diferença entre juros simples e compostos aparece mês a mês: no simples, o juro é sempre sobre o capital inicial; no composto, juro rende juro e a curva descola. A tabela lado a lado deixa isso visível melhor que qualquer definição.

**Como usar.** Digite o capital, a taxa mensal em porcentagem e o número de meses (até 24 para caber na tela com pausa). A tabela mostra os dois montantes a cada mês.

```basic
10 REM JUROS SIMPLES E COMPOSTOS
20 HOME:NOBEEP:PRINT "JUROS"
30 INPUT "CAPITAL ";C
40 INPUT "TAXA AO MES (%) ";T
50 INPUT "MESES ";M
60 IF M<1 OR M>60 THEN GOTO 50
70 PRINT "MES  SIMPLES   COMPOSTO"
80 FOR I=1 TO M
90 S=C*(1+T/100*I)
100 P=C*(1+T/100)^I
110 PRINT I;TAB(6);INT(S*100+0.5)/100;TAB(17);INT(P*100+0.5)/100
120 IF I/12=INT(I/12) AND I<M THEN INPUT "ENTER P/ CONTINUAR";A$
130 NEXT I
140 PRINT "DIFERENCA FINAL:";INT((P-S)*100+0.5)/100
150 INPUT "OUTRA CONTA (S/N) ";A$
160 IF A$="S" THEN GOTO 20
170 BEEP:END
```

**Variações.**

- Acrescente aportes mensais ao composto e veja a poupança crescer.
- Desenhe as duas curvas no `GR6` com `PLOT` ponto a ponto.
- Converta taxa anual para mensal com raiz décima segunda: `(1+T)^(1/12)-1`.

Arquivo: `45-programas-mc1000a/14-juros-simples-e-compostos.bas`

## 15. Estatística da Lista

Notas da turma, pesos da feira, tempos de treino: digite uma lista de números e receba soma, média, maior, menor e quantos ficaram acima da média. É o resumo que transforma uma pilha de números em informação.

**Como usar.** Diga quantos valores (até 50) e digite um por vez. O resumo sai no fim, com a lista de volta para conferência.

```basic
10 REM ESTATISTICA DA LISTA
20 HOME:NOBEEP:PRINT "ESTATISTICA DA LISTA"
30 INPUT "QUANTOS VALORES (2-50) ";Q
40 IF Q<2 OR Q>50 THEN GOTO 30
50 DIM V(50)
60 FOR I=1 TO Q
70 PRINT "VALOR";I;:INPUT " ";V(I)
80 NEXT I
90 S=V(1):MA=V(1):ME=V(1)
100 FOR I=2 TO Q
110 S=S+V(I)
120 IF V(I)>MA THEN MA=V(I)
130 IF V(I)<ME THEN ME=V(I)
140 NEXT I
150 MD=S/Q:C=0
160 FOR I=1 TO Q
170 IF V(I)>MD THEN C=C+1
180 NEXT I
190 PRINT "SOMA:";S
200 PRINT "MEDIA:";MD
210 PRINT "MAIOR:";MA;" MENOR:";ME
220 PRINT "ACIMA DA MEDIA:";C;"DE";Q
230 INPUT "OUTRA LISTA (S/N) ";A$
240 IF A$="S" THEN RUN
250 BEEP:END
```

**Variações.**

- Acrescente a mediana: ordene a lista e pegue o valor do meio.
- Conte quantos valores estão em cada faixa de 10 em 10.
- Mostre a amplitude, maior menos menor, junto do resumo.

Arquivo: `45-programas-mc1000a/15-estatistica-da-lista.bas`

## 16. Conversor de Bases

Decimal, binário e hexadecimal na mesma tela: o programa converte um número decimal para as duas bases dividindo sucessivamente e juntando os restos, e também lê um binário digitado e devolve o decimal. É a ferramenta de quem mexe com `PEEK` e `POKE` e precisa enxergar os bits.

**Como usar.** Menu: 1 converte decimal (0 a 65535) para binário e hexadecimal; 2 lê um binário de até 16 dígitos e mostra o decimal.

```basic
10 REM CONVERSOR DE BASES
20 NOBEEP:PRINT "CONVERSOR DE BASES"
30 PRINT "1 DECIMAL P/ BIN E HEX"
40 PRINT "2 BINARIO P/ DECIMAL"
50 PRINT "0 SAIR"
60 INPUT "ESCOLHA ";OP
70 IF OP=0 THEN GOTO 320
80 IF OP=1 THEN GOTO 110
90 IF OP=2 THEN GOTO 230
100 GOTO 20
110 INPUT "DECIMAL (0-65535) ";N
120 IF N<0 OR N>65535 THEN GOTO 110
130 X=N:B$=""
140 IF X=0 THEN B$="0"
150 IF X>0 THEN B$=CHR$(48+X-INT(X/2)*2)+B$:X=INT(X/2):GOTO 150
160 X=N:H$="":D$="0123456789ABCDEF"
170 IF X=0 THEN H$="0"
180 IF X>0 THEN H$=MID$(D$,X-INT(X/16)*16+1,1)+H$:X=INT(X/16):GOTO 180
190 PRINT "BINARIO: ";B$
200 PRINT "HEXA   : ";H$
210 GOTO 20
230 INPUT "BINARIO ";B$
240 N=0:E=0
250 FOR I=LEN(B$) TO 1 STEP -1
260 C$=MID$(B$,I,1)
270 IF C$="1" THEN N=N+2^E
280 IF C$<>"0" AND C$<>"1" THEN PRINT "DIGITO INVALIDO.":GOTO 20
290 E=E+1
300 NEXT I
310 PRINT "DECIMAL:";N
315 GOTO 20
320 BEEP:END
```

**Variações.**

- Agrupe o binário de 4 em 4 dígitos para ler junto do hexadecimal.
- Acrescente octal, dividindo por 8 do mesmo jeito.
- Mostre o complemento de dois de 8 bits para números negativos.

Arquivo: `45-programas-mc1000a/16-conversor-de-bases.bas`

## 17. Frações: Simplificar e Somar

Simplificar fração é dividir numerador e denominador pelo MDC; somar duas frações é achar o denominador comum pelo MMC. Este programa faz os dois e mostra o resultado já simplificado — a lição de casa conferida em segundos.

**Como usar.** Menu: 1 simplifica uma fração, 2 soma duas. Digite numerador e denominador separados, como pede a tela. Denominador zero é recusado.

```basic
10 REM FRACOES
20 NOBEEP:PRINT "FRACOES"
30 PRINT "1 SIMPLIFICAR  2 SOMAR"
40 PRINT "0 SAIR"
50 INPUT "ESCOLHA ";OP
60 IF OP=0 THEN GOTO 340
70 IF OP=1 THEN GOTO 100
80 IF OP=2 THEN GOTO 190
90 GOTO 20
100 INPUT "NUMERADOR ";N
110 INPUT "DENOMINADOR ";D
120 IF D=0 THEN PRINT "DENOMINADOR ZERO!":GOTO 20
130 GOSUB 300
140 PRINT N;"/";D;"=";N/G;"/";D/G
150 PRINT "EM DECIMAL:";N/D
160 GOTO 20
190 INPUT "NUMERADOR 1 ";A
200 INPUT "DENOMINADOR 1 ";B
210 INPUT "NUMERADOR 2 ";C
220 INPUT "DENOMINADOR 2 ";D
230 IF B=0 OR D=0 THEN PRINT "DENOMINADOR ZERO!":GOTO 20
240 N=A*D+C*B:D=B*D
250 GOSUB 300
260 PRINT "SOMA:";N/G;"/";D/G
270 PRINT "EM DECIMAL:";N/D
280 GOTO 20
300 X=ABS(N):Y=ABS(D)
310 IF Y=0 THEN G=X:RETURN
320 R=X-INT(X/Y)*Y:X=Y:Y=R:GOTO 310
340 BEEP:END
```

**Variações.**

- Acrescente subtração, multiplicação e divisão ao menu.
- Extraia a parte inteira e mostre a fração mista quando o numerador é maior.
- Compare duas frações e diga qual é a maior, sem passar pelo decimal.

Arquivo: `45-programas-mc1000a/17-fracoes.bas`

## 18. Fibonacci e a Razão Áurea

Cada termo é a soma dos dois anteriores: 1, 1, 2, 3, 5, 8, 13... A surpresa é a divisão de um termo pelo anterior, que se aproxima cada vez mais de 1,618, a razão áurea. O programa mostra os dois lados da história, termo a termo.

**Como usar.** Diga quantos termos quer (até 30; além disso os números estouram a precisão de seis dígitos da tela). Compare a última razão com o valor de referência impresso no fim.

```basic
10 REM FIBONACCI E RAZAO AUREA
20 HOME:NOBEEP:PRINT "FIBONACCI"
30 INPUT "QUANTOS TERMOS (3-30) ";Q
40 IF Q<3 OR Q>30 THEN GOTO 30
50 A=1:B=1
60 PRINT 1;A
70 PRINT 2;B;"RAZAO";B/A
80 FOR I=3 TO Q
90 C=A+B
100 PRINT I;C;"RAZAO";C/B
110 A=B:B=C
120 IF I/12=INT(I/12) AND I<Q THEN INPUT "ENTER P/ CONTINUAR";A$
130 NEXT I
140 PRINT "RAZAO AUREA: 1.618034"
150 INPUT "DE NOVO (S/N) ";A$
160 IF A$="S" THEN GOTO 20
170 BEEP:END
```

**Variações.**

- Desenhe retângulos de lados Fibonacci no `HGR2` e veja a espiral nascer.
- Comece de outros dois números e veja a razão convergir do mesmo jeito.
- Some os termos e compare a soma com o termo de duas posições adiante.

Arquivo: `45-programas-mc1000a/18-fibonacci-e-razao-aurea.bas`

## 19. Contador de Palavras

Quantas palavras tem a frase? Quantas letras, quantas vogais, qual a palavra mais longa? O programa varre o texto caractere a caractere com `MID$` e `ASC`, separando palavras pelos espaços — o mesmo varrimento que serve para quase todo tratamento de texto em BASIC.

**Como usar.** Digite a frase em maiúsculas e sem acento, como a tela pede. O relatório sai em seguida; frases de até 200 caracteres cabem bem.

```basic
10 REM CONTADOR DE PALAVRAS
20 CLEAR 400:HOME:NOBEEP
30 PRINT "CONTADOR DE PALAVRAS"
40 INPUT "DIGITE A FRASE ";F$
50 IF LEN(F$)=0 THEN GOTO 40
60 P=0:L=0:V=0:MA=0:C=0
70 F$=F$+" "
80 FOR I=1 TO LEN(F$)
90 C$=MID$(F$,I,1)
100 IF C$=" " THEN GOTO 150
110 L=L+1:C=C+1
120 IF C$="A" OR C$="E" OR C$="I" THEN V=V+1
130 IF C$="O" OR C$="U" THEN V=V+1
140 GOTO 180
150 IF C>0 THEN P=P+1
160 IF C>MA THEN MA=C
170 C=0
180 NEXT I
190 PRINT "PALAVRAS:";P
200 PRINT "LETRAS:";L;" VOGAIS:";V
210 PRINT "MAIOR PALAVRA:";MA;"LETRAS"
220 INPUT "OUTRA FRASE (S/N) ";A$
230 IF A$="S" THEN GOTO 30
240 BEEP:END
```

**Variações.**

- Conte também quantas vezes cada vogal aparece, em cinco contadores.
- Mostre a média de letras por palavra.
- Ache a palavra mais longa e imprima a palavra, não só o tamanho.

Arquivo: `45-programas-mc1000a/19-contador-de-palavras.bas`

## 20. Inversor e Palíndromo

Inverter uma frase é montar outra lendo de trás para frente; palíndromo é a frase que, ignorando espaços, lê igual nos dois sentidos — como `SOCORRAM ME SUBI NO ONIBUS EM MARROCOS`, sem acentos. O programa faz os dois e testa a igualdade.

**Como usar.** Digite a frase em maiúsculas. Sai a versão invertida e o veredito sobre ser ou não palíndromo, desconsiderando os espaços.

```basic
10 REM INVERSOR E PALINDROMO
20 CLEAR 400:HOME:NOBEEP
30 PRINT "INVERSOR E PALINDROMO"
40 INPUT "FRASE ";F$
50 R$="":S$=""
60 FOR I=LEN(F$) TO 1 STEP -1
70 R$=R$+MID$(F$,I,1)
80 NEXT I
90 FOR I=1 TO LEN(F$)
100 IF MID$(F$,I,1)<>" " THEN S$=S$+MID$(F$,I,1)
110 NEXT I
120 T$=""
130 FOR I=LEN(S$) TO 1 STEP -1
140 T$=T$+MID$(S$,I,1)
150 NEXT I
160 PRINT "INVERTIDA:"
170 PRINT R$
180 IF S$=T$ THEN PRINT "E PALINDROMO!"
190 IF S$<>T$ THEN PRINT "NAO E PALINDROMO."
200 INPUT "OUTRA (S/N) ";A$
210 IF A$="S" THEN GOTO 30
220 BEEP:END
```

**Variações.**

- Ignore também pontuação, pulando caracteres que não sejam letras.
- Inverta palavra por palavra, mantendo a ordem das palavras.
- Guarde uma lista de palíndromos em `DATA` e teste todos de uma vez.

Arquivo: `45-programas-mc1000a/20-inversor-e-palindromo.bas`

## 21. Cifra de César

Cada letra anda um número fixo de casas no alfabeto: com deslocamento 3, A vira D, B vira E, e a mensagem só lê quem conhece o número. Codificar e decodificar são a mesma operação com o sinal trocado — o programa faz os dois sentidos e deixa os espaços no lugar.

**Como usar.** Escolha 1 para codificar ou 2 para decodificar, informe o deslocamento (1 a 25) e digite a mensagem em maiúsculas. Use o mesmo deslocamento nos dois sentidos.

```basic
10 REM CIFRA DE CESAR
20 CLEAR 400:HOME:NOBEEP
30 PRINT "CIFRA DE CESAR"
40 PRINT "1 CODIFICAR  2 DECODIFICAR"
50 INPUT "ESCOLHA ";OP
60 IF OP<>1 AND OP<>2 THEN GOTO 30
70 INPUT "DESLOCAMENTO (1-25) ";D
80 IF D<1 OR D>25 THEN GOTO 70
90 IF OP=2 THEN D=26-D
100 INPUT "MENSAGEM ";M$
110 R$=""
120 FOR I=1 TO LEN(M$)
130 C=ASC(MID$(M$,I,1))
140 IF C<65 OR C>90 THEN R$=R$+CHR$(C):GOTO 170
150 C=C+D:IF C>90 THEN C=C-26
160 R$=R$+CHR$(C)
170 NEXT I
180 PRINT "RESULTADO:"
190 PRINT R$
200 INPUT "OUTRA (S/N) ";A$
210 IF A$="S" THEN GOTO 30
220 BEEP:END
```

**Variações.**

- Desloque também os dígitos, girando dentro de 0 a 9.
- Teste os 25 deslocamentos de uma mensagem cifrada e ache o que faz sentido.
- Some uma palavra-chave que muda o deslocamento a cada letra.

Arquivo: `45-programas-mc1000a/21-cifra-de-cesar.bas`

## 22. Letreiro Rolante

Mensagem de vitrine na tela de 32 colunas: o texto entra pela direita, atravessa e sai pela esquerda, repetindo até você apertar uma tecla. O truque é recortar uma janela de 32 caracteres de uma fita mais comprida, com `MID$`, e redesenhar sempre na mesma linha.

**Como usar.** Digite a mensagem (maiúsculas, sem acento). Ela rola na linha do meio da tela; qualquer tecla encerra. Mensagem curta ganha espaços dos dois lados para o giro ficar bonito.

```basic
10 REM LETREIRO ROLANTE
20 CLEAR 400:HOME:NOBEEP
30 PRINT "LETREIRO ROLANTE"
40 INPUT "MENSAGEM ";M$
50 IF LEN(M$)=0 THEN GOTO 40
60 F$="                                "+M$
70 F$=F$+"                                "
80 HOME
90 FOR I=1 TO LEN(F$)-31
100 PRINT VTAB(7);MID$(F$,I,32);
110 FOR J=1 TO 120:NEXT J
120 IF PEEK(285) THEN GOTO 160
130 NEXT I
140 GOTO 90
160 BEEP:HOME:PRINT "FIM DO LETREIRO."
170 INPUT "OUTRA MENSAGEM (S/N) ";A$
180 IF A$="S" THEN GOTO 20
190 END
```

**Variações.**

- Ajuste a velocidade no 120 da linha 110: menor é mais rápido.
- Role duas mensagens em linhas diferentes, em sentidos opostos.
- Ponha a mensagem em vídeo invertido com `INVERSE` antes do laço.

Arquivo: `45-programas-mc1000a/22-letreiro-rolante.bas`

## 23. Embaralhador de Palavras

Para montar prova, jogo de palavras ou enigma de jornal: digite a palavra e receba as letras embaralhadas, sem repetir posição de propósito. O embaralhamento é o mesmo do sorteador de nomes, aplicado às letras de uma string.

**Como usar.** Aperte uma tecla para semear o sorteio e digite palavras uma a uma; cada uma volta embaralhada. Digite FIM para encerrar.

```basic
10 REM EMBARALHADOR DE PALAVRAS
20 CLEAR 300:HOME:NOBEEP
30 PRINT "EMBARALHADOR DE PALAVRAS"
40 PRINT "APERTE UMA TECLA..."
50 GOSUB 300
60 INPUT "PALAVRA (FIM P/ SAIR) ";P$
70 IF P$="FIM" THEN GOTO 200
80 N=LEN(P$)
90 IF N<2 THEN PRINT "CURTA DEMAIS.":GOTO 60
100 FOR I=N TO 2 STEP -1
110 J=INT(RND(1)*I)+1
120 A$=MID$(P$,I,1):B$=MID$(P$,J,1)
130 P$=LEFT$(P$,I-1)+B$+MID$(P$,I+1,20)
140 P$=LEFT$(P$,J-1)+A$+MID$(P$,J+1,20)
150 NEXT I
160 PRINT "EMBARALHADA: ";P$
170 GOTO 60
200 BEEP:END
300 Z=0
310 Z=Z+1:IF PEEK(285)=0 THEN GOTO 310
320 X=RND(-Z):RETURN
```

**Variações.**

- Embaralhe até a palavra sair diferente da original, repetindo se coincidir.
- Mostre três embaralhamentos da mesma palavra para escolher o melhor enigma.
- Embaralhe uma frase inteira, mantendo os espaços nos lugares.

Arquivo: `45-programas-mc1000a/23-embaralhador-de-palavras.bas`

## 24. Formatador de Parágrafo

Texto digitado de uma vez, quebrado em linhas de até 32 colunas sem partir palavra no meio: é o trabalho de um formatador, e o programa mostra o algoritmo — acumular palavras até a próxima não caber, imprimir e recomeçar. O mesmo raciocínio quebra texto em qualquer largura.

**Como usar.** Digite o parágrafo inteiro numa linha só (maiúsculas, sem acento) e escolha a largura, de 10 a 32. O texto sai justificado à esquerda, palavra inteira em cada linha.

```basic
10 REM FORMATADOR DE PARAGRAFO
20 CLEAR 600:HOME:NOBEEP
30 PRINT "FORMATADOR DE PARAGRAFO"
40 INPUT "LARGURA (10-32) ";L
50 IF L<10 OR L>32 THEN GOTO 40
60 INPUT "TEXTO ";T$
70 T$=T$+" ":W$="":LN$=""
80 FOR I=1 TO LEN(T$)
90 C$=MID$(T$,I,1)
100 IF C$<>" " THEN W$=W$+C$:GOTO 160
110 IF W$="" THEN GOTO 160
120 IF LEN(LN$)+LEN(W$)+1>L THEN PRINT LN$:LN$=""
130 IF LN$<>"" THEN LN$=LN$+" "
140 LN$=LN$+W$:W$=""
160 NEXT I
170 IF LN$<>"" THEN PRINT LN$
180 INPUT "OUTRO TEXTO (S/N) ";A$
190 IF A$="S" THEN GOTO 30
200 BEEP:END
```

**Variações.**

- Justifique à direita esticando os espaços entre palavras até a largura.
- Numere as linhas impressas, como num rascunho de redação.
- Recue a primeira linha com três espaços, como parágrafo de livro.

Arquivo: `45-programas-mc1000a/24-formatador-de-paragrafo.bas`

## 25. Busca e Troca numa Frase

Procurar um trecho dentro de um texto e trocar por outro é a operação mais útil do editor de textos — e cabe em quinze linhas. O programa varre a frase comparando o trecho em cada posição, monta a frase nova e conta quantas trocas fez.

**Como usar.** Digite a frase, o trecho procurado e o trecho novo, tudo em maiúsculas. A frase refeita e o número de trocas aparecem no fim.

```basic
10 REM BUSCA E TROCA
20 CLEAR 600:HOME:NOBEEP
30 PRINT "BUSCA E TROCA"
40 INPUT "FRASE ";F$
50 INPUT "PROCURAR ";B$
60 INPUT "TROCAR POR ";T$
70 IF B$="" THEN GOTO 50
80 R$="":C=0:I=1
90 IF I>LEN(F$) THEN GOTO 150
100 IF MID$(F$,I,LEN(B$))=B$ THEN GOTO 130
110 R$=R$+MID$(F$,I,1):I=I+1
120 GOTO 90
130 R$=R$+T$:C=C+1:I=I+LEN(B$)
140 GOTO 90
150 PRINT "RESULTADO:"
160 PRINT R$
170 PRINT "TROCAS:";C
180 INPUT "OUTRA (S/N) ";A$
190 IF A$="S" THEN GOTO 30
200 BEEP:END
```

**Variações.**

- Pergunte a cada ocorrência se quer trocar, mostrando a frase até ali.
- Troque só palavras inteiras, conferindo os espaços ao redor do trecho.
- Use a busca sem troca para contar ocorrências de uma palavra.

Arquivo: `45-programas-mc1000a/25-busca-e-troca.bas`

## 26. Versos Sorteados

Um gerador de versos curtos: cada linha do poema é montada sorteando um começo, um meio e um fim de listas guardadas em `DATA`. Com seis opções de cada parte, são 216 combinações por verso — o poema quase nunca se repete, e trocar as listas muda o poeta inteiro.

**Como usar.** Aperte uma tecla para semear o sorteio e receba um poema de quatro versos. Responda S para outro. Edite os `DATA` com as suas imagens preferidas.

```basic
10 REM VERSOS SORTEADOS
20 CLEAR 600:HOME:NOBEEP
30 PRINT "VERSOS SORTEADOS"
40 PRINT "APERTE UMA TECLA..."
50 GOSUB 300
60 DIM A$(6),B$(6),C$(6)
70 FOR I=1 TO 6:READ A$(I):NEXT I
80 FOR I=1 TO 6:READ B$(I):NEXT I
90 FOR I=1 TO 6:READ C$(I):NEXT I
100 DATA "O VENTO","A LUA","O RIO","A TARDE"
110 DATA "MEU BARCO","A CHUVA"
120 DATA "ATRAVESSA","ESCONDE","LEVA","ACENDE"
130 DATA "DESENHA","EMBALA"
140 DATA "O MAR","A SERRA","O PORTO","A NOITE"
150 DATA "O FAROL","A JANELA"
160 HOME
170 FOR I=1 TO 4
180 PRINT A$(INT(RND(1)*6)+1);" ";
190 PRINT B$(INT(RND(1)*6)+1);" ";
200 PRINT C$(INT(RND(1)*6)+1)
210 NEXT I
220 INPUT "OUTRO POEMA (S/N) ";A$
230 IF A$="S" THEN GOTO 160
240 BEEP:END
300 Z=0
310 Z=Z+1:IF PEEK(285)=0 THEN GOTO 310
320 X=RND(-Z):RETURN
```

**Variações.**

- Acrescente um refrão fixo entre os versos sorteados.
- Acrescente um quinto verso fixo, como assinatura do poema.
- Faça listas de temas: mar, sertão, cidade, cada uma com seus `DATA`.

Arquivo: `45-programas-mc1000a/26-versos-sorteados.bas`

## 27. Cartão de Visita na Tela

Nome, profissão e telefone dentro de uma moldura desenhada com caracteres, título em vídeo invertido e a opção de mandar para a impressora com `PR#2`. É a apresentação pessoal de quem tem um micro de 32 colunas — e um exercício de posicionar texto com `TAB` e `VTAB`.

**Como usar.** Digite nome, profissão, cidade e telefone. O cartão aparece na tela; responda S para imprimir também, se houver impressora ligada.

```basic
10 REM CARTAO DE VISITA
20 CLEAR 400:HOME:NOBEEP
30 PRINT "CARTAO DE VISITA"
40 INPUT "NOME ";N$
50 INPUT "PROFISSAO ";P$
60 INPUT "CIDADE ";C$
70 INPUT "TELEFONE ";T$
80 INPUT "IMPRIMIR TAMBEM (S/N) ";A$
90 IF A$="S" THEN PR#2
100 HOME
110 PRINT "================================"
120 INVERSE:PRINT " ";N$;" ":NORMAL
130 PRINT P$
140 PRINT C$;" - TEL ";T$
150 PRINT "================================"
160 PR#0
170 INPUT "OUTRO CARTAO (S/N) ";A$
180 IF A$="S" THEN GOTO 20
190 BEEP:END
```

**Variações.**

- Centralize cada linha calculando o `TAB` a partir do `LEN` do texto.
- Desenhe a moldura com asteriscos ou com o caractere de bloco da tela.
- Imprima quatro cartões por folha, repetindo o bloco com linhas em branco.

Arquivo: `45-programas-mc1000a/27-cartao-de-visita.bas`

## 28. Espiral de Círculos no GR6

Comando novo da ROM A em cena: `GR6` abre a tela colorida de 128 por 192 e `CIRCLE X,Y,R` desenha círculos de raio até 127, recortados nas bordas sem erro. Aqui os centros giram em espiral e as cores alternam entre as duas paletas com `COLOR=` e `COLOR2=`.

**Como usar.** Rode e olhe. Aperte uma tecla para voltar ao texto. Recursos da ROM A usados: `GR6`, `CIRCLE`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM ESPIRAL DE CIRCULOS
20 HOME:NOBEEP:PRINT "ESPIRAL DE CIRCULOS"
30 PRINT "APERTE UMA TECLA P/ VOLTAR"
40 FOR I=1 TO 600:NEXT I
50 GR6
60 FOR I=0 TO 60
70 A=I*0.35:R=I*1.4
80 X=64+R*COS(A):Y=96+R*SIN(A)*1.4
90 C=I-INT(I/4)*4
100 IF I/2=INT(I/2) THEN COLOR=C
110 IF I/2<>INT(I/2) THEN COLOR2=C
120 CIRCLE X,Y,4+I/3
130 NEXT I
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:HOME:BEEP:END
```

**Variações.**

- Aumente o passo do ângulo na linha 70 para uma espiral mais aberta.
- Troque círculos por pontos com `PLOT X,Y` e compare o desenho.
- Faça duas espirais, uma em cada metade da tela.

Arquivo: `45-programas-mc1000a/28-espiral-de-circulos.bas`

## 29. Paisagem no GR6

Sol, serra, casa e rio desenhados só com `PLOT` e `CIRCLE`: linhas retas ligando pontos fazem as montanhas, o círculo faz o sol, e o preenchimento vem de linhas vizinhas varrendo a forma. Um desenho completo em vinte linhas, para depois mudar as cores e o cenário.

**Como usar.** Rode e aperte uma tecla para sair. Recursos da ROM A usados: `GR6`, `CIRCLE`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM PAISAGEM NO GR6
20 HOME:NOBEEP:GR6
25 COLOR2=0
26 FOR Y=0 TO 191:PLOT 0,Y TO 127,Y:NEXT Y
30 COLOR2=0
40 FOR Y=0 TO 120:PLOT 0,Y TO 127,Y:NEXT Y
50 COLOR=1:CIRCLE 100,30,14
60 FOR R=1 TO 13:CIRCLE 100,30,R:NEXT R
70 COLOR=2
80 PLOT 0,120 TO 30,70 TO 55,120
90 PLOT 40,120 TO 75,60 TO 110,120
100 PLOT 90,120 TO 115,85 TO 127,120
110 COLOR=0
120 FOR Y=121 TO 191:PLOT 0,Y TO 127,Y:NEXT Y
130 COLOR=3
140 PLOT 15,150 TO 45,150 TO 45,175 TO 15,175 TO 15,150
150 PLOT 12,150 TO 30,135 TO 48,150
160 COLOR=1:PLOT 26,160 TO 34,160 TO 34,175 TO 26,175
170 COLOR2=1
180 PLOT 60,191 TO 85,140 TO 95,140 TO 80,191
190 IF PEEK(285)=0 THEN GOTO 190
200 TEXT:HOME:BEEP:END
```

**Variações.**

- Pinte a serra por dentro com linhas horizontais entre os lados do triângulo.
- Acrescente nuvens com três círculos vizinhos em cada uma.
- Faça a versão noturna: fundo azul, lua em vez de sol, estrelas pontuais.

Arquivo: `45-programas-mc1000a/29-paisagem-no-gr6.bas`

## 30. Gráfico de Barras

Os números da semana viram barras coloridas: você digita até oito valores, o programa acha o maior, escala todos para a altura da tela e desenha uma barra de cada cor, alternando as paletas. É a ponte entre a tabela de números e a figura que se entende de relance.

**Como usar.** Diga quantos valores (2 a 8) e digite um por vez, todos positivos. O gráfico aparece em seguida; tecla volta ao texto e mostra os valores de novo. Recursos da ROM A usados: `GR6`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM GRAFICO DE BARRAS
20 HOME:NOBEEP:PRINT "GRAFICO DE BARRAS"
30 INPUT "QUANTOS VALORES (2-8) ";Q
40 IF Q<2 OR Q>8 THEN GOTO 30
50 DIM V(8):MA=0
60 FOR I=1 TO Q
70 PRINT "VALOR";I;:INPUT " ";V(I)
80 IF V(I)>MA THEN MA=V(I)
90 NEXT I
100 IF MA<=0 THEN PRINT "VALORES POSITIVOS!":GOTO 30
110 GR6
120 COLOR=1:PLOT 4,180 TO 124,180
130 W=INT(112/Q)
140 FOR I=1 TO Q
150 H=INT(V(I)/MA*160)
160 X=8+(I-1)*W
170 C=I-INT(I/4)*4
180 IF I/2=INT(I/2) THEN COLOR=C
190 IF I/2<>INT(I/2) THEN COLOR2=C
200 FOR Y=180-H TO 179
210 PLOT X,Y TO X+W-4,Y
220 NEXT Y
230 NEXT I
240 IF PEEK(285)=0 THEN GOTO 240
250 TEXT:HOME
260 FOR I=1 TO Q:PRINT I;V(I):NEXT I
270 BEEP:END
```

**Variações.**

- Escreva o valor sobre cada barra voltando ao texto — ou desenhe os dígitos com pontos.
- Ordene as barras da maior para a menor antes de desenhar.
- Acrescente uma linha de média atravessando o gráfico.

Arquivo: `45-programas-mc1000a/30-grafico-de-barras.bas`

## 31. Gráfico da Função Seno no HGR2

No `HGR2`, a tela de 256 por 192 em preto e verde, a curva do seno é desenhada ponto a ponto ligando vizinhos com `PLOT ... TO`. Eixos no meio, uma volta completa e meia de onda: a trigonometria da escola virando desenho.

**Como usar.** Rode, olhe a curva e aperte uma tecla para voltar. Recursos da ROM A usados: `HGR2`, `NOBEEP`/`BEEP`.

```basic
10 REM GRAFICO DA FUNCAO SENO
20 HOME:NOBEEP:HGR2
30 PLOT 0,96 TO 255,96
40 PLOT 10,10 TO 10,182
50 FOR X=10 TO 250 STEP 2
60 A=(X-10)/240*9.42
70 Y=96-INT(SIN(A)*80)
80 IF X=10 THEN PLOT X,Y
90 IF X>10 THEN PLOT TO X,Y
100 NEXT X
110 IF PEEK(285)=0 THEN GOTO 110
120 TEXT:HOME:BEEP:END
```

**Variações.**

- Troque `SIN` por `COS` e compare as curvas; depois some as duas.
- Desenhe também a reta y=x/3 no mesmo gráfico.
- Varie a amplitude: o 80 da linha 70 é a altura máxima da onda.

Arquivo: `45-programas-mc1000a/31-grafico-da-funcao-seno.bas`

## 32. Mandala Geométrica

Doze círculos iguais com centros sobre um anel, mais um círculo central: a sobreposição desenha uma flor geométrica que parece muito mais difícil do que as seis linhas que a geram. As cores giram pelas duas paletas a cada pétala.

**Como usar.** Rode e aperte uma tecla para sair. Recursos da ROM A usados: `GR6`, `CIRCLE`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM MANDALA GEOMETRICA
20 HOME:NOBEEP:GR6
30 FOR I=0 TO 11
40 A=I*3.14159/6
50 X=64+38*COS(A):Y=96+57*SIN(A)
60 C=I-INT(I/4)*4
70 IF I/2=INT(I/2) THEN COLOR=C
80 IF I/2<>INT(I/2) THEN COLOR2=C
90 CIRCLE X,Y,26
100 NEXT I
110 COLOR=1:CIRCLE 64,96,20
120 COLOR2=3:CIRCLE 64,96,10
130 IF PEEK(285)=0 THEN GOTO 130
140 TEXT:HOME:BEEP:END
```

**Variações.**

- Mude o número de pétalas no laço e no divisor do ângulo, juntos.
- Desenhe um segundo anel menor, girado de meia pétala.
- Preencha o centro com círculos de raio decrescente.

Arquivo: `45-programas-mc1000a/32-mandala-geometrica.bas`

## 33. Bandeira Desenhada

Retângulo verde, losango amarelo e círculo azul: a bandeira em versão de estudo, montada com varredura de linhas para preencher as formas. O losango sai da conta da distância ao centro — cada linha horizontal tem largura proporcional à altura.

**Como usar.** Rode e aperte uma tecla para voltar ao texto. Recursos da ROM A usados: `GR6`, `CIRCLE`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM BANDEIRA DESENHADA
20 HOME:NOBEEP:GR6
30 COLOR=0
40 FOR Y=20 TO 171:PLOT 8,Y TO 119,Y:NEXT Y
50 COLOR=1
60 FOR Y=40 TO 151
70 D=ABS(Y-96)
80 W=48-INT(D*48/56)
90 PLOT 64-W,Y TO 64+W,Y
100 NEXT Y
110 COLOR=2
120 FOR R=1 TO 26:CIRCLE 64,96,R:NEXT R
130 COLOR=1
140 PLOT 40,106 TO 64,92 TO 88,100
150 IF PEEK(285)=0 THEN GOTO 150
160 TEXT:HOME:BEEP:END
```

**Variações.**

- Salpique estrelas brancas dentro do círculo com pontos sorteados.
- Desenhe a bandeira do seu estado ou do seu time com as mesmas formas.
- Faça a bandeira ondular, deslocando cada coluna com um seno.

Arquivo: `45-programas-mc1000a/33-bandeira-desenhada.bas`

## 34. Relógio Analógico

Você diz a hora, o programa desenha o mostrador: círculo do aro, marcas das horas e os dois ponteiros calculados com seno e cosseno. É trigonometria aplicada a um objeto que todo mundo conhece — e o desenho confere a conta na hora.

**Como usar.** Digite hora (0 a 23) e minutos (0 a 59). O relógio aparece no `GR6`; tecla volta e pede outra hora. Recursos da ROM A usados: `GR6`, `CIRCLE`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM RELOGIO ANALOGICO
20 HOME:NOBEEP:PRINT "RELOGIO ANALOGICO"
30 INPUT "HORA (0-23) ";H
40 IF H<0 OR H>23 THEN GOTO 30
50 INPUT "MINUTOS (0-59) ";M
60 IF M<0 OR M>59 THEN GOTO 50
70 GR6:COLOR=1:CIRCLE 64,96,60
80 COLOR2=2
90 FOR I=0 TO 11
100 A=I*3.14159/6
110 X=64+54*COS(A):Y=96+81*SIN(A)
120 CIRCLE X,Y,2
130 NEXT I
140 A=(M/60)*6.28318-1.5708
150 COLOR=3:PLOT 64,96 TO 64+48*COS(A),96+72*SIN(A)
160 A=((H+M/60)/12)*6.28318-1.5708
170 COLOR2=3:PLOT 64,96 TO 64+32*COS(A),96+48*SIN(A)
180 IF PEEK(285)=0 THEN GOTO 180
190 TEXT:HOME
200 INPUT "OUTRA HORA (S/N) ";A$
210 IF A$="S" THEN GOTO 20
220 BEEP:END
```

**Variações.**

- Acrescente o ponteiro dos segundos, mais fino e de outra cor.
- Faça o relógio andar: some um minuto a cada espera e redesenhe.
- Desenhe dois relógios lado a lado, com fusos diferentes.

Arquivo: `45-programas-mc1000a/34-relogio-analogico.bas`

## 35. Arco-Íris de Arcos

Círculos grandes com centro abaixo da tela viram arcos: o `CIRCLE` recorta o que sai da borda sem dar erro, e cada raio ganha uma cor, alternando as duas paletas para ter oito faixas com quatro índices. O truque do recorte é o mesmo que desenha colinas e luas nascentes.

**Como usar.** Rode e aperte uma tecla para sair. Recursos da ROM A usados: `GR6`, `CIRCLE`, `COLOR=`, `COLOR2=`, `NOBEEP`/`BEEP`.

```basic
10 REM ARCO-IRIS DE ARCOS
20 HOME:NOBEEP:GR6
30 FOR I=0 TO 7
40 R=120-I*9
50 C=I-INT(I/4)*4
60 IF I/2=INT(I/2) THEN COLOR=C
70 IF I/2<>INT(I/2) THEN COLOR2=C
80 FOR J=0 TO 7
90 CIRCLE 64,210,R-J
100 NEXT J
110 NEXT I
120 COLOR=1:CIRCLE 18,30,10
130 COLOR2=1:CIRCLE 110,24,8
140 IF PEEK(285)=0 THEN GOTO 140
150 TEXT:HOME:BEEP:END
```

**Variações.**

- Ponha nuvens nas pontas do arco com grupos de círculos pequenos.
- Desça o centro para arcos mais abertos, ou suba para um arco fechado.
- Acrescente um segundo arco menor, com as cores invertidas.

Arquivo: `45-programas-mc1000a/35-arco-iris-de-arcos.bas`

## 36. Céu Estrelado no HGR2

Duzentas estrelas sorteadas no preto e verde do `HGR2`, uma lua cheia desenhada com círculos concêntricos e o contorno de uma serra ligando pontos ao acaso. Cada execução tem um céu diferente, porque a semente vem do seu aperto de tecla.

**Como usar.** Aperte uma tecla para semear o sorteio; o céu aparece em seguida e outra tecla encerra. Recursos da ROM A usados: `HGR2`, `CIRCLE`, `NOBEEP`/`BEEP`.

```basic
10 REM CEU ESTRELADO
20 HOME:NOBEEP:PRINT "CEU ESTRELADO"
30 PRINT "APERTE UMA TECLA..."
40 GOSUB 300
50 HGR2
60 FOR I=1 TO 200
70 X=INT(RND(1)*256):Y=INT(RND(1)*140)
80 PLOT X,Y
90 NEXT I
100 FOR R=1 TO 18:CIRCLE 210,40,R:NEXT R
110 Y=165:PLOT 0,Y
120 FOR X=16 TO 255 STEP 16
130 Y=150+INT(RND(1)*30)
140 PLOT TO X,Y
150 NEXT X
160 PLOT TO 255,191:PLOT TO 0,191
170 IF PEEK(285)=0 THEN GOTO 170
180 TEXT:HOME:BEEP:END
300 Z=0
310 Z=Z+1:IF PEEK(285)=0 THEN GOTO 310
320 X=RND(-Z):RETURN
```

**Variações.**

- Faça algumas estrelas piscarem, apagando e redesenhando pontos sorteados.
- Desenhe uma constelação ligando cinco estrelas fixas com linhas.
- Troque a lua cheia por crescente, cobrindo parte dela com um círculo da cor do fundo.

Arquivo: `45-programas-mc1000a/36-ceu-estrelado.bas`

## 37. Piano de Uma Oitava

O teclado vira piano: as teclas A S D F G H J K tocam as notas de uma escala maior no canal 1 do gerador de som, com `TEMPO` preparando o canal e `SOUND` tocando cada nota. A leitura da tecla é por `PEEK(285)` e `PEEK(283)`, sem travar o programa esperando.

**Como usar.** Aperte as teclas indicadas na tela; Q encerra. Segurar a tecla repete a nota, como um órgão. Os códigos de nota sobem de dois em dois, com passo de um nos meios-tons da escala.

```basic
10 REM PIANO DE UMA OITAVA
20 HOME:NOBEEP:PRINT "PIANO DE UMA OITAVA"
30 PRINT "TECLAS: A S D F G H J K"
40 PRINT "Q ENCERRA"
50 TEMPO 100,2,1
60 K$="ASDFGHJK"
70 DIM N(8)
80 FOR I=1 TO 8:READ N(I):NEXT I
90 DATA 80,82,84,85,87,89,91,92
100 IF PEEK(285)=0 THEN GOTO 100
110 C$=CHR$(PEEK(283))
120 IF C$="Q" THEN GOTO 200
130 FOR I=1 TO 8
140 IF C$=MID$(K$,I,1) THEN SOUND N(I),20,1:PRINT MID$(K$,I,1);
150 NEXT I
160 FOR J=1 TO 300:NEXT J
170 GOTO 100
200 BEEP:PRINT:PRINT "FIM DO CONCERTO.":END
```

**Variações.**

- Acrescente as teclas pretas nas fileiras de cima, com os códigos ímpares que faltam.
- Toque a mesma nota oitava acima no canal 2, somando 12 ao código.
- Grave a sequência tocada numa matriz e reproduza no fim.

Arquivo: `45-programas-mc1000a/37-piano-de-uma-oitava.bas`

## 38. Escala e Arpejo

Demonstração dos três canais de som: a escala sobe no canal 1, o arpejo do acorde responde no canal 2 e um baixo marca o tempo no canal 3. `TEMPO` prepara cada canal uma vez; `SOUND` toca nota, duração e canal — e a espera entre notas é um laço vazio ajustado ao compasso.

**Como usar.** Rode e ouça; no fim, responda S para repetir mais rápido, com outro compasso no `TEMPO`.

```basic
10 REM ESCALA E ARPEJO
20 HOME:NOBEEP:PRINT "ESCALA E ARPEJO"
30 TEMPO 100,2,1:TEMPO 100,2,2:TEMPO 100,2,3
40 DIM N(8)
50 FOR I=1 TO 8:READ N(I):NEXT I
60 DATA 80,82,84,85,87,89,91,92
70 PRINT "ESCALA SUBINDO..."
80 FOR I=1 TO 8
90 SOUND N(I),15,1
100 FOR J=1 TO 900:NEXT J
110 NEXT I
120 PRINT "ARPEJO..."
130 FOR I=1 TO 4
140 SOUND N(1)+12,15,2
150 FOR J=1 TO 500:NEXT J
160 SOUND N(3)+12,15,2
170 FOR J=1 TO 500:NEXT J
180 SOUND N(5)+12,15,2
190 FOR J=1 TO 500:NEXT J
200 SOUND N(8)+12,15,2
210 FOR J=1 TO 500:NEXT J
220 NEXT I
230 PRINT "BAIXO..."
240 FOR I=1 TO 4
250 SOUND 56,25,3
260 FOR J=1 TO 1400:NEXT J
270 SOUND 63,25,3
280 FOR J=1 TO 1400:NEXT J
290 NEXT I
300 INPUT "DE NOVO (S/N) ";A$
310 IF A$="S" THEN GOTO 70
320 BEEP:END
```

**Variações.**

- Desça a escala de volta, com o laço em `STEP -1`.
- Junte os canais: baixo marcando enquanto a escala sobe.
- Mude o envelope do `TEMPO` e ouça o timbre mudar.

Arquivo: `45-programas-mc1000a/38-escala-e-arpejo.bas`

## 39. Metrônomo

Para estudar instrumento sem metrônomo de verdade: escolha os batimentos por minuto e o programa marca o compasso com bips, acentuando o primeiro tempo de cada compasso de quatro. A espera entre bips é calibrável, como nos outros programas de contagem do livro.

**Como usar.** Digite os BPM (40 a 200). Qualquer tecla para. Calibre o laço da linha 90 com um relógio: em 60 BPM, cada bip deve cair num segundo exato.

```basic
10 REM METRONOMO
20 HOME:NOBEEP:PRINT "METRONOMO"
30 INPUT "BATIMENTOS POR MINUTO ";B
40 IF B<40 OR B>200 THEN GOTO 30
50 TEMPO 100,2,1
60 W=INT(360000/B)
70 C=0
80 C=C+1
90 IF C=1 THEN SOUND 92,10,1:PRINT "TUM ";
100 IF C>1 THEN SOUND 80,10,1:PRINT "ta ";
110 IF C>=4 THEN C=0:PRINT
120 FOR J=1 TO W
130 IF PEEK(285) THEN GOTO 160
140 NEXT J
150 GOTO 80
160 BEEP:PRINT:PRINT "FIM."
170 INPUT "OUTRO ANDAMENTO (S/N) ";A$
180 IF A$="S" THEN GOTO 20
190 END
```

**Variações.**

- Ofereça compassos de 3 e de 2 tempos, pedindo o número no começo.
- Mostre o número do compasso ao fim de cada linha de tempos.
- Acelere aos poucos, somando 1 BPM a cada oito compassos.

Arquivo: `45-programas-mc1000a/39-metronomo.bas`

## 40. Efeitos Sonoros

Sirene, queda, subida e alarme: quatro efeitos feitos varrendo códigos de nota para cima e para baixo em passos curtos. É a matéria-prima de qualquer jogo ou programa que precise avisar alguma coisa pelo ouvido.

**Como usar.** Escolha o efeito no menu e ouça. Compare os passos: varredura lenta soa como sirene, rápida vira apito de desenho animado.

```basic
10 REM EFEITOS SONOROS
20 HOME:NOBEEP:PRINT "EFEITOS SONOROS"
30 TEMPO 100,1,1
40 PRINT "1 SIRENE  2 QUEDA"
50 PRINT "3 SUBIDA  4 ALARME"
60 PRINT "0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 300
90 IF OP=1 THEN GOTO 120
100 IF OP=2 THEN GOTO 170
110 IF OP=3 THEN GOTO 210
115 IF OP=4 THEN GOTO 250
118 GOTO 20
120 FOR K=1 TO 3
130 FOR N=70 TO 95 STEP 2
140 SOUND N,6,1
150 FOR J=1 TO 120:NEXT J
160 NEXT N
165 FOR N=95 TO 70 STEP -2
166 SOUND N,6,1
167 FOR J=1 TO 120:NEXT J
168 NEXT N
169 NEXT K
170 IF OP=2 THEN FOR N=100 TO 55 STEP -3:SOUND N,6,1:FOR J=1 TO 150:NEXT J:NEXT N
180 GOTO 20
210 FOR N=55 TO 100 STEP 3
220 SOUND N,6,1
230 FOR J=1 TO 150:NEXT J
240 NEXT N
245 GOTO 20
250 FOR K=1 TO 6
260 SOUND 92,12,1
270 FOR J=1 TO 700:NEXT J
280 SOUND 80,12,1
290 FOR J=1 TO 700:NEXT J
295 NEXT K
298 GOTO 20
300 BEEP:END
```

**Variações.**

- Crie o efeito de moeda: duas notas agudas bem curtas em sequência.
- Faça o som de motor com notas graves repetidas e espera decrescente.
- Combine efeito com desenho: a queda com um ponto caindo no `GR6`.

Arquivo: `45-programas-mc1000a/40-efeitos-sonoros.bas`

## 41. Melodia do Farol

Uma melodia curta e original guardada em `DATA`: cada par de números é nota e duração, e o zero marca o fim. Trocar a música é trocar os dados — o tocador continua o mesmo. O baixo acompanha no segundo canal, marcando o início de cada compasso.

**Como usar.** Rode e ouça; responda S para repetir. Para compor a sua, edite os `DATA` da linha 90 em diante: nota de 0 a 255, duração maior é nota mais longa, e nota 0 é pausa.

```basic
10 REM MELODIA DO FAROL
20 HOME:NOBEEP:PRINT "MELODIA DO FAROL"
30 TEMPO 100,2,1:TEMPO 100,2,2
40 RESTORE
50 READ N,D
60 IF N<0 THEN GOTO 140
70 IF N=0 THEN GOTO 110
80 SOUND N,D,1
90 IF D>=20 THEN SOUND N-24,D,2
100 FOR J=1 TO D*60:NEXT J
105 GOTO 50
110 FOR J=1 TO D*60:NEXT J
120 GOTO 50
130 DATA 87,20,89,20,91,20,89,20
135 DATA 87,20,84,20,82,20,80,40
136 DATA 82,20,84,20,87,20,84,20
137 DATA 82,60,0,20,87,20,89,20
138 DATA 91,20,92,20,91,20,89,20
139 DATA 87,60,-1,0
140 INPUT "DE NOVO (S/N) ";A$
150 IF A$="S" THEN GOTO 40
160 BEEP:END
```

**Variações.**

- Escreva uma segunda parte e repita a primeira, como nas canções.
- Some uma terceira voz no canal 3, uma terça acima da melodia.
- Mostre a letra na tela, uma sílaba por nota, com `DATA` de textos.

Arquivo: `45-programas-mc1000a/41-melodia-do-farol.bas`

## 42. IMC e Peso Ideal

O índice de massa corporal divide o peso pelo quadrado da altura e situa o resultado nas faixas usuais. O programa também calcula a faixa de peso correspondente ao índice entre 18,5 e 25 para a sua altura — referência geral, não diagnóstico: saúde se conversa com médico, não com micro de 16 KiB.

**Como usar.** Digite peso em quilos e altura em metros, com ponto decimal: 1.70. O índice e a faixa de referência aparecem em seguida.

```basic
10 REM IMC E PESO IDEAL
20 HOME:NOBEEP:PRINT "IMC E PESO IDEAL"
30 INPUT "PESO (KG) ";P
40 INPUT "ALTURA (M, EX 1.70) ";A
50 IF P<=0 OR A<=0 THEN GOTO 30
60 I=P/(A*A)
70 PRINT "SEU IMC:";INT(I*10+0.5)/10
80 IF I<18.5 THEN PRINT "ABAIXO DA FAIXA USUAL."
90 IF I>=18.5 AND I<25 THEN PRINT "NA FAIXA USUAL."
100 IF I>=25 AND I<30 THEN PRINT "ACIMA DA FAIXA USUAL."
110 IF I>=30 THEN PRINT "BEM ACIMA DA FAIXA USUAL."
120 PRINT "PESO P/ IMC 18.5:";18.5*A*A
130 PRINT "PESO P/ IMC 25  :";25*A*A
140 INPUT "OUTRA PESSOA (S/N) ";A$
150 IF A$="S" THEN GOTO 20
160 BEEP:END
```

**Variações.**

- Guarde os dados da família numa matriz e mostre todos de uma vez.
- Calcule quanto falta ganhar ou perder para entrar na faixa usual.
- Desenhe a posição do índice numa régua de asteriscos.

Arquivo: `45-programas-mc1000a/42-imc-e-peso-ideal.bas`

## 43. Consumo do Carro

Encheu o tanque, rodou, encheu de novo: litros e quilômetros viram quilômetros por litro, custo por quilômetro e a previsão de gasto de uma viagem. A conta que decide se vale a pena ir de carro — e que denuncia motor desregulado quando piora mês a mês.

**Como usar.** Digite os quilômetros rodados entre dois abastecimentos, os litros que couberam e o preço do litro. Depois, se quiser, a distância da viagem para estimar o custo.

```basic
10 REM CONSUMO DO CARRO
20 HOME:NOBEEP:PRINT "CONSUMO DO CARRO"
30 INPUT "KM RODADOS ";K
40 INPUT "LITROS ABASTECIDOS ";L
50 INPUT "PRECO DO LITRO ";P
60 IF K<=0 OR L<=0 THEN GOTO 30
70 C=K/L
80 PRINT "CONSUMO:";C;"KM POR LITRO"
90 PRINT "CUSTO POR KM:";P/C
100 INPUT "DISTANCIA DA VIAGEM (KM) ";D
110 IF D>0 THEN PRINT "LITROS:";D/C;" CUSTO:";D/C*P
120 INPUT "OUTRA CONTA (S/N) ";A$
130 IF A$="S" THEN GOTO 20
140 BEEP:END
```

**Variações.**

- Some pedágios e estacionamento à estimativa da viagem.
- Compare dois carros lado a lado com os mesmos dados de viagem.
- Guarde os abastecimentos do mês e tire o consumo médio.

Arquivo: `45-programas-mc1000a/43-consumo-do-carro.bas`

## 44. Divisão de Conta

A conta do restaurante sem discussão: total, gorjeta em porcentagem e número de pessoas viram o valor de cada um, arredondado para cima no centavo para não faltar. Quem pagou a mais por um prato especial entra como ajuste individual, se quiser.

**Como usar.** Digite o total da conta, a gorjeta em porcentagem (10 é o usual) e quantas pessoas dividem. O programa mostra o total com gorjeta e a parte de cada um.

```basic
10 REM DIVISAO DE CONTA
20 HOME:NOBEEP:PRINT "DIVISAO DE CONTA"
30 INPUT "TOTAL DA CONTA ";T
40 INPUT "GORJETA (%) ";G
50 INPUT "QUANTAS PESSOAS ";P
60 IF T<0 OR P<1 THEN GOTO 30
70 TT=T*(1+G/100)
80 C=TT/P
90 C=INT(C*100+0.99)/100
100 PRINT "TOTAL COM GORJETA:";INT(TT*100+0.5)/100
110 PRINT "CADA UM PAGA:";C
120 PRINT "SOMA DAS PARTES:";C*P
130 INPUT "OUTRA CONTA (S/N) ";A$
140 IF A$="S" THEN GOTO 20
150 BEEP:END
```

**Variações.**

- Divida proporcionalmente: cada um diz quanto consumiu e paga sua parte da gorjeta.
- Separe quem bebeu de quem não bebeu, com dois subtotais.
- Acrescente o couvert artístico por pessoa antes da gorjeta.

Arquivo: `45-programas-mc1000a/44-divisao-de-conta.bas`

## 45. Meta de Poupança

Quanto guardar por mês para juntar um valor numa data certa, contando o rendimento mensal do dinheiro guardado? O programa testa o aporte pela fórmula da série de pagamentos e mostra a evolução ano a ano — a meta deixa de ser desejo e vira número mensal.

**Como usar.** Digite a meta, em quantos meses quer alcançá-la e o rendimento mensal estimado em porcentagem (pode ser 0). Sai o aporte mensal necessário e o saldo a cada 12 meses.

```basic
10 REM META DE POUPANCA
20 HOME:NOBEEP:PRINT "META DE POUPANCA"
30 INPUT "META (VALOR) ";M
40 INPUT "EM QUANTOS MESES ";N
50 INPUT "RENDIMENTO AO MES (%) ";T
60 IF M<=0 OR N<1 THEN GOTO 30
70 R=T/100
80 IF R=0 THEN A=M/N:GOTO 100
90 A=M*R/((1+R)^N-1)
100 PRINT "GUARDE POR MES:";INT(A*100+0.5)/100
110 S=0
120 FOR I=1 TO N
130 S=S*(1+R)+A
140 IF I/12=INT(I/12) THEN PRINT "MES";I;"SALDO";INT(S*100+0.5)/100
150 NEXT I
160 PRINT "SALDO FINAL:";INT(S*100+0.5)/100
170 INPUT "OUTRA META (S/N) ";A$
180 IF A$="S" THEN GOTO 20
190 BEEP:END
```

**Variações.**

- Parta de um valor já guardado, somando o rendimento dele à conta.
- Mostre o que acontece guardando 10% a mais por mês: em quantos meses chega.
- Desenhe a curva do saldo no `GR6`, mês a mês.

Arquivo: `45-programas-mc1000a/45-meta-de-poupanca.bas`

## Apêndice — comandos e truques usados nos programas

| Recurso | Onde aparece | Para quê |
|---|---|---|
| `GR6`, `COLOR=`, `COLOR2=` | espiral, paisagem, barras, mandala, bandeira, relógio, arco-íris | gráfico colorido de 128×192 em duas paletas |
| `CIRCLE X,Y,R` | espiral, paisagem, mandala, bandeira, relógio, arco-íris, céu | círculos de raio 0 a 127, recortados nas bordas |
| `HGR2` | seno e céu estrelado | alta resolução de 256×192 em preto e verde |
| `PLOT ... TO` | paisagem, seno, relógio, céu | linhas ligando pontos em sequência |
| `BEEP` e `NOBEEP` | todos | bip de tecla desligado durante o programa |
| `PEEK(285)` e `PEEK(283)` | cronômetro, letreiro, piano, gráficos | ler a tecla sem travar o programa |
| `RND` com semente negativa | sorteador, senhas, versos, céu | sortear diferente a cada execução |
| `SOUND` e `TEMPO` | piano, escala, metrônomo, efeitos, melodia | os três canais de som da máquina |
| `READ` e `DATA` | calendário, versos, piano, melodia | guardar tabelas e notas dentro do programa |
| `LEFT$`, `MID$`, `RIGHT$`, `LEN`, `ASC`, `CHR$` | contador, inversor, cifra, formatador, busca | montar e desmontar textos |
| `ON ... GOTO` e `ON ... GOSUB` | conversores e menus | escolher o caminho pelo número da opção |
| `TAB`, `SPC`, `VTAB` | juros, letreiro, cartão | alinhar colunas e posicionar na tela |
| `PR#2` e `PR#0` | cartão de visita | mandar a saída também para a impressora |
| `INVERSE` e `NORMAL` | cartão de visita | título em vídeo invertido |

Três ideias para continuar depois do quadragésimo quinto programa: junte dois programas num só, com um menu que chama cada um como sub-rotina; troque as listas de `DATA` pelos seus dados — seus versos, sua melodia, seus nomes; e pegue um desenho do `GR6` e regule os números até ele ficar do seu jeito, anotando o que funcionou. Programa de BASIC bom é o que o dono consegue abrir, entender e mudar — estes quarenta e cinco foram escritos para isso.

## Nota de conferência

Cada listagem desta obra foi conferida por tokenização: o texto de cada programa foi convertido para a forma tokenizada do BASIC da ROM A e convertido de volta, e as duas formas tokenizadas conferem byte a byte. Também foram verificados os alvos de todos os desvios, o equilíbrio dos laços `FOR`/`NEXT` e a ausência de recursos que dependam de bloco carregado de fita: cada programa roda só com a ROM A e a própria listagem.
