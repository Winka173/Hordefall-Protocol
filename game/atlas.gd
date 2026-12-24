extends RefCounted
const ROAD=preload("res://district.gd")
static func diamond(h,p,r,tint):
	h.poly([p+Vector2(0,-r-2),p+Vector2(r+2,0),p+Vector2(0,r+2),p+Vector2(-r-2,0)],h.INK)
	h.poly([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)],tint)

static func render(h,c):
	var g=h.game
	var ex=g.expedition
	var e=ex.evac
	var o=g.op
	var k=minf(12.,492./g.world_limit)
	if g.arena.area:return ground(h,c)
	var branch=g.arena.detour
	var center=c-Vector2(0,19)
	if branch.active:
		k=minf(k,7.96)
		center.y-=23.*branch.side
	var pin=func(p):return center+p.rotated(-ROAD.FORWARD.angle())*k
	h.label(o.C.MAPS[o.s.map][0].to_upper()+("     /     KHU %d / 4" if g.language==1 else "     /     SECTOR %d / 4")%(g.room+1)+"     /     SEED "+str(g.run_seed),c-Vector2(0,240),22,h.GOLD)
	o.weather.board(h,c)
	var panel=c-Vector2(0,19)
	h.bevel(panel-Vector2(511,199),1022,398,9,"252720")
	for x in range(-10,11):h.line(panel+Vector2(x*48,-195),panel+Vector2(x*48,195),"3c3e34")
	for y in range(-4,5):h.line(panel+Vector2(-508,y*48),panel+Vector2(508,y*48),"3c3e34")
	h.rect(center-Vector2(510,4.7*k),1020,9.4*k,"454246")
	for x in range(-12,13):h.rect(center+Vector2(x*40-11,-1),22,2,"ac9f87")
	if branch.active:
		for i in range(1,branch.route.size()):
			h.line(pin.call(branch.route[i-1]),pin.call(branch.route[i]),"70615a",3.58*k)
	var f=o.front
	for b in g.story.district.buildings:
		var at=pin.call(b[0])
		var wh=b[4].footprint*Vector2(7.5,5.6)*k
		h.bevel(at-wh*.5,wh.x,wh.y,4,"91644a" if b[4].intact else "584136")
		var door=pin.call(b[0]+Vector2.DOWN.rotated(-b[3])*b[4].footprint.y*2.8)
		h.rect(door-Vector2(9,2),18,4,h.GOLD)
	for v in f.sectors:
		var loc=pin.call(v.p)
		var y=signf((loc-center).y) if absf((loc-center).y)>5. else -1.
		var spot=Vector2(loc.x,panel.y+181*y)
		var span=h.text_width(f.STATES[v.state],18)+18
		h.bevel(spot-Vector2(span*.5,14),span,28,3,"1c1e18")
		h.label(f.STATES[v.state],spot,18,f.COLORS[v.state])
	for a in f.sites:
		var at=pin.call(a.p)
		var lost=not a.s.done and (not f.alive(a.slots[0]) or a.slots.size()==3 and not f.alive(a.slots[1]))
		var color="bf6d57" if lost else ("85dabe" if a.s.done else ("ffc859" if a.s.seen else "cbc5a6"))
		diamond(h,at,8.,color)
		var title=f.F.SITES[a.s.id].to_upper() if a.s.seen else "?"
		if lost:title="X"
		if a.s.done:title="OK"
		var row=Vector2(at.x,center.y+signf((at-center).y)*8.88*k)
		var span=h.text_width(title,16)+14
		h.bevel(row-Vector2(span*.5,12),span,24,3,"252720")
		h.label(title,row,16,color)
	for spot in g.story.spots:
		if not spot.done:
			var tint=g.story.Salvage.COLOR.get(spot.get("type",""),h.LIME)
			h.disk(pin.call(spot.pos),4,Color(tint))
	for r in f.grid.groups.values():
		if r.fuses==3:diamond(h,pin.call(r.p),8.,"ffcd65" if r.mode<0 else f.grid.COLORS[r.mode])
	o.auxiliary.pins(h,pin)
	for i in e.sites.size():
		var pos=pin.call(e.sites[i])
		diamond(h,pos,14.,h.GOLD)
		if f.grid.feeds(i):h.rect(pos+Vector2(-9,16),18,4,"8cde86")
		h.label(e.NAMES[e.contracts[i]],pos-Vector2(0,29),17,h.GOLD)
	var room=f.annex.secret if f.annex else null
	if room and f.annex.s.seen and not f.annex.s.done:
		diamond(h,pin.call(room.p),10.,"ffb45e")
		h.label("HIDDEN ROOM",pin.call(room.p)+Vector2(0,20),14,"ffb45e")
	for event in o.director.active():
		if event.kind!=3 and event.seen:diamond(h,pin.call(event.pos),12.,"88efff")
	for desk in o.director.stations:diamond(h,pin.call(desk[0].pos),9.,h.LIME)
	for foe in g.enemies:
		if o.s.scan or foe.kind==7 or g.flat(foe).distance_to(g.flat(g.player))<10.:
			h.disk(pin.call(g.flat(foe)),6 if foe.kind==7 else 3,Color("f45a40"))
	if branch.active and branch.s.phase<3:
		var marker=pin.call(branch.nodes[0 if branch.s.phase<2 else 1])
		diamond(h,marker,9.,"8adac0")
		h.label(("BLACK BOX" if branch.s.phase==2 else "UNKNOWN SIGNAL") if branch.s.found else "?",marker-Vector2(0,branch.side*18),16,"8adac0")
	var at=pin.call(g.flat(g.player))
	var aim=g.aim.rotated(-ROAD.FORWARD.angle())
	h.poly([at+aim*14,at-aim*10+aim.orthogonal()*9,at-aim*6,at-aim*10-aim.orthogonal()*9],h.PAPER)
	for i in 5:h.label(["YOU","LOOT","RADIO","EXTRACTION","HAZARD"][i],c+Vector2(-400+i*200,204),21,[h.PAPER,h.LIME,"88efff",h.GOLD,"ffd34d"][i])
	if e.contracts.size()==3:
		for i in [1,2]:
			var desc=o.C.EXTRACTIONS[e.contracts[i]]
			h.label(e.NAMES[e.contracts[i]]+"   /   "+desc[1],c+Vector2(0,245+i*25),17)

# A planned map: the whole place on the left, the surroundings on the right.
static func ground(h,c):
	var g=h.game
	var o=g.op
	h.label(o.C.MAPS[o.s.map][0].to_upper()+("     /     KHU %d / 4" if g.language==1 else "     /     SECTOR %d / 4")%(g.room+1)+"     /     SEED "+str(g.run_seed),c-Vector2(0,240),22,h.GOLD)
	o.weather.board(h,c)
	var b=g.arena.area.bounds
	var k=minf(494./b.size.x,390./b.size.y)
	chart(h,Rect2(c+Vector2(-511,-218),Vector2(498,398)),b.get_center(),k,false)
	chart(h,Rect2(c+Vector2(-3,-218),Vector2(514,398)),g.flat(g.player),4.6,true)
	for i in 5:h.label(["YOU","LOOT","RADIO","EXTRACTION","HAZARD"][i],c+Vector2(-400+i*200,204),21,[h.PAPER,h.LIME,"88efff",h.GOLD,"ffd34d"][i])
	var e=g.expedition.evac
	if e.contracts.size()>=3:
		for i in [1,2]:h.label(e.NAMES[e.contracts[i]]+"   /   "+o.C.EXTRACTIONS[e.contracts[i]][1],c+Vector2(0,245+i*25),17)

static func patch(h,box,points,tint):
	var frame=PackedVector2Array([box.position,Vector2(box.end.x,box.position.y),box.end,Vector2(box.position.x,box.end.y)])
	for part in Geometry2D.intersect_polygons(PackedVector2Array(points),frame):
		# The HUD only fills convex shapes.
		var list=Geometry2D.triangulate_polygon(part)
		for i in range(0,list.size(),3):h.poly([part[list[i]],part[list[i+1]],part[list[i+2]]],tint)

static func chart(h,box,focus,k,near):
	var g=h.game
	var area=g.arena.area
	var o=g.op
	var f=o.front
	var e=g.expedition.evac
	var mid=box.get_center()
	# Up on the page is up on the screen, so the arrow can be followed as it points.
	var pin=func(p):return mid+(p-focus)*k
	var room=box.grow(-10.)
	var shown=func(p):return room.has_point(pin.call(p))
	h.bevel(box.position,box.size.x,box.size.y,9,"1f2a30")
	box=box.grow(-3.)
	# Land first, each district in its own shade, then water basins and decks.
	for i in area.shapes.size():
		patch(h,box,Array(area.shapes[i]).map(pin),"4a4438" if i==0 else "6b4f42")
	for d in area.plan.DISTRICTS.slice(1):
		var poly=PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1])))
		for part in Geometry2D.intersect_polygons(poly,area.shapes[0]):patch(h,box,Array(part).map(pin),Color(d.tint).darkened(.52))
	var pit=area.plan.PIT
	patch(h,box,[pit.position,Vector2(pit.end.x,pit.position.y),pit.end,Vector2(pit.position.x,pit.end.y)].map(func(q):return pin.call(area.to(q))),"26241f")
	for r in area.roads:
		var tint=["8a7f80","7a5f45","7d776a"][r.ground]
		for i in range(1,r.points.size()):
			var a=r.points[i-1]
			var q=r.points[i]
			var at=box.grow(-r.half*k)
			var wide=maxf(1.25,r.half*k)
			a=pin.call(a)
			q=pin.call(q)
			if at.has_point(a) and at.has_point(q):
				h.line(a,q,tint,wide*2.)
				h.disk(q,wide,Color(tint))
			elif box.has_point(a) or box.has_point(q):
				var out=(q-a).normalized().orthogonal()*wide
				patch(h,box,[a-out,q-out,q+out,a+out],tint)
	for s in area.shapes[0].size():
		var a=pin.call(area.shapes[0][s])
		var q=pin.call(area.shapes[0][(s+1)%area.shapes[0].size()])
		if box.has_point(a) and box.has_point(q):h.line(a,q,"b9ab84",2)
	for p in area.shut:
		if shown.call(p):h.label("X",pin.call(p),18,"f45a40")
	for v in area.plan.HALLS:
		var corners=[Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)].map(func(q):return pin.call(Vector2(v[0],v[1])+(q*Vector2(v[3],v[4])).rotated(-deg_to_rad(v[2]))))
		patch(h,box,corners,"6a5f52")
	for b in g.story.district.buildings:
		var half=b[4].footprint*Vector2(3.75,2.8)
		var corners=[Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)].map(func(q):return pin.call(b[0]+(q*half).rotated(-b[3])))
		patch(h,box,corners,"b07a52" if b[4].intact else "584136")
		var door=b[0]+Vector2(0,half.y).rotated(-b[3])
		if near and shown.call(door):h.disk(pin.call(door),4,h.GOLD)
	if near:
		for d in area.plan.DISTRICTS:
			var at=Vector2(d.at[0],d.at[1])
			if box.grow(-60.).has_point(pin.call(at)):h.label(d.name,pin.call(at),18,"d8ceb0")
	for a in f.sites:
		if not shown.call(a.p):continue
		var lost=not a.s.done and (not f.alive(a.slots[0]) or a.slots.size()==3 and not f.alive(a.slots[1]))
		var color="bf6d57" if lost else ("85dabe" if a.s.done else ("ffc859" if a.s.seen else "cbc5a6"))
		diamond(h,pin.call(a.p),8. if near else 4.,color)
		if near:h.label("X" if lost else ("OK" if a.s.done else (f.F.SITES[a.s.id].to_upper() if a.s.seen else "?")),pin.call(a.p)+Vector2(0,19),14,color)
	for spot in g.story.spots:
		if not spot.done and shown.call(spot.pos):h.disk(pin.call(spot.pos),5 if near else 2,Color(g.story.Salvage.COLOR.get(spot.get("type",""),h.LIME)))
	for r in f.grid.groups.values():
		if r.fuses==3 and shown.call(r.p):diamond(h,pin.call(r.p),8.,"ffcd65" if r.mode<0 else f.grid.COLORS[r.mode])
	if near:o.auxiliary.pins(h,func(p):return pin.call(p) if shown.call(p) else Vector2(-4000,-4000))
	for i in e.sites.size():
		if not shown.call(e.sites[i]):continue
		var at=pin.call(e.sites[i])
		diamond(h,at,14. if near else 7.,h.GOLD)
		if f.grid.feeds(i):h.rect(at+Vector2(-9,16),18,4,"8cde86")
		if near:h.label(e.NAMES[e.contracts[i]],at-Vector2(0,29),17,h.GOLD)
	var vault=f.annex.secret if f.annex else null
	if vault and f.annex.s.seen and not f.annex.s.done and shown.call(vault.p):
		diamond(h,pin.call(vault.p),10. if near else 5.,"ffb45e")
		if near:h.label("HIDDEN ROOM",pin.call(vault.p)+Vector2(0,20),14,"ffb45e")
	for event in o.director.active():
		if event.kind!=3 and event.seen and shown.call(event.pos):diamond(h,pin.call(event.pos),12. if near else 6.,"88efff")
	for desk in o.director.stations:
		if shown.call(desk[0].pos):diamond(h,pin.call(desk[0].pos),9. if near else 5.,h.LIME)
	var post=g.arena.detour
	if post.active and post.s.phase<3:
		var at=post.nodes[0 if post.s.phase<2 else 1]
		if shown.call(at):
			diamond(h,pin.call(at),9. if near else 5.,"8adac0")
			if near:h.label(("BLACK BOX" if post.s.phase==2 else "UNKNOWN SIGNAL") if post.s.found else "?",pin.call(at)+Vector2(0,20),16,"8adac0")
	for foe in g.enemies:
		if shown.call(g.flat(foe)) and (o.s.scan or foe.kind==7 or g.flat(foe).distance_to(g.flat(g.player))<10.):h.disk(pin.call(g.flat(foe)),6 if foe.kind==7 else 3,Color("f45a40"))
	if not near:
		for d in area.plan.DISTRICTS:h.label(d.name,pin.call(Vector2(d.at[0],d.at[1])),14,"efe4c2")
	var at=pin.call(g.flat(g.player))
	var aim=g.aim*(1. if near else .7)
	h.poly([at+aim*14,at-aim*10+aim.orthogonal()*9,at-aim*6,at-aim*10-aim.orthogonal()*9],h.PAPER)
