extends "model_shot.gd"
# Landmarks before the shot, during the collapse and after the smoke clears.
# One row per map in QA_MAPS, saved to QA_NAME.
func run():
	g.sound.settings(false,false)
	g.setting_fx=true
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var maps=Array(option("QA_MAPS","0,5,8,17").split(",")).map(func(v):return int(v))
	var shots=[]
	for id in maps:
		visit(id)
		g.arena.night=false
		g.arena.lighting()
		var mark=g.arena.get_meta("landmark",{})
		check(not mark.is_empty(),"%d no landmark"%id)
		if mark.is_empty():continue
		frame("land")
		for moment in 3:
			if moment>0:
				if moment==1:
					var t=mark.target
					for i in 12:
						if not t.intact:break
						g.detonate(mark.pos,4.2,190)
					check(not t.intact,"%d still standing"%id)
				for i in (9 if moment==1 else 420):
					g.player.health=120.
					g.hurt=1.
					g.tick(1./30.)
					for z in g.enemies:z.queue_free()
					g.enemies.clear()
					if i%6==0:await process_frame
				g.hud.visible=false
			await process_frame
			await process_frame
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			img.resize(640,640*img.get_height()/img.get_width(),Image.INTERPOLATE_LANCZOS)
			img.convert(Image.FORMAT_RGB8)
			shots.append(img)
	if not shots.is_empty():
		var size=shots[0].get_size()
		var sheet=Image.create(size.x*3,size.y*ceili(shots.size()/3.),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%3*size.x,i/3*size.y))
		sheet.save_png(ProjectSettings.globalize_path("res://../qa/"+option("QA_NAME","regions-13-collapse")+".png"))
	await done()
