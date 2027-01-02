extends Node
## Starts the game the way a player does (title, touch, camp, fight) and saves a picture of each step.
var t := 0.0
var step := 0
var main: Node
var shown := false
var begun := false
var ms := 0
var ahead := -1.0
var worst := 0.0
func _ready() -> void:
	main = get_parent()
	G.s = G.fresh()
	main.go("title")
	main.read_ahead()
func _shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("F:/HordefallAssets/qa/boot_%s.png" % n)
func _process(dt: float) -> void:
	t += dt
	if step < 2:
		worst = maxf(worst, dt)
		if ahead < 0.0 and ResourceLoader.load_threaded_get_status("res://old/main.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
			ahead = t
			print("READ AHEAD in %.1f s, slowest menu frame %.0f ms" % [t, worst * 1000.0])
	if step == 0 and t > 1.2:
		_shot("title")
		main.go("shell", "home")
		step = 1
	elif step == 1 and ((ahead > 0.0 and t > ahead + 0.5) or t > 15.0):
		_shot("home")
		ms = Time.get_ticks_msec()
		main.battle(1)
		step = 2
	elif step == 2 and main.waiting and main.waiting._t > 0.0 and not shown:
		shown = true
		_shot("wait")
	elif step == 2 and main.screen is Battle and not begun:
		begun = true
		t = 3.0
		print("WAITED %d ms" % (Time.get_ticks_msec() - ms))
	elif begun and t > 5.5:
		_shot("fight")
		print("BOOT OK screen=", main.screen.get_script().resource_path)
		get_tree().quit()
