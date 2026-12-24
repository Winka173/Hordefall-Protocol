extends "operation.gd"
# Endless growth: gates, costs, caps, pact, fusion, effects, extraction call, reload.
func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var o=g.op
	var b=o.build
	var A=b.Ascend
	var r=b.s.rise
	b.s.gear=[4,4,4,4,4]
	g.scrap=9999
	check(not A.upgrade(g,0) and r.gear[0]==0,"growth before Endless")
	b.learn(g,0)
	o.s.won=true
	o.s.endless=true
	o.s.tier=1
	check(not A.upgrade(g,0),"tier gate")
	o.s.tier=4
	var hp=b.max_health()
	for i in 5:
		for n in 5:check(A.upgrade(g,i),"upgrade %d %d"%[i,n])
	check(r.gear==[5,5,5,5,5],"gear steps")
	g.scrap=0
	check(not A.upgrade(g,0),"free upgrade")
	check(is_equal_approx(b.max_health(),hp),"gear changed health")
	b.s.points=60
	A.learn(g,1)
	check(r.node[1]==0,"advanced node before twelve skills")
	for i in 12:
		if not i in b.s.nodes:b.s.nodes.append(i)
	for i in 4:
		for n in 14:A.learn(g,i)
	check(r.node==[10,10,10,10],"node cap")
	check(b.max_health()>=hp+80.,"vitality")
	hp=b.max_health()
	g.scrap=9999
	for i in 9:A.pact(g)
	check(r.pact==5 and is_equal_approx(b.max_health(),hp-50.) and g.player.health<=b.max_health(),"pact")
	var bonus=A.damage(b,g)
	print("late damage bonus +",roundi(bonus*100),"%  resist ",A.resist(b),"  ally ",A.ally(b))
	check(bonus>.9 and bonus<2.2,"bonus range %f"%bonus)
	g.parts=[2]
	g.ranks=[3]
	A.fuse(g)
	A.fuse(g)
	A.fuse(g)
	check(g.ranks[0]==5,"apex fusion cap")
	g.enemies.map(func(z):z.queue_free())
	g.enemies.clear()
	# Effects run on a live target.
	g.spawn(1,g.flat(g.player)+Vector2(1.5,0),0,true)
	var z=g.enemies.back()
	z.health=90000.
	for i in 24:A.shot(b,g,g.flat(z),z)
	check(z.health<90000. and r.shots==0,"storm burst")
	var was=z.health
	A.struck(b,g)
	check(z.health<was,"counter")
	was=z.health
	g.dash_dir=Vector2(1,0)
	A.dashed(b,g)
	check(z.health<was,"dash wave")
	g.armor=0
	r.plate=.5
	A.pulse(b,g)
	check(g.armor==1 and r.plate>19.,"plate")
	g.player.health=20.
	b.s.cool=0.
	b.activate(g)
	check(g.player.health>=40.,"sanctum")
	# One success leads to a related call.
	o.s.chain=[]
	o.director.make(g,[1])
	var j=o.director.jobs.back()
	check(o.tactics.NEXT.has(1),"chain table")
	for k in o.tactics.NEXT:check(k!=o.tactics.NEXT[k] and o.tactics.NEXT[k] in range(80),"chain id")
	o.s.chain=[15]
	check(o.front.next_event(g)==15 and o.s.chain.is_empty(),"chain order")
	# Calling the helicopter leaves time to defend the way out.
	o.leave(g)
	check(o.s.evac_in>12. and g.state=="play","call")
	resume()
	await process_frame
	check(g.op.s.evac_in>10. and g.op.build.s.rise.gear==[5,5,5,5,5] and g.op.build.s.rise.pact==5,"reload")
	for i in 60:
		if g.op.s.evac_in>0.:g.op.endless(g,.25)
		kill()
		g.player.health=60.
	check(g.op.s.evac_in==0.,"arrival")
	for lang in 2:
		g.language=lang
		g.state="play"
		g.pause()
		g.desk.open(g,"forge")
		await snap("forge-endless-%d"%lang)
		g.desk.open(g,"ascend")
		await snap("ascend-%d"%lang)
	g.language=0
	g.state="play"
	g.op.leave(g)
	check(g.state in ["departure","victory"],"extraction "+g.state)
	await done()
