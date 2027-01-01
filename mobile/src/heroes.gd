extends Control
## Heroes: pick one, raise his level with scrap, break through with Alpha cores, choose the four skills.

const NODE_LV := [10, 30, 50, 70]
const RANK_CAP := [20, 40, 60, 70, 80]
const NODES := [
	[["+12% sát thương lên tinh anh", "+12% damage to elites"], ["+12% sát thương lên địch dưới nửa máu", "+12% damage to enemies below half health"]],
	[["+15% máu", "+15% health"], ["+8% tốc độ chạy", "+8% run speed"]],
	[["Hồi đổi súng nhanh hơn 0,5 giây", "Swap cools down 0.5 s faster"], ["Phản ứng mạnh hơn 20%", "Reactions hit 20% harder"]],
	[["Chiêu cuối nạp nhanh hơn 20%", "Ultimate charges 20% faster"], ["Chiêu cuối kéo dài thêm 2 giây", "Ultimate lasts 2 s longer"]],
]

var shell: Control
var pick := ""
var show: Showcase
var info: VBoxContainer
var strip: HBoxContainer


func _ready() -> void:
	pick = G.s.hero
	show = Showcase.new()
	show.zoom = 1.45
	show.set_anchors_preset(Control.PRESET_TOP_WIDE)
	show.offset_bottom = 640
	add_child(show)
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sc.offset_top = 640
	sc.offset_bottom = 800
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(sc)
	strip = Kit.hbox(12)
	sc.add_child(Kit.margin(strip, 24, 6, 24, 6))
	var panel := Kit.panel(Color(0.124, 0.128, 0.108, 0.94), 26, 3, Color(1, 1, 1, 0.1))
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_top = 806
	panel.offset_left = 24
	panel.offset_right = -24
	panel.offset_bottom = -16
	add_child(panel)
	var psc := ScrollContainer.new()
	psc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(psc)
	info = Kit.vbox(14)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	psc.add_child(Kit.margin(info, 30, 22, 30, 26))
	psc.get_child(0).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fill()


func _fill() -> void:
	for c in strip.get_children():
		c.queue_free()
	for h in D.HEROES:
		var st: Dictionary = G.s.heroes[h.id]
		var b := Button.new()
		b.custom_minimum_size = Vector2(132, 132)
		b.focus_mode = Control.FOCUS_NONE
		var on: bool = h.id == pick
		for s in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(s, Kit.box(Color(0.139, 0.144, 0.121), 66, 6 if on else 3, h.col if st.own else Kit.LINE, false))
		var p := Kit.pic("face_hero_" + h.id, Vector2(112, 112))
		p.position = Vector2(10, 10)
		p.size = Vector2(112, 112)
		p.modulate = Color.WHITE if st.own else Color(0.25, 0.27, 0.32)
		b.add_child(p)
		b.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		if not st.own:
			var lk := Glyph.make("lock", 0, 44, Kit.TEXT, false)
			lk.position = Vector2(44, 44)
			b.add_child(lk)
		if h.id == G.s.hero:
			var tick := ColorRect.new()
			tick.color = Kit.GREEN
			tick.size = Vector2(132, 10)
			tick.position = Vector2(0, 122)
			b.add_child(tick)
		b.pressed.connect(func():
			pick = h.id
			_fill())
		strip.add_child(b)
	var h: Dictionary = D.hero(pick)
	var st: Dictionary = G.s.heroes[pick]
	show.show_hero(pick, G.s.guns[0])
	for c in info.get_children():
		c.queue_free()
	var head := Kit.hbox(16)
	var nm := Kit.vbox(-6)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.add_child(Kit.label(T.d(h).to_upper(), 64, h.col.lightened(0.2), "title"))
	nm.add_child(Kit.label(T.t("CẤP %d / %d", "LEVEL %d / %d") % [st.lv, RANK_CAP[st.rank]] if st.own else T.t("Mở khi qua ải %d", "Opens after stage %d") % h.unlock, 32, Kit.TEXT if st.own else Kit.AMBER, "head"))
	head.add_child(nm)
	var stats := Kit.vbox(0)
	stats.add_child(Kit.label(T.t("MÁU %d", "HEALTH %d") % int(h.hp * D.hero_power(st.lv)), 30, Kit.GREEN, "num", HORIZONTAL_ALIGNMENT_RIGHT))
	stats.add_child(Kit.label(T.t("TỐC ĐỘ %.1f", "SPEED %.1f") % h.spd, 30, Kit.BLUE, "num", HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(stats)
	info.add_child(head)
	var sw := _line(T.t("KHI ĐỔI SÚNG", "ON SWAP"), T.d(h, "swap"), Kit.AMBER)
	info.add_child(sw)
	info.add_child(_line(T.t("CHIÊU CUỐI", "ULTIMATE"), h.ult if T.lang == "vi" else h.ult_en, Kit.GOLD))
	if st.own and int(st.rank) >= 2:
		var br := Kit.hbox(12)
		for k in 2:
			var bb := Kit.button(T.t(D.ULT_BRANCH[pick][k][0], D.ULT_BRANCH[pick][k][1]), "go" if int(st.ult) == k + 1 else "dark", 25, Vector2(0, 92))
			bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			bb.pressed.connect(func():
				st.ult = k + 1
				G.save()
				Sfx.play("equip")
				_fill())
			br.add_child(bb)
		info.add_child(br)
	elif st.own:
		info.add_child(Kit.label(T.t("Chiêu cuối rẽ hai nhánh khi đột phá ở cấp 40.", "The ultimate splits in two at the level 40 breakthrough."), 24, Kit.DIM, "body"))
	# the other outfit
	if st.own and D.SKINS.has(pick) and ResourceLoader.exists("res://art/chars/hero_%s_s1.glb" % pick):
		var sk := Kit.hbox(12)
		var base := Kit.button(T.t("TRANG PHỤC GỐC", "FIRST OUTFIT"), "go" if int(st.get("skin", 0)) == 0 else "dark", 26, Vector2(0, 84))
		base.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		base.pressed.connect(func():
			st["skin"] = 0
			G.save()
			_fill())
		sk.add_child(base)
		var owned: bool = st.get("skin_own", false)
		var sname: String = T.t(D.SKINS[pick][0], D.SKINS[pick][1]).to_upper()
		var alt := Kit.button(sname if owned else "%s  ·  %d" % [sname, D.SKIN_PRICE], ("go" if int(st.get("skin", 0)) == 1 else "dark") if owned else "blue", 26, Vector2(0, 84))
		alt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		alt.name = "skin"
		if not owned:
			alt.icon = Kit.tex("ico_gem")
			alt.expand_icon = true
			alt.add_theme_constant_override("icon_max_width", 40)
			alt.disabled = not G.can_pay("gem", D.SKIN_PRICE)
		alt.pressed.connect(func():
			if not owned:
				G.add("gem", -D.SKIN_PRICE)
				st["skin_own"] = true
				Sfx.play("levelup")
			st["skin"] = 1
			G.save()
			_fill())
		sk.add_child(alt)
		info.add_child(sk)
	# four choices
	var nodes := Kit.hbox(12)
	for i in 4:
		var open: bool = st.own and st.lv >= NODE_LV[i]
		var chosen: int = int(st.nodes[i])
		var nb := Kit.button("", "dark", 24, Vector2(0, 150))
		nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nv := Kit.vbox(2)
		nv.set_anchors_preset(Control.PRESET_FULL_RECT)
		nv.offset_left = 10
		nv.offset_right = -10
		nv.offset_top = 6
		nv.offset_bottom = -14
		nv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		nv.add_child(Kit.label(T.t("CẤP %d", "LV %d") % NODE_LV[i], 24, Kit.AMBER if open else Kit.DIM, "title", HORIZONTAL_ALIGNMENT_CENTER))
		var tx := Kit.label(T.t(NODES[i][maxi(chosen, 0)][0], NODES[i][maxi(chosen, 0)][1]) if open and chosen >= 0 else (T.t("Chạm để chọn", "Tap to choose") if open else T.t("Khóa", "Locked")), 21, Kit.TEXT if open else Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER)
		tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tx.size_flags_vertical = Control.SIZE_EXPAND_FILL
		nv.add_child(tx)
		nb.add_child(nv)
		nb.disabled = not open
		nb.pressed.connect(_choose.bind(i))
		nodes.add_child(nb)
	info.add_child(nodes)
	# actions
	var act := Kit.hbox(14)
	if st.own:
		var cap: int = RANK_CAP[st.rank]
		if st.lv >= cap and st.rank < 4:
			var cost: int = st.rank + 1
			var bt := Kit.button(T.t("ĐỘT PHÁ  ·  %d lõi", "BREAK THROUGH  ·  %d cores") % cost, "blue", 34)
			bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bt.disabled = not G.can_pay("core", cost)
			bt.pressed.connect(func():
				G.add("core", -cost)
				st.rank += 1
				G.save()
				Sfx.play("levelup")
				shell.toast(T.t("ĐỘT PHÁ!", "BREAKTHROUGH!"), Kit.GOLD)
				_fill())
			act.add_child(bt)
		elif st.lv < cap:
			var cost := D.level_cost(st.lv) - int(st.xp)
			var up := Kit.button(T.t("NÂNG CẤP  ·  %s", "LEVEL UP  ·  %s") % Kit.fmt(maxi(cost, 1)), "green", 34)
			up.icon = Kit.tex("ico_scrap")
			up.expand_icon = true
			up.add_theme_constant_override("icon_max_width", 48)
			up.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			up.disabled = not G.can_pay("scrap", cost)
			up.pressed.connect(func():
				G.add("scrap", -cost)
				st.lv += 1
				st.xp = 0
				G.save()
				Sfx.play("levelup")
				Kit.pop(show, 1.04, 0.2)
				_fill())
			act.add_child(up)
		if pick != G.s.hero:
			var use := Kit.button(T.t("CHỌN", "SELECT"), "go", 40, Vector2(260, 104))
			use.pressed.connect(func():
				G.s.hero = pick
				G.save()
				_fill())
			act.add_child(use)
		else:
			act.add_child(Kit.label(T.t("ĐANG RA TRẬN", "IN THE FIELD"), 34, Kit.GREEN, "title", HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var price: int = 60 + h.unlock * 4
		var buy := Kit.button(T.t("MUA SỚM  ·  %d", "GET EARLY  ·  %d") % price, "blue", 34)
		buy.icon = Kit.tex("ico_gem")
		buy.expand_icon = true
		buy.add_theme_constant_override("icon_max_width", 48)
		buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy.disabled = not G.can_pay("gem", price)
		buy.pressed.connect(func():
			G.add("gem", -price)
			st.own = true
			G.save()
			_fill())
		act.add_child(buy)
	info.add_child(act)


func _line(tag: String, text: String, col: Color) -> Control:
	var h := Kit.hbox(14)
	var t := Kit.label(tag, 26, col, "title")
	t.custom_minimum_size = Vector2(200, 0)
	h.add_child(t)
	var l := Kit.label(text, 28, Kit.TEXT, "body")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	return h


## a node is one of two; changing it is free
func _choose(i: int) -> void:
	var st: Dictionary = G.s.heroes[pick]
	var v: VBoxContainer = shell.sheet(T.t("KỸ NĂNG CẤP %d", "SKILL AT LEVEL %d") % NODE_LV[i])
	for k in 2:
		var b := Kit.button(T.t(NODES[i][k][0], NODES[i][k][1]), "go" if int(st.nodes[i]) == k else "dark", 32, Vector2(0, 120))
		b.pressed.connect(func():
			st.nodes[i] = k
			G.save()
			shell.close_popup()
			_fill())
		v.add_child(b)
	v.add_child(Kit.label(T.t("Đổi lại lúc nào cũng được, không mất gì.", "Change it any time, for free."), 26, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))
