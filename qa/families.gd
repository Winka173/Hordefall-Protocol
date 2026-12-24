extends "persistence.gd"
# The drowned, the fused and their four Alphas: blows, counterplay, spawn, saves.
var B
var home

func wipe():
	for z in g.enemies:
		if is_instance_valid(z.marker):z.marker.queue_free()
		z.queue_free()
	g.enemies.clear()
	g.current_boss=null
	for a in g.op.threat.pending:a[5].queue_free()
	g.op.threat.pending.clear()
	g.op.threat.alpha.shared=0.
	g.player.position=g.surface(home)
	g.player.health=100.
	g.hurt=0.
	g.armor=0
	g.dash_time=0.

func one(id,offset):
	wipe()
	g.op.threat.budget=72
	g.op.threat.cap=26
	check(g.op.threat.spawn(g,home+offset,0,false,id),"spawn %d"%id)
	var z=g.enemies[-1]
	z.set_meta("ability",99.)
	return z

# Runs the enemy clock until its blow has landed.
func fight(z,seconds,walk=Vector2.ZERO):
	var cast=""
	for i in int(seconds*30):
		g.hurt=maxf(0.,g.hurt-1./30.)
		if not is_instance_valid(z) or z.health<=0:break
		g.op.threat.tick(g,1./30.)
		if B.state(z).cast:cast=B.state(z).cast
		if walk!=Vector2.ZERO and cast:g.player.position=g.surface(g.resolve(g.flat(g.player)+walk*5.1/30.,.34))
	return cast

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	B=g.op.threat.Breeds
	home=g.flat(g.player)
	var far=[4.5,3.,1.8,1.8,4.5,4.5,5.,3.,3.,6.]
	for k in 10:
		var id=80+k
		var z=one(id,Vector2(0,far[k]))
		check(z.breed==k and z.find_children("*","MeshInstance3D",true,false).size()>7,"model %d"%id)
		if k==3:B.state(z).sunk=0.
		var cast=fight(z,5.)
		check(cast==B.KIT[k][0],"%d used %s"%[id,cast])
		if k<9:check(g.player.health<100.,"%d never landed on a standing player"%id)
		else:check(B.state(z).mines.size()>0,"no mine")
		z=one(id,Vector2(0,far[k]))
		if k==3:B.state(z).sunk=0.
		if k in [0,1,2,3,4,5,6,8]:
			# Walking away once the ground is marked must be enough.
			for i in 90:
				g.op.threat.tick(g,1./30.)
				if B.state(z).cast:break
			var way=Vector2.RIGHT if k in [0,5,8] else Vector2.UP
			while B.state(z).cast:
				g.op.threat.tick(g,1./30.)
				if B.state(z).time<B.state(z).duration-.35:g.player.position=g.surface(g.resolve(g.flat(g.player)+way*5.1/30.,.34))
			check(g.player.health>=100.,"%d cannot be walked out of"%id)
	# Counterplay.
	var z=one(85,Vector2(0,6))
	z.rotation.y=0.
	var full=z.health
	g.damage(z,20,Vector2.UP)
	var front=full-z.health
	g.damage(z,20,Vector2.DOWN)
	check(full-front-z.health>front*2,"plates do not turn frontal fire")
	B.state(z).plate=1.
	g.damage(z,20,Vector2.UP)
	check(B.state(z).plates==3,"plate stays on")
	z=one(88,Vector2(0,6))
	z.rotation.y=0.
	B.state(z).tank=5
	g.damage(z,12,Vector2.DOWN)
	check(B.state(z).tank<=0 and g.pools.size()>0 and not z.limbs[0].visible,"tank does not burst")
	z=one(84,Vector2(0,6))
	B.state(z).lens=2.
	g.damage(z,12,Vector2.UP,true)
	check(B.state(z).lamp==0.,"lamp survives")
	z=one(82,Vector2(0,6))
	g.damage(z,99999,Vector2.UP,true)
	check(g.op.threat.pending.any(func(a):return a[2]=="soak"),"bloat dies dry")
	z=one(89,Vector2(0,5))
	B.state(z).mines=[[home+Vector2(3,0),0.,-1.],[home+Vector2(-4,0),0.,-1.]]
	g.op.threat.tick(g,.03)
	g.op.threat.set_limits(g)
	await disk()
	z=g.enemies.filter(func(e):return e.breed==9)
	check(z.size()==1 and B.state(z[0]).mines.size()==2,"mines not saved")
	if z:
		g.damage(z[0],99999,Vector2.UP,true)
		check(g.op.threat.pending.filter(func(a):return a[2]=="shell").size()==2,"mines outlive their owner")
	# Where they come from.
	var R=g.op.Routes
	var T=preload("res://tactics.gd")
	var seen={}
	for n in 60:
		for id in 29:
			for room in [1,2,3]:
				var row=R.encounter(n*31+7,room,id,2)
				if row[0]>19:
					check(T.HABITAT[id] in ([4,8] if row[0]==20 else [1,3,6]),"horde %d in place %d"%[row[0],id])
				if row[1]>39:seen[row[1]]=true
				check(R.encounter(n*31+7,room,id,1)[0]<18,"new horde in an old save")
	check(seen.size()==6,"Alphas on routes %s"%[seen.keys()])
	# A windup of an own attack survives the save.
	for id in range(40,44):
		wipe()
		g.op.threat.boss(g,home+Vector2(0,3.6),id)
		var b=g.current_boss
		b.set_meta("ability",0.)
		g.op.threat.tick(g,.03)
		g.op.threat.tick(g,.4)
		var cast=b.get_meta("alpha_state").cast
		check(cast in g.op.threat.alpha.Titan.KINDS,"%d opened with %s"%[id,cast])
		if id==41:
			g.op.threat.set_limits(g)
			await disk()
			b=g.current_boss
			g.op.threat.tick(g,.01)
			check(b.get_meta("alpha_state").cast==cast and is_instance_valid(b.marker),"windup lost")
		for i in 70:g.op.threat.tick(g,.03)
	wipe()
	print("10 infected, 4 Alphas, 2 hordes")
	await done()
