extends SceneTree
# Film strips of the hero's whole-body moves, one move per row.
const Actor=preload("res://actor.gd")
const W=preload("res://wardrobe.gd")
const P=preload("res://poses.gd")
const FRAMES=8

func _initialize():run()

func run():
	await process_frame
	var rows=OS.get_environment("QA_ROWS").split(",",false)
	if rows.is_empty():rows=PackedStringArray(["throw","smash","slash","mend","open","rise","leap","roll"])
	var cell=int(OS.get_environment("QA_CELL")) if OS.get_environment("QA_CELL") else 190
	var span=3.3
	var view=SubViewport.new()
	view.size=Vector2i(cell*FRAMES,cell*rows.size())
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world=Node3D.new()
	view.add_child(world)
	var camera=Camera3D.new()
	world.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=span*rows.size()
	camera.far=300.
	camera.position=Vector3(0,60,60/.852)
	camera.look_at(Vector3.ZERO)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("4b4a50")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("8597a3")
	env.ambient_light_energy=.5
	camera.environment=env
	var sun=DirectionalLight3D.new()
	world.add_child(sun)
	sun.look_at(Vector3(.73,-.87,-.83))
	sun.light_energy=.7
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=200
	var tilt=sin(atan2(60.,60./.852))
	for r in rows.size():
		var id=rows[r]
		var long={"leap":.37,"roll":.37,"run":.52,"limp":.52,"idle":8.}.get(id,P.LENGTH.get(id,0.) if P.LENGTH.has(id) else 1.6)
		for i in FRAMES:
			var a=Actor.new()
			world.add_child(a)
			a.create(0)
			W.outfit(a,"j2")
			a.position=Vector3((i-(FRAMES-1)*.5)*span,0,(r-(rows.size()-1)*.5)*span/tilt+1.2)
			a.rotation.y=.5
			for k in 20:a.animate(.016,3. if id in ["run","limp"] else 0.,0.)
			if id=="limp":a.limp=1.
			if P.LENGTH.has(id):P.play(a,id,{"throw":"ball","smash":"hammer","slash":"saw","spray":"spray","mend":"needle"}.get(id,""))
			elif id in ["leap","roll"]:a.start_roll(Vector2(.5,.85),id=="leap")
			elif id.begins_with("die"):P.fall(a,int(id.right(1)))
			var n=maxi(1,int(long*(i+.4)/FRAMES/.0125))
			for k in n:a.animate(.0125,3. if id in ["run","limp"] else 0.,0.)
	var floor_mesh=MeshInstance3D.new()
	floor_mesh.mesh=PlaneMesh.new()
	floor_mesh.mesh.size=Vector2(200,200)
	floor_mesh.material_override=StandardMaterial3D.new()
	floor_mesh.material_override.albedo_color=env.background_color
	world.add_child(floor_mesh)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(OS.get_environment("QA_OUT"))
	print("PASS []")
	quit()
