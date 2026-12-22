extends "operation.gd"

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4279
	for i in 10:
		g.menu()
		g.choice("hq")
		g.choice("deploy")
		g.choice("skip")
		var o=g.op
		var d=o.departure
		o.s.map=d.Regions.find(i)
		o.leave(g)
		var next=o.s.route[0]
		var k=g.kills
		var hp=g.player.health
		g.choice("travel_0")
		check(g.state=="departure" and d.kind==i,"start "+str(i))
		for frame in 54:
			d.step(g,.05)
			if frame==10 and i in [0,6,9]:await snap("arrive"+str(i))
		await snap("depart"+str(i))
		for frame in 43:d.step(g,.05)
		if i in [0,4,6,9]:await snap("leaving"+str(i))
		if i%2:g.choice("skip")
		else:
			while g.state=="departure" and d.t<6.:d.step(g,.05)
		check(g.state=="play" and g.room==1 and o.s.map==next and g.player.health==hp and g.kills==k,"travel "+str(i))
		check(not is_instance_valid(d.scene) and g.player.visible and g.camera.position.x<25.,"cleanup "+str(i))
		await process_frame
	g.room=3
	g.op.s.won=true
	g.op.leave(g)
	g.choice("evacuate")
	for i in 161:g.op.departure.step(g,1./30.)
	check(g.state=="victory" and g.account.history.size()==1 and g.account.history[0].extract,"final evac")
	print("10 arrivals, boarding, skip, route transfer and final evacuation")
	await done()
