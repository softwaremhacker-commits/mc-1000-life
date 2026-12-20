; Binário de 16 bits → texto decimal
; Preparado por Marcelo Coelho Silva
;
; Objetivo: Converter um valor de 0 a 65535 em cinco caracteres decimais com zeros à esquerda, contando subtrações de cada casa.
; Interface: Entrada: valor em 12032, endereço do destino em 12034. Saída: 5 dígitos e um zero terminador no destino.
; Destroi: AF, BC, DE, HL
; Caixa postal em $2F00 (12032); chamada com CALL 12288 a partir do BASIC.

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
