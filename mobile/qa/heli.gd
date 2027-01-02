extends Node3D
## Pictures of the infected helicopter: from the front, above, behind, as the game sees it, and its wreck.

func _ready() -> void:
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 40.0, 3)
	for c in arena.set_root.get_children():
		if c is Node3D and absf(c.position.x) < 4.0:
			c.visible = false
	var t0 := Time.get_ticks_msec()
	Heli.warm()
	var tris := 0
	print("WARM %d ms" % (Time.get_ticks_msec() - t0))
	var h := Heli.build()
	add_child(h)
	for m in h.meshes:
		tris += m.mesh.get_faces().size() / 3
	print("TRIS %d in %d meshes" % [tris, h.meshes.size()])
	h.position = Vector3(0, 1.6, -7)
	h.scale = Vector3.ONE * 0.58
	h.spin = 0.2
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 30
	for shot: Array in [["front", Vector3(3.0, 1.6, 8.5), 0.0], ["side", Vector3(4.6, 2.6, 6.5), 0.0], ["top", Vector3(2.5, 9.0, 4.5), 0.0], ["back", Vector3(-5.0, 4.0, -8.0), 0.0], ["game", Vector3(0, 10.0, 8.4), 1.0]]:
		cam.position = h.position + shot[1]
		cam.look_at(h.position + Vector3(0, 0, -1.0 if shot[2] == 0.0 else 0.0))
		h.spin = shot[2]
		h.pose(0.05, 0.0)
		await get_tree().create_timer(0.25).timeout
		get_viewport().get_texture().get_image().save_png("F:/HordefallAssets/qa/heli_%s.png" % shot[0])
	h.visible = false
	h.shade.visible = false
	Heli.crash(self, Vector3(0, 0, -7), 0.5, 0.58)
	cam.position = Vector3(0, 9.0, 1.0)
	cam.look_at(Vector3(0, 0.3, -7.4))
	for i in 2:
		await get_tree().create_timer([0.35, 3.0][i]).timeout
		get_viewport().get_texture().get_image().save_png("F:/HordefallAssets/qa/heli_wreck%d.png" % i)
	get_tree().quit()
