extends RefCounted
const Base=preload("res://airbase.gd")
const Geo=preload("res://geometry.gd")
const ROAD=Vector2(.76,.65)
var vehicle
var model
var driving=false
var speed=0.
var bumps={}
var motor
var beams=[]
var delay=0.
var charges=0
var run=null
var bombing
var zone=-1
var brakes=0.
var pulse=0.
var wear=0
var last_safe=Vector2.ZERO

func setup(game,region):
	zone=region
	if zone not in [0,4,11,-2]:return
	charges=1 if zone!=0 else 0
	var pos=Vector2(5.44,2.64).rotated(ROAD.angle())
	if zone==11:pos=Vector2(7.1,-2.11).rotated(ROAD.angle())
	if zone==-2:pos=Vector2(4.44,1.78)
	var yaw=PI*.5-ROAD.angle()
	var arena=game.arena
	var first=arena.walls.size()
	var paint="737043" if region==4 else ("c7bda5" if region==11 else "476757")
	var g=arena.car(Vector2.ZERO,0,paint,true,zone==11,true)
	model=g.build(arena)
	model.position=game.surface(pos)
	model.rotation.y=yaw
	arena.walls.append([pos,yaw,Vector2(1.16,2.575)])
	vehicle=arena.wreckage.register(arena,first,[model],"car",177,paint,pos)
	if arena.night:
		for side in [-1,1]:
			var spot=SpotLight3D.new()
			model.add_child(spot)
			spot.position=Vector3(.82*side,.91,2.56)
			spot.rotation=Vector3(-.19,PI,0.)
			spot.light_color=Color("ffdb9c")
			spot.light_energy=2.17
			spot.spot_range=11.
			spot.spot_angle=26.
			spot.visible=false
			beams.append(spot)
	motor=AudioStreamPlayer.new()
	game.level.add_child(motor)
	motor.stream=preload("res://sounds/motor.wav")
	motor.volume_db=-17.
	bombing=AudioStreamPlayer.new()
	game.level.add_child(bombing)
	bombing.stream=preload("res://sounds/flyby.wav")
	bombing.volume_db=-7.

func world_dir():
	return Vector2.DOWN.rotated(-vehicle.yaw)

func ready():
	return vehicle!=null and not vehicle.hp.has(0.)

func nearby(game):
	if driving:return true
	if not ready():return false
	var diff=game.flat(game.player)-vehicle.pos
	var local=diff.rotated(vehicle.yaw).abs()
	if local.x>2.81 or local.y>3.81:return false
	var edge=vehicle.pos+(diff.rotated(vehicle.yaw).clamp(Vector2(-1.16,-2.57),Vector2(1.16,2.57))).rotated(-vehicle.yaw)
	var length=edge.distance_to(game.flat(game.player))
	return length<1.63 and game.shot_limit(game.flat(game.player),-diff.normalized(),length)>=length-.075

func park(game):
	for w in vehicle.bounds:
		if vehicle.hp[w[4]]>0. and not game.arena.walls.has(w):game.arena.walls.append(w)
	game.arena.wreckage.dirty=true

func pose(game,p,yaw):
	vehicle.pos=p
	vehicle.yaw=yaw
	model.position=game.surface(p)
	model.rotation.y=yaw
	for i in vehicle.bounds.size():
		var w=vehicle.bounds[i]
		w[0]=p+Vector2(w[2].x*(i%2*2-1),w[2].y*2*(i/2-1)).rotated(-yaw)
		w[1]=yaw
		vehicle.hits[i]=w[0]
	if vehicle.surface:game.arena.wreckage.refresh(vehicle)

func toggle(game):
	if driving:
		exit_car(game)
	elif nearby(game):
		last_safe=game.flat(game.player)
		driving=true
		for w in vehicle.bounds:game.arena.walls.erase(w)
		game.arena.wreckage.dirty=true
		game.release_controls()
		game.dash_time=0.
		game.burst_left=0
		game.player.visible=false
		game.player.position=model.position
		game.story.near=null
		game.sound.play("metal")

func exit_car(game):
	model.rotation=Vector3(0,vehicle.yaw,0)
	park(game)
	var chosen=last_safe
	var best=INF
	for side in [-1,1]:
		for v in [Vector2(1.94*side,0),Vector2(1.94*side,1.4),Vector2(1.94*side,-1.48),Vector2(0,3.38*side)]:
			var p=vehicle.pos+v.rotated(-vehicle.yaw)
			if game.resolve(p,.4).distance_to(p)>.01:continue
			var cost=v.length()
			for z in game.enemies:
				if game.flat(z).distance_to(p)<1.1:cost+=4.
			if cost<best:
				best=cost
				chosen=p
	driving=false
	speed=0.
	game.player.visible=true
	game.player.position=game.surface(game.resolve(chosen,.37))
	game.hurt=maxf(game.hurt,.46)
	game.release_controls()
	game.sound.play("metal")
	motor.stop()

func clear_path(game,p,yaw):
	# Three overlapping body circles plus the four bumper corners.
	for z in [-1.47,0.,1.47]:
		var point=p+Vector2(0,z).rotated(-yaw)
		if (point.length()>game.world_limit-1.14 and game.arena.region<0) or point.distance_squared_to(game.resolve(point,1.16))>.000001:return false
	for x in [-.99,.99]:
		for z in [-2.37,2.37]:
			var point=p+Vector2(x,z).rotated(-yaw)
			if point.distance_squared_to(game.resolve(point,.22))>.000001:return false
	return true

func drive(game,dt):
	if not ready():
		exit_car(game)
		return
	var stick=game.walking
	var yaw=vehicle.yaw
	var heading=world_dir()
	var power=0.
	if stick.length()>.09:
		var rev=heading.dot(stick.normalized())<-.68
		var requested=stick*(-1. if rev else 1.)
		var angle=clampf(wrapf(atan2(requested.x,requested.y)-yaw,-PI,PI),-dt*3.75,dt*3.75)
		if clear_path(game,vehicle.pos,yaw+angle):yaw+=angle
		power=heading.dot(stick)*(5.8 if rev else 10.8)
		if not rev:power=maxf(0.,power)
	speed=move_toward(speed,power,dt*(21. if power*speed<=0. else 13.9))
	heading=Vector2.DOWN.rotated(-yaw)
	var next=vehicle.pos+heading*speed*dt
	if not clear_path(game,next,yaw):
		if absf(speed)>4.:game.sound.play("metal")
		speed=0.
		next=vehicle.pos
	pose(game,next,yaw)
	game.player.position=model.position
	model.rotation.x=clampf((speed-power)*.009,-.057,.057)
	model.rotation.z=.014*speed*heading.cross(stick)
	game.aim=heading
	game.walking=heading*clampf(speed/6.,-1.,1.)
	if game.sound.effects:
		if not motor.playing:motor.play()
		motor.pitch_scale=.83+absf(speed)*.083
	else:motor.stop()
	pulse-=dt
	if pulse<=0 and absf(speed)>2.:
		pulse=.071
		for x in [-.96,.96]:
			var pos=game.surface(next+Vector2(x,-1.7).rotated(-yaw),.24)
			game.particle(pos,game.world(-heading*speed*.19,.73),.18,"b99362",.34,false)
	for z in game.enemies.duplicate():
		var offset=(game.flat(z)-next).rotated(yaw)
		if absf(offset.x)>1.47 or absf(offset.y)>2.81:continue
		if absf(speed)>3.3 and offset.y*speed>0 and bumps.get(z.get_instance_id(),0.)<game.run_time:
			bumps[z.get_instance_id()]=game.run_time+.69
			game.damage(z,roundi(absf(speed)*12),heading*signf(speed),false,true,"VEHICLE")
			game.sound.play("crush")
			speed*=.88
		if z.health>0:
			z.knock=next.direction_to(game.flat(z))*5.
			if absf(speed)<1. and brakes<=0 and game.mode!="range":
				brakes=.75
				wear+=8
				game.sound.play("metal")
	if wear>=100:
		game.detonate(next,3.74,193)
		game.arena.wreckage.collapse(game,vehicle,false)
		exit_car(game)

func request(game):
	if charges<=0 or run!=null or delay>0:return
	charges-=1
	var aim=game.aim.normalized()
	var target=(game.flat(game.player)+aim*7.4).limit_length(game.world_limit-3.6)
	launch(game,target,aim.orthogonal(),0.)
	if game.sound.effects:bombing.play()
	game.sound.play("radio")

func launch(game,target,axis,time):
	var plane=Base.aircraft(true).build(game.level,Geo.Paint.AIRCRAFT)
	Base.propellers(plane)
	plane.rotation.y=atan2(axis.x,axis.y)
	plane.scale=Vector3.ONE*1.16
	run={"node":plane,"time":time,"target":target,"axis":axis,"payload":[]}
	for i in 3:
		var pos=target+axis*(i-1)*3.62
		var eta=1.86+i*.224
		if time>=eta:continue
		var g=Geo.new()
		g.rod(Vector3(0,-.47,0),Vector3(0,.37,0),.178,IRON)
		g.solid(Vector3(0,.4,0),Vector3(.46,.28,.46),"936338",.45)
		var bomb=g.build(game.level)
		bomb.visible=false
		var mark=game.disc(pos,3.17,"ef9431",.143)
		run.payload.append([pos,eta,mark,bomb])
	update_strike(game,0.)

const IRON="413e39"
func update_strike(game,dt):
	run.time+=dt
	var t=run.time
	var axis=run.axis
	var center=run.target
	var p=center+axis*((t-1.27)*16.16)
	run.node.position=game.world(p,6.84+maxf(0,t-1.65)*2.47)
	run.node.rotation.z=.109*sin(2.*t)
	for prop in run.node.get_children():prop.rotation.z=t*38.
	for item in run.payload.duplicate():
		var remain=item[1]-t
		var fall=clampf(1.-remain/.814,0.,1.)
		item[2].get_child(0).scale=Vector3.ONE*(.26+.74*clampf(remain/1.7,0.,1.))
		if remain<.814:
			item[3].visible=true
			item[3].position=game.world(item[0]-axis*remain*16.16,7.53*(1.-fall*fall))
		if remain<=0.:
			item[2].queue_free()
			item[3].queue_free()
			run.payload.erase(item)
			game.detonate(item[0],3.17,211,true,"BOMBER")
	if t>3.1:
		run.node.queue_free()
		run=null
		if game.mode=="range":
			delay=4.
			charges=1

func update(game,dt):
	delay=maxf(0.,delay-dt)
	brakes=maxf(0.,brakes-dt)
	if run!=null:update_strike(game,dt)
	if driving and not ready():exit_car(game)
	for spot in beams:spot.visible=driving

func save_into(data):
	if run!=null:data.air_run=[run.target,run.axis,run.time]
	if not vehicle:return
	data.transport=[vehicle.pos,vehicle.yaw,driving,wear,last_safe,charges]
	
func restore(game,data):
	if data.has("air_run"):launch(game,data.air_run[0],data.air_run[1],data.air_run[2])
	if not data.has("transport") or not vehicle:return
	var v=data.transport
	pose(game,v[0],v[1])
	wear=v[3]
	charges=v[5]
	if v[2]:
		driving=true
		game.player.visible=false
		for w in vehicle.bounds:game.arena.walls.erase(w)
		last_safe=v[4]
