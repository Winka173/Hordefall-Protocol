class_name Quests
## Free gems without a stamina bar: a check-in of seven days, three jobs a day, three a week,
## and fixed gifts for the stars of a region (no gems in those).

const CHECKIN := [2, 3, 4, 4, 5, 5, 7]          # 30 gems a week
const DAILY := [
	{"k": "wins", "n": 2, "vi": "Thắng 2 ải", "en": "Win 2 stages"},
	{"k": "reacts", "n": 30, "vi": "Gây 30 phản ứng", "en": "Set off 30 reactions"},
	{"k": "kills", "n": 320, "vi": "Hạ 320 zombie", "en": "Kill 320 infected"},
]
const WEEKLY := [
	{"k": "wins", "n": 12, "vi": "Thắng 12 ải", "en": "Win 12 stages"},
	{"k": "boss", "n": 2, "vi": "Hạ 2 Alpha hoặc tinh anh lớn", "en": "Bring down 2 Alphas or big elites"},
	{"k": "good", "n": 40, "vi": "Đổi súng đúng lúc 40 lần", "en": "Swap at the right moment 40 times"},
]
const DAILY_GEM := 2
const WEEKLY_GEM := 5
const CHESTS := [
	{"stars": 10, "scrap": 300, "blueprint": 2},
	{"stars": 20, "scrap": 600, "blueprint": 4},
	{"stars": 30, "scrap": 1200, "blueprint": 8},
]


static func region_stars(r: int) -> int:
	var got := 0
	for i in 10:
		got += G.stars(r * 10 + i + 1)
	return got


## How many things wait to be claimed: the number on the button of the camp.
static func pending() -> int:
	var q: Dictionary = G.quest_roll()
	var n := 0
	if q.in_day != G.today():
		n += 1
	for i in DAILY.size():
		if int(q.d.get(DAILY[i].k, 0)) >= DAILY[i].n and not q.dc.has(str(i)):
			n += 1
	for i in WEEKLY.size():
		if int(q.w.get(WEEKLY[i].k, 0)) >= WEEKLY[i].n and not q.wc.has(str(i)):
			n += 1
	for r in D.BUILT_STAGES / 10:
		var ch: Dictionary = G.s.chests.get(str(r), {})
		for i in CHESTS.size():
			if region_stars(r) >= CHESTS[i].stars and not ch.has(str(i)):
				n += 1
	return n


static func open(shell: Control) -> void:
	var q: Dictionary = G.quest_roll()
	var v: VBoxContainer = shell.sheet(T.t("NHIỆM VỤ", "QUESTS"))
	v.add_theme_constant_override("separation", 12)
	var again := func(): open(shell)
	# seven days
	v.add_child(Kit.label(T.t("ĐIỂM DANH 7 NGÀY", "SEVEN-DAY CHECK-IN"), 30, Kit.AMBER, "title"))
	var week := Kit.hbox(8)
	var day_i: int = int(q.in_n) % 7
	var can_in: bool = q.in_day != G.today()
	for i in 7:
		var done: bool = i < day_i
		var now: bool = i == day_i and can_in
		var b := Kit.button("%d" % CHECKIN[i], "go" if now else "dark", 34, Vector2(0, 110))
		b.icon = Kit.tex("ico_gem")
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 40)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = not now
		b.modulate = Color(1, 1, 1, 0.4) if done else Color.WHITE
		b.name = "in%d" % i
		b.pressed.connect(func():
			G.add("gem", CHECKIN[i])
			q.in_day = G.today()
			q.in_n = int(q.in_n) + 1
			G.save()
			Sfx.play("levelup")
			again.call())
		week.add_child(b)
	v.add_child(week)
	# jobs
	for part in [[T.t("HÔM NAY", "TODAY"), DAILY, q.d, q.dc, DAILY_GEM, "d"], [T.t("TUẦN NÀY", "THIS WEEK"), WEEKLY, q.w, q.wc, WEEKLY_GEM, "w"]]:
		v.add_child(Kit.label(part[0], 30, Kit.AMBER, "title"))
		var list: Array = part[1]
		var have: Dictionary = part[2]
		var claimed: Dictionary = part[3]
		var gem: int = int(part[4]) + (G.room_lv("board") if part[5] == "d" else 0)
		for i in list.size():
			var job: Dictionary = list[i]
			var got: int = mini(int(have.get(job.k, 0)), job.n)
			var ready: bool = got >= job.n and not claimed.has(str(i))
			var taken: bool = claimed.has(str(i))
			_row(v, "%s  ·  %d/%d" % [T.d(job), got, job.n], "+%d" % gem, "ico_gem", ready, taken, "%s%d" % [part[5], i], func():
				claimed[str(i)] = true
				G.add("gem", gem)
				G.save()
				Sfx.play("levelup")
				again.call())
	# stars: the region being played, and anything still unclaimed behind it
	var cur: int = clampi(int(G.s.cleared) / 10, 0, D.BUILT_STAGES / 10 - 1)
	for r in cur + 1:
		if not G.s.chests.has(str(r)):
			G.s.chests[str(r)] = {}
		var ch: Dictionary = G.s.chests[str(r)]
		var rows: Array = []
		for i in CHESTS.size():
			if r == cur or (region_stars(r) >= CHESTS[i].stars and not ch.has(str(i))):
				rows.append(i)
		if rows.is_empty():
			continue
		v.add_child(Kit.label(T.t("SAO VÙNG %d  ·  %d/30", "STARS OF REGION %d  ·  %d/30") % [r + 1, region_stars(r)], 30, Kit.AMBER, "title"))
		for i: int in rows:
			var c: Dictionary = CHESTS[i]
			var k: int = r + 1      # later regions pay more
			var ready: bool = region_stars(r) >= c.stars and not ch.has(str(i))
			_row(v, T.t("%d sao: %d phế liệu, %d bản vẽ", "%d stars: %d scrap, %d blueprints") % [c.stars, c.scrap * k, c.blueprint * k], "", "ico_chest", ready, ch.has(str(i)), "c%d_%d" % [r, i], func():
				ch[str(i)] = true
				G.add("scrap", c.scrap * k)
				G.add("blueprint", c.blueprint * k)
				G.save()
				Sfx.play("levelup")
				again.call())


static func _row(v: VBoxContainer, text: String, prize: String, icon: String, ready: bool, taken: bool, id: String, run: Callable) -> void:
	var h := Kit.hbox(12)
	var l := Kit.label(text, 28, Kit.DIM if taken else Kit.TEXT, "body")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	var b := Kit.button(T.t("ĐÃ NHẬN", "TAKEN") if taken else (T.t("NHẬN ", "TAKE ") + prize), "go" if ready else "dark", 28, Vector2(230, 78))
	if not taken:
		b.icon = Kit.tex(icon)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 40)
	b.disabled = not ready
	b.name = id
	b.pressed.connect(run)
	h.add_child(b)
	v.add_child(h)
