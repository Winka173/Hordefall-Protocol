extends "silhouette.gd"
# What a crowd costs the processor: 25 infected walking for 240 frames.
# Run with and without "-- --flesh" and compare.
func run():
	g.start(false,"range")
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.set_process(false)
	var list=[]
	var here=g.player.position
	for k in 25:
		var ids=Array(option("QA_IDS","0,0,0,3,5,7,10,30,20,41").split(","))
		var id=int(ids[k%ids.size()])
		var row=preload("res://threat.gd").BODIES[id]
		var a=Actor.new()
		g.level.add_child(a)
		a.create(row[0])
		if row[1]>0:a.costume(row[1])
		a.vitality=40.
		a.set_meta("type_id",id)
		a.set_meta("look",k*2659+311)
		preload("res://specimens.gd").mount(a,id,true)
		preload("res://rags.gd").dress(g,a)
		a.position=here+Vector3((k%5-2)*1.4,0,(k/5-2)*1.4)
		list.append(a)
	for i in 5:await process_frame
	var joints=0
	var bones=0
	for i in 240:
		var t=Time.get_ticks_usec()
		for a in list:a.animate(1./60.,1.4,0.)
		joints+=Time.get_ticks_usec()-t
		t=Time.get_ticks_usec()
		for a in list:
			if a.flesh and not a.flesh.puppet:a.flesh._process(1./60.)
		bones+=Time.get_ticks_usec()-t
	print("per frame: animate %.2f ms, bones %.2f ms"%[joints/240000.,bones/240000.])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	var slow=[]
	var last=Time.get_ticks_usec()
	for i in 300:
		for a in list:a.animate(1./60.,1.4,0.)
		await process_frame
		var now=Time.get_ticks_usec()
		slow.append((now-last)/1000.)
		last=now
	slow=slow.slice(100)
	slow.sort()
	print("draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," frame ms middle ",slow[100]," worst tenth ",slow[180])
	print("PASS []")
	quit()
