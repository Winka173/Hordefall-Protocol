extends Node3D
## Measures slash clips: for each fast moment of the blade's tip it prints when it is, and the tip's bearing before,
## at and after it, seen from the hips (0 = straight ahead of the hero, + = the hero's left). Args: --lib=cand --gun=katana

func _ready() -> void:
	var lib := "hero"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lib="):
			lib = a.trim_prefix("--lib=")
	var r := Rig.make("hero_blade", lib)
	add_child(r)
	var sk := r.skel
	var hand := sk.find_bone("RightHand")
	var hips := sk.find_bone("Hips")
	var chest := sk.find_bone("UpperChest")
	var inv := sk.get_bone_global_rest(hand).basis.orthonormalized().inverse()
	var cinv := sk.get_bone_global_rest(chest).basis.orthonormalized().inverse()
	for n: String in r.ap.get_animation_list():
		var tips: Array[Vector3] = []
		var hp: Array[Vector3] = []
		var cy: Array[float] = []
		var bs: Array[Basis] = []
		var ln := r.length(n)
		r.play(n, 0.0, 0.0, true)
		for i in int(ln * 30.0) + 1:
			r.ap.seek(i / 30.0, true)
			var h := sk.get_bone_global_pose(hand)
			var o := sk.get_bone_global_pose(hips).origin
			var b := h.basis.orthonormalized() * inv
			bs.append(b)
			tips.append(h.origin + b * Vector3(0, 0, 1.1) - Vector3(o.x, 0, o.z))
			hp.append(h.origin - Vector3(o.x, 0, o.z))
			var c := sk.get_bone_global_pose(chest).basis.orthonormalized() * cinv * Vector3(0, 0, 1)
			cy.append(rad_to_deg(atan2(c.x, c.z)))
		var sp: Array[float] = [0.0]
		for i in range(1, tips.size()):
			sp.append(tips[i].distance_to(tips[i - 1]) * 30.0)
		var line := "STRIKE %-11s %.2fs " % [n, ln]
		var at0 := tips[0]
		line += "start(y%4d h%.1f) " % [rad_to_deg(atan2(at0.x, at0.z)), at0.y]
		for i in range(2, sp.size() - 2):
			if sp[i] > 9.0 and sp[i] >= sp[i - 1] and sp[i] > sp[i + 1] and sp[i] >= sp[i - 2] and sp[i] >= sp[i + 2]:
				var b := ""
				for k in [-4, -2, 0, 2, 4]:
					var q: Vector3 = tips[clampi(i + k, 0, tips.size() - 1)]
					b += "%d/%.1f " % [rad_to_deg(atan2(q.x, q.z)), q.y]
				# the way the tip moves, seen in the fist: 0 = along the model's -y (its edge), 90 = along its -x
				var mv: Vector3 = bs[i].inverse() * (tips[i + 1] - tips[i - 1])
				line += "| t%.2f v%.0f chest%d roll%d [%s]" % [i / 30.0, sp[i], cy[i], rad_to_deg(atan2(-mv.x, -mv.y)), b.strip_edges()]
		print(line)
	get_tree().quit()
