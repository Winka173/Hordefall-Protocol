extends SceneTree
var game
var frame=-1
var variant=3
var stills=false
var material
var caption
var fps=30
var letter
const TITLES=["LỬA CUỘN","LỬA HOẠT HỌA","LỬA TẠT GIÓ","LỬA CUỘN + TẠT GIÓ"]
func _initialize():
	var args=OS.get_cmdline_user_args()
	variant=int(args[0]) if args.size() else 3
	stills="stills" in args
	letter=["A","B","C","AC"][variant]
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	if variant!=3:
		material=Shader.new()
		material.code=FileAccess.get_file_as_string("res://../qa/option_"+letter+".gdshader")
	var overlay=CanvasLayer.new()
	root.add_child(overlay)
	caption=Control.new()
	overlay.add_child(caption)
	caption.draw.connect(draw_title)
	game.hud.visible=false
	game.language=1
	game.sound.settings(not stills,false)
	game.setting_music=false
	game.shake_setting=1

func draw_title():
	var c=caption
	var font=game.hud.HEAVY
	var w=game.get_viewport().get_visible_rect().size.x
	c.draw_rect(Rect2(36,35,384,62),Color("141217df"))
	c.draw_rect(Rect2(36,35,62,62),Color("ffdb47"))
	c.draw_string(font,Vector2(46 if variant==3 else 56,79),letter,0,-1,39,Color("22171a"))
	c.draw_string(font,Vector2(119,76),TITLES[variant],0,-1,29,Color("fff1d2"))
	c.draw_rect(Rect2(w-194,37,158,44),Color("141217d9"))
	c.draw_string(font,Vector2(w-174,67),"ROT GUN    /    07",0,-1,22,Color("fff4cd"))

func configure():
	game.mouse_mode=false
	game.mobile=false
	game.hud.visible=false
	game.arena.wreckage.rng.seed=57
	# The combined take always uses the game's own meshes and materials.
	if variant==3:return
	for i in [0,1,2,6,7]:
		var g=game.pyro.groups[i]
		g.mat.shader=material
		g.mat.set_shader_parameter("layer",game.Pyro.LAYERS[i])
		if variant!=1:g.mat.set_shader_parameter("field",game.Pyro.FIRE_NOISE)
		if variant==2:g.mm.mesh=QuadMesh.new()
		else:
			g.mm.mesh=SphereMesh.new()
			g.mm.mesh.radial_segments=18 if variant==0 else 12
			g.mm.mesh.rings=10 if variant==0 else 8
		g.mm.mesh.material=g.mat

func _process(dt):
	frame+=1
	var step=1./fps
	if frame==0:
		seed(2184)
		game.start(false,"story")
		configure()
		game.story.craft.t=6.45
		game.story.craft.engine.volume_db=-14
	if frame<171:
		game.story.craft.fly(game,step)
		game.update_effects(step)
	elif frame<321:
		if frame==171:
			seed(3597)
			game.start(false,"range")
			configure()
			game.player.position=Vector3(-1.4,0,2.76)
			var car=game.arena.wreckage.targets[1]
			game.aim=game.flat(game.player).direction_to(car.bounds[-1][0])
		game.firing=frame==193
		game.tick(step)
		game.camera.size=9.72
		game.camera.position+=Vector3(-1.74,0,-.35)
	else:
		if frame==321:
			seed(993)
			game.start(false,"story")
			game.choice("skip")
			game.story.zone=6
			game.room=3
			game.begin(120)
			configure()
			for z in game.enemies:z.queue_free()
			game.enemies.clear()
			game.player.position=game.world(Vector2(1.,1.74))
			game.aim=Vector2(-.74,-.61)
			game.track(0.)
			if variant!=3:game.pyro.glow.omni_range=7.9
			for j in (0 if variant==3 else 3):
				var light=game.fx_field.marker(game,Vector2(-3.84+j*2.16,-1.51+j*.67),"ff7127",1.51)
				light.omni_range=5.63
				light.light_energy=0.
				game.fx_field.bright.append(light)
		if frame>=333 and frame<=361 and (frame-333)%4==0:
			var idx=(frame-333)/4
			var pos=Vector2(-4.5,-1.85)+Vector2(.82,.24)*idx
			game.fx_field.fire(game,pos,6.1)
		for j in (0 if variant==3 else game.fx_field.bright.size()):
			var x=frame-334-j*12
			game.fx_field.bright[j].light_energy=smoothstep(0.,9.,float(x))*(1.26+.27*sin(x*.32)+.21*sin(x*.64))
		if variant!=3 and frame>=335 and frame%2==0:
			var p=Vector2(-4.5,-1.85)+Vector2(.82,.24)*game.pyro.rng.randf_range(0,minf(7.,(frame-333)*.25))
			game.particle(game.world(p,.78),Vector3(-.71,2.1,.17),.048,"ffce67",1.73,false)
		game.advance(step)
		game.update_effects(step)
		game.handle_player(step)
		game.track(0.)
		game.camera.size=8.93
		game.camera.position+=Vector3(-1.68,0,-1.59)
	if stills and frame in [56,83,139,208,247,293,428]:
		save_still.call_deferred(frame)
	if frame==459:game.sound.settings(false,false)
	return frame>=468

func save_still(number):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/opt"+letter+str(number)+".png"))

