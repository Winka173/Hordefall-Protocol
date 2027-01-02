class_name Arena
extends Node3D
## The stage: light, a ground painted by a small map, and the set along it.
## The hero walks "up" the screen, towards -Z. Solids are circles the bodies slide around.

const GROUND := preload("res://shaders/ground.gdshader")
const PPM := 4.0
const MPM := 8.0   # the marks are finer than the ground map

var area := Rect2(-24.0, -120.0, 48.0, 140.0)   # x, z, width, depth in metres
var half_w := 7.4       # how far the hero may step off the centre line
var z_top := -100.0     # far end of the stage
var z_bot := 6.0
var solids: Array = []  # each: {"p": Vector2(x, z), "r": radius, "h": blocks shots when true}
var rng := RandomNumberGenerator.new()
var sun: DirectionalLight3D
var env: Environment
var set_root: Node3D
var ground_mat: ShaderMaterial
var splat: Image
var marks: Image
var _splat_tex: ImageTexture
var _marks_tex: ImageTexture
var _marks_dirty := false
var region := 0
var open := false       # true for a stage cut from a map of the earlier game, see arena_open.gd

static var _props := {}
static var _noise: NoiseTexture2D


func _init() -> void:
	set_root = Node3D.new()
	add_child(set_root)


func setup(region_index: int, length: float, seed_value: int) -> void:
	region = region_index
	rng.seed = seed_value
	z_top = -length
	area = Rect2(-24.0, z_top - 24.0, 48.0, length + 24.0 + 18.0)
	_light()
	_ground()
	var id: String = D.REGIONS[region].id
	if THEME.has(id) and has_prop(THEME[id].big[0]):
		_strip(THEME[id])
	else:
		_suburb()
	_flush()


# ------------------------------------------------------------------ light
func _light() -> void:
	var r: Dictionary = D.REGIONS[region]
	var sky: Color = r.sky
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky.darkened(0.55)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.50, 0.55, 0.78).lerp(sky, 0.18)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = sky.lerp(Color(0.55, 0.6, 0.8), 0.45)
	env.fog_depth_begin = 30.0
	env.fog_depth_end = 75.0
	env.fog_density = 0.6
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.12
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, 38.0, 0.0)
	sun.light_color = Color(1.0, 0.93, 0.8).lerp(sky, 0.25)
	sun.light_energy = 1.12
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 46.0
	sun.shadow_bias = 0.06
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.4
	add_child(sun)


# ------------------------------------------------------------------ ground
func _ground() -> void:
	var w := int(area.size.x * PPM)
	var h := int(area.size.y * PPM)
	splat = Image.create(w, h, false, Image.FORMAT_RGBA8)
	marks = Image.create(int(area.size.x * MPM), int(area.size.y * MPM), false, Image.FORMAT_RGB8)
	splat.fill(Color(0, 1, 0, 0))
	marks.fill(Color(0, 0, 0))
	if _noise == null:
		var n := FastNoiseLite.new()
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.frequency = 0.012
		n.fractal_octaves = 4
		_noise = NoiseTexture2D.new()
		_noise.width = 256
		_noise.height = 256
		_noise.seamless = true
		_noise.noise = n
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = GROUND
	var skin: String = THEME.get(D.REGIONS[region].id, {}).get("tex", "")
	for k in ["road", "grass", "dirt", "pave"]:
		var file := "res://art/tex/%s_%s.jpg" % [k, skin]
		ground_mat.set_shader_parameter("t_" + k, load(file if skin != "" and ResourceLoader.exists(file) else "res://art/tex/%s.jpg" % k))
	ground_mat.set_shader_parameter("noise", _noise)
	ground_mat.set_shader_parameter("area", Vector4(area.position.x, area.position.y, area.size.x, area.size.y))
	var pm := PlaneMesh.new()
	pm.size = area.size
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = ground_mat
	mi.position = Vector3(area.get_center().x, 0.0, area.get_center().y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _flush() -> void:
	_splat_tex = ImageTexture.create_from_image(splat)
	_marks_tex = ImageTexture.create_from_image(marks)
	ground_mat.set_shader_parameter("splat", _splat_tex)
	ground_mat.set_shader_parameter("marks", _marks_tex)


func _process(_dt: float) -> void:
	if _marks_dirty:
		_marks_dirty = false
		_marks_tex.update(marks)


# ------------------------------------------------------------------ what an open stage answers differently
## height of the ground under a point
func ground(_p: Vector2) -> float:
	return 0.0


## the way a body at p should walk to reach the hero
func steer(_p: Vector2, dir: Vector2, _dist: float) -> Vector2:
	return dir


## the nearest place to p from where the hero can be reached
func spot(p: Vector2) -> Vector2:
	return p


## where a thing of a mission goes: near p, clear of walls and in sight of the road
func place(p: Vector2, r: float) -> Vector2:
	return resolve(p, r)


## how far along dir a wall stands that shots can break, or -1 when there is none within reach
func breakable(_a: Vector2, _dir: Vector2, _reach: float) -> float:
	return -1.0


## the way to walk from a to b around what stands between (for the test pilot)
func way(a: Vector2, b: Vector2) -> Vector2:
	return a.direction_to(b)


func tick(_dt: float, _hero: Vector2) -> void:
	pass


func blast(_p: Vector2, _r: float, _amount: float) -> void:
	pass


## A shot from a to b was stopped on the way: what stands there takes it.
## Answers 0 when nothing breakable was hit, 1 when a wall took the hit, 2 when that piece of wall gave way.
func shot_hit(_a: Vector2, _b: Vector2, _amount: float) -> int:
	return 0


func _px(x: float, z: float, k := PPM) -> Vector2i:
	return Vector2i(int((x - area.position.x) * k), int((z - area.position.y) * k))


func paint_rect(img: Image, x0: float, z0: float, x1: float, z1: float, c: Color) -> void:
	var k := MPM if img == marks else PPM
	var a := _px(minf(x0, x1), minf(z0, z1), k)
	var b := _px(maxf(x0, x1), maxf(z0, z1), k)
	img.fill_rect(Rect2i(a, (b - a).max(Vector2i.ONE)), c)


## soft round stain added into one channel of the marks (0 paint, 1 scorch, 2 glow) or painted into the splat
func blob(img: Image, x: float, z: float, r: float, c: Color, ragged := 0.35) -> void:
	var o := _px(x, z)
	var pr := int(r * PPM) + 1
	for j in range(-pr, pr + 1):
		for i in range(-pr, pr + 1):
			var p := o + Vector2i(i, j)
			if p.x < 0 or p.y < 0 or p.x >= img.get_width() or p.y >= img.get_height():
				continue
			var d := Vector2(i, j).length() / float(pr)
			d += (rng.randf() - 0.5) * ragged
			if d < 1.0:
				var k := clampf((1.0 - d) * 2.2, 0.0, 1.0)
				img.set_pixelv(p, img.get_pixelv(p).lerp(c, k * c.a if img == marks else k))


## burn mark, blood or a glowing pool left by the fight
func stain(x: float, z: float, r: float, kind := 1, strength := 0.85) -> void:
	var o := _px(x, z, MPM)
	var pr := int(r * MPM) + 1
	for j in range(-pr, pr + 1):
		for i in range(-pr, pr + 1):
			var p := o + Vector2i(i, j)
			if p.x < 0 or p.y < 0 or p.x >= marks.get_width() or p.y >= marks.get_height():
				continue
			var d := Vector2(i, j).length() / float(pr) + (randf() - 0.5) * 0.3
			if d < 1.0:
				var c := marks.get_pixelv(p)
				c[kind] = maxf(c[kind], strength * clampf((1.0 - d) * 2.0, 0.0, 1.0))
				marks.set_pixelv(p, c)
	_marks_dirty = true


# ------------------------------------------------------------------ props
static func has_model(n: String) -> bool:
	return n == "boss_gunship" or ResourceLoader.exists("res://art/chars/%s.glb" % n)


static func has_prop(n: String) -> bool:
	return ResourceLoader.exists("res://art/env/%s.glb" % n)


## size scales the packed model (packed models already have real-world sizes)
func prop(n: String, pos: Vector3, yaw_deg := 0.0, size := 1.0, solid_r := 0.0, tint := Color(0.94, 0.94, 0.96)) -> Node3D:
	if not has_prop(n):
		return null
	if not _props.has(n):
		_props[n] = load("res://art/env/%s.glb" % n)
	var inst: Node3D = _props[n].instantiate()
	for m: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		var mat := Rig.material("env/" + n, m, false)
		mat.set_shader_parameter("tint", tint)
		mat.set_shader_parameter("rim_amt", 0.12)
		m.material_override = mat
	inst.position = pos
	inst.rotation_degrees.y = yaw_deg
	inst.scale = Vector3.ONE * size
	set_root.add_child(inst)
	if solid_r > 0.0:
		solids.append({"p": Vector2(pos.x, pos.z), "r": solid_r, "h": true, "node": inst})
	return inst


## a long solid, as a row of circles
func solid_line(a: Vector2, b: Vector2, r: float, blocks_shots := true) -> void:
	var n := maxi(1, int(a.distance_to(b) / (r * 1.4)))
	for i in n + 1:
		solids.append({"p": a.lerp(b, float(i) / n), "r": r, "h": blocks_shots})


# ------------------------------------------------------------------ regions 2 to 5: one builder, four themes
# big: the sets along both sides; mid: smaller things between set and road; lane: cover inside the lane
# lane rows: [prop, half length of its solid, radius, lies across the road]
const THEME := {
	"mall": {"tex": "mall", "road": 4.8, "walk": 7.2, "big": ["env_mall_front", "env_mall_garage"], "big_x": 16.0, "lot": 21.0,
		"mid": ["env_mall_kiosk", "env_mall_carts", "env_mall_sign"], "mid_n": 0.7,
		"lane": [["env_car_sedan", 1.2, 1.0, false], ["env_car_pickup", 1.2, 1.0, false], ["env_mall_carts", 0.5, 0.9, true], ["env_barricade", 1.3, 0.8, true]],
		"dash": true, "scorch": 46, "glow": 0, "patch": 60},
	"lockdown": {"tex": "lock", "road": 4.6, "walk": 7.0, "big": ["env_lock_wall", "env_lock_tower", "env_lock_wall"], "big_x": 12.5, "lot": 13.0,
		"mid": ["env_lock_booth", "env_lock_fence", "env_lock_fence"], "mid_n": 0.55,
		"lane": [["env_lock_bus", 3.0, 1.3, false], ["env_barricade", 1.3, 0.8, true], ["env_lock_fence", 1.2, 0.5, true], ["env_car_pickup", 1.2, 1.0, false]],
		"dash": false, "scorch": 24, "glow": 0, "patch": 40},
	"silence": {"tex": "snow", "road": 4.4, "walk": 6.4, "big": ["env_snow_cabin", "env_snow_station", "env_snow_pines"], "big_x": 14.5, "lot": 16.0,
		"mid": ["env_snow_pines", "env_snow_rock", "env_snow_rock"], "mid_n": 0.8,
		"lane": [["env_snow_plow", 2.2, 1.3, false], ["env_snow_rock", 0.3, 1.0, true], ["env_car_sedan", 1.2, 1.0, false], ["env_barricade", 1.3, 0.8, true]],
		"dash": false, "scorch": 8, "glow": 0, "patch": 50},
	"marsh": {"tex": "marsh", "road": 4.0, "walk": 5.6, "big": ["env_marsh_shack", "env_marsh_tree", "env_marsh_pump", "env_marsh_tree"], "big_x": 13.5, "lot": 14.0,
		"mid": ["env_marsh_reeds", "env_marsh_reeds", "env_marsh_boat"], "mid_n": 0.85,
		"lane": [["env_marsh_boat", 1.8, 1.1, false], ["env_marsh_reeds", 0.3, 0.8, true], ["env_barricade", 1.3, 0.8, true]],
		"dash": false, "scorch": 10, "glow": 26, "patch": 90},
	"fill": {"tex": "fill", "road": 5.0, "walk": 7.4, "big": ["env_fill_station", "env_fill_tanks", "env_fill_diner"], "big_x": 17.0, "lot": 21.0,
		"mid": ["env_fill_tires", "env_fill_sign", "env_fill_tires"], "mid_n": 0.75,
		"lane": [["env_car_pickup", 1.2, 1.0, false], ["env_fill_tires", 0.8, 0.9, true], ["env_barricade", 1.3, 0.8, true], ["env_car_sedan", 1.2, 1.0, false]],
		"dash": true, "scorch": 52, "glow": 0, "patch": 50},
	"reactor": {"tex": "reac", "road": 4.8, "walk": 7.2, "big": ["env_reac_hall", "env_reac_tower", "env_reac_pylon"], "big_x": 18.0, "lot": 20.0,
		"mid": ["env_reac_pipes", "env_reac_loader", "env_reac_pipes"], "mid_n": 0.7,
		"lane": [["env_reac_loader", 1.3, 1.0, false], ["env_barricade", 1.3, 0.8, true], ["env_lock_fence", 1.2, 0.5, true], ["env_reac_pipes", 1.4, 0.9, true]],
		"dash": false, "scorch": 22, "glow": 0, "patch": 36},
	"hive": {"tex": "hive", "road": 4.4, "walk": 6.4, "big": ["env_hive_ruin", "env_hive_spire", "env_hive_ruin", "env_hive_spire"], "big_x": 15.0, "lot": 16.0,
		"mid": ["env_hive_tendril", "env_hive_bones", "env_hive_pod"], "mid_n": 0.85,
		"lane": [["env_hive_bones", 1.1, 0.8, true], ["env_hive_tendril", 0.7, 0.8, true], ["env_car_sedan", 1.2, 1.0, false]],
		"dash": false, "scorch": 14, "glow": 0, "patch": 90},
}


func _strip(t: Dictionary) -> void:
	var road: float = t.road
	var walk: float = t.walk
	paint_rect(splat, -walk, area.position.y, walk, area.end.y, Color(0, 0, 0, 1))
	paint_rect(splat, -road, area.position.y, road, area.end.y, Color(1, 0, 0, 0))
	for i in int(t.patch):
		var s := -1.0 if rng.randf() < 0.5 else 1.0
		blob(splat, s * rng.randf_range(walk + 1.0, 22.0), rng.randf_range(area.position.y, area.end.y), rng.randf_range(1.0, 3.6), Color(0, 0, 1, 0))
	for i in 46:
		var s := -1.0 if rng.randf() < 0.5 else 1.0
		blob(splat, s * rng.randf_range(road - 0.2, walk + 0.3), rng.randf_range(area.position.y, area.end.y), rng.randf_range(0.3, 0.9), Color(0, 1, 0, 0))
	if t.dash:
		var z := area.end.y
		while z > area.position.y:
			paint_rect(marks, -0.09, z - 2.4, 0.09, z, Color(0.8, 0, 0))
			z -= 5.2
	paint_rect(marks, -road + 0.35, area.position.y, -road + 0.47, area.end.y, Color(0.6, 0, 0))
	paint_rect(marks, road - 0.47, area.position.y, road - 0.35, area.end.y, Color(0.75, 0, 0))
	for i in int(t.scorch):
		stain(rng.randf_range(-road, road), rng.randf_range(z_top, z_bot), rng.randf_range(0.5, 1.7), 1, rng.randf_range(0.3, 0.7))
	for i in int(t.glow):
		stain(rng.randf_range(-walk - 6.0, walk + 6.0), rng.randf_range(z_top, z_bot - 8.0), rng.randf_range(0.5, 1.3), 2, 0.8)
	var big: Array = t.big
	var mid: Array = t.mid
	var zc := z_bot + 6.0
	var k := 0
	while zc > z_top - 20.0:
		for s: float in [-1.0, 1.0]:
			var bn: String = big[(k + (0 if s < 0 else 1)) % big.size()]
			prop(bn, Vector3(s * (float(t.big_x) + rng.randf_range(-0.5, 0.9)), 0.0, zc + rng.randf_range(-1.5, 1.5)), 90.0 * s + rng.randf_range(-3.0, 3.0), 1.0)
			if rng.randf() < float(t.mid_n):
				var mn: String = mid[rng.randi() % mid.size()]
				prop(mn, Vector3(s * rng.randf_range(8.6, 10.6), 0.0, zc + rng.randf_range(-6.0, 6.0)), rng.randf_range(0.0, 360.0), 1.0)
		zc -= float(t.lot)
		k += 1
	var zz := z_bot - 14.0
	while zz > z_top + 8.0:
		if rng.randf() < 0.62:
			var l: Array = t.lane[rng.randi() % t.lane.size()]
			var x := rng.randf_range(-3.0, 3.0)
			var cross: bool = l[3]
			var yaw := rng.randf_range(-20.0, 20.0) if cross else rng.randf_range(-35.0, 35.0) + (180.0 if rng.randf() < 0.5 else 0.0)
			var n := prop(l[0], Vector3(x, 0.0, zz), yaw, 1.0)
			if n:
				var dir := Vector2(1, 0) if cross else Vector2(sin(deg_to_rad(yaw)), cos(deg_to_rad(yaw)))
				solid_line(Vector2(x, zz) - dir * float(l[1]), Vector2(x, zz) + dir * float(l[1]), float(l[2]))
				stain(x, zz, 2.0, 1, 0.4)
		zz -= rng.randf_range(11.0, 17.0)
	solid_line(Vector2(-half_w - 0.6, z_bot + 2.0), Vector2(-half_w - 0.6, z_top - 4.0), 0.6, false)
	solid_line(Vector2(half_w + 0.6, z_bot + 2.0), Vector2(half_w + 0.6, z_top - 4.0), 0.6, false)


# ------------------------------------------------------------------ region 1: Dead Suburb
func _suburb() -> void:
	var road := 4.3
	var walk := 6.0
	paint_rect(splat, -walk, area.position.y, walk, area.end.y, Color(0, 0, 0, 1))
	paint_rect(splat, -road, area.position.y, road, area.end.y, Color(1, 0, 0, 0))
	# dry patches on the lawns
	for i in 70:
		var s := -1.0 if rng.randf() < 0.5 else 1.0
		blob(splat, s * rng.randf_range(7.0, 22.0), rng.randf_range(area.position.y, area.end.y), rng.randf_range(1.0, 3.2), Color(0, 0, 1, 0))
	# weeds break through the paving and the road edge
	for i in 60:
		var s := -1.0 if rng.randf() < 0.5 else 1.0
		blob(splat, s * rng.randf_range(4.0, 6.2), rng.randf_range(area.position.y, area.end.y), rng.randf_range(0.3, 0.9), Color(0, 1, 0, 0))
	# paint: dashed centre line, edge lines
	var z := area.end.y
	while z > area.position.y:
		paint_rect(marks, -0.09, z - 2.4, 0.09, z, Color(0.85, 0, 0))
		z -= 5.2
	paint_rect(marks, -road + 0.35, area.position.y, -road + 0.47, area.end.y, Color(0.6, 0, 0))
	paint_rect(marks, road - 0.47, area.position.y, road - 0.35, area.end.y, Color(0.8, 0, 0))
	# old stains and a few acid pools, the mark of this region
	for i in 26:
		stain(rng.randf_range(-road, road), rng.randf_range(z_top, z_bot), rng.randf_range(0.5, 1.6), 1, rng.randf_range(0.3, 0.7))
	for i in 5:
		stain(rng.randf_range(-walk, walk), rng.randf_range(z_top, z_bot - 8.0), rng.randf_range(0.4, 0.9), 2, 0.8)
	# lots: a house and a drive on each side, 17 m apart
	var houses := ["env_house_a", "env_house_b", "env_house_c"]
	var lot := 17.0
	var zc := z_bot + 6.0
	var k := 0
	while zc > z_top - 20.0:
		for s: float in [-1.0, 1.0]:
			var off := rng.randf_range(-2.0, 2.0)
			var hn: String = houses[(k + (0 if s < 0 else 1)) % houses.size()]
			if rng.randf() < 0.18:
				hn = "env_house_c"
			var hx := s * rng.randf_range(13.6, 15.0)
			prop(hn, Vector3(hx, 0.0, zc + off), 90.0 * s + rng.randf_range(-4.0, 4.0), 1.0)
			# the drive from the kerb to the house
			var dz := zc + off + rng.randf_range(3.0, 4.6)
			paint_rect(splat, s * walk, dz - 1.5, s * 11.0, dz + 1.5, Color(0, 0, 0, 1))
			if rng.randf() < 0.45:
				var car := "env_car_sedan" if rng.randf() < 0.6 else "env_car_pickup"
				prop(car, Vector3(s * rng.randf_range(8.4, 9.6), 0.0, dz), 90.0 * s + rng.randf_range(-12.0, 12.0) + (180.0 if rng.randf() < 0.5 else 0.0), 1.0, 0.0)
			_fence(s, zc + off - lot * 0.5 + 1.0, zc + off + lot * 0.5 - 1.0, dz)
			if k % 2 == (0 if s < 0 else 1):
				var pp := Vector3(s * 6.6, 0.0, zc - 6.0)
				prop("env_powerpole", pp, rng.randf_range(0.0, 360.0), 1.0, 0.28)
		zc -= lot
		k += 1
	# wrecks and roadblocks inside the lane: cover, never a wall
	var zz := z_bot - 14.0
	while zz > z_top + 8.0:
		var roll := rng.randf()
		var x := rng.randf_range(-3.0, 3.0)
		if roll < 0.42:
			var car := "env_car_sedan" if rng.randf() < 0.55 else "env_car_pickup"
			var yaw := rng.randf_range(-35.0, 35.0) + (180.0 if rng.randf() < 0.5 else 0.0)
			var n := prop(car, Vector3(x, 0.0, zz), yaw, 1.0)
			if n:
				var dir := Vector2(sin(deg_to_rad(yaw)), cos(deg_to_rad(yaw)))
				solid_line(Vector2(x, zz) - dir * 1.2, Vector2(x, zz) + dir * 1.2, 1.0)
				stain(x, zz, 2.2, 1, 0.45)
		elif roll < 0.62:
			var n := prop("env_barricade", Vector3(x * 0.8, 0.0, zz), rng.randf_range(-20.0, 20.0), 1.0)
			if n:
				solid_line(Vector2(x * 0.8 - 1.3, zz), Vector2(x * 0.8 + 1.3, zz), 0.8)
		zz -= rng.randf_range(11.0, 17.0)
	# the sides of the walkable strip
	solid_line(Vector2(-half_w - 0.6, z_bot + 2.0), Vector2(-half_w - 0.6, z_top - 4.0), 0.6, false)
	solid_line(Vector2(half_w + 0.6, z_bot + 2.0), Vector2(half_w + 0.6, z_top - 4.0), 0.6, false)


var _fence_mat: ShaderMaterial


## worn picket fence along the front of a lot, open at the drive
func _fence(s: float, z0: float, z1: float, gap_z: float) -> void:
	if _fence_mat == null:
		_fence_mat = ShaderMaterial.new()
		_fence_mat.shader = Rig.CHAR
		var img := Image.create(2, 2, false, Image.FORMAT_RGB8)
		img.fill(Color.WHITE)
		_fence_mat.set_shader_parameter("tex", ImageTexture.create_from_image(img))
		_fence_mat.set_shader_parameter("tint", Color(0.74, 0.7, 0.62))
		_fence_mat.set_shader_parameter("rim_amt", 0.1)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := s * 7.9
	var z := z0
	var box := BoxMesh.new()
	while z < z1:
		if absf(z - gap_z) > 2.1 and rng.randf() > 0.12:
			var h := rng.randf_range(0.75, 0.95)
			box.size = Vector3(0.05, h, 0.16)
			var t := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.1, 0.1), rng.randf_range(-0.08, 0.08))), Vector3(x, h * 0.5, z))
			st.append_from(box, 0, t)
		z += 0.27
	for rail_y: float in [0.28, 0.66]:
		for seg: Vector2 in [Vector2(z0, gap_z - 2.1), Vector2(gap_z + 2.1, z1)]:
			if seg.y - seg.x > 0.4:
				box.size = Vector3(0.04, 0.07, seg.y - seg.x)
				st.append_from(box, 0, Transform3D(Basis(), Vector3(x + s * 0.04, rail_y, (seg.x + seg.y) * 0.5)))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _fence_mat
	set_root.add_child(mi)


## pushes a body out of the solids and keeps it on the walkable strip
func resolve(p: Vector2, r: float, keep_in := true) -> Vector2:
	for s: Dictionary in solids:
		var d: Vector2 = p - s.p
		var m: float = r + s.r
		if absf(d.x) < m and absf(d.y) < m:
			var l := d.length()
			if l < m and l > 0.0001:
				p = s.p + d / l * m
	if keep_in:
		p.x = clampf(p.x, -half_w, half_w)
		p.y = clampf(p.y, z_top - 2.0, z_bot + 1.0)
	return p


## true when a shot from a to b is stopped by tall cover
func blocked(a: Vector2, b: Vector2) -> bool:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return false
	for s: Dictionary in solids:
		if not s.h:
			continue
		var t := clampf((s.p - a).dot(ab) / l2, 0.0, 1.0)
		if (a + ab * t).distance_squared_to(s.p) < s.r * s.r * 0.6:
			return true
	return false
