extends SceneTree
var game
var errors=[]
var visited={}
var bosses={}
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(b,what):
	if not b:errors.append(str(game.story.zone," ",what))

func run():
	game.sound.settings(false,false)
	game.setting_fx=false
	game.mobile=true
	seed(12171)
	for path in 2:
		game.choice("start")
		check(game.state=="flight","intro")
		game.choice("skip")
		for room in 8:
			var data=game.story
			check(game.room==room and game.state=="play","transition")
			visited[data.zone]=true
			for i in [0,1,2,3,5,6,7,4]:
				game.player.position=game.world(data.spots[i].pos)
				data.update(game,.033)
				check(data.near==data.spots[i],"interact "+str(i))
				game.choice("interact")
				check(data.spots[i].done,"collect "+str(i))
				if i==2 and room==1:
					game.checkpoint()
					game.start(true)
					check(data.stage==2 and data.spots[1].done,"restore")
				game.tick(.033)
			check(data.stage==3,"stage")
			if room==3:
				game.checkpoint()
				game.start(true)
				check(data.stage==3 and data.boss_sent,"boss restore")
			game.player.position=Vector3.ZERO
			if data.boss_sent:
				var boss=game.current_boss
				bosses[boss.boss_type]=true
				boss.position=Vector3(0,0,4.7)
				boss.variant_timer=0
				for i in 45:game.tick(1./30)
				game.damage(boss,9999,Vector2.UP,true)
			game.player.position=Vector3.ZERO
			for i in 90:data.update(game,.25)
			check(not data.boss_sent and data.guard_time>=data.guard_goal,"defense")
			check(data.near!=null and data.near.kind=="exit","exit")
			game.choice("interact")
			if room<7:
				check(game.state=="shop","shop")
				game.choice("next")
				if game.state=="route":game.choice("path"+str(path))
			else:
				check(game.state=="evac","pickup")
				if path:game.choice("skip")
				else:
					for i in 300:
						if game.state=="evac":data.craft.lift(game,1./30)
				check(game.state=="victory","victory")
			await process_frame
	print("Story paths ",visited.keys()," bosses ",bosses.keys()," errors ",errors)
	check(visited.size()==12 and bosses.size()==10,"coverage")
	game.start(false,"range")
	for id in game.GUNS.size():
		game.gun=id
		game.player.equip(id,[])
		game.aim=Vector2.UP
		game.shoot()
		check(game.ammo[id]<game.CAPACITY[id],"fire "+str(id))
		for j in 8:game.tick(.04)
	for id in game.TOOL_NAMES.size():
		game.tool=id
		game.tool_wait=0
		game.use_tool()
		for j in 8:game.tick(.04)
	game.start(false,"classic")
	for i in range(1,21):
		game.spawn(1,Vector2.from_angle(i)*3)
		var z=game.enemies.back()
		z.costume(i)
		z.variant_timer=0
	for i in 67:game.tick(.033)
	print(game.GUNS.size()," weapons, 10 tools and 20 original mutations exercised. Failures ",errors)
	await create_timer(.4).timeout
	quit(0 if errors.is_empty() else 1)

