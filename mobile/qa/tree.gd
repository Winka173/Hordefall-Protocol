extends Node
## Pictures of the hero screen, the skill tree and the camp. Uses a test save.

var out := "F:/HordefallAssets/qa"
var pages := ["heroes", "tree0", "tree1", "tree3", "camp"]
var i := 0
var t := 0.0
var main: Node


func _ready() -> void:
	main = get_parent()
	G.s = G.fresh()
	G.s.cleared = 26
	G.s.scrap = 18450
	G.s.blueprint = 12
	G.s.core = 2
	G.s.gem = 129
	G.unlock_by_progress()
	G.s.heroes.striker.lv = 31
	G.s.heroes.striker.rank = 1
	G.s.heroes.striker.tree = {"a1": 3, "a2": 2, "a4": 1, "b1": 2}
	if OS.get_cmdline_user_args().has("--blade"):
		# the swordsman's screen and the home screen, with the second blade open and picked
		G.s.cleared = 30
		G.unlock_by_progress()
		G.s.hero = "blade"
		G.s.heroes.blade.lv = 17
		G.s.guns = ["katana", "rifle"]
		G.s.arsenal.katana.el = D.FIRE
		G.s.arsenal.katana.form = 4
		pages = ["heroes", "armory", "rack", "home"]
	_open()


func _open() -> void:
	var p: String = pages[i]
	if p in ["home", "armory"]:
		main.go("shell", p)
	elif p == "rack":
		main.go("shell", "armory")
		await get_tree().process_frame
		await get_tree().process_frame
		(main.screen.page_node.get_child(0) as ScrollContainer).scroll_vertical = 99999      # the blades, at the foot of the page
	elif p == "camp":
		main.go("shell", "home")
		main.screen.camp_sheet()
	else:
		main.go("shell", "heroes")
		if p.begins_with("tree"):
			main.screen.page_node._tree(int(p.trim_prefix("tree")))


func _process(dt: float) -> void:
	t += dt
	if t > 1.4:
		get_viewport().get_texture().get_image().save_png("%s/tree_%s.png" % [out, pages[i]])
		i += 1
		t = 0.0
		if i >= pages.size():
			get_tree().quit()
		else:
			_open()
