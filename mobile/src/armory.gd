extends Control
## Guns: level with scrap, break through with blueprints, fit one element and one form, choose the pair.

const TIER_COST := [5, 15, 40]
const TIER_LV := [10, 25, 45]
const TIER_CAP := [15, 30, 45, 60]
const FORM_VI := ["Đạn nảy sang con kế bên, hai lần", "Hệ lan sang các con đứng quanh", "Xuyên thêm hai con", "Trúng là nổ một vùng nhỏ", "Trúng là tách làm hai"]
## what a form does on the guns that throw no plain bullets, by kind: [Vietnamese, English]
const KIND_FORM := {
	"rocket": [["Nổ xong nảy sang con kế bên, nổ thêm một lần nửa sức", "Hệ lan ra gần gấp đôi vùng nổ", "Nổ nhỏ ở con đầu rồi bay tiếp, nổ lớn ở con sau", "Vùng nổ rộng hơn 30%", "Nổ thêm ba chỗ quanh đó"],
		["Hops on and goes off once more at half strength", "The element reaches almost twice as far as the blast", "A small blast on the first body, the big one further on", "A blast 30% wider", "Three more blasts around it"]],
	"arc": [["Nổ xong nảy sang con kế bên, nổ thêm một lần nửa sức", "Hệ lan ra gần gấp đôi vùng nổ", "Cắm xuống đất và nổ lần hai, nửa sức", "Vùng nổ rộng hơn 30%", "Nổ thêm ba chỗ quanh đó"],
		["Hops on and goes off once more at half strength", "The element reaches almost twice as far as the blast", "Digs in and goes off again at half strength", "A blast 30% wider", "Three more blasts around it"]],
	"laser": [["Tia dội sang hai con kế bên", "Hệ lan sang các con đứng quanh", "Tia xuyên hết tầm, trúng cả hàng", "Cứ một lúc lại nổ nhỏ ở mục tiêu", "Thêm hai tia nhỏ vào hai con khác"],
		["The ray leaps to two more bodies", "The element jumps to bodies around", "The ray runs on to the end of its reach", "Every moment a small burst on the target", "Two thinner rays on two others"]],
	"pulse": [["Dội lại lần hai, nửa sức", "Nón rộng hơn 50%", "Xa hơn 25%", "Nổ thêm ở con gần nhất", "Đẩy cả sau lưng, nửa sức"],
		["An echo follows at half strength", "A cone 50% wider", "Reaches 25% further", "Bursts on the nearest body", "Pushes behind your back too, half as hard"]],
	"stream": [["Nhảy từ con gần nhất sang một con ngoài luồng phun", "Luồng phun rộng hơn 50%", "Xa hơn 25%", "Cứ một lúc lại nổ ở con gần nhất", "Thêm hai tia nhỏ sang hai bên"],
		["Leaps from the nearest body to one outside the jet", "A jet 50% wider", "Reaches 25% further", "Every moment a burst on the nearest body", "Two thinner jets to either side"]],
	"rail": [["Bật khỏi con cuối, xuyên tiếp một hàng, nửa sức", "Hệ lan quanh mỗi con trúng đạn", "Làn đạn rộng gấp đôi", "Nổ nhỏ ở mỗi con trúng đạn", "Thêm hai viên nhẹ hơn lệch hai bên"],
		["Glances off the last body through another row at half strength", "The element spreads around every body it hits", "A lane twice as wide", "A small burst on every body it hits", "Two lighter slugs to either side"]],
	"beam": [["Nhảy thêm hai con", "Hệ lan quanh mỗi mắt xích", "Nhảy xa hơn, gần như không giảm sức", "Nổ nhỏ ở mỗi mắt xích", "Thêm một tia nữa đánh hai con khác"],
		["Leaps to two more bodies", "The element spreads around every link", "Longer leaps that hardly lose strength", "A small burst at every link", "A second arc for two other bodies"]],
	"orb": [["Xong thì bay sang bầy kế tiếp, nửa sức", "Hệ lan ra ngoài vùng hút", "Hút lâu hơn 40%", "Cú nổ cuối mạnh hơn 50%", "Tách thành hai hố nhỏ hơn hai bên"],
		["Moves on to the next pack at half strength", "The element reaches past the pull", "Holds on 40% longer", "Lets go 50% harder", "Two lesser ones, to either side"]],
}
const CUT_VI := ["Nhát chém nhảy sang hai con kế bên", "Hệ lan sang các con đứng quanh", "Vạt chém dài hơn 25%", "Con gần nhất trúng là nổ một vùng nhỏ", "Chém thêm một vạt sau lưng, nửa sát thương"]
const CUT_EN := ["The cut leaps to two more bodies", "The element jumps to bodies around", "A cut 25% longer", "Bursts in a small area on the nearest body", "A second cut behind your back, half damage"]
const FORM_EN := ["Rounds hop to the next body, twice", "The element jumps to bodies around", "Goes through two more", "Bursts in a small area on hit", "Splits in two on hit"]

var shell: Control
var pick := ""
var top: VBoxContainer
var grid: GridContainer
var blades: GridContainer      # the rack of blades, under the guns


func _ready() -> void:
	pick = G.s.guns[0]
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	var v := Kit.vbox(16)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m := Kit.margin(v, 24, 8, 24, 24)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(m)
	top = Kit.vbox(14)
	v.add_child(top)
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(Kit.label(T.t("SÚNG", "GUNS"), 30, Kit.AMBER, "title"))
	v.add_child(grid)
	v.add_child(Kit.label(T.t("CẬN CHIẾN  ·  tướng nào cũng dùng được", "MELEE  ·  for every hero"), 30, Kit.AMBER, "title"))
	blades = grid.duplicate()
	v.add_child(blades)
	_fill()


func _fill() -> void:
	for c in top.get_children():
		c.queue_free()
	for c in grid.get_children() + blades.get_children():
		c.queue_free()
	var g: Dictionary = D.gun(pick)
	var st: Dictionary = G.s.arsenal[pick]
	var view = shell.GunView.of(pick)
	var tier: Color = Kit.TIER[int(st.tier)]
	# the gun itself
	var card := Kit.panel(Color(0.124, 0.128, 0.108, 0.94), 26, 4, tier)
	top.add_child(card)
	var cv := Kit.vbox(4)
	card.add_child(Kit.margin(cv, 28, 16, 28, 20))
	var head := Kit.hbox(12)
	var nm := Kit.vbox(-6)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.add_child(Kit.label(T.d(g).to_upper(), 58, Kit.TEXT, "title"))
	nm.add_child(Kit.label(T.d(g, "role"), 27, Kit.DIM, "body"))
	head.add_child(nm)
	var lv := Kit.vbox(-6)
	lv.add_child(Kit.label(T.t("CẤP %d", "LV %d") % st.lv, 48, tier, "title", HORIZONTAL_ALIGNMENT_RIGHT))
	lv.add_child(Kit.label((Kit.TIER_VI if T.lang == "vi" else Kit.TIER_EN)[st.tier].to_upper(), 26, tier, "head", HORIZONTAL_ALIGNMENT_RIGHT))
	head.add_child(lv)
	cv.add_child(head)
	var pic := Kit.pic("gun_" + pick, Vector2(0, 300))
	pic.modulate = Color.WHITE if st.own else Color(0.341, 0.352, 0.297)
	cv.add_child(pic)
	var power := D.gun_power(st.lv, st.tier)
	var stats := Kit.hbox(10)
	for s in [[T.t("SÁT THƯƠNG", "DAMAGE"), "%d" % int(g.dmg * power * g.pellets)], [T.t("NHỊP BẮN", "RATE"), "%.1f/s" % g.rate], [T.t("BĂNG ĐẠN", "MAGAZINE"), "∞" if g.kind == "melee" else str(g.mag)], [T.t("TẦM", "RANGE"), "%dm" % int(g.range)]]:
		var sv := Kit.vbox(-4)
		sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sv.add_child(Kit.label(s[0], 22, Kit.DIM, "head", HORIZONTAL_ALIGNMENT_CENTER))
		sv.add_child(Kit.label(s[1], 40, Kit.TEXT, "num", HORIZONTAL_ALIGNMENT_CENTER))
		stats.add_child(sv)
	cv.add_child(stats)
	if not st.own:
		top.add_child(Kit.label(T.t("Mở khi qua ải %d", "Opens after stage %d") % g.unlock, 36, Kit.AMBER, "title", HORIZONTAL_ALIGNMENT_CENTER))
		var price: int = 40 + int(g.unlock) * 3
		var buy := Kit.button(T.t("MUA SỚM  ·  %d", "GET EARLY  ·  %d") % price, "blue", 34)
		buy.icon = Kit.tex("ico_gem")
		buy.expand_icon = true
		buy.add_theme_constant_override("icon_max_width", 48)
		buy.disabled = not G.can_pay("gem", price)
		buy.pressed.connect(func():
			G.add("gem", -price)
			st.own = true
			G.save()
			Sfx.play("levelup")
			_fill())
		top.add_child(buy)
	else:
		# element and form
		var slots := Kit.panel(Color(0.124, 0.128, 0.108, 0.94), 22, 3, Color(1, 1, 1, 0.1))
		top.add_child(slots)
		var sv := Kit.vbox(10)
		slots.add_child(Kit.margin(sv, 24, 14, 24, 18))
		var combo: String = view.combo()
		var title := Kit.hbox(10)
		var tl := Kit.label(T.t("HỆ × DẠNG", "ELEMENT × FORM"), 28, Kit.DIM, "title")
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.add_child(tl)
		title.add_child(Kit.label(combo.to_upper() if combo != "" else T.t("CHƯA ĐỦ", "INCOMPLETE"), 38, D.EL_COL[view.el] if view.el >= 0 and combo != "" else Kit.DIM, "title"))
		sv.add_child(title)
		var er := Kit.hbox(12)
		for e in 4:
			var has: bool = e in G.s.elements
			var fixed: bool = g.innate >= 0
			var on: bool = view.el == e
			var b := _slot_button("el", e, on, has and (not fixed or on))
			b.pressed.connect(func():
				if fixed:
					shell.toast(T.t("Vũ khí này có hệ sẵn", "This gun has a built-in element"), Kit.AMBER)
					return
				st.el = e
				G.save()
				Sfx.play("equip")
				_fill())
			er.add_child(b)
		sv.add_child(er)
		var fr := Kit.hbox(12)
		for f in 5:
			var has: bool = f in G.s.forms
			var b := _slot_button("form", f, view.form == f, has)
			b.pressed.connect(func():
				st.form = f
				G.save()
				Sfx.play("equip")
				_fill())
			fr.add_child(b)
		sv.add_child(fr)
		if view.form >= 0:
			sv.add_child(Kit.label("%s: %s" % [shell.form_name(view.form), (KIND_FORM[g.kind][0 if T.lang == "vi" else 1] if KIND_FORM.has(g.kind) else (CUT_VI if T.lang == "vi" else CUT_EN) if g.kind == "melee" else (FORM_VI if T.lang == "vi" else FORM_EN))[view.form]], 26, Kit.TEXT, "body"))
		# upgrades and the pair
		var act := Kit.hbox(12)
		var cap: int = TIER_CAP[st.tier]
		if st.lv < cap:
			var cost := int(D.level_cost(st.lv) * 0.8 * (1.0 - G.room_v("workshop") * 0.01))
			var up := Kit.button(T.t("NÂNG CẤP · %s", "LEVEL UP · %s") % Kit.fmt(cost), "green", 32)
			up.icon = Kit.tex("ico_scrap")
			up.expand_icon = true
			up.add_theme_constant_override("icon_max_width", 46)
			up.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			up.disabled = not G.can_pay("scrap", cost)
			up.pressed.connect(func():
				G.add("scrap", -cost)
				st.lv += 1
				G.save()
				Sfx.play("levelup")
				_fill())
			act.add_child(up)
		elif st.tier < 3:
			var cost: int = TIER_COST[st.tier]
			var bt := Kit.button(T.t("ĐỘT PHÁ · %d bản vẽ", "BREAK THROUGH · %d prints") % cost, "blue", 32)
			bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bt.disabled = not G.can_pay("blueprint", cost)
			bt.pressed.connect(func():
				G.add("blueprint", -cost)
				st.tier += 1
				G.save()
				Sfx.play("levelup")
				shell.toast(T.t("ĐỘT PHÁ!", "BREAKTHROUGH!"), Kit.TIER[st.tier])
				_fill())
			act.add_child(bt)
		top.add_child(act)
		if int(st.tier) >= 3:
			top.add_child(Kit.label(T.t("SÚNG SỐNG · chọn một cơn đói", "LIVING GUN · choose a hunger"), 28, Kit.GOLD, "title", HORIZONTAL_ALIGNMENT_CENTER))
			var lrow := Kit.hbox(12)
			for k in 2:
				var lb := Kit.button("%s: %s" % [T.d(D.LIVING[k]).to_upper(), T.d(D.LIVING[k], "d")], "go" if int(st.branch) == k else "dark", 24, Vector2(0, 110))
				lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				lb.pressed.connect(func():
					st.branch = k
					G.save()
					Sfx.play("equip")
					_fill())
				lrow.add_child(lb)
			top.add_child(lrow)
		var eq := Kit.hbox(12)
		for i in 2:
			var on: bool = G.s.guns[i] == pick
			var b := Kit.button(T.t("ĐANG Ở Ô %d", "IN SLOT %d") % (i + 1) if on else T.t("ĐẶT VÀO Ô %d", "PUT IN SLOT %d") % (i + 1), "dark" if on else "go", 30, Vector2(0, 92))
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.disabled = on
			b.pressed.connect(func():
				if G.s.guns[1 - i] == pick:
					G.s.guns[1 - i] = G.s.guns[i]
				G.s.guns[i] = pick
				G.save()
				Sfx.play("equip")
				_fill())
			eq.add_child(b)
		top.add_child(eq)
		var hint: Array = shell.advice(mini(int(G.s.cleared) / 10, D.REGIONS.size() - 1))
		var hl := Kit.label(hint[0], 26, hint[1], "body", HORIZONTAL_ALIGNMENT_CENTER)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		top.add_child(hl)
	# the rack
	for q in D.GUNS:
		var own: bool = G.s.arsenal[q.id].own
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 150)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		for s in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var c: Control = shell.gun_card(q.id, G.s.guns.find(q.id), true)
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.modulate = Color.WHITE if own else Color(0.42, 0.44, 0.5)
		if q.id == pick:
			c.add_theme_stylebox_override("panel", Kit.box(Color(0.14, 0.13, 0.09, 0.96), 20, 5, Kit.AMBER))
		b.add_child(c)
		b.pressed.connect(func():
			pick = q.id
			_fill())
		(blades if q.kind == "melee" else grid).add_child(b)


func _slot_button(kind: String, i: int, on: bool, open: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 110)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	var col: Color = D.EL_COL[i] if kind == "el" else Kit.TEXT
	for s in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(s, Kit.box(Color(col, 0.22) if on else Color(1, 1, 1, 0.05), 18, 4 if on else 2, col if on else Kit.LINE))
	var v := Kit.vbox(0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := Glyph.make(kind if open else "lock", i, 54, col if open else Kit.DIM, false)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(g)
	v.add_child(Kit.label((shell.el_name(i) if kind == "el" else shell.form_name(i)).to_upper(), 24, col if open else Kit.DIM, "title", HORIZONTAL_ALIGNMENT_CENTER))
	b.add_child(v)
	b.disabled = not open
	return b
