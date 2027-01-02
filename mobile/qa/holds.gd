extends Node3D
## Every gun in the hands of a hero, to judge the holds. Args: --hero=id --view=front|side|top --only=gun,gun

var out := "F:/HordefallAssets/qa"
var t := 0.0
var shot := 0
var cam: Camera3D
var view := "front"
var only := PackedStringArray()
var swing := ""              # --swing=clip: the pictures are taken in the middle of a cut


func _ready() -> void:
	var hero := "striker"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hero="):
			hero = a.trim_prefix("--hero=")
		elif a.begins_with("--view="):
			view = a.trim_prefix("--view=")
		elif a.begins_with("--swing="):
			swing = a.trim_prefix("--swing=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 30.0, 3)
	arena.set_root.visible = false
	var i := 0
	for g in D.GUNS + D.BLADES:
		if not only.is_empty() and not only.has(g.id):
			continue
		var r := Rig.make("hero_" + hero, "hero")
		r.position = Vector3((i % 5) * 1.7 - 3.4, 0, -6.0 - (i / 5) * 40.0)
		r.rotation.y = -0.9 if view == "front" else 0.0
		add_child(r)
		r.play("idle")
		r.equip(g.id, D.hero(hero).h)
		if swing != "":
			r.swing(swing, 2.0)
		if D.hero(hero).has("guard"):
			r.add_child(Battle.shield_model())
		var lb := Label3D.new()
		lb.text = g.id
		lb.pixel_size = 0.004
		lb.position = r.position + Vector3(0, 2.1, 0)
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(lb)
		i += 1
	cam = Camera3D.new()
	add_child(cam)
	cam.fov = 17
	_place(0)


func _place(row: int) -> void:
	var c := Vector3(0, 1.0, -6.0 - row * 40.0)
	if view == "side":
		cam.position = c + Vector3(-0.0, 1.0, 11.0)
	elif view == "top":
		cam.position = c + Vector3(0.0, 9.0, 7.5)
	else:
		cam.position = c + Vector3(0.0, 1.2, 11.0)
	cam.look_at(c)


func _process(dt: float) -> void:
	t += dt
	if t > 0.8 and shot == 0:
		get_viewport().get_texture().get_image().save_png("%s/holds_%s_0.png" % [out, view])
		_place(1)
		shot = 1
	elif t > 1.2 and shot == 1:
		get_viewport().get_texture().get_image().save_png("%s/holds_%s_1.png" % [out, view])
		_place(2)
		shot = 2
	elif t > 1.6 and shot == 2:
		get_viewport().get_texture().get_image().save_png("%s/holds_%s_2.png" % [out, view])
		get_tree().quit()
