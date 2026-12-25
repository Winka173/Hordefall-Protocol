extends "operation.gd"
# Saving in the middle of a radio call, two calls at once, and the shops.
# Every call costs a full load, so encounter_save_b.gd takes the second half.
#   QA_FROM, QA_COUNT pick calls.
var start=0
func opt(key,fallback):
	return int(OS.get_environment(key)) if OS.has_environment(key) else fallback

func live(seconds,at=null):
	for i in int(seconds*15):
		if g.state!="play":return
		g.player.health=g.max_health()
		g.armor=0
		if at!=null:g.player.position=g.surface(g.resolve(at,.4))
		g.tick(1./15.)

func empty():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func begin():
	g.chosen_seed=4242
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	if g.state!="play":g.choice("resume")

func back():
	resume()
	if g.state=="flight":g.choice("skip")
	if g.state!="play":g.choice("deploy")

func midway(id):
	var e=g.op.director
	e.withdraw(g)
	empty()
	g.op.team.units.map(func(u):u.life=.01)
	e.make(g,[id])
	var j=e.current()
	if j==null:
		check(false,"call %d did not start"%id)
		return
	live(3.,j.pos+Vector2(1.1,0))
	j=e.current()
	if j==null or j.status not in ["active","engaged"]:return
	var before=[j.id,j.status,j.pos,snappedf(j.work,.01),snappedf(j.left,.01),snappedf(j.health,.1)]
	var paid=[g.op.s.events,g.scrap]
	back()
	check(g.state=="play","call %d: state %s after reload"%[id,g.state])
	e=g.op.director
	j=e.current()
	check(j!=null,"call %d lost on reload"%id)
	if j==null:return
	var after=[j.id,j.status,j.pos,snappedf(j.work,.01),snappedf(j.left,.01),snappedf(j.health,.1)]
	check(after==before,"call %d changed %s to %s"%[id,before,after])
	check([g.op.s.events,g.scrap]==paid,"call %d paid on reload"%id)
	live(1.5,j.pos+Vector2(1.1,0))
	j=e.current()
	if j==null or j.status not in ["active","engaged"]:return
	var events=g.op.s.events
	e.resolve_call(g,"success")
	e.resolve_call(g,"success")
	check(g.op.s.events<=events+1,"call %d paid twice"%id)
	resumed+=1
var resumed=0

func pairs():
	var tried=0
	for a in [0,7,14,22,33,41,52,63,71]:
		for b in [5,18,29,46,58,77]:
			var e=g.op.director
			e.withdraw(g)
			empty()
			e.make(g,[a])
			var next=e.row(g,b,1)
			if e.current()==null or not e.Play.compatible(e.current(),next):continue
			tried+=1
			e.second(g,next)
			check(e.active().size()==2,"%d and %d: %d calls"%[a,b,e.active().size()])
			live(1.)
			if tried%4==0:
				var ids=e.active().map(func(j):return j.id)
				back()
				e=g.op.director
				check(e.active().map(func(j):return j.id)==ids,"%d and %d: pair changed on reload"%[a,b])
			var wins=g.op.s.events
			var open=e.active().size()
			if e.twin:e.twin.resolve_call(g,"success")
			e.resolve_call(g,"success")
			check(g.op.s.events==wins+open,"%d and %d: %d wins for %d calls"%[a,b,g.op.s.events-wins,open])
			live(.3)
			if tried>=14:return tried
	return tried

func shops():
	var D=g.op.director.Deals
	for kind in D.TITLE:
		if g.state!="play":g.op.panel(g,"play")
		# Traders only visit in the older rule set
		g.bag.on=false
		var e=g.op.director
		var p=g.resolve(g.flat(g.player)+Vector2(1.,0),.4)
		var st=D.make(g,kind,p)
		check(st.stock.size()>0,kind+" is empty")
		g.scrap=0
		var poor=g.op.build.s.loot.duplicate()
		for i in st.stock.size():
			if D.price(g,st.stock[i])>0:check(not D.take(g,st,i),kind+" sells for nothing")
		check(g.op.build.s.loot==poor and g.scrap==0,kind+" gave goods away")
		for i in st.stock.size():
			st=D.make(g,kind,p)
			if i>=st.stock.size():break
			g.scrap=300
			g.player.health=60.
			var cost=D.price(g,st.stock[i])
			if not D.allowed(g,st.stock[i]):continue
			var worth=st.stock[i].t
			check(D.take(g,st,i),"%s refuses %s"%[kind,worth])
			if worth not in ["scrap","sell","shady","leave"]:check(g.scrap==300-cost,"%s %s charged %d of %d"%[kind,worth,300-g.scrap,cost])
			if worth!="gear":check(not D.take(g,st,i),"%s sells %s twice"%[kind,worth])
		e.station(g,kind,p,[])
		check(g.state=="deal",kind+" does not open")
		await snap("deal-"+kind)
		g.op.panel(g,"play")
		var stock=e.stations[-1][0].stock.duplicate(true)
		back()
		e=g.op.director
		check(e.stations.any(func(d):return d[0].kind==kind and d[0].stock==stock),kind+" changed on reload")
		e.stations.clear()

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.reduced=true
	begin()
	g.expedition.horde.cooldown=999.
	var first=opt("QA_FROM",start)
	# Two at once come first: a run that has seen forty calls has few left to pair.
	var both=0
	if first==0:
		both=pairs()
		check(both>=8,"only %d pairs fit"%both)
	for id in range(first,mini(80,first+opt("QA_COUNT",40))):
		midway(id)
		if id%4==0:await process_frame
	if first==0:await shops()
	print("Calls resumed midway ",resumed,", pairs ",both)
	await done()
