extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	if not ("profile-exp19" in OS.get_user_data_dir() or "profile-launch" in OS.get_user_data_dir()):
		quit(1)
		return
	var image=ProjectSettings.get_setting("application/boot_splash/image")
	if not FileAccess.file_exists(image) or change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))!=OK:
		quit(1)
		return
	for i in 1100:
		await process_frame
		if current_scene and current_scene.name=="HordefallProtocol":break
	var g=current_scene
	if not g or g.name!="HordefallProtocol" or g.state!="menu":
		quit(1)
		return
	g.mobile=true
	g.sound.settings(false,false)
	g.expedition_saved={}
	g.saved={}
	g.choice("hq")
	g.choice("practice_build")
	g.choice("deploy")
	if g.loading_action!="practice_build":
		quit(1)
		return
	await RenderingServer.frame_post_draw
	await process_frame
	await process_frame
	if g.state!="drill" or g.loading_action or g.drill.profile.is_empty():
		quit(1)
		return
	g.reduced=true
	g.apply_options()
	var scale=root.scaling_3d_scale
	var expected=clampf(756./DisplayServer.window_get_size().y,.625,1.)
	g.reduced=false
	g.apply_options()
	if not is_equal_approx(scale,expected) or root.scaling_3d_scale!=1.:
		quit(1)
		return
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.menu()
	print("Splash file, main scene, single transition, training and render scale ",scale)
	await process_frame
	print("PASS []")
	quit()
