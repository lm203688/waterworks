extends Control
## The 7x7 brass valve board: 49 rotatable pipe tiles in an iron waterworks
## frame. Water enters at Intake (0,0) and reaches Outfall (6,6) when openings
## line up. Pure procedural _draw().

signal cell_clicked(flat: int)

const Data = preload("res://scripts/data.gd")

const GRID := 7
const GAP := 2.6
const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")

var state: RefCounted = null
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var accent := Color(0.54, 0.86, 0.90)
var tint := Color(0.045, 0.085, 0.110)
var hover_cell := -1
var hint_anchor := -1
var hint_state := 0
var deny_time := 0.0
var deny_cell := -1
var rings: Array = []
var particles: Array = []
var complete_flash := 0.0
var _board_level := -1
var _last_wet: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_chapter(ci: int) -> void:
	var ch: Dictionary = Data.chapter(ci)
	accent = ch["accent"]
	tint = ch["tint"]
	queue_redraw()


func _process(delta: float) -> void:
	if not reduce_motion:
		anim_time += delta
	deny_time = maxf(0.0, deny_time - delta)
	complete_flash = maxf(0.0, complete_flash - delta * 1.6)
	for i in range(rings.size() - 1, -1, -1):
		rings[i]["age"] = float(rings[i]["age"]) + delta
		if float(rings[i]["age"]) > 0.52:
			rings.remove_at(i)
	for i in range(particles.size() - 1, -1, -1):
		var p: Dictionary = particles[i]
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			particles.remove_at(i)
			continue
		var vel: Vector2 = p["vel"]
		vel.y += float(p.get("grav", 4.0)) * delta
		vel *= 0.965
		p["vel"] = vel
		p["pos"] = p["pos"] + vel * delta
		p["rot"] = float(p["rot"]) + float(p["spin"]) * delta
	if not reduce_motion or not particles.is_empty() or not rings.is_empty() or complete_flash > 0.0:
		queue_redraw()


func _sync_level() -> void:
	if state == null:
		return
	var lv: int = state.current_level_number()
	if lv != _board_level:
		_board_level = lv
		rings.clear()
		particles.clear()
		hint_anchor = -1
		hint_state = 0
		hover_cell = -1
		deny_time = 0.0
		deny_cell = -1
		complete_flash = 0.0
		_last_wet = {}
		if state.wet.size() == 49:
			for i in range(49):
				_last_wet[i] = int(state.wet[i])


func clear_fx() -> void:
	rings.clear()
	particles.clear()
	deny_time = 0.0
	deny_cell = -1
	hint_anchor = -1
	hint_state = 0
	complete_flash = 0.0
	hover_cell = -1
	queue_redraw()


func clear_hint() -> void:
	hint_anchor = -1
	hint_state = 0
	queue_redraw()


func play_hint(cell_idx: int, want_state: int = 0) -> void:
	hint_anchor = cell_idx
	hint_state = want_state
	if not reduce_motion:
		_spark(_cell_center(maxi(0, cell_idx)), 6, Color(1.0, 0.84, 0.48), 24.0, 0.44, 1.0)
	queue_redraw()


func play_deny(cell: int = -1) -> void:
	deny_time = 0.28
	deny_cell = cell
	hint_anchor = -1
	hint_state = 0
	queue_redraw()


func _spark(pos: Vector2, count: int, color: Color, speed: float, life: float, grav: float = 2.0) -> void:
	if reduce_motion:
		return
	for _i in range(count):
		var a := randf() * TAU
		var v := speed * (0.25 + randf())
		particles.append({
			"pos": pos + Vector2(cos(a), sin(a)) * randf() * 3.0,
			"vel": Vector2(cos(a), sin(a)) * v + Vector2(0.0, -3.0),
			"life": life * (0.55 + randf() * 0.65),
			"max": life,
			"color": color.lerp(Color(0.94, 1.0, 1.0), 0.18 + randf() * 0.42),
			"size": 0.7 + randf() * 1.4,
			"rot": randf() * TAU,
			"spin": (randf() - 0.5) * 6.0,
			"grav": grav,
		})


func play_result(res: Dictionary) -> void:
	if state == null:
		return
	var result := str(res.get("result", ""))
	var cell := int(res.get("cell", -1))
	if result == "invalid":
		play_deny(cell)
		return
	if cell < 0 or cell >= 49:
		queue_redraw()
		return
	hint_anchor = -1
	hint_state = 0
	deny_time = 0.0
	deny_cell = -1
	rings.append({"flat": cell, "age": 0.0})
	var wet_now := state.is_wet(cell) if state.has_method("is_wet") else false
	if not reduce_motion:
		if wet_now:
			_spark(_cell_center(cell), 9, Color(0.58, 0.92, 0.98), 36.0, 0.48, 2.0)
		else:
			_spark(_cell_center(cell), 4, Color(0.96, 0.74, 0.40), 22.0, 0.34, -1.0)
	if state.wet.size() == 49:
		var newly_wet := 0
		for i in range(49):
			if int(state.wet[i]) == 1 and int(_last_wet.get(i, 0)) == 0:
				newly_wet += 1
				_last_wet[i] = 1
			elif int(state.wet[i]) == 0:
				_last_wet[i] = 0
		if newly_wet > 1 and not reduce_motion:
			_spark(_cell_center(48), 6, Color(0.92, 1.0, 1.0), 46.0, 0.54, 2.0)
	if state.level_complete:
		complete_flash = 1.0
		_spark(_cell_center(48), 16, Color(0.92, 1.0, 1.0), 62.0, 0.72, 1.0)
		_spark(_cell_center(cell), 10, Color(1.0, 0.90, 0.58), 48.0, 0.62, -1.0)
	queue_redraw()


func grid_rect() -> Rect2:
	var pad := clampf(minf(size.x, size.y) * 0.052, 9.0, 22.0)
	return Rect2(pad, pad, maxf(10.0, size.x - pad * 2.0), maxf(10.0, size.y - pad * 2.0))


func inner_rect() -> Rect2:
	return grid_rect()


func cell_size() -> float:
	var gr := grid_rect()
	return (minf(gr.size.x, gr.size.y) - GAP * float(GRID - 1)) / float(GRID)


func cell_rect(flat: int) -> Rect2:
	var gr := grid_rect()
	var cs := cell_size()
	var r := flat / GRID
	var c := flat % GRID
	return Rect2(gr.position.x + float(c) * (cs + GAP), gr.position.y + float(r) * (cs + GAP), cs, cs)


func _cell_center(flat: int) -> Vector2:
	return cell_rect(flat).get_center()


func idx_from_pos(pos: Vector2) -> int:
	if size.x < 20.0:
		return -1
	var gr := grid_rect()
	if not gr.grow(2.0).has_point(pos):
		return -1
	var cs := cell_size()
	var stride := cs + GAP
	var c := int(floor((pos.x - gr.position.x) / stride))
	var r := int(floor((pos.y - gr.position.y) / stride))
	if r < 0 or r >= GRID or c < 0 or c >= GRID:
		return -1
	var cr := cell_rect(r * GRID + c)
	if not cr.grow(1.0).has_point(pos):
		return -1
	return r * GRID + c


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hi := idx_from_pos((event as InputEventMouseMotion).position)
		if hi != hover_cell:
			hover_cell = hi
			queue_redraw()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var idx := idx_from_pos(mb.position)
			if idx >= 0:
				accept_event()
				cell_clicked.emit(idx)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var idx2 := idx_from_pos(st.position)
			if idx2 >= 0:
				accept_event()
				cell_clicked.emit(idx2)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		if hover_cell != -1:
			hover_cell = -1
			queue_redraw()


func _fill_round_rect(rect: Rect2, col: Color, radius: float) -> void:
	var rad := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	if rad <= 0.4:
		draw_rect(rect, col)
		return
	draw_rect(Rect2(rect.position.x + rad, rect.position.y, rect.size.x - rad * 2.0, rect.size.y), col)
	draw_rect(Rect2(rect.position.x, rect.position.y + rad, rect.size.x, rect.size.y - rad * 2.0), col)
	draw_circle(Vector2(rect.position.x + rad, rect.position.y + rad), rad, col)
	draw_circle(Vector2(rect.end.x - rad, rect.position.y + rad), rad, col)
	draw_circle(Vector2(rect.position.x + rad, rect.end.y - rad), rad, col)
	draw_circle(Vector2(rect.end.x - rad, rect.end.y - rad), rad, col)


func _draw_pipe(center: Vector2, cs: float, mask: int, wet: bool, active: bool, pulse: float) -> void:
	var half := cs * 0.5
	var thick := cs * (0.135 if active else 0.095)
	var base_col := Color(0.62, 0.46, 0.24, 0.95)
	var hi_col := Color(0.92, 0.74, 0.42, 0.95)
	if wet:
		base_col = Color(0.24, 0.68, 0.78, 0.96)
		hi_col = Color(0.74, 0.98, 1.0, 0.98)
	elif not active:
		base_col = Color(0.36, 0.34, 0.30, 0.90)
		hi_col = Color(0.60, 0.56, 0.46, 0.80)
	# Outer dark groove and brass body for each open arm.
	for d in range(4):
		var bit: int = 1 << d
		if (mask & bit) == 0:
			continue
		var dir := Vector2.ZERO
		if d == 0:
			dir = Vector2(0, -1)
		elif d == 1:
			dir = Vector2(1, 0)
		elif d == 2:
			dir = Vector2(0, 1)
		else:
			dir = Vector2(-1, 0)
		var end := center + dir * half
		if wet:
			draw_line(center, end, Color(0.36, 0.86, 0.94, 0.16 + 0.08 * pulse), thick * 2.1, true)
		draw_line(center, end, Color(0.04, 0.05, 0.06, 0.95), thick + 2.4, true)
		draw_line(center, end, base_col, thick, true)
		draw_line(center + dir * cs * 0.06 - dir.orthogonal() * thick * 0.22, end - dir * cs * 0.06 - dir.orthogonal() * thick * 0.22, hi_col, maxf(0.8, thick * 0.22), true)
		# Brass collar at the tile rim.
		draw_circle(end - dir * 1.5, thick * 0.58, Color(0.94, 0.78, 0.48, 0.92 if not wet else 0.86))
		if wet:
			draw_circle(end - dir * 1.5, thick * 0.30, Color(0.84, 0.99, 1.0, 0.96))
	# Centre joint hub.
	draw_circle(center, thick * 0.78, Color(0.045, 0.055, 0.060, 0.98))
	draw_circle(center, thick * 0.52, base_col)
	draw_circle(center, thick * 0.22, Color(0.96, 0.84, 0.56, 0.90))
	if wet:
		draw_circle(center, thick * 0.36, Color(0.82, 1.0, 1.0, 0.94))


func _draw() -> void:
	if size.x < 30.0 or state == null:
		return
	var w := size.x
	var h := size.y
	var pulse := 0.5 + 0.5 * sin(anim_time * 2.6 if not reduce_motion else 0.0)
	# Iron casing with brass lip and corner bolts.
	draw_rect(Rect2(0, 0, w, h), Color(0.022, 0.040, 0.050, 0.98))
	draw_rect(Rect2(0, 0, w, h), Color(tint.r + 0.12, tint.g + 0.14, tint.b + 0.14, 0.80), false, 2.0)
	draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color(0.72, 0.54, 0.30, 0.58), false, 1.0)
	for corner in [Vector2(7, 7), Vector2(w - 11, 7), Vector2(7, h - 11), Vector2(w - 11, h - 11)]:
		draw_circle(corner, 2.6, Color(0.84, 0.66, 0.36, 0.92))
		draw_circle(corner, 1.1, Color(0.16, 0.12, 0.08, 0.95))
	var cs := cell_size()
	# Recessed backing plate.
	var gr := grid_rect()
	draw_rect(Rect2(gr.position.x - 3.0, gr.position.y - 3.0, gr.size.x + 6.0, gr.size.y + 6.0), Color(0.012, 0.028, 0.036, 0.98))
	# Subtle diagonal hatching on the plate.
	for k in range(0, int(w + h), 28):
		draw_line(Vector2(maxf(0.0, k - h), minf(h, k)), Vector2(minf(w, k), maxf(0.0, k - w)), Color(0.32, 0.52, 0.56, 0.035), 1.0)
	for flat in range(49):
		var rect := cell_rect(flat)
		var c := rect.get_center()
		var wet := false
		if state.wet.size() == 49:
			wet = int(state.wet[flat]) == 1
		var active := int(state.active[flat]) == 1
		var aligned := active and int(state.rots[flat]) == int(state.solution_rot[flat])
		# Cell recess.
		var bg := Color(0.036, 0.065, 0.078, 0.98)
		if wet:
			bg = Color(0.035, 0.125, 0.150, 0.98)
		_fill_round_rect(rect, Color(0.012, 0.022, 0.028, 0.98), cs * 0.16)
		_fill_round_rect(rect.grow(-1.0), bg, cs * 0.14)
		# Cell rim: brass for active path tile, dull iron for blind stub.
		var rim := Color(0.72, 0.55, 0.30, 0.72) if active else Color(0.38, 0.42, 0.42, 0.52)
		if wet:
			rim = Color(0.56, 0.92, 0.98, 0.88)
		elif aligned:
			rim = Color(0.98, 0.82, 0.48, 0.92)
		if high_contrast:
			rim = rim.lightened(0.25)
		draw_rect(rect.grow(-1.0), rim, false, 1.3 if active else 0.8)
		# Water glow behind wet cells.
		if wet:
			draw_circle(c, cs * 0.42, Color(accent.r, accent.g, accent.b, 0.08 + 0.05 * pulse))
		# The pipe itself.
		var m := 0
		if state.has_method("tile_mask"):
			m = int(state.tile_mask(flat))
		elif state.masks.size() == 49:
			m = ((int(state.masks[flat]) << int(state.rots[flat])) | (int(state.masks[flat]) >> (4 - int(state.rots[flat])))) & 15
		_draw_pipe(c, cs, m, wet, active, pulse)
		# Intake / outfall flange markers.
		if flat == 0:
			draw_colored_polygon(PackedVector2Array([Vector2(rect.position.x - 1, c.y - cs * 0.18), Vector2(rect.position.x - 1, c.y + cs * 0.18), Vector2(rect.position.x + cs * 0.13, c.y)]), Color(0.56, 0.92, 0.98, 0.96))
		if flat == 48:
			draw_colored_polygon(PackedVector2Array([Vector2(rect.end.x + 1, c.y - cs * 0.18), Vector2(rect.end.x + 1, c.y + cs * 0.18), Vector2(rect.end.x - cs * 0.13, c.y)]), Color(1.0, 0.82, 0.48, 0.96))
		# Hover highlight.
		if flat == hover_cell and not state.level_complete:
			draw_rect(rect.grow(1.5), Color(1.0, 0.96, 0.82, 0.65), false, 1.4)
	# Deny flash.
	if deny_time > 0.0 and deny_cell >= 0 and deny_cell < 49:
		var dr := cell_rect(deny_cell)
		draw_rect(dr.grow(1.5), Color(0.96, 0.34, 0.28, 0.8 * (deny_time / 0.28)), false, 2.0)
	# Tap rings.
	for ring in rings:
		var rr := cell_rect(int(ring.get("flat", 0)))
		var age := float(ring.get("age", 0.0))
		var f := clampf(age / 0.52, 0.0, 1.0)
		draw_arc(rr.get_center(), cs * (0.20 + 0.48 * f), 0.0, TAU, 26, Color(0.96, 0.88, 0.62, 0.72 * (1.0 - f)), 1.4, true)
	# Hint ring and rotation chevron.
	if hint_anchor >= 0 and hint_anchor < 49:
		var hr := cell_rect(hint_anchor)
		var hc := hr.get_center()
		var hp := 0.65 + 0.35 * pulse
		draw_arc(hc, cs * 0.48, 0.0, TAU, 30, Color(1.0, 0.84, 0.44, hp), 2.2, true)
		draw_arc(hc, cs * 0.36, -PI * 0.5, PI * 0.55, 18, Color(1.0, 0.94, 0.72, 0.88), 1.5, true)
		var tip := hc + Vector2(cos(PI * 0.55), sin(PI * 0.55)) * cs * 0.36
		draw_colored_polygon(PackedVector2Array([tip + Vector2(4, 2), tip + Vector2(-3, 5), tip + Vector2(-1, -3)]), Color(1.0, 0.88, 0.56, 0.95))
	# Completion flash sheen.
	if complete_flash > 0.0:
		var cf := clampf(complete_flash, 0.0, 1.0)
		draw_rect(Rect2(0, 0, w, h), Color(0.70, 0.98, 1.0, 0.14 * cf))
		draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(1.0, 0.88, 0.56, 0.80 * cf), false, 2.0)
	# Particles.
	for p in particles:
		var life := float(p.get("life", 0.0))
		var max_life := maxf(0.001, float(p.get("max", 1.0)))
		var a := clampf(life / max_life, 0.0, 1.0)
		var col: Color = p.get("color", Color(1, 1, 1))
		col.a *= a
		draw_circle(p.get("pos", Vector2.ZERO), float(p.get("size", 1.0)), col)
	# Corner labels.
	draw_string(FONT_BOLD, Vector2(gr.position.x - 1.0, gr.position.y - 6.0), "INTAKE", HORIZONTAL_ALIGNMENT_LEFT, 60.0, 7, Color(0.62, 0.90, 0.94, 0.86))
	draw_string(FONT_BOLD, Vector2(gr.end.x - 46.0, gr.end.y + 11.0), "OUTFALL", HORIZONTAL_ALIGNMENT_RIGHT, 46.0, 7, Color(0.94, 0.78, 0.48, 0.86))