extends Node3D
## Where a stage load spends its time: --regions=0,3 . Prints the laps of old/geometry.gd, longest first.

const Geo := preload("res://old/geometry.gd")


func _ready() -> void:
	var regions := [0]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--regions="):
			regions = Array(a.trim_prefix("--regions=").split(",")).map(func(x): return int(x))
	await get_tree().process_frame
	if "--split" in OS.get_cmdline_user_args():
		var a := Time.get_ticks_msec()
		var ps: PackedScene = load("res://old/main.tscn")
		var b := Time.get_ticks_msec()
		var n := ps.instantiate()
		var c := Time.get_ticks_msec()
		n.preview = true
		add_child(n)
		print("SPLIT load %d, instantiate %d, ready %d" % [b - a, c - b, Time.get_ticks_msec() - c])
		n.queue_free()
		await get_tree().process_frame
	for r: int in regions:
		Geo.laps = {}
		Geo.lapped = Time.get_ticks_usec()
		var t0 := Time.get_ticks_msec()
		var ao := ArenaOpen.new()
		add_child(ao)
		ao.setup_open(r, 80.0, 36, 3)
		Geo.lap("after the map")
		var t1 := Time.get_ticks_msec()
		await get_tree().process_frame
		await get_tree().process_frame
		print("LOAD region %d: %d ms, first frames %d ms" % [r, t1 - t0, Time.get_ticks_msec() - t1])
		var rows := []
		for k: String in Geo.laps:
			rows.append([Geo.laps[k] / 1000, k])
		rows.sort_custom(func(a, b): return a[0] > b[0])
		for row: Array in rows.slice(0, 16):
			print("  LAP %5d %s" % row)
		ao.queue_free()
		await get_tree().process_frame
	get_tree().quit()
