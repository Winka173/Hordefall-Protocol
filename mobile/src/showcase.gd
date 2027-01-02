class_name Showcase
extends SubViewportContainer
## A hero standing in the interface: his own little world, light and camera, gun at the low ready.

var vp: SubViewport
var rig: Rig
var cam: Camera3D
var hero_id := ""
var gun_id := ""
var body_name := ""
var spin := 0.0
var _drag := false
var zoom := 1.0


func _init() -> void:
	stretch = true
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.6, 0.85)
	env.ambient_light_energy = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, 35, 0)
	key.light_color = Color(1.0, 0.93, 0.82)
	key.light_energy = 1.45
	vp.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, -150, 0)
	rim.light_color = Color(1.0, 0.68, 0.4)      # the low sun behind him
	rim.light_energy = 1.1
	vp.add_child(rim)
	cam = Camera3D.new()
	cam.fov = 26.0
	vp.add_child(cam)
	mouse_filter = Control.MOUSE_FILTER_PASS


func _ready() -> void:
	_frame()


func _frame() -> void:
	cam.position = Vector3(0, 1.25, 5.6 / zoom)
	cam.look_at(Vector3(0, 0.98 + (zoom - 1.0) * 0.12, 0))


func show_hero(id: String, gun := "") -> void:
	var body: String = G.hero_model(id) if G.s.heroes.has(id) else "hero_" + id
	if id == hero_id and gun == gun_id and body == body_name:
		return
	body_name = body
	hero_id = id
	gun_id = gun
	if rig:
		rig.queue_free()
	rig = Rig.make(body, "hero")
	vp.add_child(rig)
	rig.play("relax", 0.0)
	var rank: int = int(G.s.heroes[id].rank) if G.s.heroes.has(id) else 0
	if rank > 0:
		rig.inst("edge", Color(Kit.TIER[mini(rank, 3)], 0.65))
	rig.rotation.y = 0.35
	if gun != "":
		rig.equip(gun, D.hero(id).h)
		rig.hold.low = 1.0 if Hold.GUN[gun].hold in ["rifle", "sniper", "launcher"] else 0.35
		if rig.bladed():
			rig.play("idle" if D.gun(gun).dual else "sword_idle", 0.0)
	rig.scale = Vector3.ONE * 0.01
	create_tween().tween_property(rig, "scale", Vector3.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenDrag and rig:
		rig.rotation.y += e.relative.x * 0.01


func _process(dt: float) -> void:
	if rig and spin != 0.0:
		rig.rotation.y += spin * dt
