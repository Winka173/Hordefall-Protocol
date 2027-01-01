class_name Glyph
extends Control
## Small drawn signs: the four elements and the five forms. Vector shapes, sharp at any size.

var kind := "el"     # "el", "form", "lock", "star", "play", "back", "gear", "pause"
var index := 0
var col := Color.WHITE
var disc := true     # dark disc behind the sign


static func make(k: String, i := 0, size := 64.0, c := Color.TRANSPARENT, with_disc := true) -> Glyph:
	var g := Glyph.new()
	g.kind = k
	g.index = i
	g.disc = with_disc
	g.col = c if c.a > 0.0 else (D.EL_COL[i] if k == "el" and i >= 0 else Kit.TEXT)
	g.custom_minimum_size = Vector2(size, size)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.5
	if disc:
		draw_circle(c, r, Color(0.093, 0.096, 0.081, 0.9))
		draw_arc(c, r - 1.5, 0, TAU, 40, col, maxf(2.0, r * 0.09), true)
	paint(self, kind, index, c, r * (0.62 if disc else 0.95), col)


static func _poly(ci: CanvasItem, pts: Array, c: Vector2, r: float, col: Color) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in pts:
		p.append(c + q * r)
	ci.draw_colored_polygon(p, col)


static func paint(ci: CanvasItem, k: String, i: int, c: Vector2, r: float, col: Color) -> void:
	var w := maxf(2.0, r * 0.2)
	if k == "el":
		match i:
			D.FIRE:
				_poly(ci, [Vector2(0, -1), Vector2(0.28, -0.45), Vector2(0.62, -0.1), Vector2(0.7, 0.4), Vector2(0.42, 0.85), Vector2(0, 1), Vector2(-0.42, 0.85), Vector2(-0.7, 0.4), Vector2(-0.55, -0.05), Vector2(-0.3, 0.1), Vector2(-0.25, -0.5)], c, r, col)
				_poly(ci, [Vector2(0, -0.1), Vector2(0.3, 0.4), Vector2(0.2, 0.8), Vector2(0, 0.88), Vector2(-0.2, 0.8), Vector2(-0.3, 0.4)], c, r, col.lightened(0.55))
			D.ELEC:
				_poly(ci, [Vector2(0.25, -1), Vector2(-0.55, 0.12), Vector2(-0.05, 0.12), Vector2(-0.3, 1), Vector2(0.58, -0.22), Vector2(0.05, -0.22)], c, r, col)
			D.ICE:
				for a in 3:
					var d := Vector2.UP.rotated(a * PI / 3.0)
					ci.draw_line(c - d * r, c + d * r, col, w, true)
					for s: float in [-1.0, 1.0]:
						var tip: Vector2 = c + d * r * 0.62 * s
						ci.draw_line(tip, tip + d.rotated(0.75) * r * 0.32 * s, col, w * 0.8, true)
						ci.draw_line(tip, tip + d.rotated(-0.75) * r * 0.32 * s, col, w * 0.8, true)
			D.ACID:
				_poly(ci, [Vector2(0, -1), Vector2(0.45, -0.25), Vector2(0.68, 0.3), Vector2(0.5, 0.78), Vector2(0, 1), Vector2(-0.5, 0.78), Vector2(-0.68, 0.3), Vector2(-0.45, -0.25)], c, r, col)
				ci.draw_circle(c + Vector2(-0.2, 0.32) * r, r * 0.17, col.darkened(0.45))
				ci.draw_circle(c + Vector2(0.22, 0.58) * r, r * 0.1, col.darkened(0.45))
			_:
				ci.draw_circle(c, r * 0.35, col)
	elif k == "form":
		match i:
			0:   # bounce
				ci.draw_polyline(PackedVector2Array([c + Vector2(-0.9, -0.5) * r, c + Vector2(-0.25, 0.6) * r, c + Vector2(0.35, -0.3) * r, c + Vector2(0.9, 0.55) * r]), col, w, true)
				ci.draw_circle(c + Vector2(0.9, 0.55) * r, w, col)
			1:   # spread
				ci.draw_circle(c, r * 0.28, col)
				for a in 6:
					var d := Vector2.UP.rotated(a * TAU / 6.0)
					ci.draw_line(c + d * r * 0.5, c + d * r * 0.95, col, w, true)
			2:   # pierce
				ci.draw_line(c + Vector2(-1, 0) * r, c + Vector2(0.5, 0) * r, col, w, true)
				_poly(ci, [Vector2(1, 0), Vector2(0.35, -0.42), Vector2(0.35, 0.42)], c, r, col)
				ci.draw_line(c + Vector2(-0.3, -0.75) * r, c + Vector2(-0.3, 0.75) * r, col, w * 0.7, true)
			3:   # explode
				var p: Array = []
				for a in 16:
					p.append(Vector2.UP.rotated(a * TAU / 16.0) * (1.0 if a % 2 == 0 else 0.5))
				_poly(ci, p, c, r, col)
			4:   # split
				ci.draw_line(c + Vector2(-0.95, 0) * r, c + Vector2(-0.1, 0) * r, col, w, true)
				ci.draw_line(c + Vector2(-0.1, 0) * r, c + Vector2(0.85, -0.7) * r, col, w, true)
				ci.draw_line(c + Vector2(-0.1, 0) * r, c + Vector2(0.85, 0.7) * r, col, w, true)
				ci.draw_line(c + Vector2(-0.1, 0) * r, c + Vector2(0.95, 0) * r, col, w, true)
			_:
				ci.draw_arc(c, r * 0.5, 0, TAU, 24, col, w, true)
	elif k == "lock":
		ci.draw_arc(c + Vector2(0, -0.25) * r, r * 0.42, PI, TAU, 16, col, w, true)
		ci.draw_rect(Rect2(c + Vector2(-0.62, -0.25) * r, Vector2(1.24, 1.05) * r), col)
	elif k == "star":
		var p: Array = []
		for a in 10:
			p.append(Vector2.UP.rotated(a * TAU / 10.0) * (1.0 if a % 2 == 0 else 0.45))
		_poly(ci, p, c, r, col)
	elif k == "play":
		_poly(ci, [Vector2(-0.55, -0.85), Vector2(0.9, 0), Vector2(-0.55, 0.85)], c, r, col)
	elif k == "back":
		ci.draw_polyline(PackedVector2Array([c + Vector2(0.35, -0.8) * r, c + Vector2(-0.5, 0) * r, c + Vector2(0.35, 0.8) * r]), col, w * 1.3, true)
	elif k == "pause":
		ci.draw_rect(Rect2(c + Vector2(-0.6, -0.75) * r, Vector2(0.42, 1.5) * r), col)
		ci.draw_rect(Rect2(c + Vector2(0.18, -0.75) * r, Vector2(0.42, 1.5) * r), col)
	elif k == "gear":
		for a in 8:
			var d := Vector2.UP.rotated(a * TAU / 8.0)
			ci.draw_line(c + d * r * 0.55, c + d * r, col, w * 1.5)
		ci.draw_arc(c, r * 0.55, 0, TAU, 24, col, w * 1.4, true)
	elif k == "swap":
		ci.draw_arc(c, r * 0.72, -2.6, 0.2, 20, col, w, true)
		_poly(ci, [Vector2(0.95, 0.42), Vector2(0.42, 0.18), Vector2(0.96, -0.12)], c, r, col)
		ci.draw_arc(c, r * 0.72, 0.55, 3.35, 20, col, w, true)
		_poly(ci, [Vector2(-0.95, -0.42), Vector2(-0.42, -0.18), Vector2(-0.96, 0.12)], c, r, col)
