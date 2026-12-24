extends SceneTree
var game
var errors=[]
func _initialize():
	game=preload("res://main.tscn").instantiate()
	game.preview=true
	root.add_child(game)
	run.call_deferred()

func check(ok,key):
	if not ok and not key in errors:errors.append(key)

func snap(title):
	game.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/"+title+".png"))

func run():
	game.sound.settings(false,false)
	game.mouse_mode=false
	game.language=1
	game.mobile=true
	game.start(false,"story")
	game.choice("skip")
	for zone in 12:
		game.story.zone=zone
		game.begin(120)
		var data=game.story
		for i in [0,2,4]:
			data.near=data.spots[i]
			data.interact(game)
		var field=game.fx_field
		var ring=field.defense
		game.player.position=Vector3(7.7,0.,0.)
		field.district_tick(game,.033)
		data.update(game,.033)
		check(ring.visible==(zone>0),"initial "+str(zone))
		if zone==0:continue
		check(data.guard_time==0.,"outside")
		if zone in [1,5,10]:
			game.track(.01)
			await snap("outside15-"+str(zone))
		for i in 18:
			field.district_tick(game,.033)
			game.player.position=game.world(data.target)
			data.update(game,.033)
			check(game.flat(ring).distance_to(data.target)<.001,"alignment")
			check(ring.visible,"early disappearance "+str(zone))
		var pos=data.target
		check((pos!=Vector2.ZERO)==(zone in [5,7]),"moving")
		check(data.guard_time>.58,"time")
		game.checkpoint()
		game.start(true)
		field=game.fx_field
		field.district_tick(game,0.)
		check(field.defense.visible and data.guard_time>.58 and pos.distance_to(data.target)<.001,"restored "+str(zone))
		if zone in [1,5,10]:
			game.track(.01)
			await snap("inside15-"+str(zone))
		data.guard_time=data.guard_goal-.01
		game.player.position=game.world(data.target)
		data.update(game,.033)
		check(not field.defense.visible and data.target==Vector2.ZERO,"completion")
		await process_frame
	game.start(false,"range")
	game.player.equip(1,[])
	game.gun=1
	game.aim=Vector2.DOWN
	game.shoot()
	# Cases are real objects now: thrown by the gun model, then left on the ground.
	var litter=game.gun_fx.litter
	var thrown=0
	for i in 120:
		game.tick(1./60)
		thrown=maxi(thrown,litter.flying.size())
	check(thrown>0,"shell")
	check(litter.landed>0,"shell on the ground")
	check(game.DAMAGE[15]==131,"launcher")
	game.fx_field.fire(game,Vector2(1.49,.26),4.)
	game.tick(.033)
	await snap("heat15")
	game.mobile=false
	for fps in [30,60,120]:
		var actor=game.make_actor(0,Vector2.ZERO)
		var last=0.
		var peak=0.
		var step_peak=0.
		var last_leg=actor.thighs[0].rotation.x
		var steps=0
		for i in 3*fps:
			var turn=PI*.75 if i>=fps else 0.
			actor.rotation.y=turn
			actor.animate(1./fps,4.83 if i<fps*2 else 0.,-turn if i<fps*2 else 0.)
			var yaw=actor.rotation.y+actor.pivot.rotation.y
			# The hips may take part of the way to the aim, and turn round for a
			# walk backwards, but once there they hold still: aim never twists them.
			if i<2*fps and i%fps>fps*.6:check(absf(angle_difference(last,yaw))<.002 and absf(wrapf(yaw-turn,-PI,PI))<1.4,"aim twists legs")
			peak=maxf(peak,absf(angle_difference(last,yaw)))
			step_peak=maxf(step_peak,absf(actor.thighs[0].rotation.x-last_leg))
			last_leg=actor.thighs[0].rotation.x
			last=yaw
			steps+=int(actor.step_contact)
		print("FPS ",fps," max lower body turn ",rad_to_deg(peak)," deg, thigh ",rad_to_deg(step_peak)," deg, contacts ",steps)
		check(peak<.75 and step_peak<.68 and steps in [9,10],"turn or cadence")
		actor.queue_free()
	print("Motion / defense / warnings / shell. ",errors)
	quit(int(not errors.is_empty()))
