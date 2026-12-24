extends "landmarks.gd"
# The hazard of Reactor Zero: a transformer shot to pieces overloads, bursts and
# puts the coolant beside it under current. A foe standing there is hurt.
func run():
	g.sound.settings(false,false)
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(22)
	var bad=[]
	var units=g.arena.area.plan.live
	if units.size()<8:bad.append("only %d transformers"%units.size())
	g.state="play"
	for i in 12:await process_frame
	var pools=g.arena.area.plan.POOLS
	for v in pools:
		var p=Vector2(v[0],v[1])
		if not g.fx_field.wet.any(func(w):return w.distance_to(p)<1.):bad.append("dry pool %s"%p)
	var u=units[0]
	g.player.position=g.world(u[1]+Vector2(11,5))
	g.spawn(0,Vector2(pools[0][0],pools[0][1]))
	var foe=g.enemies.back()
	foe.position=g.world(Vector2(pools[0][0],pools[0][1]))
	var hp=foe.health
	var seen={}
	for j in u[0].hp.size():g.arena.wreckage.hit(g,u[0],j,u[1],9999,Vector2.UP)
	var until=Time.get_ticks_msec()+9000
	while Time.get_ticks_msec()<until and not (seen.has("live") and seen.has("spark")):
		await process_frame
		g.op.elements.tick(.05)
		for f in g.op.elements.fields:seen[f.k]=true
		if not g.op.elements.live.is_empty():seen["live"]=true
	var dead=not is_instance_valid(foe) or foe not in g.enemies
	if not g.op.elements.active:bad.append("elements off")
	if not seen.has("charge"):bad.append("no charge")
	if not seen.has("live"):bad.append("no live water")
	if not dead and foe.health>=hp:bad.append("foe unhurt")
	print("SPARK foe dead ",dead," hp ",hp)
	print("SPARK units ",units.size()," broken ",u[0].hp," ",seen)
	print("REACTOR SPARK ","PASS" if bad.is_empty() else "FAIL "+str(bad))
	quit(int(not bad.is_empty()))
