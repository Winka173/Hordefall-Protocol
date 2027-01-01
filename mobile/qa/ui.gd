extends Node
## Pictures of the base screens. Uses a rich test save.

var out := "F:/HordefallAssets/qa"
var pages := ["home", "heroes", "armory", "stages", "brief", "result"]
var i := 0
var t := 0.0
var main: Node


func _ready() -> void:
	main = get_parent()
	G.s = G.fresh()
	G.s.cleared = 6
	G.s.scrap = 18450
	G.s.blueprint = 12
	G.s.core = 2
	G.s.gem = 129
	G.s.stars = {"1": 3, "2": 3, "3": 2, "4": 3, "5": 1, "6": 2}
	G.unlock_by_progress()
	G.s.arsenal.smg.el = D.FIRE
	G.s.arsenal.smg.form = 0
	G.s.arsenal.smg.lv = 12
	G.s.arsenal.smg.tier = 1
	G.s.arsenal.shotgun.el = D.ELEC
	G.s.arsenal.shotgun.form = 3
	G.s.arsenal.shotgun.lv = 9
	G.s.heroes.striker.lv = 14
	G.s.heroes.striker.nodes[0] = 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			T.lang = a.trim_prefix("--lang=")
			G.s.lang = T.lang
	_open()


func _open() -> void:
	var p: String = pages[i]
	if p == "result":
		main.go("shell", "home")
		var r: CanvasLayer = load("res://src/result.gd").new()
		r.res = {"win": true, "stage": 7, "stars": 3, "scrap": 412, "xp": 55, "blueprint": 2, "core": 0, "kills": 86, "reacts": 14, "swaps": 11, "good_swaps": 7, "time": 172.0, "first": true, "side": true, "level_up": 15, "unlocked": [["gun", "launcher"]]}
		r.main = main
		main.screen.add_child(r)
	elif p == "brief":
		main.go("shell", "stages")
		main.screen.page_node.brief(7)
	else:
		main.go("shell", p)


func _process(dt: float) -> void:
	t += dt
	if t > (2.6 if pages[i] == "result" else 1.3):
		get_viewport().get_texture().get_image().save_png("%s/ui_%s.png" % [out, pages[i]])
		i += 1
		t = 0.0
		if i >= pages.size():
			get_tree().quit()
		else:
			_open()
