extends RefCounted
# Set pieces of Ground Zero. Places are written in the metres of the drawing,
# C.at() and C.T() turn them into the world, see area_city.gd.
const C=preload("res://old/area_city.gd")
const Kit=preload("res://old/area_modern.gd")
const Plots=preload("res://old/area_plots.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const P=preload("res://old/landmark_parts.gd")
const DUST="9a8f80"
const AMBER="e6b23a"
const RED="d8422f"
const TEAL="58c0b4"
const PINK="d8639a"

static func furnish(b,plan):
	C.A=plan.TURN
	C.neon.clear()
	Pine.plant(b)
	square(b)
	jam(b,plan)
	metro(b,plan)
	tower(b)
	exchange(b)
	offices(b,plan)
	lane(b)
	site(b)
	for v in plan.DRUMS:Pine.drum(b,C.at(v[0],v[1]))
	for v in [[-146,26],[46,-144],[-20,-122],[148,26],[10,114],[128,128],[-118,-112]]:C.checkpoint(b,C.at(v[0],v[1]),"EVACUATION" if v[0]<0 else "NO EXIT")
	reserve(b)
	C.light_up(b)

# The filler keeps out of the middle of the yards that are meant to stay open.
static func reserve(b):
	for v in [[0,0,11,11],[-26,-22,4,5],[92,-115,8,5],[-66,-104,20,5],[106,3,11,6],[-45,112,18,10],[72,51,6,6],[-88,-50,10,6],[-20,60,18,3],[107,54,13,12]]:b.keep(C.at(v[0],v[1]),Vector2(v[2],v[3]),C.T())

# ---- clock square ----------------------------------------------------------
# Crowd rail: one length, two metres and a half.
static func rail(g,_n):
	for y in [.3,1.05]:g.rod(Vector3(-1.2,y,0),Vector3(1.2,y,0),.035,Kit.STEEL,1.,4)
	for k in 7:g.rod(Vector3(k*.38-1.14,.3,0),Vector3(k*.38-1.14,1.05,0),.016,Kit.STEEL,1.,3)
	for x in [-1.1,1.1]:g.box(Vector3(x,.16,0),Vector3(.06,.32,.6),Kit.STEEL)

# What four people put down when they were told to wait.
static func luggage(g,n):
	for k in 4+n%2:
		var q=Vector3(sin(k*2.4+n)*.75,.04,cos(k*2.9+n)*.5)
		if (k+n)%3==2:P.bag(g,q,["6d4a34","4d5a54","7a6a48"][(k+n)%3],k*1.3)
		else:P.suitcase(g,q,["7a4a38","5a6b70","8a7340","5d5560","6d6f5c"][(k*2+n)%5],Vector3(0,k*.9+n,0))
	if n%3==0:
		# A bear sits on top.
		g.solid(Vector3(.1,.62,0),Vector3(.24,.28,.2),"8f6d45",.8,Vector3.ZERO,7)
		g.solid(Vector3(.1,.86,0),Vector3(.2,.19,.18),"9a774d",.9,Vector3.ZERO,7)
		for s in [-1,1]:g.solid(Vector3(.1+s*.08,.96,0),Vector3(.07,.07,.05),"8f6d45",.8,Vector3.ZERO,5)

static func square(b):
	# Theatre block with its screens. It closes the north side.
	var p=C.at(15,-53)
	var yaw=C.T()
	C.pile(b,p,yaw,Vector2(22,8),4,"office",3,"gdgg")
	var g=Kit.hard(b,p,yaw)
	var l=C.glow(p,yaw)
	for v in [[-14.,7.,10.4,4.6,"2c4a5c"],[0.,6.8,11.6,5.2,"8f3a2c"],[14.4,7.2,10.,4.4,"3a3c44"]]:
		g.box(Vector3(v[0],v[1],8.5),Vector3(v[2]+.5,v[3]+.5,.7),"2b2e31")
		for s in [-1,1]:g.box(Vector3(v[0]+s*v[2]*.4,v[1]-v[3]*.5-.5,8.3),Vector3(.2,.9,.5),"3d4244")
		l.box(Vector3(v[0],v[1],8.88),Vector3(v[2],v[3],.05),v[4])
	# The left one still counts lanes, the right one shows nothing but noise.
	for k in 4:l.box(Vector3(-17.4+k*2.3,6.1,8.93),Vector3(1.7,1.7,.04),["6f9aa8","b59c4e","b0614e","7f9a6a"][k])
	for k in 26:
		var h=C.hash_(Vector2(k,3.))
		l.box(Vector3(10.+h*8.6,5.3+3.8*C.hash_(Vector2(k,7.)),8.93),Vector3(.5+1.4*h,.1,.03),["9aa3a8","5d6468","c4cccf"][k%3])
	C.plate(b,p,8.2,"KEEP YOUR LANE","f0e2bc",.0125,yaw,8.96)
	C.plate(b,C.off(p,yaw,-14,0),8.4,"A  B  C  D","f0e2bc",.016,yaw,8.96)
	C.plate(b,C.off(p,yaw,-14,0),5.55,"WAIT","ffb24a",.011,yaw,8.96)
	# Clock column. All four faces stopped at the same minute.
	var q=C.at(9,-19)
	g=Kit.cast(b,q,yaw)
	for k in 3:g.box(Vector3(0,.16+.22*k,0),Vector3(3.2-.7*k,.26,3.2-.7*k),["8f8c83","9a978e","a5a298"][k])
	g.solid(Vector3(0,3.2,0),Vector3(.9,5.2,.9),"4c5a58",.8,Vector3.ZERO,8)
	g.box(Vector3(0,6.3,0),Vector3(1.9,1.9,1.9),"3f4c4b")
	g.solid(Vector3(0,7.6,0),Vector3(2.1,.9,2.1),"4c5a58",.2,Vector3.ZERO,4)
	l=C.glow(q,yaw)
	for k in 4:
		var old=P.turn(l,Vector3(0,6.3,0),Vector3(0,k*PI*.5,0))
		l.solid(Vector3(0,0,.96),Vector3(1.5,.05,1.5),"e9dfc0",1.,Vector3(PI*.5,0,0),16)
		l.box(Vector3(0,.26,1.),Vector3(.09,.56,.03),"23262a")
		l.box(Vector3(.17,-.1,1.),Vector3(.09,.42,.03),"23262a",Vector3(0,0,1.05))
		l.frame=old
	b.wall(q,yaw,Vector2(1.3,1.3))
	# Lanes of luggage. Every third rail is gone, so one can slip through.
	for k in 4:
		var x=17.+k*6.
		for i in 11:
			var z=-22.6+i*3.2
			var r=C.at(x+1.3*sin(i*2.+k),z)
			if C.hash_(r)<.16 or not b.open(r,[.6,.5],yaw,.1):continue
			C.lay(b,"luggage %d"%((i+k)%6),func(g2):luggage(g2,(i+k)%6),r,yaw+.3*sin(i*3.))
		Kit.words(b,C.at(x,16.2),yaw,"ABCD"[k],["9fc0c9","cbb364","c98a78","a3b58c"][k],2.6)
		if k==3:continue
		for i in 14:
			if i%4==3:continue
			var r=C.at(x+3.,-22.4+i*2.6)
			if not b.open(r,[.2,1.2],yaw,.0):continue
			C.lay(b,"rail",func(g2):rail(g2,0),r,yaw+PI*.5+.05*sin(i*5.))
			b.low(r,yaw+PI*.5,Vector2(1.2,.1))
	for v in [[39.6,-22,0],[39.6,-9.6,1]]:Plots.coach(b,C.at(v[0],v[1]),C.T(90),v[2],"8a8f86")
	# The post where they were counted: two tables and a lamp on a tripod.
	for v in [[19,20.6],[31,20.6]]:Kit.hatch(b,C.at(v[0],v[1]-2.4),yaw,Vector2(2.2,.7),Kit.YELLOW)
	Kit.zebra(b,C.at(1,26),C.T(0),7.,15.)
	Kit.zebra(b,C.at(-34,26),C.T(0),6.,15.)
	Kit.tactile(b,C.at(-3,17),C.at(5,17))
	Kit.kerb(b,C.pts([[-13,17.4],[41.6,17.4],[41.6,-34],[-20,-34]]),[[14,8],[72,5],[96,6]])
	Kit.manhole(b,C.at(-2,20))
	for v in [[-14,-24,1.6],[-6,-33,2.4],[2,-32.6,2.]]:Kit.island(b,C.at(v[0],v[1]),yaw,Vector2(v[2],1.),1)
	Kit.bollards(b,C.at(-14,-10),C.at(-13,4),2.4)

# ---- gridlock --------------------------------------------------------------
# Four rows nose to tail. The middle lane was kept open, every sixteen metres
# all rows leave the same gap, and no crossing is blocked.
static func jam(b,plan):
	var yaw=C.T()
	# A tanker and two buses lie across the rows and break them up.
	Plots.coach(b,C.at(-76,20.2),C.T(-16),0,"8a5a3c")
	Plots.coach(b,C.at(72,31.6),C.T(14),1,"8a8f86")
	tanker(b,C.at(96,20.6),C.T(12))
	var row=[-6.8,-4.15,4.15,6.8]
	for k in 60:
		var x=-146.+k*5.35
		if k%3==2:continue
		for j in 4:
			var q=C.at(x+(.7 if j%2 else -.5)+.5*C.hash_(Vector2(k,j)),26.+row[j])
			if [-116.,-56.,-18.,1.,22.,46.,84.,128.].any(func(c):return absf(x-c)<(6.4 if c in [-116.,46.,128.] else 5.)):continue
			var u=C.hash_(q)
			if u<.13:continue
			var turn=yaw+(PI if j<2 else 0.)+.16*(C.hash_(q,1.7)-.5)
			if int(u*1000.)%6==0:b.add(["car",C.COATS[int(u*90.)%8]],q,turn,.02)
			else:C.parked(b,q,turn,-1,.02)
	for k in 104:
		var x=-150.+k*3.
		if [-116.,-18.,46.,128.].any(func(c):return absf(x-c)<6.):continue
		for z in [-5.5,5.5]:
			if k%2:Kit.cast(b,C.at(x,26.+z),yaw).box(Vector3(0,.02,0),Vector3(1.8,.02,.13),Color(Kit.PAINT).darkened(.2*C.hash_(Vector2(k,z))))
		for z in [-2.7,2.7]:Kit.cast(b,C.at(x,26.+z),yaw).box(Vector3(0,.02,0),Vector3(2.8,.02,.13),Color(Kit.YELLOW).darkened(.1+.15*C.hash_(Vector2(k,z))))
	Kit.words(b,C.at(-46,26),yaw+PI*.5,"AMBULANCE",Kit.PAINT,1.9)
	Kit.words(b,C.at(104,26),yaw+PI*.5,"AMBULANCE",Kit.PAINT,1.9)
	for v in [[-96,"HARBOUR BRIDGE  CLOSED"],[62,"ZERO CENTRE  1 KM"]]:gantry(b,v[0],v[1])
	# People climbed out over the roofs and left a trail to the square.
	for i in 14:
		var q=C.at(-66+i*4.6,35.4+.7*sin(i*2.))
		if b.open(q,[.5,.4],yaw,.05):C.lay(b,"luggage %d"%(i%6),func(g):luggage(g,i%6),q,i*1.1)
	for v in [[-146,26],[148,26]]:
		Kit.hatch(b,C.at(v[0]+(7 if v[0]<0 else -7),26),C.T(90),Vector2(7.4,1.4),Kit.YELLOW)

# Two posts, a lattice beam and a road sign over all lanes.
static func gantry(b,x,text):
	var yaw=C.T()
	var p=C.at(x,26)
	var g=Kit.hard(b,p,yaw)
	for z in [-9.2,9.2]:
		g.box(Vector3(0,3.1,z),Vector3(.32,6.2,.32),"7b8587")
		b.wall(C.off(p,yaw,0,z),yaw,Vector2(.25,.25))
	P.truss(g,Vector3(0,6.,-9.4),Vector3(0,6.,9.4),.6,12,"7b8587",.045)
	# The panel has swung round on its last bolt and faces whoever walks below.
	g=Kit.hard(b,C.off(p,yaw,0,9.6),yaw)
	g.box(Vector3(2.6,4.9,.1),Vector3(6.4,1.5,.12),"2f5247",Vector3(0,0,-.05))
	g.box(Vector3(2.6,4.9,.17),Vector3(6.2,1.3,.02),"39614f",Vector3(0,0,-.05))
	C.plate(b,C.off(p,yaw,2.6,9.6),4.9,text,"d8d6c4",.0074,yaw,.21)

static func tanker(b,p,yaw):
	var g=Kit.hard(b,p,yaw)
	g.solid(Vector3(-1.6,1.9,0),Vector3(7.4,2.1,2.3),"8f918a",1.,Vector3.ZERO,8)
	g.rod(Vector3(-5.2,1.9,0),Vector3(2.1,1.9,0),1.16,"9a9c94",1.,14)
	for x in [-4.4,-1.6,1.2]:P.ring(g,Vector3(x,1.9,0),1.18,.05,"5b5f5e",14,Vector3.RIGHT)
	g.box(Vector3(-1.6,1.9,1.18),Vector3(5.6,.5,.03),"a8432f")
	g.box(Vector3(-1.4,.7,0),Vector3(8.4,.24,1.),"33383a")
	g.box(Vector3(4.4,1.6,.15),Vector3(2.2,2.1,2.2),"8a4a34",Vector3(0,.22,0))
	g.box(Vector3(5.3,2.1,.4),Vector3(.5,.9,1.9),Kit.GLASS[2],Vector3(0,.22,0))
	for x in [-4.4,-3.3,1.6,4.7]:
		for s in [-1,1]:g.rod(Vector3(x,.5,s*.8),Vector3(x,.5,s*1.16),.5,C.RUBBER,1.,12)
	P.flakes(g,Vector3(-1.,3.06,0),Vector2(5.,1.),9)
	g.solid(Vector3(-5.6,.014,1.2),Vector3(4.6,.014,3.),"2b2a2c",.8,Vector3(0,.4,0),11)
	b.wall(p,yaw,Vector2(5.4,1.2))

# ---- broken metro ----------------------------------------------------------
static func carriage(b,p,yaw,n):
	var g=Kit.hard(b,p,yaw,b.area.height(p))
	var body="9aa1a0"
	g.box(Vector3(0,.45,0),Vector3(13.6,.5,2.2),"2f3234")
	g.box(Vector3(0,1.1,0),Vector3(14.2,.9,2.62),body)
	g.box(Vector3(0,1.,1.33),Vector3(14.2,.26,.03),"a8432f" if n else "3f6f8a")
	g.box(Vector3(0,2.62,0),Vector3(14.2,.36,2.6),body)
	g.solid(Vector3(0,2.95,0),Vector3(14.,.34,2.4),"848b8a",.93,Vector3.ZERO,4)
	g.box(Vector3(0,1.98,0),Vector3(13.8,.96,2.4),"191d20")
	for s in [-1,1]:
		for k in 7:
			var x=(k-3)*2.
			if k%3==1:
				# Doors; the pair in the middle stands open on the dark.
				var wide=.0 if k!=4 or s<0 else .5
				for d in [-1,1]:
					g.box(Vector3(x+d*(.36+wide),1.5,s*1.33),Vector3(.66,1.7,.05),Color(body).darkened(.12))
					g.box(Vector3(x+d*(.36+wide),1.9,s*1.36),Vector3(.38,.6,.03),Kit.GLASS[(k+n)%3])
				continue
			g.box(Vector3(x,1.98,s*1.31),Vector3(1.62,.8,.04),Kit.GLASS[(k+n+int(s>0))%3])
			g.box(Vector3(x+1.,1.98,s*1.32),Vector3(.28,.96,.05),body)
	for x in [-5.,-3.6,3.6,5.]:
		for s in [-1,1]:g.rod(Vector3(x,.36,s*.72),Vector3(x,.36,s*.86),.38,"4a4c4c",1.,12)
	for s in [-1,1]:g.box(Vector3(s*7.12,1.9,0),Vector3(.06,1.1,1.5),"20262a")
	P.flakes(g,Vector3(0,3.13,0),Vector2(12.,1.8),9)
	C.mass(b,p,yaw,Vector2(7.15,1.36))
	# A few seats inside are still lit.
	var l=C.glow(p,yaw,b.area.height(p))
	for k in [-2,0,3]:l.box(Vector3(k*2.,1.98,1.335),Vector3(1.5,.7,.02),"cdb67a" if k else "7a6f50")

static func metro(b,plan):
	var yaw=C.T()
	var deep=plan.DEPTH
	C.basin(b,plan.PIT,deep,plan.WAYS)
	# Rails, sleepers, the line one must not cross.
	for z in [-28.1,-26.7]:rails(b,-103.,-57.,z,deep)
	for k in 26:Kit.cast(b,C.at(-103.+k*1.8,-27.4),yaw,-deep).box(Vector3(0,.03,0),Vector3(.3,.08,2.6),"5a4a3c")
	for k in 58:
		var q=C.at(-103.4+k*.8,-25.2)
		Kit.cast(b,q,yaw,b.area.height(q)).box(Vector3(0,.03,0),Vector3(.76,.05,.5),Color(Kit.YELLOW).darkened(.2*C.hash_(q)))
	carriage(b,C.at(-93.4,-27.4),yaw,0)
	carriage(b,C.at(-76.6,-27.4),C.T(-3),1)
	# Tiled columns carry what is left of the ceiling beam.
	for k in 4:
		var q=C.at(-93.+k*7.,-21.8)
		var y=b.area.height(q)
		var g=Kit.cast(b,q,yaw,y)
		g.box(Vector3(0,1.5,0),Vector3(.7,3.,.7),"b3b6ac")
		for j in 4:g.box(Vector3(0,.4+j*.75,0),Vector3(.74,.07,.74),"4b7a86")
		if k%2==0:
			g.box(Vector3(3.5,3.1,0),Vector3(7.6,.34,.8),"85867f",Vector3(0,0,0. if k==0 else -.05))
			for i in 3:g.rod(Vector3(6.6+.3*i,3.,(i-1)*.25),Vector3(7.6+.2*i,2.6-.2*i,(i-1)*.3),.03,C.BAR,1.,4)
			g.box(Vector3(3.5,2.6,.1),Vector3(3.6,.62,.14),"24343a")
			C.plate(b,C.off(q,yaw,3.5,0),y+2.6,"CENTRAL","e6dfc8",.0085,yaw,.19)
		b.wall(q,yaw,Vector2(.4,.4))
	for v in [[-89.6,-18.4],[-75.4,-18.4],[-67,-15.4]]:
		var q=C.at(v[0],v[1])
		var g=Kit.hard(b,q,yaw,b.area.height(q))
		g.box(Vector3(0,.46,0),Vector3(2.4,.09,.5),"8a6a4a")
		g.box(Vector3(0,.86,-.22),Vector3(2.4,.4,.06),"8a6a4a")
		for s in [-1,1]:g.box(Vector3(s*.9,.23,0),Vector3(.09,.46,.46),"3d4244")
		b.low(q,yaw,Vector2(1.2,.3))
	# Drinks machine, still humming.
	var m=C.at(-86.,-20.9)
	Kit.hard(b,m,yaw,-deep).box(Vector3(0,1.,0),Vector3(1.1,2.,.8),"7a2f28")
	C.glow(m,yaw,-deep).box(Vector3(-.12,1.25,.42),Vector3(.7,1.,.03),"cfe0d2")
	b.wall(m,yaw,Vector2(.6,.45))
	# Slabs of the street that came down with it, one car among them.
	for v in [[-99.6,-24.6,2.],[-69.4,-16.6,1.5]]:
		var q=C.at(v[0],v[1])
		var g=Kit.cast(b,q,yaw,-deep)
		g.box(Vector3(0,.55,0),Vector3(v[2]*1.7,.36,v[2]*1.5),"57565c",Vector3(.34,.5,.2))
		g.box(Vector3(.3,.75,0),Vector3(v[2]*1.7,.05,.2),"b9ab84",Vector3(.34,.5,.2))
		for k in 6:g.solid(Vector3(cos(k*2.)*v[2],.2,sin(k*2.)*v[2]*.8),Vector3(.8,.5,.7),"7f7d76",.6,Vector3(.1,k,.2),6)
		b.low(q,yaw,Vector2(v[2]*.8,v[2]*.7))
	var g=Kit.hard(b,C.at(-61.4,-28.),yaw)
	P.turn(g,Vector3(.2,-.75,.4),Vector3(0,.3,.42))
	C.auto(g,8)
	b.wall(C.at(-61.4,-27.6),yaw,Vector2(2.2,1.2))
	# Ways in from the street: ticket gates in the west, a lift tower, and the sign.
	for k in 3:
		var q=C.at(-106.4,-21.6+k*3.5)
		Kit.hard(b,q,C.T(90)).box(Vector3(0,.55,0),Vector3(.34,1.1,1.3),"8b9092")
		C.glow(q,C.T(90)).box(Vector3(0,1.12,.3),Vector3(.2,.04,.3),TEAL if k%2 else RED)
		b.low(q,C.T(90),Vector2(.2,.65))
	for v in [[-52.6,-27],[-81.5,-9.4],[-110.4,-13]]:roundel(b,C.at(v[0],v[1]))
	for v in [[[-105.4,-31.4],[-86,-31.4]],[[-80,-31.6],[-58,-31.4]],[[-104,-11.4],[-87,-11.6]],[[-76,-11.6],[-58,-11.4]]]:Kit.jersey(b,C.pts(v),[[9,3.4]])
	Kit.tape(b,C.pts([[-54.6,-29],[-54.4,-26]]))
	Kit.tape(b,C.pts([[-106,-32],[-109,-27],[-108.6,-23]]))
	C.bays(b,C.at(-92,-58),yaw,7,.6)
	Kit.arrow(b,C.at(-82,-51),C.T(90))
	Kit.words(b,C.at(-68,-9.6),yaw,"METRO",Kit.PAINT,1.8)
	Kit.chain(b,C.pts([[-109,-62],[-84,-62.6]]),[[9,5]],false,.3)
	for v in [[-64,-36,1.8],[-100,-8,1.5]]:Kit.island(b,C.at(v[0],v[1]),yaw,Vector2(v[2],1.),1)

static func rails(b,from,to,z,deep):
	var n=int((to-from)/3.)
	for k in n:Kit.hard(b,C.at(from+(k+.5)*3.,z),C.T(),-deep).box(Vector3(0,.12,0),Vector3(3.02,.12,.12),"8d8a86" if k%4 else "8a6a50")

static func roundel(b,p):
	if not b.open(p,[.3,.3],0.,.1):return
	var yaw=C.T()
	var g=Kit.hard(b,p,yaw)
	g.rod(Vector3.ZERO,Vector3(0,3.4,0),.09,"3f5a66",1.,7)
	g.solid(Vector3(0,3.9,0),Vector3(1.5,.16,1.5),"24343a",1.,Vector3(PI*.5,0,0),16)
	var l=C.glow(p,yaw)
	l.solid(Vector3(0,3.9,.1),Vector3(1.3,.03,1.3),"3f7f9a",1.,Vector3(PI*.5,0,0),16)
	for v in [[-.32,0.],[.32,0.],[-.13,.5],[.13,-.5]]:l.box(Vector3(v[0],3.9+(.0 if v[1]==0. else .1),.13),Vector3(.13,.74 if v[1]==0. else .5,.03),"e9e4d2",Vector3(0,0,v[1]))
	b.low(p,yaw,Vector2(.16,.16))

# ---- the fallen tower ------------------------------------------------------
# It lies from its stump in the east to the square. Its floors stand upright
# now, one every five metres, and the doors in them make a path that swings from
# side to side. Tall at the back, broken low towards the camera. The street in
# between was cut free.
static func desk(g,n):
	g.box(Vector3(0,.74,0),Vector3(1.7,.07,.8),["9a8a6e","8d9294","7d6a50"][n%3])
	for s in [-1,1]:g.box(Vector3(s*.78,.37,0),Vector3(.06,.74,.74),"5b6163")
	g.box(Vector3(.45,.4,.05),Vector3(.44,.6,.6),"6d7577")
	g.box(Vector3(-.2,1.02,-.1),Vector3(.6,.4,.06),"23282b",Vector3(0,.2,0))
	g.box(Vector3(-.2,.8,-.1),Vector3(.2,.08,.2),"3c4244")
	for k in 3:g.box(Vector3(.3+.12*k,.79+.02*k,.1-.1*k),Vector3(.26,.02,.34),"c4bda8",Vector3(0,k*.5,0))

static func chair(g,_n):
	g.box(Vector3(0,.48,0),Vector3(.5,.09,.5),"39454b")
	g.box(Vector3(0,.86,-.24),Vector3(.46,.6,.07),"39454b",Vector3(-.12,0,0))
	g.rod(Vector3(0,.1,0),Vector3(0,.45,0),.04,"6d7577",1.,5)
	for k in 3:g.box(Vector3(0,.08,0),Vector3(.6,.05,.07),"30383c",Vector3(0,k*PI/3.,0))

static func tower(b):
	var yaw=C.T()
	for i in 12:
		var x=60.5+i*5.
		# The floor is the facade it fell on: glass between steel, much of it gone.
		for j in 5:
			var z=-30.+(j-2)*2.5
			var h=C.hash_(Vector2(i,j))
			var g=Kit.cast(b,C.at(x,z),yaw)
			g.box(Vector3(0,.02,0),Vector3(4.9,.04,2.42),"6f7a7d")
			if h>.22:g.box(Vector3(0,.05,0),Vector3(4.5,.03,2.1),Color(Kit.GLASS[(i+j)%3]).lightened(.12 if h>.7 else .03))
			else:g.box(Vector3(.3,.045,0),Vector3(3.8,.02,1.7),"5a5148")
		# Back wall: what was the tower's northern side.
		var g=Kit.cast(b,C.at(x,-36.4),yaw)
		if i in [3,8]:
			C.rubble(b,C.at(x+1.7,-38.),1.1,7,DUST)
		else:
			var tall=4.7-.5*absf(sin(i*1.7))
			g.box(Vector3(0,tall*.5,0),Vector3(4.96,tall,.3),"7b888c")
			for k in 2:
				for m in 2:
					var c=Color("191e21") if C.hash_(Vector2(i*2+k,m))<.4 else Color(Kit.GLASS[(i+k+m)%3])
					g.box(Vector3((k-.5)*2.4,1.3+m*1.7,.17),Vector3(2.1,1.4,.05),c)
			g.box(Vector3(0,tall,0),Vector3(5.,.24,.5),"a7adaa")
			b.wall(C.at(x,-36.4),yaw,Vector2(2.5,.2))
		# Part of what is now the roof still hangs on, along the back.
		if C.hash_(Vector2(i,9.))>.3 and not i in [3,8]:
			var deep=2.2+1.1*C.hash_(Vector2(i,4.))
			g.box(Vector3(0,4.86,deep*.5),Vector3(4.7,.22,deep),"6a767a",Vector3(-.08,0,.03*sin(i*3.)))
			for k in 3:g.rod(Vector3((k-1)*1.5,4.8,deep),Vector3((k-1)*1.6,4.3-.2*(k%2),deep+.5),.03,C.BAR,1.,4)
		# Near side: sills and stubs, open every fourth storey.
		if i%4!=1:
			g=Kit.cast(b,C.at(x,-23.6),yaw)
			g.box(Vector3(0,.42,0),Vector3(4.9,.84,.34),"7b888c")
			g.box(Vector3(0,.88,0),Vector3(4.9,.1,.44),"a7adaa")
			for k in 3:
				if C.hash_(Vector2(i,k+20.))>.45:g.box(Vector3((k-1)*1.6,1.2,0),Vector3(.12,.6,.12),"8b9598",Vector3(0,0,.2*sin(k*4.+i)))
			b.wall(C.at(x,-23.6),yaw,Vector2(2.45,.2))
	for i in 13:
		# A storey's slab on edge, with the hole one goes through.
		var x=58.+i*5.
		var mid=-30.+2.1*sin(i*1.9)
		for part in [[-36.2,mid-1.8],[mid+1.8,-23.8]]:
			var span=part[1]-part[0]
			if span<.6:continue
			var z=(part[0]+part[1])*.5
			var back=part[0]<-36.
			var n=maxi(1,roundi(span/1.5))
			for k in n:
				var q=part[0]+(k+.5)*span/n
				var tall=lerpf(4.6,1.,clampf((q+36.2)/8.5,0.,1.))*(.86+.2*C.hash_(Vector2(i,q)))
				var g=Kit.cast(b,C.at(x,q),yaw)
				g.box(Vector3(0,tall*.5,0),Vector3(.42,tall,span/n+.02),Color("918e86").darkened(.12*C.hash_(Vector2(q,i))))
				# Carpet on one face, ducts and tiles on the other.
				g.box(Vector3(.23,tall*.5,0),Vector3(.04,tall-.1,span/n),["5d6d74","6f5a50","62705c"][i%3])
				g.box(Vector3(-.23,tall*.5,0),Vector3(.04,tall-.1,span/n),"b0aea2")
				if k%2:g.rod(Vector3(0,tall-.1,0),Vector3(.2,tall+.45,.2),.025,C.BAR,1.,4)
				if back and k==0:g.rod(Vector3(-.5,3.4,0),Vector3(-.5,3.4,span),.13,"8b9092",1.,7)
			b.wall(C.at(x,z),yaw,Vector2(.24,span*.5))
	# Everything that was bolted down has slid into the corners.
	for i in 12:
		var x=60.5+i*5.
		for k in 2:
			var q=C.at(x+(k-.5)*1.7,-34.7 if (i+k)%2 else -25.2)
			if C.hash_(q)<.3 or not b.open(q,[.9,.5],yaw,.02):continue
			if (i+k)%3==0:C.lay(b,"chair",func(g):chair(g,0),q,i*1.7+k)
			else:
				C.lay(b,"desk %d"%((i+k)%3),func(g):desk(g,(i+k)%3),q,yaw+.5*sin(i*2.+k))
				b.low(q,yaw,Vector2(.8,.42))
	# Crown and mast at the western end, and the letters that hung below it.
	var p=C.at(50.8,-30)
	var g=Kit.cast(b,p,yaw)
	g.solid(Vector3(1.4,1.4,-2.2),Vector3(3.6,2.8,6.6),"6f7b80",.8,Vector3(0,.1,0),4)
	g.solid(Vector3(.6,.8,3.4),Vector3(3.4,1.6,3.),"85827a",.7,Vector3(.1,.5,.1),6)
	b.wall(C.at(52.2,-32.2),yaw,Vector2(1.7,3.2))
	b.wall(C.at(51.6,-26.4),yaw,Vector2(1.6,1.5))
	P.truss(Kit.hard(b,p,yaw),Vector3(0,1.7,-1.),Vector3(-3.4,.5,7.6),.7,7,"a8432f",.05,.3)
	for i in 6:
		var q=C.at(68.+i*4.6,-19.2+.9*sin(i*2.2))
		Kit.cast(b,q,yaw).box(Vector3(0,.12,0),Vector3(3.2,.12,3.2),"3b4246",Vector3(.06*sin(i*2.),.12*sin(i*3.),.05))
		var label=Label3D.new()
		b.arena.add_child(label)
		label.font=Kit.FONT
		label.font_size=110
		label.pixel_size=.029
		label.outline_size=0
		label.modulate=Color("d9b25c") if i!=3 else Color("6d5f45")
		label.text="ZENITH"[i]
		label.position=Vector3(q.x,.24,q.y)
		label.rotation=Vector3(-PI*.5,yaw+.12*sin(i*3.),0)
	stump(b,C.at(147,-31))
	# Between stump and body the street was dug free; the spoil lies beside it.
	for v in [[135.4,-27,1.8],[136.4,-34,2.],[135.6,-40,1.3],[122.4,-38.2,1.2],[122.6,-22.2,1.1],[100,-41,1.4],[72,-40.4,1.2],[88,-20.4,.9],[118,-17,1.2]]:C.heap(b,C.at(v[0],v[1]),v[2],DUST)
	Kit.jersey(b,C.pts([[122.8,-47],[122.8,-41]]))
	Kit.jersey(b,C.pts([[133.2,-20],[133.2,-14]]))
	Kit.tape(b,C.pts([[92,-10],[98,-9],[104,-10],[112,-9.4]]))
	Kit.words(b,C.at(128,-44),C.T(90),"NO STOPPING",Kit.YELLOW,1.2)
	Kit.parking(b,C.at(107,10.4),yaw,8,0.)
	Kit.hatch(b,C.at(107,2.6),yaw,Vector2(8.,1.2),RED)
	Kit.words(b,C.at(107,-5.4),yaw,"TRIAGE",Kit.PAINT,1.9)
	for i in 5:
		var q=C.at(98.+i*4.4,-.8)
		if b.open(q,[.5,1.],yaw,.2):Plots.cot(b,q,yaw+.1*sin(i*3.),i)

# Where it stood. Three storeys are left, open towards the street.
static func stump(b,p):
	var yaw=C.T()
	var g=Kit.cast(b,p,yaw)
	g.box(Vector3(0,.3,0),Vector3(17.,.6,17.),"7f7e78")
	for f in 4:
		var y=f*2.9+.4
		var bite=[0.,1.4,3.6,7.][f]
		var wide=16.-bite
		g.box(Vector3(bite*.5,y,-bite*.2),Vector3(wide,.32,16.-bite*.5),"8f8d86")
		for k in 8:g.solid(Vector3(-8.+bite+.2*sin(k*3.),y-.02,(k-3.5)*1.9-bite*.2),Vector3(1.4,.3,1.8),"85837b",.5,Vector3(0,k,.24),5)
		for k in 5:g.rod(Vector3(-7.9+bite,y,(k-2)*2.6),Vector3(-9.2+bite,y+.6-.5*(k%3),(k-2)*2.7),.035,C.BAR,1.,4)
		if f<3:
			for i in 3:
				for j in 3:
					if i==0 and f==2:continue
					g.box(Vector3((i-1)*6.4+.8,y+1.45,(j-1)*6.4),Vector3(.7,2.7,.7),"9a978e")
			Kit.bays(g,Vector3(8.-bite*.0,0,0),PI*.5,15.,"wwbwwb",Kit.LOOKS.office,f,y+.2,y+2.8)
			Kit.bays(g,Vector3(2.,0,-8.),PI,11.,"wwbww",Kit.LOOKS.office,f+2,y+.2,y+2.8)
	# The lift core stands higher than the rest.
	g.box(Vector3(3.6,6.6,-3.4),Vector3(5.,13.2,5.4),"8a8880")
	g.box(Vector3(3.6,13.3,-3.4),Vector3(5.6,.4,6.),"77756e")
	for k in 4:g.box(Vector3(3.6,1.6+k*3.,-.66),Vector3(1.8,2.1,.06),"1c2023")
	for k in 6:g.rod(Vector3(1.4+k*.8,13.4,-1.),Vector3(1.2+k*.9,14.4+.5*(k%3),-.8),.035,C.BAR,1.,4)
	C.mass(b,p,yaw,Vector2(8.3,8.3))

# ---- paper street ----------------------------------------------------------
static func sheets(g,n):
	for i in 22:
		var a=i*2.4+n
		var d=2.3*sqrt((i+.5)/22.)
		g.box(Vector3(cos(a)*d*1.3,.02+.004*(i%4),sin(a)*d),Vector3(.24,.01,.32),["b4ad99","a59e8b","bcb6a4","9a9a94"][(i+n)%4],Vector3(0,i*1.3,.0))

static func drift(g,n):
	# Banked up against something, knee high.
	g.solid(Vector3(0,.16,0),Vector3(2.8,.34,1.3),"9c9583",.3,Vector3(0,n,0),9)
	for i in 16:g.box(Vector3(sin(i*2.4)*1.1,.2+.12*absf(cos(i*1.7)),cos(i*2.1)*.45),Vector3(.24,.012,.32),["b4ad99","bcb6a4","a59e8b"][i%3],Vector3(.5*sin(i*2.),i,.4*cos(i*3.)))

static func exchange(b):
	var yaw=C.T()
	var p=C.at(-66,-122.4)
	var g=Kit.cast(b,p,yaw)
	var stone="a39c8a"
	# Body in two steps, so that its height never hides the alley behind.
	g.box(Vector3(0,3.6,-.6),Vector3(38.,7.2,17.6),"8d8778")
	g.box(Vector3(0,8.4,2.6),Vector3(30.,2.6,10.),"958f7f")
	g.box(Vector3(0,9.8,2.6),Vector3(31.,.3,11.),stone)
	for i in 9:
		g.box(Vector3((i-4)*4.4,3.4,8.25),Vector3(1.9,4.6,.12),"2a3438")
		g.box(Vector3((i-4)*4.4,3.4,8.32),Vector3(.1,4.6,.06),stone)
		g.box(Vector3((i-4)*4.4,1.1,8.34),Vector3(2.3,.24,.3),stone)
	for s in [-1,1]:
		for j in 4:g.box(Vector3(s*19.04,3.6,(j-1.5)*4.),Vector3(.1,3.6,1.6),"2a3438")
		g.box(Vector3(s*19.,7.3,-.6),Vector3(.5,.5,18.),stone)
	for v in [[-10,-5],[2,-6],[12,-4]]:Kit.unit(g,Vector3(v[0],7.25,v[1]),1.3)
	# Portico: eight columns, one gone, the gable cracked above the gap.
	for i in 8:
		var x=(i-3.5)*3.1
		if i==5:
			for k in 3:g.rod(Vector3(x-.4+k*1.9,.75,11.6+k*.5),Vector3(x+1.2+k*1.9,.75,12.+k*.6),.55,stone,1.,12)
			continue
		g.solid(Vector3(x,.95,10.),Vector3(1.4,.4,1.4),stone,.9,Vector3.ZERO,12)
		g.solid(Vector3(x,3.7,10.),Vector3(1.06,5.2,1.06),"b0a997",.86,Vector3.ZERO,12)
		g.box(Vector3(x,6.4,10.),Vector3(1.4,.3,1.4),stone)
		b.wall(C.off(p,yaw,x,10.),yaw,Vector2(.55,.55))
	b.wall(C.off(p,yaw,8.6,12.),yaw,Vector2(2.9,.8))
	g.box(Vector3(-2.4,6.9,9.6),Vector3(21.,.8,2.2),stone)
	g.box(Vector3(10.6,6.9,9.6),Vector3(4.,.8,2.2),stone,Vector3(0,0,-.05))
	for i in 7:g.box(Vector3(0,7.5+i*.32,9.4),Vector3(24.-i*3.3,.33,1.8),Color(stone).darkened(.05*(i%2)))
	for k in 5:g.box(Vector3(0,.66-k*.15,11.6+k*.5),Vector3(26.+k*.5,.16,1.8-k*.1),["a8a192","9c9585"][k%2])
	g.box(Vector3(-9.,3.6,8.5),Vector3(3.4,4.6,.08),"7a2f28")
	C.plate(b,p,6.92,"CITY EXCHANGE","4a4436",.0105,yaw,10.75)
	C.mass(b,C.off(p,yaw,0,-.3),yaw,Vector2(19.1,8.6))
	# Ticker: the last figures anybody read.
	Kit.hard(b,p,yaw).box(Vector3(0,5.5,8.7),Vector3(20.,1.2,.3),"1f2326")
	C.plate(b,p,5.5,"ZRO -98.4   ALL TRADING HALTED   ZRO -98.4","ffb13e",.0098,yaw,8.9)
	# The bronze bull has been pushed off its plinth.
	var q=C.at(-46,-103)
	g=Kit.cast(b,q,yaw)
	g.box(Vector3(0,.5,0),Vector3(3.,1.,1.6),stone)
	b.wall(q,yaw,Vector2(1.5,.85))
	q=C.at(-42.6,-105.6)
	if b.open(q,[1.5,.8],yaw,.1):
		g=Kit.hard(b,q,yaw+.5)
		var bronze="6f5636"
		g.solid(Vector3(0,.62,0),Vector3(2.2,1.05,1.),bronze,.8,Vector3(1.2,0,0),9)
		g.solid(Vector3(1.2,.6,.1),Vector3(1.,.8,.8),bronze,.7,Vector3(1.2,0,-.3),8)
		for s in [-1,1]:g.rod(Vector3(1.7,.6+s*.3,.2),Vector3(2.2,.8+s*.4,.4),.07,"b59c5c",.2,6)
		for k in 4:g.rod(Vector3(-.8+(k/2)*1.4,.6+(k%2-.5)*.6,.3),Vector3(-.9+(k/2)*1.5,.5+(k%2-.5)*.7,1.3),.12,bronze,.7,6)
		b.low(q,yaw+.5,Vector2(1.5,.7))
	# Paper, thick by the steps and thinning out along the street.
	for i in 74:
		var a=C.hash_(Vector2(i,1.))
		var d=C.hash_(Vector2(i,2.))
		q=C.at(-66.+(a-.5)*(44.+80.*d),-106.+30.*d*d)
		if not b.area.inside(q) or not b.open(q,[.6,.6],yaw,.05,true):continue
		C.lay(b,"sheets %d"%(i%4),func(g2):sheets(g2,i%4),q,a*TAU,"cast")
	for v in [[-88,-110],[-82,-109],[-56,-108.6],[-50,-109.4],[-36,-112],[-8,-100],[8,-100.4],[-30,-86.8],[-54,-86.4],[-92,-104]]:
		q=C.at(v[0],v[1])
		if b.open(q,[1.2,.5],yaw,.05):C.lay(b,"drift %d"%(int(v[0])&1),func(g2):drift(g2,int(v[0])&1),q,yaw,"cast")
	# The security van went through the bank's railings and never got away.
	q=C.at(7.6,-101.6)
	if b.open(q,[2.6,1.2],C.T(24),.05):
		g=Kit.hard(b,q,C.T(24))
		g.solid(Vector3(-.5,1.5,0),Vector3(4.,2.,2.1),"4d5b52",.94)
		g.solid(Vector3(2.1,1.,0),Vector3(1.5,1.1,2.),"4d5b52",.9)
		g.box(Vector3(1.55,1.75,0),Vector3(.1,.5,1.6),Kit.GLASS[2],Vector3(0,0,-.3))
		g.box(Vector3(0,.5,0),Vector3(5.2,.3,2.),"2b2f30")
		g.box(Vector3(-.5,1.6,1.06),Vector3(2.4,.4,.03),"c4b98a")
		for x in [-1.7,1.7]:
			for s in [-1,1]:g.rod(Vector3(x,.45,s*.8),Vector3(x,.45,s*1.08),.45,C.RUBBER,1.,11)
		for s in [-1,1]:g.box(Vector3(-2.9,1.5,s*1.),Vector3(.9,1.8,.07),"44514a",Vector3(0,s*.5,0))
		for k in 3:P.bag(g,Vector3(-3.6-.5*k,.02,.6*sin(k*2.)),"7a7250",k*1.)
		b.wall(q,C.T(24),Vector2(2.6,1.1))
	Kit.brick(b,C.pts([[-9,-99.2],[14,-99.2]]),[[9,5]],true,"6b675e")
	Kit.bollards(b,C.at(-86,-97.6),C.at(-48,-97.6),4.8)
	Kit.zebra(b,C.at(-66,-92),yaw,6.,6.6)
	Kit.jersey(b,C.pts([[-37,-114],[-37,-124]]),[[5,3.6]])
	C.bays(b,C.at(25,-118),yaw,3,.7)
	Kit.chain(b,C.pts([[14,-98.4],[14,-124]]),[[8,4],[20,4]],true,.4)
	for v in [[-94,-116,1.4,1],[-38,-101,1.6,1]]:Kit.island(b,C.at(v[0],v[1]),yaw,Vector2(v[2],1.),v[3])

# ---- glass plaza -----------------------------------------------------------
static func shards(g,n):
	for i in 15:
		var a=i*2.4+n
		var d=1.9*sqrt((i+.5)/15.)
		g.solid(Vector3(cos(a)*d,.03+.02*(i%3),sin(a)*d),Vector3(.5+.4*sin(i*3.),.025,.3),["8fa8ad","7f979d","a9bdbf"][(i+n)%3],.4,Vector3(.1*sin(i*2.),i,.12*cos(i)),4 if i%2 else 3)

static func office(b,r,p,yaw,half):
	for i in 4:
		var q=C.off(p,yaw,(i%2*2-1)*half.x*.5,(i/2-.5)*2.6-.5)
		if C.hash_(q)<.18 or not b.open(q,[.9,.45],yaw,.72):continue
		C.lay(b,"desk %d"%((i+r)%3),func(g):desk(g,(i+r)%3),q,yaw+(PI if i%2 else 0.)+.3*(C.hash_(q)-.5))
		b.low(q,yaw,Vector2(.85,.42))
		C.lay(b,"chair",func(g):chair(g,0),C.off(q,yaw,.2,.95),i*2.1)
	var w=C.off(p,yaw,0,-half.y+.4)
	Kit.cast(b,w,yaw).box(Vector3(0,1.5,0),Vector3(2.4,1.1,.06),"c9cbc4")
	for k in 4:Kit.cast(b,w,yaw).box(Vector3(-.8+k*.5,1.6-.12*k,.05),Vector3(.4,.05,.02),["a33a2d","4b7284"][k%2])

static func offices(b,plan):
	var yaw=C.T()
	for v in plan.HALLS:Kit.block(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[5],"office",func(b2,r,q,y,h):office(b2,r,q,y,h),["8a9496","7d878a"])
	# A glass house of five floors. Its front came off in one night.
	var p=C.at(96,-134)
	C.pile(b,p,yaw,Vector2(12,8),5,"office",1,"gggg")
	var g=Kit.hard(b,p,yaw)
	# The cleaners' cradle hangs by one rope.
	for x in [3.,8.]:P.tube(g,[Vector3(x,15.4,7.),Vector3(x,16.6,7.4),Vector3(x,16.4,9.2)],.09,"7f8688",6)
	g.rod(Vector3(3.,16.4,9.2),Vector3(3.6,8.6,9.),.025,"2b2f30",1.,4)
	g.rod(Vector3(8.,16.4,9.2),Vector3(7.7,6.4,9.),.025,"2b2f30",1.,4)
	var old=P.turn(g,Vector3(5.6,7.,9.),Vector3(0,0,-.46))
	g.box(Vector3(0,0,0),Vector3(5.2,.14,1.1),"b1833c")
	for z in [-.5,.5]:
		g.box(Vector3(0,.95,z),Vector3(5.2,.07,.06),"b1833c")
		for k in 6:g.box(Vector3(k*1.-2.5,.5,z),Vector3(.05,.95,.05),"b1833c")
	g.frame=old
	C.plate(b,p,13.6,"HALE & PARTNERS","dfe6e6",.012,yaw,8.2)
	# Mirror pool, dry and full of the front.
	Kit.kerb(b,C.pts([[83,-121],[101,-121],[101,-109],[83,-109],[83,-121]]),[[24,4],[54,4],[8,4]],"8b9698")
	for i in 30:
		var q=C.at(83.+18.*C.hash_(Vector2(i,5.)),-124.+18.*C.hash_(Vector2(i,8.)))
		if b.open(q,[.4,.4],yaw,.1,true):C.lay(b,"shards %d"%(i%4),func(g2):shards(g2,i%4),q,i*1.7)
	# The company's ring still stands on its edge in the middle.
	var q=C.at(92,-115.6)
	g=Kit.cast(b,q,yaw)
	g.box(Vector3(0,.35,0),Vector3(2.6,.7,1.2),"5b666a")
	P.ring(g,Vector3(0,3.4,0),2.5,.34,"a88a4c",24,Vector3(0,0,1),-1.2,4.1,8)
	b.wall(q,yaw,Vector2(1.3,.6))
	# Seven stand along the edge of the pool with paper bags over their heads.
	for i in 7:
		q=C.at(84.6+i*2.5,-107.6)
		if b.open(q,[.3,.3],yaw,.1):
			C.lay(b,"chair",func(g2):chair(g2,0),q,yaw+PI+.2*sin(i*2.))
			b.low(q,yaw,Vector2(.24,.24))
	Kit.palisade(b,C.pts([[52,-99.6],[78,-99.6]]),[[13,5]],"6d7a7e")
	Kit.palisade(b,C.pts([[106,-98.4],[122,-98.4]]),[[8,4]],"6d7a7e")
	Kit.slide(b,C.at(131.4,-104),C.T(90),6.,-.8)
	Kit.booth(b,C.at(134.6,-98.4),C.T(0),5.,.9,"STAFF")
	C.bays(b,C.at(141,-124.6),C.T(180),4,.5)
	C.bays(b,C.at(141,-107),C.T(0),4,.7)
	Kit.arrow(b,C.at(141,-116),C.T(-90))
	Kit.bollards(b,C.at(52,-114),C.at(52,-104),2.5)
	for v in [[56,-118,1.6],[106,-126,1.4],[122,-128,2.4],[60,-131,2.]]:Kit.island(b,C.at(v[0],v[1]),yaw,Vector2(v[2],1.),1)
	Kit.words(b,C.at(68,-119.4),yaw,"QUIET ZONE",Kit.PAINT,1.2)
	Kit.manhole(b,C.at(110,-103))

# ---- neon lane -------------------------------------------------------------
static func table(g,n):
	g.solid(Vector3(0,.72,0),Vector3(.9,.06,.9),["8a7354","6f7a7c"][n%2],1.,Vector3.ZERO,12)
	g.rod(Vector3(0,.05,0),Vector3(0,.7,0),.05,"3d4244",1.,6)
	g.solid(Vector3(0,.04,0),Vector3(.6,.07,.6),"3d4244",.8,Vector3.ZERO,10)
	for k in 3:
		var a=k*2.1+n
		var q=Vector3(cos(a)*.85,0,sin(a)*.85)
		if (k+n)%4==0:
			g.box(q+Vector3(0,.2,0),Vector3(.44,.06,.44),"7a4a38",Vector3(1.4,a,0))
			g.box(q+Vector3(0,.2,.3),Vector3(.44,.5,.05),"7a4a38",Vector3(1.4,a,0))
			continue
		g.box(q+Vector3(0,.45,0),Vector3(.42,.05,.42),"7a4a38",Vector3(0,-a,0))
		g.box(q*1.24+Vector3(0,.72,0),Vector3(.05,.5,.42),"7a4a38",Vector3(0,-a,0))
		for s in [-1,1]:g.rod(q+Vector3(s*.16,0,.16),q+Vector3(s*.16,.44,.16),.018,"3d4244",1.,4)
	if n%3==1:
		# Its parasol, shut.
		g.rod(Vector3(0,.7,0),Vector3(0,2.4,0),.03,"8d8a80",1.,5)
		g.solid(Vector3(0,1.9,0),Vector3(.34,1.,.34),"8a5a3c",.2,Vector3.ZERO,8)

static func pileup(g,n):
	# Tables and chairs thrown on each other, chest high.
	for k in 9:
		var q=Vector3(sin(k*2.4+n)*1.1,.35+.12*(k%5),cos(k*3.1+n)*.4)
		if k%3==0:g.solid(q,Vector3(1.,.07,1.),["8a7354","6f7a7c","7a4a38"][k%3],1.,Vector3(1.1*sin(k*2.),k,.8*cos(k*1.)),10)
		else:
			g.box(q,Vector3(.44,.06,.44),"7a4a38",Vector3(k*.7,k,.5))
			g.rod(q,q+Vector3(.3*sin(k*4.),.55,.2),.025,"3d4244",1.,4)
			g.rod(q,q+Vector3(-.3,.4,.3*cos(k*2.)),.025,"3d4244",1.,4)

static func lane(b):
	var yaw=C.T()
	# Strings of bulbs from side to side, every other string dead.
	for i in 16:
		var x=-108.+i*9.6
		if absf(x+56.)<4.:continue
		var g=Kit.hard(b,C.at(x,60),yaw)
		for s in [-1,1]:
			var q=C.at(x,60.+s*4.7)
			if b.open(q,[.14,.14],yaw,.02):
				g.rod(Vector3(0,0,s*4.7),Vector3(0,3.9,s*4.7),.06,"4b5254",1.,6)
				b.wall(q,yaw,Vector2(.1,.1))
		var l=C.glow(C.at(x,60),yaw)
		var last=Vector3(0,3.85,-4.7)
		for k in 9:
			var u=(k+1.)/9.
			var to=Vector3(0,3.85-2.*u*(1.-u),-4.7+9.4*u)
			g.rod(last,to,.012,"23262a",1.,3)
			last=to
			if k<8:
				var c=[AMBER,"e8d9ac",PINK,TEAL][(i/2+k)%4] if i%2==0 or k==3 else "5b5f60"
				l.solid(to-Vector3(0,.1,0),Vector3(.15,.2,.15),c,.8,Vector3.ZERO,6)
	for v in [[-104,53.6,"NOODLES",AMBER,0],[-86,53.4,"PAWN",TEAL,4],[-68.4,53.4,"KARAOKE",PINK,-4],[-48,53.4,"TATTOO",RED,3],[-10,53.6,"24 H",AMBER,0],[12,53.4,"BLUE NOTE",TEAL,-3],[30,53.6,"HOTEL",PINK,0]]:C.sign_(b,C.at(v[0],v[1]),C.T(v[4]),v[2],v[3],3.4+.3*absf(sin(v[0])),2.2+.12*str(v[2]).length())
	# Cafe terraces, and the two walls their guests made of them.
	for v in [[-94,54.6],[-91,53.2],[-90.4,65.8],[-74,66.4],[-71.4,65.4],[-36,66.4],[-33,65.2],[-30.2,66.6],[-8,66.2],[-5.4,65.2],[6,53.8],[8.6,54.8],[22,66.4],[25,65.6],[-17,54.4],[-14.4,53.6]]:
		var q=C.at(v[0],v[1])
		var n=int(absf(v[0]))%6
		if b.open(q,[.9,.9],yaw,.1):
			C.lay(b,"table %d"%n,func(g):table(g,n),q,v[0])
			b.low(q,yaw,Vector2(.45,.45))
	for v in [[-80,54.8],[-80.4,57.2],[-80.2,65.6],[18.6,55.2],[18.2,65.],[18.8,67.2]]:
		var q=C.at(v[0],v[1])
		if b.open(q,[.8,1.2],yaw,.05):
			C.lay(b,"pileup %d"%(int(v[1])&1),func(g):pileup(g,int(v[1])&1),q,C.T(90))
			b.low(q,yaw,Vector2(.6,1.25))
	Kit.drain(b,C.at(-110,63.4),C.at(-60,63.4))
	Kit.drain(b,C.at(-52,63.4),C.at(38,63.6))
	Kit.words(b,C.at(-100,67.6),yaw,"NO CARS AFTER 6",Kit.PAINT,1.)
	Kit.bollards(b,C.at(-111.6,56.4),C.at(-111.6,64.6),2.1)
	Kit.bollards(b,C.at(41.4,56.8),C.at(41.4,65.4),2.1)
	# Night market: two rows of stalls under one light.
	for k in 10:Base.stall(b,C.at(-62.+(k%5)*8.4,104. if k<5 else 119.6),C.T(0 if k<5 else 180),k)
	for v in [[-64,111.6],[-26,111.6]]:Plots.strip_light(b,C.at(v[0],v[1]),C.T(90 if v[0]<-50 else -90))
	for v in [[-38,110],[-52,114.4],[-49,109.4]]:
		var q=C.at(v[0],v[1])
		var n=int(absf(v[0]))%6
		if b.open(q,[.9,.9],yaw,.1):
			C.lay(b,"table %d"%n,func(g):table(g,n),q,v[0])
			b.low(q,yaw,Vector2(.45,.45))
	Kit.words(b,C.at(-45,99.6),yaw,"NIGHT MARKET",AMBER,1.5)
	Kit.brick(b,C.pts([[-68,98.4],[-68,128]]),[[14,6]],false,"5d4a48")
	Kit.brick(b,C.pts([[-22,98.4],[-22,128]]),[[9,5]],false,"5d4a48")
	# Cages of a small car park beyond Ferry Street.
	C.bays(b,C.at(40,102.4),yaw,8,.5)
	C.bays(b,C.at(37,113),C.T(180),7,.6)
	Kit.arrow(b,C.at(30,107.6),C.T(-90))
	Kit.chain(b,C.pts([[20,97.6],[20,116]]),[[9,5]],false)
	Kit.hoarding(b,C.pts([[-131,60],[-131,84]]),[[8,5]],"6b4a52")
	for v in [[-125,66,1.8],[-124,80,1.8],[-100,102,2.]]:Kit.island(b,C.at(v[0],v[1]),yaw,Vector2(v[2],1.),1)

# ---- crane yard ------------------------------------------------------------
static func site(b):
	var yaw=C.T()
	frame(b,C.at(108,54))
	crane(b)
	Kit.hoarding(b,C.pts([[52.6,38],[80,38]]),[[14,6]],"9a7440")
	Kit.hoarding(b,C.pts([[89,38],[123,38]]),[[12,5]],"9a7440")
	Kit.hoarding(b,C.pts([[123.4,39],[123.4,87]]),[[8,5],[32,7]],"9a7440")
	Kit.hoarding(b,C.pts([[97,87.6],[122,87.6]]),[[12,5]],"9a7440")
	Kit.slide(b,C.at(84.4,38),yaw,6.,.8)
	Kit.booth(b,C.at(89.6,34.6),C.T(180),4.,1.2,"HARD HATS")
	# Compound south of the road: two rows of site huts, one on top of the other.
	Kit.chain(b,C.pts([[59,98.6],[121,98.6]]),[[13,6],[46,6]],true,.3)
	Kit.chain(b,C.pts([[121.4,99],[121.4,129]]),[[14,5]],true,.2)
	for v in [[72,114,0],[79,114.2,1],[86,114,0]]:hut(b,C.at(v[0],v[1]),yaw,v[2])
	for v in [[98,111],[101.6,111.4],[105.4,110.8]]:tube_(b,C.at(v[0],v[1]),C.T(90))
	Kit.words(b,C.at(104,104),yaw,"MUSTER POINT",Kit.YELLOW,1.4)
	Kit.hatch(b,C.at(104,119.6),yaw,Vector2(6.,1.6),Kit.YELLOW)
	# Spoil and trenches in the raw ground.
	for v in [[62,46,2.],[60,52,1.4],[71,66,1.7],[64,62,1.3]]:mound(b,C.at(v[0],v[1]),v[2])
	for k in 9:
		var q=C.at(70.+(k%3)*3.2,47.4+(k/3)*3.)
		Kit.cast(b,q,C.T(4)).box(Vector3(0,.05,0),Vector3(3.1,.08,.5),["8a7452","7d6a4e","75603f"][k%3],Vector3(0,.06*sin(k*3.),0))
	mixer(b,C.at(88,72),C.T(60))
	for k in 4:
		# Bundles of bars, orange with rust.
		var q=C.at(101.+k*1.4,77.+.2*(k%2))
		if not b.open(q,[.5,2.4],yaw,.02):continue
		var g=Kit.hard(b,q,yaw)
		for i in 7:g.rod(Vector3((i%4-1.5)*.16,.1+.14*(i/4),-2.6+.2*sin(i*3.)),Vector3((i%4-1.5)*.16,.1+.14*(i/4),2.6),.05,["8a5236","7a4830"][i%2],1.,5)
		b.low(q,yaw,Vector2(.4,2.5))

static func mound(b,p,r):
	if not b.open(p,[r,r],0.,.2):return
	var g=Pine.earth(b,p)
	g.solid(Vector3(0,r*.3,0),Vector3(r*2.6,r*.7,r*2.1),"6d543c",.3,Vector3(0,r,0),10)
	g.solid(Vector3(r*.7,r*.18,r*.5),Vector3(r*1.4,r*.42,r*1.3),"7a6046",.3,Vector3(0,r*3.,0),9)
	b.low(p,0.,Vector2(r*.95,r*.8))

# Concrete ring for a drain, large enough to crawl into.
static func tube_(b,p,yaw):
	if not b.open(p,[1.5,1.],yaw,.1):return
	var g=Kit.cast(b,p,yaw)
	for k in 10:
		var a=k*TAU/10.
		g.box(Vector3(0,.95+cos(a)*.85,sin(a)*.85),Vector3(2.8,.16,.6),"8f8e88" if k%2 else "9a9991",Vector3(a,0,0))
	b.wall(p,yaw,Vector2(1.4,.95))

static func hut(b,p,yaw,n):
	if not b.open(p,[3.1,1.4],yaw,.05):return
	var g=Kit.cast(b,p,yaw)
	for f in 1+n:
		var y=f*2.6
		var c=Color(["8f9a96","a08a5c"][(f+n)%2])
		g.box(Vector3(0,1.3+y,0),Vector3(6.,2.4,2.4),c)
		g.box(Vector3(0,2.52+y,0),Vector3(6.2,.14,2.6),c.darkened(.2))
		for x in [-2.,.2]:
			g.box(Vector3(x,1.6+y,1.22),Vector3(1.3,.9,.05),"d6d2c2")
			g.box(Vector3(x,1.6+y,1.26),Vector3(1.1,.72,.03),Kit.GLASS[(f+n)%3])
		g.box(Vector3(2.1,1.15+y,1.22),Vector3(.95,2.,.06),"5d6a6c")
	if n:
		var h=Kit.hard(b,p,yaw)
		P.ladder(h,Vector3(3.4,0,1.8),Vector3(3.2,2.7,1.3),.6,8)
		C.glow(p,yaw).box(Vector3(-2.,4.2,1.28),Vector3(1.1,.72,.02),"cdb67a")
	b.wall(p,yaw,Vector2(3.1,1.3))

static func mixer(b,p,yaw):
	if not b.open(p,[3.6,1.3],yaw,.1):return
	var g=Kit.hard(b,p,yaw)
	g.box(Vector3(0,.8,0),Vector3(6.6,.3,1.1),"33383a")
	g.box(Vector3(2.6,1.7,0),Vector3(1.8,1.9,2.2),"b1833c")
	g.box(Vector3(3.5,2.1,0),Vector3(.06,.8,1.8),Kit.GLASS[1])
	var old=P.turn(g,Vector3(-.9,2.4,0),Vector3(0,0,PI*.5-.28))
	g.solid(Vector3(0,.7,0),Vector3(2.3,1.6,2.3),"8f8a7c",.7,Vector3.ZERO,12)
	g.solid(Vector3(0,-.6,0),Vector3(2.3,1.,2.3),"9a7440",1.,Vector3.ZERO,12)
	g.solid(Vector3(0,-1.6,0),Vector3(1.5,1.,1.5),"8f8a7c",1.5,Vector3.ZERO,12)
	g.frame=old
	for x in [-2.4,-1.3,2.4]:
		for s in [-1,1]:g.rod(Vector3(x,.52,s*.8),Vector3(x,.52,s*1.14),.52,C.RUBBER,1.,12)
	b.wall(p,yaw,Vector2(3.6,1.2))

# The skeleton: five by four columns on a slab, a second floor along the back,
# and a stair tower. One runs through between the columns.
static func frame(b,p):
	var yaw=C.T()
	for i in 5:
		for j in 4:
			var q=C.off(p,yaw,(i-2)*6.,(j-1.5)*6.6)
			var g=Kit.cast(b,q,yaw)
			var tall=3.9 if j<2 else (1.5+.9*((i*3+j)%3) if j==2 else .9+.5*((i+j)%2))
			g.box(Vector3(0,tall*.5,0),Vector3(.62,tall,.62),"93928b")
			for k in 4:g.rod(Vector3((k%2-.5)*.4,tall,(k/2-.5)*.4),Vector3((k%2-.5)*.44,tall+.9+.2*(k%3),(k/2-.5)*.44),.028,"8a5236",1.,4)
			b.wall(q,yaw,Vector2(.34,.34))
	for i in 4:
		# Slab over the back row. Its edge is formwork, one bay has dropped.
		var q=C.off(p,yaw,(i-1.5)*6.,-6.6)
		var g=Kit.cast(b,q,yaw)
		if i==2:
			g.box(Vector3(0,2.3,-1.),Vector3(5.8,.34,4.6),"8b8a84",Vector3(.42,0,.04))
			b.wall(C.off(q,yaw,0,1.),yaw,Vector2(2.6,.5))
			continue
		g.box(Vector3(0,4.05,-2.4),Vector3(6.,.34,2.8),"8b8a84")
		g.box(Vector3(0,4.05,-.95),Vector3(6.,.44,.12),"a07c4c")
		for k in 3:g.rod(Vector3((k-1)*1.9,0,-1.2),Vector3((k-1)*1.9,3.9,-1.2),.05,"b1833c",1.,5)
		if i%2:
			for k in 3:g.box(Vector3(k*1.2-1.2,4.5,-2.5),Vector3(1.,.6,1.4),["8d8c86","99958a"][k%2])
	# Stairs in a shaft at the corner.
	var s=C.off(p,yaw,-9.,-9.8)
	var g=Kit.cast(b,s,yaw)
	g.box(Vector3(0,4.2,-1.1),Vector3(5.,8.4,.3),"8f8e87")
	for x in [-2.4,2.4]:g.box(Vector3(x,4.2,.4),Vector3(.3,8.4,3.),"85847d")
	for k in 9:g.box(Vector3(-1.8+k*.42,.3+k*.42,.5),Vector3(.5,.2,1.8),"9a9991")
	b.wall(s,yaw,Vector2(2.6,1.7))
	# Nets and a hanging sheet along the open side.
	for i in 3:
		var q=C.off(p,yaw,(i-1)*7.-3.,11.4)
		var h=Kit.hard(b,q,yaw)
		if i==1:continue
		for k in 3:h.box(Vector3((k-1)*1.7,.7,0),Vector3(1.6,1.2,.03),"7f8f6a" if k%2 else "8b9a74",Vector3(.12*sin(k*3.),0,.05))
		h.rod(Vector3(-2.6,1.35,0),Vector3(2.6,1.35,0),.03,Kit.STEEL,1.,4)
		b.low(q,yaw,Vector2(2.6,.12))

# Mast and cab still stand. The jib has broken at the root and hangs across the
# whole yard, its hook block in the mud.
static func crane(b):
	var yaw=C.T()
	var p=C.at(75,51)
	var tint="b8902f"
	var g=Kit.hard(b,p,yaw)
	g.box(Vector3(0,.35,0),Vector3(4.4,.7,4.4),"8b8a84")
	P.truss(g,Vector3(0,.6,0),Vector3(0,16.6,0),1.8,12,tint,.085)
	P.ladder(g,Vector3(0,.8,1.),Vector3(0,16.,1.),.5,30,"6f6a58")
	g.box(Vector3(0,17.,0),Vector3(2.4,.8,2.4),"5b5f5e")
	g.box(Vector3(1.6,17.9,.9),Vector3(1.4,1.8,1.4),"9aa1a0")
	g.box(Vector3(1.9,18.,1.62),Vector3(.9,1.1,.05),Kit.GLASS[0])
	P.truss(g,Vector3(0,17.4,0),Vector3(0,21.4,0),1.4,4,tint,.07,.2)
	# Counter jib with its weights.
	P.truss(g,Vector3(0,17.6,0),Vector3(-9.,17.2,-3.),1.2,7,tint,.06)
	for k in 3:g.box(Vector3(-6.8-k*.9,16.3,-2.3-k*.3),Vector3(.75,2.2,1.8),"85847d",Vector3(0,-.32,0))
	g.rod(Vector3(0,21.2,0),Vector3(-8.,17.8,-2.7),.05,"4a4a48",1.,4)
	# The jib: down from the root, kinked, and flat on the ground beyond.
	var knee=Vector3(9.,6.4,8.4)
	var foot=Vector3(16.6,.5,14.6)
	var tip=Vector3(31.,.5,19.6)
	P.truss(g,Vector3(1.,16.6,.8),knee,1.3,9,tint,.065)
	P.truss(g,knee,foot,1.3,6,tint,.065)
	P.truss(g,foot,tip,1.2,8,tint,.06,.7)
	g.rod(Vector3(0,21.2,0),knee+Vector3(-2.,2.4,-1.8),.04,"4a4a48",1.,4)
	b.wall(p,yaw,Vector2(2.2,2.2))
	# On the ground it blocks the way, except where it has been cut through.
	for u in [.12,.3,.72,.9]:
		var q=foot.lerp(tip,u)
		b.low(C.off(p,yaw,q.x,q.z),yaw-atan2(tip.z-foot.z,tip.x-foot.x),Vector2(1.3,.6))
	for v in [[16.,14.],[31.4,19.8]]:C.rubble(b,C.off(p,yaw,v[0],v[1]),1.3,7,"8b8982")
	# Aircraft lights: the only thing on the mast that still works.
	var l=C.glow(p,yaw)
	for v in [Vector3(0,21.6,0),Vector3(-9.2,17.6,-3.)]:l.solid(v,Vector3(.34,.4,.34),RED,.7,Vector3.ZERO,8)
