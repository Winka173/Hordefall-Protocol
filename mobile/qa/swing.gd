extends Node3D
## Pictures of one slash clip, frame by frame, with a blade in the hand: shows where the strike sits and how the
## blade lies in the fist. Args: --hero=id --gun=id --clip=name --frames=N

var out := "F:/HordefallAssets/qa"
var r: Rig
var clip := "slash_r"
var frames := 8
var i := 0
var wait := 0.0


func _ready() -> void:
	var hero := "blade"
	var gun := "katana"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--hero="):
			hero = a.trim_prefix("--hero=")
		elif a.begins_with("--gun="):
			gun = a.trim_prefix("--gun=")
		elif a.begins_with("--clip="):
			clip = a.trim_prefix("--clip=")
		elif a.begins_with("--frames="):
			frames = int(a.trim_prefix("--frames="))
	var arena := Arena.new()
	add_child(arena)
	arena.setup(0, 30.0, 3)
	arena.set_root.visible = false
	r = Rig.make("hero_" + hero, "hero")
	r.position = Vector3(0, 0, -6.0)
	r.rotation.y = -0.9
	add_child(r)
	r.equip(gun, D.hero(hero).h)
	r.hold.want = 0.0
	r.hold.weight = 0.0
	r.play(clip, 0.0, 0.0, true)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 17
	cam.position = Vector3(0, 2.2, 5.0)
	cam.look_at(Vector3(0, 1.0, -6.0))
	var win: Array = Hold._window(r.ap.get_animation(clip))
	print("CLIP %s length %.2f strike %.2f" % [clip, r.length(clip), win[0]])


func _process(dt: float) -> void:
	wait += dt
	if wait < 0.25:
		return
	wait = 0.0
	if i > 0:
		get_viewport().get_texture().get_image().save_png("%s/swing_%s_%02d.png" % [out, clip, i - 1])
	if i >= frames:
		get_tree().quit()
		return
	r.ap.seek(r.length(clip) * i / float(frames - 1), true)
	i += 1
