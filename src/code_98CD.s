; sets D_00E6 to 0, 1, 2 or 3 by comparing D_0038,x (x = D_0033) with 1, 4 and $15:
; zero gives 0, below 4 gives 1, below $15 gives 2, otherwise 3
func_98CD:
        ldx     D_0033
        ldy     #$00
        lda     D_0038,x
        beq     @L_98E0
        iny
        cmp     #$04
        bcc     @L_98E0
        iny
        cmp     #$15
        bcc     @L_98E0
        iny
@L_98E0:
        sty     D_00E6
        rts
; steps the object in X by the direction code in D_006D,x: 1 decrements D_0063,x and 2 increments it,
; both clearing D_004E,x; 4 and 8 flip D_004E,x between 0 and $FF and decrement or increment gPlayer0HorizontalPosition,x
; only when the flip leaves it nonzero. Does nothing when X is not 4 and D_008C is nonzero.
func_98E3:
        cpx     #$04
        beq     @L_98EB
        lda     D_008C
        bne     @L_9920
@L_98EB:
        lda     D_006D,x
        cmp     #$01
        bne     @L_98F8
        lda     #$00
        sta     D_004E,x
        dec     D_0063,x
        rts
@L_98F8:
        cmp     #$02
        bne     @L_9903
        lda     #$00
        sta     D_004E,x
        inc     D_0063,x
        rts
@L_9903:
        cmp     #$04
        bne     @L_9912
        lda     D_004E,x
        eor     #$FF
        sta     D_004E,x
        beq     @L_9920
        dec     gPlayer0HorizontalPosition,x
        rts
@L_9912:
        cmp     #$08
        bne     @L_9920
        lda     D_004E,x
        eor     #$FF
        sta     D_004E,x
        beq     @L_9920
        inc     gPlayer0HorizontalPosition,x
@L_9920:
        rts
; stores a pair into D_00E2 and D_007A, chosen by comparing D_003C,y (y = D_0033) with two
; thresholds in the table at D_9954, indexed by D_0038,y limited to $0E:
; below the first gives 2,2; below the second gives 3,3; otherwise 4,5, which D_003E,y nonzero also gives
func_9921:
        ldy     D_0033
        lda     D_003E,y
        bne     @L_9941
        lda     D_003C,y
        tax
        lda     D_0038,y
        cmp     #$0E
        bcc     @L_9935
        lda     #$0E
@L_9935:
        tay
        txa
        cmp     D_9954,y
        bcc     @L_994C
        cmp     D_9954+$F,y
        bcc     @L_9947
@L_9941:
        ldy     #$04
        lda     #$05
        bne     @L_994F
@L_9947:
        ldy     #$03
        tya
        bne     @L_994F
@L_994C:
        ldy     #$02
        tya
@L_994F:
        sty     D_00E2
        sta     D_007A
        rts
