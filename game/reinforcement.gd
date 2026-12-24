extends RefCounted
const Road=preload("res://district.gd")
const Flight=preload("res://flight.gd")
const Base=preload("res://airbase.gd")
const Geo=preload("res://geometry.gd")
const Transport=preload("res://departure.gd")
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
var chassis
var ring
var audio

func busy(g):
	return not s.is_empty() or is_instance_valid(g.op.gunship.chopper) or g.convoy.run!=null

func route(g):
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

func deploy(g,id):
	if id<0 or id>=NAMES.size() or busy(g) or g.op.s.condition==g.op.Rules.ISOLATED:return false
	var point=g.flat(g.player)
	var path=route(g) if id<6 else []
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
		var approach=maxf(2.6,start.distance_to(stop)/10.) if id<6 else 2.6
		s={"id":id,"time":0.,"from":start,"to":stop,"approach":approach,"next":approach+.44,"shots":0}
		build(g)
	g.sound.play("radio")
	g.story.say(g,NAMES[id]+"    /    INBOUND")
	return true

func build(g):
	var id=s.id
	if id<6:
		body=Node3D.new()
		g.level.add_child(body)
		if id==3:g.arena.car(Vector2.ZERO,0,"cec1a4",true,true,true).build(body,Geo.Paint.VEHICLE)
		else:
			chassis=Transport.new()
			chassis.transport(body,id!=0)
			chassis.door.position=Vector3(-1.507,1.416,-.08)
			body.scale=Vector3.ONE*(.39 if id==5 else .84)
			if id in [2,4]:
				var kit=Geo.new()
				for side in [-1,1]:
					kit.box(Vector3(1.33*side,1.01,0),Vector3(.57,.44,6.6),"414236")
					for j in 17:
						kit.box(Vector3(1.54*side,.29,j*.365-2.92),Vector3(.19,.189,.32),"26272b")
				kit.rod(Vector3(0,2.22,1.),Vector3(0,3.41 if id==4 else 2.43,5.58),.165,"414438")
				kit.build(body)
		audio=AudioStreamPlayer.new()
		body.add_child(audio)
		audio.stream=preload("res://sounds/motor.wav")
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
		var drone=Geo.new()
		drone.solid(Vector3.ZERO,Vector3(1.04,.33,.76),"5f8986",.68)
		drone.box(Vector3(0,-.2,.32),Vector3(.36,.33,.29),"373733")
		for x in [-1,1]:
			for z in [-1,1]:
				var arm=Vector3(x*.73,.21,z*.617)
				drone.rod(Vector3.ZERO,arm,.065,"535348")
				drone.solid(arm,Vector3(.83,.04,.83),"34343c",1.,Vector3.ZERO,12)
				drone.solid(arm+Vector3.UP*.077,Vector3(.23,.11,.23),"e5ad4a")
		body=drone.build(g.level)
	else:
		body=Base.aircraft(true).build(g.level,Geo.Paint.AIRCRAFT)
		Base.propellers(body)
		body.scale=Vector3.ONE*(.59 if id==11 else .85)
	ring=g.disc(s.to,.79 if id>=6 else 1.91,"60d5da",.18)
	update_pose(g)

func update_pose(g):
	var id=s.id
	var t=s.time
	var arrive=1.-smoothstep(0.,s.approach,t)
	var leave=smoothstep(LIFE[id]-s.approach,LIFE[id],t)
	var axis=s.from.direction_to(s.to)
	var p=s.to.lerp(s.from,arrive+leave)
	var h=0.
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
	elif chassis:
		for wheel in chassis.wheels:wheel.rotation.x=s.from.distance_to(p)/.48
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
				g.op.team.soldier(g,role,g.resolve(p+Vector2.from_angle(PI*j)*2.53,.34),48.)
		3,8:
			if g.flat(g.player).distance_to(p)<8.:g.player.health=minf(120.,g.player.health+6.)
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
			if id in [2,4,11]:g.lob(src,dest,DAMAGE[id],.89,NAMES[id])
			else:
				var from=body.position+Vector3.UP*(.33 if id>=6 else 1.31)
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
		chassis=null
		audio=null
		return
	update_pose(g)
	if s.time<s.next or s.time>LIFE[id]-s.approach:return
	s.next=s.time+PERIOD[id]
	act(g)
