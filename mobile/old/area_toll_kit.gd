extends "res://old/area_campus_kit.gd"
# Vehicles and road furniture of the Tollway, each drawn once and copied. Cars
# and lorries lie along x with their nose to the right.
const COATS=["8b5344","6b7a80","8d8a7c","5d6b56","a19a88","46566a","7a4a3a","9aa0a0"]
const ORANGE="b8692c"

static func wheels(g,xs,z,r,bare=false):
	for x in xs:
		for s in [-1,1]:
			g.rod(Vector3(x,r,s*(z-.12)),Vector3(x,r,s*(z+.1)),r,"3a332f" if bare else "26232a",1.,10)
			g.rod(Vector3(x,r,s*(z+.1)),Vector3(x,r,s*(z+.13)),r*.55,"7b4a30" if bare else "8a8d86",1.,8)

# A car left in the queue. n picks what stands open and what was forgotten.
static func sedan(g,tint,n):
	var c=Color(tint)
	var glass=["31464d","3b535a","2a3b42"][n%3]
	g.box(Vector3(0,.36,0),Vector3(4.2,.26,1.74),"2f3130")
	g.solid(Vector3(0,.66,0),Vector3(4.3,.46,1.8),c,.95,Vector3.ZERO,4,Vector3.ZERO)
	g.box(Vector3(0,.64,0),Vector3(4.24,.4,1.76),c)
	g.box(Vector3(1.45,.88,0),Vector3(1.3,.08,1.62),c.lightened(.05),Vector3(0,0,-.05))
	g.box(Vector3(-1.72,.88,0),Vector3(.8,.1,1.62),c.lightened(.05))
	g.box(Vector3(-.3,1.16,0),Vector3(1.9,.52,1.5),glass)
	g.box(Vector3(-.36,1.45,0),Vector3(1.6,.07,1.46),c.lightened(.08))
	for s in [-1,1]:
		g.box(Vector3(.78,1.13,s*.73),Vector3(.7,.07,.07),c,Vector3(0,0,-.9))
		g.box(Vector3(-1.32,1.13,s*.73),Vector3(.62,.07,.07),c,Vector3(0,0,1.))
		g.box(Vector3(-.3,1.17,s*.76),Vector3(.08,.54,.05),c)
		g.box(Vector3(2.13,.7,s*.6),Vector3(.06,.16,.34),"d8d2bd")
		g.box(Vector3(-2.13,.72,s*.62),Vector3(.06,.16,.34),"8a2f26")
	g.box(Vector3(2.15,.44,0),Vector3(.12,.16,1.72),"4b4e4f")
	g.box(Vector3(-2.15,.44,0),Vector3(.12,.16,1.72),"4b4e4f")
	wheels(g,[-1.32,1.32],.78,.33)
	for v in [[1,n%2==0],[-1,n%3==0]]:
		# Doors nobody shut again.
		if not v[1]:continue
		var old=P.turn(g,Vector3(.62,.78,v[0]*.88),Vector3(0,v[0]*-1.05,0))
		g.box(Vector3(-.5,-.02,0),Vector3(1.,.56,.07),c.darkened(.08))
		g.box(Vector3(-.5,.42,0),Vector3(.9,.36,.03),glass)
		g.frame=old
	if n%4==1:
		var old=P.turn(g,Vector3(-1.35,.94,0),Vector3(0,0,-1.1))
		g.box(Vector3(-.4,0,0),Vector3(.84,.06,1.5),c)
		g.frame=old
		P.suitcase(g,Vector3(-2.7,.0,.3),"7a4a3a",Vector3(0,.4,0))
	if n%4==2:
		# Everything on the roof.
		g.box(Vector3(-.4,1.62,.2),Vector3(1.1,.28,.8),"6a5a48",Vector3(0,.1,0))
		g.box(Vector3(-.2,1.84,.1),Vector3(.8,.2,.6),"46606a",Vector3(0,-.2,0))
		for x in [-.7,.1]:g.box(Vector3(x,1.7,0),Vector3(.04,.5,1.5),"c4b088")
	if n%4==3:P.flakes(g,Vector3(1.4,.93,0),Vector2(1.1,1.3),6)

static func wreck(g,n):
	# Burnt to the frame.
	var c=Color(["3a302c","4a3229","2e2a29"][n%3])
	g.box(Vector3(0,.34,0),Vector3(4.1,.24,1.7),"231f1e")
	g.solid(Vector3(.1*n,.6,0),Vector3(4.2,.5,1.78),c,.9,Vector3(0,0,.03*(n-1)),4)
	g.box(Vector3(0,.58,0),Vector3(4.1,.36,1.7),c)
	g.box(Vector3(1.4,.86,.1),Vector3(1.2,.07,1.5),"7b4a30",Vector3(.06,.1,.2))
	for s in [-1,1]:
		g.rod(Vector3(1.1,.84,s*.72),Vector3(.45,1.34,s*.66),.05,c,1.,4)
		g.rod(Vector3(-1.6,.84,s*.72),Vector3(-1.1,1.34,s*.66),.05,c,1.,4)
		g.rod(Vector3(-.3,.84,s*.75),Vector3(-.3,1.36,s*.66),.05,c,1.,4)
		g.rod(Vector3(-1.1,1.36,s*.66),Vector3(.45,1.36,s*.66),.05,c,1.,4)
	if n!=1:g.box(Vector3(-.35,1.4,0),Vector3(1.5,.05,1.34),"5a3a2c",Vector3(.05,0,.06))
	for x in [-.7,.35]:g.box(Vector3(x,.95,.0),Vector3(.12,.6,1.1),"1f1b1a",Vector3(0,0,.2))
	wheels(g,[-1.3,1.3],.76,.25,true)
	P.flakes(g,Vector3(0,.84,0),Vector2(3.4,1.4),10)

static func trailer(g,tint,n,length=8.4):
	var c=Color(tint)
	g.box(Vector3(0,.95,0),Vector3(length,.22,2.2),"33342f")
	g.box(Vector3(0,2.25,0),Vector3(length,2.4,2.4),c)
	g.box(Vector3(0,3.48,0),Vector3(length+.06,.1,2.46),c.lightened(.12))
	for i in int(length/.7):
		for s in [-1,1]:g.box(Vector3((i+.5)*.7-length*.5,2.25,s*1.22),Vector3(.07,2.2,.05),c.darkened(.12))
	for s in [-1,1]:
		g.box(Vector3(0,1.12,s*1.23),Vector3(length,.1,.05),"c9c4b2")
		g.box(Vector3(length*.5-1.4,.45,s*.9),Vector3(.14,.9,.14),"6c7274")
		g.box(Vector3(-length*.5-.03,2.25,s*.58),Vector3(.06,2.2,1.1),c.darkened(.08))
	wheels(g,[-length*.5+1.1,-length*.5+2.3],1.02,.48)
	g.box(Vector3(.6,2.4,1.27),Vector3(4.2,1.1,.03),[ "d0cbbb","c39a37","d8d2bd","a8422e"][n%4])
	for k in 3:g.box(Vector3(.6,2.68-.28*k,1.3),Vector3(3.4-.7*((k+n)%3),.12,.02),c.darkened(.35))
	P.flakes(g,Vector3(-1.,2.2,1.26),Vector2(length*.6,1.4),9,P.RUST,Vector3(PI*.5,0,0),.24)

static func tractor(g,tint):
	var c=Color(tint)
	g.box(Vector3(0,.7,0),Vector3(5.4,.3,1.1),"2f3130")
	g.box(Vector3(1.7,1.9,0),Vector3(1.9,2.3,2.3),c)
	g.box(Vector3(1.6,3.2,0),Vector3(1.5,.5,2.1),c.lightened(.08),Vector3(0,0,-.14))
	g.box(Vector3(2.68,2.25,0),Vector3(.06,.85,2.),"26333a")
	for s in [-1,1]:
		g.box(Vector3(1.9,2.2,s*1.17),Vector3(.9,.8,.04),"26333a")
		g.box(Vector3(2.7,.95,s*.8),Vector3(.08,.24,.4),"d8d2bd")
		g.rod(Vector3(.6,1.,s*.95),Vector3(.6,3.6,s*.95),.09,"8b9092",1.,7)
		g.rod(Vector3(-.2,.75,s*.95),Vector3(.6,.75,s*.95),.34,"8b9092",1.,9)
	g.box(Vector3(2.74,.95,0),Vector3(.1,.8,1.1),"3a3c3b")
	g.solid(Vector3(-1.5,1.,0),Vector3(1.5,.16,1.5),"3a3c3b",1.,Vector3.ZERO,10)
	wheels(g,[-1.9,1.9],1.,.5)

static func gritter(g):
	tractor(g,ORANGE)
	g.solid(Vector3(-1.2,1.75,0),Vector3(3.4,1.7,2.3),Color(ORANGE).darkened(.08),1.,Vector3.ZERO,4,Vector3.ZERO)
	g.box(Vector3(-1.2,1.75,0),Vector3(3.3,1.3,2.3),Color(ORANGE).darkened(.08))
	g.solid(Vector3(-1.2,2.7,0),Vector3(2.9,.7,1.9),"dedcd4",.3,Vector3.ZERO,8)
	g.solid(Vector3(-3.1,.8,0),Vector3(1.1,.12,1.1),"6c7274",1.,Vector3.ZERO,12)
	P.hazard(g,Vector3(-1.2,1.05,1.17),3.2,.24,8)
	g.solid(Vector3(3.1,.55,0),Vector3(.3,1.1,3.),"c39a37",1.,Vector3(0,-.25,0),4)

static func blinker(g):
	# Road works lamp on its foot.
	g.box(Vector3(0,.06,0),Vector3(.7,.12,.4),"33342f")
	g.box(Vector3(0,.7,0),Vector3(.24,1.1,.06),"d6d1c0")
	for k in 3:g.box(Vector3(0,.4+k*.32,.04),Vector3(.24,.14,.02),"b23c2c",Vector3(0,0,.4))
	g.solid(Vector3(0,1.36,0),Vector3(.2,.24,.12),"d9a13f",.8,Vector3.ZERO,8)

# Queue car with its collider. Bodies stop, shots pass over the bonnet.
static func car(b,p,yaw,n):
	var tint=COATS[n%8]
	lay(b,"sedan %d"%(n%16),func(g):sedan(g,tint,n%16/2+n%2),p,yaw)
	b.low(p,yaw,Vector2(2.1,.85))
static func hulk(b,p,yaw,n):
	lay(b,"wreck %d"%(n%3),func(g):wreck(g,n%3),p,yaw)
	b.low(p,yaw,Vector2(2.05,.82))
static func rig(b,p,yaw,tint,n):
	lay(b,"trailer %s %d"%[tint,n%4],func(g):trailer(g,tint,n%4),p,yaw)
	b.wall(p,yaw,Vector2(4.25,1.2))
static func cab(b,p,yaw,tint):
	lay(b,"cab "+tint,func(g):tractor(g,tint),p,yaw)
	b.wall(p,yaw,Vector2(2.75,1.15))
