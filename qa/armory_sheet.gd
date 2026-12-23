extends SceneTree
# Export HUD sprites from the gameplay meshes. Four columns of 256 x 128 pixels.
const Arms=preload("res://weapons.gd")

func _initialize():run.call_deferred()

func run():
	var view=SubViewport.new()
	view.size=Vector2i(1024,1152)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var cam=Camera3D.new()
	view.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=9.
	cam.position=Vector3(0,0,12.)
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("cdd7e5")
	env.ambient_light_energy=.79
	cam.environment=env
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.rotation_degrees=Vector3(-49,-19,0)
	light.light_energy=1.14
	for i in Arms.NAMES.size():
		var model=MeshInstance3D.new()
		model.mesh=Arms.mesh(i)
		var basis=Basis(Vector3.RIGHT,.31 if i not in [20,21,32] else .71)*Basis(Vector3.UP,1.39)
		var box=Transform3D(basis,Vector3.ZERO)*model.mesh.get_aabb()
		var scale=minf(1.82/box.size.x,.88/box.size.y)
		var center=Vector3(-3.+2.*(i%4),4.-i/4,0)
		model.transform=Transform3D(basis.scaled(Vector3.ONE*scale),center-box.get_center()*scale)
		view.add_child(model)
	await process_frame
	await RenderingServer.frame_post_draw
	var sheet=view.get_texture().get_image()
	var path=ProjectSettings.globalize_path("res://armory.png")
	var failure=sheet.save_png(path)
	print("Rendered ",Arms.meshes.size()," weapons, image ",sheet.get_size()," result ",failure)
	quit(int(failure!=OK or Arms.meshes.size()!=33))
