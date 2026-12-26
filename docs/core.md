# core

The functions that write neither a sound nor a display register: the moves, the maze, the score, the selection screen and
the copying. The order in which they run is on the [architecture](ARCHITECTURE.md) page, and each one's purpose is in
[functions.tsv](functions.tsv), label `core`. The rules as a player meets them are in the
[design document](design/GAME-DESIGN-DOCUMENT.md).

## Functions

**Positions and steps.** A maze cell is 8 lines tall and 4 horizontal positions wide. `func_98E3` moves a character one
step: one line up or down, or one position left or right on every second call. So eight steps cross a cell in either
direction. How many steps a character takes in a frame comes from `func_99D6` and `func_99E2`. They add the speed's
amount to the character's byte at `D_008E`. An overflow gives one step more than the usual one, or none if the speed is
marked negative.

**Crossings.** `func_93CF` looks for a character's vertical and horizontal position in two lists of ten values. When both
are there, it returns the entry of the 10 by 10 table `D_9416`: one bit for each open direction (1 up, 2 down, 4 left, 8
right). Anywhere else it returns 0, and the character goes straight on. Four entries have bit 7 set, and a dangerous ghost
is not offered up at those.

**Pac-Man.** `func_7000` turns the stick's two readings into a wanted direction. Away from a crossing it accepts only a
reversal. At a crossing it takes the wanted direction if the table has it open; otherwise Pac-Man keeps his direction,
or stops when that is closed too. After each step `func_9224` checks whether he stands at the centre of a cell and reads
the character there from the screen. `D_0087` then makes him wait one frame for a small dot and three for a large one.

**Dots.** `func_9224` takes a small dot (character 1). `func_92C2` takes a large one: it knows the four places by their
positions and keeps one bit for each in `D_003A`, so a large dot can be taken while `func_94F7` has blinked it off the
screen. `func_9277` counts both and sets `D_002E` at 260.

**Score.** The score is kept as characters on the score lines. `func_935C` adds the six digits at `D_0072` to them in
decimal, writes blanks for leading zeros, and gives one extra life when the digit for 10,000 stops being blank.
`func_8B23` copies a greater score to the high score.

**The ghosts' states.** The byte at `gFlags_AC` holds a ghost's state:

| Value | State | Moved by |
|---|---|---|
| $00 | waits in the enclosure | `func_96AB`: `func_96DC` up and down while the time at `D_00A8` lasts, then out |
| $02 | in the maze, dangerous | `func_9972` |
| $04 | on its way out again after it was caught | `func_95A8`, on every fourth frame |
| $42 | caught, its eyes go to the door | `func_95A8` through `func_99B1` |
| $44 | caught, goes down to its place | `func_95A8` through `func_967B` |
| bit 7 added | vulnerable, in any of the first three states | as without it |

The way out is the same for all: `func_9667` and `func_9671` take the third and fourth ghost sideways to the centre
column, and `func_9633` takes a ghost up until it is above the door.

**How a ghost chooses.** `func_9A06` writes each ghost's target to `D_00A0` (horizontal) and `D_00A4` (vertical). While
`D_00E7` is 0 a dangerous ghost's target is its corner. While it is 1 the first ghost's target is Pac-Man, the second's
is a point 24 positions ahead of him, the third's is worked out from its own distance to him (when his coordinate is less
than half the ghost's, the one-byte sum wraps around), and the fourth's is
Pac-Man until it comes within 80 of him on both axes; then its horizontal target is a
number from `RANDOM`, and its vertical target is the byte of the program that this number picks. A vulnerable ghost's target is always Pac-Man. At a crossing `func_97B4` compares the distances on the two
axes. It takes the open direction that shortens the longer one, then the one that shortens the other, and otherwise the
first open turn in the order up, down, left, right; it goes straight on only when there is no turn. It never reverses.
For a vulnerable ghost it swaps toward and away.

**The schedule.** `func_985B` counts `D_00E1` up once every 60 calls and sets `D_00E7` at the times listed in `D_98B1`
for the speed group `D_00E6`. When a chase begins, it reverses the dangerous ghosts. `func_8DBB` clears the count, so
each life starts the schedule again.

**What the board number selects.** `D_0038` is 0 for board 1, and a table's last entry serves the boards after it.

| Chosen | Function | Table |
|---|---|---|
| the speed group, 0 to 3 | `func_98CD` | none: tests for 0, then compares with 4 and 21 |
| the seven speeds of the group | `func_8DBB` | `D_9AD4` |
| the waiting times of three ghosts | `func_8E18`, `func_8E44` | `D_9AD4+$14D` |
| the vulnerable time: its seconds, and its blue and white phases | `func_92C2`, `func_8F5F` (audio) | `D_9AD4+$153`, `D_9AD4+$3D0` |
| the dots taken at which the ghosts speed up, twice | `func_9921` | `D_9954` |
| the bonus symbol | `func_9538` | `D_9AD4+$24D` |
| the bonus points | `func_87D3` (audio) | `D_9AD4+$3F1` |

`func_8E18` has a branch that gives board 1 the longest waiting times when bit 7 of the frame counter `D_00DE` is set.
It is not taken: on both paths that reach `func_8E18`, `func_8DBB` has just cleared `D_00DE`.

**The side passage.** Its row is the one at vertical position $74. `func_8B45` finds the characters on it. `func_8B54`
clears the columns of a picture that lie past the edge, and moves a character that has left from position $CA to $2A or
back.

**The selection screen.** `func_8719` writes its texts from `D_9AD4`. `func_8696` and `func_86B2` write the score lines
for one or two players. `func_9786` follows the keys pressed: after 7, 2, 2, 6, 2, 6 it replaces the start prompt with
the credit for the game's author. `KeyboardDeferredHandler` counts every accepted key in `D_00F3`, also in play, and only
`func_9786` and `func_8DBB` set the count back.

**Lives, labels and messages.** `func_8D36` draws the reserve lives. `func_8D75` blinks the label of the player whose
turn it is. `func_8D6A` clears the message line, where READY! and GAME OVER appear.

**Copying.** `func_86CC` unpacks a character set and `func_8709`, `func_8702` and `func_8700` move its pointers.
`func_9122` copies the full maze to the screen; `func_9140` and `func_915E` save it for player one and two. `func_90FD`
clears the pages of the characters' pictures.

**Interlude figures.** `func_7411` to `func_74AD` time and copy the pictures for `func_7200` ([platform](platform.md)).

**Shared returns.** Several routines end in a single `rts` that other code branches to: `func_744A`, `func_74AC`,
`func_8708`, `func_8DBA`, `func_8F5E`, `func_90F1` and `func_928F`.

## What is not known

- `func_7000` sets `D_0086` to 2 when Pac-Man turns a corner, and `func_8391` writes `D_0025`. Nothing in the source
  reads either.
- The fourth ghost's random vertical target reads the program's own bytes from `CartridgeStart` on. The code does not say whether
  that was meant as a source of chance or stands for a table that was dropped.

## Evidence

- the compares and table reads named above, in `src/code_7000.s`, `src/code_92C2.s`, `src/code_94B0.s`, `src/code_98CD.s`
  and `src/code_9972.s`
- the count of 260: `func_9277` sets `D_002E` when the count's high byte is not 0 and its low byte is 4
- the key sequence: the seven bytes at the end of `func_9786`, $00, $07, $02, $02, $06, $02, $06
- the texts `PRESS 1-2 PLAYER`, `TO CHANGE DIFFICULTY` and `PRESS GAME LEVEL` that `func_8719` reads from `D_9AD4`
