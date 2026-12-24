extends SceneTree
# Compiles shaders in a small window. QA_SHADERS lists files under res://.
func _initialize():
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.position.z=3.
	for f in OS.get_environment("QA_SHADERS").split(","):
		var m=MeshInstance3D.new()
		m.mesh=QuadMesh.new()
		m.material_override=ShaderMaterial.new()
		m.material_override.shader=load("res://"+f)
		root.add_child(m)
	for i in 6:await process_frame
	print("shaders done")
	quit()
