extends SceneTree
# The ground of a planned map follows the size of its plan. Dry Dock and Black
# Pine keep their sheets to the byte, a plan stretched by half gets larger ones
# at the same fineness. In a window it also writes qa/big-sheet.png.
const Area=preload("res://area.gd")
class Wide extends "res://area.gd":
	var times=1.5
	func start(a):
		arena=a
		id=-12
		plan=load(PLANS[12]).new()
		for key in ["LAND","FORD","BRIDGES","WATER","ROADS","DISTRICTS","GROUND","START","CRATES","ENTRIES","POSTS","EVACS","HOLES","SHUT","BLOCKS"]:
			plan.set(key,grow(plan.get(key)))
		rng.seed=1
		lay()
		drawing=bounds
		sheets()
		plan.turn()
		lay()
		link()
		close()
	func grow(v):
		if v is Dictionary:
			var out=v.duplicate()
			for k in ["poly","at"]:
				if v.has(k):out[k]=grow(v[k])
			return out
		if not v is Array:return v
		if v.size()==2 and not v[0] is Array and not v[1] is Array and not v[0] is String:return [v[0]*times,v[1]*times]
		return v.map(func(q):return grow(q))
# The quick lookups give what a plain search over everything gives.
func lookups(a):
	var off=[]
	var dice=RandomNumberGenerator.new()
	dice.seed=5
	for k in 4000:
		var p=Vector2(dice.randf_range(-190,190),dice.randf_range(-190,190))
		for least in [0.,2.5]:
			var gap=INF
			var dir
			for r in a.roads:
				if r.half<least:continue
				for i in r.points.size()-1:
					var d=Geometry2D.get_closest_point_to_segment(p,r.points[i],r.points[i+1]).distance_to(p)-r.half
					if d<gap:
						gap=d
						dir=r.points[i].direction_to(r.points[i+1])
			var got=a.near_road(p,least)
			if got.gap!=gap or got.dir!=dir:off.append(["road",a.id,p,got.gap,gap])
		var home=a.plan.DISTRICTS[0]
		for d in a.plan.DISTRICTS:
			if d.has("poly") and Geometry2D.is_point_in_polygon(p,PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1])))):home=d
		if not is_same(home,a.district(p)):off.append(["district",a.id,p])
	return off.slice(0,4)

func _initialize():run.call_deferred()
func run():
	var bad=[]
	for id in [8,12]:
		var a=Area.new()
		a.id=id
		a.plan=load(Area.PLANS[id]).new()
		a.lay()
		a.drawing=a.bounds
		a.sheets()
		print("SHEET map ",id," ",a.sheet," ",a.size," ",a.sheet_file()," limit ",a.limit)
		if a.sheet!=Area.SHEET or a.size!=Vector2i(440,420) or a.limit!=180.:bad.append(id)
		# Read back, then painted anew: the same bytes either way.
		var kept=[Area.made[id][0],Area.made[id][1].get_data(),Area.made[id][2].get_data()]
		DirAccess.remove_absolute(a.sheet_file())
		Area.made.erase(id)
		a.sheets()
		if kept!=[Area.made[id][0],Area.made[id][1].get_data(),Area.made[id][2].get_data()]:bad.append(["sheets differ",id])
		a.plan.turn()
		a.lay()
		bad.append_array(lookups(a))
	var w=Wide.new()
	var arena=preload("res://scenery.gd").new()
	root.add_child(arena)
	var t=Time.get_ticks_msec()
	w.start(arena)
	print("SHEET wide ",w.drawing," ",w.sheet," ",w.size," zones ",w.made[-12][2].get_size()," limit ",w.limit," ms ",Time.get_ticks_msec()-t)
	# The same spot, painted at the same fineness, near the edge of the plan.
	for r in w.roads:
		for e in [r.points[0],r.points[r.points.size()-1]]:
			if e.abs().x<w.sheet.x*.5 and e.abs().y<w.sheet.y*.5 and not w.laid(w.to(e)):bad.append(["road end not painted",r.name,e])
	arena.area=w
	arena.region=12
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://ground.gdshader")
	arena.ground_material=mat
	var ground=Node3D.new()
	arena.add_child(ground)
	t=Time.get_ticks_msec()
	arena.terrain.spread(ground,mat,w)
	w.paint()
	print("SHEET terrain ",arena.terrain.wide,"x",arena.terrain.deep," tiles ",ground.get_child_count()," ms ",Time.get_ticks_msec()-t)
	var far=w.to(w.drawing.end*.96)
	arena.terrain.impact(far,2.)
	if arena.terrain.height(far)>-.1:bad.append("no crater at the far corner")
	if DisplayServer.get_name()!="headless":
		var noise=FastNoiseLite.new()
		noise.frequency=.5
		mat.set_shader_parameter("grain",ImageTexture.create_from_image(noise.get_seamless_image(256,256)))
		mat.set_shader_parameter("painted",true)
		mat.set_shader_parameter("soil_sheet",preload("res://art/wilds.jpg"))
		arena.terrain.flush()
		var sun=DirectionalLight3D.new()
		arena.add_child(sun)
		sun.look_at(Vector3(.73,-.87,-.83))
		var cam=Camera3D.new()
		arena.add_child(cam)
		cam.projection=Camera3D.PROJECTION_ORTHOGONAL
		cam.far=500
		cam.size=w.drawing.size.y+40.
		cam.position=Vector3(0,200,0)
		cam.rotation.x=-PI*.5
		for i in 4:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../qa/big-sheet.png")
	print("FAIL " if bad else "PASS ",bad)
	quit(int(not bad.is_empty()))
