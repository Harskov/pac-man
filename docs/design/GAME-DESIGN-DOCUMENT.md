# Pac-Man — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Pac-Man (Atari 5200) |
| **Version** | 1.2, 2026-12-26 |
| **Status** | Final |
| **Coverage** | 117 of 117 game functions matched; last name pass 2026-12-20T05:50:20Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-12-17 | Skeleton |
| 0.2 | 2026-12-17 | Records the opening maze, eight difficulty choices, scoring, contact tests and changes of turn on the Atari 5200. |
| 0.3 | 2026-12-19 | Covers the whole game: board progression, speeds, the ghosts' rules and schedule, bonuses, interludes, sounds and late-board behaviour |
| 1.0 | 2026-12-20 | All 117 functions are matched. One row for every board in the beat chart, the second player's first life, the pause during an interlude, the empty middle of the maze and more unused content |
| 1.1 | 2026-12-26 | Speeds, release times and the third ghost's target state the conditions they hold in; adds the 96 still frames of a lost life, the scores cleared after a game, the sound filter that Start can leave on, and the attract counter |
| 1.2 | 2026-12-26 | Three independent readers' 30 findings: the stick's diagonals, the third ghost's wrapped target, catches and release times, the contact at the last dot, the late boards and the credit's key count |

**Contents.** [1 About this document](#1-about-this-document) · [2 One-page design](#2-one-page-design) ·
[3 Game concept](#3-game-concept) · [4 Core gameplay](#4-core-gameplay) · [5 Player character and controls](#5-player-character-and-controls) ·
[6 Systems](#6-systems) · [7 Gameplay elements](#7-gameplay-elements) · [8 Bosses](#8-bosses) · [9 Story](#9-story) ·
[10 Level design](#10-level-design) · [11 User interface](#11-user-interface) · [12 Art direction](#12-art-direction) ·
[13 Audio](#13-audio) · [14 Technical summary](#14-technical-summary) · [15 Design analysis](#15-design-analysis) ·
[16 Open questions](#16-open-questions) · [17 References](#17-references)

---

## 1. About this document

This retrospective describes the design of the Atari 5200 cartridge for designers, porters and students. It covers the whole game: the selection screen, the one maze, the rules that change from board to board, the four ghosts and the three interludes.

Each claim uses one of four labels.

| Label | Meaning | Where it comes from |
|---|---|---|
| **Implemented** | The game does this. Unlabelled statements are at this level | The matched source and the original's records |
| **Stated** | The author's text says this; the code may or may not do it | The game's own text |
| **Derived** | Calculated from implemented values; nobody has measured it | Arithmetic shown with its inputs |
| **Inferred** | A reading of intent by the writer of this document | The layouts and the content order |

**Not play-tested.** A model of the processor ran the original cartridge one display frame at a time, and the counts of frames below were checked in it. The model ends a frame each time the code waits for the vertical blank, and it works out overlaps from the drawn shapes. It is not a console: it shows no television colours, plays no sound and cannot tell how the game feels.

**Derived.** Durations in seconds assume 60 frames per second and one pass of the game loop per frame. The code's own second counters count 60 passes (`func_985B`, `func_8F5F`).

Every function of the cartridge is matched, so each rule below can be read in `src/`. A board is one filling of the maze; board 1 is the first of the default game. The diagram is Mermaid source and has not been rendered. The document reproduces no artwork. It says where the game credits its author and gives no name.

**Companion pages.**

| Subject | Page |
|---|---|
| Boot, the main loop, a frame of play | [ARCHITECTURE.md](../ARCHITECTURE.md) |
| Moves, scoring and the ghosts' states in the code | [core.md](../core.md) |
| The sounds in the code | [audio.md](../audio.md) |
| Display, keypad, what a port replaces | [platform.md](../platform.md) |
| How the maze, the tables and the interludes are stored | [FORMATS.md](../../FORMATS.md) |
| Terms | [GLOSSARY.md](../GLOSSARY.md) |
| Each function's purpose | [functions.tsv](../functions.tsv) |

---

## 2. One-page design

Clear a maze of dots while four ghosts hunt you, each by its own rule, and use four large dots to turn on them for a few seconds.

| Question | Answer |
|---|---|
| What ends a board? | Taking all 256 small dots and all four large ones. |
| What ends the game? | Losing the last life. No final board exists. |
| What threatens Pac-Man? | Contact with a ghost that is not vulnerable. |
| What changes from board to board? | Speeds, the length of the vulnerable time, the ghosts' schedule and the bonus. The maze never changes. |
| How long is a ghost vulnerable? | 9.6 seconds on board 1, 1.4 seconds at the shortest. On board 17 and from board 19 on, the state does not end by itself. |
| How many play? | One, or two who alternate, each with their own maze, score and lives. |

```mermaid
flowchart TD
    A["Choose players and difficulty"] --> B["Start: the tune plays"]
    B --> D["Steer, take dots, avoid ghosts"]
    D --> E["Large dot: ghosts are vulnerable"]
    E --> F["Catch ghosts for rising awards"]
    F --> D
    D --> G["Last dot taken: the maze flashes"]
    G --> H["Interlude after boards 2, 5, 9, 13 and 17"]
    H --> C["Ready: the maze is full again"]
    G --> C
    C --> D
    D --> I["Touched by a ghost"]
    I --> J["A life is left: the dots stay taken"]
    J --> D
    I --> K["No life is left"]
    K --> A
```

**Pillars (Inferred).**

- **The hunter can be hunted.** The large dots reverse the roles for a time that differs from board to board, from 9.6 seconds down to 1.4, and on the last boards without an end.
- **Four pursuers, four rules.** The ghosts aim at different places, so a group closes in from several sides.
- **One maze, rising pressure.** The player learns one layout, and the numbers behind it change.

---

## 3. Game concept

### 3.1 Introduction

Pac-Man is a maze chase for one or two alternating players. A small dot pays 10 points. The first ghost caught after a large dot pays 200 and the fourth pays 1,600, so the points are in the detours and the progress is in the dots.

### 3.2 Description

You start below the centre of the maze, already moving left. You hold the stick toward the corridor you want, and Pac-Man takes it when he reaches the opening. A ghost is loose above the enclosure in the middle, and three more come out one after another. For the first seconds the ghosts head for the corners. Then they turn around and come for you. You reach a large dot, the ghosts turn blue and reverse, and you have a few seconds to catch them. Each one you catch freezes the game for a moment while the points show, and its eyes travel back to the enclosure. A bonus appears below the enclosure and leaves after seven and a half seconds. You slip through the passage at the side and come out on the other edge, while the ghosts behind you drop to about half their speed in it. You take the last dot, the maze flashes blue and white, and it fills again.

### 3.3 Key features

- Four ghosts with four targeting rules, a schedule that sends them to the corners and back, and speeds that rise as the dots run out.
- Eight bonuses worth 100 to 5,000 points, twice on each board.
- Three interludes between boards.
- Eight starting boards to choose from.
- Two players alternate, each with their own maze.

### 3.4 Genre, platform and audience

**Inferred.** A maze chase. The platform is the Atari 5200 with its analog stick and keypad; each player uses the stick of their own controller. The cartridge states no audience, and none is recorded.

---

## 4. Core gameplay

From moment to moment the player wants the next dot. A board asks for all 260 of them, and a game asks for the highest score, because the boards do not end.

| Stage | What happens | Source |
|---|---|---|
| Selection | The title, the player count, the starting symbol and the prompts. The screen waits for a key. | `func_8719` |
| Start | The message “READY!” and a tune of 256 frames. The characters appear at frame 160, and the first life leaves the reserve. | `func_87D3`, `func_8D2C` |
| Play | Pac-Man and the first ghost move at once, both to the left. | `func_7000`, `func_9972` |
| Life lost | The characters stand still for 96 frames, while the large dots go on blinking. Then the ghosts disappear and Pac-Man folds away. 355 frames after the contact he stands at the start again, with the “READY!” pause before he moves. The dots he took stay taken. | `func_8E56`, `func_8A33` |
| Board cleared | The characters stand still for 65 frames. Then the ghosts disappear and the maze flashes between white and blue. 187 frames after the last dot it is full again, unless an interlude comes first. | `func_8C3B` |
| Game over | “GAME OVER” below the enclosure for 256 frames, then the selection screen with the same choices. That screen writes 00 over the players' scores, so a final score that is not the high score can be read only until then. With two players the score of the one who finishes first stays while the other plays on. | `func_8A33`, `func_8719` |

**Derived.** The tune lasts 64 steps × 4 frames = 256 frames, 4.3 seconds. A lost life takes 355 ÷ 60 = 5.9 seconds, and the “READY!” pause after it 65 ÷ 60 = 1.1 seconds. The tune plays only at the start of a game; later starts have the pause alone. With two players the exchange of mazes adds 50 frames.

**Winning.** There is no win state. The board number the rules read is one byte, and after its highest value it returns to the first board's value.

**Losing.** A player has three lives, the one in play included, and one more at 10,000 points.

**Attract mode.** There is none. The selection screen does not change until a key is pressed: its routine has no timer, and it stayed the same through 3,000 frames in the model. The console may still shift the colours of an idle screen: the game writes the console's attract counter (`D_0004`) in every frame that is not paused or part of an interlude, but from the end of a game until the next Start or Reset it does not (§16).

---

## 5. Player character and controls

The stick asks for a direction and the maze decides when it is taken. Pac-Man has one form. What changes is his speed (§6.4) and whether a ghost he touches is vulnerable (§6.3).

| Control | When | Result |
|---|---|---|
| Stick | In play | Asks for a direction. Player one uses the first controller's stick, player two the second's. |
| Player key ($0A) | Selection | Switches between one and two players. |
| Game Level key ($0B) | Selection | Steps through the eight starting boards (§10.1). During the last “GAME OVER” this key and the player key do nothing. |
| Start ($0C) | Any time | Starts a new game, also from the middle of one or from a pause. |
| Pause ($0D) | From Start to the last “GAME OVER” | Stops the game and the sound, the start tune included. The same key continues. During an interlude the key does nothing. |
| Reset ($0E) | Any time | Returns to the selection screen and clears both choices. The high score stays. |

The codes are the values `KeyboardDeferredHandler` compares. A key counts only when at least 10 vertical blanks have passed since the last key of any kind, and an early key starts the wait again.

**Movement.**

- A stick axis counts as pushed below 64 and from 160 up. Between them it is centred (`func_7000`).
- With the stick centred Pac-Man keeps going. He stops only at a wall.
- He can reverse anywhere. He can turn only at the crossings listed in `D_9416`. The request is read each frame and not remembered, so the player must hold the stick until the crossing.
- On a diagonal the axis pushed further wins. For up-left and down-right the code compares the two readings directly. For up-right and down-left it mirrors one of them around 100, although the centred band of 64 to 159 has its middle near 112. So a stick pushed equally far from that middle on both axes asks for right on the up-right diagonal and for down on the down-left one.
- When the two are within about five units of each other, the request alternates from one frame to the next. Moving sideways at one step per frame, Pac-Man stands at a crossing for two frames, so both requests are tried. Moving up or down he stands there for one, so he takes the opening or passes it depending on the frame he arrives in.
- Each small dot stops him for one frame and each large dot for three (`D_0087`).

**Derived.** One step moves a character one eighth of a maze cell: a cell is 8 lines tall and 4 colour clocks wide, a vertical step is 1 line, and a horizontal step moves 1 clock every second time. At one step per frame Pac-Man crosses 60 ÷ 8 = 7.5 cells each second. In a row of dots he needs 8 + 1 = 9 frames for a cell.

---

## 6. Systems

Scoring pays for risk. The rest of this section is the set of numbers that decides how much risk there is.

### 6.1 Scoring

| Event | Points |
|---|---:|
| Small dot | 10 |
| Large dot | 50 |
| Ghosts caught after one large dot | 200, 400, 800, 1,600 |
| Bonus | 100 to 5,000 (§7) |
| 10,000 points, once for each player | One extra life |

**Derived.** The dots of a board pay 256 × 10 + 4 × 50 = 2,760 points. Catching all four ghosts after each large dot adds 4 × (200 + 400 + 800 + 1,600) = 12,000.

The award returns to 200 at each large dot. A score has six digits, and `func_935C` drops a carry out of the sixth. Every frame `func_8B23` compares both scores with the high score and copies a greater one. The high score survives Reset, and switching the console on clears it (`CartridgeStart`).

### 6.2 Lives and two players

A game starts with three lives; two are in reserve once the first is in play. The bottom line shows up to three reserves.

Two players alternate after every lost life while both have lives. The game stores one player's maze and loads the other's, so each finds their own dots as they left them. Each has their own board number, score, extra life and bonus count. When one player has lost the last life, “GAME OVER” shows for 49 frames and the other plays on alone.

The second player's first life begins when the first player has lost one. It therefore uses the long release times of a life after a loss (§6.5), and the second player never meets the short ones on the starting board.

### 6.3 The vulnerable time

A large dot makes every ghost vulnerable except those that are only eyes. Ghosts still waiting in the enclosure are included. The ghosts outside reverse, turn blue and slow down, and they choose the directions that lead away from Pac-Man. On board 17 and from board 19 on they turn white first. Near the end they switch between white and blue every 24 frames. On boards 5, 7, 8, 9, 12, 13, 15, 16 and 18 that is a single white period, then one blue frame. A second large dot starts the time again from the beginning.

Catching a ghost stops the characters while the points show for 33 frames where the two met. The vulnerable time and the ghosts' schedule stand still for 34, because the frame of the contact already skips them. The large dots go on blinking. The ghost's eyes then return to the enclosure at two steps per frame, and the ghost comes out again in its usual colour, dangerous while the others are still vulnerable.

| Board | Frames | Board | Frames | Board | Frames |
|---:|---:|---:|---:|---:|---:|
| 1 | 578 | 8 | 146 | 15 | 86 |
| 2 | 470 | 9 | 86 | 16 | 86 |
| 3 | 362 | 10 | 470 | 17 | no end |
| 4 | 254 | 11 | 194 | 18 | 86 |
| 5 | 146 | 12 | 86 | 19 and later | no end |
| 6 | 470 | 13 | 86 | | |
| 7 | 146 | 14 | 302 | | |

**Derived.** Frames = 60 × seconds + 24 × (last phase − 1) − 22. The seconds are the board's entry at `D_9AD4` offset $153 and the last phase its entry at offset $3D0. Board 1 has 6 and 11: 360 + 240 − 22 = 578. The table holds without a catch; each catch adds its 34 frames. It also holds only for a large dot taken while the ghosts are not switching colours. One taken while they switch lasts up to 23 frames longer, because the count of the running 24 frames is not set back.

On board 17 and from board 19 on both entries are zero. The code does not treat zero as “no effect”. It makes the ghosts vulnerable, then counts phases upward looking for phase zero. The count passes its highest value and returns to zero after 6,097 frames, and zero is also the value for “nothing is running”, so the routine stops without changing the ghosts back. Until then they switch between white and blue as if the time were about to end; after it they stay white, and the background tone returns although they can still be caught. They remain slow and catchable until they are caught, a life is lost or the board ends.

### 6.4 Speed

| Group | Boards | Pac-Man | Pac-Man, vulnerable time | Ghosts, by dots taken | Vulnerable ghosts | Ghosts in the passage |
|---|---|---:|---:|---|---:|---:|
| 1 | 1 | 1 | 8/7 | 14/15, 1, 16/15 | 1/2 | 1/2 |
| 2 | 2 to 4 | 8/7 | 6/5 | 16/15, 8/7, 6/5 | 2/3 | 1/2 |
| 3 | 5 to 21 | 4/3 | 6/5 | 6/5, 4/3, 4/3 | 2/3 | 1/2 |
| 4 | 22 and later | 8/7 | 8/7 | 6/5, 4/3, 4/3 | 1/2 | 1/2 |

**Derived.** The figures are steps per frame. `func_99D6` reads a signed entry n from the group's row of `D_9AD4` and `func_99E2` adds 16n + 1 to a byte each frame, or nothing when n is 0. Every time the byte overflows the character takes one step more, or one less when the entry is negative, and the byte starts again from 16n + 1. The second Pac-Man column holds while the vulnerable time counts its seconds, before the blue and white phases. Group 4's entry for it gives 6/5, but boards 22 to 256 have no seconds to count, so Pac-Man keeps 8/7 there.

- All the dangerous ghosts speed up together as the dots run out: on board 1 at 240 and at 250 dots of 260. The two numbers fall to 160 and 210 by board 15 (`func_9921`, `D_9954`; each board's pair is in §10.2). In groups 3 and 4 the second change has no effect, because its entry gives the same speed as the first.
- On board 1, until 240 dots are taken, Pac-Man outruns a ghost in an empty corridor (1 against 14/15) and is slower than it while he eats (8 steps in 9 frames). From 240 dots on the ghost is as fast as he is, and from 250 on faster. In groups 2 and 3 he is likewise faster than a ghost until the first dot count and as fast from there on; in group 2 the ghost is faster from the second count on. In group 4 every dangerous ghost outside the passage is always faster than he is.
- In group 3 a large dot slows Pac-Man down, from 4/3 to 6/5. On board 17 and from board 19 on the vulnerable time has no seconds to count, so his speed does not change.
- A board reached by clearing the one before it keeps that board's group until a life is lost. `func_8DBB` picks the group before `func_8C3B` raises the board number. So board 2 is played at board 1's speeds, then at its own after the first loss.

### 6.5 The ghosts

The ghosts follow a schedule of two modes. In the corner mode each heads for its own corner. In the chase mode each has its own target.

| Group | Corner | Chase | Corner | Chase | Corner | Chase | Corner | Chase |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 7 s | 20 s | 7 s | 20 s | 5 s | 20 s | 5 s | to the end |
| 2 | 7 s | 20 s | 7 s | 20 s | 5 s | to the end | | |
| 3 and 4 | 5 s | 20 s | 5 s | 20 s | 5 s | to the end | | |

The seconds are counts of 60 played frames (`func_985B`, `D_98B1`). The schedule starts again with every life and every board. It stops while points show and runs on during the vulnerable time. The dangerous ghosts reverse each time a chase begins. Vulnerable ghosts do not, and nothing marks the start of a corner period.

| Ghost | Colour value | Corner | Target in the chase |
|---|---|---|---|
| First | $44 | Upper right | Pac-Man. |
| Second | $4A | Upper left | A point 24 units ahead of Pac-Man. |
| Third | $D8 | Lower right | Past Pac-Man, worked out on each axis. When he is right of the ghost or below it, or level with it, the target is twice his position less the ghost's, plus 1. When that passes 255, it is a fixed limit: 190 across, the rightmost corridor, or 192 down, just above the lowest one. It may lie outside the maze. When he is left of the ghost or above it, the target is a fixed limit too: 42 across, the mouth of the passage, or 60 down, the row of the upper large dots. This holds only while his coordinate is at least half the ghost's. Below half, the one-byte sum wraps around, and the target is 256 more than the sum. The ghost then aims away from him while the two are less than 128 units apart on that axis, and at a point between them when they are further apart. |
| Fourth | $28 | Lower left | Pac-Man, when he is 80 units or more away on either axis. Closer than that, both targets are random values, new ones every eighth frame. |

**Derived.** 24 units are 24 ÷ 4 = 6 cells across or 24 ÷ 8 = 3 cells up or down. 80 units are 20 cells across or 10 cells up or down.

A ghost decides only at the crossings of `D_9416`. It never reverses there. It tries the axis on which the target is further away, then the other axis. If neither leads closer, it takes the first open turn in the order up, down, left, right, and goes straight on only when there is no turn (`func_97B4`). The distances are in units, and a cell is twice as tall as it is wide, so vertical distance counts double. Each ghost's target is renewed every eighth frame (`func_9A06`).

At four crossings a dangerous ghost never turns up: two above the enclosure and two in Pac-Man's starting row. A vulnerable ghost may.

**Leaving the enclosure.** The first ghost starts outside. The others wait inside, moving up and down, and leave in order. On the way out a ghost takes one step every fourth frame, also after it has been caught.

| Life begins | Second | Third | Fourth |
|---|---:|---:|---:|
| New game on board 1 | 1.3 s | 5.8 s | 9.0 s |
| New game on board 2 | 1.1 s | 2.9 s | 5.8 s |
| New game on board 3 or later | 1.1 s | 2.6 s | 2.9 s |
| After a lost life, any board | 4.3 s | 9.1 s | 12.3 s |

**Derived.** The seconds are the model's frame counts divided by 60: 80, 348 and 540; 64, 172 and 348; 64, 156 and 172; 259, 543 and 735. They run from the start of play until the ghost is outside. Each catch before that adds 32 or 36 frames, because a waiting ghost is moved only on every fourth frame. A large dot turns the waiting ghosts round, which moved the time by 16 frames in some of the cases tried and not at all in the others. A board reached by clearing another uses the row of the board just cleared. A lost life therefore buys the player time, most of all on the later boards.

### 6.6 Who can be hurt by what

| Threat | Pac-Man | Ghost |
|---|---|---|
| Dangerous ghost | Loses a life on contact | Unharmed |
| Vulnerable ghost, blue or white | Unharmed | Caught on contact with Pac-Man |
| Eyes on the way home | Unharmed, no contact is tested | Unharmed |
| Ghost inside the enclosure | Unharmed: he cannot get in. In the doorway the ghost already counts as a dangerous or vulnerable one. | As its state says |
| Walls, passage, bonus | Unharmed | Unharmed |

**What counts as contact.** On the passage row two characters touch when they are fewer than five units apart across. Otherwise the display hardware must report that both middle strips of Pac-Man overlap the ghost (`M1PL`, `M2PL`), and their heights must differ by fewer than five lines. Each frame tests the contacts before Pac-Man moves. A contact found in the frame in which he would take the last dot therefore costs the life, and the dot stays. One frame later the board already counts as cleared, and no contact is tested.

---

## 7. Gameplay elements

Every element is on the first board. Later boards change the bonus and the numbers, never the pieces.

| Element | First board | Count | Behaviour |
|---|---:|---:|---|
| Small dot | 1 | 256 | A short bar in the middle of its cell. It disappears when Pac-Man crosses the cell's centre. |
| Large dot | 1 | 4 | A cross-shaped block, shown for 8 frames and hidden for 8. It can be taken while hidden. |
| Ghost | 1 | 4 | A domed body with two eye openings and an uneven lower edge. The eye openings move with the direction. |
| Passage | 1 | 1 | Joins the left and right edges on the enclosure's row. Pac-Man and all four ghosts use it. |
| Enclosure | 1 | 1 | The ghosts' home, with a door in its upper wall. Pac-Man cannot enter. |
| Bonus | 1 | 2 per board | Stands below the enclosure and does not move. |

**The passage.** A character going left leaves at horizontal position 42 and arrives at 202; going right it leaves at 202 and arrives at 42 (`func_8B54`). Near both edges the routine cuts the figure away column by column, so it slides out of view. Dangerous and vulnerable ghosts move at half a step per frame in both arms of the passage. Pac-Man keeps his speed.

**The bonus** appears when 80 dots are taken and again at 160, large dots included (`func_9538`). It stays for 449 frames, Derived 7.5 seconds. Its time stands still while points show. A lost life removes it, and the same bonus does not return. Pac-Man takes it when the hardware reports that the second of his four strips from the left overlaps one of its colours, the one in `D_007E` (`M2PF`). On boards 3 and 4 only the stem has it, on 11 and 12 the foot, and from 13 on the head. Its value then stands in its place for 65 frames.

| Boards | Picture | Points |
|---|---|---:|
| 1 | Two round fruits on a joined stem | 100 |
| 2 | A berry with light spots | 300 |
| 3 and 4 | A round pale fruit with a short stem | 500 |
| 5 and 6 | A dark round fruit with a light spot | 700 |
| 7 and 8 | A green round fruit with a stem | 1,000 |
| 9 and 10 | Three green upright strokes, the outer two turned out at the foot | 2,000 |
| 11 and 12 | A pale dome with a dark foot, which reads as a bell | 3,000 |
| 13 and later | A dark head on a pale toothed shaft, which reads as a key | 5,000 |

The pictures follow `D_9AD4` offset $24D and the points offset $3F1. The cartridge does not name the pictures.

---

## 8. Bosses

Not applicable: the game has no set-piece encounter. The same four ghosts hunt on every board.

---

## 9. Story

The game tells no story in words. Three short interludes play between boards, each a joke in two halves. `func_7200` chooses them by the number of the board just cleared.

| After board | First half | Second half |
|---|---|---|
| 2 | A ghost chases Pac-Man from right to left. | A blue ghost flees from left to right, and a giant Pac-Man follows it. |
| 5 | A ghost follows Pac-Man to the left. Its lower corner stays behind and stretches, and the ghost slows to a stop. | The ghost stands with the corner torn off and a pale patch showing. It looks up, then down at the scrap on the ground. |
| 9, 13 and 17 | A ghost with a light zigzag line at its lower corner chases Pac-Man to the left. | A pale figure with large eyes crosses to the right and drags a red cloth behind it. |

**Derived.** A half loads a step of its tune every 5 frames and ends with the load of step 60: 59 × 5 + 1 = 296 frames. The second half after board 5 skips the first step and lasts 59 × 5 = 295 frames. A whole interlude took 594 or 595 frames in the model, 9.9 seconds. Nothing can skip one except Start, which begins a new game, and Reset.

**Inferred.** The zigzag line is a mended tear and the red cloth is the ghost's cover. The third interlude then continues the second. No other board below 256 has one.

---

## 10. Level design

The level unit is a board. All boards use one maze, so the design of a board is a row of numbers: speed group, vulnerable time, bonus, schedule, release times and the dot counts at which the ghosts speed up. This section comes from the routines that read those tables: `func_98CD` and `func_8DBB` for the speeds, `func_92C2` and `func_8F5F` for the vulnerable time, `func_9538` and `func_87D3` for the bonus, `func_985B`, `func_8E18` and `func_9921`.

### 10.1 Structure

The maze is 40 cells wide and 22 cells tall. The start routine `func_8391` unpacks it from `D_8000` and `func_9122` copies it whole for each new board. The enclosure is in the middle, the passage runs through its row, and the corridors are the same on the left and on the right.

Game Level offers eight starting boards: 1, 2, 3, 5, 7, 9, 11 and 13. Another press returns to 1. From any of them the boards go up by one. Both players start on the board chosen.

### 10.2 Beat chart

The goal is the same on every board: all 260 dots.

| Board | Speed group | Ghosts speed up at | Vulnerable time | Bonus | What is new | Story |
|---:|---:|---:|---:|---:|---|---|
| 1 | 1 | 240, 250 dots | 9.6 s | 100 | The slowest ghosts and the longest vulnerable time that ends | |
| 2 | 2 | 230, 245 | 7.8 s | 300 | Faster characters | Interlude 1 follows |
| 3 | 2 | 220, 240 | 6.0 s | 500 | The last ghost leaves the enclosure twice as early in a new game | |
| 4 | 2 | 220, 240 | 4.2 s | 500 | Only the vulnerable time changes | |
| 5 | 3 | 220, 240 | 2.4 s | 700 | The fastest Pac-Man, and shorter corner periods | Interlude 2 follows |
| 6 | 3 | 210, 235 | 7.8 s | 700 | The vulnerable time is long again | |
| 7 | 3 | 210, 235 | 2.4 s | 1,000 | A short vulnerable time again | |
| 8 | 3 | 210, 235 | 2.4 s | 1,000 | Nothing: the numbers of board 7 | |
| 9 | 3 | 200, 230 | 1.4 s | 2,000 | The first vulnerable time of 1.4 seconds | Interlude 3 follows |
| 10 | 3 | 200, 230 | 7.8 s | 2,000 | The last vulnerable time of 7.8 seconds | |
| 11 | 3 | 200, 230 | 3.2 s | 3,000 | A new bonus | |
| 12 | 3 | 180, 220 | 1.4 s | 3,000 | The ghosts speed up at 180 dots, 20 earlier than before | |
| 13 | 3 | 180, 220 | 1.4 s | 5,000 | The last new bonus | Interlude 3 again |
| 14 | 3 | 180, 220 | 5.0 s | 5,000 | The last long vulnerable time that ends | |
| 15 | 3 | 160, 210 | 1.4 s | 5,000 | The ghosts speed up as early as they ever do | |
| 16 | 3 | 160, 210 | 1.4 s | 5,000 | Nothing: the numbers of board 15 | |
| 17 | 3 | 160, 210 | no end | 5,000 | The vulnerable time does not end | Interlude 3, the last |
| 18 | 3 | 160, 210 | 1.4 s | 5,000 | The vulnerable time ends once more | |
| 19 to 21 | 3 | 160, 210 | no end | 5,000 | The vulnerable time does not end, from here on | |
| 22 and later | 4 | 160, 210 | no end | 5,000 | Pac-Man and the vulnerable ghosts are slower, the dangerous ghosts as before | |

**Derived.** The seconds are the frames of §6.3 divided by 60, for example 578 ÷ 60 = 9.6 and 86 ÷ 60 = 1.4. A speed group, and the schedule that goes with it, begins one board later than shown until a life is lost on the new board (§6.4). The release times of a cleared board are late by one board too (§6.5). In groups 3 and 4 the second of the two dot counts changes only the background tone. The last row holds up to board 256. The one-byte board number then starts again at board 1's value (§4).

### 10.3 Pacing

Pressure inside a board rises in three ways at once: the ghosts leave one by one, the corner periods run out, and the ghosts speed up as the dots run out. A lost life resets the first two and not the third.

Pressure between boards does not rise evenly. The vulnerable time falls for five boards, jumps back at 6, 10 and 14, and falls again. On board 17 and from board 19 on it has no end, so there the first large dot of a life removes most of the danger. **Inferred.** The jumps give the player a rest after each stretch of short ones.

### 10.4 Element schedule

| Board | Small dots | Large dots | Ghosts | Bonus |
|---:|---:|---:|---:|---|
| 1 | **256** | **4** | **4** | **100** |
| 2 | 256 | 4 | 4 | **300** |
| 3 | 256 | 4 | 4 | **500** |
| 5 | 256 | 4 | 4 | **700** |
| 7 | 256 | 4 | 4 | **1,000** |
| 9 | 256 | 4 | 4 | **2,000** |
| 11 | 256 | 4 | 4 | **3,000** |
| 13 and later | 256 | 4 | 4 | **5,000** |

### 10.5 Level seeds

**Every board.** Pac-Man enters below the enclosure, on the centre line of row 16, facing left, between two runs of dots. The first ghost enters on the centre line just above the enclosure. The large dots are in the outermost columns, two in row 3 and two in row 16. From row 7 to row 13 only two columns hold dots, the long upright corridors left and right of the middle. Apart from the dots in those two columns, the ground around the enclosure and the passage row are empty. The bonus stands on the centre line of row 12. The goal is all 260 dots.

**Derived.** Row = vertical position ÷ 8 − 4. Pac-Man's 164 gives 16.5, the middle of row 16.

**Inferred.** The lower large dots lie in the starting row, one at each end, so the first choice of a life is which side to run to. A wall cuts each off from the middle of the row, so Pac-Man has to leave the row to reach it. The upper two reward a player who leads the ghosts away from the enclosure. The empty ground in the middle pays nothing, so a player crosses it to escape or for the bonus.

---

## 11. User interface

The game has three screens: the selection screen, the maze and the stage of the interludes. The score lines stand at the top of all of them. On the selection screen only the high score still holds a value.

The sketch shows where things stand in the maze. It leaves out the walls.

```text
   1UP        HIGH SCORE        2UP
   score        score         score

   large dot               large dot
   passage    enclosure    passage
            message, bonus
   large dot    Pac-Man    large dot

   lives in reserve    bonus symbols
```

- **Selection.** The title in large letters, the player count, the prompt to change it, the bonus symbol of the starting board and the prompt to change that, then the prompt to start.
- **Scores.** The label above the active player's score blinks: 16 frames on, 16 off (`func_8D75`). With one player the second score is absent.
- **Message line.** “READY!” and “GAME OVER” stand where the bonus appears. A bonus never meets them.
- **Bottom line.** Reserve lives on the left, up to three. On the right one bonus symbol for each board from board 1 to the present one, the newest on the left. A game that starts on board 5 shows five at once. There is room for seven, so from board 8 on the oldest drop out.
- **Points.** The value of a caught ghost replaces the ghost and Pac-Man where they met.

A keypad sequence on the selection screen replaces the start prompt with a credit for the game's author (`func_9786`). The sequence is 7, 2, 2, 6, 2, 6, and the credit stays until the next key. A wrong sixth key shows it for a single frame. Once shown, it does not come back until a game has been started or Reset has been pressed. The routine counts every accepted key, also in play. So exactly six keys after the start of the last life, for example three pauses and continues, show the credit for one frame when the selection screen returns, and more than six lock the sequence until the next start or Reset.

---

## 12. Art direction

The picture is thin lines on black. Walls are double outlines with rounded corners and nothing inside, so the dots and the characters are the only solid shapes.

| Element | Treatment |
|---|---|
| Walls | One colour, $86. They alternate with $0C when a board is cleared. |
| Dots | One pale colour, $3A, for both sizes and the enclosure's door. |
| Pac-Man | A disc with a wedge that opens and closes while he moves, in four directions. Colour $2A. |
| Ghosts | One shape in four colours. The lower edge alternates between two patterns. |
| Vulnerable ghosts | The same body with eyes and a zigzag mouth, $84 or $0C. |
| Caught ghosts | Two eyes without a body. |
| Losing a life | The wedge opens upward, the disc folds down until it is flat, narrows to a small stub and bursts into short strokes. |
| Interludes | The same characters drawn larger, with two-coloured eyes, and one Pac-Man larger still. |

**Derived.** The values are what the game writes to the colour registers: the first digit is the hue and the second the brightness. Read on the usual chart, $44 is red, $4A pink, $D8 green, $28 orange, $86 and $84 blue, $2A and $3A orange to pale red, and $0C near white. The exact shade depends on the television.

The four missiles of the display hardware, side by side, draw Pac-Man, and the four players draw the ghosts. A display interrupt (`func_854F`) changes the colours between the maze and the bottom line, so the symbols there can use colours the maze lacks.

The table counts the cartridge's data blocks. A block can hold several kinds of data, and the cartridge has no list of pictures.

<!-- gdd:resource-summary -->
| Kind | Count | Frames |
|---|---:|---:|
| bytes | 7 |  |
| fill | 4 |  |
| header | 1 |  |
<!-- gdd:end -->

---

## 13. Audio

The game plays tunes at the start and in the interludes. During play one tone or another runs on channel 2, and it changes with the state of the game. The tones stop for a catch, a lost life, a cleared board and the “READY!” pause.

| Sound | Starts | What it does | Ends |
|---|---|---|---|
| Start tune | New game | Two voices, 64 steps of 4 frames. The second voice is at half the first one's volume. | With the tune |
| Background tone | Play, no vulnerable time running | Channel 2 sweeps down and up. The sweep becomes faster at each of the two dot counts of §6.4. | Another channel 2 sound replaces it |
| Vulnerable tone | Large dot | Channel 2 sweeps in larger steps. | When the timer ends, even if every ghost has been caught and is dangerous again |
| Eyes | A caught ghost on its way home | Channel 2 repeats a short fall of 11 frames. | The last pair of eyes reaches the door, before it goes down |
| Small dot | Each small dot except one that clears the board | Channel 1, 6 frames. Rising and falling versions take turns. | By itself |
| Bonus | Bonus taken | Channel 1 falls, holds and rises. | By itself |
| Caught ghost | Contact | Channels 1, 3 and 4 rise for 33 frames. All else is silent. | With the pause |
| Extra life | 10,000 points | Channel 4 strikes one note about eleven times, each dying away. | After 120 frames |
| Life lost | Contact | Silence for 96 frames, then channel 1 wobbles downward and ends with a quick rise. | Before the next life |
| Interlude tune | Each half of an interlude | Two voices, a step every 5 frames. The table holds 59 steps and the last one read is silent filler. | With the half |

**Derived.** The directions come from the dividers the game writes to AUDF1 to AUDF4: a larger divider is a lower pitch. The background divider moves between about $28 and $40 in steps of 2, 3 or 5, the vulnerable one between $40 and $90 in steps of $10. No sound was listened to.

**Which sound wins.** One channel 2 sound plays at a time, in the order eyes, vulnerable, background. A bonus is written to channel 1 after a dot in the same frame, so the bonus is heard. Pause silences all four channels.

---

## 14. Technical summary

| Subject | Summary |
|---|---|
| Cartridge | 16 KB on two chips, 6502C assembly. [Code map](../CODE-MAP.md), [FORMATS.md](../../FORMATS.md) |
| Display | Character modes for the maze, players for the ghosts, missiles for Pac-Man |
| Timing | One pass of the game loop for each vertical blank (`func_8497`) |
| Hardware used | Stick, keypad, four sound channels, overlap registers. [PLATFORM.md](../../PLATFORM.md) |
| Storage | None. The high score is in RAM |
| Code structure | [ARCHITECTURE.md](../ARCHITECTURE.md) |

---

## 15. Design analysis

### 15.1 Stated against implemented

| The screen says | The game does |
|---|---|
| **Stated.** The Game Level key changes the difficulty. | It changes the starting board. The vulnerable time does not fall with every press: board 11 gives 194 frames and board 9 gives 86. |
| **Stated.** The player key chooses the two-player game. | True. The prompt then offers one player, and the same key changes it back. |
| **Stated.** The Start key plays the game. | True. It also starts over, without asking, in the middle of a game. |

### 15.2 Content that exists but is not used

- `D_9AD4` holds 55 bytes from offset $106 to $13C that no traced code reads. They look like short lists of positions, most ended by $FF.
- `func_7000` writes 2 to `D_0086` when Pac-Man turns a corner. No traced code reads it.
- `D_754E` holds six interlude scenes of 22 bytes. `func_7200` loads five. The fourth, at offset $65, is never loaded, because the second half after board 5 goes on from the first half's picture.
- `D_754E` holds 710 zero bytes from offset $3EC, between the interludes' colours and their characters. No traced code reads them.
- `func_8391` writes `D_0025` at power-on and at Reset. No code reads it.
- `func_87D3` has a branch for a game that is over, but `func_8A33` selects the GAME OVER screen in the same frame, so the branch never runs. `func_8E18` has a branch that would give board 1 the long release times, and it never runs either, because the frame counter it tests has just been cleared.
- The first 4 KB of the cartridge image (`D_6000`) hold no data: every byte is $FF.
- The cartridge header holds the game's name and the year digits 82. The game's own code never reads the header.

### 15.3 Behaviours worth knowing

A port that wants to feel the same should keep the first group and decide about the second.

**Parts of the design**

- Eating costs time: one frame for each small dot.
- A key pressed too soon restarts the wait of 10 blanks.
- A diagonal on the stick asks for both directions in turn while the two axes are within about five units of each other.
- The schedule runs on during the vulnerable time and starts again with each life.
- The four crossings where dangerous ghosts never turn up.

**Probably not intended (Inferred)**

- On board 17 and from board 19 on one large dot removes the danger until a life is lost or the board ends, except from ghosts that are caught and return (§6.3).
- A newly reached board keeps the last board's speeds and schedule until a life is lost (§6.4).
- The third or fourth ghost can leave through the enclosure's walls. It happens when a caught ghost is on its way out again, another large dot is taken, and that vulnerable time ends first. A ghost still moving sideways goes out through the side wall into the passage row. A ghost already moving up goes through the roof and then travels the centre column, through walls and past the edges of the screen. The model showed both with a vulnerable time of 86 frames, and the roof also with 146.
- The third ghost's target treats the two directions differently, and its sum wraps around when Pac-Man's coordinate is less than half the ghost's (§6.5). With the ghost at 160 and Pac-Man at 60 across, the target is 216.
- The fourth ghost's two random targets differ in kind. The horizontal one is the random number itself, and the vertical one is the byte of the program's own code that the number picks.
- Start or Reset pressed while a catch's points show leaves `AUDCTL` at $84. Only the end of a catch (`func_905C`) clears that register, so the next game's tune and tones on channel 1 pass through a filter that the catch sound uses, until the next ghost has been caught.
- The keypad handler accepts Pause during an interlude, and the interlude runs on. `func_8DBB` then clears the request, so the next board starts without a pause.

**What the design does well (Inferred).** One maze carries the whole game because the numbers around it change. The sound tells the player that a vulnerable time is running without a look at the ghosts, though not which ghosts are still vulnerable. The corner periods and the reversals give a careful player moments to breathe.

**What a follow-up would address (Inferred).** The late boards need a proper “no vulnerable time” rule. The selection screen could show the board number: it shows only a symbol, and the steps between the symbols skip boards.

---

## 16. Open questions

| Question | Why it matters |
|---|---|
| Does any pass of the game loop take longer than one frame on the console? | The seconds in this document assume that none does. |
| How often do the overlap registers miss a near contact? | Outside the passage row they decide who is caught, and the model only imitates them. |
| What are the exact pitches and colours? | A port needs the console's clock rates and a television's colours, and the cartridge holds neither. |
| Does the ghost that leaves through a wall appear in real play? | It needs close timing. The model set that timing up by hand. |
| Do the colours of the selection screen shift when it is left alone after a game? | The game stops writing the console's attract counter then. What the console does with the counter is in its own program, which the cartridge does not hold. |
| Which controller's keypad does the console read in the second player's turn? | `func_8391` sets the console's switch register `CONSOL` once and the game never changes it with the player. What that selects is a fact of the console. |
| Was the endless vulnerable time noticed during development? | It separates a design choice from a slip. Nothing in the cartridge answers it. |

---

## 17. References

There is no formal industry standard for a GDD, and studios adapt the form to the project. This document combines the parts of
the established guidance that apply to a finished game.

| Used for | Source |
|---|---|
| Concept layout: introduction, second-person description, key features, genre, platform | Tim Ryan, [The Anatomy of a Design Document, Part 1](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-1-documentation-guidelines-for-the-game-concept-and-proposal), Gamasutra, 1999 |
| Functional layout: mechanics, elements, interface, art, sound, story, level diagram, asset revelation schedule, level seeds; a summary at the start of each section | Tim Ryan, [The Anatomy of a Design Document, Part 2](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-2-documentation-guidelines-for-the-functional-and-technical-specifications), Gamasutra, 1999 |
| The one-page design, the flow chart, the timing diagram and the matrix of relationships | Stone Librande, [One-Page Designs](https://www.stonetronix.com/gdc-2010/), GDC 2010 |
| The beat chart | Scott Rogers, *Level Up! The Guide to Great Video Game Design*, Wiley; Nick Filatov, [Beat-chart: game designer's best friend](https://www.gamedeveloper.com/design/beat-chart-game-designer-s-best-friend), 2015 |
| A design document as reference material: a table of contents, a summary before each section, no back-story tome, no overkill, kept current | Richard Rouse III, [Game Design: Theory & Practice, 2nd ed., chapter 19](https://www.gamedeveloper.com/design/game-design-theory-practice-second-edition-not-all-game-design-documents-are-created-equal-) (excerpt) |

**Evidence.** The matched source in `src/`: the [main routines](../../src/code_8386.s), the [stick](../../src/code_7000.s), the [interludes](../../src/code_7200.s), [scoring and crossings](../../src/code_92C2.s), the [ghosts' states](../../src/code_94B0.s), their [speed groups](../../src/code_98CD.s) and their [movement and targets](../../src/code_9972.s). The [asset manifest](../../assets/MANIFEST.json) and the [code map](../CODE-MAP.md) list the data blocks. The frame counts come from runs of the original cartridge in a processor model. Dollar signs mark hexadecimal values.
