extends SceneTree
var game
var errors=0
var scans=0
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func sample():
	var start=Time.get_ticks_usec()
	game.refresh_flow(Vector2.ZERO)
	var first=Time.get_ticks_usec()-start
	start=Time.get_ticks_usec()
	for i in 16:game.refresh_flow(Vector2.from_angle(i*.3927)*4.)
	var next=(Time.get_ticks_usec()-start)/16.
	var n=floori(game.world_limit/(.8 if game.story_mode else 1.))
	for x in range(-n,n+1):
		for y in range(-n,n+1):
			var k=Vector2i(x,y)
			var p=game.nav_point(k)
			scans+=1
			if game.resolve(p,.415).is_equal_approx(p)!=game.walkable.has(k):
				errors+=1
				if errors<5:print("FAIL ",game.story.zone," ",k)
	return Vector2(first,next)*.001

func run():
	game.sound.settings(false,false)
	seed(9181)
	game.start(false,"story")
	game.choice("skip")
	var a=Vector2.ZERO
	var b=Vector2.ZERO
	for zone in 13:
		if zone<12:
			game.story.zone=zone
			game.begin(120)
		else:game.start(false,"range")
		a+=sample()
		var w=game.arena.wreckage
		for idx in mini(w.targets.size(),4):
			var t=w.targets[idx]
			w.hit(game,t,0,t.bounds[0][0],400.,Vector2.RIGHT)
		game.update_effects(.033)
		b+=sample()
		await process_frame
	print("Mean ms (rebuild, move) initial ",a/13.," after damage ",b/13.," cells ",scans," mismatches ",errors)
	quit(int(errors>0))
