extends "perf.gd"
# Bodies drawn together (crowd.gd): same picture as one by one, nobody lost.
#   QA_ONLY=7   map   QA_FOES=18   foes   QA_SHOT=name   both pictures and the difference
func hordes(id,low,count):
	setting(low)
	g.run_seed=4415
	visit(id)
	g.op.director.withdraw(g)
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	var home=g.arena.area.start_point() if g.arena.area else Vector2.ZERO
	settle(home)
	seed(7)
	for i in count:
		var p=home+Vector2.from_angle(i*2.4)*(5.+i%5*1.3)
		g.op.threat.spawn(g,g.resolve(p,.47),0,false,i%9)
	for z in g.enemies:z.health=99999

func heap():return g.level.get_node("Crowd")
func skins():
	var out=[]
	for z in g.enemies+g.fallen:
		if is_instance_valid(z):out.append_array(z.find_children("*","MeshInstance3D",true,false))
	return out
func drawn():
	var n=0
	for key in heap().heaps:
		var h=heap().heaps[key]
		if h[0].visible:n+=h[1].visible_instance_count
	return n
# Every unseen part has its place in a heap.
func sound_(what):
	heap()._process(0.)
	var gone=skins().filter(func(n):return n.layers==0).size()
	check(gone==drawn(),"%s: %d parts unseen, %d drawn together"%[what,gone,drawn()])
	return gone

func look():
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	return [root.get_texture().get_image(),info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.mobile=false
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var shows=DisplayServer.get_name()!="headless"
	if shows:DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for id in option("QA_ONLY","7").split(","):
		id=int(id)
		for low in [false,true]:
			hordes(id,low,int(option("QA_FOES","18")))
			await measure(60,true)
			g.state="pause"
			g.set_process(false)
			var gone=sound_("walking")
			check(gone>40,"too few parts together: %d"%gone)
			if shows:
				var a=await look()
				var c=heap()
				c.set_process(false)
				for key in c.rows:c.single(c.rows[key])
				for key in c.heaps:c.heaps[key][0].visible=false
				var b=await look()
				var off=0
				var worst=0.
				for y in range(0,a[0].get_height(),2):
					for x in range(0,a[0].get_width(),2):
						var p=a[0].get_pixel(x,y)
						var q=b[0].get_pixel(x,y)
						var d=maxf(absf(p.r-q.r),maxf(absf(p.g-q.g),absf(p.b-q.b)))
						worst=maxf(worst,d)
						off+=int(d>.06)
				print("CROWD map ",id," low ",int(low)," foes ",g.enemies.size()," draw calls together ",a[1]," alone ",b[1],"; points that differ ",off," of ",a[0].get_width()*a[0].get_height()/4,", worst %.2f"%worst)
				if OS.has_environment("QA_SHOT"):
					a[0].save_png("res://../qa/perf-%s-%d-%d-a.png"%[option("QA_SHOT",""),id,int(low)])
					b[0].save_png("res://../qa/perf-%s-%d-%d-b.png"%[option("QA_SHOT",""),id,int(low)])
				c.set_process(true)
			var spent=[]
			for i in 200:
				var t=Time.get_ticks_usec()
				heap()._process(.016)
				spent.append((Time.get_ticks_usec()-t)*.001)
			print("   script ms median %.2f p95 %.2f"%[at(spent,.5),at(spent,.95)])
			g.set_process(true)
		# Cut, burst, felled: no piece may stay unseen.
		g.state="play"
		seed(11)
		var i=0
		while g.enemies and i<400:
			var z=g.enemies[i%g.enemies.size()]
			if i==12:
				for q in g.enemies:q.health=90
			g.damage(z,[14,40,120][i%3],Vector2.from_angle(i),i%4==0,i%5==0,["FIELD","BLAST","SHOTGUN"][i%3])
			g.player.health=120.
			g.tick(1./60.)
			await process_frame
			sound_("fight %d"%i)
			for piece in g.level.find_children("*","MeshInstance3D",true,false):
				if piece.layers==0 and not piece.has_meta("tile") and not under(piece):
					check(false,"a piece outside a body is unseen: "+str(piece.get_path()))
					i=999
					break
			i+=1
		check(g.enemies.is_empty() or i>=400 and i<900,"fight ended early")
		print("   fight: ",i," blows, left ",g.enemies.size()," lying ",g.fallen.size()," unseen ",sound_("after"))
	await done()

func under(n):
	while n:
		if n==g.arena:return true
		if n in g.enemies or n in g.fallen:return true
		n=n.get_parent()
	return false
