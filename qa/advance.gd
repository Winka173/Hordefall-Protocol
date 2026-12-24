extends "operation.gd"
# Every infected sent in the main assault must come at the player by itself.
# One that waits to be found holds a place on the field and stalls the wave.
func empty():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.pools.clear()

func walk(id,assault,seconds):
	empty()
	var ex=g.expedition
	var home=g.flat(g.player)
	var p=null
	for side in 4:
		p=ex.horde.point(g,side)
		if p!=null:break
	if p==null:return null
	if not g.op.threat.spawn(g,p,2 if assault else 0,assault,id):return null
	var z=g.enemies.back()
	var from=home.distance_to(g.flat(z))
	var best=from
	var fought=false
	for i in int(seconds*30):
		g.player.health=120.
		g.op.threat.pending.clear()
		# Nothing else may enter, and the squad may not shoot it awake.
		for other in g.enemies.duplicate():
			if other!=z:
				g.enemies.erase(other)
				other.queue_free()
		# Foes far away take turns by this clock
		g.op.team.sense.clock+=1
		g.update_enemies(1./30.)
		if not is_instance_valid(z) or z.health<=0:return [from,0.,true]
		best=minf(best,home.distance_to(g.flat(z)))
		fought=fought or z.windup>0.
		if assault and (fought or best<from-2.):break
	return [from,best,fought]

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.expedition.phase=g.expedition.Phase.HORDE_ASSAULT
	var tried=0
	for id in g.op.threat.BODIES.size():
		var row=walk(id,true,7.)
		if row==null:continue
		tried+=1
		check(row[2] or row[1]<row[0]-2.,"type %d stands still in the assault: %.1f m to %.1f m"%[id,row[0],row[1]])
	check(tried>=70,"only %d types could be placed"%tried)
	# Outside the assault a sleeper still lies in wait until something wakes it.
	var idle=walk(8,false,3.)
	check(idle!=null and idle[1]>idle[0]-.5,"ambient sleeper woke by itself %s"%[idle])
	# An alpha thrown off the map must come back to ground the player can reach.
	empty()
	g.op.threat.boss(g,g.expedition.horde.point(g,0),31)
	var boss=g.current_boss
	var off=Vector2(0,200)
	check(not g.flow.has(g.nav_cell(off)),"the test spot is on the map")
	boss.position=g.surface(off)
	for i in 240:
		g.player.health=120.
		# Foes far away take turns by this clock
		g.op.team.sense.clock+=1
		g.update_enemies(1./30.)
	check(g.flow.has(g.nav_cell(g.flat(boss))),"the alpha stays out of reach at %s"%g.flat(boss))
	# A foe that leaves the field without a kill must not keep the alpha away.
	empty()
	var ex=g.expedition
	ex.horde.issued=ex.horde.total
	ex.horde.cleared=ex.horde.quota-3
	for i in 60:ex.settle(g,1./30.)
	check(ex.horde.cleared<ex.horde.quota,"the assault closed too early")
	for i in 60:ex.settle(g,1./30.)
	check(ex.horde.cleared==ex.horde.quota,"a vanished foe still blocks the alpha")
	await done()
