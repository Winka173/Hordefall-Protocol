extends "dock_reach.gd"
# Dawn Field over several seeds: every door, cache, call point, ride and gate can
# be walked to from the start, the ground at the call point is open, and an Alpha
# from any way in reaches the player there. Also build times next to a street.
func run():
	g.sound.settings(false,false)
	var bad=[]
	for k in Array((OS.get_environment("QA_SEEDS") if OS.has_environment("QA_SEEDS") else "4415,53808,9021").split(",")):
		g.chosen_seed=int(k)
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		var spent=[]
		for id in [1,8,29]:
			var t=Time.get_ticks_msec()
			visit(id)
			spent.append(Time.get_ticks_msec()-t)
		var area=g.arena.area
		var say=func(ok,what):
			if not ok:bad.append(k+" "+what)
		say.call(area!=null and g.op.s.map==29,"no plan")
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
		for v in area.plan.DISTRICTS.map(func(d):return d.at):say.call(near(Vector2(v[0],v[1]),3.),"hall or district %s"%[v])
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
		# The last fight: free ground at the call point, then the Alpha of this run
		# from where the horde would send it and from every mouth near enough.
		say.call(free_round(Vector2.ZERO,8.)>.8,"no room at the call point %.2f"%free_round(Vector2.ZERO,8.))
		say.call(fights(say)>=4,"too few ways for the Alpha")
		g.nav_reach=9999
		g.origin=Vector2i(99999,0)
		g.refresh_flow(home)
		var cut=0
		for c in g.walkable:cut+=int(not g.flow.has(c))
		say.call(cut<g.walkable.size()*.03,"cut off ground %d"%cut)
		print("DAWN seed ",k," build ms: street ",spent[0],", dock ",spent[1],", dawn ",spent[2],", walls ",g.arena.walls.size(),", spots ",kinds,", least room at a cache %.2f"%least,", gun doors ",doors,", cut off cells ",cut," of ",g.walkable.size(),", houses ",g.story.district.buildings.size())
	print("DAWN REACH ","PASS" if bad.is_empty() else "FAIL "+str(bad.slice(0,30))+" n "+str(bad.size()))
	quit(int(not bad.is_empty()))

func fights(say):
	g.nav_reach=56
	g.player.position=g.surface(Vector2(1,-2))
	g.origin=Vector2i(99999,0)
	g.refresh_flow(g.flat(g.player))
	var from=[]
	for side in 8:
		var p=g.expedition.horde.point(g,side)
		if p!=null and not from.any(func(v):return v.distance_to(p)<3.):from.append(p)
	for p in g.arena.area.mouths():
		if p.length()<44. and p.length()>14.:from.append(g.resolve(p,.9))
	var tried=0
	var slow=0.
	for p in from:
		for z in g.enemies:z.queue_free()
		g.enemies.clear()
		g.op.threat.boss(g,p,g.op.s.boss)
		var z=g.current_boss
		var t=0.
		while t<45. and g.flat(z).distance_to(g.flat(g.player))>6.:
			g.player.health=120.
			g.op.team.sense.clock+=1
			for other in g.enemies.duplicate():
				if other!=z:
					g.enemies.erase(other)
					other.queue_free()
			g.update_enemies(1./20.)
			t+=.05
		tried+=1
		slow=maxf(slow,t)
		say.call(t<45.,"Alpha from %s stops at %s"%[p.round(),g.flat(z).round()])
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	print("DAWN Alpha: ",tried," ways in, slowest %.1f s"%slow)
	return tried
