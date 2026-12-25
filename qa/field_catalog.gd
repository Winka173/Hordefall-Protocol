extends "operation.gd"
const F=preload("res://fixtures.gd")

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.launching=true
	g.chosen_seed=504
	g.start(false,"expedition")
	g.choice("skip")
	var sites={}
	var devices={}
	var attempts=0
	var hazards={}
	for seed_id in 250:
		# Repeat just the POI stream to select missing layouts without
		# running a fresh, expensive full map build for every rejected draw.
		g.run_seed=10001+seed_id
		var rng=g.op.stream(g,7311)
		var pool=range(24)
		var missing=false
		for k in 4:
			var id=pool.pop_at(rng.randi_range(0,pool.size()-1))
			var options=F.PLANS[id][2]
			var extra=options[rng.randi_range(0,options.size()-1)]
			if not sites.has(id) or not devices.has(extra):missing=true
		if not missing:continue
		attempts+=1
		g.op.team=g.op.Squad.new()
		g.op.threat=g.op.Threat.new()
		g.op.director=g.op.Events.new()
		g.expedition=g.Expedition.new()
		g.begin(120)
		var f=g.op.front
		for i in f.sites.size():
			var a=f.sites[i]
			var o=a.slots[0]
			var s=a.s
			var item={"index":i,"slot":0}
			sites[s.id]=true
			g.player.position=g.surface(a.p)
			if a.slots.size()==3:
				f.interact(g,item)
				check(not s.done,"unpowered claim")
				f.consequence(g,{"status":"success","id":72,"pos":a.p})
				check(s.on,"engineer missed closest generator")
			if s.id in [11,12,13]:
				f.hit(g,o,500,Vector2.RIGHT,false)
			else:f.interact(g,item)
			check(s.done,"unclaimed "+str(s.id))
			var before=[g.scrap,g.tools,g.armor,g.op.s.calls,g.op.build.s.loot.duplicate(),g.drops.size()]
			f.interact(g,item)
			check(before==[g.scrap,g.tools,g.armor,g.op.s.calls,g.op.build.s.loot,g.drops.size()],"duplicate "+str(s.id))
			var aux=a.slots.back()
			devices[aux.kind]=true
			devices[o.kind]=true
			if a.slots.size()==3:devices[6]=true
			if aux.kind in [4,36,37,38,39,40,41]:
				g.op.threat.spawn(g,aux.pos+Vector2(1.,0),0,false,1)
				f.react(g,a)
			if not F.vehicle(aux.kind):
				f.hit(g,aux,550,Vector2.LEFT,false)
				check(not f.alive(aux),"indestructible "+str(aux.kind))
				if aux.kind in range(12,18):
					check(aux.pos in g.fx_field.wet,"missing water")
					if aux.kind==12:
						var arc=aux.pos+Vector2(1.2,0.)
						check(g.op.threat.spawn(g,arc,0,false,0),"conductivity target")
						var z=g.enemies.back()
						var hp=z.health
						g.gun=18
						g.fx_field.fired(g,aux.pos-Vector2(8,0),Vector2.RIGHT,3.,"rifle")
						check(z.health==hp,"arc beyond obstruction")
						g.fx_field.fired(g,aux.pos-Vector2(8,0),Vector2.RIGHT,10.,"rifle")
						check(z.health<hp,"wet ground arc")
					g.fx_field.fire(g,aux.pos,2.)
					check(not g.fx_field.fires.any(func(v):return v[0]==aux.pos),"wet fire")
				if s.spill:
					f.assess(g)
					check(f.sectors[f.sector(a.p)].state==f.HAZARDOUS,"toxin not in sector")
					f.consequence(g,{"status":"success","id":57,"pos":a.p})
					check(not s.spill,"containment")
			else:
				var met=g.arena.wreckage.shot(g,aux.target.bounds[0][0],Vector2.DOWN,390.)
				check(aux.target.intact and aux.target.hp[0]==0.,"partial vehicle %d on map %d at %s, others %s, shot met %s %s %s"%[aux.kind,g.op.s.map,aux.pos.snapped(Vector2(.1,.1)),g.arena.wreckage.targets.filter(func(v):return v!=aux.target and v.pos.distance_to(aux.pos)<4.).map(func(v):return [v.kind,v.pos.snapped(Vector2(.1,.1))]),met,aux.target.get("model",""),aux.target.hp])
			hazards[aux.kind]=true
		await process_frame
		if devices.size()==60 and sites.size()==24:break
	check(devices.size()==60 and sites.size()==24,"coverage")
	print(attempts," layouts / ",sites.size()," POIs / ",devices.size()," devices / ",hazards.size()," adjacent object types")
	await done()
