extends "operation.gd"
# Trees torn out by blasts: which fall, which way, what they open, whom they
# hit, and that they still lie there after saving and loading. Then fire: it
# climbs, ends, leaves nothing burning, and stays out in the rain.
func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=4242
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	var t=g.arena.timber
	check(t.standing.size()>40,"no trees known, %d"%t.standing.size())
	var walls=g.arena.walls
	var pick=-1
	for i in t.standing.size():
		var a=t.standing[i]
		if a[3] and a[1]>3. and g.arena.area.inside(a[0]):
			pick=i
			break
	check(pick>=0,"no tree with a trunk to bump into")
	if errors:
		await done()
		return
	var tree=t.standing[pick]
	check(walls.has(tree[3]),"trunk is not a wall")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	# A small charge does nothing, a far one neither
	t.pressure(g,tree[0]+Vector2(.5,0),1.,20)
	t.pressure(g,tree[0]+Vector2(9,0),3.,200)
	check(not t.fallen(pick),"falls for nothing")
	var from=tree[0]+Vector2(-1.2,0)
	t.pressure(g,from,4.,160)
	check(t.fallen(pick) and not walls.has(tree[3]),"stands on")
	var way=Vector2.from_angle(t.down.filter(func(d):return d[0]==pick)[0][1])
	check(way.dot(from.direction_to(tree[0]))>.95,"falls towards the blast")
	g.op.threat.spawn(g,tree[0]+way*tree[1]*.5,0,false,0)
	var z=g.enemies.back()
	z.position=g.surface(tree[0]+way*tree[1]*.5)
	z.health=500.
	var before=z.health
	for i in 80:t.tick(g,1./60.)
	check(not is_instance_valid(z) or z.health<before,"misses who stands below")
	check(t.turn(9.,4.)==t.FLAT and t.turn(0.,4.)==0.,"pose")
	for i in 200:t.tick(g,1./60.)
	check(not t.busy,"never comes to rest")
	var kept=t.export_state()
	resume()
	var now=g.arena.timber
	check(not is_same(now,t) and now.export_state().size()==kept.size(),"save %d of %d"%[now.export_state().size(),kept.size()])
	check(now.fallen(pick) and not g.arena.walls.has(now.standing[pick][3]),"trunk is back after loading")
	# Never more than the shader has room for
	for a in now.standing:now.pressure(g,a[0]+Vector2(.3,0),2.,200)
	check(now.down.size()+now.lit.size()==(now.FEW if g.reduced else now.MOST),"count %d"%now.down.size())
	await fire()
	print("trees ",now.standing.size()," down ",now.down.size())
	await done()

func fire():
	resume()
	var t=g.arena.timber
	t.down.clear()
	t.lit.clear()
	var i=t.close(g.flat(g.player),60.).filter(func(k):return t.standing[k][1]>2.5)[0]
	var tree=t.standing[i]
	g.air.soaked=1.
	check(not t.catch(g,i),"burns in the rain")
	g.air.soaked=0.
	g.fx_field.fire(g,tree[0]+Vector2(.5,.3),6.,"QA")
	for k in 90:
		t.spread(g)
		if t.lit.size()>0:break
	check(t.lit.size()>0,"a fire at the foot does nothing")
	var most=0
	for k in 60*40:
		t.tick(g,1./60.)
		most=maxi(most,t.lit.size())
		if k==200:
			check(t.torches.size()==t.lit.size(),"torches %d of %d"%[t.torches.size(),t.lit.size()])
			check(t.export_state().size()==t.down.size()+t.lit.size(),"a burning tree is not saved")
		if k==1500:g.air.soaked=1.
	check(most<=t.TORCHES[0],"too many burn at once %d"%most)
	check(t.lit.is_empty() and t.torches.is_empty(),"burns for ever")
	check(t.down.size()>0 and t.down.all(func(d):return d[3]>.9),"nothing burnt down")
	print("burnt ",t.down.size()," still upright ",t.down.filter(func(d):return d.size()>5).size())
	# Charcoal can still be torn out by a blast.
	t.down=[[i,0.,9.,.98,true,true]]
	t.pressure(g,tree[0]+Vector2(-.6,0),3.,160)
	check(t.down.any(func(d):return d[0]==i and d.size()==5),"charcoal is not torn out")
