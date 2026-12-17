; @reference func_92C2
; adds the six BCD digits at D_0072-D_0077 into the six screen digits ending at D_2000+$2F (D_0033 zero) or
; D_2000+$4C, blanking leading zeros, then clears D_0072-D_0077; the first time D_202B or D_2048 is no longer blank,
; increments D_0036,x and D_0034,x, stores $0079 in D_00E8/D_00E9 and jumps to func_8D36
func_935C:
        lda     #$00
        sta     D_0078
        sed
        lda     D_0033
        beq     @L_9369
        ldx     #$4C
        bne     @L_936B
@L_9369:
        ldx     #$2F
@L_936B:
        ldy     #$05
@L_936D:
        clc
        lda     D_2000,x
        and     #$0F
        adc     D_0078
        adc     D_0072,y
        pha
        and     #$10
        beq     @L_937F
        lda     #$01
@L_937F:
        sta     D_0078
        pla
        ora     #$10
        cmp     #$10
        bne     @L_939A
        cpy     #$00
        bne     @L_938F
        tya
        beq     @L_939A
@L_938F:
        lda     D_1FFF,x
        bne     @L_9398
        lda     D_0078
        beq     @L_939A
@L_9398:
        lda     #$10
@L_939A:
        sta     D_2000,x
        dex
        dey
        bpl     @L_936D
        cld
        ldx     #$05
        lda     #$00
@L_93A6:
        sta     D_0072,x
        dex
        bpl     @L_93A6
        ldx     D_0033
        lda     D_0036,x
        bne     @L_93BA
        cpx     #$00
        bne     @L_93BB
        lda     D_202B
        bne     @L_93C0
@L_93BA:
        rts
@L_93BB:
        lda     D_2048
        beq     @L_93BA
@L_93C0:
        inc     D_0036,x
        inc     D_0034,x
        lda     #$79
        sta     D_00E8
        lda     #$00
        sta     D_00E9
        jmp     func_8D36
; looks up D_0063,x and gPlayer0HorizontalPosition,x in two ten-byte tables, uses the two positions as row and column of D_9416, and
; returns the entry (also left in D_0032): 0 when a value is not found, the low four bits when bit 7 is set, with bit 0
; cleared too when X is not 4 and gFlags_AC,x is 2
func_93CF:
        lda     D_0063,x
        ldy     #$09
@L_93D3:
        cmp     D_9AD4+$F2,y
        beq     @L_93DF
        dey
        bpl     @L_93D3
        lda     #$00
        beq     @L_9411
@L_93DF:
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        sta     D_0032
        lda     gPlayer0HorizontalPosition,x
        ldy     #$09
@L_93EA:
        cmp     D_9AD4+$FC,y
        beq     @L_93F6
        dey
        bpl     @L_93EA
        lda     #$00
        beq     @L_9411
@L_93F6:
        tya
        clc
        adc     D_0032
        tay
        lda     D_9416,y
        bpl     @L_9411
        and     #$0F
        cpx     #$04
        beq     @L_9411
        pha
        lda     gFlags_AC,x
        tay
        pla
        cpy     #$02
        bne     @L_9411
        and     #$0E
@L_9411:
        sta     D_0032
        lda     D_0032
        rts
