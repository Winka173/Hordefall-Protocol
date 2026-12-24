extends "operation.gd"

# Accelerate the Director, destroy ordinary reinforcements and keep each
# pair of alphas alive until both are present. This is not an FPS benchmark.
func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.blood=0
	g.reduced=true
	g.chosen_seed=34268
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	g.room=2
	g.op.leave(g)
	g.bag.s.merge({"due":0,"tray":[]},true)
	g.choice("travel_0")
	check(g.state=="departure","missing travel animation")
	g.choice("skip")
	await process_frame
	var ex=g.expedition
	var op=g.op
	ex.phase=5
	op.threat.boss(g,Vector2(0,6),39)
	kill()
	ex.update(g,.1)
	g.interact()
	g.choice("stay")
	check(g.op.s.won and g.op.s.endless,"enter")
	var peak=0
	var duo=false
	var max_nodes=0
	var min_nodes=999999
	var steps=28800 if OS.get_environment("QA_ENDURANCE")=="2h" else 7200
	var samples=[]
	for i in steps:
		g.advance(.25)
		g.convoy.update(g,.25)
		ex.update(g,.25)
		var n=g.enemies.size()
		peak=maxi(peak,n)
		check(n<=26,"enemy cap")
		if i%16==0:
			var multiple=g.enemies.filter(func(z):return z.kind==7).size()>1
			duo=duo or multiple
			for z in g.enemies.duplicate():
				if z.kind!=7 or multiple or op.s.tier<4:g.damage(z,200000,Vector2.UP,true)
		g.update_fallen(.25)
		g.update_effects(.25)
		if i%32==0:
			await process_frame
			if i>500:
				min_nodes=mini(min_nodes,get_node_count())
				max_nodes=maxi(max_nodes,get_node_count())
		if (i+1)%3600==0:
			samples.append([roundi(op.s.overtime),get_node_count(),roundi(OS.get_static_memory_usage()/1048576.),g.drops.size()])
		if i==3599 or (steps>7200 and i==17999):
			resume()
			await process_frame
			op=g.op
			ex=g.expedition
			check(op.s.overtime>=899. and op.s.endless and op.s.won,"load after 15 min")
			check(op.threat.budget<=72,"budget after resume")
	print("timeline [seconds, nodes, static MiB, drops] ",samples)
	check(op.s.overtime>=steps*.25-1.,"simulation clock")
	print("temporary deployments=",op.s.interventions)
	check(op.s.interventions>=25 and g.convoy.run==null,"missing reinforcements")
	print("overtime=",op.s.overtime," bosses=",op.s.bosses," tier=",op.s.tier," peak=",peak," duo=",duo," nodes=",min_nodes,"..",max_nodes)
	check(duo and op.s.bosses>20 and op.s.tier>=24,"escalation")
	g.player.position=g.surface(ex.evac.s.pos)
	ex.update(g,.02)
	g.interact()
	check(g.state=="play" and op.s.evac_in>12.,"helicopter call")
	for i in 60:
		op.s.evac_in=maxf(0.,op.s.evac_in-.25)
	ex.update(g,.02)
	g.interact()
	g.choice("skip")
	check(g.state=="victory" and g.account.history[0].extract and g.account.wins==1,"voluntary exit")
	await done()
