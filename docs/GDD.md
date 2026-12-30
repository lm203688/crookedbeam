# Compile Errors: The Crooked Beam - Game Design and Delivery Record

Version: 1.0 (M2 local complete, release pipeline in progress)
Date: 2026-12-30
Platform: iPhone and iPad, portrait, iOS 16.0 or later, Godot 4.8
Series: Compile Errors: Volume II, Book 07

## 1. Concept

The Crooked Beam is a calm mirror-and-light deduction puzzle. Each room is a square grid lit by one emitter on its edge. Brass mirrors are double-sided: one face sends the beam left, the other sends it right. Slate blocks the beam, glass lamps let it pass and light up, and the room is solved when every glass lamp is lit at the same moment. The player taps a mirror to flip its face. Every room has exactly one working set of faces, verified by exhaustive enumeration.

The design target is a five-minute readable rule set with a long tail of careful reading: no timers, no lives, no randomness in play, no guessing, and a full undo.

## 2. Formal rules

Let a room be an n x n grid of cells. Each cell is open, slate, a lamp, or a mirror. One emitter sits on the boundary with a fixed inward direction. Each mirror i in {0..m-1} has an orientation in {0,1} and a stored opening face and solution face. The beam state is (cell, direction).

1. Emission: the beam enters the board one step inward from the emitter and travels straight.
2. Straight travel: on an open tile, a lamp, or an empty emitter tile, the beam continues one cell in its current direction. Passing through a lamp marks that lamp lit.
3. Mirror turn: on a mirror with face f, the beam direction is rotated by ninety degrees: for face "/" or "\\" the reflection mapping sends each of the four directions to one perpendicular direction. Each face is a bijection on the four directions with no straight pass and no reversal.
4. Slate and boundary: a slate cell stops the beam. Leaving the grid stops the beam.
5. Trace termination: tracing ends when the beam stops, leaves the grid, or repeats a (cell, direction) state. State deduplication guarantees termination on every configuration.
6. Solved predicate: the room is solved if and only if every lamp cell appears on at least one traced beam path with a beam entering it. A lamp does not stop the beam.
7. Move: tapping a mirror toggles its orientation between the two faces and increments the turn counter by one. Taps on non-mirror cells do not change the board or the counter.
8. Failure: during play, if the turn counter reaches the room budget and the solved predicate is false, the room shows BEAM SPENT. UNDO lifts the last turn (and restores the prior face); RESTART restores every mirror to its opening face and resets the counter. Neither is ever locked out.
9. Par and rating: par is the Hamming distance between the opening orientation vector and the unique solution vector. Budget is par + 4. A clear at turns <= par earns CLEAN BEAM; at turns <= par + 2 earns STEADY BEAM; any clear within the budget earns LATE BEAM. A better rating replaces a lower one on replay.

## 3. Uniqueness and par

Uniqueness is a finite property. For a room with m mirrors there are exactly 2^m orientation vectors. The generator enumerates all 2^m vectors and accepts a room only when exactly one vector satisfies the solved predicate and that vector equals the stored solution. Par is then the Hamming distance from the shuffled opening vector to that unique vector, so par is the true minimum number of taps.

The independent verifier `tools/verify_levels.py` re-implements beam tracing and exhaustive enumeration without importing the generator, then checks every campaign room and daily lamp for: unique solved vector, stored solution matches, par equals Hamming distance, budget equals par + 4, emitters and mirrors and lamps lie in bounds, and no duplicate cells. Result: `VERIFY PASS: 90 levels + 365 daily, all unique by exhaustive enumeration`.

## 4. Content

### 4.1 Campaign

90 rooms in six galleries of fifteen. Seed 20261230 is not used; this book uses seed 20261231. Par histogram over the 90 rooms: {1:9, 2:21, 3:30, 4:22, 5:8}. All rooms contain a single emitter.

| Gallery | Name | Board sizes | Mirrors | Lamps | Par range | Note filed |
|---|---|---|---|---|---|---|
| I | The Lamp Room | 5x5 | 4 | 2 | 1-2 | The Quarter Mirror |
| II | The Lower Gallery | 5x5-6x6 | 5-6 | 2 | 2-3 | The Steady Beam |
| III | The Signal Stair | 6x6 | 6-7 | 3 | 2-4 | The Crown Lamp |
| IV | The Keeper's Walk | 6x6-7x7 | 7-8 | 3 | 3-4 | The Extra Turn |
| V | The Storm Gallery | 7x7 | 8-9 | 3 | 3-4 | The Long Gallery |
| VI | The Lantern Crown | 7x7-8x8 | 9-10 | 3 | 4-5 | The Crown Light |

Gallery subtitles shown in the ledger: A single beam. A few brass faces. / Longer turns behind slate. / More mirrors in every run. / A narrow gallery, read from the start. / Eight faces, six slate blocks, one path. / The last rooms close the light.

### 4.2 Optical notes

Eight entries: The Quarter Mirror (quarter), The Steady Beam (beam), The Crown Lamp (lamp), The Extra Turn (turn), The Long Gallery (gallery), The Return Path (return), The Evening Light (evening), The Crown Light (crown). The first room of each gallery files that gallery's note (quarter, beam, lamp, turn, gallery, crown). Room 7 of Gallery I files The Return Path and room 14 of Gallery I files The Evening Light, so all eight notes are reachable inside the 90-room campaign. Each note carries a bench name, a short rule and a field-note body.

### 4.3 Daily lamps

365 daily lamps keyed by MM-DD for the 2026 calendar. Each date has its own plate, mirror set (5 to 8 mirrors), two or three lamps and unique answer, derived from the shared seed 20261231. Clearing a date stores the best rating for that date; there is no streak and no timer. The title screen exposes today's daily lamp and the daily board can be replayed.

## 5. Interface and presentation

Seven screens: title, manual, ledger (gallery pass), game room, optics codex, optic file detail, settings. All screens are drawn in one Godot Control with a single midnight-navy palette: deep navy `#0a1220`, ivory tiles, warm brass mirrors, slate walls with a chiselled seam, glowing glass lamps and a layered golden beam with a bright core and soft halo. The title screen includes a porthole illustration of a small lamp room. UI text is English only and uppercase for labels, with a monospaced bench face for counters and a humanist face for reading copy.

Visual readability does not rely on colour alone: mirrors carry an angled brass bar, lit lamps are bright rings with glow while dark lamps are outlined rings with a dim lens, slate carries a diagonal seam, the emitter carries an arrowhead, and the beam is a multi-layer path. Sound effects (mirror click, beam hum, lamp chimes, solved ripple) are synthesized at runtime; SETTINGS toggles sound and offers erase with a second confirming tap. Progress is stored in `user://the_crooked_beam_save.json`.

## 6. Verification evidence

- `tools/verify_levels.py`: VERIFY PASS: 90 levels + 365 daily, all unique by exhaustive enumeration.
- `tests/test_rules.gd`: RULES PASS 11289 checks, 0 fails. Covers reflection mappings, toggle behaviour, first-unsolved helper, toy boards, exhaustive uniqueness for all 90 + 365 rooms, Hamming distance, par and budget, rating thresholds and helper functions.
- `tests/smoke_ui.gd`: SMOKE PASS 357 checks, 0 fails. Covers boot, title, HOW TO PLAY, a pointer-driven solve of room 1, save and reload, wrong moves, undo, restart, budget-exhausted failure and recovery, Daily 12-30, first room of all six galleries, ledger chapter paging and continue, Codex pages and detail, settings sound persistence and erase, and a full pointer sweep of all 90 rooms.
- Three capture resolutions with pointer checks: `shots/` 14 at 360x640, `shots_tall/` 14 at 360x780, `shots_wide/` 14 at 480x640, all pointer_ok=true.
- Visual review: `docs/contact_sheet.png`, title, room 4 mid, tall room 46, wide manual and the app icon were inspected. Store frames iphone-01, iphone-06 and ipad-02 were inspected at full size.
- `tools/check_pages.py`: validates three pages, 12 gallery shots, icon, 14 store frames, 42 captures, preset strings and ASCII guard.

## 7. Difficulty review

Opening rooms are intentionally trivial: four mirrors, two lamps and par 1 to 2 teach the flip and the beam trace. Mid-campaign adds slate and a third lamp, then raises mirror count to 6-8 and par to 2-4. The last gallery alone holds every par-5 room and the densest mirror counts. Because the budget is par + 4 and undo is free, difficulty is about reading, not punishment. The rating ladder separates a clean read from a search: CLEAN at par, STEADY within two, LATE within four.

## 8. M2 retrospective

What worked: path construction replaced random mirror scattering after random placement produced a near-zero unique-solution rate; building the solved beam path first and placing every mirror on that path made unique rooms in under a second. Exhaustive enumeration is cheap at these mirror counts and gives exact par and a proof of uniqueness. Reusing the Dish UI skeleton saved layout time while the palette, art and copy were rebuilt for the lamp room. Three-resolution capture from the same pointer driver makes store and web assets reproducible.

What to watch: rule copy must match the engine exactly, especially which face sends the beam left or right and how lamps pass light; the website FAQ and review notes were written from the engine and verified against the rule tests. The project title is 32 characters, over the 30-character App Store name limit, so the metadata draft uses the 28-character name "Compile Errors: Crooked Beam" while the in-game title and project name remain The Crooked Beam. The ASCII guard requires any non-ASCII absolute path to be kept out of tracked docs. Daily lamps have their own seed and mirror range (5-8), so store copy must not claim campaign mirror counts for daily boards.

Open hypotheses to calibrate with real App Store data after release: whether the 5-8 mirror daily lamps are noticeably harder than early campaign rooms; whether players use undo as often as the budget design assumes; and whether the mirror-bar angle is readable at the smallest supported phone size without the codex tutorial.

## 9. Ship record

Pipeline state is tracked in `RELEASE_STATUS.md`. This section is updated with the ASC app id, build id, review submission id, submission time and final review outcome once the release run completes.

- App Store Connect app: Compile Errors: Crooked Beam, App Apple ID 6853908772, bundle `com.lixing.compileerrorsthecrookedbeam`, SKU `crookedbeam-ios-001`.
- Version: 1.0, version id `a536b2ae-78cb-45d4-8aab-7045a92acb25`; copyright 2026 Xing Li; subtitle Light Every Lamp; description 3,672 characters; keywords 90; promotional text 146; support and marketing pages live; privacy policy URL live; categories GAMES / GAMES_PUZZLE / GAMES_BOARD; age FOUR_PLUS; price USD 3.99; availability 175 territories with only mainland China off; App Privacy Data Not Collected published; 8 iPhone 6.9-inch and 6 iPad 13-inch screenshots COMPLETE.
- Archive: `lm203688/followdeck-ios` workflow `crookedbeam-ios-archive.yml`, run 52652497543 completed success on xcode-27 with Xcode 27 / iOS 27 SDK and Godot 4.8. The first dispatch run 52650206786 was auto-cancelled after 15 minutes queued on the xcode-27 runner pool and was redispatched unchanged.
- Build: 1, build id `e675ea17-ddfa-47fb-9111-801589056d67`, VALID, minOsVersion 16.0, usesNonExemptEncryption false, bound to version 1.0 with HTTP 204.
- Review recording: `crookedbeam-1.0-review-recording.mp4`, 90.5 s, 720x1280, 20 fps, h264, 1,334,391 bytes, md5 `b9cb296ab050f719d659381b9c31f239`; captured by review-lab x11-demo run 52650371739 from driver `drivers/crookedbeam.gd`; attached as `b70b2e4c-cd7c-4d4b-931c-f2f2ccca9c01` with asset state COMPLETE; review notes finalized at 3,435 characters.
- Submission: `08971cea-87bd-4a2c-bc3e-b6cf644d5f21`, item `MDg5NzFjZWEtODdiZC00YTJjLWJjM2UtYjZjZjY0NGQ1ZjIxfDZ8ODk5MjkwMDIy`, submitted 2026-12-30T01:24:27.533Z; submission state WAITING_FOR_REVIEW and version state WAITING_FOR_REVIEW at submission time.
- Outcome: pending App Review as of 2026-12-30. Update this record with the review result, READY_FOR_SALE link and real App Store Connect data when available; local Windows backup into the `TheCrookedBeam` folder is triggered only after READY_FOR_SALE.