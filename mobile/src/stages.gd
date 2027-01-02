extends Control
## Stages: eight regions of ten. Three stars each: win, keep half your health, set off ten reactions.

const WHAT := {
	"kill": ["Hạ đủ số zombie, rồi trụ 20 giây chờ trực thăng.", "Kill the quota, then hold 20 seconds for the helicopter."],
	"escort": ["Xe chỉ chạy khi bạn đứng gần. Đưa xe tới cuối đường.", "The truck moves only while you stay close. Take it to the end."],
	"generator": ["Đứng trong từng vòng tới khi máy phát chạy.", "Stand in each ring until the generator runs."],
	"hunt": ["Ba kẻ mang đồ lần lượt bỏ chạy. Đuổi theo và hạ chúng trước khi chúng thoát; để lọt ba con là thua.", "Three carriers run for it, one after another. Chase them down before they get away; lose three and the stage is lost."],
	"hold": ["Thủ trong vòng qua các đợt tấn công.", "Hold the ring through the waves."],
	"elite": ["Một con tinh anh lớn. Đổi sang súng đúng hệ điểm yếu để ngắt đòn.", "A big elite. Swap to its weak element to break its moves."],
	"rescue": ["Tìm người sống sót, đứng cạnh vài giây, rồi đưa về trại.", "Find the survivor, stand by them, then bring them back."],
	"flee": ["Bức tường zombie đuổi sau lưng. Bắn mở đường mà chạy.", "A wall of infected chases you. Shoot your way forward."],
	"bomb": ["Gài bom vào ổ, rồi về điểm đón trong 30 giây.", "Plant the bomb in the hive, then get back in 30 seconds."],
	"swarm": ["Bầy tràn. Gom chúng lại rồi kích phản ứng.", "A swarm. Bunch them up, then set off reactions."],
	"nests": ["Năm ổ kén dọc đường. Bắn vỡ từng ổ; lửa đốt nhanh gấp đôi.", "Five nests along the road. Shoot each one down; fire burns them twice as fast."],
	"pump": ["Xe bồn đang bơm. Hạ những con bám vào xe trước khi nó hỏng.", "The tanker is pumping. Kill what climbs on it before it breaks."],
	"cores": ["Tắt ba lõi lò trước khi hết giờ.", "Shut three cores before the clock runs out."],
	"survive": ["Bầy kéo tới từng đợt. Còn đứng tới khi hết giờ là thắng.", "They come in waves. Still standing when the clock ends wins."],
	"sweep": ["Một khu đông đặc. Hạ cho đủ số, bầy tới nhanh hơn thường lệ.", "A packed block. Kill the quota; they come faster than usual."],
	"siege": ["Bị vây bốn phía trong hai phút. Dùng phản ứng hệ để mở vòng vây.", "Surrounded for two minutes. Break the ring with reactions."],
	"alpha": ["Alpha của vùng. Mọi đòn đều báo trước và né được bằng đi bộ.", "The region's Alpha. Every move is shown first and can be walked out of."],
}

var shell: Control
var region := 0
var diff := ""        # "", "elite" or "night"
var box: VBoxContainer


func _ready() -> void:
	region = clampi(int(G.s.cleared) / 10, 0, D.BUILT_STAGES / 10 - 1)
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
		var built := r < D.BUILT_STAGES / 10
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
		var gl := Glyph.make("el" if built else "lock", reg.el if reg.el >= 0 else D.FIRE, 34, col if built else Kit.DIM, false)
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
	# three difficulties of the same ten stages
	var elite_all := true
	for i in 10:
		elite_all = elite_all and G.s.elite.has(str(region * 10 + i + 1))
	var drow := Kit.hbox(8)
	for d in [["", T.t("CHIẾN DỊCH", "CAMPAIGN"), true, ""], ["elite", T.t("TINH ANH", "ELITE"), int(G.s.cleared) >= region * 10 + 10, T.t("Qua hết 10 ải của vùng để mở", "Clear the ten stages of the region first")],
			["night", T.t("ÁC MỘNG", "NIGHTMARE"), elite_all, T.t("Qua hết 10 ải tinh anh để mở", "Clear the ten elite stages first")]]:
		var db := Kit.button(d[1], "go" if diff == d[0] else "dark", 32, Vector2(0, 84))
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db.name = "diff_" + (d[0] if d[0] != "" else "normal")
		if not d[2]:
			db.modulate = Color(1, 1, 1, 0.45)
		db.pressed.connect(func():
			if d[2]:
				diff = d[0]
				_fill()
			else:
				shell.toast(d[3], Kit.AMBER))
		drow.add_child(db)
	box.add_child(drow)
	var reg: Dictionary = D.REGIONS[region]
	var banner := Kit.panel(Color(0.124, 0.128, 0.108, 0.94), 26, 3, Color(1, 1, 1, 0.1))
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
	var face := "face_" + str(D.ZEDS[reg.alpha].model) if D.ZEDS.has(reg.alpha) and ResourceLoader.exists("res://art/ui/face_%s.png" % D.ZEDS[reg.alpha].model) else "ico_core"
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
		var done_map: Dictionary = {"elite": G.s.elite, "night": G.s.night}.get(diff, {})
		var open: bool = n <= int(G.s.cleared) + 1
		var next: bool = n == int(G.s.cleared) + 1
		if diff != "":
			open = i == 0 or done_map.has(str(n - 1))
			next = open and not done_map.has(str(n))
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 168)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		var boss: bool = st.mission in ["alpha", "elite"]
		var edge: Color = Kit.AMBER if next else (Kit.RED if boss and open else Kit.LINE)
		for s in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(s, Kit.box(Color(0.16, 0.13, 0.07, 0.95) if next else Color(0.124, 0.128, 0.108, 0.94), 22, 4 if next else 2, edge))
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
				stars.add_child(Glyph.make("star", 0, 38, Kit.GOLD if (done_map.has(str(n)) if diff != "" else G.stars(n) > k) else Color(1, 1, 1, 0.16), false))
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
	# modes beside the campaign
	box.add_child(Kit.label(T.t("CHẾ ĐỘ KHÁC", "MORE MODES"), 34, Kit.AMBER, "title"))
	var modes := Kit.hbox(12)
	for m in [["daily", T.t("THỬ THÁCH NGÀY", "DAILY CHALLENGE"), 3, G.daily_done()], ["weekly", T.t("TRÙM TUẦN", "WEEKLY BOSS"), 10, G.weekly_done()], ["endless", T.t("VÔ TẬN", "ENDLESS"), 10, false]]:
		var ok: bool = int(G.s.cleared) >= m[2]
		var text: String = m[1] + (T.t(" (xong)", " (done)") if m[3] else "") if ok else T.t("Qua ải 1-%d", "Clear stage 1-%d") % m[2]
		var mb := Kit.button(text, "blue" if ok else "dark", 30, Vector2(0, 150))
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mb.disabled = not ok
		mb.name = "mode_" + m[0]
		mb.pressed.connect(mode_brief.bind(m[0]))
		modes.add_child(mb)
	box.add_child(modes)


func brief(n: int) -> void:
	var st := D.stage(n)
	var reg: Dictionary = D.REGIONS[st.region]
	var v: VBoxContainer = shell.sheet(T.t("ẢI %d-%d · %s", "STAGE %d-%d · %s") % [st.region + 1, st.index + 1, T.d(st).to_upper()])
	var what := Kit.label(T.t(WHAT[st.mission][0], WHAT[st.mission][1]), 32, Kit.TEXT, "body")
	what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(what)
	var o := _opt(n)
	if diff != "":
		var dl := Kit.label(T.t("TINH ANH: địch mạnh hơn 45%, tinh anh nhiều gấp ba. Phế liệu +50%, lần thắng đầu +2 bản vẽ.", "ELITE: enemies 45% stronger, three times the elites. Scrap +50%, first win +2 blueprints.") if diff == "elite"
			else T.t("ÁC MỘNG: địch mạnh gấp đôi, tinh anh nhiều gấp bốn, thêm một luật. Lần thắng đầu +3 bản vẽ.", "NIGHTMARE: enemies twice as strong, four times the elites, one more rule. First win +3 blueprints."), 26, Kit.RED.lightened(0.25), "body")
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(dl)
		for id: String in o.get("rules", []):
			v.add_child(Kit.label(T.t("Luật: ", "Rule: ") + T.d(D.rule(id)), 28, Kit.RED.lightened(0.2), "body"))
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
	go.pressed.connect(func(): shell.main.battle(n, o))
	v.add_child(go)


func _opt(n: int) -> Dictionary:
	match diff:
		"elite":
			return {"mode": "elite"}
		"night":
			return {"mode": "night", "rules": D.rules_of(n + 500, 1)}
	return {}


## Daily challenge, weekly boss, endless: the same ground of region 1, other rules.
func mode_brief(kind: String) -> void:
	var day: int = absi(hash(G.today()))
	var wk: int = absi(hash(G.week()))
	var n := 1
	var o := {}
	var title := ""
	var text := ""
	match kind:
		"daily":
			n = 1 + day % clampi(int(G.s.cleared), 1, D.BUILT_STAGES)
			if n % 10 == 0:
				n -= 1
			o = {"mode": "daily", "rules": D.rules_of(day, 2)}
			title = T.t("THỬ THÁCH NGÀY", "DAILY CHALLENGE")
			text = T.t("Ải %d-%d với hai luật của hôm nay. Lần thắng đầu trong ngày: phế liệu +50%% và 2 bản vẽ.", "Stage %d-%d under today's two rules. First win of the day: scrap +50%% and 2 blueprints.") % [(n - 1) / 10 + 1, (n - 1) % 10 + 1]
		"weekly":
			# every Alpha already beaten takes its turn, on its own ground
			var list: Array = [["brute", 5]]
			for r in D.BUILT_STAGES / 10:
				var al: String = D.REGIONS[r].alpha
				if int(G.s.cleared) >= r * 10 + 10 and D.ZEDS.has(al) and Arena.has_model(D.ZEDS[al].model):
					list.append([al, r * 10 + 10])
			var pick: Array = list[wk % list.size()]
			var who: String = pick[0]
			var own: bool = Arena.has_model(D.ZEDS.zero.model)
			if own:
				who = "zero"     # the weekly fight has its own boss; the ground still turns with the weeks
			who = ["zero", "spire", "gunship"][wk % 3]      # the three weekly bosses take turns on that ground
			if not Arena.has_model(D.ZEDS[who].model):
				who = "zero" if own else pick[0]
			n = pick[1]
			o = {"mode": "weekly", "rules": D.rules_of(wk, 2), "boss": who}
			title = T.t("TRÙM TUẦN", "WEEKLY BOSS")
			text = T.t("%s mạnh hơn 30%% với hai luật của tuần. Lần thắng đầu trong tuần: 2 lõi Alpha.", "%s, 30%% stronger, under this week's two rules. First win of the week: 2 Alpha cores.") % T.d(D.ZEDS[who])
			if own:
				text = T.t("%s chỉ xuất hiện ở đây. Cứ mất một phần ba máu nó đổi hệ: đòn lớn và điểm yếu đổi theo, hãy đổi súng. Mạnh hơn 30%%, kèm hai luật của tuần. Lần thắng đầu trong tuần: 2 lõi Alpha.", "%s is met only here. Every third of its health it takes another element: its big move and its weak point change, so swap guns. 30%% stronger, under this week's two rules. First win of the week: 2 Alpha cores.") % T.d(D.ZEDS[who])
			if who == "gunship":
				text = T.t("%s chỉ xuất hiện ở đây và biết bay. Dao kiếm chỉ với tới khi nó sà xuống. Nó khạc lửa thành vệt, thả xác sống và lao chém bằng cánh quạt. Mỗi 25%% máu một túi nhiên liệu nổ: nó rơi xuống đất vài giây và đổi điểm yếu. Mạnh hơn 30%%, kèm hai luật của tuần. Lần thắng đầu trong tuần: 2 lõi Alpha.", "%s is only found here, and it flies. Blades reach it only when it comes down. It spits lines of fire, drops infected and dives with its rotor. A fuel sac bursts at every quarter of its health: it falls to the ground for a few seconds and its weak point changes. 30%% stronger, under this week's two rules. First win of the week: 2 Alpha cores.") % T.d(D.ZEDS[who])
			if who == "spire":
				text = T.t("%s chỉ xuất hiện ở đây và không di chuyển. Nó đẻ ấu trùng, phun axit và quật đất quanh chân. Mỗi 20%% máu một túi axit vỡ: nó choáng vài giây và đổi điểm yếu. Mạnh hơn 30%%, kèm hai luật của tuần. Lần thắng đầu trong tuần: 2 lõi Alpha.", "%s is only found here and does not move. It breeds hatchlings, lobs acid and whips the ground at its foot. A sac bursts at every fifth of its health: it reels and its weak point changes. 30%% stronger, under this week's two rules. First win of the week: 2 Alpha cores.") % T.d(D.ZEDS[who])
		"endless":
			n = clampi(int(G.s.cleared) / 10 - 1, 0, D.BUILT_STAGES / 10 - 1) * 10 + 9
			o = {"mode": "endless"}
			title = T.t("VÔ TẬN", "ENDLESS")
			var best := int(G.s.best_endless)
			text = T.t("Bầy mạnh dần mỗi 30 giây, Kẻ Không Chết quay lại định kỳ và mỗi lần biết thêm một đòn, cứ 35 giây chọn một thẻ. Trụ càng lâu càng nhiều phế liệu. Kỷ lục: %d:%02d", "The pack grows every 30 seconds, the Deathless keeps coming back with one more move each time, a card every 35 seconds. The longer you hold, the more scrap. Best: %d:%02d") % [best / 60, best % 60]
	var v: VBoxContainer = shell.sheet(title)
	var tl := Kit.label(text, 30, Kit.TEXT, "body")
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(tl)
	for id: String in o.get("rules", []):
		v.add_child(Kit.label(T.t("Luật: ", "Rule: ") + T.d(D.rule(id)), 30, Kit.RED.lightened(0.2), "body"))
	var pair := Kit.hbox(12)
	for i in 2:
		pair.add_child(shell.gun_card(G.s.guns[i], i, true))
	v.add_child(pair)
	var go := Kit.button(T.t("VÀO TRẬN", "FIGHT"), "go", 56, Vector2(0, 136))
	go.name = "go"
	go.pressed.connect(func(): shell.main.battle(n, o))
	v.add_child(go)
