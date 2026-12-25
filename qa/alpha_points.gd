extends SceneTree
# Weak points of the Alphas at the play camera, one row per Alpha.
# Columns: shut, open, one side burst. QA_IDS=0,9,43  QA_TURNS=20,160
# QA_ZOOM=metres in a cell  QA_OUT=file  QA_DARK=1 for night
const Actor=preload("res://actor.gd")
func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func _initialize():run.call_deferred()

func model(id):
	var z=Actor.new()
	root.add_child(z)
	z.create(7)
	z.alpha(preload("res://threat.gd").SKINS[id])
	preload("res://alpha_rig.gd").attach(z,id)
	preload("res://art/headgear.gd").infected(z,id,true)
	z.set_meta("boss",id)
	for i in 8:z.animate(.03,0.,0.)
	if id>=40:load("res://titan_rig.gd").pose(z,0.,"")
	return z

func run():
	var cell=int(option("QA_CELL","250"))
	var view=SubViewport.new()
	view.size=Vector2i(cell,cell)
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.own_world_3d=true
	root.add_child(view)
	var dark=OS.has_environment("QA_DARK")
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("5d5a47") if not dark else Color("20242c")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("9aa3b0") if not dark else Color("5a6a94")
	env.environment.ambient_light_energy=.6 if not dark else .35
	view.add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-52,-38,0)
	sun.light_color=Color("ffdcb0")
	sun.light_energy=1.1 if not dark else .12
	sun.shadow_enabled=true
	view.add_child(sun)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	cam.position=Vector3(0,1.8,0)+Vector3(0,23,27)
	cam.look_at(Vector3(0,1.8,0))
	cam.size=float(option("QA_ZOOM","5.6"))
	var ids=Array(option("QA_IDS","0").split(",")).map(func(v):return int(v))
	var turns=Array(option("QA_TURNS","35,155").split(",")).map(func(v):return float(v))
	var Points=load("res://alpha_points.gd") if ResourceLoader.exists("res://alpha_points.gd") else null
	var shots=[]
	var states=[0,1,2] if Points else [0]
	for id in ids:
		for state in states:
			for turn in turns:
				var z=model(id)
				z.reparent(view)
				z.rotation_degrees.y=turn
				if Points:Points.show(z,float(state>0),.8*float(state>0),[state<2,true])
				for i in 2:await process_frame
				await RenderingServer.frame_post_draw
				var img=view.get_texture().get_image()
				img.convert(Image.FORMAT_RGB8)
				shots.append(img)
				z.queue_free()
	var columns=int(option("QA_COLUMNS",str(states.size()*turns.size())))
	var sheet=Image.create(cell*columns,cell*ceili(float(shots.size())/columns),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,cell,cell),Vector2i(i%columns*cell,i/columns*cell))
	sheet.save_png(option("QA_OUT","points.png"))
	print("PASS []")
	quit()
