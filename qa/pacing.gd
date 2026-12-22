extends SceneTree
# Use a real window, no --fixed-fps. Record wall time between frame callbacks.
var game
var frame=-1
var times=[]
var prev=0
var peak_draws=0
var low=false
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	game.sound.settings(false,false)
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
		game.start(false,"range")
		game.mouse_mode=false
		game.mobile=false
		seed(512)
		game.switch_gun(1)
		game.choice("wave")
		game.move_id=1
	if frame>90:
		times.append(float(now-prev)/1000.)
		peak_draws=maxi(peak_draws,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	prev=now
	game.stick=Vector2.from_angle(frame*.032)*.43
	var target=game.nearest(game.flat(game.player),13)
	if target:game.aim=game.flat(game.player).direction_to(game.flat(target))
	game.firing=true
	if frame in [120,253,372]:game.detonate(Vector2(-3.,-4.),3.,87,false)
	if frame in [161,300]:game.choice("wave")
	game.tick(minf(dt,.05))
	if frame==450:
		times.sort()
		var slow=times.filter(func(t):return t>25.)
		print("Range, low=",low," samples=",times.size()," p50=",times[179]," p95=",times[341]," p99=",times[356]," max=",times[-1]," ms >25=",slow.size()," peak draws=",peak_draws," shots=",game.fx_field.stats.shots)
		quit()
	return false
