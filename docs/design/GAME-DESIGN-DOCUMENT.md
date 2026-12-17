# Pac-Man — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Pac-Man (Atari 5200) |
| **Version** | 0.2, 2026-12-17 |
| **Status** | Draft |
| **Coverage** | 18 of 117 game functions matched; last name pass 2026-10-30T14:08:21Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-12-17 | Skeleton |
| 0.2 | 2026-12-17 | Records the opening maze, eight difficulty choices, scoring, contact tests and changes of turn on the Atari 5200. |

**Contents.** [1 About this document](#1-about-this-document) · [2 One-page design](#2-one-page-design) ·
[3 Game concept](#3-game-concept) · [4 Core gameplay](#4-core-gameplay) · [5 Player character and controls](#5-player-character-and-controls) ·
[6 Systems](#6-systems) · [7 Gameplay elements](#7-gameplay-elements) · [8 Bosses](#8-bosses) · [9 Story](#9-story) ·
[10 Level design](#10-level-design) · [11 User interface](#11-user-interface) · [12 Art direction](#12-art-direction) ·
[13 Audio](#13-audio) · [14 Technical summary](#14-technical-summary) · [15 Design analysis](#15-design-analysis) ·
[16 Open questions](#16-open-questions) · [17 References](#17-references)

---

## 1. About this document

This retrospective describes the Atari 5200 cartridge for designers, porters and students. It covers the starting choices, the opening maze and selected changes of turn. The evidence is strongest for the controls and the initial display.

Each claim uses one of four labels.

| Label | Meaning | Where it comes from |
|---|---|---|
| **Implemented** | The game does this. Unlabelled statements are at this level | The matched source and the original's records |
| **Stated** | The author's text says this; the code may or may not do it | The game's own text |
| **Derived** | Calculated from implemented values; nobody has measured it | Arithmetic shown with its inputs |
| **Inferred** | A reading of intent by the writer of this document | The layouts and the content order |

**Not play-tested.** A 6502 model ran individual routines from the original cartridge. It supplied no automatic interrupts or live collision signals. The opening tests released display waits explicitly. The pickup and contact tests placed characters at chosen coordinates. Their results describe those cases only. They establish neither a route nor a real-time duration.

The two source files in §17 contain the matched routines discussed here. Where a function still has a reference line, its name identifies an address in the original cartridge. Results for those functions are observations of memory and register values in the model. This draft leaves later screens and production history open. The diagram is unrendered Mermaid source. The document reproduces no artwork.

**Companion pages.**

| Subject | Page |
|---|---|
| Boot, code structure | ARCHITECTURE.md (not written yet) |
| Terms | GLOSSARY.md (not written yet) |
| Each function's purpose | functions.tsv (not written yet) |

---

## 2. One-page design

A large dot changes the decision at the next junction. Pac-Man can turn back toward a ghost and score more by catching several before the effect ends.

| Question | Answer |
|---|---|
| What ends the opening maze? | Collect 256 small dots and four large ones. |
| What threatens a turn? | Contact with a dangerous ghost. The centre tunnel also lets Pac-Man cross between edges. |
| What changes between players? | The game restores each player's own remaining dots and keeps separate scores and reserves. |
| What changes with the starting choice? | All eight selections open on the same maze. The large-dot timer varies, even between adjacent choices. |

```mermaid
flowchart TD
    A["Choose players and difficulty"] --> B["Start"]
    B --> C["Ready"]
    C --> D["Steer through the maze"]
    D --> E["Large dot"]
    E --> F["Catch vulnerable ghosts or keep collecting"]
    F --> D
    D --> G["Last dot"]
    G --> H["Refill the maze"]
    H --> C
    D --> I["Dangerous contact"]
    I --> J["Another turn available"]
    J --> C
    I --> K["No turns left"]
    K --> A
```

The diagram follows the opening maze and the tested turn changes. Sections 6 and 10 give the limits of those tests.

**Inferred.** The design rewards planning two moves ahead. Waiting to take a large dot can bring several ghosts within reach, but it leaves the approach dangerous. Separate mazes let two players compare routes without giving the second player an already depleted board.

---

## 3. Game concept

### 3.1 Introduction

The score rewards a detour. One small dot pays 10 points. The first ghost caught after a large dot pays 200. Clearing the maze still depends on the dots.

### 3.2 Description

You choose one or two players and a starting difficulty. You start below the centre of the maze, between two runs of small dots. You can cross from one edge to the other through the middle passage. Take a large dot and you can catch a vulnerable ghost. If you lose a turn and the other player has a turn left, they play on their own board.

### 3.3 Key features

- Four large dots sit near the sides, two above the centre passage and two below it.
- Consecutive captures pay more within the same large-dot effect.
- The score band stays above the playfield when the screen changes from selection to play.

### 3.4 Genre, platform and audience

**Inferred.** The maze, pursuing characters and score awards make this a maze chase. The Atari 5200 cartridge offers one- and two-player settings. The cartridge text gives no target age or intended audience.

---

## 4. Core gameplay

The immediate goal is to take dots without losing the current turn. The longer goal is to clear the screen and carry the score forward.

| Stage | What changes | Evidence |
|---|---|---|
| Selection | The initial menu offers one player. The alternate choice switches between one and two. | Menu fields at $1C54 and $1C8D after `func_8719` |
| Start | The game copies the difficulty into two slots and sets up the play display. A ready message appears below the central enclosure. | `func_8497`, $0038–$0039 and $0DEF–$0DF8 |
| Opening | The player has three turns including the first. The reserve count falls from three to two as the first character enters. | Initialisation and opening calls to `func_87D3` |
| Clear | The pickup count reaches 260. The first transition advances the screen index from zero to one and restores both sizes of dot. | `func_9277` and `func_8C3B`, default start |
| Loss | A dangerous contact interrupts play. With a reserve, the lone player returns to the partly cleared maze. Two players alternate while both have turns. | Forced contacts through `func_87D3` and turn changes through `func_8A33` |
| Game over | The central message changes to “GAME OVER”. After the end delay the selection screen returns with the same player count. | One- and two-player tests without extra turns, $0DED and $1C54 |

The cartridge enters selection after startup. The menu routine refreshes the prompts when called again in selection state 2. No automatic demonstration appeared in the sampled calls.

Not yet evidenced: a full idle sequence, the last reachable screen and any final win state need a longer trace of menu and progression code.

---

## 5. Player character and controls

The stick requests a direction. The keypad changes settings or interrupts play. A requested turn and an actual move are separate events.

| Control | Condition | Result |
|---|---|---|
| Player selector ($0A) | Selection state 2 or 4 | Toggle one or two players. |
| Game Level ($0B) | Selection state 2 or 4 | Advance through the choices in §10. |
| Start ($0C) | Accepted keypad event | Enter game setup, including from pause. |
| Pause ($0D) | Play state zero | Toggle the pause flag. The paused loop skips the play update. |
| Reset ($0E) | Accepted keypad event | Return through initialisation while retaining the high-score field. |

The numbers are handler inputs at `func_85E5`. The menu wording and the effects identify the controls. Physical keypad wiring was not tested. The two selectors require a nonzero even state. The first startup state is 1, so neither selector acts before the menu advances.

**Derived.** The minimum gap is 10 vertical blanks. The handler clears the counter even on rejection, `func_85D1` adds one per blank up to 128, and the next call needs at least 10. An early repeat therefore postpones acceptance.

| Stick input, other axis centred | Below 64 | 64 through 159 | 160 or above |
|---|---|---|---|
| Horizontal | Left | No horizontal request | Right |
| Vertical | Up | No vertical request | Down |

The boundary samples at 63, 64, 159 and 160 used 112 on the other axis. The first player uses the axis readings at $11 and $12. The second pair starts at $13. The original routine at `func_7000` selects the pair. Direction codes in `func_98E3` change the corresponding coordinate.

Not yet evidenced: diagonal priority, corner timing and movement rates need the complete movement and passage tests.

---

## 6. Systems

The score and remaining dots belong to a player. The high score survives an in-game reset.

### 6.1 Scoring and extra turns

| Event | Award | Observation |
|---|---:|---|
| Small dot | 10 | The first pickup changes the score from zero to 10. |
| Large dot | 50 | The first large dot after all small dots raises 2,560 to 2,610. |
| Four captures under one effect | 200, 400, 800, 1,600 | Starting with the 50-point dot, the running scores are 250, 650, 1,450 and 3,050. |

**Derived.** A board's dots alone pay 256 × 10 + 4 × 50 = 2,760 points. The direct pickup test ended at that score.

The score routine at `func_935C` awards a reserve when the ten-thousands position first fills. A controlled change from 9,990 to 10,000 increased the first player's reserves from two to three. A second change from 19,990 to 20,000 left three. The routine keeps a separate award flag for each player.

The frame loop checks both six-place score fields. A score of 2,760 copied to $2039–$203E survived Reset. Cartridge entry `func_8386` clears those six bytes. Reset enters `func_8391` after that clear and skips them in its own loop.

### 6.2 Separate turns

In the two-player test, player one took a dot and lost a turn. Player two saw the dot in place. On the next exchange the same cell was empty for player one. The active board starts at $0C00. The two stored boards start at $1000 and $1400. See `func_8497` and the transfers at `func_8A33`.

### 6.3 Large dots and contact

A large dot removes one of four available pickups and changes the state of eligible ghosts. In the opening tests the timer first counts down, then the colour values alternate before the effect ends. A captured ghost has its own state. The collision loop skips that state even while other ghosts remain vulnerable.

### 6.4 Who can be hurt by what

| Threat | Pac-Man in ordinary play | Pac-Man after a large dot | Paused |
|---|---|---|---|
| Dangerous ghost | Pac-Man loses the turn | Still dangerous if its own state is ordinary | No play update |
| Vulnerable ghost | The ghost state determines the outcome | Pac-Man captures it and scores | No play update |
| Already captured ghost in state $42 | Contact skipped | Contact skipped | No play update |

The routine tests each ghost separately. The columns describe the rule if the indicated states meet. They do not establish that every combination occurs. In a controlled centre-passage test with both vertical coordinates at 116, a horizontal gap of four coordinate units triggered contact for states $02 and $82. A gap of five did not. State $42 skipped both. Elsewhere the cartridge also reads two hardware collision registers, `M1PL` and `M2PL`. The model supplied no hardware hits.

---

## 7. Gameplay elements

The opening screen makes the outer lanes rich in dots and leaves a clear space around the central enclosure.

| Element | First observed | Count or extent | Behaviour |
|---|---|---|---|
| Small dots | Opening maze | 256 | Disappear as collected. Each advances the clear counter. |
| Large dots | Opening maze | 4 | Blink while available. A collected dot stays absent when the others reappear. |
| Ghosts | Opening | 4 state slots | Each has a position, direction and contact state. |
| Side passage | Opening maze | One connected pair of edges | On the middle row, moving left at horizontal position 42 transfers Pac-Man to 202. Moving right at 202 transfers him to 42. |

The passage test calls `func_8B45`. The large-dot display at `func_94F7` clears all four cells on one phase and redraws only those still marked available on the other. The large-dot test uses position and the availability bits even while the dot is invisible.

Not yet evidenced: the complete bonus schedule and individual ghost pursuit rules need the movement, targeting and playfield-contact routines.

---

## 8. Bosses

Not yet evidenced: the later screen transitions need checking for distinct encounters. The opening observations cover the four ghost slots.

---

## 9. Story

The decoded prompts explain how to start. The ready and end messages announce changes of play. None of those lines tells a story.

Not yet evidenced: the complete sequence of interludes and what each depicts require the display changes and animation data used by `func_7200`.

---

## 10. Level design

The opening maze stays the same across the eight choices. The time available to catch ghosts changes, and the shortest effect does not occur only at the last choice.

### 10.1 Structure

The unit here is one screen. A difficulty setting selects a starting index. It does not count the number of screens in the game.

Startup in [code_8386.s](../../src/code_8386.s) unpacks the maze from `D_8000` at offset $1E1 into $0800. The display list at `D_9AD4` offset $42D points the playfield at $0C00. The row addresses in `D_9290` advance by 40 bytes. In the first 22 rows the only differences from the unpacked maze at the ready signal were the ten cells of the message.

### 10.2 Beat chart

| Screen or transition | Entry | Goal and result |
|---|---|---|
| Opening, all eight choices | Below the enclosure, midway between the left and right runs of dots | Clear both sizes of dot. The four large dots allow temporary reversals of the chase. |
| First refill from the default choice | After the clear sequence | The index advances to 1. The new board again contains 256 small dots and four large ones. |

**Derived.** On the default opening, vertical coordinate 164 gives zero-based row 16 by taking the whole part of 164 ÷ 8 and subtracting 4. Horizontal coordinate 124 lies between the centres at 122 and 126, columns 19 and 20. The pickup routine uses four horizontal units per column with column zero centred at 46. Both starting cells are empty.

### 10.3 Pacing

Each row starts a fresh game after the indicated number of Game Level presses. The last column counts calls to the effect routine from the first large dot until the four initial ghost states return. No capture or player movement interrupts this test. The calls are not elapsed seconds.

| Presses | Starting index | Symbols in lower strip | Calls until recovery |
|---:|---:|---:|---:|
| 0 | 0 | 1 | 578 |
| 1 | 1 | 2 | 470 |
| 2 | 2 | 3 | 362 |
| 3 | 4 | 5 | 146 |
| 4 | 6 | 7 | 146 |
| 5 | 8 | 7 | 86 |
| 6 | 10 | 7 | 194 |
| 7 | 12 | 7 | 86 |

The eighth press returns to index 0. The lower strip holds up to seven pairs of character cells. Index 10 gives more recovery calls than index 8. The countdown and colour changes both contribute. See `func_85E5`, the tables at `D_9AD4` offsets $153 and $3D0, and the original routine at `func_8F5F`.

### 10.4 Element schedule

| Screen | Small dots | Large dots | Side passage |
|---|---:|---:|---|
| Opening | **256** | **4** | **Present** |
| First refill at default | 256 | 4 | Not tested again |

### 10.5 Level seeds

**Opening.** Start near the lower centre. The two pairs of large dots sit on opposite sides of the maze in rows 3 and 16. **Inferred.** The lower pair gives a reason to choose a side immediately. The upper pair can draw the chase away from the starting row.

Not yet evidenced: later screen order, entry positions and any changes to the layout need further loader and transition evidence.

---

## 11. User interface

The menu shows the current player count and explains how to switch. This sketch paraphrases the initial fields and omits decoration and spacing.

```text
                 High score
                One player
        Switch to two players
          Difficulty symbol
      Change the starting level
             Start play
```

- The upper score band uses the label “HIGH SCORE”. The selection routine writes the current count and the alternate count into different fields. Choosing two changes the offered alternative to one.
- The play screen keeps the score band. The active player's label can blink. The centre of the maze displays “READY!” at the start and “GAME OVER” at the end.
- The lower strip uses two character cells for each symbol. It can fill even though further difficulty choices remain.

A keypad sequence can replace the start prompt with an author credit. In two menu tests the first five accepted digits were 7, 2, 2, 6, 2. Both 6 and 5 as the sixth digit produced the credit. The original comparison at `func_9786` clears the running count on a mismatch but still tests the old count before writing the credit fields. These tests supplied keypad codes directly.

---

## 12. Art direction

The maze uses narrow lines, rounded bends and two distinct sizes of dot. The small mark has a compact centre. The large mark fills its middle rows and narrows at the top and bottom. The ready and end messages use block capitals.

At the opening cue, Pac-Man has a rounded outline with a wedge open to the left. The four ghost shapes have domed tops and a broken lower edge. Their eye openings sit in different positions. These details come from the individual graphics planes written by `func_917C` and `func_96FC`. The background and character planes were inspected separately.

These descriptions come from unmarked character patterns in the startup character set at $3000. The display interrupt in `func_854F` selects this set and changes playfield colours in stages. The selection handler `func_85A2` uses a different set beginning at $1800. The scrolling routine `func_741D` uses a four-step horizontal phase. Its companion interrupt `func_751C` selects the set at $7C00.

The following inventory counts cartridge data blocks. A block can contain several kinds of data. The cartridge has no separate frame inventory.

<!-- gdd:resource-summary -->
| Kind | Count | Frames |
|---|---:|---:|
| bytes | 7 |  |
| fill | 4 |  |
| header | 1 |  |
<!-- gdd:end -->

Not yet evidenced: the final colours on a television and complete moving character sequences require a view of the composited display.

---

## 13. Audio

The ready sequence uses two sound channels together. Pausing clears all four.

| Cue | Start and change | End or limit of evidence |
|---|---|---|
| Ready | The opening update writes paired frequency values to channels 1 and 2 every fourth counter step. Both use pure tones, at volumes 8 and 4 respectively. | After 64 pairs the next scheduled update clears the ready message and leaves the paired sequence. |
| Loss | After an initial delay, the loss sequence changes the channel 1 divider in steps of eight. | The final sweep calls the channel clear routine before the next turn. |
| Pause | Each paused pass calls `func_90F2`, which writes zero to $E800–$E807. | Releasing pause lets normal updates write again. |

The ready data occupy `D_9AD4` offsets $1AF and $1EF. These rows describe writes to POKEY, including the loss routine at `func_8E56`. Reads at the same addresses would sample controls. No audio was played.

Not yet evidenced: the full cue list, overlaps and exact pitches need the remaining audio paths and clock settings.

---

## 14. Technical summary

| Subject | Evidence |
|---|---|
| Cartridge | Atari 5200, 6502C, two chips totalling 16 KiB. [Code map](../CODE-MAP.md) and FORMATS.md (not written yet) |
| Display | ANTIC character display and GTIA graphics. The source window ends at $9FFF. The BIOS sees the header at $BFE8. |
| Update | The loop waits on a flag cleared at vertical blank. No measured frame rate. |
| Input and audio | Analog stick, keypad, four POKEY channels. [PLATFORM.md](../../PLATFORM.md) |
| Persistence | High score in RAM across Reset. Cold entry clears it. No persistent save established. |
| Code structure | ARCHITECTURE.md (not written yet) |

---

## 15. Design analysis

### 15.1 Stated against implemented

**Stated.** The menu says Game Level changes difficulty. **Implemented.** The handler skips several index values. The symbol and recovery tests in §10 show why counting presses alone does not predict the duration of a large dot. The menu promises no particular ordering of that duration.

### 15.2 Content that exists but is not used

The header at $9FE8 contains the title and year digits. The traced game code does not read that title as a message. The BIOS can read the header through its mirror. The keypad credit is reachable, so it does not belong on a list of unused text. No other unused message is established.

### 15.3 Behaviours worth knowing

- Preserve the rejected-key delay. A model that counts only accepted presses will respond differently to rapid repeats.
- Preserve each player's maze independently. A global pickup count would erase the distinction at a turn change.
- Keep the high score through Reset and clear it on cold entry.
- Use the selected index for timing. A steadily decreasing timer would change the sixth-to-seventh choice.

**Inferred.** The separate boards reward individual progress. A follow-up could show the duration of the large-dot effect alongside the starting symbol, since the number of symbols stops increasing before the timer stops changing.

---

## 16. Open questions

| Question | Why it matters |
|---|---|
| How does the stick resolve a diagonal near a junction? | A different priority could send the player down the wrong corridor. |
| Which contacts register outside the tunnel on hardware? | The CPU model cannot supply the live overlap signals that govern close calls. |
| How do ghost targets and bonus appearances change on later screens? | The opening dot count alone cannot describe later difficulty. |
| Does extended idle time start a demonstration, and how does the last index behave? | The answers determine both ends of a complete session. |
| Which sounds can interrupt one another? | A port needs the order of channel writes as well as the notes. |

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

**Evidence.** The [startup, input and display handlers](../../src/code_8386.s), [scrolling and palette changes](../../src/code_7200.s), [asset manifest](../../assets/MANIFEST.json) and [code map](../CODE-MAP.md) identify the records described here. Sections 4–13 also report controlled observations of the original cartridge routines at the named addresses. Dollar signs denote hexadecimal values.
