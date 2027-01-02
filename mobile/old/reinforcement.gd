extends RefCounted
const Road=preload("res://old/district.gd")
const Flight=preload("res://old/flight.gd")
const Base=preload("res://old/airbase.gd")
const Geo=preload("res://old/geometry.gd")
const Garage=preload("res://old/garage.gd")
const Hoist=preload("res://old/hoist.gd")
const Under=preload("res://old/underground.gd")
# One temporary deployment at a time. The legacy bomber and gunship retain
# their own pilots. IDs 7 and 13 route to them rather than duplicating them.
const NAMES=["TRANSPORT TRUCK","APC","TANK","MEDICAL VEHICLE","ARTILLERY VEHICLE","COMBAT UGV",
	"TRANSPORT HELICOPTER","ATTACK HELICOPTER","MEDICAL HELICOPTER","RECON DRONE","COMBAT DRONE",
	"HEAVY UAV","CARGO AIRCRAFT","STRIKE AIRCRAFT","GUNSHIP AIRCRAFT"]
const LIFE=[32.,38.,32.,31.,34.,32.,12.,19.,23.,21.,23.,22.,9.,3.1,24.]
const PERIOD=[60.,.82,3.9,4.,5.3,.55,60.,0.,4.,2.,.58,3.1,60.,0.,.51]
const DAMAGE=[0,25,94,0,92,16,0,0,0,0,14,62,0,0,21]
const ROTATION=[0,9,1,8,5,6,4,14,3,11,2,7,12,10,13]
var s={}
var body
var ring
var lane
var audio

func busy(g):
	return not s.is_empty() or g.op.auxiliary.busy() or is_instance_valid(g.op.gunship.chopper) or g.convoy.run!=null

# On a planned map a vehicle drives in from a gate and stops where the road is
# blocked or nearest to the player. Returns the gate, the stop and the line.
func drive_in(g):
	var me=g.flat(g.player)
	var best=[]
	var score=22.
	for line in g.arena.area.lanes(me):
		var near=line.find(me)
		for y in [-2.1,2.1,-1.2,1.2,0.]:
			var x=9.
			while x<minf(line.hi-1.,near+3.) and g.resolve(line.at(x,y),1.3).distance_squared_to(line.at(x,y))<.01:x+=1.
			var stop=minf(x-1.,near+3.)-3.65
			var d=line.at(stop,y).distance_to(me)
			if stop>8. and d<score:
				score=d
				best=[line.at(0.,y),line.at(stop,y),line,y,stop]
	return best

func route(g):
	if g.arena.area:return drive_in(g)
	var axis=Road.FORWARD.normalized()
	var center=g.flat(g.player).dot(axis)
	var best=[]
	var score=INF
	var extent=g.arena.half_length
	for side in [-1,1]:
		for lane in [-2.22,2.22,-1.25,1.25,0.]:
			var entry=Road.street(side*(extent+4.),lane)
			# Sweep the full lane before scheduling. The vehicle reverses on
			# departure and does not register new permanent navigation walls.
			for i in range(1,ceili(extent*2.-2.)):
				var mark=Road.street(side*(extent-i),lane)
				if g.resolve(mark,1.37).distance_squared_to(mark)>.01:break
				if i<9:continue
				var stop=mark+axis*side*3.65
				var d=absf(stop.dot(axis)-center)
				if d<score:
					best=[entry,stop]
					score=d
				if score<1.:return best
	return best if score<18. else []

# Roles name the two soldiers a transport drops. Without them the run decides.
func deploy(g,id,roles=[]):
	if id<0 or id>=NAMES.size() or busy(g) or g.op.Rules.active(g.op.s,g.op.Rules.ISOLATED):return false
	var point=g.flat(g.player)
	var path=route(g) if id<6 else []
	var rise=id>=6 and Under.at(g.arena)   # nothing flies under rock
	if id<6 and path.is_empty():return false
	if id==7:g.op.gunship.launch(g)
	elif id==13:
		var h=g.expedition.horde
		var focus=h.entry(h.lane) if h.lane>=0 else point+g.aim*10.
		if focus.distance_to(point)<8.:focus=point+g.aim*10.
		g.convoy.launch(g,focus,point.direction_to(focus).orthogonal(),0.)
	else:
		var start=path[0] if id<6 else point-Road.FORWARD*29.
		var stop=path[1] if id<6 else point+Vector2(2.,-2.)
		if rise:
			stop=Under.spot(g,point)
			start=stop
		var approach=1.8 if rise else maxf(2.6,start.distance_to(stop)/10.) if id<6 else 2.6
		if path.size()>2:approach=clampf(path[4]/14.,2.6,9.)
		s={"id":id,"time":0.,"from":start,"to":stop,"approach":approach,"next":approach+.44,"shots":0}
		if path.size()>2:s["run"]=[path[2].points,path[3],path[4]]
		lane=null
		if roles:s["roles"]=roles.duplicate()
		build(g)
	g.sound.play("radio")
	g.story.say(g,(Under.HOIST if rise else NAMES[id])+"    /    INBOUND")
	return true

func build(g):
	var id=s.id
	if id>=6 and Under.at(g.arena):
		body=Hoist.raise(g,Under.LOAD[id],s.to)
		audio=body.engine
	elif id<6:
		body=Node3D.new()
		g.level.add_child(body)
		Garage.arrival(body,["army","apc","tank","medic","howitzer","crawler"][id],["5f6646","6b6a4c","5f6646","cfc7ae","6b6a4c","74704f"][id],"b0402c")
		body.scale=Vector3.ONE*[.92,.92,.88,.96,.88,1.][id]
		audio=AudioStreamPlayer.new()
		audio.bus="World"
		body.add_child(audio)
		audio.stream=preload("res://old/sounds/motor.wav")
		audio.volume_db=-25.
		if g.setting_fx:audio.play()
	elif id in [6,8]:
		body=Flight.new()
		g.level.add_child(body)
		body.construct(g,true)
		body.scale=Vector3.ONE*.69
		audio=body.engine
		audio.volume_db=-21.
	elif id in [9,10]:
		body=Garage.arrival(g.level,"recon" if id==9 else "combat","8fa09a" if id==9 else "565c48")
	else:
		body=Garage.detail_plane(Base.aircraft(true),id!=12).build(g.level,Geo.Paint.AIRCRAFT)
		Base.propellers(body)
		body.scale=Vector3.ONE*(.59 if id==11 else .85)
	ring=g.disc(s.to,.79 if id>=6 else 1.91,"60d5da",.18)
	update_pose(g)

func update_pose(g):
	var id=s.id
	var t=s.time
	var arrive=1.-smoothstep(0.,s.approach,t)
	var leave=smoothstep(LIFE[id]-s.approach,LIFE[id],t)
	if body is Hoist:
		body.pose(1.-arrive-leave)
		if id==9:body.head.rotation.y=t*1.4
		ring.visible=false
		audio.volume_db=-46.+24.*(arrive+leave)
		audio.stream_paused=g.state!="play" or not g.setting_fx
		return
	var axis=s.from.direction_to(s.to)
	var p=s.to.lerp(s.from,arrive+leave)
	var h=0.
	if s.has("run"):
		# Saves keep the bare points, the line is drawn again from them.
		if lane==null:lane=g.arena.area.Lane.new(s.run[0])
		var x=s.run[2]*(1.-minf(1.,arrive+leave))
		p=lane.at(x,s.run[1])
		axis=lane.dir(x)
	if id>=6:
		var angle=t*(.42 if id==14 else .7)
		var orbit=Vector2.from_angle(angle)*(8. if id in [11,14] else 2.6)
		var fly=s.to+orbit
		if id==12:
			p=s.to+axis*(t-3.33)*9.
		else:
			p=fly.lerp(s.from,arrive)+axis*leave*29.
			axis=axis.lerp(Vector2(-orbit.y,orbit.x).normalized(),1.-arrive-leave)
		h=(3.51 if id in [6,8,9,10] else 6.5)+.23*sin(3.*t)+3.*(arrive+leave)
		if id in [6,8]:
			body.rotor.rotation.y=31.*t
			body.tail.rotation.y=56.*t
			body.hatch.position.z=-.46-(1.-arrive-leave)*1.3
		if id in [11,12,14]:
			for child in body.get_children():child.rotation.z=37.*t
	body.rotation.y=atan2(axis.x,axis.y)
	body.position=g.surface(p,h)
	if id<6:body.visible=arrive<.99 and leave<.99
	ring.position=g.surface(s.to if id>=6 else p,.051)
	if audio:audio.stream_paused=g.state!="play" or not g.setting_fx

func act(g):
	var id=s.id
	var p=s.to
	match id:
		0,6:
			for j in 2:
				var role=(g.run_seed+g.op.s.interventions*2+g.room+j)%18
				if s.has("roles"):role=s.roles[j%s.roles.size()]
				g.op.team.soldier(g,role,g.resolve(p+Vector2.from_angle(PI*j)*2.53,.34),48.)
		3,8:
			if g.flat(g.player).distance_to(p)<8.:g.heal(6.)
			for u in g.op.team.units:
				if u.family==2 and g.flat(u.node).distance_to(p)<8.:u.hp=mini(u.maxhp,u.hp+5)
		9:g.op.s.scan=4.
		12:
			g.drop(g.resolve(p,.34),4)
			g.drop(g.resolve(p+Vector2(1.3,.2),.34),g.random_part())
		_:
			var foe=g.nearest(p,15. if id!=5 else 9.)
			if not foe:return
			var dest=g.flat(foe)
			var src=g.flat(body)
			if body is Hoist:body.look(src,dest)
			if id in [2,4,11]:g.lob(src,dest,DAMAGE[id],.89,NAMES[id])
			else:
				var from=body.muzzle(.2-.4*float(s.shots%2)) if body is Hoist else body.position+Vector3.UP*(.33 if id>=6 else 1.31)
				g.beam(from,foe.position+Vector3.UP,.046,"ffce62",.12)
				g.damage(foe,DAMAGE[id],src.direction_to(dest),false,false,NAMES[id])
	s.shots+=1

func tick(g,dt):
	if s.is_empty():return
	s.time+=dt
	var id=s.id
	if s.time>=LIFE[id]:
		body.queue_free()
		ring.queue_free()
		s={}
		body=null
		ring=null
		audio=null
		return
	update_pose(g)
	if s.time<s.next or s.time>LIFE[id]-s.approach:return
	s.next=s.time+PERIOD[id]
	act(g)
