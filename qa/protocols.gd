extends "operation.gd"

func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.chosen_seed=44848
	g.choice("hq")
	g.condition=21
	g.choice("deploy")
	check(g.state=="brief","locked nightmare")
	g.account.danger=10
	var rules=g.op.Rules
	for id in rules.NAMES.size():
		g.condition=id
		if id==21:await snap("nightmare")
		g.choice("deploy")
		g.choice("skip")
		g.tick(.01)
		var o=g.op
		check(o.s.condition==id and g.state=="play","deploy "+str(id))
		check(g.primary==o.s.start_gun,"start gun")
		if id in [rules.DARK,rules.NIGHTMARE]:check(g.arena.night,"blackout")
		if id==rules.ISOLATED:
			o.s.calls=1
			o.request_support(g)
			check(o.s.support_count==0 and not g.convoy.run,"reinforcement")
		if id==rules.SINGLE:
			check(g.primary==o.s.start_gun and g.bag.s.ground.all(func(r):return r.kind!="gun"),"one gun")
		if id==rules.INVASION:
			g.expedition.explored=27.
			o.update(g,.1)
			check(o.s.invaded,"invading alpha")
		if id in [rules.DOUBLE,rules.CHAOS]:
			g.expedition.prepare(g,false)
			g.expedition.phase=4
			g.expedition.surge=true
			g.expedition.battle=48.
			o.update(g,.01)
			check(o.s.invaded if id==rules.DOUBLE else o.s.shuffle_at>28.,"second front")
		if id==rules.UNSTABLE:
			g.room=1
			g.bag.gain(g,8)
			g.bag.gain(g,8)
			check(o.s.risk==1,"unstable")
		if id==rules.NIGHTMARE:
			o.build.s.points=10
			for k in 10:o.build.learn(g,k)
			for k in 8:o.build.loot(g,k)
			for k in [2,6,10]:g.attach(k)
		g.finish(false)
		g.menu()
		g.choice("hq")
		await process_frame
	g.menu()
	g.choice("archive")
	g.choice("records18")
	g.choice("favorite")
	g.choice("filterruns")
	await snap("history")
	check(g.account.history.size()==rules.NAMES.size() and g.account.history[0].favorite,"favorite")
	g.chosen_seed=0
	g.choice("replayseed")
	check(g.state=="brief" and g.condition==21 and g.chosen_seed==44848,"replay")
	g.choice("deploy")
	g.choice("skip")
	check(not g.parts and not g.op.build.s.nodes and g.op.build.s.loot.max()==0,"power reset")
	print("Rules ",rules.NAMES.size()," records ",g.account.history.size())
	await done()
