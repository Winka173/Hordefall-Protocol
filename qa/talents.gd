extends "operation.gd"
# Every node must name an effect the game applies and describe it in both
# languages. The second half measures effects one at a time in a live zone.
const T=preload("res://talents.gd")
var b
func deploy(job):
	g.menu()
	g.account.classes=range(16)
	g.job=job
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	clean()
	b=g.op.build

func clean():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func foe(offset,hp=5000):
	g.spawn(1,g.flat(g.player)+offset,0,true)
	var z=g.enemies[-1]
	z.health=hp
	z.vitality=hp
	z.shield=0.
	z.stride=0.
	return z

func give(names):
	b.s.perk={}
	for n in names:b.s.perk[n]=1

func power(z):
	return b.damage(g,z,false)

# Compare a value with and without one effect.
func gain(name,value,low,high,label=""):
	give([])
	var before=value.call()
	give([name])
	var after=value.call()
	check(after-before>=low and after-before<=high,"%s%s %.3f -> %.3f"%[name,label,before,after])

func ally(family,id,offset):
	g.op.team.add(g,family,id,g.flat(g.player)+offset,-1.,"class")
	return g.op.team.units[-1]

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	var code=""
	for file in ["talents","skills","main","squad","operation","companion","threat","salvage"]:
		var body=FileAccess.get_file_as_string("res://"+file+".gd")
		if file=="talents":body=body.substr(body.find("const EXPLOSIVE"))
		code+=body
	var keys={}
	for job in 16:
		check(T.TREE[job].size()==12,"row %d"%job)
		for i in 12:
			var parts=T.TREE[job][i].split("|")
			check(parts.size()==3 and parts[1].length()>5 and parts[2].length()>5,"text %d/%d"%[job,i])
			keys[parts[0]]=true
	for key in keys:check(code.contains('("%s")'%key) or code.contains('=="%s"'%key),"unused effect "+key)
	print("distinct effects ",keys.size())

	deploy(0)
	var z=foe(Vector2(0,3))
	gain("magazine",func():return float(g.capacity(1)),11.,12.)
	gain("affinity",func():
		g.bag.s.fit.core=[0,1]
		g.bag.s.fit.form=[8,1]
		return power(z),.05,.07)
	g.bag.s.fit.core=null
	g.bag.s.fit.form=null
	gain("fusion",func():
		g.op.s.mutations=9
		return power(z),.29,.31)
	gain("apex",func():
		b.s.gear=[4,4,1,1,1]
		return power(z),.19,.21)
	gain("adapt",func():return power(z),.14,.16)
	b.s.gear=[1,1,1,1,1]
	gain("counter",func():
		b.s.counter=2.
		return power(z),.29,.31)
	gain("convert",func():
		g.armor=3
		return power(z),.2,.22)
	g.armor=0
	gain("steady",func():
		g.walking=Vector2.ZERO
		return power(z),.24,.26)
	gain("steady",func():
		g.walking=Vector2.DOWN
		return power(z),0.,.001," moving")
	z.set_meta("marked",g.run_time_total+3.)
	gain("mark",func():return power(z),.17,.19)
	b.s.evade=2.
	gain("evasive",func():return power(z),.29,.31)
	gain("ambush",func():return power(z),.49,.51)
	b.s.evade=0.
	gain("evasive",func():return power(z),0.,.001," without a dash")
	gain("perfect",func():return power(z),.39,.41)
	g.player.health=30.
	gain("fury",func():return power(z),.29,.31)
	gain("final",func():return power(z),.34,.36)
	g.player.health=100.
	g.op.s.risk=4
	gain("corrupt",func():return power(z),.19,.21)
	gain("hedge",func():return T.resist(b,g),.11,.13)
	b.s.tissue=1.
	gain("tissue",func():return T.resist(b,g),.19,.21)
	g.aim=Vector2.DOWN
	g.walking=Vector2.DOWN
	gain("advance",func():return T.resist(b,g),.11,.13)
	g.walking=Vector2.ZERO
	b.s.sustain=1.5
	gain("relentless",func():return b.fire_rate(),.21,.23)
	b.s.focus=5
	gain("focus",func():return 0.,0.,0.)
	check(b.crit_bonus()>=.19,"focus "+str(b.crit_bonus()))
	b.s.focus=0

	# Health, healing and being hit.
	give(["frame","recovery","overheal"])
	check(g.max_health()==150.,"frame")
	g.player.health=100.
	g.heal(10.)
	check(is_equal_approx(g.player.health,113.),"recovery "+str(g.player.health))
	g.armor=0
	for i in 8:g.heal(20.)
	check(g.player.health==150. and g.armor>=1 and g.armor<=3,"overheal armor "+str(g.armor))
	give(["stimulant"])
	g.player.health=60.
	b.s.adrenal=0.
	g.heal(10.)
	check(b.s.adrenal>2.9,"stimulant")
	g.armor=1
	z.health=5000
	give(["discharge","retaliate","counter","tissue"])
	b.s.counter=0.
	b.s.riposte=0.
	g.hurt=0.
	g.dash_time=0.
	g.injure(10,"TEST")
	check(g.armor==0 and b.s.counter>3.9 and b.s.tissue>2.9,"being hit")
	check(z.health<=5000-28-30,"shockwave and lightning "+str(z.health))
	give(["aid"])
	b.s.relief=-1
	g.player.health=50.
	for i in 2:
		g.hurt=0.
		g.injure(20,"TEST")
	check(g.player.health>45. and b.s.relief==g.room,"emergency "+str(g.player.health))
	var hp=g.player.health
	g.hurt=0.
	g.injure(5,"TEST")
	check(g.player.health<hp,"second emergency heal")

	# Kills.
	give(["momentum","adrenaline","sprint","rupture"])
	b.s.adrenal=0.
	g.player.health=100.
	var beside=foe(Vector2(1,3))
	var sick=foe(Vector2(0,3.2),10)
	sick.poison=3.
	var pace=b.movement()
	g.damage(sick,50,Vector2.DOWN,false,false,"RIFLE")
	check(b.s.extra>5. and b.s.adrenal>2. and b.movement()>pace+.17,"kill effects")
	check(beside.health<=4970 and beside.poison>0.,"infection burst "+str(beside.health))
	give(["chainblast"])
	for i in 6:foe(Vector2(i*1.5-4,5),20)
	g.damage(g.enemies[-1],50,Vector2.DOWN,false,false,"BLAST")
	check(not b.s.nested and g.enemies.filter(func(e):return e.health<=0).size()<=3,"chain blast is bounded")
	give(["catalyst"])
	b.s.cool=5.
	g.damage(foe(Vector2(0,2),5),50,Vector2.ZERO,false,false,"STATUS")
	check(is_equal_approx(b.s.cool,4.4),"catalyst "+str(b.s.cool))
	give(["bounty"])
	var cash=g.scrap
	var chief=foe(Vector2(0,2),5)
	chief.set_meta("elite",0)
	T.killed(b,g,chief)
	check(g.scrap==cash+6,"bounty")
	clean()

	# Explosions and arcs.
	z=foe(Vector2(0,6))
	var near=foe(Vector2(-1.5,3))
	var at=g.flat(z)
	var reading=func():
		z.health=5000
		g.detonate(at,2.4,100,false,"SKILL")
		return 5000.-z.health
	gain("blasting",reading,14.,16.)
	gain("breach",reading,24.,26.)
	give(["embers","shockwave","fragments","delay"])
	near.health=5000
	z.burning=0.
	var queued=g.incidents.size()
	reading.call()
	check(z.burning>2. and near.health<5000 and g.incidents.size()==queued+1,"blast effects %.1f %d %d>%d"%[z.burning,near.health,queued,g.incidents.size()])
	gain("payload",func():
		g.lob(Vector2.ZERO,at,100,1.,"BLAST")
		return float(g.incidents[-1][5]),24.,26.)
	var arcs=func():
		z.health=5000
		g.chain(at+Vector2(0,1),40,1)
		return 5000.-z.health
	gain("voltage",arcs,11.,13.)
	clean()
	for i in 6:foe(Vector2(i*1.1-3,5))
	gain("reach",func():
		for e in g.enemies:e.health=5000
		g.chain(g.flat(g.player)+Vector2(0,4),20,2)
		return float(g.enemies.filter(func(e):return e.health<5000).size()),2.,2.)
	z=g.enemies[0]
	z.poison=2.
	z.burning=2.
	b.s.react=0.
	give(["reaction"])
	z.health=5000
	T.hit(b,g,z,false)
	check(z.health<=4966 and z.poison==0.,"reaction")
	give(["hunter"])
	g.player.health=80.
	z.bleed=1.
	b.s.sip=0.
	for i in 3:T.hit(b,g,z,false)
	check(g.player.health==81.,"hunter has a pause")
	give(["breaker"])
	z.shield=100.
	z.health=5000
	g.damage(z,100,Vector2.DOWN,false,false,g.GUNS[g.gun])
	check(z.health<=4900,"armor piercing "+str(z.health))
	clean()

	# Movement.
	deploy(12)
	give(["charge","phase","trail"])
	g.dash_wait=0.
	b.s.spare_dash=true
	g.aim=Vector2.DOWN
	z=foe(Vector2(0,1.))
	g.dash()
	var first=b.s.dashes
	for i in 9:g.tick(1./30.)
	check(z.health<=4942,"phase attack "+str(z.health))
	check(b.s.trail.size()>=2,"burning trail "+str(b.s.trail.size()))
	g.dash()
	check(b.s.dashes==first+1 and not b.s.spare_dash,"second dash")
	for i in 9:g.advance(1./30.)
	g.dash()
	check(b.s.dashes==first+1,"third dash allowed")
	give(["evasion"])
	seed(4)
	var dodged=0
	for i in 400:dodged+=int(b.defense(g,20,"TEST")==0)
	check(dodged>35 and dodged<90,"evasion %d of 400"%dodged)
	clean()

	# Friendly units.
	deploy(2)
	z=foe(Vector2(0,5))
	var d1=g.op.team.units[0]
	var d2=ally(1,0,Vector2(1,0))
	var help=func():return T.ally(b,g,d1,z)
	gain("module",help,.27,.29)
	d1.brain.foe=z
	d2.brain.foe=z
	gain("link",help,.19,.21)
	gain("swarm",help,.06,.08)
	z.set_meta("elite",0)
	gain("siege",help,.29,.31)
	gain("priority",help,.24,.26)
	g.op.team.command=2
	g.op.team.target=z
	gain("orders",help,.29,.31)
	z.remove_meta("elite")
	clean()
	deploy(1)
	give(["network"])
	check(T.resist(b,g)==0.,"network without a turret")
	ally(0,0,Vector2(1,0))
	check(is_equal_approx(T.resist(b,g),.14),"network")
	give(["overclock"])
	b.s.cool=0.
	b.activate(g)
	check(b.s.overclock>6.9,"overclock")
	clean()
	deploy(3)
	give(["medic","gunner"])
	b.activate(g)
	var roles=g.op.team.units.map(func(u):return u.role)
	check("medic" in roles and "heavy" in roles,"specialists "+str(roles))
	give(["barrage"])
	g.incidents.clear()
	g.op.support(g,1)
	check(g.incidents.size()==8,"barrage "+str(g.incidents.size()))
	give(["combined","airpower"])
	g.incidents.clear()
	g.op.support(g,0)
	check(b.s.combined==10. and g.incidents.size()>=4,"combined arms")
	give(["radio"])
	g.op.s.calls=1
	g.op.s.cool=0.
	g.op.request_support(g)
	check(g.op.s.cool==6. or g.op.military.busy(g),"radio "+str(g.op.s.cool))
	deploy(10)
	give(["alpha","biomass","heavy"])
	b.activate(g)
	check(g.op.team.units.any(func(u):return u.role=="alpha"),"bound alpha")
	for u in g.op.team.units:u.hp=0
	g.op.team.tick(g,.01)
	for i in 5:b.on_kill(g,foe(Vector2(0,3)))
	check(g.op.team.units.size()==1 and g.op.team.units[0].role=="heavy","biomass")
	deploy(13)
	give(["storage","reactor","static"])
	b.s.energy=17
	T.pulse(b,g)
	T.pulse(b,g)
	check(b.s.energy==18,"storage")
	z=foe(Vector2(0,2))
	T.pulse(b,g)
	check(z.frozen>.2,"static field")
	deploy(9)
	z=foe(Vector2(0,3))
	for i in 10:b.hit(g,z,false)
	check(b.s.rage>=39.,"rage "+str(b.s.rage))
	give(["rage"])
	b.s.rage=0.
	for i in 10:b.hit(g,z,false)
	check(b.s.rage>=59.,"rage bonus")
	deploy(14)
	give(["stash","detect"])
	g.bag.s.house=[]
	var had=g.scrap
	T.arrive(b,g)
	check(g.scrap>had and g.op.s.scan==40.,"new zone")

	# The tree on screen, in both languages.
	deploy(3)
	b.s.points=3
	for i in [0,1]:b.learn(g,i)
	g.choice("skills")
	for lang in 2:
		g.language=lang
		await snap(["tree-en","tree-vi"][lang])
	g.language=0
	await done()
