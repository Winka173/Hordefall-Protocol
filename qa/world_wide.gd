extends "model_shot.gd"
# The whole street from above, one strip per map and seed, to compare seeds.
# QA_MAPS="0,8" QA_SEEDS="4415,9021" QA_NAME, QA_DIR as in world_shot.gd.
func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var rows=[]
	for id in Array(option("QA_MAPS","0,8").split(",")):
		for v in Array(option("QA_SEEDS","4415,9021").split(",")):
			g.run_seed=int(v)
			visit(int(id))
			g.hud.visible=false
			g.arena.night=false
			g.arena.lighting()
			for m in [g.arena.fog,g.arena.get("haze")]:
				if m is Node3D:m.visible=false
			if g.arena.get("area"):
				rows.append(await area_view())
				continue
			var side=preload("res://district.gd").FORWARD.angle()
			var span=g.world_limit*2.+8.
			var shot=root.get_visible_rect().size
			g.camera.size=span*shot.y/shot.x
			g.camera.position=Vector3(0,120,0)+Vector3(-sin(side),0,cos(side))*70.
			g.camera.look_at(Vector3.ZERO,Vector3(sin(side),0,-cos(side)))
			g.camera.far=400.
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			var h=int(img.get_width()*84./span)
			img=img.get_region(Rect2i(0,(img.get_height()-h)/2,img.get_width(),h))
			img.convert(Image.FORMAT_RGB8)
			if OS.has_environment("QA_BRIGHT"):img.adjust_bcs(float(OS.get_environment("QA_BRIGHT")),1.02,1.12)
			rows.append(img)
	var tall=0
	for r in rows:tall+=r.get_height()+6
	var sheet=Image.create(rows[0].get_width(),tall,false,Image.FORMAT_RGB8)
	var y=0
	for r in rows:
		sheet.blit_rect(r,Rect2i(Vector2i.ZERO,r.get_size()),Vector2i(0,y))
		y+=r.get_height()+6
	sheet.save_png(option("QA_DIR",".").path_join(option("QA_NAME","world-14-wide")+".png"))
	await done()

# A planned map as it lies, seen straight down with the camera's own up.
func area_view():
	var area=g.arena.area
	var b=area.drawing.grow(12.)
	if OS.has_environment("QA_WEATHER"):
		var sky=g.op.weather
		sky.s.kind=int(OS.get_environment("QA_WEATHER"))
		sky.s.past=sky.s.kind
		sky.s.mix=1.
		sky.s.wet=0.
		sky.s.clock=12.
		sky.blend()
		g.arena.lighting()
	var shot=root.get_visible_rect().size
	g.camera.size=maxf(b.size.y,b.size.x*shot.y/shot.x)
	var c=b.get_center()
	var up=area.to(Vector2(0,-1))
	# As it lies in play, where the camera looks up the screen along -y.
	if OS.has_environment("QA_TURNED"):
		up=Vector2(0,-1)
		var corners=PackedVector2Array([area.to(b.position),area.to(b.end),area.to(Vector2(b.position.x,b.end.y)),area.to(Vector2(b.end.x,b.position.y))])
		var box=Rect2(corners[0],Vector2.ZERO)
		for q in corners:box=box.expand(q)
		g.camera.size=maxf(box.size.y,box.size.x*shot.y/shot.x)
	c=area.to(c)
	g.camera.position=Vector3(c.x-up.x*70.,150,c.y-up.y*70.)
	g.camera.look_at(Vector3(c.x,0,c.y),Vector3(up.x,0,up.y))
	g.camera.far=500.
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if OS.has_environment("QA_BRIGHT"):img.adjust_bcs(float(OS.get_environment("QA_BRIGHT")),1.02,1.12)
	return img
