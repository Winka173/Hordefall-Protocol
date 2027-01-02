extends RefCounted
# Boundaries, paved ground and vehicles that several planned regions share.
# `b` is the builder in area_build.gd. Bays are drawn once and copied.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const GREY=["8b8679","827d71","938e80"]
const STONE=["8d8578","7c7569","a0978a","6f695e"]
const PAINT="b9b4a4"
const AMBER="b08c3a"

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])

static func lay(b,key,draw,p,yaw,into="hard"):
	key="plot "+key
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw,b.area.height(p))

static func words(b,text,p3,yaw,size=.011,tint="d8d2bd"):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	label.font_size=72
	label.pixel_size=size
	label.modulate=Color(tint)
	label.text=text
	label.rotation.y=yaw
	label.position=p3

# ---- boundaries ------------------------------------------------------------
# One bay is 2.5 metres wide. n%4==3 is the broken one.
static func bay(g,kind,n):
	var bad=n%4==3
	match kind:
		"mesh","wire":
			g.box(Vector3(0,.07,0),Vector3(2.5,.16,.3),GREY[n%3])
			for x in [-1.22,1.22]:g.rod(Vector3(x,0,0),Vector3(x,2.2,0),.05,"7f8682",1.,6)
			g.rod(Vector3(-1.22,2.12,0),Vector3(1.22,1.5 if bad else 2.12,0),.03,"7f8682",1.,4)
			for k in 11:
				var x=k*.23-1.15
				if bad and k in [4,5,6,7]:continue
				g.box(Vector3(x,1.12,0),Vector3(.018,1.95,.012),"8f9692",Vector3(0,0,.05*sin(k*2.)))
			for k in 6:
				if bad:g.box(Vector3(-.75,.35+k*.34,0),Vector3(.8,.018,.012),"8f9692")
				else:g.box(Vector3(0,.3+k*.34,0),Vector3(2.42,.018,.012),"8f9692")
			if bad:g.box(Vector3(.5,.1,.6),Vector3(1.1,.02,1.1),"6d7571",Vector3(.2,.2,0))
			if kind=="wire":
				for x in [-1.22,1.22]:g.rod(Vector3(x,2.2,0),Vector3(x,2.55,.24),.03,"7f8682",1.,4)
				for k in 3:g.rod(Vector3(-1.22,2.28+k*.12,.06+k*.08),Vector3(1.22,2.24+k*.12,.06+k*.08),.014,"6f6a60",1.,3)
			elif n%4==1:g.box(Vector3(.2,1.35,.04),Vector3(.7,.5,.03),AMBER)
		"palisade":
			g.box(Vector3(0,.05,0),Vector3(2.5,.12,.34),GREY[n%3])
			for x in [-1.22]:g.box(Vector3(x,1.1,0),Vector3(.12,2.3,.12),"47565a")
			for y in [.5,1.75]:g.box(Vector3(0,y,-.05),Vector3(2.5,.08,.05),"47565a")
			for k in 9:
				if bad and k in [4,5,6]:continue
				var tilt=.25 if bad and k==7 else 0.
				g.box(Vector3(k*.27-1.08,1.13,.02),Vector3(.15,2.1,.03),["5d7074","566a6e"][k%2],Vector3(0,0,tilt))
				g.solid(Vector3(k*.27-1.08+(-.5 if tilt else 0.),2.26,.02),Vector3(.15,.22,.04),"5d7074",.05,Vector3(0,0,tilt),4)
		"rail":
			# Brick foot with stone coping and iron bars.
			g.box(Vector3(0,.3,0),Vector3(2.5,.6,.34),"7a4c3e")
			for y in [.14,.3,.46]:g.box(Vector3(0,y,0),Vector3(2.505,.025,.35),"66403a")
			g.box(Vector3(0,.64,0),Vector3(2.52,.1,.44),"a39d8d")
			g.box(Vector3(-1.2,.8,0),Vector3(.4,1.6,.42),"7a4c3e")
			g.box(Vector3(-1.2,1.64,0),Vector3(.5,.12,.52),"a39d8d")
			if not bad:g.box(Vector3(.1,1.3,0),Vector3(2.2,.05,.05),"2b3234")
			for k in 8:
				if bad and k%3:continue
				g.box(Vector3(k*.27-.85,1.02,0),Vector3(.04,.72,.04),"2b3234",Vector3(0,0,.3 if bad else 0.))
		"brick":
			g.box(Vector3(0,.42 if not bad else .25,0),Vector3(2.5,.84 if not bad else .5,.32),"84584a")
			for y in ([.18,.36,.54,.72] if not bad else [.16,.32]):g.box(Vector3(0,y,0),Vector3(2.505,.022,.33),"6d463c")
			if not bad:g.box(Vector3(0,.88,0),Vector3(2.52,.1,.42),"a39d8d")
			else:
				for k in 5:g.box(Vector3(k*.4-.8,.56+.05*sin(k*3.),0),Vector3(.3,.16,.28),"7a4c3e",Vector3(0,.3*sin(k*2.),.1))
				for k in 5:g.box(Vector3(k*.45-.9,.08,.4+.2*sin(k*2.)),Vector3(.26,.14,.18),"84584a",Vector3(0,k,0))
		"stone":
			for k in 12:
				var row=k/6
				if bad and row and k%6 in [2,3]:continue
				P.rock(g,Vector3((k%6)*.43-1.06+.2*row,.12+.4*row,.03*sin(k*2.)),Vector3(.56,.5,.52),STONE[(k*3+n)%4],k*1.7+n)
			for k in 4:
				if bad and k==2:P.rock(g,Vector3(.1,.05,.6),Vector3(.6,.36,.5),STONE[1],2.)
				else:g.box(Vector3(k*.62-.93,.86,0),Vector3(.6,.13,.56),STONE[(k+n)%4],Vector3(.04*sin(k*3.),.05,.05*sin(k*2.+n)))
		"hoard":
			for x in [-1.2,.02]:g.box(Vector3(x,1.1,-.1),Vector3(.1,2.3,.1),"6b563f")
			for k in 2:
				if bad and k:
					g.box(Vector3(.65,.12,.9),Vector3(1.2,.05,2.),"4e6a72",Vector3(.06,.2,0))
					continue
				g.box(Vector3(k*1.24-.62,1.1,0),Vector3(1.21,2.1,.05),["4e6a72","557078","48626a"][(k+n)%3])
				g.box(Vector3(k*1.24-.62,.42,.03),Vector3(1.21,.18,.02),"b9ae90")
			if n%4==1:
				g.box(Vector3(-.55,1.35,.04),Vector3(.8,.55,.02),"cfc7ad")
				g.box(Vector3(-.55,1.45,.055),Vector3(.6,.12,.01),"8a3f30")
		"pen":
			for x in [-1.2]:g.rod(Vector3(x,0,0),Vector3(x,1.6,0),.075,"6a5d50",1.,7)
			for k in 5:
				if bad and k in [2,3]:continue
				g.rod(Vector3(-1.25,.3+k*.29,0),Vector3(1.25,.3+k*.29+(-.2 if bad and k==4 else 0.),0),.035,["7e7a70","8a6a50"][k%2],1.,5)
		"kerb":
			g.box(Vector3(0,.07,0),Vector3(2.48,.16,.24),["9a9588","8d887b","a29d8f"][n%3],Vector3(0,0,.01*sin(n)))
		"bollard":
			for x in [-.6,.65]:
				g.rod(Vector3(x,0,0),Vector3(x+(.3 if bad else 0.),.85,0),.11,"4f5a5c",1.,9)
				g.rod(Vector3(x+(.2 if bad else 0.),.6,0),Vector3(x+(.24 if bad else 0.),.72,0),.117,"cfc7ad",1.,9)

const TALL={"hoard":.08,"brick":.18}
# Along points. Gaps: [[metres along, width]...]. Roads and doors stay open.
static func fence(b,kind,points,gaps=[],away=.5):
	var run=0.
	for i in points.size()-1:
		var a=Vector2(points[i][0],points[i][1])
		var c=Vector2(points[i+1][0],points[i+1][1])
		var span=a.distance_to(c)
		var n=maxi(1,roundi(span/2.5))
		var yaw=-(c-a).angle()
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			var x=run+(k+.5)*span/n
			if gaps.any(func(v):return absf(x-v[0])<v[1]*.5+.9) or not b.area.inside(p):continue
			if b.area.road_gap(p)<away or not b.open(p,[.95,.12],yaw,.02):continue
			var v=(k*7+i*3)%4
			if v==3 and (k*5+i)%3:v=k%3
			lay(b,"%s %d"%[kind,v],func(g):bay(g,kind,v),p,yaw,"stock" if kind=="stone" else ("shells" if kind in ["brick","hoard"] else "hard"))
			if kind=="kerb":continue
			# The broken bay lets one through: it only blocks half its width.
			var half=1.25 if v!=3 or kind in ["pen","stone","brick","rail"] else .6
			var q=p if half>1. else off(p,yaw,-.62,0)
			if kind=="hoard":b.wall(q,yaw,Vector2(half,.1))
			else:b.low(q,yaw,Vector2(half,.17))
		for v in gaps:
			if v[0]>=run and v[0]<run+span:b.keep(a+(c-a)/span*(v[0]-run),Vector2(v[1]*.5+.6,2.2),yaw)
		run+=span

# Leaves of a gate standing open beside a gap at p, seen along the fence.
static func leaves(b,p,yaw,wide,kind="mesh"):
	for s in [-1,1]:
		var hinge=off(p,yaw,s*(wide*.5+.35),0)
		at(b,hinge).rod(Vector3.ZERO,Vector3(0,2.5,0),.13,"5f6a6a",1.,8)
		b.low(hinge,yaw,Vector2(.18,.18))
		var turn=yaw+s*(1.25+.2*sin(p.x))
		var q=hinge+Vector2(cos(turn),-sin(turn))*-s*1.3
		if b.open(q,[1.1,.1],turn,.02):
			lay(b,kind+" 0",func(g):bay(g,kind,0),q,turn,"stock" if kind=="stone" else "hard")
			b.low(q,turn,Vector2(1.2,.12))

# Hut with a window band beside a gate.
static func booth(b,p,yaw):
	if not b.open(p,[1.2,1.2],yaw,.2):return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.1,0),Vector3(2.7,.22,2.7),"8b8679")
	g.box(Vector3(0,.7,0),Vector3(2.1,1.1,2.1),"6f8086")
	g.box(Vector3(0,1.6,0),Vector3(2.,.75,2.),"26333a")
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*1.,1.6,z*1.),Vector3(.14,.8,.14),"8b9696")
	g.box(Vector3(0,2.1,.2),Vector3(2.7,.2,2.9),"b3ada0")
	g.box(Vector3(.5,2.32,-.3),Vector3(.8,.3,.6),"7f8682")
	b.wall(p,yaw,Vector2(1.1,1.1))

# ---- paint on hard ground --------------------------------------------------
static func bays(b,p,yaw,n,wide=2.9,long=5.4,tint=PAINT):
	var g=at(b,p,yaw)
	for k in n+1:
		var x=(k-n*.5)*wide
		g.box(Vector3(x,.03,0),Vector3(.11,.03,long),Color(tint).darkened(.12*absf(sin(k*2.3+p.x))))
	g.box(Vector3(0,.03,-long*.5),Vector3(n*wide,.03,.11),tint)
	for k in n:
		if (k*5+int(absf(p.x)))%3==0:P.stain(at(b,off(p,yaw,(k+.5-n*.5)*wide,.4),yaw),Vector3(0,.004,0),Vector2(1.7,1.2),"38373a",k)

static func arrow(b,p,yaw,tint=PAINT):
	var g=at(b,p,yaw)
	g.box(Vector3(0,.03,-.5),Vector3(.2,.03,2.),tint)
	for s in [-1,1]:g.box(Vector3(s*.3,.03,.55),Vector3(.2,.03,1.),tint,Vector3(0,-s*.7,0))

static func hatch(b,p,yaw,half,tint=AMBER):
	var g=at(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*half.x,.03,0),Vector3(.14,.03,half.y*2.),tint)
		g.box(Vector3(0,.03,s*half.y),Vector3(half.x*2.,.03,.14),tint)
	var n=int(half.x*2./1.1)
	for k in n:
		var x=(k+.5)/n*half.x*2.-half.x
		var room=minf(half.y,half.x-absf(x)+.2)
		g.box(Vector3(x,.03,0),Vector3(.13,.03,room*2.4),Color(tint).darkened(.1*(k%3)),Vector3(0,.6,0))

static func zebra(b,p,yaw,wide,long=3.):
	var g=at(b,p,yaw)
	for k in int(wide/.95):g.box(Vector3(k*.95-wide*.5+.5,.03,0),Vector3(.5,.03,long),Color(PAINT).darkened(.09*(k%3)))

static func cover(b,p,n=0):
	var g=at(b,p,n)
	if n%2:
		g.box(Vector3(0,.03,0),Vector3(1.1,.05,.6),"3b4042")
		for k in 6:g.box(Vector3(k*.17-.42,.06,0),Vector3(.06,.02,.5),"6c7272")
	else:
		g.rod(Vector3(0,.01,0),Vector3(0,.05,0),.44,"4c5152",1.,14)
		P.ring(g,Vector3(0,.05,0),.42,.03,"6c7272",14)

# ---- vehicles --------------------------------------------------------------
# A long bus. It is drawn along x with its nose to the right.
static func bus(g,n,tint="b08a2f"):
	var c=Color(tint)
	g.box(Vector3(0,1.62,0),Vector3(9.4,1.9,2.4),c)
	g.box(Vector3(0,2.66,0),Vector3(9.2,.2,2.2),c.lightened(.12))
	g.box(Vector3(5.1,1.15,0),Vector3(1.2,1.,2.),c.darkened(.05))
	g.box(Vector3(5.72,1.02,0),Vector3(.1,.6,1.5),"3a3c3b")
	g.box(Vector3(0,.72,0),Vector3(10.6,.22,2.46),"33342f")
	for y in [1.1,1.42]:g.box(Vector3(0,y,0),Vector3(9.42,.07,2.45),"2c2d2b")
	for s in [-1,1]:
		for k in 8:g.box(Vector3(k*1.08-3.9,2.05,s*1.21),Vector3(.86,.66,.04),"26333a" if (k+n)%3 else "7f8f90")
		for x in [-3.,3.7]:P.wheel(g,Vector3(x,.5,s*1.1),.5,.32,"8a8d86",.12 if n%2 and x<0. else 0.)
	g.box(Vector3(4.72,2.1,0),Vector3(.05,.8,2.),"26333a")
	g.box(Vector3(-4.72,1.7,0),Vector3(.05,1.5,.9),"26333a")
	for k in 3:g.box(Vector3(k*2.6-2.6,2.8,0),Vector3(.8,.12,.8),c.darkened(.2))
	P.flakes(g,Vector3(-1.,1.5,1.23),Vector2(5.,1.),12,P.RUST,Vector3(PI*.5,0,0),.24)
	for k in 4:P.grime(g,Vector3(-4.4+k*2.4,2.5,1.24),Vector3(-3.2+k*2.4,2.5,1.24),.9,4)

static func coach(b,p,yaw,n=0,tint="b08a2f"):
	if not b.open(p,[5.2,1.2],yaw,.05):
		b.missed.append(["coach",p])
		return
	lay(b,"bus %s %d"%[tint,n%2],func(g):bus(g,n%2,tint),p,yaw)
	b.wall(p,yaw,Vector2(5.5,1.25))

# ---- small groups ----------------------------------------------------------
static func shroud(b,p,yaw,rows,cols,gap=Vector2(1.5,2.7)):
	# Rows of the wrapped dead, some places never filled.
	for j in rows:
		for i in cols:
			if (i*7+j*5)%6==5:continue
			var q=off(p,yaw,(i-(cols-1)*.5)*gap.x,(j-(rows-1)*.5)*gap.y)
			lay(b,"shroud %d"%((i+j)%3),func(g):corpse(g,(i+j)%3),q,yaw+.08*sin(i*3.+j))
static func corpse(g,n):
	var c=["b5ae9c","a49d8c","5d6b5a"][n]
	g.solid(Vector3(0,.2,0),Vector3(.62,.4,1.9),c,.55,Vector3.ZERO,8)
	g.solid(Vector3(0,.27,-.72),Vector3(.44,.36,.4),c,.6,Vector3.ZERO,7)
	for z in [-.3,.4]:g.box(Vector3(0,.24,z),Vector3(.66,.34,.05),"5c5343")
	if n==1:g.solid(Vector3(.1,.36,.1),Vector3(.3,.12,.34),"5a2a22",.5,Vector3.ZERO,7)

static func cot(b,p,yaw,n=0):
	if b.open(p,[.5,1.],yaw,.1):
		lay(b,"cot %d"%(n%3),func(g):cot_(g,n%3),p,yaw)
		b.low(p,yaw,Vector2(.45,.95))
static func cot_(g,n):
	for x in [-.4,.4]:
		g.box(Vector3(x,.42,0),Vector3(.05,.05,1.9),"8d9693")
		for z in [-.85,0.,.85]:g.box(Vector3(x,.21,z),Vector3(.04,.42,.04),"8d9693")
	g.box(Vector3(0,.46,0),Vector3(.78,.07,1.86),["6e7d5a","a8a08a","5f7077"][n])
	if n!=1:g.box(Vector3(0,.54,-.7),Vector3(.55,.13,.34),"cfc8b6")
	if n:g.solid(Vector3(.06,.55,.3),Vector3(.76,.16,1.),["","8a4a3a","8f8a66"][n],.8,Vector3(0,.1,0),7)

static func strip_light(b,p,yaw):
	# Floodlight mast of a square.
	if not b.open(p,[.3,.3],yaw,.1):return
	var g=at(b,p,yaw)
	g.rod(Vector3.ZERO,Vector3(0,6.4,0),.11,"6f7a7c",.8,7)
	g.box(Vector3(0,6.4,0),Vector3(1.7,.1,.1),"6f7a7c")
	for s in [-1,1]:g.box(Vector3(s*.6,6.35,.2),Vector3(.6,.34,.24),"d9d0b0",Vector3(-.5,0,0))
	b.low(p,yaw,Vector2(.2,.2))
	light(b,"flood",p,yaw)
