extends SceneTree
# Contact sheet of the helicopter, its wreck and pieces, and the two carriers.
# QA_SHOW picks entries, QA_TURN the camera angle, QA_LOW the cheap version.
const Heli=preload("res://heli_model.gd")
const Rig=preload("res://transport_rig.gd")
const Garage=preload("res://garage.gd")
func option(key,fallback):return OS.get_environment(key) if OS.has_environment(key) else fallback
func _initialize():run.call_deferred()
func run():
	RenderingServer.global_shader_parameter_set("sky_dark",0.)
	var stage=Node3D.new()
	root.add_child(stage)
	var sun=DirectionalLight3D.new()
	stage.add_child(sun)
	sun.look_at(Vector3(-.55,-.8,-.62))
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=60
	sun.light_color=Color("f6d3ac")
	sun.light_energy=.62
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("55504e")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("8b9aa6")
	env.environment.ambient_light_energy=.55
	stage.add_child(env)
	var ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(80,80)
	ground.material_override=StandardMaterial3D.new()
	ground.material_override.albedo_color=Color("5b5552")
	stage.add_child(ground)
	var cam=Camera3D.new()
	stage.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var low=OS.has_environment("QA_LOW")
	var shots=[]
	for what in option("QA_SHOW","sar,evac,gunship,wreck,truck,apc").split(","):
		var node=Node3D.new()
		stage.add_child(node)
		var size=9.
		var turn=float(option("QA_TURN","-.7"))
		var clock=Time.get_ticks_msec()
		match what:
			"sar","evac","gunship":
				var kind=["sar","evac","gunship"].find(what)
				Heli.place(node,"hull",kind,0,low)
				Heli.place(node,"rotor",kind,0,low).position=Vector3(0,2,-.2)
				var fan=Heli.place(node,"fan",kind,0,low)
				fan.position=Vector3(-.39,2.11,-7.61)
				fan.rotation.z=PI*.5
				Heli.place(node,"door",kind,0,low).position=Vector3(-1.142,.142,-1.75 if kind else -.46)
				node.position.y=1.62
				size=float(option("QA_SIZE","8.4"))
			"wreck":
				Heli.place(node,"wreck",0,2,low)
				node.position.y=1.16
				size=5.
			"boom","turbine","skid","cowling","blade","fan":
				Heli.place(node,what,0,1,low)
				node.position.y=1.
				size=5.
			"truck","apc","truck_open","apc_open":
				var parts=Rig.build(node,what.begins_with("apc"),low)
				Rig.swing(parts,float(what.ends_with("open")))
				size=6.2
			_:
				Garage.arrival(node,what)
				size=6.4
		node.rotation.y=turn
		cam.size=size
		var focus=Vector3(0,1.3,0)
		cam.position=focus+Vector3(0,18,24)
		cam.look_at(focus)
		var tris=0
		for part in node.find_children("*","MeshInstance3D",true,false):tris+=part.mesh.get_faces().size()/3
		print(what," tris ",tris," parts ",node.find_children("*","GeometryInstance3D",true,false).size()," ms ",Time.get_ticks_msec()-clock)
		for i in 3:await process_frame
		await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(640,360,Image.INTERPOLATE_LANCZOS)
		shots.append(shot)
		node.free()
	var sheet=Image.create(1280,360*ceili(shots.size()*.5),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,640,360),Vector2i(i%2*640,i/2*360))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/"+option("QA_OUT","evac-models")+".png"))
	quit()
