extends Node
## Pictures of the screens that the other picture tests leave out: title, shop, settings, pause.

var out := "F:/HordefallAssets/qa"
var main: Node


func _ready() -> void:
	main = get_parent()
	G.s = G.fresh()
	G.s.cleared = 14
	G.s.scrap = 18450
	G.s.gem = 129
	G.unlock_by_progress()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			T.lang = a.trim_prefix("--lang=")
			G.s.lang = T.lang
	_run()


func shot(n: String, wait := 1.4) -> void:
	await get_tree().create_timer(wait, true, false, true).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/kit_%s.png" % [out, n])


func _run() -> void:
	main.go("title")
	await shot("title", 2.2)
	main.go("shell", "shop")
	await shot("shop")
	main.go("shell", "home")
	main.screen.settings()
	await shot("settings")
	main.battle(12)
	await shot("hud", 6.0)
	main.screen.hud._pause(true)
	await shot("pause", 0.8)
	print("UIKIT OK")
	get_tree().quit()
