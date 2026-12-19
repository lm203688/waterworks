extends RefCounted
## Pure, deterministic 7x7 rotating-pipe rules for Hidden Ones: The Waterworks.
## Every valve panel is a 7x7 brass pipe grid. Tap a tile to turn it 90 degrees
## clockwise. Water enters at Intake (0,0), follows connected openings, and the
## panel is restored when it reaches Outfall (6,6).
## HINT advances the next misaligned path tile one quarter-turn toward the
## canonical solution. UNDO and RESET are free; there is no timer or fail state.

const Data = preload("res://scripts/data.gd")
const LevelData = preload("res://scripts/level_data.gd")

const GRID := 7
const CELLS := 49
const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const CHOICE_REQUIRED := 4
const N := 1
const E := 2
const S := 4
const W := 8
const DIRS := [N, E, S, W]

var masks: Array = []            # 49 ints: base opening bitmask (N/E/S/W)
var init_rot: Array = []         # 49 ints: initial clockwise rotation 0..3
var solution_rot: Array = []     # 49 ints: canonical clockwise rotation
var active: Array = []           # 49 ints: 1 if on the path / rotatable solution tile
var rots: Array = []             # 49 ints: current rotation 0..3
var wet: Array = []              # 49 ints: 1 if reachable from the Intake
var flow_count: int = 0
var aligned_count: int = 0
var flow_done: bool = false
var moves: int = 0
var par: int = 0
var hints_used: int = 0
var level_hints: int = 0
var score: int = 0
var clean_flow: bool = false
var chapter_complete: bool = false
var level_complete: bool = false
var chapter_index: int = 0
var level_index: int = 0
var choices: Array = []
var ending: String = ""
var history: Array = []
var stuck: bool = false


func _init() -> void:
	start_new_game()


func start_new_game() -> void:
	chapter_index = 0
	level_index = 0
	choices = []
	ending = ""
	hints_used = 0
	chapter_complete = false
	level_complete = false
	_load_level()


func start_chapter(ci: int) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = 0
	chapter_complete = false
	level_complete = false
	_load_level()


func start_level(ci: int, li: int) -> void:
	chapter_index = clampi(ci, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(li, 0, LEVELS_PER_CHAPTER - 1)
	chapter_complete = false
	level_complete = false
	_load_level()


func _load_level() -> void:
	var lv: Dictionary = Data.level(chapter_index, level_index)
	par = int(lv["par"])
	masks = []
	for v in lv["masks"]:
		masks.append(int(v))
	init_rot = []
	for v in lv["initial_rot"]:
		init_rot.append(int(v) % 4)
	solution_rot = []
	for v in lv["solution_rot"]:
		solution_rot.append(int(v) % 4)
	active = []
	var act := str(lv["active"])
	for i in range(CELLS):
		active.append(1 if act.substr(i, 1) == "1" else 0)
	rots = init_rot.duplicate()
	wet = []
	for _i in range(CELLS):
		wet.append(0)
	history = []
	moves = 0
	hints_used = 0
	level_hints = 0
	score = 0
	clean_flow = false
	level_complete = false
	stuck = false
	_recompute_flow()


static func rotate_mask(mask: int, rot: int) -> int:
	var r := ((rot % 4) + 4) % 4
	if r == 0:
		return mask & 15
	return ((mask << r) | (mask >> (4 - r))) & 15


func tile_mask(flat: int) -> int:
	if flat < 0 or flat >= CELLS:
		return 0
	return rotate_mask(int(masks[flat]), int(rots[flat]))


func _recompute_flow() -> void:
	wet = []
	for _i in range(CELLS):
		wet.append(0)
	aligned_count = 0
	for i in range(CELLS):
		if int(active[i]) == 1 and tile_mask(i) == rotate_mask(int(masks[i]), int(solution_rot[i])):
			aligned_count += 1
	# BFS from the Intake (0,0). Water only enters when the Intake tile is turned
	# to show its west flange, and the panel only completes when the Outfall tile
	# shows its east flange, so both end tiles must be aligned for the water to
	# leave the works.
	var queue: Array = []
	if (tile_mask(0) & W) != 0:
		wet[0] = 1
		queue.append(0)
	var head := 0
	while head < queue.size():
		var cur := int(queue[head])
		head += 1
		var m := tile_mask(cur)
		var r := cur / GRID
		var c := cur % GRID
		for d in range(4):
			var bit: int = int(DIRS[d])
			if (m & bit) == 0:
				continue
			var nr := r
			var nc := c
			if d == 0:
				nr -= 1
			elif d == 1:
				nc += 1
			elif d == 2:
				nr += 1
			else:
				nc -= 1
			if nr < 0 or nr >= GRID or nc < 0 or nc >= GRID:
				continue
			var nxt := nr * GRID + nc
			if int(wet[nxt]) == 1:
				continue
			if (tile_mask(nxt) & rotate_mask(bit, 2)) != 0:
				wet[nxt] = 1
				queue.append(nxt)
	flow_count = 0
	for v in wet:
		if int(v) == 1:
			flow_count += 1
	flow_done = int(wet[48]) == 1 and (tile_mask(48) & E) != 0


func is_wet(flat: int) -> bool:
	return flat >= 0 and flat < CELLS and int(wet[flat]) == 1


func canonical_mask(flat: int) -> int:
	if flat < 0 or flat >= CELLS:
		return 0
	return rotate_mask(int(masks[flat]), int(solution_rot[flat]))


func is_aligned(flat: int) -> bool:
	# A two-opening pipe is unchanged by a half-turn, so alignment compares the
	# effective opening mask rather than the raw rotation index.
	return flat >= 0 and flat < CELLS and int(active[flat]) == 1 and tile_mask(flat) == canonical_mask(flat)


func tap(flat: int) -> Dictionary:
	if flat < 0 or flat >= CELLS or level_complete or chapter_complete or ending != "":
		return {"result": "invalid", "cell": flat}
	var prev_flow := flow_count
	var prev_rot := int(rots[flat])
	var next_rot := (prev_rot + 1) % 4
	history.append({"cell": flat, "prev": prev_rot, "next": next_rot})
	rots[flat] = next_rot
	moves += 1
	_recompute_flow()
	if flow_done:
		level_complete = true
		clean_flow = level_hints == 0 and moves <= par
		score = 100 if clean_flow else maxi(50, 100 - level_hints * 8)
		return {"result": "level_complete", "cell": flat, "rot": next_rot, "flow": flow_count, "gained": flow_count - prev_flow, "clean": clean_flow}
	return {"result": "ok", "cell": flat, "rot": next_rot, "flow": flow_count, "gained": flow_count - prev_flow}


func rewind() -> bool:
	if history.is_empty() or level_complete or chapter_complete or ending != "":
		return false
	var last: Variant = history.pop_back()
	var flat := -1
	var prev := 0
	if last is Dictionary:
		flat = int(last.get("cell", -1))
		prev = int(last.get("prev", 0))
	elif last is int or last is float:
		flat = int(last)
	if flat < 0 or flat >= CELLS:
		return false
	prev = ((prev % 4) + 4) % 4
	rots[flat] = prev
	moves = maxi(0, moves - 1)
	level_complete = false
	clean_flow = false
	_recompute_flow()
	return true


func reset_scene() -> void:
	_load_level()


func find_hint() -> Dictionary:
	if level_complete or chapter_complete or ending != "":
		return {"cell": -1, "rot": 0, "remaining": 0}
	var remaining := 0
	var first := -1
	for i in range(CELLS):
		if int(active[i]) == 1 and tile_mask(i) != canonical_mask(i):
			remaining += 1
			if first < 0:
				first = i
	if first < 0:
		return {"cell": -1, "rot": 0, "remaining": 0}
	return {"cell": first, "rot": (int(rots[first]) + 1) % 4, "remaining": remaining}


func apply_hint(flat: int) -> Dictionary:
	if flat < 0 or flat >= CELLS or level_complete or chapter_complete or ending != "":
		return {"result": "invalid", "cell": flat}
	if int(active[flat]) != 1 or tile_mask(flat) == canonical_mask(flat):
		return {"result": "invalid", "cell": flat}
	var prev_flow := flow_count
	var prev_rot := int(rots[flat])
	var next_rot := (prev_rot + 1) % 4
	history.append({"cell": flat, "prev": prev_rot, "next": next_rot})
	rots[flat] = next_rot
	level_hints += 1
	hints_used += 1
	moves += 1
	_recompute_flow()
	if flow_done:
		level_complete = true
		clean_flow = false
		score = maxi(50, 100 - level_hints * 8)
		return {"result": "level_complete", "cell": flat, "rot": next_rot, "flow": flow_count, "gained": flow_count - prev_flow, "clean": false, "hinted": true}
	return {"result": "hinted", "cell": flat, "rot": next_rot, "flow": flow_count, "gained": flow_count - prev_flow}


func remaining_turns() -> int:
	var n := 0
	for i in range(CELLS):
		if int(active[i]) == 1 and tile_mask(i) != canonical_mask(i):
			n += 1
	return n


func advance_level() -> bool:
	if level_index < LEVELS_PER_CHAPTER - 1:
		level_index += 1
		chapter_complete = false
		_load_level()
		return false
	chapter_complete = true
	level_complete = false
	return true


func choose(choice_id: String) -> String:
	if not (choice_id == "develop" or choice_id == "dark"):
		return "invalid"
	if not chapter_complete or choices.size() > chapter_index:
		return "invalid"
	choices.append(choice_id)
	return choice_id


func choice_made() -> bool:
	return choices.size() > chapter_index


func develop_count() -> int:
	var n := 0
	for c in choices:
		if str(c) == "develop":
			n += 1
	return n


func advance_after_choice() -> String:
	if ending != "" or not chapter_complete or not choice_made():
		return "invalid"
	if chapter_index >= Data.CHAPTERS.size() - 1:
		ending = "develop" if develop_count() >= CHOICE_REQUIRED else "dark"
		return "ending"
	chapter_index += 1
	level_index = 0
	chapter_complete = false
	level_complete = false
	_load_level()
	return "next_chapter"


func current_chapter() -> Dictionary:
	return Data.chapter(chapter_index)


func current_level() -> Dictionary:
	return Data.level(chapter_index, level_index)


func current_level_number() -> int:
	return chapter_index * LEVELS_PER_CHAPTER + level_index + 1


func total_levels() -> int:
	return TOTAL_LEVELS


func is_finished() -> bool:
	return ending != ""


func is_last_chapter() -> bool:
	return chapter_index >= Data.CHAPTERS.size() - 1


func goal_progress_text() -> String:
	if level_complete:
		if clean_flow:
			return "CLEAN FLOW · 0 HINTS · %d TURNS" % par
		return "PRESSURE RESTORED · %d HINT%s" % [level_hints, "" if level_hints == 1 else "S"]
	if level_hints > 0:
		return "FLOW %d / 49 · ALIGNED %d / 49 · %d HINT%s" % [flow_count, aligned_count, level_hints, "" if level_hints == 1 else "S"]
	return "FLOW %d / 49 · ALIGNED %d / 49" % [flow_count, aligned_count]


func serialize() -> Dictionary:
	return {
		"chapter_index": chapter_index,
		"level_index": level_index,
		"history": history.duplicate(true),
		"choices": choices.duplicate(),
		"ending": ending,
		"level_hints": level_hints,
		"chapter_complete": chapter_complete,
		"level_complete": level_complete,
	}


func load_dict(d: Dictionary) -> void:
	var raw_ci: Variant = d.get("chapter_index", 0)
	var raw_li: Variant = d.get("level_index", 0)
	chapter_index = clampi(int(raw_ci) if (raw_ci is int or raw_ci is float) else 0, 0, Data.CHAPTERS.size() - 1)
	level_index = clampi(int(raw_li) if (raw_li is int or raw_li is float) else 0, 0, LEVELS_PER_CHAPTER - 1)
	choices = []
	var raw_choices: Variant = d.get("choices", [])
	if raw_choices is Array:
		for c in raw_choices:
			if str(c) == "develop" or str(c) == "dark":
				choices.append(str(c))
			if choices.size() > Data.CHAPTERS.size():
				break
	var raw_ending: Variant = d.get("ending", "")
	ending = str(raw_ending) if (raw_ending is String and Data.ENDINGS.has(raw_ending)) else ""
	_load_level()
	var raw_hints: Variant = d.get("level_hints", 0)
	level_hints = maxi(0, int(raw_hints) if (raw_hints is int or raw_hints is float) else 0)
	hints_used = level_hints
	var raw_history: Variant = d.get("history", [])
	var saved_history: Array = raw_history if raw_history is Array else []
	for raw in saved_history:
		var flat := -1
		var prev := 0
		var next := -1
		if raw is Dictionary:
			flat = int(raw.get("cell", -1))
			prev = int(raw.get("prev", 0))
			next = int(raw.get("next", -1))
		elif raw is int or raw is float:
			flat = int(raw)
		if flat < 0 or flat >= CELLS:
			continue
		prev = ((prev % 4) + 4) % 4
		if next < 0 or next > 3:
			next = (prev + 1) % 4
		history.append({"cell": flat, "prev": prev, "next": next})
		rots[flat] = next
	moves = history.size()
	_recompute_flow()
	chapter_complete = bool(d.get("chapter_complete", false)) and choices.size() > chapter_index
	level_complete = bool(d.get("level_complete", false)) and flow_done
	clean_flow = level_complete and level_hints == 0 and moves <= par
	score = 0
	if level_complete:
		score = 100 if clean_flow else maxi(50, 100 - level_hints * 8)