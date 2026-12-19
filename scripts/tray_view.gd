extends Control
## Pressure tray beneath the valve board: a miniature 7x7 water map, brass
## gauge and the panel's one rule. Non-interactive.

const FONT_BOLD = preload("res://assets/fonts/DejaVuSerif-Bold.ttf")
const FONT_SERIF = preload("res://assets/fonts/DejaVuSerif-Italic.ttf")

var state: RefCounted = null
var accent := Color(0.54, 0.86, 0.90)
var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var hint_color := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func clear_hint() -> void:
	hint_color = -1
	queue_redraw()


func _draw() -> void:
	if size.x < 20.0 or state == null:
		return
	var w := size.x
	var h := size.y
	var pulse := 0.5 + 0.5 * sin(anim_time * 2.0 if not reduce_motion else 0.0)
	# Slate instrument tray with brass corners.
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(0.030, 0.055, 0.068, 0.97))
	draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(accent.r, accent.g, accent.b, 0.48), false, 1.0)
	draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.68, 0.51, 0.28, 0.30), false, 0.8)
	for corner in [Vector2(4, 4), Vector2(w - 10, 4), Vector2(4, h - 10), Vector2(w - 10, h - 10)]:
		draw_rect(Rect2(corner.x, corner.y, 6, 6), Color(0.74, 0.56, 0.30, 0.55))
	# Left: miniature 7x7 flow map.
	var map_x := 14.0
	var map_y := 12.0
	var cell := 5.2
	var gap := 1.8
	if state.wet.size() == 49:
		for flat in range(49):
			var r := flat / 7
			var c := flat % 7
			var x := map_x + float(c) * (cell + gap)
			var y := map_y + float(r) * (cell + gap)
			var wet := int(state.wet[flat]) == 1
			var aligned := int(state.active[flat]) == 1 and int(state.rots[flat]) == int(state.solution_rot[flat])
			if wet:
				draw_rect(Rect2(x - 0.8, y - 0.8, cell + 1.6, cell + 1.6), Color(accent.r, accent.g, accent.b, 0.18 + 0.10 * pulse))
				draw_rect(Rect2(x, y, cell, cell), Color(0.62, 0.92, 0.96, 0.96))
				draw_rect(Rect2(x + 1.0, y + 1.0, cell - 2.0, cell - 2.0), Color(0.90, 1.0, 1.0, 0.82))
			elif aligned:
				draw_rect(Rect2(x, y, cell, cell), Color(0.80, 0.64, 0.36, 0.82))
			else:
				draw_rect(Rect2(x, y, cell, cell), Color(0.11, 0.12, 0.13, 0.95))
				draw_rect(Rect2(x, y, cell, cell), Color(0.62, 0.50, 0.34, 0.34), false, 0.6)
	# Right: brass pressure gauge dial.
	var gauge_c := Vector2(w - 64.0, h * 0.50)
	var rad := 22.0
	draw_circle(gauge_c, rad + 3.0, Color(0.52, 0.38, 0.20, 0.60))
	draw_circle(gauge_c, rad, Color(0.035, 0.065, 0.078, 0.99))
	draw_arc(gauge_c, rad, 0.0, TAU, 36, Color(0.86, 0.66, 0.34, 0.95), 1.8, true)
	for i in range(9):
		var a := PI * 0.75 + i * PI * 1.5 / 8.0
		var p1 := gauge_c + Vector2(cos(a), sin(a)) * (rad - 2.0)
		var p2 := gauge_c + Vector2(cos(a), sin(a)) * (rad - 5.0)
		draw_line(p1, p2, Color(0.84, 0.76, 0.56, 0.72), 0.9, true)
	var frac := clampf(float(state.flow_count) / 49.0, 0.0, 1.0)
	var needle_a := PI * 0.75 + frac * PI * 1.5
	draw_line(gauge_c, gauge_c + Vector2(cos(needle_a), sin(needle_a)) * (rad - 6.0), Color(0.98, 0.56, 0.36, 0.96), 1.7, true)
	draw_circle(gauge_c, 3.2, Color(0.92, 0.74, 0.42, 0.98))
	# Flow label and caption.
	draw_string(FONT_BOLD, Vector2(w - 128.0, 18.0), "FLOW %d / 49" % int(state.flow_count), HORIZONTAL_ALIGNMENT_LEFT, 82.0, 8, Color(0.80, 0.92, 0.92, 0.96))
	draw_string(FONT_SERIF, Vector2(14.0, h - 9.0), "TAP A TILE TO TURN IT 90°  ·  JOIN INTAKE TO OUTFALL", HORIZONTAL_ALIGNMENT_LEFT, w - 28.0, 7, Color(0.70, 0.70, 0.64, 0.86))