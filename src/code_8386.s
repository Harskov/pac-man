; cartridge start entry (GOCART): disables interrupts, clears D_2039-D_203E, and falls through to func_8391
CartridgeStart:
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
        ldy     #<VerticalBlankDeferredHandler
        sty     VVBLKD
        ldx     #>VerticalBlankDeferredHandler
        stx     VVBLKD+1
        lda     #<KeyboardDeferredHandler
        sta     VKYBDF
        lda     #>KeyboardDeferredHandler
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
        sta     gPointer_46
        lda     #>D_0800
        sta     gPointerHi_47
        lda     #<(D_8000+$1E1)
        sta     gPointer_44
        lda     #>(D_8000+$1E1)
        sta     gPointerHi_45
        ldy     #$00
@L_842A:
        lda     (gPointer_44),y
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
        lda     (gPointer_44),y
        and     #$0F
@L_845D:
        jsr     func_8709
        jsr     func_8702
        jmp     @L_842A
@L_8466:
        lda     #<(D_8000+$03)
        sta     gPointer_44
        lda     #>(D_8000+$03)
        sta     gPointerHi_45
        lda     #<D_3000
        sta     gPointer_46
        lda     #>D_3000
        sta     gPointerHi_47
        jsr     func_86CC
        lda     #<(D_9AD4+$325)
        sta     gPointer_44
        lda     #>(D_9AD4+$325)
        sta     gPointerHi_45
        lda     #<(D_1800+$08)
        sta     gPointer_46
        lda     #>(D_1800+$08)
        sta     gPointerHi_47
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
; restores Y, X and A from the stack and returns from the interrupt; the shared exit of the deferred vertical blank and keyboard handlers
func_85CB:
        pla
        tay
        pla
        tax
        pla
        rti
; deferred vertical blank handler (VVBLKD): resets D_0020 and D_004A, restores CHBASE to $F8, saturates D_004B at $80, and returns via func_85CB
VerticalBlankDeferredHandler:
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
KeyboardDeferredHandler:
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
; clears GTIA's HPOSP0-HPOSM3 and POKEY's AUDF1-AUDC4 (eight registers each), points the display list at D_9AD4+$40B (BIOS shadow and hardware),
; sets VDSLST to func_85A2, and copies four bytes from D_9AD4+$145 into D_000C-D_000F
func_8665:
        lda     #$00
        ldx     #$07
@L_8669:
        sta     HPOSP0,x
        sta     AUDF1,x
        dex
        bpl     @L_8669
        lda     #<(D_9AD4+$40B)
        sta     D_0005
        sta     DLISTL
        lda     #>(D_9AD4+$40B)
        sta     D_0006
        sta     DLISTH
        lda     #<func_85A2
        sta     VDSLST
        lda     #>func_85A2
        sta     VDSLST+1
        ldy     #$03
@L_868C:
        lda     D_9AD4+$145,y
        sta     D_000C,y
        dey
        bpl     @L_868C
        rts
; clears the seven bytes at each of D_2020, D_202A and D_2047, counting X down from 6, and falls through to the code after it
func_8696:
        ldx     #$06
        lda     #$00
@L_869A:
        sta     D_2020,x
        sta     D_2047,x
        sta     D_202A,x
        dex
        bpl     @L_869A
; calls func_8DAB, which stores $11, $35 and $30 in D_2004-D_2006, then stores $10 in D_202E and D_202F and returns
func_86A6:
        jsr     func_8DAB
        lda     #$10
        sta     D_202E
        sta     D_202F
        rts
; clears the seven bytes at each of D_202A and D_2047, counting X down from 6, then calls func_8D93 and stores $10 in D_204B and D_204C
; the bne is a branch-always (A is $10) into func_86A6, which sets D_2004-D_2006 and D_202E-D_202F and returns
func_86B2:
        ldx     #$06
        lda     #$00
@L_86B6:
        sta     D_202A,x
        sta     D_2047,x
        dex
        bpl     @L_86B6
        jsr     func_8D93
        lda     #$10
        sta     D_204B
        sta     D_204C
        bne     func_86A6
; unpacks a byte stream read through gPointer_44 into the buffer at gPointer_46, one source byte per step, until a $FF byte
; a byte with its top two bits clear is an index into the table at D_9AD4+$2A1, and that table byte is stored once
; otherwise the top two bits are a repeat count less one and the low six bits are the table index; $FF returns through func_8708
func_86CC:
        ldy     #$00
        lda     (gPointer_44),y
        and     #$C0
        bne     @L_86E3
        lda     (gPointer_44),y
        tax
        lda     D_9AD4+$2A1,x
        jsr     func_8709
@L_86DD:
        jsr     func_8702
        jmp     func_86CC
@L_86E3:
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     D_0032
        lda     (gPointer_44),y
        cmp     #$FF
        beq     func_8708
        and     #$3F
        tax
        lda     D_9AD4+$2A1,x
@L_86F7:
        jsr     func_8709
        dec     D_0032
        bpl     @L_86F7
        bmi     @L_86DD
; loads the byte at (gPointer_44),y and falls through to func_8702 to increment gPointer_44/gPointerHi_45
func_8700:
        lda     (gPointer_44),y
; steps the 16-bit pointer at gPointer_44/gPointerHi_45 by one; falls through to the shared return at func_8708 when the low byte did not wrap
func_8702:
        inc     gPointer_44
        bne     func_8708
        inc     gPointerHi_45
; shared return target
func_8708:
        rts
; stores A at the byte gPointer_46/gPointerHi_47 points to, offset by Y, then steps the pointer by one
func_8709:
        sta     (gPointer_46),y
        inc     gPointer_46
        bne     @L_8711
        inc     gPointerHi_47
@L_8711:
        rts
; loads the byte at (gPointer_44),y and shifts its high nibble down into the low four bits
func_8712:
        lda     (gPointer_44),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        rts
; runs one frame of the screen that the main loop shows while D_0021 is non-zero (A holds D_0021): 1 clears D_1C00, D_1D00 and D_0F00 through
; func_8665's setup, writes the character rows at D_1C18 and D_1C2C and steps D_0021; 3 counts D_0026 down to zero first and then does the same;
; 1, 2 and 4 then fill D_1C54-D_1D75 from D_0022, D_0023 and tables in D_9AD4 and call func_9786; any other value returns
func_8719:
        cmp     #$01
        beq     @L_8731
        cmp     #$02
        beq     @L_8759
        cmp     #$03
        beq     @L_872A
        cmp     #$04
        beq     @L_8759
        rts
@L_872A:
        lda     D_0026
        beq     @L_8731
        dec     D_0026
        rts
@L_8731:
        jsr     func_8665
        ldx     #$00
        txa
@L_8737:
        sta     D_1C00,x
        sta     D_1D00,x
        sta     D_0F00,x
        dex
        bne     @L_8737
        sta     D_000D
@L_8745:
        txa
        clc
        adc     #$C1
        sta     D_1C18,x
        txa
        adc     #$CD
        sta     D_1C2C,x
        inx
        cpx     #$0C
        bne     @L_8745
        inc     D_0021
@L_8759:
        ldx     D_0022
        inx
        txa
        ora     #$50
        sta     D_1C54
        lda     D_0022
        bne     @L_876D
        jsr     func_8696
        lda     #$12
        bne     @L_8772
@L_876D:
        jsr     func_86B2
        lda     #$11
@L_8772:
        sta     D_1C91
        ldx     #$0A
@L_8777:
        lda     D_9AD4+$450,x
        sta     D_1C93,x
        ora     #$40
        sta     D_1C56,x
        dex
        bpl     @L_8777
        ldx     #$0F
@L_8787:
        lda     D_9AD4+$45B,x
        sta     D_1C7A,x
        lda     D_9AD4+$46B,x
        sta     D_1CF2,x
        lda     D_9AD4+$303,x
        sta     D_1D56,x
        dex
        bpl     @L_8787
        ldx     D_0023
        lda     D_9AD4+$317,x
        sta     D_1CC6
        clc
        adc     #$01
        sta     D_1CC7
        ldx     #$13
@L_87AC:
        lda     D_9AD4+$2EF,x
        sta     D_1D04,x
        dex
        bpl     @L_87AC
        ldx     #$08
@L_87B7:
        lda     D_9AD4+$47B,x
        sta     D_1D6D,x
        dex
        bpl     @L_87B7
        lda     #$26
        ldx     #$2F
        ldy     #$32
        sta     D_1C8D
        stx     D_1C8E
        sty     D_1C8F
        jsr     func_9786
        rts
; checks player and missile collision registers, updates the resulting state and sound, and calls the frame routines
func_87D3:
        jsr     func_8D75
        lda     D_0024
        beq     @L_87DE
        cmp     #$02
        beq     @L_87FC
@L_87DE:
        lda     D_0028
        beq     @L_87EC
        lda     D_0022
        beq     @L_87E9
        jsr     func_8D93
@L_87E9:
        jmp     func_8DAB
@L_87EC:
        lda     D_002E
        beq     @L_87F3
        jmp     func_8C3B
@L_87F3:
        lda     D_0029
        bne     @L_8835
        lda     D_002A
        bne     @L_8805
@L_87FB:
        rts
@L_87FC:
        inc     D_002A
        lda     #$00
        sta     D_0024
        jmp     func_8CB1
@L_8805:
        lda     D_00DE
        and     #$03
        bne     @L_87FB
        ldx     D_0081
        cpx     #$40
        beq     @L_8830
        lda     D_9AD4+$1AF,x
        sta     AUDF1
        lda     D_9AD4+$1EF,x
        sta     AUDF2
        lda     #$A8
        sta     AUDC1
        lda     #$A4
        sta     AUDC2
        inc     D_0081
        cpx     #$28
        bne     @L_87FB
        jmp     func_8D2C
@L_8830:
        inc     D_0029
@L_8832:
        jsr     func_8D6A
@L_8835:
        lda     D_002C
        beq     @L_885C
        cmp     #$01
        bne     @L_884F
        jsr     func_8A33
        lda     D_002B
        bne     @L_87FB
        lda     D_0028
        bne     @L_87FB
        inc     D_002C
        lda     #$40
        sta     D_002D
        rts
@L_884F:
        lda     D_002D
        beq     @L_8856
        dec     D_002D
        rts
@L_8856:
        lda     #$00
        sta     D_002C
        beq     @L_8832
@L_885C:
        jsr     func_94F7
        lda     D_00CB
        beq     @L_8869
        jsr     func_8E56
        jmp     func_8F06
@L_8869:
        lda     D_00C3
        beq     @L_8870
        jmp     func_905C
@L_8870:
        jsr     func_95A8
        jsr     func_9538
        lda     D_002E
        bne     @L_88C6
        ldx     #$00
        ldy     #$01
@L_887E:
        lda     gFlags_AC,x
        asl     a
        bmi     @L_88BE
        lda     #$74
        cmp     D_0067
        bne     @L_88A0
        cmp     D_0063,x
        bne     @L_88A0
        lda     gMissile3HorizontalPosition
        cmp     gPlayer0HorizontalPosition,x
        bcs     @L_889A
        sec
        lda     gPlayer0HorizontalPosition,x
        sbc     gMissile3HorizontalPosition
        bne     @L_889C
@L_889A:
        sbc     gPlayer0HorizontalPosition,x
@L_889C:
        cmp     #$05
        bcc     @L_88C9
@L_88A0:
        tya
        bit     M1PL
        beq     @L_88BE
        bit     M2PL
        beq     @L_88BE
        lda     D_0067
        cmp     D_0063,x
        bcs     @L_88B8
        sec
        lda     D_0063,x
        sbc     D_0067
        bne     @L_88BA
@L_88B8:
        sbc     D_0063,x
@L_88BA:
        cmp     #$05
        bcc     @L_88C9
@L_88BE:
        tya
        asl     a
        tay
        inx
        cpx     #$04
        bne     @L_887E
@L_88C6:
        jmp     @L_899E
@L_88C9:
        lda     gFlags_AC,x
        bmi     @L_88D0
        jmp     @L_898B
@L_88D0:
        lda     #$42
        sta     gFlags_AC,x
        stx     D_00C6
        inc     D_00C7
        sec
        lda     gMissile3HorizontalPosition
        sbc     #$04
        sta     HPOSM3
        clc
        ldy     #$02
@L_88E3:
        adc     #$02
        sta     HPOSM0,y
        dey
        bpl     @L_88E3
        adc     #$02
        sta     HPOSP0,x
        lda     #$DC
        sta     D_000F
        sta     D_0008,x
        lda     D_0067
        cmp     D_0063,x
        beq     @L_8907
        bcc     @L_8902
        lda     #$FE
        bmi     @L_8904
@L_8902:
        lda     #$02
@L_8904:
        clc
        adc     D_0067
@L_8907:
        sta     gPointer_46
        sta     gPointer_40
        sta     gPointer_42
        lda     #$23
        sta     gPointerHi_41
        sta     gPointerHi_47
        jsr     func_920F
        txa
        clc
        adc     gPointerHi_41
        adc     #$01
        sta     gPointerHi_43
        sta     gPointerHi_47
        lda     D_0063,x
        sec
        sbc     #$02
        sta     gPointer_46
        lda     #$00
        ldy     #$14
@L_892B:
        sta     (gPointer_46),y
        dey
        bpl     @L_892B
        lda     D_00C7
        asl     a
        tay
        lda     D_9AD4+$22F,y
        sta     gPointer_44
        iny
        lda     D_9AD4+$22F,y
        sta     gPointerHi_45
        ldy     #$0F
@L_8941:
        lda     (gPointer_44),y
        sta     (gPointer_40),y
        lda     D_9AD4+$172,y
        sta     (gPointer_42),y
        dey
        bpl     @L_8941
        ldy     #$11
        lda     #$00
        sta     (gPointer_40),y
        dey
        sta     (gPointer_40),y
        sta     AUDC2
        inc     D_00C3
        lda     #$84
        sta     D_00C5
        lda     #$02
        sta     D_00C4
        lda     #$14
        sta     PRIOR
        lda     D_00C7
        bne     @L_8970
        lda     #$02
        bne     @L_8986
@L_8970:
        cmp     #$01
        bne     @L_8978
        lda     #$04
        bne     @L_8986
@L_8978:
        cmp     #$02
        bne     @L_8980
        lda     #$08
        bne     @L_8986
@L_8980:
        lda     #$01
        sta     D_0074
        lda     #$06
@L_8986:
        sta     D_0075
        jmp     func_935C
@L_898B:
        lda     D_0088
        ora     #$80
        sta     D_0088
        jsr     func_90F2
        lda     #$01
        sta     D_008C
        sta     D_00CB
        lda     #$60
        sta     D_00CC
@L_899E:
        lda     #$02
        bit     M2PF
        beq     @L_89F4
        ldx     D_0033
        lda     D_0038,x
        cmp     #$0C
        bcc     @L_89AF
        lda     #$0C
@L_89AF:
        tax
        lda     D_9AD4+$294,x
        tax
        ldy     #$00
@L_89B6:
        lda     D_9AD4+$26C,x
        sta     D_0DF1,y
        inx
        iny
        cpy     #$05
        bne     @L_89B6
        lda     #$01
        sta     D_007F
        lda     #$40
        sta     D_0080
        lda     #$00
        sta     D_007D
        sta     D_007B
        sta     D_007C
        lda     #$01
        sta     D_00D5
        lda     #$78
        sta     D_00D6
        ldx     D_0033
        lda     D_0038,x
        cmp     #$0C
        bcc     @L_89E4
        lda     #$0C
@L_89E4:
        asl     a
        tax
        lda     D_9AD4+$3F1,x
        sta     D_0074
        inx
        lda     D_9AD4+$3F1,x
        sta     D_0075
        jsr     func_935C
@L_89F4:
        sta     HITCLR
        lda     D_00CB
        beq     @L_89FC
@L_89FB:
        rts
@L_89FC:
        jsr     func_8F5F
        jsr     func_985B
        jsr     func_8BB9
        lda     D_00C3
        bne     @L_89FB
        jsr     func_90C8
        jsr     func_8BEC
        jsr     func_8C28
        jsr     func_96FC
        jsr     func_917C
        jsr     func_7000
        jsr     func_9921
        lda     D_00DE
        and     #$03
        bne     @L_8A27
        jsr     func_96AB
@L_8A27:
        jsr     func_9A06
        ldx     #$03
@L_8A2C:
        jsr     func_9972
        dex
        bpl     @L_8A2C
        rts
; with D_002B non-zero: counts D_002D down to zero, then copies D_1000-D_13FF (D_002B 1) or D_1400-D_17FF (D_002B 2) into D_0C00-D_0FFF,
; sets D_0033 to 0 or 1 and D_002B to 3; with D_002B zero and D_0022 set, copies D_0C00-D_0FFF out through func_9140 or func_915E, sets D_002D
; to $30 and D_002B to 2 or 1 (probably a switch between two players). When D_0034,x for X = D_0033 is zero, the function writes $AC-$B9 to
; D_0DED-D_0DFA and $44 to D_000F and COLPF3. If D_002B is then zero, it sets D_0021 to 3 before the final jump to func_9502.
; each bne after an immediate load is a branch-always
func_8A33:
        jsr     func_9502
        lda     D_002B
        beq     @L_8AA3
        ldx     D_002D
        beq     @L_8A41
        dec     D_002D
        rts
@L_8A41:
        cmp     #$01
        bne     @L_8A6B
        ldx     #$00
@L_8A47:
        lda     D_1000,x
        sta     D_0C00,x
        lda     D_1100,x
        sta     D_0D00,x
        lda     D_1200,x
        sta     D_0E00,x
        lda     D_1300,x
        sta     D_0F00,x
        inx
        bne     @L_8A47
        jsr     func_8D93
        lda     #$00
        sta     D_0033
        beq     @L_8A9E
@L_8A6B:
        cmp     #$02
        bne     @L_8A95
        ldx     #$00
@L_8A71:
        lda     D_1400,x
        sta     D_0C00,x
        lda     D_1500,x
        sta     D_0D00,x
        lda     D_1600,x
        sta     D_0E00,x
        lda     D_1700,x
        sta     D_0F00,x
        inx
        bne     @L_8A71
        jsr     func_8DAB
        lda     #$01
        sta     D_0033
        bne     @L_8A9E
@L_8A95:
        jsr     func_9502
        lda     #$00
        sta     D_002B
        beq     @L_8AE6
@L_8A9E:
        lda     #$03
@L_8AA0:
        sta     D_002B
        rts
@L_8AA3:
        lda     D_0022
        beq     @L_8AE6
        lda     D_0033
        bne     @L_8AC8
        lda     D_0035
        beq     @L_8AE6
        lda     D_0034
        bne     @L_8ABD
        lda     #$02
        sta     D_002B
        lda     #$30
        sta     D_002D
        bne     @L_8AF5
@L_8ABD:
        jsr     func_9140
        lda     #$30
        sta     D_002D
        lda     #$02
        bne     @L_8AA0
@L_8AC8:
        lda     D_0034
        beq     @L_8AE6
        lda     D_0035
        bne     @L_8ADA
        lda     #$01
        sta     D_002B
        lda     #$30
        sta     D_002D
        bne     @L_8AF5
@L_8ADA:
        jsr     func_915E
        lda     #$30
        sta     D_002D
        lda     #$01
        sta     D_002B
@L_8AE5:
        rts
@L_8AE6:
        ldx     D_0033
        lda     D_0034,x
        beq     @L_8AF5
        jsr     func_8DBB
        jsr     func_8CB1
        jmp     func_8D2C
@L_8AF5:
        lda     #$AC
        ldx     #$00
@L_8AF9:
        sta     D_0DED,x
        clc
        adc     #$01
        inx
        cpx     #$0E
        bne     @L_8AF9
        lda     #$44
        sta     D_000F
        sta     COLPF3
        lda     D_002B
        bne     @L_8AE5
        ldx     #$FF
        stx     D_0026
        inx
        stx     D_002C
        inx
        stx     D_0028
        inx
        inx
        stx     D_0021
        jsr     func_8DAB
        jmp     func_9502
; compares the six bytes at D_2000+X with D_2039-D_203E, first byte first; the first difference decides
; copies the six bytes from D_2000+X into D_2039-D_203E when they are greater, and returns unchanged when they are less or equal
func_8B23:
        ldy     #$00
@L_8B25:
        lda     D_2000,x
        cmp     D_2039,y
        beq     @L_8B31
        bcc     @L_8B44
        bcs     @L_8B38
@L_8B31:
        inx
        iny
        cpy     #$06
        bne     @L_8B25
        rts
@L_8B38:
        lda     D_2000,x
        sta     D_2039,y
        inx
        iny
        cpy     #$06
        bne     @L_8B38
@L_8B44:
        rts
; calls func_8B54 for each of the five bytes D_0063-D_0067 that holds $74, counting X down from 4
func_8B45:
        ldx     #$04
@L_8B47:
        lda     D_0063,x
        cmp     #$74
        bne     @L_8B50
        jsr     func_8B54
@L_8B50:
        dex
        bpl     @L_8B47
        rts
; ANDs the 16 bytes at $74 in page $24+X ($23 for X of 4) with a mask D_00DC: from gPlayer0HorizontalPosition,x of $C0 up, one more low bit cleared
; per step down to $C0; below $39, one more high bit per step up to $38. After eight steps it moves gPlayer0HorizontalPosition,x from $CA up to $2A
; when D_006D,x is 8, or from $2A to $CA when it is 4; a gPlayer0HorizontalPosition,x of $39-$BF returns at once
func_8B54:
        sta     gPointer_4C
        txa
        cmp     #$04
        bne     @L_8B5D
        lda     #$FF
@L_8B5D:
        clc
        adc     #$24
        sta     gPointerHi_4D
        lda     #$FF
        sta     D_00DC
        lda     gPlayer0HorizontalPosition,x
        sta     D_00DD
        cmp     #$C0
        bcc     @L_8B8D
        lda     #$C0
@L_8B70:
        cmp     D_00DD
        beq     @L_8BAD
        dec     D_00DD
        asl     D_00DC
        bcs     @L_8B70
        lda     gPlayer0HorizontalPosition,x
        cmp     #$CA
        bcc     @L_8BAD
        lda     D_006D,x
        cmp     #$08
        bne     @L_8BAD
        lda     #$2A
        sta     gPlayer0HorizontalPosition,x
        jmp     @L_8BAD
@L_8B8D:
        cmp     #$39
        bcs     @L_8BB8
@L_8B91:
        lda     #$38
        cmp     D_00DD
        beq     @L_8BAD
        inc     D_00DD
        lsr     D_00DC
        bcs     @L_8B91
        lda     gPlayer0HorizontalPosition,x
        cmp     #$2A
        bne     @L_8BAD
        lda     D_006D,x
        cmp     #$04
        bne     @L_8BAD
        lda     #$CA
        sta     gPlayer0HorizontalPosition,x
@L_8BAD:
        ldy     #$0F
@L_8BAF:
        lda     (gPointer_4C),y
        and     D_00DC
        sta     (gPointer_4C),y
        dey
        bpl     @L_8BAF
@L_8BB8:
        rts
; steps a sound on POKEY channel 4 while D_00E8 is non-zero, and returns at once when it is zero
; D_00E8 of 1: decrements it and jumps to func_90F2, which clears the POKEY registers
; otherwise: sets AUDF4 to $18, sets AUDC4 from the 11-byte table below indexed by D_00E9 (wrapping to 0 at 11), then adds 1 to D_00E9 and subtracts 1 from D_00E8
func_8BB9:
        lda     D_00E8
        beq     @L_8BDB
        cmp     #$01
        beq     @L_8BDC
        lda     D_00E9
        cmp     #$0B
        bne     @L_8BCB
        lda     #$00
        sta     D_00E9
@L_8BCB:
        tay
        lda     #$18
        sta     AUDF4
        lda     @L_8BE1,y
        sta     AUDC4
        inc     D_00E9
        dec     D_00E8
@L_8BDB:
        rts
@L_8BDC:
        dec     D_00E8
        jmp     func_90F2
@L_8BE1:
        .byte   $AF,$AF,$AF,$AF,$AD,$AA,$A7,$A5
        .byte   $A3,$A2,$A1
; steps a sound on POKEY channel 1 while D_00D5 is non-zero, and returns at once when it is zero
; D_00D5 below 7: raises D_00D6 by 5 up to $B4 (AUDC1 $A5), then increments D_00D5 and holds the pitch (AUDC1 $A3)
; D_00D5 of 7 or more: lowers D_00D6 by 5 to $78, then clears D_00D5 and AUDC1 (also increments D_00D5 at 9)
func_8BEC:
        ldx     D_00D5
        beq     @L_8C27
        lda     D_00D6
        ldy     #$A5
        cpx     #$07
        bcs     @L_8C07
        cmp     #$B4
        beq     @L_8C01
        clc
        adc     #$05
        bne     @L_8C1F
@L_8C01:
        inc     D_00D5
        ldy     #$A3
        bne     @L_8C1F
@L_8C07:
        cpx     #$09
        bne     @L_8C0F
        inc     D_00D5
        bne     @L_8C11
@L_8C0F:
        ldy     #$A3
@L_8C11:
        sec
        cmp     #$78
        bne     @L_8C1D
        lda     #$00
        sta     D_00D5
        tay
        beq     @L_8C1F
@L_8C1D:
        sbc     #$05
@L_8C1F:
        sta     D_00D6
        sta     AUDF1
        sty     AUDC1
@L_8C27:
        rts
; toggles D_008D between 0 and 1 on each frame where the low four bits of D_00DE are zero; D_00DE is incremented once per frame by the main loop
func_8C28:
        lda     D_00DE
        and     #$0F
        bne     @L_8C3A
        lda     D_008D
        beq     @L_8C38
        lda     #$00
        sta     D_008D
        beq     @L_8C3A
@L_8C38:
        inc     D_008D
@L_8C3A:
        rts
; steps a sequence by D_002F, one stage per call: 0 silences POKEY and waits $40 calls; 1 clears HPOSP0-HPOSP3, sets D_000C to $0C and waits $10;
; 2 alternates D_000C between $0C and $86 every $10 calls, seven times; 3 calls func_7200; 4 bumps D_0034 and D_0038 at D_0033,
; redraws through func_8E18, func_8CB1 and func_8D2C, clears D_002E and D_002F and sets D_002C to 2 and D_002D to $40
func_8C3B:
        lda     D_002F
        bne     @L_8C49
        jsr     func_90F2
        lda     #$40
@L_8C44:
        sta     D_0030
@L_8C46:
        inc     D_002F
        rts
@L_8C49:
        cmp     #$01
        bne     @L_8C6A
        lda     D_0030
        bne     @L_8C67
        lda     #$00
        ldx     #$03
@L_8C55:
        sta     HPOSP0,x
        dex
        bpl     @L_8C55
        lda     #$0C
        sta     D_000C
        lda     #$07
        sta     D_0031
        lda     #$10
        bne     @L_8C44
@L_8C67:
        dec     D_0030
        rts
@L_8C6A:
        cmp     #$02
        bne     @L_8C89
        lda     D_0030
        bne     @L_8C67
        dec     D_0031
        beq     @L_8C46
        lda     D_0031
        clc
        lsr     a
        bcc     @L_8C80
        lda     #$0C
        bne     @L_8C82
@L_8C80:
        lda     #$86
@L_8C82:
        sta     D_000C
        lda     #$10
        sta     D_0030
        rts
@L_8C89:
        cmp     #$03
        bne     @L_8C93
        jsr     func_7200
        inc     D_002F
        rts
@L_8C93:
        jsr     func_8E18
        ldx     D_0033
        inc     D_0034,x
        inc     D_0038,x
        jsr     func_8CB1
        jsr     func_8D2C
        lda     #$00
        sta     D_002E
        sta     D_002F
        lda     #$02
        sta     D_002C
        lda     #$40
        sta     D_002D
        rts
; stores $A2-$AB in D_0DEF-D_0DF8; reads D_0038 at D_0033 and sets D_007E, the colour func_854F stores in COLPF1, to $DA for 6-9, else $44
; below 6: writes value+1 pairs (a byte from D_9AD4+$24D, then that byte plus 1) from $0F92 leftwards, two bytes lower each step
; 6 or more: clamps the value to $12, then writes seven such pairs from D_9AD4+$265 less (value - 6) into D_0F86-D_0F93
func_8CB1:
        lda     #$A2
        ldx     #$00
@L_8CB5:
        sta     D_0DEF,x
        clc
        adc     #$01
        inx
        cpx     #$0A
        bne     @L_8CB5
        ldx     D_0033
        lda     D_0038,x
        cmp     #$06
        bcc     @L_8CD0
        cmp     #$0A
        bcs     @L_8CD0
        ldy     #$DA
        bne     @L_8CD2
@L_8CD0:
        ldy     #$44
@L_8CD2:
        sty     D_007E
        ldy     #$00
        cmp     #$06
        bcs     @L_8CFF
        sta     D_0032
        lda     #<(D_0F00+$92)
        sta     gPointer_46
        lda     #>(D_0F00+$92)
        sta     gPointerHi_47
        ldx     #$00
@L_8CE6:
        lda     D_9AD4+$24D,x
        sta     (gPointer_46),y
        inc     gPointer_46
        clc
        adc     #$01
        sta     (gPointer_46),y
        cpx     D_0032
        beq     @L_8D2B
        inx
        dec     gPointer_46
        dec     gPointer_46
        dec     gPointer_46
        bne     @L_8CE6
@L_8CFF:
        cmp     #$12
        bcc     @L_8D05
        lda     #$12
@L_8D05:
        sec
        sbc     #$06
        sta     D_0032
        sec
        lda     #<(D_9AD4+$265)
        sbc     D_0032
        sta     gPointer_44
        lda     #>(D_9AD4+$265)
        sbc     #$00
        sta     gPointerHi_45
        ldx     #$00
@L_8D19:
        lda     (gPointer_44),y
        sta     D_0F86,x
        clc
        adc     #$01
        sta     D_0F87,x
        inx
        inx
        iny
        cpy     #$07
        bne     @L_8D19
@L_8D2B:
        rts
; calls func_917C and func_96FC, then decrements the byte at D_0034 indexed by D_0033
func_8D2C:
        jsr     func_917C
        jsr     func_96FC
        ldx     D_0033
        dec     D_0034,x
; stores $9B in D_0F74, D_0F76 and D_0F78 as the byte at D_0034 indexed by D_0033 says: all three for 3, D_0F74 and D_0F76 for 2, D_0F74 for 1
; the others are cleared through func_8D66 and func_8D63, and a value above 3 or of 0 clears all three by falling through to func_8D63
func_8D36:
        ldx     D_0033
        lda     D_0034,x
        ldx     #$00
        ldy     #$9B
        cmp     #$03
        bne     @L_8D4C
        sty     D_0F78
@L_8D45:
        sty     D_0F76
@L_8D48:
        sty     D_0F74
        rts
@L_8D4C:
        cmp     #$02
        bne     @L_8D56
        jsr     func_8D66
        jmp     @L_8D45
@L_8D56:
        cmp     #$01
        bne     @L_8D60
        jsr     func_8D63
        jmp     @L_8D48
@L_8D60:
        stx     D_0F74
; stores X in D_0F76 and falls through to func_8D66
func_8D63:
        stx     D_0F76
; stores X in D_0F78
func_8D66:
        stx     D_0F78
        rts
; clears the 14 bytes D_0DED-D_0DFA, counting X down from $0D, and returns
func_8D6A:
        ldx     #$0D
        lda     #$00
@L_8D6E:
        sta     D_0DED,x
        dex
        bpl     @L_8D6E
        rts
; toggles D_00D8 between 0 and 1 on each frame where the low four bits of D_00DE are zero
; then, when D_0033 is non-zero, jumps to func_8D93 if D_00D8 is non-zero, else to func_8D99 with A, X and Y zero;
; when D_0033 is zero, jumps to func_8DA3. The final beq always branches, since A is zero
func_8D75:
        lda     D_00DE
        and     #$0F
        bne     func_8DBA
        lda     D_00D8
        bne     @L_8D83
        inc     D_00D8
        bne     @L_8D87
@L_8D83:
        lda     #$00
        sta     D_00D8
@L_8D87:
        lda     D_0033
        beq     func_8DA3
        lda     D_00D8
        bne     func_8D93
        tax
        tay
        beq     func_8D99
; loads A, X and Y with $12, $35 and $30 and falls through to the shared return at func_8D99
func_8D93:
        lda     #$12
        ldx     #$35
        ldy     #$30
; stores A, X and Y in D_2021, D_2022 and D_2023 and returns
func_8D99:
        sta     D_2021
        stx     D_2022
        sty     D_2023
        rts
; stores $11, $35 and $30 in D_2004-D_2006 when D_00D8 is non-zero (through func_8DAB); when it is zero, copies that zero into X and Y
; and stores three zeros there through func_8DB1. The final beq always branches, since A is zero
func_8DA3:
        lda     D_00D8
        bne     func_8DAB
        tax
        tay
        beq     func_8DB1
; loads A, X and Y with $11, $35 and $30, then falls through to func_8DB1
func_8DAB:
        lda     #$11
        ldx     #$35
        ldy     #$30
; stores A, X and Y in D_2004, D_2005 and D_2006 ($11, $35 and $30 from func_8DAB, or zeros from func_8DA3) and falls through to func_8DBA
func_8DB1:
        sta     D_2004
        stx     D_2005
        sty     D_2006
; shared return target
func_8DBA:
        rts
; clears pages D_2300-D_2700 through func_90FD, then clears gPointer_5E-D_00FF with the zero func_90FD leaves in A
; calls func_9117 and func_98CD, copies seven bytes from D_9AD4 (one every fourth byte, from offset D_00E6) into D_0057-D_005D,
; sets gFlags_AC to 2, copies 20 bytes from D_9AD4+$DE into gPointer_5E-D_0071, calls func_8E44 with Y zero and clears the collision latches
func_8DBB:
        jsr     func_90FD
        ldx     #$5E
@L_8DC0:
        sta     D_0000,x
        inx
        bne     @L_8DC0
        jsr     func_9117
        jsr     func_98CD
        ldy     D_00E6
        lda     D_9AD4,y
        sta     D_0057
        lda     D_9AD4+4,y
        sta     D_0058
        lda     D_9AD4+8,y
        sta     D_0059
        lda     D_9AD4+$C,y
        sta     D_005A
        lda     D_9AD4+$10,y
        sta     D_005B
        lda     D_9AD4+$14,y
        sta     D_005C
        lda     D_9AD4+$18,y
        sta     D_005D
        lda     #$02
        sta     gFlags_AC
        ldx     #$13
@L_8DF6:
        lda     D_9AD4+$DE,x
        sta     gPointer_5E,x
        dex
        bpl     @L_8DF6
        ldy     #$00
        jsr     func_8E44
        sta     HITCLR
        rts
; sets D_0034 and D_0035 to 3, copies D_0023 into D_0038 and D_0039, then calls func_8E34 with X set to 1
func_8E07:
        lda     #$03
        sta     D_0034
        sta     D_0035
        lda     D_0023
        sta     D_0038
        sta     D_0039
        ldx     #$01
        jsr     func_8E34
; calls func_9122 and func_8D36, then loads Y from D_0038 indexed by D_0033 and calls func_8E44 with Y, or with Y plus one when D_0038 is non-zero or bit 7 of D_00DE is clear
; a D_0038 value of $FF skips func_8E44; reloads X from D_0033 and falls through to func_8E34
func_8E18:
        jsr     func_9122
        jsr     func_8D36
        ldx     D_0033
        lda     D_0038,x
        tay
        bne     @L_8E2F
        lda     D_00DE
        bpl     @L_8E2F
@L_8E29:
        jsr     func_8E44
        jmp     @L_8E32
@L_8E2F:
        iny
        bne     @L_8E29
@L_8E32:
        ldx     D_0033
; sets D_003A,x to $0F, clears D_0048,x, D_003C,x and D_003E,x, then clears the POKEY registers through func_90F2
func_8E34:
        lda     #$0F
        sta     D_003A,x
        lda     #$00
        sta     D_0048,x
        sta     D_003C,x
        sta     D_003E,x
        jsr     func_90F2
        rts
; clamps Y to 3, then copies the three bytes at D_9AD4+$14D+Y into D_00AB, D_00AA and D_00A9, first byte to D_00AB
func_8E44:
        cpy     #$03
        bcc     @L_8E4A
        ldy     #$03
@L_8E4A:
        ldx     #$02
@L_8E4C:
        lda     D_9AD4+$14D,y
        sta     D_00A9,x
        iny
        dex
        bpl     @L_8E4C
        rts
; plays a tone sweep on POKEY channel 1 (AUDC1 $A8, a pure tone at volume 8) by the state in D_00CB: 1 calls func_8C28 until D_00CC counts to zero;
; 2 clears HPOSP0-HPOSP3 and the POKEY registers, sets D_00CD and D_00CE to $35 and increments D_00C8; 3 raises AUDF1's divider D_00CE by 8 four times,
; 4 lowers it back, then raises D_00CD by 4 and returns to 3 until D_00CD is $6D; 5 lowers D_00CD by 8 to $25; 6 counts D_00CF down from $80, then increments D_002C
func_8E56:
        lda     D_00CB
        cmp     #$01
        bne     @L_8E6A
        lda     D_00CC
        beq     @L_8E66
        jsr     func_8C28
        dec     D_00CC
        rts
@L_8E66:
        inc     D_00CB
        lda     D_00CB
@L_8E6A:
        cmp     #$02
        bne     @L_8E91
        ldx     #$03
        lda     #$00
@L_8E72:
        sta     HPOSP0,x
        dex
        bpl     @L_8E72
        lda     #$35
        sta     gChannel1AudioFrequency_CE
        sta     gChannel1AudioFrequency_CD
        jsr     func_90F2
        sta     D_00CF
        sta     D_00C9
        inc     D_00C8
        lda     #$07
        sta     D_00CA
        lda     #$03
        sta     D_00CB
        bne     @L_8EA1
@L_8E91:
        cmp     #$03
        beq     @L_8EA1
        cmp     #$04
        beq     @L_8EBA
        cmp     #$05
        beq     @L_8EDF
        cmp     #$06
        beq     @L_8EFC
@L_8EA1:
        lda     #$A8
        sta     AUDC1
        lda     gChannel1AudioFrequency_CE
        sta     AUDF1
        clc
        adc     #$08
        sta     gChannel1AudioFrequency_CE
        inc     D_00CF
        lda     D_00CF
        cmp     #$04
        bne     @L_8EFB
        beq     @L_8EDC
@L_8EBA:
        lda     #$A8
        sta     AUDC1
        lda     gChannel1AudioFrequency_CE
        sta     AUDF1
        sec
        sbc     #$08
        sta     gChannel1AudioFrequency_CE
        dec     D_00CF
        bne     @L_8EFB
        lda     gChannel1AudioFrequency_CD
        cmp     #$6D
        beq     @L_8EF9
        clc
        adc     #$04
        sta     gChannel1AudioFrequency_CD
        sta     gChannel1AudioFrequency_CE
        lda     #$03
@L_8EDC:
        sta     D_00CB
        rts
@L_8EDF:
        lda     #$A8
        sta     AUDC1
        lda     gChannel1AudioFrequency_CD
        sta     AUDF1
        sec
        sbc     #$08
        sta     gChannel1AudioFrequency_CD
        cmp     #$25
        bne     @L_8EFB
        jsr     func_90F2
        lda     #$80
        sta     D_00CF
@L_8EF9:
        inc     D_00CB
@L_8EFB:
        rts
@L_8EFC:
        lda     D_00CF
        bne     @L_8F03
        inc     D_002C
        rts
@L_8F03:
        dec     D_00CF
        rts
; while D_00C8 is set, steps a 16-byte shape at page $23 offset D_0067 every eight calls (D_00CA counts down): step 0 copies it from D_9AD4+$B4,
; steps 1-14 store one byte from tables at D_9AD4+$C6 and D_9AD4+$3E3, step 15 copies D_9AD4+$166; after step 15 it clears the 16 bytes
; and D_00C8, then falls through to the rts at func_8F5E
func_8F06:
        lda     D_00C8
        beq     func_8F5E
        lda     D_0067
        sta     gPointer_46
        lda     #$23
        sta     gPointerHi_47
        lda     D_00CA
        beq     @L_8F1A
        dec     D_00CA
        bpl     @L_8F26
@L_8F1A:
        lda     D_00C9
        cmp     #$0F
        beq     @L_8F53
        inc     D_00C9
        lda     #$07
        sta     D_00CA
@L_8F26:
        lda     D_00C9
        beq     @L_8F3B
        cmp     #$0F
        beq     @L_8F48
        tax
        dex
        lda     D_9AD4+$3E3,x
        tay
        dey
        lda     D_9AD4+$C6,x
        sta     (gPointer_46),y
        rts
@L_8F3B:
        ldy     #$0F
@L_8F3D:
        lda     D_9AD4+$B4,y
        sta     (gPointer_46),y
        dey
        bpl     @L_8F3D
        jmp     func_9218
@L_8F48:
        ldy     #$0F
@L_8F4A:
        lda     D_9AD4+$166,y
        sta     (gPointer_46),y
        dey
        bpl     @L_8F4A
        rts
@L_8F53:
        ldy     #$0F
        lda     #$00
@L_8F57:
        sta     (gPointer_46),y
        dey
        bpl     @L_8F57
        sta     D_00C8
; shared return target
func_8F5E:
        rts
; with D_00DA zero, returns when D_00D0 is set and otherwise jumps to func_94B0; with D_00DA set, calls func_8FEA when D_00D0 is zero, counts D_00DB down every $3C calls of D_00DF,
; or, when D_00DA reaches the D_9AD4+$3D0 entry for D_0038,x (clamped to $12), restores D_0008,x from D_9AD4+$13D, rewrites gFlags_AC,x and clears D_00DA, D_00D9 and D_00C2;
; otherwise steps D_00DA every $18 calls, then stores $84 (D_00DA odd) or $0C (even) in D_0008,x for each gFlags_AC,x with bit 7 set; the bne after ldy #$84 always branches
func_8F5F:
        lda     D_00DA
        beq     @L_8F7B
        lda     D_00D0
        bne     @L_8F6A
        jsr     func_8FEA
@L_8F6A:
        lda     D_00DB
        beq     @L_8F82
        dec     D_00DF
        bne     @L_8F78
        lda     #$3C
        sta     D_00DF
        dec     D_00DB
@L_8F78:
        jmp     @L_8FD2
@L_8F7B:
        lda     D_00D0
        bne     func_8F5E
        jmp     func_94B0
@L_8F82:
        ldx     D_0033
        lda     D_0038,x
        cmp     #$13
        bcc     @L_8F8C
        lda     #$12
@L_8F8C:
        tax
        lda     D_9AD4+$3D0,x
        cmp     D_00DA
        bne     @L_8FC6
        ldx     #$03
@L_8F96:
        lda     gFlags_AC,x
        bpl     @L_8F9F
        lda     D_9AD4+$13D,x
        sta     D_0008,x
@L_8F9F:
        dex
        bpl     @L_8F96
        ldx     #$03
@L_8FA4:
        lda     gFlags_AC,x
        bpl     @L_8FBA
        cmp     #$80
        beq     @L_8FB2
        and     #$BB
        beq     @L_8FBA
        bne     @L_8FB6
@L_8FB2:
        lda     #$00
        beq     @L_8FB8
@L_8FB6:
        lda     #$02
@L_8FB8:
        sta     gFlags_AC,x
@L_8FBA:
        dex
        bpl     @L_8FA4
        lda     #$00
        sta     D_00DA
        sta     D_00D9
        sta     D_00C2
        rts
@L_8FC6:
        lda     D_00D9
        bne     @L_8FD0
        inc     D_00DA
        lda     #$18
        sta     D_00D9
@L_8FD0:
        dec     D_00D9
@L_8FD2:
        lda     D_00DA
        lsr     a
        bcc     @L_8FDB
        ldy     #$84
        bne     @L_8FDD
@L_8FDB:
        ldy     #$0C
@L_8FDD:
        ldx     #$03
@L_8FDF:
        lda     gFlags_AC,x
        bpl     @L_8FE6
        tya
        sta     D_0008,x
@L_8FE6:
        dex
        bpl     @L_8FDF
        rts
; sweeps POKEY channel 2's divider D_00BF between $40 and $90 in steps of $10, first setting it to $90 when D_00C2 is zero
; D_00C0 is 1 while D_00BF rises and 2 while it falls; at each $90 the volume D_00C1 steps down, from 3 back to 4
; stores D_00BF in AUDF2 and falls through to func_903B with A = D_00C1 or $A0 (pure tone); each bne after a load or add always branches
func_8FEA:
        lda     D_00C2
        bne     @L_8FFC
        lda     #$05
        sta     D_00C1
        lda     #$02
        sta     D_00C0
        inc     D_00C2
        lda     #$90
        sta     D_00BF
@L_8FFC:
        lda     D_00C0
        cmp     #$01
        bne     @L_9021
        lda     D_00BF
        cmp     #$90
        bne     @L_901A
        lda     D_00C1
        cmp     #$03
        bne     @L_9012
        lda     #$05
        sta     D_00C1
@L_9012:
        dec     D_00C1
        lda     #$02
        sta     D_00C0
        bne     @L_902D
@L_901A:
        clc
        lda     D_00BF
        adc     #$10
        bne     @L_9032
@L_9021:
        lda     D_00BF
        cmp     #$40
        bne     @L_902D
        lda     #$01
        sta     D_00C0
        bne     @L_901A
@L_902D:
        sec
        lda     D_00BF
        sbc     #$10
@L_9032:
        sta     D_00BF
        sta     AUDF2
        lda     D_00C1
        ora     #$A0
; writes the accumulator to AUDC2, the control register of POKEY channel 2 (distortion and volume), and returns
func_903B:
        sta     AUDC2
        rts
; steps the counter gChannel2AudioFrequency through $0D to $17, restarting at $0D after $17 (a zero starts it at $0D too)
; stores it in AUDF2, then sets AUDC2 to $A4 (pure tone, volume 4) through func_903B, which returns
; the bne is a branch-always because A is $A4
func_903F:
        lda     gChannel2AudioFrequency
        bne     @L_9049
        lda     #$0C
        sta     gChannel2AudioFrequency
        bne     @L_9051
@L_9049:
        cmp     #$17
        bne     @L_9051
        lda     #$0C
        sta     gChannel2AudioFrequency
@L_9051:
        inc     gChannel2AudioFrequency
        lda     gChannel2AudioFrequency
        sta     AUDF2
        lda     #$A4
        bne     func_903B
; lowers D_00C5 by 4 into AUDF1 and AUDF4 (AUDCTL $84, AUDC4 $A4), or every second call by 3 into AUDF1, AUDF3 and AUDF4 (AUDC3 and AUDC4 $A8),
; then stores A in AUDC1 through func_90EE (the bne always branches); when D_00C5 reaches $10 it clears POKEY, AUDCTL, D_00C3 and D_0085, sets D_00C6 to $FF,
; clears 16 bytes through gPointer_42, sets D_000F to $2A and PRIOR to $11, and turns the first of D_0008-D_000B that holds $DC into $0C, clearing the collision latches
func_905C:
        dec     D_00C4
        beq     @L_907A
        sec
        lda     D_00C5
        sbc     #$04
        sta     D_00C5
        cmp     #$10
        beq     @L_9098
        sta     AUDF1
        sta     AUDF4
        lda     #$84
        sta     AUDCTL
        lda     #$A4
        bne     @L_9093
@L_907A:
        lda     #$02
        sta     D_00C4
        sec
        lda     D_00C5
        sbc     #$03
        sta     D_00C5
        sta     AUDF1
        sta     AUDF3
        sta     AUDF4
        lda     #$A8
        sta     AUDC3
@L_9093:
        sta     AUDC4
        bne     func_90EE
@L_9098:
        jsr     func_90F2
        sta     AUDCTL
        sta     D_00C3
        sta     D_0085
        sty     D_00C6
        ldy     #$0F
@L_90A6:
        sta     (gPointer_42),y
        dey
        bpl     @L_90A6
        lda     #$2A
        sta     D_000F
        lda     #$11
        sta     PRIOR
        ldx     #$03
@L_90B6:
        lda     D_0008,x
        cmp     #$DC
        beq     @L_90C0
        dex
        bpl     @L_90B6
        rts
@L_90C0:
        lda     #$0C
        sta     D_0008,x
        sta     HITCLR
        rts
; steps a sound on POKEY channel 1 while D_00D2 is non-zero; returns at once when it is zero
; at step index D_00D3 of 6, clears D_00D2 and D_00D3 and jumps to func_90EE with A = 0 to silence AUDC1
; otherwise loads AUDF1 from D_9AD4+$237 (or D_9AD4+$23E when D_00D4 is non-zero), increments D_00D3 and falls through to func_90EE with A = $A4
func_90C8:
        lda     D_00D2
        beq     func_90F1
        ldx     D_00D3
        cpx     #$06
        bne     @L_90DA
        lda     #$00
        sta     D_00D2
        sta     D_00D3
        beq     func_90EE
@L_90DA:
        lda     D_00D4
        bne     @L_90E4
        lda     D_9AD4+$237,x
        jmp     @L_90E7
@L_90E4:
        lda     D_9AD4+$23E,x
@L_90E7:
        inc     D_00D3
        sta     AUDF1
        lda     #$A4
; stores A in AUDC1, POKEY channel 1's control register, and falls through to the rts at func_90F1
func_90EE:
        sta     AUDC1
; shared return target
func_90F1:
        rts
; clears the eight POKEY audio registers AUDF1 through AUDC4 and returns
func_90F2:
        ldy     #$07
        lda     #$00
@L_90F6:
        sta     AUDF1,y
        dey
        bpl     @L_90F6
        rts
; clears the five pages D_2300, D_2400, D_2500, D_2600 and D_2700 by calling func_9104 with A and X zero
func_90FD:
        ldx     #$00
        txa
        jsr     func_9104
        rts
; stores A into D_2300, D_2400, D_2500, D_2600 and D_2700 at offset X, then steps X up until it wraps to zero
func_9104:
        sta     D_2300,x
        sta     D_2400,x
        sta     D_2500,x
        sta     D_2600,x
        sta     D_2700,x
        inx
        bne     func_9104
        rts
; copies the eight bytes at D_9AD4+$13D into D_0008-D_000F
func_9117:
        ldx     #$07
@L_9119:
        lda     D_9AD4+$13D,x
        sta     D_0008,x
        dex
        bpl     @L_9119
        rts
; copies the four pages D_0800-D_0BFF to D_0C00-D_0FFF, 256 bytes of each page per pass, and returns
func_9122:
        ldx     #$00
@L_9124:
        lda     D_0800,x
        sta     D_0C00,x
        lda     D_0900,x
        sta     D_0D00,x
        lda     D_0A00,x
        sta     D_0E00,x
        lda     D_0B00,x
        sta     D_0F00,x
        inx
        bne     @L_9124
        rts
; copies the four pages D_0C00-D_0FFF to D_1000-D_13FF, one byte of each page per pass, X counting up through 256 bytes
func_9140:
        ldx     #$00
@L_9142:
        lda     D_0C00,x
        sta     D_1000,x
        lda     D_0D00,x
        sta     D_1100,x
        lda     D_0E00,x
        sta     D_1200,x
        lda     D_0F00,x
        sta     D_1300,x
        inx
        bne     @L_9142
        rts
; copies the four pages D_0C00-D_0FFF to D_1400-D_17FF, one byte from each page per pass, counting X up through 256 values
func_915E:
        ldx     #$00
@L_9160:
        lda     D_0C00,x
        sta     D_1400,x
        lda     D_0D00,x
        sta     D_1500,x
        lda     D_0E00,x
        sta     D_1600,x
        lda     D_0F00,x
        sta     D_1700,x
        inx
        bne     @L_9160
        rts
; picks a pointer from the table at D_9AD4+$D4 by D_0071 (1, 2, 4, 8 give entries 3, 4, 2, 1; other values entry 0 with offset 0)
; adds an offset ($0A when D_00E3 is zero, else a byte of D_9AD4+$C4 that D_0089 cycles through), copies 10 bytes from there into D_0403-D_040C,
; sets HPOSM3-HPOSM0 two apart from gMissile3HorizontalPosition, copies D_0400-D_040F to page $23 at D_0067, and falls through to func_920F
func_917C:
        lda     D_0071
        cmp     #$01
        bne     @L_9186
        ldy     #$06
        bne     @L_919C
@L_9186:
        cmp     #$02
        bne     @L_918E
        ldy     #$08
        bne     @L_919C
@L_918E:
        cmp     #$04
        bne     @L_9196
        ldy     #$04
        bne     @L_919C
@L_9196:
        cmp     #$08
        bne     @L_91A4
        ldy     #$02
@L_919C:
        ldx     D_00E3
        bne     @L_91A9
        lda     #$0A
        bne     @L_91BF
@L_91A4:
        ldy     #$00
        tya
        beq     @L_91BF
@L_91A9:
        ldx     D_0089
        bne     @L_91B1
        inc     D_0089
        bne     @L_91A4
@L_91B1:
        dex
        lda     D_9AD4+$C4,x
        cpx     #$02
        bne     @L_91BD
        ldx     #$FF
        stx     D_0089
@L_91BD:
        inc     D_0089
@L_91BF:
        tax
        lda     D_9AD4+$D4,y
        sta     gPointer_44
        iny
        lda     D_9AD4+$D4,y
        sta     gPointerHi_45
        txa
        clc
        adc     gPointer_44
        sta     gPointer_44
        lda     #$00
        adc     gPointerHi_45
        sta     gPointerHi_45
        ldy     #$09
@L_91D9:
        lda     (gPointer_44),y
        sta     D_0403,y
        dey
        bpl     @L_91D9
        lda     #<D_0400
        sta     gPointer_44
        lda     #>D_0400
        sta     gPointerHi_45
        lda     #>D_2300
        sta     gPointerHi_47
        clc
        lda     gMissile3HorizontalPosition
        sta     HPOSM3
        adc     #$02
        sta     HPOSM2
        adc     #$02
        sta     HPOSM1
        adc     #$02
        sta     HPOSM0
        lda     D_0067
        sta     gPointer_46
        ldy     #$0F
@L_9208:
        lda     (gPointer_44),y
        sta     (gPointer_46),y
        dey
        bpl     @L_9208
; stores zero at offsets $11 and $10 of the block that gPointer_46 points to, then falls through to func_9218
func_920F:
        lda     #$00
        ldy     #$11
        sta     (gPointer_46),y
        dey
        sta     (gPointer_46),y
; stores zero at the two bytes below the pointer at gPointer_46/gPointerHi_47, decrementing the pointer before each store
func_9218:
        ldy     #$00
        tya
        dec     gPointer_46
        sta     (gPointer_46),y
        dec     gPointer_46
        sta     (gPointer_46),y
        rts
; when the low two bits of gMissile3HorizontalPosition are 2 and the low three bits of D_0067 are 4, reads a row pointer from D_9290 (low bytes)
; and D_9290+$19 (high bytes) at D_0067/8 - 4, and the byte in that row at gMissile3HorizontalPosition/4 - $0B; otherwise returns through func_928F
; a byte of 1 is cleared, D_0076 set to 1 and func_935C called; then D_00D2 = 1 and D_00D3 = 0 start the channel 1 sound that func_90C8 steps,
; D_0087 is set to 1 and D_00D4 toggles between 0 and 1 (the bne after lda #$01 always branches); it falls through to func_9277
; any other byte jumps to func_92C2
func_9224:
        lda     gMissile3HorizontalPosition
        and     #$03
        cmp     #$02
        bne     func_928F
        lda     D_0067
        and     #$07
        cmp     #$04
        bne     func_928F
        lda     D_0067
        lsr     a
        lsr     a
        lsr     a
        sec
        sbc     #$04
        tay
        lda     D_9290,y
        sta     gPointer_5E
        lda     D_9290+$19,y
        sta     gPointerHi_5F
        lda     gMissile3HorizontalPosition
        lsr     a
        lsr     a
        sec
        sbc     #$0B
        tay
        lda     (gPointer_5E),y
        cmp     #$01
        beq     @L_9258
        jmp     func_92C2
@L_9258:
        sta     D_0076
        lda     #$00
        sta     (gPointer_5E),y
        jsr     func_935C
        lda     #$01
        sta     D_00D2
        sta     D_0087
        lda     #$00
        sta     D_00D3
        lda     D_00D4
        bne     @L_9273
        lda     #$01
        bne     @L_9275
@L_9273:
        lda     #$00
@L_9275:
        sta     D_00D4
; adds one to the 16-bit counter at D_003C+X and D_003E+X (X from D_0033), carrying into the high byte
; then sets D_002E to 1 when the high byte is non-zero and the low byte is 4 (260 if the high byte is 1); falls through to the rts at func_928F
func_9277:
        ldx     D_0033
        inc     D_003C,x
        bne     @L_927F
        inc     D_003E,x
@L_927F:
        ldx     D_0033
        lda     D_003E,x
        beq     func_928F
        lda     D_003C,x
        cmp     #$04
        bne     func_928F
        lda     #$01
        sta     D_002E
; shared return target
func_928F:
        rts
