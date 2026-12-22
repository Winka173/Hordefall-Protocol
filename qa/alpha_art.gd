extends "operation.gd"

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.job=0
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.op.director.withdraw(g)
	for z in g.enemies:z.queue_free()
	g.enemies=[]
	var p=preload("res://district.gd").street(14.,0.)
	g.mobile=true
	g.player.position=g.surface(p)
	g.camera.position=g.world(p)+Vector3(0,23,27)
	g.camera.size=10.7
	g.expedition.phase=5
	g.expedition.battle=85.
	g.hud_arrival=0.
	g.story.radio_time=0.
	g.message_time=0.
	g.banner=0.
	for id in [1,8,9,16,24,37]:
		g.op.s.boss_adds=4
		g.op.threat.boss(g,p+Vector2(4.,1.6),id)
		var z=g.current_boss
		z.rotation.y=atan2(-4.,-1.6)
		z.set_meta("ability",0.)
		g.op.threat.alpha.shared=0.
		for k in 18:
			g.op.threat.alpha.tick(g,z,.043)
			g.update_enemies(.043)
		g.toast=0.
		await snap("rig"+str(id))
		g.op.threat.alpha.cleanup(z)
		g.enemies.erase(z)
		z.queue_free()
	await done()
