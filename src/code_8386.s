; cartridge start entry (GOCART): disables interrupts, clears D_2039-D_203E, and falls through to func_8391
func_8386:
        sei
        lda     #$00
        ldx     #$05
@L_838B:
        sta     D_2039,x
        dex
        bpl     @L_838B
; installs VVBLKD and VKYBDF, configures ANTIC, GTIA and POKEY, and clears working RAM outside D_2039-D_203E
; unpacks data from D_8000 and D_9AD4 into D_0800, D_3000 and D_1800+$08, copies D_18A8, and falls through to func_8497
func_8391:
        sei
        lda     #$00
        sta     NMIEN
        cld
        jsr     func_8650
        ldy     #<func_85D1
        sty     VVBLKD
        ldx     #>func_85D1
        stx     VVBLKD+1
        lda     #<func_85E5
        sta     VKYBDF
        lda     #>func_85E5
        sta     VKYBDF+1
        lda     #$02
        sta     SKCTL
        lda     #$3E
        sta     D_0007
        lda     #$03
        sta     GRACTL
        lda     #$20
        sta     PMBASE
        lda     #$04
        sta     CONSOL
        lda     #$C0
        sta     NMIEN
        lda     #$40
        sta     D_0000
        sta     IRQEN
        cli
        lda     #$00
        tax
@L_83D7:
        cpx     #$39
        bcc     @L_83DF
        cpx     #$3F
        bcc     @L_83E2
@L_83DF:
        sta     D_2000,x
@L_83E2:
        sta     D_1800,x
        sta     D_1900,x
        sta     D_1A00,x
        sta     D_1B00,x
        sta     D_3000,x
        sta     D_3100,x
        sta     D_3200,x
        sta     D_3300,x
        dex
        bne     @L_83D7
        ldx     #$09
@L_83FF:
        lda     D_9AD4+$2E0,x
        sta     D_200F,x
        dex
        bpl     @L_83FF
        ldx     #$20
        lda     #$00
@L_840C:
        sta     D_0000,x
        inx
        bne     @L_840C
        inc     D_0021
        ldx     D_00DE
        dex
        stx     D_0025
        lda     #<D_0800
        sta     D_0046
        lda     #>D_0800
        sta     D_0047
        lda     #<(D_8000+$1E1)
        sta     D_0044
        lda     #>(D_8000+$1E1)
        sta     D_0045
        ldy     #$00
@L_842A:
        lda     (D_0044),y
        sta     D_0032
        bmi     @L_8432
        bpl     @L_845D
@L_8432:
        cmp     #$FF
        beq     @L_8466
        bit     D_0032
        bvs     @L_844B
        and     #$7F
        tax
        jsr     func_8702
        jsr     func_8700
@L_8443:
        jsr     func_8709
        dex
        bpl     @L_8443
        bmi     @L_842A
@L_844B:
        and     #$3F
        jsr     func_8709
        jsr     func_8702
        jsr     func_8712
        jsr     func_8709
        lda     (D_0044),y
        and     #$0F
@L_845D:
        jsr     func_8709
        jsr     func_8702
        jmp     @L_842A
@L_8466:
        lda     #<(D_8000+$03)
        sta     D_0044
        lda     #>(D_8000+$03)
        sta     D_0045
        lda     #<D_3000
        sta     D_0046
        lda     #>D_3000
        sta     D_0047
        jsr     func_86CC
        lda     #<(D_9AD4+$325)
        sta     D_0044
        lda     #>(D_9AD4+$325)
        sta     D_0045
        lda     #<(D_1800+$08)
        sta     D_0046
        lda     #>(D_1800+$08)
        sta     D_0047
        jsr     func_86CC
        ldx     #$1F
@L_848E:
        lda     D_9AD4+$387,x
        sta     D_18A8,x
        dex
        bpl     @L_848E
; clears per-game state, sets the display list at D_9AD4+$42D and VDSLST to func_854F when D_0021 is zero, and runs the frame loop
; each vertical blank resets D_004A and CHBASE, pauses on D_0079, or dispatches func_8719 (D_0021 non-zero) / func_87D3 and func_8B45
func_8497:
        lda     #$00
        ldx     #$1F
@L_849B:
        sta     D_0028,x
        dex
        bpl     @L_849B
        txs
        jsr     func_90F2
        lda     #$00
        ldx     #$1F
@L_84A8:
        sta     D_0400,x
        dex
        bpl     @L_84A8
        lda     D_0023
        sta     D_0038
        sta     D_0039
        jsr     func_9122
        jsr     func_9140
        jsr     func_915E
        ldx     #$03
@L_84BF:
        lda     D_9AD4+$149,x
        sta     D_0053,x
        dex
        bpl     @L_84BF
        lda     D_0021
        bne     @L_8507
        lda     #$FF
        sta     D_004A
@L_84CF:
        lda     D_004A
        bne     @L_84CF
        lda     #<(D_9AD4+$42D)
        sta     D_0005
        sta     DLISTL
        lda     #>(D_9AD4+$42D)
        sta     D_0006
        sta     DLISTH
        lda     #<func_854F
        sta     VDSLST
        lda     #>func_854F
        sta     VDSLST+1
        lda     #$11
        sta     PRIOR
        jsr     func_8DBB
        jsr     func_8E07
        lda     D_0022
        beq     @L_8500
        jsr     func_86B2
        jmp     @L_8503
@L_8500:
        jsr     func_8696
@L_8503:
        lda     #$02
        sta     D_0024
@L_8507:
        ldx     #$FF
        stx     D_004A
@L_850B:
        lda     D_004A
        bne     @L_850B
        tax
        dex
        stx     D_004A
        txs
        stx     COLPF1
        lda     #$F8
        sta     CHBASE
        lda     D_0079
        beq     @L_8526
        jsr     func_90F2
        jmp     @L_850B
@L_8526:
        ldx     #$2A
        jsr     func_8B23
        ldx     #$47
        jsr     func_8B23
        lda     D_0028
        bne     @L_8536
        stx     D_0004
@L_8536:
        inc     D_00DE
        lda     D_0021
        beq     @L_8542
        jsr     func_8719
        jmp     @L_850B
@L_8542:
        jsr     func_87D3
        lda     D_00C3
        bne     @L_850B
        jsr     func_8B45
        jmp     @L_850B
; handles a display list interrupt, stepping through four colour/CHBASE stages counted by D_0020
; stage 0 sets CHBASE $30 and COLPF1/COLPF2; stage 1 sets COLPF1; stage 2 sets COLPF0/COLPF3; stage 3 clears COLPM0..COLPM2 and COLPF3
func_854F:
        pha
        txa
        pha
        tya
        pha
        ldx     D_0020
        bne     @L_856D
        lda     #$30
        ldy     D_007E
        ldx     D_0053
        nop
        sta     CHBASE
        sta     WSYNC
        sty     COLPF1
        stx     COLPF2
        bne     @L_859A
@L_856D:
        cpx     #$01
        bne     @L_857B
        lda     D_0054
        sta     WSYNC
        sta     COLPF1
        bne     @L_859A
@L_857B:
        cpx     #$02
        bne     @L_858E
        lda     D_0055
        ldx     D_0056
        sta     WSYNC
        stx     COLPF0
        sta     COLPF3
        bne     @L_859A
@L_858E:
        dex
        lda     #$00
@L_8591:
        sta     COLPM0,x
        dex
        bpl     @L_8591
        sta     COLPF3
@L_859A:
        inc     D_0020
        pla
        tay
        pla
        tax
        pla
        rti
; handles a display list interrupt and falls through to func_85CB
; on the first line (D_0020 zero) sets CHBASE to $18 and COLPF1/COLPF2 from D_0054/D_0053; later lines load CHBASE from D_9AD4+$2EA,x
func_85A2:
        pha
        txa
        pha
        tya
        pha
        ldx     D_0020
        bne     @L_85C0
        ldy     D_0054
        lda     D_0053
        ldx     #$18
        sta     WSYNC
        stx     CHBASE
        sta     COLPF2
        sty     COLPF1
        jmp     @L_85C9
@L_85C0:
        lda     D_9AD4+$2EA,x
        sta     WSYNC
        sta     CHBASE
@L_85C9:
        inc     D_0020
; @reference func_85CB
; deferred vertical blank handler (VVBLKD): resets D_0020 and D_004A, restores CHBASE to $F8, saturates D_004B at $80, and returns via func_85CB
func_85D1:
        lda     #$00
        sta     D_0020
        sta     D_004A
        lda     #$F8
        sta     CHBASE
        lda     D_004B
        bmi     @L_85E2
        inc     D_004B
@L_85E2:
        jmp     func_85CB
; deferred keyboard handler (VKYBDF): debounces keys with D_004B >= $0A, records A in D_00F1, and dispatches codes $0A-$0E
; $0E jumps to func_8391, $0C clears D_0021 and jumps to func_8497, $0D toggles D_0079, $0A toggles D_0022, and $0B steps D_0023
func_85E5:
        ldx     D_004B
        ldy     #$00
        sty     D_004B
        cpx     #$0A
        bcc     func_85CB
        inc     D_00F3
        sta     D_00F1
        cmp     #$0A
        beq     @L_861F
        cmp     #$0B
        beq     @L_862F
        cmp     #$0C
        beq     @L_860A
        cmp     #$0D
        beq     @L_8612
        cmp     #$0E
        bne     func_85CB
        jmp     func_8391
@L_860A:
        ldx     #$00
        stx     D_0021
        cli
        jmp     func_8497
@L_8612:
        lda     D_0021
        bne     func_85CB
        lda     D_0079
        eor     #$FF
        sta     D_0079
        jmp     func_85CB
@L_861F:
        lda     D_0021
        beq     @L_862C
        ror     a
        bcs     @L_862C
        lda     D_0022
        eor     #$01
        sta     D_0022
@L_862C:
        jmp     func_85CB
@L_862F:
        lda     D_0021
        beq     @L_864D
        ror     a
        bcs     @L_864D
        inc     D_0023
        lda     D_0023
        cmp     #$03
        bcc     @L_864D
        cmp     #$0D
        bne     @L_8648
        lda     #$00
        sta     D_0023
        beq     @L_864D
@L_8648:
        lsr     a
        bcc     @L_864D
        inc     D_0023
@L_864D:
        jmp     func_85CB
; points DLISTL/DLISTH and their BIOS shadows D_0005/D_0006 at the blank display list below
func_8650:
        lda     #<@L_865F
        sta     D_0005
        sta     DLISTL
        lda     #>@L_865F
        sta     D_0006
        sta     DLISTH
        rts
; blank ANTIC display list: three 8-scanline blanks ($70) and JVB ($41) back to @L_865F
@L_865F:
        .byte   $70,$70,$70,$41
        .word   @L_865F
; @reference func_8665
; @reference func_8696
; @reference func_86A6
; @reference func_86B2
; @reference func_86CC
; loads the byte at (D_0044),y and falls through to func_8702 to increment D_0044/D_0045
func_8700:
        lda     (D_0044),y
; @reference func_8702
; shared return target
func_8708:
        rts
; @reference func_8709
; @reference func_8712
; @reference func_8719
; @reference func_87D3
; @reference func_8A33
; @reference func_8B23
; @reference func_8B45
; @reference func_8B54
; @reference func_8BB9
; @reference func_8BEC
; @reference func_8C28
; @reference func_8C3B
; @reference func_8CB1
; @reference func_8D2C
; @reference func_8D36
; @reference func_8D63
; @reference func_8D66
; @reference func_8D6A
; @reference func_8D75
; @reference func_8D93
; @reference func_8D99
; @reference func_8DA3
; @reference func_8DAB
; @reference func_8DB1
; shared return target
func_8DBA:
        rts
; @reference func_8DBB
; @reference func_8E07
; @reference func_8E18
; @reference func_8E34
; @reference func_8E44
; @reference func_8E56
; @reference func_8F06
; shared return target
func_8F5E:
        rts
; @reference func_8F5F
; @reference func_8FEA
; @reference func_903B
; @reference func_903F
; @reference func_905C
; @reference func_90C8
; @reference func_90EE
; shared return target
func_90F1:
        rts
; @reference func_90F2
; @reference func_90FD
; @reference func_9104
; @reference func_9117
; @reference func_9122
; @reference func_9140
; @reference func_915E
; @reference func_917C
; @reference func_920F
; @reference func_9218
; @reference func_9224
; @reference func_9277
; shared return target
func_928F:
        rts
