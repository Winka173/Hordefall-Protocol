extends "operation.gd"
# Vehicles that still run: placement, ride, limits, gun, save and explosion.
const Garage=preload("res://garage.gd")
const Ride=preload("res://driving.gd")

func fresh(kind):
	# The seeded choice is replaced by one of each kind on the first street.
	var c=g.Convoy.new()
	g.convoy=c
	var row=null
	for n in 40:
		g.arena.layout_seed+=1
		row=Ride.plan(g.arena,true)
		if row and Garage.vacant(g.arena,row[1],row[2],Garage.FOOT[kind],.3):break
	row[0]=kind
	c.install(g,row)
	g.player.position=g.surface(g.resolve(c.vehicle.pos+Vector2(c.foot.x+.7,0).rotated(-c.vehicle.yaw),.34))
	return c

func clear():
	for z in g.enemies:z.queue_free()
	g.enemies.clear()

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mouse_mode=false
	g.chosen_seed=5247
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	var kinds={}
	var found=0
	var seed0=g.arena.layout_seed
	for n in 60:
		g.arena.layout_seed=n
		var row=Ride.plan(g.arena)
		if not row:continue
		found+=1
		kinds[row[0]]=true
		if g.arena.area:check(g.arena.area.road_gap(row[1])>=Garage.FOOT[row[0]].x,"kerb")
		else:check(absf(row[1].dot(Garage.Road.FORWARD.normalized().orthogonal()))>=1.37+Garage.FOOT[row[0]].x,"lane")
	g.arena.layout_seed=seed0
	check(found>=18 and found<=52 and kinds.size()>=3,"spread %d %d"%[found,kinds.size()])
	for kind in Ride.RIDES:
		clear()
		g.player.health=100.
		var c=fresh(kind)
		check(c.nearby(g),kind+" reach")
		c.toggle(g)
		check(c.driving,kind+" board")
		var from=c.vehicle.pos
		var fuel=c.ride.fuel
		g.op.threat.sounds.clear()
		for i in 70:
			g.walking=c.world_dir()
			c.drive(g,1./60)
			c.update(g,1./60)
		check(c.vehicle.pos.distance_to(from)>.8,kind+" moved %.2f"%c.vehicle.pos.distance_to(from))
		check(c.ride.fuel<fuel,kind+" fuel")
		check(g.op.threat.sounds.any(func(a):return a[1]=="engine"),kind+" noise")
		g.track(1.)
		await snap("vehicle-"+kind)
		# A body in front of the bumper.
		var z=g.make_actor(1,Vector2.ZERO)
		g.enemies.append(z)
		z.position=g.surface(c.vehicle.pos+c.world_dir()*(c.foot.y+.1))
		var hp=z.health
		var wear=c.wear
		c.speed=c.ride.spec.speed*.8
		c.ride.hit(g,c,z,c.world_dir())
		check(z.health<hp and c.wear>wear and c.speed<c.ride.spec.speed*.8,kind+" ram")
		if c.ride.gun:
			var rounds=c.ride.rounds
			for i in 30:
				g.aim=c.world_dir()
				c.ride.gun_on(g,c,1./30,true)
			check(c.ride.rounds<rounds,kind+" gun")
		# Save shape and restore.
		var data={}
		c.save_into(data)
		var spent=c.ride.fuel
		c.ride.fuel=99.
		c.restore(g,data)
		check(is_equal_approx(c.ride.fuel,spent) and c.driving,kind+" restore")
		# An empty tank stops it.
		c.ride.fuel=0.
		for i in 60:
			g.walking=c.world_dir()
			c.drive(g,1./30)
		check(absf(c.speed)<.05,kind+" dry")
		c.exit_car(g)
		check(not c.driving and g.player.visible and g.resolve(g.flat(g.player),.34).distance_to(g.flat(g.player))<.02,kind+" exit")
		c.wear=c.ride.spec.hold
		c.update(g,.016)
		check(not c.vehicle.intact,kind+" burn out")
		for i in 30:g.update_effects(1./30)
	await corner()
	await company()
	await siren()
	done()

func corner():
	# On open road two wheels lean into the bend and leave rubber behind.
	clear()
	g.pyro.reset()
	for kind in ["moto","ram"]:
		var c=fresh(kind)
		c.pose(g,Garage.Road.street(-36.,0.),PI*.5-Garage.Road.FORWARD.angle())
		c.driving=true
		g.player.visible=false
		g.player.position=c.model.position
		for w in c.vehicle.bounds:g.arena.walls.erase(w)
		g.sparks.clear()
		for i in 50:
			g.walking=c.world_dir().rotated(.0 if i<35 else .9)
			c.drive(g,1./60)
			c.update(g,1./60)
			g.update_effects(1./60)
		var up=c.model.transform.basis.y
		var tilt=Vector2(up.x,up.z).dot(c.world_dir().rotated(.9)-c.world_dir()*c.world_dir().dot(c.world_dir().rotated(.9)))
		print(kind," tilt %.3f speed %.1f marks %d"%[tilt,c.speed,g.sparks.filter(func(s):return s[0]=="262328").size()])
		check(tilt>.05 if kind=="moto" else tilt<0.,kind+" lean")
		check(g.sparks.any(func(s):return s[0]=="262328"),kind+" skid")
		g.track(1.)
		await snap("vehicle-turn-"+kind)
		c.driving=false
		g.player.visible=true

func company():
	# Two soldiers climb on, shoot from the bed, ride along and get off again.
	clear()
	g.player.health=100.
	g.pyro.reset()
	var c=fresh("pickup")
	for i in 2:g.op.team.soldier(g,i,c.vehicle.pos+Vector2(2.4,i),-1.)
	c.toggle(g)
	check(c.ride.crew.size()==2,"board")
	var from=c.vehicle.pos
	var z=g.make_actor(1,Vector2.ZERO)
	g.enemies.append(z)
	z.health=4000.
	for i in 60:
		g.walking=c.world_dir().rotated(.5 if i<20 else -.6)
		c.drive(g,1./60)
		c.update(g,1./60)
		z.position=g.surface(c.vehicle.pos+c.world_dir()*5.)
		for u in g.op.team.units:u.wait=minf(u.wait,.1)
		g.op.team.tick(g,1./60)
	check(c.vehicle.pos.distance_to(from)>1. and c.ride.crew.all(func(u):return g.flat(u.node).distance_to(c.vehicle.pos)<3.),"ride along")
	check(z.health<4000.,"passengers shoot")
	clear()
	c.wear=roundi(c.ride.spec.hold*.8)
	c.ride.fuel=0.
	var before=c.wear
	for i in 40:
		c.drive(g,1./60)
		c.update(g,1./60)
		g.op.team.tick(g,1./60)
		g.update_effects(1./60)
	g.track(1.)
	await snap("vehicle-crew")
	check(c.wear>before,"fire spreads")
	if c.driving:c.exit_car(g)
	check(c.ride.crew.is_empty() and g.op.team.units.all(func(u):return not u.has("ride") and u.node.visible),"get off")

func siren():
	clear()
	var at=Garage.Road.FORWARD.normalized()*56.
	var rng=RandomNumberGenerator.new()
	var t=Garage.put(g.arena,at,.9,"police",Garage.PARKED,Garage.look("2f3a48","d5d0c0",0,rng))
	var ride=g.convoy.ride
	ride.flashers.clear()
	ride.beacons(g)
	var f=ride.flashers.filter(func(v):return v.t==t)[0]
	g.player.position=g.surface(at+Vector2(3,0))
	g.op.threat.sounds.clear()
	g.fx_field.impact(g,t,2,at,Vector2.RIGHT,false)
	ride.flash(g,.1)
	check(f.left>10. and g.op.threat.sounds.any(func(a):return a[1]=="siren"),"siren")
	var seen={}
	for i in 30:
		ride.clock+=.05
		ride.flash(g,.05)
		for k in 2:if f.lights[k].visible:seen[k]=true
	check(seen.size()==2,"beacon")
	g.track(1.)
	await snap("vehicle-siren")
	for i in 260:ride.flash(g,.05)
	check(f.left<=0.,"siren never stops")
