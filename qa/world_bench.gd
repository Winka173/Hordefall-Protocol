extends SceneTree
# Times one layout build per region and counts what it holds.
const Road=preload("res://district.gd")
func _initialize():run.call_deferred()
func run():
	var forms=preload("res://operation.gd").FORMS
	var ids=OS.get_environment("QA_MAPS").split_floats(",") if OS.has_environment("QA_MAPS") else [0.,5.,13.,29.]
	for v in [5,6]:
		for id in ids:
			id=int(id)
			var arena=preload("res://scenery.gd").new()
			root.add_child(arena)
			arena.layout_seed=1000+id*13
			arena.region=id
			arena.layout_version=v
			arena.half_length=(54. if id==29 else 42.)
			var t=Time.get_ticks_msec()
			arena.generate(1,forms[id])
			t=Time.get_ticks_msec()-t
			var tris=0
			for m in arena.find_children("*","MeshInstance3D",true,false):
				if m.mesh:
					for s in m.mesh.get_surface_count():tris+=m.mesh.surface_get_array_len(s)/3
			print("v",v," map ",id," ",t," ms, walls ",arena.walls.size()," houses ",arena.get_meta("district").buildings.size()," ktris ",tris/1000)
			arena.free()
			await process_frame
	quit()
