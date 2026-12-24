extends "operation.gd"
# Contact sheet of every weapon in the hero's hands. QA_FROM, QA_COUNT, QA_NAME.
func opt(key,fallback):
	return OS.get_environment(key) if OS.has_environment(key) else fallback

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.hud.visible=false
	g.arena.night=false
	g.arena.lighting()
	var shots=[]
	for i in range(int(opt("QA_FROM","0")),int(opt("QA_FROM","0"))+int(opt("QA_COUNT","33"))):
		g.gun=i
		g.player.equip(i,[])
		g.aim=Vector2(1,.35).normalized()
		g.player.rotation.y=atan2(g.aim.x,g.aim.y)
		g.player.animate(0.,0.,0.)
		var look=g.player.position+Vector3(.3,1.15,.1)
		g.camera.position=look+Vector3(6,9,12)
		g.camera.look_at(look)
		g.camera.size=2.7
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		img=img.get_region(Rect2i(280,0,720,720))
		img.resize(300,300,Image.INTERPOLATE_LANCZOS)
		img.convert(Image.FORMAT_RGB8)
		shots.append(img)
	var sheet=Image.create(1800,300*ceili(shots.size()/6.),false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,300,300),Vector2i(i%6*300,i/6*300))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/"+opt("QA_NAME","arms-14-before")+".png"))
	await done()
