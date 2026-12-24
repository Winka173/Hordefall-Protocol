extends SceneTree
# Contact sheets of the vehicle models without loading a level.
# QA_KINDS picks models, QA_STATES the states, QA_TURN the camera angle.
const Garage=preload("res://garage.gd")
func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func _initialize():run.call_deferred()

func run():
	var stage=Node3D.new()
	root.add_child(stage)
	var sun=DirectionalLight3D.new()
	stage.add_child(sun)
	sun.look_at(Vector3(-.55,-.8,-.62))
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=60
	sun.light_color=Color("f6d3ac")
	sun.light_energy=.55
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("55504e")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("8b9aa6")
	env.environment.ambient_light_energy=.52
	stage.add_child(env)
	var floor=MeshInstance3D.new()
	floor.mesh=PlaneMesh.new()
	floor.mesh.size=Vector2(80,80)
	floor.position.y=-.01
	floor.material_override=StandardMaterial3D.new()
	floor.material_override.albedo_color=Color("5b5552")
	stage.add_child(floor)
	var cam=Camera3D.new()
	stage.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var kinds=option("QA_KINDS",",".join(Garage.FOOT.keys())).split(",")
	var states=Array(option("QA_STATES","0,1,2,3").split(",")).map(func(v):return int(v))
	var columns=int(option("QA_COLUMNS","8"))
	var turn=float(option("QA_TURN","-.7"))
	var cell=int(option("QA_CELL","400"))
	var bare=OS.has_environment("QA_BARE")
	var shots=[]
	var rng=RandomNumberGenerator.new()
	rng.seed=11
	# "arrivals" draws the machines of reinforcement.gd instead.
	if kinds[0]=="arrivals":
		for kind in ["army","apc","tank","medic","howitzer","crawler","recon","combat","plane"]:
			var node
			if kind=="plane":
				node=Garage.detail_plane(preload("res://airbase.gd").aircraft(true)).build(stage,Garage.Geo.Paint.AIRCRAFT)
				preload("res://airbase.gd").propellers(node)
			else:node=Garage.arrival(stage,kind,"cfc7ae" if kind=="medic" else ("8fa09a" if kind=="recon" else "5f6646"),"b0402c")
			node.rotation.y=turn
			cam.size={"crawler":3.,"recon":3.2,"combat":3.2,"plane":10.,"medic":5.6}.get(kind,7.4)
			cam.position=Vector3(0,.7,0)+Vector3(0,23,27)
			cam.look_at(Vector3(0,.9 if kind!="plane" else 1.6,0))
			for i in 3:await process_frame
			await RenderingServer.frame_post_draw
			var frame=root.get_texture().get_image()
			frame.convert(Image.FORMAT_RGB8)
			frame.resize(cell,cell*frame.get_height()/frame.get_width(),Image.INTERPOLATE_LANCZOS)
			shots.append(frame)
			node.queue_free()
		kinds=[]
	for kind in kinds:
		for state in states:
			var clock=Time.get_ticks_usec()
			var mesh=Garage.mesh(kind,state,bare)
			clock=Time.get_ticks_usec()-clock
			var ink=Garage.livery(kind,Garage.PAINTS[rng.randi_range(0,11)],rng)
			var node=Garage.instance(stage,kind,state,Garage.look(ink[0],ink[1],state,rng),bare)
			node.rotation.y=turn
			var foot=Garage.FOOT[kind]
			var span=foot.length()*1.9+1.
			cam.size=span*.82
			cam.position=Vector3(0,.7,0)+Vector3(0,23,27)
			cam.look_at(Vector3(0,.7,0))
			print(kind," ",state," tris ",mesh.get_faces().size()/3," ms ",clock/1000)
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.resize(cell,cell*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
			node.free()
	var size=shots[0].get_size()
	var sheet=Image.create(size.x*mini(columns,shots.size()),size.y*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%columns*size.x,i/columns*size.y))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/"+option("QA_NAME","vehicles-sheet")+".png"))
	print("PASS []")
	quit()
