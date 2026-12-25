extends "operation.gd"
# Can the bodies be told apart from afar? Line-ups at the camera and size of a
# run, the same as flat black shapes, and the distance between every two shapes.
#   QA_SET=classes (default) or infected, QA_IDS=0,3,7 picks some of the set,
#   QA_MIN is the smallest distance that passes, QA_TAG goes into the file names,
#   QA_ZOOM=1 adds the same bodies four times as large, front and back,
#   QA_MOVES=1 adds strips of walking, shooting and rolling.
# Pictures: qa/silhouette-SET[-TAG]-play, -shapes, -close, -zoom, -moves.png
const Actor=preload("res://actor.gd")
const W=preload("res://wardrobe.gd")
const LOADOUT=preload("res://mastery.gd").LOADOUT
const SIZE=18.8         # metres from top to bottom of the screen during a run
const CELL=120          # with SPAN this is one pixel of a 720 line screen
const SPAN=SIZE*CELL/720.
const YAWS=[.6,2.2,3.75,5.3]
var kinds="classes"
var ids=[]

func option(key,fallback):return OS.get_environment(key) if OS.has_environment(key) else fallback

func title(i):
	if kinds=="classes":return preload("res://catalog.gd").CLASSES[i].name
	return str(i)+" "+str(preload("res://catalog.gd").ENEMIES[i][0])

# One body of the set, standing in `parent`. gun<0 is the gun of its own class.
func body(parent,i,gun=1):
	var a=Actor.new()
	parent.add_child(a)
	if kinds=="classes":
		a.create(0)
		a.equip(LOADOUT[i] if gun<0 else gun,[])
		W.outfit(a,"j%d"%i)
	else:
		var row=preload("res://threat.gd").BODIES[i]
		a.create(row[0])
		if row[1]>0:a.costume(row[1])
		a.vitality=40.
		preload("res://specimens.gd").mount(a,i,true)
	settle(a)
	return a

func settle(a,speed=0.,time=.8):
	for k in int(time/.016):a.animate(.016,speed,0.)

func flat(a,tint=Color.BLACK):
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=tint
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	for n in a.find_children("*","MeshInstance3D",true,false):
		n.material_override=m
		for k in n.get_surface_override_material_count():n.set_surface_override_material(k,null)

# A stage of its own, seen by the camera of the game: cols x rows cells of `span` metres.
func stage(cols,rows,cell,span,back,lit=true):
	var view=SubViewport.new()
	view.size=Vector2i(cols*cell,rows*cell)
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X if lit else Viewport.MSAA_DISABLED
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world=Node3D.new()
	view.add_child(world)
	var cam=Camera3D.new()
	world.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=span*rows
	cam.far=300.
	cam.position=Vector3(0,69,81)
	cam.look_at(Vector3.ZERO)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(back)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("8597a3")
	env.ambient_light_energy=.55
	cam.environment=env
	if lit:
		var sun=DirectionalLight3D.new()
		world.add_child(sun)
		sun.look_at(Vector3(.73,-.87,-.83))
		sun.light_energy=.5
		sun.shadow_enabled=true
		sun.directional_shadow_max_distance=250
		var floor_mesh=MeshInstance3D.new()
		floor_mesh.mesh=PlaneMesh.new()
		floor_mesh.mesh.size=Vector2(400,400)
		floor_mesh.material_override=StandardMaterial3D.new()
		floor_mesh.material_override.albedo_color=Color(back)
		world.add_child(floor_mesh)
	return [view,world,cols,rows,span]

func spot(s,i,low=1.15):
	# Feet a little under the middle of the cell, so that tall parts fit in.
	var tilt=69./sqrt(69.*69.+81.*81.)
	return Vector3((i%s[2]-(s[2]-1)*.5)*s[4],0,((i/s[2]-(s[3]-1)*.5)*s[4]+low)/tilt)

func shoot(s,name):
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=s[0].get_texture().get_image()
	if name:save(img,name)
	s[0].queue_free()
	return img

func save(img,name):
	var tag=option("QA_TAG","")
	img.save_png(ProjectSettings.globalize_path("res://../qa/silhouette-%s%s-%s.png"%[kinds,"-"+tag if tag else "",name]))

# On real ground under the real camera, two rows of eight.
func lineup():
	g.start(false,"range")
	g.hud.visible=false
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.arena.night=false
	g.arena.lighting()
	g.player.visible=false
	var here=g.player.position
	g.camera.size=SIZE
	g.camera.position=here+Vector3(-4.5,23,27+5.6)
	for f in 2:
		var line=[]
		for k in ids.size():
			var a=body(g.level,ids[k],-1)
			a.position=here+Vector3((k%8-3.5)*2.9-4.5,0,(k/8)*4.4+4.6)
			a.rotation.y=.55 if f==0 else 3.6
			line.append(a)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		save(root.get_texture().get_image(),"play" if f==0 else "play-back")
		for a in line:a.queue_free()

func shapes():
	var rows=ceili(ids.size()/8.)
	for close in 2:
		var s=stage(8,rows*2,[CELL,240][close],SPAN if close==0 else 3.2,"8d8d8d" if close==0 else "5d5b55",close==1)
		for turn in 2:
			for k in ids.size():
				var a=body(s[1],ids[k])
				a.position=spot(s,k+turn*rows*8)
				a.rotation.y=.55 if turn==0 else 3.6
				if close==0:
					if a.weapon:a.weapon.visible=false
					flat(a)
		await shoot(s,"shapes" if close==0 else "close")

func zoom():
	var s=stage(ids.size(),2,480,2.9,"5d5b55")
	for turn in 2:
		for k in ids.size():
			var a=body(s[1],ids[k],-1)
			a.position=spot(s,k+turn*ids.size(),1.12)
			a.rotation.y=.35 if turn==0 else 3.5
	await shoot(s,"zoom")

# Every body from four sides, once each without its gun, compared bit by bit.
func measure():
	var s=stage(YAWS.size(),ids.size(),CELL,SPAN,"ffffff",false)
	for k in ids.size():
		for y in YAWS.size():
			var a=body(s[1],ids[k])
			a.position=spot(s,k*YAWS.size()+y)
			a.rotation.y=YAWS[y]
			if a.weapon:a.weapon.visible=false
			flat(a)
	var img:Image=await shoot(s,"")
	img.convert(Image.FORMAT_L8)
	var data=img.get_data()
	var wide=img.get_width()
	var masks=[]
	for k in ids.size():
		var m=PackedByteArray()
		for y in YAWS.size():
			for r in CELL:
				var from=(k*CELL+r)*wide+y*CELL
				m.append_array(data.slice(from,from+CELL))
		masks.append(m)
	var pairs=[]
	for i in ids.size():
		for j in range(i+1,ids.size()):
			var a:PackedByteArray=masks[i]
			var b:PackedByteArray=masks[j]
			var gap:=0.
			var part:=CELL*CELL
			for y in YAWS.size():
				var both:=0
				var any:=0
				for q in range(y*part,(y+1)*part):
					var p:=a[q]<128
					var o:=b[q]<128
					if p or o:any+=1
					if p and o:both+=1
				gap+=1.-float(both)/maxf(1.,any)
			pairs.append([gap/YAWS.size(),i,j])
	pairs.sort_custom(func(a,b):return a[0]<b[0])
	var least=float(option("QA_MIN","0.3"))
	print("CLOSEST ",", ".join(pairs.slice(0,12).map(func(p):return "%s/%s %.2f"%[title(ids[p[1]]),title(ids[p[2]]),p[0]])))
	var mean=0.
	for p in pairs:mean+=p[0]/pairs.size()
	print("MEAN %.3f  LEAST %.3f  LIMIT %.2f"%[mean,pairs[0][0],least])
	for p in pairs:
		if p[0]<least:check(false,"%s looks like %s %.2f"%[title(ids[p[1]]),title(ids[p[2]]),p[0]])

# Every class keeps both hands on every gun, whatever its chest looks like.
func grips():
	var s=stage(1,1,16,SPAN,"ffffff",false)
	var worst=[0.,""]
	for i in ids:
		var a=body(s[1],i)
		for gun in LOADOUT.size()*2+1:
			a.equip(gun,[])
			a.animate(0.,0.,0.)
			for h in 2:
				var at=a.arms[h].transform*a.fores[h].transform*Vector3(0,-a.Pose.LOWER,0)
				var slip=at.distance_to(a.Pose.grip(a,h))
				if slip>worst[0]:worst=[slip,"%s gun %d hand %d"%[title(i),gun,h]]
				if slip>.05:check(false,"%s lets go of gun %d hand %d by %.3f"%[title(i),gun,h,slip])
		a.queue_free()
	print("GRIP %.3f %s"%worst)
	s[0].queue_free()

# Walk, shoot, roll: six moments each.
func moves():
	var s=stage(12,ids.size(),150,3.1,"5d5b55")
	for k in ids.size():
		for f in 12:
			var a=body(s[1],ids[k],-1)
			a.position=spot(s,k*12+f)
			a.rotation.y=.7
			if f<4:settle(a,3.2,.8+f*.13)
			elif f<8:
				a.firing_pose=true
				settle(a,3.2 if f%2 else 0.,.6)
				a.stagger=[.12,.3,.05,.2][f-4]
				a.animate(.016,0.,0.)
			else:
				a.start_roll(Vector2(.5,.85))
				settle(a,0.,.05+.09*(f-8))
	await shoot(s,"moves")

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	kinds=option("QA_SET","classes")
	for id in option("QA_IDS","").split(",",false):ids.append(int(id))
	if ids.is_empty():ids=range(16)
	if not option("QA_ONLY",""):
		await lineup()
		await shapes()
	if option("QA_ZOOM",""):await zoom()
	if option("QA_MOVES",""):await moves()
	if kinds=="classes":grips()
	await measure()
	await done()
