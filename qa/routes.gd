extends "operation.gd"
const R=preload("res://routes.gd")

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
	var o=g.op
	check(o.s.regional and R.REGIONS.size()==o.C.MAPS.size(),"missing new route rules")
	var before=[o.rng.state,o.loot_rng.state]
	var codex=g.account.codex.duplicate()
	for room in 2:
		g.room=room
		var candidates=R.open(g)
		check(candidates.all(func(id):return id in o.Area.PLANS),"only open ground")
		for seed_id in range(1000,1100):
			g.run_seed=seed_id
			o.s.route=[]
			o.s.rerolls=1
			o.leave(g)
			var first=o.s.route[0]
			var second=o.s.route[1]
			g.choice("swaproute")
			var changed=o.s.route[1]
			check(first==o.s.route[0] and changed!=second and changed in candidates and o.FORMS[first]!=o.FORMS[changed],"reroll "+str(seed_id))
			g.choice("swaproute")
			check(o.s.route[1]==changed and o.s.rerolls==0,"duplicate reroll")
			for id in o.s.route:
				var old=o.stream(g,5274)
				old.seed=g.run_seed*9973+room*137+id*37+5274
				check(R.encounter(g.run_seed,room+1,id,false)==[(id*7+old.randi_range(0,6))%18,(id*5+old.randi_range(0,4))%39],"legacy seed")
				check(R.reward(id,false)==id%8,"legacy loot")
				check(R.preview(g,id)==R.preview(g,id),"unstable preview")
	check(before==[o.rng.state,o.loot_rng.state] and codex==g.account.codex,"preview changed run")
	g.run_seed=4415
	g.room=0
	o.s.route=[2,7]
	o.s.rerolls=1
	var boss=R.encounter(g.run_seed,1,2,o.s.regional)[1]
	g.account.codex.erase("boss."+str(boss))
	check(R.preview(g,2).boss==-1,"boss spoiler")
	g.account.codex.append("boss."+str(boss))
	check(R.preview(g,2).boss==boss,"known boss")
	g.language=1
	await snap("regional")
	if DisplayServer.get_name()!="headless":
		for i in 2:
			var a=g.hud.actions.filter(func(v):return v[1].begins_with("travel_"))[i]
			check(a[1]=="travel_"+str(i) and a[0].size.y>=100,"full route selection")
	g.language=0
	g.text_scale=1.2
	o.s.condition=o.Rules.ISOLATED
	check(R.preview(g,2).support==-1,"isolated support")
	await snap("regional-large")
	o.s.condition=0
	var count=0
	for id in R.EARLY+R.LATE+R.Wild.MORE+[29]:
		g.room=0 if id in R.EARLY else (2 if id==29 else 1)
		o.s.route=[id]
		o.s.stage="paths"
		o.panel(g,"paths")
		var info=R.preview(g,id)
		var expected=o.build.s.loot.duplicate()
		if not g.bag.on:expected[info.reward]+=1
		if id==29:await snap("regional-final")
		o.travel(g,0)
		await process_frame
		check(o.s.map==id and o.threat.wave==info.wave and o.build.s.loot==expected,"arrival "+str(id))
		check(o.front.sites[0].s.id==info.site,"site "+str(id))
		var support=o.front.sites.any(func(a):return R.Fixtures.PLANS[a.s.id][3]==7)
		check(int(support)==info.support,"support "+str(id))
		check(info.alternate==(g.room<3 and 11 in g.expedition.evac.contracts),"alternate boss")
		check(o.s.boss==R.encounter(g.run_seed,g.room,id,o.s.regional)[1],"alpha")
		var hits=0
		for slot in 300:
			if o.Focus.weapon(g,0,slot) in o.Focus.GUNS[R.REGIONS[id][2]]:hits+=1
		check(hits>52 and hits<130,"regional weapon bias "+str([id,hits]))
		count+=1
	print("200 reroll seeds, ",count," destination checks, known and unseen Alpha, isolation, legacy rolls")
	await done()
