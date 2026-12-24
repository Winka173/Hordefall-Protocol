extends "operation.gd"
# Thrown and placed tools, and guns with the longer magazine, on one sheet.
func frame(at,size):
	g.camera.position=at+Vector3(6,9,12)
	g.camera.look_at(at)
	g.camera.size=size
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img=img.get_region(Rect2i(280,0,720,720))
	img.resize(400,400,Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	return img

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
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
	var p=g.flat(g.player)
	for kind in [1,2,3,4,7]:
		var at=g.resolve(p+Vector2(2.4,1.2),.4)
		g.place_tool(kind,at,1.5,"d9b36a",Vector2(1,.35).normalized(),8.,0.)
		shots.append(await frame(g.world(at,.35),1.9 if kind!=7 else 2.8))
		g.traps.pop_back().model.queue_free()
	for source in ["GRENADE","GRENADE LAUNCHER","AIR SUPPORT"]:
		g.lob(p,p+Vector2(5,1),0,1.,source)
		var e=g.incidents.back()
		e[2].position=g.world(p+Vector2(2.4,1.2),1.)
		shots.append(await frame(e[2].position,1.3))
		g.incidents.erase(e)
		e[2].queue_free()
		e[7].queue_free()
	for i in [1,7,9,12]:
		g.gun=i
		g.player.gun_long=true
		g.player.equip(i,[])
		g.aim=Vector2(1,.35).normalized()
		g.player.rotation.y=atan2(g.aim.x,g.aim.y)
		g.player.animate(0.,0.,0.)
		shots.append(await frame(g.player.position+Vector3(.3,1.15,.1),2.))
	var sheet=Image.create(1600,1200,false,Image.FORMAT_RGB8)
	for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,400,400),Vector2i(i%4*400,i/4*400))
	sheet.save_png(ProjectSettings.globalize_path("res://../qa/arms-14-tools.png"))
	await done()
