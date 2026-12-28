extends SceneTree
const District=preload("res://district.gd")
var game
var errors=[]
var regions=false
# The 33 regions are swept in two halves: regions.gd and regions_b.gd. QA_ONLY
# picks single ones from all of them.
var zones=range(17)
var map_id=-1
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(value,desc):
	if not value:errors.append(str(map_id, "/", game.story.zone," ",desc))

# The place in the world, and the one on the drawing to change it there.
func at(p):
	var area=game.arena.area
	return str(p.snapped(Vector2(.1,.1)))+(" plan "+str(area.back(p).snapped(Vector2(.1,.1))) if area else "")

# What stands around a point: the three nearest props and the walls that touch it.
func around(p):
	var list=game.arena.fixtures.map(func(v):return [snappedf(v[1].distance_to(p),.1),v[0]])
	list.sort_custom(func(a,b):return a[0]<b[0])
	var walls=(game.arena.area.walls(p) if game.arena.area else game.arena.walls).filter(func(w):
		var q=(p-w[0]).rotated(w[1]).abs()
		return q.x<w[2].x+.5 and q.y<w[2].y+.5)
	return " near %s walls %s"%[list.slice(0,3),walls.map(func(w):return [w[0].snapped(Vector2(.1,.1)),w[2].snapped(Vector2(.1,.1))])]

# Cells are .8 or 1 m apart, so four of them reach past every distance asked for.
func near(p,far):
	var c=game.nav_cell(p)
	for x in range(-4,5):
		for y in range(-4,5):
			if game.flow.has(c+Vector2i(x,y)) and game.nav_point(c+Vector2i(x,y)).distance_to(p)<far:return true
	return false

# A planned map: everything of use can be reached, and the outline has ways in.
func ground(area):
	check(area.plan.DISTRICTS.size()>=6,"districts")
	check(area.entries.size()>=8,"entrances")
	check(area.places.size()>=5,"caches %d"%area.places.size())
	check(area.works.size()==8,"field sites %d, missed %s"%[area.works.size(),area.missed.filter(func(v):return v[0]=="site")])
	for p in area.posts:check(near(p,2.1),"radio access")
	for p in area.entries:check(near(p,3.),"entrance walled in "+at(p))
	for d in area.plan.DISTRICTS:check(near(Vector2(d.at[0],d.at[1]),3.),"district cut off "+d.name)
	for v in area.plan.HALLS:check(near(Vector2(v[0],v[1]),2.),"hall shut "+str(v))
	# Two ways out: with any one road shut the gates stay joined.
	check(area.gates.size()>=3,"gates %d"%area.gates.size())
	for p in [Vector2.ZERO,area.start_point()]+area.posts:check(area.lanes(p).size()>=2,"one way out at "+str(p))
	var free=0
	for cell in game.walkable:
		if game.flow.has(cell):free+=1
	var spent=[]
	for reach in [56,9999]:
		game.nav_reach=reach
		for v in [[-78,1],[46,38],[0,0]]:
			game.origin=Vector2i(99999,0)
			var t=Time.get_ticks_usec()
			game.refresh_flow(area.to(Vector2(v[0],v[1])))
			spent.append((Time.get_ticks_usec()-t)/1000)
	print("Area: ",free," of ",game.walkable.size()," cells joined, ",game.arena.walls.size()," walls, flow ms ",spent," shut ",area.shut," lanes ",area.lanes(Vector2.ZERO).size()," dropped ",area.missed.size())
	check(free>game.walkable.size()*.93,"cut off ground %d of %d"%[game.walkable.size()-free,game.walkable.size()])

func lot(area,house):
	var gap=INF
	var cover=INF
	var push=Vector2.ZERO
	var lift=Vector2.ZERO
	var worst=Vector3.ZERO
	for part in [house[1],house[2],house[4].parts[2]]:
		var seen={}
		for v in part.mesh.get_faces():
			var pos=part.global_transform*v
			var key=Vector3i((pos*2.).round())
			if seen.has(key):continue
			seen[key]=true
			var foot=Vector2(pos.x,pos.z)
			var top=Vector2(pos.x,pos.z-pos.y*27./22.15)
			var a=area.near_road(foot)
			var b=area.near_road(top,2.5)
			if a.gap<gap:
				gap=a.gap
				push=a.p.direction_to(foot)*(.7-gap)
			cover=minf(cover,b.gap)
			# A roof right across the road: the farthest corner says how far to go back.
			var out=b.dir.orthogonal()
			if (house[0]-b.p).dot(out)<0.:out=-out
			var lack=b.half-2.3-(top-b.p).dot(out)
			if lack>lift.length():
				lift=out*lack
				worst=pos-Vector3(house[0].x,0,house[0].y)
	check(gap>.5,"house on a road %.1f at %s"%[gap,at(house[0])]+" move by "+str(area.back(push).snapped(Vector2(.1,.1))))
	check(cover>-2.6,"roof hides a road %.1f at %s"%[cover,at(house[0])]+" move by "+str(area.back(lift).snapped(Vector2(.1,.1)))+" corner "+str(worst.snapped(Vector3.ONE*.1))+" yaw %d size %s"%[rad_to_deg(house[3]),house[4].footprint])
	check(near(house[0]+Vector2.DOWN.rotated(-house[3])*house[4].footprint.y*4.4,1.5),"no way to the door at "+at(house[0]))
	check(area.room(house[0])>3.,"house over the outline "+at(house[0]))

# The dead start outside the picture, near enough, and from most sides.
func pressure():
	var horde=game.expedition.horde
	var home=game.player.position
	var open=game.flow.keys()
	var area=game.arena.area
	for v in ([[-78,1],[36,-57],[-77,-46],[37,24],[-60,50],[45,88],[104,-56],[108,22]] if area else [[-24,0],[0,0],[24,0]]):
		var stand=area.to(Vector2(v[0],v[1])) if area else District.street(v[0],0.)
		if area:
			# Behind shelves and crates are pockets of a cell or two nobody can enter.
			var best=INF
			var to=stand
			for c in open:
				var q=game.nav_point(c)
				if q.distance_squared_to(to)<best:
					best=q.distance_squared_to(to)
					stand=q
		game.player.position=game.surface(game.resolve(stand,.5))
		var me=game.flat(game.player)
		var ways=0
		for side in 8:
			var p=horde.point(game,side)
			if p==null:continue
			ways+=1
			var d=p-me
			check(d.length()<=34.01,"entrance too far %.0f"%d.length())
			check((absf(d.x)>game.framing()*.9 or absf(d.y)>game.framing()*.78) and d.length()>=20. or horde.hidden(game,p),"entrance on screen "+str(d.round()))
		check(ways>=5,"only %d open sides at %s, %s"%[ways,at(me),"on the way" if near(me,1.5) else "shut in"+around(me)])
	game.player.position=home
	game.refresh_flow(Vector2.ZERO)

func run():
	game.sound.settings(false,false)
	game.setting_fx=false
	if regions:
		game.launching=true
		game.chosen_seed=int(OS.get_environment("QA_MAP_SEED")) if OS.has_environment("QA_MAP_SEED") else 53808
	game.start(false,"expedition" if regions else "story")
	game.choice("skip")
	var normal=District.street(0,1)
	var total=0
	var interactions=0
	# QA_PLAN="11=res://area_x.gd" tries a draft in the place of a region
	for pair in OS.get_environment("QA_PLAN").split(",",false):load("res://area.gd").swap[int(pair.get_slice("=",0))]=pair.get_slice("=",1)
	if regions and OS.has_environment("QA_ONLY"):zones=Array(OS.get_environment("QA_ONLY").split(",")).map(func(v):return int(v))
	for zone in zones:
		if regions:
			map_id=zone
			game.op.s.map=zone
			game.story.zone=game.op.FORMS[zone]
			game.room=3 if zone==29 else 1
			game.expedition=game.Expedition.new()
			game.op.team=game.op.Squad.new()
			game.op.director=game.op.Events.new()
			game.op.threat=game.op.Threat.new()
			game.begin(120)
		elif zone<12:
			game.story.zone=zone
			game.begin(120)
		elif zone<16:
			game.story_mode=false
			game.mode="classic"
			game.room=[1,3,4,7][zone-12]
			game.begin(120)
		else:game.start(false,"range")
		var sites=game.arena.get_meta("district")
		var area=game.arena.area
		if area:game.nav_reach=9999
		game.origin=Vector2i(99999,0)
		game.refresh_flow(Vector2.ZERO)
		if regions:
			check(sites.buildings.size()>=(12 if area else 10),"lot count %d"%sites.buildings.size())
			var loop=game.arena.detour
			check(loop.active,"detour")
			for lot in game.op.front.lots.list:
				check(game.flow.has(game.nav_cell(game.resolve(lot.porch,.41))),"no way to a boarded door at "+str(lot.porch.round()))
				if lot.wall:game.op.front.lots.hit(game,lot,999.,Vector2.UP)
			game.refresh_flow(Vector2.ZERO)
			for point in loop.nodes if not area else []:
				var access=point+District.street(0.,loop.side*1.22)
				check(game.flow.has(game.nav_cell(access)),"radio access")
			if area:ground(area)
			for i in range(1,loop.route.size()) if not area else []:
				var a=loop.route[i-1]
				var b=loop.route[i]
				for j in ceili(a.distance_to(b)*2.):
					var sample=a.move_toward(b,j*.5)
					check(game.resolve(sample,1.29).distance_to(sample)<.01,"lane "+str(sample))
			for p in game.expedition.evac.sites:check(game.flow.has(game.nav_cell(p)),"evacuation access")
			if area:pressure()
			for obj in game.op.front.objects:
				check(near(obj.pos,1.95),"out of reach "+str(obj.kind))
			for event in game.op.director.jobs:check(near(event.pos,1.2),"radio objective %s %s"%[event.kind,at(event.pos)+around(event.pos)])
		for house in sites.buildings:
			total+=1
			var p=house[0]
			check(house[4].bounds.size()==14,"missing wall sections")
			if area:lot(area,house)
			for part in [house[1],house[2],house[4].parts[2]] if not area else []:
				var bypass_min=100.
				var bypass_projected=100.
				var min_dist=100.
				var projected=100.
				for v in part.mesh.get_faces():
					var pos=part.global_transform*v
					var ground=Vector2(pos.x,pos.z)
					if regions:
						var branch=game.arena.detour
						var local=ground.rotated(-District.FORWARD.angle())
						var image_point=local-Vector2(0,pos.y*27./22.15).rotated(-District.FORWARD.angle())
						if local.y*branch.side>4.:bypass_min=minf(bypass_min,branch.road_distance(local))
						if image_point.y*branch.side>4.:bypass_projected=minf(bypass_projected,branch.road_distance(image_point))
					min_dist=minf(min_dist,absf(ground.dot(normal)))
					projected=minf(projected,absf((ground-Vector2(0,pos.y*27./22.15)).dot(normal)))
				check(bypass_min>2.81,"building near bypass "+str(bypass_min))
				check(bypass_projected>1.82,"roof over bypass "+str(bypass_projected))
				check(min_dist>6.95,"mesh on road "+str(min_dist))
				check(projected>4.73,"roof covering lane "+str(projected))
			var front=Vector2.DOWN.rotated(-house[3])
			check(area or front.dot(normal)*p.dot(normal)<-9.7,"entrance faces away")
			for x in [-4,4] if not area else []:
				for y in [-3.3,4.2]:
					var corner=p+Vector2(x,y).rotated(-house[3])
					check(absf(corner.dot(normal))>District.HALF_ROAD+1,"building in road")
			for i in 12:
				var door=p+front*i*.5
				check(door.distance_to(game.resolve(door,.41))<.001,"blocked entrance "+at(door)+around(door))
				for drum in game.arena.barrels:
					check(door.distance_to(drum[0])>1.12,"drum at entrance "+at(drum[0]))
		if not regions and zone>=12:
			await process_frame
			continue
		for spot in game.story.spots:
			interactions+=1
			var p=spot.pos
			check(game.resolve(p,.36).distance_to(p)<.01,"blocked loot "+at(p)+around(p))
			check(near(p,1.33),"no route to "+at(p)+around(p))
		await process_frame
	print("Checked regions %s, "%[zones] if regions else "Checked 12 story sectors, 4 arcade stations, range, ",total," facades, ",interactions," points. Issues ",errors)
	game.sound.settings(false,false)
	await create_timer(.4).timeout
	quit(0 if errors.is_empty() else 1)
