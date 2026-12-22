extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(ok,what):
	if not ok:errors.append(what)

func run():
	game.setting_fx=false
	game.sound.settings(false,false)
	game.reduced=true
	seed(3846)
	game.choice("start")
	game.choice("skip")
	for i in [12,5,3,1,8,0,10]:
		var w=game.arena.wreckage
		var house=w.targets[0]
		var old=house.hp.duplicate()
		var wall=house.bounds[i]
		w.shot(game,wall[0],Vector2.UP,121)
		for j in house.bounds.size():
			var lost=j in w.bay(house,i) or old[j]==0. or i in [1,8,0,10]
			check((house.hp[j]==0.)==lost,"HP "+str(i)+"/"+str(j))
			check(game.arena.walls.has(house.bounds[j])!=lost,"collision "+str(i)+"/"+str(j))
		game.update_effects(.04)
		check(w.flying.size()<=74,"fragment cap")
		game.checkpoint()
		game.start(true)
		check(game.arena.wreckage.targets[0].hp==house.hp,"checkpoint "+str(i))
		await process_frame
	check(not game.arena.wreckage.targets[0].intact,"all seven bays cleared")
	for i in 6:
		game.choice("mode_range")
		var w=game.arena.wreckage
		var car=w.targets[1]
		var point=car.bounds[i][0]
		w.pressure(game,point,4.,230)
		for j in 16:
			game.advance(.033)
			game.update_effects(.033)
		check(car.hp[i]==0 and car.hp.count(0.)==1,"car section "+str(i))
		check(not game.arena.walls.has(car.bounds[i]),"car passage "+str(i))
		await process_frame
	game.explode(game.arena.barrels[0])
	for i in 24:
		game.advance(.033)
		game.update_effects(.033)
	check(game.arena.barrels.is_empty(),"drum chain")
	print("Half-structure collapse, checkpoints, both sides of front, middle and rear of car, chain and low detail. Failures ",errors)
	await create_timer(.39).timeout
	quit(0 if errors.is_empty() else 1)

