extends RefCounted
# Two portable breaker boxes remain reachable even if their building falls.
const Road=preload("res://old/district.gd")
const HOLD=8.
const MODES=["FLOODLIGHTS","ELECTRIC FENCE","EVAC POWER"]
const COLORS=["ffde8e","77ddeb","8cde86"]
const NEXT=["SWITCH TO FENCE","POWER FIELD EVAC","SWITCH TO LIGHTS"]
var groups={}
var visuals={}

func setup(g,data):
	groups=data.duplicate(true)
	visuals.clear()
	if g.arena.layout_version<5:return
	for house in g.story.district.buildings:
		var id=house[4].get("address",-1)
		if id not in [18,23]:continue
		if not groups.has(id):
			var pos=house[0]
			var size=house[4].footprint
			var near_side=(1 if pos.dot(Road.FORWARD)<0 else 2) if not g.arena.area else maxi(1,g.expedition.evac.nearest(pos))
			var width=size.x*1.74
			var start=pos+Vector2(-width,2.32*size.y).rotated(-house[3])
			var end=pos+Vector2(width,2.32*size.y).rotated(-house[3])
			groups[id]={"p":pos,"start":start,"end":end,"side":near_side,"fuses":0,"work":0.,"mode":-1,"cool":0.,"spark":0.,"ping":0.}
		indicate(g,id)

func pack():return groups.duplicate(true)

func feeds(site):
	for r in groups.values():
		if r.mode==2 and r.side==site:return true
	return false

func install(g,item):
	var id=item.address
	var r=groups[id]
	var bit=1 if item.side<0 else 2
	if r.fuses&bit:return
	r.fuses|=bit
	g.story.say(g,"FUSE   1 / 2" if r.fuses!=3 else "HOLD THE SWITCHBOARD")
	indicate(g,id)

func indicate(g,id):
	for node in visuals.get(id,[]):
		if is_instance_valid(node):node.queue_free()
	var nodes=[]
	visuals[id]=nodes
	var r=groups[id]
	if r.fuses!=3:return
	if r.mode<0:
		var board=preload("res://old/geometry.gd").new()
		board.box(Vector3(0,.55,0),Vector3(.74,1.1,.34),"4b4f49")
		board.box(Vector3(0,.72,.18),Vector3(.58,.52,.04),"2c2f2d")
		for k in 4:board.box(Vector3(-.2+.13*k,.72,.21),Vector3(.06,.26,.04),"ffc34d")
		board.rod(Vector3(.3,1.1,0),Vector3(.3,1.72,0),.024,"6c6a60")
		board.solid(Vector3(.3,1.77,0),Vector3(.13,.13,.13),"ffb52e")
		var stand=board.build(g.level)
		stand.position=g.surface(r.p,.06)
		nodes.append(stand)
		nodes.append(g.fx_field.marker(g,r.p,"ffc34d",2.2))
		return
	var color=COLORS[r.mode]
	var geo=preload("res://old/geometry.gd").new()
	var dark="323632"
	geo.box(Vector3(0,.21,0),Vector3(.57,.37,.38),dark)
	geo.box(Vector3(0,.404,0),Vector3(.49,.038,.32),"907753")
	for s in [-1,1]:
		var x=.123*s
		geo.rod(Vector3(x,.39,0),Vector3(x,.57,0),.042,color)
		geo.box(Vector3(x,.28,.191),Vector3(.138,.081,.04),color)
	var box=geo.build(g.level)
	box.position=g.surface(r.p,.087)
	nodes.append(box)
	nodes.append(g.disc(r.p,.82,color,.14))
	if r.mode==0:
		var a=g.fx_field.marker(g,r.p,color,2.13)
		a.omni_range=8.
		a.light_energy=2.3
		nodes.append(a)
	elif r.mode==1:
		for p in [r.start,r.end]:
			var post=preload("res://old/geometry.gd").new()
			post.solid(Vector3(0,.17,0),Vector3(.332,.33,.34),dark)
			post.rod(Vector3.ZERO,Vector3.UP*1.22,.067,"786757")
			for j in 3:post.solid(Vector3(0,.56+j*.293,0),Vector3(.18,.087,.18),color)
			var n=post.build(g.level)
			n.position=g.surface(p,.07)
			nodes.append(n)
	else:
		var pos=g.expedition.evac.sites[r.side]
		nodes.append(g.disc(pos,2.,color,.17))
		nodes.append(g.fx_field.marker(g,pos,color,2.3))

func cycle(g,id):
	if g.convoy.driving or not groups.has(id):return
	var r=groups[id]
	if r.mode<0 or g.flat(g.player).distance_to(r.p)>1.94:return
	r.mode=(r.mode+1)%3
	indicate(g,id)
	g.story.say(g,MODES[r.mode])
	g.expedition.dirty=true

func tick(g,dt):
	var p=g.flat(g.player)
	for id in groups:
		var r=groups[id]
		if r.fuses!=3:continue
		var d=r.p.distance_to(p)
		if r.mode<0:
			if d>3.25 or g.convoy.driving:continue
			r.work+=dt
			r.ping-=dt
			if r.ping<=0.:
				r.ping=3.
				g.op.threat.noise(r.p,"grid",22.,4.,3.)
				if g.expedition.phase<3 or g.op.s.endless:g.op.threat.send(g,1,11)
			if r.work>=HOLD:
				r.mode=0
				r.work=HOLD
				g.op.front.restore_local(g,r.p)
				g.op.build.loot(g,5)
				g.story.say(g,"LOCAL GRID RESTORED")
				g.expedition.dirty=true
				indicate(g,id)
			continue
		if d<1.92 and not g.story.near and not g.convoy.driving:
			g.story.near={"kind":"grid","address":id,"label":NEXT[r.mode]}
		r.cool=maxf(0.,r.cool-dt)
		if r.mode==0:
			if d<7.:g.op.s.scan=maxf(g.op.s.scan,1.4)
			continue
		if r.mode==1 and d<18.:
			r.spark-=dt
			if r.spark<=0.:
				r.spark=.22
				for h in [.64,1.21]:g.beam(g.surface(r.start,h),g.surface(r.end,h),.026,"89dce8",.253)
		if r.cool>0.:continue
		var evac=g.expedition.evac.sites[r.side]
		var remaining=4
		for z in g.enemies.duplicate():
			var q=g.flat(z)
			var target=evac if r.mode==2 else Geometry2D.get_closest_point_to_segment(q,r.start,r.end)
			if q.distance_to(target)>(3. if r.mode==2 else .83):continue
			var dmg=18 if r.mode==2 else 28
			g.beam(g.surface(target,1.1),g.surface(q,1.32),.066,"abe5ff",.165)
			g.damage(z,dmg,target.direction_to(q),false,false,"GRID")
			remaining-=1
			if remaining==0:break
		r.cool=1.7 if r.mode==2 else .83
