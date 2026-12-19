extends Control
## Illustrated stage band and paper-cut character portraits for The Waterworks.
## Six chapter-specific Northmoor interiors behind two portrait busts; the
## speaking character is lit by a soft brass spotlight.

const Data = preload("res://scripts/data.gd")

var left_id := "nora"
var right_id := "silas"
var active_speaker := ""
var chapter_index := 0
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func set_cast(left: String, right: String, speaker: String = "") -> void:
	left_id = left
	right_id = right
	active_speaker = speaker
	queue_redraw()


func _glow(c: Vector2, r: float, col: Color, steps: int = 3) -> void:
	for i in range(steps, 0, -1):
		var f := float(i) / float(steps)
		draw_circle(c, r * f, Color(col.r, col.g, col.b, 0.05 + 0.05 * (1.0 - f)))


func _wheel(c: Vector2, r: float, col: Color, spokes: int = 6, width: float = 2.0) -> void:
	draw_arc(c, r, 0.0, TAU, 32, col, width, true)
	draw_arc(c, r * 0.68, 0.0, TAU, 24, Color(col.r, col.g, col.b, col.a * 0.55), width * 0.55, true)
	for i in range(spokes):
		var a := TAU * float(i) / float(spokes) + (anim_time * 0.10 if not reduce_motion else 0.0)
		draw_line(c + Vector2(cos(a), sin(a)) * r * 0.18, c + Vector2(cos(a), sin(a)) * r, col, width, true)
	draw_circle(c, r * 0.18, col)


func _draw_stage(w: float, h: float, tint: Color, accent: Color) -> void:
	# Deep room gradient.
	draw_rect(Rect2(0, 0, w, h), Color(tint.r * 0.65, tint.g * 0.65, tint.b * 0.65, 0.98))
	for i in range(5):
		var f := float(i) / 4.0
		draw_rect(Rect2(0, h * f * 0.75, w, h * 0.20), Color(tint.r + 0.02 * f, tint.g + 0.03 * f, tint.b + 0.03 * f, 0.22))
	# Ceiling trusses.
	draw_line(Vector2(0, 11), Vector2(w, 11), Color(0.50, 0.38, 0.22, 0.45), 1.4)
	for i in range(7):
		var x := w * float(i) / 6.0
		draw_line(Vector2(x, 0), Vector2(x + 12, 12), Color(0.50, 0.38, 0.22, 0.28), 1.0)
	# Floor band.
	draw_rect(Rect2(0, h - 24, w, 24), Color(0.020, 0.040, 0.052, 0.94))
	draw_line(Vector2(0, h - 24), Vector2(w, h - 24), Color(0.55, 0.42, 0.24, 0.45), 1.0)
	if chapter_index == 0:
		_stage_intake(w, h, accent)
	elif chapter_index == 1:
		_stage_beds(w, h, accent)
	elif chapter_index == 2:
		_stage_lime(w, h, accent)
	elif chapter_index == 3:
		_stage_pumps(w, h, accent)
	elif chapter_index == 4:
		_stage_arch(w, h, accent)
	else:
		_stage_third(w, h, accent)


func _stage_intake(w: float, h: float, accent: Color) -> void:
	# Stone intake arch with iron grate and river beyond.
	draw_rect(Rect2(w * 0.30, 11, w * 0.40, h - 34), Color(0.018, 0.030, 0.038, 0.95))
	draw_arc(Vector2(w * 0.50, 44), w * 0.20, PI, TAU, 24, Color(0.42, 0.44, 0.42, 0.9), 3.0, true)
	for i in range(6):
		var gx := w * 0.34 + i * w * 0.062
		draw_line(Vector2(gx, 34), Vector2(gx, h - 25), Color(0.22, 0.30, 0.32, 0.9), 1.6)
	for i in range(3):
		var gy := 52 + i * 19
		draw_line(Vector2(w * 0.31, gy), Vector2(w * 0.69, gy), Color(0.22, 0.30, 0.32, 0.9), 1.4)
	# Black water pulsing behind the grate.
	var wave := 0.5 + 0.5 * sin(anim_time * 1.2 if not reduce_motion else 0.5)
	draw_rect(Rect2(w * 0.36, 68, w * 0.28, 11), Color(accent.r, accent.g, accent.b, 0.18 + 0.14 * wave))
	# Big intake valve wheel on the right.
	_wheel(Vector2(w * 0.83, h * 0.52), 23, Color(0.78, 0.58, 0.30), 6, 3.0)
	# Left pipe with intake flanges.
	draw_line(Vector2(0, h * 0.35), Vector2(w * 0.30, h * 0.35), Color(0.44, 0.32, 0.18), 10.0)
	draw_line(Vector2(w * 0.10, h * 0.35), Vector2(w * 0.28, h * 0.35), Color(0.66, 0.80, 0.80, 0.30), 3.0)
	for i in range(3):
		draw_rect(Rect2(w * 0.07 + i * w * 0.08, h * 0.35 - 7, 4, 14), Color(0.84, 0.64, 0.34, 0.9))
	# Rain glints outside.
	for i in range(8):
		var rx := w * 0.05 + fmod(i * 41.0 + anim_time * 14.0, w * 0.22)
		draw_line(Vector2(rx, 14 + i * 5), Vector2(rx - 2, 23 + i * 5), Color(0.60, 0.82, 0.90, 0.28), 1.0)


func _stage_beds(w: float, h: float, accent: Color) -> void:
	# Glass roof lattice.
	for i in range(7):
		var x := w * float(i) / 6.0
		draw_line(Vector2(x, 0), Vector2(x, 36), Color(0.46, 0.62, 0.66, 0.32), 1.0)
	draw_line(Vector2(0, 35), Vector2(w, 35), Color(0.46, 0.62, 0.66, 0.42), 1.4)
	# Three filter beds in perspective.
	for k in range(3):
		var bx := w * 0.10 + k * w * 0.29
		var top := 61 + k * 7
		draw_rect(Rect2(bx, top, w * 0.23, h - top - 28), Color(0.065, 0.125, 0.125, 0.96))
		draw_rect(Rect2(bx + 4, top + 5, w * 0.23 - 8, 10), Color(0.72, 0.72, 0.62, 0.55))
		draw_rect(Rect2(bx, top, w * 0.23, h - top - 28), Color(accent.r, accent.g, accent.b, 0.55), false, 1.2)
		# Black fen leak crawling under the middle bed.
		if k == 1:
			var off := sin(anim_time * 1.8 if not reduce_motion else 0.0) * 4.0
			draw_line(Vector2(bx + 8 + off, top + 17), Vector2(bx + w * 0.19 + off, top + 23), Color(0.08, 0.10, 0.10, 0.92), 3.0)
			draw_line(Vector2(bx + 8 + off, top + 17), Vector2(bx + w * 0.19 + off, top + 23), Color(0.38, 0.62, 0.68, 0.35), 1.0)
	# Hanging storm bell near right edge.
	var bc := Vector2(w * 0.88, 58)
	draw_line(Vector2(bc.x, 15), Vector2(bc.x, bc.y - 8), Color(0.62, 0.50, 0.30, 0.8), 1.4)
	draw_circle(bc, 10, Color(0.76, 0.60, 0.32, 0.95))
	draw_circle(bc, 4, Color(0.20, 0.16, 0.10, 0.95))
	_glow(bc, 22, accent)


func _stage_lime(w: float, h: float, accent: Color) -> void:
	# Loft walls and a huge dosing hopper.
	draw_rect(Rect2(w * 0.34, 0, w * 0.32, 20), Color(0.14, 0.13, 0.10, 0.9))
	var hop := PackedVector2Array([
		Vector2(w * 0.33, 22), Vector2(w * 0.67, 22), Vector2(w * 0.58, 74),
		Vector2(w * 0.42, 74),
	])
	draw_colored_polygon(hop, Color(0.38, 0.34, 0.24, 0.96))
	draw_polyline(hop + PackedVector2Array([hop[0]]), Color(0.82, 0.66, 0.38, 0.75), 1.4, true)
	draw_line(Vector2(w * 0.42, 74), Vector2(w * 0.40, 112), Color(0.48, 0.42, 0.28, 0.95), 8.0)
	draw_line(Vector2(w * 0.58, 74), Vector2(w * 0.60, 112), Color(0.48, 0.42, 0.28, 0.95), 8.0)
	# Chalk board with crossed-out figures.
	draw_rect(Rect2(w * 0.75, 30, 46, 50), Color(0.04, 0.09, 0.09, 0.95))
	draw_rect(Rect2(w * 0.75, 30, 46, 50), Color(0.64, 0.56, 0.40, 0.75), false, 1.2)
	for i in range(4):
		var yy := 40 + i * 9
		draw_line(Vector2(w * 0.75 + 6, yy), Vector2(w * 0.75 + 24 + (i % 2) * 8, yy), Color(0.85, 0.82, 0.70, 0.58), 1.0)
		draw_line(Vector2(w * 0.75 + 8, yy - 3), Vector2(w * 0.75 + 28, yy + 3), Color(0.84, 0.44, 0.32, 0.60), 1.1)
	# Dust motes in the lamp beam.
	draw_line(Vector2(w * 0.5, 0), Vector2(w * 0.5, 122), Color(accent.r, accent.g, accent.b, 0.05), 38.0)
	for i in range(12):
		var dx := w * 0.5 + sin(i * 1.9 + anim_time * 0.4 if not reduce_motion else i) * 42
		var dy := 24 + fmod(i * 17.0 + anim_time * 5.0 if not reduce_motion else i * 9.0, 88.0)
		draw_circle(Vector2(dx, dy), 1.3, Color(0.98, 0.92, 0.74, 0.42))


func _stage_pumps(w: float, h: float, accent: Color) -> void:
	# Flywheel and beam engine silhouette.
	_wheel(Vector2(w * 0.25, h * 0.57), 36, Color(0.62, 0.60, 0.50), 8, 4.0)
	draw_circle(Vector2(w * 0.25, h * 0.57), 8, Color(0.20, 0.24, 0.22, 0.95))
	draw_line(Vector2(w * 0.25, h * 0.57), Vector2(w * 0.58, h * 0.33), Color(0.54, 0.52, 0.42, 0.92), 5.0)
	draw_rect(Rect2(w * 0.56, h * 0.28, w * 0.13, h * 0.50), Color(0.10, 0.16, 0.16, 0.96))
	draw_rect(Rect2(w * 0.55, h * 0.28, w * 0.15, 8), Color(0.58, 0.46, 0.26, 0.85))
	# Pressure gauges and a brass whistle.
	for i in range(3):
		var gc := Vector2(w * 0.78 + i * 17, 42)
		draw_circle(gc, 7, Color(0.14, 0.18, 0.18, 0.98))
		draw_arc(gc, 7, 0.0, TAU, 18, Color(0.82, 0.64, 0.34, 0.92), 1.4, true)
		var a := -2.4 + (0.3 + i * 0.22) * (0.7 + 0.25 * sin(anim_time * 1.4 + i) if not reduce_motion else 1.0)
		draw_line(gc, gc + Vector2(cos(a), sin(a)) * 5, Color(0.92, 0.88, 0.70, 0.95), 1.1)
	draw_line(Vector2(w * 0.90, 62), Vector2(w * 0.90, 92), Color(0.82, 0.64, 0.34, 0.95), 3.0)
	draw_arc(Vector2(w * 0.90, 94), 5, 0, PI, 12, Color(0.82, 0.64, 0.34, 0.95), 2.0, true)
	# Boiler fire glow low on the floor.
	_glow(Vector2(w * 0.70, h - 30), 26, Color(1.0, 0.56, 0.26))
	draw_circle(Vector2(w * 0.70, h - 30), 6, Color(1.0, 0.72, 0.40, 0.85))


func _stage_arch(w: float, h: float, accent: Color) -> void:
	# Brick tunnel with a heavy iron door and three locks.
	for row in range(4):
		for col in range(8):
			var bx := 8 + col * (w / 8.0) + (row % 2) * 9
			var by := 16 + row * 15
			draw_rect(Rect2(bx, by, w / 8.0 - 5, 10), Color(0.20, 0.11, 0.10, 0.70))
	# Arch opening.
	var arch := Vector2(w * 0.50, h * 0.66)
	draw_circle(arch, 44, Color(0.015, 0.025, 0.032, 0.96))
	draw_rect(Rect2(arch.x - 44, arch.y, 88, 40), Color(0.015, 0.025, 0.032, 0.96))
	draw_arc(arch, 46, PI, TAU, 28, Color(0.42, 0.30, 0.22, 0.95), 5.0, true)
	# Iron door with chain and three padlocks.
	draw_rect(Rect2(arch.x - 28, arch.y - 26, 56, 60), Color(0.12, 0.16, 0.17, 0.96))
	draw_rect(Rect2(arch.x - 28, arch.y - 26, 56, 60), Color(0.42, 0.44, 0.40, 0.65), false, 1.4)
	for i in range(5):
		var lx := arch.x - 26 + i * 13
		draw_line(Vector2(lx, arch.y - 14), Vector2(lx + 6, arch.y + 22), Color(0.56, 0.56, 0.50, 0.7), 1.4)
	for i in range(3):
		var lc := Vector2(arch.x - 23 + i * 23, arch.y + 8)
		draw_circle(lc, 5, Color(0.86, 0.66, 0.34, 0.96))
		draw_circle(lc, 2, Color(0.10, 0.10, 0.10, 0.95))
	# Clean rain water ribbon in front of the door.
	for i in range(3):
		var off := sin(anim_time * 1.6 + i * 0.8 if not reduce_motion else i) * 4.0
		draw_line(Vector2(arch.x - 34 + off, h - 30 - i * 5), Vector2(arch.x + 36 + off, h - 26 - i * 5), Color(accent.r, accent.g, accent.b, 0.34), 1.6)
	# Two lanterns hung along the brickwork.
	for sx in [w * 0.20, w * 0.80]:
		_glow(Vector2(sx, 54), 16, Color(1.0, 0.68, 0.42))
		draw_circle(Vector2(sx, 54), 4, Color(1.0, 0.84, 0.52, 0.95))


func _stage_third(w: float, h: float, accent: Color) -> void:
	# The great brass Third Gate wheel centred behind the portraits.
	var c := Vector2(w * 0.50, h * 0.50)
	_glow(c, 58, accent, 4)
	_wheel(c, 38, Color(0.86, 0.66, 0.34), 8, 4.2)
	draw_circle(c, 11, Color(0.06, 0.12, 0.14, 0.98))
	draw_arc(c, 11, 0, TAU, 20, Color(0.98, 0.86, 0.56, 0.95), 2.0, true)
	# Record plate case on the right wall, glowing gold.
	draw_rect(Rect2(w * 0.77, 26, 42, 66), Color(0.045, 0.075, 0.080, 0.96))
	draw_rect(Rect2(w * 0.77, 26, 42, 66), Color(0.70, 0.54, 0.30, 0.72), false, 1.3)
	for r in range(4):
		for col in range(3):
			draw_rect(Rect2(w * 0.77 + 4 + col * 12, 31 + r * 15, 8, 10), Color(1.0, 0.84, 0.48, 0.55 + 0.12 * sin(anim_time * 2.0 + col if not reduce_motion else 0.0)))
	# Tall valve pipes rising at left.
	draw_rect(Rect2(8, 32, 12, h - 56), Color(0.36, 0.27, 0.16, 0.95))
	draw_rect(Rect2(24, 50, 9, h - 74), Color(0.42, 0.31, 0.18, 0.94))
	draw_rect(Rect2(5, 48, 18, 5), Color(0.82, 0.64, 0.34, 0.9))
	# Doorway light from the inspection hall at right rear.
	draw_rect(Rect2(w * 0.92, 44, 15, 76), Color(accent.r, accent.g, accent.b, 0.24))
	draw_rect(Rect2(w * 0.92, 44, 15, 76), Color(accent.r, accent.g, accent.b, 0.55), false, 1.2)


func _draw_portrait(center: Vector2, s: float, cid: String, active: bool, accent: Color) -> void:
	if not Data.CHARACTERS.has(cid):
		return
	var ch: Dictionary = Data.CHARACTERS[cid]
	var coat: Color = ch["coat"]
	var skin: Color = ch["skin"]
	var hair: Color = ch["hair"]
	var hat: Color = ch["hat"]
	var dim := 1.0 if active or high_contrast else 0.62
	if active:
		_glow(center + Vector2(0, 4) * s, 32 * s, accent, 3)
		draw_arc(center + Vector2(0, 4) * s, 30 * s, 0.0, TAU, 32, Color(accent.r, accent.g, accent.b, 0.55), 1.4 * s, true)
	# Shoulders / coat.
	var sh := PackedVector2Array([
		center + Vector2(-25, 28) * s, center + Vector2(-16, 10) * s,
		center + Vector2(16, 10) * s, center + Vector2(25, 28) * s,
	])
	draw_colored_polygon(sh, Color(coat.r * dim, coat.g * dim, coat.b * dim, 0.98))
	# Shirt collar.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-7, 12) * s, center + Vector2(0, 22) * s, center + Vector2(7, 12) * s,
	]), Color(0.86, 0.82, 0.72, 0.92 * dim))
	# Neck and head.
	draw_rect(Rect2(center.x - 5 * s, center.y + 3 * s, 10 * s, 11 * s), Color(skin.r * dim, skin.g * dim, skin.b * dim, 1.0))
	draw_circle(center + Vector2(0, -5) * s, 15 * s, Color(skin.r * dim, skin.g * dim, skin.b * dim, 1.0))
	# Hair / hat by character.
	if cid == "nora":
		draw_circle(center + Vector2(-12, 4) * s, 8 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0))
		draw_circle(center + Vector2(12, 4) * s, 8 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0))
		draw_arc(center + Vector2(0, -10) * s, 17 * s, PI, TAU, 20, Color(hat.r * dim, hat.g * dim, hat.b * dim, 1.0), 8.0 * s, true)
		draw_line(center + Vector2(-17, -9) * s, center + Vector2(17, -9) * s, Color(hat.r, hat.g, hat.b, 0.98), 3.0 * s)
		draw_arc(center + Vector2(-5, -4) * s, 4 * s, 0, TAU, 14, Color(0.82, 0.68, 0.36, 0.95), 1.2 * s, true)
		draw_arc(center + Vector2(6, -4) * s, 4 * s, 0, TAU, 14, Color(0.82, 0.68, 0.36, 0.95), 1.2 * s, true)
	elif cid == "silas":
		draw_arc(center + Vector2(0, -12) * s, 15 * s, PI, TAU, 16, Color(hat.r * dim, hat.g * dim, hat.b * dim, 1.0), 9.0 * s, true)
		draw_line(center + Vector2(-22, -10) * s, center + Vector2(20, -9) * s, Color(hat.r, hat.g, hat.b, 0.98), 4.0 * s)
		draw_line(center + Vector2(-11, 6) * s, center + Vector2(-15, 12) * s, Color(hair.r, hair.g, hair.b, 0.92), 3.0 * s)
		draw_line(center + Vector2(11, 6) * s, center + Vector2(15, 12) * s, Color(hair.r, hair.g, hair.b, 0.92), 3.0 * s)
		draw_circle(center + Vector2(0, 16) * s, 4.0 * s, Color(0.92, 0.46, 0.22, 0.95))
		draw_circle(center + Vector2(-5, -4) * s, 1.6 * s, Color(0.12, 0.10, 0.09, 1.0))
		draw_circle(center + Vector2(5, -4) * s, 1.6 * s, Color(0.12, 0.10, 0.09, 1.0))
		draw_line(center + Vector2(-4, 4) * s, center + Vector2(4, 4) * s, Color(0.44, 0.24, 0.18, 0.9), 1.2 * s)
	elif cid == "beatrice":
		draw_circle(center + Vector2(0, -21) * s, 9 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0))
		draw_arc(center + Vector2(0, -7) * s, 16 * s, PI * 0.95, TAU * 1.02, 20, Color(hair.r * dim, hair.g * dim, hair.b * dim, 1.0), 7.0 * s, true)
		draw_circle(center + Vector2(-5, -4) * s, 3.5 * s, Color(0.10, 0.12, 0.12, 0.0))
		draw_arc(center + Vector2(-5, -4) * s, 4.0 * s, 0, TAU, 14, Color(0.82, 0.68, 0.36, 0.95), 1.1 * s, true)
		draw_arc(center + Vector2(5, -4) * s, 4.0 * s, 0, TAU, 14, Color(0.82, 0.68, 0.36, 0.95), 1.1 * s, true)
		draw_line(center + Vector2(-1, -4) * s, center + Vector2(1, -4) * s, Color(0.82, 0.68, 0.36, 0.95), 1.0 * s)
		draw_circle(center + Vector2(-4, -4) * s, 1.3 * s, Color(0.12, 0.10, 0.10, 1.0))
		draw_circle(center + Vector2(4, -4) * s, 1.3 * s, Color(0.12, 0.10, 0.10, 1.0))
		draw_circle(center + Vector2(0, 16) * s, 3.0 * s, Color(0.56, 0.86, 0.74, 0.95))
	else:
		# Talbot: tall dark hat, silver hair, moustache, gold watch chain.
		draw_rect(Rect2(center.x - 13 * s, center.y - 30 * s, 26 * s, 18 * s), Color(hat.r * dim, hat.g * dim, hat.b * dim, 1.0))
		draw_line(center + Vector2(-19, -13) * s, center + Vector2(19, -13) * s, Color(hat.r, hat.g, hat.b, 0.98), 3.4 * s)
		draw_line(center + Vector2(-20, -16) * s, center + Vector2(20, -16) * s, Color(0.76, 0.58, 0.32, 0.9), 1.3 * s)
		draw_circle(center + Vector2(-13, 0) * s, 5 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 0.95))
		draw_circle(center + Vector2(13, 0) * s, 5 * s, Color(hair.r * dim, hair.g * dim, hair.b * dim, 0.95))
		draw_line(center + Vector2(-6, 3) * s, center + Vector2(6, 3) * s, Color(0.72, 0.72, 0.70, 0.95), 2.4 * s)
		draw_circle(center + Vector2(-5, -5) * s, 1.5 * s, Color(0.10, 0.10, 0.10, 1.0))
		draw_circle(center + Vector2(5, -5) * s, 1.5 * s, Color(0.10, 0.10, 0.10, 1.0))
		draw_arc(center + Vector2(0, 16) * s, 8 * s, 0, PI, 10, Color(0.86, 0.68, 0.36, 0.95), 1.6 * s, true)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 20.0 or h < 20.0:
		return
	var ch: Dictionary = Data.chapter(chapter_index)
	var tint: Color = ch["tint"]
	var accent: Color = ch["accent"]
	draw_rect(Rect2(0, 0, w, h), Color(0.02, 0.04, 0.05, 0.98))
	_draw_stage(w, h, tint, accent)
	# Soft side vignette.
	draw_rect(Rect2(0, 0, 42, h), Color(0.01, 0.02, 0.03, 0.24))
	draw_rect(Rect2(w - 42, 0, 42, h), Color(0.01, 0.02, 0.03, 0.24))
	_draw_portrait(Vector2(w * 0.145, h * 0.61), 1.12, left_id, active_speaker == left_id or active_speaker == "", accent)
	_draw_portrait(Vector2(w * 0.855, h * 0.61), 1.12, right_id, active_speaker == right_id or active_speaker == "", accent)
	draw_line(Vector2(8, h - 1), Vector2(w - 8, h - 1), Color(accent.r, accent.g, accent.b, 0.35), 1.0)