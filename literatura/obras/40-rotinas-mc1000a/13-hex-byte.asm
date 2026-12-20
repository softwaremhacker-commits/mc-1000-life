; Dois caracteres hexadecimais → byte
; Preparado por Marcelo Coelho Silva
;
; Objetivo: O caminho inverso: ler dois caracteres hexadecimais (maiúsculas ou minúsculas) e remontar o byte.
; Interface: Entrada: caracteres em 12032 e 12033. Saída: byte em 12034 e erro em 12035 (1 = caractere inválido).
; Destroi: AF, B, C
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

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
