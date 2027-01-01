extends Node
## Starts the game the way a player does (title, touch, camp, fight) and saves a picture of each step.
var t := 0.0
var step := 0
var main: Node
func _ready() -> void:
	main = get_parent()
	G.s = G.fresh()
	main.go("title")
func _shot(n: String) -> void:
	get_viewport().get_texture().get_image().save_png("F:/HordefallAssets/qa/boot_%s.png" % n)
func _process(dt: float) -> void:
	t += dt
	if step == 0 and t > 1.2:
		_shot("title")
		main.go("shell", "home")
		step = 1
	elif step == 1 and t > 2.4:
		_shot("home")
		main.battle(1)
		step = 2
	elif step == 2 and t > 5.5:
		_shot("fight")
		print("BOOT OK screen=", main.screen.get_script().resource_path)
		get_tree().quit()
