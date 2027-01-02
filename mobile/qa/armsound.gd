extends Node
## A reel of weapon sounds for the ear: each weapon's picture and name while it fires at the pace it has in the game.
## Args: --ids=a,b (default: the weapons whose sounds were made on 2027-01-02). Record it with --write-movie.

var ids := ["pistols", "ricochet", "sonic", "mortar", "cluster", "laser", "rocketpod", "bazooka", "blackhole", "hellfire", "sword", "katana", "knives", "axe", "spear"]
const DB := {"bullet": -5.0, "rocket": -1.0, "arc": -2.0, "laser": -4.0, "pulse": -3.0, "orb": -2.0, "melee": -5.0}
var i := -1
var t := 0.0
var fire := 0.0
var left := 0
var pic: TextureRect
var nm: Label


func _ready() -> void:
	G.s = G.fresh()
	Sfx.volume = 1.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.trim_prefix("--ids=").split(","))
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.1, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var v := Kit.vbox(30)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(v)
	pic = Kit.pic("gun_smg", Vector2(0, 420))
	v.add_child(pic)
	nm = Kit.label("", 64, Kit.TEXT, "title", HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(nm)
	for id: String in ids:
		if Sfx._takes("shot_" + id).size() < 2:
			print("FEW TAKES ", id)
	print("TAKES ", ids.map(func(x): return "%s %d" % [x, Sfx._takes("shot_" + x).size()]), " hit ", Sfx._takes("cut_hit").size(), " heavy ", Sfx._takes("cut_heavy").size())


func _process(dt: float) -> void:
	t -= dt
	fire -= dt
	if t <= 0.0:
		i += 1
		if i >= ids.size():
			get_tree().quit()
			return
		t = 3.0
		fire = 0.3
		var g: Dictionary = D.gun(ids[i])
		left = mini(int(g.mag), 14)
		pic.texture = Kit.tex("gun_" + String(ids[i]))
		nm.text = T.d(g).to_upper()
	if fire <= 0.0 and left > 0 and t > 0.9:
		var g: Dictionary = D.gun(ids[i])
		left -= 1
		fire = maxf(1.0 / float(g.rate), 0.07)
		Sfx.play("shot_" + String(ids[i]), DB[g.kind], randf_range(0.94, 1.08), 0.2 if g.kind == "laser" else 0.03)
		if g.kind == "melee":
			Sfx.play("cut_heavy" if float(g.dmg) > 90.0 else "cut_hit", -6.0 if float(g.rate) < 5.0 else -9.0, randf_range(0.92, 1.1), 0.1)
