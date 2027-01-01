extends Node3D
## Sheet of packed guns and props seen from above and from the side; the red block marks +Z.

var out := "F:/HordefallAssets/qa"
var t := 0.0
var cam: Camera3D
var step := 0


func _ready() -> void:
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.25, 0.27, 0.31)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.72, 0.8)
	we.environment = e
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 30, 0)
	add_child(sun)
	var names := []
	for f in DirAccess.get_files_at("res://art/guns"):
		if f.ends_with(".glb"):
			names.append(["guns", f.get_basename(), 1.6])
	for f in DirAccess.get_files_at("res://art/env"):
		if f.ends_with(".glb"):
			names.append(["env", f.get_basename(), 14.0])
	var x := 0.0
	var z := 0.0
	for n in names:
		var cell: float = n[2]
		var inst: Node3D = load("res://art/%s/%s.glb" % [n[0], n[1]]).instantiate()
		inst.position = Vector3(x + cell * 0.5, 0, z)
		add_child(inst)
		var mk := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3.ONE * cell * 0.06
		mk.mesh = bm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color.RED
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mk.material_override = m
		mk.position = inst.position + Vector3(0, 0, cell * 0.46)
		add_child(mk)
		var lb := Label3D.new()
		lb.text = n[1]
		lb.pixel_size = cell * 0.0016
		lb.position = inst.position + Vector3(0, 0.1, -cell * 0.46)
		lb.rotation_degrees.x = -90
		lb.no_depth_test = true
		add_child(lb)
		x += cell
		if n[0] == "guns" and x > 7.0:
			x = 0.0
			z += 1.7
		if n[0] == "env" and x > 55.0:
			x = 0.0
			z += 14.0
		if n == names[-1] or (n[0] == "guns" and names[names.find(n) + 1][0] == "env"):
			x = 0.0
			z += 12.0 if n[0] == "guns" else 0.0
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(cam)
	cam.size = 5.2
	cam.position = Vector3(4.0, 30, 1.4)
	cam.rotation_degrees = Vector3(-90, 0, 0)


func _process(dt: float) -> void:
	t += dt
	if t > 0.6 and step == 0:
		get_viewport().get_texture().get_image().save_png(out + "/props_guns.png")
		cam.size = 62.0
		cam.position = Vector3(28.0, 60, 30.0)
		cam.rotation_degrees = Vector3(-62, 0, 0)
		step = 1
		t = 0.0
	elif t > 0.4 and step == 1:
		get_viewport().get_texture().get_image().save_png(out + "/props_env.png")
		get_tree().quit()
