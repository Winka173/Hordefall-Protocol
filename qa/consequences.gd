extends "operation.gd"

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=4242
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var o=g.op
	var e=o.director
	e.withdraw(g)
	for id in 80:
		for outcome in ["skipped","failed","partial"]:
			var risk=o.s.risk
			var scrap=g.scrap
			var wins=o.s.events
			e.make(g,[id])
			var j=e.current()
			if outcome!="skipped":j.status="engaged"
			if outcome=="partial":j.work=.53*j.need
			j.left=.014
			e.tick(g,.02)
			check(j.status==outcome and e.marker==null and e.prop==null,"cleanup "+str(id)+" "+outcome)
			e.resolve_call(g,"success")
			e.withdraw(g)
			check(g.scrap==scrap+(3 if outcome=="partial" else 0),"refund "+str(id))
			check(o.s.risk==risk+int(outcome=="failed") and o.s.events==wins,"penalty "+str(id))
		if id%5==0:await process_frame
	print("80 x skip / timeout / partial / cleanup and no duplicate payout")
	kill()
	g.blood=2
	var site=Vector2(2.,-1.)
	o.threat.boss(g,site,1)
	var w=g.current_boss
	var book=g.arena.wreckage
	var meshkeys=["7socket1/-1","7socket1/1","7mantle1","7riot"]
	for key in meshkeys:
		g.Actor.models.erase(key)
		check(book.actor_mesh(key)!=null,"missing cold model "+key)
	g.damage(w,9999,Vector2.DOWN,true,true,"MORTAR")
	for i in 140:book.update(g,.04)
	var count=book.targets.size()
	g.checkpoint()
	var expected=book.landed.size()
	# An alpha falls whole (sever.gd): only its guard, weak points and plates fly
	# off. Its old trim "7mantle1" is still needed by debris in older saves.
	var lies=func(key):return book.landed.any(func(item):return item[0][0]=="body" and item[0][1].begins_with(key))
	for key in ["7riot","7socket1/","#plate:1"]:check(lies.call(key),"lost "+key)
	check(w in g.fallen and w.visible and w.torso.visible and w.head.visible,"alpha body gone")
	check(w.sockets.all(func(part):return not part.visible) and not w.guard.visible,"alpha parts doubled")
	for key in meshkeys:g.Actor.models.erase(key)
	g.menu()
	g.choice("hq")
	check(g.run_seed==4242 and g.arena.wreckage.targets.size()==count,"restored wrong map")
	check(expected==g.arena.wreckage.landed.size() and expected>6,"cold debris restore")
	print("Cold rig recovery ",expected," pieces")
	await done()
