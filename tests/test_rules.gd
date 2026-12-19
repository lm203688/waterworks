extends SceneTree
## Pure rules, content, panel invariants, hints/undo/reset, chapter flow,
## two endings, save/load and meta persistence checks for The Waterworks.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")
const PipeState = preload("res://scripts/pipe_state.gd")
const MetaState = preload("res://scripts/meta_state.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL ", label)


func _initialize() -> void:
	_test_data()
	_test_level_data()
	_test_rotation_and_flow()
	_test_rewind_and_reset()
	_test_hints_and_scoring()
	_test_progression_and_endings()
	_test_save_load_and_corruption()
	_test_meta_state()
	print("RULES ", "PASS" if failures == 0 else "FAIL", " ", checks, " checks, ", failures, " failures")
	quit(0 if failures == 0 else 1)


func _popcount(m: int) -> int:
	var n := 0
	for d in range(4):
		if (m & (1 << d)) != 0:
			n += 1
	return n


func _test_data() -> void:
	check(Data.CHAPTERS.size() == 6, "six chapters")
	check(Data.LEVEL_STORY.size() == 24, "24 panel stories")
	check(Data.LEVEL_AFTER.size() == 24, "24 aftermath lines")
	check(Data.LEVELS_PER_CHAPTER == 4 and Data.TOTAL_LEVELS == 24, "four panels per chapter")
	check(Data.GRID == 7 and Data.CELLS == 49, "7x7 constants")
	check(Data.OPEN_NEEDED == 4, "four open choices needed")
	check(Data.CHARACTERS.size() == 4, "four named characters")
	for cid in ["nora", "silas", "beatrice", "talbot"]:
		var ch: Dictionary = Data.CHARACTERS[cid]
		check(ch.has("name") and ch.has("role") and ch.has("bio"), "cast fields " + cid)
		check(str(ch["name"]).length() >= 8, "cast name " + cid)
		check(str(ch["role"]).length() >= 14, "cast role " + cid)
		check(str(ch["bio"]).length() >= 100, "cast bio substantial " + cid)
		check(ch["coat"] is Color and ch["skin"] is Color and ch["hair"] is Color and ch["hat"] is Color and ch["color"] is Color, "cast palette " + cid)
	check(Data.ENDINGS.has("develop") and Data.ENDINGS.has("dark"), "two endings")
	check(str(Data.ENDINGS["develop"]["title"]) == "RESTORE THE WATERWORKS", "clean ending title")
	check(str(Data.ENDINGS["dark"]["title"]) == "SEAL THE WATERWORKS", "sealed ending title")
	for eid in ["develop", "dark"]:
		check(str(Data.ENDINGS[eid]["sub"]).length() >= 18, "ending subtitle " + eid)
		check(str(Data.ENDINGS[eid]["body"]).length() >= 500, "ending body substantial " + eid)
	check(str(Data.STORE_COPY["tagline"]) == "The river keeps what the valves let through.", "store tagline")
	check(str(Data.STORE_COPY["line"]).find("story-rich") >= 0, "store line")
	check(PipeState.CELLS == 49 and PipeState.GRID == 7, "state constants")
	var expected_titles := ["The Intake Gate", "The Filter Beds", "The Lime Loft", "The Pump Hall", "The Flood Arch", "The Third Gate"]
	var expected_nums := ["I", "II", "III", "IV", "V", "VI"]
	for ci in range(6):
		var ch: Dictionary = Data.CHAPTERS[ci]
		check(str(ch["num"]) == expected_nums[ci], "chapter numeral %d" % ci)
		check(str(ch["title"]) == expected_titles[ci], "chapter title %d" % ci)
		check(ch.has("room") and str(ch["room"]).length() >= 12, "chapter room %d" % ci)
		check(ch["tint"] is Color and ch["accent"] is Color, "chapter palette %d" % ci)
		check(ch["intro"].size() == 4, "four intro lines %d" % ci)
		var choice: Dictionary = ch["choice"]
		check(choice.has("prompt") and choice.has("left") and choice.has("right"), "choice fields %d" % ci)
		check(choice["left"].has("label") and choice["left"].has("desc"), "choice left %d" % ci)
		check(choice["right"].has("label") and choice["right"].has("desc"), "choice right %d" % ci)
		check(str(choice["left"]["label"]) != str(choice["right"]["label"]), "choice labels differ %d" % ci)
		check(str(choice["left"]["desc"]).length() >= 60, "choice left desc %d" % ci)
		check(str(choice["right"]["desc"]).length() >= 60, "choice right desc %d" % ci)
		check(ch["outro"].has("develop") and ch["outro"].has("dark"), "outro branches %d" % ci)
		for line in ch["intro"]:
			check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "intro speaker valid %d" % ci)
			check(str(line[1]).length() > 20, "intro line substantial %d" % ci)
		for branch in ["develop", "dark"]:
			check(ch["outro"][branch].size() >= 2, "outro branch count %d %s" % [ci, branch])
			for line in ch["outro"][branch]:
				check(Data.CHARACTERS.has(str(line[0])) or str(line[0]) == "narrator", "outro speaker valid %d %s" % [ci, branch])
				check(str(line[1]).length() > 20, "outro line substantial %d %s" % [ci, branch])
	var seen_names := {}
	for g in range(24):
		var info: Dictionary = Data.level(g / 4, g % 4)
		check(int(info["number"]) == g + 1, "level number %d" % g)
		check(str(info["name"]).length() > 3 and not seen_names.has(str(info["name"])), "unique level name %d" % g)
		seen_names[str(info["name"])] = true
		check(str(info["after"]).length() > 40, "after line substantial %d" % g)
		check(str(info["line"][1]).length() > 40, "panel line substantial %d" % g)
		check(info["cast"].size() == 2, "panel cast two %d" % g)
		for cid in info["cast"]:
			check(Data.CHARACTERS.has(str(cid)), "panel cast valid %d %s" % [g, str(cid)])
	check(Data.speaker_name("narrator") == "THE WATERWORKS", "narrator label")
	for cid in ["nora", "silas", "beatrice", "talbot"]:
		check(Data.speaker_name(cid) == str(Data.CHARACTERS[cid]["name"]), "speaker name " + cid)
	check(Data.speaker_color("narrator") is Color, "narrator colour")


func _solve_clean(st: PipeState) -> void:
	for i in range(PipeState.CELLS):
		if st.level_complete:
			break
		if int(st.active[i]) == 1:
			var guard := 0
			while not st.is_aligned(i) and not st.level_complete and guard < 4:
				st.tap(i)
				guard += 1


func _test_level_data() -> void:
	check(LevelData.LEVELS.size() == 24, "24 generated panels")
	var pars: Array = []
	var paths: Array = []
	for g in range(24):
		var raw: Dictionary = LevelData.LEVELS[g]
		check(raw["masks"].size() == 49 and raw["initial_rot"].size() == 49 and raw["solution_rot"].size() == 49, "arrays 49 %d" % g)
		var act := str(raw["active"])
		check(act.length() == 49, "active length %d" % g)
		var active_count := 0
		var diff_total := 0
		var masks_ok := true
		for i in range(49):
			var m := int(raw["masks"][i])
			var r0 := int(raw["initial_rot"][i])
			var rs := int(raw["solution_rot"][i])
			check(m >= 1 and m <= 15, "mask range %d %d" % [g, i])
			check(r0 >= 0 and r0 <= 3 and rs >= 0 and rs <= 3, "rot range %d %d" % [g, i])
			var bit := act.substr(i, 1)
			check(bit == "0" or bit == "1", "active binary %d %d" % [g, i])
			var canonical := PipeState.rotate_mask(m, rs)
			if bit == "1":
				active_count += 1
				var straight := canonical == (PipeState.N | PipeState.S) or canonical == (PipeState.E | PipeState.W)
				diff_total += ((rs - r0 + 4) % 4 % 2) if straight else (rs - r0 + 4) % 4
				if _popcount(canonical) != 2:
					masks_ok = false
			else:
				if _popcount(m) != 1:
					masks_ok = false
		check(masks_ok, "path tiles have two openings, blind stubs one %d" % g)
		check(active_count == int(raw["path_len"]), "active count equals path length %d" % g)
		check(int(raw["par"]) == diff_total, "par equals canonical turn distance %d" % g)
		pars.append(int(raw["par"]))
		paths.append(active_count)
		var st = PipeState.new()
		st.start_level(g / 4, g % 4)
		check(not st.flow_done and not st.level_complete, "panel starts unsolved %d" % g)
		check(st.par == int(raw["par"]), "state par loaded %d" % g)
		check(st.active.size() == 49 and st.wet.size() == 49 and st.masks.size() == 49, "state arrays %d" % g)
		_solve_clean(st)
		check(st.level_complete and st.flow_done, "canonical solution completes %d" % g)
		check(int(st.wet[48]) == 1, "outfall wet in solution %d" % g)
		check(st.flow_count == active_count, "solution wets exactly the route %d" % g)
		var wet_matches_active := true
		for i in range(49):
			if int(st.wet[i]) != int(st.active[i]):
				wet_matches_active = false
		check(wet_matches_active, "wet set equals active route %d" % g)
		check(st.clean_flow and st.score == 100 and st.moves == st.par, "clean solution scores 100 at par %d" % g)
	check(int(pars[0]) <= 14 and int(pars[23]) >= 45, "par ramps across campaign")
	check(int(paths[0]) < int(paths[23]), "route lengthens across campaign")
	check(int(paths[0]) % 2 == 1 and int(paths[23]) % 2 == 1, "routes are odd-length Hamiltonian segments")


func _test_rotation_and_flow() -> void:
	check(PipeState.rotate_mask(1, 1) == 2 and PipeState.rotate_mask(1, 2) == 4 and PipeState.rotate_mask(1, 3) == 8, "rotate N clockwise")
	check(PipeState.rotate_mask(2, 1) == 4 and PipeState.rotate_mask(8, 1) == 1, "rotate E/W clockwise")
	check(PipeState.rotate_mask(5, 4) == 5 and PipeState.rotate_mask(5, -1) == 10, "rotate normalises period")
	check(PipeState.rotate_mask(3, 2) == 12, "two turns flip a corner")
	var st = PipeState.new()
	check(st.chapter_index == 0 and st.level_index == 0 and st.moves == 0, "new game starts at panel 1")
	check(st.rots.size() == 49 and st.masks.size() == 49 and st.active.size() == 49, "board arrays")
	# Intake is always wet at start and outfall is never wet before solving.
	check(int(st.wet[0]) == 1 and st.flow_count >= 1, "intake wet at start")
	check(int(st.wet[48]) == 0 and not st.flow_done, "outfall dry at start")
	# A blind stub can spin freely without changing flow.
	var stub := -1
	for i in range(49):
		if int(st.active[i]) == 0:
			stub = i
			break
	check(stub >= 0, "blind stub exists")
	if stub >= 0:
		var flow_before: int = st.flow_count
		var rot_before := int(st.rots[stub])
		var res: Dictionary = st.tap(stub)
		check(str(res.get("result", "")) == "ok" and int(res.get("cell", -1)) == stub, "stub tap accepted")
		check(int(st.rots[stub]) == (rot_before + 1) % 4 and st.moves == 1, "tap rotates 90 clockwise")
		check(int(res.get("rot", -1)) == int(st.rots[stub]), "result carries new rotation")
		check(st.flow_count == flow_before and int(res.get("gained", 0)) == 0, "stub spin never changes flow")
		st.rewind()
		check(int(st.rots[stub]) == rot_before and st.moves == 0, "stub rewind restores rotation")
	# Tapping all four times returns to start.
	for _k in range(4):
		st.tap(stub)
	check(int(st.rots[stub]) == int(st.init_rot[stub]) and st.moves == 4, "four taps cycle a tile")
	# Invalid index rejected.
	var before_moves: int = st.moves
	var bad: Dictionary = st.tap(99)
	check(str(bad.get("result", "")) == "invalid" and st.moves == before_moves, "invalid tap rejected")
	# Solved panel rejects further taps and results are terminal.
	var s2 = PipeState.new()
	_solve_clean(s2)
	check(s2.level_complete and s2.flow_done, "route joined")
	check(s2.clean_flow and s2.score == 100 and s2.level_hints == 0, "clean flow 100 no hints")
	check(s2.flow_count == 49 or s2.flow_count == _count_ones(s2.active), "flow count matches route")
	var m_after: int = s2.moves
	check(str(s2.tap(0).get("result", "")) == "invalid", "completed panel rejects taps")
	check(s2.moves == m_after, "moves frozen after completion")
	# Flow is a prefix of the canonical route: wet cells form connected path from intake.
	check(int(s2.wet[0]) == 1 and int(s2.wet[48]) == 1, "intake and outfall both wet when done")


func _count_ones(arr: Array) -> int:
	var n := 0
	for v in arr:
		if int(v) == 1:
			n += 1
	return n


func _test_rewind_and_reset() -> void:
	var st = PipeState.new()
	var tile := 0
	var start_rot := int(st.rots[tile])
	st.tap(tile)
	st.tap(tile)
	st.tap(tile)
	check(st.moves == 3 and int(st.rots[tile]) == (start_rot + 3) % 4, "three taps rotate three quarters")
	check(st.rewind() and int(st.rots[tile]) == (start_rot + 2) % 4 and st.moves == 2, "rewind one quarter")
	check(st.rewind() and int(st.rots[tile]) == (start_rot + 1) % 4 and st.moves == 1, "rewind two quarters")
	check(st.rewind() and int(st.rots[tile]) == start_rot and st.moves == 0, "rewind three quarters")
	check(st.history.is_empty() and not st.rewind(), "rewind on empty history returns false")
	# Rewind locked after completion.
	var s3 = PipeState.new()
	_solve_clean(s3)
	check(s3.level_complete and not s3.rewind() and s3.level_complete, "rewind locked once panel completes")
	# Reset clears board, hints, history on this panel only.
	var s4 = PipeState.new()
	s4.start_level(2, 1)
	for _k in range(3):
		var h: Dictionary = s4.find_hint()
		if int(h.get("cell", -1)) < 0:
			break
		s4.apply_hint(int(h["cell"]))
	check(s4.level_hints == 3 and s4.hints_used == 3 and s4.moves == 3, "hints counted while solving")
	s4.reset_scene()
	check(s4.moves == 0 and s4.history.is_empty() and s4.hints_used == 0 and s4.level_hints == 0, "reset clears panel state")
	check(s4.chapter_index == 2 and s4.level_index == 1, "reset keeps chapter and panel index")
	var all_initial := true
	for i in range(49):
		if int(s4.rots[i]) != int(s4.init_rot[i]):
			all_initial = false
	check(all_initial and not s4.level_complete, "reset restores exact initial rotations")
	# Reset on a solved panel reopens it without advancing.
	var s5 = PipeState.new()
	_solve_clean(s5)
	s5.reset_scene()
	check(not s5.level_complete and s5.moves == 0 and s5.chapter_index == 0 and s5.level_index == 0, "reset reopens solved panel")


func _test_hints_and_scoring() -> void:
	var st = PipeState.new()
	st.start_level(3, 2)
	var safety := 0
	while not st.level_complete and safety < 200:
		var h: Dictionary = st.find_hint()
		var cell := int(h.get("cell", -1))
		check(cell >= 0 and cell < 49, "hint cell valid %d" % safety)
		if cell < 0:
			break
		var before := int(st.rots[cell])
		var res: Dictionary = st.apply_hint(cell)
		check(str(res.get("result", "")) in ["hinted", "level_complete"], "hint result type %d" % safety)
		check(int(st.rots[cell]) == (before + 1) % 4, "hint turns tile one quarter %d" % safety)
		safety += 1
	check(st.level_complete and st.flow_done, "hint chain completes panel")
	check(st.level_hints == st.hints_used and st.level_hints > 0, "hint counters equal")
	check(st.level_hints == st.par, "hint chain takes par quarter-turns")
	check(not st.clean_flow, "hinted panel is not clean")
	check(st.score == maxi(50, 100 - st.level_hints * 8), "hint score formula")
	check(st.find_hint().get("cell", -1) == -1, "completed panel has no hint")
	# Hint on an already aligned tile is invalid.
	var s2 = PipeState.new()
	check(str(s2.apply_hint(99).get("result", "")) == "invalid", "invalid hint rejected")
	var wrong := -1
	for i in range(49):
		if int(s2.active[i]) == 0 or bool(s2.is_aligned(i)):
			wrong = i
			break
	if wrong >= 0:
		check(str(s2.apply_hint(wrong).get("result", "")) == "invalid" and s2.level_hints == 0, "hint refuses aligned or stub tile")
	# Rewind after hint restores rotation but keeps total hints used.
	var s3 = PipeState.new()
	var h3: Dictionary = s3.find_hint()
	var c3 := int(h3["cell"])
	var r3 := int(s3.rots[c3])
	s3.apply_hint(c3)
	check(int(s3.rots[c3]) == (r3 + 1) % 4 and s3.level_hints == 1, "hint rotated tile")
	check(s3.rewind() and int(s3.rots[c3]) == r3 and s3.hints_used == 1 and s3.level_hints == 1, "undo after hint restores tile, keeps hint counts")
	# Hint that lands the final turn reports level_complete and no clean flow.
	var s4 = PipeState.new()
	var guard := 0
	while not s4.level_complete and guard < 200:
		var h4: Dictionary = s4.find_hint()
		if int(h4.get("cell", -1)) < 0:
			break
		var res4: Dictionary = s4.apply_hint(int(h4["cell"]))
		guard += 1
		if s4.level_complete:
			check(str(res4.get("result", "")) == "level_complete" and bool(res4.get("hinted", false)), "final hint flags completion")
	check(s4.level_complete and not s4.clean_flow, "full hint run not clean")
	# Clean solve unaffected by hint path.
	var s5 = PipeState.new()
	_solve_clean(s5)
	check(s5.clean_flow and s5.score == 100 and s5.hints_used == 0, "clean solve unaffected by hint path")
	# Extra turns past par lose clean but still complete above hint floor.
	var s6 = PipeState.new()
	var active0 := -1
	for i in range(49):
		if int(s6.active[i]) == 1:
			active0 = i
			break
	for _k in range(4):
		s6.tap(active0)
	_solve_clean(s6)
	check(s6.level_complete and not s6.clean_flow, "wasteful solve completes without clean flow")


func _test_progression_and_endings() -> void:
	check(Data.OPEN_NEEDED == 4, "needed open choices is 4")
	var st = PipeState.new()
	var plan := ["develop", "develop", "develop", "develop", "dark", "dark"]
	for ci in range(6):
		check(st.chapter_index == ci and st.level_index == 0, "chapter start %d" % ci)
		for li in range(4):
			check(st.level_index == li, "panel index %d %d" % [ci, li])
			_solve_clean(st)
			check(st.level_complete, "panel %d completed via solve" % (ci * 4 + li + 1))
			var ended: bool = st.advance_level()
			check(ended == (li == 3), "chapter ends only after fourth panel %d %d" % [ci, li])
		check(st.chapter_complete and not st.level_complete, "chapter complete flag %d" % ci)
		check(st.choose("bogus") == "invalid", "invalid choice rejected %d" % ci)
		var got: String = st.choose(plan[ci])
		check(got != "invalid" and st.choice_made(), "choice accepted %d" % ci)
		check(st.choose("dark") == "invalid", "choice locked after first pick %d" % ci)
		var nxt: String = st.advance_after_choice()
		if ci < 5:
			check(nxt == "next_chapter" and st.chapter_index == ci + 1, "advance to next chapter %d" % ci)
		else:
			check(nxt == "ending" and st.is_finished(), "advance to ending after chapter 6")
	check(st.develop_count() == 4, "four opens counted")
	check(st.ending == "develop", "restore ending with four opens")
	check(st.is_finished() and st.is_last_chapter(), "finished flags")
	for dev_count in [0, 1, 2, 3]:
		var s2 = PipeState.new()
		for ci in range(6):
			s2.start_level(ci, 0)
			var pick := "develop" if ci < dev_count else "dark"
			s2.start_level(ci, 3)
			_solve_clean(s2)
			s2.advance_level()
			check(s2.chapter_complete, "fast chapter complete %d %d" % [dev_count, ci])
			s2.choose(pick)
			var nx: String = s2.advance_after_choice()
			if ci == 5:
				check(nx == "ending" and s2.ending == "dark", "sealed ending for %d opens" % dev_count)
				check(s2.develop_count() == dev_count, "open count matches %d" % dev_count)
	st.start_new_game()
	check(st.choices.is_empty() and st.ending == "" and not st.is_finished() and st.chapter_index == 0, "new game resets ending state")
	check(st.total_levels() == 24 and st.current_level_number() == 1, "total panels and numbering")


func _test_save_load_and_corruption() -> void:
	var st = PipeState.new()
	st.start_level(2, 2)
	var h: Dictionary = st.find_hint()
	st.apply_hint(int(h["cell"]))
	h = st.find_hint()
	st.apply_hint(int(h["cell"]))
	for i in range(49):
		if int(st.active[i]) == 1 and not bool(st.is_aligned(i)):
			st.tap(i)
			break
	var snap: Dictionary = st.serialize()
	var s2 = PipeState.new()
	s2.load_dict(snap)
	check(s2.chapter_index == 2 and s2.level_index == 2, "load restores position")
	check(s2.moves == st.moves and s2.hints_used == st.hints_used and s2.level_hints == st.level_hints, "load restores counts")
	var same_rots := true
	for i in range(49):
		if int(s2.rots[i]) != int(st.rots[i]):
			same_rots = false
	check(same_rots, "load restores rotations")
	check(s2.history.size() == st.history.size(), "load restores history length")
	check(s2.rewind(), "rewind after load works")
	var txt := JSON.stringify(s2.serialize())
	var parsed: Variant = JSON.parse_string(txt)
	check(parsed is Dictionary, "serialized JSON parses")
	var s3 = PipeState.new()
	s3.load_dict(parsed)
	check(s3.chapter_index == s2.chapter_index and s3.level_index == s2.level_index and s3.history.size() == s2.history.size(), "JSON round-trip preserves state")
	var s4 = PipeState.new()
	s4.load_dict({"chapter_index": "x", "level_index": -5, "history": "broken", "choices": 9, "ending": "bogus"})
	check(s4.rots.size() == 49 and s4.chapter_index >= 0 and s4.chapter_index <= 5 and s4.ending == "", "corrupt save degrades safely")
	# Completed panel and chapter-choice state round-trip.
	var s5 = PipeState.new()
	s5.start_level(0, 3)
	_solve_clean(s5)
	s5.advance_level()
	check(s5.chapter_complete, "mid progression ready")
	s5.choose("develop")
	var s6 = PipeState.new()
	s6.load_dict(s5.serialize())
	check(s6.chapter_complete and s6.choice_made() and str(s6.choices[0]) == "develop", "completed chapter round-trips")
	check(s6.advance_after_choice() == "next_chapter" and s6.chapter_index == 1, "loaded chapter can advance")
	# Finished ending round-trips.
	var s7 = PipeState.new()
	s7.ending = "dark"
	s7.chapter_index = 5
	s7.chapter_complete = true
	s7.choices = ["dark", "dark", "dark", "dark", "dark", "dark"]
	var s8 = PipeState.new()
	s8.load_dict(s7.serialize())
	check(s8.is_finished() and s8.ending == "dark" and s8.develop_count() == 0, "ending state survives save")


func _test_meta_state() -> void:
	var test_path := "user://waterworks_meta_test.json"
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var m = MetaState.new(test_path)
	check(not m.has_progress() and m.endings_seen.is_empty(), "fresh meta empty")
	check(m.get_setting("sound_on") and not m.get_setting("reduce_motion"), "default settings")
	m.set_setting("reduce_motion", true)
	m.set_setting("large_text", true)
	check(m.get_setting("reduce_motion") and m.get_setting("large_text"), "setting toggles")
	var st = PipeState.new()
	_solve_clean(st)
	m.save_progress(st)
	check(m.has_progress(), "progress saved")
	check(m.seen_characters.has("nora") and m.seen_characters.has("silas"), "nora and silas unlocked at start")
	check(not m.seen_characters.has("beatrice") and not m.seen_characters.has("talbot"), "later cast locked in chapter 1")
	m.mark_character("beatrice")
	check(m.seen_characters.has("beatrice"), "mark character unlocks")
	m.mark_character("nobody")
	check(not m.seen_characters.has("nobody"), "unknown character ignored")
	m.mark_ending("develop")
	check(m.has_ending("develop") and not m.has_ending("dark"), "mark ending")
	m.mark_ending("bogus")
	check(not m.has_ending("bogus"), "unknown ending ignored")
	var m2 = MetaState.new(test_path)
	m2.load_save()
	check(m2.get_setting("reduce_motion") and m2.get_setting("large_text"), "settings persisted")
	check(m2.has_progress(), "progress persisted")
	check(m2.seen_characters.has("beatrice") and m2.endings_seen.has("develop"), "characters and endings persisted")
	var st2 = PipeState.new()
	st2.load_dict(m2.load_progress())
	check(st2.level_complete and st2.flow_done, "progress reload usable")
	var f := FileAccess.open(test_path, FileAccess.WRITE)
	f.store_string("{not json at all")
	f.close()
	var m3 = MetaState.new(test_path)
	m3.load_save()
	check(not m3.has_progress() and m3.settings.has("sound_on"), "corrupt save ignored")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var s_b = PipeState.new()
	s_b.chapter_index = 1
	m3.save_progress(s_b)
	check(m3.seen_characters.has("beatrice") and not m3.seen_characters.has("talbot"), "beatrice unlocks in chapter 2")
	var s_t = PipeState.new()
	s_t.chapter_index = 2
	m3.save_progress(s_t)
	check(m3.seen_characters.has("talbot"), "talbot unlocks in chapter 3")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))