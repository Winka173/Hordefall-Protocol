extends Node
## How long each script of the old world takes to read, children first by the order the engine asks: longest first.

func _ready() -> void:
	var rows := []
	var t := Time.get_ticks_msec()
	for f in DirAccess.get_files_at("res://old"):
		if f.ends_with(".gd"):
			var a := Time.get_ticks_usec()
			load("res://old/" + f)
			rows.append([(Time.get_ticks_usec() - a) / 1000, f])
	print("ALL %d ms, %d scripts" % [Time.get_ticks_msec() - t, rows.size()])
	rows.sort_custom(func(a, b): return a[0] > b[0])
	for r: Array in rows.slice(0, 12):
		print("  %5d %s" % r)
	get_tree().quit()
