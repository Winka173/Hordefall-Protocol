extends SceneTree
var game
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func snap(title):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/"+title+".png"))

func run():
	await snap("start")
	game.choice("start")
	for i in 455:
		if game.state=="flight":
			game.story.craft.fly(game,1./30)
			game.update_effects(1./30)
		else:game.tick(1./30)
		if i in [45,176,248,303,318,336,349,365,374,385,397,423,450]:await snap("flight"+str(i))
	game.player.position=game.world(game.story.target)
	game.story.update(game,.28)
	game.track(0)
	await snap("search")
	game.choice("interact")
	game.mobile=true
	game.open_panel("options")
	await snap("settings")
	game.sound.settings(false,false)
	await create_timer(.35).timeout
	quit()
