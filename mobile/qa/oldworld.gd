extends Node3D
## Boots one region of the earlier game inside the mobile project and looks at it. Args: --map=N (index of
## the earlier Catalog.MAPS, 7 = Last Fill). Prints how long the build took.

var out := "F:/HordefallAssets/qa"


func _ready() -> void:
	var map := 7
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--map="):
			map = int(a.trim_prefix("--map="))
	var t0 := Time.get_ticks_msec()
	var game = load("res://old/main.tscn").instantiate()
	game.preview = true
	add_child(game)
	game.sound.settings(false, false)
	game.setting_fx = false
	game.launching = true
	game.chosen_seed = 53808
	game.start(false, "expedition")
	game.choice("skip")
	var t1 := Time.get_ticks_msec()
	game.op.s.map = map
	game.story.zone = game.op.FORMS[map]
	game.room = 1
	game.expedition = game.Expedition.new()
	game.op.team = game.op.Squad.new()
	game.op.director = game.op.Events.new()
	game.op.threat = game.op.Threat.new()
	game.begin(120)
	var area = game.arena.area
	var start: Vector2 = area.start_point() if area else Vector2.ZERO
	print("BUILT first=%d ms region=%d ms walls=%d area=%s start=%s limit=%s" % [t1 - t0, Time.get_ticks_msec() - t1, game.arena.walls.size(), area != null, start, game.world_limit])
	game.hud.visible = false
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	cam.fov = 38
	cam.far = 900.0
	var views := [[Vector3(0, 19, 12), 0.0], [Vector3(0, 60, 40), 0.0], [Vector3(0, 230, 10), 0.0]]
	for i in views.size():
		var off: Vector3 = views[i][0]
		cam.position = Vector3(start.x, 0, start.y) + off
		cam.look_at(Vector3(start.x, 1.0, start.y))
		await get_tree().create_timer(1.0 if i == 0 else 0.4).timeout
		get_viewport().get_texture().get_image().save_png("%s/oldworld_%d_%d.png" % [out, map, i])
	print("FPS ", Engine.get_frames_per_second(), " objects ", Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
