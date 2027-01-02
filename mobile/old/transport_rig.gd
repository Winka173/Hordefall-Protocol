extends RefCounted
# The evacuation truck and the armoured carrier of the travel scenes. Both have
# a real doorway on the port side with a lit cabin behind it. Forward is +Z.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Garage=preload("res://old/garage.gd")
const Gear=preload("res://old/transport_gear.gd")
const COAT=Garage.COAT
const DEEP=Garage.DEEP
const PALE=Garage.PALE
const TRIM=Garage.TRIM
const DARK=Garage.DARK
const SEAM="2f322c"
const BARE="8e897b"
const STENCIL="d0c6a0"
const LINING="4c4637"
# Middle of the closed door. encounter_props.gd puts the door here too.
const SHUT=Vector3(-1.507,1.416,-.08)
const REAR=-.7
const FRONT=.54
static var meshes={}

static func rivets(g,a,b,n,out,tint=BARE):
	var side=(b-a).normalized()*.017
	var up=out.cross(side).normalized()*.017
	for i in n:
		var p=a.lerp(b,(i+.5)/n)+out*.008
		Garage.face(g,[p-side-up,p+side-up,p+side+up,p-side+up],tint,out)

static func scars(g,p,right,up,span,n,salt=0.):
	var out=right.cross(up)
	for i in n:
		var c=p+right*sin(i*2.4+salt)*span.x*.5+up*cos(i*3.7+salt)*span.y*.5
		var l=.05+.07*absf(sin(i*1.9+salt))
		var h=l*(.25+.4*absf(cos(i*2.3)))
		var ring=[]
		for j in 6:
			var r=.6+.4*sin(j*2.7+i+salt)
			ring.append(c+right*cos(j*TAU/6.)*l*r+up*sin(j*TAU/6.)*h*r)
		Garage.face(g,ring,BARE if i%3 else "5b4030",out)

# ---- truck: the army cab, a steel personnel body and a canvas roof

static func truck(g,low):
	var s=Garage.CARS.army
	Garage.body(g,s,Garage.PARKED,{"rolling":true,"rims":"mud","tyre":.34,"bumper":"4c4f45"})
	Garage.chassis(g,-3.6,1.3,[-1.5,-2.68],.58,Garage.PARKED,1.,true)
	# Cab gear: guard, winch, hooks, horn, roof lamp, stencil.
	for x in [-.62,-.2,.2,.62]:g.box(Vector3(x,1.02,3.66),Vector3(.05,.66,.05),DARK)
	for y in [.74,1.3]:g.box(Vector3(0,y,3.66),Vector3(1.4,.05,.05),DARK)
	g.rod(Vector3(-.3,.62,3.62),Vector3(.3,.62,3.62),.1,BARE,1.,8)
	for side in [-1,1]:
		g.rod(Vector3(side*.72,.58,3.5),Vector3(side*.72,.58,3.74),.055,"8f3f30",1.,6)
		Garage.letters(g,"EVAC 3",Vector3(side*1.16,1.06,1.86),Vector3(0,0,-side),Vector3.UP,.2,STENCIL)
	g.solid(Vector3(-.5,2.6,1.7),Vector3(.2,.2,.24),DARK,.8)
	g.box(Vector3(-.5,2.6,1.83),Vector3(.15,.14,.03),Garage.LAMP)
	g.solid(Vector3(.42,2.58,1.62),Vector3(.22,.18,.22),"f0a030",.7)
	Garage.star(g,Vector3(0,1.54,2.86),.26,STENCIL)
	# Fuel to starboard, tools and air tanks to port, clear of the steps.
	g.rod(Vector3(.95,.72,-.5),Vector3(.95,.72,.72),.27,"6b6a4c",1.,10)
	for z in [-.3,.5]:g.rod(Vector3(.95,.72,z),Vector3(.95,.72,z+.06),.285,DARK,1.,10)
	g.box(Vector3(-.96,.82,.86),Vector3(.4,.36,.46),DEEP)
	g.box(Vector3(-1.17,.84,.86),Vector3(.02,.05,.12),BARE)
	# Deck, walls with the doorway, inner lining and frame.
	g.box(Vector3(0,1.24,-1.3),Vector3(2.52,.12,4.7),DEEP)
	var top=2.42
	for w in [[-3.6,REAR],[FRONT,1.]]:
		g.box(Vector3(-1.24,(1.3+top)*.5,(w[0]+w[1])*.5),Vector3(.07,top-1.3,w[1]-w[0]),COAT)
	g.box(Vector3(1.24,(1.3+top)*.5,-1.3),Vector3(.07,top-1.3,4.6),COAT)
	g.box(Vector3(0,(1.3+top)*.5,.98),Vector3(2.5,top-1.3,.06),COAT)
	g.box(Vector3(0,(1.3+top)*.5,-3.58),Vector3(2.5,top-1.3,.06),COAT)
	for side in [-1,1]:
		var out=Vector3(side,0,0)
		var x=side*1.28
		for z in [-3.55,-2.85,-2.15,-1.45,REAR-.03,FRONT+.03,.97]:g.box(Vector3(x,1.86,z),Vector3(.06,1.16,.07),DEEP)
		for y in [1.34,2.42]:
			if side<0 and y<2.:
				g.box(Vector3(x,y,-2.15),Vector3(.07,.08,2.9),DEEP)
				g.box(Vector3(x,y,.77),Vector3(.07,.08,.46),DEEP)
			else:g.box(Vector3(x,y,-1.3),Vector3(.09,.09,4.62),DEEP)
		# Vision blocks and firing ports along the bays.
		for z in ([-3.2,-2.5,-1.8] if side<0 else [-3.2,-2.5,-1.8,-1.08,-.36,.36]):
			g.box(Vector3(x,2.12,z),Vector3(.03,.2,.44),DARK)
			g.box(Vector3(x+side*.012,2.12,z),Vector3(.025,.13,.36),Garage.GLASS)
			g.box(Vector3(x+side*.02,2.15,z-.08),Vector3(.02,.04,.12),Garage.SHINE)
			g.rod(Vector3(x-side*.02,1.72,z),Vector3(x+side*.02,1.72,z),.08,DARK,1.,8)
		if not low:
			for z in [-3.2,-2.5,-1.8]:
				rivets(g,Vector3(x-side*.004,1.42,z-.28),Vector3(x-side*.004,1.42,z+.28),5,out)
				rivets(g,Vector3(x-side*.004,2.33,z-.28),Vector3(x-side*.004,2.33,z+.28),5,out)
			scars(g,Vector3(x-side*.004,1.66,-2.3),Vector3(0,0,-side),Vector3.UP,Vector2(2.2,.5),12,side)
		if side>0:
			for i in 3:g.box(Vector3(1.37,1.62,-2.5+i*.36),Vector3(.13,.42,.28),["5c6040","6b6a48","77693f"][i])
			g.box(Vector3(1.39,1.52,-2.14),Vector3(.12,.05,1.06),DARK)
			g.rod(Vector3(1.32,2.24,-1.6),Vector3(1.32,2.24,.6),.03,"8d6a46",1.,5)
			g.box(Vector3(1.33,2.24,.6),Vector3(.05,.26,.3),"77736a")
	Garage.letters(g,"EVAC",Vector3(1.282,1.86,-.36),Vector3(0,0,-1),Vector3.UP,.3,STENCIL)
	Garage.letters(g,"EVAC",Vector3(-1.282,1.86,-2.5),Vector3(0,0,1),Vector3.UP,.3,STENCIL)
	# Red cross panel by the door.
	g.box(Vector3(-1.285,1.86,.77),Vector3(.02,.34,.34),"d9cfb4")
	g.box(Vector3(-1.3,1.86,.77),Vector3(.02,.26,.09),"b0402c")
	g.box(Vector3(-1.3,1.86,.77),Vector3(.021,.09,.26),"b0402c")
	# Doorway frame, sliding rails, grab bar, fixed lower step.
	for y in [1.3,2.44]:g.box(Vector3(-1.34,y,-.72),Vector3(.06,.05,2.5),DARK)
	g.rod(Vector3(-1.36,1.42,.64),Vector3(-1.36,2.1,.64),.026,"c9a03c",1.,5)
	g.box(Vector3(-1.2,.62,-.08),Vector3(.4,.06,1.),DARK)
	for z in [-.5,.34]:g.rod(Vector3(-1.08,.64,z),Vector3(-1.,1.2,z),.03,DARK,1.,5)
	if not low:
		for i in 6:g.box(Vector3(-1.2,.655,-.48+i*.16),Vector3(.36,.014,.05),BARE)
	inside(g,-3.5,.9,1.3,1.18,2.4,low)
	# Canvas over hoops with sagging bays, one patched.
	var arc=[[1.24,2.44],[1.16,2.82],[.8,3.08],[0,3.18],[-.8,3.08],[-1.16,2.82],[-1.24,2.44]]
	for i in 7:
		var a=-3.56+i*.755
		for k in 6:
			var u=Vector3(arc[k][0],arc[k][1],a)
			var v=Vector3(arc[k+1][0],arc[k+1][1],a)
			g.rod(u,v,.034,"57524c",1.,4)
			if i==6:continue
			var n=(u+v)*.5-Vector3(0,2.2,a)
			var mu=u*Vector3(.985,1,1)+Vector3(0,-.05,.377)
			var mv=v*Vector3(.985,1,1)+Vector3(0,-.05,.377)
			var tint=Color("77704a").darkened(.05*((i+k)%3))
			var e=Vector3(0,0,.755)
			Garage.face(g,[u,v,mv,mu],tint,n)
			Garage.face(g,[mu,mv,v+e,u+e],tint.darkened(.07),n)
			if k in [1,4]:Garage.face(g,[u,v,v+e,u+e].map(func(p):return p-n.normalized()*.07),"3b3628",-n)
	for end in [[-3.575,-1.],[.985,1.]]:
		var fan=[]
		for v in arc:fan.append(Vector3(v[0],v[1],end[0]))
		Garage.face(g,fan,Color("77704a").darkened(.15),Vector3(0,0,end[1]))
	if not low:
		for side in [-1,1]:
			for i in 13:g.rod(Vector3(side*1.26,2.5,-3.45+i*.36),Vector3(side*1.31,2.36,-3.4+i*.36),.012,"b9a77c",1.,3)
		Garage.face(g,[Vector3(.2,3.16,-2.3),Vector3(.72,3.1,-2.36),Vector3(.7,3.08,-1.9),Vector3(.24,3.15,-1.86)].map(func(p):return p+Vector3(0,.03,0)),"8f8458",Vector3.UP)
	# Load on the roof: rolled tarpaulin, crate, spare wheel, aerial.
	g.rod(Vector3(-.7,3.2,.3),Vector3(.7,3.2,.24),.13,"5c6040",1.,8)
	for x in [-.4,.4]:g.rod(Vector3(x,3.2,.27),Vector3(x+.05,3.2,.27),.142,"b9a77c",1.,8)
	P.sandbags(g,Vector3(-.66,3.06,-3.3),Vector3(.5,3.06,-3.3),1,"8f8059")
	g.rod(Vector3(1.14,2.4,.9),Vector3(1.2,4.1,.74),.016,Garage.BLACK,1.,4)
	# Rear doors with hinges, lamps, ladder.
	for side in [-1,1]:
		g.box(Vector3(side*.56,1.84,-3.63),Vector3(1.06,.98,.05),COAT)
		g.box(Vector3(side*.56,2.12,-3.665),Vector3(.4,.18,.03),Garage.GLASS)
		g.box(Vector3(side*.1,1.76,-3.68),Vector3(.04,.34,.05),DARK)
		for y in [1.5,2.2]:g.box(Vector3(side*1.08,y,-3.67),Vector3(.12,.09,.05),DARK)
		Garage.lamps(g,Vector3(side*1.08,1.1,-3.62),Vector3(.2,.16,.08),Garage.TAIL)
		g.box(Vector3(side*.9,.62,-3.6),Vector3(.44,.5,.03),"25262a")

# Lining, benches along the far wall, kit and a lamp.
static func inside(g,from,to,floor_y,half,roof,low):
	var z=(from+to)*.5
	var length=to-from
	g.box(Vector3(0,floor_y+.012,z),Vector3(half*2.,.03,length),"6e6650")
	g.box(Vector3(half,(floor_y+roof)*.5,z),Vector3(.04,roof-floor_y,length),LINING)
	g.box(Vector3(half*.72,floor_y+.4,z),Vector3(.44,.07,length-.3),"8d6a46")
	g.box(Vector3(half*.93,floor_y+.72,z),Vector3(.06,.3,length-.3),"6d6048")
	for i in 4:g.rod(Vector3(half*.55,floor_y,from+.4+i*(length-.8)/3.),Vector3(half*.55,floor_y+.38,from+.4+i*(length-.8)/3.),.025,DARK,1.,4)
	g.box(Vector3(half*.9,roof-.18,-.08),Vector3(.1,.07,.5),"ffdf9a")
	g.solid(Vector3(half*.7,floor_y+.55,.2),Vector3(.34,.24,.4),"d9cfb4",.9)
	g.box(Vector3(half*.7-.18,floor_y+.56,.2),Vector3(.02,.16,.05),"b0402c")
	g.box(Vector3(half*.7-.18,floor_y+.56,.2),Vector3(.021,.05,.16),"b0402c")
	if low:return
	for i in 5:g.box(Vector3(-half*.35,floor_y+.034,-.56+i*.24),Vector3(half*1.2,.012,.05),"2f302c")
	for i in 6:
		# Harness hanging over the bench.
		var q=from+.5+i*(length-1.)/5.
		for e in [-.12,.12]:g.box(Vector3(half*.88,floor_y+.72,q+e),Vector3(.02,.5,.04),"b9a77c",Vector3(e*1.2,0,0))
	P.bag(g,Vector3(half*.4,floor_y+.02,-.5),"6b5a3c",.4)

# ---- carrier: eight wheels, sloped plates, two-part side door

const LO=[[-3.25,.64,.95],[2.45,.62,.95],[3.3,1.02,.82]]
const WIDE=[[-3.34,1.24,1.36],[2.3,1.22,1.36],[3.36,1.16,1.06]]
const TOP=[[-3.12,2.18,1.02],[1.3,2.18,1.04],[2.42,1.68,.98]]

# v runs from the belly edge (0) over the widest line (1) to the roof edge (2).
static func plate(z,v,side):
	var ends=[LO,WIDE,TOP]
	var a=int(minf(v,1.))
	var at=func(t):
		var i=0 if z<t[1][0] else 1
		var u=clampf((z-t[i][0])/(t[i+1][0]-t[i][0]),0.,1.)
		return Vector3(side*lerpf(t[i][2],t[i+1][2],u),lerpf(t[i][1],t[i+1][1],u),z)
	return at.call(ends[a]).lerp(at.call(ends[a+1]),v-a)

static func slab(g,z0,z1,v0,v1,side,tint,off=0.):
	var out=Vector3(side,-.6 if v1<=1. else .4,0).normalized()
	Garage.face(g,[plate(z0,v0,side)+out*off,plate(z1,v0,side)+out*off,plate(z1,v1,side)+out*off,plate(z0,v1,side)+out*off],tint,out)
	return out

static func carrier(g,low):
	for side in [-1,1]:
		for v in 2:
			for span in [[-3.12,REAR],[REAR,FRONT],[FRONT,1.3],[1.3,2.3]]:
				if span[0]==REAR and side<0:
					# Doorway: only sill and header stay.
					if v==0:slab(g,REAR,FRONT,0.,.12,side,DEEP)
					else:slab(g,REAR,FRONT,1.88,2.,side,COAT)
					continue
				slab(g,span[0],span[1],v,v+1,side,COAT if v else DEEP)
		# Wedge at the nose and the tail corner.
		for v in 2:
			var a=[LO,WIDE,TOP][v]
			var b=[LO,WIDE,TOP][v+1]
			var tint=COAT if v else DEEP
			Garage.face(g,[Vector3(side*a[2][2],a[2][1],a[2][0]),Vector3(side*b[2][2],b[2][1],b[2][0]),plate(2.3,v+1,side),plate(2.3,v,side)],tint,Vector3(side,-.5+v,0))
			Garage.face(g,[Vector3(side*a[0][2],a[0][1],a[0][0]),Vector3(side*b[0][2],b[0][1],b[0][0]),plate(-3.12,v+1,side),plate(-3.12,v,side)],tint,Vector3(side,-.5+v,0))
	var row=func(t,i,side):return Vector3(side*t[i][2],t[i][1],t[i][0])
	for i in 2:Garage.face(g,[row.call(TOP,i,-1),row.call(TOP,i,1),row.call(TOP,i+1,1),row.call(TOP,i+1,-1)],PALE,Vector3.UP)
	for f in [[TOP,WIDE,2,COAT,Vector3(0,1,.6)],[WIDE,LO,2,DEEP,Vector3(0,-.4,1)],[WIDE,TOP,0,COAT,Vector3(0,0,-1)],[WIDE,LO,0,DEEP,Vector3(0,-.4,-1)]]:
		Garage.face(g,[row.call(f[0],f[2],-1),row.call(f[0],f[2],1),row.call(f[1],f[2],1),row.call(f[1],f[2],-1)],f[3],f[4])
	Garage.face(g,[row.call(LO,1,-1),row.call(LO,1,1),row.call(LO,2,1),row.call(LO,2,-1)],DEEP,Vector3(0,-1,.6))
	Garage.face(g,[row.call(LO,0,-1),row.call(LO,0,1),row.call(LO,1,1),row.call(LO,1,-1)],"232225",Vector3.DOWN)
	# Glacis: trim vane, tow gear, lamps in cages, driver's blocks.
	var tilt=atan2(TOP[2][1]-WIDE[2][1],WIDE[2][0]-TOP[2][0])
	g.box(Vector3(0,1.45,2.95),Vector3(1.6,.05,.62),DEEP,Vector3(tilt,0,0))
	for x in [-.6,0.,.6]:g.box(Vector3(x,1.49,2.95),Vector3(.05,.04,.56),SEAM,Vector3(tilt,0,0))
	for side in [-1,1]:
		var lamp=Vector3(side*.86,1.44,3.06)
		Garage.lamps(g,lamp,Vector3(.24,.19,.12),Garage.LAMP)
		for y in [-.06,.05]:g.box(lamp+Vector3(0,y,.1),Vector3(.32,.02,.02),DARK)
		for x in [-.1,.1]:g.box(lamp+Vector3(x,0,.1),Vector3(.02,.26,.02),DARK)
		g.rod(Vector3(side*.55,.94,3.16),Vector3(side*.55,.94,3.44),.06,"8f3f30",1.,6)
		g.box(Vector3(side*.45,1.86,2.08),Vector3(.5,.14,.05),DARK,Vector3(-1.,0,0))
		g.box(Vector3(side*.45,1.88,2.1),Vector3(.42,.1,.04),Garage.GLASS,Vector3(-1.,0,0))
	P.tube(g,[Vector3(-.55,1.,3.42),Vector3(-.2,.86,3.46),Vector3(.2,.86,3.46),Vector3(.55,1.,3.42)],.035,"6d6a64",5)
	for side in [-1,1]:
		var out=Vector3(side*.84,.54,0).normalized()
		var up=(plate(0,2,side)-plate(0,1,side)).normalized()
		# Fender line, vision blocks, firing ports, seams.
		for span in ([[-3.2,REAR-.02],[FRONT+.02,2.5]] if side<0 else [[-3.2,2.5]]):
			g.box(Vector3(side*1.37,1.2,(span[0]+span[1])*.5),Vector3(.2,.05,span[1]-span[0]),DEEP)
		for z in ([-2.7,-1.95,-1.2,1.] if side<0 else [-2.7,-1.95,-1.2,-.3,.5,1.2]):
			var p=plate(z,1.66,side)
			g.box(p,Vector3(.07,.2,.36),DARK,Vector3(0,0,side*.38))
			g.box(p+out*.03,Vector3(.04,.12,.28),Garage.GLASS,Vector3(0,0,side*.38))
			var q=plate(z,1.32,side)
			g.rod(q,q+out*.04,.075,DARK,1.,8)
		for z in [-3.05,-2.32,-1.57,REAR-.1,FRONT+.08,1.3]:
			var a=plate(z,1.03,side)+out*.006
			var b=plate(z,1.97,side)+out*.006
			var w=Vector3(0,0,.014)
			Garage.face(g,[a-w,a+w,b+w,b-w],SEAM,out)
			if not low:rivets(g,plate(z+.05,1.06,side),plate(z+.05,1.94,side),7,out)
		if not low:
			rivets(g,plate(-3.05,1.94,side),plate(REAR-.12,1.94,side),14,out)
			scars(g,plate(-1.9,1.45,side)+out*.008,Vector3(0,0,-side),up,Vector2(2.2,.8),14,side)
			scars(g,plate(1.5,1.4,side)+out*.008,Vector3(0,0,-side),up,Vector2(1.2,.6),7,side+2.)
		Garage.letters(g,"EVAC",plate(-2.3,1.3,side)+out*.012,Vector3(0,0,-side),up,.24,STENCIL)
		# Stowage, tow cable, exhaust, dampers and guards between the wheels.
		if side>0:
			for i in 3:g.solid(plate(-.9+i*.56,1.24,side)+out*.14,Vector3(.24,.34,.48),["5c6040","77693f","6b6a48"][i],.9)
			g.rod(plate(-.9,1.3,1)+out*.22,plate(.4,1.3,1)+out*.22,.02,"b9a77c",1.,4)
		else:
			P.tube(g,[plate(-3.,1.1,-1)+out*.05,plate(-2.2,1.02,-1)+out*.07,plate(-1.4,1.1,-1)+out*.05,plate(REAR-.15,1.06,-1)+out*.05],.024,"6d6a64",5)
			g.rod(plate(-2.9,1.8,-1)+out*.12,plate(-1.9,1.8,-1)+out*.12,.11,"5b4a3e",1.,9)
			g.rod(plate(-2.9,1.8,-1)+out*.12,plate(-3.2,1.8,-1)+out*.14,.08,"3a302b",1.,8)
		for z in [2.3,1.12,-1.28,-2.46]:
			g.solid(Vector3(side*1.22,1.13,z),Vector3(.46,.1,1.14),DEEP,.9)
			g.rod(Vector3(side*.8,.54,z),Vector3(side*1.05,.54,z),.1,"4c443d",1.,7)
			g.rod(Vector3(side*.94,.6,z+.2),Vector3(side*.96,1.06,z+.12),.05,"8f3f30",1.,6)
		g.box(Vector3(side*1.2,.72,-3.36),Vector3(.32,.5,.03),"25262a")
		Garage.lamps(g,Vector3(side*1.1,1.36,-3.36),Vector3(.2,.12,.07),Garage.TAIL)
		g.box(Vector3(side*.46,1.6,-3.28),Vector3(.8,.82,.06),DEEP,Vector3(-.23,0,0))
		g.box(Vector3(side*.1,1.6,-3.33),Vector3(.05,.3,.05),DARK,Vector3(-.23,0,0))
	# Doorway surround, running board and grab bar.
	for z in [REAR-.03,FRONT+.03]:
		g.rod(plate(z,.1,-1),plate(z,1.,-1),.035,DARK,1.,5)
		g.rod(plate(z,1.,-1),plate(z,1.92,-1),.035,DARK,1.,5)
	var bar=Vector3(-.09,.05,0)
	g.rod(plate(FRONT+.16,1.25,-1)+bar,plate(FRONT+.16,1.75,-1)+bar,.024,"c9a03c",1.,5)
	# Roof: hatches, sandbags, rolled tarpaulin, spare wheel, aerials, lamp.
	for v in [[-.5,1.0],[.5,1.0],[-.5,-2.55],[.5,-2.55],[.5,-1.75]]:
		g.solid(Vector3(v[0],2.22,v[1]),Vector3(.6,.09,.6),DEEP,.92,Vector3.ZERO,10)
		g.box(Vector3(v[0],2.28,v[1]),Vector3(.22,.05,.06),DARK)
		if not low:
			for j in 3:g.box(Vector3(v[0]+.32*cos(j*2.1),2.25,v[1]+.32*sin(j*2.1)),Vector3(.08,.08,.08),DARK)
	for i in 6:g.box(Vector3(-.5,2.2,-2.02+i*.13),Vector3(.62,.03,.05),"222325")
	P.sandbags(g,Vector3(.92,2.18,-1.5),Vector3(.92,2.18,-.1),1,"8f8059")
	g.rod(Vector3(-.8,2.31,-3.),Vector3(.8,2.31,-3.),.13,"6b6a48",1.,8)
	for x in [-.5,.45]:g.rod(Vector3(x,2.31,-3.),Vector3(x+.05,2.31,-3.),.142,"b9a77c",1.,8)
	g.rod(Vector3(.9,2.16,-2.8),Vector3(.96,4.,-3.),.017,Garage.BLACK,1.,4)
	g.rod(Vector3(-.9,2.16,1.1),Vector3(-.9,3.2,1.02),.014,Garage.BLACK,1.,4)
	g.solid(Vector3(-.86,2.28,.72),Vector3(.18,.18,.18),"f0a030",.7)
	Garage.star(g,Vector3(-.5,2.195,.36),.22,STENCIL)
	Garage.apc_turret(g,Vector3(.08,2.18,-.55),.0)
	inside(g,-1.7,1.2,.74,.86,2.1,low)
	for z in [-1.7,1.2]:g.box(Vector3(0,1.4,z),Vector3(1.9,1.4,.05),"3f3f38")

# ---- doors, drawn around SHUT

static func truck_door(g,low):
	var o=Vector3(-1.36,1.87,-.08)-SHUT
	g.box(o,Vector3(.06,1.12,1.26),COAT)
	g.box(o+Vector3(-.036,.25,0),Vector3(.02,.34,.6),DARK)
	Garage.pane(g,[o+Vector3(-.05,.12,-.25),o+Vector3(-.05,.12,.25),o+Vector3(-.05,.38,.25),o+Vector3(-.05,.38,-.25)],Vector3.LEFT,0,1.)
	for y in [-.5,.02,.5]:g.box(o+Vector3(-.036,y,0),Vector3(.02,.05,1.2),DEEP)
	for z in [-.58,.58]:g.box(o+Vector3(-.036,0,z),Vector3(.02,1.06,.05),DEEP)
	g.box(o+Vector3(-.07,-.1,.44),Vector3(.06,.06,.22),DARK)
	for y in [-.57,.57]:
		for z in [-.44,.44]:g.box(o+Vector3(-.01,y,z),Vector3(.08,.09,.12),DARK)
	g.box(o+Vector3(-.038,-.24,-.1),Vector3(.015,.07,.7),TRIM)
	if low:return
	rivets(g,o+Vector3(-.032,.44,-.54),o+Vector3(-.032,.44,.54),9,Vector3.LEFT)
	rivets(g,o+Vector3(-.032,-.44,-.54),o+Vector3(-.032,-.44,.54),9,Vector3.LEFT)
	scars(g,o+Vector3(-.034,-.24,0),Vector3.BACK,Vector3.UP,Vector2(1.,.36),7,1.)

static func truck_step(g,low):
	# Hinged at the deck edge, folded up when shut.
	g.box(Vector3(0,.18,0),Vector3(.05,.36,.98),"4b4c45")
	for z in [-.5,.5]:g.box(Vector3(0,.18,z),Vector3(.09,.38,.04),"c9a03c")
	if low:return
	for i in 3:g.box(Vector3(.035,.08+i*.1,0),Vector3(.012,.03,.86),BARE)

# Upper leaf hinged on its front edge, lower leaf on the sill.
static func leaf(g,upper,low):
	var v0=1. if upper else .12
	var v1=1.88 if upper else 1.
	var origin=plate(FRONT,v0,-1) if upper else plate(-.08,.12,-1)
	var out=Vector3(-1,.4 if upper else -.6,0).normalized()
	var q=[plate(REAR+.02,v0,-1),plate(FRONT-.02,v0,-1),plate(FRONT-.02,v1,-1),plate(REAR+.02,v1,-1)].map(func(p):return p-origin)
	Garage.face(g,q.map(func(p):return p+out*.02),COAT if upper else DEEP,out)
	Garage.face(g,q.map(func(p):return p-out*.05),"4a4639",-out)
	for i in 4:g.rod(q[i]-out*.015,q[(i+1)%4]-out*.015,.036,DEEP,1.,4)
	var mid=(q[0]+q[1]+q[2]+q[3])*.25
	var up=(q[3]-q[0]).normalized()
	if upper:
		var w=[mid-up*.02+Vector3(0,0,-.22),mid-up*.02+Vector3(0,0,.22),mid+up*.2+Vector3(0,0,.22),mid+up*.2+Vector3(0,0,-.22)].map(func(p):return p+out*.03)
		Garage.pane(g,w,out,0,2.)
		for i in 4:g.rod(w[i],w[(i+1)%4],.022,DARK,1.,4)
		g.box(mid-up*.24+Vector3(0,0,-.4)+out*.06,Vector3(.06,.06,.2),DARK)
		g.box(mid-up*.2-out*.07,Vector3(.05,.05,.5),"c9a03c")
	else:
		for i in 3:g.box(mid+up*(i-1)*.2-out*.065,Vector3(.03,.03,.96),BARE,Vector3(0,0,-.58))
		g.box(mid+out*.03,Vector3(.02,.07,.8),TRIM,Vector3(0,0,.58))
	if low:return
	rivets(g,q[0]+up*.07+out*.022+Vector3(0,0,.05),q[1]+up*.07+out*.022-Vector3(0,0,.05),9,out)
	rivets(g,q[3]-up*.07+out*.022+Vector3(0,0,.05),q[2]-up*.07+out*.022-Vector3(0,0,.05),9,out)
	scars(g,mid+out*.024,Vector3.BACK,up,Vector2(1.,.5),6,3.)

static func mesh(part,low):
	var key=[part,low]
	if not meshes.has(key):
		var g=Geo.new()
		match part:
			"truck":truck(g,low)
			"carrier":carrier(g,low)
			"truck_door":truck_door(g,low)
			"truck_step":truck_step(g,low)
			"upper":leaf(g,true,low)
			"lower":leaf(g,false,low)
		meshes[key]=g.mesh(Geo.Paint.VEHICLE)
	return meshes[key]

static var paints={}
static func place(parent,part,armor,low):
	if not paints.has(armor):paints[armor]=Garage.material([Garage.colour("6b6a4c" if armor else "5f6646"),Garage.colour("b98f3a"),Vector4(.26,.22,.4,0),11. if armor else 5.])
	var node=MeshInstance3D.new()
	node.mesh=mesh(part,low)
	node.material_override=paints[armor]
	parent.add_child(node)
	return node

# Returns the parts that move: holder of the door, leaves and wheels.
static func build(root,armor,low=false):
	var body=place(root,"carrier" if armor else "truck",armor,low)
	var spots=[]
	for side in [-1,1]:
		for v in ([[1.17,2.3],[1.17,1.12],[1.17,-1.28],[1.17,-2.46]] if armor else [[1.01,2.72],[1.02,-1.5],[1.02,-2.68],[.7,-1.5],[.7,-2.68]]):
			spots.append(Vector3(side*v[0],.53 if armor else .58,v[1]))
	var r=.53 if armor else .58
	var parts={"body":body,"armor":armor,"door":Node3D.new(),"gear":Gear.wheels(body,Garage.wheel_mesh(r,.36 if armor else .32,"mud"),body.material_override,spots,r)}
	root.add_child(parts.door)
	parts.door.position=SHUT
	if armor:
		parts.upper=place(parts.door,"upper",armor,low)
		parts.upper.position=plate(FRONT,1.,-1)-SHUT
		parts.lower=place(parts.door,"lower",armor,low)
		parts.lower.position=plate(-.08,.12,-1)-SHUT
	else:
		place(parts.door,"truck_door",armor,low)
		parts.lower=place(root,"truck_step",armor,low)
		parts.lower.position=Vector3(-1.3,1.2,-.08)
	swing(parts,0.)
	return parts

# 0 shut, 1 open.
static func swing(parts,open):
	if parts.armor:
		var axis=(plate(FRONT,1.88,-1)-plate(FRONT,1.,-1)).normalized()
		parts.upper.basis=Basis(axis,2.15*smoothstep(.1,1.,open))
		parts.lower.basis=Basis(Vector3.BACK,1.16*smoothstep(0.,.8,open))
	else:
		# The plug door pops out, then slides back along the rails.
		parts.door.position=SHUT+Vector3(-.07*smoothstep(0.,.15,open),0,-1.3*smoothstep(.1,1.,open))
		parts.lower.basis=Basis(Vector3.BACK,1.62*smoothstep(0.,.7,open))
