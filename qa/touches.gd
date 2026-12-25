extends "look.gd"
# Small things of looks and feel, each in one strip of a single run.
#   QA_DO picks from: barrel, reload, pickup, dash, dead, eye, feet, water, labels, pages
#   Pictures: qa/touch-<name>.png

func wait(seconds):
	for i in int(seconds*60.):
		for z in g.enemies:z.cooldown=99.
		g.player.health=120.
		g.toast=0.
		g.message_time=0.
		g.tick(1./60.)

func strip(name_,cells,columns=4):
	if not cells:return
	var cell=cells[0].get_size()
	var out=Image.create(cell.x*columns,cell.y*ceili(cells.size()/float(columns)),false,Image.FORMAT_RGB8)
	for i in cells.size():out.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cell),Vector2i(i%columns,i/columns)*cell)
	out.save_png(ProjectSettings.globalize_path("res://../qa/touch-%s.png"%name_))
	print("PICTURE ",name_)

func whole(cell=960):
	g.hud.queue_redraw()
	var im=await grab()
	im.convert(Image.FORMAT_RGB8)
	im.resize(cell,cell*im.get_height()/im.get_width(),Image.INTERPOLATE_LANCZOS)
	return im

func near():return g.flat(g.player)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=false
	g.mouse_mode=false
	g.language=1
	g.blood=2
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	c=g.mix
	g.op.director.withdraw(g)
	home=g.resolve(Road.street(-3.5,.7),.42)
	ahead=Road.FORWARD.normalized()
	g.player.position=g.surface(home)
	g.player.Wardrobe.tick(g,0.)
	sky(12.)
	for what in option("QA_DO","barrel,reload,dash,dead,feet,eye,water,pickup,labels,pages").split(","):await call(what)
	print("PASS ",errors)
	quit()

func barrel():
	var cells=[]
	for hour in [12.,0.]:
		sky(hour)
		set_gun(9)
		pack(0)
		await go(.2)
		for i in 26:
			g.ammo[9]=60
			g.reload_time=0.
			g.shot_time=0.
			g.aim=ahead
			g.shoot()
			wait(.08)
			if i==20:cells.append(await cut(near(),Vector2i(480,360),2.4))
		for t in [.35,.5,.8]:
			await go(t)
			cells.append(await cut(near(),Vector2i(480,360),2.4))
	print("heat ",g.player.action.heat)
	await strip("barrel",cells)
	sky(12.)

func reload():
	set_gun(1)
	pack(0)
	await go(.3)
	g.ammo[1]=3
	g.reload()
	var cells=[]
	var guard=0
	while g.reload_time>.05 and guard<400:
		guard+=1
		wait(1./60.)
	cells.append(await cut(near(),Vector2i(480,360),3.))
	for i in 7:
		await go(1./30.)
		cells.append(await cut(near(),Vector2i(480,360),3.))
	await strip("reload",cells)

func pickup():
	pack(0)
	var b=g.bag
	var cells=[]
	b.spill(g,home+Vector2(2.6,.4),"item",4)
	await go(.05)
	var guard=0
	while g.feel.grabs.is_empty() and guard<160:
		guard+=1
		wait(1./60.)
	print("on its way ",g.feel.grabs.size())
	for i in 8:
		cells.append(await cut(near(),Vector2i(480,360),2.4))
		await go(1./30.)
	await strip("pickup",cells)

func dash():
	pack(0)
	await go(.2)
	var cells=[]
	g.dash_wait=0.
	g.aim=ahead
	g.walking=Vector2.ZERO
	var from=near()
	g.dash()
	for i in 8:
		await go(1./30.)
		cells.append(await cut(from+ahead*1.4,Vector2i(480,300),1.8))
	await strip("dash",cells)

func dead():
	sky(12.)
	set_gun(9)
	pack(12,3.4,60.,1.9)
	await go(.3)
	for i in 5:g.damage(g.enemies[0],9999.,ahead.rotated(i*.7-1.4),false,false,g.GUNS[g.gun])
	await go(1.6)
	var cells=[await cut(home+ahead*5.,Vector2i(960,560))]
	# Later the flies find them.
	wait(6.)
	await go(.1)
	for z in g.air.swarms:if z:cells.append(await cut(g.flat(z),Vector2i(960,560),4.))
	print("swarms ",g.air.swarms.map(func(z):return z!=null))
	await strip("dead",cells,1)

# Through a fresh pool on foot: the soles carry it on.
func feet():
	pack(0)
	var cells=[]
	# Second time with the blood switched off: the same walk must leave none.
	for turn in 2:
		g.blood=2 if turn==0 else 0
		cells.append(await tread())
	g.blood=2
	await strip("feet",cells,1)

func tread():
	pack(0)
	for k in 2:
		g.feel.gore.pool(g,home+ahead*(1.2+.9*k),1.1,"5b120f",0.)
	wait(6.)
	g.move_id=1
	g.mobile=true
	g.stick=Vector2(ahead.x,ahead.y/1.48).normalized()
	for i in 100:g.tick(1./60.)
	g.move_id=-1
	g.stick=Vector2.ZERO
	g.mobile=false
	await go(.2)
	print("gore on the soles ",g.air.gore)
	return await cut(near()-ahead*1.6,Vector2i(960,560),2.6)

func eye():
	var cells=[]
	for hour in [12.,0.]:
		sky(hour)
		pack(0)
		g.parts=[5]
		g.ranks=[2]
		g.player.Wardrobe.tick(g,.2)
		for a in [Vector2(.3,1.),Vector2(-.8,.5)]:
			g.aim=a.normalized()
			for i in 12:
				g.aim=a.normalized()
				g.tick(1./60.)
			cells.append(await cut(near()+Vector2(0,-.75),Vector2i(480,360),4.))
	g.parts=[]
	g.ranks=[]
	await strip("eye",cells)
	sky(12.)

# Rain at night: a lamp and the torch in the puddles, then the same by day.
func water():
	var cells=[]
	pack(0)
	for hour in [0.,12.]:
		sky(hour,4)
		g.air.lamp(g.surface(home+ahead.rotated(1.6)*4.6,4.4),Color("ffd08a"),4.1,null,0)
		g.air.lamps.back()["own"]=true
		for turn in [0.,1.6]:
			for i in 14:
				g.aim=ahead.rotated(turn)
				g.tick(1./60.)
			for i in 12:
				for l in g.air.lamps:
					if l.has("own"):l.power=1.
				g.air.tick(g,.02)
			cells.append(await cut(home+ahead*2.+ahead.rotated(1.6)*2.,Vector2i(960,560),1.4))
	await strip("water",cells,2)
	sky(12.)

func labels():
	g.hud.visible=true
	g.bag.on=false
	pack(12,1.6,500.,1.2)
	for i in 3:
		g.drop(home+Vector2(.2+.9*i,.3),4)
	await go(.2)
	print("drops ",g.drops.size())
	g.hud.visible=true
	var cells=[await whole(1280)]
	g.bag.on=true
	for d in g.drops.duplicate():g.remove_drop(d)
	clean()
	g.mobile=true
	g.state="touch_layout"
	cells.append(await whole(1280))
	g.state="play"
	g.mobile=false
	await strip("labels",cells,1)

func pages():
	g.hud.visible=true
	var cells=[]
	g.op.s.scan=1
	pack(9,5.,500.,4.)
	for id in 2:
		if id:
			visit(13)
			g.op.s.scan=1
		g.op.panel(g,"atlas")
		cells.append(await whole(1280))
		g.op.panel(g,"play")
	print("closed roads ",g.arena.area.shut.size())
	await strip("map",cells,1)
	cells=[]
	for i in 40:g.account.codex.append("boss.%d"%i)
	for i in 80:g.account.codex.append("enemy.%d"%i)
	g.text_scale=1.16
	for size in [Vector2i(1024,768),Vector2i(1280,720)]:
		root.size=size
		for row in [[2,0],[2,13],[0,40]]:
			g.op.panel(g,"database")
			g.desk.filter=row[0]
			g.desk.pick["show%d"%row[0]]=row[1]
			for i in 90:await process_frame
			g.desk.pick["show%d"%row[0]]=row[1]
			for i in 50:await process_frame
			var im=await whole(1000)
			if size.y==768:cells.append(im)
			else:
				var pad=Image.create(1000,750,false,Image.FORMAT_RGB8)
				pad.blit_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i.ZERO)
				cells.append(pad)
	await strip("codex",cells,3)
