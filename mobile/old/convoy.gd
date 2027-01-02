extends RefCounted
const Base=preload("res://old/airbase.gd")
const Geo=preload("res://old/geometry.gd")
const Ride=preload("res://old/driving.gd")
const Garage=preload("res://old/garage.gd")
const Hoist=preload("res://old/hoist.gd")
const Under=preload("res://old/underground.gd")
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
var ride=Ride.new()
var foot=Vector2(1.16,2.575)
var heat=0.
var number=0         # which of several this one is
var spare=[]         # the others, each a row of KEEP
const KEEP=["vehicle","model","ride","foot","wear","heat","beams","number"]

func setup(game,region):
	zone=region
	if game.arena.region>=0:
		ride.beacons(game)
		var rows=Ride.fleet(game.arena)
		for i in rows.size():
			if i:stash()
			install(game,rows[i])
			number=i
		if rows:return
		var row=Ride.plan(game.arena)
		if row:install(game,row)
		return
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
	equip(game)

# A vehicle of the operation, bare so that its wheels and gun can turn.
func install(game,row):
	var made=ride.build(game,row)
	model=made[0]
	vehicle=made[1]
	foot=Garage.FOOT[ride.kind]
	equip(game)

# Several machines share this one driver: the nearest is taken over whole, the
# others wait as they were left.
func stash():
	spare.append(KEEP.map(func(key):return get(key)))
	var lights=ride.flashers
	ride=Ride.new()
	ride.flashers=lights
	beams=[]
	wear=0
	heat=0.
	brakes=0.

func change(i):
	var next=spare[i]
	for spot in beams:spot.visible=false
	var lights=ride.flashers
	var time=ride.clock
	spare[i]=KEEP.map(func(key):return get(key))
	for k in KEEP.size():set(KEEP[k],next[k])
	ride.flashers=lights
	ride.clock=time
	brakes=0.

func closest(game):
	var me=game.flat(game.player)
	var far=me.distance_to(vehicle.pos) if ready() else INF
	var best=-1
	for i in spare.size():
		var t=spare[i][0]
		var d=me.distance_to(t.pos)
		if d<far-1. and d<9. and not t.hp.has(0.):
			far=d
			best=i
	if best>=0:change(best)

func turn_to(n):
	for i in spare.size():
		if number!=n and spare[i][7]==n:change(i)

func equip(game):
	var arena=game.arena
	if arena.night:
		for side in ([-1,1] if ride.kind=="" else [0]):
			var spot=SpotLight3D.new()
			model.add_child(spot)
			spot.position=Vector3(.82*side,.91,foot.y)
			spot.rotation=Vector3(-.19,PI,0.)
			spot.light_color=Color("ffdb9c")
			spot.light_energy=2.17
			spot.spot_range=11.
			spot.spot_angle=26.
			spot.visible=false
			beams.append(spot)
	if motor:return
	motor=AudioStreamPlayer.new()
	motor.bus="World"
	game.level.add_child(motor)
	motor.stream=preload("res://old/sounds/motor.wav")
	motor.volume_db=-17.
	bombing=AudioStreamPlayer.new()
	bombing.bus="World"
	game.level.add_child(bombing)
	bombing.stream=preload("res://old/sounds/flyby.wav")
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
	if local.x>foot.x+1.65 or local.y>foot.y+1.24:return false
	var edge=vehicle.pos+(diff.rotated(vehicle.yaw).clamp(-foot,foot)).rotated(-vehicle.yaw)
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
		w[0]=p+Vector2(w[2].x*(i%2*2-1),w[2].y*(i/2*2-(vehicle.bounds.size()/2-1))).rotated(-yaw)
		w[1]=yaw
		vehicle.hits[i]=w[0]
	if vehicle.surface:game.arena.wreckage.refresh(vehicle)

# How steeply the ground rises ahead. Only plans with hills have any.
func slope(game):
	if not game.arena.area:return 0.
	var v=world_dir()*foot.y*.7
	return atan2(game.surface(vehicle.pos+v).y-game.surface(vehicle.pos-v).y,foot.y*1.4)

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
		if ride.kind!="":ride.board(game,self)

func exit_car(game):
	model.rotation=Vector3(-slope(game),vehicle.yaw,0)
	park(game)
	if ride.kind!="":ride.leave(game,self)
	var chosen=last_safe
	var best=INF
	for side in [-1,1]:
		for v in [Vector2((foot.x+.78)*side,0),Vector2((foot.x+.78)*side,1.4),Vector2((foot.x+.78)*side,-1.48),Vector2(0,(foot.y+.8)*side)]:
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
	var far=foot.y-foot.x*.953
	for z in ([-far,0.,far] if foot.y>1.2 else [-far,far]):
		var point=p+Vector2(0,z).rotated(-yaw)
		if (point.length()>game.world_limit-foot.x+.02 and game.arena.region<0) or point.distance_squared_to(game.resolve(point,foot.x))>.000001:return false
	if foot.x<.7:return true
	for x in [.17-foot.x,foot.x-.17]:
		for z in [.205-foot.y,foot.y-.205]:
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
	var spec=ride.spec
	var fire=ride.kind!="" and ride.point(game,heading)
	if stick.length()>.09:
		var rev=heading.dot(stick.normalized())<-.68
		var requested=stick*(-1. if rev else 1.)
		# Heavy ones need some way on before they come round.
		var bite=1. if ride.kind in ["","moto","quad"] else .4+.6*minf(1.,absf(speed)/3.)
		var angle=clampf(wrapf(atan2(requested.x,requested.y)-yaw,-PI,PI),-dt*spec.turn*bite,dt*spec.turn*bite)
		if clear_path(game,vehicle.pos,yaw+angle):yaw+=angle
		power=heading.dot(stick)*(spec.back if rev else spec.speed)
		if not rev:power=maxf(0.,power)
		if ride.kind!="" and ride.fuel<=0.:power=0.
	speed=move_toward(speed,power,dt*(21. if power*speed<=0. else spec.gain))
	heading=Vector2.DOWN.rotated(-yaw)
	var next=vehicle.pos+heading*speed*dt
	if not clear_path(game,next,yaw):
		if absf(speed)>4.:
			game.sound.play("metal")
			if ride.kind!="":wear+=roundi(absf(speed)*.5)
		speed=0.
		next=vehicle.pos
	pose(game,next,yaw)
	game.player.position=model.position
	model.rotation.x=clampf((speed-power)*.009,-.057,.057)-slope(game)
	if ride.kind=="":
		model.rotation.z=.014*speed*heading.cross(stick)
		game.aim=heading
	else:
		ride.roll_on(game,self,dt,power,stick)
		ride.gun_on(game,self,dt,fire)
		if spec.get("open",false):
			ride.ride(game,self)
			if (fire or game.burst_left>0) and game.shot_time<=0. and game.reload_time<=0. and game.banner<1.3:game.shoot()
	game.walking=heading*clampf(speed/6.,-1.,1.)
	if game.sound.effects:
		if not motor.playing:motor.play()
		motor.pitch_scale=.83+absf(speed)*.083
	else:motor.stop()
	pulse-=dt
	if pulse<=0 and absf(speed)>2.:
		pulse=.071
		for x in [.2-foot.x,foot.x-.2]:
			var pos=game.surface(next+Vector2(x,-foot.y*.66).rotated(-yaw),.24)
			game.particle(pos,game.world(-heading*speed*.19,.73),.18,"b99362",.34,false)
	for z in game.enemies.duplicate():
		var offset=(game.flat(z)-next).rotated(yaw)
		if absf(offset.x)>foot.x+.31 or absf(offset.y)>foot.y+.24:continue
		if absf(speed)>3.3 and offset.y*speed>0 and bumps.get(z.get_instance_id(),0.)<game.run_time:
			bumps[z.get_instance_id()]=game.run_time+.69
			if ride.kind!="":ride.hit(game,self,z,heading)
			else:
				game.damage(z,roundi(absf(speed)*12),heading*signf(speed),false,true,"VEHICLE")
				game.sound.play("crush")
				speed*=.88
		if z.health>0:
			z.knock=next.direction_to(game.flat(z))*5.
			if absf(speed)<1. and brakes<=0 and game.mode!="range":
				brakes=.75
				wear+=8
				game.sound.play("metal")
	if wear>=spec.hold:
		game.detonate(next,3.74,193)
		game.arena.wreckage.collapse(game,vehicle,false)
		exit_car(game)

# Steel around the driver takes the blow. On an open saddle most of it lands.
func absorb(game,n):
	wear+=int(n)
	if ride.spec.get("open",false):return false
	game.hurt=.56
	game.sound.play("metal")
	return true

func gunner():return driving and ride.gunner()

func request(game):
	if charges<=0 or run!=null or delay>0:return
	charges-=1
	var aim=game.aim.normalized()
	var target=(game.flat(game.player)+aim*7.4).limit_length(game.world_limit-3.6)
	launch(game,target,aim.orthogonal(),0.)
	if game.sound.effects:bombing.play()
	game.sound.play("radio")

func launch(game,target,axis,time):
	var plane
	if Under.at(game.arena):
		# No plane under rock: a rack of rockets rises and fires the same three.
		plane=Hoist.raise(game,"rockets",Under.spot(game,game.flat(game.player)))
		if bombing:bombing.stream=preload("res://old/sounds/jet.wav")
	else:
		plane=Garage.detail_plane(Base.aircraft(true)).build(game.level,Geo.Paint.AIRCRAFT)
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
		var mark=game.disc(pos,3.17,"ef9431",.143,"crack")
		run.payload.append([pos,eta,mark,bomb])
	update_strike(game,0.)

const IRON="413e39"
func update_strike(game,dt):
	run.time+=dt
	var t=run.time
	var axis=run.axis
	var center=run.target
	var rack=run.node is Hoist
	if rack:
		run.node.pose(smoothstep(0.,1.,t)-smoothstep(2.5,3.1,t))
		run.node.look(game.flat(run.node),center)
	else:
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
			if rack:
				var from=run.node.muzzle()
				var to=game.world(item[0],0.)
				item[3].position=from.lerp(to,fall)+Vector3.UP*sin(fall*PI)*2.6
				var way=(to-from+Vector3.UP*cos(fall*PI)*PI*2.6).normalized()
				item[3].basis=Basis(Quaternion(Vector3.DOWN,way)) if way.y<.999 else Basis.IDENTITY
			else:item[3].position=game.world(item[0]-axis*remain*16.16,7.53*(1.-fall*fall))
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
	if spare and not driving:closest(game)
	for spot in beams:spot.visible=driving
	ride.clock+=dt*float(not driving)
	ride.flash(game,dt)
	if ride.kind=="" or not vehicle.intact:return
	ride.smoulder(game,self,dt)
	if vehicle.hp.has(0.):ride.strip(self)
	elif not driving:
		ride.stops.visible=false
		if wear>=ride.spec.hold:
			game.detonate(vehicle.pos,3.74,193)
			if vehicle.intact:game.arena.wreckage.collapse(game,vehicle,false)

func save_into(data):
	if run!=null:data.air_run=[run.target,run.axis,run.time]
	if not vehicle:return
	data.transport=[vehicle.pos,vehicle.yaw,driving,wear,last_safe,charges]
	if ride.kind!="":data.transport.append([ride.kind,ride.fuel,ride.rounds])
	if spare:
		var now=number
		data.fleet=[now]
		for i in spare.size()+1:
			turn_to(i)
			data.fleet.append([ride.kind,vehicle.pos,vehicle.yaw,wear,ride.fuel,ride.rounds])
		turn_to(now)
	
func restore(game,data):
	if data.has("air_run"):launch(game,data.air_run[0],data.air_run[1],data.air_run[2])
	if not data.has("transport") or not vehicle:return
	if spare and data.has("fleet"):
		for i in mini(data.fleet.size()-1,spare.size()+1):
			var row=data.fleet[i+1]
			turn_to(i)
			if row[0]!=ride.kind:continue
			pose(game,row[1],row[2])
			model.rotation.x=-slope(game)
			wear=row[3]
			ride.fuel=row[4]
			ride.rounds=row[5]
		turn_to(data.fleet[0])
	var v=data.transport
	if ride.kind!="":
		if v.size()<7 or v[6][0]!=ride.kind:return
		ride.fuel=v[6][1]
		ride.rounds=v[6][2]
	pose(game,v[0],v[1])
	wear=v[3]
	charges=v[5]
	if v[2]:
		driving=true
		game.player.visible=false
		for w in vehicle.bounds:game.arena.walls.erase(w)
		last_safe=v[4]
		if ride.kind!="":ride.board(game,self)
