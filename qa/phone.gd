extends "mobile.gd"

func profile_options():
	# Use a slot outside the three player slots in the isolated QA directory.
	if not "profile-exp19" in OS.get_user_data_dir():
		check(false,"QA directory required")
		return
	g.profile=90
	var path="user://"+g.file_for("player")
	var old=ConfigFile.new()
	g.preview=false
	for assist in [false,true]:
		old.set_value("options","aim_assist",assist)
		check(old.save(path)==OK,"write legacy settings")
		g.read_save()
		check(typeof(g.aim_assist)==TYPE_INT and g.aim_assist==int(assist),"legacy assist")
	g.left_handed=true
	g.stick_opacity=.6
	g.stick_offset=[Vector2(-44,10),Vector2(20,-25)]
	g.aim_assist=2
	g.save_game()
	g.left_handed=false
	g.stick_opacity=1.
	g.stick_offset=[Vector2.ZERO,Vector2.ZERO]
	g.aim_assist=0
	g.read_save()
	check(g.left_handed and g.aim_assist==2 and is_equal_approx(g.stick_opacity,.6),"touch profile")
	check(g.stick_offset==[Vector2(-44,10),Vector2(20,-25)],"layout on disk")
	g.preview=true

func run():
	g.sound.settings(false,false)
	g.mobile=true
	g.chosen_seed=47102
	g.choice("mode_range")
	g.banner=0
	g.arena.walls.clear()
	g.arena.barrels.clear()
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	g.player.position=Vector3.ZERO
	g.gun=0
	g.player.equip(g.gun,[])
	g.aim=Vector2.UP
	g.shot_time=0.
	g.ammo[0]=12
	g.aim_assist=1
	await snap("phone-base")
	var start=g.hud.stick_pos(1)
	finger(1,start,true)
	drag(1,start+Vector2(5,1))
	g.handle_player(.016)
	check(g.aim==Vector2.UP and g.ammo[0]==12,"dead zone turned or fired")
	drag(1,start+Vector2(60,0))
	g.handle_player(.016)
	check(g.aim==Vector2.RIGHT and g.ammo[0]==11,"outside dead zone")
	finger(1,start,false)
	g.spawn(1,Vector2(6,0))
	var z=g.enemies.back()
	var p=g.flat(g.player)
	var raw=Vector2.RIGHT
	z.position=g.world(raw.rotated(deg_to_rad(13.))*6)
	check(g.touch.assisted(g,p,raw)==raw and not g.locked_target,"light cone too wide")
	g.aim_assist=2
	g.touch.assisted(g,p,raw)
	check(g.locked_target==z,"strong cone did not capture")
	# A close call stays with the one already aimed at.
	z.position=g.world(raw.rotated(deg_to_rad(4.))*6)
	g.spawn(1,raw*4)
	g.touch.assisted(g,p,raw)
	check(g.locked_target==z,"lost lock to closer zombie")
	z.position=g.world(raw.rotated(deg_to_rad(20.))*6)
	g.touch.assisted(g,p,raw)
	check(g.locked_target==g.enemies.back(),"held on to the wrong one")
	g.arena.walls.append([Vector2(2,0),0.,Vector2(.35,1.2)])
	check(g.touch.assisted(g,p,raw)==raw and not g.locked_target,"assist through wall")
	g.arena.walls.clear()
	g.aim_assist=0
	check(g.touch.assisted(g,p,raw)==raw and not g.locked_target,"assist off")
	g.aim_assist=2
	z.visible=false
	g.arena.drum(Vector2(2.9,0))
	# The assist cone includes the zombie behind the drum, but the raw stick
	# points past the drum. Only a deliberate shot should detonate it.
	var manual=raw.rotated(deg_to_rad(14.))
	g.aim_id=1
	g.cross=Vector2(manual.x,manual.y/1.48)
	g.aim=g.touch.assisted(g,p,manual)
	check(absf(g.aim.angle_to(raw))<deg_to_rad(3.),"assist misaligned")
	g.shoot()
	check(g.arena.barrels.size()==1,"assist hit a nearby drum")
	g.cross=raw
	g.aim=g.touch.assisted(g,p,raw)
	g.shoot()
	check(g.arena.barrels.is_empty(),"manual drum shot blocked")
	g.release_controls()
	g.move_id=0
	g.stick=Vector2.LEFT
	g.handle_player(.02)
	finger(0,Vector2.ZERO,false)
	g.handle_player(.02)
	g.aim=Vector2.UP
	g.dash()
	check(g.dash_dir==Vector2.LEFT and g.dash_wait>0,"dash forgot direction")
	g.stick=Vector2.DOWN
	g.dash()
	check(g.dash_dir==Vector2.LEFT,"dash spent twice")
	g.aim_id=2
	g.move_id=0
	g.cross=Vector2.LEFT
	g.burst_left=2
	g.firing=true
	g.preview=false
	g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.preview=true
	check(g.state=="pause" and g.aim_id==-1 and g.move_id==-1 and not g.firing and not g.burst_left,"focus loss left held inputs")
	g.pause()
	check(g.stick==Vector2.ZERO and g.cross==Vector2.ZERO,"stuck on resume")
	profile_options()
	print("Touch dead zone, aim cones, target retention, obstacles, drum safety, dash and interruptions")
	await done()
