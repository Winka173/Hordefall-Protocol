extends "flesh_shot.gd"
# One scene of a film of play: the real loop with its screen, sound and music,
# steered by a plain hand that walks, aims, rolls and throws. Start with
#   --write-movie x.avi --fixed-fps 60 --script ../qa/reel.gd
#   QA_MAPS, QA_SPOT, QA_HOURS (one each), QA_SECONDS
#   QA_GUN, QA_FIT core,form,grip,under as rows of bag.ITEMS, -1 leaves it empty
#   QA_JOB class, QA_TIER gear 1..4, QA_TYPES kinds of infected, QA_FOES at once
#   QA_BOSS an Alpha that is there from the start, QA_MIX kind of weather
const Bodies=preload("res://threat.gd")
var home=Vector2.ZERO
var from=0

func more(n):
	var ids=option("QA_TYPES","0,0,0,3,7,10,5,6,0,0").split(",")
	while g.enemies.filter(func(z):return z.health>0).size()<n:
		from+=1
		# Just outside the picture, from every side in turn.
		var at=g.flat(g.player)+Vector2.from_angle(from*2.4)*Vector2(15.5,11.5)
		var id=int(ids[randi()%ids.size()])
		var row=Bodies.BODIES[id]
		g.spawn(row[0],g.resolve(at,.45),row[1],true)
		var z=g.enemies[-1]
		z.set_meta("type_id",id)
		z.set_meta("ability",3.)
		z.set_meta("assault",true)
		preload("res://specimens.gd").mount(z,id)
		z.feel.erase("enter")
		g.feel.Rags.dress(g,z)

func outfit():
	var b=g.bag
	var gun=int(option("QA_GUN","1"))
	b.s.guns=[{"id":gun,"tier":3,"shell":-1}]
	var fit=Array(option("QA_FIT","-1,-1,-1,-1").split(",")).map(func(v):return int(v))
	var keys=["core","form","grip","under"]
	for i in 4:b.s.fit[keys[i]]=[fit[i],2] if fit[i]>=0 else null
	g.primary=gun
	g.gun=gun
	var tier=int(option("QA_TIER","2"))
	g.op.build.s.gear=[tier,tier,tier,tier,1]
	b.apply(g)
	g.player.equip(gun,g.parts)

func run():
	g.mobile=false
	g.mouse_mode=false
	g.language=1
	g.set_process_input(false)
	g.job=int(option("QA_JOB","0"))
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	g.op.s.first={}
	place(option("QA_SPOT","start"))
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	seed(int(option("QA_LUCK","5")))
	sky(int(option("QA_MIX","0")),float(option("QA_HOURS","12")))
	outfit()
	home=g.flat(g.player)
	g.preview=false
	g.state="play"
	if option("QA_BOSS","")!="":
		g.op.threat.boss(g,g.resolve(home+Vector2(5.5,-4.),.8),int(option("QA_BOSS","0")))
	var spin=0.
	var bomb=2.5
	for i in 40:
		# Leaves, bodies and the light settle before the first picture that counts.
		g.banner=0.
		g.toast=0.
		await process_frame
	g.set_process(true)
	var last=int(float(option("QA_SECONDS","11"))*60.)
	for i in last:
		more(int(option("QA_FOES","9")))
		g.banner=0.
		g.toast=0.
		g.player.health=maxf(g.player.health,62.)
		var p=g.flat(g.player)
		var boss=g.current_boss if is_instance_valid(g.current_boss) and g.current_boss.health>0 else null
		var foe=g.nearest(p,10.)
		if boss and (foe==null or p.distance_to(g.flat(foe))>3.):foe=boss
		if foe:g.aim=g.aim.slerp(p.direction_to(g.flat(foe)),.16).normalized()
		g.firing=foe!=null and g.aim.dot(p.direction_to(g.flat(foe)))>.93 and i%150>10
		var away=Vector2.ZERO
		for z in g.enemies:
			var gap=p-g.flat(z)
			if z.health>0 and gap.length()<4.4:away+=gap.normalized()*(4.4-gap.length())
		spin+=.011
		var way=away*.55+(home-p)*.13+Vector2.from_angle(spin)*.8
		g.move_id=0
		g.stick=g.stick.lerp(Vector2(way.x,way.y/1.48).limit_length(1.),.14)
		if foe and p.distance_to(g.flat(foe))<1.9 and g.dash_wait<=0.:g.dash()
		bomb-=1./60.
		if bomb<0. and foe and g.mix.stock>0 and p.distance_to(g.flat(foe))>3. and p.distance_to(g.flat(foe))<8.:
			bomb=3.6
			g.mix.throw(g,p.direction_to(g.flat(foe)))
		g.mix.stock=maxi(g.mix.stock,1)
		if i%120==0:print(g.state," ",p.round()," foes ",g.enemies.size()," kills ",g.kills," hp ",roundi(g.player.health))
		await process_frame
	g.set_process(false)
	print("PASS []")
	quit()
