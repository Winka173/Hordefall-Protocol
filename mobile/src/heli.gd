class_name Heli
extends Rig
## The infected helicopter. The machine itself is the one drawn by old/heli_model.gd: one table of cross sections
## gives skin, panel lines and the burnt wreck. What grew on it is drawn here on that same table (Old.pt, Old.out),
## so the flesh sits on the metal instead of floating near it. Nothing here comes from a model file.
## Forward is +Z, one unit is one metre of the real machine; battle.gd scales the whole rig.

const GUNSHIP := 2      # its livery in old/heli_model.gd
const MEAT := Color(0.57, 0.33, 0.31)
const RAW := Color(0.77, 0.53, 0.47)
const DEEP := Color(0.39, 0.21, 0.23)
const BONE := Color(0.84, 0.79, 0.67)
const SAC := Color(1.0, 0.72, 0.22, 0.45)
const SACS := [Vector3(0.0, 1.42, 0.62), Vector3(0.0, 1.82, -1.25), Vector3(0.0, 1.6, -2.15), Vector3(0.0, 1.12, -3.3)]
const SAC_R := [0.5, 0.58, 0.5, 0.44]

static var _old: GDScript
static var _flesh: ArrayMesh
static var _sac := {}
static var _arm := {}
static var _bone_blade: ArrayMesh
static var _skin: ShaderMaterial
static var _coat: ShaderMaterial

var body: Node3D
var rotor: Node3D
var fan: Node3D
var disc: MeshInstance3D
var shade: MeshInstance3D
var sacs: Array = []
var arms: Array = []
var spin := 1.0             # 1 = full speed, 0 = stands still
var bank := Vector2.ZERO    # lean: x sideways, y nose down
var t := 0.0


## Smooth bodies: rings of points joined with shared corners, so the light rolls over them.
class Goo:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var ix := PackedInt32Array()

	func lump(p: Vector3, r: Vector3, col: Color, tip: Color, rough := 0.16, seed := 0.0, seg := 9, rows := 6, turn := Basis.IDENTITY) -> void:
		var base := v.size()
		for j in rows + 1:
			var a := PI * j / rows
			for i in seg:
				var b := TAU * i / seg
				var d := Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
				var w := 1.0 + rough * sin(d.x * 4.1 + seed * 3.7) * cos(d.z * 3.7 + seed) + rough * 0.6 * sin(d.y * 7.0 + d.x * 5.0 + seed * 2.0)
				v.append(p + turn * (d * r * w))
				n.append((turn * (d / r)).normalized())
				c.append(col.lerp(tip, clampf(d.y * 0.5 + 0.5, 0.0, 1.0)))
		_skin_rows(base, rows, seg)

	func tube(pts: Array, rad: Array, col: Color, tip: Color, seg := 7) -> void:
		var base := v.size()
		var side := Vector3.RIGHT
		for j in pts.size():
			var fw: Vector3 = (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized()
			side = (side - fw * side.dot(fw))
			if side.length() < 0.05:
				side = fw.cross(Vector3.UP)
			side = side.normalized()
			var up := side.cross(fw)
			for i in seg:
				var b := TAU * i / seg
				var d := side * cos(b) + up * sin(b)
				v.append(pts[j] + d * rad[j])
				n.append(d)
				c.append(col.lerp(tip, float(j) / (pts.size() - 1)))
		_skin_rows(base, pts.size() - 1, seg, true)

	func _skin_rows(base: int, rows: int, seg: int, other := false) -> void:
		for j in rows:
			for i in seg:
				var a := base + j * seg + i
				var b := base + j * seg + (i + 1) % seg
				for k in ([a, b, a + seg, b, b + seg, a + seg] if other else [a, a + seg, b, b, a + seg, b + seg]):
					ix.append(k)

	func mesh() -> ArrayMesh:
		var d := []
		d.resize(Mesh.ARRAY_MAX)
		d[Mesh.ARRAY_VERTEX] = v
		d[Mesh.ARRAY_NORMAL] = n
		d[Mesh.ARRAY_COLOR] = c
		d[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, d)
		return m


## The machine's own script. It pulls in much of the earlier game, so it is read when the first one is built and not
## when the menu opens.
static func old() -> GDScript:
	if _old == null:
		_old = load("res://old/heli_model.gd")
	return _old


static func skin() -> ShaderMaterial:
	if _skin == null:
		_skin = ShaderMaterial.new()
		_skin.shader = load("res://shaders/flesh.gdshader")
	return _skin


static func coat() -> ShaderMaterial:
	if _coat == null:
		_coat = old().paint(GUNSHIP, 1).duplicate()
		var g := ShaderMaterial.new()
		g.shader = load("res://shaders/glaze.gdshader")
		_coat.next_pass = g
	return _coat


## Builds every mesh once; called while a stage with this boss loads, so nothing is built in the fight.
static func warm() -> void:
	for p: String in ["hull", "rotor", "fan", "wreck", "boom", "turbine", "cowling", "skid", "blade"]:
		old().mesh(p, GUNSHIP, true)
	flesh_mesh()
	bone_blade()
	for i in SACS.size():
		sac_mesh(i)
	for i in 6:
		arm_mesh(i)


## The growth that does not move: a mouth where the windscreen was, eyes over it, a hump along the engine deck,
## roots down the flanks and round the tail.
static func flesh_mesh() -> ArrayMesh:
	if _flesh:
		return _flesh
	var g := Goo.new()
	# the throat, and the lips around it: a ring that follows the skin of the nose
	g.lump(Vector3(0, -0.02, 2.28), Vector3(0.66, 0.5, 0.5), Color(0.08, 0.01, 0.02), Color(0.16, 0.02, 0.03), 0.04, 1.0, 10, 6)
	var lips := []
	var fat := []
	for i in 15:
		var a := TAU * i / 14.0
		lips.append(Vector3(cos(a) * 0.8, 0.02 + sin(a) * 0.56, 2.42 - sin(a) * 0.5))
		fat.append(0.17 + 0.05 * sin(i * 2.3))
	g.tube(lips, fat, MEAT, MEAT, 8)
	for i in 18:
		var a := TAU * (i + 0.5) / 18.0
		var up := sin(a) > 0.0
		var root := Vector3(cos(a) * 0.7, 0.02 + sin(a) * 0.47, 2.52 - sin(a) * 0.5)
		var long := (0.42 if up else 0.34) * (0.75 + 0.35 * absf(sin(i * 2.7)))
		var tip := root + Vector3(-cos(a) * 0.26, -sin(a) * long, 0.24)
		g.tube([root, root.lerp(tip, 0.5) + Vector3(0, 0, 0.07), tip], [0.085, 0.055, 0.006], BONE.darkened(0.25), BONE, 5)
	# eyes: one large, the rest where there was room
	for e: Array in [[Vector3(0.36, 0.92, 1.52), 0.3], [Vector3(-0.38, 0.9, 1.62), 0.22], [Vector3(-0.02, 1.06, 1.3), 0.17], [Vector3(0.8, 0.58, 1.62), 0.16], [Vector3(-0.8, 0.52, 1.72), 0.19]]:
		var p: Vector3 = e[0]
		var r: float = e[1]
		var look := (Vector3(p.x * 0.5, 0.55, 1.0)).normalized()
		g.lump(p - look * r * 0.35, Vector3.ONE * r * 1.35, DEEP, RAW, 0.1, p.x * 9.0, 9, 6)
		g.lump(p + look * r * 0.35, Vector3.ONE * r, Color(0.93, 0.86, 0.62), Color(0.96, 0.9, 0.7), 0.0, 0.0, 10, 6)
		g.lump(p + look * r * 0.98, Vector3.ONE * r * 0.44, Color(1.0, 0.32, 0.03, 0.4), Color(1.0, 0.42, 0.05, 0.4), 0.0, 0.0, 8, 5)
		g.lump(p + look * r * 1.32, Vector3.ONE * r * 0.2, Color(0.03, 0.0, 0.0), Color(0.03, 0.0, 0.0), 0.0, 0.0, 6, 4)
	# the hump over the roof and the engine, lower toward the tail; a row of spines stands in it
	for i in 9:
		var z := 0.95 - i * 0.44
		var s := 0.66 - 0.032 * i
		for side: float in [-1.0, 1.0]:
			g.lump(Vector3(side * (0.34 + 0.06 * sin(i * 1.9)), 0.92 - 0.02 * i, z + side * 0.1), Vector3(s * 0.72, s * 0.5, 0.42), MEAT.lerp(DEEP, 0.35 + 0.3 * sin(i * 2.1 + side)), RAW, 0.2, i * 1.3 + side)
	for i in 7:
		for side: float in [-1.0, 1.0]:
			var z := 0.35 - i * 0.55
			var root := Vector3(side * 0.56, 1.0 - 0.02 * i, z)
			g.tube([root, root + Vector3(side * 0.26, 0.34, -0.08), root + Vector3(side * 0.3, 0.66 - 0.04 * i, -0.34)], [0.09, 0.06, 0.008], BONE.darkened(0.35), BONE, 5)
	# roots: thick ones run down the flanks from the hump, on the skin itself
	for side: float in [-1.0, 1.0]:
		for i in 8:
			var z0 := 1.2 - i * 0.44
			var pts := []
			var rad := []
			for j in 7:
				var k := 5.6 - j * 0.72
				var z := clampf(z0 + 0.16 * sin(j * 1.3 + i * 2.0) - 0.05 * j, -2.5, 2.6)
				pts.append(old().pt(z, k, side) + old().out(z, k, side) * 0.03)
				rad.append(0.13 * (1.0 - j / 7.5) * (0.8 + 0.35 * absf(sin(i * 1.7))))
			g.tube(pts, rad, MEAT, DEEP, 6)
		for i in 7:
			var z := 1.35 - i * 0.6
			var k := 2.0 + 1.5 * absf(sin(i * 2.4 + side))
			g.lump(old().pt(z, k, side), Vector3(0.2, 0.27, 0.32) * (0.8 + 0.5 * absf(sin(i * 3.1 + side))), DEEP, MEAT.lerp(RAW, 0.5), 0.22, i + side * 2.0, 8, 5)
	# the tail: two strands wound round the boom, knots on the way, a claw at the fin
	for s in 2:
		var pts := []
		var rad := []
		for j in 22:
			var z := -2.3 - j * 0.235
			var u := (z + 2.4) / -5.0
			var a := j * 0.62 + s * PI
			var r := lerpf(0.5, 0.17, u) + 0.03
			pts.append(Vector3(cos(a) * r, lerpf(0.2, 0.86, u) + sin(a) * r, z))
			rad.append(lerpf(0.17, 0.06, u))
		g.tube(pts, rad, MEAT, RAW.darkened(0.15), 6)
	for i in 5:
		var z := -2.9 - i * 0.95
		var u := (z + 2.4) / -5.0
		g.lump(Vector3(0.16 * sin(i * 2.0), lerpf(0.2, 0.86, u) + lerpf(0.42, 0.14, u), z), Vector3(0.3, 0.24, 0.36) * (1.0 - 0.1 * i), DEEP, RAW, 0.2, i * 2.2, 8, 5)
	for i in 5:
		var a := -0.9 + i * 0.45
		var root := Vector3(0, 1.3 + i * 0.28, -7.6 - i * 0.06)
		g.tube([root, root + Vector3(0.1 * sin(a), 0.16, -0.5), root + Vector3(0.14 * sin(a), 0.02, -0.95)], [0.1, 0.07, 0.008], BONE.darkened(0.4), BONE, 5)
	# ribs close the open starboard door
	for i in 5:
		var z := -1.05 + i * 0.28
		var a: Vector3 = old().pt(z, 4.4, -1.0)
		var b: Vector3 = old().pt(z, 1.6, -1.0)
		g.tube([a, a.lerp(b, 0.5) + Vector3(-0.2, 0, 0), b + Vector3(0.1, 0.1, 0)], [0.07, 0.06, 0.02], BONE.darkened(0.3), BONE, 5)
	_flesh = g.mesh()
	return _flesh


static func sac_mesh(i: int) -> ArrayMesh:
	if not _sac.has(i):
		var g := Goo.new()
		var r: float = SAC_R[i]
		g.lump(Vector3.ZERO, Vector3(r, r * 0.95, r * 1.05), Color(0.62, 0.16, 0.08, 0.9), SAC, 0.08, i * 1.7, 12, 8)
		for j in 5:
			var a := TAU * j / 5.0 + i
			var d := Vector3(cos(a), 0, sin(a))
			g.tube([d * r * 0.95 + Vector3(0, -r * 0.5, 0), d * r * 0.98 + Vector3(0, r * 0.15, 0), d * r * 0.55 + Vector3(0, r * 0.85, 0)], [0.07, 0.05, 0.01], DEEP, MEAT, 5)
		_sac[i] = g.mesh()
	return _sac[i]


## A limb that hangs from the belly; it swings on its own node.
static func arm_mesh(i: int) -> ArrayMesh:
	if not _arm.has(i):
		var g := Goo.new()
		var long := 1.3 + 0.55 * absf(sin(i * 1.9))
		var pts := []
		var rad := []
		for j in 8:
			var u := j / 7.0
			pts.append(Vector3(0.14 * sin(u * 5.0 + i), -u * long, -0.34 * u * u + 0.12 * sin(u * 4.0 + i * 2.0)))
			rad.append(lerpf(0.13, 0.045, u))
		g.tube(pts, rad, MEAT, RAW, 6)
		var e: Vector3 = pts[7]
		for j in 3:
			var a := TAU * j / 3.0 + i
			g.tube([e, e + Vector3(cos(a) * 0.14, -0.12, sin(a) * 0.14), e + Vector3(cos(a) * 0.1, -0.32, sin(a) * 0.1)], [0.05, 0.04, 0.005], BONE.darkened(0.3), BONE, 4)
		_arm[i] = g.mesh()
	return _arm[i]


## Sinew over the rotor hub and a hooked bone grown out of each blade tip.
static func bone_blade() -> ArrayMesh:
	if _bone_blade == null:
		var g := Goo.new()
		g.lump(Vector3(0, 0.1, 0), Vector3(0.42, 0.24, 0.42), DEEP, RAW, 0.2, 3.0, 9, 5)
		for j in 4:
			var b := Basis(Vector3.UP, j * PI * 0.5)
			g.tube([b * Vector3(0.05, 0.08, 0.2), b * Vector3(-0.1, 0.1, 1.0), b * Vector3(0.1, 0.06, 1.9)], [0.13, 0.09, 0.02], MEAT, RAW, 5)
			g.tube([b * Vector3(0, -0.06, 4.5), b * Vector3(-0.12, -0.1, 5.5), b * Vector3(0.28, -0.16, 6.5)], [0.1, 0.16, 0.01], BONE.darkened(0.3), BONE, 5)
		_bone_blade = g.mesh()
	return _bone_blade


static func build() -> Heli:
	var r := Heli.new()
	r.model = "boss_gunship"
	r.ap = AnimationPlayer.new()
	r.add_child(r.ap)
	r.body = Node3D.new()
	r.add_child(r.body)
	r._metal("hull", r.body)
	r.rotor = Node3D.new()
	r.rotor.position = Vector3(0, 2.0, -0.2)
	r.body.add_child(r.rotor)
	r._metal("rotor", r.rotor)
	r._meat(bone_blade(), r.rotor)
	r.fan = Node3D.new()
	r.fan.position = Vector3(-0.39, 2.11, -7.61)
	r.fan.rotation.z = PI * 0.5
	r.body.add_child(r.fan)
	r._metal("fan", r.fan)
	r._meat(flesh_mesh(), r.body)
	for i in SACS.size():
		var s := r._meat(sac_mesh(i), r.body)
		s.position = SACS[i]
		r.sacs.append(s)
	for i in 6:
		var a := r._meat(arm_mesh(i), r.body)
		a.position = Vector3((-0.55 if i % 2 else 0.55) + 0.1 * sin(i * 2.0), -0.95, 1.5 - i * 0.62)
		r.arms.append(a)
	# the blades at speed are a pale disc; under the machine lies its shadow, which is where it really is
	r.disc = _plate(6.3, Color.BLACK)
	r.disc.material_override = _soft("ALBEDO=vec3(0.16,0.13,0.12); float d=length(p.xz); ALPHA=0.26*smoothstep(0.6,2.0,d)*(1.0-smoothstep(5.2,6.3,d))*(0.75+0.25*sin(atan(p.x,p.z)*4.0+TIME*50.0));")
	r.disc.position = Vector3(0, 2.02, -0.2)
	r.body.add_child(r.disc)
	r.shade = _plate(5.0, Color.BLACK)
	r.shade.material_override = _soft("ALBEDO=vec3(0.02,0.0,0.03); ALPHA=0.62*smoothstep(5.0,0.8,length(p.xz));")
	r.shade.top_level = true
	r.add_child(r.shade)
	return r


func _metal(part: String, to: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = old().mesh(part, GUNSHIP, true)
	m.material_override = coat()
	to.add_child(m)
	meshes.append(m)
	return m


func _meat(mesh: ArrayMesh, to: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = skin()
	to.add_child(m)
	meshes.append(m)
	return m


static func _soft(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled; varying vec3 p; void vertex(){p=VERTEX;} void fragment(){%s}" % code
	return m


static func _plate(r: float, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = 0.02
	c.radial_segments = 32
	c.rings = 1
	m.mesh = c
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.albedo_color = col
	s.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## ground: height of the ground under it, so the shadow lies there and not in the air
func pose(dt: float, ground: float) -> void:
	t += dt
	rotor.rotation.y -= dt * (2.0 + 26.0 * spin) * (1.0 if spin > 0.02 else 0.0)
	fan.rotate_object_local(Vector3.UP, dt * 40.0 * spin)
	disc.visible = spin > 0.45
	body.rotation = Vector3(bank.y + 0.03 * sin(t * 1.7), 0, bank.x + 0.04 * sin(t * 1.3))
	for i in arms.size():
		arms[i].rotation = Vector3(0.35 * sin(t * 2.1 + i * 1.4) + bank.y * 0.8, 0, 0.28 * sin(t * 1.6 + i * 2.2))
	var h := global_position.y - ground
	shade.global_transform = Transform3D(Basis.from_scale(Vector3(scale.x, 1.0, scale.z) * (1.0 - clampf(h * 0.05, 0.0, 0.3))), Vector3(global_position.x, ground + 0.06, global_position.z))


func burst(i: int) -> void:
	if i >= 0 and i < sacs.size():
		sacs[i].visible = false


## Where sac i sits in the world.
func sac_at(i: int) -> Vector3:
	return body.global_transform * (SACS[clampi(i, 0, 3)] as Vector3)


## What stays on the ground: the burnt frame and the pieces thrown clear. They fly, turn, bounce once and lie still.
class Wreck:
	extends Node3D
	var loose: Array = []
	var size := 1.0

	func _process(dt: float) -> void:
		var moving := false
		for p: Dictionary in loose:
			if p.still:
				continue
			moving = true
			p.vel.y -= 15.0 * dt
			var n: Node3D = p.node
			n.position += p.vel * dt
			n.rotate(p.axis, p.spin * dt)
			if n.position.y < p.low and p.vel.y < 0.0:
				n.position.y = p.low
				if p.vel.y > -2.5:
					p.still = true
				else:
					p.vel = Vector3(p.vel.x * 0.5, -p.vel.y * 0.34, p.vel.z * 0.5)
					p.spin *= 0.45
		if not moving:
			set_process(false)


static func crash(parent: Node3D, at: Vector3, yaw: float, size: float) -> Wreck:
	var w := Wreck.new()
	w.size = size
	parent.add_child(w)
	w.position = at
	w.rotation.y = yaw
	w.scale = Vector3.ONE * size
	var frame := old().place(w, "wreck", GUNSHIP, 2, true) as MeshInstance3D
	frame.position = Vector3(0, 1.02, 0)
	frame.rotation = Vector3(0.05, 0, 0.16)
	# burnt flesh still on the nose and the roof
	var g := Goo.new()
	for i in 9:
		var side := -1.0 if i % 2 else 1.0
		var z := 2.3 - i * 0.5
		g.lump(old().pt(z, 3.2 + 1.8 * absf(sin(i * 1.3)), side), Vector3(0.34, 0.26, 0.36), Color(0.07, 0.03, 0.03), Color(0.24, 0.07, 0.06), 0.3, i * 1.1, 8, 5)
	var m := MeshInstance3D.new()
	m.mesh = g.mesh()
	m.material_override = skin()
	frame.add_child(m)
	# piece, where it starts, how high its middle lies when it has come to rest
	for p: Array in [["boom", Vector3(0, 1.6, -4.9), 0.5], ["turbine", Vector3(-0.64, 2.2, -1.3), 0.4], ["cowling", Vector3(0, 2.2, -0.3), 0.3], ["skid", Vector3(-1.2, 0.2, 0), 0.14], ["skid", Vector3(1.2, 0.2, 0), 0.14],
			["blade", Vector3(1.9, 3.0, -0.2), 0.1], ["blade", Vector3(-1.9, 3.0, -0.2), 0.1], ["blade", Vector3(0, 3.0, -2.1), 0.1], ["fan", Vector3(-0.4, 3.0, -7.6), 0.16]]:
		var n := old().place(w, p[0], GUNSHIP, 1, true) as Node3D
		n.position = p[1]
		n.rotation = Vector3(randf_range(-0.4, 0.4), randf() * TAU, 0) if p[0] != "boom" else Vector3.ZERO
		var away: Vector3 = (p[1] * Vector3(1, 0, 1) + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8))).normalized()
		var fast := 2.4 if p[0] == "boom" else randf_range(4.5, 8.5)
		# a long flat piece turns about the upright only, so it comes to rest lying down
		var flat: bool = p[0] in ["boom", "blade", "skid", "fan", "cowling"]
		w.loose.append({"node": n, "vel": away * fast + Vector3(0, 3.0 if p[0] == "boom" else randf_range(6.0, 10.0), 0), "low": p[2], "still": false,
			"axis": Vector3.UP if flat else Vector3(randf_range(-1, 1), 1, randf_range(-1, 1)).normalized(), "spin": randf_range(1.0, 1.8) if p[0] == "boom" else randf_range(5.0, 12.0) * (1.0 if randf() < 0.5 else -1.0)})
	return w
