extends "model_shot.gd"
# The map overlay over a long street.
func run():
	g.sound.settings(false,false)
	g.mobile=true
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	g.language=1
	g.player.position=g.surface(Road.street(-64,2))
	g.track(0.)
	g.desk.open(g,"atlas")
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(option("QA_DIR",".").path_join("map.png"))
	print("state ",g.state)
	await done()
