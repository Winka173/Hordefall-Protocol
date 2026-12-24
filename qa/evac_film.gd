extends "operation.gd"
# Pictures of the crash and of the departures at the moments that matter.
# QA_PART: crash, park, lift or a list of departure kinds. QA_NIGHT: dark sky.
func shade(dark):
	if dark:
		g.arena.night=true
		g.air.dusk=1.
		if g.op.weather.active:
			g.op.weather.s.clock=22.6
			g.op.weather.blend()
		g.arena.lighting()
	RenderingServer.global_shader_parameter_set("sky_dark",float(dark))

func sheet(shots,name):
	var out=Image.create(1280,360*ceili(shots.size()*.5),false,Image.FORMAT_RGB8)
	for i in shots.size():out.blit_rect(shots[i],Rect2i(0,0,640,360),Vector2i(i%2*640,i/2*360))
	out.save_png(ProjectSettings.globalize_path("res://../qa/evac-"+name+".png"))

func grab():
	g.hud.queue_redraw()
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var shot=root.get_texture().get_image()
	print("draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," tris ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	shot.convert(Image.FORMAT_RGB8)
	shot.resize(640,360,Image.INTERPOLATE_LANCZOS)
	return shot

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.reduced=OS.has_environment("QA_LOW")
	var dark=OS.has_environment("QA_NIGHT")
	var tag="-night" if dark else ""
	if g.reduced:tag+="-low"
	var part=OS.get_environment("QA_PART")
	var shots=[]
	if part in ["crash","park"]:
		seed(7865)
		g.choice("start")
		shade(dark)
		var craft=g.story.craft
		var stops=[2.,5.6,7.7,8.05,8.9,10.4,11.8,14.45]
		if part=="park":stops=[]
		for stop in stops:
			while craft.t<stop and g.state=="flight":
				craft.fly(g,1./30.)
				g.update_effects(1./30.)
			shots.append(await grab())
		if part=="park":
			g.choice("skip")
			for i in 90:g.update_effects(1./30.)
			g.track(9.)
			for v in [[Vector3(-3.4,1.,-1.9),8.],[Vector3(-6.4,.4,-3.),9.],[Vector3(-3.4,1.,-1.9),5.]]:
				g.camera.position=v[0]+(Vector3(0,23,27) if v[1]>5. else Vector3(14,14,14))
				g.camera.look_at(v[0])
				g.camera.size=v[1]
				shots.append(await grab())
	elif part=="lift":
		# The last flight of Story, the way story.gd starts it.
		g.choice("start")
		g.choice("skip")
		g.state="evac"
		var craft=g.story.Flight.new()
		g.story.craft.queue_free()
		g.story.craft=craft
		g.level.add_child(craft)
		craft.construct(g,true)
		shade(dark)
		for stop in [2.6,4.3,4.9,6.6]:
			while craft.t<stop:craft.lift(g,1./30.)
			shots.append(await grab())
		while g.state=="evac" and craft.t<11.:craft.lift(g,1./30.)
		check(g.state!="evac","lift ends")
	else:
		g.mobile=false
		g.chosen_seed=4279
		for text in part.split(","):
			var kind=int(text)
			g.menu()
			g.choice("hq")
			g.choice("deploy")
			g.choice("skip")
			var o=g.op
			var d=o.departure
			o.s.map=d.Regions.find(kind)
			o.leave(g)
			g.bag.s.merge({"due":0,"tray":[]},true)
			g.choice("travel_0")
			shade(dark)
			print("departure ",d.kind)
			for stop in [.95,2.75,3.05,4.4]:
				while d.t<stop:d.step(g,1./30.)
				shots.append(await grab())
			while g.state=="departure":d.step(g,.05)
	sheet(shots,part.replace(",","")+tag)
	await done()
