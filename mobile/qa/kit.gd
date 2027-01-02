extends Node3D
## Pictures of the code-built shield on the trooper and of the dog standing, running (a stride in eight) and biting.

func _ready() -> void:
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 40.0, 3)
	for c in arena.set_root.get_children():
		if c is Node3D and absf(c.position.x) < 4.0:
			c.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 26
	var h := Rig.make("hero_shield", "hero")
	add_child(h)
	h.position = Vector3(0, 0, -7)
	h.equip("smg", 1.8)
	h.play("idle")
	var s := Battle.shield_model()
	h.add_child(s)
	for v: Array in [["front", Vector3(1.2, 1.7, 4.2)], ["back", Vector3(2.6, 2.0, -3.4)], ["game", Vector3(0, 5.2, 4.4)]]:
		cam.position = h.position + v[1]
		cam.look_at(h.position + Vector3(0.1, 0.95, 0))
		await get_tree().create_timer(0.2).timeout
		get_viewport().get_texture().get_image().save_png("F:/HordefallAssets/qa/kit_shield_%s.png" % v[0])
	h.visible = false
	var d := Rig.make("ally_dog", "")
	add_child(d)
	d.position = Vector3(0, 0, -7)
	cam.position = d.position + Vector3(4.0, 1.2, 1.2)
	cam.look_at(d.position + Vector3(0, 0.45, 0))
	for i in 10:
		d.inst("gait", Vector4(0, 0, 0, 1.0) if i == 0 else (Vector4(0, 0.3, 1.0, 1.0) if i == 9 else Vector4((i - 1) * TAU / 8.0, 1.0, 0.0, i * 0.05)))
		await get_tree().create_timer(0.08).timeout
		get_viewport().get_texture().get_image().save_png("F:/HordefallAssets/qa/kit_dog%d.png" % i)
	get_tree().quit()
