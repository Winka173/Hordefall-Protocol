extends "operation.gd"

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=2424
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.blood=0
	var o=g.op
	for id in 80:
		kill()
		var e=o.director
		e.make(g,[id])
		var j=e.current()
		var previous=o.s.events
		for step in 650:
			if not e.current():break
			if step%10==0:kill()
			g.player.position=g.surface(j.pos)
			e.tick(g,.1)
			if e.current() and step>32:e.interact(g)
		check(j.status=="success","event %d %s"%[id,j.status])
		e.withdraw(g)
		check(o.s.events==previous+1,"event payout "+str(id))
		check(o.s.cleared==0 and not o.s.won,"optional boss cleared sector")
		if id%4==0:await process_frame
	print("80 success paths, ",o.s.events," payouts")
	kill()
	var ex=g.expedition
	for id in range(1,12):
		var e=preload("res://evac.gd").new()
		e.setup(g)
		e.contracts[1]=id
		g.player.position=g.surface(e.sites[1])
		e.start(g,false)
		var before=g.scrap
		for frame in 850:
			g.player.position=g.surface(e.s.pos)
			ex.battle=frame*.1
			ex.horde.cleared=frame/10
			e.advance(g,.1)
		check(e.s.settled and not e.s.failed and g.scrap==before+15,"contract "+str(id))
		e.marker.queue_free()
		e.model.queue_free()
		await process_frame
	print("11 field contracts")
	await done()
