extends SceneTree
# One picture per infected, Alpha and vehicle, plus their names as JSON.
# QA_DIR=folder (required)  QA_ONLY=e0,b3,v:sedan  QA_CELL=512
const Actor=preload("res://actor.gd")
const Breed=preload("res://breed_rig.gd")
const Threat=preload("res://threat.gd")
const Garage=preload("res://garage.gd")
const Heli=preload("res://heli_model.gd")
const Rig=preload("res://transport_rig.gd")
const Aux=preload("res://aux_models.gd")
const C=preload("res://catalog.gd")
const Vi=preload("res://names_vi.gd")
const ARRIVE=["army","apc","tank","medic","howitzer","crawler","recon","combat"]
const HULL=["sar","evac","gunship"]
var view
var cam

func option(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func _initialize():run.call_deferred()

func creature(id,boss):
	var z=Actor.new()
	view.add_child(z)
	if boss:
		z.create(7)
		z.alpha(Threat.SKINS[id])
		preload("res://alpha_rig.gd").attach(z,id)
		preload("res://art/headgear.gd").infected(z,id,true)
		z.set_meta("boss",id)
	else:
		var body=Threat.BODIES[id]
		z.create(body[0])
		if body[1]:z.costume(body[1])
		z.set_meta("type_id",id)
		z.vitality=100
		Threat.Specimens.mount(z,id)
	# QA_POSE=0..1 shows a beast that far into its blow, QA_LIE its death.
	if OS.has_environment("QA_POSE") and z.breed>9:
		var H=preload("res://horrors.gd")
		var move=preload("res://beasts.gd").KIT[z.breed-10][0] if z.breed<20 else H.OPENING[z.breed%10]
		z.set_meta("breed",{"cast":move,"from":Vector2.ZERO,"to":Vector2(0,4),"aim":PI*.5,"high":1.,"time":1.-float(option("QA_POSE","0")),"duration":1.,"rings":7,"rest":0.,"wait":1.})
	if not OS.has_environment("QA_POSE") and z.breed==27:z.set_meta("breed",{"high":1.})
	for i in 14:z.animate(.03,float(option("QA_SPEED","1.1")),0.)
	if OS.has_environment("QA_LIE"):
		if Breed and preload("res://beast_rig.gd").QUAD.has(z.breed):z.rotation.z=1.5
		for i in 40:(preload("res://beast_rig.gd") if z.breed<20 else preload("res://horror_rig.gd")).lie(z,1.)
	return z

func vehicle(kind,state):
	var node=Node3D.new()
	view.add_child(node)
	var rng=RandomNumberGenerator.new()
	rng.seed=kind.hash()
	if kind.begins_with("arrive-"):
		var k=kind.substr(7)
		Garage.arrival(node,k,"cfc7ae" if k=="medic" else ("8fa09a" if k=="recon" else "5f6646"),"b0402c")
	elif kind.begins_with("heli-"):
		var k=HULL.find(kind.substr(5))
		Heli.place(node,"hull",k)
		Heli.place(node,"rotor",k).position=Vector3(0,2,-.2)
		var fan=Heli.place(node,"fan",k)
		fan.position=Vector3(-.39,2.11,-7.61)
		fan.rotation.z=PI*.5
		Heli.place(node,"door",k).position=Vector3(-1.142,.142,-.46)
	elif kind=="heli_wreck":Heli.place(node,"wreck",0,2)
	elif kind=="rig-truck":Rig.build(node,false)
	elif kind=="rig-carrier":Rig.build(node,true)
	elif kind in ["dozer","engineer","siren","plane"]:Callable(Aux,kind).call(node)
	elif kind=="transport_plane":
		var body=Garage.detail_plane(preload("res://airbase.gd").aircraft(true)).build(node,Garage.Geo.Paint.AIRCRAFT)
		preload("res://airbase.gd").propellers(body)
	else:
		var ink=Garage.livery(kind,Garage.PAINTS[rng.randi_range(0,11)],rng)
		Garage.instance(node,kind,state,Garage.look(ink[0],ink[1],state,rng))
	return node

func bounds(node):
	var box
	for n in node.find_children("*","MeshInstance3D",true,false):
		if not n.mesh or not n.is_visible_in_tree():continue
		var b=n.global_transform*n.get_aabb()
		box=b if box==null else box.merge(b)
	return box

func shoot(node,file,cell,turn,pitch):
	node.rotation.y=turn
	for i in 2:await process_frame
	var box=bounds(node)
	node.position.y-=box.position.y
	box=bounds(node)
	var c=box.get_center()
	var back=Vector3(0,sin(pitch),cos(pitch))
	cam.position=c+back*40.
	cam.look_at(c)
	# Fit the projected corners.
	var span=0.
	var up=cam.global_basis.y
	var mid=Vector2.ZERO
	var low=Vector2(INF,INF)
	var high=-low
	for i in 8:
		var q=box.get_endpoint(i)-c
		var s=Vector2(q.x,q.dot(up))
		low=low.min(s)
		high=high.max(s)
	mid=(low+high)*.5
	cam.position+=cam.global_basis.x*mid.x+up*mid.y
	span=maxf(high.x-low.x,high.y-low.y)
	cam.size=span*(.9 if file.get_file()[0]!="v" else .96)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=view.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.resize(cell,cell,Image.INTERPOLATE_LANCZOS)
	img.save_jpg(file,.86)

func run():
	var out=option("QA_DIR","")
	var cell=int(option("QA_CELL","512"))
	view=SubViewport.new()
	view.size=Vector2i(cell*2,cell*2)
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.own_world_3d=true
	root.add_child(view)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color(option("QA_BACK","2b2f2e"))
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("9aa3b0")
	env.environment.ambient_light_energy=.62
	env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	view.add_child(env)
	for row in [[-48,-38,"ffdcb0",1.1,true],[-20,150,"7fa0d8",.6,false]]:
		var sun=DirectionalLight3D.new()
		sun.rotation_degrees=Vector3(row[0],row[1],0)
		sun.light_color=Color(row[2])
		sun.light_energy=row[3]
		sun.shadow_enabled=row[4]
		sun.directional_shadow_max_distance=90
		view.add_child(sun)
	var ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(200,200)
	ground.material_override=StandardMaterial3D.new()
	ground.material_override.albedo_color=Color("3a3d37")
	ground.material_override.roughness=1.
	ground.visible=not OS.has_environment("QA_BACK")
	view.add_child(ground)
	cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.far=200.
	view.add_child(cam)
	var jobs=[]
	for i in Threat.BODIES.size():jobs.append(["e%d"%i,C.ENEMIES[i][0],C.ENEMIES[i][1]])
	for i in C.BOSSES.size():jobs.append(["b%d"%i,C.BOSSES[i][0],C.BOSSES[i][1]])
	for k in Garage.FOOT:
		jobs.append(["v-"+k+"-0",k,""])
		jobs.append(["v-"+k+"-3",k,"wreck"])
	for k in ARRIVE:jobs.append(["v-arrive-"+k+"-0","arrive-"+k,""])
	for k in ["heli-sar","heli-evac","heli-gunship","heli_wreck","rig-truck","rig-carrier","dozer","engineer","siren","plane","transport_plane"]:jobs.append(["v-"+k+"-0",k,""])
	var only=option("QA_ONLY","")
	var rows=[]
	var part=int(option("QA_PART","0"))
	var parts=int(option("QA_PARTS","1"))
	for j in jobs.size():
		var job=jobs[j]
		if only and not job[0] in only.split(","):continue
		if j%parts!=part:continue
		var node
		if job[0][0]=="v":node=vehicle(job[1],int(job[0].right(1)))
		else:node=creature(int(job[0].substr(1)),job[0][0]=="b")
		await shoot(node,out+"/"+job[0]+".jpg",cell,.62 if job[0][0]!="v" else -.7,.36 if job[0][0]!="v" else .62)
		rows.append(job+[Vi.find(job[1]) if job[0][0]!="v" else ""])
		node.queue_free()
	var f=FileAccess.open(out+"/rows%d.json"%part,FileAccess.WRITE)
	f.store_string(JSON.stringify(rows))
	f.close()
	print("PASS []",rows.size())
	quit()
