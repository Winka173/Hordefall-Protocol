extends "persistence.gd"
# The horrors (100-109) and Alphas 44, 45: blows, ways out, counterplay, saves.
const Horrors=preload("res://horrors.gd")
const STEP=1./30.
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
	g.aim=Vector2.UP

func one(id,offset):
	wipe()
	g.op.threat.budget=72
	g.op.threat.cap=26
	check(g.op.threat.spawn(g,home+offset,0,false,id),"spawn %d"%id)
	var z=g.enemies[-1]
	z.set_meta("ability",99.)
	return z

func clock(seconds,stop=Callable()):
	for i in int(seconds*30):
		g.hurt=maxf(0.,g.hurt-STEP)
		g.op.threat.tick(g,STEP)
		if stop.is_valid() and stop.call():return true
	return false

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
	var C=g.op.C
	check(Horrors.VIGOR.size()==10 and Horrors.TIPS.size()==10 and Horrors.TIPS_VI.size()==10 and Horrors.VOICE.size()==10 and Horrors.OPENING.size()==10,"tables")
	check(C.ENEMIES.size()==g.op.threat.BODIES.size(),"catalog and bodies")
	for move in Horrors.KIT:
		check(Horrors.CUE.has(move) and g.sound.samples.has(Horrors.CUE[move][0]),"sound of "+move)
		check(move=="lead" or preload("res://last_hits.gd").MOVES.has(move),"name of "+move)
	for row in Horrors.VOICE:check(g.sound.samples.has(row[0]),"voice "+row[0])
	var near=[1.8,1.8,3.6,3.2,2.4,3.,4.5,1.4,3.6,1.8]
	var side=[Vector2.UP,Vector2.UP,Vector2.RIGHT,Vector2.UP,Vector2.UP,Vector2.RIGHT,Vector2.UP,Vector2.UP,Vector2.RIGHT,Vector2.UP]
	for k in 10:
		var id=100+k
		var z=one(id,Vector2(0,near[k]))
		check(z.breed==20+k and z.find_children("*","MeshInstance3D",true,false).size()>7,"model %d"%id)
		z.animate(.03,1.,0.)
		var seen={}
		clock(6.,func():
			if is_instance_valid(z) and B.state(z).cast:seen[B.state(z).cast]=true
			return false)
		check(seen.has(Horrors.OPENING[k]),"%d used %s"%[id,seen.keys()])
		if k!=3:check(g.player.health<100.,"%d never landed on a standing player"%id)
		# Walking away once the ground is marked must be enough.
		z=one(id,Vector2(0,near[k]))
		if clock(4.,func():return B.state(z).cast!=""):
			var cast=B.state(z).cast
			while B.state(z).cast==cast:
				g.op.threat.tick(g,STEP)
				if B.state(z).time<B.state(z).duration-.35:g.player.position=g.surface(g.resolve(g.flat(g.player)+side[k]*5.1*STEP,.34))
			check(g.player.health>=100.,"%d cannot be walked out of"%id)
	# 100: half dead makes two, one big blow does not.
	var z=one(100,Vector2(0,6))
	g.damage(z,roundi(z.vitality*.6),Vector2.UP)
	g.op.threat.tick(g,STEP)
	check(g.enemies.size()==2 and g.enemies.all(func(e):return B.state(e).get("half",0)==1),"twins stay whole")
	z=one(100,Vector2(0,6))
	g.damage(z,z.vitality*3,Vector2.UP,true,true)
	g.op.threat.tick(g,STEP)
	check(g.enemies.is_empty(),"a killing blow splits them")
	# 101: eats a body beside it, not while it burns.
	z=one(100,Vector2(0,6.6))
	g.damage(z,z.vitality*3,Vector2.UP)
	for i in 60:g.update_fallen(STEP)
	for b in g.fallen:b.visible=false # Only the body beside it is a meal.
	var dead=g.fallen.back()
	g.op.threat.spawn(g,g.flat(dead)+Vector2(.5,0),0,false,101)
	z=g.enemies.back()
	z.burning=2.
	dead.visible=true
	g.op.threat.tick(g,STEP)
	check(B.state(z).mass==0,"eats while burning")
	z.burning=0.
	var before=z.vitality
	g.op.threat.tick(g,STEP)
	check(B.state(z).mass==1 and z.vitality>before and not dead.visible,"does not eat")
	# 102: a statue in front, a runner behind.
	z=one(102,Vector2(0,6))
	g.aim=Vector2.DOWN
	g.op.threat.tick(g,STEP)
	check(B.pace(g,z,102,6.)==0.,"walks while watched")
	g.aim=Vector2.UP
	clock(.4)
	check(B.pace(g,z,102,6.)>0.,"stands while unseen")
	# 103: two larvae per birth, none from a burst belly.
	z=one(103,Vector2(0,6))
	clock(4.5,func():return B.state(z).births>0)
	check(Horrors.litter(g)==2,"%d larvae"%Horrors.litter(g))
	z=one(103,Vector2(0,6))
	clock(3.,func():return B.state(z).cast=="birth")
	g.damage(z,roundi(z.vitality*.2),Vector2.UP)
	g.op.threat.tick(g,STEP)
	check(B.state(z).get("burst",false) and B.state(z).cast=="" and Horrors.litter(g)==0,"belly holds")
	# 104: helpless after its third run.
	z=one(104,Vector2(0,4))
	check(clock(14.,func():return B.state(z).get("tired",false)),"infant never tires")
	# 106: shots scatter it.
	z=one(106,Vector2(0,9))
	g.damage(z,roundi(z.vitality*.2),Vector2.UP)
	check(clock(1.5,func():return B.state(z).cast=="flurry"),"crows stay together")
	# 107: ice brings it down.
	z=one(107,Vector2(0,6))
	z.frozen=1.
	g.op.threat.tick(g,STEP)
	check(B.state(z).high==0. and B.state(z).ground>2.,"hangs on in the ice")
	# 109: the back is soft, the front is not.
	z=one(109,Vector2(0,6))
	B.state(z).yaw=-PI*.5
	z.rotation.y=PI
	var full=z.health
	g.damage(z,40,Vector2.DOWN)
	var front=full-z.health
	g.damage(z,40,Vector2.UP)
	check(full-front-z.health>front*2,"no weak back")
	# Halves, meals and births survive a save.
	z=one(103,Vector2(0,6))
	clock(4.5,func():return B.state(z).births>0)
	g.op.threat.spawn(g,home+Vector2(5,5),0,false,101)
	B.state(g.enemies.back()).mass=4
	g.op.threat.set_limits(g)
	await disk()
	check(Horrors.litter(g)==2,"larvae grow up in the save")
	check(g.enemies.any(func(e):return e.breed==21 and B.state(e).mass==4),"meals lost")
	# The two Alphas open with a blow of their own and keep it through a save.
	for id in [44,45]:
		wipe()
		g.op.threat.boss(g,home+Vector2(0,3.6),id)
		var b=g.current_boss
		check(b.breed==id-14 and b.sockets.size()==2,"body of %d"%id)
		b.set_meta("ability",0.)
		g.op.threat.tick(g,.03)
		g.op.threat.tick(g,.4)
		var cast=b.get_meta("alpha_state").cast
		check(cast in ["triple","heave","bodies"],"%d opened with %s"%[id,cast])
		g.op.threat.set_limits(g)
		await disk()
		b=g.current_boss
		g.op.threat.tick(g,.01)
		check(b.get_meta("alpha_state").cast==cast and is_instance_valid(b.marker),"windup lost")
		for i in 70:g.op.threat.tick(g,.03)
	wipe()
	print("10 horrors, 2 Alphas")
	await done()
