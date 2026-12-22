extends SceneTree
var game
var frame=0
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	start.call_deferred()

func start():
	seed(5176)
	game.language=1
	game.choice("start")
	game.mouse_mode=false
	game.mobile=true
	game.aim_id=1

func _process(_dt):
	frame+=1
	if game.state=="flight":
		game.story.craft.fly(game,1./30)
		game.update_effects(1./30)
	elif game.state=="play" and frame<560:
		game.aim_id=1
		game.tick(1./30)
	elif frame==560:
		game.choice("mode_range")
		game.mouse_mode=false
		game.mobile=false
	elif frame>560 and frame<962:
		var wall=game.arena.wreckage.targets[0].bounds[-2]
		var start=wall[0]+Vector2.DOWN.rotated(-wall[1])*3.67
		var p=game.flat(game.player)
		if frame<687:
			game.player.position=game.world(p.move_toward(start,.087))
			game.aim=p.direction_to(wall[0])
		elif frame<726:
			game.player.position=game.world(p.move_toward(Vector2.ZERO,.109))
			game.aim=p.direction_to(Vector2(-2.55,-4.49))
		elif frame<807:game.aim=p.direction_to(Vector2(-2.55,-4.49))
		else:
			if frame==807:game.choice("reset_range")
			game.player.position=game.world(p.move_toward(Vector2(-1.4,2.76),.076))
			game.aim=p.direction_to(game.arena.wreckage.targets[1].bounds[-1][0])
		game.firing=frame in [611,736,862]
		game.tick(1./30)
	elif frame>=962:
		if frame in [962,1112,1288,1450]:
			game.mode="story"
			game.story_mode=true
			game.story.zone={962:1,1112:5,1288:6,1450:9}[frame]
			game.room={962:1,1112:3,1288:3,1450:5}[frame]
			game.primary=1
			game.begin(120)
			game.mobile=true
			game.story.radio_time=0.
			game.mouse_mode=false
			if frame==962:
				var pump=game.arena.wreckage.targets.filter(func(t):return t.kind=="pump")[0]
				var origin=pump.bounds[0][0]
				game.player.position=game.world(game.resolve(origin+Vector2(3.,1.),.35))
				game.arena.wreckage.hit(game,pump,0,origin,134.,Vector2.RIGHT)
			else:
				for id in [0,2,4]:
					game.story.near=game.story.spots[id]
					game.story.interact(game)
				game.story.radio_time=0.
			game.armor=3
		game.aim_id=1
		game.tick(1./30)
	if frame==1594:game.sound.settings(false,false)
	return frame>=1610

