; clears D_00C2; on the first call (D_00BE zero) sets D_00BC to $28 and D_00BE and D_00BD to 1; then steps D_00BC by D_007A,
; up while D_00BD is 1 until it reaches $40, down while it is 2 until it drops below $28, and stores D_00BC to AUDF2 with
; AUDC2 $A3, a pure tone at volume 3; the bne after the adc assumes the sum is not zero
func_94B0:
        lda     #$00
        sta     D_00C2
        lda     D_00BE
        bne     @L_94C2
        lda     #$28
        sta     D_00BC
        lda     #$01
        sta     D_00BE
        sta     D_00BD
@L_94C2:
        lda     D_00BD
        cmp     #$01
        bne     @L_94DB
        lda     D_00BC
        cmp     #$40
        bcc     @L_94D4
        lda     #$02
        sta     D_00BD
        bne     @L_94E7
@L_94D4:
        lda     D_007A
        clc
        adc     D_00BC
        bne     @L_94EC
@L_94DB:
        lda     D_00BC
        cmp     #$28
        bcs     @L_94E7
        lda     #$01
        sta     D_00BD
        bne     @L_94D4
@L_94E7:
        sec
        lda     D_00BC
        sbc     D_007A
@L_94EC:
        sta     D_00BC
        sta     AUDF2
        lda     #$A3
        sta     AUDC2
        rts
; tests the low nibble of D_00DE: branches to func_9502 when it is 0, to func_9529 when it is 8, and returns for any other value
func_94F7:
        lda     D_00DE
        and     #$0F
        beq     func_9502
        cmp     #$08
        beq     func_9529
        rts
; tests bits 0-2 of the byte D_003A,x (x from D_0033): stores 2 to D_0C7B, D_0C9C and D_0E83 for each bit set, then branches to func_9534 (which stores Y to D_0EA4) when bit 3 is set, else returns
func_9502:
        ldy     #$02
        ldx     D_0033
        lda     D_003A,x
        sta     D_0032
        lda     #$01
        bit     D_0032
        beq     @L_9513
        sty     D_0C7B
@L_9513:
        asl     a
        bit     D_0032
        beq     @L_951B
        sty     D_0C9C
@L_951B:
        asl     a
        bit     D_0032
        beq     @L_9523
        sty     D_0E83
@L_9523:
        asl     a
        bit     D_0032
        bne     func_9534
        rts
; clears D_0C7B, D_0C9C and D_0E83, then falls through into func_9534, which stores the same zero in Y to D_0EA4
func_9529:
        ldy     #$00
        sty     D_0C7B
        sty     D_0C9C
        sty     D_0E83
; stores Y to D_0EA4 and returns; the caller sets Y
func_9534:
        sty     D_0EA4
        rts
; when D_007F is set, counts D_0080 down, then clears D_007F and D_0DF1-D_0DF5; otherwise, with D_007D clear, at Y = D_003C,x of $50 (D_0048,x 0) or $A0 (0 or 1) steps D_0048,x, stores the D_9AD4+$24D entry for D_0038,x (at most $0C) and that plus 1 to D_0DF3/D_0DF4, sets D_007D and D_007C:D_007B to $02C0;
; with D_007D set, decrements D_007B (and D_007C when it reaches 0) and clears D_0DF3, D_0DF4 and D_007D once both are 0
func_9538:
        lda     D_007F
        beq     @L_9550
        lda     D_0080
        bne     @L_954D
        lda     #$00
        sta     D_007F
        ldx     #$04
@L_9546:
        sta     D_0DF1,x
        dex
        bpl     @L_9546
        rts
@L_954D:
        dec     D_0080
@L_954F:
        rts
@L_9550:
        lda     D_007D
        bne     @L_958E
        ldx     D_0033
        lda     D_003C,x
        tay
        lda     D_0048,x
        beq     @L_9562
        cmp     #$01
        beq     @L_9566
        rts
@L_9562:
        cpy     #$50
        beq     @L_956A
@L_9566:
        cpy     #$A0
        bne     @L_954F
@L_956A:
        inc     D_0048,x
        lda     D_0038,x
        cmp     #$0C
        bcc     @L_9574
        lda     #$0C
@L_9574:
        tax
        lda     D_9AD4+$24D,x
        sta     D_0DF3
        clc
        adc     #$01
        sta     D_0DF4
        lda     #$01
        sta     D_007D
        lda     #$C0
        sta     D_007B
        lda     #$02
        sta     D_007C
        rts
@L_958E:
        lda     D_007C
        bne     @L_95A1
        lda     D_007B
        bne     @L_95A1
        lda     #$00
        sta     D_0DF3
        sta     D_0DF4
        sta     D_007D
        rts
@L_95A1:
        dec     D_007B
        bne     @L_95A7
        dec     D_007C
@L_95A7:
        rts
; for X = 3 down to 0, skips an entry whose gFlags_AC,x is $44, has bit 6 clear or whose X equals D_00C6, and counts the rest in D_00D0;
; at position $7C,$64 an entry with D_006D,x of 1 gets 4 there (D_0063,x is $64, so the bne is always taken), any other gets gFlags_AC,x $44;
; elsewhere D_00A0,x/D_00A4,x get $7C/$64 and func_99B1 runs; a zero count clears gChannel2AudioFrequency, else with D_00C3 clear func_903F runs;
; then for each X with bit 2 of gFlags_AC,x set, calls func_967B when bit 6 is set, else on every fourth D_00DE func_9671 (X 3), func_9667 (X 2) or func_9633
func_95A8:
        lda     #$00
        sta     D_00D0
        ldx     #$03
@L_95AE:
        lda     gFlags_AC,x
        cmp     #$44
        beq     @L_95E9
        asl     a
        bpl     @L_95E9
        cpx     D_00C6
        beq     @L_95E9
        inc     D_00D0
        lda     gPlayer0HorizontalPosition,x
        tay
        lda     D_0063,x
        cpy     #$7C
        bne     @L_95DE
        cmp     #$64
        bne     @L_95DE
        lda     D_006D,x
        cmp     #$01
        bne     @L_95D8
        lda     #$04
        sta     D_006D,x
        lda     D_0063,x
        bne     @L_95DE
@L_95D8:
        lda     #$44
        sta     gFlags_AC,x
        bne     @L_95E9
@L_95DE:
        lda     #$7C
        sta     D_00A0,x
        lda     #$64
        sta     D_00A4,x
        jsr     func_99B1
@L_95E9:
        dex
        bpl     @L_95AE
        lda     D_00D0
        bne     @L_95F6
        lda     #$00
        sta     gChannel2AudioFrequency
        beq     @L_95FD
@L_95F6:
        lda     D_00C3
        bne     @L_95FD
        jsr     func_903F
@L_95FD:
        ldx     #$03
@L_95FF:
        lda     gFlags_AC,x
        clc
        lsr     a
        lsr     a
        lsr     a
        bcc     @L_962F
        lda     gFlags_AC,x
        asl     a
        bpl     @L_9612
        jsr     func_967B
        jmp     @L_962F
@L_9612:
        lda     D_00DE
        and     #$03
        bne     @L_962F
        cpx     #$03
        bne     @L_9622
        jsr     func_9671
        jmp     @L_962F
@L_9622:
        cpx     #$02
        bne     @L_962C
        jsr     func_9667
        jmp     @L_962F
@L_962C:
        jsr     func_9633
@L_962F:
        dex
        bpl     @L_95FF
        rts
; when D_0063,x is $64, keeps bit 7 of gFlags_AC,x, sets bit 1, and stores that back; stores 8 in D_006D,x when bit 7 is set, else 4,
; then returns; otherwise loads 1 into A and continues into the code that follows
func_9633:
        lda     D_0063,x
        cmp     #$64
        bne     @L_964C
        lda     gFlags_AC,x
        and     #$80
        ora     #$02
        bpl     @L_9645
        ldy     #$08
        bne     @L_9647
@L_9645:
        ldy     #$04
@L_9647:
        sty     D_006D,x
        sta     gFlags_AC,x
        rts
@L_964C:
        lda     #$01
; stores A to D_006D,x, then tests bit 6 of gFlags_AC,x: jumps to func_99B1 when it is set, else to func_98E3
func_964E:
        sta     D_006D,x
        lda     gFlags_AC,x
        asl     a
        bmi     @L_9658
        jmp     func_98E3
@L_9658:
        jmp     func_99B1
; clears the high nibble of gFlags_AC,x, then copies the byte at D_9AD4+$13D,x to D_0008,x
func_965B:
        lda     gFlags_AC,x
        and     #$0F
        sta     gFlags_AC,x
        lda     D_9AD4+$13D,x
        sta     D_0008,x
        rts
; when gPlayer0HorizontalPosition,x is $7C, continues into func_9633; otherwise falls through into the code that follows
func_9667:
        lda     gPlayer0HorizontalPosition,x
        cmp     #$7C
        beq     func_9633
; loads 8 in A and jumps to func_964E; the branch is always taken because A is not zero
func_966D:
        lda     #$08
        bne     func_964E
; branches to func_9633 when gPlayer0HorizontalPosition,x is $7C; otherwise continues into the code that follows
func_9671:
        lda     gPlayer0HorizontalPosition,x
        cmp     #$7C
        beq     func_9633
; loads 4 into A and jumps to func_964E, which continues the shared code
func_9677:
        lda     #$04
        bne     func_964E
; when D_0063,x is not $74, stores $74 in D_00A4,x and jumps to func_964E with A = 2; when it is $74, X = 2 stores $70 in D_00A0,x
; and X = 3 stores $88, then each jumps to func_965B if gPlayer0HorizontalPosition,x already holds that value, else to func_9677 or func_966D;
; any other X jumps to func_965B
func_967B:
        lda     D_0063,x
        cmp     #$74
        bne     @L_968B
        cpx     #$02
        beq     @L_9693
        cpx     #$03
        beq     @L_969F
        bne     func_965B
@L_968B:
        lda     #$74
        sta     D_00A4,x
        lda     #$02
        bne     func_964E
@L_9693:
        lda     #$70
        sta     D_00A0,x
        lda     gPlayer0HorizontalPosition,x
        cmp     #$70
        bne     func_9677
        beq     func_965B
@L_969F:
        lda     #$88
        sta     D_00A0,x
        lda     gPlayer0HorizontalPosition,x
        cmp     #$88
        bne     func_966D
        beq     func_965B
; for X = 1 to 3: when the low 7 bits of gFlags_AC,x are 0, decrements D_00A8,x and calls func_96DC while D_00A8,x is non-zero;
; when D_00A8,x is 0, calls func_9671 for X = 3, func_9667 for X = 2, else func_9633
func_96AB:
        ldx     #$01
@L_96AD:
        lda     gFlags_AC,x
        and     #$7F
        bne     @L_96D6
        lda     D_00A8,x
        beq     @L_96BF
        dec     D_00A8,x
        jsr     func_96DC
        jmp     @L_96D6
@L_96BF:
        cpx     #$03
        bne     @L_96C9
        jsr     func_9671
        jmp     @L_96D6
@L_96C9:
        cpx     #$02
        bne     @L_96D3
        jsr     func_9667
        jmp     @L_96D6
@L_96D3:
        jsr     func_9633
@L_96D6:
        inx
        cpx     #$04
        bne     @L_96AD
        rts
; toggles the direction in D_006D,x: from 1 to 2 when D_0063,x is $70, and from any other value to 1 when D_0063,x is $78;
; then calls func_98E3 twice, the second time as a jump
func_96DC:
        lda     D_006D,x
        cmp     #$01
        bne     @L_96EC
        lda     D_0063,x
        cmp     #$70
        bne     @L_96F6
        lda     #$02
        bne     @L_96F4
@L_96EC:
        lda     D_0063,x
        cmp     #$78
        bne     @L_96F6
        lda     #$01
@L_96F4:
        sta     D_006D,x
@L_96F6:
        jsr     func_98E3
        jmp     func_98E3
; for X = 3 down to 0: D_006D,x of 1, 2, 4 or 8 picks the offset 0, $0A, $14 or $1E (any other value skips X); bit 7 of gFlags_AC,x makes it $28, bit 6 makes it $32 with Y = 0, else Y is $AA when D_008D is set or $54;
; stores Y to D_041C, copies the 10 bytes at D_9AD4+$1C plus the offset to D_0412, sets HPOSP0,x from gPlayer0HorizontalPosition,x,
; copies the 16 bytes at D_0410 to page $24+X at offset D_0063,x and calls func_920F
func_96FC:
        ldx     #$03
@L_96FE:
        lda     D_006D,x
        cmp     #$01
        bne     @L_9708
        lda     #$00
        beq     @L_9723
@L_9708:
        cmp     #$02
        bne     @L_9710
        lda     #$0A
        bne     @L_9723
@L_9710:
        cmp     #$04
        bne     @L_9718
        lda     #$14
        bne     @L_9723
@L_9718:
        cmp     #$08
        bne     @L_9720
        lda     #$1E
        bne     @L_9723
@L_9720:
        jmp     @L_977F
@L_9723:
        ldy     gFlags_AC,x
        bpl     @L_9729
        lda     #$28
@L_9729:
        tay
        lda     gFlags_AC,x
        asl     a
        bmi     @L_973C
        tya
        ldy     D_008D
        beq     @L_9738
        ldy     #$AA
        bne     @L_9740
@L_9738:
        ldy     #$54
        bne     @L_9740
@L_973C:
        lda     #$32
        ldy     #$00
@L_9740:
        sty     D_041C
        clc
        adc     #<(D_9AD4+$1C)
        sta     gPointer_44
        lda     #$00
        adc     #>(D_9AD4+$1C)
        sta     gPointerHi_45
        ldy     #$09
@L_9750:
        lda     (gPointer_44),y
        sta     D_0412,y
        dey
        bpl     @L_9750
        lda     #<D_0410
        sta     gPointer_44
        lda     #>D_0410
        sta     gPointerHi_45
        lda     gPlayer0HorizontalPosition,x
        sta     HPOSP0,x
        lda     #$24
        sta     gPointerHi_47
        txa
        clc
        adc     gPointerHi_47
        sta     gPointerHi_47
        lda     D_0063,x
        sta     gPointer_46
        ldy     #$0F
@L_9775:
        lda     (gPointer_44),y
        sta     (gPointer_46),y
        dey
        bpl     @L_9775
        jsr     func_920F
@L_977F:
        dex
        bmi     @L_9785
        jmp     @L_96FE
@L_9785:
        rts
; compares the table entry for index D_00F3 (0-6) with D_00F1 and clears D_00F3 when they differ; when the index was 6,
; copies two 16-byte blocks from D_9AD4+$3A7 and D_9AD4+$3B7 to D_1D56 and D_1D6D; an index of 7 or more returns at once
func_9786:
        ldx     D_00F3
        cpx     #$07
        bcs     @L_97AC
        lda     @L_97AD,x
        cmp     D_00F1
        beq     @L_9797
        lda     #$00
        sta     D_00F3
@L_9797:
        cpx     #$06
        bne     @L_97AC
        ldx     #$0F
@L_979D:
        lda     D_9AD4+$3A7,x
        sta     D_1D56,x
        lda     D_9AD4+$3B7,x
        sta     D_1D6D,x
        dex
        bpl     @L_979D
@L_97AC:
        rts
@L_97AD:
        .byte   $00,$07,$02,$02,$06,$02,$06
; sets D_00B4,x to 1 or 2 from D_0063,x against D_00A4,x and D_00B8,x to 8 or 4 from gPlayer0HorizontalPosition,x against D_00A0,x (0 when equal, the pair
; swapped when bit 7 of gFlags_AC,x is set); clears from D_0032 the bit @L_9852 pairs with D_006D,x (1-2, 4-8), then stores in D_006D,x
; and returns in A the allowed D_00B4/D_00B8 bit of the larger distance, else the other one, else the lowest other bit left in D_0032
func_97B4:
        lda     D_0063,x
        cmp     D_00A4,x
        beq     @L_97CC
        bcc     @L_97C4
        lda     gFlags_AC,x
        bmi     @L_97C8
@L_97C0:
        lda     #$01
        bne     @L_97CE
@L_97C4:
        lda     gFlags_AC,x
        bmi     @L_97C0
@L_97C8:
        lda     #$02
        bne     @L_97CE
@L_97CC:
        lda     #$00
@L_97CE:
        sta     D_00B4,x
        lda     gPlayer0HorizontalPosition,x
        cmp     D_00A0,x
        beq     @L_97E8
        bcs     @L_97E0
        lda     gFlags_AC,x
        bmi     @L_97E4
@L_97DC:
        lda     #$08
        bne     @L_97EA
@L_97E0:
        lda     gFlags_AC,x
        bmi     @L_97DC
@L_97E4:
        lda     #$04
        bne     @L_97EA
@L_97E8:
        lda     #$00
@L_97EA:
        sta     D_00B8,x
        lda     D_006D,x
        tay
        lda     @L_9852,y
        and     D_0032
        sta     D_0032
        lda     D_0063,x
        sec
        sbc     D_00A4,x
        bcs     @L_9801
        eor     #$FF
        adc     #$01
@L_9801:
        sta     D_00E4
        lda     gPlayer0HorizontalPosition,x
        sec
        sbc     D_00A0,x
        bcs     @L_980E
        eor     #$FF
        adc     #$01
@L_980E:
        cmp     D_00E4
        bcs     @L_9820
        lda     D_00B4,x
        and     D_0032
        bne     @L_984D
        lda     D_00B8,x
        and     D_0032
        bne     @L_984D
        beq     @L_982C
@L_9820:
        lda     D_00B8,x
        and     D_0032
        bne     @L_984D
        lda     D_00B4,x
        and     D_0032
        bne     @L_984D
@L_982C:
        lda     D_006D,x
        eor     #$FF
        and     D_0032
        bne     @L_9836
        lda     D_0032
@L_9836:
        lsr     a
        bcc     @L_983D
        lda     #$01
        bne     @L_984D
@L_983D:
        lsr     a
        bcc     @L_9844
        lda     #$02
        bne     @L_984D
@L_9844:
        lsr     a
        bcc     @L_984B
        lda     #$04
        bne     @L_984D
@L_984B:
        lda     #$08
@L_984D:
        sta     D_006D,x
        lda     D_006D,x
        rts
@L_9852:
        .byte   $00,$0D,$0E,$00,$07,$00,$00,$00
        .byte   $0B
; while bit 7 of D_00E1 is clear, counts D_00E0 up to $3C (60 calls), then clears D_00E0 and increments D_00E1;
; when D_00E1 equals one of the bytes D_98B1+0, +4 or +8 (indexed by D_00E6) it clears D_00E7; when it equals one at
; +$C to +$18 it sets D_00E7 to 1 and, for X = 3 to 0 where gFlags_AC,x is 2, maps D_006D,x through the table at D_9AD4+$3C7
func_985B:
        lda     D_00E1
        bmi     @L_98B0
        inc     D_00E0
        lda     D_00E0
        cmp     #$3C
        bne     @L_98B0
        lda     #$00
        sta     D_00E0
        inc     D_00E1
        lda     D_00E1
        ldy     D_00E6
        cmp     D_98B1,y
        beq     @L_9880
        cmp     D_98B1+4,y
        beq     @L_9880
        cmp     D_98B1+8,y
        bne     @L_9885
@L_9880:
        lda     #$00
        sta     D_00E7
        rts
@L_9885:
        cmp     D_98B1+$C,y
        beq     @L_9899
        cmp     D_98B1+$10,y
        beq     @L_9899
        cmp     D_98B1+$14,y
        beq     @L_9899
        cmp     D_98B1+$18,y
        bne     @L_98B0
@L_9899:
        lda     #$01
        sta     D_00E7
        ldx     #$03
@L_989F:
        lda     gFlags_AC,x
        cmp     #$02
        bne     @L_98AD
        lda     D_006D,x
        tay
        lda     D_9AD4+$3C7,y
        sta     D_006D,x
@L_98AD:
        dex
        bpl     @L_989F
@L_98B0:
        rts
