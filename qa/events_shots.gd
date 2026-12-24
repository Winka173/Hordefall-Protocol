extends "events_mix.gd"
# Pictures only, no checks: one region, one frame of everything that is new.
# QA_WANT picks by name.
func run():
	g.sound.settings(false,false)
	var want=OS.get_environment("QA_WANT")
	setup(2,int(OS.get_environment("QA_MAP")) if OS.has_environment("QA_MAP") else 2,5901)
	still()
	for k in ["sign","house","hunter","flare","bats","fuel","sack","runner"]:
		if want and not k in want:continue
		wipe()
		still()
		match k:
			"sign":
				var e=g.op.director
				e.make(g,[54],true)
				stand(g.resolve(e.current().pos+Vector2(3,5.5),.4))
				e.current().far=true
				for i in 30:g.op.director.Play.beckon(g,e,e.current(),.04)
			"house":
				quiet(.7)
				if h.clues.home<0:continue
				var lot=h.clues.lot
				var away=lot.p.direction_to(lot.porch)
				stand(g.resolve(lot.porch+away*4.5,.4),-away)
				quiet(2.)
			"hunter":
				var row=hunter.book(g)
				row.form=2
				row.at=g.resolve(g.flat(g.player)+Vector2(4,-3),.5)
				hunter.enter(g,row)
				if hunter.z:hunter.z.position=g.surface(g.resolve(g.flat(g.player)+Vector2(3.6,-2.4),.5))
				quiet(.5)
			_:
				if k=="sack":
					g.expedition.heat=2
					omens.book(g).heat=1
					omens.longer(g,g.flat(g.player))
				elif not omens.strike(g,k):printerr("NOTE no place ",k)
				quiet({"flare":1.6,"bats":.45,"runner":1.5}.get(k,.3))
				if k in ["sack","fuel"] and g.enemies:
					g.enemies.back().position=g.surface(g.resolve(g.flat(g.player)+Vector2(3.4,-1.8),.5))
					quiet(.1)
		await shoot(k)
		printerr("NOTE shot ",k," ",Time.get_ticks_msec()/1000)
	quit()
