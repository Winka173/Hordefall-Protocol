extends Node
## Sound pool. Logical names map to files of the PC version's library under res://sfx; a name with
## numbered takes (boom1, boom2 ...) plays one at random. A missing file is silent.

const MAP := {
	"shot_smg": "gun_smg", "shot_shotgun": "gun_shotgun", "shot_rifle": "gun_rifle", "shot_launcher": "gun_launcher",
	"shot_flamethrower": "flame", "shot_sniper": "gun_sniper", "shot_tesla": "gun_energy", "shot_cryo": "gun_cryo",
	"shot_minigun": "gun_heavy", "shot_bow": "gun_bow", "shot_nailgun": "gun_rifle", "shot_sawgun": "gun_launcher", "shot_railgun": "gun_energy", "shot_acid": "gun_cryo", "swap": "dash", "zed_die": "die",
	"react_overload": "re_overload", "react_steam": "re_steam", "react_chemical": "re_chem", "react_shatter": "re_shatter",
	"react_liveacid": "re_live", "react_brittle": "re_brittle", "ult": "pw_power", "coin": "pw_coin", "heli": "rotor",
	"alpha_roar": "voice_mutant", "interrupt": "crit", "star": "find", "ui_tap": "click", "levelup": "pw_heal",
	"equip": "casing", "slam": "pw_slam",
}

var _cache := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}
var volume := 1.0
var music: AudioStreamPlayer
var sting: AudioStreamPlayer


func _ready() -> void:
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
		for suffix in ["", "1", "2", "3", "4", "5"]:
			for ext in [".wav", ".ogg"]:
				var p: String = "res://sfx/" + base + str(suffix) + str(ext)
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
