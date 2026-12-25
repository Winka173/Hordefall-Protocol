extends SceneTree
# Contact sheets of the yard scenes (area_yards_sets.gd), nine to a picture at
# the play camera. QA_N is the version, QA_NIGHT=1 the light, QA_NAMES="pool,grill"
# a choice. Writes QA_NAME-<n>.png to QA_DIR.
func option(name,other):return OS.get_environment(name) if OS.has_environment(name) else other
func _initialize():run.call_deferred()

func run():
	var arena=load("res://scenery.gd").new()
	root.add_child(arena)
	arena.layout_seed=53808
	arena.region=26
	arena.layout_version=6
	arena.area=load("res://area.gd").new()
	arena.generate(1,2)
	var Sets=load("res://area_yards_sets.gd")
	var b=load("res://area_build.gd").new(arena.area)
	var names=option("QA_NAMES",",".join(Sets.SIZE.keys())).split(",")
	var units=[]
	var at=func(i):return Vector2(600+(i%9%3)*10.8+(i/9)*60,(i%9/3)*8.6)
	for i in names.size():
		var before=arena.walls.size()
		Sets.draw(names[i],b,at.call(i),0.,int(option("QA_N","0")),option("QA_BURNT","")!="",units)
		var size=Sets.SIZE[names[i]]
		# Nothing may stick out of the room it was given.
		for w in arena.walls.slice(before):
			var q=(w[0]-at.call(i)).abs()
			if q.x>size[0]+.7 or q.y>size[1]+.7:print("wide: ",names[i]," ",q)
	b.finish()
	arena.stock=null
	var floor_=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(1200,200)
	var coat=StandardMaterial3D.new()
	coat.albedo_color=Color(option("QA_FLOOR","77755f"))
	floor_.material_override=coat
	floor_.position=Vector3(900,-.005,0)
	arena.add_child(floor_)
	arena.fog.visible=false
	if option("QA_NIGHT","")!="":
		arena.night=true
		arena.lighting()
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=20.
	cam.far=300.
	cam.current=true
	for k in ceili(names.size()/9.):
		print(k,": ",names.slice(k*9,k*9+9))
		var p=Vector3(610.8+k*60,0,8.6)
		cam.position=p+Vector3(0,23,27)
		cam.look_at(p)
		for i in 3:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(option("QA_DIR",".").path_join("%s-%d.png"%[option("QA_NAME","yards"),k]))
	quit()
