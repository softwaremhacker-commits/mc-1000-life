# 40 Rotinas em Linguagem de Máquina para o MC-1000A

Preparado por Marcelo Coelho Silva

Quarenta rotinas curtas em assembly Z80, escritas para o CCE MC-1000
com a ROM A (MC-1000A), prontas para chamar de um programa BASIC.
Cada rotina vem com objetivo, interface, listagem comentada e um
programa BASIC completo que a carrega na memória e a executa. As
listagens também estão em arquivos `.asm` separados, um por rotina,
na pasta `40-rotinas-mc1000a/`, para quem preferir montar com o seu
montador e carregar o binário por fita.

## A convenção de chamada

Todas as rotinas usam a mesma caixa postal, para que o BASIC não
precise saber nada de registradores:

| Endereço | Uso |
|---:|---|
| 12032 (`$2F00`) | caixa postal: parâmetros de entrada e resultados, conforme a interface de cada rotina |
| 12288 (`$3000`) | onde a rotina é carregada e chamada com `CALL 12288` |
| 12544 (`$3100`) | buffer de trabalho para textos e blocos dos exemplos |
| 12800 (`$3200`) | segundo buffer, quando o exemplo precisa de dois |

Valores de 16 e 32 bits entram e saem com o byte menos significativo
primeiro, como o Z80 guarda palavras na memória. Para gravar 1000 na
caixa postal: `POKE 12032,232:POKE 12033,3` (1000 = 3×256 + 232).
Para ler de volta: `PEEK(12032)+256*PEEK(12033)`.

O carregador de cada exemplo começa com `CLEAR 256,12031`, que fixa o
teto de memória do BASIC logo abaixo da caixa postal. Assim o
interpretador não usa aquela área para variáveis nem para strings, e
a rotina fica a salvo enquanto o programa roda. Sem essa proteção,
um programa BASIC grande acabaria escrevendo por cima da rotina.

## Relocação

Por dentro, cada rotina só usa desvios relativos (`JR` e `DJNZ`) para
os seus próprios rótulos: o código pode ser carregado em outro
endereço sem remontar. O que não muda de lugar é a caixa postal
(`$2F00`), os endereços da ROM chamados pelas rotinas de teclado,
tela, som e fita, e as áreas de trabalho declaradas na interface.
Quem quiser outra caixa postal troca os endereços `$2Fxx` na listagem
e remonta — é uma troca mecânica.

## Registradores destruídos

Cada rotina declara os registradores que destrói. A regra prática:
depois de um `CALL 12288`, não confie em nenhum registrador; confie
na caixa postal. Quem chama de outra rotina em linguagem de máquina
e precisa preservar valores deve empilhá-los antes com `PUSH` e
recuperá-los depois com `POP`.

## Como ler as listagens

Os comentários à direita explicam o porquê de cada trecho, não só o
quê. Números com `$` são hexadecimais. Rótulos como `LACO`, `FIM` e
`PROXIMO` são locais a cada rotina. O tamanho em bytes de cada uma
aparece no cabeçalho da seção — repare como quase tudo cabe em menos
de cem bytes, e várias rotinas úteis cabem em menos de trinta.

## Índice das rotinas


### Aritmética (rotinas 1 a 9)

- 1. Soma de 16 bits
- 2. Subtração de 16 bits
- 3. Soma de 32 bits
- 4. Negação de 32 bits (complemento de dois)
- 5. Multiplicação 8 × 8 → 16 bits
- 6. Multiplicação 16 × 16 → 32 bits
- 7. Divisão 16 ÷ 16 bits
- 8. Divisão 32 ÷ 16 bits
- 9. Raiz quadrada inteira de 16 bits

### Conversões (rotinas 10 a 15)

- 10. Binário de 16 bits → texto decimal
- 11. Texto decimal → binário de 16 bits
- 12. Byte → dois caracteres hexadecimais
- 13. Dois caracteres hexadecimais → byte
- 14. BCD → binário
- 15. Binário → BCD

### Textos, blocos, ordenação e busca (rotinas 16 a 25)

- 16. Texto em maiúsculas
- 17. Comprimento de texto terminado em zero
- 18. Copiar bloco de memória
- 19. Preencher bloco com um byte
- 20. Comparar dois textos
- 21. Buscar um byte num bloco
- 22. Contar ocorrências de um byte
- 23. Inverter um bloco no lugar
- 24. Ordenar bytes (bolha)
- 25. Busca binária em bytes ordenados

### Integridade, embaralhamento, acaso e tempo (rotinas 26 a 30)

- 26. Checksum de um bloco
- 27. CRC-16 de um bloco
- 28. Cifra XOR com chave móvel
- 29. Número pseudoaleatório de 16 bits
- 30. Atraso aproximado em milissegundos

### Teclado e tela de texto (rotinas 31 a 36)

- 31. Esperar uma tecla
- 32. Tecla sem esperar
- 33. Imprimir texto terminado em zero
- 34. Limpar a tela de texto
- 35. Caractere numa posição da tela de texto
- 36. Rolar a tela de texto uma linha

### Gráficos, som e fita (rotinas 37 a 40)

- 37. Ponto colorido no modo GR6
- 38. Linha horizontal no modo GR6
- 39. Nota direta no AY-3-8910
- 40. Gravar um bloco em fita

## Antes de começar

Digite um exemplo inteiro, rode com `RUN` e confira o resultado
esperado indicado no fim da seção. Depois mude os valores dos
`POKE`s e rode de novo: é assim que a interface de cada rotina se
fixa. As rotinas de tela gráfica (37 e 38) pressupõem o modo `GR6`
ativado pelo próprio exemplo; a de fita (40) pede o gravador
preparado antes da chamada.


---

# Aritmética


## Rotina 1 — Soma de 16 bits

**Objetivo.** Somar dois valores sem sinal de 16 bits e guardar o resultado, com o vai-um separado para quem quiser encadear somas maiores.

**Interface.** Entrada: palavra em 12032 e palavra em 12034. Saída: soma (módulo 65536) em 12036 e vai-um (0 ou 1) em 12038.

**Destrói:** AF, DE, HL. **Tamanho:** 20 bytes. **Arquivo:** `40-rotinas-mc1000a/01-soma16.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; primeiro valor
        LD DE,($2F02)   ; segundo valor
        ADD HL,DE       ; soma; carry = vai-um
        LD ($2F04),HL   ; guarda a soma
        LD A,0
        JR NC,FIM       ; sem vai-um, A fica 0
        INC A           ; com vai-um, A vira 1
FIM:    LD ($2F06),A    ; guarda o vai-um
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,232:POKE 12033,3:REM 1000
110 POKE 12034,210:POKE 12035,4:REM 1234
120 CALL 12288
130 PRINT PEEK(12036)+256*PEEK(12037);PEEK(12038)
900 DATA 42,0,47,237,91,2,47,25,34,4,47,62
910 DATA 0,48,1,60,50,6,47,201,-1
```

Resultado esperado: 2234 e vai-um 0. Com 60000 + 10000, a soma guardada é 4464 e o vai-um é 1.


## Rotina 2 — Subtração de 16 bits

**Objetivo.** Subtrair um valor de 16 bits de outro, sinalizando empréstimo quando o resultado "passa do zero".

**Interface.** Entrada: minuendo em 12032, subtraendo em 12034. Saída: diferença módulo 65536 em 12036 e empréstimo (0 ou 1) em 12038.

**Destrói:** AF, DE, HL. **Tamanho:** 22 bytes. **Arquivo:** `40-rotinas-mc1000a/02-subtrai16.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; minuendo
        LD DE,($2F02)   ; subtraendo
        OR A            ; limpa o carry antes do SBC
        SBC HL,DE       ; HL = HL - DE; carry = emprestimo
        LD ($2F04),HL
        LD A,0
        JR NC,FIM
        INC A
FIM:    LD ($2F06),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,0:POKE 12033,0:REM 0
110 POKE 12034,1:POKE 12035,0:REM 1
120 CALL 12288
130 PRINT PEEK(12036)+256*PEEK(12037);PEEK(12038)
900 DATA 42,0,47,237,91,2,47,183,237,82,34,4
910 DATA 47,62,0,48,1,60,50,6,47,201,-1
```

Resultado esperado: 65535 com empréstimo 1 — é a aritmética módulo 65536 trabalhando, não um erro.


## Rotina 3 — Soma de 32 bits

**Objetivo.** Somar dois inteiros de 32 bits byte a byte, propagando o vai-um com ADC — o padrão para qualquer largura maior.

**Interface.** Entrada: 4 bytes em 12032 e 4 bytes em 12036 (byte menos significativo primeiro). Saída: 4 bytes em 12040 (o primeiro operando é sobrescrito durante a conta).

**Destrói:** AF, B, DE, HL. **Tamanho:** 31 bytes. **Arquivo:** `40-rotinas-mc1000a/03-soma32.asm`.

```asm
        ORG $3000
LD HL,$2F00     ; aponta para o primeiro numero
        LD DE,$2F04     ; aponta para o segundo
        LD B,4          ; quatro bytes
        OR A            ; carry inicial = 0
LACO:   LD A,(DE)       ; byte do segundo
        ADC A,(HL)      ; soma com o vai-um anterior
        LD (HL),A       ; resultado sobre o primeiro numero
        INC HL
        INC DE
        DJNZ LACO       ; DJNZ nao mexe no carry
        LD HL,$2F08     ; destino final da soma
        LD DE,$2F00     ; onde ela ficou
        LD B,4
COPIA:  LD A,(DE)
        LD (HL),A
        INC HL
        INC DE
        DJNZ COPIA
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM 1000000 + 2000000, byte baixo primeiro
110 POKE 12032,64:POKE 12033,66:POKE 12034,15:POKE 12035,0
120 POKE 12036,128:POKE 12037,132:POKE 12038,30:POKE 12039,0
130 CALL 12288
140 S=0:FOR I=3 TO 0 STEP -1:S=S*256+PEEK(12040+I):NEXT
150 PRINT S
900 DATA 33,0,47,17,4,47,6,4,183,26,142,119
910 DATA 35,19,16,249,33,8,47,17,0,47,6,4
920 DATA 26,119,35,19,16,250,201,-1
```

Resultado esperado: 3000000. Atenção: a rotina sobrescreve o primeiro operando durante a conta; o exemplo lê só o resultado final. O vai-um final não é guardado nesta versão enxuta — some-o você com ADC no último byte se precisar dele.


## Rotina 4 — Negação de 32 bits (complemento de dois)

**Objetivo.** Trocar o sinal de um inteiro de 32 bits em complemento de dois: inverter todos os bits e somar 1.

**Interface.** Entrada e saída: 4 bytes em 12032, negados no próprio lugar.

**Destrói:** AF, B, HL. **Tamanho:** 16 bytes. **Arquivo:** `40-rotinas-mc1000a/04-nega32.asm`.

```asm
        ORG $3000
LD HL,$2F00
        LD B,4
        OR A            ; carry = 0 para o primeiro ADC
        SCF             ; carry = 1: e o "+1" da negacao
LACO:   LD A,(HL)
        CPL             ; inverte o byte
        ADC A,0         ; soma o carry (1 na primeira volta)
        LD (HL),A
        INC HL
        DJNZ LACO
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,1:POKE 12033,0:POKE 12034,0:POKE 12035,0
110 CALL 12288
120 FOR I=0 TO 3:PRINT PEEK(12032+I);:NEXT:PRINT
900 DATA 33,0,47,6,4,183,55,126,47,206,0,119
910 DATA 35,16,248,201,-1
```

Resultado esperado: 255 255 255 255, que é o -1 em 32 bits. Negar duas vezes devolve o valor original; negar zero devolve zero.


## Rotina 5 — Multiplicação 8 × 8 → 16 bits

**Objetivo.** Multiplicar dois bytes pelo método desloca-e-soma: 8 voltas, somando o multiplicando quando o bit do multiplicador é 1.

**Interface.** Entrada: byte em 12032 e byte em 12033. Saída: produto de 16 bits em 12034.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 30 bytes. **Arquivo:** `40-rotinas-mc1000a/05-multiplica8.asm`.

```asm
        ORG $3000
LD A,(12032)    ; multiplicador (endereco decimal tambem vale)
        LD C,A
        LD A,(12033)    ; multiplicando
        LD E,A
        LD D,0          ; DE = multiplicando estendido
        LD HL,0         ; produto parcial
        LD B,8          ; oito bits
LACO:   SRL C           ; bit do multiplicador cai no carry
        JR NC,PULA      ; bit 0: nao soma
        ADD HL,DE
PULA:   SLA E           ; multiplicando dobra a cada volta
        RL D
        DJNZ LACO
        LD ($2F02),HL   ; produto em 12034
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,37:POKE 12033,41
110 CALL 12288
120 PRINT PEEK(12034)+256*PEEK(12035)
900 DATA 58,0,47,79,58,1,47,95,22,0,33,0
910 DATA 0,6,8,203,57,48,1,25,203,35,203,18
920 DATA 16,245,34,2,47,201,-1
```

Resultado esperado: 1517. Repare no `LD A,(12032)`: o montador aceita decimal; no texto usamos hexadecimal por costume, não por obrigação.


## Rotina 6 — Multiplicação 16 × 16 → 32 bits

**Objetivo.** Multiplicar dois valores de 16 bits com acumulador de 32 bits na própria caixa postal, sem registrador índice.

**Interface.** Entrada: palavras em 12032 e 12034. Saída: produto de 32 bits em 12036. Áreas de trabalho: 12044 a 12048.

**Destrói:** AF, BC, HL. **Tamanho:** 91 bytes. **Arquivo:** `40-rotinas-mc1000a/06-multiplica16.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; multiplicando
        LD ($2F08),HL   ; copia para a area de trabalho
        LD HL,0
        LD ($2F0A),HL   ; metade alta do multiplicando = 0
        LD ($2F04),HL   ; acumulador zerado
        LD ($2F06),HL
        LD BC,($2F02)   ; multiplicador
        LD A,16
        LD ($2F0C),A    ; contador de voltas
LACO:   SRL B           ; proximo bit do multiplicador
        RR C
        JR NC,DESLOCA   ; bit 0: so desloca
        LD A,($2F04)    ; soma 32 bits: acumulador += trabalho
        LD HL,$2F08
        ADD A,(HL)
        LD ($2F04),A
        LD A,($2F05)
        INC HL
        ADC A,(HL)
        LD ($2F05),A
        LD A,($2F06)
        INC HL
        ADC A,(HL)
        LD ($2F06),A
        LD A,($2F07)
        INC HL
        ADC A,(HL)
        LD ($2F07),A
DESLOCA: LD HL,$2F08    ; trabalho dobra (desloca 32 bits)
        SLA (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        LD A,($2F0C)
        DEC A
        LD ($2F0C),A
        JR NZ,LACO
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,232:POKE 12033,3:REM 1000
110 POKE 12034,232:POKE 12035,3:REM 1000
120 CALL 12288
130 S=0:FOR I=3 TO 0 STEP -1:S=S*256+PEEK(12036+I):NEXT
140 PRINT S
900 DATA 42,0,47,34,8,47,33,0,0,34,10,47
910 DATA 34,4,47,34,6,47,237,75,2,47,62,16
920 DATA 50,12,47,203,56,203,25,48,34,58,4,47
930 DATA 33,8,47,134,50,4,47,58,5,47,35,142
940 DATA 50,5,47,58,6,47,35,142,50,6,47,58
950 DATA 7,47,35,142,50,7,47,33,8,47,203,38
960 DATA 35,203,22,35,203,22,35,203,22,58,12,47
970 DATA 61,50,12,47,32,193,201,-1
```

Resultado esperado: 1000000. É a rotina mais longa do conjunto de aritmética — e mesmo assim cabe em pouco mais de 80 bytes.


## Rotina 7 — Divisão 16 ÷ 16 bits

**Objetivo.** Dividir sem sinal pelo método restaurador: desloca o resto, tenta subtrair o divisor e anota o bit do quociente.

**Interface.** Entrada: dividendo em 12032, divisor em 12034. Saída: quociente em 12036, resto em 12038, erro em 12040 (1 = divisor zero). Trabalho em 12042.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 103 bytes. **Arquivo:** `40-rotinas-mc1000a/07-divide16.asm`.

```asm
        ORG $3000
LD DE,($2F02)   ; divisor
        LD A,D
        OR E
        JR NZ,OK
        LD HL,($2F00)   ; divisor zero: resto = dividendo
        LD ($2F06),HL
        LD HL,$FFFF     ; quociente = $FFFF
        LD ($2F04),HL
        LD A,1
        LD ($2F08),A    ; sinaliza o erro
        RET
OK:     XOR A
        LD ($2F08),A    ; sem erro
        LD HL,0
        LD ($2F0A),HL   ; resto parcial = 0
        LD HL,($2F00)   ; dividendo
        LD BC,0         ; quociente
        LD A,16
        LD ($2F0C),A
LACO:   SLA C           ; abre espaco para o proximo bit
        RL B
        SLA L           ; bit do dividendo...
        RL H
        LD A,($2F0A)    ; ...entra no resto parcial
        RLA
        LD ($2F0A),A
        LD A,($2F0B)
        RLA
        LD ($2F0B),A
        PUSH HL         ; guarda o dividendo deslocado
        LD HL,($2F0A)
        OR A
        SBC HL,DE       ; resto - divisor
        JR C,NAOSUB     ; nao coube: bit do quociente fica 0
        LD ($2F0A),HL   ; coube: guarda o novo resto
        INC C           ; bit do quociente = 1
NAOSUB: POP HL
        LD A,($2F0C)
        DEC A
        LD ($2F0C),A
        JR NZ,LACO
        LD ($2F04),BC   ; quociente
        LD HL,($2F0A)
        LD ($2F06),HL   ; resto
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,232:POKE 12033,3:REM 1000
110 POKE 12034,7:POKE 12035,0:REM divisor 7
120 CALL 12288
130 PRINT PEEK(12036)+256*PEEK(12037);PEEK(12038)+256*PEEK(12039);PEEK(12040)
900 DATA 237,91,2,47,122,179,32,18,42,0,47,34
910 DATA 6,47,33,255,255,34,4,47,62,1,50,8
920 DATA 47,201,175,50,8,47,33,0,0,34,10,47
930 DATA 42,0,47,1,0,0,62,16,50,12,47,203
940 DATA 33,203,16,203,37,203,20,58,10,47,23,50
950 DATA 10,47,58,11,47,23,50,11,47,229,42,10
960 DATA 47,183,237,82,56,4,34,10,47,12,225,58
970 DATA 12,47,61,50,12,47,32,211,237,67,4,47
980 DATA 42,10,47,34,6,47,201,-1
```

Resultado esperado: quociente 142, resto 6, erro 0 (142×7+6 = 1000).


## Rotina 8 — Divisão 32 ÷ 16 bits

**Objetivo.** A mesma ideia da rotina 7 com dividendo de 32 bits e resto parcial de 24 bits, para o caso em que o divisor passa de 32767.

**Interface.** Entrada: dividendo de 4 bytes em 12032, divisor em 12036. Saída: quociente de 4 bytes em 12038, resto em 12042, erro em 12044. Trabalho em 12046.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 144 bytes. **Arquivo:** `40-rotinas-mc1000a/08-divide32.asm`.

```asm
        ORG $3000
LD HL,($2F04)   ; divisor
        LD A,H
        OR L
        JR NZ,OK
        LD A,1
        LD ($2F0C),A    ; erro: divisor zero
        RET
OK:     XOR A
        LD ($2F0C),A
        LD ($2F0E),A    ; resto parcial de 3 bytes = 0
        LD ($2F0F),A
        LD ($2F10),A
        LD HL,0
        LD ($2F06),HL   ; quociente = 0
        LD ($2F08),HL
        LD A,32
        LD ($2F11),A    ; 32 voltas
LACO:   LD HL,$2F06     ; quociente desloca para a esquerda
        SLA (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        LD HL,$2F00     ; dividendo desloca; bit sai pelo carry
        SLA (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        INC HL
        RL (HL)
        LD A,($2F0E)    ; bit entra no resto parcial
        RLA
        LD ($2F0E),A
        LD A,($2F0F)
        RLA
        LD ($2F0F),A
        LD A,($2F10)
        RLA
        LD ($2F10),A
        LD HL,$2F04     ; tenta resto - divisor (24 bits)
        LD A,($2F0E)
        SUB (HL)
        LD D,A
        INC HL
        LD A,($2F0F)
        SBC A,(HL)
        LD E,A
        LD A,($2F10)
        SBC A,0
        JR C,NAOSUB     ; nao coube
        LD ($2F10),A    ; coube: grava o novo resto
        LD A,D
        LD ($2F0E),A
        LD A,E
        LD ($2F0F),A
        LD A,($2F06)    ; bit do quociente = 1
        INC A
        LD ($2F06),A
NAOSUB: LD A,($2F11)
        DEC A
        LD ($2F11),A
        JR NZ,LACO
        LD HL,($2F0E)
        LD ($2F0A),HL   ; resto final
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 REM 1000000 / 7
110 POKE 12032,64:POKE 12033,66:POKE 12034,15:POKE 12035,0
120 POKE 12036,7:POKE 12037,0
130 CALL 12288
140 S=0:FOR I=3 TO 0 STEP -1:S=S*256+PEEK(12038+I):NEXT
150 PRINT S;PEEK(12042)+256*PEEK(12043);PEEK(12044)
900 DATA 42,4,47,124,181,32,6,62,1,50,12,47
910 DATA 201,175,50,12,47,50,14,47,50,15,47,50
920 DATA 16,47,33,0,0,34,6,47,34,8,47,62
930 DATA 32,50,17,47,33,6,47,203,38,35,203,22
940 DATA 35,203,22,35,203,22,33,0,47,203,38,35
950 DATA 203,22,35,203,22,35,203,22,58,14,47,23
960 DATA 50,14,47,58,15,47,23,50,15,47,58,16
970 DATA 47,23,50,16,47,33,4,47,58,14,47,150
980 DATA 87,35,58,15,47,158,95,58,16,47,222,0
990 DATA 56,18,50,16,47,122,50,14,47,123,50,15
1000 DATA 47,58,6,47,60,50,6,47,58,17,47,61
1010 DATA 50,17,47,32,159,42,14,47,34,10,47,201
1020 DATA -1
```

Resultado esperado: quociente 142857, resto 1, erro 0.


## Rotina 9 — Raiz quadrada inteira de 16 bits

**Objetivo.** Raiz quadrada por aproximações em potências de quatro: testa bits do resultado do mais alto para o mais baixo, sem multiplicar.

**Interface.** Entrada: valor em 12032. Saída: raiz inteira (piso) em 12034. Trabalho em 12036.

**Destrói:** AF, DE, HL. **Tamanho:** 101 bytes. **Arquivo:** `40-rotinas-mc1000a/09-raiz16.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD ($2F04),HL   ; copia do valor (vai diminuindo)
        LD HL,0
        LD ($2F06),HL   ; resultado parcial
        LD HL,$4000
        LD ($2F08),HL   ; bit de teste: 16384, 4096, ...
LACO:   LD HL,($2F08)
        LD A,H
        OR L
        JR Z,FIM        ; bit zerou: acabou
        LD HL,($2F06)
        LD DE,($2F08)
        ADD HL,DE       ; candidato = resultado + bit
        LD ($2F0A),HL
        LD HL,($2F04)
        LD DE,($2F0A)
        OR A
        SBC HL,DE       ; valor - candidato
        JR C,MENOR      ; nao coube
        LD ($2F04),HL   ; coube: valor diminui
        LD HL,($2F06)   ; resultado = resultado/2 + bit
        SRL H
        RR L
        LD DE,($2F08)
        ADD HL,DE
        LD ($2F06),HL
        JR DESCE
MENOR:  LD HL,($2F06)   ; resultado = resultado/2
        SRL H
        RR L
        LD ($2F06),HL
DESCE:  LD HL,($2F08)   ; bit = bit/4
        SRL H
        RR L
        SRL H
        RR L
        LD ($2F08),HL
        JR LACO
FIM:    LD HL,($2F06)
        LD ($2F02),HL   ; raiz em 12034
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,232:POKE 12033,3:REM 1000
110 CALL 12288
120 PRINT PEEK(12034)+256*PEEK(12035)
900 DATA 42,0,47,34,4,47,33,0,0,34,6,47
910 DATA 33,0,64,34,8,47,42,8,47,124,181,40
920 DATA 69,42,6,47,237,91,8,47,25,34,10,47
930 DATA 42,4,47,237,91,10,47,183,237,82,56,20
940 DATA 34,4,47,42,6,47,203,60,203,29,237,91
950 DATA 8,47,25,34,6,47,24,10,42,6,47,203
960 DATA 60,203,29,34,6,47,42,8,47,203,60,203
970 DATA 29,203,60,203,29,34,8,47,24,180,42,6
980 DATA 47,34,2,47,201,-1
```

Resultado esperado: 31 (31² = 961, 32² = 1024). Para 65535, a raiz é 255.


---

# Conversões


## Rotina 10 — Binário de 16 bits → texto decimal

**Objetivo.** Converter um valor de 0 a 65535 em cinco caracteres decimais com zeros à esquerda, contando subtrações de cada casa.

**Interface.** Entrada: valor em 12032, endereço do destino em 12034. Saída: 5 dígitos e um zero terminador no destino.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 80 bytes. **Arquivo:** `40-rotinas-mc1000a/10-bin16-decimal.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; valor
        LD BC,($2F02)   ; destino do texto

        LD DE,10000
        LD A,'0'-1
CONTA0: INC A
        OR A
        SBC HL,DE
        JR NC,CONTA0
        ADD HL,DE       ; devolve a subtracao que passou
        LD (BC),A       ; grava o digito
        INC BC

        LD DE,1000
        LD A,'0'-1
CONTA1: INC A
        OR A
        SBC HL,DE
        JR NC,CONTA1
        ADD HL,DE       ; devolve a subtracao que passou
        LD (BC),A       ; grava o digito
        INC BC

        LD DE,100
        LD A,'0'-1
CONTA2: INC A
        OR A
        SBC HL,DE
        JR NC,CONTA2
        ADD HL,DE       ; devolve a subtracao que passou
        LD (BC),A       ; grava o digito
        INC BC

        LD DE,10
        LD A,'0'-1
CONTA3: INC A
        OR A
        SBC HL,DE
        JR NC,CONTA3
        ADD HL,DE       ; devolve a subtracao que passou
        LD (BC),A       ; grava o digito
        INC BC

        LD DE,1
        LD A,'0'-1
CONTA4: INC A
        OR A
        SBC HL,DE
        JR NC,CONTA4
        ADD HL,DE       ; devolve a subtracao que passou
        LD (BC),A       ; grava o digito
        INC BC
        XOR A
        LD (BC),A       ; terminador zero
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,57:POKE 12033,48:REM 12345
110 POKE 12034,0:POKE 12035,49:REM destino 12544
120 CALL 12288
130 FOR I=0 TO 4:PRINT CHR$(PEEK(12544+I));:NEXT:PRINT
900 DATA 42,0,47,237,75,2,47,17,16,39,62,47
910 DATA 60,183,237,82,48,250,25,2,3,17,232,3
920 DATA 62,47,60,183,237,82,48,250,25,2,3,17
930 DATA 100,0,62,47,60,183,237,82,48,250,25,2
940 DATA 3,17,10,0,62,47,60,183,237,82,48,250
950 DATA 25,2,3,17,1,0,62,47,60,183,237,82
960 DATA 48,250,25,2,3,175,2,201,-1
```

Resultado esperado: 12345. Para 42, o texto é 00042 — apagar os zeros à esquerda é trabalho de quem imprime.


## Rotina 11 — Texto decimal → binário de 16 bits

**Objetivo.** Ler dígitos decimais terminados em zero e montar o valor: a cada dígito, multiplica o acumulado por 10 e soma.

**Interface.** Entrada: endereço do texto em 12032. Saída: valor em 12034 e erro em 12036 (1 = caractere não numérico). Valores acima de 65535 dão a volta, sem aviso.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 51 bytes. **Arquivo:** `40-rotinas-mc1000a/11-decimal-bin16.asm`.

```asm
        ORG $3000
LD DE,($2F00)   ; aponta para o texto
        LD HL,0         ; acumulado
        XOR A
        LD ($2F04),A    ; erro = 0
LACO:   LD A,(DE)
        OR A
        JR Z,FIM        ; zero: fim do texto
        SUB '0'         ; digito de 0 a 9?
        JR C,ERRO
        CP 10
        JR NC,ERRO
        LD ($2F05),A    ; guarda o digito
        ADD HL,HL       ; acumulado x2
        LD B,H
        LD C,L          ; BC = x2
        ADD HL,HL       ; x4
        ADD HL,HL       ; x8
        ADD HL,BC       ; x8 + x2 = x10
        LD A,($2F05)
        LD C,A
        LD B,0
        ADD HL,BC       ; soma o digito
        INC DE
        JR LACO
ERRO:   LD A,1
        LD ($2F04),A
FIM:    LD ($2F02),HL
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="54321"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12544+LEN(A$),0
130 POKE 12032,0:POKE 12033,49:REM texto em 12544
140 CALL 12288
150 PRINT PEEK(12034)+256*PEEK(12035);PEEK(12036)
900 DATA 237,91,0,47,33,0,0,175,50,4,47,26
910 DATA 183,40,32,214,48,56,23,254,10,48,19,50
920 DATA 5,47,41,68,77,41,41,9,58,5,47,79
930 DATA 6,0,9,19,24,225,62,1,50,4,47,34
940 DATA 2,47,201,-1
```

Resultado esperado: 54321 e erro 0.


## Rotina 12 — Byte → dois caracteres hexadecimais

**Objetivo.** Transformar um byte em dois caracteres 0-9/A-F, um para cada metade (nibble).

**Interface.** Entrada: byte em 12032. Saída: dois caracteres em 12033 e 12034.

**Destrói:** AF, B, C. **Tamanho:** 39 bytes. **Arquivo:** `40-rotinas-mc1000a/12-byte-hex.asm`.

```asm
        ORG $3000
LD A,($2F00)
        LD C,A          ; guarda o byte
        SRL A           ; metade alta desce
        SRL A
        SRL A
        SRL A
        LD B,A
        ADD A,'0'       ; supoe digito
        CP '9'+1
        JR C,GRAVA1
        ADD A,7         ; passou de 9: vira letra
GRAVA1: LD ($2F01),A
        LD A,C
        AND $0F         ; metade baixa
        ADD A,'0'
        CP '9'+1
        JR C,GRAVA2
        ADD A,7
GRAVA2: LD ($2F02),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,171:REM $AB
110 CALL 12288
120 PRINT CHR$(PEEK(12033));CHR$(PEEK(12034))
900 DATA 58,0,47,79,203,63,203,63,203,63,203,63
910 DATA 71,198,48,254,58,56,2,198,7,50,1,47
920 DATA 121,230,15,198,48,254,58,56,2,198,7,50
930 DATA 2,47,201,-1
```

Resultado esperado: AB.


## Rotina 13 — Dois caracteres hexadecimais → byte

**Objetivo.** O caminho inverso: ler dois caracteres hexadecimais (maiúsculas ou minúsculas) e remontar o byte.

**Interface.** Entrada: caracteres em 12032 e 12033. Saída: byte em 12034 e erro em 12035 (1 = caractere inválido).

**Destrói:** AF, B, C. **Tamanho:** 76 bytes. **Arquivo:** `40-rotinas-mc1000a/13-hex-byte.asm`.

```asm
        ORG $3000
XOR A
        LD ($2F03),A    ; erro = 0
        LD A,($2F00)    ; primeiro caractere
        LD B,0          ; B acumula o resultado
        CP '0'
        JR C,ERRO
        CP '9'+1
        JR C,DIG1
        AND $DF         ; forca maiuscula
        CP 'A'
        JR C,ERRO
        CP 'F'+1
        JR NC,ERRO
        SUB 7           ; 'A' vira o valor de '9'+1
DIG1:   SUB '0'         ; valor 0-15
        SLA A           ; sobe para a metade alta
        SLA A
        SLA A
        SLA A
        LD B,A
        LD A,($2F01)    ; segundo caractere
        CP '0'
        JR C,ERRO
        CP '9'+1
        JR C,DIG2
        AND $DF
        CP 'A'
        JR C,ERRO
        CP 'F'+1
        JR NC,ERRO
        SUB 7
DIG2:   SUB '0'
        OR B            ; junta as metades
        LD ($2F02),A
        RET
ERRO:   LD A,1
        LD ($2F03),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,70:POKE 12033,70:REM "FF"
110 CALL 12288
120 PRINT PEEK(12034);PEEK(12035)
900 DATA 175,50,3,47,58,0,47,6,0,254,48,56
910 DATA 57,254,58,56,12,230,223,254,65,56,47,254
920 DATA 71,48,43,214,7,214,48,203,39,203,39,203
930 DATA 39,203,39,71,58,1,47,254,48,56,23,254
940 DATA 58,56,12,230,223,254,65,56,13,254,71,48
950 DATA 9,214,7,214,48,176,50,2,47,201,62,1
960 DATA 50,3,47,201,-1
```

Resultado esperado: 255 e erro 0.


## Rotina 14 — BCD → binário

**Objetivo.** Converter um byte em BCD (dois dígitos decimais empacotados, como 0x59 para 59) em binário comum.

**Interface.** Entrada: byte BCD em 12032. Saída: valor binário em 12033.

**Destrói:** AF, B, C. **Tamanho:** 29 bytes. **Arquivo:** `40-rotinas-mc1000a/14-bcd-bin.asm`.

```asm
        ORG $3000
LD A,($2F00)
        LD C,A
        AND $0F         ; unidade
        LD B,A
        LD A,C
        SRL A           ; dezena desce
        SRL A
        SRL A
        SRL A
        LD C,A
        SLA A           ; dezena x2
        SLA A           ; x4
        ADD A,C         ; x5
        SLA A           ; x10
        ADD A,B         ; + unidade
        LD ($2F01),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,89:REM $59 em BCD vale 59
110 CALL 12288
120 PRINT PEEK(12033)
900 DATA 58,0,47,79,230,15,71,121,203,63,203,63
910 DATA 203,63,203,63,79,203,39,203,39,129,203,39
920 DATA 128,50,1,47,201,-1
```

Resultado esperado: 59. Repare: o POKE grava 89 decimal, que é $59 — o byte cujas metades são 5 e 9.


## Rotina 15 — Binário → BCD

**Objetivo.** Converter um valor de 0 a 99 em BCD, contando quantas dezenas cabem nele.

**Interface.** Entrada: valor em 12032. Saída: byte BCD em 12033. Valor acima de 99 produz resultado sem sentido, sem aviso.

**Destrói:** AF, B. **Tamanho:** 27 bytes. **Arquivo:** `40-rotinas-mc1000a/15-bin-bcd.asm`.

```asm
        ORG $3000
LD A,($2F00)
        LD B,0          ; contador de dezenas
LACO:   CP 10
        JR C,FIM        ; sobrou menos de dez: e a unidade
        SUB 10
        INC B
        JR LACO
FIM:    SLA B           ; dezena sobe para a metade alta
        SLA B
        SLA B
        SLA B
        OR B            ; junta com a unidade
        LD ($2F01),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,59
110 CALL 12288
120 PRINT PEEK(12033)
900 DATA 58,0,47,6,0,254,10,56,5,214,10,4
910 DATA 24,247,203,32,203,32,203,32,203,32,176,50
920 DATA 1,47,201,-1
```

Resultado esperado: 89, que é $59 — as metades do byte são os dígitos 5 e 9.


---

# Textos, blocos, ordenação e busca


## Rotina 16 — Texto em maiúsculas

**Objetivo.** Converter letras minúsculas de um bloco em maiúsculas, no próprio lugar; os demais bytes ficam como estão.

**Interface.** Entrada: endereço em 12032, comprimento em 12034. O bloco é alterado no lugar.

**Destrói:** AF, BC, HL. **Tamanho:** 26 bytes. **Arquivo:** `40-rotinas-mc1000a/16-maiusculas.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; inicio do bloco
        LD BC,($2F02)   ; comprimento
LACO:   LD A,B
        OR C
        RET Z           ; comprimento zero: nada a fazer
        LD A,(HL)
        CP 'a'
        JR C,PROXIMO    ; antes de 'a': nao e minuscula
        CP 'z'+1
        JR NC,PROXIMO   ; depois de 'z': tambem nao
        SUB 32          ; minuscula vira maiuscula
        LD (HL),A
PROXIMO: INC HL
        DEC BC
        JR LACO
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="Mc-1000a"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,LEN(A$):POKE 12035,0
140 CALL 12288
150 FOR I=0 TO LEN(A$)-1:PRINT CHR$(PEEK(12544+I));:NEXT:PRINT
900 DATA 42,0,47,237,75,2,47,120,177,200,126,254
910 DATA 97,56,7,254,123,48,3,214,32,119,35,11
920 DATA 24,237,-1
```

Resultado esperado: MC-1000A. O teclado do MC-1000 só produz maiúsculas, mas bytes vindos de fita ou de outro computador podem trazer minúsculas.


## Rotina 17 — Comprimento de texto terminado em zero

**Objetivo.** Contar os caracteres de um texto até o byte zero que o termina — a convenção usada em várias rotinas deste conjunto.

**Interface.** Entrada: endereço em 12032. Saída: comprimento em 12034.

**Destrói:** AF, BC, HL. **Tamanho:** 19 bytes. **Arquivo:** `40-rotinas-mc1000a/17-comprimento.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD BC,0         ; contador
LACO:   LD A,(HL)
        OR A
        JR Z,FIM        ; achou o zero
        INC HL
        INC BC
        JR LACO
FIM:    LD ($2F02),BC
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="ASSEMBLY"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12544+LEN(A$),0
130 POKE 12032,0:POKE 12033,49
140 CALL 12288
150 PRINT PEEK(12034)+256*PEEK(12035)
900 DATA 42,0,47,1,0,0,126,183,40,4,35,3
910 DATA 24,248,237,67,2,47,201,-1
```

Resultado esperado: 8.


## Rotina 18 — Copiar bloco de memória

**Objetivo.** Copiar um bloco de um endereço para outro com LDIR, a instrução de bloco do Z80.

**Interface.** Entrada: origem em 12032, destino em 12034, comprimento em 12036. Comprimento zero não copia nada. Com sobreposição e destino acima da origem, o resultado sai borrado — copie de trás para frente nesse caso.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 17 bytes. **Arquivo:** `40-rotinas-mc1000a/18-copia-bloco.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; origem
        LD DE,($2F02)   ; destino
        LD BC,($2F04)   ; comprimento
        LD A,B
        OR C
        RET Z           ; zero: LDIR copiaria 65536 bytes!
        LDIR
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 9:POKE 12544+I,65+I:NEXT
110 POKE 12032,0:POKE 12033,49:REM origem 12544
120 POKE 12034,0:POKE 12035,50:REM destino 12800
130 POKE 12036,10:POKE 12037,0
140 CALL 12288
150 FOR I=0 TO 9:PRINT CHR$(PEEK(12800+I));:NEXT:PRINT
900 DATA 42,0,47,237,91,2,47,237,75,4,47,120
910 DATA 177,200,237,176,201,-1
```

Resultado esperado: ABCDEFGHIJ. O teste de comprimento zero antes do LDIR é obrigatório: com BC = 0, o LDIR copia 65536 bytes.


## Rotina 19 — Preencher bloco com um byte

**Objetivo.** Encher uma faixa de memória com o mesmo byte — limpar área de trabalho, apagar buffer, preparar tela.

**Interface.** Entrada: endereço em 12032, comprimento em 12034, byte em 12036.

**Destrói:** AF, BC, HL. **Tamanho:** 26 bytes. **Arquivo:** `40-rotinas-mc1000a/19-preenche-bloco.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; inicio
        LD BC,($2F02)   ; comprimento
        LD A,B
        OR C
        RET Z           ; comprimento zero: nada a fazer
        LD A,($2F04)    ; byte de preenchimento
LACO:   LD (HL),A
        INC HL
        DEC BC
        PUSH AF         ; guarda o byte: o teste usa A
        LD A,B
        OR C
        JR Z,FIM
        POP AF
        JR LACO
FIM:    POP AF
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,0:POKE 12033,49:REM 12544
110 POKE 12034,10:POKE 12035,0
120 POKE 12036,42:REM asterisco
130 CALL 12288
140 FOR I=0 TO 9:PRINT CHR$(PEEK(12544+I));:NEXT:PRINT
900 DATA 42,0,47,237,75,2,47,120,177,200,58,4
910 DATA 47,119,35,11,245,120,177,40,3,241,24,245
920 DATA 241,201,-1
```

Resultado esperado: dez asteriscos. Comprimento zero não preenche nada, graças ao teste na entrada.


## Rotina 20 — Comparar dois textos

**Objetivo.** Comparar dois textos terminados em zero, caractere a caractere, devolvendo -1, 0 ou 1 como nas ordenações clássicas.

**Interface.** Entrada: endereços em 12032 e 12034. Saída: byte em 12036 — 255 se o primeiro é menor, 0 se iguais, 1 se o primeiro é maior.

**Destrói:** AF, C, DE, HL. **Tamanho:** 35 bytes. **Arquivo:** `40-rotinas-mc1000a/20-compara-textos.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; primeiro texto
        LD DE,($2F02)   ; segundo texto
LACO:   LD A,(HL)
        LD C,A
        LD A,(DE)
        CP C            ; compara segundo com primeiro
        JR NZ,DIFERE
        OR A
        JR Z,IGUAL      ; os dois zeros ao mesmo tempo
        INC HL
        INC DE
        JR LACO
DIFERE: JR C,MAIOR      ; segundo < primeiro: primeiro e maior
        LD A,255        ; primeiro e menor: -1
        JR GRAVA
MAIOR:  LD A,1
        JR GRAVA
IGUAL:  XOR A
GRAVA:  LD ($2F04),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="CASA":B$="CASAMENTO"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12544+LEN(A$),0
130 FOR I=1 TO LEN(B$):POKE 12799+I,ASC(MID$(B$,I,1)):NEXT
140 POKE 12800+LEN(B$),0
150 POKE 12032,0:POKE 12033,49:POKE 12034,0:POKE 12035,50
160 CALL 12288
170 PRINT PEEK(12036)
900 DATA 42,0,47,237,91,2,47,126,79,26,185,32
910 DATA 7,183,40,14,35,19,24,243,56,4,62,255
920 DATA 24,5,62,1,24,1,175,50,4,47,201,-1
```

Resultado esperado: 255, ou seja -1: "CASA" vem antes de "CASAMENTO" porque termina primeiro.


## Rotina 21 — Buscar um byte num bloco

**Objetivo.** Procurar a primeira ocorrência de um byte e devolver sua posição, contada de zero.

**Interface.** Entrada: endereço em 12032, comprimento em 12034, byte procurado em 12036. Saída: posição em 12037 e achou em 12039 (1 = achou, 0 = não achou).

**Destrói:** AF, BC, DE, HL. **Tamanho:** 49 bytes. **Arquivo:** `40-rotinas-mc1000a/21-busca-byte.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)   ; comprimento
        LD A,($2F04)    ; byte procurado
        LD DE,0         ; posicao corrente
LACO:   PUSH AF
        LD A,B
        OR C
        JR Z,NAOACHOU
        POP AF
        CP (HL)
        JR Z,ACHOU
        INC HL
        INC DE
        DEC BC
        JR LACO
ACHOU:  LD ($2F05),DE
        LD A,1
        LD ($2F07),A
        RET
NAOACHOU: POP AF
        LD HL,$FFFF
        LD ($2F05),HL
        XOR A
        LD ($2F07),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 9:POKE 12544+I,65+I:NEXT
110 POKE 12032,0:POKE 12033,49
120 POKE 12034,10:POKE 12035,0
130 POKE 12036,70:REM letra F
140 CALL 12288
150 PRINT PEEK(12037)+256*PEEK(12038);PEEK(12039)
900 DATA 42,0,47,237,75,2,47,58,4,47,17,0
910 DATA 0,245,120,177,40,19,241,190,40,5,35,19
920 DATA 11,24,242,237,83,5,47,62,1,50,7,47
930 DATA 201,241,33,255,255,34,5,47,175,50,7,47
940 DATA 201,-1
```

Resultado esperado: posição 5 e achou 1 (A=0, B=1, ..., F=5).


## Rotina 22 — Contar ocorrências de um byte

**Objetivo.** Contar quantas vezes um byte aparece num bloco — espaços num texto, zeros num mapa, inimigos numa fase.

**Interface.** Entrada: endereço em 12032, comprimento em 12034, byte em 12036. Saída: contagem em 12037.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 33 bytes. **Arquivo:** `40-rotinas-mc1000a/22-conta-byte.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD A,($2F04)    ; byte contado
        LD DE,0         ; contador
LACO:   PUSH AF
        LD A,B
        OR C
        JR Z,FIM
        POP AF
        CP (HL)
        JR NZ,PROXIMO
        INC DE
PROXIMO: INC HL
        DEC BC
        JR LACO
FIM:    POP AF
        LD ($2F05),DE
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="BANANA"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,6:POKE 12035,0
140 POKE 12036,65:REM letra A
150 CALL 12288
160 PRINT PEEK(12037)+256*PEEK(12038)
900 DATA 42,0,47,237,75,2,47,58,4,47,17,0
910 DATA 0,245,120,177,40,9,241,190,32,1,19,35
920 DATA 11,24,242,241,237,83,5,47,201,-1
```

Resultado esperado: 3.


## Rotina 23 — Inverter um bloco no lugar

**Objetivo.** Espelhar um bloco trocando as pontas em direção ao centro — texto ao contrário, sprite virado, ordem de bytes trocada.

**Interface.** Entrada: endereço em 12032, comprimento em 12034. O bloco é invertido no próprio lugar.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 32 bytes. **Arquivo:** `40-rotinas-mc1000a/23-inverte-bloco.asm`.

```asm
        ORG $3000
LD HL,($2F00)   ; ponta esquerda
        LD BC,($2F02)   ; comprimento
        LD A,B
        OR C
        RET Z
        DEC BC          ; comprimento - 1
        LD D,H
        LD E,L
        EX DE,HL        ; HL = inicio, DE = inicio
        ADD HL,BC       ; HL = ultima posicao
        EX DE,HL        ; DE = ultima, HL = inicio
LACO:   PUSH HL         ; compara HL com DE
        OR A
        SBC HL,DE
        POP HL
        RET NC          ; HL >= DE: as pontas se cruzaram
        LD A,(HL)       ; troca os bytes das pontas
        LD C,A
        LD A,(DE)
        LD (HL),A
        LD A,C
        LD (DE),A
        INC HL
        DEC DE
        JR LACO
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="ABCDE"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,5:POKE 12035,0
140 CALL 12288
150 FOR I=0 TO 4:PRINT CHR$(PEEK(12544+I));:NEXT:PRINT
900 DATA 42,0,47,237,75,2,47,120,177,200,11,84
910 DATA 93,235,9,235,229,183,237,82,225,208,126,79
920 DATA 26,119,121,18,35,27,24,240,-1
```

Resultado esperado: EDCBA.


## Rotina 24 — Ordenar bytes (bolha)

**Objetivo.** Ordenar um bloco de bytes em ordem crescente pelo método da bolha: passagens repetidas trocando vizinhos fora de ordem.

**Interface.** Entrada: endereço em 12032, comprimento em 12034 (até 255). O bloco sai ordenado no lugar. Trabalho em 12036.

**Destrói:** AF, BC, D, HL. **Tamanho:** 43 bytes. **Arquivo:** `40-rotinas-mc1000a/24-ordena-bytes.asm`.

```asm
        ORG $3000
LD A,($2F02)    ; comprimento (byte baixo)
        CP 2
        RET C           ; 0 ou 1 elemento: ja esta ordenado
        DEC A
        LD ($2F04),A    ; numero de passagens
PASSADA: LD HL,($2F00)  ; volta ao inicio
        LD A,($2F02)
        DEC A
        LD B,A          ; comparacoes nesta passagem
LACO:   LD A,(HL)
        INC HL
        CP (HL)         ; anterior contra atual
        JR C,OK         ; anterior menor: ordem certa
        JR Z,OK         ; iguais: ordem certa
        LD C,A          ; troca os vizinhos
        LD A,(HL)
        DEC HL
        LD (HL),A
        INC HL
        LD (HL),C
OK:     DJNZ LACO
        LD A,($2F04)
        DEC A
        LD ($2F04),A
        JR NZ,PASSADA
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12544,90:POKE 12545,10:POKE 12546,50
110 POKE 12547,30:POKE 12548,70:POKE 12549,20
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,6:POKE 12035,0
140 CALL 12288
150 FOR I=0 TO 5:PRINT PEEK(12544+I);:NEXT:PRINT
900 DATA 58,2,47,254,2,216,61,50,4,47,42,0
910 DATA 47,58,2,47,61,71,126,35,190,56,8,40
920 DATA 6,79,126,43,119,35,113,16,241,58,4,47
930 DATA 61,50,4,47,32,224,201,-1
```

Resultado esperado: 10 20 30 50 70 90. A bolha é lenta para blocos grandes, mas para dezenas de bytes é simples e suficiente.


## Rotina 25 — Busca binária em bytes ordenados

**Objetivo.** Procurar num bloco já ordenado cortando o intervalo pela metade a cada passo: 8 comparações bastam para 255 bytes.

**Interface.** Entrada: endereço em 12032, comprimento em 12034 (1 a 255), byte procurado em 12036. Saída: posição em 12037 e achou em 12038. Trabalho em 12039.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 81 bytes. **Arquivo:** `40-rotinas-mc1000a/25-busca-binaria.asm`.

```asm
        ORG $3000
XOR A
        LD ($2F07),A    ; limite baixo = 0
        LD A,($2F02)
        DEC A
        LD ($2F08),A    ; limite alto = comprimento - 1
LACO:   LD A,($2F07)
        LD B,A
        LD A,($2F08)
        CP B
        JR C,NAOACHOU   ; alto < baixo: nao esta la
        SUB B           ; meio = baixo + (alto - baixo) / 2
        SRL A           ; (sem estourar o byte na soma)
        ADD A,B
        LD ($2F09),A    ; guarda o meio
        LD HL,($2F00)
        LD E,A
        LD D,0
        ADD HL,DE       ; aponta para o elemento do meio
        LD A,($2F04)    ; byte procurado
        CP (HL)
        JR Z,ACHOU
        JR C,ESQUERDA   ; procurado menor: alto = meio - 1
        LD A,($2F09)    ; procurado maior: baixo = meio + 1
        INC A
        LD ($2F07),A
        JR LACO
ESQUERDA: LD A,($2F09)
        OR A
        JR Z,NAOACHOU   ; meio 0 e procurado menor: acabou
        DEC A
        LD ($2F08),A
        JR LACO
ACHOU:  LD A,($2F09)
        LD ($2F05),A
        LD A,1
        LD ($2F06),A
        RET
NAOACHOU: XOR A
        LD ($2F06),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=0 TO 9:POKE 12544+I,10+10*I:NEXT
110 POKE 12032,0:POKE 12033,49
120 POKE 12034,10:POKE 12035,0
130 POKE 12036,70:REM procura 70
140 CALL 12288
150 PRINT PEEK(12037);PEEK(12038)
900 DATA 175,50,7,47,58,2,47,61,50,8,47,58
910 DATA 7,47,71,58,8,47,184,56,55,144,203,63
920 DATA 128,50,9,47,42,0,47,95,22,0,25,58
930 DATA 4,47,190,40,23,56,9,58,9,47,60,50
940 DATA 7,47,24,215,58,9,47,183,40,18,61,50
950 DATA 8,47,24,203,58,9,47,50,5,47,62,1
960 DATA 50,6,47,201,175,50,6,47,201,-1
```

Resultado esperado: posição 6 e achou 1.


---

# Integridade, embaralhamento, acaso e tempo


## Rotina 26 — Checksum de um bloco

**Objetivo.** Somar todos os bytes de um bloco de duas maneiras: módulo 256 e em 16 bits — o suficiente para perceber troca de fita ou byte trocado.

**Interface.** Entrada: endereço em 12032, comprimento em 12034. Saída: soma módulo 256 em 12036 e soma de 16 bits em 12037.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 40 bytes. **Arquivo:** `40-rotinas-mc1000a/26-checksum.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD DE,0         ; soma de 16 bits
        XOR A
        LD ($2F04),A    ; soma modulo 256 comeca em 0
LACO:   LD A,B
        OR C
        JR Z,FIM
        LD A,($2F04)
        ADD A,(HL)
        LD ($2F04),A
        LD A,E          ; soma larga, com vai-um para D
        ADD A,(HL)
        LD E,A
        JR NC,PROXIMO
        INC D
PROXIMO: INC HL
        DEC BC
        JR LACO
FIM:    LD ($2F05),DE
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=1 TO 10:POKE 12543+I,I:NEXT
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,10:POKE 12035,0
140 CALL 12288
150 PRINT PEEK(12036);PEEK(12037)+256*PEEK(12038)
900 DATA 42,0,47,237,75,2,47,17,0,0,175,50
910 DATA 4,47,120,177,40,17,58,4,47,134,50,4
920 DATA 47,123,134,95,48,1,20,35,11,24,235,237
930 DATA 83,5,47,201,-1
```

Resultado esperado: 55 e 55 (1+2+...+10).


## Rotina 27 — CRC-16 de um bloco

**Objetivo.** Calcular o CRC-16/CCITT (polinômio $1021, início $FFFF) de um bloco — detecção de erro bem mais forte que a soma simples.

**Interface.** Entrada: endereço em 12032, comprimento em 12034. Saída: CRC em 12036.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 48 bytes. **Arquivo:** `40-rotinas-mc1000a/27-crc16.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD DE,$FFFF     ; CRC inicial
LACO:   LD A,B
        OR C
        JR Z,FIM
        LD A,(HL)
        XOR D           ; byte entra na metade alta
        LD D,A
        PUSH BC
        PUSH HL
        LD B,8          ; oito deslocamentos por byte
BIT:    SLA E
        RL D            ; carry = bit que saiu
        JR NC,SEM      ; bit 0: sem polinomio
        LD A,D
        XOR $10         ; polinomio $1021
        LD D,A
        LD A,E
        XOR $21
        LD E,A
SEM:    DJNZ BIT
        POP HL
        POP BC
        INC HL
        DEC BC
        JR LACO
FIM:    LD ($2F04),DE
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="123456789"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,9:POKE 12035,0
140 CALL 12288
150 PRINT PEEK(12036);PEEK(12037)
900 DATA 42,0,47,237,75,2,47,17,255,255,120,177
910 DATA 40,29,126,170,87,197,229,6,8,203,35,203
920 DATA 18,48,8,122,238,16,87,123,238,33,95,16
930 DATA 240,225,193,35,11,24,223,237,83,4,47,201
940 DATA -1
```

Resultado esperado: byte baixo 177 e byte alto 41, isto é, CRC $29B1 — o valor de conferência conhecido para o texto 123456789 neste CRC.


## Rotina 28 — Cifra XOR com chave móvel

**Objetivo.** Embaralhar um bloco com XOR de uma chave que avança a cada byte; chamar de novo com a mesma chave inicial desembaralha.

**Interface.** Entrada: endereço em 12032, comprimento em 12034, chave inicial em 12036. O bloco é alterado no lugar.

**Destrói:** AF, BC, D, HL. **Tamanho:** 22 bytes. **Arquivo:** `40-rotinas-mc1000a/28-cifra-xor.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD BC,($2F02)
        LD A,($2F04)
        LD D,A          ; chave corrente
LACO:   LD A,B
        OR C
        RET Z
        LD A,(HL)
        XOR D
        LD (HL),A
        INC D           ; chave avanca a cada byte
        INC HL
        DEC BC
        JR LACO
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="SEGREDO"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12032,0:POKE 12033,49
130 POKE 12034,7:POKE 12035,0:POKE 12036,90
140 CALL 12288:REM embaralha
150 CALL 12288:REM desembaralha
160 FOR I=0 TO 6:PRINT CHR$(PEEK(12544+I));:NEXT:PRINT
900 DATA 42,0,47,237,75,2,47,58,4,47,87,120
910 DATA 177,200,126,170,119,20,35,11,24,245,-1
```

Resultado esperado: SEGREDO de volta. É ofuscação leve, não criptografia séria — serve para esconder texto de leitura casual.


## Rotina 29 — Número pseudoaleatório de 16 bits

**Objetivo.** Gerar o próximo valor de um registrador de deslocamento com realimentação (LFSR de Galois); cada chamada avança um passo.

**Interface.** Entrada e saída: semente/valor em 12032. Semente zero é trocada por $ACE1, porque zero travaria a sequência.

**Destrói:** AF, HL. **Tamanho:** 24 bytes. **Arquivo:** `40-rotinas-mc1000a/29-aleatorio.asm`.

```asm
        ORG $3000
LD HL,($2F00)
        LD A,H
        OR L
        JR NZ,AVANCA
        LD HL,$ACE1     ; semente de reserva
AVANCA: SRL H           ; desloca; bit que sai vai ao carry
        RR L
        JR NC,GRAVA     ; bit 0: sem realimentacao
        LD A,H
        XOR $B4         ; polinomio $B400
        LD H,A
GRAVA:  LD ($2F00),HL
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,1:POKE 12033,0:REM semente 1
110 FOR I=1 TO 5
120 CALL 12288
130 PRINT PEEK(12032)+256*PEEK(12033);
140 NEXT:PRINT
900 DATA 42,0,47,124,181,32,3,33,225,172,203,60
910 DATA 203,29,48,4,124,238,180,103,34,0,47,201
920 DATA -1
```

A sequência é sempre a mesma para a mesma semente — semeie com algo variável, como o contador de varredura de teclado, para variar entre execuções.


## Rotina 30 — Atraso aproximado em milissegundos

**Objetivo.** Esperar um número aproximado de milissegundos contando ciclos: o laço interno foi dimensionado para o relógio de 3,58 MHz da máquina.

**Interface.** Entrada: milissegundos em 12032 (0 a 65535). A precisão é aproximada; interrupções de música alongam um pouco a espera.

**Destrói:** AF, BC, DE. **Tamanho:** 18 bytes. **Arquivo:** `40-rotinas-mc1000a/30-atraso.asm`.

```asm
        ORG $3000
LD BC,($2F00)   ; quantos milissegundos
LACO:   LD A,B
        OR C
        RET Z
        LD DE,138       ; voltas internas por milissegundo
DENTRO: DEC DE
        LD A,D
        OR E
        JR NZ,DENTRO
        DEC BC
        JR LACO
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 PRINT "ANTES"
110 POKE 12032,232:POKE 12033,3:REM 1000 ms
120 CALL 12288
130 PRINT "DEPOIS"
900 DATA 237,75,0,47,120,177,200,17,138,0,27,122
910 DATA 179,32,251,11,24,242,-1
```

Entre ANTES e DEPOIS passa cerca de um segundo. O laço interno custa 26 ciclos por volta; 138 voltas ≈ 3588 ciclos ≈ 1 ms a 3,58 MHz.


---

# Teclado e tela de texto


## Rotina 31 — Esperar uma tecla

**Objetivo.** Parar até o usuário apertar e soltar uma tecla, usando o vetor KEY da tabela de saltos da ROM.

**Interface.** Saída: código da tecla em 12032.

**Destrói:** AF (e o que a rotina da ROM destruir). **Tamanho:** 7 bytes. **Arquivo:** `40-rotinas-mc1000a/31-espera-tecla.asm`.

```asm
        ORG $3000
CALL $C006      ; KEY: espera apertar e soltar
        LD ($2F00),A    ; codigo da tecla
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 PRINT "APERTE UMA TECLA"
110 CALL 12288
120 PRINT PEEK(12032);CHR$(PEEK(12032))
900 DATA 205,6,192,50,0,47,201,-1
```

Apertando A, o resultado é 65 e a letra A. Em modo BASIC, a rotina da ROM também emite o bip de tecla, se ele estiver ligado.


## Rotina 32 — Tecla sem esperar

**Objetivo.** Perguntar se há tecla apertada agora, sem parar o programa — a base de qualquer jogo que lê o teclado em laço.

**Interface.** Saída: 12032 diferente de zero se há tecla estável; código da tecla em 12033.

**Destrói:** AF (e o que a rotina da ROM destruir). **Tamanho:** 13 bytes. **Arquivo:** `40-rotinas-mc1000a/32-tecla-sem-espera.asm`.

```asm
        ORG $3000
CALL $C009      ; KEY?: nao bloqueia
        LD ($2F00),A    ; diferente de zero = ha tecla
        LD A,($011B)    ; KEY0: codigo da ultima tecla
        LD ($2F01),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 CALL 12288
110 IF PEEK(12032)=0 THEN GOTO 100
120 PRINT PEEK(12033);CHR$(PEEK(12033))
900 DATA 205,9,192,50,0,47,58,27,1,50,1,47
910 DATA 201,-1
```

O laço em BASIC gira até uma tecla aparecer. O mesmo efeito existe sem linguagem de máquina, com PEEK(285) e PEEK(283); esta rotina mostra o caminho pela tabela de saltos.


## Rotina 33 — Imprimir texto terminado em zero

**Objetivo.** Imprimir um texto caractere a caractere pelo vetor PUTCHAR da ROM, que cuida de cursor, rolagem e códigos de controle.

**Interface.** Entrada: endereço do texto em 12032. O texto termina com byte zero.

**Destrói:** AF, C, HL (PUTCHAR preserva os registradores). **Tamanho:** 15 bytes. **Arquivo:** `40-rotinas-mc1000a/33-imprime-texto.asm`.

```asm
        ORG $3000
LD HL,($2F00)
LACO:   LD A,(HL)
        OR A
        RET Z           ; zero: fim do texto
        LD C,A          ; PUTCHAR recebe o caractere em C
        PUSH HL
        CALL $C00C      ; PUTCHAR
        POP HL
        INC HL
        JR LACO
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="OLA, MC-1000A"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 POKE 12544+LEN(A$),13:POKE 12545+LEN(A$),0
130 POKE 12032,0:POKE 12033,49
140 CALL 12288
900 DATA 42,0,47,126,183,200,79,229,205,12,192,225
910 DATA 35,24,244,-1
```

Resultado esperado: a frase impressa e o cursor na linha seguinte (o código 13 no fim).


## Rotina 34 — Limpar a tela de texto

**Objetivo.** Encher os 512 bytes da tela de texto (32×16) com espaços, abrindo e fechando a janela da VRAM pela porta $80.

**Interface.** Sem entrada. Pressupõe o modo de texto de 32 colunas; a sombra da porta em $00F5 é restaurada ao sair.

**Destrói:** AF, BC, HL. **Tamanho:** 33 bytes. **Arquivo:** `40-rotinas-mc1000a/34-limpa-tela.asm`.

```asm
        ORG $3000
LD A,($00F5)    ; sombra da porta de video
        AND $FE         ; bit 0 = 0: VRAM visivel para a CPU
        OUT ($80),A
        LD HL,$8000     ; inicio da VRAM de texto
        LD BC,512       ; 32 x 16 celulas
        LD A,$20        ; espaco
LACO:   LD (HL),A
        INC HL
        DEC BC
        PUSH AF
        LD A,B
        OR C
        JR Z,FIM
        POP AF
        JR LACO
FIM:    POP AF
        LD A,($00F5)    ; restaura a porta como estava
        OUT ($80),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 PRINT "TEXTO QUE VAI SUMIR"
110 FOR I=1 TO 500:NEXT
120 CALL 12288
130 PRINT "TELA LIMPA"
900 DATA 58,245,0,230,254,211,128,33,0,128,1,0
910 DATA 2,62,32,119,35,11,245,120,177,40,3,241
920 DATA 24,245,241,58,245,0,211,128,201,-1
```

A tela apaga e o PRINT seguinte escreve a partir de onde o cursor do BASIC estava — esta rotina limpa os bytes, não move o cursor. Para limpar e voltar ao canto, o HOME do BASIC continua sendo o caminho curto.


## Rotina 35 — Caractere numa posição da tela de texto

**Objetivo.** Escrever um caractere direto na célula (x, y) da tela de texto 32×16, sem passar pelo cursor do BASIC.

**Interface.** Entrada: x em 12032 (0 a 31), y em 12033 (0 a 15), caractere em 12034. Saída: erro em 12035 (1 = fora da tela).

**Destrói:** AF, DE, HL. **Tamanho:** 63 bytes. **Arquivo:** `40-rotinas-mc1000a/35-caractere-xy.asm`.

```asm
        ORG $3000
LD A,($2F00)
        CP 32
        JR NC,ERRO
        LD A,($2F01)
        CP 16
        JR NC,ERRO
        XOR A
        LD ($2F03),A    ; sem erro
        LD A,($2F01)    ; y
        LD H,0
        LD L,A
        ADD HL,HL       ; y x2
        ADD HL,HL       ; x4
        ADD HL,HL       ; x8
        ADD HL,HL       ; x16
        ADD HL,HL       ; x32: uma linha tem 32 celulas
        LD A,($2F00)    ; x
        LD E,A
        LD D,0
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; endereco da celula
        LD A,($00F5)
        AND $FE
        OUT ($80),A     ; VRAM visivel
        LD A,($2F02)
        LD (HL),A       ; grava o caractere
        LD A,($00F5)
        OUT ($80),A     ; restaura a porta
        RET
ERRO:   LD A,1
        LD ($2F03),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 HOME
110 POKE 12032,10:POKE 12033,5:POKE 12034,88:REM x=10 y=5 "X"
120 CALL 12288
130 PRINT PEEK(12035)
900 DATA 58,0,47,254,32,48,50,58,1,47,254,16
910 DATA 48,43,175,50,3,47,58,1,47,38,0,111
920 DATA 41,41,41,41,41,58,0,47,95,22,0,25
930 DATA 17,0,128,25,58,245,0,230,254,211,128,58
940 DATA 2,47,119,58,245,0,211,128,201,62,1,50
950 DATA 3,47,201,-1
```

Resultado esperado: um X na coluna 10, linha 5, e erro 0 impresso onde o cursor estava.


## Rotina 36 — Rolar a tela de texto uma linha

**Objetivo.** Subir o conteúdo da tela de texto uma linha copiando a VRAM sobre si mesma e limpando a última linha.

**Interface.** Sem entrada. Pressupõe o modo de texto de 32 colunas.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 35 bytes. **Arquivo:** `40-rotinas-mc1000a/36-rola-tela.asm`.

```asm
        ORG $3000
LD A,($00F5)
        AND $FE
        OUT ($80),A     ; VRAM visivel
        LD HL,$8020     ; segunda linha
        LD DE,$8000     ; primeira linha
        LD BC,480       ; 15 linhas de 32
        LDIR            ; sobe tudo uma linha
        LD HL,$81E0     ; ultima linha
        LD B,32
        LD A,$20
LACO:   LD (HL),A
        INC HL
        DJNZ LACO
        LD A,($00F5)
        OUT ($80),A
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 FOR I=1 TO 16:PRINT "LINHA";I:NEXT
110 FOR I=1 TO 500:NEXT
120 CALL 12288
900 DATA 58,245,0,230,254,211,128,33,32,128,17,0
910 DATA 128,1,224,1,237,176,33,224,129,6,32,62
920 DATA 32,119,35,16,252,58,245,0,211,128,201,-1
```

Tudo sobe uma linha e a última fica em branco. É o mesmo movimento que o PRINT faz ao chegar ao fim da tela, aqui sob seu comando.


---

# Gráficos, som e fita


## Rotina 37 — Ponto colorido no modo GR6

**Objetivo.** Acender um pixel do modo gráfico GR6 (128×192, 4 cores) escrevendo direto na VRAM: 2 bits por pixel, 32 bytes por linha.

**Interface.** Entrada: x em 12032 (0 a 127), y em 12033 (0 a 191), cor em 12034 (0 a 3). Pressupõe GR6 já ativado pelo BASIC. Trabalho em 12042.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 93 bytes. **Arquivo:** `40-rotinas-mc1000a/37-ponto-gr6.asm`.

```asm
        ORG $3000
LD A,($2F00)
        LD ($2F0A),A    ; x de trabalho
        LD A,($2F01)
        LD ($2F0B),A    ; y de trabalho
        LD A,($2F02)
        AND 3
        LD ($2F0C),A    ; cor de trabalho

        LD A,($2F0A)    ; x corrente
        SRL A
        SRL A           ; x/4: quatro pixels por byte
        LD E,A
        LD D,0
        LD A,($2F0B)    ; y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x32
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; endereco do byte do pixel
        LD A,($2F0A)
        AND 3           ; posicao dentro do byte
        LD B,A
        LD A,($2F0C)    ; cor 0-3 sobe para os bits 7-6
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        LD C,A
        LD A,$C0
        LD D,A          ; mascara comeca nos bits 7-6
        LD A,B
        OR A
        JR Z,PRONTO
DESCE:  SRL D           ; mascara e cor descem dois bits
        SRL D
        SRL C
        SRL C
        DJNZ DESCE
PRONTO: LD A,D
        CPL             ; complemento da mascara
        LD E,A
        LD A,(HL)
        AND E           ; apaga os dois bits do pixel
        OR C            ; entra a cor nova
        LD (HL),A

        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6
110 POKE 12032,64:POKE 12033,96:POKE 12034,3
120 CALL 12288
130 GOTO 130
900 DATA 58,0,47,50,10,47,58,1,47,50,11,47
910 DATA 58,2,47,230,3,50,12,47,58,10,47,203
920 DATA 63,203,63,95,22,0,58,11,47,38,0,111
930 DATA 41,41,41,41,41,25,17,0,128,25,58,10
940 DATA 47,230,3,71,58,12,47,203,39,203,39,203
950 DATA 39,203,39,203,39,203,39,79,62,192,87,120
960 DATA 183,40,10,203,58,203,58,203,57,203,57,16
970 DATA 246,122,47,95,126,163,177,119,201,-1
```

Resultado esperado: um ponto da cor 3 no centro da tela. No GR6 a VRAM já está visível para a CPU, por isso a rotina não mexe na porta $80. Saia com RESET ou interrompendo e digitando TEXT.


## Rotina 38 — Linha horizontal no modo GR6

**Objetivo.** Traçar uma linha horizontal no GR6 repetindo o ponto da rotina anterior de x inicial até x final, trocando as pontas se vierem invertidas.

**Interface.** Entrada: x inicial em 12032, x final em 12033, y em 12034, cor em 12035. Pressupõe GR6 ativado. Trabalho em 12042.

**Destrói:** AF, BC, DE, HL. **Tamanho:** 125 bytes. **Arquivo:** `40-rotinas-mc1000a/38-linha-gr6.asm`.

```asm
        ORG $3000
LD A,($2F00)    ; x inicial
        LD C,A
        LD A,($2F01)    ; x final
        CP C
        JR NC,ORDEM     ; final >= inicial: ordem certa
        LD ($2F00),A    ; troca as pontas
        LD A,C
        LD ($2F01),A
ORDEM:  LD A,($2F00)
        LD ($2F0A),A    ; x corrente = inicial
        LD A,($2F02)
        LD ($2F0B),A    ; y de trabalho
        LD A,($2F03)
        AND 3
        LD ($2F0C),A    ; cor de trabalho
LACO:
        LD A,($2F0A)    ; x corrente
        SRL A
        SRL A           ; x/4: quatro pixels por byte
        LD E,A
        LD D,0
        LD A,($2F0B)    ; y
        LD H,0
        LD L,A
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL
        ADD HL,HL       ; y x32
        ADD HL,DE
        LD DE,$8000
        ADD HL,DE       ; endereco do byte do pixel
        LD A,($2F0A)
        AND 3           ; posicao dentro do byte
        LD B,A
        LD A,($2F0C)    ; cor 0-3 sobe para os bits 7-6
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        SLA A
        LD C,A
        LD A,$C0
        LD D,A          ; mascara comeca nos bits 7-6
        LD A,B
        OR A
        JR Z,PRONTO
DESCE:  SRL D           ; mascara e cor descem dois bits
        SRL D
        SRL C
        SRL C
        DJNZ DESCE
PRONTO: LD A,D
        CPL             ; complemento da mascara
        LD E,A
        LD A,(HL)
        AND E           ; apaga os dois bits do pixel
        OR C            ; entra a cor nova
        LD (HL),A

        LD A,($2F0A)
        LD C,A
        LD A,($2F01)
        CP C
        RET Z           ; x corrente chegou ao final
        LD A,C
        INC A
        LD ($2F0A),A
        JR LACO
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 GR6
110 POKE 12032,10:POKE 12033,117:POKE 12034,96:POKE 12035,1
120 CALL 12288
130 GOTO 130
900 DATA 58,0,47,79,58,1,47,185,48,7,50,0
910 DATA 47,121,50,1,47,58,0,47,50,10,47,58
920 DATA 2,47,50,11,47,58,3,47,230,3,50,12
930 DATA 47,58,10,47,203,63,203,63,95,22,0,58
940 DATA 11,47,38,0,111,41,41,41,41,41,25,17
950 DATA 0,128,25,58,10,47,230,3,71,58,12,47
960 DATA 203,39,203,39,203,39,203,39,203,39,203,39
970 DATA 79,62,192,87,120,183,40,10,203,58,203,58
980 DATA 203,57,203,57,16,246,122,47,95,126,163,177
990 DATA 119,58,10,47,79,58,1,47,185,200,121,60
1000 DATA 50,10,47,24,168,-1
```

Resultado esperado: uma linha horizontal da cor 1 atravessando o meio da tela. Linhas verticais e diagonais seguem o mesmo esqueleto, mudando o passo de x e y.


## Rotina 39 — Nota direta no AY-3-8910

**Objetivo.** Programar um canal do chip de som AY-3-8910 pelas portas $20/$60: período do tom, volume e abertura do mixer, sem passar pelo SOUND do BASIC.

**Interface.** Entrada: período em 12032 (palavra; menor = mais agudo), volume em 12034 (0 a 15), canal em 12035 (0, 1 ou 2). A nota soa até outra rotina mudar o canal; volume 0 silencia.

**Destrói:** AF, B, C. Desliga e religa as interrupções durante a sequência.. **Tamanho:** 71 bytes. **Arquivo:** `40-rotinas-mc1000a/39-nota-ay.asm`.

```asm
        ORG $3000
DI              ; sequencia atomica: a IRQ nao entra no meio
        LD A,($2F03)    ; canal 0-2
        ADD A,A         ; registrador do periodo fino
        LD C,A
        OUT ($20),A     ; seleciona o registrador
        LD A,($2F00)    ; periodo, byte baixo
        OUT ($60),A     ; grava
        INC C
        LD A,C
        OUT ($20),A     ; periodo grosso
        LD A,($2F01)
        AND $0F
        OUT ($60),A
        LD A,($2F03)
        ADD A,8         ; registrador de volume do canal
        OUT ($20),A
        LD A,($2F02)
        AND $0F
        OUT ($60),A
        LD A,($2F03)    ; abre o tom no mixer (registrador 7)
        LD B,A
        LD A,1
        INC B
DESCE:  DEC B
        JR Z,MASCARA
        SLA A
        JR DESCE
MASCARA: CPL            ; bit do canal zerado = tom ligado
        LD C,A
        LD A,($0150)    ; sombra do registrador 7
        AND C
        LD ($0150),A
        LD C,A
        LD A,7
        OUT ($20),A
        LD A,C
        OUT ($60),A
        EI
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 POKE 12032,0:POKE 12033,1:REM periodo 256
110 POKE 12034,12:POKE 12035,0:REM volume 12, canal 0
120 CALL 12288
130 FOR I=1 TO 1000:NEXT
140 POKE 12034,0:REM volume 0
150 CALL 12288
900 DATA 243,58,3,47,135,79,211,32,58,0,47,211
910 DATA 96,12,121,211,32,58,1,47,230,15,211,96
920 DATA 58,3,47,198,8,211,32,58,2,47,230,15
930 DATA 211,96,58,3,47,71,62,1,4,5,40,4
940 DATA 203,39,24,249,47,79,58,80,1,161,50,80
950 DATA 1,79,62,7,211,32,121,211,96,251,201,-1
```

Resultado esperado: um tom contínuo por cerca de dois segundos e depois silêncio. Experimente períodos 128, 256 e 512 para ouvir a oitava descer. O DI/EI protege a sequência porque a interrupção de música também escreve no AY e o registrador selecionado não pode ser lido de volta.


## Rotina 40 — Gravar um bloco em fita

**Objetivo.** Gravar um bloco de memória em fita cassete pelo vetor CAS_SAVE da ROM, no formato que o TLOAD lê de volta.

**Interface.** Entrada: início em 12032, fim (exclusivo) em 12034, nome de até 14 caracteres no buffer 12544. Saída: resultado em 12036 (1 = gravou) e erro em 12037 (1 = bloco recusado sem gravar). Prepare o gravador antes de chamar.

**Destrói:** AF, BC, DE, HL (e o que a rotina da ROM destruir). **Tamanho:** 38 bytes. **Arquivo:** `40-rotinas-mc1000a/40-grava-fita.asm`.

```asm
        ORG $3000
LD HL,$3100     ; nome no buffer do usuario
        LD DE,$018D     ; area de nome da ROM
        LD BC,14
        LDIR            ; copia o nome
        LD HL,($2F00)   ; inicio do bloco
        LD ($00FB),HL
        LD HL,($2F02)   ; fim exclusivo
        LD ($00FD),HL
        CALL $C012      ; CAS_SAVE: grava nome, cabecalho e dados
        LD ($2F04),A    ; 1 = gravou, 0 = recusado
        LD A,0
        JR NC,FIM
        INC A
FIM:    LD ($2F05),A    ; erro
        RET
```

**Exemplo em BASIC** (carrega a rotina e chama):

```basic
10 CLEAR 256,12031:REM protege a caixa postal e a rotina
20 AD=12288
30 READ B:IF B<0 THEN 100
40 POKE AD,B:AD=AD+1:GOTO 30
100 A$="BLOCO"
110 FOR I=1 TO LEN(A$):POKE 12543+I,ASC(MID$(A$,I,1)):NEXT
120 FOR I=LEN(A$)+1 TO 14:POKE 12543+I,32:NEXT
130 FOR I=0 TO 99:POKE 12800+I,I:NEXT:REM dados em 12800
140 POKE 12032,0:POKE 12033,50:REM inicio 12800
150 POKE 12034,100:POKE 12035,50:REM fim 12900
160 PRINT "PREPARE O GRAVADOR, APERTE REC E DEPOIS RETURN"
170 INPUT Z$
180 CALL 12288
190 PRINT PEEK(12036);PEEK(12037)
900 DATA 33,0,49,17,141,1,1,14,0,237,176,42
910 DATA 0,47,34,251,0,42,2,47,34,253,0,205
920 DATA 18,192,50,4,47,62,0,48,1,60,50,5
930 DATA 47,201,-1
```

A rotina recusa bloco com fim menor ou igual ao início, início abaixo de 256 ou fim acima da ROM, sem tocar na fita — nesses casos o erro volta 1. Para reler, o TLOAD carrega o bloco e salta para o modo de jogo; blocos de dados puros costumam ser relidos por programa próprio ou pelo monitor.


---

## Combinando rotinas

As rotinas foram escritas para trabalhar juntas pela caixa postal.
Três combinações que valem experimentar:

- **Ordenar e procurar:** carregue a rotina 24, ordene um bloco,
  depois carregue a 25 no mesmo endereço e procure nele por busca
  binária. O bloco ordenado fica onde estava; só a rotina troca.
- **Conferir uma gravação:** calcule o CRC (rotina 27) de um bloco,
  grave o bloco com a rotina 40 e, ao reler, calcule de novo. CRC
  diferente significa leitura diferente.
- **Placar na tela:** converta o placar para texto com a rotina 10 e
  escreva os dígitos um a um com a rotina 35, na posição que quiser,
  sem mover o cursor do BASIC.

## Para onde ir depois

Quem quiser entender cada instrução usada aqui — e escrever as suas
próprias rotinas em vez de só chamá-las — tem o caminho completo no
curso *Programando em Assembly Z80 no MC-1000A*, que acompanha este
conjunto. As quarenta rotinas servem de repertório: quase todo
programa em linguagem de máquina para esta máquina é, no fundo, uma
combinação de laços como os daqui com a lógica do problema.
