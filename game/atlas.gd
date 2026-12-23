extends RefCounted
const ROAD=preload("res://district.gd")
static func render(h,c):
	var g=h.game
	var ex=g.expedition
	var e=ex.evac
	var o=g.op
	var k=minf(12.,492./g.world_limit)
	var branch=g.arena.detour
	var center=c-Vector2(0,19)
	if branch.active:
		k=minf(k,7.96)
		center.y-=23.*branch.side
	var pin=func(p):return center+p.rotated(-ROAD.FORWARD.angle())*k
	h.label(o.C.MAPS[o.s.map][0].to_upper()+"     /     "+str(g.room+1)+"  OF  4     /     SEED "+str(g.run_seed),c-Vector2(0,245),24,h.GOLD)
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
		h.label(f.STATES[v.state],Vector2(loc.x,panel.y+184*y),15,f.COLORS[v.state])
	for a in f.sites:
		var at=pin.call(a.p)
		var lost=not a.s.done and (not f.alive(a.slots[0]) or a.slots.size()==3 and not f.alive(a.slots[1]))
		var color="bf6d57" if lost else ("85dabe" if a.s.done else ("ffc859" if a.s.seen else "cbc5a6"))
		h.draw_arc(at,7,0,TAU,12,Color(color),3.)
		var title=f.F.SITES[a.s.id].to_upper() if a.s.seen else "?"
		if lost:title="X"
		if a.s.done:title="OK"
		var row=Vector2(at.x,center.y+signf((at-center).y)*8.88*k)
		h.bevel(row-Vector2(50,9),100,18,3,"252720")
		h.label(title,row,13,color)
	for spot in g.story.spots:
		if not spot.done:
			var tint=g.story.Salvage.COLOR.get(spot.get("type",""),h.LIME)
			h.draw_circle(pin.call(spot.pos),4,Color(tint))
	for r in f.grid.groups.values():
		if r.fuses==3:h.draw_arc(pin.call(r.p),7.,0,TAU,14,Color("ffcd65" if r.mode<0 else f.grid.COLORS[r.mode]),2.)
	for i in e.sites.size():
		var pos=pin.call(e.sites[i])
		h.draw_arc(pos,14,0,TAU,22,Color(h.GOLD),3.)
		if f.grid.feeds(i):h.draw_arc(pos,19,0,TAU,22,Color("8cde86"),2.)
		h.label(e.NAMES[e.contracts[i]],pos-Vector2(0,29),17,h.GOLD)
	var event=o.director.current()
	if event and event.kind!=3:h.draw_arc(pin.call(event.pos),12,0,TAU,22,Color("88efff"),4.)
	for foe in g.enemies:
		if o.s.scan or foe.kind==7 or g.flat(foe).distance_to(g.flat(g.player))<10.:
			h.draw_circle(pin.call(g.flat(foe)),6 if foe.kind==7 else 3,Color("f45a40"))
	if branch.active and branch.s.phase<3:
		var marker=pin.call(branch.nodes[0 if branch.s.phase<2 else 1])
		h.draw_arc(marker,8.,0,TAU,14,Color("8adac0"),3.)
		h.label(("BLACK BOX" if branch.s.phase==2 else "UNKNOWN SIGNAL") if branch.s.found else "?",marker-Vector2(0,branch.side*18),16,"8adac0")
	var at=pin.call(g.flat(g.player))
	var aim=g.aim.rotated(-ROAD.FORWARD.angle())
	h.poly([at+aim*14,at-aim*10+aim.orthogonal()*9,at-aim*6,at-aim*10-aim.orthogonal()*9],h.PAPER)
	for i in 4:h.label(["YOU","LOOT","RADIO","EXTRACTION"][i],c+Vector2(-345+i*230,204),21,[h.PAPER,h.LIME,"88efff",h.GOLD][i])
	if e.contracts.size()==3:
		for i in [1,2]:
			var desc=o.C.EXTRACTIONS[e.contracts[i]]
			h.label(e.NAMES[e.contracts[i]]+"   /   "+desc[1],c+Vector2(0,245+i*25),17)
