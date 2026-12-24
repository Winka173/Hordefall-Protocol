extends "operation.gd"
# The same places with the same steps, for before and after sheets of the air:
# smoke, dust, mist, lamps. QA_SHOTS picks scenes, QA_LIGHT=day|night,
# QA_LOW=1 the cheap setting, QA_AIR=off hides the layer, QA_NAME the sheet.
const Road=preload("res://district.gd")
const SCENES={"town":[1,"land"],"clinic":[2,"house"],"port":[8,"lamp"],"swamp":[14,"lamp"],"quarry":[15,"run"],"snow":[16,"land"],"burnt":[17,"burn"],"plant":[22,"lamp"],
	"fight":[5,"fight"],"blast":[0,"blast"],"after":[0,"after"],"collapse":[2,"collapse"],"settle":[2,"settle"],"boss":[4,"boss"]}

func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func visit(id):
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=1
	g.op.s.version=preload("res://region.gd").VERSION
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	if g.state=="flight":g.choice("skip")
	empty()
	g.story.radio_time=0.
	g.banner=0.
	var light=option("QA_LIGHT","")
	if light:
		if light=="night" and not g.arena.night and g.arena.sector:g.arena.sector.glow(g.arena)
		g.arena.night=light=="night"
		if light=="noon":
			var sky=g.op.weather.s
			sky.clock=12.
			sky.kind=0
			sky.past=0
			sky.wet=0.
			sky.lay=0.
			g.op.weather.blend()
		g.arena.lighting()

func empty():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func steps(n,fn=null):
	for i in n:
		g.player.health=120.
		if fn:fn.call(i)
		g.tick(1./30.)
		g.banner=0.
		g.toast=0.
		if i%6==0:await process_frame

func stand(p,look):
	g.player.position=g.surface(g.resolve(p,.45))
	g.aim=(look-p).normalized()
	g.player.rotation.y=atan2(g.aim.x,g.aim.y)

func scene(kind):
	seed(77)
	var d=Road
	match kind:
		"land","burn":
			var mark=g.arena.get_meta("landmark")
			stand(mark.pos+mark.get("stand",Vector2(-1.6,2.6)),mark.pos)
			if kind=="burn":
				for i in 4:g.fx_field.fire(g,mark.pos+Vector2.from_angle(i*1.6)*3.2,30.)
			await steps(75,func(_i):empty())
		"house":
			var house=g.story.district.buildings[0]
			var door=house[0]+Vector2(0,4.6*house[4].footprint.y).rotated(-house[3])
			stand(door,house[0])
			await steps(60,func(_i):empty())
		"lamp":
			stand(d.street(16.6,3.9),d.street(6.,-1.))
			await steps(60,func(_i):empty())
		"run":
			stand(d.street(-4.,1.6),d.street(9.,1.6))
			await steps(34,func(_i):
				empty()
				g.move_id=1
				g.stick=Vector2(.8,.4)
				g.aim=d.FORWARD.normalized())
			g.move_id=-1
			g.stick=Vector2.ZERO
		"fight","boss":
			stand(d.street(0.,0.),d.street(8.,0.))
			await steps(20,func(_i):empty())
			for i in 12:g.op.threat.spawn(g,d.street(4.+i%4*1.3,(i/4-1)*1.5),0,false,i%6)
			if kind=="boss":g.op.threat.spawn(g,d.street(6.6,-1.),0,false,7)
			for i in 40:
				g.player.health=120.
				for z in g.enemies:z.health=maxf(z.health,60.)
				var z=g.nearest(g.flat(g.player),20.)
				if z:
					g.aim=g.flat(g.player).direction_to(g.flat(z))
					g.ammo[g.gun]=20
					g.reload_time=0.
					g.firing=true
				g.tick(1./30.)
				g.banner=0.
			g.firing=false
		"blast","after":
			stand(d.street(-3.,1.2),d.street(3.,0.))
			await steps(20,func(_i):empty())
			g.detonate(d.street(3.2,-.6),4.8,120,false)
			await steps(9 if kind=="blast" else 105,func(_i):empty())
		"collapse","settle":
			var b=g.story.district.buildings[0]
			stand(b[0]+Vector2(-1.,8.).rotated(-b[3]),b[0])
			await steps(20,func(_i):empty())
			for i in 9:g.arena.wreckage.pressure(g,b[0]+Vector2(-3+i*.8,2.8).rotated(-b[3]),4.,160.)
			await steps(18 if kind=="collapse" else 100,func(_i):empty())

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.reduced=option("QA_LOW","")=="1"
	g.apply_options()
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var names=option("QA_SHOTS",",".join(SCENES.keys())).split(",")
	var columns=int(option("QA_COLUMNS","4"))
	var cell=int(option("QA_CELL","640"))
	var shots=[]
	for name in names:
		visit(SCENES[name][0])
		if option("QA_AIR","")=="off" and "air" in g:g.air.enabled=false
		await scene(SCENES[name][1])
		g.hud.visible=option("QA_HUD","")=="1"
		await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print(name," draw calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if OS.has_environment("QA_FULL"):img.save_png(ProjectSettings.globalize_path("res://../qa/"+option("QA_NAME","air")+"-"+name+".png"))
		img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGB8)
		shots.append(img)
	var size=shots[0].get_size()
	var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/"+option("QA_NAME","air")+".png"))
	await done()
