extends CanvasLayer
## Battle screen for one thumb: drag anywhere to walk, one big button swaps the gun.
## No second stick, no big map; an arrow points to the goal.

class Pad:
	extends Control
	var hud: CanvasLayer

	func _draw() -> void:
		hud.paint(self)

var battle: Battle
var root: Control
var pad: Pad
var hp_bar: ProgressBar
var hp_text: Label
var ult_bar: ProgressBar
var obj_text: Label
var obj_bar: ProgressBar
var boss_box: Control
var boss_bar: ProgressBar
var boss_name: Label
var boss_weak: Glyph
var flash: TextureRect
var pause_box: Control
var stick_on := false
var stick_id := -1
var stick_from := Vector2.ZERO
var stick_now := Vector2.ZERO
var swap_pop := 0.0
var gold_pop := 0.0
var hit_t := 0.0
var _texts: Array[Label] = []
var _hp_show := 1.0
var hint: Label
var _moved := 0.0
var _last_pos := Vector2.ZERO


func _ready() -> void:
	layer = 5
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	flash = TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.9, 0.05, 0.05, 0.0))
	g.set_color(1, Color(0.9, 0.05, 0.05, 0.75))
	g.set_offset(0, 0.55)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 1.0)
	flash.texture = gt
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.stretch_mode = TextureRect.STRETCH_SCALE
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.modulate.a = 0.0
	root.add_child(flash)
	pad = Pad.new()
	pad.hud = self
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pad)
	hint = Kit.outline(Kit.label("", 40, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER), 12)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -520
	hint.offset_bottom = -420
	hint.offset_left = 60
	hint.offset_right = -60
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.modulate.a = 0.0
	root.add_child(hint)
	_top()
	_pause_menu()


func _top() -> void:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_TOP_WIDE)
	for s in ["left", "right"]:
		m.add_theme_constant_override("margin_" + s, 28)
	m.add_theme_constant_override("margin_top", 40)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(m)
	var col := Kit.vbox(14)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(col)
	var row := Kit.hbox(18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(row)
	# hero face in a frame of the hero's colour
	var face := PanelContainer.new()
	var fs := Kit.box(Color(0.139, 0.144, 0.121), 56, 5, battle.hdef.col, false)
	face.add_theme_stylebox_override("panel", fs)
	face.custom_minimum_size = Vector2(100, 100)
	var fp := Kit.pic("face_hero_" + battle.hdef.id, Vector2(86, 86))
	face.add_child(fp)
	face.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(face)
	# the health bar keeps to the hero's corner: a fixed width beside the face, the rest of the row stays free
	var bars := Kit.vbox(8)
	bars.custom_minimum_size = Vector2(390, 0)
	bars.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bars.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bars)
	var hp_wrap := Control.new()
	hp_wrap.custom_minimum_size = Vector2(0, 40)
	hp_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_bar = Kit.bar(Kit.GREEN, Color(0, 0, 0, 0.6), 40)
	hp_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_wrap.add_child(hp_bar)
	hp_text = Kit.outline(Kit.label("", 30, Kit.TEXT, "num", HORIZONTAL_ALIGNMENT_CENTER), 6)
	hp_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_text.offset_top = -4
	hp_wrap.add_child(hp_text)
	bars.add_child(hp_wrap)
	ult_bar = Kit.bar(Kit.GOLD, Color(0, 0, 0, 0.6), 16)
	bars.add_child(ult_bar)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(gap)
	var pause := Button.new()
	pause.custom_minimum_size = Vector2(84, 84)
	pause.focus_mode = Control.FOCUS_NONE
	pause.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause.text = "II"
	pause.add_theme_font_override("font", Kit.font("title"))
	pause.add_theme_font_size_override("font_size", 46)
	for st in ["normal", "hover", "pressed"]:
		pause.add_theme_stylebox_override(st, Kit.box(Color(0, 0, 0, 0.5), 22, 2, Color(1, 1, 1, 0.18), false))
	pause.pressed.connect(_pause.bind(true))
	row.add_child(pause)
	# objective
	var ob := PanelContainer.new()
	var os := Kit.box(Color(0, 0, 0, 0.5), 14, 0)
	os.content_margin_left = 22
	os.content_margin_right = 22
	os.content_margin_top = 8
	os.content_margin_bottom = 12
	ob.add_theme_stylebox_override("panel", os)
	ob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ob.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN      # a tag as wide as its words, not a bar across the screen
	var ov := Kit.vbox(6)
	var orow := Kit.hbox(12)
	var tag := Kit.label("%d-%d" % [battle.stage.region + 1, battle.stage.index + 1], 36, Kit.AMBER, "title")
	orow.add_child(tag)
	obj_text = Kit.label("", 34, Kit.TEXT, "head")
	orow.add_child(obj_text)
	ov.add_child(orow)
	obj_bar = Kit.bar(Kit.AMBER, Color(1, 1, 1, 0.16), 16)
	obj_bar.custom_minimum_size.x = 420
	ov.add_child(obj_bar)
	ob.add_child(ov)
	col.add_child(ob)
	# boss
	boss_box = Kit.vbox(4)
	boss_box.visible = false
	boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var brow := Kit.hbox(12)
	boss_name = Kit.outline(Kit.label("", 38, Kit.RED.lightened(0.25), "title"), 8)
	boss_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brow.add_child(boss_name)
	var wl := Kit.outline(Kit.label(T.t("ĐIỂM YẾU", "WEAK TO"), 26, Kit.DIM, "head"), 6)
	brow.add_child(wl)
	boss_weak = Glyph.make("el", 0, 52)
	brow.add_child(boss_weak)
	boss_box.add_child(brow)
	boss_bar = Kit.bar(Kit.RED, Color(0, 0, 0, 0.65), 30)
	boss_box.add_child(boss_bar)
	col.add_child(boss_box)


func _pause_menu() -> void:
	pause_box = ColorRect.new()
	(pause_box as ColorRect).color = Color(0.03, 0.03, 0.025, 0.78)
	pause_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_box.visible = false
	root.add_child(pause_box)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_box.add_child(c)
	var p := Kit.panel(Kit.PANEL, 28, 3)
	p.custom_minimum_size = Vector2(720, 0)
	c.add_child(p)
	var v := Kit.vbox(26)
	p.add_child(Kit.margin(v, 48, 44, 48, 48))
	v.add_child(Kit.label(T.t("TẠM DỪNG", "PAUSED"), 72, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER))
	var go := Kit.button(T.t("CHƠI TIẾP", "RESUME"), "go", 48, Vector2(0, 124))
	go.pressed.connect(_pause.bind(false))
	v.add_child(go)
	var quit := Kit.button(T.t("RỜI ẢI", "LEAVE STAGE"), "dark", 40)
	quit.pressed.connect(func():
		battle.paused = false
		battle.finish(false))
	v.add_child(quit)


func _pause(on: bool) -> void:
	if battle.over:
		return
	battle.paused = on
	pause_box.visible = on
	stick_on = false
	battle.drag = Vector2.ZERO


# ------------------------------------------------------------------ input
func swap_centre() -> Vector2:
	return Vector2(root.size.x - 178.0, root.size.y - 300.0)


func _input(e: InputEvent) -> void:
	if battle.paused or battle.over:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.distance_to(swap_centre()) < 150.0:
				battle.swap()
			elif not stick_on and e.position.y > 230.0:
				stick_on = true
				stick_id = e.index
				stick_from = e.position
				stick_now = e.position
		elif e.index == stick_id:
			stick_on = false
			battle.drag = Vector2.ZERO
	elif e is InputEventScreenDrag and stick_on and e.index == stick_id:
		stick_now = e.position
		var d := (stick_now - stick_from) / 120.0
		if d.length() > 1.0:
			# the base follows the thumb, so a long drag never runs out of room
			stick_from = stick_now - d.normalized() * 120.0
			d = d.normalized()
		battle.drag = d if d.length() > 0.12 else Vector2.ZERO
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE:
		battle.swap()


func _keys() -> void:
	if stick_on:
		return
	var v := Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	battle.drag = v.normalized() if v.length() > 0.0 else Vector2.ZERO


# ------------------------------------------------------------------ frame
func _process(dt: float) -> void:
	if battle == null:
		return
	_keys()
	var k := battle.hp / battle.max_hp
	_hp_show = lerpf(_hp_show, k, 1.0 - exp(-10.0 * dt))
	hp_bar.value = _hp_show
	hp_text.text = "%d / %d" % [int(ceilf(battle.hp)), int(ceilf(battle.max_hp))]
	var fill: Plate = hp_bar.get_theme_stylebox("fill")
	fill.bg_color = Kit.GREEN if k > 0.5 else (Kit.AMBER if k > 0.25 else Kit.RED)
	fill.border_color = fill.bg_color.darkened(0.3)
	ult_bar.value = float(battle.ult) / battle.ult_need
	obj_text.text = battle.objective
	obj_bar.value = lerpf(obj_bar.value, battle.progress, 1.0 - exp(-8.0 * dt))
	var b := battle.boss
	boss_box.visible = b != null and b.state != 3
	if boss_box.visible:
		boss_name.text = T.d(b.def).to_upper()
		boss_bar.value = b.hp / b.max_hp
		boss_weak.visible = b.weak >= 0
		if b.weak >= 0 and boss_weak.index != b.weak:
			boss_weak.index = b.weak
			boss_weak.col = D.EL_COL[b.weak]
			boss_weak.queue_redraw()
	_hints(dt)
	swap_pop = maxf(0.0, swap_pop - dt * 3.5)
	gold_pop = maxf(0.0, gold_pop - dt * 1.2)
	hit_t = maxf(0.0, hit_t - dt * 2.2)
	var low := clampf(1.0 - k / 0.3, 0.0, 1.0) * (0.35 + 0.2 * sin(Time.get_ticks_msec() * 0.008))
	flash.modulate.a = maxf(hit_t, low)
	pad.queue_redraw()


var _aim_told := 0.0


## Short lines that teach by doing, in the first stage only and only until it has been cleared once:
## drag, aim with the stick, swap on marks, swap when empty, bring the weak element. Later stages show none.
func _hints(dt: float) -> void:
	_moved += battle.hpos.distance_to(_last_pos) if _last_pos != Vector2.ZERO else 0.0
	_last_pos = battle.hpos
	var text := ""
	var col := Kit.TEXT
	var n: int = battle.stage.n
	var g := battle.gun()
	var o := battle.other()
	var foe := battle.boss
	if foe == null:
		for z in battle.zeds:
			if z.state != 3 and z.elite and z.weak >= 0:
				foe = z
				break
	var teach: bool = n == 1 and int(G.s.cleared) < 1 and battle.opt.get("mode", "") == ""
	if not teach:
		pass
	elif _moved < 4.0 and battle.time < 12.0:
		text = T.t("Kéo ngón tay để di chuyển. Súng tự bắn.", "Drag to move. The gun fires by itself.")
	elif _aim_told < 6.0 and battle.time < 40.0:
		_aim_told += dt
		text = T.t("Đẩy cần về phía nào, súng bắn phía đó trước.", "The gun shoots first where you push the stick.")
	elif foe and foe.state != 3 and foe.weak >= 0 and g.el != foe.weak and o.el == foe.weak and battle.swap_cd <= 0.0:
		text = T.t("Điểm yếu của nó là súng kia. Bấm ĐỔI SÚNG!", "Its weak point is your other gun. SWAP!")
		col = D.EL_COL[foe.weak]
	elif battle.swap_cd <= 0.0 and battle.marked_count() >= 3:
		text = T.t("Nhiều con đang dính hệ: bấm ĐỔI SÚNG để kích nổ!", "Many are marked: SWAP to set them off!")
		col = battle.el_col(o.el)
	elif g.ammo <= 0:
		text = T.t("Hết đạn: đổi súng, khẩu cất đi tự nạp nhanh hơn.", "Out of ammo: swap, the stowed gun reloads faster.")
	if text != "":
		hint.text = text
		hint.add_theme_color_override("font_color", col)
	hint.modulate.a = move_toward(hint.modulate.a, 1.0 if text != "" else 0.0, dt * 4.0)


func swapped(golden: bool) -> void:
	swap_pop = 1.0
	if golden:
		gold_pop = 1.0


## The stage is over: the signs of the fight step aside for the last picture.
func leave() -> void:
	for c in get_children():
		if c is CanvasItem:
			c.create_tween().tween_property(c, "modulate:a", 0.0, 0.35)


var _chain_n := 0
var _chain_t := 0.0
var _chain_key := 0


## A reaction went off; those that follow at once count up under one name.
func chain(key: int) -> void:
	_chain_n = _chain_n + 1 if _chain_t > 0.55 else 1
	_chain_t = 1.25
	_chain_key = key


func _chain_sign(ci: Control) -> void:
	if _chain_t <= 0.0:
		return
	_chain_t -= get_process_delta_time()
	var info: Dictionary = D.REACT[_chain_key]
	var word: String = T.d(info) + ("  ×%d" % _chain_n if _chain_n > 1 else "")
	var born := clampf((1.25 - _chain_t) / 0.12, 0.0, 1.0)
	var a := clampf(_chain_t / 0.3, 0.0, 1.0)
	var fs := int(lerpf(118.0, 78.0 + minf(_chain_n, 8) * 3.0, born))
	var f := Kit.font("title")
	var w := f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var at := Vector2((ci.size.x - w) * 0.5, ci.size.y * 0.285)
	ci.draw_string_outline(f, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 18, Color(0.05, 0.04, 0.03, a))
	ci.draw_string(f, at, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(Color(info.col).lightened(0.15), a))


## Health and rounds left, over the hero's own head, where the eyes already are.
func _head_bar(ci: Control) -> void:
	if battle.dead or battle.over:
		return
	var sp := to_screen(battle.v3(battle.hpos) + Vector3(0, 2.55, 0))
	var k := clampf(_hp_show, 0.0, 1.0)
	var r := Rect2(sp - Vector2(62, 8), Vector2(124, 15))
	ci.draw_rect(r.grow(3), Color(0.04, 0.04, 0.035, 0.85))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), Kit.GREEN if k > 0.5 else (Kit.AMBER if k > 0.25 else Kit.RED))
	var g := battle.gun()
	var full: bool = g.ammo > 0
	var m: float = float(g.ammo) / float(g.def.mag) if full else clampf(g.reload / (float(g.def.reload) * 1.25), 0.0, 1.0)
	var r2 := Rect2(r.position + Vector2(0, 19), Vector2(r.size.x, 6))
	ci.draw_rect(r2.grow(2), Color(0.04, 0.04, 0.035, 0.85))
	ci.draw_rect(Rect2(r2.position, Vector2(r2.size.x * m, r2.size.y)), battle.el_col(g.el) if full else Kit.DIM)


func hit() -> void:
	hit_t = 1.0


func to_screen(p: Vector3) -> Vector2:
	var wp := battle.global_transform * p
	if battle.cam.is_position_behind(wp):
		return Vector2(-4000, -4000)     # behind the camera: far off the screen, never a mirrored or endless point
	# the camera already answers in the units of the interface (1080 wide), whatever the phone has:
	# scaling once more put every number and arrow off its place on any other screen
	var sp := battle.cam.unproject_position(wp)
	return sp.clamp(Vector2(-4000, -4000), Vector2(8000, 8000))


var _nums: Array[Label] = []
var _num_i := 0


## A damage number in the colour of its element: it pops out white, takes its colour, flies up and to one
## side in a small arc and falls a little as it fades. Heavier hits are larger, last longer and end in "!".
func world_number(pos: Vector3, amount: float, col: Color, tier: int) -> void:
	var l: Label
	if _nums.size() < 44:
		l = Kit.outline(Kit.label("", 30, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER), 10)
		root.add_child(l)
		root.move_child(l, 1)
		_nums.append(l)
	else:
		l = _nums[_num_i]
		_num_i = (_num_i + 1) % _nums.size()
		if l.has_meta("tw") and (l.get_meta("tw") as Tween).is_valid():
			(l.get_meta("tw") as Tween).kill()
	var n := int(round(amount))
	l.text = ("%.1fK" % (n / 1000.0) if n >= 10000 else str(n)) + ("!" if tier == 2 else "")
	l.add_theme_font_size_override("font_size", [30, 42, 58][tier])
	l.add_theme_color_override("font_color", Color.WHITE)
	l.reset_size()
	var side := randf_range(-1.0, 1.0)
	var p := to_screen(pos) - l.size * 0.5
	l.position = p
	l.pivot_offset = l.size * 0.5
	l.rotation = side * 0.14
	l.scale = Vector2.ONE * 0.3
	l.modulate.a = 1.0
	var life: float = [0.55, 0.75, 1.05][tier]
	var rise: float = [66.0, 98.0, 140.0][tier]
	var t := l.create_tween().set_parallel()
	l.set_meta("tw", t)
	t.tween_property(l, "scale", Vector2.ONE * [1.0, 1.1, 1.28][tier], 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_method(func(k: float) -> void: l.add_theme_color_override("font_color", Color.WHITE.lerp(col, k)), 0.0, 1.0, 0.14)
	t.tween_property(l, "position:x", p.x + side * [26.0, 40.0, 56.0][tier], life).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", p.y - rise, life * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", p.y - rise * 0.78, life * 0.45).set_delay(life * 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(l, "rotation", 0.0, life * 0.5)
	t.tween_property(l, "modulate:a", 0.0, 0.2).set_delay(life - 0.2)


func world_text(pos: Vector3, s: String, col: Color, size: int) -> void:
	var l: Label
	if _texts.size() < 46:
		l = Kit.outline(Kit.label("", 30, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER), 8)
		root.add_child(l)
		root.move_child(l, 1)
		_texts.append(l)
	else:
		l = _texts.pop_front()
		_texts.append(l)
	l.text = s
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.reset_size()
	var p := to_screen(pos) - l.size * 0.5
	l.position = p
	l.modulate.a = 1.0
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2.ONE * (1.7 if size >= 40 else 1.25)
	var life := 1.0 if size >= 40 else 0.6
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "position:y", p.y - (120.0 if size >= 40 else 70.0), life).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.25).set_delay(life - 0.25)


# ------------------------------------------------------------------ drawn parts
func paint(ci: Control) -> void:
	var now := Time.get_ticks_msec() * 0.001
	# weak points of the elite: a sign over the head tells which gun to bring
	for z in battle.zeds:
		if z.state != 3 and z.elite and z.weak >= 0 and not z.boss:
			var sp := to_screen(battle.v3(z.pos) + Vector3(0, z.def.h * Battle.SC * 1.25, 0))
			ci.draw_circle(sp, 26, Color(0.093, 0.096, 0.081, 0.9))
			ci.draw_arc(sp, 25, 0, TAU, 28, D.EL_COL[z.weak], 4.0, true)
			Glyph.paint(ci, "el", z.weak, sp, 15, D.EL_COL[z.weak])
			var hw := 46.0
			ci.draw_rect(Rect2(sp + Vector2(-hw, 32), Vector2(hw * 2, 9)), Color(0, 0, 0, 0.7))
			ci.draw_rect(Rect2(sp + Vector2(-hw + 1, 33), Vector2((hw * 2 - 2) * z.hp / z.max_hp, 7)), Kit.RED)
	_head_bar(ci)
	_chain_sign(ci)
	# arrow to the goal when it is off the screen
	if battle.goal_pos != Vector2.INF:
		var gp := to_screen(battle.v3(battle.goal_pos))
		var view := Rect2(Vector2(70, 330), ci.size - Vector2(140, 720))
		if not view.has_point(gp):
			var c := ci.size * 0.5
			var d := (gp - c).normalized()
			var edge := Vector2(clampf(gp.x, view.position.x, view.end.x), clampf(gp.y, view.position.y, view.end.y))
			var bob := d * (6.0 * sin(now * 6.0))
			var tip := edge + bob
			var side := Vector2(-d.y, d.x)
			ci.draw_colored_polygon(PackedVector2Array([tip + d * 34, tip - d * 18 + side * 28, tip - d * 6, tip - d * 18 - side * 28]), Kit.AMBER)
			var dist := int(battle.hpos.distance_to(battle.goal_pos))
			ci.draw_string(Kit.font("title"), tip - d * 62 + Vector2(-30, 12), "%dm" % dist, HORIZONTAL_ALIGNMENT_CENTER, 60, 30, Kit.TEXT)
	# thumb stick
	if stick_on:
		ci.draw_circle(stick_from, 120, Color(1, 1, 1, 0.06))
		ci.draw_arc(stick_from, 120, 0, TAU, 48, Color(1, 1, 1, 0.28), 4.0, true)
		ci.draw_circle(stick_from + (stick_now - stick_from).limit_length(120), 52, Color(1, 1, 1, 0.32))
	_swap_button(ci, now)
	_gun_card(ci)


func _swap_button(ci: Control, now: float) -> void:
	var c := swap_centre()
	var o := battle.other()
	var col := battle.el_col(o.el)
	var ready := battle.swap_cd <= 0.0
	var marked := battle.marked_count()
	var golden := battle.ult >= battle.ult_need
	var r := 132.0 * (1.0 + swap_pop * 0.12)
	if ready and (marked >= 3 or golden):
		# the button lights up when a swap would set off many reactions
		var glow := Kit.GOLD if golden else col
		for i in 3:
			ci.draw_arc(c, r + 12 + i * 12 + 6 * sin(now * 7.0), 0, TAU, 48, Color(glow, 0.5 - i * 0.14), 8.0, true)
	ci.draw_circle(c, r, Color(0.109, 0.112, 0.095, 0.88))
	ci.draw_circle(c, r - 12, Color(0.217, 0.224, 0.189, 0.95) if ready else Color(0.155, 0.16, 0.135, 0.95))
	ci.draw_arc(c, r - 6, 0, TAU, 64, Kit.GOLD if golden else col, 10.0, true)
	var t := Kit.tex("gun_" + o.def.id)
	if t:
		var w := 190.0
		var rect := Rect2(c - Vector2(w, w * 0.5) * 0.5 + Vector2(0, -8), Vector2(w, w * 0.5))
		ci.draw_texture_rect(t, rect, false, Color(1, 1, 1, 1.0 if ready else 0.35))
	if o.el >= 0:
		var gc := c + Vector2(-r * 0.68, -r * 0.68)
		ci.draw_circle(gc, 30, Color(0.093, 0.096, 0.081))
		ci.draw_arc(gc, 29, 0, TAU, 24, col, 4.0, true)
		Glyph.paint(ci, "el", o.el, gc, 17, col)
	if not ready:
		var k: float = battle.swap_cd / battle.swap_cd_max
		ci.draw_arc(c, r - 6, -PI / 2, -PI / 2 + TAU * k, 48, Color(0, 0, 0, 0.75), 12.0, true)
		ci.draw_string(Kit.font("title"), c + Vector2(-60, 26), "%.1f" % battle.swap_cd, HORIZONTAL_ALIGNMENT_CENTER, 120, 64, Kit.TEXT)
	else:
		var label := T.t("CHIÊU CUỐI", "ULTIMATE") if golden else T.t("ĐỔI SÚNG", "SWAP")
		ci.draw_string_outline(Kit.font("title"), c + Vector2(-110, r * 0.62), label, HORIZONTAL_ALIGNMENT_CENTER, 220, 34, 8, Color(0, 0, 0, 0.9))
		ci.draw_string(Kit.font("title"), c + Vector2(-110, r * 0.62), label, HORIZONTAL_ALIGNMENT_CENTER, 220, 34, Kit.GOLD if golden else Kit.TEXT)
		if marked >= 3 and not golden:
			var s := "x%d" % marked
			ci.draw_string_outline(Kit.font("title"), c + Vector2(r * 0.25, -r * 0.62), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, 10, Color(0, 0, 0, 0.9))
			ci.draw_string(Kit.font("title"), c + Vector2(r * 0.25, -r * 0.62), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, col)
	if gold_pop > 0.0:
		ci.draw_arc(c, r + (1.0 - gold_pop) * 260.0, 0, TAU, 64, Color(Kit.GOLD, gold_pop), 14.0, true)


func _gun_card(ci: Control) -> void:
	var g := battle.gun()
	var col := battle.el_col(g.el)
	var p := Vector2(34, ci.size.y - 236)
	var sz := Vector2(330, 132)
	ci.draw_style_box(Kit.box(Color(0, 0, 0, 0.5), 18, 3, Color(col, 0.8)), Rect2(p, sz))
	var t := Kit.tex("gun_" + g.def.id)
	if t:
		ci.draw_texture_rect(t, Rect2(p + Vector2(84, 4), Vector2(236, 118)), false)
	if g.el >= 0:
		ci.draw_circle(p + Vector2(48, 44), 30, Color(0.093, 0.096, 0.081))
		ci.draw_arc(p + Vector2(48, 44), 29, 0, TAU, 24, col, 4.0, true)
		Glyph.paint(ci, "el", g.el, p + Vector2(48, 44), 17, col)
	if g.form >= 0:
		Glyph.paint(ci, "form", g.form, p + Vector2(48, 100), 16, Kit.TEXT)
	# ammunition
	var k: float = float(g.ammo) / float(g.def.mag)
	var bar := Rect2(p + Vector2(0, sz.y + 8), Vector2(sz.x, 14))
	ci.draw_rect(bar, Color(0, 0, 0, 0.6))
	if g.ammo <= 0:
		var rk: float = clampf(g.reload / (float(g.def.reload) * 1.25), 0.0, 1.0)
		ci.draw_rect(Rect2(bar.position, Vector2(bar.size.x * rk, bar.size.y)), Kit.DIM)
		ci.draw_string(Kit.font("head"), p + Vector2(0, sz.y + 56), T.t("ĐANG NẠP…", "RELOADING…"), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Kit.AMBER)
	else:
		ci.draw_rect(Rect2(bar.position, Vector2(bar.size.x * k, bar.size.y)), col)
	if g.temp > 0.0:
		ci.draw_string(Kit.font("title"), p + Vector2(0, -12), T.t("SÚNG TẠM %ds", "TEMP GUN %ds") % int(ceilf(g.temp)), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Kit.GOLD)
