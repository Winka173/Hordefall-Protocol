extends "model_shot.gd"
# Walks the play camera along a region. QA_SPOTS holds road coordinates
# "along,across" split by ";": a leading b counts across from the bypass side,
# h0..h12 stands inside a house, and p0..p12 on its porch. QA_LIGHT may list
# several hours. One sheet per map: QA_NAME-<map>.png in QA_DIR.

func light(name):
	var a=g.arena
	if name=="night" and not a.night and a.sector and not a.get_meta("landmark").root.find_children("*","OmniLight3D",true,false):a.sector.glow(a)
	a.night=name=="night"
	a.lighting()

func walk(spot):
	var houses=g.story.district.buildings
	var p
	if spot.begins_with("h") or spot.begins_with("p"):
		var house=houses[mini(int(spot.substr(1)),houses.size()-1)]
		p=house[0]+(Vector2(.4,.9) if spot.begins_with("h") else Vector2(0,4.4*house[4].footprint.y)).rotated(-house[3])
	else:
		var side=g.arena.detour.side if spot.begins_with("b") else 1
		var v=spot.trim_prefix("b").split(",")
		p=Road.street(float(v[0]),float(v[1])*side) if not g.arena.get("area") else g.arena.area.to(Vector2(float(v[0]),float(v[1])))
	p=g.resolve(p,.42)
	g.player.position=g.surface(p)
	g.player.animate(0.,0.,0.)
	g.track(0.)
	for i in 3:g.story.district.reveal(p,.4)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw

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
	var columns=int(option("QA_COLUMNS","2"))
	var cell=int(option("QA_CELL","960"))
	var folder=option("QA_DIR",ProjectSettings.globalize_path("res://../qa"))
	# QA_PLAN="19=res://area_fort_wide.gd,22=…" looks at drafts
	for pair in option("QA_PLAN","").split(",",false):load("res://area.gd").swap[int(pair.get_slice("=",0))]=pair.get_slice("=",1)
	for id in Array(option("QA_MAPS","0").split(",")).map(func(v):return int(v)):
		visit(id)
		var shots=[]
		for hour in option("QA_LIGHT","day").split(","):
			if OS.has_environment("QA_WEATHER"):
				g.op.weather.s.kind=int(OS.get_environment("QA_WEATHER"))
				g.op.weather.s.past=g.op.weather.s.kind
				g.op.weather.s.mix=1.
				g.op.weather.s.wet=0.
				g.op.weather.s.clock=11.
				g.op.weather.blend()
			light(hour)
			g.hud.visible=OS.has_environment("QA_HUD")
			for spot in option("QA_SPOTS","0,0").split(";"):
				await walk(spot)
				var img=root.get_texture().get_image()
				if OS.has_environment("QA_STATS"):print(id," ",hour," ",spot," draw calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
				img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
				img.convert(Image.FORMAT_RGB8)
				shots.append(img)
		var size=shots[0].get_size()
		var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
		sheet.save_png(folder.path_join("%s-%d.png"%[option("QA_NAME","world-14"),id]))
	await done()
