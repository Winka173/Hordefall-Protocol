class_name Kit
extends RefCounted
## Look of the interface in one place: the hardware of a quarantine zone. Cut steel plates with rivets,
## chipped warning paint, stencil lettering, warning tape; plus fonts, colours and small motions.
## Screens are laid out for a 1080 wide portrait canvas; the height grows with the phone.

const BG := Color("100f0c")
const PANEL := Color("2b2d27")
const PANEL_HI := Color("42453b")
const LINE := Color("6a6a58")
const TEXT := Color("f3ead4")
const DIM := Color("a8a491")
const AMBER := Color("f7b21b")
const AMBER_D := Color("a8660d")
const RED := Color("d8452a")
const GREEN := Color("7cc552")
const BLUE := Color("4d9fd6")
const GOLD := Color("ffd84a")
const TIER := [Color("c9cfdb"), Color("58b4ff"), Color("b57bff"), Color("ffcc3e")]
const TIER_VI := ["Trắng", "Xanh", "Tím", "Vàng"]
const TIER_EN := ["White", "Blue", "Purple", "Gold"]

static var _fonts := {}
static var _tex := {}


static func font(kind := "head") -> Font:
	if not _fonts.has(kind):
		var file: String = {"title": "BigShouldersStencil-ExtraBold", "head": "BarlowCondensed-Bold",
			"num": "BarlowCondensed-SemiBold", "mid": "BarlowCondensed-Medium",
			"body": "BeVietnamPro-Medium", "bold": "BeVietnamPro-SemiBold"}[kind]
		_fonts[kind] = load("res://fonts/%s.ttf" % file)
	return _fonts[kind]


## Lets go of every picture that is not on the screen: the menus show up to 170 MB of them, a fight needs a dozen.
static func drop() -> void:
	_tex.clear()


static func tex(n: String) -> Texture2D:
	if not _tex.has(n):
		var p := "res://art/ui/%s" % n
		if not p.get_extension() in ["png", "jpg"]:
			p += ".png"
		_tex[n] = load(p) if ResourceLoader.exists(p) else null
	return _tex[n]


static func box(col: Color, radius := 18, border := 0, border_col := LINE, cut := true) -> Plate:
	var s := Plate.new()
	s.bg_color = col
	s.radius = radius
	s.cut = cut
	s.set_border_width_all(border)
	s.border_color = border_col
	return s


## the stock widgets that the screens do not dress themselves: scroll bars as a worn slider in a slot
static func theme() -> Theme:
	var th := Theme.new()
	for bar in ["VScrollBar", "HScrollBar"]:
		th.set_stylebox("scroll", bar, box(Color(0, 0, 0, 0.45), 4, 1, Color(0, 0, 0, 0.6)))
		th.set_stylebox("scroll_focus", bar, box(Color(0, 0, 0, 0.45), 4, 1, Color(0, 0, 0, 0.6)))
		for st in ["grabber", "grabber_highlight", "grabber_pressed"]:
			var g := box(AMBER_D if st == "grabber" else AMBER, 4)
			g.content_margin_left = 5
			g.content_margin_right = 5
			g.content_margin_top = 5
			g.content_margin_bottom = 5
			th.set_stylebox(st, bar, g)
	return th


## a strip of worn warning tape, to mark the head of a sheet or the edge of a bar
static func tape(h := 16.0) -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(0, h)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := box(Color("e2a417"), 4)
	s.stripes = true
	p.add_theme_stylebox_override("panel", s)
	return p


static func label(text: String, size := 34, col := TEXT, kind := "head", align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(kind))
	l.add_theme_font_size_override("font_size", maxi(size, 25))      # smaller than this is a blur on a phone
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func outline(l: Label, size := 8, col := Color(0, 0, 0, 0.85)) -> Label:
	l.add_theme_constant_override("outline_size", size)
	l.add_theme_color_override("font_outline_color", col)
	return l


static func panel(col := PANEL, radius := 20, border := 2, border_col := LINE) -> PanelContainer:
	var p := PanelContainer.new()
	var s := box(col, radius, border, border_col)
	s.rivets = true
	p.add_theme_stylebox_override("panel", s)
	return p


static func pic(n: String, size := Vector2(96, 96)) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## chunky button with a darker lip; kind: "go" amber, "dark", "red", "green", "ghost"
static func button(text: String, kind := "go", size := 40, min_size := Vector2(0, 104)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font("title"))
	b.add_theme_font_size_override("font_size", size)
	var base: Color = {"go": AMBER, "dark": PANEL_HI, "red": RED, "green": GREEN, "ghost": Color(1, 1, 1, 0.06), "blue": Color("3f86b4")}[kind]
	var fg := Color("17110a") if kind in ["go", "green"] else TEXT
	for st in ["normal", "hover", "pressed", "disabled"]:
		var c := base
		if st == "hover":
			c = base.lightened(0.08)
		elif st == "pressed":
			c = base.darkened(0.14)
		elif st == "disabled":
			c = Color(0.3, 0.3, 0.27)
		var s := box(c, 18)
		s.hazard = kind == "go" and st != "disabled"
		s.border_width_bottom = 0 if st == "pressed" or kind == "ghost" else (10 if kind == "go" else 8)
		s.border_color = c.darkened(0.12) if s.hazard else c.darkened(0.42)
		s.content_margin_left = 30
		s.content_margin_right = 30
		s.content_margin_top = 14 if st == "pressed" else 8
		s.content_margin_bottom = 8 if st == "pressed" else 16
		if kind == "ghost":
			s.set_border_width_all(2)
			s.border_color = LINE
		b.add_theme_stylebox_override(st, s)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, fg)
	b.add_theme_color_override("font_disabled_color", Color(0.55, 0.57, 0.62))
	b.pressed.connect(func(): Sfx.play("ui_tap", -4.0))
	b.button_down.connect(func(): pop(b, 0.96, 0.08))
	return b


static func bar(col := GREEN, back := Color(0, 0, 0, 0.55), h := 22.0) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, h)
	p.max_value = 1.0
	p.step = 0.0
	p.add_theme_stylebox_override("background", box(back, 6, 2, Color(0, 0, 0, 0.7)))
	var f := box(col, 6)
	f.ticks = maxf(h * 0.8, 12.0)
	f.border_width_bottom = 5
	f.border_color = col.darkened(0.3)
	p.add_theme_stylebox_override("fill", f)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func hbox(sep := 16) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


static func vbox(sep := 16) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func margin(c: Control, l := 24, t := 24, r := 24, b := 24) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_bottom", b)
	m.add_child(c)
	return m


static func spacer(w := 0.0, h := 0.0, grow := false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if grow:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


## small pill that shows a currency with its picture
static func chip(icon: String, text: String, col := TEXT) -> PanelContainer:
	var p := PanelContainer.new()
	var s := box(Color(0.06, 0.06, 0.05, 0.72), 16, 2, Color(0.75, 0.72, 0.6, 0.28), false)
	s.content_margin_left = 10
	s.content_margin_right = 22
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", s)
	var h := hbox(8)
	h.add_child(pic(icon, Vector2(52, 52)))
	var l := label(text, 34, col, "num")
	l.name = "v"
	h.add_child(l)
	p.add_child(h)
	return p


static func fmt(n: int) -> String:
	if n >= 1000000:
		return "%.1fM" % (n / 1000000.0)
	if n >= 10000:
		return "%.1fK" % (n / 1000.0)
	return str(n)


# ------------------------------------------------------------------ motion
static func pop(c: Control, from := 1.15, dur := 0.18) -> void:
	if not c.is_inside_tree():
		return
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2.ONE * from
	c.create_tween().tween_property(c, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func rise(c: Control, delay := 0.0, dist := 60.0, dur := 0.32) -> void:
	c.modulate.a = 0.0
	var t := c.create_tween()
	t.tween_interval(delay)
	t.tween_callback(func():
		var y := c.position.y
		c.position.y = y + dist
		var t2 := c.create_tween().set_parallel()
		t2.tween_property(c, "position:y", y, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t2.tween_property(c, "modulate:a", 1.0, dur * 0.7))


static func fade_in(c: CanvasItem, dur := 0.25, delay := 0.0) -> void:
	c.modulate.a = 0.0
	var t := c.create_tween()
	t.tween_interval(delay)
	t.tween_property(c, "modulate:a", 1.0, dur)


static func pulse(c: Control, amount := 1.06, period := 0.9) -> Tween:
	c.pivot_offset = c.size * 0.5
	var t := c.create_tween().set_loops()
	t.tween_property(c, "scale", Vector2.ONE * amount, period * 0.5).set_trans(Tween.TRANS_SINE)
	t.tween_property(c, "scale", Vector2.ONE, period * 0.5).set_trans(Tween.TRANS_SINE)
	return t
