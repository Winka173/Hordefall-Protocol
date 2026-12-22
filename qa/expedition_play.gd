extends SceneTree
var game
var errors=[]
const Ex=preload("res://expedition.gd")
const Phase=Ex.Phase
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	game.sound.settings(false,false)
	game.language=1
	game.mouse_mode=false
	run.call_deferred()

func check(ok,what):
	if not ok:errors.append(what)

func snap(tag):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/e18-"+tag+".png"))

func clear_pack():
	for z in game.enemies.duplicate():game.damage(z,5000,Vector2.UP)

func done():
	print("FAIL " if errors else "PASS ",errors)
	quit(int(not errors.is_empty()))

func run():
	for forced in [false,true]:
		seed(8805+int(forced))
		game.start(false,"expedition")
		game.choice("skip")
		var ex=game.expedition
		var h=ex.horde
		var seen=[]
		var peak=0
		game.mobile=true
		for frame in 11000:
			if not ex.phase in seen:
				seen.append(ex.phase)
				print("phase=",ex.phase," t=",snappedf(game.run_time,.1)," hp=",game.player.health," kills=",game.kills," reinforcements=",h.issued)
				if ex.phase==6:
					game.interact()
					break
			if not forced and ex.available():game.interact()
			var target=game.nearest(game.flat(game.player),12.)
			game.firing=target!=null
			if target:game.aim=game.flat(game.player).direction_to(game.flat(target))
			game.tick(1./30.)
			peak=maxi(peak,game.enemies.size())
			if game.state!="play":break
			if frame%60==0:await process_frame
			if frame==1710 and not forced:await snap("real")
			if frame==4750 and forced:await snap("forced")
		print("end=",ex.phase," state=",game.state," HP=",game.player.health," peak=",peak," shots=",game.fx_field.stats.shots," lane=",h.lane," count=",h.issued)
		check(ex.phase==7,"stationary rifle "+str(forced))
		check(peak<=h.CAP,"cap")
		await process_frame
	done()
