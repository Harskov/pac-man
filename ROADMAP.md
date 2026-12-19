# Roadmap — Pac-Man

The project serves four purposes — preservation, recompilation, porting and learning — and orders its milestones by what helps other people soonest. Each milestone's exit is a file or a record, not a judgment. Generated from `config/milestones.json` and the match records; never edited by hand.

| # | Milestone | Status | Exit judged on |
|---|---|---|---|
| M1 | Contributable | done | public-build.json ok=True; matched outside their unit: 0 |
| M2 | Identified | current | name pass closed: True; unlabelled game functions: 0; review pending: 9 |
| M3 | Platform boundary | later | 15/16 platform functions matched; PLATFORM.md present |
| M4 | Core | later | 87/87 core functions matched; FORMATS.md missing |
| M5 | Gameplay | done | 0/0 gameplay functions matched (no function carries the label) |
| M6 | Complete | later | 116/117 game functions matched; check ok=True |
| M7 | Documented | later | docs.py check on the tree as it stands: 7 gap(s), first: 116 matched function(s) without a purpose line: ['func_7000', 'func_73E3', 'func_7411', 'func_741D', 'func_744A'] and...; last recorded ok=False (2026-12-19T08:17:44Z) |
| M8 | Behaviour-verified | not required | last behaviour compare ok=None at never |
| M9 | Reverse-engineered | later | names without checked evidence: 0; matches since the last name pass: 10; named types with two layouts: 0 |
| M10 | Designed | later | GAME-DESIGN-DOCUMENT.md Draft; gdd.py check ok=True; written at 115 of 117 game functions matched; last name pass 2026-12-17T19:14:27Z; now 116 of 117 game functions matched; last name pass 2026-12-17T19:14:27Z |

Readability debt: 0 function(s) carry a `// !FAKE:` body and 0 carry a lint finding (see CONTRIBUTING.md); a pull request that replaces one with plain source that still matches is welcome.

Reverse-engineering debt: 0 name(s) wait for a fact a script can check (M9); [docs/NAMES.md](docs/NAMES.md) lists every name with its evidence.
