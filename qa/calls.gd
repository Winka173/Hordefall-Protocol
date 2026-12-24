extends "operation.gd"
# Overlapping calls, follow-ups, trades and saving in the middle of a call.
func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=2424
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var o=g.op
	var e=o.director
	# Every call survives a checkpoint in the middle.
	for id in 80:
		kill()
		e=g.op.director
		e.withdraw(g)
		e.make(g,[id])
		var j=e.current()
		for i in 12:e.tick(g,.1)
		if not e.current():continue
		j.work=minf(j.work,j.need*.3)
		var before=[j.goal,j.work,j.need,j.pos,j.folk.size(),j.spots.size()]
		var data=e.pack()
		var other=g.op.Events.new()
		e.clear_call()
		other.restore(g,bytes_to_var(var_to_bytes(data)))
		var k=other.current()
		check(k and [k.goal,k.work,k.need,k.pos,k.folk.size(),k.spots.size()]==before,"restore %d"%id)
		for i in 5:other.tick(g,.1)
		g.op.director=other
		if id%5==0:await process_frame
	e=g.op.director
	e.withdraw(g)
	# Two calls at once, kept over a real checkpoint.
	e.make(g,[0,46])
	e.jobs[1].pos=e.jobs[0].pos+Vector2(9,0)
	e.second(g,e.jobs.pop_back())
	for i in 5:e.tick(g,.1)
	check(e.active().size()==2,"overlap")
	resume()
	e=g.op.director
	check(e.active().size()==2 and e.active()[1].id==46,"overlap restored")
	e.withdraw(g)
	check(e.twin==null,"overlap withdrawn")
	# Follow-up. Runs with a bag have one event per region and no chain.
	g.bag.on=false
	e.make(g,[1])
	g.op.s.heard=[]
	e.resolve_call(g,"success")
	check(e.jobs.size()==2 and e.jobs[1].id==15 and e.jobs[1].depth==1,"follow-up")
	e.withdraw(g)
	# Every trade: open it, take the first open offer, close it.
	for kind in e.Deals.TITLE:
		g.scrap=200
		g.player.health=60.
		var at=g.flat(g.player)
		e.station(g,kind,at,e.Play.dress(g,kind,at))
		check(g.state=="deal" and e.counter.stock.size()>=2,"open "+kind)
		if kind in ["trader","merchant","cursed","workshop"]:await snap("deal-"+kind)
		var i=range(e.counter.stock.size()).filter(func(n):return e.Deals.allowed(g,e.counter.stock[n]))
		check(i.size()>0,"offers "+kind)
		var spent=g.scrap
		if i:g.choice("deal_%d"%i[0])
		if kind in ["trader","merchant","workshop"]:
			check(g.state=="deal" and g.scrap!=spent,"paid "+kind)
			g.choice("return")
		check(g.state=="play","closed "+kind)
		resume()
		e=g.op.director
		check(e.stations.size()>0,"desk saved "+kind)
		e.desks(g,200.)
		check(e.stations.is_empty(),"desk gone "+kind)
	kill()
	if DisplayServer.get_name()!="headless":await pictures(e)
	await done()

func pictures(e):
	for id in [8,21,30,45,59,60,62,69]:
		kill()
		e.withdraw(g)
		g.player.health=100.
		e.make(g,[id])
		var j=e.current()
		g.player.position=g.surface(g.resolve(j.pos+Vector2(2.6,2.2),.4))
		for i in 80:
			g.player.health=100.
			g.tick(.05)
			if i%8==0:await process_frame
		await snap("call-%d"%id)
