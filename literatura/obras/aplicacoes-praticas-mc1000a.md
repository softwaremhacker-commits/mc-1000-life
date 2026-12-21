# Aplicações Práticas para o MC-1000A

Preparado por Marcelo Coelho Silva

## Apresentação

Doze aplicações sérias em BASIC para o CCE MC-1000 com a ROM A (MC-1000A): gastos do mês, fluxo de caixa do ano, agenda, despensa, bloco de notas, financiamento, poupança, registro de peso, biblioteca, manutenção do carro, escala de receita e orçamento de obra. Nada de brinquedo disfarçado — são as contas e os controles da casa, do tamanho que cabem nos 16 KiB da máquina sem expansão e na paciência de quem digita.

Cada aplicação é um programa completo, com menu, cadastro em matrizes e relatório no fim. Os dados vivem na memória enquanto a máquina estiver ligada, como convém a um micro desta época: o fechamento se imprime com `PR#2`, se anota no caderno ou se guarda em fita junto do programa para a próxima sessão. As listagens são curtas de propósito, para caberem na cabeça de quem vai adaptá-las — trocar categorias, ampliar limites, somar um campo.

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

## Antes de começar: dados, memória e impressão

Três fatos governam todas as aplicações deste livro, e entendê-los evita a maioria das frustrações.

O primeiro é a memória. O MC-1000 sem expansão tem 16 KiB, dos quais o BASIC anuncia 14618 bytes livres ao ligar. Um programa destes ocupa de 500 a 1500 bytes; o resto é espaço para os dados. Por isso os cadastros têm limites declarados — 60 lançamentos, 30 compromissos, 25 itens de despensa — dimensionados para caber com folga. O comando `CLEAR` no começo de vários programas reserva espaço para os textos guardados nas matrizes: sem ele, cadastrar muitos nomes longos estoura o espaço de strings padrão e o programa para com erro no meio do lançamento. Se você ampliar um limite, amplie o `CLEAR` junto.

O segundo fato é que os dados não sobrevivem ao desligamento. Não há disco nesta máquina: o que se guarda, guarda-se em fita ou em papel. O fluxo de trabalho honesto é o das aplicações da época — lançar durante a sessão, imprimir ou anotar o fechamento, e relançar os saldos na sessão seguinte. Vários programas têm opção de imprimir com `PR#2`, que manda a saída para a tela e para a impressora ao mesmo tempo; `PR#0` volta a ser só tela. Sem impressora, o mesmo relatório se copia à mão em dois minutos, porque foi desenhado para caber numa tela de 32 colunas.

O terceiro é o formato dos números. Valores com centavos se digitam com ponto — `250.50` — porque a vírgula separa dados no `INPUT`. Na saída, os programas de contas usam uma sub-rotina de formatação, sempre nas linhas a partir de 900, que imprime o dinheiro com vírgula e duas casas, do jeito que se lê num caderno brasileiro. Ela recebe o valor na variável `V` e imprime sem quebrar a linha, para caber no meio de tabelas. Copie essa sub-rotina para os seus programas: é a peça que mais se reaproveita neste livro.

Por fim, um conselho de uso: rode cada aplicação uma primeira vez com dados inventados e pequenos, conferindo cada total de cabeça. Só depois lance os dados de verdade. Programa conferido com exemplo conhecido é programa em que se confia com o mês inteiro dentro.

## As doze aplicações

| Nº | Programa | Gênero | Arquivo |
|---:|---|---|---|
| 1 | Controle de Gastos do Mês | finanças pessoais | `01-controle-de-gastos-do-mes.bas` |
| 2 | Fluxo de Caixa do Ano | finanças pessoais | `02-fluxo-de-caixa-do-ano.bas` |
| 3 | Agenda de Compromissos | organização | `03-agenda-de-compromissos.bas` |
| 4 | Despensa e Lista de Compras | casa | `04-despensa-e-lista-de-compras.bas` |
| 5 | Bloco de Notas | organização e texto | `05-bloco-de-notas.bas` |
| 6 | Financiamento pela Tabela Price | finanças pessoais | `06-financiamento-tabela-price.bas` |
| 7 | Planejamento de Poupança | finanças pessoais | `07-planejamento-de-poupanca.bas` |
| 8 | Registro de Peso e Medidas | saúde e organização | `08-registro-de-peso.bas` |
| 9 | Biblioteca Pessoal | organização | `09-biblioteca-pessoal.bas` |
| 10 | Manutenção do Carro | casa e organização | `10-manutencao-do-carro.bas` |
| 11 | Escala de Receita | cozinha | `11-escala-de-receita.bas` |
| 12 | Orçamento de Obra | casa e cálculos | `12-orcamento-de-obra.bas` |

## 1. Controle de Gastos do Mês

Para onde foi o dinheiro? Lance cada gasto com a sua categoria — mercado, transporte, moradia, lazer, saúde e outras — e o programa soma por categoria, mostra o peso de cada uma no total e aponta a maior. É o retrato que falta quando o mês termina e a conta não fecha.

**Como usar.** Menu: 1 lança um gasto (categoria de 1 a 6 e valor), 2 mostra o resumo por categoria com porcentagens, 3 lista todos os lançamentos, 0 sai. Até 60 lançamentos por sessão; os dados vivem na memória, então feche o mês imprimindo o resumo ou anotando os totais.

**Por dentro do programa.** Cada lançamento guarda só dois números — a categoria e o valor — em matrizes paralelas, e o resumo soma varrendo a lista uma única vez. A porcentagem de cada categoria sai da divisão pelo total, com proteção contra total zero. Repare que o resumo zera os acumuladores antes de somar: sem isso, pedir o resumo duas vezes dobraria os valores.

```basic
10 REM CONTROLE DE GASTOS DO MES
20 CLEAR 1200:HOME:NOBEEP
30 DIM CT$(6),VL(60),CA(60),S(6)
40 FOR I=1 TO 6:READ CT$(I):NEXT I
50 DATA "MERCADO","TRANSPORTE","MORADIA"
60 DATA "LAZER","SAUDE","OUTROS"
70 Q=0
80 PRINT "GASTOS DO MES"
90 PRINT "1 LANCAR  2 RESUMO"
100 PRINT "3 LISTAR  0 SAIR"
110 INPUT "ESCOLHA ";OP
120 IF OP=0 THEN GOTO 400
130 IF OP=1 THEN GOTO 170
140 IF OP=2 THEN GOTO 240
150 IF OP=3 THEN GOTO 340
160 GOTO 80
170 IF Q>=60 THEN PRINT "LIMITE DE LANCAMENTOS.":GOTO 80
180 FOR I=1 TO 6:PRINT I;CT$(I):NEXT I
190 INPUT "CATEGORIA ";C
200 IF C<1 OR C>6 THEN GOTO 190
210 INPUT "VALOR ";V
220 Q=Q+1:CA(Q)=C:VL(Q)=V
230 PRINT "LANCADO.":GOTO 80
240 FOR I=1 TO 6:S(I)=0:NEXT I:T=0
250 FOR I=1 TO Q
260 S(CA(I))=S(CA(I))+VL(I):T=T+VL(I)
270 NEXT I
280 PRINT "RESUMO POR CATEGORIA"
290 FOR I=1 TO 6
300 PRINT CT$(I);TAB(14);
310 V=S(I):GOSUB 900
320 IF T>0 THEN PRINT "  ";INT(S(I)/T*100+0.5);"%"
330 IF T=0 THEN PRINT
335 NEXT I
337 PRINT "TOTAL";TAB(14);
338 V=T:GOSUB 900:PRINT
339 GOTO 80
340 FOR I=1 TO Q
350 PRINT I;CT$(CA(I));TAB(16);
360 V=VL(I):GOSUB 900:PRINT
370 NEXT I
380 IF Q=0 THEN PRINT "NENHUM LANCAMENTO."
390 GOTO 80
400 BEEP:PRINT "ATE LOGO!":END
900 ZZ=INT(ABS(V)*100+0.5)
910 ZC=ZZ-INT(ZZ/100)*100
920 A$=STR$(INT(ZZ/100)):A$=RIGHT$(A$,LEN(A$)-1)
930 B$=STR$(ZC):B$=RIGHT$(B$,LEN(B$)-1)
940 IF ZC<10 THEN B$="0"+B$
950 IF V<0 THEN PRINT "-";
960 PRINT A$;",";B$;
970 RETURN
```

**Variações.**

- Acrescente o dia do gasto e liste só a segunda quinzena.
- Defina um teto por categoria e avise quando um lançamento passar dele.
- Compare com o mês anterior guardando os totais em `DATA`.

Arquivo: `aplicacoes-praticas-mc1000a/01-controle-de-gastos-do-mes.bas`

## 2. Fluxo de Caixa do Ano

Doze meses de entradas e saídas, com o saldo acumulado mês a mês: é assim que se enxerga o mês do aperto antes de ele chegar. O programa pede os valores previstos, monta a tabela e desenha o saldo em barras de texto, para o ano inteiro caber num olhar.

**Como usar.** Informe o saldo inicial e, para cada mês, quanto entra e quanto sai (valores previstos servem). A tabela mostra entrada, saída e saldo acumulado; a barra ao lado cresce com o saldo. Saldo negativo aparece com sinal e sem barra — o aviso que importa.

**Por dentro do programa.** O saldo acumulado é calculado já no lançamento, mês a mês, e guardado numa terceira matriz; a tabela só imprime o que foi calculado. A barra de texto usa `SPC` proporcional ao maior saldo do ano, para a escala se ajustar sozinha aos valores da sua casa.

```basic
10 REM FLUXO DE CAIXA DO ANO
20 CLEAR 800:HOME:NOBEEP
30 DIM M$(12),EN(12),SA(12),SD(12)
40 FOR I=1 TO 12:READ M$(I):NEXT I
50 DATA "JAN","FEV","MAR","ABR","MAI","JUN"
60 DATA "JUL","AGO","SET","OUT","NOV","DEZ"
70 PRINT "FLUXO DE CAIXA DO ANO"
80 INPUT "SALDO INICIAL ";S
90 FOR I=1 TO 12
100 PRINT M$(I);": ENTRADA";:INPUT " ";EN(I)
110 PRINT M$(I);": SAIDA  ";:INPUT " ";SA(I)
120 S=S+EN(I)-SA(I):SD(I)=S
130 NEXT I
140 MA=SD(1)
150 FOR I=2 TO 12
160 IF SD(I)>MA THEN MA=SD(I)
170 NEXT I
180 HOME:PRINT "MES  ENTRA   SAI    SALDO"
190 FOR I=1 TO 12
200 PRINT M$(I);TAB(5);EN(I);TAB(13);SA(I);TAB(21);SD(I)
210 IF SD(I)>0 AND MA>0 THEN PRINT SPC(INT(SD(I)/MA*30));"*"
220 NEXT I
230 INPUT "IMPRIMIR (S/N) ";A$
240 IF A$<>"S" THEN GOTO 300
250 PR#2:GOTO 180
300 PR#0:BEEP:END
```

**Variações.**

- Marque com `INVERSE` os meses de saldo negativo na tabela.
- Some uma coluna de variação do mês, entrada menos saída.
- Desenhe o saldo no `GR6` com o gráfico de barras do outro volume.

Arquivo: `aplicacoes-praticas-mc1000a/02-fluxo-de-caixa-do-ano.bas`

## 3. Agenda de Compromissos

Dia, hora e assunto: a agenda guarda até 30 compromissos e lista em ordem de dia e hora, ordenando ao mostrar — você lança na ordem em que lembra, o programa arruma. Serve para a semana ou para o mês, conforme o seu ritmo.

**Como usar.** Menu: 1 inclui (dia do mês, hora de 0 a 23 e assunto curto), 2 lista ordenado, 0 sai. Assunto sem acento e em maiúsculas, como a tela pede.

**Por dentro do programa.** A ordenação compara dia e hora de uma vez só, combinando os dois num número — dia vezes 100 mais hora — e troca os três campos juntos quando encontra um par fora de ordem. É a ordenação por trocas de pares, lenta para listas grandes e perfeita para trinta compromissos.

```basic
10 REM AGENDA DE COMPROMISSOS
20 CLEAR 1500:HOME:NOBEEP
30 DIM DI(30),HO(30),AS$(30):Q=0
40 PRINT "AGENDA DE COMPROMISSOS"
50 PRINT "1 INCLUIR  2 LISTAR  0 SAIR"
60 INPUT "ESCOLHA ";OP
70 IF OP=0 THEN GOTO 300
80 IF OP=1 THEN GOTO 110
90 IF OP=2 THEN GOTO 180
100 GOTO 40
110 IF Q>=30 THEN PRINT "AGENDA CHEIA.":GOTO 40
120 Q=Q+1
130 INPUT "DIA DO MES ";DI(Q)
140 INPUT "HORA (0-23) ";HO(Q)
150 INPUT "ASSUNTO ";AS$(Q)
160 PRINT "GUARDADO."
170 GOTO 40
180 FOR I=1 TO Q-1
190 FOR J=I+1 TO Q
200 IF DI(J)*100+HO(J)>=DI(I)*100+HO(I) THEN GOTO 240
210 T=DI(I):DI(I)=DI(J):DI(J)=T
220 T=HO(I):HO(I)=HO(J):HO(J)=T
230 T$=AS$(I):AS$(I)=AS$(J):AS$(J)=T$
240 NEXT J
250 NEXT I
260 HOME:PRINT "DIA HORA  ASSUNTO"
270 FOR I=1 TO Q
280 PRINT DI(I);TAB(5);HO(I);TAB(11);AS$(I)
290 NEXT I
295 IF Q=0 THEN PRINT "NENHUM COMPROMISSO."
296 GOTO 40
300 BEEP:END
```

**Variações.**

- Acrescente minutos e ordene por dia, hora e minuto juntos.
- Filtre a lista por um dia só, para ver a pauta de amanhã.
- Avise conflitos: dois compromissos no mesmo dia e hora.

Arquivo: `aplicacoes-praticas-mc1000a/03-agenda-de-compromissos.bas`

## 4. Despensa e Lista de Compras

O estoque da despensa com quantidade atual e quantidade mínima: quando um item cai abaixo do mínimo, ele entra sozinho na lista de compras, com quanto falta para repor. Acabou o arroz descoberto na hora do almoço.

**Como usar.** Menu: 1 cadastra item (nome, quantidade que tem, mínimo desejado), 2 mostra a despensa, 3 gera a lista de compras do que está abaixo do mínimo, 4 registra consumo ou compra ajustando a quantidade, 0 sai.

**Por dentro do programa.** A lista de compras não é digitada: ela é derivada, comparando quantidade e mínimo de cada item e calculando quanto falta. Esse é o padrão mais útil do livro — relatório que nasce da comparação de dois campos do cadastro, sem lançamento extra.

```basic
10 REM DESPENSA
20 CLEAR 1500:HOME:NOBEEP
30 DIM N$(25),QT(25),MI(25):Q=0
40 PRINT "DESPENSA"
50 PRINT "1 CADASTRAR 2 MOSTRAR"
60 PRINT "3 LISTA     4 AJUSTAR"
70 PRINT "0 SAIR"
80 INPUT "ESCOLHA ";OP
90 IF OP=0 THEN GOTO 400
100 IF OP=1 THEN GOTO 150
110 IF OP=2 THEN GOTO 220
120 IF OP=3 THEN GOTO 280
130 IF OP=4 THEN GOTO 340
140 GOTO 40
150 IF Q>=25 THEN PRINT "DESPENSA CHEIA.":GOTO 40
160 Q=Q+1
170 INPUT "ITEM ";N$(Q)
180 INPUT "QUANTIDADE QUE TEM ";QT(Q)
190 INPUT "MINIMO DESEJADO ";MI(Q)
200 PRINT "CADASTRADO."
210 GOTO 40
220 FOR I=1 TO Q
230 PRINT I;N$(I);TAB(18);QT(I);"/";MI(I)
240 NEXT I
250 IF Q=0 THEN PRINT "VAZIA."
260 GOTO 40
280 PRINT "LISTA DE COMPRAS"
290 F=0
300 FOR I=1 TO Q
310 IF QT(I)<MI(I) THEN PRINT N$(I);" - COMPRAR";MI(I)-QT(I):F=1
320 NEXT I
330 IF F=0 THEN PRINT "NADA FALTANDO."
335 GOTO 40
340 INPUT "NUMERO DO ITEM ";I
350 IF I<1 OR I>Q THEN GOTO 40
360 PRINT N$(I);" TEM";QT(I)
370 INPUT "NOVA QUANTIDADE ";QT(I)
380 GOTO 40
400 BEEP:END
```

**Variações.**

- Some o preço estimado de cada item e totalize a lista de compras.
- Imprima a lista com `PR#2` para levar ao mercado.
- Ordene a despensa por nome para achar o item depressa.

Arquivo: `aplicacoes-praticas-mc1000a/04-despensa-e-lista-de-compras.bas`

## 5. Bloco de Notas

Vinte linhas de notas na memória: escrever, reler, corrigir uma linha e apagar tudo. Não substitui o caderno — a nota some quando desliga — mas serve para montar um recado, uma lista ou um rascunho e imprimir no fim com `PR#2`.

**Como usar.** Menu: 1 escreve na próxima linha livre, 2 mostra as notas numeradas, 3 corrige uma linha pelo número, 4 imprime, 0 sai. Cada linha aceita até 60 caracteres digitados.

**Por dentro do programa.** As notas são uma matriz de textos e um contador de linhas usadas. Corrigir é substituir o elemento da matriz; imprimir é varrer a matriz com a saída dirigida à impressora. Todo editor de textos, por maior que seja, começa assim: linhas numeradas numa lista.

```basic
10 REM BLOCO DE NOTAS
20 CLEAR 2000:HOME:NOBEEP
30 DIM L$(20):Q=0
40 PRINT "BLOCO DE NOTAS"
50 PRINT "1 ESCREVER 2 MOSTRAR"
60 PRINT "3 CORRIGIR 4 IMPRIMIR"
70 PRINT "0 SAIR"
80 INPUT "ESCOLHA ";OP
90 IF OP=0 THEN GOTO 340
100 IF OP=1 THEN GOTO 150
110 IF OP=2 THEN GOTO 200
120 IF OP=3 THEN GOTO 240
130 IF OP=4 THEN GOTO 300
140 GOTO 40
150 IF Q>=20 THEN PRINT "BLOCO CHEIO.":GOTO 40
160 Q=Q+1
170 PRINT "LINHA";Q;:INPUT " ";L$(Q)
180 GOTO 40
200 FOR I=1 TO Q
210 PRINT I;L$(I)
220 NEXT I
230 IF Q=0 THEN PRINT "SEM NOTAS."
235 GOTO 40
240 INPUT "CORRIGIR LINHA ";I
250 IF I<1 OR I>Q THEN GOTO 40
260 PRINT "ATUAL: ";L$(I)
270 INPUT "NOVA: ";L$(I)
280 GOTO 40
300 PR#2
310 FOR I=1 TO Q:PRINT L$(I):NEXT I
320 PR#0
330 GOTO 40
340 BEEP:END
```

**Variações.**

- Acrescente apagar uma linha, deslocando as seguintes para cima.
- Procure uma palavra nas notas e mostre as linhas que a contêm.
- Numere as linhas impressas como ata ou lista de presença.

Arquivo: `aplicacoes-praticas-mc1000a/05-bloco-de-notas.bas`

## 6. Financiamento pela Tabela Price

Parcelas iguais, juros sobre o saldo devedor: a tabela Price é o coração de quase todo financiamento. O programa calcula a parcela a partir do valor, da taxa mensal e do prazo, e mostra a evolução do saldo ano a ano — quanto já foi pago de verdade e quanto foi só juro.

**Como usar.** Digite o valor financiado, a taxa ao mês em porcentagem e o número de parcelas. Sai a parcela mensal e, a cada 12 meses, o saldo devedor restante.

**Por dentro do programa.** A parcela sai da fórmula da série uniforme — valor vezes taxa, dividido por um menos o fator de desconto elevado ao prazo — e a tabela confere a fórmula mês a mês, separando juro e amortização dentro de cada parcela. Se o saldo final não zerar, a conta está errada; aqui ele zera.

```basic
10 REM FINANCIAMENTO PRICE
20 HOME:NOBEEP:PRINT "FINANCIAMENTO - PRICE"
30 INPUT "VALOR FINANCIADO ";V
40 INPUT "TAXA AO MES (%) ";T
50 INPUT "NUMERO DE PARCELAS ";N
60 IF V<=0 OR N<1 THEN GOTO 30
70 R=T/100
80 IF R=0 THEN P=V/N:GOTO 110
90 P=V*R/(1-(1+R)^(-N))
110 PRINT "PARCELA MENSAL:";
120 GOSUB 900:PRINT
130 S=V:TJ=0
140 FOR I=1 TO N
150 J=S*R:TJ=TJ+J
160 S=S+J-P
165 IF ABS(S)<0.005 THEN S=0
170 IF I/12=INT(I/12) THEN PRINT "MES";I;"SALDO";INT(S*100+0.5)/100
180 NEXT I
190 PRINT "TOTAL PAGO:";INT(P*N*100+0.5)/100
200 PRINT "TOTAL DE JUROS:";INT(TJ*100+0.5)/100
210 INPUT "OUTRA SIMULACAO (S/N) ";A$
220 IF A$="S" THEN GOTO 20
230 BEEP:END
900 ZZ=INT(ABS(P)*100+0.5)
910 ZC=ZZ-INT(ZZ/100)*100
920 A$=STR$(INT(ZZ/100)):A$=RIGHT$(A$,LEN(A$)-1)
930 B$=STR$(ZC):B$=RIGHT$(B$,LEN(B$)-1)
940 IF ZC<10 THEN B$="0"+B$
950 IF P<0 THEN PRINT "-";
960 PRINT A$;",";B$;
970 RETURN
```

**Variações.**

- Simule amortização extra anual e veja quantas parcelas ela corta.
- Compare duas taxas lado a lado para o mesmo valor e prazo.
- Mostre a tabela mês a mês dos primeiros 24 meses.

Arquivo: `aplicacoes-praticas-mc1000a/06-financiamento-tabela-price.bas`

## 7. Planejamento de Poupança

Guardar um valor todo mês, com rendimento, até bater a meta: o programa projeta o saldo mês a mês, diz em que mês a meta é alcançada e quanto do total veio de rendimento e quanto saiu do bolso. Planejamento com número, não com esperança.

**Como usar.** Digite a meta, o aporte mensal, o rendimento mensal estimado em porcentagem e o saldo que já tem guardado. A projeção corre até 360 meses; o resumo sai no fim.

**Por dentro do programa.** Não há fórmula fechada no laço principal: o programa simula mês a mês, somando rendimento e aporte, até cruzar a meta. Simular é mais lento que calcular, mas mostra o caminho inteiro e aceita qualquer regra nova — aporte que cresce, mês sem guardar — sem mudar a estrutura.

```basic
10 REM PLANEJAMENTO DE POUPANCA
20 HOME:NOBEEP:PRINT "PLANEJAMENTO DE POUPANCA"
30 INPUT "META ";M
40 INPUT "APORTE MENSAL ";A
50 INPUT "RENDIMENTO AO MES (%) ";T
60 INPUT "JA GUARDADO ";S
70 IF M<=0 OR A<=0 THEN GOTO 30
80 R=T/100:I=0
90 IF S>=M THEN GOTO 140
100 I=I+1
110 S=S*(1+R)+A
120 IF I/12=INT(I/12) THEN PRINT "ANO";I/12;"SALDO";INT(S*100+0.5)/100
130 IF I<360 THEN GOTO 90
140 PRINT "META ATINGIDA NO MES";I
150 PRINT "SALDO:";INT(S*100+0.5)/100
160 PRINT "SAIU DO BOLSO:";A*I
170 PRINT "VEIO DE RENDIMENTO:";INT((S-A*I)*100+0.5)/100
180 INPUT "OUTRO PLANO (S/N) ";A$
190 IF A$="S" THEN GOTO 20
200 BEEP:END
```

**Variações.**

- Corrija a meta pela inflação estimada e veja o aporte subir.
- Teste três aportes e compare os meses até a meta.
- Desenhe a curva do saldo no `GR6` ano a ano.

Arquivo: `aplicacoes-praticas-mc1000a/07-planejamento-de-poupanca.bas`

## 8. Registro de Peso e Medidas

Pesagens registradas com o dia do mês, variação desde a primeira, média do período e a tendência em barras de texto. Acompanhar a tendência vale mais que brigar com cada pesagem isolada — o programa mostra as duas coisas.

**Como usar.** Menu: 1 registra (dia e peso), 2 mostra o histórico com variação e média, 0 sai. Até 31 registros, um por dia do mês.

**Por dentro do programa.** A barra de cada pesagem é proporcional à distância até o menor peso do período, o que amplia as variações pequenas e as torna visíveis. Média e variação total fecham o relatório: tendência se lê no conjunto, não numa pesagem só.

```basic
10 REM REGISTRO DE PESO
20 CLEAR 600:HOME:NOBEEP
30 DIM DI(31),PE(31):Q=0
40 PRINT "REGISTRO DE PESO"
50 PRINT "1 REGISTRAR 2 HISTORICO"
60 PRINT "0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 300
90 IF OP=1 THEN GOTO 120
100 IF OP=2 THEN GOTO 180
110 GOTO 40
120 IF Q>=31 THEN PRINT "MES COMPLETO.":GOTO 40
130 Q=Q+1
140 INPUT "DIA DO MES ";DI(Q)
150 INPUT "PESO (KG) ";PE(Q)
160 GOTO 40
180 IF Q=0 THEN PRINT "SEM REGISTROS.":GOTO 40
190 S=0:MA=PE(1):ME=PE(1)
200 FOR I=1 TO Q
210 S=S+PE(I)
220 IF PE(I)>MA THEN MA=PE(I)
230 IF PE(I)<ME THEN ME=PE(I)
240 NEXT I
250 FOR I=1 TO Q
260 PRINT "DIA";DI(I);TAB(9);PE(I);TAB(16);
270 PRINT SPC(INT((PE(I)-ME)*4));"*"
280 NEXT I
290 PRINT "MEDIA:";S/Q;" VARIACAO:";PE(Q)-PE(1)
295 GOTO 40
300 BEEP:END
```

**Variações.**

- Acrescente a cintura em centímetros ao lado do peso.
- Calcule a média da última semana e compare com a anterior.
- Desenhe a curva no `HGR2` ligando os pontos das pesagens.

Arquivo: `aplicacoes-praticas-mc1000a/08-registro-de-peso.bas`

## 9. Biblioteca Pessoal

Os livros da estante cadastrados com autor e número de páginas, busca por trecho do título e a soma de páginas da coleção. Para quem empresta livro e depois não lembra para quem — o campo de empréstimo é a variação que todo mundo pede.

**Como usar.** Menu: 1 cadastra (título, autor, páginas), 2 lista a estante, 3 procura por trecho do título, 0 sai. Até 30 livros por sessão.

**Por dentro do programa.** A busca varre cada título posição a posição, comparando o trecho procurado com `MID$` — é assim que se acha um livro lembrando só de uma palavra do título. O mesmo varrimento serve para qualquer cadastro de textos deste livro.

```basic
10 REM BIBLIOTECA PESSOAL
20 CLEAR 2000:HOME:NOBEEP
30 DIM T$(30),AU$(30),PG(30):Q=0
40 PRINT "BIBLIOTECA PESSOAL"
50 PRINT "1 CADASTRAR 2 LISTAR"
60 PRINT "3 PROCURAR  0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 360
90 IF OP=1 THEN GOTO 130
100 IF OP=2 THEN GOTO 200
110 IF OP=3 THEN GOTO 260
120 GOTO 40
130 IF Q>=30 THEN PRINT "ESTANTE CHEIA.":GOTO 40
140 Q=Q+1
150 INPUT "TITULO ";T$(Q)
160 INPUT "AUTOR ";AU$(Q)
170 INPUT "PAGINAS ";PG(Q)
180 PRINT "CADASTRADO."
190 GOTO 40
200 S=0
210 FOR I=1 TO Q
220 PRINT I;T$(I)
230 PRINT "   ";AU$(I);" -";PG(I);"PAG"
240 S=S+PG(I)
250 NEXT I
255 PRINT Q;"LIVROS,";S;"PAGINAS."
256 GOTO 40
260 INPUT "PROCURAR POR ";B$
270 F=0
280 FOR I=1 TO Q
290 IF LEN(B$)>LEN(T$(I)) THEN GOTO 330
300 FOR J=1 TO LEN(T$(I))-LEN(B$)+1
310 IF MID$(T$(I),J,LEN(B$))=B$ THEN PRINT T$(I);" - ";AU$(I):F=1
320 NEXT J
330 NEXT I
340 IF F=0 THEN PRINT "NAO ACHEI."
350 GOTO 40
360 BEEP:END
```

**Variações.**

- Acrescente o campo emprestado para quem, e liste só os emprestados.
- Ordene a estante por autor antes de listar.
- Registre a página atual e mostre o progresso de leitura em porcentagem.

Arquivo: `aplicacoes-praticas-mc1000a/09-biblioteca-pessoal.bas`

## 10. Manutenção do Carro

Óleo, filtro, correia, pneus: cada serviço com o quilômetro em que foi feito e de quantos em quantos quilômetros se repete. Informando a quilometragem atual, o programa diz o que está vencido, o que vence logo e quanto falta para cada um.

**Como usar.** Menu: 1 cadastra serviço (nome, km da última troca, intervalo em km), 2 confere com a quilometragem atual, 0 sai.

**Por dentro do programa.** Cada serviço guarda a última troca e o intervalo; a conferência subtrai a quilometragem atual da próxima troca prevista e classifica o resultado em vencido, vencendo ou folgado. Três faixas, três mensagens: o relatório já vem com a decisão tomada.

```basic
10 REM MANUTENCAO DO CARRO
20 CLEAR 1200:HOME:NOBEEP
30 DIM S$(15),UL(15),IN(15):Q=0
40 PRINT "MANUTENCAO DO CARRO"
50 PRINT "1 CADASTRAR SERVICO"
60 PRINT "2 CONFERIR  0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 320
90 IF OP=1 THEN GOTO 120
100 IF OP=2 THEN GOTO 200
110 GOTO 40
120 IF Q>=15 THEN PRINT "LIMITE DE SERVICOS.":GOTO 40
130 Q=Q+1
140 INPUT "SERVICO ";S$(Q)
150 INPUT "KM DA ULTIMA TROCA ";UL(Q)
160 INPUT "REPETIR A CADA (KM) ";IN(Q)
170 PRINT "CADASTRADO."
180 GOTO 40
200 INPUT "QUILOMETRAGEM ATUAL ";K
210 HOME:PRINT "SITUACAO EM";K;"KM"
220 FOR I=1 TO Q
230 F=UL(I)+IN(I)-K
240 PRINT S$(I);TAB(18);
250 IF F<0 THEN PRINT "VENCIDO HA";-F;"KM"
260 IF F>=0 AND F<1000 THEN PRINT "VENCE EM";F;"KM!"
270 IF F>=1000 THEN PRINT "FALTAM";F;"KM"
280 NEXT I
290 IF Q=0 THEN PRINT "SEM SERVICOS."
300 GOTO 40
320 BEEP:END
```

**Variações.**

- Acrescente o custo de cada serviço e some o gasto anual estimado.
- Registre também a data, para serviços que vencem por tempo.
- Ordene a conferência pelo que vence primeiro.

Arquivo: `aplicacoes-praticas-mc1000a/10-manutencao-do-carro.bas`

## 11. Escala de Receita

Receita para quatro, visita para dez: o programa multiplica cada ingrediente pelo fator de escala e apresenta as quantidades novas, arredondadas para duas casas. Também converte xícaras em mililitros e colheres em gramas aproximadas, para a receita estrangeira não travar a cozinha.

**Como usar.** Menu: 1 escala uma receita (porções originais, porções desejadas e os ingredientes um a um; quantidade 0 encerra), 2 converte medidas de cozinha, 0 sai.

**Por dentro do programa.** O fator de escala — porções desejadas divididas pelas originais — é calculado uma vez e aplicado a todos os ingredientes. Guardar primeiro e imprimir depois permite conferir a receita inteira antes de ir para a bancada.

```basic
10 REM ESCALA DE RECEITA
20 CLEAR 1200:HOME:NOBEEP
25 DIM N$(20),QT(20)
30 PRINT "ESCALA DE RECEITA"
40 PRINT "1 ESCALAR RECEITA"
50 PRINT "2 CONVERTER MEDIDAS"
60 PRINT "0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 340
90 IF OP=1 THEN GOTO 120
100 IF OP=2 THEN GOTO 260
110 GOTO 30
120 INPUT "PORCOES DA RECEITA ";P
130 INPUT "PORCOES DESEJADAS ";D
140 IF P<=0 OR D<=0 THEN GOTO 120
150 F=D/P:PRINT "FATOR:";F
160 Q=0
170 INPUT "INGREDIENTE (FIM) ";N$
180 IF N$="FIM" THEN GOTO 220
190 Q=Q+1:N$(Q)=N$
200 INPUT " QUANTIDADE ";QT(Q)
210 IF Q<20 THEN GOTO 170
220 HOME:PRINT "RECEITA PARA";D;"PORCOES"
230 FOR I=1 TO Q
240 PRINT N$(I);TAB(20);INT(QT(I)*F*100+0.5)/100
250 NEXT I
255 GOTO 30
260 PRINT "1 XICARA = 240 ML"
270 PRINT "1 COLHER SOPA = 15 ML"
280 PRINT "1 COLHER CHA = 5 ML"
290 INPUT "XICARAS ";X
300 PRINT X;"XICARAS =";X*240;"ML"
310 INPUT "COLHERES DE SOPA ";X
320 PRINT X;"COLHERES =";X*15;"ML"
330 GOTO 30
340 BEEP:END
```

**Variações.**

- Arredonde para frações de xícara usuais: quartos e terços.
- Some o custo dos ingredientes e o custo por porção.
- Guarde a receita escalada e imprima com `PR#2` para a bancada.

Arquivo: `aplicacoes-praticas-mc1000a/11-escala-de-receita.bas`

## 12. Orçamento de Obra

Material e mão de obra item a item — quantidade vezes preço — com subtotal, margem para imprevistos e total. É o orçamento que se mostra ao pedreiro e se confere na loja, sem surpresa no meio da reforma.

**Como usar.** Lance os itens (nome, quantidade, preço unitário) até digitar FIM; depois informe a porcentagem de imprevistos. Sai a tabela completa com o total.

**Por dentro do programa.** Quantidade vezes preço por item, subtotal, margem de imprevistos sobre o subtotal e total: a ordem das contas é a ordem em que se conversa com o cliente. A opção de imprimir repete a mesma tabela com a saída dirigida à impressora, sem duplicar código de cálculo.

```basic
10 REM ORCAMENTO DE OBRA
20 CLEAR 1500:HOME:NOBEEP
30 PRINT "ORCAMENTO DE OBRA"
40 DIM N$(30),QT(30),PR(30):Q=0
50 INPUT "ITEM (FIM P/ FECHAR) ";N$
60 IF N$="FIM" THEN GOTO 120
70 Q=Q+1:N$(Q)=N$
80 INPUT " QUANTIDADE ";QT(Q)
90 INPUT " PRECO UNITARIO ";PR(Q)
100 IF Q<30 THEN GOTO 50
120 INPUT "IMPREVISTOS (%) ";G
130 HOME:PRINT "ORCAMENTO"
140 S=0
150 FOR I=1 TO Q
160 PRINT N$(I);TAB(18);
170 V=QT(I)*PR(I):GOSUB 900:PRINT
180 S=S+QT(I)*PR(I)
190 NEXT I
200 PRINT "SUBTOTAL";TAB(18);
210 V=S:GOSUB 900:PRINT
220 PRINT "IMPREVISTOS";G;"%";TAB(18);
230 V=S*G/100:GOSUB 900:PRINT
240 PRINT "TOTAL";TAB(18);
250 V=S*(1+G/100):GOSUB 900:PRINT
260 INPUT "IMPRIMIR (S/N) ";A$
270 IF A$="S" THEN PR#2:GOTO 130
280 PR#0:BEEP:END
900 ZZ=INT(ABS(V)*100+0.5)
910 ZC=ZZ-INT(ZZ/100)*100
920 A$=STR$(INT(ZZ/100)):A$=RIGHT$(A$,LEN(A$)-1)
930 B$=STR$(ZC):B$=RIGHT$(B$,LEN(B$)-1)
940 IF ZC<10 THEN B$="0"+B$
950 IF V<0 THEN PRINT "-";
960 PRINT A$;",";B$;
970 RETURN
```

**Variações.**

- Separe material de mão de obra em dois subtotais.
- Acrescente desconto à vista e compare com o parcelado.
- Guarde o preço pesquisado em duas lojas e escolha o menor por item.

Arquivo: `aplicacoes-praticas-mc1000a/12-orcamento-de-obra.bas`

## Apêndice — a anatomia comum das aplicações

Quase todas as aplicações deste livro partilham o mesmo esqueleto, e reconhecê-lo é meio caminho para escrever a sua:

| Peça | Como aparece | Para quê |
|---|---|---|
| Menu com `INPUT` e desvios | todas | escolher a operação pelo número |
| Matrizes paralelas com `DIM` | gastos, agenda, despensa, biblioteca | guardar um cadastro: um campo por matriz, um registro por índice |
| `CLEAR` com espaço de strings | cadastros de texto | reservar memória para os nomes guardados |
| Busca por trecho com `MID$` | biblioteca | achar registro sem digitar o nome inteiro |
| Ordenação por trocas | agenda | listar em ordem de dia e hora |
| Sub-rotina de formatação na linha 900 | gastos, financiamento, obra | imprimir dinheiro com vírgula e duas casas |
| `PR#2` e `PR#0` | fluxo de caixa, notas, obra | mandar o relatório também para a impressora |
| `BEEP` e `NOBEEP` | todas | bip de tecla desligado durante o uso |

Três cuidados valem para qualquer aplicação que você escrever a partir destas: confira sempre o limite do cadastro antes de incluir, para não estourar a matriz; recuse divisão por zero antes de ela acontecer, como fazem o financiamento e a escala de receita; e feche cada sessão imprimindo ou anotando o resultado, porque a memória do MC-1000 não guarda os dados com a máquina desligada. Com esses três hábitos, o micro vira o caderno de contas mais rápido da casa.

## Nota de conferência

Cada listagem desta obra foi conferida por tokenização: o texto de cada programa foi convertido para a forma tokenizada do BASIC da ROM A e convertido de volta, e as duas formas tokenizadas conferem byte a byte. Também foram verificados os alvos de todos os desvios, o equilíbrio dos laços `FOR`/`NEXT` e a ausência de recursos que dependam de bloco carregado de fita: cada programa roda só com a ROM A e a própria listagem.
