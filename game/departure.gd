extends RefCounted
const Geo=preload("res://geometry.gd")
const Flight=preload("res://flight.gd")
const Names=["HELICOPTER","MILITARY TRUCK","APC","ROAD EXIT","RAIL EVAC","PATROL BOAT","BUNKER","CONVOY","EMERGENCY EVAC","BRIDGE"]
const Regions=[3,8,8,3,1,2,4,1,5,4,3,9,0,1,5,1,7,8,7,2,6,6,6,4,7,6,8,2,2,0]
const CONTRACT=[-1,1,7,8,0,2,4,3,9,2,8,6]
const OLIVE="646343"
const METAL="454242"
const PLATE="958464"
const GLASS="202832"
const AMBER="f6be4e"
const RED="bf402b"
var scene
var rig
var runner
var door
var beacon
var motor
var foam
var wheels=[]
var kind=0
var route=-1
var t=0.
var old_camera
var old_size
var anchor=Vector3(190,85,0)

func start(g,index):
	if is_instance_valid(scene):return
	if index>=0 and (g.state!="paths" or index>=g.op.s.route.size()):return
	if index<0 and not g.op.s.won:return
	route=index
	var site=g.expedition.evac
	kind=Regions[g.op.s.map]
	if site.kind and site.s.settled and not site.s.failed and not g.op.s.endless:kind=CONTRACT[site.kind]
	if index<0:kind=0
	# Save the choice screen. Relaunching during the cutaway can never award
	# another boss or consume a route twice.
	if not g.preview:g.checkpoint()
	g.op.panel(g,"departure")
	t=0.
	old_camera=g.camera.global_transform
	old_size=g.camera.size
	scene=Node3D.new()
	g.level.add_child(scene)
	scene.position=anchor
	runner=g.make_actor(0,Vector2.ZERO)
	runner.reparent(scene,false)
	runner.equip(g.gun,g.parts)
	wheels=[]
	door=null
	motor=null
	ground(g)
	if kind==0:
		rig=Flight.new()
		scene.add_child(rig)
		rig.construct(g,true)
		rig.scale=Vector3.ONE*.86
		motor=rig.engine
	else:
		rig=Node3D.new()
		scene.add_child(rig)
		if kind in [3,6,9]:gate()
		elif kind==5:boat()
		elif kind==4:train()
		elif kind==8:
			g.arena.car(Vector2.ZERO,0,"e8ddc4",true,true,true).build(rig,Geo.Paint.VEHICLE)
		else:
			transport(rig,kind==2)
			if kind==7:
				for i in [-1.,1.]:
					var escort=g.arena.car(Vector2.ZERO,0,"6d734c",true,false,true).build(rig,Geo.Paint.VEHICLE)
					escort.position.z=7.3*i
		if not kind in [3,6,9]:
			motor=AudioStreamPlayer.new()
			rig.add_child(motor)
			motor.stream=preload("res://sounds/motor.wav")
			if g.setting_fx:motor.play()
	beacon=OmniLight3D.new()
	scene.add_child(beacon)
	beacon.light_color=Color("ef6129")
	beacon.omni_range=6.
	step(g,0.)

func ground(g):
	var mesh=Geo.new()
	var water=kind in [5,9]
	mesh.box(Vector3(0,-.66,0),Vector3(92,1,76),"3a6872" if water else "8e883c")
	var rng=RandomNumberGenerator.new()
	rng.seed=g.run_seed+kind*729
	for i in 290:
		var p=Vector3(rng.randf_range(-24.,24.),-.152,rng.randf_range(-17.,17.))
		if water:
			mesh.box(p,Vector3(.17+rng.randf()*2.,.021,.064),"689597" if i%3 else "344c59")
		else:
			mesh.solid(p,Vector3(1.+rng.randf()*2.,.019,.87),"aa904e" if i%3 else "71762d",.97,Vector3.ZERO,6)
			if absf(p.z)>4.7:
				for j in 3:mesh.rod(p,p+Vector3(.07*(j-1),rng.randf_range(.17,.49),.06),.048,"cbae64" if j else "50562a",.04)
	if kind==5:
		for i in 52:
			mesh.box(Vector3(i*.42-11,.046,4.91),Vector3(.409,.24,6.66),"88714f" if i%4 else "716045")
		for i in range(-9,10,3):
			mesh.solid(Vector3(i,.26,1.8),Vector3(.35,1.18,.35),"574738")
			mesh.solid(Vector3(i,.73,1.8),Vector3(.39,.14,.39),"ad996f")
	else:
		mesh.box(Vector3(0,-.1,0),Vector3(76,.2,9.4),"605963" if kind not in [0,4,6,9] else "83786c")
		for i in range(-16,17):
			if kind==4:mesh.box(Vector3(i,.063,0),Vector3(.22,.111,2.34),"634836")
			else:mesh.box(Vector3(i*3.1,.008,0),Vector3(1.41,.012,.113),"e0cfad")
		for side in [-1,1]:
			mesh.box(Vector3(0,.009,4.18*side),Vector3(74,.013,.116),"d5b362")
			if kind==4:mesh.box(Vector3(0,.17,.8*side),Vector3(76,.128,.103),METAL)
			if kind==9:
				mesh.box(Vector3(0,1.,4.44*side),Vector3(56,.17,.17),"8f412e")
				for i in range(-12,13,2):
					mesh.box(Vector3(i,.59,4.44*side),Vector3(.2,1.19,.19),METAL)
					mesh.rod(Vector3(i,.98,4.44*side),Vector3(i+2,.1,4.44*side),.06,"914431")
	if not water:
		for i in range(-5,6):
			var base=Vector3(i*2.71,0,-4.19+rng.randf_range(-.37,.05))
			mesh.solid(base+Vector3.UP*.45,Vector3(2.49,1.2,.68),"9d8c73",.77)
			for j in 5:mesh.box(base+Vector3(j*.4-.84,.66,.298),Vector3(.18,.51,.035),RED if i%2 else METAL,Vector3(-.1,0,-.42))
			if i%2:
				mesh.solid(base+Vector3.UP*1.214,Vector3(.22,.34,.21),AMBER)
		for i in 44:
			var s=rng.randf_range(-.36,.36)
			var p=Vector3(rng.randf_range(-18.,18.),.014,rng.randf_range(-4.,4.))
			mesh.solid(p,Vector3(.49+s,.012,.21),METAL if i%3 else "81736b",.91,Vector3.ZERO,5)
		for i in 15:
			var base=Vector3(rng.randf_range(-14.,14.),0,rng.randf_range(-9.,-5.4))
			mesh.box(base+Vector3.UP*.6,Vector3(1.19,1.45,.97),OLIVE)
			mesh.box(base+Vector3(0,.83,.49),Vector3(.435,.191,.036),"cab977")
			mesh.box(base+Vector3.UP*1.3,Vector3(1.25,.11,1.09),METAL)
			for x in [-.44,.44]:mesh.box(base+Vector3(x,.61,.001),Vector3(.102,1.5,1.01),PLATE)
	mesh.build(scene)

func axle(mesh,p,rail=false):
	var r=.42 if rail else .536
	for side in [-1,1]:
		var base=Vector3((.85 if rail else 1.27)*side,r+(.23 if rail else 0.),p)
		var wheel=Geo.new()
		wheel.rod(Vector3(-.17,0,0),Vector3(.17,0,0),r,"282528",1.,14)
		wheel.rod(Vector3(.17*side,0,0),Vector3(.204*side,0,0),r*.69,PLATE,1.,12)
		for j in 8:
			var a=j*TAU/8.
			wheel.box(Vector3(.22*side,.217*sin(a),.217*cos(a)),Vector3(.045,.082,.078),METAL)
		var node=wheel.build(mesh)
		node.position=base
		wheels.append(node)

func transport(root,armor):
	var m=Geo.new()
	m.solid(Vector3(0,.85,0),Vector3(2.46,.8,6.7),OLIVE,1.08)
	m.solid(Vector3(0,1.48,.04),Vector3(2.82,.69,6.66),"737354",.84)
	m.box(Vector3(0,.742,3.4),Vector3(2.85,.29,.26),METAL)
	for axle_z in [-2.38,-1.12,.97,2.26]:axle(root,axle_z)
	for side in [-1,1]:
		m.box(Vector3(side*.95,1.29,3.344),Vector3(.54,.198,.091),"ffdf96")
		m.box(Vector3(side*.53,1.607,3.204),Vector3(.83,.26,.105),GLASS,Vector3(-.19,0,0))
		for i in 8:
			var p=Vector3(side*1.357,1.331,i*.757-2.68)
			m.box(p,Vector3(.13,.581,.67),"535947")
			m.box(p+Vector3(.072*side,.199,0),Vector3(.034,.061,.52),PLATE)
	for i in 9:m.box(Vector3((i-4)*.118,.998,3.381),Vector3(.072,.286,.068),GLASS)
	if armor:
		m.solid(Vector3(0,2.097,.23),Vector3(2.32,.57,2.42),"495444",.75)
		m.rod(Vector3(0,2.17,1.),Vector3(0,2.31,4.34),.122,METAL)
		m.solid(Vector3(.49,2.426,.09),Vector3(.74,.16,.72),PLATE)
		for side in [-1,1]:
			for j in 4:
				m.rod(Vector3(.91*side,1.929,.4*j-.72),Vector3(1.21*side,2.29,.4*j-.63),.092,METAL)
	else:
		m.solid(Vector3(0,2.22,2.04),Vector3(2.37,1.1,1.93),OLIVE,.88)
		m.box(Vector3(0,2.31,3.002),Vector3(1.91,.53,.075),GLASS)
		m.solid(Vector3(0,2.17,-1.17),Vector3(2.62,1.22,4.06),"787050",.82)
		for j in 5:m.box(Vector3(0,2.65,-2.82+j*.832),Vector3(2.29,.31,.083),"454531")
		m.box(Vector3(-1.274,1.71,-.21),Vector3(.17,1.81,1.17),"39352b")
		for side in [-1,1]:
			m.box(Vector3(1.143*side,2.313,2.094),Vector3(.061,.584,1.23),GLASS)
			m.box(Vector3(1.181*side,2.281,1.96),Vector3(.06,.62,.048),PLATE)
			m.rod(Vector3(1.111*side,1.951,2.71),Vector3(1.602*side,2.267,2.684),.05,METAL)
			m.box(Vector3(1.603*side,2.345,2.688),Vector3(.172,.378,.147),METAL)
			for j in 5:m.box(Vector3(1.206*side,2.254,-2.82+j*.832),Vector3(.074,1.093,.08),METAL,Vector3(0,0,.157*side))
			for j in 3:m.box(Vector3(1.381*side,1.34,1.57+j*.34),Vector3(.08,.089,.24),AMBER)
	var hatch=Geo.new()
	hatch.box(Vector3.ZERO,Vector3(.103,1.329,1.233),OLIVE)
	hatch.box(Vector3(-.064,.29,0),Vector3(.036,.257,.669),GLASS)
	hatch.box(Vector3(-.098,-.064,.36),Vector3(.062,.085,.242),PLATE)
	door=hatch.build(root)
	for i in 27:
		var p=Vector3(-1.437,1.127+.21*sin(i*4.1),2.97-.236*i)
		m.solid(p,Vector3(.043,.058+.044*cos(i),.11),"8a5538",.34,Vector3.ZERO,5)
	for side in [-1,1]:
		m.rod(Vector3(1.42*side,.674,-.396),Vector3(1.42*side,.674,.22),.052,PLATE)
	m.rod(Vector3(.82,1.78,-2.81),Vector3(.88,3.54,-2.96),.026,METAL)
	m.build(root)

func train():
	var m=Geo.new()
	for i in [-1,0,1]:
		var x=11.65*i
		m.solid(Vector3(0,1.829,x),Vector3(2.8,2.53,11.45),"6a7773")
		m.solid(Vector3(0,3.219,x),Vector3(2.86,.33,11.47),METAL,.81)
		for side in [-1,1]:
			m.box(Vector3(side*1.41,1.44,x),Vector3(.07,.31,11.32),RED)
			for j in range(-5,6):
				var p=Vector3(side*1.418,2.269,x+j*.936)
				m.box(p,Vector3(.074,.83,.812),GLASS)
				m.box(p+Vector3(.05*side,.33,0),Vector3(.041,.049,.764),PLATE)
		m.box(Vector3(-1.48,1.827,x),Vector3(.143,2.4,1.54),"1a1617" if i==0 else RED)
		for j in [-4,-2,2,4]:
			m.box(Vector3(0,3.47,x+j),Vector3(1.69,.27,1.26),"64635a")
			for l in 6:m.box(Vector3(0,3.61,x+j-.43+l*.17),Vector3(1.49,.032,.064),METAL)
		m.box(Vector3(-1.72,.487,x),Vector3(.75,.19,1.63),METAL)
		for y in [-4.21,-2.94,2.94,4.21]:axle(rig,x+y,true)
	m.build(rig)
	var panel=Geo.new()
	panel.box(Vector3.ZERO,Vector3(.14,2.36,1.52),RED)
	panel.box(Vector3(-.083,.42,0),Vector3(.05,.824,1.16),GLASS)
	door=panel.build(rig)

func boat():
	var m=Geo.new()
	m.solid(Vector3(0,.246,0),Vector3(2.12,.98,6.56),"454b47",1.26)
	m.solid(Vector3(0,.74,0),Vector3(2.88,.14,8.41),"b85e31",.94)
	m.solid(Vector3(0,1.337,1.16),Vector3(1.84,1.09,2.32),PLATE,.78)
	m.box(Vector3(0,1.586,1.21),Vector3(1.68,.52,2.29),GLASS)
	m.box(Vector3(0,1.979,1.17),Vector3(2.03,.136,2.51),OLIVE)
	m.rod(Vector3(0,2.,.92),Vector3(0,3.41,.91),.049,METAL)
	for side in [-1,1]:
		for j in 5:
			var p=Vector3(1.4*side,.54,j*1.24-2.48)
			m.rod(p,p+Vector3(.08*side,0,0),.29,"28242a",1.,12)
		m.box(Vector3(.67*side,.572,-3.83),Vector3(.73,1.02,.83),METAL)
	for side in [-1,1]:
		for j in 7:
			var p=Vector3(1.27*side,.83,-3.13+j)
			if j==3 and side<0:continue
			m.rod(p,p+Vector3.UP*.433,.034,PLATE)
			if j<6 and (side>0 or j not in [2,3]):m.rod(p+Vector3.UP*.433,p+Vector3(0,.433,1.),.039,PLATE)
		m.box(Vector3(side*.53,.894,-1.84),Vector3(.78,.24,1.22),OLIVE)
		m.box(Vector3(side*.53,.99,-1.82),Vector3(.821,.174,.17),METAL)
	m.rod(Vector3(-.79,2.46,.91),Vector3(.79,2.46,.91),.053,METAL)
	m.solid(Vector3(0,3.41,.91),Vector3(.197,.189,.197),RED)
	m.build(rig)
	var wake=Geo.new()
	for j in 32:
		var pos=Vector3((1.43+j*.064)*(-1 if j%2 else 1),0,-1.34-j*.26)
		wake.solid(pos,Vector3(.58+.34*sin(j),.03,.92),"a7d7d1",.678,Vector3.ZERO,5)
	foam=wake.build(rig)

func gate():
	var m=Geo.new()
	if kind==6:
		m.box(Vector3(0,1.36,3.73),Vector3(24,3.24,3.69),"706653")
		m.box(Vector3(0,1.3,1.81),Vector3(3.3,2.59,.21),"191617")
		for i in [-1,1]:
			m.box(Vector3(i*1.8,1.35,1.76),Vector3(.29,2.82,.48),METAL)
		m.box(Vector3(0,2.774,1.69),Vector3(3.94,.28,.436),PLATE)
	else:
		for side in [-1,1]:
			var p=Vector3(side*3.43,0,0)
			m.box(p+Vector3.UP,Vector3(.48,2.21,.48),METAL)
			m.solid(p+Vector3.UP*2.26,Vector3(.37,.41,.37),AMBER)
	m.build(rig)
	var bar=Geo.new()
	if kind==6:
		for i in 9:bar.box(Vector3(0,.14+i*.284,0),Vector3(3.26,.271,.134),OLIVE)
	else:
		bar.box(Vector3(-3.31,0,0),Vector3(6.66,.278,.17),"e8dcc6")
		for j in 10:bar.box(Vector3(-.36-j*.661,0,-.096),Vector3(.36,.258,.049),RED)
	door=bar.build(rig)

func step(g,dt):
	t+=dt
	if t>=5.3:
		finish(g)
		return
	var approach=1.-smoothstep(0.,1.86,t)
	var board=smoothstep(1.72,2.17,t)-smoothstep(3.19,3.63,t)
	var leave=pow(clampf((t-3.46)/1.84,0.,1.),2.)
	var walk=clampf((t-1.95)/1.25,0.,1.)
	var foot=kind in [3,6,9]
	var x=-approach*14.+leave*17.
	var target=Vector3(0,1.,0)
	rig.rotation.y=PI*.5
	if kind==0:
		rig.position=Vector3(-6.*approach+leave*12.,1.44+approach*4.+leave*7.,0.)
		rig.rotation.z=.083*(approach-leave)
		rig.rotor.rotation.y=t*31.
		rig.tail.rotation.y=t*54.
		rig.hatch.position.z=-.46-board*1.29
		target+=rig.position*.46
	elif foot:
		rig.position.x=1.8
		if kind==6:door.position=Vector3(0,2.65*(smoothstep(1.,2.,t)-smoothstep(4.6,5.28,t)),1.621)
		else:
			door.position=Vector3(3.31,1.27,0)
			door.rotation.z=-board*1.48
	else:
		rig.position.x=x
		if kind==4:door.position=Vector3(-1.58,1.826,-board*1.62)
		if kind in [1,2,7]:door.position=Vector3(-1.507,1.416,-.08-1.33*board)
		if kind==5:
			foam.position.y=-.074-rig.position.y
			foam.scale.x=.47+.53*clampf(approach+leave,0.,1.)
			foam.visible=approach+leave>.018
			rig.position.y=sin(t*3.9)*.073
			rig.rotation.z=.043*sin(t*2.54)
		for wheel in wheels:wheel.rotation.x=x/(.42 if kind==4 else .536)
		target.x+=clampf(x*.37,-2.8,6.)
	if foot:
		var run=clampf((t-.39)/4.64,0.,1.)
		runner.position=Vector3(-5.+run*(8.82 if kind==6 else 14.2),0,0)
		runner.visible=kind!=6 or runner.position.x<3.46
		runner.rotation.y=PI*.5
		walk=run
		target.x=runner.position.x*.7
	else:
		runner.position=Vector3(-.42 if kind==0 else 0.,(.16 if kind==5 else 0.)+.62*smoothstep(.68,1.,walk),5.24-4.21*walk)
		runner.rotation.y=PI
		runner.visible=walk<.98
		if kind==5 and walk>=.98:
			runner.visible=true
			runner.position=rig.position+Vector3(-.27,.81,.91)
			runner.rotation.y=1.57
	runner.animate(dt,3.28 if walk>0 and walk<1 else 0.,0.)
	beacon.position=Vector3(2.,2.4,-2.7) if foot else rig.position+Vector3(0,2.37,0)
	beacon.light_energy=.35+1.15*pow(sin(t*10.),6)
	if motor:motor.volume_db=-13.-approach*12.-leave*20.
	g.camera.position=anchor+target+Vector3((-11.8+t if foot else 5.-t),10.,16.)
	g.camera.look_at(anchor+target)
	g.camera.size=10.9-.72*board+leave*2.1
	if t-dt<2.01 and t>=2.01:g.sound.play("metal")

func finish(g):
	if not is_instance_valid(scene):return
	if motor:motor.stop()
	scene.queue_free()
	scene=null
	g.camera.global_transform=old_camera
	g.camera.size=old_size
	if route<0:g.finish(true)
	else:g.op.travel(g,route)
