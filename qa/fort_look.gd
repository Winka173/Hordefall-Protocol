extends SceneTree
# Pictures of a planned map without the game around it, so half-finished work in
# other files cannot stop it. LOOK_MAP is the region, LOOK_SPOTS "x,y;x,y" are
# seen by the play camera, "over" from high above. One sheet per run.
var arena

func option(name,other):return OS.get_environment(name) if OS.has_environment(name) else other

func _initialize():run.call_deferred()

func run():
	var id=int(option("LOOK_MAP","19"))
	var forms=[2,2,3,1,3,4,6,1,7,8,2,9,0,5,9,6,10,5,10,4,4,3,9,6,4,8,2,4,7,11,1,7,10]
	var t=Time.get_ticks_msec()
	arena=load("res://scenery.gd").new()
	root.add_child(arena)
	arena.layout_seed=int(option("LOOK_SEED","4415"))
	arena.region=id
	arena.layout_version=6
	if option("LOOK_PLAN",""):load("res://area.gd").swap[id]=option("LOOK_PLAN","")
	arena.area=load("res://area.gd").new()
	arena.generate(1,forms[id])
	print("built ms ",Time.get_ticks_msec()-t," walls ",arena.walls.size()," houses ",arena.get_meta("district").buildings.size())
	print("missed ",arena.area.missed)
	if option("LOOK_NIGHT","")!="":
		arena.night=true
		arena.lighting()
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.far=700.
	cam.current=true
	var shots=[]
	for spot in option("LOOK_SPOTS","over").split(";"):
		if spot=="over":
			arena.fog.visible=false
			cam.size=float(option("LOOK_SIZE","330"))
			cam.position=Vector3(0,300,195)
			cam.look_at(Vector3.ZERO)
		else:
			var v=spot.split(",")
			var p=Vector3(float(v[0]),0,float(v[1]))
			cam.size=float(option("LOOK_ZOOM","19"))
			cam.position=p+Vector3(0,23,27)
			cam.look_at(p)
			for b in arena.get_meta("district").buildings:
				b[1].visible=b[0].distance_to(Vector2(p.x,p.z))>5.
		for i in 3:await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print(spot," draw calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		img.convert(Image.FORMAT_RGB8)
		if spot!="over":img.resize(640,640*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
		else:img.save_png(option("LOOK_OUT","look")+"-over.png")
		if spot!="over":shots.append(img)
	if shots:
		var size=shots[0].get_size()
		var sheet=Image.create(size.x*mini(3,shots.size()),size.y*ceili(shots.size()/3.),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%3*size.x,i/3*size.y))
		sheet.save_png(option("LOOK_OUT","look")+".png")
	quit()
