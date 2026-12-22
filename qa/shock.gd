extends SceneTree
var game
var fail=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	test.call_deferred()

func check(ok,what):
	if not ok:fail.append(what)

func snap(name):
	if DisplayServer.get_name()=="headless":return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/"+name+".png"))

func test():
	game.sound.settings(false,false)
	for low in [false,true]:
		game.reduced=low
		game.mobile=false
		game.language=1
		game.shake_setting=0
		for percent in [0.1,0.5,0.9]:
			var a=game.Pyro.Shock.arrival(percent)
			check(is_equal_approx(game.Pyro.Shock.radius(a/game.Pyro.Shock.DURATION),percent),"arrival time")
		game.apply_options()
		game.start(false,"range")
		game.mouse_mode=false
		game.player.position=Vector3(0,0,4.8)
		game.track(0)
		var pose=game.camera.position
		for z in game.enemies:z.queue_free()
		game.enemies.clear()
		for p in [Vector2(1,0),Vector2(-4,0),Vector2(7,0)]:game.spawn(1,p)
		var w=game.arena.wreckage
		var original=Transform3D(Basis.from_scale(Vector3.ONE*.48),Vector3(-2,.1,0))
		w.store_mesh(game,["fragment",0,"b64623"],original)
		game.burst(Vector2.ZERO,1.)
		for i in 156:
			game.update_effects(1./30)
			game.track(0)
			if i==2:
				check(game.enemies[0].knock.x>0 and game.enemies[1].knock==Vector2.ZERO,"near before far")
			if i==10:
				check(absf(game.enemies[1].knock.x)<absf(game.enemies[0].knock.x),"distance falloff")
				check(game.enemies[1].knock.x<0 and game.enemies[2].knock==Vector2.ZERO,"wave range")
			if i in [3,9,17,27,43,68] and not low:await snap("wave"+str(i))
			if i==13 and low:await snap("wave-low")
		check(w.landed.size()>1 and w.landed[0][0]==["fragment",0,"b64623"] and w.landed[0][1].origin.x<original.origin.x,"ground fragments displaced")
		check(game.camera.position==pose,"shake disabled")
		check(game.enemies[0].health==game.enemies[0].vitality,"no double damage")
		check(game.pyro.groups.all(func(g):return g.mm.visible_instance_count==0 and g.items.is_empty()),"effect cleanup")
		check(game.pyro.shock.waves.is_empty() and game.pyro.lights.all(func(l):return not l[0].visible),"wave cleanup")
		# A at impact, C tongues during the handoff and C alone on the ground.
		game.burst(Vector2.ZERO,1.)
		game.update_effects(.09)
		var hot=game.pyro.groups[game.Pyro.BURST_BALL]
		var wind=game.pyro.groups[game.Pyro.TONGUE]
		check(hot.mm.visible_instance_count>0 and wind.mm.visible_instance_count==0,"initial burst")
		game.update_effects(.44)
		check(hot.mm.visible_instance_count>0 and wind.mm.visible_instance_count>0,"overlap")
		for j in 7:game.fx_field.fire(game,Vector2(-3+j,0),5.)
		for step in 105:
			game.fx_field.track(game,1./30)
			game.update_effects(1./30)
		check(hot.mm.visible_instance_count==0 and wind.mm.visible_instance_count>0,"sustained fire")
		check(game.pyro.fire_lights.any(func(l):return l.visible)==(not low),"trail lighting")
		game.fx_field.extinguish(Vector2.ZERO,10.)
		for step in 115:game.update_effects(1./30)
		check(not game.pyro.glow.visible and game.pyro.fire_lights.all(func(l):return not l.visible),"extinguished")
		for i in 18:game.burst(Vector2.from_angle(i*2.4)*6,1.)
		game.update_effects(.04)
		for g in game.pyro.groups:check(g.mm.visible_instance_count<=g.mm.instance_count,"cap")
		game.pyro.reset()
		check(game.pyro.groups.all(func(g):return g.mm.visible_instance_count==0),"reset")
		await process_frame
	print("Shock propagation / falloff / recovery / no shake / debris / caps. ",fail)
	quit(int(not fail.is_empty()))

