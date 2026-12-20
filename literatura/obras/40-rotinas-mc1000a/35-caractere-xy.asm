; Caractere numa posição da tela de texto
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Escrever um caractere direto na célula (x, y) da tela de texto 32×16, sem passar pelo cursor do BASIC.
; Interface: Entrada: x em 12032 (0 a 31), y em 12033 (0 a 15), caractere em 12034. Saída: erro em 12035 (1 = fora da tela).
; Destroi: AF, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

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
