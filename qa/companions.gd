extends "persistence.gd"

func arena(walls=[]):
	g.arena.walls=walls
	g.walkable.clear()
	g.origin=Vector2i(99,99)
	g.refresh_flow(Vector2.ZERO)

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.chosen_seed=5247
	g.job=0
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	kill()
	g.player.position=g.surface(Vector2.ZERO)
	g.aim=Vector2.RIGHT
	# Soldiers of a radio call may already stand on the field.
	for u in g.op.team.units:
		u.node.queue_free()
		u.ring.queue_free()
	g.op.team.units.clear()
	g.op.team.add(g,2,3,Vector2(1,0),-1.,"class")
	g.op.team.add(g,2,4,Vector2(-1,0),-1.,"class")
	g.op.team.add(g,2,7,Vector2(0,1),-1.,"class")
	g.op.team.add(g,3,0,Vector2(0,-1),-1.,"class")
	arena()
	g.op.threat.spawn(g,Vector2(7,0),0,false,0)
	g.op.threat.spawn(g,Vector2(0,-4),0,false,0)
	arena([[Vector2(2,0),0.,Vector2(.25,1.)]])
	g.op.team.order(g)
	check(g.op.team.anchor.x>0 and g.op.team.anchor.x<1.5,"hold through wall")
	await snap("orders-hold")
	arena()
	g.op.team.order(g)
	await snap("orders-focus")
	check(g.op.team.target==g.enemies[0],"focus aim")
	g.op.threat.ambush.still=4.125
	g.enemies[0].set_meta("salvo",true)
	await disk()
	check(g.op.threat.ambush.still==4.125 and g.enemies[0].has_meta("salvo"),"ambush saved")
	arena()
	var t=g.op.team
	check(t.command==2 and t.target==g.enemies[0],"focus saved")
	t.tick(g,.03)
	var roles=t.units.map(func(u):return u.brain.intent)
	print("Roles ",roles)
	check(roles==["flank","cover","screen","attack"],"roles")
	g.damage(t.target,99999,Vector2.UP,true)
	t.tick(g,.26)
	check(t.target==g.enemies[0],"focus after kill")
	t.order(g)
	check(t.target==null and t.command==3,"recall clears mark")
	t.command=0
	var u=t.units[0]
	u.hp=4
	t.tick(g,.03)
	check(u.brain.intent=="withdraw","wounded")
	u.hp=u.maxhp
	kill()
	g.op.threat.add_alert(g,g.flat(u.node),"acid",1.9,1.2,8)
	u.brain.rethink=0.
	t.tick(g,.03)
	check(u.brain.intent=="evade","escape centered hazard")
	g.op.threat.pending.pop_back()[5].queue_free()
	t.command=1
	t.anchor=Vector2(4,-1)
	for i in 75:t.tick(g,.033)
	check(g.flat(u.node).distance_to(t.anchor)<1.55,"hold")
	arena([[Vector2(4,0),0.,Vector2(.45,2.48)]])
	t.command=3
	u.node.position=g.surface(Vector2(10,0))
	var detour=0.
	var max_step=0.
	for i in 185:
		var p=g.flat(u.node)
		t.tick(g,.033)
		var q=g.flat(u.node)
		max_step=maxf(max_step,p.distance_to(q))
		detour=maxf(detour,absf(q.y))
		check(g.resolve(q,.28).is_equal_approx(q),"inside wall")
	print("Return via ",detour," max step ",max_step," final ",g.flat(u.node))
	check(max_step<.37 and detour>2.7 and g.flat(u.node).length()<2.2,"recall through navigation")
	arena()
	t.command=0
	u.node.position=g.surface(Vector2(5,0))
	g.op.threat.spawn(g,Vector2(5,.45),0,false,0)
	var z=g.enemies.back()
	z.cooldown=0.
	u.shield=0. # The shield bearer may have covered this one.
	var hp=u.hp
	for i in 36:g.update_enemies(.033)
	check(u.hp==hp-14,"second strike after cooldown")
	arena([[Vector2(5,.22),0.,Vector2(2.,.05)]])
	z.cooldown=0.
	check(not t.intercept(g,z,g.flat(z),5.),"hit through cover")
	g.start(false,"story")
	g.choice("skip")
	g.story.companion(g)
	g.tick(.025)
	check(g.story.escort.intent in ["cover","patrol","evade"],"rescued survivor")
	g.pilot=9
	g.start(false,"classic")
	kill()
	arena()
	g.spawn(1,Vector2(3.,0.),0)
	for i in 36:g.advance(.033)
	check(g.bite_wait>0 and g.hound.intent=="attack","hound chase and bite")
	await done()
