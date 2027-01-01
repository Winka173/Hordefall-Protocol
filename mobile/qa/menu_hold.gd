extends Node
## Does the gun sit in the hand on the base screens? Measures hand-to-grip distance at several turns and saves a sheet.

var out := "F:/HordefallAssets/qa"


func wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.18, 0.24)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var show := Showcase.new()
	layer.add_child(show)
	show.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var k := 0
	for gun: String in ["smg", "rifle", "minigun", "bow"]:
		for rot: float in [0.35, 1.6, 3.4]:
			show.show_hero("striker", gun)
			await wait(0.5)
			show.rig.rotation.y = rot
			await wait(0.35)
			var g: Dictionary = Hold.GUN[gun]
			var n: Node3D = show.rig.gun_nodes[0]
			var grip: Vector3 = n.global_transform * (g.grip as Vector3)
			var hand: Vector3 = show.rig.bone_pos("LeftHand" if g.hold == "bow" else "RightHand")
			print("HOLD %s rot=%.2f hand-grip=%.3f  hand=%s grip=%s rigscale=%.2f low=%.2f w=%.2f" % [gun, rot, hand.distance_to(grip), str(hand.snapped(Vector3.ONE * 0.01)), str(grip.snapped(Vector3.ONE * 0.01)), show.rig.scale.x, show.rig.hold.low, show.rig.hold.weight])
			get_viewport().get_texture().get_image().save_png("%s/mh_%d.png" % [out, k])
			k += 1
			show.hero_id = ""
	# a hero that keeps turning, long after the clip came to rest
	show.show_hero("striker", "smg")
	show.spin = 1.4
	for j in 3:
		await wait(2.6)
		get_viewport().get_texture().get_image().save_png("%s/mh_spin%d.png" % [out, j])
	get_tree().quit()
