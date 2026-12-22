extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(ok,key):
	if not ok:errors.append(key)

func run():
	game.setting_fx=false
	game.setting_music=false
	game.sound.settings(false,false)
	for when in [0.,8.03,10.46,11.66,12.58,13.9]:
		game.start(false,"story")
		var craft=game.story.craft
		craft.t=when
		craft.fly(game,.01)
		game.choice("skip")
		check(game.state=="play" and game.player.visible and game.player.weapon.visible,"skip %s"%when)
		check(craft.recovery.joints.is_empty() and game.player.arms.all(func(a):return a.visible),"rig after skip %s"%when)
		check(game.player.pivot.position.is_zero_approx() and craft.burnt.visible,"pose after skip")
		check(game.arena.terrain.height(Vector2(-7.2,-3.68))<-.5,"crash crater")
		await process_frame
	var samples=[]
	for fps in [30,60,120]:
		game.start(false,"range")
		game.player.equip(1,[])
		game.gun=1
		game.mouse_mode=false
		game.aim=Vector2.DOWN
		game.firing=true
		game.shake_setting=0
		game.move_id=0
		game.stick=Vector2.ZERO
		var time=0.
		var origin=game.camera.position
		while game.ammo[1]>0 and time<5.:
			game.tick(1./fps)
			time+=1./fps
			check(game.gun_fx.entries.size()<=game.GunFX.CAP,"tracer budget")
		game.firing=false
		print(fps," camera ",origin," to ",game.camera.position," ammo ",game.ammo[1])
		check(game.ammo[1]==0 and game.camera.position.is_equal_approx(origin),"empty rifle and steady camera "+str(fps))
		samples.append(time)
		for n in fps:game.update_effects(1./fps)
		check(game.gun_fx.entries.is_empty() and game.gun_fx.mm.visible_instance_count==0,"tracer cleanup")
		await process_frame
	check(samples.max()/samples.min()<1.05,"rate")
	print("Rifle 38 shots at 30/60/120 FPS ",samples)
	for low in [true,false]:
		game.reduced=low
		game.start(false,"range")
		game.mouse_mode=false
		var w=game.arena.wreckage
		var car=w.targets[1]
		var pt=car.bounds[-1][0]
		game.aim=game.flat(game.player).direction_to(pt)
		game.gun=1
		game.player.equip(1,[])
		game.firing=true
		game.tick(1./30)
		check(game.gun_fx.entries.any(func(v):return v[8].length()>1. and v[5]>.13),"metal sparks")
		game.burst(Vector2(1,0),1.)
		game.burst(Vector2(1,0),.59)
		var ground=game.arena.terrain
		check(ground.height(Vector2(1,0))<-.5,"overlap")
		game.choice("reset_range")
		check(not game.arena.terrain.changed and game.gun_fx.entries.is_empty(),"reset clears impacts")
		await process_frame
	print("Skip / fire rate / debris / tracer checks. ",errors)
	quit(int(not errors.is_empty()))
