extends RefCounted
# The rail and river transports of the travel scenes. Forward is +Z, the door
# is on the port side (-X). One mesh each, wheels share one draw.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Garage=preload("res://old/garage.gd")
const Rig=preload("res://old/transport_rig.gd")
const Gear=preload("res://old/transport_gear.gd")
const COACH="66705a"
const BRICK="7f463a"
const DARK="33353a"
const SEAM="42473d"
const PALE="cdc3a2"
const RED="a83f2e"
const LAMP="ffe6ac"
const GLASS="22313a"
const RAIL=.42
const FLOOR=1.08
static var made={}

static func part(parent,key,fn,low):
	var id=[key,low]
	if not made.has(id):
		var g=Geo.new()
		fn.call(g,low)
		made[id]=g.mesh(Geo.Paint.VEHICLE)
	var node=MeshInstance3D.new()
	node.mesh=made[id]
	parent.add_child(node)
	return node

# --- rail --------------------------------------------------------------------
static func train(parent,low):
	part(parent,"engine",engine,low)
	part(parent,"coach",coach,low)
	part(parent,"flat",flat,low)
	var spots=[]
	for car in [-1,0,1]:
		for z in [-4.35,-3.05,3.05,4.35]:
			for s in [-1,1]:spots.append(Vector3(s*.86,RAIL+.235,car*11.65+z))
	var set=Gear.wheels(parent,wheel(),null,spots,RAIL)
	set.custom_aabb=AABB(Vector3(-2,-.2,-18),Vector3(4,1.8,36))
	return part(parent,"door",leaf,low)

static func wheel():
	if not made.has("wheel"):
		var g=Geo.new()
		g.rod(Vector3(-.09,0,0),Vector3(.05,0,0),RAIL,"4a4644",1.,16)
		g.rod(Vector3(-.12,0,0),Vector3(-.09,0,0),RAIL+.05,"37332f",1.,16)
		g.rod(Vector3(.05,0,0),Vector3(.07,0,0),RAIL*.78,"7c5a42",.9,12)
		g.rod(Vector3(.05,0,0),Vector3(.13,0,0),.12,"8f8b80",.8,8)
		for i in 5:
			var a=i*TAU/5.
			g.rod(Vector3(.07,.2*sin(a),.2*cos(a)),Vector3(.085,.2*sin(a),.2*cos(a)),.06,"2b2826",1.,6)
		made["wheel"]=g.mesh(Geo.Paint.VEHICLE)
	return made["wheel"]

# Rust that starts at a seam, spreads and runs down the plate.
static func weep(g,p,right,n,span,drop,salt=0.):
	var out=right.cross(Vector3.UP).normalized()
	var yaw=atan2(out.x,out.z)
	for i in n:
		# Runs start together under a bolt or a seam and thin out on the way down.
		var at=p+right*span*(fposmod(i*.618+salt*.37,1.)-.5)+Vector3.UP*.1*sin(i*2.7+salt)
		for j in 2+i%2:
			var h=drop*(.3+.7*absf(cos(i*2.3+j*1.7+salt)))
			var w=.035+.04*absf(sin(i*1.9+j*2.1+salt))
			g.solid(at+right*(j-1)*(.07+.03*sin(i+salt))-Vector3.UP*h*.5,Vector3(w,h,.018),["7d4a2c","5e3522","6e4029"][(i+j)%3],2.2,Vector3(0,yaw,0),4)

# --- freight -----------------------------------------------------------------
# Short four-wheel stock for the Story crossing: shunter, ore hopper, box van.
static func freight(parent,kind,low=false):
	var root=Node3D.new()
	parent.add_child(root)
	var body=part(root,["shunter","hopper","van"][kind],[shunter,hopper,van][kind],low)
	# The caller drives along local X, everything here is drawn along Z.
	body.rotation.y=PI*.5
	var set=Gear.wheels(body,wheel(),null,[Vector3(-.93,.58,-1.75),Vector3(.93,.58,-1.75),Vector3(-.93,.58,1.75),Vector3(.93,.58,1.75)],RAIL)
	set.custom_aabb=AABB(Vector3(-2,-.2,-4),Vector3(4,2,8))
	return root

static func running(g,low):
	g.box(Vector3(0,.98,0),Vector3(2.2,.24,6.1),DARK)
	for s in [-1,1]:
		g.box(Vector3(s*1.12,.99,0),Vector3(.06,.3,6.1),"57564e")
		for z in [-1.75,1.75]:
			g.box(Vector3(s*1.14,.62,z),Vector3(.18,.32,.4),"504c47")
			g.rod(Vector3(s*1.23,.6,z),Vector3(s*1.27,.6,z),.1,"8a877b",.8,8)
			for d in [-1,1]:g.box(Vector3(s*1.14,.72,z+d*.34),Vector3(.09,.3,.07),"4a4644")
			if not low:for j in 4:g.box(Vector3(s*1.13,.83+j*.032,z),Vector3(.1,.028,1.15-.2*j),"6a4a37" if j%2 else "3c3a38")
		for z in [-3.05,3.05]:
			g.rod(Vector3(s*.78,1.,z),Vector3(s*.78,1.,z*1.07),.07,"6d6a64",1.,8)
			g.rod(Vector3(s*.78,1.,z*1.07),Vector3(s*.78,1.,z*1.085),.17,"8a877b",1.,10)
	coupling(g,-3.05,-1)
	coupling(g,3.05,1)

static func shunter(g,low):
	running(g,low)
	g.box(Vector3(0,1.13,0),Vector3(2.44,.06,6.1),"57564e")
	g.solid(Vector3(0,1.86,1.15),Vector3(1.5,1.42,3.5),"b0772c",.96,Vector3.ZERO,4)
	g.box(Vector3(0,2.6,1.15),Vector3(1.3,.09,3.4),"7d5423")
	for s in [-1,1]:
		for i in 6:
			g.box(Vector3(s*.755,1.85,-.35+i*.58),Vector3(.03,1.05,.04),"6d4a22")
			if i in [1,2,4]:for j in 4:g.box(Vector3(s*.765,1.7+j*.13,-.06+i*.58),Vector3(.03,.04,.44),"2a2626")
		weep(g,Vector3(s*.775,2.05,1.2),Vector3(0,0,-s),6,3.2,.5,s*2.)
		for i in 5:g.rod(Vector3(s*1.16,1.16,-.2+i*.78),Vector3(s*1.16,2.,-.2+i*.78),.022,PALE,1.,5)
		g.rod(Vector3(s*1.16,2.,-.2),Vector3(s*1.16,2.,2.95),.022,PALE,1.,5)
		g.box(Vector3(s*1.13,2.3,-1.65),Vector3(.05,.66,.92),GLASS)
		for j in 3:g.box(Vector3(s*1.16,.86-.21*j,-2.75),Vector3(.24,.04,.4),"8a8878")
		g.rod(Vector3(s*.42,2.2,2.9),Vector3(s*.42,2.2,3.),.15,DARK,1.,10)
		g.rod(Vector3(s*.42,2.2,3.),Vector3(s*.42,2.2,3.012),.12,LAMP,1.,10)
	g.solid(Vector3(0,2.02,-1.65),Vector3(2.24,1.74,1.7),"b0772c",.97,Vector3.ZERO,4)
	g.solid(Vector3(0,2.98,-1.65),Vector3(2.42,.16,2.),"5b5247",.9,Vector3.ZERO,4)
	for x in [-.62,.62]:g.box(Vector3(x,2.66,-.795),Vector3(.8,.3,.05),GLASS)
	P.hazard(g,Vector3(0,1.36,3.0),2.1,.3,8,"d0a03c","2a2826")
	for z in [.5,1.9]:
		g.rod(Vector3(0,2.64,z),Vector3(0,2.7,z),.4,"2f3031",1.,12)
		for i in 3:g.box(Vector3(0,2.72,z),Vector3(.7,.025,.05),"6d6a64",Vector3(0,i*PI/3.,0))
	g.rod(Vector3(.3,2.62,1.2),Vector3(.3,3.1,1.2),.1,"2a2828",.9,8)
	g.rod(Vector3(-.5,3.08,-1.4),Vector3(-.5,3.12,-.8),.05,"a49c86",1.8,8)

static func hopper(g,low):
	running(g,low)
	# Tub with leaning ends, posts outside and a heap of ore.
	for s in [-1,1]:
		g.box(Vector3(s*1.04,1.94,0),Vector3(.09,1.5,5.7),"6b4436",Vector3(0,0,-s*.07))
		g.box(Vector3(0,1.92,s*2.72),Vector3(2.06,1.5,.09),"6b4436",Vector3(s*.16,0,0))
		g.box(Vector3(s*1.11,2.68,0),Vector3(.17,.1,5.9),"8a5a44")
		g.box(Vector3(0,2.68,s*2.86),Vector3(2.3,.1,.17),"8a5a44")
		for i in 7:g.solid(Vector3(s*1.12,1.88,-2.6+i*.866),Vector3(.13,1.5,.11),"57372d",.8,Vector3(0,0,-s*.07),4)
		weep(g,Vector3(s*1.12,2.35,0),Vector3(0,0,-s),5 if low else 10,5.2,.8,s*3.)
		if not low:Garage.letters(g,"ORE 41",Vector3(s*1.135,1.72,.9),Vector3(0,0,-s),Vector3.UP,.32,PALE)
		g.box(Vector3(s*.6,.72,0),Vector3(.7,.5,1.3),"4d4a42",Vector3(0,0,s*.4))
	for i in 13:
		var z=-2.35+.39*i
		g.solid(Vector3(.4*sin(i*2.4),2.52+.12*sin(i*1.7),z),Vector3(1.3,.5+.18*absf(sin(i)),.95),["4b403b","5d4c42","3f3835"][i%3],.5,Vector3(.1*sin(i),i*.7,.1*cos(i)),6)

static func van(g,low):
	running(g,low)
	g.box(Vector3(0,2.02,0),Vector3(2.2,1.84,5.9),"4f6468")
	g.solid(Vector3(0,3.02,0),Vector3(2.36,.2,6.06),"66675c",.82,Vector3.ZERO,4)
	for i in 8:g.box(Vector3(0,3.13,-2.7+i*.77),Vector3(1.94,.03,.07),"4a4b43")
	for s in [-1,1]:
		for i in 9:g.box(Vector3(s*1.12,2.02,-2.85+i*.712),Vector3(.05,1.82,.07),"3e5054")
		# Sliding door left a hand open, its rail and the bar across it.
		g.box(Vector3(s*1.125,1.98,-.02),Vector3(.02,1.66,1.5),"15191b")
		g.box(Vector3(s*1.17,1.98,.2),Vector3(.07,1.7,1.45),"7b4a38")
		g.box(Vector3(s*1.19,2.87,.3),Vector3(.08,.08,3.1),"8a8878")
		g.box(Vector3(s*1.22,1.86,.2),Vector3(.05,.09,1.5),"a9a08a")
		for d in [-1,1]:g.box(Vector3(s*1.215,1.98,.2),Vector3(.03,1.75,.06),"5f3a2d",Vector3(d*.7,0,0))
		weep(g,Vector3(s*1.15,2.6,0),Vector3(0,0,-s),5 if low else 11,5.4,.9,s*1.)
		if not low:Garage.letters(g,"NORTH",Vector3(s*1.15,1.62,1.95),Vector3(0,0,-s),Vector3.UP,.3,PALE)
	for z in [-2.97,2.97]:
		P.ladder(g,Vector3(.72,1.15,z*1.012),Vector3(.72,3.05,z*1.012),.36,7,"8a8878")
		if not low:for j in 5:g.box(Vector3(-.3,1.4+.32*j,z),Vector3(1.2,.05,.05),"3e5054")


# Side frames, springs and brake rods over two axles.
static func bogie(g,z,low):
	for s in [-1,1]:
		var x=s*1.06
		g.box(Vector3(x,.74,z),Vector3(.12,.17,2.1),DARK)
		for d in [-.65,.65]:
			g.box(Vector3(x*1.05,.66,z+d),Vector3(.16,.3,.34),"504c47")
			g.rod(Vector3(x*1.13,.66,z+d),Vector3(x*1.18,.66,z+d),.1,"7a776d",.8,8)
		if low:continue
		for d in [-.17,0,.17]:g.rod(Vector3(x*1.05,.58,z+d),Vector3(x*1.05,.93,z+d),.06,"6a4a37",1.,6)
		g.rod(Vector3(x*1.08,.42,z-.9),Vector3(x*1.08,.5,z+.9),.025,"7a776d",1.,4)

static func coupling(g,z,way):
	g.box(Vector3(0,.93,z+.16*way),Vector3(.3,.22,.42),DARK)
	g.solid(Vector3(0,.93,z+.4*way),Vector3(.34,.3,.24),"6a4a37",.8)
	for s in [-1,1]:
		P.tube(g,[Vector3(.3*s,.95,z),Vector3(.34*s,.62,z+.22*way),Vector3(.28*s,.6,z+.44*way)],.035,"25272a",5)

static func engine(g,low):
	var c=11.65
	for z in [-3.7,3.7]:bogie(g,c+z,low)
	# Frame, walkway and the fuel tank slung between the bogies.
	g.box(Vector3(0,1.05,c),Vector3(2.66,.26,11.2),DARK)
	g.box(Vector3(0,1.19,c),Vector3(2.7,.05,11.24),"57564e")
	for s in [-1,1]:g.box(Vector3(s*1.345,1.05,c),Vector3(.03,.1,11.),PALE)
	g.rod(Vector3(0,.66,c-1.55),Vector3(0,.66,c+1.55),.5,"4d4a42",1.,10)
	for z in [-1.1,1.1]:g.box(Vector3(0,.66,c+z),Vector3(1.06,1.02,.09),DARK)
	# Long hood with doors, grilles, fans and stacks.
	var hood=c-1.75
	g.solid(Vector3(0,2.03,hood),Vector3(1.72,1.66,7.5),BRICK,.98,Vector3.ZERO,4)
	g.box(Vector3(0,2.9,hood),Vector3(1.5,.12,7.4),"5f362e")
	for s in [-1,1]:
		var x=s*.872
		for i in 9:
			var z=hood-3.35+i*.84
			g.box(Vector3(x,1.9,z),Vector3(.03,1.18,.04),"4b2b26")
			if i in [1,2,6,7]:
				g.box(Vector3(x,2.32,z+.4),Vector3(.035,.46,.62),"2a2626")
				for j in 4:g.box(Vector3(x*1.03,2.16+j*.11,z+.4),Vector3(.03,.035,.62),"8a5a49")
			elif i<8:g.box(Vector3(x*1.02,1.95,z+.68),Vector3(.03,.16,.04),"b2a88e")
		g.box(Vector3(x*1.012,1.44,hood),Vector3(.02,.13,7.44),PALE)
		if not low:
			Rig.scars(g,Vector3(x*1.01,1.9,hood),Vector3(0,0,-s),Vector3.UP,Vector2(6.6,1.),13,s*1.7)
			Garage.letters(g,"RAIL 7",Vector3(x*1.03,1.76,hood+.4),Vector3(0,0,-s),Vector3.UP,.34,PALE)
	for z in [-2.6,-1.3]:
		g.rod(Vector3(0,2.95,hood+z),Vector3(0,3.03,hood+z),.56,"2f3031",1.,14)
		g.rod(Vector3(0,3.03,hood+z),Vector3(0,3.05,hood+z),.47,"57564e",1.,14)
		for i in 4:g.box(Vector3(0,3.06,hood+z),Vector3(.94,.025,.05),DARK,Vector3(0,i*PI*.25,0))
	for z in [.55,1.25]:
		g.solid(Vector3(0,3.08,hood+z),Vector3(.42,.3,.3),"2a2828",.8)
		g.box(Vector3(0,3.235,hood+z),Vector3(.25,.02,.17),"0d0c0c")
	g.box(Vector3(0,2.98,hood+2.6),Vector3(.9,.1,1.1),"57413a")
	# Cab with slatted armour over the glass, then the low nose.
	var cab=c+3.05
	g.solid(Vector3(0,2.38,cab),Vector3(2.62,2.36,2.1),BRICK,.97,Vector3.ZERO,4)
	g.solid(Vector3(0,3.64,cab),Vector3(2.72,.22,2.36),"5f362e",.86,Vector3.ZERO,4)
	for s in [-1,1]:
		g.box(Vector3(s*1.31,2.86,cab),Vector3(.05,.74,1.36),GLASS)
		g.box(Vector3(s*1.33,3.26,cab),Vector3(.2,.05,1.5),DARK,Vector3(0,0,-s*.35))
		for j in 3:g.box(Vector3(s*1.35,2.62+j*.22,cab),Vector3(.03,.05,1.44),"8a8878")
		g.box(Vector3(s*.62,2.92,cab+1.04),Vector3(.86,.6,.05),GLASS)
		for j in 3:g.box(Vector3(s*.62,2.74+j*.19,cab+1.085),Vector3(.94,.045,.04),"8a8878")
		g.box(Vector3(s*1.325,1.66,cab),Vector3(.02,.13,2.1),PALE)
	g.solid(Vector3(0,1.86,cab+1.75),Vector3(1.74,1.34,1.5),BRICK,.88,Vector3.ZERO,4)
	for s in [-1,1]:
		g.rod(Vector3(s*.4,2.18,cab+2.42),Vector3(s*.4,2.18,cab+2.54),.17,DARK,1.,10)
		g.rod(Vector3(s*.4,2.18,cab+2.54),Vector3(s*.4,2.18,cab+2.555),.13,LAMP,1.,10)
		g.rod(Vector3(s*.95,1.36,cab+2.55),Vector3(s*.95,1.36,cab+2.62),.1,RED,1.,8)
	# Plough with a ram beam, striped so the front reads first.
	g.solid(Vector3(0,.72,cab+2.8),Vector3(2.9,.92,.7),DARK,.62,Vector3.ZERO,4,Vector3(0,0,-.2))
	P.hazard(g,Vector3(0,1.2,cab+2.66),2.62,.3,9,"d0a03c","2a2826")
	for s in [-1,1]:
		g.box(Vector3(s*.7,.6,cab+3.03),Vector3(1.5,.62,.1),"6f6a5c",Vector3(-.28,s*.42,0))
		g.box(Vector3(s*.66,.33,cab+3.16),Vector3(1.5,.1,.08),"a49c86",Vector3(-.28,s*.42,0))
	# Rails along the walkway, horns, bell, antenna, soot over the hood.
	for s in [-1,1]:
		for i in (5 if low else 9):
			var z=hood-3.7+i*(7.2/(4. if low else 8.))
			g.rod(Vector3(s*1.28,1.2,z),Vector3(s*1.28,2.05,z),.024,"b7ad91",1.,5)
		for y in [1.63,2.05]:g.rod(Vector3(s*1.28,y,hood-3.7),Vector3(s*1.28,y,hood+3.5),.022,"b7ad91",1.,5)
		g.rod(Vector3(s*.24,3.86,cab-.2),Vector3(s*.24,3.9,cab+.5),.05,"a49c86",1.7,8)
		for j in 4:g.box(Vector3(s*1.25,.92-j*.2,cab+1.9),Vector3(.26,.04,.44),"8a8878")
	g.rod(Vector3(.9,3.7,cab-.8),Vector3(.96,5.,cab-1.),.017,DARK,.4,4)
	if low:return
	for s in [-1,1]:
		weep(g,Vector3(s*.885,2.66,hood),Vector3(0,0,-s),11,7.,.75,s*4.)
		weep(g,Vector3(s*1.33,2.4,cab),Vector3(0,0,-s),3,1.6,.5,s*7.)
		weep(g,Vector3(s*1.36,1.1,c-.5),Vector3(0,0,-s),9,9.5,.16,s*2.)
	P.flakes(g,Vector3(0,2.965,hood),Vector2(1.4,7.),11,"8a5236",Vector3.ZERO,.24)
	# Sandbags at the cab foot and a jerry can rack: people live on this thing.
	P.sandbags(g,Vector3(-1.05,1.2,cab-1.6),Vector3(-1.05,1.2,cab-3.1),2)
	for i in 3:g.box(Vector3(1.08,1.45,hood+2.9-i*.36),Vector3(.2,.46,.31),["8f4636","5f6646","6b6a4c"][i])
	coupling(g,c-5.62,-1)

static func wall(g,z0,z1,s,low):
	var mid=(z0+z1)*.5
	var span=z1-z0
	var x=s*1.36
	g.box(Vector3(x,1.42,mid),Vector3(.1,.72,span),COACH)
	g.box(Vector3(x,2.88,mid),Vector3(.1,.42,span),COACH)
	g.box(Vector3(x,2.24,mid),Vector3(.05,.92,span),GLASS)
	g.box(Vector3(x*1.035,1.82,mid),Vector3(.045,.12,span),RED)
	g.box(Vector3(x*1.03,1.1,mid),Vector3(.05,.09,span),SEAM)
	var n=maxi(2,roundi(span/.98))
	for i in n+1:
		var z=lerpf(z0,z1,float(i)/n)
		g.box(Vector3(x*1.01,2.24,z),Vector3(.12,.96,.13),COACH)
		g.box(Vector3(x*1.045,1.42,z),Vector3(.03,.66,.05),SEAM)
	for i in n:
		var z=lerpf(z0,z1,(i+.5)/n)
		# Welded plates, bars, one broken pane, one lit compartment.
		match (i*3+int(z0+9.)+int(s))%5:
			0,3:
				g.box(Vector3(x*1.05,2.28,z),Vector3(.05,.78,.76),"7b7a6c",Vector3(0,0,.02*s))
				g.box(Vector3(x*1.075,2.4,z),Vector3(.04,.09,.5),"171a1c")
				if not low:for e in [-.32,.32]:
					for y in [1.97,2.6]:g.rod(Vector3(x*1.07,y,z+e),Vector3(x*1.095,y,z+e),.035,"b2a88e",1.,6)
			1:
				g.box(Vector3(x*1.012,2.24,z),Vector3(.05,.8,.74),"d9a95c")
				for j in 3:g.box(Vector3(x*1.05,2.24,z-.22+j*.22),Vector3(.03,.86,.04),DARK)
			2:for j in 4:g.box(Vector3(x*1.05,1.96+j*.19,z),Vector3(.035,.04,.84),"8a8878")
			_:
				Garage.face(g,[Vector3(x*1.045,1.86,z-.36),Vector3(x*1.045,2.1,z+.05),Vector3(x*1.045,2.62,z-.12),Vector3(x*1.045,2.66,z-.36)],"86a0a2",Vector3(s,0,0))
	if not low:Rig.scars(g,Vector3(x*1.045,1.42,mid),Vector3(0,0,-s),Vector3.UP,Vector2(span*.9,.5),int(span*2.),z0+s)

static func coach(g,low):
	for z in [-3.7,3.7]:bogie(g,z,low)
	g.box(Vector3(0,.94,0),Vector3(2.66,.24,11.2),DARK)
	for z in [-1.3,.5]:
		g.box(Vector3(.62,.62,z),Vector3(.9,.44,1.2),"57564e")
		g.box(Vector3(1.08,.62,z),Vector3(.03,.3,.9),SEAM)
	g.rod(Vector3(-.7,.62,1.),Vector3(-.7,.62,2.1),.2,"8a8878",1.,8)
	wall(g,-5.55,5.55,1,low)
	wall(g,-5.55,-.8,-1,low)
	wall(g,.8,5.55,-1,low)
	g.box(Vector3(-1.36,3.04,0),Vector3(.1,.12,1.6),COACH)
	for z in [-.82,.82]:g.box(Vector3(-1.39,2.05,z),Vector3(.16,2.02,.07),PALE)
	# Rail the door runs on, its motor box, and the lamp above the doorway.
	g.box(Vector3(-1.5,3.05,-.82),Vector3(.07,.09,3.3),"8a8878")
	g.box(Vector3(-1.5,FLOOR-.02,-.82),Vector3(.09,.05,3.3),"8a8878")
	g.box(Vector3(-1.47,3.2,.1),Vector3(.18,.12,.5),LAMP)
	for z in [-5.6,5.6]:
		g.box(Vector3(0,2.08,z),Vector3(2.7,2.06,.1),COACH)
		g.box(Vector3(0,2.,z*1.012),Vector3(.8,1.8,.06),"23262a")
	# Vaulted roof: three courses, ribs, vents, a hatch and a manned gun.
	g.solid(Vector3(0,3.2,0),Vector3(2.86,.2,11.4),"59604f",.93,Vector3.ZERO,4)
	g.solid(Vector3(0,3.38,0),Vector3(2.62,.18,11.36),"626a56",.78,Vector3.ZERO,4)
	for i in (7 if low else 13):
		var z=lerpf(-5.4,5.4,i/(6. if low else 12.))
		g.box(Vector3(0,3.48,z),Vector3(2.1,.03,.06),SEAM)
	for z in [-4.3,-2.,4.4]:
		g.solid(Vector3(0,3.56,z),Vector3(.8,.2,.62),"7b7a6c",.8)
		for j in 3:g.box(Vector3(0,3.6,z-.18+j*.18),Vector3(.84,.03,.05),DARK)
	P.sandbags(g,Vector3(-.95,3.47,1.35),Vector3(.95,3.47,1.35),2)
	P.sandbags(g,Vector3(-1.05,3.47,1.5),Vector3(-1.05,3.47,2.9),1)
	Garage.gun_mount(g,Vector3(0,3.47,2.1))
	g.box(Vector3(.75,3.5,-.4),Vector3(1.,.05,1.),PALE)
	plus(g,Vector3(.75,3.535,-.4),.7)
	Rig.inside(g,-2.1,2.1,FLOOR,1.3,3.06,low)
	for z in [-2.15,2.15]:g.box(Vector3(0,2.06,z),Vector3(2.6,1.96,.06),"57503f")
	# Folding steps under the doorway.
	for j in 3:
		g.box(Vector3(-1.62-.24*j,.86-.25*j,0),Vector3(.32,.05,1.1),"8a8878")
		g.box(Vector3(-1.77-.24*j,.86-.25*j,0),Vector3(.03,.07,1.1),"d0a03c")
	for z in [-.56,.56]:g.rod(Vector3(-1.45,1.05,z),Vector3(-2.2,.3,z),.035,DARK,1.,4)
	for z in [.98,-.98]:g.rod(Vector3(-1.52,1.3,z),Vector3(-1.52,2.3,z),.026,"d0a03c",1.,5)
	if not low:Garage.letters(g,"EVAC",Vector3(-1.425,1.44,3.1),Vector3(0,0,1),Vector3.UP,.34,PALE)
	if not low:
		for s in [-1,1]:
			for z in ([-3.3,3.2] if s<0 else [0.]):weep(g,Vector3(s*1.425,2.98,z),Vector3(0,0,-s),5 if s<0 else 13,4.2 if s<0 else 10.4,.42,z+s)
			for z in ([-3.3,3.2] if s<0 else [0.]):weep(g,Vector3(s*1.43,1.34,z),Vector3(0,0,-s),4 if s<0 else 10,4. if s<0 else 10.,.26,z+s*3.)
		P.flakes(g,Vector3(0,3.475,0),Vector2(2.2,10.6),16,"7d4527",Vector3.ZERO,.3)
	coupling(g,-5.62,-1)
	coupling(g,5.62,1)

static func plus(g,p,size):
	g.box(p,Vector3(size,.02,size*.3),RED)
	g.box(p,Vector3(size*.3,.02,size),RED)

static func leaf(g,_low):
	g.box(Vector3.ZERO,Vector3(.09,1.96,1.56),"8b4034")
	g.box(Vector3(-.055,.42,0),Vector3(.04,.66,1.04),GLASS)
	for j in 3:g.box(Vector3(-.085,.22+j*.2,0),Vector3(.03,.045,1.16),"8a8878")
	for z in [-.72,.72]:g.box(Vector3(-.05,0,z),Vector3(.04,1.92,.07),"5f2d25")
	g.box(Vector3(-.055,-.5,0),Vector3(.03,.3,1.3),"a9503f")
	g.box(Vector3(-.09,-.18,.52),Vector3(.05,.3,.05),"d0a03c")

# Flat wagon at the tail: lashed stores, fuel, and the rear guard's gun.
static func flat(g,low):
	var c=-11.65
	for z in [-3.7,3.7]:bogie(g,c+z,low)
	g.box(Vector3(0,.96,c),Vector3(2.66,.22,11.2),"4d4a42")
	for i in (11 if low else 22):g.box(Vector3(0,1.09,c-5.35+i*(1.02 if low else .51)),Vector3(2.6,.05,.95 if low else .46),["7f6546","6e573d","8c7252"][i%3])
	for s in [-1,1]:
		for i in 7:g.box(Vector3(s*1.33,1.2,c-5.1+i*1.7),Vector3(.07,.44,.1),DARK)
	# A canvas over crates, tied down, one corner loose.
	g.solid(Vector3(0,1.66,c+3.1),Vector3(2.3,1.14,3.4),"6a6847",.84,Vector3(.02,.03,0))
	g.solid(Vector3(.12,2.3,c+3.5),Vector3(1.5,.5,1.7),"747250",.72,Vector3(0,.1,.05))
	for z in [1.9,3.1,4.3]:
		for s in [-1,1]:g.rod(Vector3(s*1.02,2.2,c+z),Vector3(s*1.27,1.12,c+z),.02,"b9a77c",1.,4)
		g.rod(Vector3(-1.02,2.21,c+z),Vector3(1.02,2.21,c+z),.02,"b9a77c",1.,4)
	P.crate(g,Vector3(-.55,1.12,c+.4),Vector3(1.2,.72,.95),"6b6a48",.06)
	P.crate(g,Vector3(-.45,1.84,c+.45),Vector3(.9,.5,.7),"80593a",-.16)
	P.crate(g,Vector3(.72,1.12,c+.5),Vector3(.8,.9,1.),"5c6040",.1)
	for i in 5:
		var p=Vector3(-.8+.62*(i%3),1.12,c-1.1-.62*float(i/3))
		var tint=["8f4636","4f5c60","8a7a4a"][i%3]
		g.rod(p,p+Vector3.UP*.88,.28,tint,1.,10)
		for y in [.28,.58,.86]:g.rod(p+Vector3.UP*y,p+Vector3.UP*(y+.035),.295,DARK,1.,10)
	P.sandbags(g,Vector3(-1.05,1.12,c-5.2),Vector3(1.05,1.12,c-5.2),3)
	for s in [-1,1]:P.sandbags(g,Vector3(s*1.08,1.12,c-5.),Vector3(s*1.08,1.12,c-3.5),2)
	Garage.gun_mount(g,Vector3(0,1.12,c-4.3))
	coupling(g,c+5.62,1)

# --- river -------------------------------------------------------------------
# Half breadth and height of keel, chine and sheer along the hull.
const HULL=[[-4.15,.95,-.34,1.24,.02,1.36,.84],[-1.6,.98,-.38,1.32,.02,1.45,.86],[1.1,.86,-.36,1.24,.08,1.44,.92],[2.6,.5,-.28,.9,.2,1.24,1.02],[3.7,.18,-.08,.44,.42,.8,1.14],[4.5,.02,.32,.05,.72,.16,1.28]]
const DECK=.8

static func boat(parent,low):
	return part(parent,"boat",patrol,low)

static func patrol(g,low):
	for i in HULL.size()-1:
		var a=HULL[i]
		var b=HULL[i+1]
		for s in [-1,1]:
			var lines=[[Vector3(0,a[2]-.05,a[0]),Vector3(0,b[2]-.05,b[0])]]
			for k in 3:lines.append([Vector3(s*a[1+k*2],a[2+k*2],a[0]),Vector3(s*b[1+k*2],b[2+k*2],b[0])])
			for k in 3:
				var out=Vector3(s*(.3+k*.5),-1.+k*.55,.3 if i>2 else 0.)
				Garage.face(g,[lines[k][0],lines[k][1],lines[k+1][1],lines[k+1][0]],["6f3a30","4b5648","5b6753"][k],out)
			# Rub rail, water line and the deck edge.
			var p=lines[3][0]
			var q=lines[3][1]
			g.rod(p,q,.06,"2c2d2e",1.,6)
			g.rod(lines[2][0]+Vector3(s*.02,.03,0),lines[2][1]+Vector3(s*.02,.03,0),.03,PALE,1.,4)
			var lift=Vector3(0,DECK-.02,0)
			if i>=2:Garage.face(g,[Vector3(0,p.y-.05,p.z),p-Vector3(0,.05,0),q-Vector3(0,.05,0),Vector3(0,q.y-.05,q.z)],"757a64",Vector3.UP)
			else:Garage.face(g,[Vector3(0,0,p.z)+lift,Vector3(p.x*.97,0,p.z)+lift,Vector3(q.x*.97,0,q.z)+lift,Vector3(0,0,q.z)+lift],"6d6d58",Vector3.UP)
	g.box(Vector3(0,.35,-4.13),Vector3(2.62,1.05,.1),"5b6753")
	if not low:
		for s in [-1,1]:weep(g,Vector3(s*1.475,.74,-1.),Vector3(0,0,-s),11,5.6,.42,s*3.)
		for i in 9:g.box(Vector3(0,DECK+.0,-3.7+i*.56),Vector3(2.5,.02,.04),"4f5145")
		for s in [-1,1]:Rig.scars(g,Vector3(s*1.46,.52,-.4),Vector3(0,0,-s),Vector3.UP,Vector2(5.,.4),12,s*2.)
	for s in [-1,1]:Garage.letters(g,"P-31",Vector3(s*1.17,.72,2.45),Vector3(.0,0,-s).rotated(Vector3.UP,.32),Vector3.UP,.32,PALE)
	# Armoured bulwark. The gap to port is where people climb in.
	for run in [[1,-3.9,1.5],[-1,-3.9,-.95],[-1,.75,1.5]]:
		var mid=(run[1]+run[2])*.5
		g.box(Vector3(run[0]*1.36,1.06,mid),Vector3(.07,.44,run[2]-run[1]),"626b56")
		g.box(Vector3(run[0]*1.36,1.3,mid),Vector3(.12,.05,run[2]-run[1]),DARK)
		for i in int((run[2]-run[1])/.7):g.box(Vector3(run[0]*1.41,1.05,run[1]+.35+i*.7),Vector3(.04,.42,.06),SEAM)
	for z in [-.95,.75]:g.box(Vector3(-1.37,1.12,z),Vector3(.12,.6,.09),"d0a03c")
	g.box(Vector3(-1.5,DECK,-.1),Vector3(.42,.05,1.4),"8a8878")
	# Wheelhouse: slanted glass behind plates, canvas top on four posts.
	g.solid(Vector3(0,1.32,1.55),Vector3(1.9,.94,.95),"626b56",.9,Vector3.ZERO,4)
	g.box(Vector3(0,1.86,1.72),Vector3(1.66,.5,.06),GLASS,Vector3(-.36,0,0))
	for x in [-.84,0,.84]:g.box(Vector3(x,1.87,1.74),Vector3(.07,.56,.07),"626b56",Vector3(-.36,0,0))
	g.box(Vector3(0,1.62,1.92),Vector3(1.8,.13,.05),"7b7a6c",Vector3(-.36,0,0))
	g.box(Vector3(0,1.62,1.2),Vector3(1.6,.12,.3),"3d3a35",Vector3(.4,0,0))
	for i in 4:g.rod(Vector3(-.5+i*.3,1.68,1.14),Vector3(-.5+i*.3,1.7,1.1),.05,LAMP if i%2 else "7fb0a4",1.,7)
	P.ring(g,Vector3(-.35,1.55,.92),.19,.022,"2a2826",10,Vector3(0,.45,-1.).normalized())
	for s in [-1,1]:
		for z in [.35,1.62]:g.rod(Vector3(s*.96,.85,z),Vector3(s*.92,2.32,z),.032,DARK,1.,5)
	g.solid(Vector3(0,2.38,1.),Vector3(2.1,.12,1.62),"6a6847",.9,Vector3(.03,0,0),4)
	for z in [.5,1.,1.5]:g.box(Vector3(0,2.45,z),Vector3(1.9,.03,.05),"55543a")
	# Mast: radar bar, search light, red lamp, whip aerial, torn pennant.
	g.rod(Vector3(0,2.4,.62),Vector3(0,3.5,.56),.045,DARK,.8,6)
	g.solid(Vector3(0,3.02,.6),Vector3(1.02,.14,.2),PALE,.9,Vector3(0,.35,0))
	g.rod(Vector3(0,3.5,.56),Vector3(0,3.66,.56),.075,RED,.8,8)
	g.rod(Vector3(.62,2.46,1.5),Vector3(.62,2.66,1.5),.04,DARK,1.,5)
	g.rod(Vector3(.62,2.72,1.38),Vector3(.62,2.74,1.66),.14,DARK,1.15,10)
	g.rod(Vector3(.62,2.74,1.66),Vector3(.62,2.74,1.675),.14,LAMP,1.,10)
	g.rod(Vector3(-.85,2.4,.4),Vector3(-1.,4.1,-.1),.016,DARK,.4,4)
	for s in [-1,1]:g.solid(Vector3(0,3.28,.3+.004*s),Vector3(.012,.3,.46),RED,.4,Vector3(PI*.5,0,0),4)
	# Bow gun in an armoured tub, spare boxes behind it.
	g.rod(Vector3(0,.98,2.85),Vector3(0,1.42,2.85),.56,"626b56",.94,12)
	g.rod(Vector3(0,1.42,2.85),Vector3(0,1.44,2.85),.47,"23262a",1.,12)
	Garage.gun_mount(g,Vector3(0,1.1,2.8))
	g.rod(Vector3(0,1.14,4.15),Vector3(0,1.36,4.15),.05,DARK,1.2,6)
	# Engine box, water jets, stern gun shield and rescue gear.
	g.solid(Vector3(0,1.04,-2.65),Vector3(1.5,.46,1.7),"6b6a4c",.92,Vector3.ZERO,4)
	for j in 6:g.box(Vector3(0,1.285,-3.2+j*.2),Vector3(1.1,.03,.07),DARK)
	for s in [-1,1]:
		g.rod(Vector3(s*.6,.1,-4.12),Vector3(s*.6,.06,-4.55),.24,"8a8878",.8,10)
		g.rod(Vector3(s*.6,.06,-4.55),Vector3(s*.6,.06,-4.57),.16,"15181a",1.,10)
		g.rod(Vector3(s*1.02,.95,-3.6),Vector3(s*1.02,1.42,-3.75),.09,"4a4644",1.,8)
	P.crate(g,Vector3(.82,DECK,-1.1),Vector3(.62,.42,.8),"5c6040",.1)
	P.crate(g,Vector3(.85,DECK+.42,-1.05),Vector3(.5,.32,.55),"80593a",-.2)
	for i in 3:g.box(Vector3(1.12,DECK+.24,-.35+i*.24),Vector3(.32,.46,.19),["8f4636","5f6646","6b6a4c"][i])
	P.bag(g,Vector3(.45,DECK,.25),"6b5a3c",.5)
	g.box(Vector3(.35,DECK+.1,-.6),Vector3(.52,.08,1.6),"8f8059")
	for s in [-1,1]:g.rod(Vector3(.35+s*.26,DECK+.12,-1.5),Vector3(.35+s*.26,DECK+.12,.3),.03,"b98f3a",1.,5)
	# Old tyres as fenders and a life ring on the rail.
	for s in [-1,1]:
		for z in ([-3.2,-1.6,1.3] if s<0 else [-3.,-1.2,.7]):
			P.ring(g,Vector3(s*1.53,.42,z),.22,.085,"25262a",10,Vector3(1,0,0),0.,TAU,6)
			g.rod(Vector3(s*1.5,.6,z),Vector3(s*1.44,1.25,z),.018,"b9a77c",1.,4)
	for i in 8:
		var a=i*TAU/8.
		var b=(i+1)*TAU/8.
		g.rod(Vector3(-1.45,1.12+.23*sin(a),-2.6+.23*cos(a)),Vector3(-1.45,1.12+.23*sin(b),-2.6+.23*cos(b)),.055,RED if i%2 else PALE,1.,6)

# Bow waves, churned water astern and the ripples between them, in one sheet.
static func wake(parent):
	var node=MeshInstance3D.new()
	node.mesh=PlaneMesh.new()
	node.mesh.size=Vector2(9.,20.)
	node.mesh.material=ShaderMaterial.new()
	node.mesh.material.shader=preload("res://old/wake.gdshader")
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position.z=-5.
	parent.add_child(node)
	return node
