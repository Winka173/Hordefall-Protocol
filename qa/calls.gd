extends "perf.gd"
# Draw calls of the play view all over a map, the worst places first, and what
# they are made of. Needs a window (hidden desktop).
#   QA_ONLY="7,30"   maps      QA_GAP=22   metres between the places
#   QA_TOP=4         places taken apart      QA_FRAME=4   the large plan of 29
#   QA_AT="10,20;-4,8"   only these places     QA_SHOT=name   pictures of the worst
func names():
	var out={}
	for t in g.arena.wreckage.targets:
		for i in t.parts.size():out[t.parts[i]]=str(t.kind)+(" "+str(i) if t.kind=="house" else "")
	for b in g.arena.barrels:out[b[1]]="drum"
	return out

func label(n,known):
	var q=n
	while q and q!=g.arena:
		if known.has(q):return known[q]+("" if q==n else " > "+n.get_class())
		q=q.get_parent()
	if q==null:
		q=n
		while q.get_parent() and q.get_parent()!=g and q.get_parent()!=g.level:q=q.get_parent()
		return "game: "+(q.get_script().resource_path.get_file() if q.get_script() else q.get_class())+" "+n.get_class()
	if n is MultiMeshInstance3D:return "many"
	if n.get_parent()==g.arena and n is MeshInstance3D and n.mesh:
		var m=n.get_active_material(0)
		for k in Geo.Paint.cache:
			if Geo.Paint.cache[k]==m:return "square %s"%k
		return "single "+(m.resource_path.get_file() if m and m.resource_path else str(m.get_class() if m else null)+(" "+m.shader.resource_path.get_file() if m is ShaderMaterial else ""))
	q=n
	while q.get_parent()!=g.arena:q=q.get_parent()
	return "in "+(q.get_script().resource_path.get_file() if q.get_script() else q.get_class())+" "+n.get_class()

func pieces():
	var known=names()
	var out={}
	var planes=g.camera.get_frustum()
	for n in g.find_children("*","GeometryInstance3D",true,false):
		if not n.is_visible_in_tree():continue
		var box=n.global_transform*n.get_aabb()
		if planes.any(func(p):return p.distance_to(box.get_support(-p.normal))>0.):continue
		var k=label(n,known)
		if n.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:k+=" (no shadow)"
		out[k]=out.get(k,0)+1
	var rows=out.keys()
	rows.sort_custom(func(a,b):return out[a]>out[b])
	return rows.map(func(k):return "%d %s"%[out[k],k])

func calls():return info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	for id in option("QA_ONLY","7").split(","):
		id=int(id)
		g.op.s.frame=int(option("QA_FRAME","3"))
		visit(id)
		g.op.director.withdraw(g)
		for z in g.enemies:z.queue_free()
		g.enemies.clear()
		var spots=[]
		if OS.has_environment("QA_AT"):
			for v in OS.get_environment("QA_AT").split(";"):spots.append(Vector2(float(v.split(",")[0]),float(v.split(",")[1])))
		else:
			var far=float(option("QA_GAP","22"))
			for r in g.arena.area.roads:
				for p in r.points:
					if g.arena.area.inside(p) and spots.all(func(q):return q.distance_to(p)>far):spots.append(p)
		var rows=[]
		for p in spots:
			settle(p)
			for i in 3:await process_frame
			rows.append([calls(),p,info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000])
		rows.sort_custom(func(a,b):return a[0]>b[0])
		var over=rows.filter(func(r):return r[0]>160).size()
		print("CALLS map ",id," places ",rows.size()," over 160: ",over," median ",rows[rows.size()/2][0]," worst ",rows.slice(0,10).map(func(r):return "%d at %d,%d (%dk)"%[r[0],r[1].x,r[1].y,r[2]]))
		for r in rows.slice(0,int(option("QA_TOP","3"))):
			settle(r[1])
			for i in 3:await process_frame
			var all=calls()
			g.arena.sun.shadow_enabled=false
			for i in 2:await process_frame
			var plain=calls()
			g.arena.sun.shadow_enabled=true
			print("   at %d,%d: %d calls, %d without shadows: "%[r[1].x,r[1].y,all,plain],", ".join(pieces().slice(0,30)))
			if OS.has_environment("QA_SHOT"):
				await picture(id,rows.find(r))
	await done()
