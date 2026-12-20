; Limpar a tela de texto
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Encher os 512 bytes da tela de texto (32×16) com espaços, abrindo e fechando a janela da VRAM pela porta $80.
; Interface: Sem entrada. Pressupõe o modo de texto de 32 colunas; a sombra da porta em $00F5 é restaurada ao sair.
; Destroi: AF, BC, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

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
