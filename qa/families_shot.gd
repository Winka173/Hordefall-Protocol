extends SceneTree
# Contact sheet of the drowned, the fused and their Alphas beside the pilot.
# QA_IDS=80,81,b40  QA_POSE=0..1 through a windup  QA_TURN=degrees  QA_OUT=file
# QA_BAKE=1 writes the codex portraits instead.
const Actor=preload("res://actor.gd")
const Breed=preload("res://breed_rig.gd")
func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func model(id):
	var z=Actor.new()
	root.add_child(z)
	if id.begins_with("b"):
		var n=int(id.substr(1))
		z.create(7)
		z.alpha(3)
		preload("res://alpha_rig.gd").attach(z,n)
		z.set_meta("boss",n)
	elif int(id)<80:
		var body=preload("res://threat.gd").BODIES[int(id)]
		z.create(body[0])
		if body[1]:z.costume(body[1])
	else:
		z.create(preload("res://threat.gd").BODIES[int(id)][0])
		Breed.dress(z,int(id))
	z.animate(0.,0.,0.)
	if id.begins_with("b4"):load("res://titan_rig.gd").pose(z,float(option("QA_POSE","0")),option("QA_CAST",""))
	return z

func _initialize():
	run.call_deferred()

func run():
	var cell=int(option("QA_CELL","460"))
	var view=SubViewport.new()
	view.size=Vector2i(cell,cell)
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.own_world_3d=true
	root.add_child(view)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("3a3731") if not OS.has_environment("QA_BAKE") else Color("161b20")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("8f97a6")
	env.environment.ambient_light_energy=.5
	env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	view.add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-48,-38,0)
	sun.light_color=Color("ffd9a8")
	sun.light_energy=1.05
	sun.shadow_enabled=true
	view.add_child(sun)
	var back=DirectionalLight3D.new()
	back.rotation_degrees=Vector3(-20,150,0)
	back.light_color=Color("7fa0d8")
	back.light_energy=.55
	view.add_child(back)
	var floor_mesh=MeshInstance3D.new()
	floor_mesh.mesh=PlaneMesh.new()
	floor_mesh.mesh.size=Vector2(30,30)
	floor_mesh.material_override=StandardMaterial3D.new()
	floor_mesh.material_override.albedo_color=Color("6b5f4c") if not OS.has_environment("QA_BAKE") else Color("4a4236")
	floor_mesh.visible=not OS.has_environment("QA_BAKE")
	view.add_child(floor_mesh)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	var ids=Array(option("QA_IDS","80,81,82,83,84,85,86,87,88,89").split(","))
	var turns=Array(option("QA_TURN","28").split(",")).map(func(v):return float(v))
	var shots=[]
	var bake=OS.has_environment("QA_BAKE")
	for id in ids:
		for turn in turns:
			var z=model(id)
			z.reparent(view)
			var big=id.begins_with("b")
			z.position=Vector3(.45 if not bake else 0.,0,0)
			z.rotation_degrees.y=turn
			if id.to_int()>=80 and not big:
				var t=float(option("QA_POSE","0"))
				if t>0.:z.set_meta("breed",{"cast":option("QA_CAST","jet"),"time":1.-t,"duration":1.})
				for i in 30:z.animate(.03,float(option("QA_SPEED","0")),0.)
			var pilot
			if not bake:
				pilot=Actor.new()
				view.add_child(pilot)
				pilot.create(0)
				pilot.position=Vector3(-1.25 if not big else -2.1,0,.2)
				pilot.rotation_degrees.y=turn
				pilot.animate(0.,0.,0.)
			cam.position=Vector3(0,15,18) if not bake else Vector3(0,9,18)
			cam.look_at(Vector3(0,(1.75 if big else 1.05)+.05,0))
			cam.size=(5.4 if big else 3.5) if not bake else (4.9 if big else 2.95)
			if bake:
				# A bust like the painted sheets.
				var head=z.head.global_position+Vector3(0,.02,0)
				var wide={"81":1.75,"82":2.1,"84":1.75,"85":2.,"87":2.1,"b40":3.1,"b41":3.7,"b42":3.5,"b43":3.2}.get(id,1.55)
				head.y-=wide*.12
				cam.position=head+Vector3(0,3.2,18)
				cam.look_at(head)
				cam.size=wide
			for i in 3:await process_frame
			await RenderingServer.frame_post_draw
			var img=view.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
			var count=0
			for n in z.find_children("*","MeshInstance3D",true,false):
				if n.mesh and n.is_visible_in_tree():count+=n.mesh.surface_get_array_len(0)
			print(id," parts ",z.find_children("*","MeshInstance3D",true,false).size()," vertices ",count)
			z.queue_free()
			if pilot:pilot.queue_free()
	var columns=int(option("QA_COLUMNS","5"))
	var sheet=Image.create(cell*columns,cell*(4 if bake else ceili(float(shots.size())/columns)),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,cell,cell),Vector2i(i%columns*cell,i/columns*cell))
	var path=option("QA_OUT",ProjectSettings.globalize_path("res://../qa/families-sheet.png"))
	if path.ends_with(".jpg"):sheet.save_jpg(path,.9)
	else:sheet.save_png(path)
	print("PASS []")
	quit()
