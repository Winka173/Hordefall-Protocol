extends "operation.gd"
# A way with a rule bends that region only and its Alpha pays one part more.
func twists():
	var o=g.op
	var seen={}
	o.s.condition=0
	o.s.twist=0
	for room in 2:
		g.room=room
		g.account.history=[{}]
		for seed_id in range(2000,2120):
			g.run_seed=seed_id
			o.s.route=[10,3]
			o.s.twisted=[]
			o.s.ways=o.Rules.ways(g,o.stream(g,1408))
			var got=o.s.ways.filter(func(v):return v>0)
			check(o.s.ways.size()==2 and got.size()==1,"one way with a rule")
			for id in got:
				seen[id]=true
				check(room>0 or not id in o.Rules.HARSH,"harsh rule too early")
	check(seen.size()==o.Rules.TWISTS.size(),"rules never offered "+str(seen.keys()))
	g.account.history=[]
	g.room=0
	o.s.route=[]
	o.leave(g)
	check(o.s.ways==[0,0],"first run stays plain")
	g.account.history=[{}]
	for vi in 2:
		g.language=vi
		g.room=1
		o.s.route=[10,3]
		o.s.ways=[0,o.Rules.FAST if vi else o.Rules.INVASION]
		o.s.stage="paths"
		o.panel(g,"paths")
		await snap("twist%d"%vi)
	g.language=0
	o.s.ways=[0,o.Rules.FAST]
	o.travel(g,1)
	check(o.s.twist==o.Rules.FAST and o.Rules.active(o.s,o.Rules.FAST) and o.s.condition==0,"rule holds in the region")
	check(not o.s.ways and o.s.twisted==[o.Rules.FAST],"rule remembered")
	if g.bag.on:
		g.bag.s.plan=[]
		var before=g.bag.s.ground.size()
		g.bag.alpha(g,g.flat(g.player)+Vector2(3,0))
		var first=g.bag.s.ground.size()-before
		before=g.bag.s.ground.size()
		g.bag.alpha(g,g.flat(g.player)+Vector2(3,0))
		check(first==g.bag.s.ground.size()-before+1,"one part more, once "+str([first,g.bag.s.ground.size()-before]))
	o.s.route=[4,3]
	o.s.ways=[0,0]
	o.s.stage="paths"
	o.travel(g,0)
	check(o.s.twist==0 and not o.Rules.active(o.s,o.Rules.FAST),"rule ends with the region")

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	await twists()
	await done()
