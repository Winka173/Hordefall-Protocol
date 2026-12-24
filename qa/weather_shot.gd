extends "model_shot.gd"
# Contact sheet of skies. QA_SKY lists "weather:hour" pairs, QA_MAPS the maps,
# QA_SPOT the stand in road coordinates, QA_FLASH=1 stops on a lightning stroke.
const W=preload("res://weather.gd")

func sky(kind,clock):
	var w=g.op.weather
	w.s.merge({"kind":kind,"past":kind,"then":-1,"mix":1.,"clock":float(clock),"wet":W.LOOK.wet[kind],"lay":W.LOOK.lay[kind],"cover":kind if W.LOOK.lay[kind]>0. else -1},true)
	w.told=true
	w.masked=0.
	w.next_flash=99.
	w.blend()
	w.dark=W.sample(clock)[6]
	g.arena.night=w.dark>.45
	if g.arena.night and g.arena.sector and g.arena.get_meta("landmark").root.find_children("*","OmniLight3D",true,false).is_empty():g.arena.sector.glow(g.arena)
	w.light(g.arena)
	for i in 6:w.tick(g,.2)
	for i in 5:g.air.tick(g,.3)
	if OS.has_environment("QA_FLASH"):
		w.flash=float(option("QA_FLASH","1"))
		w.light(g.arena)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.reduced=OS.has_environment("QA_LOW")
	g.language=int(option("QA_LANG","0"))
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var columns=int(option("QA_COLUMNS","2"))
	var cell=int(option("QA_CELL","960"))
	for id in Array(option("QA_MAPS","0").split(",")).map(func(v):return int(v)):
		visit(id)
		var shots=[]
		for pair in option("QA_SKY","0:12").split(","):
			var row=pair.split(":")
			var at=option("QA_SPOT","-3,-1").split(",")
			g.player.position=g.surface(g.resolve(Road.street(float(at[0]),float(at[1])),.42))
			g.player.animate(0.,0.,0.)
			for z in g.enemies:z.queue_free()
			g.enemies.clear()
			for i in int(option("QA_FOES","0")):
				var foe=Road.street(float(at[0])-11.+i*4.4,float(at[1])+[2.4,-2.,3.,-3.2,1.][i%5])
				g.spawn(1+i%5,g.resolve(foe,.45),0,true)
				g.enemies.back().rotation.y=i
			if row[0]=="old":
				g.arena.night=float(row[1])>19. or float(row[1])<5.
				g.op.weather.rainfall.visible=false
				g.op.weather.haze.visible=false
				g.arena.vapor.set_shader_parameter("density",0.)
				g.arena.sun.look_at_from_position(Vector3.ZERO,Vector3(.73,-.87,-.83))
				W.plain(g.arena)
				for i in 5:g.air.tick(g,.3)
			else:sky(int(row[0]),float(row[1]))
			g.track(0.)
			for i in 3:g.story.district.reveal(g.flat(g.player),.4)
			g.hud.visible=OS.has_environment("QA_HUD")
			for i in 3:await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			print(id," ",pair," draw calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
		var size=shots[0].get_size()
		var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
		sheet.save_png(option("QA_DIR",ProjectSettings.globalize_path("res://../qa")).path_join("%s-%d.png"%[option("QA_NAME","weather"),id]))
	await done()
