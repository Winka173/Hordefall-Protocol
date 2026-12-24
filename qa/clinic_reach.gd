extends "dock_reach.gd"
# A planned region over several seeds: every door, cache, call point, ride, hall,
# district and gate can be walked to from the start. Also build times next to a
# street and the Dry Dock, and how much of what was planned found room.
# QA_ID picks any planned region and skips the two others built for comparison.
var id=2
func run():
	g.sound.settings(false,false)
	var single=OS.has_environment("QA_ID")
	if single:id=int(OS.get_environment("QA_ID"))
	# QA_PLAN tries a draft in the place of that region
	if OS.has_environment("QA_PLAN"):preload("res://area.gd").swap[id]=OS.get_environment("QA_PLAN")
	var bad=[]
	for k in Array((OS.get_environment("QA_SEEDS") if OS.has_environment("QA_SEEDS") else "4415,53808,9021").split(",")):
		g.chosen_seed=int(k)
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		var spent=[]
		for map in ([id] if single else [1,8,id]):
			var t=Time.get_ticks_msec()
			visit(map)
			spent.append(Time.get_ticks_msec()-t)
		var area=g.arena.area
		var say=func(ok,what):
			if not ok:bad.append(k+" "+what)
		say.call(area!=null and g.op.s.map==id,"no plan")
		g.nav_reach=9999
		g.origin=Vector2i(99999,0)
		var home=area.start_point()
		g.refresh_flow(home)
		say.call(free_round(home,5.)>.6,"no room at the start %.2f"%free_round(home,5.))
		var least=1.
		var kinds={}
		for spot in g.story.spots:
			kinds[spot.kind]=kinds.get(spot.kind,0)+1
			if g.op.front.lots.blocked(spot.get("address",-1)):continue
			say.call(near(spot.pos,1.95),"spot %s %s"%[spot.kind,spot.pos])
			if spot.kind in ["weapon","cache"]:
				var free=free_round(spot.pos,2.2)
				least=minf(least,free)
				say.call(free>.55,"cramped %s %s %.2f"%[spot.kind,spot.pos,free])
				for i in 3:say.call(near(g.resolve(spot.pos+Vector2((i-1)*1.75,0).rotated(-.7),.4),1.2),"gun place %s"%spot.pos)
		for b in g.story.district.buildings:
			var front=Vector2.DOWN.rotated(-b[3])
			say.call(near(b[0]+front*5.4,1.2),"door %s"%b[0])
			for other in g.story.district.buildings:
				if not is_same(b,other):say.call(b[0].distance_to(other[0])>7.4,"houses overlap %s %s"%[b[0],other[0]])
		for v in area.plan.HALLS+area.plan.DISTRICTS.map(func(d):return d.at):say.call(near(Vector2(v[0],v[1]),3.),"hall or district %s"%[v])
		for lot in g.op.front.lots.list:say.call(near(lot.porch,1.),"porch %s"%lot.porch)
		for o in g.op.front.objects:say.call(near(o.pos,1.95),"object %s %s"%[o.kind,o.pos])
		for p in g.expedition.evac.sites:say.call(near(p,1.),"ride %s"%p)
		for p in area.posts+area.entries:say.call(near(p,3.),"way in %s"%p)
		for e in area.gates:
			for q in area.net.get_point_path(e,area.net.get_closest_point(home)):
				if not area.inside(q):continue
				say.call(near(q,4.5),"gate %s"%q)
				break
		var cut=[]
		for c in g.walkable:
			if not g.flow.has(c):cut.append(c)
		say.call(cut.size()<g.walkable.size()*.03,"cut off ground %d"%cut.size())
		print("MAP ",id," seed ",k," build ms ",spent,", walls ",g.arena.walls.size(),", spots ",kinds,", least room at a cache %.2f"%least,", cut off cells ",cut.size()," of ",g.walkable.size(),", houses ",g.story.district.buildings.size(),", sites ",area.works.size(),", gates ",area.gates.size())
		var lost={}
		for v in area.missed:lost[v[0]]=lost.get(v[0],0)+1
		if OS.has_environment("QA_MISSED"):print("no room: ",area.missed)
		else:print("no room: ",lost)
	print("MAP ",id," REACH ","PASS" if bad.is_empty() else "FAIL "+str(bad.slice(0,14))+" n "+str(bad.size()))
	quit(int(not bad.is_empty()))
