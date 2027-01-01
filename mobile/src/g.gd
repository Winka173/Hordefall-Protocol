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
		heroes[h.id] = {"own": h.unlock == 0, "lv": 1, "xp": 0, "rank": 0, "nodes": [-1, -1, -1, -1], "ult": 0}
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
		"stats": {"swaps": 0, "reacts": 0, "kills": 0, "lost": {}, "time": 0.0}}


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
