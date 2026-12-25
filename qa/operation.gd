extends SceneTree
var g
var errors=[]
func _initialize():
	g=preload("res://main.tscn").instantiate()
	g.preview=true
	# Scripted runs keep the plain region. QA_RHYTHM=1 draws the middle part as in play.
	preload("res://rhythm.gd").always=OS.has_environment("QA_RHYTHM")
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
	g.setting_music=false
	g.setting_fx=false
	g.mobile=true
	g.chosen_seed=4242
	await snap("menu")
	g.choice("hq")
	await snap("brief")
	g.choice("forward")
	g.choice("deploy")
	g.choice("skip")
	check(g.op.enabled and g.op.build.job==1,"deployment")
	g.tick(.016)
	await snap("start")
	g.op.director.make(g,[0,1,16])
	var e=g.op.director
	g.player.position=g.world(e.current().pos)
	g.tick(.016)
	g.interact()
	check(e.current().status=="engaged","outpost")
	g.choice("cast")
	for i in 18:
		kill()
		e.tick(g,1.)
	check(g.op.s.defense and g.op.s.events==1,"defended")
	e.tick(g,10.)
	g.player.position=g.surface(e.current().pos)
	# The infected around the soldiers have to go first.
	for i in 12:
		e.tick(g,.5)
		kill()
	g.tick(.016)
	g.interact()
	check(g.op.s.rescued==1,"rescue")
	# With a bag the crate opens for whoever stands at it, without a button.
	for i in 400:
		if e.index>2:break
		if e.current():g.player.position=g.surface(e.current().pos)
		e.tick(g,.1)
	check(g.op.s.events==3,"supply")
	g.player.position=Vector3.ZERO
	resume()
	await process_frame
	check(g.op.team.units.size()>=2 and g.op.s.events==3,"resumed support")
	g.choice("skills")
	g.choice("node_0")
	await snap("skills")
	g.choice("forge")
	g.choice("gear_0")
	await snap("forge")
	g.choice("return")
	for room in 4:
		var ex=g.expedition
		ex.update(g,ex.opens+1.)
		g.interact()
		check(ex.phase==3,"manual "+str(room))
		# Long enough for a middle part nobody works on (QA_RHYTHM).
		for i in 3200:
			ex.update(g,.1)
			if ex.phase==5:break
			if i%7==0:kill()
			if i%120==0:await process_frame
		print("room ",room," map ",g.op.s.map," beat ",ex.beat.s.kind," s ",roundi(ex.battle)," phase ",ex.phase," issue ",ex.horde.issued," cleared ",ex.horde.cleared," hp ",g.player.health)
		if ex.phase!=5:
			errors.append("boss missing")
			break
		if room==2:
			g.damage(g.current_boss,155,Vector2.RIGHT)
			var hp=g.current_boss.health
			resume()
			await process_frame
			check(g.current_boss.health==hp,"boss hp")
			ex=g.expedition
		kill()
		ex.update(g,.03)
		g.interact()
		check(g.state==("paths" if room<3 else "decision"),"gate "+str(room))
		if room==0:
			await snap("paths")
			resume()
			await process_frame
			check(g.state=="paths","resume routes")
		if room<3:
			g.bag.s.merge({"due":0,"tray":[]},true)
			g.choice("travel_0")
			check(g.state=="departure","missing travel animation")
			g.choice("skip")
			await process_frame
			check(g.room==room+1 and g.state=="play" and g.op.build.job==1,"next")
	check(g.op.s.won,"final win")
	await snap("decision")
	var level=g.level
	g.choice("stay")
	check(g.op.s.endless and g.level==level,"stay")
	for i in 950:
		g.expedition.update(g,.1)
		if i%20==0:kill()
		if i%80==0:await process_frame
	resume()
	await process_frame
	check(g.op.s.tier==2 and g.op.s.won and g.op.s.endless,"tier")
	await snap("endless")
	g.player.health=0
	g.tick(.017)
	check(g.account.wins==1 and g.account.history.size()==1 and g.account.history[0].win,"death after victory")
	await snap("result")
	g.choice("retry")
	g.choice("deploy")
	g.choice("skip")
	check(g.op.enabled and g.op.build.s.nodes.is_empty() and not g.op.s.won and not g.scrap,"reset")
	await done()
