extends "dawn_shot.gd"
# One load of a region, then all its pictures in one go, to spare the machine.
# QA_MAPS picks it, QA_NAME names the files: NAME-over.png and NAME-<light>.png
# for QA_SPOTS at every hour in QA_LIGHT. QA_VIEW=none leaves the overhead out.
func visit(id):
	if OS.has_environment("QA_DARK"):g.op.s.condition=g.op.Rules.DARK
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=3
	g.op.s.version=preload("res://region.gd").VERSION
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	if g.state=="flight":g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.story.radio_time=0.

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
	var t=Time.get_ticks_msec()
	print("first region ready at ms ",t)
	visit(int(option("QA_MAPS","9")))
	print("load ms ",Time.get_ticks_msec()-t)
	var area=g.arena.area
	var tally={}
	for v in area.missed:
		var p=v[1] if v[1] is Vector2 else Vector2(v[1][0],v[1][1])
		tally.get_or_add(v[0],[]).append(Vector2i(p))
	for k in tally:print("missed ",k," ",str(tally[k]).left(260))
	for h in g.arena.get_meta("district").buildings:print("house ",Vector2i(h[0])," ",area.district(h[0]).name)
	# Only asks whether the region loads, works without a window.
	if option("QA_VIEW","over")=="load":return await done()
	var name=option("QA_NAME","rail")
	light("day")
	g.hud.visible=false
	var cam=g.camera
	if option("QA_VIEW","over")=="over":
		g.arena.fog.visible=false
		var old=[cam.far,cam.size]
		cam.far=600.
		cam.size=float(option("QA_SIZE","310"))
		g.player.position=g.surface(Vector2.ZERO)
		for i in 3:
			cam.position=Vector3(0,200,130)
			cam.look_at(Vector3.ZERO)
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../qa/%s-over.png"%name)
		cam.far=old[0]
		cam.size=old[1]
		g.arena.fog.visible=true
	for hour in option("QA_LIGHT","day").split(","):
		light(hour)
		var shots=[]
		for spot in option("QA_SPOTS","0,0").split(";"):
			await walk(spot)
			var img=root.get_texture().get_image()
			print(hour," ",spot," draw calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			img.resize(640,640*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
		var s=shots[0].get_size()
		var sheet=Image.create(s.x*mini(3,shots.size()),s.y*ceili(shots.size()/3.),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,s),Vector2i(i%3*s.x,i/3*s.y))
		sheet.save_png("res://../qa/%s-%s.png"%[name,hour])
	await done()
