extends "operation.gd"
# Shots looked up by square must stop exactly where a search through every wall
# stops them. Also prints what one shot costs either way.
func run():
	g.sound.settings(false,false)
	g.chosen_seed=int(OS.get_environment("QA_SEED")) if OS.has_environment("QA_SEED") else 4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var a=g.arena
	check(a.area!=null,"not a wide region")
	var dice=RandomNumberGenerator.new()
	dice.seed=9
	var rays=[]
	for i in 3000:
		var p=g.resolve(Vector2(dice.randf_range(-90,90),dice.randf_range(-90,90)),.3)
		rays.append([p,Vector2.from_angle(dice.randf()*TAU) if i%50 else Vector2([1,0,-1,0][(i/50)%4],[0,1,0,-1][(i/50)%4]),dice.randf_range(3.,45.)])
	for round_ in 2:
		var wrong=0
		var t=Time.get_ticks_usec()
		var fast=rays.map(func(r):return g.shot_limit(r[0],r[1],r[2]))
		var quick=Time.get_ticks_usec()-t
		t=Time.get_ticks_usec()
		var slow=rays.map(func(r):return g.stopped(a.walls,r[0],r[1],r[2]))
		var long=Time.get_ticks_usec()-t
		for i in rays.size():
			if absf(fast[i]-slow[i])>.0001:
				wrong+=1
				if wrong<4:print("ray ",rays[i]," fast ",fast[i]," slow ",slow[i])
		check(wrong==0,"%d rays differ, round %d"%[wrong,round_])
		print("%d walls, one shot %.1f us by square, %.1f us through all"%[a.walls.size(),quick/3000.,long/3000.])
		# Knock a few walls out, the squares have to follow.
		for i in 5:a.walls.remove_at(dice.randi_range(0,a.walls.size()-1))
		a.walls.append([Vector2(3,4),.4,Vector2(2,.3)])
	await done()
