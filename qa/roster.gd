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
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var o=g.op
	var c=o.C
	g.player.health=100000
	check(c.CLASSES.size()==16 and c.ENEMIES.size()==110 and c.BOSSES.size()==46 and c.ELITES.size()==32 and c.HORDES.size()==22 and c.EVENTS.size()==80,"catalog")
	for job in 16:
		o.build=o.Skills.new()
		var b=o.build
		b.job=job
		b.s.points=12
		for i in 12:b.learn(g,i)
		check(b.s.nodes.size()==12 and b.s.ultimate and b.s.points==0,"tree "+str(job))
		b.activate(g)
		b.activate(g)
		check(b.s.cool>0,"cooldown")
		b.tick(g,.025)
		for i in 6:g.tick(.026)
		for u in o.team.units:u.hp=0
		o.team.tick(g,.016)
		g.player.health=100000
		g.advance(.1)
		await process_frame
	print("16 trees / 192 nodes / 16 ultimates")
	for family in 4:
		for id in o.team.NAMES[family].size():
			var ok=o.team.add(g,family,id,Vector2(-1.,1.),5.,"test")
			check(ok,"ally")
			if not g.enemies:o.threat.spawn(g,Vector2(2,1),0,false,1)
			o.team.tick(g,.37)
			o.team.order(g)
			for u in o.team.units:u.hp=0
			o.team.tick(g,.02)
	for i in 12:
		o.support(g,i)
		if g.convoy.run:g.convoy.update_strike(g,4.)
		await process_frame
	print("44 friendly definitions / 12 support calls")
	g.blood=0
	for i in 110:
		kill()
		check(o.threat.spawn(g,g.resolve(Vector2(4,1),.42),2,false,i),"spawn "+str(i))
		var z=g.enemies.back()
		var weak=o.threat.Specimens.core(i)>=0
		check(weak==z.has_meta("core_hp") and weak==z.torso.has_node("RelayCore"),"model "+str(i))
		z.set_meta("ability",0.)
		o.threat.tick(g,.016)
		g.update_enemies(.018)
		g.damage(z,9999,Vector2.DOWN,true)
		var entry=g.account.encounters["enemy."+str(i)]
		check(entry.down>0 and o.s.map in entry.places,"missing enemy record "+str(i))
		if weak:check(z.get_meta("core_hp")==0 and entry.broken>0,"intact core "+str(i))
		g.advance(.2)
		if i%6==0:await process_frame
	kill()
	for i in 46:
		o.s.boss=i
		o.threat.boss(g,Vector2(2,1),i)
		var z=g.current_boss
		for phase in 3:
			z.health=z.vitality*[1.,.59,.24][phase]
			z.set_meta("ability",0.)
			o.threat.tick(g,.03)
			g.update_enemies(.017)
			g.player.health=100000
		kill()
		check(g.account.encounters["boss."+str(i)].down>0,"missing boss record "+str(i))
		await process_frame
	print("110 enemy profiles / 46 bosses")
	for id in 80:
		var e=o.director
		e.make(g,[id])
		var j=e.current()
		check(j and j.id==id,"event "+str(id))
		e.tick(g,.05)
		e.withdraw(g)
		check(not e.current(),"withdraw")
		if id%8==0:await process_frame
	await done()
