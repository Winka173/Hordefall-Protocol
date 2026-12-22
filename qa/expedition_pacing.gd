extends SceneTree
# Exercise active pathfinding, shooting, effects and disk writes in a real window.
var game
var frame=-1
var prev=0
var times=[]
var peak=0
var draws=0
var low=false
func _initialize():
	if not "profile-exp18" in OS.get_user_data_dir():
		quit(1)
		return
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	low="low" in OS.get_cmdline_user_args()

func _process(dt):
	frame+=1
	var now=Time.get_ticks_usec()
	if frame==0:
		game.reduced=low
		game.frame_limit=60
		game.setting_music=false
		game.setting_fx=false
		game.apply_options()
		seed(888)
		game.start(false,"expedition")
		game.choice("skip")
		game.mouse_mode=false
		game.mobile=false
		var e=game.expedition
		e.update(game,30.)
		game.interact()
		for j in 90:e.update(game,.5)
		game.player.health=1000
		game.move_id=1
		game.stick=Vector2.ZERO
	if frame>90:
		times.append(float(now-prev)/1000.)
		draws=maxi(draws,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	prev=now
	peak=maxi(peak,game.enemies.size())
	game.stick=Vector2.from_angle(frame*.038)*.38
	var target=game.nearest(game.flat(game.player),13)
	if target:game.aim=game.flat(game.player).direction_to(game.flat(target))
	game.firing=true
	if frame in [142,255,380]:
		game.detonate(Vector2(-3.,-4.),3.,87,false)
	if frame==300:
		game.preview=false
		var before=Time.get_ticks_usec()
		game.checkpoint()
		game.preview=true
		print("save_ms=",float(Time.get_ticks_usec()-before)/1000.)
	game.tick(minf(dt,.05))
	if frame==450:
		times.sort()
		print("Expedition low=",low," peak=",peak," samples=",times.size()," p50=",times[179]," p95=",times[341]," p99=",times[356]," max=",times[-1]," ms >25=",times.filter(func(t):return t>25.).size()," peak draws=",draws," shots=",game.fx_field.stats.shots)
		quit(int(peak<12 or peak>16 or game.fx_field.stats.shots==0))
	return false
