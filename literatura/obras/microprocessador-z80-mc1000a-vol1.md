# O Microprocessador Z80 no MC-1000A — Volume 1: Hardware e Arquitetura

Preparado por Marcelo Coelho Silva

Esta obra em dois volumes trata do processador Z80 tal como ele vive
dentro do CCE MC-1000 com a ROM A. O **volume 1** é o hardware e a
arquitetura: o que há dentro do chip, os sinais que ele troca com o
resto da máquina, os ciclos com que ele lê e escreve, o mapa de
memória e de portas, o vídeo, o som, o teclado e as interrupções. O
**volume 2** é o software: modos de endereçamento, flags, o conjunto
de instruções grupo a grupo, tempos, armadilhas e convenções.

Não é um curso de programação — para aprender a programar, há
*Programando em Assembly Z80 no MC-1000A* — nem um manual de
manutenção da placa. É a descrição do processador no seu posto de
trabalho: o que cada sinal significa, por que a memória é organizada
como é, e o que o programador ganha sabendo disso. Os exemplos em
assembly são curtos e comentados; as convenções são as da coleção
(caixa postal em 12032, rotina em 12288, proteção com
`CLEAR 256,12031`). Tudo roda só com a ROM A e a própria fita. As
listagens foram montadas e conferidas byte a byte.

## Capítulo 1 — O Z80 nesta máquina

O coração do MC-1000A é um **Z80A** rodando a cerca de 3,58 MHz —
aproximadamente três milhões e meio de ciclos de relógio por
segundo. Cada ciclo chama-se **T** (de *T-state*); um T dura cerca
de 279 nanossegundos. Instruções levam de 4 a mais de 20 T, conforme
o trabalho que fazem: é essa conta, e não a contagem de instruções,
que mede a velocidade de um programa.

Ao redor do processador, a máquina tem:

- **16 KiB de RAM** (`$0000`–`$3FFF`): programa BASIC, variáveis,
  pilha, e as suas rotinas;
- **16 KiB de ROM** (`$C000`–`$FFFF`): interpretador BASIC,
  infraestrutura de jogos, monitor `DEBUG` e a tabela de saltos de
  serviços em `$C000`;
- o chip de vídeo **MC6847**, que lê a memória de vídeo a partir de
  `$8000` e produz a imagem em texto e nos modos gráficos;
- o chip de som **AY-3-8910**, três canais de tom, ruído e envelope,
  que também varre a matriz do teclado e comanda a interface do
  cassete;
- uma **interrupção periódica** de cerca de 367 vezes por segundo,
  que a ROM usa para avançar a música dos canais de som.

O Z80 nasceu compatível com o conjunto de instruções do 8080 e
acrescentou o que faz a sua fama: registradores índice IX e IY,
instruções de bloco que copiam e procuram sozinhas, um segundo jogo
de registradores trocável de uma vez, desvios relativos, e um sistema
de interrupções com três modos. Nesta máquina, quase tudo isso é
usado pela ROM e está à disposição do programador: os jogos em
linguagem de máquina e as rotinas da coleção vivem dessas instruções.

## Capítulo 2 — Arquitetura interna

Por dentro, o Z80 organiza-se em torno de poucos blocos:

- **Unidade de controle** — busca o próximo byte de instrução,
  decodifica e comanda os passos internos. Instruções de vários
  bytes são lidas byte a byte; prefixos (`$CB`, `$DD`, `$ED`, `$FD`)
  anunciam famílias inteiras de instruções (volume 2).
- **ULA** (unidade lógica e aritmética) — soma, subtrai, compara,
  combina bits e desloca, sempre sobre um byte de cada vez. Contas
  mais largas são encadeadas pelo programador, byte a byte, com o
  carry fazendo a ponte.
- **Registradores** — a bancada de trabalho, descrita abaixo.
- **Contador de programa (PC)** — o endereço da próxima instrução.
  Desviar é trocar o PC; chamar sub-rotina é guardar o PC na pilha e
  trocar; voltar é recuperar o guardado.
- **Ponteiro de pilha (SP)** — o endereço do topo da pilha, que
  cresce para baixo na memória. `PUSH` diminui o SP de dois e grava;
  `POP` lê e aumenta de dois.
- **Controle de interrupções** — dois flip-flops que decidem se o
  pedido de interrupção é aceito, e o modo (IM 0, 1 ou 2) que decide
  para onde o processador salta ao aceitá-lo.
- **Registrador de refresh (R)** — contador que avança a cada busca
  de instrução e fornece endereço de refresh para memórias dinâmicas
  da época. Para o programador, é sobretudo uma fonte pobre de
  variação; a coleção prefere geradores próprios, com estado
  declarado.

### Os registradores

| Registrador | Papel |
|---|---|
| `A` | acumulador: destino da aritmética e da lógica de 8 bits |
| `F` | flags: o resultado do último teste (volume 2) |
| `B`, `C` | uso geral; `B` é o contador do `DJNZ`; juntos, o par `BC` |
| `D`, `E` | uso geral; o par `DE` costuma ser origem ou destino de bloco |
| `H`, `L` | o par `HL` é o ponteiro principal: `(HL)` é o byte apontado |
| `IX`, `IY` | índice: acessam memória com deslocamento, `(IX+5)` |
| `SP` | ponteiro de pilha |
| `PC` | contador de programa |
| `I` | página da tabela de vetores no modo IM 2 |
| `R` | contador de refresh |

`BC`, `DE` e `HL` trabalham como pares de 16 bits para endereços,
contadores largos e aritmética de palavra. Existe um jogo
alternativo — `A'`, `F'`, `B'`, `C'`, `D'`, `E'`, `H'`, `L'` —
trocado pelas instruções `EX AF,AF'` e `EXX`. A troca é instantânea
e serve a dois propósitos clássicos: a rotina de interrupção guarda a
bancada do programa principal sem empilhar nada, e uma conta que
precisa de duas bancadas alterna entre elas. Quem usa `EXX` precisa
saber quem mais usa: duas rotinas que trocam a bancada uma dentro da
outra se atrapalham, porque a bancada "guardada" de uma é a bancada
de trabalho da outra.

## Capítulo 3 — Sinais e barramentos

O Z80 conversa com a máquina por três barramentos e um punhado de
sinais de controle. Conhecer os sinais explica comportamentos que,
sem eles, parecem capricho.

**Barramento de endereços (A0–A15)** — 16 linhas, só de saída: o
endereço que o processador quer ler ou escrever. Dezesseis linhas
dão 65536 endereços, o espaço inteiro de `$0000` a `$FFFF`. É por
isso que RAM, ROM e memória de vídeo dividem um mapa só: cada faixa
do mapa é um chip respondendo à sua parte dos endereços.

**Barramento de dados (D0–D7)** — 8 linhas, nos dois sentidos: o byte
que viaja. Um byte por vez, sempre: palavra de 16 bits são duas
viagens, byte menor primeiro.

**Sinais de controle principais:**

| Sinal | Sentido | Significado |
|---|---|---|
| `MREQ` | saída | o endereço é de memória (não de porta) |
| `IORQ` | saída | o endereço é de porta de entrada/saída |
| `RD` | saída | leitura em curso |
| `WR` | saída | escrita em curso |
| `M1` | saída | busca do primeiro byte de uma instrução |
| `RFSH` | saída | ciclo de refresh de memória dinâmica |
| `WAIT` | entrada | a máquina pede espera: o ciclo se estica |
| `INT` | entrada | pedido de interrupção mascarável |
| `NMI` | entrada | pedido de interrupção não mascarável |
| `BUSRQ` / `BUSACK` | entrada/saída | outro circuito pede os barramentos; o processador cede |
| `HALT` | saída | o processador executou `HALT` e espera interrupção |
| `RESET` | entrada | reinicialização: PC em zero, interrupções desligadas |
| `CLK` | entrada | o relógio, aqui cerca de 3,58 MHz |

A distinção `MREQ`/`IORQ` é a raiz da diferença entre memória e
portas: o mesmo número, 128, é um endereço de memória numa instrução
`LD` e a porta de vídeo numa instrução `OUT`. São espaços separados,
com decodificação separada — a porta `$80` e o endereço `$0080` não
têm nada um com o outro.

O sinal `WAIT` merece uma frase: dispositivos mais lentos que o
processador podem esticar um ciclo de leitura ou escrita segurando o
`WAIT`. Para o programador, o efeito é só tempo: a instrução demora
mais T do que a tabela promete. As contas de tempo do volume 2 são
as do processador; a máquina pode acrescentar espera em acessos
específicos, e é por isso que atraso calibrado se mede na máquina,
não só se calcula no papel.

## Capítulo 4 — Ciclos de máquina e tempo

Cada instrução se decompõe em **ciclos de máquina**: busca de
instrução, leitura de memória, escrita de memória, leitura ou
escrita de porta, reconhecimento de interrupção. Cada ciclo dura
alguns T:

| Ciclo | Duração típica |
|---|---:|
| busca do primeiro byte da instrução (M1, com refresh) | 4 T |
| leitura ou escrita de memória | 3 T |
| leitura ou escrita de porta | 4 T |
| busca de byte de prefixo ou de operando | 3–4 T |

Somando os ciclos, sai o tempo da instrução: `NOP` é só a busca, 4 T;
`LD A,(HL)` é busca mais leitura, 7 T; `CALL` empilha o retorno e
busca o endereço, 17 T. O volume 2 traz a tabela de tempos das
instruções essenciais.

Com o relógio a 3,58 MHz, as contas práticas são estas:

- 1 T ≈ 279 ns; 1000 T ≈ 0,28 ms; um milhão de T ≈ 0,28 s.
- Entre duas interrupções periódicas (367 por segundo) cabem cerca
  de 9750 T — o orçamento de tempo de um quadro de jogo que se
  sincroniza pela interrupção.
- Um laço de atraso de 26 T por volta, repetido 138 vezes, consome
  cerca de 1 ms: é a régua com que se calibram pausas.

A instrução `HALT` para o processador até a próxima interrupção,
consumindo o mínimo de energia e de barramento. Nesta máquina, com
a interrupção periódica ativa, `HALT` é um jeito limpo de esperar o
próximo tick sem girar em laço:

```asm
        ORG $3000
; Espera N interrupcoes periodicas (N na caixa postal).
; Pressupoe interrupcoes ligadas, como em modo BASIC.
        LD A,($2F00)
        OR A
        RET Z
        LD B,A
LACO:   HALT            ; dorme ate a interrupcao
        DJNZ LACO
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=1 TO 5
110 PRINT "TIC";I
120 POKE 12032,37:REM 37 ticks, cerca de um decimo de segundo
130 CALL 12288
140 NEXT
900 DATA 58,0,47,183,200,71,118,16,253,201,-1
```

Cinco TICs espaçados por 37 interrupções cada: cerca de meio segundo
no total. Comparado ao laço contado, o `HALT` tem a virtude de
esperar pelo relógio da máquina, não pela velocidade do laço — a
pausa não muda se o código ao redor mudar.

## Capítulo 5 — O mapa de memória e a decodificação

Dezesseis linhas de endereço, quatro faixas com dono:

| Faixa | Dono | Observações |
|---|---|---|
| `$0000`–`$3FFF` | RAM de 16 KiB | sistema, BASIC, programa, suas rotinas |
| `$4000`–`$7FFF` | — | sem memória nesta configuração |
| `$8000`–`$9FFF` | janela da memória de vídeo | visível para o processador conforme o bit 0 da porta `$80` |
| `$A000`–`$BFFF` | — | sem memória nesta configuração |
| `$C000`–`$FFFF` | ROM de 16 KiB | BASIC, jogos, monitor, tabela de saltos |

A **decodificação** é o circuito que, olhando os bits altos do
endereço, decide qual chip responde. Faixa sem dono é endereço que
ninguém responde: ler de lá devolve lixo de barramento, escrever não
guarda nada. Programa que salta para faixa vazia executa lixo — é
uma das formas de travar.

Dentro da RAM, a organização é convenção do software da ROM:

| Faixa | Conteúdo |
|---|---|
| `$0000`–`$00FF` | página zero: vetor de interrupção em `$0038`, sombras de porta, estado do bip em `$00F4`, sombra da porta de vídeo em `$00F5`, cor atual em `$00F6`, início/fim de bloco de fita em `$00FB`/`$00FD` |
| `$0100`–`$01FF` | sistema e modo de jogo: última tecla `$011B`, tecla apertada `$011D`, hooks `$0120` e `$0130`, sombra do mixer `$0150`, nome de fita `$018D` |
| `$0200`–`$02FF` | buffer de linha do editor; no modo de jogo, início do programa carregado por fita |
| `$0300`–`$03D4` | área do BASIC: vetor `USR` em `$0303`, acumulador float em `$03BF` |
| `$03D5` em diante | programa BASIC, variáveis, área livre, pilha e strings |

A página zero tem um papel especial no Z80: as instruções `RST`
saltam para endereços fixos dela (`$0000`, `$0008`, ..., `$0038`),
em um byte só. A ROM usa `$0038` como vetor da interrupção periódica
(modo IM 1) e o monitor `DEBUG` usa o `RST $30` (byte `$F7`) como
ponto de parada. Quem escreve código para esta máquina não usa `RST`
por conta própria: os vetores têm dono.

A **sombra** é o conceito que liga hardware e software: porta que
não pode ser lida de volta ganha uma cópia do valor em RAM, mantida
por quem escreve. A porta de vídeo `$80` tem sombra em `$00F5`; o
mixer do AY tem sombra em `$0150`. Mexer na porta sem atualizar a
sombra — ou na sombra sem gravar na porta — dessincroniza o que a
ROM pensa do estado da máquina, e o sintoma aparece longe da causa.

Uma rotina de diagnóstico que copia o estado visível do sistema para
a caixa postal, para o BASIC mostrar:

```asm
        ORG $3000
; Copia para a caixa postal: bip, sombra de video,
; ultima tecla, tecla apertada, sombra do mixer.
        LD A,($00F4)
        LD ($2F00),A
        LD A,($00F5)
        LD ($2F01),A
        LD A,($011B)
        LD ($2F02),A
        LD A,($011D)
        LD ($2F03),A
        LD A,($0150)
        LD ($2F04),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 CALL 12288
110 PRINT "BIP ";PEEK(12032);" VIDEO ";PEEK(12033)
120 PRINT "TECLA ";PEEK(12034);" APERTADA ";PEEK(12035)
130 PRINT "MIXER ";PEEK(12036)
900 DATA 58,244,0,50,0,47,58,245,0,50,1,47
910 DATA 58,27,1,50,2,47,58,29,1,50,3,47
920 DATA 58,80,1,50,4,47,201,-1
```

## Capítulo 6 — Portas: o espaço de entrada e saída

As instruções `IN` e `OUT` falam com portas, num espaço separado do
da memória. Nesta máquina, as portas que importam são poucas:

| Porta | Função |
|---|---|
| `$20` | AY-3-8910: selecionar registrador (escrita) |
| `$40` | AY-3-8910: ler o registrador selecionado |
| `$60` | AY-3-8910: escrever no registrador selecionado |
| `$80` | MC6847: modo de vídeo, paleta e janela da memória de vídeo |
| `$04`/`$05` | impressora: estado/strobe e dados |

A decodificação de portas costuma olhar só alguns bits do endereço,
de modo que uma mesma porta pode responder a vários números
aparentados. A regra prática é usar exatamente os números da tabela:
são os que a ROM usa e os que a documentação da coleção declara.

Do BASIC, `INP(porta)` lê e `OUT porta,valor` escreve. Ler é
inofensivo; escrever sem saber o que há do outro lado dessincroniza
a máquina — o exemplo clássico é escrever na porta de vídeo por fora
dos comandos gráficos, sem atualizar a sombra. A forma segura de
regravar a porta de vídeo a partir do BASIC é `OUT 128,PEEK(245)`,
que repõe o valor da sombra sem mudar o modo de tela.

### A porta de vídeo, bit a bit

| Bits | Função |
|---|---|
| 7 | 1 = modo gráfico |
| 4–2 | modo gráfico (entre eles, os de `GR`, `GR6`, `HGR`, `HGR2`) |
| 1 | paleta (CSS): 0 = paleta 1, 1 = paleta 2 |
| 0 | janela da memória de vídeo: 0 = visível para o processador |

Em `GR` e `GR6`, a janela já nasce aberta; em texto e nos modos de
alta resolução, não. O procedimento de quem escreve direto na
memória de vídeo é sempre o mesmo: limpar o bit 0 a partir da
sombra, escrever, restaurar a sombra ao sair. Trocar o bit 1 troca a
paleta da tela inteira sem redesenhar um ponto, porque a memória de
vídeo guarda índices de cor, não cores.

## Capítulo 7 — Vídeo: o MC6847 e a memória de imagem

O MC6847 é o chip que transforma bytes em imagem. Ele lê a memória
de vídeo continuamente, linha a linha, e produz o sinal de vídeo;
o processador escreve nessa mesma memória quando a janela está
aberta. Os dois dividem a memória sem se atrapalhar no uso normal —
é a escrita do processador que muda o desenho, e a leitura do chip
que o mostra.

Todos os modos têm **32 bytes por linha** e origem no canto superior
esquerdo, com y crescendo para baixo:

| Comando | Resolução | Cores | Bits por ponto | Bytes de imagem |
|---|---|---|---:|---:|
| texto | 32×16 células | — | 8 por célula | 512 |
| `GR` | 128×64 | 4 | 2 | 2048 |
| `GR6` | 128×192 | 4 | 2 | 6144 |
| `HGR` | 256×192 | preto/branco | 1 | 6144 |
| `HGR2` | 256×192 | preto/verde | 1 | 6144 |

(`GR6` e `HGR2` são comandos novos da ROM A; o `CIRCLE`, também
novo, desenha nos quatro modos gráficos.)

Nos modos coloridos, cada byte guarda quatro pontos de dois bits, o
da esquerda nos bits 7–6; o endereço do ponto (x, y) é
`$8000 + y*32 + x/4`. Nos monocromáticos, oito pontos por byte, o da
esquerda no bit 7; endereço `$8000 + y*32 + x/8`. O que a memória
guarda é o **índice** da cor (0 a 3): o bit de paleta da porta `$80`
decide, na hora de mostrar, se o índice 3 é vermelho (paleta 1:
verde, amarelo, azul, vermelho) ou laranja (paleta 2: bege, ciano,
magenta, laranja). Trocar de paleta não redesenha nada e muda tudo —
animação de graça, e o motivo de `COLOR=` e `COLOR2=` (este, novo
na ROM A) recolherem a tela inteira ao alternar.

No modo texto, cada célula guarda o código do caractere. Escrever
direto nas células, com a janela aberta, põe texto em qualquer
posição sem mover o cursor do BASIC — a base de molduras, placares
fixos e letreiros. O cuidado é o de sempre: abrir a janela a partir
da sombra, escrever, restaurar.

Ler a memória de vídeo também é possível, com a janela aberta: a
rotina abaixo devolve na caixa postal o código do caractere na
célula (0,0) da tela de texto.

```asm
        ORG $3000
        LD A,($00F5)
        AND $FE
        OUT ($80),A     ; janela aberta
        LD A,($8000)    ; primeira celula da tela de texto
        LD ($2F00),A
        LD A,($00F5)
        OUT ($80),A     ; janela como estava
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME:PRINT "FAROL"
110 CALL 12288
120 PRINT "PRIMEIRA CELULA: ";PEEK(12032);" ";CHR$(PEEK(12032))
900 DATA 58,245,0,230,254,211,128,58,0,128,50,0
910 DATA 47,58,245,0,211,128,201,-1
```

Resultado: 70 e a letra F. A tela, para o processador, é memória
como outra qualquer — só muda quem mais a lê.

## Capítulo 8 — Som, teclado e cassete: o AY-3-8910

O AY-3-8910 concentra três funções que, em outras máquinas, seriam
três circuitos: som, varredura do teclado e interface do cassete.
Ele tem 16 registradores internos, acessados pelo ritual de escolher
na porta `$20` e gravar na `$60` (ou ler na `$40`):

| Registradores | Função |
|---|---|
| 0/1, 2/3, 4/5 | período do tom dos canais A, B, C (12 bits cada) |
| 6 | período do ruído |
| 7 | mixer: abre/fecha tom e ruído por canal; direção das portas |
| 8, 9, 10 | volume dos canais (0 a 15, ou bit 4 para usar o envelope) |
| 11/12 | período do envelope |
| 13 | forma do envelope (escrever redispara o envelope) |
| 14, 15 | portas de entrada/saída: matriz do teclado e cassete |

O período é um divisor: quanto menor, mais agudo o tom; dobrar o
período desce uma oitava. O mixer trabalha em lógica invertida: bit
zerado é canal aberto — bits 0, 1, 2 para o tom dos canais A, B, C;
bits 3, 4, 5 para o ruído. A sombra do registrador 7 fica em
`$0150`, e a regra é alterar a sombra e gravar o valor dela, para
não desfazer a configuração de direção das portas que a ROM mantém
para teclado e cassete.

A matriz do teclado é varrida pela ROM através das portas do AY: o
resultado aparece em `$011B` (código da última tecla) e `$011D`
(tecla apertada), e pelos serviços KEY e KEY? da tabela de saltos.
O joystick está ligado em paralelo a uma linha da matriz e é lido
como tecla. Dois hooks em RAM são chamados a cada varredura: `JOB`
em `$0120` e `JOBM` em `$0130` (o do cursor piscante). Instalar hook
próprio é gravar um salto para a sua rotina no lugar, preservando
registradores, terminando com `RET` e encadeando o hook anterior, se
havia um.

Como a seleção de registrador do AY é só de escrita — não há como
ler qual estava selecionado —, sequências próprias no chip pedem
interrupções desligadas (`DI` ... `EI`): a rotina de música da ROM,
chamada pela interrupção periódica, também escreve no AY e termina
com o registrador 7 selecionado. Sem a proteção, a interrupção pode
entrar entre o escolher e o gravar, e o valor cai no registrador
errado.

## Capítulo 9 — Interrupções

Interromper é desviar à força: o hardware pede, o processador
termina a instrução corrente, empilha o PC, salta para a rotina de
atendimento e, ao fim dela, retoma de onde parou. O Z80 tem dois
pedidos:

- **INT**, mascarável: só é aceito se as interrupções estiverem
  ligadas (`EI`); `DI` as desliga. O modo decide o destino: IM 0
  executa uma instrução fornecida pelo dispositivo; IM 1 salta para
  `$0038`; IM 2 salta por uma tabela de vetores apontada pelo
  registrador I.
- **NMI**, não mascarável: é sempre aceito e salta para `$0066`.
  Serve a eventos que não podem esperar; nesta máquina, o trabalho
  periódico é do INT, e o NMI não faz parte do uso documentado da
  coleção.

Nesta máquina, a interrupção periódica — cerca de 367 vezes por
segundo — trabalha em **IM 1**: salta para `$0038`, onde a ROM
instala um salto para a sua rotina de música, que avança os três
canais de som e volta com `EI` e `RETI`. Para código próprio rodar
nesse ritmo — contador de tempo, animação, leitura de teclado de
jogo — há dois caminhos:

1. **Encadear**: apontar o vetor `$0038` para a sua rotina, que faz
   o trabalho dela e salta para a rotina da ROM. A música continua.
2. **Substituir**: apontar para a sua rotina e não chamar a da ROM.
   A música para de avançar; em jogo próprio, costuma ser o
   desejado.

Regras que não se negociam: preserve todo registrador que tocar,
termine com `EI` e `RETI`, seja breve — a interrupção rouba tempo do
programa principal 367 vezes por segundo — e troque o vetor com
`DI`, para a interrupção não cair no meio de um salto pela metade.
Voltar ao BASIC com a interrupção própria instalada é legítimo (o
contador continua), mas o `SOUND` deixa de avançar notas se a rotina
da ROM não for encadeada; restaure o vetor original ao terminar.

`DI` e `EI` também protegem sequências curtas que não podem ser
cortadas — a escrita no AY é o exemplo do Capítulo 8. Não deixe as
interrupções desligadas por tempo longo: música, cursor e o que
mais depender do tick congela junto, e um `HALT` com interrupções
desligadas espera para sempre.

## Capítulo 10 — Reset, modo de jogo e o monitor

Ao ser reinicializado, o processador começa com PC em zero e
interrupções desligadas; o programa de partida da ROM inicializa o
sistema — variáveis, vetores, sombras, hooks, tela — e entrega o
controle ao BASIC. O bip de tecla nasce ligado; o espaço de strings
nasce com 512 bytes; o vetor `USR` nasce sem rotina instalada, e
chamá-lo assim dá erro, como deve ser.

O **modo de jogo** é a outra forma de a máquina trabalhar: o `TLOAD`
carrega um bloco de código de fita, coloca o programa a partir de
`$0200`, com variáveis na página `$0100`–`$01FF`, pilha no início
dessa área e a tabela de saltos em `$C000` como biblioteca de
serviços — teclado, impressão, fita, bip. Quem escreve jogo completo
escreve para esse modo; quem acelera um programa BASIC fica no
`CALL` e na caixa postal. O comando novo da ROM A `TSAVE` grava o
bloco no formato que o `TLOAD` lê.

O monitor `DEBUG`, residente na ROM, é a bancada de exame do
hardware pelo software: mostrar e alterar memória, preencher, mover,
ver registradores, executar com pontos de parada — tudo em
hexadecimal, sem proteção. Ele existe porque, numa máquina em que o
programador fala direto com o hardware, a ferramenta de olhar a
memória é tão básica quanto o editor de BASIC.

## Capítulo 11 — Medir: orçamento de tempo e gargalos

Saber o hardware é, no fim, saber onde o tempo vai. Três contas
resolvem a maioria das dúvidas práticas:

**Orçamento de quadro.** Sincronizado pela interrupção periódica, um
quadro tem cerca de 9750 T. Desenhar um sprite alinhado de 8 linhas
custa algumas centenas de T; preencher a tela gráfica inteira
(6144 bytes) com laço simples custa dezenas de milhares — vários
quadros. É por isso que animação boa apaga e redesenha só o que
mudou, e por isso retângulo alinhado ao byte, cópia de bloco com
`LDIR` e desenho por XOR são as ferramentas do Capítulo 3 das
aplicações.

**Custo do laço.** Num laço apertado, quem manda é o corpo: contar
os T de cada instrução do corpo e multiplicar pelas voltas dá o
tempo, com precisão suficiente para decidir entre duas
implementações. O volume 2 traz os tempos; a regra prática é que
endereço e limite fora do laço, contador em `B` com `DJNZ` e
ponteiro em `HL` são o desenho barato padrão.

**Medir em vez de adivinhar.** Quando a conta não fecha com a
sensação, meça: conte interrupções durante a operação (a rotina do
Capítulo 4 espera ticks; um contador instalado na interrupção conta
ticks enquanto o programa trabalha) ou repita a operação mil vezes e
cronometre. Hardware se conhece medindo; tabela de tempos é o mapa,
não o território.

## Capítulo 12 — Periféricos: impressora e cassete

Dois periféricos completam o retrato do hardware, e ambos aparecem
ao programador como portas e serviços, não como circuitos.

**Impressora.** As portas `$04` e `$05` comandam a interface
paralela: dados numa, estado e strobe na outra — o bit 0 do estado
indica impressora ocupada. Do BASIC, `PR#0` manda a saída só para a
tela, `PR#1` só para a impressora e `PR#2` para as duas; `PRINT` e
`LIST` seguem o destino escolhido, e o destino volta sozinho para a
tela quando o prompt reaparece. Em linguagem de máquina, imprimir é
esperar o estado liberar, gravar o byte de dados e pulsar o strobe —
ou, mais simples e seguro, usar o serviço de impressão da ROM, que
já cuida do protocolo e dos códigos de controle. Ler o estado sem
imprimir é inofensivo:

```asm
        ORG $3000
; Le o estado da impressora para a caixa postal.
        IN A,($04)
        LD ($2F00),A
        RET
```

```basic
10 CLEAR 256,12031
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 CALL 12288
110 PRINT "ESTADO DA IMPRESSORA: ";PEEK(12032)
900 DATA 219,4,50,0,47,201,-1
```

O bit 0 ligado indica impressora ocupada; sem impressora ligada, o
valor lido depende do circuito de entrada e não deve ser
interpretado como estado de verdade. É a diferença entre ler uma
porta e confiar nela.

**Cassete.** A interface do gravador passa pelas portas do AY e pela
rotina de fita da ROM. O formato de bloco guarda nome (área em
`$018D`, até 14 caracteres), endereço de carga, dados e conferência;
o serviço CAS_SAVE, em `$C012`, grava o bloco descrito pelo início
em `$00FB` e pelo fim em `$00FD`, e o CAS_DATA, em `$C015`, lê. Do
BASIC, `SAVE`/`LOAD` guardam o programa, e o comando novo da ROM A
`TSAVE` grava um trecho de memória no formato que o `TLOAD` lê e
executa em modo de jogo.

Para o programador, três fatos de hardware importam. Primeiro: a
fita é sequencial e lenta — bloco se lê do começo, e reler é
rebobinar. Segundo: a leitura é analógica na origem, e ruído vira
byte errado; por isso todo formato sério de bloco carrega
conferência, e programa que lê dados confere antes de aceitar.
Terceiro: durante a gravação e a leitura, o tempo é da fita — a ROM
comanda o ritmo com precisão, e código próprio não deve interromper
o processo com esperas longas de interrupções desligadas.

## Apêndice C — Exercícios

1. Calcule quantos T cabem em um segundo de relógio e quantos
   quadros de interrupção periódica há nesse segundo. Confira com os
   números do Capítulo 4.
2. Um laço de 40 T por volta roda 512 voltas. Quanto tempo consome?
   E se o corpo cair para 17 T?
3. Explique, com os sinais do Capítulo 3, por que a porta `$80` e o
   endereço `$0080` não se confundem.
4. A tela está em `GR6` e o programa quer escrever na memória de
   vídeo. A janela está aberta ou fechada? E em modo texto?
5. Por que a sequência de escrita no AY pede `DI`/`EI`, e o que
   exatamente pode dar errado sem isso?
6. Um programa instala a sua rotina de interrupção substituindo a da
   ROM e volta ao BASIC. O que deixa de funcionar, e como o programa
   deveria sair?

**Respostas comentadas.** 1) Cerca de 3,58 milhões de T e 367
quadros. 2) 20480 T, cerca de 5,7 ms; com 17 T por volta, 8704 T,
cerca de 2,4 ms — menos da metade, sem mudar a contagem de voltas.
3) `MREQ` e `IORQ` separam os espaços: instrução de memória ativa
um, instrução de porta ativa o outro, e a decodificação responde a
sinais diferentes. 4) No `GR6`, aberta; em texto, fechada — abrir a
partir da sombra, escrever, restaurar. 5) A seleção de registrador
não pode ser lida de volta; a interrupção de música pode trocar a
seleção entre o escolher e o gravar, e o valor cai no registrador
errado. 6) O `SOUND` para de avançar notas; o programa deve
restaurar o vetor original ao sair, ou encadear com a rotina da ROM
desde o início.

## Capítulo 13 — Uma instrução por dentro

Para amarrar sinais, ciclos e tempo, acompanhe uma instrução comum
do começo ao fim: `CALL $C006`, a chamada ao serviço de teclado, em
três bytes — `$CD`, `$06`, `$C0`.

1. **Busca (M1, 4 T).** O PC aponta para a instrução; o processador
   põe o endereço no barramento, ativa `MREQ` e `RD`, lê `$CD` e
   avança o PC. No mesmo ciclo, o registrador R avança e o endereço
   de refresh sai pelo barramento com `RFSH` ativo.
2. **Leitura do operando baixo (3 T).** Lê `$06`, o byte menor do
   destino, e avança o PC.
3. **Leitura do operando alto (3 T).** Lê `$C0` e avança o PC, que
   agora aponta para a instrução seguinte — o endereço de retorno.
4. **Escrita do retorno alto na pilha (3 T).** O SP diminui de um e
   o byte alto do retorno é gravado com `MREQ` e `WR`.
5. **Escrita do retorno baixo (3 T).** O SP diminui de novo e o byte
   baixo é gravado. A pilha guarda o retorno com o byte menor no
   endereço menor, como toda palavra nesta máquina.
6. **Salto.** O PC recebe `$C006` e a próxima busca já é a primeira
   instrução do serviço, na ROM.

Total: 17 T, cerca de 4,7 microssegundos. O `RET` do serviço faz o
caminho inverso em 10 T: busca, duas leituras da pilha e o salto de
volta. Quem entende esse passeio entende por que chamada custa mais
que desvio, por que pilha desequilibrada salta para o valor guardado
e por que o byte menor primeiro não é capricho: é a ordem em que o
hardware lê e escreve palavras, do operando à pilha.

O mesmo passeio, com `IORQ` no lugar de `MREQ`, é uma instrução de
porta; com o reconhecimento de interrupção no lugar da busca, é a
entrada da rotina de música. O processador tem poucos movimentos
elementares — buscar, ler, escrever, empilhar, saltar — e todo o
resto é combinação deles, comandada pela unidade de controle.

## Apêndice A — Tabelas de referência rápida

**Memória:** RAM `$0000`–`$3FFF`; janela de vídeo `$8000`–`$9FFF`
(bit 0 da porta `$80`); ROM `$C000`–`$FFFF`, tabela de saltos em
`$C000`. Página zero: vetor de interrupção `$0038`, bip `$00F4`,
sombra de vídeo `$00F5`, cor `$00F6`, bloco de fita
`$00FB`/`$00FD`. Sistema: tecla `$011B`/`$011D`, hooks
`$0120`/`$0130`, sombra do mixer `$0150`, nome de fita `$018D`.
BASIC: vetor `USR` `$0303`, FAC `$03BF`.

**Portas:** AY selecionar `$20`, ler `$40`, gravar `$60`; vídeo
`$80` (bit 7 gráfico, bits 4–2 modo, bit 1 paleta, bit 0 janela);
impressora `$04`/`$05`.

**Vetores de serviço mais usados:** `$C006` KEY, `$C009` KEY?,
`$C00C` PUTCHAR, `$C012` CAS_SAVE, `$C015` CAS_DATA, `$C018`
PRINT_STR, `$C021` HOME, `$C027` KEY_SCAN, `$C048` DELAY, `$C060`
BEEP. Chame sempre pelo vetor.

**Relógio:** cerca de 3,58 MHz; 1 T ≈ 279 ns; interrupção periódica
cerca de 367 por segundo, cerca de 9750 T entre ticks.

## Apêndice B — Glossário de hardware

- **Barramento** — conjunto de linhas que transporta endereços,
  dados ou controle entre o processador e o resto da máquina.
- **Ciclo de máquina** — passo elementar de uma instrução: busca,
  leitura, escrita, porta.
- **Decodificação** — circuito que decide qual chip responde a cada
  faixa de endereço ou porta.
- **Hook** — endereço em RAM com um salto que a ROM chama em
  momentos definidos e que o programa pode redirecionar.
- **Janela** — faixa de endereços que mostra um chip conforme um bit
  de porta; aqui, a memória de vídeo em `$8000`.
- **Mixer** — registrador 7 do AY, que abre e fecha tom e ruído de
  cada canal.
- **Paleta** — conjunto de cores que os índices da memória de vídeo
  representam; o bit 1 da porta `$80` escolhe entre as duas.
- **Sombra** — cópia em RAM do valor de uma porta que não pode ser
  lida de volta.
- **T** — um ciclo de relógio; a unidade de tempo das instruções.
- **Tick** — cada ocorrência da interrupção periódica.
