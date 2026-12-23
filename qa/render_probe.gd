extends "res://main.gd"

# Only included in an isolated QA project. Lock the simulation after the same
# number of ticks so each variant renders identical poses, effects and damage.
func _ready():
	preview=true
	super()
	mobile=true
	setting_music=false
	setting_fx=false
	chosen_seed=47102
	job=2
	choice("hq")
	choice("practice_build")
	choice("return")
	if state!="play" or run_seed!=chosen_seed or drill.profile.is_empty():
		push_error("Unexpected test scene")
		get_tree().quit(1)
		return
	for frame in 45:tick(1./30.)
	print("Probe scene ",state," seed ",run_seed," arena ",arena.region)
	measure.call_deferred()

func _process(_dt):
	hud.queue_redraw()

func measure():
	var sun=arena.find_children("*","DirectionalLight3D",true,false)[0]
	var plane=arena.find_children("*","MeshInstance3D",true,false).filter(func(obj):return obj.mesh is PlaneMesh)[0]
	for variant in ["normal","low","nohud","noshadow","noground","noarena","onlyhud","normal"]:
		await get_tree().process_frame
		print("Probe start ",variant)
		reduced=variant=="low"
		apply_options()
		hud.visible=variant!="nohud"
		sun.shadow_enabled=variant!="noshadow"
		plane.visible=variant!="noground"
		arena.visible=variant!="noarena"
		get_viewport().disable_3d=variant=="onlyhud"
		for i in 8:await RenderingServer.frame_post_draw
		var timings=[]
		var last=Time.get_ticks_usec()
		for i in 32:
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			timings.append(float(now-last)/1000.)
			last=now
		timings.sort()
		var calls=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		var primitives=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		var median=(timings[15]+timings[16])*.5
		print("Probe %s median_ms=%.2f p95_ms=%.2f calls=%d prim=%d"%[variant,median,timings[30],calls,primitives])
	if get_viewport().get_texture().get_image().save_png("user://probe.png")!=OK:
		push_error("Failed to save final frame")
		get_tree().quit(1)
		return
	print("Probe finished")
	get_tree().quit()
