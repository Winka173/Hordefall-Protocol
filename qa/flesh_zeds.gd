extends "silhouette.gd"
# The infected on grown bodies, in rows on real ground under the real camera.
# Start with "-- --flesh".  QA_IDS=type ids, "d" for the stray, "eN" elites, "bN" Alphas, or "common"  QA_ZOOM  QA_COLS
# QA_WALK=speed  QA_YAW  QA_OUT=picture without its ending  QA_STEP=metres
func run():
	var out=option("QA_OUT","user://zeds")
	var cols=int(option("QA_COLS","8"))
	var step=float(option("QA_STEP","1.9"))
	var ids_=option("QA_IDS","common")
	g.start(false,"range")
	g.hud.visible=false
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.arena.night=false
	g.arena.lighting()
	g.player.visible=false
	g.camera.size=float(option("QA_ZOOM","10"))
	var here=g.player.position
	g.camera.position=here+Vector3(-4.5,23,27+4.)
	g.set_process(false)
	var list=range(24) if ids_=="common" else ids_.split(",")
	var Rags=preload("res://rags.gd")
	var began=Time.get_ticks_usec()
	var worst=0
	for k in list.size():
		var boss=ids_!="common" and list[k].begins_with("b")
		var stray=ids_!="common" and list[k]=="d"
		var id=0 if ids_=="common" or stray else int(list[k].trim_prefix("b"))
		var row=preload("res://threat.gd").BODIES[id] if not boss else [7,0]
		if stray:row=[8,0]
		var elite=ids_!="common" and list[k].begins_with("e")
		if elite:
			id=[0,1,5,10,20,31][k%6]
			row=preload("res://threat.gd").BODIES[id]
		var t=Time.get_ticks_usec()
		var a=Actor.new()
		g.level.add_child(a)
		a.create(row[0])
		if row[1]>0:a.costume(row[1])
		a.vitality=40.
		a.set_meta("look",k*2659+311)
		if stray:pass
		elif boss:
			a.set_meta("boss",id)
			a.alpha(0)
			preload("res://alpha_rig.gd").attach(a,id)
			preload("res://art/headgear.gd").infected(a,id,true)
		else:
			a.set_meta("type_id",id)
			preload("res://specimens.gd").mount(a,id,true)
			if elite:preload("res://strains.gd").mark(a,[int(list[k].trim_prefix("e"))])
		if ids_=="common":g.feel.ambience.place=k/4%6
		Rags.dress(g,a)
		worst=maxi(worst,Time.get_ticks_usec()-t)
		if option("QA_TIMES",""):print("took ",list[k]," ",(Time.get_ticks_usec()-t)/1000.)
		settle(a,float(option("QA_WALK","0")),1.+.13*k)
		a.position=here+Vector3((k%cols-(cols-1)*.5)*step-4.5,0,(k/cols)*step*1.7)
		a.rotation.y=float(option("QA_YAW",".5"))
	print("dressed in ",(Time.get_ticks_usec()-began)/1000," ms, worst ",worst/1000.)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out+".jpg",.93)
	print("PASS []")
	quit()
