extends "landmarks.gd"
# Load time and frame cost of given maps, for comparing before and after.
#   QA_ONLY="12,8"      maps (default 12)
#   QA_WHAT="load,entry,frame,horde"   parts to run (default all)
#   QA_SEEDS="4415,9021"   one build each
#   QA_LOW="0,1"        full and low picture setting
#   QA_FOES=25          foes in the horde part
#   QA_SHOT=name        also writes qa/perf-<name>-<map>-<n>.png of every stop
#   QA_FRAMES=90        frames per stop
#   QA_BOTH=1           builds twice as the game does and once on worker threads,
#                       and compares every wall and vertex of the three
# Times of different runs on a busy machine do not compare. Draw calls,
# triangles and node counts do.
var seen={}
var parts_of={}
const Geo=preload("res://geometry.gd")
func option(key,other):return OS.get_environment(key) if OS.has_environment(key) else other

func world(id,version,layout):
	var arena=preload("res://scenery.gd").new()
	root.add_child(arena)
	arena.layout_seed=layout
	arena.region=id
	arena.layout_version=version
	arena.half_length=54. if id==29 else 42.
	if g.Area.known(id,99):arena.area=g.Area.new()
	Geo.laps={}
	Geo.lapped=Time.get_ticks_usec()
	arena.generate(1,g.op.FORMS[id])
	Geo.lap("end")
	return arena

# Walls, drums, places and every vertex, normal and colour.
func whole(arena):
	var rows=[arena.walls,arena.barrels.map(func(b):return b[0]),arena.wreckage.targets.map(func(t):return [t.kind,t.pos,t.bounds])]
	for m in arena.find_children("*","MeshInstance3D",true,false):
		rows.append([m.position,m.rotation,m.scale])
		if m.mesh is ArrayMesh:
			for k in m.mesh.get_surface_count():rows.append(m.mesh.surface_get_arrays(k))
	var key=[arena.region,arena.layout_seed]
	if parts_of.has(key):
		var old=parts_of[key]
		var odd=[]
		for i in mini(old.size(),rows.size()):
			if old[i]!=hash(rows[i]):odd.append(i)
		if odd:print("   differing parts ",odd.size()," of ",rows.size(),": ",odd.slice(0,12))
	parts_of[key]=rows.map(func(r):return hash(r))
	return hash(parts_of[key])

func at(list,share):
	list=list.duplicate()
	list.sort()
	return list[mini(list.size()-1,int(list.size()*share))]

func loads(id,threads=true):
	Geo.threads=threads
	var totals=[]
	var phases={}
	var rows=[]
	var prints=[]
	for v in option("QA_SEEDS","4415,9021").split(","):
		var t=Time.get_ticks_usec()
		var arena=world(id,Region.VERSION,int(v))
		totals.append((Time.get_ticks_usec()-t)*.001)
		for key in Geo.laps:
			if not phases.has(key):phases[key]=[]
			phases[key].append(Geo.laps[key]*.001)
		Geo.laps=null
		var tris=0
		var meshes=arena.find_children("*","MeshInstance3D",true,false)
		for m in meshes:
			if m.mesh is ArrayMesh:
				for s in m.mesh.get_surface_count():tris+=m.mesh.surface_get_array_len(s)/3
		rows.append("%d nodes, %d ktris, %d walls, print %d"%[meshes.size(),tris/1000,arena.walls.size(),whole(arena)])
		prints.append(rows.back())
		arena.free()
		await process_frame
	print("LOAD map ",id," threads ",int(threads)," ms ",totals.map(func(x):return roundi(x))," ",rows)
	for key in phases:print("   %-34s %s"%[key,str(phases[key].map(func(x):return snappedf(x,.1)))])
	if seen.has(id):check(seen[id]==prints,"map %d differs from the build before it"%id)
	seen[id]=prints

# The whole way from the button to the first frame.
func entry(id):
	var out=[]
	for k in 3:
		g.run_seed=4415+k*977
		var t=Time.get_ticks_usec()
		visit(id)
		out.append(roundi((Time.get_ticks_usec()-t)*.001))
		await process_frame
		out.append(roundi((Time.get_ticks_usec()-t)*.001))
	print("ENTRY map ",id," begin() and first frame, ms ",out)

func stops(id):
	if not g.arena.area:return [0,14,-14,28,-28].map(func(x):return Road.street(x,1.))
	var out=[g.arena.area.start_point()]
	for d in g.arena.area.plan.DISTRICTS:
		var near=g.arena.area.near_road(Vector2(d.at[0],d.at[1]),2.)
		if out.all(func(v):return v.distance_to(near.p)>20.):out.append(near.p)
		if out.size()==6:break
	return out

func settle(p):
	g.player.position=g.surface(g.resolve(p,.42))
	g.track(0)
	g.camera.position=g.camera.position
	for i in 40:g.track(.1)

func measure(count,play):
	var spans=[]
	var ticks=[]
	var last=0
	for i in count+8:
		var t=Time.get_ticks_usec()
		if play:
			g.player.health=120.
			g.state="play"
			g.tick(1./60.)
			g.player.health=120.
		if i>=8:ticks.append((Time.get_ticks_usec()-t)*.001)
		await process_frame
		var now=Time.get_ticks_usec()
		if i>=8:spans.append((now-last)*.001)
		last=now
	return [spans,ticks]

func info(kind):return RenderingServer.get_rendering_info(kind)
func setting(low):
	g.reduced=low
	g.apply_options()
	Engine.max_fps=0

func frames(id,low):
	setting(low)
	visit(id)
	g.op.director.withdraw(g)
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	var n=0
	var rows=[]
	var spans=[]
	for p in stops(id):
		settle(p)
		var m=await measure(int(option("QA_FRAMES","90")),false)
		spans.append_array(m[0])
		rows.append([info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000])
		if OS.has_environment("QA_SHOT"):await picture(id,n)
		n+=1
	print("FRAME map ",id," low ",int(low)," standing: draw calls ",rows.map(func(r):return r[0])," ktris ",rows.map(func(r):return r[1])," frame ms median %.2f p95 %.2f"%[at(spans,.5),at(spans,.95)])

func picture(id,n):
	g.hud.visible=true
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../qa/perf-%s-%d-%d.png"%[option("QA_SHOT",""),id,n])

func horde(id,low):
	setting(low)
	g.run_seed=4415
	visit(id)
	g.op.director.withdraw(g)
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	var home=g.arena.area.start_point() if g.arena.area else Vector2.ZERO
	settle(home)
	seed(7)
	var count=int(option("QA_FOES","25"))
	for i in count:
		var p=home+Vector2.from_angle(i*2.4)*(5.+i%5*1.3)
		g.op.threat.spawn(g,g.resolve(p,.47),0,false,i%9)
	for z in g.enemies:z.health=99999
	var m=await measure(int(option("QA_FRAMES","90"))*3,true)
	print("HORDE map ",id," low ",int(low)," foes ",g.enemies.size()," draw calls ",info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," ktris ",info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000," frame ms median %.2f p95 %.2f, tick() median %.2f p95 %.2f"%[at(m[0],.5),at(m[0],.95),at(m[1],.5),at(m[1],.95)])
	if OS.has_environment("QA_SHOT"):await picture(id,99+int(low))

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=false
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var what=option("QA_WHAT","load,entry,frame,horde").split(",")
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in option("QA_ONLY","12").split(","):
		id=int(id)
		if "load" in what:
			await loads(id,false)
			if OS.has_environment("QA_BOTH"):
				# Twice without threads first: that must agree before threads can be blamed.
				await loads(id,false)
				await loads(id,true)
				Geo.threads=false
		if "entry" in what:await entry(id)
		for low in option("QA_LOW","0,1").split(","):
			if "frame" in what:await frames(id,low=="1")
			if "horde" in what:await horde(id,low=="1")
	setting(false)
	await done()
