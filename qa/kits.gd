extends "operation.gd"
# Class kits found weak or excessive by qa/balance.gd.
func foe(p,kind=1,hp=5000):
	g.spawn(kind,p,0,true)
	var z=g.enemies[-1]
	z.health=hp
	z.vitality=hp
	z.stride=0.
	return z

func deploy(job):
	g.menu()
	g.account.classes=range(16)
	g.job=job
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	for z in g.enemies.duplicate():g.damage(z,100000,Vector2.UP,true)
	g.enemies.clear()
	g.bag.take_gun(g,g.op.build.START[job],1)

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	# A launcher must reach an enemy at any distance along the aim.
	deploy(7)
	check(g.gun==15,"launcher "+str(g.gun))
	var p=g.flat(g.player)
	for d in [1.2,2.5,4.5,7.]:
		var z=foe(p+Vector2(0,d))
		var other=foe(p+Vector2(0,-3.))
		g.aim=Vector2.DOWN
		check(g.lob_target(p)==z,"target at %.1f"%d)
		g.ammo[15]=6
		var hp=g.player.health
		g.shoot()
		for i in 30:g.advance(1./30.)
		check(z.health<5000,"no damage at %.1f"%d)
		check(g.player.health==hp,"own shell hurt the player at %.1f"%d)
		for e in [z,other]:
			g.enemies.erase(e)
			e.queue_free()
	# Cold interrupts an alpha for 1.2 s in every 6.2 s.
	g.op.threat.boss(g,p+Vector2(0,6),7)
	var boss=g.current_boss
	var held=0.
	for i in 372:
		boss.frozen=1.31
		g.thaw(boss,1./30.)
		if boss.frozen>0.:held+=1./30.
	check(held>1.5 and held<2.8,"alpha frozen %.2f of 12.4 s"%held)
	# The Necromancer raises after RAISE own kills, others never do.
	deploy(10)
	var n=g.op.team.units.size()
	for i in g.op.build.RAISE:g.op.build.on_kill(g,foe(g.flat(g.player)+Vector2(0,3)))
	check(g.op.team.units.size()==n+1,"raise count")
	await done()
