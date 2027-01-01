extends Node3D
## Line-up of every hero and infected with a shared clip playing, to check bodies, shader and clips.

var out := "F:/HordefallAssets/qa"
var t := 0.0
var step := 0
var rigs: Array = []


func _ready() -> void:
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 40.0, 3)
	var x := -7.0
	for h in D.HEROES:
		var r := Rig.make("hero_" + h.id, "hero")
		r.position = Vector3(x, 0, -10)
		add_child(r)
		r.play("walkshoot")
		rigs.append(r)
		x += 2.0
	x = -7.0
	for z in ["walker", "walker_f", "runner", "dragger", "bloater", "brute", "colossus"]:
		var d: Dictionary = D.ZEDS[z]
		var r := Rig.make(d.model, "big" if d.get("big", false) else "zed")
		r.position = Vector3(x, 0, -14.5)
		add_child(r)
		r.play(d.walk)
		rigs.append(r)
		x += 2.0 if not d.get("big", false) else 3.2
	var n := Rig.make("npc_survivor", "hero")
	n.position = Vector3(8.2, 0, -12)
	add_child(n)
	n.play("cheer")
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 30
	cam.position = Vector3(0.6, 7.0, 6.5)
	cam.look_at(Vector3(0.6, 1.0, -12.0))


func _process(dt: float) -> void:
	t += dt
	if t > 1.0 and step == 0:
		get_viewport().get_texture().get_image().save_png(out + "/cast_0.png")
		for r: Rig in rigs:
			r.play("die" if r.model.begins_with("hero") else "attack")
		step = 1
	elif t > 1.7 and step == 1:
		get_viewport().get_texture().get_image().save_png(out + "/cast_1.png")
		get_tree().quit()
