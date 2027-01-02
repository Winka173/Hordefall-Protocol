class_name Rig
extends Node3D
## One painted character: the imported body, our shader with an outline, and clips shared by every body
## of its kind (clips come from F:/RigLibrary through tools/mobile/retarget.py).

const CHAR := preload("res://shaders/char.gdshader")
const OUTLINE := preload("res://shaders/outline.gdshader")
const LOOPS := ["idle", "relax", "run", "runshoot", "walkshoot", "backshoot", "walk", "stagger", "unsteady",
	"limp", "heavy", "charge", "alert", "sword_idle", "jog", "walk_sword"]

static var _mat := {}
static var _lib := {}
static var _src := {}
static var _scene := {}

var skel: Skeleton3D
var ap: AnimationPlayer
var meshes: Array[MeshInstance3D] = []
var model := ""
var cur := ""
var height := 1.8
var hold: Hold
var gun_nodes: Array = []


static func make(model_name: String, lib_name: String, outline := true, folder := "chars", xray := false) -> Rig:
	if model_name == "boss_gunship":
		return Heli.build()      # this one is drawn by code, there is no model file
	var r := Rig.new()
	r.model = model_name
	if not _scene.has(model_name):
		_scene[model_name] = load("res://art/%s/%s.glb" % [folder, model_name])
	var inst: Node3D = _scene[model_name].instantiate()
	r.add_child(inst)
	var sk := inst.find_children("*", "Skeleton3D", true, false)
	for m: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		r.meshes.append(m)
		m.material_override = material(model_name, m, outline, xray)
		m.extra_cull_margin = 1.5
	if not sk.is_empty():
		r.skel = sk[0]
		r.ap = AnimationPlayer.new()
		r.skel.get_parent().add_child(r.ap)
		r.ap.root_node = NodePath("..")
		r.ap.add_animation_library("", _library(lib_name, model_name, r.skel))
	return r


static func material(model_name: String, mi: MeshInstance3D, outline := true, xray := false) -> ShaderMaterial:
	var key := model_name + ("" if outline else "/flat") + ("/xray" if xray else "")
	if _mat.has(key):
		return _mat[key]
	var m := ShaderMaterial.new()
	m.shader = CHAR if model_name != "ally_dog" else _dog(CHAR)
	var src := mi.mesh.surface_get_material(0) as BaseMaterial3D
	if src:
		m.set_shader_parameter("tex", src.albedo_texture)
	if outline:
		var o := ShaderMaterial.new()
		o.shader = OUTLINE if model_name != "ally_dog" else _dog(OUTLINE)
		m.next_pass = o
		if xray:
			var x := ShaderMaterial.new()
			x.shader = load("res://shaders/xray.gdshader")
			o.next_pass = x
	_mat[key] = m
	return m


## The same shader with the dog's own way to move put in front of it (shaders/dog.gdshaderinc).
static func _dog(from: Shader) -> Shader:
	var s := Shader.new()
	s.code = from.code.replace("void vertex() {", "#include \"res://shaders/dog.gdshaderinc\"\nvoid vertex() {\n\tVERTEX = dog(VERTEX);")
	return s


static func _source(lib_name: String) -> Dictionary:
	if _src.has(lib_name):
		return _src[lib_name]
	var sc: Node = (load("res://art/anim/%s.glb" % lib_name) as PackedScene).instantiate()
	var sap: AnimationPlayer = sc.find_children("*", "AnimationPlayer", true, false)[0]
	var ssk: Skeleton3D = sc.find_children("*", "Skeleton3D", true, false)[0]
	var anims := {}
	for n in sap.get_animation_list():
		anims[n] = sap.get_animation(n)
	var d := {"anims": anims, "hips": ssk.get_bone_rest(ssk.find_bone("Hips")).origin.y}
	sc.free()
	_src[lib_name] = d
	return d


static func _library(lib_name: String, model_name: String, sk: Skeleton3D) -> AnimationLibrary:
	var key := lib_name + "/" + model_name
	if _lib.has(key):
		return _lib[key]
	var src := _source(lib_name)
	var hips := sk.find_bone("Hips")
	var k: float = sk.get_bone_rest(hips).origin.y / float(src.hips) if hips >= 0 else 1.0
	var out := AnimationLibrary.new()
	for n: String in src.anims:
		var a: Animation = src.anims[n].duplicate()
		a.loop_mode = Animation.LOOP_LINEAR if n in LOOPS else Animation.LOOP_NONE
		for t in range(a.get_track_count() - 1, -1, -1):
			var bone := a.track_get_path(t).get_concatenated_subnames()
			var type := a.track_get_type(t)
			if sk.find_bone(bone) < 0 or type == Animation.TYPE_SCALE_3D or (type == Animation.TYPE_POSITION_3D and bone != "Hips"):
				a.remove_track(t)
				continue
			a.track_set_path(t, NodePath("%s:%s" % [sk.name, bone]))
			if type == Animation.TYPE_POSITION_3D:
				for i in a.track_get_key_count(t):
					a.track_set_key_value(t, i, a.track_get_key_value(t, i) * k)
		out.add_animation(n, a)
	_lib[key] = out
	return out


func play(n: String, blend := 0.18, speed := 1.0, restart := false) -> void:
	if ap == null or not ap.has_animation(n):
		return
	if cur == n and not restart and ap.is_playing():
		ap.speed_scale = speed
		return
	cur = n
	ap.play(n, blend, speed)
	if restart:
		ap.seek(0.0, true)


func length(n: String) -> float:
	return ap.get_animation(n).length if ap and ap.has_animation(n) else 0.0


var _told := {}        # what each switch was last set to: telling sixty bodies the same thing every frame is not free


func inst(param: StringName, v: Variant) -> void:
	if _told.get(param) == v:
		return
	_told[param] = v
	for m in meshes:
		m.set_instance_shader_parameter(param, v)


func bone_pos(bone: String) -> Vector3:
	var i := skel.find_bone(bone)
	if i < 0:
		return global_position + Vector3.UP
	return skel.global_transform * skel.get_bone_global_pose(i).origin


static func gun_model(id: String) -> Node3D:
	var key := "gun_" + id
	if not _scene.has(key):
		_scene[key] = load("res://art/guns/gun_%s.glb" % id)
	var inst: Node3D = _scene[key].instantiate()
	for m: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		m.material_override = material("gun/" + id, m, true)
	return inst


## puts a gun into the hands; Hold then keeps hands and gun together every frame
func equip(gun_id: String, hero_height := 1.8) -> void:
	for n: Node3D in gun_nodes:
		n.queue_free()
	gun_nodes = []
	if skel == null or not Hold.GUN.has(gun_id):
		return
	if hold == null:
		hold = Hold.new()
		skel.add_child(hold)
		hold.setup(skel, hero_height)
	for i in (2 if Hold.GUN[gun_id].hold == "dual" else 1):
		var n := gun_model(gun_id)
		skel.add_child(n)
		gun_nodes.append(n)
	hold.equip(gun_id, gun_nodes, float(Hold.GUN[gun_id].get("scale", 1.0)), float(Hold.GUN[gun_id].get("stretch", 1.0)))


## a cut from Hold.CUTS ("s1~" = the same one with the other hand); the edge passes ahead after `wind` seconds
func swing(cut: String, wind: float, dur: float) -> void:
	var mirror := cut.ends_with("~")
	var e: Array = Hold.CUTS.get(cut.trim_suffix("~"), [])
	if hold and ap and not e.is_empty() and ap.has_animation(e[0]):
		hold.swing(ap.get_animation(e[0]), e, wind, dur, mirror)


## the weapon in hand is a blade carried by the clips themselves
func bladed() -> bool:
	return hold != null and Hold.GUN.get(hold.gun_id, {}).has("blade")
