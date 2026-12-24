extends "bag.gd"
# Pictures: every kind of drop, the gun place, a carrier among others, guns with living parts.
func frame(label,at,w=720,h=405):
	g.hud.visible=false
	await snap(label)
	g.hud.visible=true
	var file=ProjectSettings.globalize_path("res://../qa/p19-"+label+".png")
	var p=g.camera.unproject_position(g.surface(at,.6))*float(root.get_texture().get_width())/g.get_viewport().get_visible_rect().size.x
	Image.load_from_file(file).get_region(Rect2i(Vector2i(p)-Vector2i(w/2,h/2),Vector2i(w,h))).save_png(file)

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=false
	start(4422)
	g.toast=0.
	g.expedition.explored=b.LATE
	b.tick(g,.016)
	var guns=b.s.ground.filter(func(r):return r.kind=="gun")
	g.player.position=g.surface(guns[1].pos+Vector2(0,2.2))
	wipe()
	for i in 20:g.tick(.016)
	await frame("bag-guns",guns[1].pos)
	var open=Vector2.ZERO
	g.player.position=g.surface(open+Vector2(0,4.5))
	b.s.ground.duplicate().map(func(r):b.remove(r))
	for i in 36:b.lay(g,{"kind":"item","id":i,"rank":1,"pos":open+Vector2((i%9-4)*1.5,(i/9-2)*1.7),"set":1})
	for i in 10:g.tick(.016)
	wipe()
	await frame("bag-items",open,1200,675)
	b.s.ground.duplicate().map(func(r):b.remove(r))
	var other=[["med",0,1],["plate",0,1],["scrap",0,5],["gear",0,2],["gear",0,4],["gear",1,3],["gear",2,0],["gear",2,1],["gear",2,2],["gear",2,3],["gear",2,4],["gear",2,5]]
	for i in other.size():b.lay(g,{"kind":other[i][0],"id":other[i][1],"rank":other[i][2],"pos":open+Vector2((i%6-2.5)*1.5,(i/6-1)*1.8),"set":1})
	for i in 10:g.tick(.016)
	wipe()
	await frame("bag-gear",open,900,506)
	b.s.ground.duplicate().map(func(r):b.remove(r))
	for i in 9:g.op.threat.spawn(g,g.resolve(open+Vector2((i%5-2)*1.7,(i/5)*1.8-2.),.4),0,false,[0,1,2,3][i%4])
	b.bear(g,g.enemies[1],0)
	b.bear(g,g.enemies[4],2)
	b.bear(g,g.enemies[6],11)
	for i in 20:
		g.hurt=9.
		g.tick(.016)
	await frame("bag-carrier",g.flat(g.enemies[2]),900,506)
	wipe()
	var n=0
	for fit in [[0,11,21],[1,9,20],[30,32,35],[5,14,24],[6,16,23],[3,12,17]]:
		b.s.guns=[{"id":[9,4,1,10,1,2][n],"tier":1,"shell":-1}]
		b.s.fit={"core":[fit[0],1],"form":[fit[1],1],"grip":[fit[2],1],"under":[26+n%4,1],"nade":null}
		g.primary=b.s.guns[0].id
		g.gun=g.primary
		b.apply(g)
		g.player.equip(g.gun,g.parts)
		g.aim=Vector2(1,.25).normalized()
		g.mouse_mode=false
		for i in 12:
			g.aim=Vector2(1,.25).normalized()
			g.tick(.016)
		wipe()
		g.hud.visible=false
		await snap("bag-gun%d"%n)
		var file=ProjectSettings.globalize_path("res://../qa/p19-bag-gun%d.png"%n)
		var p=g.camera.unproject_position(g.surface(g.flat(g.player)+Vector2(.5,0),1.2))
		var im=Image.load_from_file(file)
		p*=im.get_width()/g.get_viewport().get_visible_rect().size.x
		im=im.get_region(Rect2i(Vector2i(p)-Vector2i(64,36),Vector2i(128,72)))
		im.resize(480,270,Image.INTERPOLATE_LANCZOS)
		im.save_png(file)
		g.hud.visible=true
		n+=1
	print("PASS []")
	quit()
