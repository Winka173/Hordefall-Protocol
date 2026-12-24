extends "landmarks.gd"
# Path finding frame by frame while the player walks and walls come and go, on a
# street and on the planned dock. The patched grid must equal a rebuilt one.
func run():
	g.sound.settings(false,false)
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var bad=[]
	for id in [1,8]:
		visit(id)
		var home=Vector2.ZERO if g.arena.area else Road.street(0,1)
		g.player.position=g.surface(home)
		g.origin=Vector2i(99999,0)
		g.walkable.clear()
		var t=Time.get_ticks_usec()
		g.refresh_flow(home)
		var whole=(Time.get_ticks_usec()-t)/1000.
		var times=[]
		var hits=[]
		var late=0
		for k in 420:
			var p=home+Vector2(k*.06,0).rotated(-.2 if g.arena.area else .70753)
			g.player.position=g.surface(g.resolve(p,.42))
			if k in [150,153,160,300]:
				g.arena.walls.remove_at(g.arena.walls.size()/2)
				if k==300:g.arena.walls.append([p+Vector2(5,0),.3,Vector2(2,.4)])
				g.reroute()
			t=Time.get_ticks_usec()
			g.follow_flow(g.flat(g.player))
			t=(Time.get_ticks_usec()-t)/1000.
			times.append(t)
			if g.stale or g.mending:late+=1
			if t>3.:hits.append([k,snappedf(t,.1)])
		var sum=0.
		for v in times:sum+=v
		print("FLOW map ",id," all at once ",whole," ms, worst frame ",times.max()," mean ",sum/420.," frames mending ",late," over 3 ms: ",hits.size()," ",hits.slice(0,12))
		for i in 200:
			g.follow_flow(home)
			if g.mending.is_empty() and g.growing.is_empty() and not g.stale and (g.origin-g.nav_cell(home)).length()<2.:break
		var patched=g.walkable.duplicate()
		var flow=g.flow.duplicate()
		g.walkable.clear()
		g.origin=Vector2i(99999,0)
		g.refresh_flow(home)
		var off=absi(patched.size()-g.walkable.size())
		for c in patched:
			if not g.walkable.has(c):
				off+=1
				print("cell only patched ",c)
		for c in patched:
			if patched[c]!=null and patched[c]!=g.adjacent_cells(c):off+=1
		var edge=g.nav_reach*.7 if g.arena.area else 9999
		for c in g.flow:
			if maxi(absi(c.x-g.origin.x),absi(c.y-g.origin.y))<edge and not flow.has(c):
				off+=1
				print("cell not in flow ",c-g.origin," ",patched.has(c)," links ",g.links(c).size())
		print("FLOW cells ",g.walkable.size()," flow ",g.flow.size()," differing ",off)
		if off:bad.append(id)
	print("PASS" if bad.is_empty() else "FAIL "+str(bad))
	quit(bad.size())
