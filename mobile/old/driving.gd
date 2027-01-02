extends RefCounted
# Vehicles that still run. One per region at most, never needed to finish it.
# Fuel, engine noise and wear keep a run through a horde short.
const Garage=preload("res://old/garage.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Road=preload("res://old/district.gd")
# speed, reverse, turn rate, gain, ram force per m/s, speed kept after a hit,
# wear it can take, seconds of fuel, wear per body, engine noise.
const LEGACY={"speed":10.8,"back":5.8,"turn":3.75,"gain":13.9,"ram":12.,"keep":.88,"hold":100,"fuel":-1.,"scuff":0,"noise":0.}
const RIDES={
	"moto":{"speed":14.2,"back":3.2,"turn":5.4,"gain":19.,"ram":4.,"keep":.55,"hold":62,"fuel":70.,"scuff":7,"noise":11.,"open":true,"lean":.42,"seats":[]},
	"quad":{"speed":11.4,"back":4.6,"turn":4.5,"gain":16.,"ram":6.5,"keep":.72,"hold":88,"fuel":75.,"scuff":5,"noise":10.,"open":true,"lean":.12,"seats":[Vector3(0,.86,-.78)]},
	"pickup":{"speed":11.4,"back":5.8,"turn":3.3,"gain":12.5,"ram":11.,"keep":.86,"hold":112,"fuel":72.,"scuff":3,"noise":13.,"lean":.05,"seats":[Vector3(-.5,.66,-1.1),Vector3(.5,.66,-1.5),Vector3(-.45,.66,-2.1)]},
	"jeep":{"speed":12.2,"back":6.2,"turn":3.7,"gain":14.,"ram":9.,"keep":.84,"hold":124,"fuel":64.,"scuff":3,"noise":13.,"lean":.06,"seats":[Vector3(-.52,.72,-1.6),Vector3(.52,.72,-1.8)],"gun":Vector3(0,1.98,-.3),"rounds":150,"rate":.12,"hit":17},
	"ram":{"speed":9.8,"back":4.4,"turn":2.6,"gain":8.6,"ram":24.,"keep":.95,"hold":176,"fuel":60.,"scuff":2,"noise":16.,"lean":.04,"seats":[Vector3(-.5,.75,-1.2),Vector3(.5,.75,-1.6),Vector3(-.45,.75,-2.2)]},
	"mrap":{"speed":7.6,"back":3.4,"turn":2.1,"gain":6.6,"ram":17.,"keep":.93,"hold":270,"fuel":56.,"scuff":2,"noise":17.,"lean":.03,"seats":[Vector3(-.4,.7,-.9),Vector3(.4,.7,-.9),Vector3(-.4,.7,-1.9),Vector3(.4,.7,-1.9)],"closed":true,"gun":Vector3(0,2.62,-1.),"rounds":110,"rate":.17,"hit":27}}
const WHEELS={"moto":[[0,.36,-.72],[0,.36,.76]],"quad":[[.46,.31,-.62],[.46,.31,.66]]}
const CHOICE={"town":["moto","pickup","quad","pickup"],"rural":["quad","pickup","moto","ram"],"works":["ram","pickup","quad","moto"],"army":["jeep","mrap","moto","jeep"],"ruin":["ram","moto","jeep","quad"]}
static var meshes={}
var kind=""
var spec=LEGACY
var fuel=0.
var rounds=0
var wheels=[]
var gun=null
var gun_yaw=0.
var stops=null
var shot=0.
var hum=0.
var puff=0.
var gore=0.
var roll=0.
var steer=0.
var burn=0.
var said=false
var crew=[]
var flashers=[]
var clock=0.

# ---- where it stands

# The machines a wide plan parks along the way, see RIDES in area_dawn_grand.gd:
# the same row as below for each, or null where the seed left no room.
static func fleet(arena):
	var list=arena.area.plan.get("RIDES") if arena.region>=0 and arena.area else null
	if list==null:return []
	var out=[]
	for i in list.size():
		var rng=RandomNumberGenerator.new()
		rng.seed=hash([arena.layout_seed,arena.region,"fleet",i])
		var v=list[i]
		var foot=Garage.FOOT[v[3]]
		var yaw=deg_to_rad(v[2])
		for k in 60:
			var p=Vector2(v[0],v[1])+Vector2.from_angle(k*2.4)*1.3*sqrt(k)
			var nose=p+Vector2.DOWN.rotated(-yaw)*(foot.y+1.6)
			if not arena.area.inside(p) or out.any(func(o):return o[1].distance_to(p)<6.):continue
			if not Garage.vacant(arena,p,yaw,foot,.45) or not Garage.vacant(arena,nose,yaw,Vector2(foot.x,1.),.12):continue
			out.append([v[3],p,yaw,rng])
			break
	return out

static func plan(arena,must=false):
	if arena.region<0 or arena.layout_version<6 or not arena.has_meta("district"):return null
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([arena.layout_seed,arena.region,"ride"])
	if rng.randf()>.62 and not must:return null
	var d=arena.get_meta("district")
	var list=CHOICE[Garage.mood(arena)]
	var id=list[rng.randi_range(0,list.size()-1)]
	var foot=Garage.FOOT[id]
	var nodes=arena.detour.nodes if arena.sector else []
	for attempt in 90:
		var side=1 if rng.randf()<.5 else -1
		var x=rng.randf_range(8.,25.)*(1. if rng.randf()<.5 else -1.)
		var y=side*(1.72+foot.x+rng.randf_range(0.,.5))
		if attempt>50:y=side*rng.randf_range(5.6,6.6)
		var p=d.street(x,y)
		var yaw=PI*.5-Road.FORWARD.angle()+(PI if rng.randf()<.5 else 0.)+rng.randf_range(-.06,.06)
		if arena.area:
			var at=arena.area.verge(rng,foot.x+.25)
			if at==null:continue
			p=at[0]
			yaw=at[1]+PI*.5*(1. if rng.randf()<.5 else -1.)+rng.randf_range(-.06,.06)
		if nodes.any(func(n):return n.distance_to(p)<3.6):continue
		if not Garage.vacant(arena,p,yaw,foot,.55):continue
		# Room to pull out past the nose.
		var nose=p+Vector2.DOWN.rotated(-yaw)*(foot.y+1.6)
		if not Garage.vacant(arena,nose,yaw,Vector2(foot.x,1.),.12):continue
		return [id,p,yaw,rng]
	return null

func build(game,row):
	var arena=game.arena
	kind=row[0]
	spec=RIDES[kind]
	fuel=spec.fuel
	rounds=spec.get("rounds",0)
	var ink=Garage.livery(kind,Garage.PAINTS[row[3].randi_range(0,11)],row[3])
	var first=arena.walls.size()
	arena.walls.append([row[1],row[2],Garage.FOOT[kind]])
	var body=Garage.instance(arena,kind,Garage.PARKED,Garage.look(ink[0],ink[1],Garage.PARKED,row[3]),true)
	body.position=game.surface(row[1])
	body.rotation.y=row[2]
	fit(body)
	var t=arena.wreckage.register(arena,first,[body],"car",Garage.HEALTH.get(kind,119),Color(ink[0]),row[1])
	t["model"]=kind
	t["state"]=Garage.PARKED
	if Garage.FOOT[kind].y<1.2:t["tiny"]=true
	return [body,t]

static func part(key,make):
	if not meshes.has(key):
		var g=Geo.new()
		make.call(g)
		meshes[key]=g.mesh(Geo.Paint.VEHICLE)
	var node=MeshInstance3D.new()
	node.mesh=meshes[key]
	node.material_override=Geo.Paint.surface(Geo.Paint.VEHICLE)
	return node

func fit(body):
	var spots=[]
	var r=.36
	var wide=.14
	if WHEELS.has(kind):
		for w in WHEELS[kind]:
			for s in ([1] if w[0]==0 else [-1,1]):spots.append([Vector3(w[0]*s,w[1],w[2]),s])
		if kind=="quad":
			r=.31
			wide=.28
	else:
		var s=Garage.CARS[kind]
		r=s.r
		wide=.38 if kind=="mrap" else .32
		for z in s.axles:
			for side in [-1,1]:spots.append([Vector3(side*(s.w-.13),s.r,z),side])
	for spot in spots:
		var side=spot[1]
		var node=part(["wheel",kind,side],func(g):
			if kind=="moto":Garage.bike_wheel(g,Vector3.ZERO,r,wide)
			else:Garage.tyre(g,Vector3.ZERO,r,wide,side,"mud"))
		body.add_child(node)
		node.position=spot[0]
		wheels.append([node,spot[0],r])
	if spec.has("gun"):
		gun=part(["gun",kind],func(g):
			if kind=="jeep":Garage.gun_mount(g,Vector3.ZERO)
			else:Garage.turret(g,Vector3.ZERO))
		body.add_child(gun)
		gun.position=spec.gun
	stops=lamp("ff3a22",.13)
	body.add_child(stops)
	stops.visible=false
	stops.position=Vector3(0,.8 if kind!="mrap" else 1.02,-Garage.FOOT[kind].y-.02)
	stops.scale=Vector3(.7 if kind=="moto" else Garage.FOOT[kind].x*1.7,1,1)

# A plain lit slab for brake lights and beacons.
static func lamp(tint,h):
	var node=MeshInstance3D.new()
	var box=BoxMesh.new()
	box.size=Vector3(1.,h,.05)
	node.mesh=box
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(tint)
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func title():return Garage.TITLE.get(kind,"DRIVE")

# ---- at the wheel

# The gunner's or rider's aim, read the same way as on foot.
func point(game,heading):
	var at=game.flat(game.player)
	var right=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
	var held=game.aim_id>=0 and game.cross.length()>game.zone_dead
	if right.length()>game.pad_dead:
		game.controller=true
		game.mouse_mode=false
		game.aim=Vector2(right.x,right.y*1.48).normalized()
	elif held:game.aim=game.touch.assisted(game,at,Vector2(game.cross.x,game.cross.y*1.48).normalized())
	elif game.mouse_mode and not game.mobile:
		var origin=game.camera.position+Vector3(0.,game.player.position.y+1.23-23.-game.rise,-27.)
		var delta=game.get_viewport().get_mouse_position()-game.camera.unproject_position(origin)
		if delta.length()>6:game.aim=Vector2(delta.x,delta.y/maxf(.1,absf(game.camera.basis.y.z))).normalized()
	else:game.aim=heading
	return game.firing or held or right.length()>game.pad_dead or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>.4

func gunner():return spec.get("open",false) or gun!=null and rounds>0

func roll_on(game,c,dt,power,stick):
	clock+=dt
	var heading=c.world_dir()
	var quick=absf(c.speed)
	var turn=heading.cross(stick) if stick.length()>.09 else 0.
	roll+=c.speed*dt/wheels[0][2]
	steer=lerpf(steer,clampf(-turn,-.5,.5),1.-exp(-dt*10.))
	var ahead=wheels[-1][1].z
	for w in wheels:w[0].basis=Basis(Vector3.UP,steer if w[1].z==ahead else 0.)*Basis(Vector3.RIGHT,roll)
	# Lean into a turn on two wheels, sway out of it on four. The idle engine shivers.
	var side=turn*quick/spec.speed
	c.model.rotation.z=lerpf(c.model.rotation.z,side*spec.lean*(1. if kind!="moto" else -1.)*-1.,1.-exp(-dt*9.))
	var shiver=.004+.006*minf(1.,quick/6.)
	if game.shake_setting<=0.:shiver=0.
	c.model.position.y+=shiver*sin(clock*61.)+.012*sin(clock*13.)*minf(1.,quick/7.)
	stops.visible=power*c.speed<-.01 or quick>.6 and absf(power)<.1
	if spec.fuel>0. and fuel>0.:
		fuel=maxf(0.,fuel-dt*(.18+.82*quick/spec.speed))
		if fuel<=0. and not said:
			said=true
			game.story.say(game,"OUT OF FUEL")
			game.sound.play("click")
	hum-=dt
	if hum<=0.:
		hum=.45
		if game.op.enabled and fuel>0.:game.op.threat.noise(c.vehicle.pos,"engine",spec.noise*(.5+.5*quick/spec.speed)*game.op.weather.hush,1.1,1.)
	puff-=dt
	if puff<=0.:
		puff=.3 if game.reduced else .16
		var back=c.vehicle.pos-heading*(Garage.FOOT[kind].y+.1)+heading.orthogonal()*Garage.FOOT[kind].x*.5
		if fuel>0.:game.pyro.emit(game.Pyro.SMOKE,game.surface(back,.4),game.world(-heading*1.4,.6),.16+.12*float(power!=0.),.9,.1,.3)
		if absf(turn)*quick>.4*spec.speed or stops.visible and quick>5.:
			for s in [-1,1]:
				var q=c.vehicle.pos-heading*Garage.FOOT[kind].y*.6+heading.orthogonal()*Garage.FOOT[kind].x*.8*s
				game.beam(game.surface(q,.035),game.surface(q+heading*quick*.18,.035),.11,"262328",3. if game.reduced else 6.)
				game.particle(game.surface(q,.2),game.world(-heading*1.2,.9),.2,"a8947a",.5,false)
		if gore>0.:
			var q=c.vehicle.pos-heading*Garage.FOOT[kind].y*.7+heading.orthogonal()*Garage.FOOT[kind].x*.75*(1. if int(clock*9.)%2 else -1.)
			game.stain(q,.34*minf(1.,gore),"6d2620",14.)
	gore=maxf(0.,gore-dt)

func ride(game,c):
	# A rider sits up on the saddle and can still use his own gun.
	var pilot=game.player
	pilot.visible=true
	var lift=-.1 if kind=="moto" else -.06
	pilot.position=c.model.transform*Vector3(0,lift,-.36 if kind=="moto" else -.3)
	pilot.rotation.y=atan2(game.aim.x,game.aim.y)
	pilot.animate(.016,0.,wrapf(c.vehicle.yaw-pilot.rotation.y,-PI,PI))
	sit(pilot,1.05 if kind=="moto" else 1.2)

static func sit(actor,bend):
	for i in 2:
		actor.thighs[i].rotation=Vector3(-bend,0,(i*2-1)*.3)
		actor.calves[i].rotation.x=bend*1.05

func gun_on(game,c,dt,fire):
	shot=maxf(0.,shot-dt)
	if gun==null:return
	gun_yaw=lerp_angle(gun_yaw,atan2(game.aim.x,game.aim.y)-c.vehicle.yaw,1.-exp(-dt*(14. if kind=="jeep" else 7.)))
	gun.rotation.y=gun_yaw
	if not fire or shot>0. or rounds<=0 or game.banner>=1.3:return
	shot=spec.rate
	rounds-=1
	if rounds==0:game.story.say(game,"MOUNTED GUN EMPTY")
	var way=c.vehicle.yaw+gun_yaw
	var dir=Vector2(sin(way),cos(way)).rotated(randf_range(-.03,.03))
	var from=c.vehicle.pos+Vector2(spec.gun.x,spec.gun.z).rotated(-c.vehicle.yaw)
	var muzzle=c.model.transform*(spec.gun+Vector3(sin(gun_yaw),0,cos(gun_yaw))*(1.3 if kind=="jeep" else 1.8)+Vector3(0,.5,0))
	var reach=game.shot_limit(from,dir,15.)
	var free=reach
	var best=null
	for z in game.enemies:
		if not z.visible or z.health<=0:continue
		var diff=game.flat(z)-from
		var along=dir.dot(diff)
		if along>0. and along<reach and absf(dir.cross(diff))<.52*z.scale.x+.02*along:
			reach=along
			best=z
	for barrel in game.arena.barrels:
		var diff=barrel[0]-from
		if diff.dot(dir)>1.5 and diff.dot(dir)<reach and absf(diff.cross(dir))<.42:
			game.explode(barrel)
			best=null
			reach=diff.dot(dir)
			break
	var end=from+dir*reach
	game.gun_fx.muzzle(game,muzzle,dir,6,false)
	game.gun_fx.trail(game,muzzle,game.surface(end,1.1),6,false)
	game.sound.play("gun_heavy",-9.,.8 if kind=="jeep" else .62)
	game.op.threat.noise(from,"gun",15.*game.op.weather.hush,1.,.8)
	if best:game.damage(best,roundi(spec.hit*game.op.build.friend_power(0,.4)),dir,false,false,"VEHICLE")
	elif is_equal_approx(reach,free) and reach<15.:
		game.gun_fx.contact(game,game.surface(end,1.),dir,game.arena.wreckage.shot(game,end,dir,spec.hit),false)

# Bodies in front of the bumper. Heavy ones stop the vehicle and dent it.
func hit(game,c,z,heading):
	var heavy=z.kind==7 or z.scale.x>1.3 or z.has_meta("boss")
	var force=absf(c.speed)*spec.ram*(.5 if heavy else 1.)
	var dir=heading*signf(c.speed)
	c.wear+=spec.scuff*(5 if heavy else 1)
	c.speed*=.2 if heavy else spec.keep
	var side=signf(dir.cross(game.flat(z)-c.vehicle.pos))
	game.damage(z,roundi(force),dir.rotated(side*.35),false,not spec.get("open",false),"VEHICLE")
	z.knock=dir.rotated(side*.5)*minf(13.,3.+absf(c.speed)*1.1)
	if game.blood>0:gore=1.8
	game.shake=maxf(game.shake,.16 if heavy else .06)
	game.sound.play("crush")
	if heavy:game.sound.play("metal")

# ---- company

func board(game,c):
	crew.clear()
	if spec.seats.is_empty() or not game.op.enabled:return
	for u in game.op.team.units:u.erase("ride")
	for u in game.op.team.units:
		if crew.size()>=spec.seats.size():break
		if u.family<2 or u.owner=="front" or u.hp<=0 or game.flat(u.node).distance_to(c.vehicle.pos)>7.5:continue
		u["ride"]=crew.size()
		crew.append(u)

func leave(game,c):
	for u in crew:
		u.erase("ride")
		if not is_instance_valid(u.node):continue
		u.node.visible=true
		var way=Vector2.from_angle(u.node.get_instance_id()%7)
		u.node.position=game.surface(game.resolve(c.vehicle.pos+way*2.6,.35))
		u.brain.rethink=0.
	crew.clear()

# Called by the squad in place of walking. Returns whom the passenger shoots at.
func seat(game,c,u,dt):
	var n=u.node
	var at=spec.seats[u.ride]
	n.visible=not spec.get("closed",false)
	n.position=c.model.transform*at
	var p=game.flat(n)
	u.brain.rethink-=dt
	if u.brain.rethink<=0. or not u.brain.alive(u.brain.foe):
		u.brain.rethink=.2
		u.brain.foe=u.brain.choose(game,p,c.vehicle.pos,u.role,0,null,false)
	var foe=u.brain.foe
	var face=p.direction_to(game.flat(foe)) if foe else c.world_dir()
	n.rotation.y=lerp_angle(n.rotation.y,atan2(face.x,face.y),1.-exp(-dt*12.))
	n.firing_pose=foe!=null
	n.animate(dt,0.,0.)
	if kind!="mrap":sit(n,.95)
	n.position.y-=.2
	return foe

# ---- wear, fire and lights, also while it stands empty

func smoulder(game,c,dt):
	var ratio=float(c.wear)/spec.hold
	if ratio<.5 or not c.vehicle.intact:return
	burn-=dt
	var nose=c.vehicle.pos+c.world_dir()*Garage.FOOT[kind].y*.62
	if burn<=0.:
		burn=.26 if game.reduced else .15
		var at=game.surface(nose,1.1 if Garage.FOOT[kind].y>1.2 else .7)
		game.pyro.smoke(at,.4+ratio*.8)
		if ratio>.78:game.pyro.flame(at,.5+.5*ratio)
	if ratio>.78 and game.mode!="range":c.heat+=dt*5.
	while c.heat>=1.:
		c.heat-=1.
		c.wear+=1

func strip(c):
	# Wheels and the gun go with the section that carried them.
	for w in c.vehicle.bounds:
		if c.vehicle.hp[w[4]]>0.:continue
		for e in wheels:
			if absf(w[2].y*(floori(w[4]/2.)*2.-(c.vehicle.bounds.size()/2-1))-e[1].z)<w[2].y+.25:e[0].visible=false
		if gun:gun.visible=c.vehicle.hp.count(0.)<2

# Beacons still turn on some service vehicles. Shooting one sets off its siren.
func beacons(game):
	var arena=game.arena
	if arena.region<0 or arena.layout_version<6:return
	for t in arena.wreckage.targets:
		if t.kind!="car" or t.get("state",0)==Garage.BURNT:continue
		var id=t.get("model","")
		if id!="police" and t.get("fleet",-1) not in [0,2]:continue
		var rng=Garage.dice(arena,t.pos,"siren")
		var root=Node3D.new()
		arena.add_child(root)
		root.position=Vector3(t.pos.x,0,t.pos.y)
		root.rotation.y=t.yaw
		var top=1.72 if id=="police" else 2.36
		var lights=[]
		for s in [-1,1]:
			var l=lamp("ff3420" if s<0 or id!="police" else "4a86ff",.16)
			root.add_child(l)
			l.position=Vector3(s*.36,top,-.1 if id=="police" else .9)
			l.scale=Vector3(.5,1,4.)
			l.visible=false
			lights.append(l)
		var key=t.bounds[0][3]
		flashers.append({"t":t,"id":key,"lights":lights,"alive":rng.randf()<.55,"wait":0.,"left":0.,"done":game.fx_field.alarmed.has(key)})

func flash(game,dt):
	for f in flashers:
		var on=f.t.hp.count(0.)==0
		if on and not f.done and game.fx_field.alarmed.has(f.id):
			f.done=true
			f.left=12.
		f.left=maxf(0.,f.left-dt)
		var beat=int(clock*(7. if f.left>0. else 2.6))
		for i in 2:f.lights[i].visible=on and (f.left>0. or f.alive) and beat%2==i and (f.left>0. or beat%6<4)
		if f.left<=0. or not on:continue
		f.wait-=dt
		if f.wait<=0.:
			f.wait=.9
			if game.op.enabled:game.op.threat.noise(f.t.pos,"siren",19.,2.4,1.4)
			game.sound.warning("alarm",f.t.pos-game.flat(game.player),-13.,1.)
