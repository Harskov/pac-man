# audio

The functions that write a register of the POKEY sound chip. The label says only that: `func_87D3` is the frame routine of
the game and `func_8665` also sets up the selection screen ([architecture](ARCHITECTURE.md)).

A channel has a divider (AUDF: a larger value is a lower tone) and a control byte (AUDC). The control bytes the sounds use
begin with $A, a pure tone, and their second digit is the volume. No sound was listened to: the descriptions below come
from the values the code writes.

## Functions

| Sound | Function | Channels | Started by | Length |
|---|---|---|---|---|
| Start tune | `func_87D3` | 1 at volume 8, 2 at volume 4 | a new game | 64 steps of 4 frames |
| Interlude tune | `func_73E3` | 1 at volume 10, 2 at volume 8 | `func_7200` | 59 steps of 5 frames for each scene |
| Background tone | `func_94B0` | 2 | play, when no other tone holds channel 2 | until another replaces it |
| Vulnerable tone | `func_8FEA` | 2 | a large dot (`D_00DA`) | until the vulnerable time ends |
| Caught ghost's return | `func_903F` | 2 | a caught ghost in the maze (`D_00D0`) | until the last one reaches the door |
| Small dot | `func_90C8` | 1 | `func_9224` sets `D_00D2` | 6 frames |
| Bonus taken | `func_8BEC` | 1 | `func_87D3` sets `D_00D5` | until the divider is back at $78 |
| Extra life | `func_8BB9` | 4 | `func_935C` sets `D_00E8` | 120 frames |
| Caught ghost | `func_905C` | 1, 3 and 4 | `func_87D3` sets `D_00C3` | while the points show |
| Lost life | `func_8E56` | 1 | `func_87D3` sets `D_00CB` | until the next life |

**Channel 2 during play** plays one tone at a time. `func_95A8` runs first and plays the return tone. `func_8F5F` leaves
the channel alone while a caught ghost is on its way (`D_00D0`); otherwise it plays the vulnerable tone or, with no
vulnerable time running, the background tone.

**Channel 1** can be written twice in a frame: `func_90C8` (the dot) runs before `func_8BEC` (the bonus), so the bonus is
heard while both last.

**The background tone** moves its divider up and down between about $28 and $40. The step `D_007A` is 2, 3 or 5;
`func_9921` raises it as the dots run out, so the tone moves faster.

**The dot sound** has two tables of six dividers, one falling and one rising. `func_9224` flips `D_00D4` at each small
dot, so they take turns.

**Silence.** `func_90F2` clears all eight registers of the four channels. The main loop calls it on every frame of a
pause. `func_87D3` calls it when a life is lost, `func_8C3B` when a board is cleared, and `func_8E34` when a full maze
is set up.

**The caught ghost's sound** is the only one that writes AUDCTL: `func_905C` sets it to $84, which puts a high-pass
filter on channel 1, and clears it at the end. No other routine writes AUDCTL, so a Start or Reset pressed while the points
show leaves the filter on until the next catch ends.

`func_903B` and `func_90EE` are the shared last stores to AUDC2 and AUDC1.

## Evidence

- the stores to AUDF1 to AUDC4 and AUDCTL in `src/code_8386.s`, `src/code_94B0.s` and `src/code_7200.s`
- the note tables: `D_9AD4+$1AF` and `D_9AD4+$1EF` (start tune), `D_9AD4+$237` and `D_9AD4+$23E` (dots), `D_754E+$992`
  (interludes), and the eleven volumes inside `func_8BB9`
