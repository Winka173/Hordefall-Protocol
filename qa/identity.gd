extends "talents.gd"
# Class passives without any node, and both forms of the branch ultimates.
const I=preload("res://identity.gd")
func ready(job,which):
	deploy(job)
	b.s.nodes=range(7) if which==0 else [6,7,8,9,10,11,0]
	b.rebuild()
	b.s.ultimate=true
	b.s.cool=0.
	check(I.side(b)==which,"side %d %d"%[job,which])

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	# Predator Focus grows with hits in a row and lapses after a pause.
	deploy(6)
	var z=foe(Vector2(3,0))
	var plain=power(z)
	for i in 4:b.hit(g,z,false)
	b.hit(g,z,true)
	check(b.s.precision==6 and is_equal_approx(power(z)-plain,.12),"precision %d %.3f"%[b.s.precision,power(z)-plain])
	for i in 20:b.hit(g,z,true)
	check(b.s.precision==I.PRECISION,"precision cap")
	b.tick(g,4.)
	check(b.s.precision==0,"precision lapse")
	deploy(4)
	z=foe(Vector2(3,0))
	g.armor=0
	plain=power(z)
	g.armor=3
	b.s.loot[4]=2
	check(is_equal_approx(power(z)-plain,.15),"plating %.3f"%(power(z)-plain))
	g.armor=30
	check(power(z)-plain<=.301,"plating cap")
	deploy(12)
	z=foe(Vector2(3,0))
	plain=power(z)
	b.s.evade=2.
	check(is_equal_approx(power(z)-plain,.15) and I.critical(b,g)==.1,"momentum")
	deploy(15)
	g.op.s.risk=0
	check(I.stake(b,g)==10 and I.critical(b,g)==0.,"no risk")
	g.op.s.risk=5
	check(I.stake(b,g)==5 and is_equal_approx(I.critical(b,g),.05),"high stakes")
	# Branch ultimates.
	for which in 2:
		ready(2,which)
		for u in g.op.team.units:u.node.queue_free()
		g.op.team.units.clear()
		b.activate(g)
		var drones=g.op.team.units.filter(func(u):return u.family==1 and u.owner=="class")
		# One carrier leads the swarm, and comes with the card for an advanced drone.
		check(drones.filter(func(u):return u.id==13).size()<=1,"one carrier")
		drones=drones.filter(func(u):return u.id!=13)
		check(drones.size()>=2 and drones.all(func(u):return u.id==(1 if which==0 else 2)),"armada %d: %s"%[which,drones.map(func(u):return u.id)])
		check(which==0 or drones.all(func(u):return u.hp>=98),"heavy hull")
		check(I.ally(b,drones[0])>1.3,"armada power")
		ready(4,which)
		g.armor=0
		b.activate(g)
		var held=g.armor
		var near=foe(Vector2(2,0))
		b.s.heal=0.
		b.defense(g,20,"INFECTED")
		check(near.health<5000,"no counter")
		check(g.armor>held if which==0 else b.s.adrenal>0.,"counter form %d"%which)
		ready(5,which)
		b.activate(g)
		near=foe(Vector2(2,0))
		var far=foe(Vector2(3.5,0))
		near.poison=3.
		far.poison=0.
		I.pulse(b,g)
		check((far.poison>0.)==(which==0),"plague form %d"%which)
		ready(6,which)
		b.activate(g)
		b.s.active=4.
		I.killed(b,g,near)
		check((b.s.active>4.)==(which==1) and I.branch(b,6,0)==(which==0),"sentence form %d"%which)
		ready(8,which)
		b.activate(g)
		near=foe(Vector2(2,0))
		g.op.team.add(g,2,0,g.flat(g.player)+Vector2(1,1),-1.,"class")
		var full=near.health
		I.pulse(b,g)
		check((near.health<full)==(which==1),"field form %d"%which)
		check(I.shelter(b,g,g.op.team.units[-1],10.)==(6. if which==0 else 10.),"shelter %d"%which)
		ready(12,which)
		var tools=g.traps.size()
		b.activate(g)
		check((b.s.active>9.5)==(which==0),"phantom length %.1f"%b.s.active)
		ready(13,which)
		g.armor=0
		b.activate(g)
		check((g.armor>0)==(which==1),"dominion armor")
		near=foe(Vector2(2,0))
		full=near.health
		b.s.storm=0.
		I.tick(b,g,.01)
		check((near.health<full)==(which==0),"storm form %d"%which)
		ready(15,which)
		var items=g.bag.s.house.size()
		b.activate(g)
		check((g.bag.s.house.size()<items)==(which==0),"jackpot form %d"%which)
	for job in I.TEXT:
		for part in 3:
			var row=I.TEXT[job][part]
			check(row=="" or row.split("|").size()==2,"text %d %d"%[job,part])
	await done()
