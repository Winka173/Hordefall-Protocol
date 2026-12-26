extends "silhouette.gd"
# The grown bodies in a row on real ground under the real camera.
# Start with "-- --flesh".  QA_SET=classes or looks  QA_IDS  QA_ZOOM=metres high
# QA_WALK=speed  QA_TURNS=yaws  QA_OUT=folder, one picture per turn
func run():
	var out=option("QA_OUT","user://")
	DirAccess.make_dir_recursive_absolute(out)
	var looks=option("QA_LOOKS","")
	var names=Array(looks.split(",")) if looks else range(16).map(func(i):return "j%d"%i)
	g.start(false,"range")
	g.hud.visible=false
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.arena.night=false
	g.arena.lighting()
	g.player.visible=false
	var here=g.player.position
	var high=float(option("QA_ZOOM","9"))
	var cols=int(option("QA_COLS","8"))
	g.set_process(false)
	g.camera.size=high
	g.camera.position=here+Vector3(-4.5,23,27+4.)
	var began=Time.get_ticks_msec()
	var turn=0
	for yaw in option("QA_TURNS",".5,3.7").split(","):
		var line=[]
		for k in names.size():
			var a=Actor.new()
			g.level.add_child(a)
			a.create(0)
			a.equip(LOADOUT[int(names[k].substr(1))] if names[k][0]=="j" else 1,[])
			W.outfit(a,names[k])
			settle(a,float(option("QA_WALK","0")),.6+.07*k)
			a.position=here+Vector3((k%cols-(cols-1)*.5)*1.95-4.5,0,(k/cols)*3.9+2.)
			a.rotation.y=float(yaw)
			line.append(a)
		print("dressed in ",Time.get_ticks_msec()-began," ms")
		for i in 3:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(out.path_join("%d.jpg"%turn),.93)
		turn+=1
		for a in line:a.queue_free()
	print("PASS []")
	quit()
