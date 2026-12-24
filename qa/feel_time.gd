extends "operation.gd"
# How soon the game answers. Every number is a time in milliseconds between a
# press and what it causes, counted in steps of 1/120 s through the real input
# path. QA_FEEL=live also measures wall time up to the drawn frame.
const DT=1./120.
var c
var row={}

func wipe():
	for z in g.enemies+g.fallen:
		if is_instance_valid(z):z.queue_free()
	g.enemies.clear()
	g.fallen.clear()
	for d in g.drops.duplicate():g.remove_drop(d)

func ready(gun=0):
	wipe()
	g.release_controls()
	g.state="play"
	g.preview=true
	g.gun=gun
	g.player.equip(gun,[])
	g.ammo[gun]=g.capacity(gun)
	g.shot_time=0.
	g.reload_time=0.
	g.dash_wait=0.
	g.dash_time=0.
	g.banner=0.
	g.heat=0.
	g.burst_left=0
	g.player.health=120.
	g.hurt=0.
	g.aim=Vector2.UP
	g.mouse_mode=false
	g.player.position=g.surface(Vector2.ZERO)
	for i in 30:g.tick(DT)

func click(on,button=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.button_index=button
	e.pressed=on
	e.position=Vector2(640,200)
	g._input(e)

func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g._input(e)

func finger(id,p,on):
	var e=InputEventScreenTouch.new()
	e.index=id
	e.position=p
	e.pressed=on
	g._input(e)

func slide(id,p):
	var e=InputEventScreenDrag.new()
	e.index=id
	e.position=p
	g._input(e)

# Milliseconds until the condition holds, or -1.
func until(cond,limit=1.5):
	var t=0.
	while t<limit:
		g.tick(DT)
		t+=DT
		if cond.call():return roundi(t*1000.)
	return -1

func pressing():
	ready()
	var had=g.ammo[0]
	click(true)
	row.press_to_shot=until(func():return g.ammo[0]<had)
	click(false)
	ready()
	had=g.ammo[0]
	click(true)
	click(false)
	row.tap_inside_one_frame=until(func():return g.ammo[0]<had,.3)
	# A tap a little before the gun is ready again.
	ready(4)
	click(true)
	g.tick(DT)
	click(false)
	while g.shot_time>.1:g.tick(DT)
	had=g.ammo[4]
	click(true)
	g.tick(DT)
	click(false)
	row.tap_100_before_ready=until(func():return g.ammo[4]<had,.6)
	ready()
	g.ammo[0]=5
	g.reload()
	while g.reload_time>.12:g.tick(DT)
	click(true)
	g.tick(DT)
	click(false)
	had=g.capacity(0)
	row.tap_120_before_reloaded=until(func():return g.reload_time<=0. and g.ammo[0]<had,.6)

func dashing():
	ready()
	g.walking=Vector2.UP
	var from=g.flat(g.player)
	key(g.binds[6])
	row.press_to_dash=until(func():return g.flat(g.player).distance_to(from)>.05)
	until(func():return g.dash_time<=0.)
	row.dash_metres=snappedf(g.flat(g.player).distance_to(from),.01)
	ready()
	g.dash_wait=.12
	key(g.binds[6])
	row.dash_120_before_ready=until(func():return g.dash_time>0.,.6)
	ready()
	g.feel.stop(g,.11)
	g.preview=false
	g.feel.stop(g,.11)
	key(g.binds[6])
	g.preview=true
	var t=0.
	while g.dash_time>.1 and t<1.:
		g.tick(g.feel.flow(g,DT))
		t+=DT
	row.dash_half_done_in_hit_stop=roundi(t*1000.)

func walking():
	ready()
	g.mobile=true
	var base=g.hud.stick_pos(0)
	finger(0,base,true)
	slide(0,base+Vector2(84,0))
	var last=g.flat(g.player)
	var speeds=[]
	for i in 40:
		g.tick(DT)
		speeds.append(g.flat(g.player).distance_to(last)/DT)
		last=g.flat(g.player)
	var top=speeds.back()
	row.stick_to_90_percent=ceili(1000.*DT*(speeds.find(speeds.filter(func(v):return v>=top*.9)[0])+1))
	finger(0,base,false)
	var t=0
	for i in 60:
		g.tick(DT)
		var v=g.flat(g.player).distance_to(last)/DT
		last=g.flat(g.player)
		if v>.1:t=i+1
	row.release_to_stop=roundi(t*1000.*DT)
	# How far a thumb that wandered off must travel back to turn around.
	finger(0,base,true)
	slide(0,base+Vector2(260,0))
	var need=0
	while need<400:
		need+=2
		slide(0,base+Vector2(260-need,0))
		if g.stick.x<-.5:break
	row.thumb_px_to_turn_back=need
	finger(0,base,false)
	ready()
	# Half a push of the thumb.
	finger(0,base,true)
	slide(0,base+Vector2(52,0))
	for i in 40:g.tick(DT)
	last=g.flat(g.player)
	g.tick(DT)
	row.speed_at_60_percent_push=roundi(100.*g.flat(g.player).distance_to(last)/DT/top)
	finger(0,base,false)

func aiming():
	ready()
	g.mobile=true
	g.aim_assist=2
	var had=g.ammo[0]
	g.spawn(1,Vector2(6,0),0,true)
	var z=g.enemies.back()
	z.position=g.world(Vector2(6,0))
	var spot=g.hud.stick_pos(1)
	finger(1,spot,true)
	g.tick(DT)
	finger(1,spot,false)
	row.tap_on_aim_side=until(func():return g.ammo[0]<had,.3)
	row.tap_found_the_foe=g.aim.dot(Vector2.RIGHT)>.98
	# Sweep the thumb a degree at a time. The largest step of the aim is what
	# the player feels as the game taking over.
	for foes in [[Vector2(6,0)],[Vector2(6,0),Vector2(6,2.6)]]:
		ready()
		g.aim_assist=2
		for at in foes:
			g.spawn(1,at,0,true)
			g.enemies.back().position=g.world(at)
		var worst=0.
		var prev=null
		var off=0.
		for i in 90:
			var raw=Vector2.from_angle(deg_to_rad(-40.+i))
			g.aim=g.touch.settle(g,g.touch.assisted(g,Vector2.ZERO,raw),DT)
			if prev!=null:worst=maxf(worst,rad_to_deg(absf(prev.angle_to(g.aim))))
			off=maxf(off,rad_to_deg(absf(raw.angle_to(g.aim))))
			prev=g.aim
		row["assist_jump_deg_%d_foes"%foes.size()]=snappedf(worst,.1)
		row["assist_pull_deg_%d_foes"%foes.size()]=snappedf(off,.1)

func hitting():
	ready()
	g.spawn(1,Vector2(0,-5),0,true)
	var z=g.enemies.back()
	z.position=g.world(Vector2(0,-5))
	z.vitality=400.
	z.health=400.
	z.feel.erase("enter")
	for i in 5:g.update_fallen(DT)
	g.damage(z,40,Vector2.UP,false,false,"QA")
	var h=z.feel.hit
	var best=0.
	var peak=0
	for i in 60:
		if not z.feel.has("hit"):break
		var v=g.feel.body.envelope(z.feel,DT)
		if i==0:row.hit_first_frame_percent=roundi(100.*v/h[3])
		if v>best:
			best=v
			peak=i+1
	row.hit_to_peak=roundi(peak*1000.*DT)

# An ordinary bite: arms up first, and a step back in time saves the hero.
func biting():
	for away in [false,true]:
		ready()
		g.mode="expedition"
		g.spawn(1,Vector2(.6,0),0,true)
		var z=g.enemies.back()
		z.position=g.surface(Vector2(.6,0))
		z.feel.erase("enter")
		z.cooldown=0.
		var t=0.
		while t<.7 and g.player.health>=120.:
			g.update_enemies(DT)
			t+=DT
			if away and t>.08:g.player.position=g.surface(Vector2(-1.6,0))
		if away:row.bite_dodged_by_stepping_back=g.player.health>=120.
		else:row.bite_wind_up=roundi(t*1000.)

func pictures():
	ready(9)
	for i in 5:
		g.spawn(1+i%3,Vector2(-2.+i,-4.),0,true)
		var z=g.enemies.back()
		z.position=g.surface(Vector2(-2.+i,-4.))
		z.vitality=400.
		z.health=400.
		z.feel.erase("enter")
	for i in 20:
		for z in g.enemies:z.cooldown=9.
		g.tick(DT)
	g.shoot()
	for z in g.enemies.slice(0,2):g.damage(z,20,Vector2.UP,false,false,"QA")
	g.tick(DT)
	await snap("feel-flash")
	g.player.health=22.
	for i in 30:
		for z in g.enemies:z.cooldown=9.
		g.tick(DT)
	g.sound.pulse=g.sound.beat
	await snap("feel-low")
	g.player.health=120.
	# The view leans toward the pointer.
	g.preview=false
	g.set_process(false)
	g.mobile=true
	g.aim=Vector2.UP
	g.aim_id=1
	for i in 120:g.track(DT)
	print("lean %s"%g.feel.lead)
	check(g.feel.lead.y<-.6 and g.feel.lead.length()<1.75,"no lean")
	await snap("feel-lean")
	g.preview=true
	g.aim_id=-1

# Wall time from a press to the end of the frame that shows the shot.
func live():
	ready(9)
	g.set_process(false)
	var times=[]
	for i in 24:
		g.shot_time=0.
		g.ammo[9]=60
		OS.delay_usec(randi_range(1000,15000))
		var began=Time.get_ticks_usec()
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		e.position=Vector2(640,200)
		Input.parse_input_event(e)
		await process_frame
		while g.ammo[9]==60 and Time.get_ticks_usec()-began<400000:
			g.tick(1./60.)
			if g.ammo[9]==60:await process_frame
		await RenderingServer.frame_post_draw
		times.append((Time.get_ticks_usec()-began)*.001)
		g.firing=false
		for j in 3:
			g.tick(1./60.)
			await process_frame
	times.sort()
	print("LIVE press to drawn frame: median %.1f ms, slowest %.1f ms"%[times[times.size()/2],times.back()])

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=4422
	g.choice("hq")
	g.choice("practice_build")
	g.choice("return")
	c=g.mix
	pressing()
	dashing()
	walking()
	aiming()
	hitting()
	biting()
	for k in row:print("%-34s %s"%[k,row[k]])
	verdict()
	if DisplayServer.get_name()!="headless":
		await pictures()
		await live()
	await done()

# The game must stay at least this quick.
func verdict():
	for k in ["press_to_shot","tap_inside_one_frame","press_to_dash","tap_on_aim_side"]:check(row[k]>0 and row[k]<=17,"%s %d ms"%[k,row[k]])
	for k in ["tap_100_before_ready","tap_120_before_reloaded","dash_120_before_ready"]:check(row[k]>0 and row[k]<=140,"%s %d ms"%[k,row[k]])
	check(row.stick_to_90_percent<=50 and row.release_to_stop<=70,"walk %d %d"%[row.stick_to_90_percent,row.release_to_stop])
	check(row.dash_half_done_in_hit_stop<=110,"dash held by the hit stop")
	check(absf(row.dash_metres-2.6)<.05,"dash length %.2f"%row.dash_metres)
	check(row.thumb_px_to_turn_back<=150,"stick far away")
	check(row.tap_found_the_foe,"tap missed")
	check(row.assist_jump_deg_1_foes<6. and row.assist_jump_deg_2_foes<14.,"aim jumps %s %s"%[row.assist_jump_deg_1_foes,row.assist_jump_deg_2_foes])
	check(row.hit_first_frame_percent>=35 and row.hit_to_peak<=50,"late reaction")
	check(row.bite_wind_up>=150 and row.bite_wind_up<=260 and row.bite_dodged_by_stepping_back,"bite %d ms, dodged %s"%[row.bite_wind_up,row.bite_dodged_by_stepping_back])
	# Too early is too early: nothing may happen long after the press.
	ready()
	g.dash_wait=.6
	key(g.binds[6])
	check(until(func():return g.dash_time>0.,1.)==-1,"old dash remembered")
