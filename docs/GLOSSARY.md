# Glossary

The cartridge keeps no identifiers. The first rows are words the game shows; the rest are the terms these pages use for
what the code does.

| Term | Meaning | Evidence |
|---|---|---|
| 1UP, 2UP | the labels above the two players' scores; the current player's blinks | `func_8DAB` and `func_8D93` load their characters |
| HIGH SCORE | the label between them; the score below it is the greatest since power-on | `func_8391` copies the text from `D_9AD4+$2E0`; `func_8B23` |
| READY! | the message before play begins, drawn with the game's own characters $22 to $2B | `func_8CB1` |
| GAME OVER | the message when a player has lost the last life, characters $2C to $39 | `func_8A33` |
| GAME LEVEL | the key that steps the starting board; the prompt calls it the difficulty | `D_9AD4+$46B`, `KeyboardDeferredHandler` |
| board | one full maze to clear. `D_0038` and `D_0039` hold each player's board number, 0 for board 1 | `func_8C3B`, `func_98CD` |
| speed group | one of four rows of speeds and schedule times, chosen from the board number into `D_00E6` | `func_98CD`, `func_8DBB`, `func_985B` |
| small dot, large dot | the characters 1 and 2 in the maze; 256 and 4 of them | `func_9224`, `func_92C2` |
| vulnerable | the state a large dot puts the ghosts in: bit 7 of the ghost's byte at `gFlags_AC` | `func_92C2`, `func_8F5F` |
| caught | the state of a ghost that Pac-Man has touched while it was vulnerable: bit 6 of the same byte; only its eyes are drawn | `func_87D3`, `func_96FC` |
| points | the value shown where a ghost was caught or a bonus taken | `func_87D3` |
| corner, chase | the two modes of the ghosts' schedule: `D_00E7` at 0 and at 1 | `func_985B`, `func_9A06` |
| target | the position a ghost steers toward: `D_00A0` and `D_00A4`, one byte for each ghost | `func_9A06`, `func_97B4` |
| crossing | a position at which a direction can be chosen, an entry of `D_9416` that is not 0 | `func_93CF` |
| enclosure, door | the ghosts' home in the middle of the maze, and the place in its upper wall that they pass | `func_96AB`, `func_9633` |
| side passage | the row at vertical position $74 that joins the two edges of the screen | `func_8B45`, `func_8B54` |
| bonus | the symbol that appears below the enclosure at 80 and 160 dots | `func_9538` |
| message line | the 14 characters at `D_0DED`, below the enclosure: READY!, GAME OVER, the bonus and its points | `func_8D6A`, `func_8CB1`, `func_9538` |
| bottom line | the line at $0F70, below the maze: the reserve lives and the board symbols | `func_8D36`, `func_8CB1` |
| interlude, scene | one of three short pictures between boards, each of two scenes counted in `D_04C0` | `func_7200` |
| divider | the value in an AUDF register: a larger one is a lower tone | [audio](audio.md) |
| display list | the list of instructions by which the ANTIC chip builds the picture | `func_8650`, `D_9AD4+$42D` |
| display list interrupt | an interrupt ANTIC raises at a marked line of the picture; the BIOS jumps through `VDSLST` | `func_854F`, [PLATFORM.md](../PLATFORM.md) |
| deferred vertical blank | the interrupt handler the BIOS runs once per frame through `VVBLKD` | `VerticalBlankDeferredHandler` |
| players, missiles | the eight movable strips of the GTIA chip; the four players draw the ghosts, the four missiles Pac-Man | `func_96FC`, `func_917C` |
| systematic name | a name that says only where something is: `func_<address>` for code, `D_<address>` for data and RAM | `include/ram.inc` |
| checked name | a name that a fact of the code supports, listed with that fact in `docs/NAMES.md`, such as `gMissile3HorizontalPosition` for the value written to HPOSM3 | `include/ram.inc` |
