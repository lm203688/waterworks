# Hidden Ones: The Waterworks — Game Design Document

## 1. High concept

A premium, offline, story-rich 7×7 rotating-pipe puzzle-mystery for iPhone and iPad. The player restores brass water-pressure panels in a rain-lashed 1920s municipal waterworks at Hollow Carr, turning each tile a quarter-turn so that water flows from the Intake in the top-left corner to the Outfall in the bottom-right. Across six chapters and twenty-four panels the restored routes assemble into the true story of the 1921 typhoid inquiry — and every fourth panel forces a choice to open the works to the town tonight or keep the evidence sealed for a slower inquiry.

The design fuses three proven engagement engines: the tactile, immediately legible loop of the rotating-pipe puzzle (a universal mechanic with zero reading prerequisite and deep spatial satisfaction), the "just one more connection" pull of flow/maze restoration games, and the character-driven episodic mystery of premium narrative puzzle games. Progress is never gated by time, luck, payment or reflexes — only by insight, and every insight is rewarded within the same second by bright cyan water racing down the line.

## 2. Core loop and applied psychology

1. **Read** — scan the 7×7 brass grid. The Intake at top-left is already glowing, and a route tile or two from it is usually one quarter-turn from opening up, so the first productive tap is visible within seconds.
2. **Act** — tap any tile: it turns 90° clockwise with a ring ripple and a soft brass click. Route tiles change the flow; capped blind stubs spin harmlessly.
3. **Reward** — the instant a wet pipe meets an open tile, cyan water floods through every newly reachable pipe with a rising arpeggio and water sparks. This is immediate, contingent, competence-affirming reward for a correct spatial turn.
4. **Near-completion pull** — the HUD counts FLOW n/49 and ALIGNED n/49; the pressure tray shows a live miniature 7×7 flow map; the goal strip repeats the same map; the brass gauge needle climbs toward full. Several simultaneous progress indicators create a strong goal-gradient effect.
5. **Reveal payoff** — completing a route triggers a panel-wide cyan sheen, particle burst, chime, the named panel title, the par/hint score and a story paragraph. The payoff is narrative as well as mechanical: the player never solves for a number alone, but to find out which record plate the panel releases and what it proves.
6. **Decision and meaning** — after every four panels the chapter closes with a binary moral choice written from the cast's viewpoints. Six choices accumulate toward one of two endings, and the ending screen explicitly names the other reading as still waiting.

### Psychological levers used (and why)

- **Competence / mastery (Self-Determination Theory):** fixed, transparent rules; every panel has one exact canonical route; wet/dry feedback proves each partial connection. The 7×7 grid is small enough to hold in working memory yet par grows from 10 to 52 quarter-turns, giving a visible mastery curve.
- **Autonomy:** no timer, no move limit, no lives, no fail state. HINT, UNDO and RESTART are free and always available. Players choose whether to keep a CLEAN FLOW (at or under par, zero hints) or take a hint and accept the lower panel score; the choice is theirs, not a punishment.
- **Relatedness:** four fully written witnesses with unlockable biographies, alternating speaker portraits that brighten when they speak, and a live dialogue strip that gives each panel a human voice. The player is not a silent solver but Nora Quill, being addressed by name.
- **Closure and Zeigarnik effect:** an unconnected route is an open cognitive loop; the dry squares on the flow map, the half-filled gauge and the tally of sealed panels all keep that loop visible. Chapter closings ("CHAPTER I CLOSES") deliberately leave the next room's question open, pulling the player into the next chapter.
- **Variable narrative reward:** every panel releases a different record plate and a different consequence; the 24 panels range from symbolic artefacts (brass tag, coal ticket, folded plan) to human documents (dead list, blue book, last valve), so the next reveal is always unknown but always concrete.
- **Goal-gradient / endowed progress:** progress is visible in five places at once (band mini map, pressure tray map, brass gauge, FLOW/ALIGNED counters, chapter/panel counter), accelerating effort as the end of each panel and chapter approaches.
- **Loss aversion neutralised, not exploited:** undo is free, no turn is destructive, and hints never block completion. This removes churn from frustration while keeping stakes high in the story.
- **Narrative transportation:** a single continuous night (2:05 → 3:45 a.m.) gives the campaign a real-time clock, a spatial unity (intake house → filter beds → lime loft → pump hall → flood arch → third gate), and a mystery structured as question → partial answer → deeper question.
- **Peak-end rule:** each chapter ends on its strongest beat (a human line from Silas, Beatrice, Nora or Talbot), and the campaign ends on a full-paragraph resolution plus a deliberate "other ending" invitation, making the memory of the session disproportionately positive and prompting a second run.
- **Fresh start effect:** the title screen offers BEGIN AGAIN after an ending and marks both readings; discovering the second ending resets the 24-panel arc with different choices, extending retention at near-zero extra content cost.

## 3. Rule specification

- Board: 7×7, 49 tiles. Every tile has a base opening bitmask `mask & 15` (`N=1, E=2, S=4, W=8`), an initial rotation `init_rot` in `0..3`, a canonical rotation `solution_rot` in `0..3`, an `active` flag (`1` on the route, `0` for a capped blind stub) and a current rotation `rots[i]` in `0..3`.
- Effective mask: `rotate_mask(mask, rot) = ((mask << r) | (mask >> (4 - r))) & 15`, with `r = rot mod 4`; rotation 0 returns `mask & 15`.
- Route tiles have exactly two openings in their canonical rotation (one side toward the preceding route cell, one toward the next); blind stubs have exactly one opening.
- Tap: `tap(flat)` advances `rots[flat]` by 1 mod 4, appends `{cell, prev, next}` to `history`, increments `moves`, recomputes the flow and returns `{result, cell, rot, flow, gained}`. Taps on a completed panel, completed chapter or finished story return `invalid` without changing state.
- Flow: `_recompute_flow()` performs a breadth-first search from Intake `0`. A wet cell `cur` enters each neighbour `nxt` in direction `D` iff `tile_mask(cur) & D != 0` and `tile_mask(nxt) & rotate_mask(D, 2) != 0`. `flow_count` is the number of wet cells, `flow_done = wet[48] == 1`, `aligned_count` counts active tiles whose `rots` equals `solution_rot`.
- Completion: `flow_done == true` sets `level_complete = true`; `clean_flow = (level_hints == 0 and moves <= par)`; `score = 100` if clean else `max(50, 100 - 8 * level_hints)`.
- Hint: `find_hint()` returns the lowest flat index of an active tile with `rots != solution_rot`, together with the next clockwise rotation and how many route tiles remain misaligned; it returns `cell = -1` when the panel is already solved. `apply_hint(flat)` turns that tile one quarter-turn clockwise, records history, increments `moves`, `level_hints` and `hints_used`, recomputes flow and reports `level_complete` with `hinted: true` if that turn joins the outfall. Hints refuse aligned or stub tiles.
- Undo: `rewind()` pops history and restores the tile's previous rotation, decrements `moves` (floor 0), clears completion and recomputes flow; prohibited while a panel is complete or the story is finished. Hint counters are totals and are not decremented by undo.
- Reset: `reset_scene()` reloads the current panel only (rotations, history, moves, hint counters), keeping chapter/panel position and earlier choices.
- Progression: 4 panels per chapter. After the fourth, `advance_level()` sets `chapter_complete`; `choose("develop" | "dark")` is accepted once per chapter; `advance_after_choice()` moves to the next chapter or sets `ending = "develop"` iff `develop_count() >= 4`, else `"dark"`.
- Panel generator (`tools/gen_levels.py`, seed 20261224): for each of 24 panels, start from the 7×7 serpentine Hamiltonian path (49 cells, index 0→48), perform random 2-opt shortcuts to reduce the route to an odd path length in `[13,13,15,15,17,17,19,19,21,21,23,23,25×12]`, add diagonal symmetry for variety, give the two route endpoints external intake/outfall openings, give every other route cell two openings and every off-route cell a random single-opening stub. Initial rotations are sampled so the panel starts unsolved and the canonical `solution_rot` (which restores the snake route) solves it; `par` is the sum of clockwise quarter-turns from initial to canonical rotations on route tiles. Generation asserts the initial state does not connect and the canonical state wets exactly the route. Outputs `tools/levels.json` and `scripts/level_data.gd`; CI re-runs the generator and diffs both files.

## 4. Structure and narrative

- **Time and place:** Hollow Carr, 12 December 1926, 2:05–3:45 a.m.; the Intake House, Filter Beds, Lime Loft, Pump Hall, Flood Arch and Third Gate of Northmoor Waterworks.
- **True history:** on the flood night of 14 January 1921, Hensley Talbot (then young treasurer of the Water Board and owner of Talbot's Tannery) paid night stoker Silas Mote eleven shillings and turned the Black Fen valve by hand, drawing unfiltered water from a fen draining pauper graves straight past the filter beds. Forty-three people died of typhoid. Dr. Beatrice Rye, district physician, was pressed with a forged debt note into certifying all forty-three deaths as "winter fever"; she kept the true list in a private blue book. Talbot's clerk forged the night ledger so the Black Fen valve appeared to be turned at 3:20 by night engineer Arthur Quill — Nora's father — who had in fact spent his last half-hour trying to close the Third Gate. Talbot is now Chairman and at 3:45 will cut a ribbon on a new reservoir with the county paper present.
- **Chapters:** I The Intake Gate · II The Filter Beds · III The Lime Loft · IV The Pump Hall · V The Flood Arch · VI The Third Gate. Each has a four-line intro, four panels, a binary choice (OPEN/KEEP THE INTAKE SHUT; RESTORE/KEEP THE BED DARK; DOSE THE MAIN/KEEP THE LIME SEALED; START THE PUMPS/KEEP THE HALL QUIET; HANG THE LANTERNS/LEAVE THE ARCH DARK; OPEN/KEEP THE THIRD GATE SEALED) and two outro variants.
- **Panels:** 1 The Intake Gate · 2 The Black Fen Arrow · 3 The Brass Tag · 4 The First Clean Turn.
- **Endings:** RESTORE THE WATERWORKS — "The town drinks from an honest pipe." (4+ OPEN choices: Nora opens the Third Gate, Silas produces the 1921 coal ticket, Dr. Rye reads forty-three names into the record, Arthur Quill's name is restored). SEAL THE WATERWORKS — "Some pipes must stay dry until the right hands turn them." (fewer than 4: the works stays closed, the evidence travels north in a boiler crate, and the inquiry waits for another day).

## 5. Presentation

- **Valve board:** dark iron casing with brass lip, four corner bolts, hatched backing plate; recessed tiles with brass rims for route tiles and dull iron rims for blind stubs; cyan-glowing wet pipes with white water highlights, centre hubs and rim collars; intake/outfall wedge markers; hover outline, tap ripple rings, hint gold ring with rotation chevron, deny flash, completion sheen, cyan water sparks.
- **Tray:** slate instrument tray with brass corners; live miniature 7×7 flow map (cyan wet cells, brass aligned tiles) and brass pressure gauge with needle driven by `flow_count / 49`.
- **Crest:** brass valve wheel with eight rotating spokes, 7×7 glowing water map and cyan droplet badge.
- **Backdrop:** procedural Northmoor night — rain clouds, moor ridge, reservoir shimmer, waterworks roof and chimney silhouettes with drifting steam, lit windows, slanted rain and moonlit water ribbons.
- **Scenes:** six chapter interiors (stone intake arch with iron grate and wheel; glass-roofed filter beds with leak under the middle bed and hanging storm bell; lime hopper loft with chalk board and dust motes; pump hall flywheel, beam engine and gauges; brick flood arch with chained iron door and lanterns; Third Gate great brass wheel with glowing record-plate case and inspection doorway) and four paper-cut portrait busts (Nora, Silas, Beatrice, Talbot) with per-character accessories and active-speaker spotlight.
- **Audio:** seamless storm drone, brass set tick, water clear plip, rising flow-advance arpeggio, two-note hint, descending undo, print/seal chord motifs, chime, click.

## 6. Technical

- Godot 4.8, GL Compatibility, 360×640 base canvas (expand), portrait; iOS 16+, bundle `com.lixing.hiddenones.waterworks`, Xcode 27 archive workflow.
- Pure logic in `scripts/pipe_state.gd`; deterministic rendering in `_draw()` views; no external image assets except fonts and generated icon.
- Save file `user://waterworks_save.json` (JSON, local only); corrupt payloads degrade to a fresh state without crashing.
- Tests: `tests/test_rules.gd` covers data, panel invariants for all 24 panels (openings, active route, par equals canonical turn distance, initial unsolved, canonical solution wets exactly the route), rotation algebra, taps, flow, hints and scoring, undo/reset, both endings, save/load corruption, meta persistence. `tests/test_playthrough.gd` drives the real Main scene through title, overlays, settings propagation, hint/undo/restart, tile feedback, stuck recovery, menu, resume-from-choice, chapter restart, two full 24-panel campaigns and both endings.
- Screenshots: 720×1280, 1320×2868, 2064×2752; composed iPhone 6.7"/iPad 13" store frames.

## 7. Commercial

One-time $3.99, no ads/IAP/subscriptions, English only, offline, 174 App Store storefronts excluding mainland China. Privacy: no data collected. Rated 12+ (historical corruption, mass poisoning and industrial negligence themes told without graphic content; no violence, no profanity, no gambling, no user-generated content, unrestricted web access).