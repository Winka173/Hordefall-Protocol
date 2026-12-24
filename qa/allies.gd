extends "persistence.gd"
# Allies as targets: who is chosen, what hurts them, what they walk away from,
# what armor, shields, swarms and items do, and what a distant body still does.
const I=preload("res://instincts.gd")
const Inherit=preload("res://inherit.gd")
var p
var t

func wipe():
	for z in g.enemies.duplicate():z.queue_free()
	g.enemies.clear()
	g.current_boss=null
	for a in g.op.threat.pending:a[5].queue_free()
	g.op.threat.pending.clear()
	g.op.threat.barrage.clear()
	g.op.threat.alpha.shared=0.
	for pool in g.pools:
		pool[2].queue_free()
		pool[3].queue_free()
	g.pools.clear()
	g.fx_field.fires.clear()
	t.sense.clear()

func squad(rows):
	for u in t.units:
		u.node.queue_free()
		u.ring.queue_free()
	t.units.clear()
	for r in rows:check(t.add(g,r[0],r[1],p+r[2],-1.,"class"),"add ally")
	for u in t.units:u.node.position=g.surface(p+rows[t.units.find(u)][2])

func one(id,offset,elite=-1):
	g.op.threat.budget=72
	g.op.threat.cap=26
	check(g.op.threat.spawn(g,p+offset,0,false,id),"spawn %d"%id)
	var z=g.enemies.back()
	z.position=g.surface(p+offset)
	z.set_meta("ability",99.)
	z.remove_meta("sleep")
	if elite>=0:g.op.threat.Strains.mark(z,[elite])
	return z

func at(z):return g.flat(z)
func choice(z):
	t.sense.rows.clear()
	return t.sense.pick(g,z,at(z),at(z).distance_to(p),.03)

func open(walls=[]):
	g.arena.walls=walls
	g.walkable.clear()
	g.origin=Vector2i(99,99)
	g.refresh_flow(p)

func boss(id,offset):
	g.op.threat.boss(g,p+offset,id)
	var z=g.current_boss
	z.position=g.surface(p+offset)
	return z

func targeting():
	# Beside a turret the turret is bitten. Nearer the player it walks past.
	squad([[0,0,Vector2(4,0)]])
	var z=one(0,Vector2(6,0))
	check(choice(z)==t.units[0],"near ally ignored")
	z.position=g.surface(p+Vector2(-5,0))
	check(choice(z)==null,"ordinary infected chased a far ally")
	z=one(23,Vector2(0,5))
	check(choice(z)==t.units[0],"crusher did not go for the turret")
	# Wall in between: no target.
	open([[p+Vector2(5,0),0.,Vector2(.2,2.)]])
	z=one(0,Vector2(6,0))
	check(choice(z)==null,"targets through a wall")
	open()
	# Damage draws attention, and the choice is held afterwards.
	wipe()
	squad([[2,0,Vector2(3.6,2)],[2,0,Vector2(3.6,-2)]])
	z=one(0,Vector2(6,0))
	t.sense.provoke(z,t.units[1],60.)
	check(choice(z)==t.units[1],"ignored who hurt it")
	t.sense.hate.clear()
	check(t.sense.pick(g,z,at(z),6.,.03)==t.units[1],"switched at once")
	# Shield bearers stand in front, hunters go for the medic.
	wipe()
	squad([[2,7,Vector2(3,1.2)],[2,4,Vector2(3,-1.2)]])
	z=one(0,Vector2(6,0))
	check(choice(z)==t.units[0],"shield bearer drew nobody")
	t.units[0].node.position=g.surface(p+Vector2(-6,0))
	z=one(13,Vector2(6,.3))
	check(choice(z)==t.units[1],"stalker missed the medic")
	# Three hunters are enough for one ally.
	wipe()
	squad([[2,0,Vector2(3.3,0)]])
	for i in 7:one(0,Vector2(5.4,-1.5+i*.5))
	for foe in g.enemies:t.sense.pick(g,foe,at(foe),at(foe).distance_to(p),.03)
	var pack=t.sense.rows.values().filter(func(r):return r[0]!=null).size()
	check(pack>=2 and pack<=5,"crowd on one ally %d"%pack)
	# Drones: teeth cannot, claws of a leaper and shots can.
	wipe()
	squad([[1,0,Vector2(3,0)]])
	var drone=t.units[0]
	z=one(0,Vector2(3.4,0))
	z.cooldown=0.
	check(choice(z)==null and not t.intercept(g,z,at(z),3.4) and drone.hp==drone.maxhp,"walker bit a drone")
	z=one(12,Vector2(3.4,.2))
	z.cooldown=0.
	g.op.dt=.03
	check(t.intercept(g,z,at(z),3.4) and drone.hp<drone.maxhp,"leaper missed a drone")
	z=one(34,Vector2(5,0))
	check(choice(z)==drone,"electrician ignored the drone")
	g.op.threat.pulse(g,z,34,-1)
	check(g.op.threat.pending.back()[1].distance_to(at(drone.node))<.1,"ability not aimed at the drone")
	wipe()

func harm():
	squad([[0,0,Vector2(4,0)],[1,0,Vector2(4,.4)],[2,0,Vector2(4,-.4)],[3,0,Vector2(4.4,0)]])
	var hp=func():return t.units.map(func(u):return u.hp)
	var full=hp.call()
	g.run_time+=5.
	check(t.strike(g,p+Vector2(4,0),2.,20,"slam","boss.0")==3,"ground slam count")
	var now=hp.call()
	check(now[0]<full[0] and now[1]==full[1] and now[2]<full[2] and now[3]<full[3],"slam "+str(now))
	t.strike(g,p+Vector2(4,0),2.,20,"slam","boss.0")
	check(hp.call()==now,"no pause between blows")
	g.run_time+=1.
	t.strike(g,p+Vector2(4,0),2.,12,"shock","enemy.34")
	check(t.units[1].hp<full[1] and t.units[1].wait>1.,"shock on a drone")
	# Fire, acid, a barrel, and the real blow of an Alpha.
	for u in t.units:
		u.hp=u.maxhp
		u.node.position=g.surface(p+Vector2(4,0))
	g.run_time+=5.
	g.fx_field.fire(g,p+Vector2(4,0),3.,"enemy.42",0.)
	g.fx_field.track(g,.05)
	check(t.units[2].hp<t.units[2].maxhp,"fire does nothing")
	g.fx_field.fires.clear()
	var before=t.units[2].hp
	g.run_time+=5.
	g.op.threat.alpha.spill(g,p+Vector2(4,0),p+Vector2(4,0),0.,"boss.10",0)
	g.update_effects(.05)
	check(t.units[2].hp<before,"acid does nothing")
	g.run_time+=5.
	before=t.units[2].hp
	g.detonate(p+Vector2(4,0),4.,1,true,"BLAST","enemy.1")
	check(t.units[2].hp<before,"blast does nothing")
	var z=boss(0,Vector2(6,0))
	var a=z.get_meta("alpha_state")
	a.cast="slam"
	a.from=at(z)
	a.to=at(z)
	for u in t.units:u.node.position=g.surface(at(z)+Vector2(1.,0))
	g.run_time+=5.
	before=hp.call()
	g.op.threat.alpha.strike(g,z,a)
	now=hp.call()
	check(now[2]<before[2] and now[0]<before[0] and now[1]==before[1],"Alpha slam "+str(before)+str(now))
	a.cast=""
	wipe()
	# The player's own charge: painful, never fatal.
	var u=t.units[2]
	u.hp=9
	g.run_time+=5.
	t.strike(g,at(u.node),3.,500,"BLAST","")
	check(u.hp==9,"own blast killed a wounded ally")
	u.hp=u.maxhp
	g.run_time+=5.
	t.strike(g,at(u.node),3.,500,"BLAST","")
	check(u.hp>=u.maxhp/4,"own blast took too much")
	u.hp=u.maxhp
	g.run_time+=5.
	t.strike(g,at(u.node),3.,500,"slam","boss.0")
	check(u.hp==1,"healthy ally died in one blow")
	g.run_time+=5.
	t.strike(g,at(u.node),3.,500,"slam","boss.0")
	check(u.hp<=0,"second blow")
	var lost=g.op.review.data.casualties
	t.tick(g,.03)
	check(g.op.review.data.casualties>lost,"loss not counted")

func plates():
	squad([[2,7,Vector2(3,0)],[2,0,Vector2(4,0)],[0,8,Vector2(3,1)],[1,8,Vector2(4,1)]])
	var guard=t.units[0]
	var rifle=t.units[1]
	check(guard.shield==30. and guard.armor>rifle.armor,"shield trooper")
	g.run_time+=5.
	t.hurt(g,guard,20,"slam","boss.0")
	check(guard.hp==guard.maxhp and guard.shield<15.,"shield did not soak")
	guard.support=0.
	t.units[3].support=0.
	for u in t.units:u.brain.rethink=9.
	t.tick(g,.03)
	check(rifle.shield>0.,"nobody covered the rifleman")
	guard.quiet=0.
	for i in 40:t.tick(g,.1)
	check(guard.shield>20.,"shield stays down")
	# The doctor's field shelters allies, and doubled drones survive a save.
	t.units[3]["armoured"]=true
	t.units[3].maxhp*=2
	t.units[3].hp=t.units[3].maxhp
	t.units[1].armor=0.
	t.units[1].shield=7.
	var hp=t.units[3].hp
	g.op.threat.set_limits(g)
	await disk()
	t=g.op.team
	check(t.units.size()==4 and t.units[3].hp==hp and t.units[3].maxhp==hp and t.units[3].get("armoured",false),"armada after a save")
	check(t.units[1].shield==7. and t.units[1].armor==0.,"plate after a save")
	var old=t.pack(g)
	for r in old[0]:r.resize(10)
	t.units.clear()
	t.restore(g,old)
	check(t.units.size()==4 and t.units[0].shield==30.,"old save")
	p=g.flat(g.player)

func swarm():
	squad([[1,12,Vector2(2,0)]])
	var u=t.units[0]
	check(u.role=="swarm" and u.node.get_child_count()==4,"swarm bodies")
	for i in 3:one(0,Vector2(4.2,-1.+i))
	var hp=g.enemies.map(func(z):return z.health+z.shield)
	u.wait=0.
	for i in 6:t.tick(g,.05)
	var struck=0
	for i in g.enemies.size():struck+=int(g.enemies[i].health+g.enemies[i].shield<hp[i])
	check(struck>=3,"swarm hit %d"%struck)
	u.hp=u.maxhp/2
	t.tick(g,.03)
	check(u.node.get_children().filter(func(c):return c.visible).size()==2,"bodies lost")
	wipe()

func items():
	var b=g.op.build
	var kept=b.s.loot.duplicate()
	for i in b.s.loot.size():b.s.loot[i]=0
	check(Inherit.power(b,0)==1. and Inherit.plate(b,2)==0.,"nothing to inherit")
	for i in 8:b.s.loot[i]=4
	check(Inherit.power(b,0)>Inherit.power(b,1) and Inherit.power(b,1)>Inherit.power(b,2),"damage shares")
	check(Inherit.crit(b,3)==0. and Inherit.rate(b,3)==0. and Inherit.crit(b,0)>0.,"minions use guns")
	check(Inherit.mend(b,2)>0. and Inherit.mend(b,0)==0.,"machines eat gel")
	check(Inherit.plate(b,2)>1. and Inherit.speed(b,0)==1. and Inherit.speed(b,1)>1.,"kevlar and frame")
	check(Inherit.stacks(b,77,0)==0. and "OWNER" in Inherit.text(77,false),"unknown item leaks")
	b.s.loot=kept

func evasion():
	squad([[2,0,Vector2(3,0)],[3,0,Vector2(4,.6)]])
	t.command=1
	t.anchor=p+Vector2(3.5,0)
	var z=boss(2,Vector2(3.6,-.4))
	z.set_meta("ability",99.)
	var a=z.get_meta("alpha_state")
	a.cast="sweep"
	a.from=at(z)
	a.to=at(z)
	a.duration=1.35
	a.time=1.35
	var away=0
	for i in 40:
		g.op.dt=1./30.
		t.tick(g,1./30.)
		a.time=maxf(0.,a.time-1./30.)
	for u in t.units:away+=int(at(u.node).distance_to(a.to)>2.6)
	check(away==2,"stood in the sweep: %d of 2 left"%away)
	a.cast=""
	t.command=0
	wipe()
	# Every third attack goes to whoever hurts the Alpha most.
	z=boss(0,Vector2(6,0))
	t.sense.provoke(z,t.units[0],60.)
	t.units[0].node.position=g.surface(p+Vector2(4,2))
	check(t.sense.revenge(g,z,2,at(z))==at(t.units[0].node) and t.sense.revenge(g,z,0,at(z))==p,"revenge")
	wipe()

func species():
	squad([])
	var o=g.op.threat
	# An elite uses both its species and its modifier. An Apex enhances its own.
	for row in [[56,"howler"],[54,"brood"]]:
		var z=one(row[0],Vector2(0,5),0)
		var friend=one(0,Vector2(1,5))
		var marks=[]
		for i in 4:
			o.pulse(g,z,row[0],0)
			marks.append(o.pending.size())
		if row[0]==56:check(friend.get_meta("haste",0.)>3.,"elite howler lost its howl")
		else:check(g.enemies.size()>=4,"elite brood mother had no brood")
		check(o.pending.any(func(r):return r[2]=="fire"),"modifier effect lost "+str(marks))
		wipe()
	var turns=[]
	var spit=one(37,Vector2(0,5),0)
	for i in 4:
		o.pulse(g,spit,37,0)
		turns.append(o.pending.back()[2])
	check(turns==["frost","fire","frost","fire"],"turns "+str(turns))
	wipe()
	var plain=one(37,Vector2(0,5))
	o.pulse(g,plain,37,-1)
	var apex=one(37,Vector2(1,5),31)
	o.pulse(g,apex,37,31)
	check(o.pending[1][2]=="frost" and o.pending[1][3]>o.pending[0][3] and o.pending[1][4]>o.pending[0][4],"apex is not stronger")
	wipe()
	# Screech Hunter: a wedge that staggers, and safe ground beside it.
	var z=one(I.SCREECH,Vector2(4,0))
	z.set_meta("ability",0.)
	o.tick(g,.02)
	check(o.barrage.list.size()==1 and o.barrage.list[0].kind==o.barrage.SCREECH,"no screech")
	await shot("screech",.55)
	check(I.pace(g,z,I.SCREECH,4.)==0.,"screams while walking")
	g.hurt=0.
	g.armor=0
	g.reload_time=0.
	g.shot_time=0.
	g.player.health=100.
	o.barrage.tick(g,2.)
	check(g.player.health<100. and g.shot_time>.4 and g.op.s.slow>.5 and g.flat(g.player).distance_to(p)>.5,"screech did not stagger")
	g.player.position=g.surface(p+Vector2(3,3))
	z=one(I.SCREECH,Vector2(4,0))
	o.barrage.launch(g,z,o.barrage.SCREECH,p+Vector2(4,0),p,7)
	g.hurt=0.
	var hp=g.player.health
	o.barrage.tick(g,2.)
	check(g.player.health==hp,"screech hits all around")
	g.player.position=g.surface(p)
	z=one(I.SCREECH,Vector2(4,0))
	o.barrage.launch(g,z,o.barrage.SCREECH,p+Vector2(4,0),p,7)
	g.damage(z,9999,Vector2.UP)
	o.barrage.tick(g,2.)
	check(g.player.health==hp and not o.barrage.list,"screamed after death")
	wipe()
	# Bone Shooter: one bone through an ally and the player.
	squad([[2,0,Vector2(3,0)],[1,0,Vector2(4,0)]])
	t.units[0].hp=t.units[0].maxhp
	z=one(I.SHOOTER,Vector2(6,0))
	check(o.barrage.launch(g,z,o.barrage.BONE,p+Vector2(6,0),p,12),"no bone")
	await shot("bone",.95)
	g.hurt=0.
	g.run_time+=3.
	hp=g.player.health
	g.op.threat.set_limits(g)
	await disk()
	t=g.op.team
	o=g.op.threat
	check(o.barrage.list.size()==1,"bone lost in a save")
	g.hurt=0.
	for i in 45:o.barrage.tick(g,.03)
	check(g.player.health<hp and t.units[0].hp<t.units[0].maxhp and t.units[1].hp<t.units[1].maxhp,"bone stopped early %s"%[[hp,g.player.health,t.units[0].hp,t.units[1].hp]])
	wipe()
	squad([])
	# Gasbag: the cloud grows, hurts, survives a save and burns off.
	z=one(I.GASBAG,Vector2(1.2,0))
	g.damage(z,9999,Vector2.UP)
	check(o.barrage.clouds.size()==1,"no cloud")
	var small=o.barrage.size(o.barrage.clouds[0])
	for i in 20:o.barrage.tick(g,.1)
	check(o.barrage.size(o.barrage.clouds[0])>small*2.,"cloud does not grow")
	await shot("gas",1.2)
	g.op.threat.set_limits(g)
	await disk()
	t=g.op.team
	o=g.op.threat
	check(o.barrage.clouds.size()==1 and o.barrage.size(o.barrage.clouds[0])>small*2.,"cloud after a save")
	g.hurt=0.
	hp=g.player.health
	for i in 8:o.barrage.tick(g,.1)
	check(g.player.health<hp,"harmless gas")
	z=one(20,Vector2(1.6,.4))
	hp=z.health
	g.fx_field.fire(g,p+Vector2(1.2,0),2.)
	for i in 5:o.barrage.tick(g,.1)
	check(not o.barrage.clouds and z.health<hp,"gas does not burn")
	for i in 9:o.barrage.gas(g,p+Vector2(i*1.6-6,4),"")
	check(o.barrage.clouds.size()==3,"too many clouds")
	for i in 80:o.barrage.tick(g,.1)
	check(not o.barrage.clouds,"cloud never ends")
	wipe()

# Lets the attack come close to the blow for a picture, without moving time.
func shot(label,seconds):
	if DisplayServer.get_name()=="headless":return
	var held=g.player.position
	for i in int(seconds/.03):
		g.op.threat.barrage.tick(g,.03)
		g.pyro.update(g,.03)
		g.update_sparks(.03)
	g.player.position=held
	g.camera.position=g.world(p)+Vector3(0,23,27)
	await snap("allies-"+label)

func distant():
	squad([])
	for i in 24:one(i%3,Vector2.ONE).position=g.surface(p+Vector2.from_angle(i*TAU/24.)*(24.+i%5))
	var n=t.sense
	# A lone body beyond the screen covers the same ground in longer steps.
	var z=g.enemies[0]
	var due=0.
	var ticks=0
	for i in 90:
		n.tick(1./30.)
		var dt=n.pace(g,z,at(z),1./30.)
		if dt>0.:
			due+=dt
			ticks+=1
	check(absf(due-3.)<.12 and ticks<=31,"time lost: %.2f s in %d steps"%[due,ticks])
	var near=one(0,Vector2(8,0))
	for i in 10:
		n.tick(1./30.)
		check(n.pace(g,near,at(near),1./30.)==1./30.,"a visible body skipped a step")
	z.stagger=.4
	check(n.pace(g,z,at(z),1./30.)>0.,"a wounded body slept on")
	wipe()

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.account.classes=range(16)
	g.job=0
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	t=g.op.team
	p=g.flat(g.player)
	wipe()
	g.op.weather.sight=1.
	open()
	targeting()
	harm()
	await plates()
	open()
	swarm()
	items()
	evasion()
	await species()
	distant()
	print("Targets, harm, plates, swarm, items, evasion, species, distance")
	await done()
