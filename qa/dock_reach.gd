extends "landmarks.gd"
# The Dry Dock over several seeds: every spot, item, porch, ride and way in can be
# walked to from where the run starts, with room around the caches, where bag.gd
# lays three guns. Also the time to build the map.
func free_round(p,far):
	var all=0
	var free=0
	var c=g.nav_cell(p)
	var n=ceili(far/.8)
	for x in range(-n,n+1):
		for y in range(-n,n+1):
			var cell=c+Vector2i(x,y)
			if g.nav_point(cell).distance_to(p)>far:continue
			all+=1
			free+=int(g.flow.has(cell))
	return float(free)/maxf(1.,all)
func near(p,far):return free_round(p,far)>0.
func run():
	g.sound.settings(false,false)
	var bad=[]
	for k in Array((OS.get_environment("QA_SEEDS") if OS.has_environment("QA_SEEDS") else "4415,53808,9021,777").split(",")):
		g.chosen_seed=int(k)
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		var t=Time.get_ticks_msec()
		visit(1)
		var street=Time.get_ticks_msec()-t
		t=Time.get_ticks_msec()
		visit(8)
		var load=Time.get_ticks_msec()-t
		var area=g.arena.area
		g.nav_reach=9999
		g.origin=Vector2i(99999,0)
		g.refresh_flow(area.start_point())
		var say=func(ok,what):
			if not ok:bad.append(k+" "+what)
		var least=1.
		var kinds={}
		for spot in g.story.spots:
			kinds[spot.kind]=kinds.get(spot.kind,0)+1
			# Boards are meant to be shot open first.
			if not g.op.front.lots.blocked(spot.get("address",-1)):say.call(near(spot.pos,1.95),"spot %s %s"%[spot.kind,spot.pos])
			if spot.kind in ["weapon","cache"]:
				var free=free_round(spot.pos,2.2)
				least=minf(least,free)
				say.call(free>.55,"cramped %s %s %.2f"%[spot.kind,spot.pos,free])
				for i in 3:
					var q=g.resolve(spot.pos+Vector2((i-1)*1.75,0).rotated(-.7),.4)
					say.call(near(q,1.2),"gun place %s"%q)
		for lot in g.op.front.lots.list:say.call(near(lot.porch,1.),"porch %s"%lot.porch)
		for o in g.op.front.objects:say.call(near(o.pos,1.95),"object %s %s"%[o.kind,o.pos])
		for p in g.expedition.evac.sites:say.call(near(p,1.),"ride %s"%p)
		for p in area.posts+area.entries:say.call(near(p,3.),"way in %s"%p)
		print("DOCK seed ",k," load ms ",load," (street ",street,")"," spots ",kinds," least free ground at a cache %.2f"%least," rides ",g.expedition.evac.sites.size())
	print("DOCK REACH ","PASS" if bad.is_empty() else "FAIL "+str(bad.slice(0,20))+" n "+str(bad.size()))
	quit()
