class_name Shield
## The trooper's riot shield, drawn by code with the same kit as the helicopter (old/geometry.gd): one curved section
## gives the plate, the rim, the window and the straps, so everything follows the bend.
## It stands on its middle, the outside faces +Z.

const W := 0.29            # half width, measured along the bend
const H := 0.47            # half height
const R := 0.42            # radius of the bend

static var Garage: GDScript      # old/garage.gd, read when the first shield is drawn
static var _mesh: ArrayMesh
static var _mat: ShaderMaterial


## A point of the plate: u across (-1..1), v up (-1..1), out = distance in front of it. The corners are cut.
static func at(u: float, v: float, out := 0.0) -> Vector3:
	var a := u * W / R
	return Vector3(sin(a) * (R + out), v * H, cos(a) * (R + out) - R)


static func _half(v: float) -> float:       # how far the plate reaches sideways at this height
	return 1.0 - 0.34 * smoothstep(0.80, 1.0, absf(v))


static func _patch(g, u0: float, u1: float, v0: float, v1: float, out: float, tint, cols := 1) -> void:
	for i in cols:
		var a := lerpf(u0, u1, float(i) / cols)
		var b := lerpf(u0, u1, float(i + 1) / cols)
		var n := Vector3(sin((a + b) * 0.5 * W / R), 0, cos((a + b) * 0.5 * W / R))
		Garage.face(g, [at(a * _half(v0), v0, out), at(b * _half(v0), v0, out), at(b * _half(v1), v1, out), at(a * _half(v1), v1, out)], tint, n * signf(out + 0.001))


static func build() -> Node3D:
	if _mesh == null:
		var Geo: GDScript = load("res://old/geometry.gd")
		Garage = load("res://old/garage.gd")
		var g = Geo.new()
		var rows := [-1.0, -0.9, -0.8, -0.3, 0.28, 0.72, 0.8, 0.9, 1.0]
		for j in rows.size() - 1:
			var v0: float = rows[j]
			var v1: float = rows[j + 1]
			var window := j == 4
			for i in 8:
				var a := -1.0 + i * 0.25
				if window and i > 0 and i < 7:
					continue
				_patch(g, a, a + 0.25, v0, v1, 0.014, Garage.COAT)
				_patch(g, a, a + 0.25, v0, v1, -0.014, "2a2d2c")
		# the window: thick glass in a bolted frame, cracked where something hit it
		_patch(g, -0.75, 0.75, 0.28, 0.72, 0.006, "5d7f8b", 6)
		_patch(g, -0.75, 0.75, 0.28, 0.72, -0.006, "39525c", 6)
		for v: float in [0.28, 0.72]:
			for i in 6:
				g.rod(at(-0.75 + i * 0.25, v, 0.014), at(-0.5 + i * 0.25, v, 0.014), 0.016, "34373a", 1.0, 6)
		for u: float in [-0.75, 0.75]:
			g.rod(at(u, 0.28, 0.014), at(u, 0.72, 0.014), 0.016, "34373a", 1.0, 6)
		for i in 7:
			for v: float in [0.24, 0.76]:
				g.rod(at(-0.75 + i * 0.25, v, 0.012), at(-0.75 + i * 0.25, v, 0.026), 0.011, "a9aaa2", 0.7, 6)
		var hit := Vector2(0.32, 0.55)
		for i in 9:
			var a := i * TAU / 9.0 + 0.3
			var far := 0.10 + 0.13 * absf(sin(i * 2.3))
			g.rod(at(hit.x, hit.y, 0.008), at(clampf(hit.x + cos(a) * far * 1.5, -0.74, 0.74), clampf(hit.y + sin(a) * far, 0.29, 0.71), 0.008), 0.0022, "d7e6ea", 0.4, 3)
		# rim: a rubber lip all the way round
		var edge := []
		for v: float in rows:
			edge.append(Vector2(_half(v), v))
		for i in range(1, 8):
			edge.append(Vector2(_half(1.0) * (1.0 - i * 0.25), 1.0))
		for j in range(rows.size() - 1, -1, -1):
			edge.append(Vector2(-_half(rows[j]), rows[j]))
		for i in range(1, 8):
			edge.append(Vector2(-_half(1.0) * (1.0 - i * 0.25), -1.0))
		for i in edge.size():
			var a: Vector2 = edge[i]
			var b: Vector2 = edge[(i + 1) % edge.size()]
			g.rod(at(a.x, a.y), at(b.x, b.y), 0.019, "26282a", 1.0, 6)
		# the band of the unit, two ribs, patches over old holes
		_patch(g, -1.0, 1.0, 0.02, 0.16, 0.019, Garage.TRIM, 8)
		for v: float in [-0.34, -0.66]:
			for i in 7:
				g.rod(at(-0.86 + i * 0.246, v, 0.016), at(-0.614 + i * 0.246, v, 0.016), 0.012, Garage.DEEP, 1.0, 6)
		for q: Array in [[-0.45, -0.16, 0.2, "6d6a64"], [0.5, -0.5, 0.17, "7b4a30"]]:
			_patch(g, q[0] - q[2], q[0] + q[2], q[1] - 0.11, q[1] + 0.11, 0.021, q[3], 2)
			for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var p := Vector2(q[0] + c.x * q[2] * 0.75, q[1] + c.y * 0.075)
				g.rod(at(p.x, p.y, 0.02), at(p.x, p.y, 0.029), 0.008, "a9aaa2", 0.7, 5)
		# dents and bullet marks: dark pit, bright lip
		for i in 11:
			var u := sin(i * 2.9) * 0.82
			var v := -0.82 + fmod(i * 0.37, 1.0) * 0.95
			g.rod(at(u, v, 0.012), at(u, v, 0.0175), 0.017, "8e897b", 0.8, 7)
			g.rod(at(u, v, 0.014), at(u, v, 0.0185), 0.009, "1b1a19", 0.9, 6)
		# behind: the arm plate, two straps and the handle
		g.box(at(0, -0.02, -0.03), Vector3(0.2, 0.26, 0.02), "4a3f33")
		for v: float in [0.1, -0.16]:
			for i in 4:
				var a := PI * i / 4.0
				var b := PI * (i + 1) / 4.0
				g.rod(Vector3(cos(a) * 0.075, v * H, -0.05 - sin(a) * 0.07), Vector3(cos(b) * 0.075, v * H, -0.05 - sin(b) * 0.07), 0.014, "3b2f26", 1.0, 5)
		_mesh = g.mesh(Geo.Paint.VEHICLE)
		_mat = Garage.material([Garage.colour("35486f"), Garage.colour("d9d4c4"), Vector4(0.25, 0.22, 0.12, 0.05), 2.0])
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh
	mi.material_override = _mat
	root.add_child(mi)
	return root
