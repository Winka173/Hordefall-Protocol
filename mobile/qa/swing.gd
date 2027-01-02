extends Node3D
## Film strips of a weapon as the game moves it: one row per cut (or thrust), one picture every 1/30 s, seen from the
## side and, smaller, from the game's camera. Run with --fixed-fps 30. Args: --hero=id --gun=id --move --name=x

var out := "F:/HordefallAssets/qa"
var r: Rig
var gun := "katana"
var move := false
var label := "swing"
var d: Dictionary
var rows: Array = []
var f := -8
var strip: Image
const COLS := 16
const W := 190
const HT := 250


func _ready() -> void:
	var hero := "blade"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hero="):
			hero = a.trim_prefix("--hero=")
		elif a.begins_with("--gun="):
			gun = a.trim_prefix("--gun=")
		elif a.begins_with("--name="):
			label = a.trim_prefix("--name=")
		elif a == "--move":
			move = true
	d = D.gun(gun)
	rows = d.swings.duplicate() if not d.swings.is_empty() else ["jab"]
	get_window().size = Vector2i(W * 2, HT)
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 30.0, 3)
	arena.set_root.visible = false
	r = Rig.make("hero_" + hero, "hero")
	r.position = Vector3(0, 0, -6.0)
	r.rotation.y = PI * 0.5      # facing right: the edge should lead to the right
	add_child(r)
	r.equip(gun, D.hero(hero).h)
	r.hold.planted = not move
	r.play(("jog" if r.bladed() else "runshoot") if move else (("idle" if d.dual else "sword_idle") if r.bladed() else "idle"), 0.0, 1.2 if move else 1.0)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 17
	cam.position = Vector3(0.0, 3.4, 3.2)
	cam.look_at(Vector3(0.25, 1.0, -6.0))
	strip = Image.create(W * 2 * COLS / 2, HT * rows.size(), false, Image.FORMAT_RGB8)


func _process(_dt: float) -> void:
	if f >= 0 and f % 1 == 0:
		var per := COLS / 2
		var i := f
		var row := i / per
		if row < rows.size():
			var im := get_viewport().get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			im.resize(W * 2, HT)
			strip.blit_rect(im, Rect2i(0, 0, W * 2, HT), Vector2i((i % per) * W * 2, row * HT))
		else:
			strip.save_png("%s/%s.png" % [out, label])
			print("STRIP ", label, " rows ", rows)
			get_tree().quit()
			return
	f += 1
	if f >= 0 and f % (COLS / 2) == 0 and f / (COLS / 2) < rows.size():
		var c: String = rows[f / (COLS / 2)]
		if c == "jab":
			r.hold.jab(float(d.wind))
		else:
			r.swing(c, float(d.wind), (2.0 if float(d.rate) > 5.0 else 1.0) * 0.97 / float(d.rate))
