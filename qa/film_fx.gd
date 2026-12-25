extends "film.gd"
# Things that break, at the camera of a real run. Start with --fixed-fps 60.
#   QA_FX=house|car|drums|glass|trees|blaze   QA_TIMES=0,3,6...   QA_OUT=folder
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
	if kind in ["trees","blaze"]:
		# The thickest stand of trees one can walk up to.
		var most=-1
		var list=g.arena.timber.standing
		print("trees on the map ",list.size())
		for a in list:
			if a[0].distance_to(open_ground())>90. or not g.arena.area.inside(a[0]):continue
			var n=list.filter(func(b):return b[0].distance_to(a[0])<5.).size()
			if n>most and g.resolve(a[0]+Vector2(0,4.5),.5).distance_to(a[0]+Vector2(0,4.5))<.6:
				most=n
				focus=a[0]+Vector2(.6,1.2)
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
				"trees":if f==0:g.detonate(focus,5.5,150,true)
				"blaze":
					if f==0:
						var near=g.arena.timber.close(focus,6.)
						for i in mini(3,near.size()):print("lit ",g.arena.timber.catch(g,near[i*near.size()/3]))
			await process_frame
			f+=1
		await still("%s_%03d"%[kind,time],true)
	print("PASS []")
	quit()
