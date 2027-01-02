extends Node3D
## Both sides of a region's street seen from the centre line, to check which way the scenery faces.
## Args: --region=N (index in D.REGIONS), --prop=name (one prop turned four ways). Run with --resolution 1920x1080.

var out := "F:/HordefallAssets/qa"


func _ready() -> void:
	var region := 5
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--region="):
			region = int(a.trim_prefix("--region="))
	var one := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prop="):
			one = a.trim_prefix("--prop=")
	var arena := Arena.new()
	add_child(arena)
	arena.setup(region, 60.0, 7)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 55
	if one != "":
		# four copies turned 0, 90, 180, 270 degrees, seen from +Z: the third one shows the face the street sees
		for k in 4:
			arena.prop(one, Vector3(-21.0 + k * 14.0, 0.0, 40.0), 90.0 * k, 1.0)
		cam.position = Vector3(0.0, 14.0, 70.0)
		cam.look_at(Vector3(0.0, 2.0, 40.0))
		await get_tree().create_timer(0.8).timeout
		get_viewport().get_texture().get_image().save_png("%s/turn_%s.png" % [out, one])
		get_tree().quit()
		return
	var views := [[-1.0, -18.0], [1.0, -18.0], [-1.0, -44.0], [1.0, -44.0]]
	for i in views.size():
		var s: float = views[i][0]
		var z: float = views[i][1]
		cam.position = Vector3(-s * 5.0, 8.0, z)
		cam.look_at(Vector3(s * 16.0, 3.0, z))
		await get_tree().create_timer(0.8 if i == 0 else 0.3).timeout
		get_viewport().get_texture().get_image().save_png("%s/street_%d_%d.png" % [out, region, i])
	get_tree().quit()
