class_name Plate
extends StyleBox
## The look of every box in the game: a plate cut by hand, worn steel or chipped paint, scuffed edges,
## rivets, warning stripes. It carries the few members of a flat style box that the screens use,
## so it stands wherever a flat box stood.

enum Mat { AUTO, STEEL, PAINT, NONE }

var bg_color := Color.WHITE:
	set(v):
		if v != bg_color:
			bg_color = v
			emit_changed()
var border_color := Color.BLACK:
	set(v):
		if v != border_color:
			border_color = v
			emit_changed()
var border_width_left := 0
var border_width_top := 0
var border_width_right := 0
var border_width_bottom := 0
var radius := 18.0
var cut := true          ## false: a small tag with even corners
var skin := Mat.AUTO
var rivets := false      ## a rivet in each corner when the plate is large enough
var hazard := false      ## the bottom lip carries warning stripes
var stripes := false     ## the whole plate is warning tape
var tape := 0.0          ## height of a band of warning tape along the top edge
var ticks := 0.0         ## gauge marks every so many pixels, for bars

const TEX := 1024.0
static var _steel: Texture2D
static var _paint: Texture2D
static var _wear: Texture2D
static var _rivet: Texture2D


func set_border_width_all(w: int) -> void:
	border_width_left = w
	border_width_top = w
	border_width_right = w
	border_width_bottom = w


func set_corner_radius_all(r: int) -> void:
	radius = r


func _get_style_margin(side: Side) -> float:
	match side:
		SIDE_LEFT:
			return border_width_left
		SIDE_TOP:
			return border_width_top + tape
		SIDE_RIGHT:
			return border_width_right
	return border_width_bottom


static func _load() -> void:
	if _steel == null:
		_steel = load("res://art/ui/ui_steel.jpg")
		_paint = load("res://art/ui/ui_paint.jpg")
		_wear = load("res://art/ui/ui_wear.png")
		_rivet = load("res://art/ui/ui_rivet.png")


## corners in the order top left, top right, bottom right, bottom left
func _corners(w: float, h: float) -> Array:
	var c := clampf(radius * 0.62, 3.0, 16.0)
	c = minf(c, minf(w, h) * 0.34)
	if not cut:
		return [c * 0.7, c * 0.7, c * 0.7, c * 0.7]
	return [c, c * 0.42, c, c * 0.42]


func _poly(r: Rect2, cs: Array, shrink := 0.0) -> PackedVector2Array:
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	var a := maxf(float(cs[0]) - shrink, 0.0)
	var b := maxf(float(cs[1]) - shrink, 0.0)
	var c := maxf(float(cs[2]) - shrink, 0.0)
	var d := maxf(float(cs[3]) - shrink, 0.0)
	return PackedVector2Array([Vector2(x0 + a, y0), Vector2(x1 - b, y0), Vector2(x1, y0 + b), Vector2(x1, y1 - c),
		Vector2(x1 - c, y1), Vector2(x0 + d, y1), Vector2(x0, y1 - d), Vector2(x0, y0 + a)])


func _skin_of(col: Color) -> Texture2D:
	var k := skin
	if k == Mat.AUTO:
		if col.a < 0.3:
			k = Mat.NONE
		elif col.s > 0.42 and col.v > 0.42:
			k = Mat.PAINT
		else:
			k = Mat.STEEL
	if k == Mat.STEEL:
		return _steel
	if k == Mat.PAINT:
		return _paint
	return null


# a filled shape: lighter at the top, darker at the bottom, the material multiplied in
func _mesh(ci: RID, pts: PackedVector2Array, idx: PackedInt32Array, col: Color, tex: Texture2D, frame: Rect2, off: Vector2, scale: float) -> void:
	var cols := PackedColorArray()
	var uvs := PackedVector2Array()
	var lift := 1.25 if tex == _steel else 1.1     # the material darkens what it covers
	var solid := col.a > 0.55
	for p in pts:
		var t := clampf((p.y - frame.position.y) / maxf(frame.size.y, 1.0), 0.0, 1.0)
		var k := (lerpf(1.1, 0.86, t) if solid else 1.0) * (lift if tex else 1.0)
		cols.append(Color(minf(col.r * k, 1.0), minf(col.g * k, 1.0), minf(col.b * k, 1.0), col.a))
		uvs.append((p - frame.position + off) / scale)
	if tex:
		RenderingServer.canvas_item_add_triangle_array(ci, idx, pts, cols, uvs, PackedInt32Array(), PackedFloat32Array(), tex.get_rid())
	else:
		RenderingServer.canvas_item_add_triangle_array(ci, idx, pts, cols)


static func _fan(n: int) -> PackedInt32Array:
	var idx := PackedInt32Array()
	for i in range(1, n - 1):
		idx.append_array([0, i, i + 1])
	return idx


# black slanted bars over whatever lies in the band
func _bars(ci: RID, band: Rect2, alpha := 0.9) -> void:
	var hh := band.size.y
	var wide := maxf(hh * 1.15, 12.0)
	var pts := PackedVector2Array()
	var idx := PackedInt32Array()
	var x := band.position.x + hh
	var n := 0
	while x + wide <= band.end.x:
		pts.append_array([Vector2(x, band.position.y), Vector2(x + wide, band.position.y),
			Vector2(x + wide - hh, band.end.y), Vector2(x - hh, band.end.y)])
		idx.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
		n += 4
		x += wide * 2.0
	if n == 0:
		return
	var cols := PackedColorArray()
	cols.resize(n)
	cols.fill(Color(0.07, 0.06, 0.05, alpha))
	RenderingServer.canvas_item_add_triangle_array(ci, idx, pts, cols)


func _draw(ci: RID, rect: Rect2) -> void:
	var w := rect.size.x
	var h := rect.size.y
	if w < 2.0 or h < 2.0:
		return
	_load()
	var cs := _corners(w, h)
	var bl := float(border_width_left)
	var bt := float(border_width_top)
	var br := float(border_width_right)
	var bb := float(border_width_bottom)
	var edged := bl + bt + br + bb > 0.0 and border_color.a > 0.0
	var solid := bg_color.a > 0.55
	# where on the sheet of material this plate is cut from: fixed for a size, so it does not swim
	var scale := maxf(TEX, maxf(w, h))
	var off := Vector2.ZERO
	if ticks <= 0.0:
		var hs := absi(hash(Vector2i(int(w), int(h)))) + int(bg_color.to_rgba32() % 977)
		off = Vector2(float(hs % 613) / 613.0 * (scale - w), float((hs / 613) % 587) / 587.0 * (scale - h))
	var outer := _poly(rect, cs)
	var inner_rect := Rect2(rect.position + Vector2(bl, bt), Vector2(w - bl - br, h - bt - bb))
	var inner := outer
	if edged and inner_rect.size.x > 1.0 and inner_rect.size.y > 1.0:
		inner = _poly(inner_rect, cs, maxf(maxf(bl, bt), maxf(br, bb)) * 0.55)
		# the rim, as a ring so a see-through middle stays see-through
		var ring := PackedVector2Array(outer)
		ring.append_array(inner)
		var ri := PackedInt32Array()
		for i in 8:
			var j := (i + 1) % 8
			ri.append_array([i, j, 8 + j, i, 8 + j, 8 + i])
		_mesh(ci, ring, ri, border_color, _skin_of(border_color) if border_color.a > 0.55 else null, rect, off, scale)
	# the face
	var face_tex := _skin_of(bg_color)
	if stripes:
		face_tex = _paint
	_mesh(ci, inner, _fan(8), bg_color, face_tex, rect, off, scale)
	if stripes:
		_bars(ci, inner_rect)
	elif face_tex == _paint and solid and w >= 120.0 and h >= 50.0:
		# fresh paint in the middle, where the lettering goes; the chips stay towards the edges
		var ix := minf(w * 0.2, 70.0)
		var iy := h * 0.24
		var mid := inner_rect.grow_individual(-ix, -iy, -ix, -iy)
		var far := inner_rect.grow_individual(-ix * 0.25, -2.0, -ix * 0.25, -3.0)
		var k := 1.04
		var c1 := Color(minf(bg_color.r * k, 1.0), minf(bg_color.g * k, 1.0), minf(bg_color.b * k, 1.0), 0.72)
		var c0 := Color(c1, 0.0)
		var mp := PackedVector2Array([mid.position, Vector2(mid.end.x, mid.position.y), mid.end, Vector2(mid.position.x, mid.end.y),
			far.position, Vector2(far.end.x, far.position.y), far.end, Vector2(far.position.x, far.end.y)])
		var mi := PackedInt32Array([0, 1, 2, 0, 2, 3])
		for i in 4:
			var j := (i + 1) % 4
			mi.append_array([i, j, 4 + j, i, 4 + j, 4 + i])
		RenderingServer.canvas_item_add_triangle_array(ci, mi, mp, PackedColorArray([c1, c1, c1, c1, c0, c0, c0, c0]))
	if tape > 0.0:
		var band := Rect2(inner_rect.position + Vector2(cs[0], 0), Vector2(inner_rect.size.x - float(cs[0]) - float(cs[1]), tape))
		var bp := PackedVector2Array([band.position, Vector2(band.end.x, band.position.y), band.end, Vector2(band.position.x, band.end.y)])
		_mesh(ci, bp, PackedInt32Array([0, 1, 2, 0, 2, 3]), Color("e2a417"), _paint, rect, off, scale)
		_bars(ci, band)
		RenderingServer.canvas_item_add_line(ci, Vector2(band.position.x, band.end.y), band.end, Color(0, 0, 0, 0.6), 2.0)
	if hazard and bb >= 5.0:
		var lip := Rect2(rect.position.x + float(cs[3]) + 2.0, rect.end.y - bb + 1.0, w - float(cs[3]) - float(cs[2]) - 4.0, bb - 1.0)
		_bars(ci, lip, 0.82)
	if ticks > 0.0:
		var x := inner_rect.position.x + ticks
		while x < inner_rect.end.x - 2.0:
			RenderingServer.canvas_item_add_line(ci, Vector2(x, inner_rect.position.y + 1.0), Vector2(x, inner_rect.end.y - 1.0), Color(0, 0, 0, 0.3), 2.0)
			x += ticks
	if not solid:
		return
	# light along the top left, shade along the bottom right: the plate has thickness
	if h >= 30.0 and w >= 30.0:
		var e := _poly(inner_rect.grow(-1.5), cs, 1.5)
		RenderingServer.canvas_item_add_polyline(ci, PackedVector2Array([e[6], e[7], e[0], e[1]]), PackedColorArray([Color(1, 1, 1, 0.16)]), 2.0, true)
		RenderingServer.canvas_item_add_polyline(ci, PackedVector2Array([e[2], e[3], e[4], e[5]]), PackedColorArray([Color(0, 0, 0, 0.34)]), 2.0, true)
	# scuffed edges
	if w >= 84.0 and h >= 50.0 and not stripes:
		var m := 30.0 if h >= 64.0 else 22.0
		RenderingServer.canvas_item_add_nine_patch(ci, rect, Rect2(0, 0, 128, 128), _wear.get_rid(), Vector2(m, m), Vector2(m, m),
			RenderingServer.NINE_PATCH_TILE, RenderingServer.NINE_PATCH_TILE, false, Color(1, 1, 1, 0.8 if face_tex == _paint else 0.6))
	# a hard outline keeps the cut readable on any background
	var line := PackedVector2Array(outer)
	line.append(outer[0])
	RenderingServer.canvas_item_add_polyline(ci, line, PackedColorArray([Color(0.03, 0.03, 0.02, 0.7)]), 1.5, true)
	if rivets and w >= 300.0 and h >= 150.0:
		var inset := maxf(bl, 2.0) + 12.0
		var sz := Vector2(16, 16)
		for p: Vector2 in [Vector2(rect.position.x + inset + float(cs[0]) * 0.5, rect.position.y + inset + float(cs[0]) * 0.5 + tape), Vector2(rect.end.x - inset, rect.position.y + inset + tape),
				Vector2(rect.end.x - inset - float(cs[2]) * 0.5, rect.end.y - inset - float(cs[2]) * 0.5), Vector2(rect.position.x + inset, rect.end.y - inset)]:
			RenderingServer.canvas_item_add_texture_rect(ci, Rect2(p - sz * 0.5, sz), _rivet.get_rid())
