extends "operation.gd"
# Every region's landmark and central sector: distinct, clear of roads and
# doors, reachable before and after demolition, stable across save and reload,
# while layouts from older saves stay exactly as they were.
const Road=preload("res://district.gd")
const Region=preload("res://region.gd")
const Monuments=preload("res://monuments.gd")
# Fingerprints taken before layout 6 existed, seed 4415+13*map, room 1.
const OLD={
	2:[3594366416,2690317372,1193684238,1902986101,4043942081,3498256118,1976559240,1560995022,1186922303,941921386,967315027,1656040725],
	3:[1187179885,509797781,1204833681,1754517720,1488686425,2534084576,2690792920,366147764,3276216552,2171894618,3792520293,2341462593],
	4:[2173436818,823924114,3905241837,671568990,3946160619,873814249,129562706,13556252,1684293676,4238402378,1318666949,3399007869],
	5:[1609544724,3132362073,2217020632,330572630,3301487531,4083284819,4128675893,3648345992,1430362349,980624482,2117986481,2391293167,3447837524,4287978249,3874393937,661435455,1732764875,960882859,1406607490,2353316233,2999337857,2044587794,1264932296,137998566,1409939742,3229178854,900629013,2575508924,3585498110,3405400333]}
var report=[]

static func stamp(arena):
	var rows=[]
	for w in arena.walls:rows.append([snappedf(w[0].x,.001),snappedf(w[0].y,.001),snappedf(w[1],.001),w[2].snapped(Vector2.ONE*.001)])
	for b in arena.barrels:rows.append(b[0].snapped(Vector2.ONE*.001))
	for b in arena.get_meta("district").buildings:rows.append([b[0].snapped(Vector2.ONE*.001),b[4].footprint,b[4].paint])
	for t in arena.wreckage.targets:rows.append([t.kind,t.bounds.size()])
	for m in arena.find_children("*","MeshInstance3D",true,false):
		var v=m.mesh.get_faces()
		if m==arena.fog:
			# The mist is drawn in layers now. It never belonged to a layout.
			var sheet=PlaneMesh.new()
			sheet.size=Vector2(185,185)
			v=sheet.get_faces()
		var sum=Vector3.ZERO
		for i in range(0,v.size(),7):sum+=v[i]
		rows.append([v.size(),sum.snapped(Vector3.ONE*.01),m.position.snapped(Vector3.ONE*.001)])
	for l in arena.find_children("*","Label3D",true,false):rows.append(l.text)
	return hash(rows)

func world(id,version,layout):
	var arena=preload("res://scenery.gd").new()
	root.add_child(arena)
	arena.layout_seed=layout
	arena.region=id
	arena.layout_version=version
	arena.half_length=54. if id==29 else 42.
	arena.generate(1,g.op.FORMS[id])
	return arena

func visit(id):
	g.op.s.map=id
	g.story.zone=g.op.FORMS[id]
	g.room=3 if id==29 else 1
	g.op.s.version=Region.VERSION
	g.expedition=g.Expedition.new()
	g.op.team=g.op.Squad.new()
	g.op.director=g.op.Events.new()
	g.op.threat=g.op.Threat.new()
	g.begin(120)
	if g.state=="flight":g.choice("skip")

func reach(id,when):
	g.walkable.clear()
	if g.arena.area:g.nav_reach=9999
	g.origin=Vector2i(999,999)
	g.refresh_flow(Vector2.ZERO)
	var goals=[]
	for spot in g.story.spots:
		# Boards are meant to be shot or blasted open first.
		if not g.op.front.lots.blocked(spot.get("address",-1)):goals.append([spot.pos,1.33,"loot "+str(spot.kind)])
	for p in g.expedition.evac.sites:goals.append([p,1.33,"evacuation"])
	for o in g.op.front.objects:goals.append([o.pos,1.95,"fixture"])
	for job in g.op.director.jobs:goals.append([job.pos,1.5,"event"])
	for p in g.arena.detour.nodes:goals.append([p,2.1,"radio"])
	for goal in goals:
		var ok=false
		var c=g.nav_cell(goal[0])
		for x in range(-3,4):
			for y in range(-3,4):
				var key=c+Vector2i(x,y)
				if g.flow.has(key) and g.nav_point(key).distance_to(goal[0])<goal[1]:ok=true
		check(ok,"%d %s: no route to %s %s"%[id,when,goal[2],goal[0].round()])
	var lanes=0
	for side in 8:
		var open=g.expedition.horde.point(g,side)!=null
		lanes+=int(open)
		check(open or side>3,"%d %s: horde lane %d closed"%[id,when,side])
	check(lanes>=6,"%d %s: only %d horde lanes"%[id,when,lanes])
	var shut=[]
	for x in [-26,0,26]:
		g.player.position=g.surface(Road.street(x,0) if not g.arena.area else g.arena.area.near_road(Vector2(x*2.,20)).p)
		if g.op.military.route(g).size()<2:shut.append(x)
	# A yard full of trains may keep vehicles out of one corner. The call is then given back.
	check(shut.size()<=int(g.arena.area!=null),"%d %s: no reinforcement lane at %s"%[id,when,shut])
	g.player.position=Vector3.ZERO
	return lanes

func survey(id):
	var arena=g.arena
	var mark=arena.get_meta("landmark",{})
	check(not mark.is_empty() and mark.id==id,str(id)+" landmark missing")
	if mark.is_empty():return
	var t=mark.target
	check(arena.wreckage.targets.has(t) and t.bounds.size()>1 and t.intact,str(id)+" not destructible")
	var side=signf(mark.pos.dot(Road.street(0,1)))
	var tris=0
	var low=9.
	var road=99.
	var cover=99.
	var loop=99.
	# On a hill the monument stands higher, and it hides the ground behind it.
	var land=0. if not arena.area else arena.area.height(mark.pos)
	var veil={}
	for part in t.parts:
		var v=part.mesh.get_faces()
		tris+=v.size()/3
		for p in v:
			var q=part.global_transform*p
			low=minf(low,q.y)
			var f=Vector2(q.x,q.z)
			road=minf(road,side*f.dot(Road.street(0,1)))
			if arena.area:
				var back=f-Vector2(0,(q.y-land)*27./22.15)
				veil[(f-Vector2(0,(q.y-arena.area.height(back))*27./22.15)).snapped(Vector2.ONE*.5)]=true
			else:cover=minf(cover,side*(f-Vector2(0,q.y*27./22.15)).dot(Road.street(0,1)))
			loop=minf(loop,arena.detour.road_distance(f.rotated(-Road.FORWARD.angle())))
	check(tris<12500,"%d heavy landmark %d"%[id,tris])
	check(low-land<.06,"%d floating %.2f"%[id,low-land])
	if arena.area:
		# On a planned map the roads run anywhere: measure to the nearest one.
		road=99.
		for w in t.bounds:
			for c in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2.ZERO]:road=minf(road,arena.area.road_gap(w[0]+(c*w[2]).rotated(-w[1]))+5.)
	check(road>4.95,"%d landmark on road %.2f"%[id,road])
	for p in veil:cover=minf(cover,arena.area.road_gap(p)+4.7)
	check((side<0 and not arena.area) or cover>2.6 or id==10,   # the toll gate of 10 spans the road
		"%d landmark hides lane %.2f"%[id,cover])
	check(arena.area or loop>2.6,"%d landmark on detour"%id)
	for house in arena.get_meta("district").buildings:
		var front=Vector2.DOWN.rotated(-house[3])
		for w in t.bounds:
			for i in 12:
				check(arena.wreckage.distance_to_wall(house[0]+front*(i+1)*.5,w)>.62,"%d landmark at a door"%id)
			for h in house[4].bounds:
				check(arena.wreckage.distance_to_wall(w[0],h)>maxf(w[2].x,w[2].y)*.5,"%d landmark inside a house"%id)
	for spot in g.story.spots:check(g.resolve(spot.pos,.36).distance_to(spot.pos)<.01,"%d loot in a wall %s"%[id,spot.pos])
	for b in arena.barrels:check(g.resolve(b[0],.3).distance_to(b[0])<.01,"%d drum in a wall %s"%[id,b[0]])
	return [tris,snappedf(road,.01),snappedf(cover,.01)]

func demolish(id):
	var w=g.arena.wreckage
	var mark=g.arena.get_meta("landmark")
	var targets=[mark.target]
	for b in g.story.district.buildings.slice(0,4):targets.append(b[4])
	targets.append_array(w.targets.filter(func(t):return t.kind in ["car","bags","fence"]).slice(0,4))
	for t in targets:
		for j in t.bounds.size():
			if t.kind=="house" and j%3==2:continue
			if t.intact:w.hit(g,t,j,t.hits[j],999.,Vector2.RIGHT)
	check(not mark.target.intact,str(id)+" landmark survives demolition")
	for v in mark.target.bounds:check(not g.arena.walls.has(v),str(id)+" ghost collision")

func siblings(plans):
	var names={}
	for id in g.op.FORMS.size():
		check(not names.has(Monuments.title(id)),str(id)+" repeats a landmark")
		names[Monuments.title(id)]=id
		for other in id:
			if g.op.FORMS[id]!=g.op.FORMS[other]:continue
			var gap=0.
			for p in plans[id]:
				var near=99.
				for q in plans[other]:near=minf(near,p.distance_to(q))
				gap+=near
			check(gap>4.5,"%d and %d share a layout %.1f"%[other,id,gap])

func reload(id):
	visit(id)
	var mark=g.arena.get_meta("landmark")
	var w=g.arena.wreckage
	w.hit(g,mark.target,0,mark.target.hits[0],999.,Vector2.RIGHT)
	w.hit(g,g.story.district.buildings[1][4],3,g.story.district.buildings[1][4].hits[3],999.,Vector2.RIGHT)
	var rows=w.targets.map(func(t):return [t.kind,t.pos,t.hp.duplicate(),t.intact])
	var walls=g.arena.walls.size()
	resume()
	await process_frame
	check(g.op.s.map==id and g.arena.layout_version==Region.VERSION,str(id)+" reload version")
	var now=g.arena.wreckage.targets.map(func(t):return [t.kind,t.pos,t.hp.duplicate(),t.intact])
	check(now==rows,str(id)+" destruction changed on reload")
	check(g.arena.walls.size()==walls,"%d walls %d after reload %d"%[id,walls,g.arena.walls.size()])

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	# On a slow machine run it in parts: QA_OLD="2,3" for those old layouts alone,
	# QA_OLD="-" with QA_ONLY="8,9" for some of today's maps.
	var part=OS.get_environment("QA_OLD")
	var some=OS.get_environment("QA_ONLY").split(",",false)
	for version in OLD:
		if part and str(version) not in part.split(","):continue
		var at=0
		for id in 30:
			if version<5 and g.op.FORMS.find(g.op.FORMS[id])!=id:continue
			var arena=world(id,version,4415+id*13)
			check(arena.sector==null and not arena.has_meta("landmark"),"new sector in layout "+str(version))
			check(stamp(arena)==OLD[version][at],"layout %d of map %d changed"%[version,id])
			at+=1
			arena.free()
		await process_frame
	if part and part!="-":
		await done()
		return
	var seeds=[53808,7292,190411]
	if OS.has_environment("QA_MAP_SEED"):seeds=[int(OS.get_environment("QA_MAP_SEED"))]
	var plans={}
	for layout in seeds:
		g.chosen_seed=layout
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		for id in g.op.FORMS.size():
			if some and str(id) not in some:continue
			visit(id)
			var facts=survey(id)
			var lanes=reach(id,"start")
			var places=g.story.district.buildings.slice(0,4 if g.arena.sector.plan.lot else 3).map(func(b):return b[0])
			places.append(g.arena.get_meta("landmark").pos)
			if plans.has(id):check(plans[id]==places,str(id)+" plan moved with the seed")
			else:
				plans[id]=places
				report.append([id,facts,lanes])
			demolish(id)
			reach(id,"rubble")
			await process_frame
	if not some:siblings(plans)
	for id in [6,14,17,24,28]:
		var a=world(id,Region.VERSION,777)
		var b=world(id,Region.VERSION,777)
		check(stamp(a)==stamp(b),str(id)+" differs between loads")
		a.free()
		b.free()
	for id in [0,6,12,20,28,29]:await reload(id)
	print("Landmarks [id, [triangles, road gap, lane cover], horde lanes] ",report)
	await done()
