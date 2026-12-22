extends SceneTree
var game
var errors=[]
var seen={}
var fleet={}
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()
func check(ok,msg):
	if not ok:errors.append([game.story.zone,msg])
func snap(tag):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/lot16-"+str(tag)+".png"))
func run():
	game.setting_fx=false
	game.setting_music=false
	game.sound.settings(false,false)
	game.language=1
	game.start(false,"story")
	game.choice("skip")
	for zone in [0,1,2,3,4,6,7,10,11]:
		game.room=mini(zone,7)
		game.story.zone=zone
		game.begin(120)
		game.mouse_mode=false
		game.mobile=true
		var d=game.story.district
		var item=game.story.spots[9]
		var t=d.buildings[3][4]
		var id=t.outpost
		var front=Vector2.DOWN.rotated(-t.yaw)
		check(item.kind=="cache" and t.kind=="house","registered")
		game.player.position=game.world(t.pos+front*6.1)
		game.track(.01)
		game.hud.visible=false
		if not seen.has(id):
			game.camera.size=10.5
			game.camera.position+=game.world(-front*5.)
			await snap("roof"+str(id))
		game.player.position=game.surface(item.pos)
		game.story.update(game,.32)
		game.track(.01)
		game.hud.visible=true
		check(game.story.near==item and not t.parts[0].visible,"enter")
		if not seen.has(id):
			await snap("inside"+str(id))
		seen[id]=true
		game.choice("interact")
		check(game.primary==item.id and game.gun==item.id and item.done,"cache reward")
		game.hud.visible=false
		var wreck=game.arena.wreckage
		for car in wreck.targets:
			if not car.has("fleet") or fleet.has(car.fleet):continue
			fleet[car.fleet]=true
			game.camera.position=game.world(car.pos)+Vector3(0,23,27)
			game.camera.size=7.51
			await snap("car"+str(car.fleet))
			check(car.hp.size()==6,"car sections")
			wreck.hit(game,car,0,car.bounds[0][0],125.,Vector2.RIGHT)
			check(car.hp[0]==0. and car.hp[1]>0. and car.hp[2]>0.,"partial")
			game.update_effects(.033)
			await snap("hit"+str(car.fleet))
			for i in 100:game.update_effects(.033)
			await snap("after"+str(car.fleet))
		wreck.hit(game,t,6,t.bounds[6][0],240.,Vector2.RIGHT)
		game.update_effects(.033)
		check(t.hp[6]==0. and t.hp[0]>0.,"bay")
		game.checkpoint()
		var data=game.saved.duplicate(true)
		game.start(true)
		check(game.story.spots[9].done and game.gun==item.id and game.story.district.buildings[3][4].hp[6]==0.,"save")
		if zone==0:
			data.sections.resize(t.bounds[0][3])
			data.erase("transport")
			data.visited.erase(9)
			game.saved=data
			game.start(true)
			check(not game.story.spots[9].done and game.story.district.buildings[3][4].hp[6]>0.,"legacy lot")
			var car=game.arena.wreckage.targets[3]
			check(car.hp[0]==0.,"legacy car")
		await process_frame
	check(seen.size()==4 and fleet.size()==5,"coverage")
	print("New lots ",seen.keys()," Fleet ",fleet.keys()," errors ",errors)
	quit(int(not errors.is_empty()))
