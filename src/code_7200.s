; @reference func_7200
; counts D_00DE up to 4; on the fourth call loads AUDF1, AUDC1, AUDF2 and AUDC2 from the four-byte entry of D_754E selected by D_231E (offset $992), steps D_231E and restarts the count
func_73E3:
        lda     D_00DE
        cmp     #$04
        bcc     @L_740E
        lda     D_231E
        asl     a
        asl     a
        tax
        lda     D_754E+$992,x
        sta     AUDF1
        lda     D_754E+$993,x
        sta     AUDC1
        lda     D_754E+$994,x
        sta     AUDF2
        lda     D_754E+$995,x
        sta     AUDC2
        inc     D_231E
        lda     #$FF
        sta     D_00DE
@L_740E:
        inc     D_00DE
        rts
; adds D_2303 to the accumulator D_2318; when the addition does not carry, jumps to the rts at func_744A, otherwise falls through to func_741D
func_7411:
        lda     D_2303
        clc
        adc     D_2318
        sta     D_2318
        bcc     func_744A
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
; adds the step D_2305,x to the accumulator D_2307,x; on a carry, increments the counter D_2309,x and clears it when it reaches the limit D_230B,x
; jumps to func_746D when the counter has not reached the limit or X is not zero, otherwise falls through to func_746A
func_744B:
        lda     D_2307,x
        clc
        adc     D_2305,x
        sta     D_2307,x
        bcc     func_74AC
        inc     D_2309,x
        lda     D_2309,x
        cmp     D_230B,x
        bcc     func_746D
        lda     #$00
        sta     D_2309,x
        txa
        bne     func_746D
; stores A in D_231C, then falls through to func_746D
func_746A:
        sta     D_231C
; jumps to func_74AD when X is not zero, otherwise falls through to the code that follows
func_746D:
        txa
        bne     func_74AD
; copies D_230F three-byte records from the pointer in D_2314/D_2315, starting at offset D_231C, into the tables at D_2400, D_2450 and D_24A0
; the first column is $2C when bit 7 of gFlags_2301 is set, else $28 minus D_230F; the next offset goes back to D_231C, then falls through to the rts at func_74AC
func_7470:
        lda     #$2C
        bit     gFlags_2301
        bmi     @L_747D
        lda     #$28
        sec
        sbc     D_230F
@L_747D:
        tax
        lda     D_230F
        sta     D_2316
        ldy     D_231C
        lda     D_2314
        sta     gPointer_44
        lda     D_2315
        sta     gPointerHi_45
@L_7491:
        lda     (gPointer_44),y
        sta     D_2400,x
        iny
        lda     (gPointer_44),y
        sta     D_2450,x
        iny
        lda     (gPointer_44),y
        sta     D_24A0,x
        iny
        inx
        dec     D_2316
        bne     @L_7491
        sty     D_231C
; shared return target
func_74AC:
        rts
; copies gCount_2310 rows of gCount_2311 bytes each into RAM from page $25 on, at the low byte D_2313, one page per row
; the source pointer comes from the word table at D_754E+$C0 indexed by D_230A, or from D_754E+$CC when D_04C0 is 1;
; the source advances by gCount_2311 bytes per row, and the routine leaves through the rts at func_74AC
func_74AD:
        lda     #$25
        sta     gPointerHi_47
        lda     D_2313
        sta     gPointer_46
        lda     D_230A
        asl     a
        tay
        ldx     D_04C0
        cpx     #$01
        beq     @L_74CB
        lda     D_754E+$C0,y
        ldx     D_754E+$C1,y
        jmp     @L_74D1
@L_74CB:
        lda     D_754E+$CC,y
        ldx     D_754E+$CD,y
@L_74D1:
        sta     gPointer_44
        stx     gPointerHi_45
        ldx     gCount_2310
@L_74D8:
        ldy     gCount_2311
        dey
@L_74DC:
        lda     (gPointer_44),y
        sta     (gPointer_46),y
        dey
        bpl     @L_74DC
        dex
        beq     func_74AC
        lda     gPointer_44
        clc
        adc     gCount_2311
        sta     gPointer_44
        bcc     @L_74F2
        inc     gPointerHi_45
@L_74F2:
        inc     gPointerHi_47
        jmp     @L_74D8
; adds D_2304 to the accumulator D_2319; when that addition carries, subtracts D_2302 from D_2312
; and stores the result to HPOSP1 onward, gCount_2310 entries stepping 8 each
func_74F7:
        lda     D_2304
        clc
        adc     D_2319
        sta     D_2319
        bcc     @L_751B
        lda     D_2312
        sec
        sbc     D_2302
        sta     D_2312
        ldx     #$00
@L_750F:
        sta     HPOSP1,x
        clc
        adc     #$08
        inx
        cpx     gCount_2310
        bne     @L_750F
@L_751B:
        rts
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
