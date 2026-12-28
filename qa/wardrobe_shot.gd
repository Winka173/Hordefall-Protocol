extends SceneTree
# Contact sheets of outfits. QA_SET picks jobs, back, ranks, gear, apex, loot,
# parts, pacts, kits, allies, civil, pilots, belt, state, full. QA_VIEW is near or play.
# Stands alone, without the game, so it runs in a few seconds.
const W=preload("res://wardrobe.gd")
const Actor=preload("res://actor.gd")

func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func looks(name):
	var list=[]
	var pick=int(option("QA_JOB","0"))
	match name:
		"jobs","back":
			for i in 16:list.append(W.bare("j%d"%i))
		"pilots":
			for i in 11:list.append(W.bare("p%d"%i))
		"allies":
			for i in 18:list.append(W.bare("a%d"%i))
		"civil":
			for i in 8:list.append(W.bare("c%d"%i))
		"ranks":
			for j in [0,4,8,10]:
				for i in 4:
					list.append(W.bare("j%d"%j))
					list[-1].rank=i
		"gear":
			for slot in 5:
				for tier in range(1,5):
					list.append(W.bare("j%d"%pick))
					list[-1].gear[slot]=tier
		"apex":
			for slot in 5:
				for rise in range(0,3):
					list.append(W.bare("j%d"%pick))
					list[-1].gear[slot]=4
					list[-1].rise[slot]=rise
			for rise in 3:
				list.append(W.bare("j%d"%pick))
				list[-1].gear=[4,4,4,4,4]
				list[-1].rise=[rise,rise,rise,rise,rise]
		"loot":
			for i in 30:
				list.append(W.bare("j%d"%pick))
				list[-1].loot=[[i,int(option("QA_STACK","3"))]]
		"pacts":
			for i in 8:
				list.append(W.bare("j%d"%pick))
				list[-1].pacts=[i]
		"parts":
			for i in 20:
				list.append(W.bare("j%d"%pick))
				list[-1].parts=[[i,int(option("QA_STACK","2"))]]
		"kits":
			for i in 10:
				list.append(W.bare("p0"))
				list[-1].kit=i
		"belt":
			for i in 10:
				list.append(W.bare("j%d"%pick))
				list[-1].tool=i
				list[-1].tools=3
				list[-1].relic=i
				list[-1].flare=i
				list[-1].calls=1+i%3
				list[-1].armor=i%5
		"state":
			for i in 8:
				list.append(W.bare("j%d"%pick))
				if i==5:list[-1].hurt=1
				if i==6:list[-1].hurt=2
				if i==7:list[-1].dress=2
		"full":
			for i in 16:
				list.append(W.bare("j%d"%i))
				list[-1].gear=[4,4,4,4,4]
				list[-1].loot=[[0,2],[2,1],[3,2],[6,1],[13,1]]
				list[-1].parts=[[0,2],[10,2],[12,1]]
				list[-1].armor=2
				list[-1].tools=3
	var from=int(option("QA_FROM","0"))
	return list.slice(from,from+int(option("QA_COUNT","99")))

func _initialize():run()

func run():
	await process_frame
	var name=option("QA_SET","jobs")
	var list=looks(name)
	var play=option("QA_VIEW","near")=="play"
	var night=option("QA_LIGHT","day")=="night"
	var columns=int(option("QA_COLUMNS","4" if name in ["gear","ranks"] else ("3" if name=="apex" else ("8" if play else "6"))))
	var rows=ceili(float(list.size())/columns)
	# At play distance one metre is 52 px of a 720p frame, 78 px of 1080p.
	var cell=int(option("QA_CELL","150" if play else "300"))
	var span=cell/62. if play else float(option("QA_ZOOM","2.55"))
	var view=SubViewport.new()
	view.size=Vector2i(cell*columns,cell*rows)
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world=Node3D.new()
	view.add_child(world)
	var camera=Camera3D.new()
	world.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=span*rows
	camera.far=300.
	camera.position=Vector3(0,60,60/.852)
	camera.look_at(Vector3.ZERO)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("4b4a50") if not night else Color("20242e")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("8597a3") if not night else Color("5a6d94")
	env.ambient_light_energy=.5 if not night else .5
	camera.environment=env
	var sun=DirectionalLight3D.new()
	world.add_child(sun)
	sun.look_at(Vector3(.73,-.87,-.83))
	sun.light_color=Color("f6c79c") if not night else Color("7f9bd6")
	sun.light_energy=.7 if not night else .35
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=200
	var tilt=sin(atan2(60.,60./.852))
	var turn=float(option("QA_TURN","2.9" if name=="back" else "0.2"))
	for i in list.size():
		var a=Actor.new()
		world.add_child(a)
		a.create(0)
		W.dress(a,list[i])
		a.equip(int(option("QA_GUN","1")),[])
		a.position=Vector3((i%columns-(columns-1)*.5)*span,0,(i/columns-(rows-1)*.5)*span/tilt+1.2)
		a.rotation.y=turn
		for k in 4:a.animate(.016 if k else 0.,float(option("QA_SPEED","0")),0.)
		if name=="state":a.fabric.set_shader_parameter("grime",[Vector4.ZERO,Vector4(.6,0,0,0),Vector4(0,.7,0,0),Vector4(0,0,1,0),Vector4(0,0,0,.7),Vector4(.3,.2,0,0),Vector4(.5,.3,0,.1),Vector4(.1,.2,0,0)][i])
		if option("QA_SWAY",""):a.fabric.set_shader_parameter("sway",Vector3(-.22,0,-.1))
	var floor_mesh=MeshInstance3D.new()
	floor_mesh.mesh=PlaneMesh.new()
	floor_mesh.mesh.size=Vector2(200,200)
	floor_mesh.material_override=StandardMaterial3D.new()
	floor_mesh.material_override.albedo_color=env.background_color
	floor_mesh.material_override.roughness=1.
	world.add_child(floor_mesh)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var tris=0
	for m in W.BONES:
		var part=W.mesh(m,list[-1])
		if part and part.get_surface_count():tris+=part.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()/3
	print("PASS [] ",list.size()," looks, last one ",tris," triangles")
	view.get_texture().get_image().save_png(option("QA_OUT",ProjectSettings.globalize_path("res://../qa/clothes-"+name+".png")))
	quit()
