extends "flesh_shot.gd"
# A few seconds of real play on the sample spot, steered by a plain hand:
# keep away from the infected, aim at the nearest, roll when they are close.
# Start with --write-movie x.avi --fixed-fps 30 and "-- --flesh".
#   QA_TYPES kinds of infected, QA_SECONDS, QA_HOURS (one), QA_SIZES (one), QA_GUN, QA_FOES
var size=18.8

func hold():g.camera.size=size

func more(n):
	while g.enemies.filter(func(z):return z.health>0).size()<n:
		var at=g.flat(g.player)+Vector2.from_angle(randf()*TAU)*Vector2(9.5,7.)
		var ids=option("QA_TYPES","0,0,0,3,7,10,5,6,30,20,41,26").split(",")
		var id=int(ids[randi()%ids.size()])
		var row=preload("res://threat.gd").BODIES[id]
		g.spawn(row[0],g.resolve(at,.45),row[1],true)
		var z=g.enemies[-1]
		z.set_meta("type_id",id)
		z.set_meta("ability",4.)
		preload("res://specimens.gd").mount(z,id)
		g.feel.Rags.dress(g,z)

func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=true
	g.mouse_mode=false
	g.chosen_seed=int(option("QA_MAP_SEED","4415"))
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	g.banner=0.
	place(option("QA_SPOT","start"))
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	seed(5)
	size=float(option("QA_SIZES","18.8"))
	sky(0,float(option("QA_HOURS","12")))
	var gun=int(option("QA_GUN","1"))
	g.gun=gun
	g.primary=gun
	g.player.equip(gun,g.parts)
	RenderingServer.frame_pre_draw.connect(hold)
	g.preview=false
	g.state="play"
	g.set_process(true)
	var home=g.flat(g.player)
	var spin=0.
	for i in int(float(option("QA_SECONDS","9"))*30):
		more(int(option("QA_FOES","9")))
		g.hud.visible=false
		g.banner=0.
		g.player.health=100.
		g.ammo[gun]=maxi(g.ammo[gun],5)
		var p=g.flat(g.player)
		var foe=g.nearest(p,9.)
		g.firing=foe!=null and i%75>14
		if foe:g.aim=g.aim.slerp(p.direction_to(g.flat(foe)),.35).normalized()
		var away=Vector2.ZERO
		for z in g.enemies:
			var gap=p-g.flat(z)
			if z.health>0 and gap.length()<4.:away+=gap.normalized()*(4.-gap.length())
		spin+=.02
		var way=away*.8+(home-p)*.16+Vector2.from_angle(spin)*.8
		g.move_id=0
		g.stick=Vector2(way.x,way.y/1.48).limit_length(1.)
		if foe and p.distance_to(g.flat(foe))<1.7 and g.dash_wait<=0.:g.dash()
		if i%30==0:print(g.state," ",g.flat(g.player).round()," foes ",g.enemies.size()," kills ",g.kills)
		await process_frame
	RenderingServer.frame_pre_draw.disconnect(hold)
	g.set_process(false)
	await process_frame
	print("PASS []")
	quit()
