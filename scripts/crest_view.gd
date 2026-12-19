extends Control
## Title crest for The Waterworks: a brass gate wheel over a seven-by-seven
## water map, a bright blue drop at the centre and slow pressure ripples.

var anim_time := 0.0
var reduce_motion := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var c := Vector2(w * 0.5, h * 0.5)
	var s := minf(w, h) / 112.0
	var pulse := 0.5 + 0.5 * sin(anim_time * 1.7 if not reduce_motion else 0.0)
	var brass := Color(0.80, 0.60, 0.30)
	var brass_hi := Color(0.98, 0.84, 0.52)
	var water := Color(0.40, 0.82, 0.90)
	# Dark disc and outer glow.
	draw_circle(c, 54.0 * s, Color(0.025, 0.060, 0.075, 0.96))
	draw_arc(c, 53.0 * s, 0.0, TAU, 64, Color(0.78, 0.58, 0.28, 0.85), 1.4 * s, true)
	draw_arc(c, 49.0 * s, 0.0, TAU, 64, Color(0.98, 0.84, 0.52, 0.24 + 0.14 * pulse), 1.0 * s, true)
	# Seven-by-seven pressure map behind the wheel.
	for r in range(7):
		for col in range(7):
			var x := c.x + (col - 3) * 8.2 * s
			var y := c.y + (r - 3) * 8.2 * s
			var lit := (r + col) % 4 == 0
			draw_rect(Rect2(x - 2.4 * s, y - 2.4 * s, 4.8 * s, 4.8 * s), Color(0.32, 0.70, 0.78, 0.22 if not lit else 0.58))
	# Valve wheel: rim, six spokes, hub.
	for i in range(6):
		var ang := i * PI / 3.0 + anim_time * 0.10 if not reduce_motion else i * PI / 3.0
		var p1 := c + Vector2(cos(ang), sin(ang)) * 12.0 * s
		var p2 := c + Vector2(cos(ang), sin(ang)) * 39.0 * s
		draw_line(p1, p2, brass, 3.6 * s, true)
		draw_circle(p2, 3.0 * s, brass_hi)
	draw_arc(c, 40.0 * s, 0.0, TAU, 56, brass, 4.6 * s, true)
	draw_arc(c, 40.0 * s, -0.8, 0.9, 24, brass_hi, 1.4 * s, true)
	draw_circle(c, 12.5 * s, Color(0.04, 0.10, 0.13, 1.0))
	draw_arc(c, 12.5 * s, 0.0, TAU, 28, brass_hi, 1.6 * s, true)
	# Stylised water drop and elbow pipe.
	var drop := PackedVector2Array([
		c + Vector2(0, -9) * s, c + Vector2(6, 0) * s, c + Vector2(5, 6) * s,
		c + Vector2(0, 9) * s, c + Vector2(-5, 6) * s, c + Vector2(-6, 0) * s,
	])
	draw_colored_polygon(drop, water)
	draw_circle(c + Vector2(-1.5, 1.5) * s, 1.6 * s, Color(0.86, 0.98, 1.0, 0.9))
	# Slow ripples in the four corners.
	for k in range(3):
		var rr := (37.0 + k * 9.0) * s
		var a := 0.16 - k * 0.04 + pulse * 0.04
		draw_arc(c, rr, PI * 0.15 + k * 0.7, PI * 0.52 + k * 0.2, 18, Color(water.r, water.g, water.b, maxf(0.0, a)), 0.9 * s, true)