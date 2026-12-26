extends "light_shot.gd"
# The sample scene of the grown bodies: hero and infected in motion on one spot.
# Start with "-- --flesh" for the new look, without it for the old one.
#   QA_MAPS, QA_SPOT, QA_HOURS as in light_shot.gd   QA_SIZES camera heights
#   QA_OUT folder, one picture per hour, spot and size

func pack():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	seed(5)
	var me=g.flat(g.player)
	for i in int(option("QA_FOES","11")):
		var at=me+Vector2.from_angle(i*2.39996+.9)*(2.6+.42*i)*Vector2(1.3,.95)
		g.spawn([1,2,3][i%3],g.resolve(at,.45),0,true)
		var z=g.enemies[-1]
		z.feel.erase("enter")
		z.airborne=0.
		z.cooldown=99.
		z.quirk=fposmod(i*.37,1.)
		z.reach_weight=float(i<4)
		g.feel.Rags.dress(g,z)
		var way=g.flat(z).direction_to(me)
		z.rotation.y=atan2(way.x,way.y)
		for k in 30+i*7:z.animate(1./60.,1.7,0.)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var out=option("QA_OUT","user://")
	DirAccess.make_dir_recursive_absolute(out)
	for id in Array(option("QA_MAPS","0").split(",")).map(func(v):return int(v)):
		var began=Time.get_ticks_msec()
		visit(id)
		print("map ",id," ready in ",Time.get_ticks_msec()-began," ms, sown ",g.arena.get_meta("sown",0))
		g.banner=0.
		g.set_process(false)
		g.set_physics_process(false)
		for spot in option("QA_SPOT","start").split(";"):
			place(spot)
			pack()
			var p=g.player
			p.firing_pose=true
			for k in 40:p.animate(1./60.,4.83,.5)
			for clock in option("QA_HOURS","12,23").split(","):
				sky(int(option("QA_KIND","0")),float(clock))
				g.lamp.visible=true
				for size in option("QA_SIZES","15,18.8").split(","):
					await still()
					g.camera.size=float(size)
					g.hud.visible=OS.has_environment("QA_HUD")
					for i in 2:await process_frame
					await RenderingServer.frame_post_draw
					print("tris ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
					root.get_texture().get_image().save_jpg(out.path_join("%d-%s-h%s-c%s.jpg"%[id,spot.replace(":","_").replace(",","_"),clock,size]),.93)
	await done()
