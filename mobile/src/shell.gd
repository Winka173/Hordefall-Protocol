extends Control
## The base: money on top, five tabs below, a page in between. The home page shows the hero and the next stage.

const TABS := [["home", "TRẠI", "CAMP"], ["heroes", "TƯỚNG", "HEROES"], ["armory", "SÚNG", "GUNS"], ["stages", "ẢI", "STAGES"], ["shop", "CỬA HÀNG", "SHOP"]]

var page := "home"
var body: Control
var page_node: Control
var nav: HBoxContainer
var chips := {}
var popup: Control
var main: Node


func setup(arg) -> void:
	page = str(arg)


func _ready() -> void:
	# inside the tree a bare anchor preset keeps the old (empty) rectangle, so set the offsets too
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = Kit.tex("bg_menu.jpg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)
	var shade := TextureRect.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.04, 0.04, 0.034, 0.72))
	g.set_color(1, Color(0.04, 0.04, 0.034, 0.96))
	g.add_point(0.45, Color(0.04, 0.04, 0.034, 0.35))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	shade.texture = gt
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	body = Control.new()
	body.set_anchors_preset(Control.PRESET_FULL_RECT)
	body.offset_top = 156
	body.offset_bottom = -176
	add_child(body)
	_top()
	_nav()
	G.changed.connect(refresh_money)
	show_page(page)
	Sfx.tune("menu")


func _top() -> void:
	var bar := Kit.hbox(10)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 20
	bar.offset_right = -20
	bar.offset_top = 52
	bar.offset_bottom = 132
	add_child(bar)
	for c in [["scrap", "ico_scrap"], ["blueprint", "ico_blueprint"], ["core", "ico_core"], ["gem", "ico_gem"]]:
		var chip := Kit.chip(c[1], "0")
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.add_child(chip)
		chips[c[0]] = chip.find_child("v", true, false)
	var gear := Button.new()
	gear.custom_minimum_size = Vector2(84, 76)
	gear.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed"]:
		gear.add_theme_stylebox_override(st, Kit.box(Color(0, 0, 0, 0.55), 22, 2, Color(1, 1, 1, 0.14), false))
	var gg := Glyph.make("gear", 0, 40, Kit.TEXT, false)
	gg.position = Vector2(22, 18)
	gear.add_child(gg)
	gear.pressed.connect(settings)
	bar.add_child(gear)
	refresh_money()


func refresh_money() -> void:
	for k in chips:
		chips[k].text = Kit.fmt(int(G.s[k]))


func _nav() -> void:
	var back := Panel.new()
	back.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	back.offset_top = -176
	var sb := Kit.box(Color(0.1, 0.1, 0.085, 0.98), 0)
	sb.tape = 12.0
	back.add_theme_stylebox_override("panel", sb)
	add_child(back)
	nav = Kit.hbox(0)
	nav.set_anchors_preset(Control.PRESET_FULL_RECT)
	nav.offset_bottom = -24
	back.add_child(nav)
	for t in TABS:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.name = t[0]
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var v := Kit.vbox(2)
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon: String = {"home": "face_hero_" + str(G.s.hero), "heroes": "ico_xp", "armory": "gun_rifle", "stages": "ico_star", "shop": "ico_chest"}[t[0]]
		var p := Kit.pic(icon, Vector2(96, 78))
		p.name = "pic"
		v.add_child(p)
		var l := Kit.label(T.t(t[1], t[2]), 28, Kit.DIM, "title", HORIZONTAL_ALIGNMENT_CENTER)
		l.name = "txt"
		v.add_child(l)
		b.add_child(v)
		var mark := ColorRect.new()
		mark.name = "mark"
		mark.color = Kit.AMBER
		mark.set_anchors_preset(Control.PRESET_TOP_WIDE)
		mark.offset_left = 40
		mark.offset_right = -40
		mark.offset_bottom = 6
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(mark)
		b.pressed.connect(func():
			Sfx.play("ui_tap", -4.0)
			show_page(t[0]))
		nav.add_child(b)


func show_page(p: String) -> void:
	page = p
	if page_node:
		page_node.queue_free()
		page_node = null
	for b: Button in nav.get_children():
		var on := b.name == p
		b.get_node("mark").visible = on
		(b.find_child("txt", true, false) as Label).add_theme_color_override("font_color", Kit.AMBER if on else Kit.DIM)
		(b.find_child("pic", true, false) as Control).modulate = Color.WHITE if on else Color(0.62, 0.64, 0.7)
	var path := "res://src/%s.gd" % ("home" if p == "home" else p)
	if p == "home":
		page_node = _home()
	elif ResourceLoader.exists(path):
		page_node = load(path).new()
		if "shell" in page_node:
			page_node.shell = self
	else:
		page_node = _soon()
	page_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	body.add_child(page_node)
	Kit.fade_in(page_node, 0.18)


func _soon() -> Control:
	var c := CenterContainer.new()
	var v := Kit.vbox(12)
	v.add_child(Kit.pic("ico_chest", Vector2(220, 220)))
	v.add_child(Kit.label(T.t("CỬA HÀNG ĐANG DỰNG", "SHOP UNDER CONSTRUCTION"), 52, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(Kit.label(T.t("Mọi gói sẽ ghi rõ bên trong, không có rương ngẫu nhiên.", "Every pack will list its contents. No random boxes."), 28, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))
	c.add_child(v)
	return c


# ------------------------------------------------------------------ home
func _home() -> Control:
	var root := Control.new()
	var hero: Dictionary = D.hero(G.s.hero)
	var hs: Dictionary = G.hero_state()
	var show := Showcase.new()
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	show.offset_top = 60
	show.offset_bottom = -420
	root.add_child(show)
	show.show_hero(hero.id, G.blade(0) if hero.has("sword") else G.s.guns[0])
	show.spin = 0.12
	# logo
	var logo := Kit.pic("logo", Vector2(500, 172))
	logo.position = Vector2(22, 6)
	logo.size = Vector2(500, 172)
	root.add_child(logo)
	# hero plate on the right
	var plate := Kit.vbox(4)
	plate.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	plate.position = Vector2(-330, 30)
	plate.custom_minimum_size = Vector2(300, 0)
	plate.add_child(Kit.outline(Kit.label(T.d(hero).to_upper(), 54, hero.col.lightened(0.25), "title", HORIZONTAL_ALIGNMENT_RIGHT), 10))
	plate.add_child(Kit.outline(Kit.label(T.t("CẤP %d", "LEVEL %d") % hs.lv, 34, Kit.TEXT, "head", HORIZONTAL_ALIGNMENT_RIGHT), 8))
	root.add_child(plate)
	var waiting := Quests.pending()
	var qb := Kit.button(T.t("NHIỆM VỤ", "QUESTS") + (" (%d)" % waiting if waiting > 0 else ""), "go" if waiting > 0 else "dark", 32, Vector2(270, 88))
	qb.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	qb.position = Vector2(-300, 170)
	qb.name = "quests"
	qb.pressed.connect(func(): Quests.open(self))
	root.add_child(qb)
	var more := [["camp", T.t("TRẠI (%d)", "SHELTER (%d)") % G.rooms_built(), camp_sheet], ["notes", T.t("SỔ TAY", "NOTEBOOK"), notebook],
		["range", T.t("BÃI THỬ", "RANGE"), func(): main.battle(1, {"mode": "range"})]]
	for i in more.size():
		var mb := Kit.button(more[i][1], "dark", 28, Vector2(220, 74))
		mb.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		mb.position = Vector2(-250, 270 + i * 86)
		mb.name = more[i][0]
		mb.pressed.connect(more[i][2])
		root.add_child(mb)
	# the pair of guns
	var pair := Kit.hbox(14)
	pair.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	pair.offset_left = 30
	pair.offset_right = -30
	pair.offset_top = -574
	pair.offset_bottom = -436
	root.add_child(pair)
	for i in 2:
		pair.add_child(gun_card(G.s.guns[i], i))
	# next stage
	var n: int = mini(int(G.s.cleared) + 1, D.BUILT_STAGES)
	var st := D.stage(n)
	var reg: Dictionary = D.REGIONS[st.region]
	var card := Kit.panel(Color(0.124, 0.128, 0.108, 0.92), 26, 3, Color(1, 1, 1, 0.12))
	card.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	card.offset_left = 30
	card.offset_right = -30
	card.offset_top = -416
	card.offset_bottom = -22
	root.add_child(card)
	var v := Kit.vbox(12)
	card.add_child(Kit.margin(v, 32, 22, 32, 26))
	var r1 := Kit.hbox(16)
	var names := Kit.vbox(-4)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(Kit.label(T.t("VÙNG %d · %s", "REGION %d · %s") % [st.region + 1, (reg.vi if T.lang == "vi" else reg.name).to_upper()], 30, Kit.DIM, "head"))
	names.add_child(Kit.label(T.t("ẢI %d-%d  %s", "STAGE %d-%d  %s") % [st.region + 1, st.index + 1, T.d(st).to_upper()], 50, Kit.TEXT, "title"))
	r1.add_child(names)
	if reg.el >= 0:
		var foe := Kit.vbox(0)
		foe.add_child(Kit.label(T.t("HỆ ĐỊCH", "ENEMY"), 24, Kit.DIM, "head", HORIZONTAL_ALIGNMENT_CENTER))
		var gl := Glyph.make("el", reg.el, 70)
		gl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		foe.add_child(gl)
		r1.add_child(foe)
	v.add_child(r1)
	var hint := advice(st.region)
	var hl := Kit.label(hint[0], 28, hint[1], "body")
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hl.custom_minimum_size = Vector2(0, 76)
	v.add_child(hl)
	var go := Kit.button(T.t("VÀO TRẬN", "FIGHT"), "go", 64, Vector2(0, 148))
	go.pressed.connect(func(): main.battle(n))
	v.add_child(go)
	Kit.rise(card, 0.05, 80.0)
	Kit.rise(pair, 0.12, 60.0)
	return root


## what to bring against a region, and a warning for a pair that cannot react
func advice(region: int) -> Array:
	var a: GunView = GunView.of(G.s.guns[0])
	var b: GunView = GunView.of(G.s.guns[1])
	var foe: int = D.REGIONS[region].el
	if a.el < 0 or b.el < 0:
		return [T.t("Một súng chưa gắn hệ: không có phản ứng. Vào tab SÚNG để gắn.", "One gun has no element: no reactions. Fit one in GUNS."), Kit.AMBER]
	if a.el == b.el:
		return [T.t("Hai súng cùng hệ: không có phản ứng. Nên đổi một hệ.", "Both guns share an element: no reactions. Change one."), Kit.RED]
	if foe >= 0 and (a.el == foe or b.el == foe):
		return [T.t("Địch vùng này gần như không sợ hệ %s. Nên mang hệ khác.", "Enemies here barely fear %s. Bring another element.") % el_name(foe), Kit.AMBER]
	return [T.t("Cặp súng tốt: %s + %s = %s", "Good pair: %s + %s = %s") % [el_name(a.el), el_name(b.el), T.d(D.REACT[D.react_key(a.el, b.el)])], Kit.GREEN]


static func el_name(e: int) -> String:
	return [T.t("Lửa", "Fire"), T.t("Điện", "Shock"), T.t("Băng", "Ice"), T.t("Axit", "Acid")][e] if e >= 0 else T.t("Không", "None")


static func form_name(f: int) -> String:
	return [T.t("Nảy", "Bounce"), T.t("Lan", "Spread"), T.t("Xuyên", "Pierce"), T.t("Nổ", "Burst"), T.t("Tách", "Split")][f] if f >= 0 else T.t("Thường", "Plain")


class GunView:
	var def: Dictionary
	var st: Dictionary
	var el := -1
	var form := -1

	static func of(id: String) -> GunView:
		var g := GunView.new()
		g.def = D.gun(id)
		g.st = G.gun_state(id)
		g.el = g.def.innate if g.def.innate >= 0 else int(g.st.el)
		g.form = int(g.st.form)
		return g

	func combo() -> String:
		if el < 0 or form < 0:
			return ""
		return (D.COMBO if T.lang == "vi" else D.COMBO_EN)[el][form]


## gun tile used on the home page and in the armoury
func gun_card(id: String, slot := -1, small := false, loadout := true) -> Control:
	# the swordsman's second slot is a blade: it shows the blade, with the element and level of the gun picked for it
	var bl := {}
	if loadout and slot >= 0 and D.hero(G.s.hero).has("sword"):
		bl = D.gun(G.blade(slot))
	var g := GunView.of(id)
	var tier: Color = Kit.TIER[int(g.st.tier)]
	var p := Kit.panel(Color(0.139, 0.144, 0.121, 0.92), 20, 3, tier.darkened(0.15))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := Kit.hbox(10)
	p.add_child(Kit.margin(h, 14, 8, 14, 8))
	var pic := Kit.pic("gun_" + String(bl.get("id", id)), Vector2(200, 100) if not small else Vector2(150, 76))
	h.add_child(pic)
	var v := Kit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	if slot >= 0:
		if bl.is_empty():
			v.add_child(Kit.label(T.t("SÚNG %d", "GUN %d") % (slot + 1), 22, Kit.DIM, "head"))
		else:
			v.add_child(Kit.label(T.t("LƯỠI %d · hệ, cấp của %s", "BLADE %d · element, level of %s") % [slot + 1, T.d(g.def)], 22, Kit.DIM, "head"))
	var nm := Kit.label(T.d(g.def if bl.is_empty() else bl).to_upper(), 32 if not small else 26, Kit.TEXT, "title")
	nm.clip_text = true
	v.add_child(nm)
	var row := Kit.hbox(8)
	row.add_child(Kit.label(T.t("C.%d", "L.%d") % g.st.lv, 28, tier, "num"))
	if g.el >= 0:
		row.add_child(Glyph.make("el", g.el, 40))
	if g.form >= 0:
		row.add_child(Glyph.make("form", g.form, 40, Kit.TEXT))
	v.add_child(row)
	h.add_child(v)
	return p


# ------------------------------------------------------------------ pop-ups
func sheet(title: String) -> VBoxContainer:
	close_popup()
	popup = ColorRect.new()
	(popup as ColorRect).color = Color(0.03, 0.03, 0.025, 0.8)
	popup.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(popup)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup.add_child(c)
	var p := Kit.panel(Kit.PANEL, 28, 3)
	p.custom_minimum_size = Vector2(900, 0)
	c.add_child(p)
	var v := Kit.vbox(20)
	p.add_child(Kit.margin(v, 40, 30, 40, 40))
	var head := Kit.hbox(10)
	var tl := Kit.label(title, 56, Kit.TEXT, "title")
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tl)
	var x := Kit.button("X", "dark", 40, Vector2(96, 88))
	x.pressed.connect(close_popup)
	head.add_child(x)
	v.add_child(head)
	v.add_child(Kit.tape(14.0))
	Kit.pop(p, 0.9, 0.2)
	return v


func close_popup() -> void:
	if popup:
		popup.queue_free()
		popup = null


func toast(text: String, col := Kit.TEXT) -> void:
	var l := Kit.outline(Kit.label(text, 40, col, "title", HORIZONTAL_ALIGNMENT_CENTER), 10)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(l)
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_left = 60
	l.offset_right = -60
	l.position.y = 230
	var t := l.create_tween()
	t.tween_property(l, "position:y", 180.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.1)
	t.tween_property(l, "modulate:a", 0.0, 0.3)
	t.tween_callback(l.queue_free)


func settings() -> void:
	var v := sheet(T.t("CÀI ĐẶT", "SETTINGS"))
	var lang := Kit.hbox(16)
	var ll := Kit.label(T.t("Ngôn ngữ", "Language"), 36, Kit.TEXT, "body")
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang.add_child(ll)
	for o in [["vi", "TIẾNG VIỆT"], ["en", "ENGLISH"]]:
		var b := Kit.button(o[1], "go" if T.lang == o[0] else "dark", 30, Vector2(230, 88))
		b.pressed.connect(func():
			G.s.lang = o[0]
			T.lang = o[0]
			G.save()
			main.go("shell", page))
		lang.add_child(b)
	v.add_child(lang)
	for o in [["sound", T.t("Âm thanh", "Sound")], ["music", T.t("Nhạc", "Music")], ["blood", T.t("Hiện máu", "Show blood")]]:
		var row := Kit.hbox(16)
		var l := Kit.label(o[1], 36, Kit.TEXT, "body")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var on: bool = (float(G.s[o[0]]) > 0.0) if o[0] != "blood" else bool(G.s.blood)
		var b := Kit.button(T.t("BẬT", "ON") if on else T.t("TẮT", "OFF"), "green" if on else "dark", 30, Vector2(230, 88))
		b.pressed.connect(func():
			if o[0] == "blood":
				G.s.blood = not G.s.blood
			else:
				G.s[o[0]] = 0.0 if float(G.s[o[0]]) > 0.0 else 1.0
			Sfx.volume = G.s.sound
			Sfx.music.volume_db = -9.0 if float(G.s.music) > 0.0 else -80.0
			G.save()
			settings())
		row.add_child(b)
		v.add_child(row)
	if ResourceLoader.exists("res://src/account.gd"):
		var acc: Control = load("res://src/account.gd").new()
		acc.custom_minimum_size = Vector2(0, 300)
		v.add_child(acc)
	v.add_child(Kit.label("Hordefall Protocol %s" % ProjectSettings.get_setting("application/config/version"), 24, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))


## The shelter: rooms built and raised with scrap. Each opens once enough stages are cleared, and has three levels.
func camp_sheet() -> void:
	var v: VBoxContainer = sheet(T.t("TRẠI TRÚ ẨN", "THE SHELTER"))
	var info := Kit.label(T.t("Xây và nâng phòng bằng phế liệu. Phòng mới mở dần theo số ải đã qua. Bạn có %d phế liệu.", "Build and raise rooms with scrap. More rooms open as stages are cleared. You have %d scrap.") % int(G.s.scrap), 26, Kit.DIM, "body")
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(info)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 1180)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var list := Kit.vbox(10)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(list)
	for r: Dictionary in D.ROOMS:
		var lv := G.room_lv(r.id)
		var open: bool = int(G.s.cleared) >= int(r.open)
		var built := lv > 0
		var p := Kit.panel(Color(0.186, 0.192, 0.162, 0.95) if built else Color(0.109, 0.112, 0.095, 0.95), 20, 3, Kit.GREEN if built else Kit.LINE)
		var h := Kit.hbox(16)
		p.add_child(Kit.margin(h, 20, 12, 20, 14))
		var pic := Kit.pic(r.ico, Vector2(76, 76))
		pic.modulate = Color.WHITE if built else Color(0.45, 0.47, 0.5)
		h.add_child(pic)
		var tv := Kit.vbox(0)
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_child(Kit.label("%s  %s" % [T.d(r), T.t("CẤP %d/%d", "LV %d/%d") % [lv, D.ROOM_MAX]], 32, Kit.TEXT if open else Kit.DIM, "title"))
		var now := T.d(r, "d") % (int(r.v) * maxi(lv, 1))
		var line := Kit.label(now if lv == 0 or lv >= D.ROOM_MAX else "%s  →  %d" % [now, int(r.v) * (lv + 1)], 24, Kit.TEXT if open else Kit.DIM, "body")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(line)
		h.add_child(tv)
		if not open:
			h.add_child(Kit.label(T.t("Mở sau\nải %d", "After\nstage %d") % int(r.open), 24, Kit.AMBER, "title", HORIZONTAL_ALIGNMENT_RIGHT))
		elif lv >= D.ROOM_MAX:
			h.add_child(Kit.label(T.t("TỐI ĐA", "MAX"), 28, Kit.GREEN, "title", HORIZONTAL_ALIGNMENT_RIGHT))
		else:
			var cost := D.room_cost(r, lv)
			var b := Kit.button("%s\n%d" % [T.t("XÂY", "BUILD") if lv == 0 else T.t("NÂNG", "RAISE"), cost], "go" if G.can_pay("scrap", cost) else "dark", 26, Vector2(170, 96))
			b.disabled = not G.can_pay("scrap", cost)
			b.pressed.connect(func():
				G.add("scrap", -cost)
				G.s.camp[r.id] = lv + 1
				G.save()
				Sfx.play("levelup", -4.0)
				camp_sheet())
			h.add_child(b)
		list.add_child(p)


## The notebook: every kind met so far, with a line on how to deal with it.
func notebook() -> void:
	var v: VBoxContainer = sheet(T.t("SỔ TAY", "NOTEBOOK"))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 1180)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var list := Kit.vbox(10)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(list)
	var met := 0
	for kind: String in D.NOTES:
		var d: Dictionary = D.ZEDS[kind]
		var n: int = int(G.s.seen.get(kind, 0))
		var known := n > 0
		if known:
			met += 1
		var h := Kit.hbox(16)
		var face := "face_" + str(d.model)
		var pic := Kit.pic(face if ResourceLoader.exists("res://art/ui/%s.png" % face) else "ico_core", Vector2(108, 108))
		pic.modulate = Color.WHITE if known else Color(0.093, 0.096, 0.081)
		h.add_child(pic)
		var tv := Kit.vbox(0)
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_child(Kit.label((T.d(d).to_upper() + T.t("  ·  đã hạ %d", "  ·  %d killed") % n) if known else "? ? ?", 32, (Kit.RED.lightened(0.2) if d.get("big", false) else Kit.AMBER) if known else Kit.DIM, "title"))
		var note := Kit.label(T.t(D.NOTES[kind][0], D.NOTES[kind][1]) if known else T.t("Chưa gặp.", "Not met yet."), 25, Kit.TEXT if known else Kit.DIM, "body")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(note)
		h.add_child(tv)
		list.add_child(h)
	v.add_child(Kit.label(T.t("Đã gặp %d / %d loại", "%d of %d kinds met") % [met, D.NOTES.size()], 28, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))
