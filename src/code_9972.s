; steps the object in X only when gFlags_AC,x is $02 or $82; picks a step index in Y (0 when D_0063,x is $74 and gPlayer0HorizontalPosition,x is outside $52-$A6,
; else 1 when gFlags_AC,x has bit 7 set, else D_00E2), passes it to func_99D6, and when that returns plus
; calls func_93CF, func_97B4 (only if func_93CF returned nonzero) and func_98E3 once per count in D_00E5, Y+1 times
func_9972:
        lda     gFlags_AC,x
        cmp     #$02
        beq     @L_997C
        cmp     #$82
        bne     @L_99B0
@L_997C:
        lda     D_0063,x
        cmp     #$74
        bne     @L_998C
        lda     gPlayer0HorizontalPosition,x
        cmp     #$A7
        bcs     @L_9994
        cmp     #$52
        bcc     @L_9994
@L_998C:
        lda     gFlags_AC,x
        bpl     @L_9998
        ldy     #$01
        bne     @L_999A
@L_9994:
        ldy     #$00
        beq     @L_999A
@L_9998:
        ldy     D_00E2
@L_999A:
        jsr     func_99D6
        bmi     @L_99B0
        sty     D_00E5
@L_99A1:
        jsr     func_93CF
        beq     @L_99A9
        jsr     func_97B4
@L_99A9:
        jsr     func_98E3
        dec     D_00E5
        bpl     @L_99A1
@L_99B0:
        rts
; sets D_00E4 to 8, calls func_99E2 and keeps its Y result in D_00E5 as a loop counter; then, until D_0063,x equals
; D_00A4,x and gPlayer0HorizontalPosition,x equals D_00A0,x, calls func_93CF, calls func_97B4 when that leaves Z clear, and calls
; func_98E3, counting D_00E5 down until it goes negative
func_99B1:
        lda     #$08
        sta     D_00E4
        jsr     func_99E2
        sty     D_00E5
@L_99BA:
        lda     D_0063,x
        cmp     D_00A4,x
        bne     @L_99C6
        lda     gPlayer0HorizontalPosition,x
        cmp     D_00A0,x
        beq     @L_99D5
@L_99C6:
        jsr     func_93CF
        beq     @L_99CE
        jsr     func_97B4
@L_99CE:
        jsr     func_98E3
        dec     D_00E5
        bpl     @L_99BA
@L_99D5:
        rts
; loads the byte at D_0057+Y and stores it in D_00E4, negates it when bit 7 is set (two's complement),
; then falls into func_99E2 with the magnitude in A
func_99D6:
        lda     D_0057,y
        sta     D_00E4
        bpl     func_99E2
        eor     #$FF
        clc
        adc     #$01
; adds table entry A (the table follows the rts) to D_008E,x; with no carry it returns Y = 0,
; with a carry it stores the entry over D_008E,x and returns Y = 1, or the index in Y when bit 7 of D_00E4 is set
func_99E2:
        tay
        lda     D_008E,x
        clc
        adc     @L_99FD,y
        sta     D_008E,x
        bcc     @L_99FA
        lda     @L_99FD,y
        sta     D_008E,x
        bit     D_00E4
        bmi     @L_99FC
        ldy     #$01
        bne     @L_99FC
@L_99FA:
        ldy     #$00
@L_99FC:
        rts
@L_99FD:
        .byte   $00,$11,$21,$31,$41,$51,$61,$71
        .byte   $81
; with bit 0 of D_00DE clear, takes X from bits 1-2; when gFlags_AC,x is $82 (or $02 with X = 0) copies gMissile3HorizontalPosition and D_0067
; into D_00A0,x and D_00A4,x; with gFlags_AC,x $02 and D_00E7 zero it reads that pair from the table at D_9AD4+$245 instead;
; for X = 3, 2 and 1 it compares distances with $50, compares with D_006A and D_0065, or adds or subtracts $18 by D_0071's low bits
func_9A06:
        lda     D_00DE
        and     #$07
        lsr     a
        bcs     @L_9A52
        tax
        lda     gFlags_AC,x
        cmp     #$82
        bne     @L_9A17
        jmp     @L_9ABC
@L_9A17:
        cmp     #$02
        bne     @L_9A52
        lda     D_00E7
        bne     @L_9A22
        jmp     @L_9AC5
@L_9A22:
        cpx     #$03
        bne     @L_9A53
        lda     D_0066
        sec
        sbc     D_0067
        bcs     @L_9A31
        eor     #$FF
        adc     #$01
@L_9A31:
        cmp     #$50
        bcc     @L_9A38
        jmp     @L_9ABC
@L_9A38:
        lda     D_006B
        sec
        sbc     gMissile3HorizontalPosition
        bcs     @L_9A43
        eor     #$FF
        adc     #$01
@L_9A43:
        cmp     #$50
        bcs     @L_9ABC
        lda     RANDOM
        sta     gRandomNumber
        tay
        lda     CartridgeStart,y
        sta     D_00A7
@L_9A52:
        rts
@L_9A53:
        cpx     #$02
        bne     @L_9A86
        lda     gMissile3HorizontalPosition
        sec
        sbc     D_006A
        adc     gMissile3HorizontalPosition
        bcc     @L_9A6C
        lda     gMissile3HorizontalPosition
        cmp     D_006A
        bcc     @L_9A6A
        lda     #$BE
        bne     @L_9A6C
@L_9A6A:
        lda     #$2A
@L_9A6C:
        sta     D_00A2
        lda     D_0067
        sec
        sbc     D_0065
        adc     D_0067
        bcc     @L_9A83
        lda     D_0067
        cmp     D_0065
        bcc     @L_9A81
        lda     #$C0
        bne     @L_9A83
@L_9A81:
        lda     #$3C
@L_9A83:
        sta     D_00A6
        rts
@L_9A86:
        cpx     #$01
        bne     @L_9ABC
        lda     D_0071
        lsr     a
        bcc     @L_9A9A
        lda     D_0067
        sbc     #$18
@L_9A93:
        sta     D_00A5
        lda     gMissile3HorizontalPosition
        sta     D_00A1
        rts
@L_9A9A:
        lsr     a
        bcc     @L_9AA4
        lda     D_0067
        clc
        adc     #$18
        bne     @L_9A93
@L_9AA4:
        lsr     a
        bcc     @L_9AB2
        lda     gMissile3HorizontalPosition
        sbc     #$18
@L_9AAB:
        sta     D_00A1
        lda     D_0067
        sta     D_00A5
        rts
@L_9AB2:
        lsr     a
        bcc     @L_9A52
        lda     gMissile3HorizontalPosition
        clc
        adc     #$18
        bne     @L_9AAB
@L_9ABC:
        lda     gMissile3HorizontalPosition
        sta     D_00A0,x
        lda     D_0067
        sta     D_00A4,x
        rts
@L_9AC5:
        txa
        asl     a
        tay
        lda     D_9AD4+$245,y
        sta     D_00A0,x
        iny
        lda     D_9AD4+$245,y
        sta     D_00A4,x
        rts
