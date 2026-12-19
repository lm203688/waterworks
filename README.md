# Hidden Ones: The Waterworks

A story-rich 7×7 rotating-pipe puzzle-mystery for iPhone and iPad, built with Godot 4.8 (GL Compatibility, iOS 16+).
Hollow Carr, 12 December 1926. Hydraulic engineer Nora Quill returns to Northmoor Waterworks with a brass valve tag and four words from her dead father — OPEN THE THIRD GATE — and turns twenty-four brass valve panels to uncover what the typhoid inquiry of 1921 was made to hide.

## The puzzle

- Each panel is a 7×7 grid of 49 brass valve tiles. Every tile carries a base opening bitmask (`N=1, E=2, S=4, W=8`) and a rotation `0..3`; tapping turns it 90° clockwise.
- Route tiles carry two openings; blind stubs off the route carry one opening and never carry water onward.
- Water starts at the Intake `(0,0)` in the top-left corner. A flood-fill follows matching open ends; wet cells glow bright cyan and the live flow count, aligned count and pressure gauge update immediately. Water reaching the Outfall `(6,6)` in the bottom-right completes the panel.
- Every panel is generated from a random 7×7 Hamiltonian snake path shortened by 2-opt shortcuts to an odd length 13–25, then given random rotations on every route tile. `tools/gen_levels.py` (seed 20261224) is deterministic and verifies that the initial state is unsolved and the canonical solution is solved with `solution_wet == path_len`. `tools/levels.json` and `scripts/level_data.gd` store masks, initial/solution rotations, active route mask and `par` (turn distance from initial to canonical rotations).
- No timer, no move limit, no fail state. HINT turns the next misaligned route tile one quarter-turn toward its canonical rotation and is free and unlimited. UNDO and RESTART THIS PANEL are free.
- CLEAN FLOW = finish at or under `par` turns with zero hints: score 100. Each hint lowers that panel's score by 8, floor 50.
- Six chapters × four panels = 24 panels; after each chapter a choice (**develop** = OPEN the works / **dark** = KEEP the gate sealed) shapes one of two endings: RESTORE THE WATERWORKS (open chosen 4+ times) or SEAL THE WATERWORKS (fewer than 4).

## Content

- Four characters with unlockable biographies: Nora Quill, Silas Mote, Dr. Beatrice Rye, Hensley Talbot.
- Six chapters: The Intake Gate, The Filter Beds, The Lime Loft, The Pump Hall, The Flood Arch, The Third Gate.
- 24 hand-titled panels, each with a spoken story line and an aftermath paragraph: The Intake Gate → The First Clean Turn.
- Procedural visuals: iron-framed brass valve board with glowing wet pipes, flow rings and water sparks; 7×7 flow-map pressure tray with brass gauge; six chapter stage scenes (intake arch, glass filter beds, lime hopper loft, pump hall flywheel, brick flood arch, Third Gate wheel); four paper-cut portrait busts; Northmoor night backdrop; synthesized storm-and-water audio.
- Comfort settings: Reduce Motion, High Contrast, Large Text, Sound. English only, fully offline, no ads, no IAP, no tracking.

## Build and verify

```bash
python3 tools/gen_levels.py          # deterministic 24 panels -> tools/levels.json + scripts/level_data.gd
python3 tools/gen_assets.py          # 1024 icon + synthesized WAVs
godot --headless --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
xvfb-run -a -s "-screen 0 720x1280x24" godot --path . --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd -- --capture
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

Three deterministic screenshot tiers are produced: phone 720×1280 (`shots/`), tall iPhone 1320×2868 (`shots-tall/`), iPad 13" 2064×2752 (`shots-ipad/`), plus composed App Store frames (`store/`).

## Store facts

- Name: Hidden Ones: The Waterworks
- Bundle: `com.lixing.hiddenones.waterworks`
- SKU: `HIDDEN24WATERWORKS`
- Price: $3.99 one-time purchase, 174 storefronts excluding mainland China
- Category: Games / Puzzle, English only, iOS 16+
- Privacy: no data collected
- Pages: https://lm203688.github.io/waterworks/ , `privacy.html` , `support.html`

## Layout

- `scripts/pipe_state.gd` — pure rules (rotation masks, flood-fill, completion, hints, undo, reset, chapter choices, endings, save/load)
- `scripts/data.gd` — story, chapters, cast, endings, panel scripts and aftermath lines
- `scripts/level_data.gd` — 24 generated panels (masks, rotations, route, par)
- `scripts/board_view.gd`, `tray_view.gd`, `crest_view.gd`, `backdrop_view.gd`, `scene_view.gd` — procedural rendering
- `scripts/main.gd` — scene flow, overlays, input, audio
- `scripts/meta_state.gd` — settings, progress, characters, endings
- `tests/` — rules/panel-invariant test and full Main-scene playthrough
- `tools/` — level generator, asset generation, store screenshot composer