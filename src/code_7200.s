; @reference func_7200
; @reference func_73E3
; @reference func_7411
; writes HSCROL from the low two bits of D_231A XOR D_2300; every fourth call adds D_2302 to three entries at D_0492 (stride 3)
; decrements D_0493,x on $FF, increments D_231A, and falls through to func_744A (rts)
func_741D:
        lda     D_231A
        and     #$03
        tax
        eor     D_2300
        sta     HSCROL
        txa
        bne     @L_7447
        ldx     #$06
@L_742E:
        lda     D_0492,x
        clc
        adc     D_2302
        sta     D_0492,x
        cmp     #$FF
        bne     @L_743F
        dec     D_0493,x
@L_743F:
        dex
        dex
        dex
        bpl     @L_742E
        inc     D_231B
@L_7447:
        inc     D_231A
; shared return target
func_744A:
        rts
; @reference func_744B
; @reference func_746A
; @reference func_746D
; @reference func_7470
; shared return target
func_74AC:
        rts
; @reference func_74AD
; @reference func_74F7
; handles a display list interrupt: sets CHBASE to $7C, player colours 1-3 to $2A, and playfield colours 0-3 from D_754E indexed by D_04C0
func_751C:
        pha
        txa
        pha
        lda     #$7C
        sta     CHBASE
        lda     #$2A
        sta     COLPM1
        sta     COLPM2
        sta     COLPM3
        ldx     D_04C0
        lda     D_754E+$3D4,x
        sta     COLPF0
        lda     D_754E+$3DA,x
        sta     COLPF1
        lda     D_754E+$3E0,x
        sta     COLPF2
        lda     D_754E+$3E6,x
        sta     COLPF3
        pla
        tax
        pla
        rti
