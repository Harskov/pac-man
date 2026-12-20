# Architecture

Pac-Man is one 16 KB cartridge image. The source assembles it at $6000-$9FFF, as seven code units and twelve data blocks
([code map](CODE-MAP.md)). The first 4 KB (`D_6000`) are $FF throughout. The last 24 bytes (`D_9FE8`) are the header:
the name `PACMAN`, the year bytes and the start vector, which points at `CartridgeStart`. The cartridge holds no file
system and loads nothing later: the start routine unpacks the maze and the characters into RAM, and the rest is read
from the cartridge where it lies ([formats](../FORMATS.md)).

## Boot

1. `CartridgeStart` turns the interrupts off and clears the high score at `D_2039`-`D_203E`.
2. `func_8391` points the vertical blank vector at `VerticalBlankDeferredHandler` and the keypad vector at
   `KeyboardDeferredHandler`, sets up the display and sound chips, and clears its working RAM. It skips the high score, so
   the Reset key, which jumps to `func_8391`, keeps it.
3. `func_8391` then unpacks the maze into $0800, the game's characters into $3000 and the characters of the title into
   $1808.
4. It sets `D_0021` to 1, which selects the selection screen, and runs on into `func_8497`.

## The main loop

`func_8497` clears the per-game state and, when `D_0021` is 0, sets up the maze screen for a new game. It then loops
once per frame:

1. It waits until `VerticalBlankDeferredHandler` clears `D_004A`, and sets `D_004A` again.
2. While `D_0079` is set (pause), it silences the sound and goes back to step 1.
3. `func_8B23` compares each player's score with the high score and copies a greater one.
4. It adds 1 to the frame counter `D_00DE`. Blinking, the waiting ghosts and the ghosts' targets test its low bits.
5. With `D_0021` not 0 it calls `func_8719`, the selection screen. With `D_0021` at 0 it calls `func_87D3`, the game,
   and then `func_8B45`, which cuts the characters off at the screen's edges; `func_8B45` is left out while a ghost's
   points show.

Start, at any time, sets `D_0021` to 0 and jumps to `func_8497` out of the keypad interrupt. `func_8497` resets the stack
pointer, so nothing of the interrupted call is left.

## The states

`D_0021` says which screen is on:

| Value | Screen | Leaves it |
|---:|---|---|
| 0 | the game | `func_8A33` sets 3 when no life is left |
| 1 | the selection screen, to be built | `func_8719` builds it and sets 2 |
| 2, 4 | the selection screen | Start |
| 3 | GAME OVER stays for 255 frames | `func_8719` builds the selection screen and sets 4 |

Reset leads to 1 from any of them. In the game, `func_87D3` tests these variables in this order each frame and does the
first thing that applies:

| Test | What the frame does |
|---|---|
| `D_0024` is 2: a new game | shows READY! through `func_8CB1` and starts the tune |
| `D_0028` is set: the game is over | shows the player labels and nothing else; not reached, since `func_8A33` sets `D_0021` to 3 in the same call |
| `D_002E` is set: the board is cleared | calls `func_8C3B` |
| `D_0029` is 0: the tune | writes a step of the tune every fourth frame; at step 40 of 64 the characters appear (`func_8D2C`) |
| `D_002C` is 1: a life was lost | calls `func_8A33` |
| `D_002C` is 2 or more | counts `D_002D` down from 64, then clears the message line |
| `D_00CB` is set: a life is being lost | calls `func_8E56` (the stages and the sound) and `func_8F06` (the picture) |
| `D_00C3` is set: a ghost was just caught | calls `func_905C`, and nothing moves |
| none of them | play |

## A frame of play

`func_87D3` does the following in order; each function's own line is in [functions.tsv](functions.tsv).

1. `func_94F7` blinks the large dots, `func_95A8` moves the caught ghosts and the ghosts on their way out of the
   enclosure, and `func_9538` shows or removes the bonus.
2. It tests each ghost against Pac-Man. When both are on the row of the side passage, fewer than five positions between
   them is a contact. Otherwise a contact needs both collision registers, `M1PL` and `M2PL`, to report the ghost, and
   fewer than five lines between their heights. A dangerous ghost sets `D_00CB`. A vulnerable one is marked caught, and
   its points are drawn where the two met.
3. It tests the bonus: `M2PF` says that missile 2, a strip of Pac-Man, overlaps the colour `D_007E`.
4. Unless a life was just lost, it runs `func_8F5F` (the vulnerable time) and `func_985B` (the ghosts' schedule).
5. Unless a ghost was just caught, it steps the sounds, draws the ghosts (`func_96FC`) and Pac-Man (`func_917C`), reads
   the stick and moves Pac-Man (`func_7000`), and moves the ghosts (`func_9921`, every fourth frame `func_96AB`, then
   `func_9A06` and `func_9972` for each of the four).

The pictures are drawn before the characters move, so a frame shows the positions of the frame before it.

## From one board to the next

- **A dot.** `func_9224` runs after each step of Pac-Man. It counts a dot through `func_9277`, which sets `D_002E` at 260.
- **A cleared board.** `func_8C3B` steps through five stages in `D_002F`: it silences the sound, waits and removes the
  ghosts, flashes the walls, calls `func_7200`, and sets up the next board. `func_7200` plays an interlude after boards
  2, 5, 9, 13 and 17. It waits for the vertical blanks itself, so the main loop stands still until it returns. After
  every board it puts everything at its start through `func_8DBB`.
- **The board number** (`D_0038` for player one, `D_0039` for player two, 0 for board 1) rises only after `func_7200`.
  `func_8DBB` has chosen the speeds and the schedule by then, so a newly reached board keeps the previous board's until a
  life is lost.
- **A lost life.** `func_8A33` calls `func_8DBB` again and leaves the maze in RAM as it is, so the dots taken stay
  taken. In a two-player game it first saves the maze of one player and loads the other's.

## Where the state lives

| RAM | Contents |
|---|---|
| $0020-$0039 | the state of the screens and of the game; `D_0033` is the current player (0 or 1), and a byte pair such as `D_0034`/`D_0035` (lives) has one byte for each player |
| $003A-$003F, $0048-$0049 | for each player: the large dots left, the dots taken, the bonuses shown |
| $005E-$00FF | the state of a life, cleared by `func_8DBB` |
| $0800-$0B97 | the full maze as unpacked |
| $0C00-$0F97 | the maze on the screen, which is also the record of the dots left, and the bottom line |
| $1000, $1400 | the mazes of players one and two while the other plays |
| $2000-$204F | the two score lines |
| $2300-$27FF | the missile page and the four player pages |

Five-byte tables hold the characters, the ghosts at 0 to 3 and Pac-Man at 4, so that `func_98E3` and `func_93CF` serve
both: the vertical position at `D_0063`, the horizontal position at `gPlayer0HorizontalPosition` ($0068) and the
direction at `D_006D` (1 up, 2 down, 4 left, 8 right).

## Subsystems

The labels follow what a function touches: `audio` writes a sound register, `platform` writes a display register or is
an interrupt handler, and `core` does neither. `func_87D3` and `func_8497` run the game and carry the label of a
register they write.

- [audio](audio.md) — 14 function(s)
- [core](core.md) — 87 function(s)
- [platform](platform.md) — 16 function(s)

The rules that the player sees, and the numbers of each board, are in the [design
document](design/GAME-DESIGN-DOCUMENT.md); the registers the game uses are in [PLATFORM.md](../PLATFORM.md).
