; moves Pac-Man by the stick of the player in D_0033; D_008A is the direction asked for (1 up, 2 down, 4 left, 8 right). On a diagonal the
; axis pushed further by about 5 wins (up-right and down-left mirror one reading around 100); nearer than that the two alternate by D_00EE.
; Each step func_99D6 grants may reverse anywhere, turns only where func_93CF has the direction open, and ends with the dot test
func_7000:
        lda     D_0033
        asl     a
        tax
        lda     D_0011,x
        cmp     #$A0
        bcc     @L_701B
        lda     #$FF
        sta     D_00EC
        lda     #$00
        sta     D_00ED
        lda     #$C0
        ora     D_00EF
        sta     D_00EF
        jmp     @L_7036
@L_701B:
        cmp     #$40
        bcs     @L_7030
        lda     #$FF
        sta     D_00ED
        lda     #$00
        sta     D_00EC
        lda     #$30
        ora     D_00EF
        sta     D_00EF
        jmp     @L_7036
@L_7030:
        lda     #$00
        sta     D_00EC
        sta     D_00ED
@L_7036:
        lda     D_0012,x
        cmp     #$A0
        bcc     @L_704D
        lda     #$FF
        sta     D_00EB
        lda     #$00
        sta     D_00EA
        lda     #$C0
        ora     D_00EF
        sta     D_00EF
        jmp     @L_7068
@L_704D:
        cmp     #$40
        bcs     @L_7062
        lda     #$FF
        sta     D_00EA
        lda     #$00
        sta     D_00EB
        lda     #$30
        ora     D_00EF
        sta     D_00EF
        jmp     @L_7068
@L_7062:
        lda     #$00
        sta     D_00EA
        sta     D_00EB
@L_7068:
        lda     D_00EA
        bpl     @L_70BE
        lda     D_00ED
        bpl     @L_7098
        lda     D_0012,x
        cmp     D_0011,x
        bcc     @L_707F
        sec
        sbc     #$05
        cmp     D_0011,x
        bcs     @L_708E
        bcc     @L_7088
@L_707F:
        lda     D_0011,x
        sec
        sbc     #$05
        cmp     D_0012,x
        bcs     @L_7093
@L_7088:
        lda     D_00EE
        cmp     #$01
        bne     @L_7093
@L_708E:
        lda     #$04
        jmp     @L_712E
@L_7093:
        lda     #$01
        jmp     @L_712E
@L_7098:
        lda     D_00EC
        bpl     @L_7108
        sec
        lda     #$C8
        sbc     D_0012,x
        cmp     D_0011,x
        bcc     @L_70AD
        sbc     #$05
        cmp     D_0011,x
        bcs     @L_7093
        bcc     @L_70B3
@L_70AD:
        adc     #$05
        cmp     D_0011,x
        bcc     @L_70B9
@L_70B3:
        lda     D_00EE
        cmp     #$01
        bne     @L_7093
@L_70B9:
        lda     #$08
        jmp     @L_712E
@L_70BE:
        lda     D_00EB
        bpl     @L_7116
        lda     D_00ED
        bpl     @L_70E8
        lda     #$C8
        sec
        sbc     D_0011,x
        cmp     D_0012,x
        bcc     @L_70D7
        sbc     #$05
        cmp     D_0012,x
        bcs     @L_708E
        bcc     @L_70DD
@L_70D7:
        adc     #$05
        cmp     D_0012,x
        bcc     @L_70E3
@L_70DD:
        lda     D_00EE
        cmp     #$02
        beq     @L_708E
@L_70E3:
        lda     #$02
        jmp     @L_712E
@L_70E8:
        lda     D_00EC
        bpl     @L_710F
        lda     D_0012,x
        cmp     D_0011,x
        bcc     @L_70FA
        sbc     #$05
        cmp     D_0011,x
        bcs     @L_70E3
        bcc     @L_7100
@L_70FA:
        adc     #$05
        cmp     D_0011,x
        bcc     @L_70B9
@L_7100:
        lda     D_00EE
        cmp     #$02
        beq     @L_70B9
        bne     @L_70E3
@L_7108:
        lda     #$01
        sta     D_00EE
        jmp     @L_712E
@L_710F:
        lda     #$02
        sta     D_00EE
        jmp     @L_712E
@L_7116:
        lda     D_00EC
        bpl     @L_7121
        lda     #$08
        sta     D_00EE
        jmp     @L_712E
@L_7121:
        lda     D_00ED
        bpl     @L_712C
        lda     #$04
        sta     D_00EE
        jmp     @L_712E
@L_712C:
        lda     #$00
@L_712E:
        sta     D_008A
        sta     D_00EE
        lda     D_0088
        bmi     @L_719D
        lda     #$01
        sta     D_00E3
        lda     D_0087
        beq     @L_7143
        dec     D_0087
        jmp     @L_719D
@L_7143:
        ldy     #$05
        lda     D_00DB
        beq     @L_714A
        iny
@L_714A:
        ldx     #$04
        jsr     func_99D6
        bmi     @L_719D
        sty     D_00E5
@L_7153:
        ldx     #$04
        jsr     func_93CF
        bne     @L_716D
        lda     D_008A
        ora     D_0071
        cmp     #$0C
        beq     @L_7166
        cmp     #$03
        bne     @L_7193
@L_7166:
        lda     D_008A
        sta     D_0071
        jmp     @L_7193
@L_716D:
        lda     D_008A
        beq     @L_718D
        cmp     D_0071
        beq     @L_718D
        and     D_0032
        beq     @L_718D
        lda     D_008A
        ora     D_0071
        cmp     #$0C
        beq     @L_7189
        cmp     #$03
        beq     @L_7189
        lda     #$02
        sta     D_0086
@L_7189:
        lda     D_008A
        sta     D_0071
@L_718D:
        lda     D_0071
        and     D_0032
        beq     @L_719E
@L_7193:
        jsr     func_98E3
        jsr     func_9224
        dec     D_00E5
        bpl     @L_7153
@L_719D:
        rts
@L_719E:
        lda     #$00
        sta     D_00E3
        rts
