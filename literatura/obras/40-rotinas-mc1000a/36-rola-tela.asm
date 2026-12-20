; Rolar a tela de texto uma linha
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Subir o conteúdo da tela de texto uma linha copiando a VRAM sobre si mesma e limpando a última linha.
; Interface: Sem entrada. Pressupõe o modo de texto de 32 colunas.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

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
