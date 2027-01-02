extends CanvasLayer
## After a stage: stars, what was earned (kept also after a loss), what opened, and where to go next.

var res: Dictionary
var main: Node
var leaving := false


func _ready() -> void:
	layer = 20
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.03, 0.025, 0.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var over_fight: bool = get_parent() is Battle
	dim.create_tween().tween_property(dim, "color:a", 0.12 if over_fight else 0.82, 0.4)
	if over_fight:      # the hero stays in sight between the title and the spoils
		for e in [[0.0, 0.22, true], [0.46, 1.0, false]]:
			var g := TextureRect.new()
			var gt := GradientTexture2D.new()
			var gr := Gradient.new()
			gr.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
			gr.colors = PackedColorArray([Color(0.03, 0.03, 0.025, 0.88), Color(0.03, 0.03, 0.025, 0.7), Color(0.03, 0.03, 0.025, 0.0)] if e[2] else [Color(0.03, 0.03, 0.025, 0.0), Color(0.03, 0.03, 0.025, 0.84), Color(0.03, 0.03, 0.025, 0.94)])
			gt.gradient = gr
			gt.width = 8
			gt.height = 256
			gt.fill_to = Vector2(0, 1)
			g.texture = gt
			g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			g.anchor_right = 1.0
			g.anchor_top = e[0]
			g.anchor_bottom = e[1]
			g.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(g)
			g.modulate.a = 0.0
			g.create_tween().tween_property(g, "modulate:a", 1.0, 0.4)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	if over_fight:
		c.anchor_top = 0.5
		c.offset_bottom = -40.0
	add_child(c)
	var head := Kit.vbox(4)
	head.set_anchors_preset(Control.PRESET_TOP_WIDE)
	head.offset_top = 70.0
	var v := Kit.vbox(22)
	v.custom_minimum_size = Vector2(960, 0)
	c.add_child(v)
	var win: bool = res.win
	var mode: String = res.get("mode", "")
	var ttl: String = T.t("CHIẾN THẮNG", "VICTORY") if win else T.t("THẤT BẠI", "DEFEATED")
	if mode == "endless":
		ttl = T.t("TRỤ ĐƯỢC %d:%02d", "HELD FOR %d:%02d") % [int(res.time) / 60, int(res.time) % 60]
	var title := Kit.outline(Kit.label(ttl, 120 if mode == "endless" else 150, Kit.GOLD if win or mode == "endless" else Kit.RED, "title", HORIZONTAL_ALIGNMENT_CENTER), 16)
	if over_fight:
		add_child(head)
		head.add_child(title)
	else:
		v.add_child(title)
	Kit.rise(title, 0.1, -120.0, 0.45)
	var st := D.stage(res.stage)
	(head if over_fight else v).add_child(Kit.label(T.t("ẢI %d-%d · %s", "STAGE %d-%d · %s") % [st.region + 1, st.index + 1, T.d(st).to_upper()], 40, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER))
	var tag: String = {"": "", "elite": T.t("ẢI TINH ANH", "ELITE STAGE"), "night": T.t("ÁC MỘNG", "NIGHTMARE"), "daily": T.t("THỬ THÁCH NGÀY", "DAILY CHALLENGE"),
		"weekly": T.t("TRÙM TUẦN", "WEEKLY BOSS"), "endless": T.t("VÔ TẬN", "ENDLESS") + (T.t(" · KỶ LỤC MỚI!", " · NEW BEST!") if res.get("best", false) else "")}[mode]
	if res.get("wild", false):
		tag = T.t("LỐI DỮ · GẤP ĐÔI BẢN VẼ", "WILD WAY · DOUBLE BLUEPRINTS")
	if tag != "":
		(head if over_fight else v).add_child(Kit.label(tag, 38, Kit.AMBER, "title", HORIZONTAL_ALIGNMENT_CENTER))
	# three stars, each with its reason
	var stars := Kit.hbox(20)
	stars.alignment = BoxContainer.ALIGNMENT_CENTER
	var why := [[win, T.t("Thắng ải", "Stage won")], [win and res.side, T.t("Còn nửa máu", "Half health kept")], [win and res.reacts >= 10, T.t("%d/10 phản ứng", "%d/10 reactions") % mini(res.reacts, 10)]]
	for i in 3:
		var sv := Kit.vbox(0)
		sv.custom_minimum_size = Vector2(250, 0)
		var g := Glyph.make("star", 0, 190 if over_fight else 150, Kit.GOLD if why[i][0] else Color(1, 1, 1, 0.14), false)
		g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sv.add_child(g)
		sv.add_child(Kit.label(why[i][1], 34, Kit.TEXT if why[i][0] else Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))
		stars.add_child(sv)
		if why[i][0]:
			g.modulate.a = 0.0
			var t := g.create_tween()
			t.tween_interval(0.5 + i * 0.28)
			t.tween_callback(func():
				g.modulate.a = 1.0
				Kit.pop(g, 2.2, 0.28)
				Sfx.play("star", 0.0, 1.0 + i * 0.12))
	if mode == "":
		v.add_child(stars)
	# earnings
	var panel := Kit.panel(Color(0.124, 0.128, 0.108, 0.95), 26, 3, Color(1, 1, 1, 0.12))
	var pv := Kit.vbox(14)
	panel.add_child(Kit.margin(pv, 30, 20, 30, 24))
	var row := Kit.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for e in [["ico_scrap", res.scrap], ["ico_xp", res.xp], ["ico_blueprint", res.blueprint], ["ico_core", res.core]]:
		if int(e[1]) > 0:
			var chip := Kit.chip(e[0], "0", Kit.TEXT)
			row.add_child(chip)
			var lab: Label = chip.find_child("v", true, false)
			var tw := chip.create_tween()
			tw.tween_interval(0.6)
			tw.tween_method(func(x: float): lab.text = "+" + str(int(x)), 0.0, float(e[1]), 0.7)
	pv.add_child(row)
	if not win and mode != "endless":
		pv.add_child(Kit.label(T.t("Thua vẫn giữ bản vẽ, lõi và một nửa phế liệu.", "A loss still keeps blueprints, cores and half the scrap."), 30, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))
	pv.add_child(Kit.label(T.t("Hạ %d   ·   %d phản ứng   ·   đổi súng %d lần (%d lần đúng lúc)   ·   %d giây", "%d kills   ·   %d reactions   ·   %d swaps (%d well timed)   ·   %d s") % [res.kills, res.reacts, res.swaps, res.good_swaps, int(res.time)], 29, Kit.TEXT, "body", HORIZONTAL_ALIGNMENT_CENTER))
	var extra: Array = []
	for id: String in res.get("cards", []):
		extra.append(T.d(D.card(id)))
	if not extra.is_empty():
		var cl := Kit.label(T.t("Thẻ: ", "Cards: ") + ", ".join(extra), 26, Kit.GOLD, "body", HORIZONTAL_ALIGNMENT_CENTER)
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pv.add_child(cl)
	for id: String in res.get("rules", []):
		pv.add_child(Kit.label(T.t("Luật: ", "Rule: ") + T.d(D.rule(id)), 26, Kit.RED.lightened(0.2), "body", HORIZONTAL_ALIGNMENT_CENTER))
	if res.has("level_up"):
		pv.add_child(Kit.label(T.t("TƯỚNG LÊN CẤP %d!", "HERO REACHED LEVEL %d!") % res.level_up, 40, Kit.GREEN, "title", HORIZONTAL_ALIGNMENT_CENTER))
	for u in res.get("unlocked", []):
		var ur := Kit.hbox(14)
		ur.alignment = BoxContainer.ALIGNMENT_CENTER
		var text := ""
		match u[0]:
			"hero":
				ur.add_child(Kit.pic("face_hero_" + u[1], Vector2(90, 90)))
				text = T.t("TƯỚNG MỚI: %s", "NEW HERO: %s") % T.d(D.hero(u[1])).to_upper()
			"gun":
				ur.add_child(Kit.pic("gun_" + u[1], Vector2(180, 90)))
				text = T.t("VŨ KHÍ MỚI: %s", "NEW WEAPON: %s") % T.d(D.gun(u[1])).to_upper()
			"el":
				ur.add_child(Glyph.make("el", u[1], 70))
				text = T.t("HỆ MỚI", "NEW ELEMENT")
			"form":
				ur.add_child(Glyph.make("form", u[1], 70, Kit.TEXT))
				text = T.t("DẠNG MỚI", "NEW FORM")
		ur.add_child(Kit.label(text, 36, Kit.GOLD, "title"))
		pv.add_child(ur)
	# one advert doubles the scrap of the stage (at once for players who removed adverts)
	if int(res.scrap) > 0 and Market.can_double():
		var dbl := Kit.button((T.t("NHẬN THÊM +%d PHẾ LIỆU", "TAKE +%d MORE SCRAP") if Market.no_ads() else T.t("XEM QUẢNG CÁO: +%d PHẾ LIỆU", "WATCH AN AD: +%d SCRAP")) % int(res.scrap), "dark", 34, Vector2(0, 96))
		dbl.name = "double"
		dbl.pressed.connect(func():
			dbl.disabled = true
			var ok: bool = await Market.offer_double(int(res.scrap))
			if ok:
				dbl.text = T.t("ĐÃ NHẬN +%d PHẾ LIỆU", "+%d SCRAP RECEIVED") % int(res.scrap)
				Sfx.play("star", 0.0, 1.2)
			else:
				dbl.disabled = not Market.can_double())
		pv.add_child(dbl)
	v.add_child(panel)
	Kit.rise(panel, 0.5, 80.0)
	# where next
	var next: int = res.stage + 1
	var has_next: bool = win and next <= 10 and mode == ""
	var btns := Kit.hbox(14)
	var camp := Kit.button(T.t("VỀ TRẠI", "CAMP"), "dark", 40, Vector2(0, 124))
	camp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	camp.pressed.connect(func(): _leave(func(): main.go("shell", "home")))
	btns.add_child(camp)
	var again := Kit.button(T.t("CHƠI LẠI", "AGAIN"), "dark" if has_next else "go", 40, Vector2(0, 124))
	again.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	again.pressed.connect(func(): _leave(func(): main.battle(res.stage, res.get("opt", {}))))
	btns.add_child(again)
	if has_next:
		var go := Kit.button(T.t("ẢI TIẾP", "NEXT"), "go", 48, Vector2(0, 124))
		go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		go.size_flags_stretch_ratio = 1.4
		go.pressed.connect(func(): _leave(func(): main.battle(next)))
		btns.add_child(go)
	v.add_child(btns)
	Kit.rise(btns, 0.9, 60.0)


## Every way out passes the store first: it counts the round and may show an advert between stages.
func _leave(then: Callable) -> void:
	if leaving:
		return
	leaving = true
	await Market.after_result()
	then.call()
