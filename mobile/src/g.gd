extends Node
## What the player owns and has done. Kept forever, also after a lost stage.

signal changed

var path := "user://save.json"
var s := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save="):
			path = "user://%s.json" % a.trim_prefix("--save=")
	load_game()


func fresh() -> Dictionary:
	var heroes := {}
	for h in D.HEROES:
		heroes[h.id] = {"own": h.unlock == 0, "lv": 1, "xp": 0, "rank": 0, "nodes": [-1, -1, -1, -1], "ult": 0, "tree": {}}
	var guns := {}
	for g in D.GUNS:
		guns[g.id] = {"own": g.unlock == 0, "lv": 1, "tier": 0, "el": g.innate, "form": -1, "branch": -1}
	# the first pair already reacts: fire on the fast gun, shock on the shotgun
	guns.smg.el = D.FIRE
	guns.smg.form = 0
	guns.shotgun.el = D.ELEC
	guns.shotgun.form = 3
	return {"v": 1, "lang": "vi", "hero": "striker", "guns": ["smg", "shotgun"], "heroes": heroes, "arsenal": guns,
		"scrap": 120, "blueprint": 0, "core": 0, "gem": 20, "cleared": 0, "stars": {},
		"elements": [D.FIRE, D.ELEC], "forms": [0, 3], "tut": 0, "sound": 1.0, "music": 1.0, "blood": true,
		"stats": {"swaps": 0, "reacts": 0, "kills": 0, "lost": {}, "time": 0.0},
		"elite": {}, "night": {}, "daily": {"day": "", "done": false}, "weekly": {"week": "", "done": false},
		"best_endless": 0.0, "chests": {}, "seen": {}, "rescued": {}, "camp": {},
		"quest": {"day": "", "d": {}, "dc": {}, "week": "", "w": {}, "wc": {}, "in_day": "", "in_n": 0}}


func load_game() -> void:
	s = fresh()
	if FileAccess.file_exists(path):
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if d is Dictionary:
			_merge(s, d)
	T.lang = s.lang
	Sfx.volume = s.sound


func _merge(base: Dictionary, over: Dictionary) -> void:
	for k in over:
		if base.has(k) and base[k] is Dictionary and over[k] is Dictionary:
			_merge(base[k], over[k])
		else:
			base[k] = over[k]


func save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(s))
	changed.emit()


func hero_state(id := "") -> Dictionary:
	return s.heroes[id if id != "" else s.hero]


## The blade the swordsman carries: the one picked, as long as the hero's level still opens it.
func blade(slot := 1) -> String:
	var id := String(_blades()[clampi(slot, 0, 1)])
	return id if blade_open(id) else "sword"


func _blades() -> Array:
	var list: Array = s.get("blades", [])
	if list.size() < 2:
		list = ["sword", String(s.get("blade", "sword"))]      # a save from when only the second slot was a blade
		s["blades"] = list
	return list


func set_blade(slot: int, id: String) -> void:
	_blades()[clampi(slot, 0, 1)] = id


func blade_open(id: String) -> bool:
	for bl in D.BLADES:
		if bl.id == id:
			return int(s.heroes.blade.lv) >= int(bl.need)
	return false


## The skill tree of a hero: {node id: ranks}. A save from before the tree gets an empty one.
func tree_of(id: String) -> Dictionary:
	var st: Dictionary = s.heroes[id]
	if not st.has("tree"):
		st["tree"] = {}
	return st.tree


## points spent, in the whole tree or in one branch
func tree_spent(id: String, br := -1) -> int:
	var tr := tree_of(id)
	var n := 0
	for nd: Dictionary in D.TREE:
		if br < 0 or int(nd.br) == br:
			n += mini(int(tr.get(nd.id, 0)), int(nd.max))
	return n


func tree_left(id: String) -> int:
	return D.tree_points(int(s.heroes[id].lv)) - tree_spent(id)


func gun_state(id: String) -> Dictionary:
	return s.arsenal[id]


func stars(n: int) -> int:
	return int(s.stars.get(str(n), 0))


func total_stars() -> int:
	var t := 0
	for k in s.stars:
		t += int(s.stars[k])
	return t


func add(cur: String, amount: int) -> void:
	s[cur] = maxi(0, int(s[cur]) + amount)


func can_pay(cur: String, amount: int) -> bool:
	return int(s[cur]) >= amount


## opens heroes and guns whose stage has been cleared; returns what is new
func unlock_by_progress() -> Array:
	var got := []
	for h in D.HEROES:
		if h.unlock <= s.cleared and not s.heroes[h.id].own:
			s.heroes[h.id].own = true
			got.append(["hero", h.id])
	for g in D.GUNS:
		if g.unlock <= s.cleared and not s.arsenal[g.id].own:
			s.arsenal[g.id].own = true
			got.append(["gun", g.id])
	var el_at := {D.FIRE: 0, D.ELEC: 0, D.ICE: 10, D.ACID: 30}
	for e in el_at:
		if s.cleared >= el_at[e] and not (e in s.elements):
			s.elements.append(e)
			got.append(["el", e])
	var form_at := {0: 0, 3: 0, 2: 10, 4: 30, 1: 40}
	for f in form_at:
		if s.cleared >= form_at[f] and not (f in s.forms):
			s.forms.append(f)
			got.append(["form", f])
	return got



# ------------------------------------------------------------------ days, weeks, quests
func today() -> String:
	return Time.get_date_string_from_system()


## The Monday of this week: what a weekly thing is counted against.
func week() -> String:
	var now := int(Time.get_unix_time_from_system())
	var wd := (int(Time.get_datetime_dict_from_system().weekday) + 6) % 7
	return Time.get_date_string_from_unix_time(now - wd * 86400)


func daily_done() -> bool:
	return s.daily.day == today() and s.daily.done


func weekly_done() -> bool:
	return s.weekly.week == week() and s.weekly.done


## A new day or week empties its counters and claims.
func quest_roll() -> Dictionary:
	var q: Dictionary = s.quest
	if q.day != today():
		q.day = today()
		q.d = {}
		q.dc = {}
	if q.week != week():
		q.week = week()
		q.w = {}
		q.wc = {}
	return q


func quest_add(what: Dictionary) -> void:
	var q := quest_roll()
	for k in what:
		q.d[k] = int(q.d.get(k, 0)) + int(what[k])
		q.w[k] = int(q.w.get(k, 0)) + int(what[k])


# ------------------------------------------------------------------ the shelter: people brought back open its rooms


## The body a hero wears: the outfit picked, when it is owned and built.
func hero_model(id: String) -> String:
	var st: Dictionary = s.heroes[id]
	if int(st.get("skin", 0)) == 1 and st.get("skin_own", false) and ResourceLoader.exists("res://art/chars/hero_%s_s1.glb" % id):
		return "hero_%s_s1" % id
	if not ResourceLoader.exists("res://art/chars/hero_%s.glb" % id):
		return "hero_striker"      # a hero whose model is not in yet borrows one
	return "hero_" + id


func survivors() -> int:
	return s.rescued.size()


## The level of a room of the shelter, 0 when it is not built (see D.ROOMS).
func room_lv(id: String) -> int:
	if not s.has("camp"):
		s["camp"] = {}
	return clampi(int(s.camp.get(id, 0)), 0, D.ROOM_MAX)


## what a room gives at the level it has: its v for each level
func room_v(id: String) -> float:
	return float(D.room(id).v) * room_lv(id)


func rooms_built() -> int:
	var n := 0
	for r: Dictionary in D.ROOMS:
		n += room_lv(r.id)
	return n
