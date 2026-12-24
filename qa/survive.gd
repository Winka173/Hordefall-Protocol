extends SceneTree
var g
var errors=[]
func _initialize():
	g=preload("res://main.tscn").instantiate()
	g.preview=true
	root.add_child(g)
	run.call_deferred()

func check(cond,why):
	if not cond:errors.append(why)

func snap(label):
	if DisplayServer.get_name()=="headless":return
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/p19-"+label+".png"))

func done():
	g.sound.settings(false,false)
	g.menu()
	await process_frame
	print("FAIL " if errors else "PASS ",errors)
	quit(int(not errors.is_empty()))

func resume():
	g.checkpoint()
	g.menu()
	g.choice("hq")

func kill():
	for z in g.enemies.duplicate():g.damage(z,10000,Vector2.UP,true)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=int(OS.get_environment("QA_BATTLE_SEED")) if OS.has_environment("QA_BATTLE_SEED") else 5247
	var moving=OS.has_environment("QA_DODGE")
	var center=Vector2.ZERO
	g.job=2
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var o=g.op
	var prev=-1
	var peak=0
	var kills=0
	var patient=OS.has_environment("QA_EXPLORE")
	for f in (57000 if patient else 30000):
		var ex=g.expedition
		if g.state=="paths":
			g.choice("forge")
			if g.player.health<95:g.choice("heal18")
			for j in 3:g.choice("gear_0")
			g.choice("return")
			for j in 12:o.build.learn(g,j)
			g.bag.s.merge({"due":0,"tray":[]},true)
			g.choice("travel_0")
			check(g.state=="departure","missing travel animation")
			g.choice("skip")
			await process_frame
			continue
		if g.state=="decision":
			g.choice("evacuate")
			check(g.state=="departure","missing travel animation")
			g.choice("skip")
			break
		if g.state!="play":break
		if ex.phase!=prev:
			print("room=",g.room," phase=",ex.phase," time=",roundi(g.run_time_total)," kills=",g.kills," hp=",g.player.health," units=",o.team.units.size())
			prev=ex.phase
			if prev==4:center=g.flat(g.player)
		if moving and ex.phase in [4,5,6]:
			var dest=center
			if ex.phase!=6:dest+=Vector2.from_angle(g.run_time_total*1.1)*3.9
			g.move_id=0
			g.stick=(dest-g.flat(g.player)).limit_length(1.)
		elif moving:g.move_id=-1
		if (not patient and ex.available()) or ex.phase==6:g.interact()
		if g.state!="play":continue
		if g.enemies.size()>2 and o.build.s.cool<=0:g.choice("cast")
		var target=g.nearest(g.flat(g.player),14.)
		g.firing=target!=null
		if target:g.aim=g.flat(g.player).direction_to(g.flat(target))
		g.tick(1./30.)
		peak=maxi(peak,g.enemies.size())
		if f%90==0:await process_frame
		if f%600==0:
			if g.kills==kills and ex.phase>=4 and ex.phase<6:print("pending ",ex.horde.issued," left ",g.enemies.size()," lane ",ex.horde.lane)
			kills=g.kills
	print("state=",g.state," time=",g.run_time_total," hp=",g.player.health," peak=",peak," kills=",g.kills," score=",g.score," damage=",o.s.damage_taken)
	check(g.state in ["death","victory"],"stalled")
	await done()
