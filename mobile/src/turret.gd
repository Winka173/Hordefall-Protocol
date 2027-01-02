class_name Turret
## The engineer's turret, drawn by code with the kit of old/geometry.gd: a low tripod on spiked feet, a turning ring,
## a cradle with an ammunition box and a battery, a small plate with a slit. The stowed gun lies in the cradle.
## Ground is y = 0; the part named "head" turns, its front is +Z.

static var _base: ArrayMesh
static var _head: ArrayMesh
static var _mat: ShaderMaterial


static func _draw() -> void:
	var Geo: GDScript = load("res://old/geometry.gd")
	var Garage: GDScript = load("res://old/garage.gd")
	var P: GDScript = load("res://old/landmark_parts.gd")
	var g = Geo.new()
	for i in 3:
		var a := i * TAU / 3.0 + PI / 6.0
		var d := Vector3(sin(a), 0, cos(a))
		var foot := d * 0.52
		g.rod(Vector3(0, 0.5, 0) + d * 0.07, foot + Vector3(0, 0.1, 0), 0.036, Garage.COAT, 0.85, 7)
		g.rod(d * 0.3 + Vector3(0, 0.285, 0), d * 0.36 + Vector3(0, 0.23, 0), 0.046, "26282a", 1.0, 7)
		g.rod(Vector3(0, 0.3, 0), d * 0.33 + Vector3(0, 0.26, 0), 0.014, "8e897b", 1.0, 5)
		g.solid(foot + Vector3(0, 0.05, 0), Vector3(0.17, 0.07, 0.17), "34373a", 0.8)
		g.rod(foot + Vector3(0, 0.04, 0), foot + Vector3(0, -0.05, 0), 0.018, "a9aaa2", 0.2, 5)
		g.rod(foot + Vector3(0, 0.08, 0), foot + Vector3(0, 0.12, 0), 0.026, "a9aaa2", 0.8, 6)
	g.rod(Vector3(0, 0.26, 0), Vector3(0, 0.52, 0), 0.055, "4d4f49", 1.0, 9)
	g.rod(Vector3(0, 0.5, 0), Vector3(0, 0.56, 0), 0.13, Garage.DEEP, 1.0, 12)
	for i in 8:
		g.rod(Vector3(cos(i * TAU / 8.0) * 0.105, 0.55, sin(i * TAU / 8.0) * 0.105), Vector3(cos(i * TAU / 8.0) * 0.105, 0.575, sin(i * TAU / 8.0) * 0.105), 0.012, "a9aaa2", 0.8, 5)
	_base = g.mesh(Geo.Paint.VEHICLE)
	var h = Geo.new()
	h.rod(Vector3(0, 0.56, 0), Vector3(0, 0.62, 0), 0.115, "34373a", 0.9, 10)
	for s: float in [-1.0, 1.0]:
		h.box(Vector3(s * 0.105, 0.72, 0.0), Vector3(0.022, 0.24, 0.16), Garage.COAT)
		h.rod(Vector3(s * 0.11, 0.8, 0.0), Vector3(s * 0.14, 0.8, 0.0), 0.034, "8e897b", 0.9, 8)
	h.box(Vector3(0, 0.63, 0), Vector3(0.24, 0.03, 0.26), Garage.DEEP)
	# ammunition on the left with its belt, battery and servo on the right
	h.solid(Vector3(-0.25, 0.7, -0.02), Vector3(0.18, 0.2, 0.28), "5d6244", 0.95)
	h.box(Vector3(-0.25, 0.805, -0.02), Vector3(0.19, 0.02, 0.29), "3c4030")
	h.box(Vector3(-0.345, 0.7, -0.02), Vector3(0.006, 0.05, 0.2), Garage.TRIM)
	for i in 5:
		var u := i / 4.0
		h.rod(Vector3(-0.17 + 0.1 * u, 0.82 + 0.06 * sin(u * PI), -0.05), Vector3(-0.17 + 0.1 * u, 0.82 + 0.06 * sin(u * PI), 0.04), 0.013, "b9913f", 0.7, 6)
	h.solid(Vector3(0.23, 0.69, -0.05), Vector3(0.14, 0.17, 0.2), "34373a", 0.92)
	h.rod(Vector3(0.23, 0.78, -0.05), Vector3(0.23, 0.8, -0.05), 0.03, "7ee060", 0.9, 8)
	P.tube(h, [Vector3(0.2, 0.63, -0.14), Vector3(0.12, 0.58, -0.17), Vector3(0.02, 0.6, -0.1)], 0.014, "1d1e1d", 5)
	# the plate in front, split for the barrel, its top edge bent back
	for s: float in [-1.0, 1.0]:
		var q := [Vector3(s * 0.06, 0.62, 0.3), Vector3(s * 0.36, 0.64, 0.22), Vector3(s * 0.34, 1.02, 0.2), Vector3(s * 0.06, 1.06, 0.28)]
		Garage.face(h, q, Garage.COAT, Vector3(0, 0, 1))
		Garage.face(h, q.map(func(p): return p - Vector3(0, 0, 0.022)), "2a2d2c", Vector3(0, 0, -1))
		for i in 4:
			h.rod(q[i] - Vector3(0, 0, 0.011), q[(i + 1) % 4] - Vector3(0, 0, 0.011), 0.014, "4d4f49", 1.0, 5)
		for c: Vector3 in [Vector3(s * 0.12, 0.69, 0.285), Vector3(s * 0.3, 0.7, 0.24), Vector3(s * 0.29, 0.96, 0.225), Vector3(s * 0.12, 0.99, 0.277)]:
			h.rod(c, c + Vector3(0, 0, 0.014), 0.014, "a9aaa2", 0.7, 6)
		var b0: Vector3 = q[0].lerp(q[1], 0.1) + Vector3(0, 0.1, 0.004)
		var b1: Vector3 = q[0].lerp(q[1], 0.95) + Vector3(0, 0.1, 0.004)
		Garage.face(h, [b0, b1, b1 + Vector3(0, 0.07, -0.002), b0 + Vector3(0, 0.07, -0.002)], Garage.TRIM, Vector3(0, 0, 1))
		h.rod(Vector3(s * 0.2, 0.68, 0.24), Vector3(s * 0.1, 0.7, 0.06), 0.014, "4d4f49", 1.0, 5)
	_head = h.mesh(Geo.Paint.VEHICLE)
	_mat = Garage.material([Garage.colour("b8862f"), Garage.colour("23252a"), Vector4(0.22, 0.2, 0.1, 0.04), 5.0])


static func build(gun: Node3D) -> Node3D:
	if _base == null:
		_draw()
	var root := Node3D.new()
	var base := MeshInstance3D.new()
	base.mesh = _base
	base.material_override = _mat
	root.add_child(base)
	var head := Node3D.new()
	head.name = "head"
	root.add_child(head)
	var m := MeshInstance3D.new()
	m.mesh = _head
	m.material_override = _mat
	head.add_child(m)
	gun.position = Vector3(0, 0.84, 0.16)
	head.add_child(gun)
	return root
