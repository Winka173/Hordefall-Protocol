extends SceneTree
var game
var errors=[]
func _initialize():
	if not OS.get_user_data_dir().replace("\\","/").contains("/qa/profile-test/"):
		print("Requires isolated qa/profile-test")
		quit(1)
		return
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
	game.language=1
	game.setting_fx=false
	game.setting_music=false
	game.mobile=true
	game.reduced=true
	game.apply_options()
	game.choice("options")
	game.choice("advanced")
	await snap("controls")
	game.choice("settings")
	game.choice("back")
	game.choice("start")
	game.choice("skip")
	await snap("story-vi")
	var w=game.arena.wreckage
	var house=w.targets[1]
	game.detonate(house.bounds[-2][0],3.,155.)
	game.damage(game.enemies[0],245,Vector2.UP,true,true)
	for i in 550:w.fragment(game,Vector3.UP,Vector2.from_angle(i)*4,3.,0,"967651",.35,1.)
	check(w.flying.size()<=74 and w.landed.size()>=476,"overflow")
	for i in 1080:
		w.update(game,1./30)
	var original_heights=game.arena.terrain.cells.duplicate()
	var hot=game.fx_field.burning_debris.duplicate(true)
	check(not hot.is_empty(),"burning bay before reload")
	var previous=w.landed.duplicate()
	var count=previous.size()
	check(count>=550 and w.flying.is_empty(),"linger")
	game.scrap=103
	game.shop()
	var prior=game.scrap
	game.choice("pin")
	game.choice("roll")
	check(game.scrap==prior and game.supply.locked,"pin")
	game.choice("insurance")
	game.choice("contract")
	game.choice("tune")
	await snap("shop-vi")
	game.state="play"
	game.preview=false
	game.checkpoint()
	game.preview=true
	game.saved={}
	game.preview=false
	game.read_save()
	game.preview=true
	game.start(true)
	w=game.arena.wreckage
	check(game.arena.terrain.cells==original_heights,"ground after disk reload")
	check(game.fx_field.burning_debris==hot,"burning bay after disk reload")
	game.fx_field.extinguish(house.bounds[-2][0],5.)
	check(game.fx_field.burning_debris.is_empty(),"debris extinguished")
	check(game.supply.bonus==1 and game.supply.policy==1 and game.supply.quota==15,"shop saved")
	print("Disk fragments ",count," / ",w.landed.size())
	check(w.landed.size()==count,"count after disk reload")
	for i in mini(count,w.landed.size()):
		if not w.landed[i][1].is_equal_approx(previous[i][1]):
			check(false,"pose "+str(i))
			break
	game.preview=false
	game.change_profile()
	check(game.profile==1 and game.saved.is_empty(),"isolation")
	game.change_profile()
	game.change_profile()
	check(game.profile==0 and game.saved.has("salvage"),"switch")
	game.preview=true
	game.story.zone=1
	game.begin(120)
	w=game.arena.wreckage
	var pumps=w.targets.filter(func(t):return t.kind=="pump")
	check(pumps.size()>=2,"pumps")
	var p=pumps[0].bounds[0][0]
	game.player.position=game.world(p+Vector2.RIGHT*3.)
	game.track(0)
	game.story.radio_time=0.
	w.hit(game,pumps[0],0,p,134.,Vector2.RIGHT)
	check(game.fx_field.oil.size()==8,"spill")
	game.checkpoint()
	game.start(true)
	check(game.fx_field.oil.size()==8 and not game.fx_field.warnings.is_empty(),"saved fuel")
	game.tool=5
	game.use_tool()
	check(game.fx_field.warnings.all(func(item):return item[1]!="fuel"),"extinguish")
	game.fx_field.ignite(game,p,2.3)
	for i in 33:
		game.advance(.033)
		game.update_effects(.033)
	check(not game.fx_field.fires.is_empty(),"oil ignition")
	await snap("fire")
	game.fx_field.extinguish(p,21.)
	check(game.fx_field.fires.is_empty(),"clear")
	for zone in [2,4,5,6,7,9,10,11]:
		game.story.zone=zone
		game.begin(120)
		for id in [0,2,4]:
			game.story.near=game.story.spots[id]
			game.story.interact(game)
		game.story.radio_time=0.
		for i in 170:
			game.advance(.033)
			game.update_effects(.033)
			if i==116 and zone in [5,6,9]:
				game.track(0)
				await snap("district"+str(zone))
	for j in 2:
		for zone in 10:
			game.story.zone=zone
			game.begin(120)
			var item=game.story.spots[8]
			game.story.near=item
			game.choice("interact")
			check(game.state=="relic","relic show")
			var r=game.story.relics
			if r.slot==5:
				await snap("lockbox")
				for i in 3:
					for n in int(str(r.code)[i]):game.choice("digit_"+str(i))
			game.choice("take_"+str(j))
			check(game.state=="play" and item.done,"relic resolved "+str(zone))
			await process_frame
	check(game.finds.size()==10,"relic catalogue")
	game.start(false,"hardcore")
	var run=game.saved.duplicate(true)
	game.checkpoint()
	check(game.saved==run,"one life")
	game.room=7
	game.finish(true)
	game.choice("loop")
	check(game.room==0 and game.endless_cycle==1 and game.state=="play","new loop")
	game.start(false,"range")
	game.language=0
	game.choice("wave")
	game.aim_id=1
	for i in 120:game.tick(.033)
	await snap("combat")
	game.menu()
	print("Spills, extinguisher, overflow, reload, profiles, shop and eight events. Failures ",errors)
	quit(int(not errors.is_empty()))

