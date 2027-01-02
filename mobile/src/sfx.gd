extends Node
## Sound pool. Logical names map to files under res://sfx; a name with numbered takes (boom1, boom2 ...)
## plays one at random. A missing file is silent. Recorded sounds from free libraries live in res://sfx/f
## (see sfx/f/CREDITS.txt) and win over the older synthesised file of the same name, guns included.

const MAP := {
	"shot_smg": "gun_smg", "shot_shotgun": "gun_shotgun", "shot_rifle": "gun_rifle", "shot_launcher": "gun_launcher",
	"shot_flamethrower": "flame", "shot_sniper": "gun_sniper", "shot_tesla": "gun_energy", "shot_cryo": "gun_cryo",
	"shot_minigun": "gun_heavy", "shot_bow": "gun_bow", "shot_nailgun": "gun_nail", "shot_sawgun": "gun_saw", "shot_railgun": "gun_rail", "shot_acid": "gun_acid", "shot_bazooka": "gun_bazooka", "shot_pistols": "gun_pistols", "shot_ricochet": "gun_ricochet", "shot_sonic": "gun_sonic", "shot_mortar": "gun_mortar",
	"shot_cluster": "gun_cluster", "shot_laser": "gun_laser", "shot_rocketpod": "gun_rocketpod", "shot_blackhole": "gun_blackhole", "shot_hellfire": "gun_hellfire",
	"shot_sword": "blade_sword", "shot_katana": "blade_katana", "shot_knives": "blade_knives", "shot_axe": "blade_axe", "shot_spear": "blade_spear", "swap": "swap", "zed_die": "zed_die",
	"react_overload": "zap", "react_steam": "fire_ignite", "react_chemical": "acid_sizzle", "react_shatter": "ice_shatter",
	"react_liveacid": "acid_sizzle", "react_brittle": "ice_freeze", "ult": "ult", "coin": "coin", "heli": "rotor",
	"alpha_roar": "alpha_roar", "interrupt": "crit", "star": "star", "ui_tap": "ui_tap", "levelup": "level_up",
	"equip": "loot", "slam": "collapse", "pickup": "loot", "hurt": "hero_hurt",
}
## what a name falls back to while its recorded file is missing
const OLD := {
	"swap": "dash", "zed_die": "die", "zap": "re_overload", "fire_ignite": "re_steam", "acid_sizzle": "re_chem",
	"ice_shatter": "re_shatter", "ice_freeze": "re_brittle", "ult": "pw_power", "coin": "pw_coin",
	"alpha_roar": "voice_mutant", "star": "find", "ui_tap": "click", "level_up": "pw_heal", "loot": "pickup",
	"collapse": "pw_slam", "hero_hurt": "hurt", "boom_big": "boom", "brute_roar": "voice_heavy", "scream": "voice_mutant",
	"zed_attack": "snarl", "gore_splat": "splat", "flesh_hit": "thud", "heal": "pw_heal",
	"gun_nail": "gun_rifle", "gun_saw": "gun_launcher", "gun_rail": "gun_energy", "gun_acid": "gun_cryo",
	"wall_break": "wood_break", "bullet_wall": "debris",
}

var _cache := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}
var volume := 1.0
var music: AudioStreamPlayer
var sting: AudioStreamPlayer
var _amb: AudioStreamPlayer


func _ready() -> void:
	# many blasts at once add up past full scale: hold the sum under it instead of letting it crackle
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, lim)
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	music = AudioStreamPlayer.new()
	music.volume_db = -9.0
	add_child(music)
	sting = AudioStreamPlayer.new()
	sting.volume_db = -4.0
	add_child(sting)


func _takes(n: String) -> Array:
	if not _cache.has(n):
		var base: String = MAP.get(n, n)
		var list: Array = []
		for dir: String in ["res://sfx/f/", "res://sfx/"]:
			for b2: String in ([base] if dir.ends_with("/f/") else [base, str(OLD.get(base, ""))]):
				if b2 == "" or not list.is_empty():
					continue
				for suffix in ["", "1", "2", "3", "4", "5"]:
					for ext in [".wav", ".ogg"]:
						var p: String = dir + b2 + str(suffix) + str(ext)
						if ResourceLoader.exists(p):
							list.append(load(p))
		_cache[n] = list
	return _cache[n]


## gap: the shortest time between two plays of the same sound, so rapid fire does not pile up
func play(n: String, db := 0.0, pitch := 1.0, gap := 0.04) -> void:
	if volume <= 0.001:
		return
	if n == "win" or n == "lose":
		var path := "res://music/sting_%s.ogg" % ("survived" if n == "win" else "death")
		if ResourceLoader.exists(path):
			sting.stream = load(path)
			sting.play()
		return
	var now := Time.get_ticks_msec() * 0.001
	if now - float(_last.get(n, -9.0)) < gap:
		return
	var takes := _takes(n)
	if takes.is_empty():
		return
	_last[n] = now
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = takes[randi() % takes.size()]
	p.volume_db = db + linear_to_db(maxf(volume, 0.001))
	p.pitch_scale = pitch * randf_range(0.96, 1.04)
	p.play()


## a quiet loop under a fight (wind); an empty name stops it
func ambience(n: String, db := -20.0) -> void:
	if _amb == null:
		_amb = AudioStreamPlayer.new()
		add_child(_amb)
	var takes := _takes(n) if n != "" else []
	if takes.is_empty() or volume <= 0.001:
		_amb.stop()
		return
	var st: AudioStream = takes[0]
	if st is AudioStreamOggVorbis:
		st.loop = true
	_amb.stream = st
	_amb.volume_db = db + linear_to_db(maxf(volume, 0.001))
	_amb.play()


func tune(n: String) -> void:
	var file: String = {"battle": "assault", "menu": "menu", "alpha": "alpha"}.get(n, n)
	var path := "res://music/" + file + ".ogg"
	if not ResourceLoader.exists(path):
		return
	var s: AudioStream = load(path)
	if s is AudioStreamOggVorbis:
		s.loop = true
	if music.stream == s and music.playing:
		return
	music.stream = s
	music.volume_db = -9.0 if float(G.s.get("music", 1.0)) > 0.0 else -80.0
	music.play()
