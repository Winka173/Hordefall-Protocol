extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(ok,msg):
	if not ok:errors.append(msg)
func snap(title):
	if DisplayServer.get_name()=="headless":return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/"+title+".png"))

func run():
	seed(7865)
	game.setting_fx=false
	game.sound.settings(false,false)
	game.choice("start")
	var craft=game.story.craft
	for i in 251:
		craft.fly(game,1./30)
		game.update_effects(1./30)
	check(craft.burnt.visible and not craft.rotor.visible and game.arena.wreckage.flying.size()>40,"rotor release")
	game.choice("skip")
	check(not craft.hull.visible and craft.burnt.visible and craft.loose_parts.size()==4,"disintegrated helicopter")
	for loose in craft.loose_parts:
		check(loose[0].visible and loose[0].position.distance_to(loose[2])<.01,"airframe at rest")
	for z in game.enemies:z.queue_free()
	game.enemies.clear()
	game.story.radio_time=0
	var w=game.arena.wreckage
	var house=w.targets[1]
	var wall=house.bounds[-2]
	var neighbour=house.bounds[-3]
	var approach=Vector2.DOWN.rotated(-wall[1])
	var start=wall[0]+approach*3.1
	game.player.position=game.world(start)
	game.aim=-approach
	game.player.rotation.y=atan2(game.aim.x,game.aim.y)
	game.track(0)
	game.story.district.reveal(start,.2)
	check(game.shot_limit(start,-approach,6.)<3.2,"wall before")
	await snap("house")
	for i in 2:
		game.shoot()
		game.update_effects(.09)
	check(house.hp[wall[4]]<house.max and house.hp[wall[4]]>0 and house.hp[-1]==house.max,"local damage")
	await snap("dent")
	game.gun=16
	game.player.equip(16,[])
	game.shoot()
	for i in 9:
		game.advance(.033)
		game.update_effects(.033)
	await snap("breach")
	check(house.hp.count(0.)==3 and house.hp[-2]==0 and house.parts[2].visible,"local destruction")
	check(game.resolve(neighbour[0],.34).distance_to(neighbour[0])>.1,"adjacent wall")
	check(game.shot_limit(neighbour[0]+approach*3,-approach,6)<3.2,"adjacent blocks")
	for i in 64:
		game.advance(.033)
		game.update_effects(.033)
	await snap("opening")
	check(game.resolve(wall[0],.34).distance_to(wall[0])<.01,"passable")
	check(game.shot_limit(start,-approach,5.)>4.9,"no ghost wall")
	var persistent=w.landed.size()
	check(persistent>21,"settled debris count")
	for i in 730:game.update_effects(.05)
	check(w.landed.size()>=persistent,"pieces after 36 seconds")
	var snapshot=w.landed.duplicate()
	print("Fragments after 36 seconds ",snapshot.size())
	var fracture=house.seeds.duplicate()
	var original_hp=house.hp.duplicate()
	game.checkpoint()
	game.start(true)
	w=game.arena.wreckage
	check(w.landed.size()==snapshot.size(),"fragment restore count")
	for i in mini(w.landed.size(),snapshot.size()):
		check(w.landed[i][1].is_equal_approx(snapshot[i][1]),"fragment restore position")
	check(w.targets[1].hp==original_hp,'all section health restored')
	check(w.targets[1].seeds==fracture,"fracture seeds")
	check(w.targets[1].hp.count(0.)==original_hp.count(0.) and w.targets[1].hp[-2]==0 and w.targets[1].hp[-3]>0,"save")
	game.player.position=game.world(game.story.target)
	game.story.update(game,.1)
	game.track(0)
	await snap("ruins")
	game.choice("interact")
	check(game.story.stage==1,"loot after destruction")
	game.player.position=game.world(start)
	game.track(0)
	game.story.district.reveal(start,.27)
	game.story.radio_time=0
	await snap("restored")
	for type in ["car","pole","fence"]:
		for t in w.targets:
			if t.kind==type:
				game.detonate(t.pos,3,233)
				check(t.hp.count(0.)==1,type)
	game.start(false,"range")
	game.player.position=Vector3(-1.4,0,2.76)
	game.track(0)
	var vehicle=game.arena.wreckage.targets[1]
	check(vehicle.kind=="car","range car")
	game.aim=game.flat(game.player).direction_to(vehicle.bounds[-1][0])
	game.player.rotation.y=atan2(game.aim.x,game.aim.y)
	await snap("vehicle")
	game.shoot()
	for i in 76:
		game.update_effects(.033)
		game.advance(.033)
		if i==12:await snap("metal")
	check(vehicle.hp[-1]==0 and vehicle.hp[0]==vehicle.max,"car front only")
	await snap("front")
	game.start(false,"range")
	for z in game.enemies:z.queue_free()
	game.enemies.clear()
	game.gun=16
	game.player.equip(16,[])
	game.aim=Vector2.RIGHT
	game.player.rotation.y=PI*.5
	game.player.position=Vector3(-3,0,0)
	game.track(0)
	for i in 4:game.spawn(i+1,Vector2(1,i*.85-.85))
	game.shoot()
	check(game.enemies.size()==0,"rocket kills")
	check(game.arena.wreckage.flying.size()>=24,"body parts")
	for i in 12:game.update_effects(.033)
	await snap("shatter")
	for i in 310:game.update_effects(.05)
	check(game.arena.wreckage.flying.is_empty() and game.arena.wreckage.landed.size()>=24,"body parts resting")
	game.blood=0
	game.spawn(4,Vector2(2,0))
	game.shoot()
	# With blood off a body still breaks, but only into dry parts.
	var wet=game.arena.wreckage.flying.any(func(f):
		var spec=f[0].get_meta("salvage",[""])
		return spec[0]=="body" and spec.size()<3)
	check(game.enemies.is_empty() and not wet,"gore setting")
	game.choice("reset_range")
	check(game.gun==16,"rocket in range")
	await snap("range")
	game.start(false,"story")
	game.choice("skip")
	game.story.zone=6
	game.begin(120)
	game.mobile=true
	game.story.update(game,.13)
	game.track(0)
	await snap("night")
	print("Crash, rifle, rocket, house, passage, checkpoint, loot, car, pole, fence, 4 kills, blood toggle and cleanup. Errors ",errors)
	await create_timer(.45).timeout
	quit(0 if errors.is_empty() else 1)

