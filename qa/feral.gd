extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()
func check(ok,msg):
	if not ok and not msg in errors:errors.append(msg)
func snap(name):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/f16-"+str(name)+".png"))
func clear():
	for z in game.enemies:z.queue_free()
	game.enemies.clear()
func run():
	game.sound.settings(false,false)
	game.setting_music=false
	game.setting_fx=false
	game.language=1
	game.start(false,"range")
	game.mouse_mode=false
	game.mobile=true
	game.armory()
	game.chosen_page=3
	await snap("guns")
	for i in range(25,33):
		game.choice("gun_"+str(i))
		game.aim=Vector2.UP
		game.shoot()
		check(game.ammo[i]==game.CAPACITY[i]-1,"fire "+str(i))
		if i==30:check(game.incidents.filter(func(e):return e[1]=="shell").size()==3,"mortar")
		for j in 26:game.tick(1./30)
		game.armory()
	game.choice("gun_25")
	game.choice("reset_range")
	game.choice("feral")
	check(game.enemies.size()==8 and game.training_pack,"pack")
	game.tick(.016)
	await snap("pack")
	game.start(false,"range")
	game.mouse_mode=false
	game.mobile=false
	game.hud.visible=false
	game.training_pack=true
	clear()
	for id in range(21,29):
		clear()
		for pool in game.pools:pool[4]=-2.
		game.update_effects(.01)
		game.spawn(1,Vector2(-1.2,-1.95 if id in [26,28] else -3.28),id)
		var z=game.enemies.back()
		z.variant_timer=0.
		z.cooldown=.5
		var jumped=false
		var fired=false
		var acid=false
		var strike=false
		for i in 83:
			game.tick(1./60)
			jumped=jumped or z.airborne>0
			fired=fired or game.incidents.any(func(e):return e[1]=="volley")
			acid=acid or not game.pools.is_empty()
			strike=strike or game.incidents.any(func(e):return e[1]=="smash")
			game.camera.position+=Vector3(-.45,0,-1.)
			game.camera.size=6.4
			if i==35 or i==64 and id in [23,24]:await snap(str(id)+"-"+str(i))
		if id in [22,25,27]:check(jumped,"jump "+str(id))
		if id==23:check(fired,"blood")
		if id==24:check(acid,"acid")
		if id in [26,28]:check(strike,"slam "+str(id))
		print(id," ",game.MUTANTS[id]," jump ",jumped," spit ",fired," acid ",acid," slam ",strike)
	clear()
	for fps in [30,60,120]:
		game.player.position=Vector3.ZERO
		game.aim=Vector2.UP
		game.move_id=1
		game.stick=Vector2.RIGHT
		game.dash_wait=0.
		game.tick(1./fps)
		game.dash()
		for i in int(.51*fps):
			game.tick(1./fps)
			game.camera.size=5.3
			if fps==60 and i in [3,6,9,12,15,18,22]:await snap("roll"+str(i))
		check(game.player.pivot.position.is_zero_approx() and game.player.roll_elapsed<0.,"roll"+str(fps))
	game.start(false,"story")
	game.choice("skip")
	game.primary=6
	game.ammo[6]=9
	game.checkpoint()
	game.saved.ammo.resize(25)
	game.start(true)
	check(game.ammo.size()==33 and game.ammo[6]==9 and game.ammo[32]==12,"ammo migration")
	print("Feral checks ",errors)
	quit(int(not errors.is_empty()))
