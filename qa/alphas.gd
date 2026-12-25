extends "persistence.gd"

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.op.director.withdraw(g)
	g.player.position=g.surface(Vector2.ZERO)
	g.camera.position=Vector3(0,23,27)
	kill()
	var place=Vector2(3.,-1.)
	g.op.threat.boss(g,place,1)
	var w=g.current_boss
	w.rotation.y=0.
	var original=w.health
	g.damage(w,50,Vector2.UP,false,false,"RIFLE")
	check(w.shield==210 and original-w.health<16,"shield frontal")
	g.damage(w,50,Vector2.DOWN,false,false,"RIFLE")
	check(w.shield==210 and original-w.health>65,"shield flank")
	g.damage(w,140,Vector2.UP,false,true,"RIFLE")
	check(w.shield==0. and not w.guard.visible,"shield shatter")
	# A weak point holds an eighth of the body, and the body grows with the region.
	g.damage(w,ceili(w.vitality*.125)+1,Vector2.LEFT,true,false,"RIFLE")
	check(g.op.s.breaks==2 and w.health>0,"first break")
	# The hole has to be on the side the shot came from.
	var burst=w.sockets.filter(func(n):return not n.visible)
	check(burst.size()==1 and burst[0].global_position.x>w.global_position.x and burst[0].get_meta("wound").visible,"wrong side burst")
	w.set_meta("ability",0.)
	g.op.threat.tick(g,.02)
	g.op.threat.tick(g,.41)
	var saved=w.get_meta("alpha_state").duplicate(true)
	check(saved.cast!="","windup")
	await disk()
	w=g.current_boss
	var resumed=w.get_meta("alpha_state")
	check(resumed.cast==saved.cast and is_equal_approx(resumed.time,saved.time),"windup restore")
	check(w.sockets.filter(func(n):return not n.visible).size()==1 and not w.guard.visible,"broken side restore")
	check(g.op.s.sources.RIFLE[2]==1,"crit attribution")
	g.op.threat.tick(g,.01)
	await snap("shield")
	var attack=w.marker
	kill()
	check(attack.is_queued_for_deletion(),"cancel on death")
	g.player.health=100000
	g.blood=0
	var seen=[]
	var alpha_kinds=g.op.threat.alpha.Moves.KINDS
	var species=40+g.op.threat.alpha.Titan.PACE.size()
	for id in species:
		g.op.threat.boss(g,place,id)
		var z=g.current_boss
		var alpha=g.op.threat.alpha
		var a=z.get_meta("alpha_state")
		for phase in 3:
			z.health=z.vitality*[1.,.58,.23][phase]
			for cycle in ([3,4,10][phase]):
				z.position=g.surface(Vector2(1.94,-.61) if phase<2 else Vector2(3.1,-1.2))
				# Tides, pulls and shoves move the player. Every attack starts from the same place.
				g.player.position=g.surface(Vector2.ZERO)
				z.set_meta("ability",0.)
				a.rest=0.
				if id==18 and cycle==0:g.op.threat.spawn(g,Vector2(3,0),0,false,0)
				alpha.shared=0.
				g.fx_field.fires=[]
				for puddle in g.pools:
					puddle[2].queue_free()
					puddle[3].queue_free()
				g.pools=[]
				g.op.s.boss_adds=4
				z.set_meta("alpha_state",a)
				a.age=0.
				a.kin=0.
				a.meals=2
				a.regrown=0
				a.mutes=0
				alpha.moves.clear(g)
				alpha.tick(g,z,.03)
				# Without a way out it waits a moment before it strikes.
				for i in 6:
					if a.cast:break
					z.set_meta("ability",0.)
					a.rest=0.
					alpha.tick(g,z,.03)
				check(a.phase==phase and not a.cast.is_empty(),"schedule %d/%d/%d"%[id,phase,cycle])
				if a.cast not in seen:seen.append(a.cast)
				for i in 9:
					alpha.tick(g,z,.14)
					z.animate(.14,0.,0.)
					alpha.pose(z)
					if i==5 and phase==0 and cycle==0 and id in [0,1,8,9,16,24,30,37,39]:
						g.camera.size=7.9
						await snap("alpha"+str(id))
				# A wide blow gives more time to walk out.
				check(a.time<1.35 or a.has("sig"),"windup too long "+str(id))
				alpha.tick(g,z,a.time+.01)
				for i in 420:
					if a.cast=="":break
					alpha.tick(g,z,.03)
				check(a.cast=="" and a.rest>0 and not is_instance_valid(z.marker),"recover "+str(id))
				for alarm in g.op.threat.pending:alarm[5].queue_free()
				g.op.threat.pending=[]
				g.advance(.045)
				g.player.health=100000
		kill()
		await process_frame
	alpha_kinds=alpha_kinds+g.op.threat.alpha.Titan.KINDS
	var signs=alpha_kinds.duplicate()
	signs.assign(seen.filter(func(m):return g.op.threat.alpha.moves.signs.own(m)))
	check(signs.size()>=36,"missing signatures, only "+str(signs))
	print("without its signature: ",g.op.threat.alpha.moves.signs.OWN.values().filter(func(m):return m not in signs))
	seen=seen.filter(func(m):return m not in signs)
	check(seen.size()==44+alpha_kinds.size() and alpha_kinds.all(func(m):return m in seen),"missing attacks "+str(alpha_kinds.filter(func(m):return m not in seen)))
	print(species," Alphas x 3 phases, ",species*17," attacks, signatures ",signs.size(),", unique actions ",seen.size()," ",seen)
	g.op.finish(g,false)
	g.desk.open(g,"records18")
	g.choice("breakdown")
	await snap("chart")
	check(g.account.history[0].sources.has("RIFLE"),"history")
	await done()
