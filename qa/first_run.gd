extends "balance.gd"
# The first minutes of a new profile teach by situations. One player deals with
# each scene, one runs past all of them, one has played before.
const Rhythm=preload("res://rhythm.gd")
const First=preload("res://first_run.gd")

func fresh(wins,id):
	g.menu()
	g.expedition_saved={}
	g.account.wins=wins
	g.account.history=[]
	g.chosen_seed=id
	g.job=0
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")

var beat_=0
func walk(dest,dt,least=.6):
	var p=g.flat(g.player)
	g.stick=Vector2.ZERO
	if dest==null or p.distance_to(dest)<least:return
	beat_+=1
	if beat_%10==1:g.refresh_flow(p)
	var way=path(dest)
	if way==null:way=dest
	var d=way-p
	g.move_id=0
	g.stick=Vector2(d.x,d.y/1.48).normalized()

# Plays along: goes to the scene, shoots with the real gun, steps off the lane.
func learner(id):
	fresh(0,id)
	var f=g.expedition.first
	check(First.live(g) and g.enemies.is_empty(),"the field is not empty at first")
	var seen={}
	var saved=false
	var hurt=0.
	var t=0.
	var shots=[]
	while t<120. and g.state=="play" and First.live(g):
		var dt=1./30.
		t+=dt
		var b=First.book(g)
		var p=g.flat(g.player)
		if b.on and not seen.has(b.step):
			var crew=f.crew(g,b.step)
			seen[b.step]=[roundi(t),crew.size(),roundi(b.at.distance_to(p))]
			if b.step==2:check(g.arena.barrels.any(func(v):return v[0].distance_to(b.at)<.2),"no drum")
			if b.step==3 and not g.bag.has("core"):check(g.bag.s.ground.any(func(r):return r.kind=="item" and r.id==First.COIL) and g.fx_field.wet.any(func(q):return q.distance_to(b.at)<.2),"no coil or no water")
			if b.step!=0 and crew:check(not g.expedition.horde.seen(g,b.at),"scene %d appears in the picture"%b.step)
			pass
		if b.on and b.step==2 and not saved and b.t>1.:
			saved=true
			var n=f.crew(g,2).size()
			var drums=g.arena.barrels.size()
			resume()
			await process_frame
			f=g.expedition.first
			check(First.book(g).step==2 and f.crew(g,2).size()==n,"scene lost in the checkpoint")
			check(g.arena.barrels.size()==drums,"drum lost in the checkpoint %d %d"%[drums,g.arena.barrels.size()])
			check(First.hold(g),"newcomers after the checkpoint")
			continue
		var target=g.nearest(p,8.)
		# The wet crowd waits for the coil. Whoever comes out of a house is shot at once.
		# Sleepers are nobody's automatic target. A person shoots the drum among them.
		if target==null and b.on and b.step==2 and f.crew(g,2) and p.distance_to(b.at)<9.:target=f.crew(g,2)[0]
		var item=null
		for r in g.bag.s.ground:
			if r.kind!="item" or p.distance_to(r.pos)>30.:continue
			item=r.pos
			# Whoever sees the coil of the scene goes for it first.
			if r.id==First.COIL:break
		g.firing=target!=null and (b.step!=3 or item==null or target.get_meta("objective",0)!=First.TAG-3) and (b.step in shots or not OS.has_environment("QA_SHOTS"))
		if target:
			g.aim=p.direction_to(g.flat(target))
			for v in g.arena.barrels:
				if b.on and b.step==2 and v[0].distance_to(b.at)<.3 and p.distance_to(v[0])>5.4:g.aim=p.direction_to(v[0])
		var dest=item if item!=null else (b.at if b.on else null)
		walk(dest,dt,.4 if item!=null else 6.2)
		var step=dodge(p)
		if target and p.distance_to(g.flat(target))<2.6:step=p+g.flat(target).direction_to(p)*3.
		if step!=null:walk(step,dt,.1)
		var hp=g.player.health
		g.tick(dt)
		hurt+=maxf(0.,hp-g.player.health)
		if OS.has_environment("QA_SHOTS") and b.on and b.t>[1.,1.4,2.6,2.4][b.step] and b.step not in shots:
			shots.append(b.step)
			await snap("first-%d"%b.step)
		if OS.has_environment("QA_TALK") and int(t*30.)%45==0:printerr(roundi(t)," at ",g.flat(g.player).round()," step ",b.step," on ",b.on," t ",snappedf(b.t,.1)," left ",f.crew(g,b.step).map(func(z):return [roundi(g.flat(z).distance_to(p)),z.health,z.has_meta("sleep"),z.primed])," item ",item," gun ",g.mix.title(g)," wall ",Time.get_ticks_msec()/1000)
		if int(t*30.)%150==0:await process_frame
	g.move_id=-1
	g.firing=false
	print("learner ",id," scenes [second, bodies, metres] ",seen," over at ",roundi(t)," s, hurt ",roundi(hurt)," gun ",g.mix.title(g)," kills ",g.kills)
	check(seen.size()==4,"scenes missing "+str(seen.keys()))
	check(g.bag.has("core"),"no element after the scenes %s at %s, on the ground %s"%[First.book(g),g.flat(g.player).round(),g.bag.s.ground.map(func(r):return [r.kind,r.id,r.pos.round()])])
	check(t<100.,"scenes take too long")
	check(g.state=="play","died")

# Never blocks: whoever only runs meets the ordinary region soon enough.
func runner():
	fresh(0,5247)
	var t=0.
	var most=0
	var goal=g.expedition.evac.sites[1]
	var here=Vector2.INF
	while t<122. and g.state=="play":
		t+=1./30.
		walk(goal,1./30.,3.)
		# Stuck in the woods: on to the next place.
		if int(t*30.)%90==0:
			if g.flat(g.player).distance_to(here)<3.:goal=g.expedition.evac.sites[(g.expedition.evac.sites.find(goal)+1)%4]
			here=g.flat(g.player)
		g.player.health=g.max_health()
		g.tick(1./30.)
		most=maxi(most,g.enemies.size())
		if OS.has_environment("QA_TALK") and int(t*30.)%150==0:printerr("runner ",roundi(t)," at ",g.flat(g.player).round()," wall ",Time.get_ticks_msec()/1000," foes ",g.enemies.size())
		if int(t*30.)%150==0:await process_frame
	g.move_id=-1
	check(not First.live(g),"scenes hold a runner")
	check(g.expedition.available(),"relay stays shut")
	check(most>3,"nobody came")
	check(g.bag.has("core") or g.bag.s.plan.any(func(r):return g.bag.ITEMS[r[2]][0]=="core") or g.bag.s.ground.any(func(r):return r.kind=="item" and g.bag.ITEMS[r.id][0]=="core") or g.enemies.any(func(z):return z.has_meta("carry") and g.bag.ITEMS[z.get_meta("carry")][0]=="core"),"runner never gets an element")
	print("runner over, most foes ",most," step ",First.book(g).step)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	Rhythm.always=true
	for id in option("QA_SEEDS","5247,911,4242").split(",",false):await learner(int(id))
	if not OS.has_environment("QA_SHOTS"):
		await runner()
		fresh(1,5247)
		check(First.book(g).is_empty() and not g.enemies.is_empty(),"scenes for somebody who has won")
		fresh(0,5247)
		g.expedition.prepare(g,false)
		check(g.expedition.beat.s.kind=="hold","first region of all is plain")
	await done()
