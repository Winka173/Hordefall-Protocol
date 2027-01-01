extends Node3D
## Line-up of the later infected: walking, then their own moves.

var out := "F:/HordefallAssets/qa"
var rigs: Array = []


func _ready() -> void:
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 40.0, 3)
	var x := -4.6
	for z in ["walker", "spitter", "riot", "screamer", "butcher", "brute"]:
		var d: Dictionary = D.ZEDS[z]
		var r := Rig.make(d.model, "big" if d.get("big", false) else "zed")
		r.scale = Vector3.ONE * (1.6 if d.get("alpha", false) else 1.0)
		r.position = Vector3(x, 0, -12)
		add_child(r)
		r.play(d.walk)
		rigs.append(r)
		x += 1.7 if not d.get("big", false) else 3.4
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 28
	cam.position = Vector3(0.9, 4.6, 2.0)
	cam.look_at(Vector3(0.9, 1.3, -12.0))
	await get_tree().create_timer(1.0).timeout
	get_viewport().get_texture().get_image().save_png(out + "/newcast_0.png")
	var moves := ["attack", "throw", "attack", "scream", "smash", "slam"]
	for i in rigs.size():
		rigs[i].play(moves[i], 0.1, 1.0, true)
	await get_tree().create_timer(0.55).timeout
	get_viewport().get_texture().get_image().save_png(out + "/newcast_1.png")
	get_tree().quit()
