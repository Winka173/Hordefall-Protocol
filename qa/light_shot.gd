extends "model_shot.gd"
# One place at four hours with a crowd in it, for judging light and value.
#   QA_MAPS   maps, one sheet each        QA_SPOT  start, land, house:N or x,y as drawn
#   QA_HOURS  clock values                QA_KIND  weather, -1 keeps the planned one
#   QA_FOES=0 empty street, QA_LOW=1, QA_FULL=1 single pictures, QA_NAME, QA_DIR
# Prints value of hero and foes against the ground around them, and the spread
# of the whole picture. QA_COST=1 prints the cost of every layer instead,
# QA_COST=2 on the low and on the normal setting.
const W=preload("res://weather.gd")
const FOES=[1,2,3,4,5,1,3,2,6,4,1,5,2,3]

func sky(kind,clock):
	var w=g.op.weather
	if kind>=0:w.s.merge({"kind":kind,"past":kind,"wet":W.LOOK.wet[kind],"lay":W.LOOK.lay[kind],"cover":kind if W.LOOK.lay[kind]>0. else -1},true)
	w.s.merge({"then":-1,"mix":1.,"clock":clock},true)
	w.told=true
	w.next_flash=99.
	w.blend()
	w.dark=W.sample(clock)[6]
	g.arena.night=w.dark>.45
	if g.arena.night and g.arena.sector and g.arena.get_meta("landmark").root.find_children("*","OmniLight3D",true,false).is_empty():g.arena.sector.glow(g.arena)
	w.aim_sun(g.arena.sun)
	w.light(g.arena)
	for i in 12:w.tick(g,.1)
	for i in 14:g.air.tick(g,.15)

func place(spot):
	var a=g.arena.area
	var p=Vector2.ZERO
	var look=Vector2(.76,.65)
	if spot.begins_with("house"):
		var b=g.arena.get_meta("district").buildings[int(spot.get_slice(":",1))]
		p=b[0]+Vector2(1.2,5.6*b[4].footprint.y).rotated(-b[3])
		look=p.direction_to(b[0]).rotated(.9)
	elif spot=="land":
		var mark=g.arena.get_meta("landmark")
		p=mark.pos+mark.get("stand",Vector2(-1.6,2.6))
		look=p.direction_to(mark.pos)
	elif spot=="start":p=a.start_point() if a else Road.street(-3.,-1.)
	else:
		p=Vector2(float(spot.get_slice(",",0)),float(spot.get_slice(",",1)))
		p=a.to(p) if a else Road.street(p.x,p.y)
	g.player.position=g.surface(g.resolve(p,.45))
	g.aim=look.normalized()
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)
	g.player.animate(0.,0.,0.)

func crowd():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	seed(7)
	var n=int(option("QA_FOES","12"))
	for i in n:
		var at=g.flat(g.player)+Vector2.from_angle(i*2.39996+.4)*(3.2+.62*i)*Vector2(1.25,.95)
		g.feel.looks.seed=40+i*7
		g.spawn(FOES[i%FOES.size()],g.resolve(at,.45),0,true)
		var z=g.enemies[-1]
		z.rotation.y=i*2.1
		z.visible=true
		z.airborne=0.
		z.cooldown=99.
		g.feel.Rags.dress(g,z)
		z.animate(.3,1.,z.rotation.y)

func luma(img,c,r,hole=0):
	var sum=0.
	var n=0
	for y in range(-r,r+1,2):for x in range(-r,r+1,2):
		if maxi(absi(x),absi(y))<hole:continue
		var q=Vector2i(c)+Vector2i(x,y)
		if q.x<0 or q.y<0 or q.x>=img.get_width() or q.y>=img.get_height():continue
		sum+=img.get_pixelv(q).get_luminance()
		n+=1
	return sum/maxi(1,n)

func measure(img,label):
	var unit=img.get_height()/g.camera.size
	var k=float(img.get_height())/root.get_visible_rect().size.y
	var body=func(node,h):
		var c=g.camera.unproject_position(node.position+Vector3(0,h,0))*k
		return [luma(img,c,int(unit*.11)),luma(img,c+Vector2(0,unit*.3),int(unit*1.15),int(unit*.62))]
	var hero=body.call(g.player,1.15)
	var foes=[]
	for z in g.enemies:
		var c=g.camera.unproject_position(z.position)*k
		if not Rect2(Vector2.ZERO,img.get_size()).grow(-40).has_point(c):continue
		var row=body.call(z,1.15*z.scale.x)
		foes.append(roundi(100*row[0]/maxf(.01,row[1])))
	foes.sort()
	var small=img.duplicate()
	small.resize(96,54,Image.INTERPOLATE_BILINEAR)
	var all=[]
	var sat=0.
	for y in 54:for x in 96:
		var c=small.get_pixel(x,y)
		all.append(c.get_luminance())
		sat+=c.s
	all.sort()
	print("%s  hero %d on %d (%d%%)  foes/ground%% %s  picture p5 %d p50 %d p95 %d sat %d"%[label,100*hero[0],100*hero[1],100*hero[0]/maxf(.01,hero[1]),str(foes),100*all[all.size()/20],100*all[all.size()/2],100*all[all.size()*19/20],100*sat/all.size()])

func still():
	g.hud.visible=OS.has_environment("QA_HUD")
	g.track(0.)
	g.op.weather.beam(g)
	for i in 3:g.story.district.reveal(g.flat(g.player),.4)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

# Small effects on their own: QA_ACT=run,roll,graze,marks,crows,flies
func act(kind):
	var dir=Vector2(.8,.25).normalized()
	match kind:
		"run","roll":
			g.move_id=1
			g.stick=dir
			g.aim=dir
			for i in 20:g.tick(1./30.)
			if kind=="roll":
				g.dash()
				for i in 7:g.tick(1./30.)
			g.move_id=-1
			g.stick=Vector2.ZERO
		"graze":
			for i in 5:g.air.graze(g,g.flat(g.player),dir.rotated((i-2)*.22),9.)
			for i in 4:g.air.tick(g,.04)
		"marks":
			var p=g.flat(g.player)
			g.op.weather.s.merge({"wet":1.},true)
			g.op.weather.light(g.arena)
			for i in 5:g.air.stain(g,p+Vector2(-3.+i*1.5,1.6-.6*(i%2)),.8+.15*i,"8a1512")
			g.air.stain(g,p+Vector2(3.4,-2.),1.8,"181210")
			g.air.gore=9
			g.air.gore_tint=Color("6a100d")
			for i in 9:g.air.boot(g,p+dir*(.5*i-2.2)+dir.orthogonal()*(.14 if i%2 else -.14)+Vector2(0,.9),dir)
			g.air.lamp(g.surface(p+Vector2(2.6,-2.6),4.4),Color("ffd08a"),4.1,null,0)
			g.air.lamps.back().power=1.
			for i in 12:
				for l in g.air.lamps:
					if l.foot.distance_to(p)<8.:l.power=1.
				g.air.tick(g,.02)
		"crows":
			var best=g.air.flocks[0]
			g.player.position=g.surface(g.resolve(best.p+Vector2(1.6,1.4),.45))
			g.track(0.)
			g.air.startle(g.flat(g.player),15.)
			for i in 9:g.air.tick(g,.05)
		"flies":
			g.air.flies(g.player.position+Vector3(1.4,.3,.6))
			for i in 4:g.air.tick(g,.1)

# Time on the graphics card and in scripts, with one layer at a time left out.
func cost(label):
	var view=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view,true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var base=[0.,0.]
	for name in ["all","mist","dust","smoke","shade","marks","lamps","beam","rays","heat","flare","none","all again"]:
		g.air.skip={} if name.begins_with("all") else {name:true}
		if name=="none":for k in ["mist","dust","smoke","shade","marks","lamps","beam","rays","heat","flare"]:g.air.skip[k]=true
		g.air.skirts(g)
		var gpu=[]
		var cpu=[]
		for i in 90:
			for f in g.fx_field.fires:f[1]=6.
			if i%20==0:g.air.blast(g,g.flat(g.player)+Vector2(5,-3),1.,true)
			var t=Time.get_ticks_usec()
			g.air.tick(g,1./60.)
			cpu.append(Time.get_ticks_usec()-t)
			await process_frame
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		gpu.sort()
		cpu.sort()
		if name=="all":base=[gpu[45],cpu[45]]
		print("%s %-10s gpu %.2f ms (%+.2f)  air script %d us (%+d)"%[label,name,gpu[45],gpu[45]-base[0],cpu[45],cpu[45]-base[1]])
	g.air.skip={}

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.reduced=option("QA_LOW","")=="1"
	g.apply_options()
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var dir=option("QA_DIR",ProjectSettings.globalize_path("res://../qa"))
	var cell=int(option("QA_CELL","800"))
	for id in Array(option("QA_MAPS","12").split(",")).map(func(v):return int(v)):
		visit(id)
		g.banner=0.
		var shots=[]
		for clock in option("QA_HOURS","15.9,18.1,20.1,22.6").split(","):
			for spot in option("QA_SPOT","start").split(";"):
				place(spot)
				crowd()
				sky(int(option("QA_KIND","0")),float(clock))
				if option("QA_FIRE","")=="1":
					g.fx_field.fires.clear()
					for i in 3:g.fx_field.fire(g,g.flat(g.player)+Vector2(-4.5+i,-2.4-i*.4),30.)
					for i in 10:g.air.tick(g,.15)
				for a in option("QA_ACT","").split(",",false):
					place(spot)
					await act(a)
					var shot=await still()
					shot=shot.get_region(Rect2i(shot.get_width()/4,shot.get_height()/4,shot.get_width()/2,shot.get_height()/2))
					shot.resize(cell,cell*shot.get_height()/shot.get_width(),Image.INTERPOLATE_LANCZOS)
					shot.convert(Image.FORMAT_RGB8)
					shots.append(shot)
					shot.save_png(dir.path_join("%s-%d-%s.png"%[option("QA_NAME","light"),id,a]))
					print("act ",a)
				if OS.has_environment("QA_ACT"):continue
				if OS.has_environment("QA_COST"):
					for low in [true,false] if option("QA_COST","")=="2" else [g.reduced]:
						g.reduced=low
						g.apply_options()
						await cost("map %d %s %s"%[id,clock,"low" if low else "normal"])
					continue
				var img=await still()
				measure(img,"map %d %s %s"%[id,spot,clock])
				if OS.has_environment("QA_FULL"):img.save_png(dir.path_join("%s-%d-%s.png"%[option("QA_NAME","light"),id,clock]))
				img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
				img.convert(Image.FORMAT_RGB8)
				shots.append(img)
		if shots.is_empty():continue
		var columns=int(option("QA_COLUMNS","2"))
		var size=shots[0].get_size()
		var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
		sheet.save_png(dir.path_join("%s-%d.png"%[option("QA_NAME","light"),id]))
	await done()
