# Programas Administrativos em BASIC do MC-1000A

Preparado por Marcelo Coelho Silva

## Apresentação

Doze programas administrativos e comerciais em BASIC para o CCE MC-1000 com a ROM A (MC-1000A): cadastro de clientes, contas a pagar e a receber, folha de pagamento simples, estoque comercial, orçamento e nota de venda, caixa diário, tabela de preços, controle de pedidos, vendas por vendedor com comissão, compromissos mensais da empresa e etiquetas de endereço. É a papelada da firma pequena — loja, oficina, escritório — resolvida com matrizes, menus e a impressora ligada no `PR#2`.

Cada programa é completo e independente, do tamanho de digitar numa tarde e entender inteiro. Os dados vivem na memória durante a sessão, como nos sistemas desta época: o fechamento do dia se imprime, se arquiva em papel e se relança no dia seguinte, ou se guarda em fita para continuar. As listagens mostram os padrões que se repetem em todo sistema administrativo — cadastro, lançamento, baixa, listagem ordenada, total e relatório — para você adaptar aos campos e às regras da sua firma.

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

## Antes de começar: a rotina da firma no micro

Um sistema administrativo em BASIC de 16 KiB não tenta ser o computador da firma inteira. Ele resolve uma tarefa por sessão — lançar as contas, fechar o caixa, imprimir a tabela — e devolve o resultado em papel. Entender esse ritmo é entender todos os programas deste livro.

A sessão típica tem três tempos. Primeiro, o lançamento: digitar os dados do dia a partir das notas, dos canhotos e do caderno, sempre na mesma ordem, para não trocar campo. Segundo, a conferência: listar, somar e comparar com o total conhecido — o programa mostra totais justamente para essa comparação, e divergência se procura na hora, com os papéis ainda na mesa. Terceiro, o fechamento: imprimir com `PR#2` a listagem ou o documento, arquivar a folha na pasta do mês e só então desligar. A memória do MC-1000 se apaga com a máquina; o arquivo da firma é o papel impresso, como sempre foi.

Os cadastros têm limites declarados — 40 clientes, 30 contas, 25 itens de estoque — calculados para caber na memória junto do programa, com o `CLEAR` reservando espaço para os nomes. Firma que passar do limite divide o cadastro em dois: clientes de A a M e de N a Z, por exemplo, cada metade numa fita. É a solução da época e funciona sem reescrever nada.

Duas convenções se repetem em todos os programas. Dinheiro se digita com ponto decimal, `199.90`, e se imprime com vírgula e duas casas pela sub-rotina de formatação das linhas a partir de 900, que recebe o valor em `V`. E situação se guarda como código numérico — 0 em aberto, 1 baixado — porque comparar número é mais rápido e mais seguro que comparar texto digitado de jeitos diferentes. Quem for adaptar os programas para a sua firma deve manter as duas convenções: são elas que fazem os doze programas parecerem um sistema só.

## Os doze programas

| Nº | Programa | Gênero | Arquivo |
|---:|---|---|---|
| 1 | Cadastro de Clientes | cadastro | `01-cadastro-de-clientes.bas` |
| 2 | Contas a Pagar | financeiro | `02-contas-a-pagar.bas` |
| 3 | Contas a Receber | financeiro | `03-contas-a-receber.bas` |
| 4 | Folha de Pagamento Simples | pessoal | `04-folha-de-pagamento-simples.bas` |
| 5 | Estoque Comercial | estoque | `05-estoque-comercial.bas` |
| 6 | Orçamento e Nota de Venda | vendas | `06-orcamento-e-nota-de-venda.bas` |
| 7 | Caixa Diário | financeiro | `07-caixa-diario.bas` |
| 8 | Tabela de Preços | vendas | `08-tabela-de-precos.bas` |
| 9 | Controle de Pedidos | vendas e organização | `09-controle-de-pedidos.bas` |
| 10 | Vendas por Vendedor | vendas e relatórios | `10-vendas-por-vendedor.bas` |
| 11 | Compromissos Mensais da Empresa | organização | `11-compromissos-mensais-da-empresa.bas` |
| 12 | Etiquetas de Endereço | cadastro e impressão | `12-etiquetas-de-endereco.bas` |

## 1. Cadastro de Clientes

O fichário da firma na memória do micro: nome, telefone e cidade de até 40 clientes, com busca por trecho do nome e listagem completa para conferir ou imprimir. É o cadastro-base sobre o qual os outros programas administrativos deste livro se apoiam.

**Como usar.** Menu: 1 cadastra, 2 lista todos, 3 procura por trecho do nome, 0 sai. Dados em maiúsculas e sem acento. Como vivem na memória, feche o dia imprimindo a lista ou anotando os cadastros novos.

**Por dentro do programa.** Três matrizes paralelas — nome, telefone, cidade — e um contador: o cadastro inteiro é isso. A busca por trecho do nome usa o varrimento com `MID$`, e o número do cliente é a posição dele nas matrizes, o que dispensa campo de código separado.

```basic
10 REM CADASTRO DE CLIENTES
20 CLEAR 2500:HOME:NOBEEP
30 DIM N$(40),T$(40),C$(40):Q=0
40 PRINT "CADASTRO DE CLIENTES"
50 PRINT "1 CADASTRAR 2 LISTAR"
60 PRINT "3 PROCURAR  0 SAIR"
70 INPUT "ESCOLHA ";OP
80 IF OP=0 THEN GOTO 380
90 IF OP=1 THEN GOTO 130
100 IF OP=2 THEN GOTO 210
110 IF OP=3 THEN GOTO 280
120 GOTO 40
130 IF Q>=40 THEN PRINT "CADASTRO CHEIO.":GOTO 40
140 Q=Q+1
150 INPUT "NOME ";N$(Q)
160 INPUT "TELEFONE ";T$(Q)
170 INPUT "CIDADE ";C$(Q)
180 PRINT "CLIENTE";Q;"CADASTRADO."
190 GOTO 40
210 HOME:PRINT "CLIENTES CADASTRADOS"
220 FOR I=1 TO Q
230 PRINT I;N$(I)
240 PRINT "   ";T$(I);" - ";C$(I)
250 NEXT I
260 PRINT Q;"CLIENTES."
270 GOTO 40
280 INPUT "PROCURAR POR ";B$
290 F=0
300 FOR I=1 TO Q
310 IF LEN(B$)>LEN(N$(I)) THEN GOTO 350
320 FOR J=1 TO LEN(N$(I))-LEN(B$)+1
330 IF MID$(N$(I),J,LEN(B$))=B$ THEN PRINT I;N$(I);" ";T$(I):F=1
340 NEXT J
350 NEXT I
360 IF F=0 THEN PRINT "NAO ACHEI."
370 GOTO 40
380 BEEP:END
```

**Variações.**

- Acrescente endereço e bairro, preparando a mala direta do capítulo 12.
- Ordene a listagem por nome, trocando os três campos juntos.
- Conte clientes por cidade, agrupando os nomes iguais.

Arquivo: `programas-administrativos-mc1000a/01-cadastro-de-clientes.bas`

## 2. Contas a Pagar

Fornecedor, vencimento e valor de cada conta, com marca de paga ou em aberto. O programa lista o que falta pagar em ordem de vencimento, soma o total em aberto e, dado o dia de hoje, aponta o que já venceu — o quadro que evita multa por esquecimento.

**Como usar.** Menu: 1 lança conta (fornecedor, dia do vencimento, valor), 2 lista em aberto por vencimento, 3 dá baixa numa conta pelo número, 4 confere vencidas informando o dia de hoje, 0 sai.

**Por dentro do programa.** A listagem em ordem de vencimento não ordena nada: ela varre os dias de 1 a 31 e, para cada dia, imprime as contas daquele dia. Com no máximo 31 dias, varrer o calendário é mais simples que ordenar a lista — e o total em aberto soma só o que foi impresso.

```basic
10 REM CONTAS A PAGAR
20 CLEAR 2000:HOME:NOBEEP
30 DIM F$(30),DI(30),VL(30),PG(30):Q=0
40 PRINT "CONTAS A PAGAR"
50 PRINT "1 LANCAR  2 EM ABERTO"
60 PRINT "3 BAIXAR  4 VENCIDAS"
70 PRINT "0 SAIR"
80 INPUT "ESCOLHA ";OP
90 IF OP=0 THEN GOTO 440
100 IF OP=1 THEN GOTO 150
110 IF OP=2 THEN GOTO 220
120 IF OP=3 THEN GOTO 330
130 IF OP=4 THEN GOTO 380
140 GOTO 40
150 IF Q>=30 THEN PRINT "LIMITE DE CONTAS.":GOTO 40
160 Q=Q+1
170 INPUT "FORNECEDOR ";F$(Q)
180 INPUT "DIA DO VENCIMENTO ";DI(Q)
190 INPUT "VALOR ";VL(Q)
200 PG(Q)=0:PRINT "LANCADA."
210 GOTO 40
220 HOME:PRINT "CONTAS EM ABERTO"
230 T=0
240 FOR D=1 TO 31
250 FOR I=1 TO Q
260 IF PG(I)=0 AND DI(I)=D THEN GOSUB 460
270 NEXT I
280 NEXT D
290 PRINT "TOTAL EM ABERTO:";:V=T:GOSUB 900:PRINT
300 GOTO 40
330 INPUT "BAIXAR CONTA NUMERO ";I
340 IF I<1 OR I>Q THEN GOTO 40
350 PG(I)=1:PRINT F$(I);" PAGA."
360 GOTO 40
380 INPUT "DIA DE HOJE ";H
390 HOME:PRINT "VENCIDAS ATE O DIA";H
400 T=0
410 FOR I=1 TO Q
420 IF PG(I)=0 AND DI(I)<H THEN GOSUB 460
430 NEXT I
435 PRINT "TOTAL VENCIDO:";:V=T:GOSUB 900:PRINT
436 GOTO 40
440 BEEP:END
460 PRINT I;"DIA";DI(I);F$(I);TAB(22);
470 V=VL(I):GOSUB 900:PRINT
480 T=T+VL(I):RETURN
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

- Acrescente o mês ao vencimento e ordene por mês e dia.
- Calcule multa e juros de mora das vencidas com uma taxa digitada.
- Some o total em aberto por fornecedor.

Arquivo: `programas-administrativos-mc1000a/02-contas-a-pagar.bas`

## 3. Contas a Receber

O outro lado do caixa: quem deve, quanto e para quando. Lance as vendas a prazo, dê baixa quando o cliente pagar e veja o total a receber e a lista dos atrasados — a pauta da cobrança da semana, sem caderno rasurado.

**Como usar.** Menu: 1 lança (cliente, dia do vencimento, valor), 2 lista a receber, 3 registra recebimento pelo número, 4 mostra atrasados dado o dia de hoje, 0 sai.

**Por dentro do programa.** Espelho do contas a pagar, com a mesma estrutura de lançamento, baixa e listagem por vencimento. Manter os dois programas gêmeos é decisão prática: quem aprende um, opera o outro sem manual, e a firma ganha rotina em vez de dois sistemas.

```basic
10 REM CONTAS A RECEBER
20 CLEAR 2000:HOME:NOBEEP
30 DIM C$(30),DI(30),VL(30),RC(30):Q=0
40 PRINT "CONTAS A RECEBER"
50 PRINT "1 LANCAR  2 A RECEBER"
60 PRINT "3 RECEBER 4 ATRASADOS"
70 PRINT "0 SAIR"
80 INPUT "ESCOLHA ";OP
90 IF OP=0 THEN GOTO 440
100 IF OP=1 THEN GOTO 150
110 IF OP=2 THEN GOTO 220
120 IF OP=3 THEN GOTO 330
130 IF OP=4 THEN GOTO 380
140 GOTO 40
150 IF Q>=30 THEN PRINT "LIMITE DE CONTAS.":GOTO 40
160 Q=Q+1
170 INPUT "CLIENTE ";C$(Q)
180 INPUT "DIA DO VENCIMENTO ";DI(Q)
190 INPUT "VALOR ";VL(Q)
200 RC(Q)=0:PRINT "LANCADA."
210 GOTO 40
220 HOME:PRINT "A RECEBER"
230 T=0
240 FOR D=1 TO 31
250 FOR I=1 TO Q
260 IF RC(I)=0 AND DI(I)=D THEN GOSUB 460
270 NEXT I
280 NEXT D
290 PRINT "TOTAL A RECEBER:";:V=T:GOSUB 900:PRINT
300 GOTO 40
330 INPUT "RECEBER CONTA NUMERO ";I
340 IF I<1 OR I>Q THEN GOTO 40
350 RC(I)=1:PRINT C$(I);" PAGOU."
360 GOTO 40
380 INPUT "DIA DE HOJE ";H
390 HOME:PRINT "ATRASADOS ATE O DIA";H
400 T=0
410 FOR I=1 TO Q
420 IF RC(I)=0 AND DI(I)<H THEN GOSUB 460
430 NEXT I
435 PRINT "TOTAL ATRASADO:";:V=T:GOSUB 900:PRINT
436 GOTO 40
440 BEEP:END
460 PRINT I;"DIA";DI(I);C$(I);TAB(22);
470 V=VL(I):GOSUB 900:PRINT
480 T=T+VL(I):RETURN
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

- Some juros de mora por dia de atraso na lista de atrasados.
- Agrupe o total a receber por cliente para a cobrança única.
- Acrescente desconto para pagamento antecipado e recalcule.

Arquivo: `programas-administrativos-mc1000a/03-contas-a-receber.bas`

## 4. Folha de Pagamento Simples

Funcionário, salário bruto e desconto percentual: a folha calcula o líquido de cada um e os totais da firma — bruto, descontos e líquido geral. Versão simples e transparente, para a folha pequena em que cada desconto é uma porcentagem combinada.

**Como usar.** Lance os funcionários um a um (nome, salário bruto, desconto em porcentagem); digite FIM no nome para fechar. A folha sai completa, com opção de imprimir.

**Por dentro do programa.** Bruto, desconto percentual e líquido por funcionário, com os três totais somados no mesmo laço que imprime. A conferência é imediata: total bruto menos descontos tem de dar o total líquido, e a folha mostra os três para a conta ser feita de olho.

```basic
10 REM FOLHA DE PAGAMENTO
20 CLEAR 2000:HOME:NOBEEP
30 PRINT "FOLHA DE PAGAMENTO"
40 DIM N$(25),SB(25),DE(25):Q=0
50 INPUT "FUNCIONARIO (FIM) ";N$
60 IF N$="FIM" THEN GOTO 130
70 Q=Q+1:N$(Q)=N$
80 INPUT " SALARIO BRUTO ";SB(Q)
90 INPUT " DESCONTO (%) ";DE(Q)
100 IF Q<25 THEN GOTO 50
130 HOME:PRINT "FOLHA DO MES"
140 TB=0:TD=0:TL=0
150 FOR I=1 TO Q
160 D=SB(I)*DE(I)/100:L=SB(I)-D
170 PRINT N$(I);TAB(16);
180 V=L:GOSUB 900:PRINT " LIQUIDO"
190 TB=TB+SB(I):TD=TD+D:TL=TL+L
200 NEXT I
210 PRINT "TOTAL BRUTO:";:V=TB:GOSUB 900:PRINT
220 PRINT "DESCONTOS  :";:V=TD:GOSUB 900:PRINT
230 PRINT "TOTAL LIQUIDO:";:V=TL:GOSUB 900:PRINT
240 INPUT "IMPRIMIR (S/N) ";A$
250 IF A$="S" THEN PR#2:GOTO 130
260 PR#0:BEEP:END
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

- Separe os descontos em duas porcentagens: previdência e outros.
- Acrescente horas extras com valor-hora calculado do salário.
- Imprima um contracheque por funcionário, com os três valores.

Arquivo: `programas-administrativos-mc1000a/04-folha-de-pagamento-simples.bas`

## 5. Estoque Comercial

Código, produto, quantidade, custo e preço de venda: o estoque mostra a margem de cada item, o valor total parado na prateleira a custo e a preço de venda, e avisa o que está abaixo do mínimo. O inventário que cabe numa tarde e se confere item a item.

**Como usar.** Menu: 1 cadastra (código, produto, quantidade, custo, preço, mínimo), 2 lista com margens e totais, 3 mostra abaixo do mínimo, 4 ajusta quantidade de um item, 0 sai.

**Por dentro do programa.** A margem de cada item é preço dividido pelo custo, menos um, em porcentagem; os totais valoram o estoque a custo e a preço de venda. A diferença entre os dois totais é o lucro potencial parado na prateleira — número que nenhum caderno de estoque mostrava.

```basic
10 REM ESTOQUE COMERCIAL
20 CLEAR 2500:HOME:NOBEEP
30 DIM CD$(25),N$(25),QT(25),CU(25),PR(25),MI(25):Q=0
40 PRINT "ESTOQUE COMERCIAL"
50 PRINT "1 CADASTRAR 2 LISTAR"
60 PRINT "3 ABAIXO MIN 4 AJUSTAR"
70 PRINT "0 SAIR"
80 INPUT "ESCOLHA ";OP
90 IF OP=0 THEN GOTO 460
100 IF OP=1 THEN GOTO 150
110 IF OP=2 THEN GOTO 260
120 IF OP=3 THEN GOTO 380
130 IF OP=4 THEN GOTO 420
140 GOTO 40
150 IF Q>=25 THEN PRINT "ESTOQUE CHEIO.":GOTO 40
160 Q=Q+1
170 INPUT "CODIGO ";CD$(Q)
180 INPUT "PRODUTO ";N$(Q)
190 INPUT "QUANTIDADE ";QT(Q)
200 INPUT "CUSTO ";CU(Q)
210 INPUT "PRECO DE VENDA ";PR(Q)
220 INPUT "ESTOQUE MINIMO ";MI(Q)
230 PRINT "CADASTRADO."
240 GOTO 40
260 HOME:PRINT "ESTOQUE"
270 TC=0:TV=0
280 FOR I=1 TO Q
290 PRINT CD$(I);" ";N$(I);" X";QT(I)
300 PRINT " CUSTO";CU(I);" PRECO";PR(I);
310 IF CU(I)>0 THEN PRINT " MARGEM";INT((PR(I)/CU(I)-1)*100+0.5);"%"
320 IF CU(I)=0 THEN PRINT
330 TC=TC+QT(I)*CU(I):TV=TV+QT(I)*PR(I)
340 NEXT I
350 PRINT "VALOR A CUSTO:";:V=TC:GOSUB 900:PRINT
360 PRINT "VALOR A VENDA:";:V=TV:GOSUB 900:PRINT
370 GOTO 40
380 HOME:PRINT "ABAIXO DO MINIMO"
390 F=0
400 FOR I=1 TO Q
410 IF QT(I)<MI(I) THEN PRINT CD$(I);" ";N$(I);" TEM";QT(I):F=1
415 NEXT I
416 IF F=0 THEN PRINT "NADA ABAIXO."
417 GOTO 40
420 INPUT "AJUSTAR ITEM NUMERO ";I
430 IF I<1 OR I>Q THEN GOTO 40
440 PRINT N$(I);" TEM";QT(I)
450 INPUT "NOVA QUANTIDADE ";QT(I)
455 GOTO 40
460 BEEP:END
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

- Registre entradas e saídas com sinal, em vez de digitar a quantidade nova.
- Ordene a lista pelo valor em estoque, do maior para o menor.
- Calcule o giro: quantidade vendida no mês sobre o estoque médio.

Arquivo: `programas-administrativos-mc1000a/05-estoque-comercial.bas`

## 6. Orçamento e Nota de Venda

Itens, quantidades e preços viram um documento apresentável: subtotal, desconto, total e a opção de imprimir duas vias — uma para o cliente, outra para a firma. O mesmo programa serve de orçamento, trocando o título na primeira linha do documento.

**Como usar.** Digite o nome do cliente e os itens (descrição, quantidade, preço); FIM fecha. Informe o desconto em porcentagem e escolha imprimir ou só ver na tela.

**Por dentro do programa.** O documento é montado depois do lançamento completo, com cabeçalho, itens, subtotal, desconto e total, e a mesma impressão serve para tela e papel trocando só o destino da saída com `PR#2`. Orçamento e nota são o mesmo programa com título diferente.

```basic
10 REM ORCAMENTO E NOTA DE VENDA
20 CLEAR 2000:HOME:NOBEEP
30 PRINT "ORCAMENTO / NOTA DE VENDA"
40 INPUT "CLIENTE ";CL$
50 DIM N$(20),QT(20),PR(20):Q=0
60 INPUT "ITEM (FIM) ";N$
70 IF N$="FIM" THEN GOTO 140
80 Q=Q+1:N$(Q)=N$
90 INPUT " QUANTIDADE ";QT(Q)
100 INPUT " PRECO ";PR(Q)
110 IF Q<20 THEN GOTO 60
140 INPUT "DESCONTO (%) ";DE
150 INPUT "IMPRIMIR (S/N) ";A$
160 IF A$="S" THEN PR#2
170 HOME:PRINT "NOTA DE VENDA"
180 PRINT "CLIENTE: ";CL$
190 PRINT "--------------------------------"
200 S=0
210 FOR I=1 TO Q
220 PRINT N$(I);" X";QT(I);TAB(22);
230 V=QT(I)*PR(I):GOSUB 900:PRINT
240 S=S+QT(I)*PR(I)
250 NEXT I
260 PRINT "--------------------------------"
270 PRINT "SUBTOTAL";TAB(22);:V=S:GOSUB 900:PRINT
280 PRINT "DESCONTO";DE;"%";TAB(22);
290 V=S*DE/100:GOSUB 900:PRINT
300 PRINT "TOTAL";TAB(22);
310 V=S*(1-DE/100):GOSUB 900:PRINT
320 PR#0
330 INPUT "OUTRA NOTA (S/N) ";A$
340 IF A$="S" THEN RUN
350 BEEP:END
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

- Acrescente número da nota e data no cabeçalho do documento.
- Parcele o total em prestações iguais e mostre o valor de cada uma.
- Some o frete como item separado, fora do desconto.

Arquivo: `programas-administrativos-mc1000a/06-orcamento-e-nota-de-venda.bas`

## 7. Caixa Diário

Saldo inicial, entradas e saídas do dia, fechamento com saldo final e a conferência com o dinheiro contado na gaveta: diferença zero é dia tranquilo, diferença diferente de zero é o programa apontando onde procurar. O livro-caixa de uma página por dia.

**Como usar.** Informe o saldo inicial e lance os movimentos: valor positivo é entrada, negativo é saída, com uma descrição curta; valor 0 fecha. No fim, digite quanto contou na gaveta para conferir.

**Por dentro do programa.** Entradas e saídas são o mesmo lançamento com sinal: positivo entra, negativo sai. O fechamento compara o saldo calculado com o dinheiro contado e imprime a diferença — o programa não esconde divergência, ele a aponta para ser procurada nos lançamentos do dia.

```basic
10 REM CAIXA DIARIO
20 CLEAR 2000:HOME:NOBEEP
30 PRINT "CAIXA DIARIO"
40 INPUT "SALDO INICIAL ";S
50 DIM D$(40),VL(40):Q=0
60 INPUT "DESCRICAO (FIM) ";D$
70 IF D$="FIM" THEN GOTO 140
80 Q=Q+1:D$(Q)=D$
90 INPUT " VALOR (+ENTRA -SAI) ";VL(Q)
100 IF Q<40 THEN GOTO 60
140 HOME:PRINT "MOVIMENTO DO DIA"
150 TE=0:TS=0
160 FOR I=1 TO Q
170 PRINT D$(I);TAB(20);
180 V=VL(I):GOSUB 900:PRINT
190 IF VL(I)>0 THEN TE=TE+VL(I)
200 IF VL(I)<0 THEN TS=TS-VL(I)
210 NEXT I
220 F=S+TE-TS
230 PRINT "ENTRADAS:";:V=TE:GOSUB 900:PRINT
240 PRINT "SAIDAS  :";:V=TS:GOSUB 900:PRINT
250 PRINT "SALDO FINAL:";:V=F:GOSUB 900:PRINT
260 INPUT "CONTADO NA GAVETA ";G
270 PRINT "DIFERENCA:";:V=G-F:GOSUB 900:PRINT
280 IF G=F THEN PRINT "CAIXA FECHOU CERTO."
290 IF G<>F THEN PRINT "CONFIRA OS LANCAMENTOS."
300 BEEP:END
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

- Separe o fechamento por forma de pagamento: dinheiro, cheque, cartão.
- Acrescente o número do documento ao lado de cada lançamento.
- Imprima o fechamento com `PR#2` e arquive a folha do dia.

Arquivo: `programas-administrativos-mc1000a/07-caixa-diario.bas`

## 8. Tabela de Preços

Produtos e preços cadastrados e impressos como tabela limpa para o balcão ou para enviar ao cliente, com reajuste percentual aplicado a todos de uma vez quando o fornecedor aperta. A tabela nova sai em minutos, sem rasura.

**Como usar.** Cadastre produto e preço até digitar FIM; depois escolha ver na tela, imprimir, ou aplicar um reajuste em porcentagem e ver a tabela nova.

**Por dentro do programa.** O reajuste multiplica todos os preços pelo mesmo fator e arredonda para centavos na hora, para a tabela nova já nascer com preços utilizáveis. Ver, imprimir e reajustar são três operações sobre a mesma matriz, sem relançar nada.

```basic
10 REM TABELA DE PRECOS
20 CLEAR 2000:HOME:NOBEEP
30 PRINT "TABELA DE PRECOS"
40 DIM N$(30),PR(30):Q=0
50 INPUT "PRODUTO (FIM) ";N$
60 IF N$="FIM" THEN GOTO 120
70 Q=Q+1:N$(Q)=N$
80 INPUT " PRECO ";PR(Q)
90 IF Q<30 THEN GOTO 50
120 PRINT "1 VER  2 IMPRIMIR"
130 PRINT "3 REAJUSTAR  0 SAIR"
140 INPUT "ESCOLHA ";OP
150 IF OP=0 THEN GOTO 300
160 IF OP=1 THEN GOTO 200
170 IF OP=2 THEN PR#2:GOTO 200
180 IF OP=3 THEN GOTO 260
190 GOTO 120
200 HOME:PRINT "TABELA DE PRECOS"
210 PRINT "--------------------------------"
220 FOR I=1 TO Q
230 PRINT N$(I);TAB(22);
240 V=PR(I):GOSUB 900:PRINT
250 NEXT I
255 PR#0:GOTO 120
260 INPUT "REAJUSTE (%) ";R
270 FOR I=1 TO Q
280 PR(I)=INT(PR(I)*(1+R/100)*100+0.5)/100
290 NEXT I
295 PRINT "PRECOS REAJUSTADOS."
296 GOTO 120
300 BEEP:END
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

- Ordene a tabela por nome de produto antes de imprimir.
- Acrescente o código do produto à esquerda de cada linha.
- Mostre também o preço com desconto à vista numa segunda coluna.

Arquivo: `programas-administrativos-mc1000a/08-tabela-de-precos.bas`

## 9. Controle de Pedidos

Cliente, produto, quantidade e situação de cada pedido: pendente, entregue ou cancelado. O programa lista os pendentes — a pauta da produção e da entrega — e conta quantos pedidos estão em cada situação.

**Como usar.** Menu: 1 lança pedido (cliente, produto, quantidade), 2 lista pendentes, 3 muda a situação de um pedido pelo número, 4 resumo por situação, 0 sai.

**Por dentro do programa.** A situação de cada pedido é um código — 1 pendente, 2 entregue, 3 cancelado — e cada relatório é um filtro sobre esse código. Mudar a situação é trocar um número; o histórico inteiro continua na lista para o resumo contar.

```basic
10 REM CONTROLE DE PEDIDOS
20 CLEAR 2500:HOME:NOBEEP
30 DIM C$(30),P$(30),QT(30),ST(30):Q=0
40 PRINT "CONTROLE DE PEDIDOS"
50 PRINT "1 LANCAR  2 PENDENTES"
60 PRINT "3 SITUACAO 4 RESUMO"
70 PRINT "0 SAIR"
80 INPUT "ESCOLHA ";OP
90 IF OP=0 THEN GOTO 420
100 IF OP=1 THEN GOTO 150
110 IF OP=2 THEN GOTO 230
120 IF OP=3 THEN GOTO 300
130 IF OP=4 THEN GOTO 360
140 GOTO 40
150 IF Q>=30 THEN PRINT "LIMITE DE PEDIDOS.":GOTO 40
160 Q=Q+1
170 INPUT "CLIENTE ";C$(Q)
180 INPUT "PRODUTO ";P$(Q)
190 INPUT "QUANTIDADE ";QT(Q)
200 ST(Q)=1:PRINT "PEDIDO";Q;"PENDENTE."
210 GOTO 40
230 HOME:PRINT "PEDIDOS PENDENTES"
240 F=0
250 FOR I=1 TO Q
260 IF ST(I)=1 THEN PRINT I;C$(I);" - ";P$(I);" X";QT(I):F=1
270 NEXT I
280 IF F=0 THEN PRINT "NENHUM PENDENTE."
290 GOTO 40
300 INPUT "PEDIDO NUMERO ";I
310 IF I<1 OR I>Q THEN GOTO 40
320 PRINT "1 PENDENTE 2 ENTREGUE"
330 PRINT "3 CANCELADO"
340 INPUT "NOVA SITUACAO ";ST(I)
350 GOTO 40
360 A=0:B=0:C=0
370 FOR I=1 TO Q
380 IF ST(I)=1 THEN A=A+1
390 IF ST(I)=2 THEN B=B+1
400 IF ST(I)=3 THEN C=C+1
410 NEXT I
415 PRINT "PENDENTES:";A;" ENTREGUES:";B
416 PRINT "CANCELADOS:";C;" TOTAL:";Q
417 GOTO 40
420 BEEP:END
```

**Variações.**

- Acrescente o valor do pedido e some o total pendente em dinheiro.
- Some o prazo de entrega e liste os que vencem hoje.
- Agrupe os pendentes por cliente para montar a rota de entrega.

Arquivo: `programas-administrativos-mc1000a/09-controle-de-pedidos.bas`

## 10. Vendas por Vendedor

Cada venda lançada com o vendedor e o valor; o relatório soma por vendedor, ordena do maior para o menor e calcula a comissão de cada um pela porcentagem combinada. O quadro do mês que encerra a discussão sobre quem vendeu quanto.

**Como usar.** Lance as vendas (vendedor e valor; FIM encerra), informe a comissão em porcentagem e receba o ranking com totais e comissões.

**Por dentro do programa.** O agrupamento varre as vendas e acumula num total por vendedor, criando o vendedor na primeira vez que ele aparece; depois a ordenação por trocas monta o ranking e a comissão sai de uma porcentagem única sobre cada total.

```basic
10 REM VENDAS POR VENDEDOR
20 CLEAR 2500:HOME:NOBEEP
30 PRINT "VENDAS POR VENDEDOR"
40 DIM V$(40),VL(40):Q=0
50 INPUT "VENDEDOR (FIM) ";V$
60 IF V$="FIM" THEN GOTO 130
70 Q=Q+1:V$(Q)=V$
80 INPUT " VALOR DA VENDA ";VL(Q)
90 IF Q<40 THEN GOTO 50
130 INPUT "COMISSAO (%) ";CM
140 DIM N$(40),T(40):M=0
150 FOR I=1 TO Q
160 F=0
170 FOR J=1 TO M
180 IF N$(J)=V$(I) THEN T(J)=T(J)+VL(I):F=1
190 NEXT J
200 IF F=0 THEN M=M+1:N$(M)=V$(I):T(M)=VL(I)
210 NEXT I
220 FOR I=1 TO M-1
230 FOR J=I+1 TO M
240 IF T(J)<=T(I) THEN GOTO 270
250 X=T(I):T(I)=T(J):T(J)=X
260 X$=N$(I):N$(I)=N$(J):N$(J)=X$
270 NEXT J
280 NEXT I
290 HOME:PRINT "RANKING DE VENDAS"
300 G=0
310 FOR I=1 TO M
320 PRINT I;N$(I);TAB(16);
330 V=T(I):GOSUB 900
340 PRINT " COM ";:V=T(I)*CM/100:GOSUB 900:PRINT
350 G=G+T(I)
360 NEXT I
370 PRINT "TOTAL GERAL:";:V=G:GOSUB 900:PRINT
380 BEEP:END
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

- Comissão por faixa: porcentagem maior acima de uma meta de vendas.
- Conte também o número de vendas de cada vendedor, não só o valor.
- Compare com o mês anterior e mostre quem cresceu.

Arquivo: `programas-administrativos-mc1000a/10-vendas-por-vendedor.bas`

## 11. Compromissos Mensais da Empresa

Aluguel, telefone, contador, fornecedor fixo: os compromissos que voltam todo mês, com o dia de cada um e o total fixo mensal. Dado o dia de hoje, o programa separa o que já passou do que ainda vem — o mapa do mês em uma tela.

**Como usar.** Cadastre os compromissos (descrição, dia, valor) até FIM; depois informe o dia de hoje para ver o que falta pagar no mês e o total fixo.

**Por dentro do programa.** Como nas contas a pagar, a listagem varre o calendário do dia de hoje até o fim do mês e imprime os compromissos de cada dia. O total fixo mensal e o que ainda falta pagar saem da mesma varredura, sem lançamento duplicado.

```basic
10 REM COMPROMISSOS MENSAIS
20 CLEAR 2000:HOME:NOBEEP
30 PRINT "COMPROMISSOS MENSAIS"
40 DIM D$(25),DI(25),VL(25):Q=0
50 INPUT "COMPROMISSO (FIM) ";D$
60 IF D$="FIM" THEN GOTO 140
70 Q=Q+1:D$(Q)=D$
80 INPUT " DIA DO MES ";DI(Q)
90 INPUT " VALOR ";VL(Q)
100 IF Q<25 THEN GOTO 50
140 INPUT "DIA DE HOJE ";H
150 HOME:PRINT "AINDA VEM NESTE MES"
160 T=0:F=0
170 FOR D=H TO 31
180 FOR I=1 TO Q
190 IF DI(I)=D THEN PRINT "DIA";D;D$(I);TAB(22);:V=VL(I):GOSUB 900:PRINT:F=F+VL(I)
200 NEXT I
210 NEXT D
220 FOR I=1 TO Q:T=T+VL(I):NEXT I
230 PRINT "FALTA PAGAR:";:V=F:GOSUB 900:PRINT
240 PRINT "TOTAL FIXO DO MES:";:V=T:GOSUB 900:PRINT
250 INPUT "OUTRO DIA (S/N) ";A$
260 IF A$="S" THEN GOTO 140
270 BEEP:END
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

- Marque os compromissos já pagos e some só os restantes de verdade.
- Projete o custo fixo do ano inteiro multiplicando o total mensal.
- Avise os compromissos dos próximos três dias em destaque.

Arquivo: `programas-administrativos-mc1000a/11-compromissos-mensais-da-empresa.bas`

## 12. Etiquetas de Endereço

Nome e endereço cadastrados e impressos como etiquetas, uma após a outra, com o espaçamento para recortar e colar no envelope: a mala direta da firma pequena, sem gráfica. Na tela, a prévia mostra exatamente o que vai ao papel.

**Como usar.** Cadastre nome, rua e cidade de cada destinatário até digitar FIM; depois escolha prévia na tela ou impressão com `PR#2`. Ajuste as linhas em branco entre etiquetas ao tamanho do seu papel.

**Por dentro do programa.** Três linhas de endereço e três linhas em branco de espaçamento por etiqueta: o formato é o papel, e ajustar o espaçamento é ajustar o programa ao formulário que a firma tem. A prévia na tela é idêntica à impressão porque é o mesmo código, só muda o destino.

```basic
10 REM ETIQUETAS DE ENDERECO
20 CLEAR 2500:HOME:NOBEEP
30 PRINT "ETIQUETAS DE ENDERECO"
40 DIM N$(30),R$(30),C$(30):Q=0
50 INPUT "NOME (FIM) ";N$
60 IF N$="FIM" THEN GOTO 150
70 Q=Q+1:N$(Q)=N$
80 INPUT " RUA E NUMERO ";R$(Q)
90 INPUT " CIDADE E UF ";C$(Q)
100 IF Q<30 THEN GOTO 50
150 INPUT "IMPRIMIR (S/N) ";A$
160 IF A$="S" THEN PR#2
170 HOME
180 FOR I=1 TO Q
190 PRINT N$(I)
200 PRINT R$(I)
210 PRINT C$(I)
220 PRINT:PRINT:PRINT
230 NEXT I
240 PR#0
250 PRINT Q;"ETIQUETAS."
260 BEEP:END
```

**Variações.**

- Imprima duas etiquetas por linha, lado a lado, economizando papel.
- Acrescente o CEP como quarta linha de cada etiqueta.
- Repita o remetente no verso, alternando com cada destinatário.

Arquivo: `programas-administrativos-mc1000a/12-etiquetas-de-endereco.bas`

## Apêndice — padrões administrativos usados nos programas

| Padrão | Onde aparece | Para quê |
|---|---|---|
| Cadastro em matrizes paralelas | clientes, estoque, pedidos, etiquetas | um campo por matriz, um registro por índice |
| Situação com código numérico | contas, pedidos | 0 em aberto e 1 baixado; pendente, entregue, cancelado |
| Listagem ordenada por vencimento | contas a pagar e a receber | varrer os dias de 1 a 31 e imprimir os que casam |
| Agrupamento por nome | vendas por vendedor | somar lançamentos repetidos num total por pessoa |
| Ordenação por trocas | vendas por vendedor | ranking do maior para o menor |
| Sub-rotina de formatação na linha 900 | quase todos | dinheiro com vírgula e duas casas, sempre igual |
| Documento com `PR#2` | nota de venda, folha, tabela, etiquetas | imprimir o que a tela mostra, para arquivar |
| `CLEAR` com espaço de strings | cadastros | reservar memória para nomes e descrições |
| `BEEP` e `NOBEEP` | todos | bip de tecla desligado durante o uso |

Três hábitos sustentam qualquer sistema destes na prática: dar baixa no mesmo dia em que o dinheiro entra ou sai, para a listagem de abertos dizer a verdade; imprimir o fechamento e arquivar a folha, porque a memória se apaga com a máquina; e conferir o total do programa com o total do papel antes de confiar no próximo lançamento. Com isso, doze programas curtos dão conta da administração que antes morava em três cadernos.

## Nota de conferência

Cada listagem desta obra foi conferida por tokenização: o texto de cada programa foi convertido para a forma tokenizada do BASIC da ROM A e convertido de volta, e as duas formas tokenizadas conferem byte a byte. Também foram verificados os alvos de todos os desvios, o equilíbrio dos laços `FOR`/`NEXT` e a ausência de recursos que dependam de bloco carregado de fita: cada programa roda só com a ROM A e a própria listagem.
