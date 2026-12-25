extends "model_shot.gd"
# Helper for drawing set pieces: writes walls, roads and places of the wide
# regions as JSON and a tilted picture around the relay. QA_ONLY=ids QA_OUT=dir
func run():
	g.sound.settings(false,false)
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var out=option("QA_OUT","")
	for v in option("QA_ONLY","0,1,2,3,4,5,6,7,8,9,10").split(","):
		var id=int(v)
		visit(id)
		var a=g.arena.area
		var p2=func(p):return [snappedf(p.x,.01),snappedf(p.y,.01)]
		var data={"start":p2.call(a.start_point()),"turn":a.plan.TURN,"mark":a.plan.MARK,
			"walls":g.arena.walls.map(func(w):return [p2.call(w[0]),snappedf(w[1],.001),p2.call(w[2]),w.size()]),
			"shapes":a.shapes.map(func(s):return Array(s).map(p2)),"roads":a.roads.map(func(r):return [r.name,r.half,Array(r.points).map(p2)]),
			"places":a.places.map(func(q):return p2.call(q.pos)),"works":a.works.map(func(q):return p2.call(q[0])),"posts":a.posts.map(p2),
			"evac":g.expedition.evac.sites.map(p2),"spots":g.story.spots.map(func(s):return [s.kind,p2.call(s.pos)]),
			"objects":g.op.front.objects.map(func(o):return [o.kind,p2.call(o.pos)]),
			"houses":g.story.district.buildings.map(func(b):return [p2.call(b[0]),b[3]])}
		var f=FileAccess.open("%s/g%d.json"%[out,id],FileAccess.WRITE)
		f.store_string(JSON.stringify(data))
		f.close()
		print("dump ",id," ",g.arena.walls.size())
		if DisplayServer.get_name()=="headless":continue
		g.arena.night=false
		g.arena.lighting()
		g.hud.visible=false
		g.arena.fog.visible=false
		g.player.position=g.surface(Vector2.ZERO)
		g.track(0.)
		g.camera.size=84.
		g.camera.far=400.
		g.camera.position+=g.camera.basis.z*60.
		for i in 2:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("%s/g%d.jpg"%[out,id],.9)
	quit()
