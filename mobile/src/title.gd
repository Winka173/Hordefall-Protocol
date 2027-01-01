extends Control
## First screen: the key picture, the name, one touch to go on.

var main: Node
var _t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = Kit.tex("bg_title.jpg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	var shade := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.03, 0.06, 0.85))
	g.set_color(1, Color(0.02, 0.03, 0.06, 0.9))
	g.add_point(0.32, Color(0.02, 0.03, 0.06, 0.0))
	g.add_point(0.72, Color(0.02, 0.03, 0.06, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	shade.texture = gt
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var logo := Kit.vbox(-30)
	logo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	logo.offset_top = 150
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(logo)
	logo.add_child(Kit.outline(Kit.label("HORDEFALL", 210, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER), 18))
	var row := Kit.hbox(20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for k in 2:
		var bar := ColorRect.new()
		bar.color = Kit.AMBER
		bar.custom_minimum_size = Vector2(150, 14)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bar)
		if k == 0:
			row.add_child(Kit.outline(Kit.label("PROTOCOL", 104, Kit.AMBER, "title"), 14))
	logo.add_child(row)
	Kit.rise(logo, 0.15, -90.0, 0.5)
	var tap := Kit.outline(Kit.label(T.t("CHẠM ĐỂ BẮT ĐẦU", "TOUCH TO START"), 58, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER), 12)
	tap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	tap.offset_top = -330
	tap.offset_bottom = -250
	add_child(tap)
	var tw := tap.create_tween().set_loops()
	tw.tween_property(tap, "modulate:a", 0.35, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(tap, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	var ver := Kit.label("v%s" % ProjectSettings.get_setting("application/config/version"), 26, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER)
	ver.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ver.offset_top = -90
	ver.offset_bottom = -50
	add_child(ver)
	Sfx.tune("menu")


func _process(dt: float) -> void:
	_t += dt


func _gui_input(e: InputEvent) -> void:
	if _t > 0.4 and ((e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed)):
		Sfx.play("ui_tap")
		main.go("shell", "home")
