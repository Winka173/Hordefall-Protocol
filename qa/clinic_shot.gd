extends "world_shot.gd"
# One load, all pictures of a planned region: a sheet of QA_SPOTS at the play
# camera for every hour in QA_LIGHT (see world_shot.gd), then the whole map from
# above as QA_NAME-over.png unless QA_VIEW=play.
func walk(spot):
	await super.walk(spot)
	for i in 20:g.air.tick(g,.05)
	await process_frame
	await RenderingServer.frame_post_draw

func done():
	if option("QA_VIEW","")!="play":await above()
	await super.done()

func above():
	light("day")
	g.hud.visible=false
	g.arena.fog.visible=false
	print("missed ",g.arena.area.missed)
	var list=g.arena.get_meta("district").buildings
	for i in list.size():print("house ",i," ",list[i][0].round()," ",list[i][4].get("address",-1))
	var cam=g.camera
	cam.far=600.
	cam.size=float(option("QA_SIZE","300"))
	g.player.position=g.surface(Vector2.ZERO)
	for i in 3:
		cam.position=Vector3(0,200,130 if OS.has_environment("QA_TILT") else .01)
		cam.look_at(Vector3.ZERO)
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(option("QA_DIR",ProjectSettings.globalize_path("res://../qa")).path_join(option("QA_NAME","clinic")+"-over.png"))
