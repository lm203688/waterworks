extends Control
## Procedural night backdrop for The Waterworks: Northmoor ridge, old reservoir,
## brick pumping station, chimney, valve tower, rain and slow water light.

var anim_time := 0.0
var reduce_motion := false
var high_contrast := false
var tint := Color(0.045, 0.085, 0.110)
var glow := Color(0.54, 0.86, 0.90)
var accent := Color(0.54, 0.86, 0.90)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	if reduce_motion:
		return
	anim_time += delta
	queue_redraw()


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(28):
		var a := TAU * float(i) / 28.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _rectf(x: float, y: float, rw: float, rh: float, col: Color) -> void:
	draw_rect(Rect2(x, y, rw, rh), col)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return
	var horizon := h * 0.58
	var t := anim_time
	# Layered night sky.
	for i in range(8):
		var k := float(i) / 7.0
		var col := tint.lerp(Color(0.010, 0.024, 0.040), k * 0.75)
		_rectf(0.0, h * k * 0.58, w, h * 0.58 / 7.0 + 1.0, col)
	# Moon behind thin cloud.
	var moon := Vector2(w * 0.76, h * 0.105)
	var mp := 0.5 + 0.5 * sin(t * 0.45 if not reduce_motion else 1.0)
	draw_circle(moon, 24.0, Color(glow.r, glow.g, glow.b, 0.07 + 0.03 * mp))
	draw_circle(moon, 13.0, Color(0.86, 0.91, 0.85, 0.86))
	draw_circle(moon + Vector2(4.0, -2.0), 11.0, Color(0.06, 0.12, 0.15, 0.30))
	# Cloud bands drifting slowly.
	for k in range(6):
		var cx := fmod(w * (0.15 + k * 0.21) + t * (4.0 + k * 1.2), w + 160.0) - 80.0
		var cy := h * (0.07 + 0.035 * (k % 3))
		_ellipse(Vector2(cx, cy), 78.0, 15.0, Color(0.18, 0.28, 0.32, 0.10))
		_ellipse(Vector2(cx + 40.0, cy + 6.0), 60.0, 11.0, Color(0.12, 0.20, 0.24, 0.12))
	# Distant ridge and far moors.
	var ridge := PackedVector2Array([
		Vector2(0, horizon), Vector2(w * 0.14, horizon - 54), Vector2(w * 0.29, horizon - 38),
		Vector2(w * 0.42, horizon - 68), Vector2(w * 0.61, horizon - 32), Vector2(w * 0.78, horizon - 58),
		Vector2(w, horizon - 24), Vector2(w, h), Vector2(0, h),
	])
	draw_colored_polygon(ridge, Color(0.025, 0.060, 0.072, 0.96))
	# Reservoir: broad water sheet below the horizon with moon path and ripples.
	_rectf(0.0, horizon + 4.0, w, h - horizon, Color(0.020, 0.065, 0.085, 0.96))
	for k in range(12):
		var yy := horizon + 12.0 + k * (h - horizon) * 0.042
		var off := sin(t * 0.7 + k * 0.8 if not reduce_motion else k * 1.3) * 14.0
		var span := w * (0.22 + 0.035 * (k % 4))
		draw_line(Vector2(w * 0.76 - span * 0.5 + off, yy), Vector2(w * 0.76 + span * 0.5 + off, yy), Color(glow.r, glow.g, glow.b, 0.10), 1.2, true)
	for k in range(9):
		var yy2 := horizon + 8.0 + k * 7.0
		var xx := fmod(k * 73.0 + t * 9.0, w + 60.0) - 30.0
		draw_line(Vector2(xx, yy2), Vector2(xx + 28.0, yy2), Color(0.45, 0.78, 0.82, 0.09), 1.0, true)
	# Northmoor Waterworks silhouette on the far bank.
	var base_y := horizon + 2.0
	var station_x := w * 0.10
	var station_w := w * 0.67
	var station_h := h * 0.17
	_rectf(station_x, base_y - station_h, station_w, station_h, Color(0.022, 0.048, 0.060, 0.98))
	# Pitched slate roof.
	var roof := PackedVector2Array([
		Vector2(station_x - 12.0, base_y - station_h),
		Vector2(station_x + station_w * 0.50, base_y - station_h - h * 0.055),
		Vector2(station_x + station_w + 12.0, base_y - station_h),
	])
	draw_colored_polygon(roof, Color(0.030, 0.055, 0.066, 0.98))
	# Tall chimney with slow steam.
	var ch_x := station_x + station_w * 0.17
	var ch_w := w * 0.045
	var ch_top := base_y - station_h - h * 0.23
	_rectf(ch_x, ch_top, ch_w, h * 0.23 + station_h, Color(0.028, 0.052, 0.062, 0.99))
	_rectf(ch_x - 2.0, ch_top, ch_w + 4.0, 5.0, Color(0.12, 0.18, 0.19, 0.95))
	for k in range(4):
		var sy := ch_top - 10.0 - k * 17.0 - fmod(t * 6.0 if not reduce_motion else 0.0, 16.0)
		var sx := ch_x + ch_w * 0.5 + sin(t * 0.4 + k) * (6.0 + k * 4.0) + k * 7.0
		_ellipse(Vector2(sx, sy), 10.0 + k * 4.0, 7.0 + k * 2.0, Color(0.55, 0.66, 0.68, 0.045 + k * 0.012))
	# Valve tower / intake house with a lit blue-green window.
	var tower_w := w * 0.13
	var tower_h := h * 0.205
	var tower_x := station_x + station_w - tower_w
	_rectf(tower_x, base_y - tower_h, tower_w, tower_h, Color(0.020, 0.044, 0.056, 0.99))
	var tower_roof := PackedVector2Array([
		Vector2(tower_x - 5.0, base_y - tower_h),
		Vector2(tower_x + tower_w * 0.5, base_y - tower_h - 20.0),
		Vector2(tower_x + tower_w + 5.0, base_y - tower_h),
	])
	draw_colored_polygon(tower_roof, Color(0.034, 0.062, 0.074, 0.99))
	# Lit window with breathing glow.
	var win_c := Vector2(tower_x + tower_w * 0.5, base_y - tower_h * 0.55)
	var wg := 0.55 + 0.25 * sin(t * 1.3 if not reduce_motion else 0.0)
	draw_circle(win_c, 20.0, Color(glow.r, glow.g, glow.b, 0.07 * wg))
	_rectf(win_c.x - 5.0, win_c.y - 9.0, 10.0, 18.0, Color(glow.r, glow.g, glow.b, 0.85))
	_rectf(win_c.x - 5.0, win_c.y - 1.0, 10.0, 1.6, Color(0.05, 0.12, 0.14, 0.9))
	_rectf(win_c.x - 0.8, win_c.y - 9.0, 1.6, 18.0, Color(0.05, 0.12, 0.14, 0.9))
	# Row of arched pump-hall windows.
	var nwin := 7
	for k in range(nwin):
		var wx := station_x + station_w * 0.28 + k * (station_w * 0.065)
		var wy := base_y - station_h * 0.56
		var lit := k == 3
		var wc := Color(glow.r, glow.g, glow.b, 0.68) if lit else Color(0.06, 0.13, 0.15, 0.92)
		_rectf(wx, wy, 5.5, 15.0, wc)
		draw_circle(Vector2(wx + 2.75, wy), 2.75, wc)
	# Low stone boundary wall and iron gate along the near bank.
	_rectf(0.0, horizon + 1.0, w, 10.0, Color(0.018, 0.040, 0.052, 0.98))
	for k in range(19):
		var px := w * 0.05 + k * w * 0.05
		_rectf(px, horizon - 7.0, 2.2, 19.0, Color(0.035, 0.070, 0.084, 0.98))
		draw_circle(Vector2(px + 1.1, horizon - 8.0), 2.2, Color(0.050, 0.092, 0.104, 0.98))
	# Foreground wet cobbles and rain streaks.
	_rectf(0.0, h - 54.0, w, 54.0, Color(0.014, 0.032, 0.046, 0.98))
	for k in range(8):
		var cy := h - 50.0 + k * 7.0
		draw_line(Vector2(0, cy), Vector2(w, cy), Color(0.12, 0.22, 0.26, 0.22), 1.0)
	for k in range(20):
		var rx := fmod(k * 67.0 + t * 16.0, w + 20.0) - 10.0
		var ry := fmod(k * 131.0 + t * 190.0 if not reduce_motion else k * 61.0, h)
		draw_line(Vector2(rx, ry), Vector2(rx - 2.0, ry + 11.0), Color(0.60, 0.80, 0.84, 0.08), 1.0, true)
	# Warm lamp reflection on the wet yard.
	draw_circle(Vector2(station_x + station_w * 0.5, h * 0.92), 26.0, Color(glow.r, glow.g, glow.b, 0.035))