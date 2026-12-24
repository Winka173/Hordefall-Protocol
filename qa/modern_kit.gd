extends SceneTree
# The modern kit on a bare floor: ten styles, one with the roof off, fences,
# paint and tents. QA_NAME names the picture in qa/.
const Kit=preload("res://area_modern.gd")
const Geo=preload("res://geometry.gd")
class Area:
	func road_gap(_p):return 9.
class Stub:
	var area=Area.new()
	var arena
	var cast=Geo.new()
	var hard=Geo.new()
	var shells=Geo.new()
	var rng=RandomNumberGenerator.new()
	var rear_door=false
	var lot=0
	func own(_p):pass
	func open(_p,_r,_y,_m=0.,_w=false):return true
	func keep(_p,_h,_y=0.):pass
	func low(_p,_y,_h):pass
	func wall(_p,_y,_h):pass
	func put(_r,_p,_y):pass
	func add(_r,_p,_y,_m=.4):return true
func _initialize():
	await process_frame
	var world=Node3D.new()
	root.add_child(world)
	var b=Stub.new()
	b.arena=world
	var sun=DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation=Vector3(-.85,-.7,0)
	sun.shadow_enabled=true
	sun.light_energy=1.1
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("6f706e")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("8d98a8")
	env.environment.ambient_light_energy=.75
	world.add_child(env)
	var floor_=MeshInstance3D.new()
	floor_.mesh=PlaneMesh.new()
	floor_.mesh.size=Vector2(120,90)
	var m=StandardMaterial3D.new()
	m.albedo_color=Color("77766f")
	floor_.material_override=m
	world.add_child(floor_)
	var i=0
	var shell=[[0,-2.67,7.37,.22],[-3.57,0,.225,5.52],[3.57,0,.225,5.52],[-2.452,2.67,2.406,.22],[2.452,2.67,2.406,.22]]
	var rooms={"hospital":11,"pharmacy":10,"police":9,"school":7,"office":6,"shop":3,"depot":16,"flats":1,"lab":34,"plant":18}
	for kind in Kit.LOOKS:
		var p=Vector2((i%5-2)*12.5,-12.+(i/5)*15.)
		var extra={}
		b.rear_door=i%3==1
		var parts=Kit.house(b,world,p,0.,kind,rooms[kind],0,shell,Vector3.ONE,extra)
		var n=0
		for g in parts:
			n+=g.vertices.size()/3
			if i==9 and g in [parts[2],parts[3]]:continue
			var node=g.build(world,Geo.Paint.CONCRETE)
			if g!=parts[0]:node.position=Vector3(p.x,0,p.y)
			if g==parts[3]:
				var glow=extra.glow.build(node)
				glow.material_override=Kit.lit()
				var label=Label3D.new()
				node.add_child(label)
				label.font=Kit.FONT
				label.font_size=78
				label.pixel_size=.009
				label.modulate=Color(extra.label.tint)
				label.position=extra.label.p
				label.text=extra.label.text if extra.label.text else kind.to_upper()
		print(kind," triangles ",n)
		i+=1
	Kit.parking(b,Vector2(-24,13),0.,6,0.,2.8,5.2)
	Kit.parking(b,Vector2(-11,13),0.,2,0.,2.8,5.2,"care")
	Kit.hatch(b,Vector2(-2,13),0.,Vector2(3.4,2.2),"c39a37")
	Kit.words(b,Vector2(6,13),0.,"AMBULANCE")
	Kit.arrow(b,Vector2(11,13),0.)
	Kit.arrow(b,Vector2(13.5,13),0.,1)
	Kit.zebra(b,Vector2(19,13),0.,7.)
	Kit.drain(b,Vector2(-30,16.6),Vector2(28,16.6))
	Kit.manhole(b,Vector2(24.5,13))
	Kit.chain(b,[[-30,18.5],[-15,18.5]],[[8,3]],true,.3)
	Kit.palisade(b,[[-13,18.5],[0,18.5]])
	Kit.brick(b,[[2,18.5],[14,18.5]])
	Kit.jersey(b,[[16,18.5],[23,18.5]])
	Kit.bollards(b,Vector2(24,18.5),Vector2(30,18.5))
	Kit.hoarding(b,[[-30,21.5],[-20,21.5]])
	Kit.tape(b,[[-18,21.5],[-14,22],[-10,21]])
	Kit.slide(b,Vector2(-4,22),0.)
	Kit.booth(b,Vector2(6,22),0.)
	Kit.pylon(b,Vector2(14,22.5),0.,"EMERGENCY")
	Kit.tunnel(b,Vector2(20,22.5),PI*.5,7.)
	Kit.ramp(b,Vector2(28,22.5),0.)
	b.cast.build(world,Geo.Paint.CONCRETE)
	b.hard.build(world)
	b.shells.build(world,Geo.Paint.STRUCTURE)
	var cam=Camera3D.new()
	world.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=float(OS.get_environment("QA_SIZE")) if OS.has_environment("QA_SIZE") else 38.
	cam.far=300.
	var at=OS.get_environment("QA_AT").split(",") if OS.has_environment("QA_AT") else ["0","4"]
	cam.position=Vector3(float(at[0]),69,float(at[1])+81)
	cam.look_at(Vector3(float(at[0]),0,float(at[1])))
	for k in 4:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(ProjectSettings.globalize_path("res://../qa/%s.png"%(OS.get_environment("QA_NAME") if OS.has_environment("QA_NAME") else "modern-kit")))
	quit()
