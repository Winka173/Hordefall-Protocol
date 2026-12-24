extends "operation.gd"
const F=preload("res://fixtures.gd")
func run():
	g.setting_music=false
	g.setting_fx=false
	g.reduced=true
	g.mobile=true
	g.sound.settings(false,false)
	g.chosen_seed=55233
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.room=1
	g.op.s.map=11
	g.story.zone=g.op.FORMS[11]
	for id in range(8000,8240):
		g.run_seed=id
		var stream=g.op.stream(g,7311)
		var pool=range(24)
		var good=false
		for k in 4:
			var plan=F.PLANS[pool.pop_at(stream.randi_range(0,pool.size()-1))]
			var aux=plan[2][stream.randi_range(0,plan[2].size()-1)]
			if aux in [18,19,20,22,23,54]:good=true
		if good:break
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	var taps=g.story.spots.filter(func(s):return s.get("address",-1)==22)
	check(taps.size()==1,"water station")
	if not taps:
		await done()
		return
	var p=taps[0].pos
	g.player.position=g.surface(p)
	g.story.find_near(g,p)
	g.fx_field.fire(g,p,20.)
	g.interact()
	check(g.fx_field.fires.is_empty() and g.fx_field.wet.has(p),"extinguish")
	var r=g.fx_field.reactions
	g.gun=19
	g.fx_field.fired(g,p-Vector2(8,0),Vector2.RIGHT,5.,"ice")
	check(r.patches.is_empty(),"blocked")
	g.fx_field.fired(g,p-Vector2(8,0),Vector2.RIGHT,9.,"ice")
	g.spawn(1,p+Vector2(.25,.95),0,true)
	var z=g.enemies.back()
	z.health=1000
	r.tick(g,.27)
	check(z.frozen>0. and r.patches.size()==1,"ice on wet")
	g.camera.position=g.world(p)+Vector3(0,23,27)
	g.story.district.reveal(p,.25)
	await snap("ice")
	resume()
	await process_frame
	r=g.fx_field.reactions
	check(g.fx_field.wet.has(p) and r.patches.size()==1 and r.patches[0].left<5.,"ice restore")
	g.gun=3
	g.fx_field.fired(g,p,Vector2.UP,6.38,"flame")
	check(not r.patches and g.fx_field.wet.has(p),"thaw to water")
	g.gun=28
	z=g.enemies.back()
	var hp=z.health
	for j in 5:g.fx_field.fired(g,p,Vector2.UP,7.,"shock")
	check(z.health==hp-39 and r.patches.size()==1,"single chain on ignition")
	r.tick(g,.1)
	check(z.health==hp-50,"arc tick")
	r.tick(g,2.2)
	check(not r.patches and not r.marks,"expired")
	var f=g.op.front
	var tank=f.objects.filter(func(o):return o.slot==2 and o.kind in [18,19,20,22,23,54])[0]
	f.hit(g,tank,999,Vector2.LEFT,false)
	var a=f.sites[tank.site]
	check(a.s.spill,"spill")
	g.fx_field.fire(g,tank.pos,5.)
	g.camera.position=g.world(tank.pos)+Vector3(0,23,27)
	g.player.position=g.surface(tank.pos+Vector2(2.,2.))
	var count=g.fx_field.stats.explosions
	f.tick(g,.53)
	check(not a.s.spill and g.fx_field.stats.explosions>count,"ignition")
	count=g.fx_field.stats.explosions
	f.tick(g,.53)
	check(g.fx_field.stats.explosions==count,"recursion")
	for i in 6:g.pyro.update(g,.035)
	await snap("flash")
	resume()
	await process_frame
	check(not g.op.front.sites[tank.site].s.spill and p in g.fx_field.wet,"consumed state")
	print("Water, frost, thaw, arc, ignition, restore")
	await done()
