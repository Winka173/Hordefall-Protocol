extends "dock_reach.gd"
# Black Pine over several seeds: every door, cache, call point, ride and gate can
# be walked to from the wreck, the first guns have several doors to lie at, and
# the ground around the start is open. Also build times next to a street.
func run():
	g.sound.settings(false,false)
	var bad=[]
	for k in Array((OS.get_environment("QA_SEEDS") if OS.has_environment("QA_SEEDS") else "4415,53808,9021").split(",")):
		g.chosen_seed=int(k)
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		var spent=[]
		for id in [1,8,12]:
			var t=Time.get_ticks_msec()
			visit(id)
			spent.append(Time.get_ticks_msec()-t)
		var area=g.arena.area
		var say=func(ok,what):
			if not ok:bad.append(k+" "+what)
		say.call(area!=null and g.op.s.map==12,"no plan")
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
			say.call(near(spot.pos,1.33),"spot %s %s"%[spot.kind,spot.pos])
			if spot.kind in ["weapon","cache"]:
				var free=free_round(spot.pos,2.2)
				least=minf(least,free)
				say.call(free>.55,"cramped %s %s %.2f"%[spot.kind,spot.pos,free])
		# The same choice bag.gd makes for the first main guns.
		var doors=[]
		for b in g.story.district.buildings:
			var front=Vector2.DOWN.rotated(-b[3])
			say.call(near(b[0]+front*5.4,1.2),"door %s"%b[0])
			if not b[4].has("address"):continue
			var p=b[0]+front*5.4
			var gap=p.distance_to(home)
			if gap>30. and gap<48. and g.within_map(p).distance_to(p)<.1 and g.resolve(p,.5).distance_to(p)<.3:
				doors.append(p.round())
				for i in 3:say.call(near(g.resolve(p+Vector2((i-1)*1.75,0).rotated(-.7),.4),1.2),"gun place %s"%p)
		say.call(doors.size()>=3,"doors for the first guns %s"%[doors])
		for v in area.plan.HALLS+area.plan.DISTRICTS.map(func(d):return d.at):say.call(near(Vector2(v[0],v[1]),3.),"hall or district %s"%[v])
		for lot in g.op.front.lots.list:say.call(near(lot.porch,1.),"porch %s"%lot.porch)
		for o in g.op.front.objects:say.call(near(o.pos,1.95),"object %s %s"%[o.kind,o.pos])
		for p in g.expedition.evac.sites:say.call(near(p,1.),"ride %s"%p)
		for p in area.posts+area.entries:say.call(near(p,3.),"way in %s"%p)
		# A gate node lies outside, so the road is followed in to the outline.
		for e in area.gates:
			for q in area.net.get_point_path(e,area.net.get_closest_point(home)):
				if not area.inside(q):continue
				say.call(near(q,4.5),"gate %s"%q)
				break
		var cut=0
		for c in g.walkable:cut+=int(not g.flow.has(c))
		say.call(cut<g.walkable.size()*.03,"cut off ground %d"%cut)
		print("PINE seed ",k," build ms: street ",spent[0],", dock ",spent[1],", pine ",spent[2],", walls ",g.arena.walls.size(),", spots ",kinds,", least room at a cache %.2f"%least,", gun doors ",doors,", cut off cells ",cut," of ",g.walkable.size(),", houses ",g.story.district.buildings.size())
	print("PINE REACH ","PASS" if bad.is_empty() else "FAIL "+str(bad.slice(0,30))+" n "+str(bad.size()))
	quit(int(not bad.is_empty()))
