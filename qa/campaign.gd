extends SceneTree
var game
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func run():
	seed(51232)
	game.mobile=true
	game.sound.settings(false,false)
	game.start()
	for index in 8:
		game.tool=7
		game.aim_id=2
		game.move_id=1
		for step in 3600:
			var player=game.flat(game.player)
			var steer=Vector2.ZERO
			var nearest=2000.
			var target=Vector2.ZERO
			for z in game.enemies:
				var d=player.distance_to(game.flat(z))
				if d<nearest:
					nearest=d
					target=game.flat(z)
				if d<3.35:
					steer+=game.flat(z).direction_to(player)*(3.35-d)
			for pool in game.pools:
				if pool[1].distance_to(player)<2.5:
					steer+=pool[1].direction_to(player)*3
			var goal=Vector2.ZERO
			if game.drops.size()>0:goal=game.drops[0][0]
			if index==5:goal=Vector2.ZERO
			elif nearest>6 and game.enemies.size()>0:goal=target
			if steer.length()<.2 and goal.distance_to(player)>.5:steer=player.direction_to(goal)
			game.stick=steer.limit_length()
			if step%213==0 and nearest<6:game.use_tool()
			game.tick(1./30)
			if step%60==0:await process_frame
			if game.state!="play":break
		print("Room ",index+1," ",game.state," time ",snapped(game.run_time,.1)," health ",game.player.health," kills ",game.kills," score ",game.score," parts ",game.parts," ranks ",game.ranks)
		if game.state=="shop":
			game.choice("heal")
			if index==1:game.choice("weapon")
			if index==3:game.choice("weapon")
			if index==5:game.choice("weapon")
			game.choice("mod")
			game.choice("restock")
			if index==5:
				game.armory()
				game.choice("gun_18")
			game.choice("next")
		else:break
	var ok=game.state=="victory"
	game.start()
	game.pause()
	assert(game.state=="pause")
	game.pause()
	game.attach(0)
	game.attach(0)
	assert(game.power(0)==2)
	game.throw_part()
	assert(game.parts.is_empty())
	game.injure(120)
	game.tick(.016)
	assert(game.state=="death")
	game.start()
	assert(game.state=="play" and game.room==0 and game.player.health==120)
	print("Pause, fusion, throw, death and restart checked")
	quit(0 if ok else 1)
