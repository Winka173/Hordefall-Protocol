extends RefCounted
const Geo=preload("res://old/geometry.gd")
const ROAD=Vector2(.76,.65)
const OLIVE="656342"
const IRON="454342"
const BONE="dad2ab"

static func place(g,x,z):
	var p=Vector2(x,z).rotated(ROAD.angle())
	g.at(Vector3(p.x,0,p.y),-ROAD.angle())

static func roof(zone,i,cover):
	if i==1:return cover
	var g=Geo.new()
	var paint="746f52" if zone==4 else "7e8985"
	if i==0 and zone==11:
		# Ribbed barrel vault, raised skylights, rolling door header.
		for j in 10:
			var a=(j-4.5)*.219
			var z=sin(a)*3.56
			var h=1.46+cos(a)*2.6
			var tilt=Vector3(atan(tan(a)*.73),0,0)
			g.box(Vector3(0,h,z),Vector3(7.99,.157,.82),paint if j%3 else "737a76",tilt)
			for k in 13:g.box(Vector3(k*.654-3.92,h+.084,z),Vector3(.063,.127,.855),IRON,tilt)
			for s in [-1,1]:
				g.box(Vector3(s*3.76,(h+2.64)/2.,z),Vector3(.14,h-2.56,.76),"8c8980")
				if j in [3,6]:g.box(Vector3(s*1.65,h+.137,z),Vector3(1.78,.089,.53),"435c63",tilt)
		for s in [-1,1]:
			g.box(Vector3(2.38*s,1.46,3.02),Vector3(2.56,2.87,.144),"6f7774")
			for j in 11:g.box(Vector3(s*2.38,.24+j*.228,3.109),Vector3(2.57,.034,.05),"545c5b")
			g.box(Vector3(s*1.115,1.419,3.12),Vector3(.091,2.78,.081),"eea029")
	else:
		g.box(Vector3(0,2.877,0),Vector3(7.99,.303,6.01),IRON)
		g.box(Vector3(0,3.03,0),Vector3(7.68,.102,5.87),paint)
		for s in [-1,1]:
			g.box(Vector3(s*3.91,3.14,0),Vector3(.153,.37,6.02),"a29d80")
			g.box(Vector3(0,3.14,s*2.93),Vector3(7.98,.37,.15),"a29d80")
		if zone==11:
			g.solid(Vector3(0,3.99,-.57),Vector3(2.95,2.,2.55),"afa48e",.89)
			g.solid(Vector3(0,5.,-.57),Vector3(4.94,.34,3.76),IRON)
			g.solid(Vector3(0,5.75,-.57),Vector3(3.9,1.26,3.),"344c56",1.2)
			g.solid(Vector3(0,6.46,-.57),Vector3(5.,.21,3.94),BONE)
			for j in 8:
				var off=Vector3(cos(j*PI/4)*2.,0,sin(j*PI/4)*1.56)
				g.rod(Vector3(0,5.08,-.57)+off,Vector3(0,6.4,-.57)+off*1.2,.071,IRON)
			g.rod(Vector3(0,6.53,-.77),Vector3(0,8.31,-.77),.075,IRON)
			g.solid(Vector3(0,8.37,-.77),Vector3(.22,.24,.22),"f54729")
			g.box(Vector3(0,7.,-.77),Vector3(2.29,.234,.43),"b25834",Vector3(0,.42,0))
		else:
			for j in 9:
				var x=j*.875-3.5
				g.box(Vector3(x,3.16,-2.45),Vector3(.853,.39,.63),OLIVE,Vector3(0,.05*sin(j),0))
				for k in 2:g.box(Vector3(x+(k-.5)*.5,3.17,-2.45),Vector3(.045,.411,.65),IRON)
			if i==0:
				for j in 4:
					var x=1.76*j-2.68
					g.box(Vector3(x,3.26,.15),Vector3(1.27,.36,2.14),"454a48")
					for k in 9:g.box(Vector3(x,3.46,k*.218-.72),Vector3(1.17,.098,.094),"8f9387")
			else:
				for j in 8:
					g.box(Vector3(2.45,3.675+j*.277,-1.42),Vector3(.052,.304,.061),"a65431")
				g.solid(Vector3(2.45,5.73,-1.42),Vector3(1.77,.56,1.77),BONE,.23,Vector3(.6,0,0),12)
				for k in 4:g.box(Vector3(-1.4,3.11,k*.35-.33),Vector3(2.13,.038,.211),"cebc8a",Vector3(0,.52,0))
	g.box(Vector3(0,3.188,2.971),Vector3(4.21,.86,.15),"302d28")
	g.box(Vector3(0,2.77,3.031),Vector3(4.31,.074,.084),"d99438")
	return g

# From layout 6 the side fences stop at the kerb instead of crossing a lane.
static func defenses(arena,shift=0.):
	var g=arena.stock
	for x in [-16.6,16.6]:
		place(g,x,-4.92)
		g.rod(Vector3.ZERO,Vector3(0,4.38,0),.11,IRON)
		g.box(Vector3(0,4.37,0),Vector3(1.47,.62,.53),IRON,Vector3(.42,0,0))
		for k in 4:g.box(Vector3(-.47+.316*k,4.21,.24),Vector3(.271,.353,.083),"ffdf86",Vector3(.42,0,0))
		var beam=SpotLight3D.new()
		arena.add_child(beam)
		beam.position=g.frame*Vector3(0,4.18,.26)
		beam.look_at(Vector3.ZERO)
		beam.spot_range=16.
		beam.spot_angle=23.
		beam.light_energy=3.5
		beam.light_color=Color("fbe7c1")
	for side in [-1,1]:
		for i in 5:
			place(g,side*17.,-11.+i*3.+shift)
			for h in [.25,1.96]:g.box(Vector3(0,h,0),Vector3(.085,.091,3.),IRON)
			g.box(Vector3(0,1.17,-1.49),Vector3(.14,2.34,.14),OLIVE)
			for j in 12:
				g.box(Vector3(0,1.12,j*.247-1.42),Vector3(.045,1.86,.042),IRON)
				g.rod(Vector3(0,2.02,j*.25-1.5),Vector3(.16,2.35,j*.25-1.28),.022,"938671")
		for j in 2:
			place(g,side*15.,-6.24-j*1.2)
			for k in 3:
				g.box(Vector3(0,.48+k*.62,0),Vector3(2.13,.608,.98),OLIVE)
				for x in [-.72,.72]:g.box(Vector3(x,.48+k*.62,0),Vector3(.103,.624,1.),"3a3933")
				g.box(Vector3(0,.50+k*.62,.498),Vector3(.55,.14,.015),BONE)
	place(g,-11.7,12.6)
	for s in [-1,1]:
		for j in [-1,1]:
			g.rod(Vector3(2*s,0,2*j),Vector3(1.53*s,3.94,1.53*j),.16,OLIVE)
			g.rod(Vector3(2*s,.2,2*j),Vector3(-1.56*s,3.74,1.56*j),.082,IRON)
		g.box(Vector3(s*1.91,4.61,0),Vector3(.12,1.28,3.89),OLIVE)
		g.box(Vector3(0,4.61,s*1.91),Vector3(3.89,1.28,.12),OLIVE)
	g.box(Vector3(0,4.,0),Vector3(4.09,.28,4.09),IRON)
	g.box(Vector3(0,5.6,0),Vector3(3.71,.79,3.71),"28383b")
	g.solid(Vector3(0,6.26,0),Vector3(4.73,.54,4.73),"635f41",.52,Vector3.ZERO,4)
	for k in 10:g.box(Vector3(.11,.28+k*.363,1.97),Vector3(.98,.094,.09),"a89068")
	var pos=Vector2(-11.7,12.6).rotated(ROAD.angle())
	arena.walls.append([pos,-ROAD.angle(),Vector2(2.,2.)])
	for s in [-1,1]:
		arena.walls.append([Vector2(s*17.,-5.+shift).rotated(ROAD.angle()),-ROAD.angle(),Vector2(.094,7.5)])
		arena.walls.append([Vector2(s*15.,-6.84).rotated(ROAD.angle()),-ROAD.angle(),Vector2(1.06,1.1)])

static func runway(arena):
	var g=arena.stock
	for s in [-1,1]:
		for k in 17:
			place(g,k*3.-24.,s*4.87)
			g.solid(Vector3(0,.13,0),Vector3(.31,.26,.31),IRON,.7)
			g.solid(Vector3(0,.29,0),Vector3(.21,.14,.21),"f7dd8b")
		place(g,-12.+s*5.68,12.82)
		g.box(Vector3(0,.032,0),Vector3(.105,.034,9.9),"e2b64b")
	place(g,14.,-6.7)
	g.rod(Vector3.ZERO,Vector3(0,4.4,0),.058,IRON)
	for j in 6:g.rod(Vector3(.46*j,4.4-.102*j,0),Vector3(.46*(j+1),4.298-.102*j,0),.365-j*.043,"de5629" if j%2==0 else BONE,.89,12)

static func aircraft(bomber):
	var g=Geo.new()
	var paint="505549" if bomber else "bfbcaa"
	var stripe="c0984a" if bomber else "a23f27"
	# Fuselage, stepped cockpit framing and upswept tail.
	g.rod(Vector3(0,1.53,-2.17),Vector3(0,1.53,2.47),.847,paint,.94,12)
	g.rod(Vector3(0,1.53,2.47),Vector3(0,1.41,3.86),.797,paint,.34,12)
	g.rod(Vector3(0,1.53,-2.17),Vector3(0,1.98,-4.83),.84,paint,.26,12)
	g.solid(Vector3(0,2.081,2.317),Vector3(1.47,.697,1.65),"253d46",.67,Vector3.ZERO,8,Vector3(0,0,-.25))
	g.solid(Vector3(0,2.433,2.077),Vector3(1.082,.095,1.21),paint)
	g.rod(Vector3(0,1.917,3.23),Vector3(0,2.473,2.6),.045,IRON)
	g.solid(Vector3(0,2.671,-4.06),Vector3(.22,2.,1.823),paint,.457,Vector3.ZERO,4,Vector3(0,0,-.71))
	g.box(Vector3(0,3.501,-4.68),Vector3(.192,.27,.941),stripe)
	for j in 11:
		g.box(Vector3(.07,2.37,j*.31-1.76),Vector3(.44,.034,.021),"8b8171")
	for s in [-1,1]:
		g.rod(Vector3(.62*s,1.95,3.077),Vector3(.47*s,2.435,2.56),.043,paint)
		for j in 3:
			g.box(Vector3(.035*s,2.01,-3.24-.19*j),Vector3(1.07,.072,.124),stripe,Vector3(.18,0,0))
		g.solid(Vector3(s*2.89,1.61,-.17),Vector3(2.21,.212,5.02),paint,.93,Vector3(0,s*PI*.5,0),8,Vector3(.26,.13,0))
		g.box(Vector3(s*3.09,1.785,.22),Vector3(4.39,.077,.69),paint,Vector3(0,s*.09,s*.032))
		g.box(Vector3(s*4.69,1.812,-.176),Vector3(.431,.121,1.83),stripe,Vector3(0,0,s*.041))
		g.box(Vector3(s*1.28,2.08,-4.23),Vector3(2.51,.143,1.14),paint,Vector3(0,.206*s,0))
		for j in 5:g.box(Vector3(.802*s,1.72,j*.61-1.67),Vector3(.081,.309,.351),"273338")
		for j in 4:g.box(Vector3(s*(3.+.51*j),1.741,-.904),Vector3(.49,.05,.573),"827f73",Vector3(0,s*.09,0))
		for j in 3:g.box(Vector3(s*3.56,1.83+j*.009,.187),Vector3(.739-.13*j,.019,.077),BONE)
		g.rod(Vector3(1.983*s,1.526,-1.17),Vector3(1.983*s,1.526,1.11),.54,paint,.98,12)
		g.rod(Vector3(1.983*s,1.526,1.11),Vector3(1.983*s,1.526,1.371),.577,IRON,.88,12)
		g.rod(Vector3(1.983*s,1.526,1.37),Vector3(1.983*s,1.526,1.81),.271,stripe,.24,8)
		for j in (0 if bomber else 3):
			var end=Vector3(cos(j*TAU/3)*1.19,sin(j*TAU/3)*1.19,0)
			var hub=Vector3(1.983*s,1.526,1.462)
			g.rod(hub,hub+end,.088,IRON,.64)
			g.rod(hub+end*.91,hub+end,.067,"f8b535")
		if not bomber:
			g.rod(Vector3(s*1.981,.37,-.24),Vector3(s*1.981,1.31,-.51),.084,IRON)
			g.rod(Vector3(s*1.84,.366,-.24),Vector3(s*2.13,.366,-.24),.368,"25262a",1.,12)
			g.rod(Vector3(s*2.13,.366,-.24),Vector3(s*2.14,.366,-.24),.17,"938471")
			for off in [-.44,.44]:g.box(Vector3(s*1.98,.099,-.24+off),Vector3(.47,.196,.19),"e1a844")
	if not bomber:
		g.rod(Vector3(0,1.19,2.851),Vector3(0,.31,2.53),.089,IRON)
		g.rod(Vector3(-.11,.312,2.53),Vector3(.11,.312,2.53),.311,"27262a",1.,12)
	return g

static func propellers(plane):
	for side in [-1,1]:
		var g=Geo.new()
		for i in 3:
			var d=Vector3(cos(i*TAU/3),sin(i*TAU/3),0.)
			g.rod(d*.16,d*1.13,.096,IRON,.62)
			g.rod(d*1.13,d*1.24,.061,"dea939")
		var rotor=g.build(plane)
		rotor.position=Vector3(1.983*side,1.526,1.462)

static func park(arena):
	var p=Vector2(-12.,12.82).rotated(ROAD.angle())
	var yaw=PI-ROAD.angle()
	var model=aircraft(false).build(arena)
	model.position=Vector3(p.x,0,p.y)
	model.rotation.y=yaw
	var first=arena.walls.size()
	for box in [[0,-.48,.85,4.38],[-3.,0.,2.15,1.32],[3.,0.,2.15,1.32],[-1.61,-4.23,.78,.53],[1.61,-4.23,.78,.53]]:
		arena.walls.append([p+Vector2(box[0],box[1]).rotated(-yaw),yaw,Vector2(box[2],box[3])])
	arena.wreckage.register(arena,first,[model],"plane",155,"bfbcaa",p)
