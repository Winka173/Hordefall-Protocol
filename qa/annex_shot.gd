extends "model_shot.gd"
# Contact sheets of building modules and hidden rooms at play distance.
# QA_WHAT lists garage, greenhouse, escape, tank, partition, landing, boards,
# door, back, 0..3 (hidden room kinds). Each row: outside, inside or opened,
# after a blast. QA_LIGHT=day|night, QA_NAME, QA_DIR, QA_TALE=0..2.
const Annex=preload("res://annex.gd")
var shots=[]
var cell=640

func shoot(p,facing=null):
	p=g.resolve(p,.38)
	g.player.position=g.surface(p)
	if facing!=null:
		g.aim=p.direction_to(facing)
		g.player.rotation.y=atan2(g.aim.x,g.aim.y)
	g.player.animate(0.,0.,0.)
	g.track(0.)
	for i in 4:g.story.district.reveal(p,.4)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var part=float(option("QA_CROP",".62"))
	var box=Vector2i(Vector2(img.get_size())*part)
	img=img.get_region(Rect2i((img.get_size()-box)/2,box))
	img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	shots.append(img)

func run_time(seconds):
	for i in int(seconds*30):
		g.arena.annex.tick(g,1./30.)
		g.update_effects(1./30.)
		if i%6==0:await process_frame

# QA_FACE=1 looks at the south side, whose fronts turn away from the camera.
func north(p):return p.dot(g.arena.annex.cross)*(1. if option("QA_FACE","")=="1" else -1.)>0.

func find(kind):
	for id in Array(option("QA_MAPS","0,1,2,4,12,13,16,9,21,8").split(",")).map(func(v):return int(v)):
		visit(id)
		var a=g.arena.annex
		if kind=="back":return a
		if kind in ["0","1","2","3"]:
			if a.secret and a.secret.kind==int(kind) and north(a.secret.p) and (not OS.has_environment("QA_TALE") or a.secret.tale%3==int(option("QA_TALE","0"))):return a
		elif kind=="door":
			if a.houses.any(func(h):return h.door and h.address>=0 and not h.has("sealed")):return a
		elif a.list.any(func(m):return m.kind==kind and north(m.t.pos)):return a
	return null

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
	cell=int(option("QA_CELL","640"))
	for kind in option("QA_WHAT","garage,greenhouse,escape").split(","):
		Annex.force=int(kind) if kind in ["0","1","2","3"] else -2
		var a=find(kind)
		if a==null:
			print("nothing for ",kind)
			continue
		g.hud.visible=false
		if option("QA_LIGHT","day")=="night" and not g.arena.night:
			g.arena.sector.glow(g.arena)
			g.arena.night=true
			g.arena.lighting()
		print(kind," map ",g.op.s.map)
		var b=g.story.district.buildings
		if kind=="back":
			for i in 3:
				var h=b[i*3+1]
				await shoot(a.at(h,Vector2(1.5,-2.67*a.size(h).y-1.9)),h[0])
			continue
		if a.secret and kind in ["0","1","2","3"]:
			var s=a.secret
			print("tale ",s.tale," code ",s.get("code")," host ",a.houses[s.host])
			await shoot(s.spot,s.p)
			if kind=="1":await shoot(a.at(b[s.host],Vector2(1.,-2.67*a.size(b[s.host]).y-4.6)),s.stash)
			if s.has("post"):
				await shoot(s.post+Vector2(.9,.9),s.post)
				a.s.code=true
				a.pads(true)
			g.story.near={"kind":"annex","item":{"do":"open"}}
			g.enemies.clear()
			g.story.interact(g)
			await run_time(1.2)
			await shoot(s.stash+Vector2(.9,.5).rotated(-s.yaw) if kind!="0" else s.stash,s.p)
			a.claim(g)
			g.detonate(s.p,3.4,220,false)
			await run_time(5.)
			await shoot(s.spot,s.p)
			continue
		if kind=="door":
			for i in b.size():
				if a.houses[i].door and a.houses[i].address>=0 and not a.houses[i].has("sealed"):
					await shoot(a.at(b[i],Vector2(.6,-2.67*a.size(b[i]).y-1.6)),b[i][0])
					await shoot(a.at(b[i],Vector2(0,-1.7*a.size(b[i]).y)),b[i][0])
					break
			continue
		var m=a.list.filter(func(v):return v.kind==kind and north(v.t.pos))[0]
		var h=m.get("house")
		if h:
			await shoot(a.at(h,Vector2(0,1.4*a.size(h).y)),m.t.pos)
			await shoot(a.at(h,Vector2(.4,-1.6*a.size(h).y)),m.t.pos)
		else:
			await shoot(m.t.pos+Vector2(1.,3.6).rotated(-m.t.yaw),m.t.pos)
			if kind=="garage":
				g.story.near={"kind":"annex","item":a.spots.filter(func(v):return v["do"]=="garage")[0]}
				g.story.interact(g)
				await run_time(1.)
			await shoot(m.t.pos+(Vector2(0,.8).rotated(-m.t.yaw) if kind in ["garage","greenhouse"] else Vector2(-.6,1.9)),m.t.pos)
		g.detonate(m.t.pos+Vector2(.4,1.).rotated(-m.t.yaw),3.,170,false)
		await run_time(5.)
		await shoot(m.t.pos+Vector2(1.,3.6).rotated(-m.t.yaw),m.t.pos)
	var columns=int(option("QA_COLUMNS","3"))
	if shots:
		var size=shots[0].get_size()
		var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
		sheet.save_png(option("QA_DIR",ProjectSettings.globalize_path("res://../qa")).path_join(option("QA_NAME","annex")+".png"))
	Annex.force=-1
	await done()
