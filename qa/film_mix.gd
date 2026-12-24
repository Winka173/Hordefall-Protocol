extends "film.gd"
# Every element with every form at the camera of a real run, one picture each.
#   QA_AT=frames after the first round   QA_GUN=n   QA_OUT=folder   QA_NIGHT=1
func run():
	enter()
	clean()
	out=env("QA_OUT","user://")
	DirAccess.make_dir_recursive_absolute(out)
	g.hud.visible=false
	g.preview=false
	g.set_process(true)
	for i in 80:await process_frame
	var spot=open_ground()
	if env("QA_NIGHT",""):
		g.op.s.clock=24.
		g.arena.night=true
	var gun=int(env("QA_GUN","1"))
	var after=int(env("QA_AT","14"))
	for e in 4:
		for f in 5:
			clean()
			g.mix.sweep()
			g.pyro.reset()
			g.sparks.clear()
			g.mix.core=e
			g.mix.form=f
			g.gun=gun
			g.primary=gun
			g.player.equip(gun,g.parts)
			g.player.position=g.surface(spot+Vector2(-1.,3.4))
			focus=spot+Vector2(1.6,-1.2)
			for i in 6:
				var z=place([1,2,3,1,2,3][i],g.resolve(focus+Vector2((i%3-1)*1.35,-(i/3)*1.5),.4),i)
				z.health=300.
				z.vitality=300.
			g.track(1.)
			g.walking=Vector2.ZERO
			for t in after:
				g.aim=g.flat(g.player).direction_to(focus)
				g.player.health=9999.
				for z in g.enemies:z.cooldown=9.
				g.ammo[gun]=50
				g.reload_time=0.
				if g.shot_time<=0.:g.shoot()
				await process_frame
			await still("m%d%d"%[e,f],true)
	print("PASS []")
	quit()
