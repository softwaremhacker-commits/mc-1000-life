; Texto decimal → binário de 16 bits
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Ler dígitos decimais terminados em zero e montar o valor: a cada dígito, multiplica o acumulado por 10 e soma.
; Interface: Entrada: endereço do texto em 12032. Saída: valor em 12034 e erro em 12036 (1 = caractere não numérico). Valores acima de 65535 dão a volta, sem aviso.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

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
