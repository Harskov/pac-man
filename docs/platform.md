# platform

The functions that write a display register or that the BIOS enters through an interrupt vector. Every register and the
functions that use it are in [PLATFORM.md](../PLATFORM.md); the order in which the main loop calls things is on the
[architecture](ARCHITECTURE.md) page.

## Functions

**Start and main loop.** `CartridgeStart` and `func_8391` run at power-on, and `func_8391` again on Reset. `func_8497`
is the start of a game and the main loop. `func_8650` points the display at a display list of three blank instructions
while a screen is set up.

**Interrupts.** The BIOS enters `VerticalBlankDeferredHandler` through `VVBLKD` and `KeyboardDeferredHandler` through
`VKYBDF`. The keypad handler acts on five codes:

| Code | When | What it does |
|---|---|---|
| $0A | on the selection screen | switches `D_0022` between one player (0) and two (1) |
| $0B | on the selection screen | steps the starting board `D_0023` through 0, 1, 2, 4, 6, 8, 10 and 12 |
| $0C | at any time | starts a new game |
| $0D | in a game | flips the pause flag `D_0079` |
| $0E | at any time | jumps to `func_8391` |

The selection screen's prompts say what three of them are for: `PRESS 1-2 PLAYER`, `PRESS GAME LEVEL`, `PRESS START`. A
key counts only when `D_004B` shows at least 10 vertical blanks since the last one, and a key that comes too soon
restarts the count.

**The attract counter.** `func_8497` stores a value from $47 to $4D in `D_0004`, the BIOS's attract mode counter, in every frame of
its loop that is not paused while `D_0028` is 0 (`func_7200` has a loop of its own, so an interlude leaves it alone). `func_8A33` sets `D_0028` at the end of a game, and only a new game or Reset clears it, so
the selection screen after a game leaves the counter to the BIOS.

**Display list interrupts.** `VDSLST` holds one of three handlers, one for each screen. `D_0020` counts the interrupts
of a frame.

| Handler | Screen | What it changes down the screen |
|---|---|---|
| `func_854F` | the maze | the character set from the BIOS's to $3000, with `COLPF1` and `COLPF2` for the maze; then `COLPF1`, `COLPF0` and `COLPF3` for the bottom line; then four colours to 0 |
| `func_85A2` | the selection screen | the character set: $1800 (the title), $F800 (the BIOS's), $3000 (the symbol), $F800, $3000 |
| `func_751C` | an interlude | the character set to $7C00, in the cartridge; the colours of the scene |

**Drawing the characters.** GTIA's four players draw the ghosts (`func_96FC`) and its four missiles, two positions
apart, draw Pac-Man (`func_917C`). `PRIOR` $11 gives all four missiles the colour of `COLPF3`. Both functions build a
16-line picture in RAM ($0410 and $0400) and copy it to the character's height in its page at $2300-$27FF. A character
moves at most two lines a frame, so clearing two lines above and below the picture (`func_920F`) removes the last one.

**Lives, boards and interludes.** `func_8A33` follows a lost life and `func_8C3B` a cleared board. Both are called once
per frame and keep the stage they have reached in a variable (`D_002B`, `D_002F`). `func_7200` plays the interludes. An
interlude has one figure made of characters, which `func_741D` scrolls across the screen with `HSCROL` and the line
addresses in its display list at `D_0480`, and one figure made of players 1 to 3, which `func_74F7` moves. Each has its
own speed and its own animation ([formats](../FORMATS.md#the-interludes)).

## What a port replaces

The game calls no BIOS routine. It relies on the BIOS for its interrupt vectors, for the character set at $F800, and for
copying the RAM shadows at $0005-$000F to the display registers and the stick readings into $0011-$0014. A port supplies
these, a character display whose character set can change between two lines, eight movable strips with collision flags
between them and the background, and four sound channels.

## Evidence

- the stores to `VVBLKD`, `VKYBDF`, `PMBASE` and `PRIOR` in `func_8391` and `func_8497` (`src/code_8386.s`)
- the key compares `cmp #$0A` to `cmp #$0E` in `KeyboardDeferredHandler`
- the prompts at `D_9AD4+$45B`, `D_9AD4+$46B` and `D_9AD4+$303`, which `func_8719` copies to the screen
- the header `src/data/D_9FE8.s`, whose start vector is `CartridgeStart`
