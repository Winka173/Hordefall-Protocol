extends "screens.gd"
# Photographs the fight HUD on a phone: horde, allies, event, support, one and
# two Alphas, by day and by night. Uses the options of screens.gd.
func play(seconds,shoot=true,hp=84.):
	for i in int(seconds*30):
		g.player.health=hp
		var best=null
		for z in g.enemies:
			if best==null or g.flat(z).distance_to(g.flat(g.player))<g.flat(best).distance_to(g.flat(g.player)):best=z
		if best:g.aim=(g.flat(best)-g.flat(g.player)).normalized()
		g.firing=shoot
		if g.state!="play":g.op.panel(g,"play")
		g.tick(1./30.)

func clean():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func ring(n,near,far):
	for i in n:
		var p=g.resolve(g.flat(g.player)+Vector2.from_angle(i*2.4)*lerpf(near,far,i/float(n)),.5)
		g.op.threat.spawn(g,p,1.,true)

func stage(night,name):
	g.job=3
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.arena.night=night
	g.op.weather.light(g.arena)
	var ex=g.expedition
	g.op.s.calls=2
	g.op.build.s.points=1
	g.attach(0)
	g.attach(11)
	play(2.)
	await note(name+"-explore")
	g.choice("cast")
	ring(10,4.,9.)
	play(1.2)
	await note(name+"-event")
	ex.prepare(g,true)
	ex.battle=ex.PREP-.1
	play(3.)
	ring(26,3.,10.)
	play(1.6)
	await note(name+"-horde")
	g.choice("call")
	ring(12,3.,9.)
	play(1.5)
	await note(name+"-support")
	clean()
	ex.phase=ex.Phase.BOSS_ENCOUNTER
	g.op.threat.boss(g,g.resolve(g.flat(g.player)+Vector2(5,2),.8),3)
	ring(6,4.,8.)
	play(3.4)
	await note(name+"-boss")
	g.op.threat.boss(g,g.resolve(g.flat(g.player)+Vector2(-6,1),.8),9,40)
	play(3.)
	await note(name+"-two")
	g.player.health=18.
	g.injure(7,"ACID",null,"enemy.33","")
	await note(name+"-hurt")
	clean()
	g.current_boss=null
	ex.phase=ex.Phase.EXTRACTION_READY
	ex.rewarded=true
	play(1.,false)
	await note(name+"-exit")
	g.menu()

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		quit(1)
		return
	g.hud.set_script(load("res://../qa/trace_hud.gd"))
	g.hud.game=g
	g.hud._ready()
	lang=int(OS.get_environment("QA_LANG")) if OS.has_environment("QA_LANG") else 1
	tag=OS.get_environment("QA_SHEET") if OS.has_environment("QA_SHEET") else "fight"
	only=Array(OS.get_environment("QA_ONLY").split(",",false))
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=not OS.has_environment("QA_DESKTOP")
	g.language=lang
	if OS.has_environment("QA_TEXT"):g.text_scale=float(OS.get_environment("QA_TEXT"))
	await stage(false,"day")
	await stage(true,"night")
	sheet()
	check(g.state=="menu","back to menu")
	await done()
