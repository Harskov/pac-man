# Code map

The source covers $6000–$9FFF. The table lists each function and data block in that window.
The first chip also responds at $4000–$5FFF and the second at $A000–$BFFF.
The BIOS reads the header at $BFE8, which corresponds to $9FE8 in this table.
A function starts at the start vector, a JSR target, an interrupt vector the code sets, an added entry or another
function's branch target; a data block is bytes no path of the trace reached.

| Address | Name | Kind | Size (bytes) | File |
|---|---|---|---|---|
| $6000 | D_6000 | data (fill) | 4096 | — |
| $7000 | func_7000 | function | 419 | src/code_7000.s |
| $71A3 | D_71A3 | data (fill) | 93 | — |
| $7200 | func_7200 | function | 483 | src/code_7200.s |
| $73E3 | func_73E3 | function | 46 | src/code_7200.s |
| $7411 | func_7411 | function | 12 | src/code_7200.s |
| $741D | func_741D | function | 45 | src/code_7200.s |
| $744A | func_744A | function | 1 | src/code_7200.s |
| $744B | func_744B | function | 31 | src/code_7200.s |
| $746A | func_746A | function | 3 | src/code_7200.s |
| $746D | func_746D | function | 3 | src/code_7200.s |
| $7470 | func_7470 | function | 60 | src/code_7200.s |
| $74AC | func_74AC | function | 1 | src/code_7200.s |
| $74AD | func_74AD | function | 74 | src/code_7200.s |
| $74F7 | func_74F7 | function | 37 | src/code_7200.s |
| $751C | func_751C | function | 50 | src/code_7200.s |
| $754E | D_754E | data (bytes) | 2686 | — |
| $7FCC | D_7FCC | data (fill) | 52 | — |
| $8000 | D_8000 | data (bytes) | 902 | — |
| $8386 | CartridgeStart | function | 11 | src/code_8386.s |
| $8391 | func_8391 | function | 262 | src/code_8386.s |
| $8497 | func_8497 | function | 184 | src/code_8386.s |
| $854F | func_854F | function | 83 | src/code_8386.s |
| $85A2 | func_85A2 | function | 41 | src/code_8386.s |
| $85CB | func_85CB | function | 6 | src/code_8386.s |
| $85D1 | VerticalBlankDeferredHandler | function | 20 | src/code_8386.s |
| $85E5 | KeyboardDeferredHandler | function | 107 | src/code_8386.s |
| $8650 | func_8650 | function | 21 | src/code_8386.s |
| $8665 | func_8665 | function | 49 | src/code_8386.s |
| $8696 | func_8696 | function | 16 | src/code_8386.s |
| $86A6 | func_86A6 | function | 12 | src/code_8386.s |
| $86B2 | func_86B2 | function | 26 | src/code_8386.s |
| $86CC | func_86CC | function | 52 | src/code_8386.s |
| $8700 | func_8700 | function | 2 | src/code_8386.s |
| $8702 | func_8702 | function | 6 | src/code_8386.s |
| $8708 | func_8708 | function | 1 | src/code_8386.s |
| $8709 | func_8709 | function | 9 | src/code_8386.s |
| $8712 | func_8712 | function | 7 | src/code_8386.s |
| $8719 | func_8719 | function | 186 | src/code_8386.s |
| $87D3 | func_87D3 | function | 608 | src/code_8386.s |
| $8A33 | func_8A33 | function | 240 | src/code_8386.s |
| $8B23 | func_8B23 | function | 34 | src/code_8386.s |
| $8B45 | func_8B45 | function | 15 | src/code_8386.s |
| $8B54 | func_8B54 | function | 101 | src/code_8386.s |
| $8BB9 | func_8BB9 | function | 51 | src/code_8386.s |
| $8BEC | func_8BEC | function | 60 | src/code_8386.s |
| $8C28 | func_8C28 | function | 19 | src/code_8386.s |
| $8C3B | func_8C3B | function | 118 | src/code_8386.s |
| $8CB1 | func_8CB1 | function | 123 | src/code_8386.s |
| $8D2C | func_8D2C | function | 10 | src/code_8386.s |
| $8D36 | func_8D36 | function | 45 | src/code_8386.s |
| $8D63 | func_8D63 | function | 3 | src/code_8386.s |
| $8D66 | func_8D66 | function | 4 | src/code_8386.s |
| $8D6A | func_8D6A | function | 11 | src/code_8386.s |
| $8D75 | func_8D75 | function | 30 | src/code_8386.s |
| $8D93 | func_8D93 | function | 6 | src/code_8386.s |
| $8D99 | func_8D99 | function | 10 | src/code_8386.s |
| $8DA3 | func_8DA3 | function | 8 | src/code_8386.s |
| $8DAB | func_8DAB | function | 6 | src/code_8386.s |
| $8DB1 | func_8DB1 | function | 9 | src/code_8386.s |
| $8DBA | func_8DBA | function | 1 | src/code_8386.s |
| $8DBB | func_8DBB | function | 76 | src/code_8386.s |
| $8E07 | func_8E07 | function | 17 | src/code_8386.s |
| $8E18 | func_8E18 | function | 28 | src/code_8386.s |
| $8E34 | func_8E34 | function | 16 | src/code_8386.s |
| $8E44 | func_8E44 | function | 18 | src/code_8386.s |
| $8E56 | func_8E56 | function | 176 | src/code_8386.s |
| $8F06 | func_8F06 | function | 88 | src/code_8386.s |
| $8F5E | func_8F5E | function | 1 | src/code_8386.s |
| $8F5F | func_8F5F | function | 139 | src/code_8386.s |
| $8FEA | func_8FEA | function | 81 | src/code_8386.s |
| $903B | func_903B | function | 4 | src/code_8386.s |
| $903F | func_903F | function | 29 | src/code_8386.s |
| $905C | func_905C | function | 108 | src/code_8386.s |
| $90C8 | func_90C8 | function | 38 | src/code_8386.s |
| $90EE | func_90EE | function | 3 | src/code_8386.s |
| $90F1 | func_90F1 | function | 1 | src/code_8386.s |
| $90F2 | func_90F2 | function | 11 | src/code_8386.s |
| $90FD | func_90FD | function | 7 | src/code_8386.s |
| $9104 | func_9104 | function | 19 | src/code_8386.s |
| $9117 | func_9117 | function | 11 | src/code_8386.s |
| $9122 | func_9122 | function | 30 | src/code_8386.s |
| $9140 | func_9140 | function | 30 | src/code_8386.s |
| $915E | func_915E | function | 30 | src/code_8386.s |
| $917C | func_917C | function | 147 | src/code_8386.s |
| $920F | func_920F | function | 9 | src/code_8386.s |
| $9218 | func_9218 | function | 12 | src/code_8386.s |
| $9224 | func_9224 | function | 83 | src/code_8386.s |
| $9277 | func_9277 | function | 24 | src/code_8386.s |
| $928F | func_928F | function | 1 | src/code_8386.s |
| $9290 | D_9290 | data (bytes) | 50 | — |
| $92C2 | func_92C2 | function | 154 | src/code_92C2.s |
| $935C | func_935C | function | 115 | src/code_92C2.s |
| $93CF | func_93CF | function | 71 | src/code_92C2.s |
| $9416 | D_9416 | data (bytes) | 154 | — |
| $94B0 | func_94B0 | function | 71 | src/code_94B0.s |
| $94F7 | func_94F7 | function | 11 | src/code_94B0.s |
| $9502 | func_9502 | function | 39 | src/code_94B0.s |
| $9529 | func_9529 | function | 11 | src/code_94B0.s |
| $9534 | func_9534 | function | 4 | src/code_94B0.s |
| $9538 | func_9538 | function | 112 | src/code_94B0.s |
| $95A8 | func_95A8 | function | 139 | src/code_94B0.s |
| $9633 | func_9633 | function | 27 | src/code_94B0.s |
| $964E | func_964E | function | 13 | src/code_94B0.s |
| $965B | func_965B | function | 12 | src/code_94B0.s |
| $9667 | func_9667 | function | 6 | src/code_94B0.s |
| $966D | func_966D | function | 4 | src/code_94B0.s |
| $9671 | func_9671 | function | 6 | src/code_94B0.s |
| $9677 | func_9677 | function | 4 | src/code_94B0.s |
| $967B | func_967B | function | 48 | src/code_94B0.s |
| $96AB | func_96AB | function | 49 | src/code_94B0.s |
| $96DC | func_96DC | function | 32 | src/code_94B0.s |
| $96FC | func_96FC | function | 138 | src/code_94B0.s |
| $9786 | func_9786 | function | 46 | src/code_94B0.s |
| $97B4 | func_97B4 | function | 167 | src/code_94B0.s |
| $985B | func_985B | function | 86 | src/code_94B0.s |
| $98B1 | D_98B1 | data (bytes) | 28 | — |
| $98CD | func_98CD | function | 22 | src/code_98CD.s |
| $98E3 | func_98E3 | function | 62 | src/code_98CD.s |
| $9921 | func_9921 | function | 51 | src/code_98CD.s |
| $9954 | D_9954 | data (bytes) | 30 | — |
| $9972 | func_9972 | function | 63 | src/code_9972.s |
| $99B1 | func_99B1 | function | 37 | src/code_9972.s |
| $99D6 | func_99D6 | function | 12 | src/code_9972.s |
| $99E2 | func_99E2 | function | 36 | src/code_9972.s |
| $9A06 | func_9A06 | function | 206 | src/code_9972.s |
| $9AD4 | D_9AD4 | data (bytes) | 1156 | — |
| $9F58 | D_9F58 | data (fill) | 144 | — |
| $9FE8 | D_9FE8 | data (header) | 24 | — |
