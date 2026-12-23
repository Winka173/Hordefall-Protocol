extends "operation.gd"

func shot(id):
	await snap(OS.get_environment("QA_TAG")+"dusk-"+id)

func run():
	g.mobile=true
	g.language=1
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.chosen_seed=4415
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	for j in 18:g.tick(.03333)
	await shot("crash")
	var q=g.story.spots[0].pos
	g.player.position=g.surface(g.resolve(q,.36))
	for j in 20:g.tick(.025)
	await shot("inside")
	for i in [0,1,4,5]:
		g.start(false,"classic")
		g.room=i
		g.begin(120)
		g.aim=Vector2(.84,-.55).normalized()
		g.banner=0.
		g.track(0.)
		for j in 6:
			g.spawn(1+j%5,Vector2.from_angle(j*.59-1.5)*(3.2+j*.82),0)
		await shot(str(i))
	g.arena.walls=[[Vector2(2,0),0.,Vector2(.34,1.)]]
	g.aim=Vector2.RIGHT
	g.track(.03)
	check(g.lamp.spot_range<3.,"light through cover")
	g.arena.walls.clear()
	g.track(.03)
	check(g.lamp.spot_range>=14.,"beam after breach")
	g.sound.settings(true,false)
	g.sound.pulse=0.
	g.sound.mix_threat(.01,0,false,25,true)
	check(g.sound.spatial[(g.sound.index+5)%6].stream==g.sound.samples.heartbeat,"heartbeat")
	g.sound.settings(false,false)
	check(g.sound.spatial.all(func(voice):return not voice.playing),"effects muted")
	# The same grenade near the truck should still produce a second blast.
	g.start(false,"range")
	g.player.position=g.surface(Vector2(-2.87,2.32))
	g.lob(g.flat(g.player),Vector2(1.,.6),135,.65)
	for j in 155:g.tick(1./30.)
	check(g.fx_field.stats.explosions>=2,"truck fuel chain")
	check(g.arena.terrain.height(Vector2(1.,.6))<-.44,"overlapping craters")
	await done()
