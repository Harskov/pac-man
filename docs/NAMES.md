# Names and their evidence — Pac-Man

Every name in this repository that is not a placeholder, with the facts it stands on. A name is written only after a script has checked each cited fact against the code and every word of the name against those facts; this page lets anyone check them again. A placeholder (`func_00123456`, `unk_1C`, `D_00123456`) is a thing no checked fact names yet: it is better unnamed than named wrongly. Generated from the ledger at each publication; never edited by hand.

Classes of evidence:

- anchored — a fact in the artifact that carries the name (a string, an SDK prototype, a library symbol)
- propagated — a neighbour's checked name (a caller, a callee, a member assigned from another)
- behavioural — what the matched code demonstrably does (a mask test, a loop bound, a self-pointer); descriptive words only
- original — an identifier the artifact kept

| Named with checked evidence | Count |
|---|---|
| Game functions | 3 of 117 (114 placeholders, 0 awaiting evidence) |
| Functions, library included | 3 of 117 (114 placeholders, 0 awaiting evidence) |
| Types | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Members the matched code reaches | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Globals the matched code reaches | 22 of 305 (283 placeholders, 0 awaiting evidence) |

## Functions

| Function | Address or script | Class | Evidence |
|---|---|---|---|
| `CartridgeStart` | 0x8386 | anchored | the cartridge's start vector (GOCART) points at it — checked: the cartridge's start vector (GOCART) points at it |
| `VerticalBlankDeferredHandler` | 0x85D1 | anchored | its address is stored to VVBLKD — checked: its address is stored to VVBLKD |
| `KeyboardDeferredHandler` | 0x85E5 | anchored | its address is stored to VKYBDF — checked: its address is stored to VKYBDF |

## Globals

| Global | Address | Class | Evidence |
|---|---|---|---|
| `gChannel1AudioFrequency_CD` | 0x00CD | anchored | func_8E56: its value stored to AUDF1 — checked: func_8E56 at $8EE4: D_00CD's value stored to AUDF1 |
| `gChannel1AudioFrequency_CE` | 0x00CE | anchored | func_8E56: its value stored to AUDF1 — checked: func_8E56 at $8EA6: D_00CE's value stored to AUDF1 |
| `gChannel2AudioFrequency` | 0x00D1 | anchored | func_903F: its value stored to AUDF2 — checked: func_903F at $9053: D_00D1's value stored to AUDF2 |
| `gCount_2310` | 0x2310 | behavioural | func_74F7: bound — checked: func_74F7: it bounds the loop at $7516 (compared) |
| `gCount_2311` | 0x2311 | behavioural | func_74AD: bound — checked: func_74AD: it bounds the loop at $74D8 (counted down) |
| `gFlags_2301` | 0x2301 | behavioural | func_7470: mask-test — checked: func_7470: it is tested against $80 at $7472 |
| `gFlags_AC` | 0x00AC | behavioural | func_96AB: mask-test — checked: func_96AB: it is tested against $7F at $96AD |
| `gMissile3HorizontalPosition` | 0x006C | anchored | func_917C: its value stored to HPOSM3 — checked: func_917C at $91EE: D_006C's value stored to HPOSM3 |
| `gPlayer0HorizontalPosition` | 0x0068 | anchored | func_96FC: its value stored to HPOSP0 — checked: func_96FC at $9760: D_0068's value stored to HPOSP0 |
| `gPointerHi_41` | 0x0041 | behavioural | func_87D3: pointer — checked: func_87D3 at $8943 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_43` | 0x0043 | behavioural | func_87D3: pointer — checked: func_87D3 at $8948 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_45` | 0x0045 | behavioural | func_7470: pointer — checked: func_7470 at $7491 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_47` | 0x0047 | behavioural | func_74AD: pointer — checked: func_74AD at $74DE reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_4D` | 0x004D | behavioural | func_8B54: pointer — checked: func_8B54 at $8BAF reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_5F` | 0x005F | behavioural | func_9224: pointer — checked: func_9224 at $924F reads through it (hi byte of a zero-page pointer) |
| `gPointer_40` | 0x0040 | behavioural | func_87D3: pointer — checked: func_87D3 at $8943 reads through it (lo byte of a zero-page pointer) |
| `gPointer_42` | 0x0042 | behavioural | func_87D3: pointer — checked: func_87D3 at $8948 reads through it (lo byte of a zero-page pointer) |
| `gPointer_44` | 0x0044 | behavioural | func_7470: pointer — checked: func_7470 at $7491 reads through it (lo byte of a zero-page pointer) |
| `gPointer_46` | 0x0046 | behavioural | func_74AD: pointer — checked: func_74AD at $74DE reads through it (lo byte of a zero-page pointer) |
| `gPointer_4C` | 0x004C | behavioural | func_8B54: pointer — checked: func_8B54 at $8BAF reads through it (lo byte of a zero-page pointer) |
| `gPointer_5E` | 0x005E | behavioural | func_9224: pointer — checked: func_9224 at $924F reads through it (lo byte of a zero-page pointer) |
| `gRandomNumber` | 0x00A3 | anchored | func_9A06: its value loaded from RANDOM — checked: func_9A06 at $9A47: D_00A3's value loaded from RANDOM |
