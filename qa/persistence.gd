extends "operation.gd"

func disk():
	var spots=g.story.spots.map(func(item):return item.pos)
	var progress=g.expedition.evac.s.duplicate(true)
	var budget=g.op.threat.cap
	var count=g.op.team.units.size()
	g.preview=false
	g.checkpoint()
	g.preview=true
	g.menu()
	g.account=g.Operation.account()
	g.expedition_saved={}
	g.preview=false
	g.read_save()
	g.preview=true
	g.choice("hq")
	check(g.op.enabled and g.op.s.version==preload("res://region.gd").VERSION,"protocol missing")
	check(g.story.spots.map(func(item):return item.pos)==spots,"lots moved on disk")
	check(g.expedition.evac.s.site==progress.site and is_equal_approx(g.expedition.evac.s.work,progress.work),"evac progress")
	check(g.op.threat.cap==budget,"room budget")
	check(g.op.team.units.size()==count,"squad")
	await process_frame

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=5247
	g.job=2
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.op.s.calls=1
	g.op.s.support=2
	g.journal()
	await snap("atlas")
	g.pause()
	check(g.state=="play","map paused forever")
	g.choice("call")
	# Someone within its reach: a wide region may be empty this early
	g.op.threat.spawn(g,g.resolve(g.flat(g.player)+Vector2(6,0),.4),0,false,0)
	for i in 75:g.tick(.04)
	check(is_instance_valid(g.op.gunship.chopper) and g.op.gunship.s.burst>0,"gunship missed")
	await snap("support")
	await disk()
	check(is_instance_valid(g.op.gunship.chopper) and g.op.gunship.s.t>2.9,"gunship resume")
	g.op.gunship.tick(g,17.)
	check(g.op.gunship.chopper==null,"gunship departure")
	var p=g.story.spots[-1].pos
	g.player.position=g.surface(p)
	for i in 20:g.tick(.018)
	await snap("inside")
	g.interact()
	if g.state=="parts":g.pause()
	check(g.story.spots[-1].done,"loot")
	var hit=g.story.district.buildings[-1][0]+Vector2(1,0)
	g.detonate(hit,4.,160,true)
	for i in 25:g.tick(.018)
	await snap("fieldblast")
	var depth=g.arena.terrain.height(hit)
	check(depth<-.12,"crater at remote lot")
	await disk()
	check(g.story.spots[-1].done,"loot duplication")
	check(absf(depth-g.arena.terrain.height(hit))<.01,"remote crater persistence")
	var ex=g.expedition
	var site=ex.evac.sites[1]
	g.player.position=g.surface(site)
	g.track(0.)
	ex.update(g,ex.opens+1.)
	g.interact()
	check(ex.evac.s.site==1 and ex.phase==3,"wrong contract")
	for i in 42:ex.update(g,.05)
	await snap("relay")
	await disk()
	ex=g.expedition
	check(ex.evac.marker!=null and ex.phase==3,"field evac not restored")
	for i in 3200:
		ex.update(g,.1)
		if ex.phase==5:break
		if i%8==0:kill()
		if i%100==0:await process_frame
	check(ex.phase==5,"remote boss never arrived")
	kill()
	ex.update(g,.05)
	g.player.position=g.surface(ex.evac.s.pos)
	ex.update(g,.05)
	g.interact()
	check(g.state=="paths","field exit missing")
	g.choice("swaproute")
	var route=g.op.s.route.duplicate()
	await disk()
	g.pause()
	g.op.leave(g)
	check(route==g.op.s.route and g.op.s.rerolls==0,"route rerolled on resume")
	g.bag.s.merge({"due":0,"tray":[]},true)
	g.choice("travel_0")
	check(g.state=="departure","missing travel animation")
	g.choice("skip")
	await disk()
	check(g.room==1 and g.op.s.map==route[0],"room lost")
	g.op.leave(g)
	g.op.s.route=[19]
	g.bag.s.merge({"due":0,"tray":[]},true)
	g.choice("travel_0")
	check(g.state=="departure","missing travel animation")
	g.choice("skip")
	await process_frame
	g.player.position=g.surface(g.story.District.street(26.,-4.))
	for i in 6:g.tick(.022)
	await snap("night")
	g.language=1
	g.journal()
	await snap("vietmap")
	await done()
