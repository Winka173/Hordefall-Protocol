extends Control
## Stages: eight regions of ten. Three stars each: win, keep half your health, set off ten reactions.

const WHAT := {
	"kill": ["Hạ đủ số zombie, rồi trụ 20 giây chờ trực thăng.", "Kill the quota, then hold 20 seconds for the helicopter."],
	"escort": ["Xe chỉ chạy khi bạn đứng gần. Đưa xe tới cuối đường.", "The truck moves only while you stay close. Take it to the end."],
	"generator": ["Đứng trong từng vòng tới khi máy phát chạy.", "Stand in each ring until the generator runs."],
	"hold": ["Thủ trong vòng qua các đợt tấn công.", "Hold the ring through the waves."],
	"elite": ["Một con tinh anh lớn. Đổi sang súng đúng hệ điểm yếu để ngắt đòn.", "A big elite. Swap to its weak element to break its moves."],
	"rescue": ["Tìm người sống sót, đứng cạnh vài giây, rồi đưa về trại.", "Find the survivor, stand by them, then bring them back."],
	"flee": ["Bức tường zombie đuổi sau lưng. Bắn mở đường mà chạy.", "A wall of infected chases you. Shoot your way forward."],
	"bomb": ["Gài bom vào ổ, rồi về điểm đón trong 30 giây.", "Plant the bomb in the hive, then get back in 30 seconds."],
	"swarm": ["Bầy tràn. Gom chúng lại rồi kích phản ứng.", "A swarm. Bunch them up, then set off reactions."],
	"alpha": ["Alpha của vùng. Mọi đòn đều báo trước và né được bằng đi bộ.", "The region's Alpha. Every move is shown first and can be walked out of."],
}

var shell: Control
var region := 0
var box: VBoxContainer


func _ready() -> void:
	region = clampi(int(G.s.cleared) / 10, 0, 0)
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	box = Kit.vbox(16)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m := Kit.margin(box, 24, 8, 24, 24)
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(m)
	_fill()


func _fill() -> void:
	for c in box.get_children():
		c.queue_free()
	var tabs := Kit.hbox(8)
	for r in D.REGIONS.size():
		var reg: Dictionary = D.REGIONS[r]
		var built := r == 0
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 104)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		var on := r == region
		var col: Color = D.EL_COL[reg.el] if reg.el >= 0 else Kit.RED
		for s in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(s, Kit.box(Color(col, 0.25) if on else Color(0, 0, 0, 0.5), 16, 4 if on else 2, col if on else Kit.LINE))
		var v := Kit.vbox(-4)
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(Kit.label(str(r + 1), 40, Kit.TEXT if built else Kit.DIM, "title", HORIZONTAL_ALIGNMENT_CENTER))
		var gl := Glyph.make("el" if built else "lock", reg.el, 34, col if built else Kit.DIM, false)
		gl.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(gl)
		b.add_child(v)
		b.pressed.connect(func():
			if built:
				region = r
				_fill()
			else:
				shell.toast(T.t("Vùng %d đang dựng", "Region %d is being built") % (r + 1), Kit.AMBER))
		tabs.add_child(b)
	box.add_child(tabs)
	var reg: Dictionary = D.REGIONS[region]
	var banner := Kit.panel(Color(0.07, 0.08, 0.12, 0.94), 26, 3, Color(1, 1, 1, 0.1))
	var bh := Kit.hbox(18)
	banner.add_child(Kit.margin(bh, 26, 16, 26, 18))
	var bv := Kit.vbox(-2)
	bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bv.add_child(Kit.label(T.t("VÙNG %d", "REGION %d") % (region + 1), 28, Kit.AMBER, "title"))
	bv.add_child(Kit.label((reg.vi if T.lang == "vi" else reg.name).to_upper(), 62, Kit.TEXT, "title"))
	var rule := Kit.label(T.t("Luật vùng: ", "Rule: ") + T.d(reg, "rule"), 26, Kit.DIM, "body")
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bv.add_child(rule)
	var got := 0
	for i in 10:
		got += G.stars(region * 10 + i + 1)
	var sr := Kit.hbox(8)
	sr.add_child(Kit.pic("ico_star", Vector2(44, 44)))
	sr.add_child(Kit.label("%d / 30" % got, 34, Kit.GOLD, "num"))
	bv.add_child(sr)
	bh.add_child(bv)
	var face := "face_alpha_colossus" if region == 0 else "ico_core"
	var av := Kit.vbox(0)
	av.add_child(Kit.pic(face, Vector2(170, 170)))
	av.add_child(Kit.label("ALPHA", 24, Kit.RED.lightened(0.2), "title", HORIZONTAL_ALIGNMENT_CENTER))
	bh.add_child(av)
	box.add_child(banner)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	box.add_child(grid)
	for i in 10:
		var n := region * 10 + i + 1
		var st := D.stage(n)
		var open: bool = n <= int(G.s.cleared) + 1
		var next: bool = n == int(G.s.cleared) + 1
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 168)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		var boss: bool = st.mission in ["alpha", "elite"]
		var edge: Color = Kit.AMBER if next else (Kit.RED if boss and open else Kit.LINE)
		for s in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(s, Kit.box(Color(0.16, 0.13, 0.07, 0.95) if next else Color(0.07, 0.08, 0.12, 0.94), 22, 4 if next else 2, edge))
		var h := Kit.hbox(14)
		h.set_anchors_preset(Control.PRESET_FULL_RECT)
		h.offset_left = 20
		h.offset_right = -16
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var num := Kit.label("%d-%d" % [region + 1, i + 1], 56, Kit.AMBER if open else Kit.DIM, "title")
		num.custom_minimum_size = Vector2(118, 0)
		h.add_child(num)
		var v := Kit.vbox(2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var ml := Kit.label(T.d(st).to_upper(), 32, Kit.TEXT if open else Kit.DIM, "title")
		ml.clip_text = true
		v.add_child(ml)
		if open:
			var stars := Kit.hbox(4)
			for k in 3:
				stars.add_child(Glyph.make("star", 0, 38, Kit.GOLD if G.stars(n) > k else Color(1, 1, 1, 0.16), false))
			v.add_child(stars)
		else:
			v.add_child(Glyph.make("lock", 0, 36, Kit.DIM, false))
		h.add_child(v)
		b.add_child(h)
		b.disabled = not open
		b.pressed.connect(brief.bind(n))
		grid.add_child(b)
		if next:
			Kit.pulse(b, 1.02, 1.2)


func brief(n: int) -> void:
	var st := D.stage(n)
	var reg: Dictionary = D.REGIONS[st.region]
	var v: VBoxContainer = shell.sheet(T.t("ẢI %d-%d · %s", "STAGE %d-%d · %s") % [st.region + 1, st.index + 1, T.d(st).to_upper()])
	var what := Kit.label(T.t(WHAT[st.mission][0], WHAT[st.mission][1]), 32, Kit.TEXT, "body")
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(what)
	var foe := Kit.hbox(14)
	foe.add_child(Kit.label(T.t("HỆ CỦA ĐỊCH", "ENEMY ELEMENT"), 30, Kit.DIM, "title"))
	if reg.el >= 0:
		foe.add_child(Glyph.make("el", reg.el, 56))
		foe.add_child(Kit.label(shell.el_name(reg.el).to_upper(), 34, D.EL_COL[reg.el], "title"))
	v.add_child(foe)
	var pair := Kit.hbox(12)
	for i in 2:
		pair.add_child(shell.gun_card(G.s.guns[i], i, true))
	v.add_child(pair)
	var hint: Array = shell.advice(st.region)
	var hl := Kit.label(hint[0], 28, hint[1], "body")
	hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hl)
	var goals := Kit.vbox(4)
	for t in [T.t("Thắng ải", "Win the stage"), T.t("Còn từ nửa máu trở lên", "Keep at least half your health"), T.t("Gây 10 phản ứng", "Set off 10 reactions")]:
		var r := Kit.hbox(10)
		r.add_child(Glyph.make("star", 0, 34, Kit.GOLD, false))
		r.add_child(Kit.label(t, 28, Kit.TEXT, "body"))
		goals.add_child(r)
	v.add_child(goals)
	var go := Kit.button(T.t("VÀO TRẬN", "FIGHT"), "go", 56, Vector2(0, 136))
	go.pressed.connect(func(): shell.main.battle(n))
	v.add_child(go)
