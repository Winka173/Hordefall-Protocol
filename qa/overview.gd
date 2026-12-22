extends SceneTree
var game
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()
func run():
	game.setting_fx=false
	game.sound.settings(false,false)
	game.choice("start")
	game.choice("skip")
	game.hud.hide()
	for id in [0,1,3,6,8,11,12]:
		if id==12:
			game.start(false,"classic")
			game.room=1
		else:game.story.zone=id
		game.begin(120)
		game.camera.size=36.
		game.camera.position=Vector3(0,32,21)
		game.camera.look_at(Vector3.ZERO)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/map"+str(id)+".png"))
	quit()

