# Formats

How the cartridge stores its maze, its characters, its tables and its interludes, and how the code reads them. Offsets are
hexadecimal and count from the start of the named data block.

## Save data

None: the cartridge has no writable storage. Every store in `src/` goes to RAM or to a hardware register
([PLATFORM.md](PLATFORM.md)). The high score is the six bytes at `D_2039` in RAM. `CartridgeStart` clears it at power-on.

## Level data

### The maze

All boards use one maze. It is packed in the 421 bytes from `D_8000+$1E1` to the end of that block. `func_8391` unpacks
it once, at power-on or Reset, to 920 bytes at $0800:

| Packed byte | Meaning | Bytes written |
|---|---|---:|
| $00-$7F | this character | 1 |
| $80-$BF, then a byte | the second byte, as often as the first byte's low seven bits plus one | 1 to 64 |
| $C0-$FE, then a byte | the first byte's low six bits, then the second byte's high four bits, then its low four bits | 3 |
| $FF | the end | 0 |

The 920 bytes are 23 rows of 40 characters: 22 rows of the maze, then one empty row for the bottom line. Character 0 is
empty, 1 a small dot (256 of them) and 2 a large dot (4: in rows 3 and 16, columns 3 and 36, counted from 0). The others
are walls.

`func_9122` copies the maze to $0C00, the memory that the display shows, whenever a board begins. The game keeps no
second record of the small dots: `func_9224` reads the character under Pac-Man there and writes 0 over it. It finds the
row through `D_9290`, which holds the low bytes of 25 row addresses and then their high bytes. With Pac-Man's vertical
position `D_0067` and horizontal position `gMissile3HorizontalPosition`, the row is the first divided by 8, less 4, and
the column the second divided by 4, less 11.

### The crossings

The characters do not steer by the walls. `D_9416` holds the open directions at 100 places: ten rows of ten bytes, 16
bytes apart (the last six of each row are 0). The bits are 1 up, 2 down, 4 left and 8 right. Bit 7, at four places,
hides "up" from a dangerous ghost. `D_9AD4+$F2` lists the ten vertical positions and `D_9AD4+$FC` the ten horizontal
ones.

### What changes from board to board

| Table | Entries | Contents |
|---|---|---|
| `D_9AD4+$0` | 7 rows of 4 speed groups | signed speeds: ghost in the passage, vulnerable ghost, dangerous ghost at three dot counts, Pac-Man, Pac-Man while the vulnerable time counts its seconds |
| `D_98B1` | 7 rows of 4 speed groups | the seconds at which the corner mode begins again (3 rows) and at which a chase begins (4 rows); $FF for never |
| `D_9954` | 2 rows of 15 boards | the dots taken at which the dangerous ghosts speed up |
| `D_9AD4+$14D` | 6 bytes | the waiting times of the fourth, third and second ghost; a set begins at byte 0, 1, 2 or 3 |
| `D_9AD4+$153` | 19 boards | the seconds of the vulnerable time |
| `D_9AD4+$3D0` | 19 boards | the number of the last blue or white phase after those seconds |
| `D_9AD4+$24D` | 13 boards | the first character of the bonus symbol |
| `D_9AD4+$3F1` | 13 boards, 2 bytes each | the bonus points: thousands, then hundreds |

A board beyond the end of a table uses its last entry. A speed is a number n from -8 to 8. For each frame `func_99E2`
adds 16n + 1 (n without its sign; nothing when n is 0) to the character's byte at `D_008E`. An overflow gives a second
step in that frame, or none if n is negative, and the byte starts again from 16n + 1.

## Asset formats

- bytes: 7 entries, 5,006 bytes (`assets/MANIFEST.json`): the blocks `D_754E` (the interludes), `D_8000`, `D_9290`,
  `D_9416`, `D_98B1`, `D_9954` and `D_9AD4`
- fill: 4 entries, 4,385 bytes (`assets/MANIFEST.json`): `D_6000` ($FF), `D_71A3`, `D_7FCC` and `D_9F58` (0)
- header: 1 entry, 24 bytes (`assets/MANIFEST.json`): `D_9FE8`, with the name `PACMAN`, the year bytes $58 $52 (`82`) and
  the start vector

### Character sets

A character is eight bytes, one for each pixel row. Two sets are packed and one is not:

| Set | Stored at | Unpacked to | Characters |
|---|---|---|---:|
| the game: walls, READY!, GAME OVER, bonus symbols, points | `D_8000+$3`, 478 bytes | $3000 | 101 |
| the title | `D_9AD4+$325`, 98 bytes, and 32 unpacked bytes at `D_9AD4+$387` | $1808 | 24 |
| the interludes | `D_754E+$6B2`, 736 bytes | used from the cartridge at $7C00 | 92 |

In a packed set each byte stands for one to four equal pixel rows: the low six bits choose one of the 63 bytes at
`D_9AD4+$2A1`, and the top two bits are the number of repeats less one. $FF ends the set (`func_86CC`). The
scores and most of the selection screen's texts use the BIOS's character set at $F800.

### Pictures of Pac-Man and the ghosts

These are strips of eight pixels, one byte for each line.

| Offset in `D_9AD4` | Bytes | Contents | Read by |
|---|---|---|---|
| $1C | 60 | six ghost pictures of 10 lines: up, down, left, right, vulnerable, eyes | `func_96FC` |
| $58 | 92 | Pac-Man closed, then two mouth steps for right, left, up and down | `func_917C`, through the five addresses at $D4 |
| $B4 | 16 | the first picture of his disappearance | `func_8F06` |
| $C4 | 3 | the order of the mouth steps | `func_917C` |
| $C6, $3E3 | 14 each | one line to change in each step of his disappearance, and which line | `func_8F06` |
| $166 | 16 | the last picture of his disappearance | `func_8F06` |
| $172 | 16 | the right half of the points for a ghost, the same for all four | `func_87D3` |
| $17E | 52 | the left half, four pictures of 16 lines that share their empty ends | `func_87D3`, through the four addresses at $22F |

### Other tables in `D_9AD4`

| Offset | Bytes | Contents | Read by |
|---|---|---|---|
| $DE | 20 | the positions, directions and other values at the start of a life, copied to $005E-$0071 | `func_8DBB` |
| $106 | 55 | not read by any code in the source | |
| $13D | 8 | the colours of the maze screen | `func_9117`, `func_8F5F`, `func_965B` |
| $145, $149 | 4 each | colours of the selection screen; colours the interrupt handlers set | `func_8665`, `func_8497` |
| $1AF, $1EF | 64 each | the start tune: dividers of channel 1 and of channel 2 | `func_87D3` |
| $237, $23E | 7 each | dividers of the dot sound, six used in each | `func_90C8` |
| $245 | 8 | the four ghosts' corners: horizontal and vertical position | `func_9A06` |
| $24D-$26B | 31 | the symbols by board, then the same downward for the bottom line, where two of them have other characters | `func_9538`, `func_8CB1` |
| $26C, $294 | 40, 13 | eight sets of five characters for the bonus points, and the set for each board | `func_87D3` |
| $2E0 | 10 | HIGH SCORE | `func_8391` |
| $2EA | 5 | the character set for each part of the selection screen | `func_85A2` |
| $2EF, $303, $450 | 20, 16, 52 | the selection screen's texts | `func_8719` |
| $317 | 14 | the symbol for each starting board | `func_8719` |
| $3A7, $3B7 | 16 each | the credit for the game's author | `func_9786` |
| $3C7 | 9 | the opposite of each direction | `func_92C2`, `func_985B` |
| $40B | 34 | the display list of the selection screen | `func_8665` |
| $42D | 35 | the display list of the maze screen: two score lines at $2000, 23 lines of 40 characters at $0C00 | `func_8497`, `func_7200` |

The texts are in the codes of the BIOS's character set (0 a space, $10 the digit 0, $21 the letter A), some with their
colour in the top two bits.

### The interludes

| Offset in `D_754E` | Bytes | Contents | Read by |
|---|---|---|---|
| $0 | 29 | the display list: two score lines, then three lines of characters that scroll sideways | `func_7200` |
| $1D | 6 | where each scene's record ends | `func_7200` |
| $23 | 132 | six scene records of 22 bytes; the fourth is not read, since that scene goes on from the one before | `func_7200` |
| $A7 | 25 | a record that replaces the third scene's when its picture has scrolled 19 characters: the ghost slows down | `func_7200` |
| $C0, $CC | 12, 8 | addresses of the pictures drawn with players: the small figure, the large one | `func_74AD` |
| $D4 | 465 | those pictures: three of 2 strips by 19 lines, three of 3 strips by 39 lines | `func_74AD` |
| $2A5 | 303 | the pictures made of characters, three bytes for each column, from the top line down | `func_7470` |
| $3D4 | 24 | four colours for each of the six scenes | `func_751C` |
| $3EC | 710 | zeros that no code reads | |
| $6B2 | 736 | the character set, at $7C00 | the display, through `CHBASE` |
| $992 | 236 | the tune: 59 steps of divider and control byte for channel 1, then for channel 2 | `func_73E3` |

A scene record is copied to $2300. By offset: 0 the scroll direction's mask, 1 a flag that chooses the column at which
the character figure is written, 2 the step that is added to or taken from a position, 3 and 4 the speeds of the two
figures, 5 and 6 the speeds of their animations, 7 and 8 the timers of those, 9 and $A the picture each figure is at, $B
and $C how many pictures each has, $D and $E the frames at which each figure starts, $F the columns of the character
figure, $10 and $11 the strips and lines of the player figure, $12 and $13 its horizontal and vertical position, and $14
the address of the character figure's pictures.

## Evidence

- `func_8391` unpacks the maze (the loop at `@L_842A`) and calls `func_86CC` for the two character sets
  (`src/code_8386.s`)
- `func_93CF` reads the crossings with `lda D_9416,y` (`src/code_92C2.s`)
- `func_99E2` holds the nine speed steps after its `rts`: $00, $11, $21 up to $81 (`src/code_9972.s`)
- `func_7200` copies a scene record with `lda D_754E+$23,y` (`src/code_7200.s`)
- the data blocks and their sizes are in `assets/MANIFEST.json`
