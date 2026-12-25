extends "world_shot.gd"
# Pictures of Dawn Field as the fourth region, in deep night. QA_VIEW=over draws it from high above, otherwise
# QA_LIGHT=real QA_DARK=1 shows a true night as the blackout rule makes it.
# QA_SPOTS are walked with the play camera (see world_shot.gd). QA_MAPS picks it.
func visit(id):
	if OS.has_environment("QA_DARK"):g.op.s.condition=g.op.Rules.DARK
	super.visit(id)
	g.room=3
	g.begin(120)
	if g.state=="flight":g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func light(name):
	if name=="real":
		if OS.has_environment("QA_CLOCK"):g.op.weather.s.clock=float(OS.get_environment("QA_CLOCK"))
		for i in 30:g.op.weather.tick(g,.1)
		return
	super.light(name)

func run():
	if option("QA_VIEW","")!="over":return await super.run()
	g.sound.settings(false,false)
	g.setting_fx=false
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var id=int(option("QA_MAPS","29"))
	for pair in option("QA_PLAN","").split(",",false):load("res://area.gd").swap[int(pair.get_slice("=",0))]=pair.get_slice("=",1)
	visit(id)
	light(option("QA_LIGHT","day"))
	g.hud.visible=false
	g.arena.fog.visible=false
	print("missed ",g.arena.area.missed)
	for i in g.arena.get_meta("district").buildings.size():
		var h=g.arena.get_meta("district").buildings[i]
		print("house ",i," ",h[0].round()," ",h[4].get("address",-1))
	var cam=g.camera
	cam.far=600.
	cam.size=float(option("QA_SIZE","215"))
	var at=option("QA_AT","0,0").split(",")
	g.player.position=g.surface(Vector2.ZERO)
	for i in 3:
		cam.position=Vector3(float(at[0]),200,float(at[1])+(.01 if OS.has_environment("QA_FLAT") else 130.))
		cam.look_at(Vector3(float(at[0]),0,float(at[1])))
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(option("QA_DIR",".").path_join(option("QA_NAME","dawn-over")+".png"))
	await done()

# Lamps and mist belong to the air layer, which needs a moment to settle.
func walk(spot):
	await super.walk(spot)
	for i in 30:g.air.tick(g,.05)
	await process_frame
	await RenderingServer.frame_post_draw
