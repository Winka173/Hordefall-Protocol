extends SceneTree
# Capture an actual manual run with scripted move/aim input.
var game
var frame=0
var phase=-1
var hold=0
var point=0
var path=[Vector2(3.5,-1.6),Vector2(5.34,-2.91),Vector2(3.5,-1.6),Vector2.ZERO]

func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)

func setup():
	game.language=1
	game.sound.settings(true,true)
	game.mouse_mode=false
	game.mobile=false
	seed(8805)
	game.start(false,"expedition")

func _process(dt):
	if frame==0:setup()
	frame+=1
	if game.state=="flight":
		game.story.craft.fly(game,dt)
		game.update_effects(dt)
		return false
	var ex=game.expedition
	if phase!=ex.phase:
		phase=ex.phase
		print("frame ",frame," phase ",phase," hp ",game.player.health," parts ",game.parts)
	if game.state!="play" or frame>4700:
		print("FAIL ",game.state)
		quit(1)
		return false
	if point<path.size() and game.run_time>1.:
		var delta=path[point]-game.flat(game.player)
		game.move_id=1
		game.stick=Vector2(delta.x,delta.y/1.48).limit_length()
		if delta.length()<.35 or game.run_time>10.:
			point+=1
			game.stick=Vector2.ZERO
	var target=game.nearest(game.flat(game.player),12.)
	if target:game.aim=game.flat(game.player).direction_to(game.flat(target))
	game.firing=target!=null
	game.tick(dt)
	if ex.available() and ex.explored>31.5:game.interact()
	if ex.phase==6:
		hold+=1
		if hold>90:game.interact()
	if ex.phase==7 and ex.arrival>3.6:game.sound.settings(false,false)
	if ex.phase==7 and ex.arrival>4.:
		print("complete ",frame," shots ",game.fx_field.stats.shots)
		quit()
	return false
