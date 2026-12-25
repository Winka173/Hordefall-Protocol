extends "operation.gd"
# Every catalogue entry must behave as its codex line says.
const I=preload("res://instincts.gd")
var p
func one(id,offset,origin=""):
	g.op.threat.budget=72
	g.op.threat.cap=26
	check(g.op.threat.spawn(g,p+offset,0,false,id,-1,origin),"spawn %d"%id)
	var z=g.enemies[-1]
	z.set_meta("ability",99.)
	z.remove_meta("sleep")
	return z

func clean():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	for a in g.op.threat.pending:a[5].queue_free()
	g.op.threat.pending.clear()

func use(z):g.op.threat.pulse(g,z,z.get_meta("type_id"),-1)

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.account.classes=range(16)
	g.job=2
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	p=g.flat(g.player)
	clean()
	g.expedition.explored=0.
	# Pace.
	var z=one(I.SPRINTER,Vector2(0,5))
	var fast=0
	for i in 100:
		g.run_time=i*.1
		fast+=int(I.pace(g,z,I.SPRINTER,5.)>1.5)
	check(fast>20 and fast<50,"sprint bursts %d%%"%fast)
	z=one(I.BERSERK,Vector2(1,5))
	check(I.pace(g,z,I.BERSERK,5.)==1.,"calm berserker")
	z.health=z.vitality*.4
	check(I.pace(g,z,I.BERSERK,5.)>1.4,"wounded berserker")
	z=one(I.HIVE,Vector2(0,5))
	check(I.pace(g,z,I.HIVE,9.)==1. and I.pace(g,z,I.HIVE,5.)==0. and I.pace(g,z,I.HIVE,9.)==0.,"hive takes root")
	g.run_time+=4.
	check(I.pace(g,z,I.HIVE,9.)==1.,"hive pulls its roots out again")
	clean()
	# Offspring are limited and never pay.
	for row in [[I.HOST,2],[I.BROOD,3],[I.SHEPHERD,2],[I.HIVE,3]]:
		z=one(row[0],Vector2(0,5))
		for i in 6:use(z)
		check(g.enemies.size()==1+row[1],"litter %d: %d"%[row[0],g.enemies.size()-1])
		check(g.enemies.slice(1).all(func(o):return not g.op.Threat.eligible(o)),"litter pays")
		clean()
	z=one(I.SPLITTER,Vector2(0,5))
	g.run_time=300.
	g.damage(z,9999,Vector2.ZERO,true)
	check(g.enemies.filter(func(o):return o.health>0).size()==2,"split "+str(g.enemies.size()))
	clean()
	# Support and disruption.
	var drone=g.op.team.units[0]
	drone.node.position=g.surface(p+Vector2(1,2))
	z=one(I.DISRUPTOR,Vector2(0,6))
	use(z)
	var a=g.op.threat.pending
	check(a.size()==1 and a[0][2]=="jam" and a[0][1].distance_to(g.flat(drone.node))<.1,"jams the drone")
	drone.wait=0.
	g.op.threat.resolve_alert(g,a.pop_back())
	check(drone.wait>1.,"drone jammed")
	clean()
	for row in [[I.WEBBER,"spores"],[I.SPORE,"spores"],[I.PLAGUE,"acid"]]:
		z=one(row[0],Vector2(0,5))
		use(z)
		check(a.size()==1 and a[0][2]==row[1],"effect %d"%row[0])
		clean()
	for id in I.CYCLE:
		z=one(id,Vector2(0,5))
		var seen=[]
		for i in 3:
			use(z)
			seen.append(a[-1][2])
		check(seen==I.CYCLE[id],"cycle "+str(seen))
		clean()
	z=one(I.HOWLER,Vector2(0,5))
	var friend=one(0,Vector2(1,5))
	use(z)
	check(friend.get_meta("haste",0.)>3.,"howl")
	clean()
	z=one(I.GUARDIAN,Vector2(0,5))
	friend=one(60,Vector2(1,5))
	friend.shield=0.
	use(z)
	check(friend.shield==30.,"guardian")
	clean()
	z=one(I.DEVOURER,Vector2(0,5))
	z.health=z.vitality*.5
	var before=z.health
	friend=one(0,Vector2(.8,5))
	var unpaid=g.op.s.unpaid
	use(z)
	check(friend.health<=0 and z.health>before and g.op.s.unpaid==unpaid+1,"devour")
	clean()
	z=one(I.SHIFTER,Vector2(0,5))
	var pace=I.pace(g,z,I.SHIFTER,5.)
	use(z)
	check(I.pace(g,z,I.SHIFTER,5.)<pace and z.shield>=34.,"shift")
	clean()
	# Bites.
	z=one(I.BLOOD,Vector2(0,1))
	g.op.s.wound=0.
	I.bite(g,z,10.)
	check(g.op.s.wound>2.8,"bleeding bite")
	z=one(I.LEECH,Vector2(1,1))
	z.health=20.
	I.bite(g,z,10.)
	check(z.health==34.,"leech")
	clean()
	# A climber crosses a low obstacle that the others must walk around.
	var found=false
	for wall in g.arena.walls:
		if found or minf(wall[2].x,wall[2].y)>.8 or maxf(wall[2].x,wall[2].y)<.9:continue
		var across=(Vector2.RIGHT if wall[2].x<wall[2].y else Vector2.DOWN).rotated(-wall[1])
		var gap=minf(wall[2].x,wall[2].y)+.75
		var from=wall[0]-across*gap
		var to=wall[0]+across*gap
		if g.resolve(from,.4).distance_to(from)>.02 or g.resolve(to,.4).distance_to(to)>.02:continue
		if not g.flow.has(g.nav_cell(to)):continue
		z=one(I.CLIMBER,Vector2(0,5))
		z.position=g.surface(from)
		var top=0.
		for i in 60:
			var at=g.flat(z)
			var busy=I.climb(g,z,I.CLIMBER,at,across,6.,1./30.)
			top=maxf(top,z.position.y)
			if i>2 and not busy:break
		found=g.flat(z).distance_to(from)>gap and (g.flat(z)-wall[0]).dot(across)>0. and top>1.
		clean()
	check(found,"no obstacle was climbed")
	z=one(I.STALKER,Vector2(0,5))
	g.aim=Vector2.DOWN
	var way=I.steer(g,z,I.STALKER,p+Vector2(0,5),5.,Vector2.UP)
	check(way.dot(Vector2.UP)<.8 and way.dot(Vector2.UP)>.2,"stalker flanks "+str(way))
	g.aim=Vector2.UP
	check(I.steer(g,z,I.STALKER,p+Vector2(0,5),5.,Vector2.UP)==Vector2.UP,"stalker strikes from behind")
	clean()
	# All eighty survive a short live fight together with their neighbours.
	for id in 90:
		one(id,Vector2(3.+id%3,2.+id%4))
		g.enemies[-1].set_meta("ability",.1)
		if id%8==7:
			for i in 20:
				g.player.health=120.
				if g.state=="play":g.tick(1./30.)
			clean()
	await done()
