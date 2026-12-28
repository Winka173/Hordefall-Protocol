extends "landmarks.gd"
# Foes that used to hang: behind the wall the player leans on, or far away on a
# wide map. Also one hit per charge, no marks left by an eaten foe and a mouse
# wheel that presses nothing.
func clear_field():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.player.health=120.

func open_line(p,q):
	return g.shot_limit(p,p.direction_to(q),p.distance_to(q))>=p.distance_to(q)-.06

func walker(p):
	g.spawn(1,p,0,true)
	var z=g.enemies.back()
	z.set_meta("assault",true)
	return z

func at_hand(z,p):
	var d=g.flat(z).distance_to(p)
	return d<1.3 and g.shot_limit(g.flat(z),g.flat(z).direction_to(p),d)>=d-.06

func step(n,at,until=null):
	for i in n:
		# Far bodies only move on their turn.
		g.op.team.sense.clock+=1
		g.player.health=120.
		g.hurt=0.
		g.player.position=g.surface(at)
		g.update_enemies(1./30.)
		if until and i%15==0 and at_hand(until,at):return

# Nobody can lean in a nook between furniture that no body fits into. From the
# place itself, in steps of a hand, to the first free cell of the path.
func entered(p):
	var seen={Vector2i.ZERO:true}
	var rim=[Vector2i.ZERO]
	while rim:
		var c=rim.pop_front()
		var at=p+Vector2(c)*.16
		if g.walkable.has(g.nav_cell(at)) and g.nav_point(g.nav_cell(at)).distance_to(at)<.2:return true
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var n=c+d
			var q=p+Vector2(n)*.16
			if seen.has(n) or n.length_squared()>400 or g.resolve(q,.33).distance_to(q)>.01:continue
			seen[n]=true
			rim.append(n)
	return false

# Places a hair from an inner wall with ground behind it that leads around.
func leaning():
	var out=[]
	for b in g.story.district.buildings:
		if not b[4].intact:continue
		for turn in 4:
			var dir=Vector2.RIGHT.rotated(turn*PI*.5-b[3])
			for side in [-1.2,0.,1.2]:
				var from=b[0]+dir.orthogonal()*side
				var inner=g.shot_limit(from,dir,9.)
				if inner>8.:continue
				var p=from+dir*(inner-.36)
				if g.resolve(p,.34).distance_to(p)>.02:continue
				var q=p+dir*1.75
				if g.resolve(q,.42).distance_to(q)>.02 or g.shot_limit(p,dir,1.75)>1.6 or not g.walkable.has(g.nav_cell(q)):continue
				if entered(p):out.append([p,q])
	return out

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(8)
	g.rebuild_navigation()
	var spots=leaning()
	# A path ends on the other side of the wall only where the near side has no open cell.
	var far_side=0
	for v in spots:
		var c=g.nav_cell(v[0])
		if not g.walkable.has(c) and g.doorstep(c,v[0]).any(func(n):return not open_line(v[0],g.nav_point(n))):far_side+=1
	var tried=0
	var stuck=0
	var leaks=0
	for i in range(0,spots.size(),maxi(1,spots.size()/14)):
		var p=spots[i][0]
		var q=spots[i][1]
		clear_field()
		g.origin=Vector2i(99999,0)
		g.refresh_flow(p)
		var cell=g.nav_cell(q)
		if not g.flow.has(cell):continue
		var hops=0
		var door=cell
		while g.flow[cell]!=cell:
			door=cell
			cell=g.flow[cell]
			hops+=1
		if not open_line(p,g.nav_point(door)):leaks+=1
		if hops>45:continue
		tried+=1
		var z=walker(q)
		step(30*26,p,z)
		if not at_hand(z,p):
			stuck+=1
			print("hangs ",p.snapped(Vector2.ONE*.1)," foe ",g.flat(z).snapped(Vector2.ONE*.1)," path ",hops)
	print("WALL ",tried," of ",spots.size()," places, stuck ",stuck,", path through the wall ",leaks,", doorsteps on the far side ",far_side)
	check(tried>4,"no place to lean on")
	check(stuck==0 and leaks==0 and far_side*20<=spots.size(),"%d foes hang behind a wall, %d paths lead through one"%[stuck,leaks])
	# Left behind by a car: behind a house, far beyond the flow.
	clear_field()
	var home=g.flat(g.player)
	g.origin=Vector2i(99999,0)
	g.refresh_flow(home)
	var lost=[]
	for b in g.story.district.buildings:
		var far=b[0].distance_to(home)
		if far<75.:continue
		var p=g.resolve(b[0]+home.direction_to(b[0])*7.,.5)
		if lost.size()<6 and not g.flow.has(g.nav_cell(p)):lost.append(walker(p))
	step(30*45,home)
	# One that stands at the player has arrived, also in a nook no path covers.
	var out=func():return lost.filter(func(z):return z.health>0 and g.flat(z).distance_to(home)>2.5 and not g.flow.has(g.nav_cell(g.flat(z))))
	# Slow is fine, stuck is not.
	if out.call():
		for z in out.call():print("late ",g.flat(z)," from the player ",snappedf(g.flat(z).distance_to(home),.1)," astray ",z.get_meta("astray",0.)," cell free ",g.walkable.has(g.nav_cell(g.flat(z)))," ",z.get_meta_list())
		step(30*30,home)
		for z in out.call():print("still ",g.flat(z)," astray ",z.get_meta("astray",0.))
	var away=out.call().size()
	print("FAR ",lost.size()," left behind, still out of reach ",away)
	check(lost.size()>2 and away==0,"%d of %d left behind"%[away,lost.size()])
	# An alpha eats a foe that is about to strike.
	clear_field()
	g.op.threat.boss(g,home+Vector2(5,0),18)
	var boss=g.enemies.back()
	g.op.threat.spawn(g,home+Vector2(6,1),0,false,85,-1,"event")
	var meal=g.enemies.back()
	meal.remove_meta("assault")
	var mark=Node3D.new()
	g.level.add_child(mark)
	meal.marker=mark
	var a=boss.get_meta("alpha_state")
	a.cast="feed"
	a.meals=1
	g.op.threat.alpha.aura(g,boss,a)
	check(meal!=boss and a.meals==0 and mark.is_queued_for_deletion(),"mark of an eaten foe stays")
	# A slow charge from arm's length: the run and its end are one blow.
	a.cast="charge"
	a.queue=[]
	a.from=home+Vector2(.9,0)
	a.to=home+Vector2(-.6,0)
	a.duration=1.54*1.35
	a.time=a.duration
	a.ran_down=false
	boss.position=g.surface(a.from)
	g.player.position=g.surface(home)
	g.player.health=120.
	g.hurt=0.
	var hits=0
	for i in 75:
		var had=g.player.health
		g.hurt=maxf(0.,g.hurt-1./30.)
		g.armor=0
		if a.cast=="charge":g.op.threat.alpha.tick(g,boss,1./30.)
		hits+=int(g.player.health<had)
	print("CHARGE hits ",hits)
	check(hits==1,"a charge hits %d times"%hits)
	# The wheel over a button.
	clear_field()
	g.state="pause"
	g.hud.actions.assign([[Rect2(0,0,400,400),"pause"]])
	for button in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_LEFT]:
		var e=InputEventMouseButton.new()
		e.button_index=button
		e.pressed=true
		e.position=Vector2(100,100)
		g._input(e)
		check(g.state==("play" if button==MOUSE_BUTTON_LEFT else "pause"),"button %d gives %s"%[button,g.state])
	await done()
