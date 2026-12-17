# Platform boundary

What the game asks of the Atari 5200: the hardware registers and BIOS locations its code reads and
writes, the BIOS routines it calls or jumps to, and the interrupt vectors it points at its own code. A port or an
emulator provides these.

## Registers and BIOS locations

| Name | Address | Reads | Writes | Functions |
|---|---|---|---|---|
| VVBLKD | $0204 | 0 | 1 | 1 |
| VDSLST | $0206 | 0 | 4 | 3 |
| VKYBDF | $020A | 0 | 1 | 1 |
| HPOSP0 | $C000 | 0 | 5 | 5 |
| HPOSP1 | $C001 | 0 | 1 | 1 |
| M2PF | $C002 | 1 | 0 | 1 |
| HPOSM0 | $C004 | 0 | 3 | 3 |
| HPOSM1 | $C005 | 0 | 1 | 1 |
| HPOSM2 | $C006 | 0 | 1 | 1 |
| HPOSM3 | $C007 | 0 | 2 | 2 |
| M1PL | $C009 | 1 | 0 | 1 |
| M2PL | $C00A | 1 | 0 | 1 |
| COLPM0 | $C012 | 0 | 1 | 1 |
| COLPM1 | $C013 | 0 | 1 | 1 |
| COLPM2 | $C014 | 0 | 1 | 1 |
| COLPM3 | $C015 | 0 | 1 | 1 |
| COLPF0 | $C016 | 0 | 2 | 2 |
| COLPF1 | $C017 | 0 | 5 | 4 |
| COLPF2 | $C018 | 0 | 3 | 3 |
| COLPF3 | $C019 | 0 | 4 | 3 |
| PRIOR | $C01B | 0 | 3 | 3 |
| GRACTL | $C01D | 0 | 1 | 1 |
| HITCLR | $C01E | 0 | 3 | 3 |
| CONSOL | $C01F | 0 | 1 | 1 |
| DLISTL | $D402 | 0 | 5 | 4 |
| DLISTH | $D403 | 0 | 5 | 4 |
| HSCROL | $D404 | 0 | 2 | 2 |
| PMBASE | $D407 | 0 | 1 | 1 |
| CHBASE | $D409 | 0 | 6 | 5 |
| WSYNC | $D40A | 0 | 5 | 2 |
| NMIEN | $D40E | 0 | 4 | 2 |
| AUDF1 | $E800 | 0 | 11 | 8 |
| AUDC1 | $E801 | 0 | 7 | 5 |
| AUDF2 | $E802 | 0 | 5 | 5 |
| AUDC2 | $E803 | 0 | 5 | 4 |
| AUDF3 | $E804 | 0 | 1 | 1 |
| AUDC3 | $E805 | 0 | 1 | 1 |
| AUDF4 | $E806 | 0 | 3 | 2 |
| AUDC4 | $E807 | 0 | 2 | 2 |
| AUDCTL | $E808 | 0 | 2 | 1 |
| RANDOM | $E80A | 1 | 0 | 1 |
| IRQEN | $E80E | 0 | 3 | 2 |
| SKCTL | $E80F | 0 | 1 | 1 |

## BIOS routines

| Address | Calls and jumps | Functions |
|---|---|---|

## Interrupt vectors the game sets

| Vector | Handler |
|---|---|
| VVBLKD | VerticalBlankDeferredHandler |
| VDSLST | func_751C |
| VDSLST | func_854F |
| VDSLST | func_85A2 |
| VKYBDF | KeyboardDeferredHandler |
