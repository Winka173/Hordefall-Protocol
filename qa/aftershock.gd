extends SceneTree
var game
var failures=[]
var frame=-1
var smooth="smooth" in OS.get_cmdline_user_args()
var dt=1./60 if smooth else 1./30
var sub=1
var test_only
# Keep the isolated crater clear of the drivable truck and its secondary fuel blast.
var center=Vector2(-1.,-.82)
var aim_at
var snap_frames=[145,240,265,310,333,354,373,388,414,445,475,479,495,518,530,552,572,604,615,626,673,706,742,781,812,833,874,925,986,1015,1048]
func _initialize():
	test_only="test" in OS.get_cmdline_user_args()
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	game.sound.settings(not test_only,false)
	game.setting_music=false
	game.language=1
	game.shake_setting=1

func check(ok,key):
	if not ok:
		failures.append(key)
		print("FAIL ",key)

func equip(id):
	game.gun=id
	game.ammo[id]=game.CAPACITY[id]
	game.player.equip(id,[])
	game.reload_time=0.
	game.shot_time=0.
	game.burst_left=0

func range_scene():
	game.start(false,"range")
	game.hud.visible=false
	game.mouse_mode=false
	game.mobile=false
	game.arena.wreckage.rng.seed=56

func _process(_delta):
	sub=(sub+1)%2 if smooth else 0
	if sub==0:frame+=1
	if frame==0 and sub==0:
		game.start(false,"story")
		game.mouse_mode=false
		game.mobile=false
		seed(111)
		game.arena.wreckage.rng.seed=57
	if frame<466:
		if game.state=="flight":
			game.story.craft.fly(game,dt)
			game.update_effects(dt)
		else:game.tick(dt)
		if frame==335 and sub==0:check(game.story.craft.recovery.joints.size()==2 and not game.player.weapon.visible,"crawl")
		if frame==445 and sub==0:check(game.state=="play" and game.player.weapon.visible and game.player.arms[0].visible,"control restored")
	elif frame<603:
		if frame==466 and sub==0:
			range_scene()
			game.player.position=Vector3(1.,0,1.36)
			equip(1)
		if frame==512 and sub==0:equip(2)
		if frame==548 and sub==0:equip(18)
		if frame==571 and sub==0:equip(19)
		aim_at=Vector2(-4.64+4.1*clampf((frame-475)/95.,0,1),-4.37)
		game.aim=game.flat(game.player).direction_to(aim_at)
		game.firing=sub==0 and frame in [475,479,483,487,491,495,499,503,518,530,552,561,572,576,580,584,588]
		game.tick(dt)
		game.camera.size=8.65
		game.camera.position+=Vector3(-1.36,0,-2.4)
	elif frame<810:
		if frame==603 and sub==0:
			range_scene()
			var wall=game.arena.wreckage.targets[0].bounds[-2]
			aim_at=wall[0]
			game.player.position=game.world(aim_at+Vector2.DOWN.rotated(-wall[1])*4.65)
			equip(1)
		if frame==620 and sub==0:equip(16)
		game.aim=game.flat(game.player).direction_to(aim_at)
		game.firing=sub==0 and frame in [610,615,623]
		game.tick(dt)
		game.camera.size=10.71
		game.camera.position+=game.world((aim_at-game.flat(game.player))*.58)
		if frame==790 and sub==0:
			check(not game.fx_field.burning_debris.is_empty(),"house burns after blast")
			check(game.arena.wreckage.targets[0].hp.has(0.),"wall opened")
	elif frame<1065:
		if frame==810 and sub==0:
			range_scene()
			game.player.position=game.surface(center+Vector2(-3.87,1.72))
			equip(15)
		game.aim=game.flat(game.player).direction_to(center)
		if frame==814 and sub==0:
			game.lob(game.flat(game.player),center,135,.65)
			game.sound.play("shotgun")
		game.firing=false
		if frame>983 and frame<1047:
			var dir=game.flat(game.player).direction_to(center+Vector2(2.17,-.96))
			game.move_id=1
			game.stick=Vector2(dir.x,dir.y/1.48).normalized()*(3.15/5.16)
			game.aim=dir
		else:game.stick=Vector2.ZERO
		game.tick(dt)
		game.camera.position=game.world(center)+Vector3(0,23,27)
		game.camera.size=9.85
		if frame==981 and sub==0:
			var terrain=game.arena.terrain
			check(game.fx_field.stats.explosions==1,"isolated grenade")
			var depth=terrain.height(center)
			check(depth<-.28 and depth>-.43,"ground displaced")
			var highest=0.
			for i in 100:highest=maxf(highest,terrain.height(center+Vector2.from_angle(i*.0628)*1.35))
			check(highest>.046,"raised rim")
			check(terrain.height(center+Vector2(3.,0))==0.,"surrounding ground")
			print("Crater depth ",depth," rim ",highest)
		if frame==1023 and sub==0:check(game.player.position.y<-.27,"player in crater")
	elif smooth and frame<1290:
		if frame==1065 and sub==0:
			range_scene()
			game.player.position=Vector3(1.4,0.,1.54)
			game.move_id=1
			equip(1)
		var time=(frame-1065+sub*.5)/30.
		game.aim=game.flat(game.player).direction_to(Vector2(-3.5+sin(time*1.75),-4.25))
		game.stick=Vector2(-.68,0.) if time<1.1 else (Vector2(.59,.19) if time>3.4 and time<5. else Vector2.ZERO)
		game.firing=time<1.2 or (time>3.1 and time<4.7) or (time>5.7 and time<6.54)
		if frame==1105 and sub==0:game.reload()
		if frame==1183 and sub==0:game.dash()
		if frame==1223 and sub==0:game.switch_gun(0)
		game.tick(dt)
		game.camera.size=7.89
		game.camera.position+=Vector3(-.4,0,-1.6)
	elif smooth and frame<1530:
		if frame==1290 and sub==0:
			game.start(false,"story")
			game.choice("skip")
			game.story.zone=10
			game.room=6
			game.begin(120)
			game.hud.visible=true
			game.mobile=false
			game.mouse_mode=false
			game.move_id=1
			for id in [0,2,4]:
				game.player.position=game.world(game.story.spots[id].pos)
				game.story.update(game,dt)
				game.choice("interact")
			game.player.position=Vector3(5.91,0,0)
			game.fx_field.fire(game,Vector2(3.42,1.54),6.)
			game.spawn(2,Vector2(2.,-3.))
			game.spawn(4,Vector2(-4.,-4.))
			game.spawn(6,Vector2(-7.,-2.))
		game.stick=Vector2.LEFT*.8 if frame>1336 and frame<1381 else Vector2.ZERO
		var z=game.nearest(game.flat(game.player),16)
		if z:game.aim=game.flat(game.player).direction_to(game.flat(z))
		game.firing=z!=null and frame>1320
		game.tick(dt)
		if frame==1320:check(game.fx_field.defense.visible and game.story.guard_time==0.,"outside")
		if frame==1410:check(game.story.guard_time>0. and game.fx_field.defense.visible,"inside")
	if test_only and sub==0 and frame in snap_frames:capture.call_deferred(frame)
	if frame==(1521 if smooth else 1057) and sub==0:game.sound.settings(false,false)
	if frame==(1530 if smooth else 1065) and sub==0:
		print("Recovery, fire, material impact and terrain. ",failures)
		quit(int(not failures.is_empty()))
	return false

func capture(id):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/ac14-"+str(id)+".png"))
