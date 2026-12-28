extends "flesh_shot.gd"
# Alphas fighting: each one gets a few seconds of play against a hero who walks
# round it, and one row of moments. QA_IDS=0,3,..  QA_STEPS moments  QA_OUT file
func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	place(option("QA_SPOT","start"))
	sky(0,12.)
	g.set_process(false)
	g.set_physics_process(false)
	g.preview=false
	var ids=Array(option("QA_IDS","0,3,7,12").split(",")).map(func(v):return int(v))
	var steps=int(option("QA_STEPS","6"))
	var cell=Vector2i(480,300)
	var sheet=Image.create(cell.x*steps,cell.y*ids.size(),false,Image.FORMAT_RGB8)
	var home=g.flat(g.player)
	var said={}
	for row in ids.size():
		for z in g.enemies.duplicate():
			if z.has_meta("alpha_state"):g.op.threat.alpha.cleanup(z)
			z.queue_free()
		g.op.threat.alpha.moves.clear(g)
		g.enemies.clear()
		g.current_boss=null
		g.player.position=g.surface(home)
		g.op.threat.boss(g,g.resolve(home+Vector2(4.2,-2.),.8),ids[row])
		var z=g.current_boss
		z.vitality=100000.
		z.health=z.vitality
		z.set_meta("ability",.1)
		var at=0
		var last=""
		var wait=0.
		for i in 900:
			if at>=steps:break
			g.state="play"
			g.banner=0.
			g.toast=0.
			g.player.health=100.
			var p=g.flat(g.player)
			var way=(home-p)*.3+(p-g.flat(z)).normalized()*(.7 if p.distance_to(g.flat(z))<4. else -.5)+Vector2.from_angle(i*.02)*.7
			g.move_id=0
			g.stick=Vector2(way.x,way.y/1.48).limit_length(1.)
			g.aim=p.direction_to(g.flat(z))
			g.firing=i%60>25
			g.tick(1./30.)
			if not is_instance_valid(z):break
			var a=z.get_meta("alpha_state")
			if a.cast!=last:
				last=a.cast
				if last:said[last]=true
				wait=.45
			wait-=1./30.
			# The middle of every wind-up and the moment after the blow.
			if wait<=0. and wait>-1./30. or i%45==44:
				g.hud.visible=false
				g.camera.size=15.
				await process_frame
				await RenderingServer.frame_post_draw
				var img=root.get_texture().get_image()
				var k=img.get_height()/15.
				var mid=g.camera.unproject_position(z.position+Vector3(0,1.4,0))*float(img.get_width())/g.get_viewport().get_visible_rect().size.x
				var box=Vector2i(Vector2(cell)*k*9./cell.y)
				img=img.get_region(Rect2i(Vector2i(mid)-box/2,box))
				img.resize(cell.x,cell.y,Image.INTERPOLATE_LANCZOS)
				img.convert(Image.FORMAT_RGB8)
				sheet.blit_rect(img,Rect2i(Vector2i.ZERO,cell),Vector2i(at*cell.x,row*cell.y))
				at+=1
	sheet.save_jpg(option("QA_OUT","user://alphas")+".jpg",.92)
	print("moves seen ",said.keys())
	print("PASS []")
	quit()
