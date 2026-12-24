extends "film.gd"
# Things that break, at the camera of a real run. Start with --fixed-fps 60.
#   QA_FX=house|car|drums|glass   QA_TIMES=0,3,6...   QA_OUT=folder
func first(kind,far=400.):
	var here=open_ground()
	var best=null
	for t in g.arena.wreckage.targets:
		if t.kind!=kind or not t.intact or t.has("tiny"):continue
		var d=t.pos.distance_squared_to(here)
		if d<far*far and (best==null or d<best.pos.distance_squared_to(here)):best=t
	return best

func run():
	enter()
	clean()
	out=env("QA_OUT","user://")
	DirAccess.make_dir_recursive_absolute(out)
	g.hud.visible=false
	g.preview=false
	g.set_process(true)
	var kind=env("QA_FX","house")
	var t=first("house" if kind in ["house","glass"] else "car")
	focus=t.pos if t and kind!="drums" else open_ground()
	var stand=focus+Vector2(0,7.5 if kind=="house" else 4.5)
	g.player.position=g.surface(g.resolve(stand,.5))
	g.player.health=9999.
	for i in 100:
		clean()
		g.player.health=9999.
		await process_frame
	if kind=="drums":
		for i in 4:
			var p=focus+Vector2(-3.+2.1*i,-1.5-.6*(i%2))
			var n=g.disc(p,.4,"a93c2a",1.,"pool")
			g.arena.barrels.append([p,n])
	var times=Array(env("QA_TIMES","0,3,7,12,20,32,50,80,120,180,260,400").split(",")).map(func(v):return int(v))
	var f=0
	for time in times:
		while f<time or f==0:
			g.player.health=9999.
			clean()
			match kind:
				"house":if f in [0,14,28]:g.detonate(focus+Vector2(-2.4+2.4*(f/14),2.6),4.4,190,true)
				"glass":if f%4==0 and f<40:g.arena.wreckage.shot(g,focus+Vector2(-1.5+.1*f,2.9),Vector2.UP,60)
				"car":if f==0:g.detonate(focus+Vector2(1.2,.8),4.2,190,true)
				"drums":if f==0:g.explode(g.arena.barrels[-1])
			await process_frame
			f+=1
		await still("%s_%03d"%[kind,time],true)
	print("PASS []")
	quit()
