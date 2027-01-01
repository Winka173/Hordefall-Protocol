extends Node3D
## First picture of the new art: the hero and some infected on the suburb street.

var out := "F:/HordefallAssets/qa"
var t := 0.0
var shots := 0
var cam: Camera3D
var hero: Rig


func _ready() -> void:
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 90.0, 7)
	cam = Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 34.0
	add_child(cam)
	var focus := Vector3(0, 0, -20.0)
	cam.position = focus + Vector3(0, 17.0, 10.5)
	cam.look_at(focus + Vector3(0, 0.8, -2.5))
	hero = Rig.make("hero_striker", "hero")
	hero.position = focus + Vector3(0.4, 0, 1.0)
	hero.rotation.y = PI
	add_child(hero)
	hero.play("walkshoot")
	print("hero tree: ", hero.skel.get_path(), " scale ", hero.skel.get_parent().scale, " anims ", hero.ap.get_animation_list().size())
	var clips := ["walk", "unsteady", "stagger", "limp", "run", "attack", "scream", "die_back"]
	for i in 14:
		var z := Rig.make("zed_walker", "zed")
		z.position = focus + Vector3(randf_range(-5.5, 5.5), 0, randf_range(-14.0, -3.0))
		z.rotation.y = randf_range(-0.5, 0.5)
		add_child(z)
		z.play(clips[i % clips.size()])
		z.ap.seek(randf() * 0.8, true)
		if i == 3:
			z.inst("status", Color(1.0, 0.45, 0.1, 1.0))
		if i == 4:
			z.inst("frost", 1.0)
		if i == 5:
			z.inst("flash", Color(1, 1, 1, 0.9))


func _process(dt: float) -> void:
	t += dt
	if (shots == 0 and t > 1.2) or (shots == 1 and t > 1.8):
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/look_%d.png" % [out, shots])
		shots += 1
		if shots == 1:
			var f := hero.position
			cam.position = f + Vector3(2.2, 2.4, -3.6)
			cam.look_at(f + Vector3(0, 1.1, 0))
	if shots >= 2:
		get_tree().quit()
