extends Node
## Every shader a stage has in its tree, and how many things on the screen use it: fewer means a faster first picture.
var b: Battle

func _ready() -> void:
	G.s = G.fresh()
	b = Battle.new()
	b.setup([3, {}])
	add_child(b)
	await get_tree().create_timer(1.5).timeout
	var use := {}
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var mats: Array = [g.material_override, g.material_overlay]
		var mesh: Mesh = g.mesh if g is MeshInstance3D else ((g as MultiMeshInstance3D).multimesh.mesh if g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh else null)
		if g.material_override == null and mesh:
			for i in mesh.get_surface_count():
				mats.append(mesh.surface_get_material(i))
		for m0 in mats:
			var m: Material = m0
			while m:
				var k: String = (m as ShaderMaterial).shader.resource_path if m is ShaderMaterial and (m as ShaderMaterial).shader else m.get_class()
				if k == "":
					k = "inline " + str(hash((m as ShaderMaterial).shader.code) % 1000)
				k += " [batch]" if g is MultiMeshInstance3D else ""
				k += " [shadow]" if g.cast_shadow != 0 else ""
				if not use.has(k):
					use[k] = [0, 0]
				use[k][0 if g.is_visible_in_tree() else 1] += 1
				m = m.next_pass
	var rows := []
	for k in use:
		rows.append([use[k][0], use[k][1], k])
	rows.sort_custom(func(x, y): return x[0] > y[0])
	print("SHADER KINDS %d" % rows.size())
	for r: Array in rows:
		print("  seen %4d hidden %4d  %s" % r)
	var lights := get_tree().root.find_children("*", "Light3D", true, false)
	print("LIGHTS ", lights.map(func(l): return "%s%s%s" % [l.get_class(), " on" if l.is_visible_in_tree() else " off", " shadow" if l.shadow_enabled else ""]))
	get_tree().quit()
