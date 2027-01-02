class_name Fx
extends Node3D
## Effects of a fight: two multimeshes of quads (facing the camera, lying on the ground), ribbons for
## tracers and lightning, a few flash lights, camera shake. Everything is pooled.

signal text(pos: Vector3, s: String, col: Color, size: int)
signal number(pos: Vector3, amount: float, col: Color, tier: int)    # a damage number: tier 0 light, 1 solid, 2 heavy

const SH := preload("res://shaders/fx.gdshader")
const BOLT := preload("res://shaders/bolt.gdshader")
const MAXP := 900
const DRY := Color(0.17, 0.075, 0.07, 0.5)     # what blood on the road turns to
const MAXS := 640       # blood that stays on the ground; the oldest marks give way
enum K { GLOW, RING, STREAK, SMOKE, FLAME, SHARD, BLOB, STAR, CRACKLE, DISC, TELEGRAPH, SPLAT }

class P:
	var pos: Vector3
	var vel: Vector3
	var s0: float
	var s1: float
	var life: float
	var t: float
	var col: Color
	var kind: int
	var seed: float
	var add: float
	var flat: bool
	var rot: float
	var spin: float
	var grav: float
	var drag: float
	var stretch: float
	var mark: float      # size of the stain a falling drop leaves where it lands, 0 for none

var cam: Camera3D
var shake := 0.0
var low := false
var _parts: Array[P] = []
var _pool: Array[P] = []
var _bill: MultiMesh
var _flat: MultiMesh
var _stains: MultiMesh
var _stain_i := 0
var _stain_n := 0
var _wet: Array = []         # fresh marks that still have to dry: [index, age, colour]
var hero := Vector3.ZERO      # smoke thins out in front of this point
var _spread: Array = []      # pools still spreading: [index, pos, rot, from, to, t, life, col, stretch, seed]
var _blood_left := 60.0      # drops that may still be thrown this moment, so rapid fire cannot choke the pool
var ground: Callable         # height of the ground under a point, where it is not flat
var _im: ImmediateMesh
var _bolts: Array = []
var _lights: Array = []
var _light_i := 0


func _ready() -> void:
	var n := FastNoiseLite.new()
	n.frequency = 0.02
	n.fractal_octaves = 3
	var nt := NoiseTexture2D.new()
	nt.width = 128
	nt.height = 128
	nt.seamless = true
	nt.noise = n
	var mat := ShaderMaterial.new()
	mat.shader = SH
	mat.set_shader_parameter("noise", nt)
	_stains = _mm(mat)     # first, so that pools and rings are drawn over the blood
	_bill = _mm(mat)
	_flat = _mm(mat)
	_im = ImmediateMesh.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _im
	var bm := ShaderMaterial.new()
	bm.shader = BOLT
	mi.material_override = bm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 500.0
	add_child(mi)
	for i in 4:
		var l := OmniLight3D.new()
		l.light_energy = 0.0
		l.omni_range = 7.0
		l.shadow_enabled = false
		add_child(l)
		_lights.append({"l": l, "t": 0.0, "life": 0.1, "e": 0.0})


func _mm(mat: Material) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = MAXP
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-500, -10, -500), Vector3(1000, 60, 1000))
	add_child(mi)
	return mm


func puff(kind: int, pos: Vector3, vel: Vector3, s0: float, s1: float, life: float, col: Color, add := 1.0,
		flat := false, grav := 0.0, drag := 0.0, rot := NAN, spin := 0.0, stretch := 1.0) -> P:
	if _parts.size() >= MAXP:
		return null
	var p: P = _pool.pop_back() if not _pool.is_empty() else P.new()
	p.kind = kind; p.pos = pos; p.vel = vel; p.s0 = s0; p.s1 = s1; p.life = life; p.t = 0.0; p.col = col
	p.add = add; p.flat = flat; p.grav = grav; p.drag = drag; p.seed = randf()
	p.rot = randf() * TAU if is_nan(rot) else rot
	p.spin = spin; p.stretch = stretch; p.mark = 0.0
	_parts.append(p)
	return p


func _process(dt: float) -> void:
	var cb := cam.basis if cam else Basis()    # the camera's turn inside the battle's own frame
	var bi := 0
	var fi := 0
	var i := 0
	while i < _parts.size():
		var p := _parts[i]
		p.t += dt
		if p.t >= p.life:
			_pool.append(p)
			_parts[i] = _parts[-1]
			_parts.pop_back()
			continue
		i += 1
		p.vel.y -= p.grav * dt
		if p.drag > 0.0:
			p.vel *= maxf(0.0, 1.0 - p.drag * dt)
		p.pos += p.vel * dt
		if p.grav > 0.0:
			var fl := _floor(p.pos) + 0.06
			if p.pos.y < fl:
				p.pos.y = fl
				p.vel = Vector3.ZERO
				if p.mark > 0.0:
					stain(p.pos, p.mark, p.col)
					p.mark = 0.0
					p.t = maxf(p.t, p.life - 0.08)
		p.rot += p.spin * dt
		var k := p.t / p.life
		var e := 1.0 - (1.0 - k) * (1.0 - k)
		var s := lerpf(p.s0, p.s1, e)
		var b: Basis
		if p.flat:
			var c := cos(p.rot)
			var sn := sin(p.rot)
			b = Basis(Vector3(c, 0, -sn) * s * p.stretch, Vector3(sn, 0, c) * s, Vector3(0, 1, 0))
		else:
			b = (cb * Basis(Vector3(0, 0, 1), p.rot)).scaled_local(Vector3(s * p.stretch, s, s))
		var cu := Color(k, p.kind, k if p.kind == K.TELEGRAPH else p.seed, p.add)
		if p.flat:
			_flat.set_instance_transform(fi, Transform3D(b, p.pos))
			_flat.set_instance_color(fi, p.col)
			_flat.set_instance_custom_data(fi, cu)
			fi += 1
		else:
			_bill.set_instance_transform(bi, Transform3D(b, p.pos))
			_bill.set_instance_color(bi, _clear(p, s) if p.kind == K.SMOKE else p.col)
			_bill.set_instance_custom_data(bi, cu)
			bi += 1
	_bill.visible_instance_count = bi
	_flat.visible_instance_count = fi
	_dry(dt)
	_blood_left = minf(70.0, _blood_left + dt * 260.0)
	var gi := 0
	while gi < _spread.size():
		var g: Array = _spread[gi]
		g[5] = float(g[5]) + dt
		var gk := minf(1.0, float(g[5]) / float(g[6]))
		_put_stain(g[0], g[1], g[2], lerpf(g[3], g[4], 1.0 - (1.0 - gk) * (1.0 - gk)), g[8], g[7], g[9])
		if gk >= 1.0:
			_spread.remove_at(gi)
		else:
			gi += 1
	for L: Dictionary in _lights:
		if L.t < L.life:
			L.t += dt
			L.l.light_energy = L.e * maxf(0.0, 1.0 - L.t / L.life)
	shake = maxf(0.0, shake - dt * 2.6)
	_ribbons(dt)


## Smoke on the line between the camera and the hero lets him be seen.
func _clear(p: P, size: float) -> Color:
	var d := Vector2(p.pos.x - hero.x, p.pos.z - (p.pos.y - hero.y - 1.0) * 0.84 - hero.z).length()
	return Color(p.col, p.col.a * clampf((d - 0.5) / (1.0 + size * 0.55), 0.10, 1.0))


## Blood shines for a moment, then dries to a dull mark, so the road stays quieter than the ones who walk on it.
func _dry(dt: float) -> void:
	var i := 0
	while i < _wet.size():
		var w: Array = _wet[i]
		w[1] = float(w[1]) + dt
		var k := clampf((float(w[1]) - 1.2) / 3.0, 0.0, 1.0)
		if k > 0.0 and (k >= 1.0 or (i + Engine.get_process_frames()) % 6 == 0):
			var c: Color = w[2]
			var red: bool = c.r > c.g * 1.6
			_stains.set_instance_color(w[0], c.lerp(DRY if red else Color(c.r * 0.5, c.g * 0.5, c.b * 0.5, c.a * 0.55), k))
		if k >= 1.0:
			_wet[i] = _wet[-1]
			_wet.pop_back()
		else:
			i += 1


# ------------------------------------------------------------------ ribbons
var _tracers: Array = []
var _slashes: Array = []


## a bullet streak for this frame only
func tracer(a: Vector3, b: Vector3, col: Color, w := 0.09) -> void:
	_tracers.append([a, b, col, w])


## The wide crescent a blade leaves: round `c`, from angle a0 to a1 (0 looks along +z, growing towards +x), outer
## radius r, band width w. It sweeps out in the first third of its life, then hangs and fades. tilt lifts one end.
func slash(c: Vector3, a0: float, a1: float, r: float, w: float, col: Color, life := 0.26, tilt := 0.0, with: Node3D = null) -> void:
	# `with`: the one who cuts; the trail stays round them while they move
	_slashes.append({"with": with, "off": c - with.position if with else Vector3.ZERO, "c": c, "a0": a0, "a1": a1, "r": r, "w": w, "col": col, "life": life, "t": 0.0, "tilt": tilt})


func _slash_draw(s: Dictionary) -> void:
	var k: float = float(s.t) / float(s.life)
	var head := minf(1.0, k / 0.32)
	var col: Color = s.col
	col.a = 1.0 - smoothstep(0.3, 1.0, k)
	var a0: float = s.a0
	var span: float = (float(s.a1) - a0) * head
	var n := clampi(int(absf(span) / 0.13), 6, 44)
	var c: Vector3 = (s.with as Node3D).position + (s.off as Vector3) if is_instance_valid(s.with) else s.c
	var r: float = s.r
	var pin := Vector3.ZERO
	var pout := Vector3.ZERO
	for i in n + 1:
		var v := float(i) / n
		var ang := a0 + span * v
		var d := Vector3(sin(ang), 0, cos(ang))
		var y := sin((v - 0.5) * absf(span)) * r * float(s.tilt)
		var tw := pow(sin(PI * clampf(v * 0.96 + 0.02, 0.0, 1.0)), 0.55) * (0.3 + 0.7 * v)
		var o := c + d * r + Vector3(0, y, 0)
		var inn := c + d * (r - float(s.w) * tw) + Vector3(0, y, 0)
		if i > 0:
			var u0 := float(i - 1) / n
			_im.surface_set_color(col); _im.surface_set_uv(Vector2(u0, 0.0)); _im.surface_add_vertex(pin)
			_im.surface_set_color(col); _im.surface_set_uv(Vector2(u0, 0.64)); _im.surface_add_vertex(pout)
			_im.surface_set_color(col); _im.surface_set_uv(Vector2(v, 0.64)); _im.surface_add_vertex(o)
			_im.surface_set_color(col); _im.surface_set_uv(Vector2(u0, 0.0)); _im.surface_add_vertex(pin)
			_im.surface_set_color(col); _im.surface_set_uv(Vector2(v, 0.64)); _im.surface_add_vertex(o)
			_im.surface_set_color(col); _im.surface_set_uv(Vector2(v, 0.0)); _im.surface_add_vertex(inn)
		pin = inn
		pout = o


func bolt(a: Vector3, b: Vector3, col: Color, w := 0.16, life := 0.16, jag := 0.45) -> void:
	_bolts.append({"a": a, "b": b, "col": col, "w": w, "life": life, "t": 0.0, "jag": jag})


func _quad(a: Vector3, b: Vector3, w: float, col: Color) -> void:
	var d := b - a
	var side := Vector3(-d.z, 0, d.x).normalized() * w
	_im.surface_set_color(col); _im.surface_set_uv(Vector2(0, 0)); _im.surface_add_vertex(a - side)
	_im.surface_set_color(col); _im.surface_set_uv(Vector2(1, 0)); _im.surface_add_vertex(b - side)
	_im.surface_set_color(col); _im.surface_set_uv(Vector2(1, 1)); _im.surface_add_vertex(b + side)
	_im.surface_set_color(col); _im.surface_set_uv(Vector2(0, 0)); _im.surface_add_vertex(a - side)
	_im.surface_set_color(col); _im.surface_set_uv(Vector2(1, 1)); _im.surface_add_vertex(b + side)
	_im.surface_set_color(col); _im.surface_set_uv(Vector2(0, 1)); _im.surface_add_vertex(a + side)


func _ribbons(dt: float) -> void:
	_im.clear_surfaces()
	var i := 0
	while i < _bolts.size():
		_bolts[i].t += dt
		if _bolts[i].t >= _bolts[i].life:
			_bolts.remove_at(i)
		else:
			i += 1
	i = 0
	while i < _slashes.size():
		_slashes[i].t += dt
		if _slashes[i].t >= _slashes[i].life:
			_slashes.remove_at(i)
		else:
			i += 1
	if _tracers.is_empty() and _bolts.is_empty() and _slashes.is_empty():
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for sl: Dictionary in _slashes:
		_slash_draw(sl)
	for t: Array in _tracers:
		_quad(t[0], t[1], t[3], t[2])
	_tracers.clear()
	for b: Dictionary in _bolts:
		var col: Color = b.col
		col.a = 1.0 - b.t / b.life
		var a: Vector3 = b.a
		var e: Vector3 = b.b
		var n := maxi(3, int(a.distance_to(e) / 0.6))
		var side := Vector3(-(e - a).z, 0, (e - a).x).normalized()
		var prev := a
		for s in range(1, n + 1):
			var p := a.lerp(e, float(s) / n)
			if s < n:
				p += side * randf_range(-b.jag, b.jag) + Vector3(0, randf_range(-0.15, 0.15), 0)
			_quad(p, prev, b.w, col)
			prev = p
	_im.surface_end()


# ------------------------------------------------------------------ recipes
func light(pos: Vector3, col: Color, energy := 3.0, life := 0.12, reach := 7.0) -> void:
	var L: Dictionary = _lights[_light_i]
	_light_i = (_light_i + 1) % _lights.size()
	L.l.position = pos + Vector3(0, 1.2, 0)
	L.l.light_color = col
	L.l.omni_range = reach
	L.e = energy
	L.t = 0.0
	L.life = life
	L.l.light_energy = energy


func muzzle(pos: Vector3, dir: Vector3, col: Color, size := 1.0) -> void:
	puff(K.STAR, pos + dir * 0.15, Vector3.ZERO, 0.75 * size, 1.1 * size, 0.055, col)
	puff(K.STREAK, pos + dir * 0.45 * size, dir * 2.0, 1.1 * size, 1.5 * size, 0.06, col, 1.0, true, 0.0, 0.0, atan2(-dir.z, dir.x), 0.0, 1.0)
	if randf() < 0.5:
		puff(K.SMOKE, pos + dir * 0.3, dir * 1.2 + Vector3(0, 0.6, 0), 0.2, 0.7, 0.4, Color(0.8, 0.8, 0.8, 0.28), 0.0)
	light(pos, col, 1.6 * size, 0.07, 5.0)


## sparks thrown forward in a fan, lying along their flight
func sparks(pos: Vector3, dir: Vector3, n: int, fan: float, col: Color, fast := 12.0) -> void:
	for i in n:
		var v := dir.rotated(Vector3.UP, randf_range(-fan, fan)) * randf_range(fast * 0.5, fast)
		puff(K.STREAK, pos, v, randf_range(0.3, 0.5), 0.12, randf_range(0.08, 0.16), col, 1.0, true, 0.0, 5.0, atan2(-v.z, v.x), 0.0, 1.7)


func hit(pos: Vector3, dir: Vector3, col: Color, n := 3) -> void:
	puff(K.GLOW, pos, Vector3.ZERO, 0.5, 0.9, 0.09, col)
	for i in n:
		var a := atan2(-dir.z, dir.x) + PI + randf_range(-0.9, 0.9)
		var v := Vector3(cos(a), 0, -sin(a)) * randf_range(3.0, 7.0)
		puff(K.STREAK, pos, v, 0.5, 0.2, randf_range(0.1, 0.18), col, 1.0, true, 0.0, 4.0, a, 0.0, 1.6)


func _floor(p: Vector3) -> float:
	return float(ground.call(Vector2(p.x, p.z))) if ground.is_valid() else 0.0


func _put_stain(i: int, pos: Vector3, rot: float, size: float, stretch: float, col: Color, seed: float) -> void:
	var c := cos(rot)
	var sn := sin(rot)
	_stains.set_instance_transform(i, Transform3D(Basis(Vector3(c, 0, -sn) * size * stretch, Vector3(sn, 0, c) * size, Vector3(0, 1, 0)), pos))
	_stains.set_instance_color(i, col)
	_stains.set_instance_custom_data(i, Color(0.0, K.SPLAT, seed, 0.0))


## a mark that stays on the ground. grow > 0: a pool that spreads to its size in that many seconds
func stain(pos: Vector3, size: float, col: Color, stretch := 1.0, rot := NAN, grow := 0.0) -> void:
	var i := _stain_i
	_stain_i = (_stain_i + 1) % MAXS
	_stain_n = mini(_stain_n + 1, MAXS)
	pos.y = _floor(pos) + 0.03 + float(i % 9) * 0.0025
	if is_nan(rot):
		rot = randf() * TAU
	var seed := randf()
	var c := Color(col.r * 0.6, col.g * 0.5, col.b * 0.5, 0.84)    # darker than the drops in the air: it must not hide who stands on it
	if grow > 0.0:
		_spread.append([i, pos, rot, size * 0.3, size, 0.0, grow, c, stretch, seed])
		_put_stain(i, pos, rot, size * 0.3, stretch, c, seed)
	else:
		_put_stain(i, pos, rot, size, stretch, c, seed)
	_stains.visible_instance_count = _stain_n
	_wet.append([i, 0.0, c])


## blood thrown out of a body along the shot: drops that fall and mark the ground, a red mist, a streak behind
func blood(pos: Vector3, dir: Vector3, n := 4, col := Color(0.55, 0.05, 0.06, 0.95), power := 1.0) -> void:
	if low:
		n = maxi(1, n / 2)
	n = mini(n, int(_blood_left))
	_blood_left -= n
	var flat_dir := Vector3(dir.x, 0, dir.z)
	for i in n:
		var v := (dir * randf_range(0.8, 2.4) + Vector3(randf_range(-0.7, 0.7), randf_range(0.4, 1.5), randf_range(-0.7, 0.7))) * randf_range(1.8, 4.2) * power
		var p := puff(K.BLOB, pos, v, randf_range(0.14, 0.3) * power, 0.1, randf_range(0.45, 0.8), col, 0.0, false, 11.0)
		if p and i % 2 == 0:
			p.mark = randf_range(0.22, 0.5) * power
	if n > 0:
		puff(K.SMOKE, pos, dir * 1.3 + Vector3(0, 0.5, 0), 0.35 * power, 1.15 * power, 0.32, Color(col.r, col.g, col.b, 0.5), 0.0)
		if flat_dir.length() > 0.2 and randf() < 0.45:
			var fd := flat_dir.normalized()
			stain(pos + fd * randf_range(0.7, 2.0), randf_range(0.38, 0.7) * power, col, randf_range(1.5, 2.6), atan2(-fd.z, fd.x))


func ring(pos: Vector3, r: float, col: Color, life := 0.35) -> void:
	puff(K.RING, Vector3(pos.x, 0.12, pos.z), Vector3.ZERO, r * 0.3, r * 2.0, life, col, 1.0, true)


func zone(pos: Vector3, r: float, col: Color, life: float) -> void:
	puff(K.DISC, Vector3(pos.x, 0.07, pos.z), Vector3.ZERO, r * 2.0, r * 2.0, life, Color(col, col.a * 0.4), 0.3, true)


func telegraph(pos: Vector3, r: float, col: Color, dur: float) -> void:
	puff(K.TELEGRAPH, Vector3(pos.x, 0.08, pos.z), Vector3.ZERO, r * 2.0, r * 2.0, dur, col, 0.5, true)


func explosion(pos: Vector3, r: float, hot := Color(1.0, 0.62, 0.18), smoke := true) -> void:
	var c := pos + Vector3(0, 0.7, 0)
	puff(K.GLOW, c, Vector3.ZERO, r * 1.2, r * 3.0, 0.22, Color(1, 0.95, 0.8))
	ring(pos, r, hot.lerp(Color.WHITE, 0.4), 0.3)
	var n := 5 if low else 10
	for i in n:
		var a := randf() * TAU
		var d := Vector3(cos(a), randf_range(0.2, 1.1), sin(a))
		puff(K.FLAME, c + d * r * 0.2, d * r * randf_range(1.2, 2.4), r * 0.55, r * 1.1, randf_range(0.3, 0.55), hot, 1.0, false, -1.5, 3.0, NAN, randf_range(-2, 2))
	if smoke:
		for i in n / 2 + 1:
			var a := randf() * TAU
			var d := Vector3(cos(a), randf_range(0.5, 1.4), sin(a))
			puff(K.SMOKE, c + d * r * 0.3, d * r * 0.8, r * 0.6, r * 1.6, randf_range(0.8, 1.5), Color(0.12, 0.1, 0.1, 0.8), 0.0, false, -0.8, 1.5, NAN, randf_range(-1, 1))
	for i in n:
		var a := randf() * TAU
		var v := Vector3(cos(a), 0, sin(a)) * r * randf_range(3.0, 6.0)
		puff(K.STREAK, c, v, 0.6, 0.15, randf_range(0.15, 0.3), hot.lerp(Color.WHITE, 0.3), 1.0, true, 0.0, 3.0, -a, 0.0, 2.0)
	light(pos, hot, 5.0, 0.25, r * 4.0)
	shake = maxf(shake, minf(1.0, 0.25 + r * 0.12))


func flame(pos: Vector3, vel: Vector3, size := 0.5, col := Color(1.0, 0.55, 0.15), life := 0.4) -> void:
	puff(K.FLAME, pos, vel, size * 0.5, size * 1.5, life, col, 1.0, false, -2.0, 2.0, NAN, randf_range(-2, 2))


func frost(pos: Vector3, vel: Vector3, size := 0.5, life := 0.45) -> void:
	puff(K.SMOKE, pos, vel, size * 0.5, size * 1.6, life, Color(0.75, 0.93, 1.0, 0.5), 0.55, false, 0.0, 2.5, NAN, randf_range(-1, 1))
	if randf() < 0.35:
		puff(K.SHARD, pos, vel * 1.3 + Vector3(0, 1, 0), 0.22, 0.1, life, Color(0.8, 0.96, 1.0), 1.0, false, 4.0, 0.0, NAN, 6.0)


func steam(pos: Vector3, r: float) -> void:
	ring(pos, r, Color(0.9, 0.96, 1.0), 0.4)
	for i in (7 if low else 14):
		var a := randf() * TAU
		var d := Vector3(cos(a), randf_range(0.2, 1.0), sin(a))
		puff(K.SMOKE, pos + Vector3(0, 0.6, 0) + d * 0.3, d * r * randf_range(0.8, 1.6), r * 0.5, r * 1.5, randf_range(0.8, 1.6), Color(0.92, 0.95, 1.0, 0.5), 0.2, false, -0.6, 1.6, NAN, randf_range(-1, 1))
	light(pos, Color(0.9, 0.95, 1.0), 2.5, 0.2, r * 3.0)
	shake = maxf(shake, 0.3)


func ice_burst(pos: Vector3, r: float) -> void:
	var c := pos + Vector3(0, 0.8, 0)
	puff(K.GLOW, c, Vector3.ZERO, r, r * 2.4, 0.2, Color(0.7, 0.93, 1.0))
	ring(pos, r, Color(0.75, 0.95, 1.0), 0.3)
	for i in (8 if low else 16):
		var a := randf() * TAU
		var d := Vector3(cos(a), randf_range(0.1, 0.9), sin(a))
		puff(K.SHARD, c, d * r * randf_range(2.5, 5.0), randf_range(0.35, 0.7), 0.25, randf_range(0.35, 0.6), Color(0.78, 0.95, 1.0), 1.0, false, 7.0, 1.0, NAN, randf_range(-8, 8))
	light(pos, Color(0.6, 0.9, 1.0), 3.5, 0.2, r * 3.5)
	shake = maxf(shake, 0.35)


func acid_splash(pos: Vector3, r: float, pool_life := 0.0) -> void:
	var c := pos + Vector3(0, 0.6, 0)
	puff(K.GLOW, c, Vector3.ZERO, r * 0.8, r * 2.0, 0.2, Color(0.7, 1.0, 0.25))
	for i in (7 if low else 14):
		var a := randf() * TAU
		var v := Vector3(cos(a), randf_range(0.8, 2.0), sin(a)) * r * randf_range(1.0, 2.2)
		puff(K.BLOB, c, v, randf_range(0.18, 0.4), 0.14, randf_range(0.45, 0.8), Color(0.62, 0.95, 0.15, 0.95), 0.45, false, 11.0)
	ring(pos, r, Color(0.7, 1.0, 0.3), 0.32)
	if pool_life > 0.0:
		zone(pos, r, Color(0.55, 0.95, 0.12, 0.9), pool_life)
	light(pos, Color(0.6, 1.0, 0.2), 2.5, 0.2, r * 3.0)


func shock(pos: Vector3, r: float, col := Color(0.45, 0.8, 1.0)) -> void:
	var c := pos + Vector3(0, 0.9, 0)
	puff(K.CRACKLE, c, Vector3.ZERO, r * 1.4, r * 2.4, 0.22, col)
	puff(K.GLOW, c, Vector3.ZERO, r * 0.8, r * 1.6, 0.14, Color(0.85, 0.95, 1.0))
	for i in 4:
		var a := randf() * TAU
		bolt(c, c + Vector3(cos(a), 0, sin(a)) * r * randf_range(0.7, 1.2), col, 0.1, 0.14, 0.3)
	light(pos, col, 3.5, 0.14, r * 3.5)


## a body goes down: a burst, a pool that spreads under it, drops around, a smear along the blow, pieces that fly
func death(pos: Vector3, col := Color(0.5, 0.06, 0.07, 0.9), power := 1.0, dir := Vector3.ZERO) -> void:
	_blood_left = maxf(_blood_left, 24.0)
	blood(pos + Vector3(0, 1.0, 0), Vector3.UP * 0.3 + dir * 0.6, int(10.0 * power), col, 1.15)
	puff(K.SMOKE, pos + Vector3(0, 0.8, 0), Vector3(0, 0.7, 0) + dir, 0.7 * power, 1.9 * power, 0.55, Color(col.r * 0.7, col.g * 0.7, col.b * 0.7, 0.5), 0.0)
	var wide := 0.75 + 0.25 * power
	stain(pos, randf_range(1.15, 1.6) * wide, col, 1.0, NAN, 0.9)
	for i in (2 if low else 3) + int(power):
		var a := randf() * TAU
		stain(pos + Vector3(cos(a), 0, sin(a)) * randf_range(0.5, 1.5) * wide, randf_range(0.25, 0.6), col)
	var fd := Vector3(dir.x, 0, dir.z)
	if fd.length() > 0.2:
		fd = fd.normalized()
		stain(pos + fd * 1.2 * wide, 0.9 * wide, col, 2.4, atan2(-fd.z, fd.x))
	var dark := Color(col.r * 0.6, col.g * 0.6, col.b * 0.6, 1.0)
	for i in int((2.0 if low else 4.0) * power):
		var a2 := randf() * TAU
		var p := puff(K.BLOB, pos + Vector3(0, 0.9, 0), Vector3(cos(a2), 0, sin(a2)) * randf_range(2.0, 5.5) * power + fd * 2.5 + Vector3(0, randf_range(2.5, 5.5), 0),
				randf_range(0.24, 0.4), 0.2, randf_range(0.8, 1.1), dark, 0.0, false, 15.0)
		if p:
			p.mark = randf_range(0.4, 0.7)


func heal(pos: Vector3) -> void:
	for i in 7:
		puff(K.STAR, pos + Vector3(randf_range(-0.5, 0.5), randf_range(0.2, 1.4), randf_range(-0.4, 0.4)), Vector3(0, 1.6, 0), 0.3, 0.05, randf_range(0.5, 0.9), Color(0.35, 1.0, 0.55))
	ring(pos, 1.3, Color(0.35, 1.0, 0.55), 0.45)


func pickup(pos: Vector3, col: Color) -> void:
	ring(pos, 1.0, col, 0.3)
	for i in 6:
		puff(K.STAR, pos + Vector3(0, 0.6, 0), Vector3(randf_range(-2, 2), randf_range(1.5, 3.5), randf_range(-2, 2)), 0.28, 0.05, 0.5, col, 1.0, false, 5.0)


## the six reactions, each with its own look
## Pale colours are lost on grey asphalt.
static func _deep(col: Color) -> Color:
	return Color.from_hsv(col.h, clampf(col.s * 1.6, 0.0, 0.95), 1.0) if col.s > 0.12 else col


## The colour of a reaction washes over the road: the one thing on the screen with this much colour.
func wave(pos: Vector3, r: float, col: Color, strong := 1.0) -> void:
	col = _deep(col)
	puff(K.DISC, Vector3(pos.x, 0.10, pos.z), Vector3.ZERO, r * 0.9, r * 2.6, 0.6, Color(col, 0.85 * strong), 0.05, true)
	puff(K.RING, Vector3(pos.x, 0.13, pos.z), Vector3.ZERO, r * 0.5, r * 3.0, 0.42, Color(col, 1.0), 0.6, true)
	puff(K.GLOW, pos + Vector3(0, 1.1, 0), Vector3.ZERO, r * 1.0, r * 1.8, 0.22, Color(col, 0.35 * strong))


func react(key: int, pos: Vector3, r: float) -> void:
	# the two elements that met, one inside the other
	wave(pos, r, D.EL_COL[key / 4], 0.9)
	ring(pos, r * 1.15, _deep(D.EL_COL[key % 4]), 0.5)
	puff(K.DISC, Vector3(pos.x, 0.11, pos.z), Vector3.ZERO, r * 0.4, r * 1.5, 0.5, Color(_deep(D.EL_COL[key % 4]), 0.8), 0.05, true)
	match key:
		1:   # overload: fire + electricity
			explosion(pos, r, Color(1.0, 0.8, 0.25))
			shock(pos, r, Color(1.0, 0.9, 0.4))
		2:   # steam burst: fire + ice
			steam(pos, r)
		3:   # chemical blast: fire + acid
			explosion(pos, r, Color(0.85, 1.0, 0.2))
			acid_splash(pos, r * 0.8)
		6:   # shatter: electricity + ice
			ice_burst(pos, r)
			shock(pos, r * 0.6)
		7:   # live acid: electricity + acid
			shock(pos, r, Color(0.75, 1.0, 0.3))
			acid_splash(pos, r * 0.6)
		11:  # brittle: ice + acid
			ice_burst(pos, r * 0.7)
			ring(pos, r, Color(0.6, 1.0, 0.8), 0.5)
