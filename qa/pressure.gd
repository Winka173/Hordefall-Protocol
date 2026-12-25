extends "operation.gd"
# Exercise all classes with real projectiles and steering, no synthetic kills.
# Measure simulation cost separately from rendering and asset creation.
func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.reduced=true
	g.mobile=true
	g.chosen_seed=72053
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.op.director.withdraw(g)
	var clock=[]
	var peak=0
	var allies=0
	var b=g.op.build
	var ex=g.expedition
	var team=g.op.team
	var path=g.arena.detour.route
	for p in path:
		g.player.position=g.surface(p)
		check(ex.horde.choose(g),"no valid spawn near detour")
	# The wide maps have no bypass: fight beside the road at a far place.
	g.player.position=g.surface(path[12] if path.size()>12 else g.resolve(g.arena.area.near_road(g.arena.area.posts.back(),2.5).p,.5))
	ex.explored=31.
	ex.prepare(g,false)
	ex.battle=15.
	g.op.s.danger=10
	g.op.s.tier=10
	g.op.threat.set_limits(g)
	for i in 8:team.add(g,[0,1,2,3][i%4],i,g.flat(g.player)+Vector2.from_angle(i*2.4)*1.9,-1.,"class")
	for i in 26:
		var p=g.flat(g.player)+Vector2.from_angle(PI*(.06+.88*i/25.)+g.ROAD_ANGLE+(PI if g.arena.detour.side>0 else 0.))*(6.+i%4)
		g.op.threat.spawn(g,g.resolve(p,.47),0,false,i%9)
	for job in 16:
		b=g.op.Skills.new()
		g.op.build=b
		b.job=job
		g.op.s.job=job
		b.s.points=10
		for i in 12:b.learn(g,i)
		check(b.s.nodes.size()==10 and b.s.ultimate,"skills")
		g.primary=b.START[job]
		g.switch_gun(g.primary)
		g.player.health=120.
		b.activate(g)
		for frame in 60:
			var z=g.nearest(g.flat(g.player),20.)
			if z:
				g.firing=true
				g.aim=g.flat(g.player).direction_to(g.flat(z))
			var t=Time.get_ticks_usec()
			g.tick(1./30.)
			clock.append(Time.get_ticks_usec()-t)
			peak=maxi(peak,g.enemies.size())
			allies=maxi(allies,team.units.size())
			if frame%20==0:await process_frame
		check(g.state=="play","combat interrupted with class "+str(job))
		for i in 8:g.op.threat.send(g,1)
		if job==2:await snap("pressure")
	clock.sort()
	check(peak==26 and allies>=8 and allies<=12 and g.kills>0,"stress coverage")
	print("16 classes / 960 ticks / peak ",peak," enemies & ",allies," allies / ",g.kills," kills / CPU microseconds p50 ",clock[480]," p95 ",clock[912]," max ",clock.back())
	await done()
