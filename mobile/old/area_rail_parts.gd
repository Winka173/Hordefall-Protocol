extends RefCounted
# Set pieces of Line Nine. `b` is the builder in area_build.gd. With a yaw of 0
# local x runs to the right and z towards the camera, metres everywhere. Rolling
# stock lies along local x.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Fill=preload("res://old/area_fill_parts.gd")
const Suburb=preload("res://old/area_suburb_parts.gd")
const Garage=preload("res://old/garage.gd")
const BRICK="7a4a3b"
const BRICKS=["7a4a3b","70443a","845243","6b4a40"]
const GREEN="43594c"
const CREAM="bdb294"
const IRONWORK="4f5f59"
const SOOT="262524"

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Dawn.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Dawn.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func wall(b,p,yaw,x,z,hx,hz):b.wall(off(p,yaw,x,z),yaw,Vector2(hx,hz))
static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])
static func lay(b,key,draw,p,yaw,into="hard"):Fill.lay(b,"rail "+key,draw,p,yaw,into)
static func room(b,p,yaw,x,z,margin,what):return Fill.room(b,p,yaw,x,z,margin,what)
static func sign_(b,text,p3,yaw,size=.011,tint="d8d2bd"):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	label.font_size=72
	label.pixel_size=size
	label.modulate=Color(tint)
	label.text=text
	label.rotation.y=yaw
	label.position=p3

# ---- permanent way -----------------------------------------------------------
static func track(b,r):
	var lane=b.area.Lane.new(r[0])
	var n=int(lane.hi/.84)
	for k in n:
		var x=(k+.5)*.84
		var p=lane.at(x)
		if absf(p.x)>200. or absf(p.y)>190.:continue
		var yaw=lane.yaw(x)
		var road=b.area.road_gap(p)<-.1
		var g=earth(b,p,yaw)
		if k%2==0:
			for s in [-1,1]:g.box(Vector3(.42,.12 if not road else .045,s*.76),Vector3(1.7,.13 if not road else .05,.11),"9a9792" if k%14 else "8a6a50")
		if road:
			# Planks lie level with the rails where a street crosses.
			for z in [-1.25,-.3,.3,1.25]:g.box(Vector3(0,.03,z),Vector3(.8,.05,.5 if absf(z)<1. else .7),["6d5a48","5f4e3f","76634f"][(k+int(z*3.))%3])
			continue
		if k%11!=6:g.box(Vector3(0,.04,0),Vector3(.27,.11,2.5),["594639","4d3d33","614c3c"][k%3],Vector3(0,.05*sin(k*3.7) if k%5==0 else 0.,0))
		if k%3==0:g.solid(Vector3(.3,.03,1.5*(1 if k%2 else -1)),Vector3(.7,.13,.5),"6d655d" if k%4 else "57504a",.6,Vector3(0,k,0),5)
	for e in 2:
		if not r[1+e]:continue
		var x=0. if e==0 else lane.hi
		var p=lane.at(x)
		var yaw=lane.yaw(x)+(0. if e else PI)
		if not b.open(p,[.7,1.2],yaw,.0):continue
		var g=at(b,p,yaw)
		g.box(Vector3(.4,.95,0),Vector3(.34,.44,2.5),"9a4430")
		for s in [-1,1]:
			g.rod(Vector3(.4,1.,s*.8),Vector3(1.7,.05,s*.8),.1,"4b4a46",1.,5)
			g.rod(Vector3(.2,.95,s*.8),Vector3(0,.95,s*.8),.17,"77736a",1.,9)
		g.box(Vector3(.6,.25,0),Vector3(1.,.5,2.2),"6d5a48")
		b.wall(p,yaw,Vector2(.9,1.2))

# Bogie, drawn twice under every long vehicle.
static func bogie(g,x):
	g.box(Vector3(x,.55,0),Vector3(2.7,.34,1.9),"33312f")
	for u in [-.85,.85]:
		for s in [-1,1]:g.solid(Vector3(x+u,.46,s*.78),Vector3(.84,.17,.84),"57524c",1.,Vector3(PI*.5,0,0),12)
	for s in [-1,1]:g.box(Vector3(x,.6,s*.98),Vector3(2.3,.2,.12),"4b4a46")

static func buffers(g,half,y=.98):
	for s in [-1,1]:
		for z in [-.78,.78]:g.rod(Vector3(s*half,y,z),Vector3(s*(half+.42),y,z),.15,"4b4a46",1.35,8)
		g.rod(Vector3(s*half,y-.1,0),Vector3(s*(half+.36),y-.25,0),.05,"33312f",1.,5)

# Passenger carriage in cream and green. Windows out, one door hanging open.
static func carriage(g,n):
	var low=["43594c","6b3f38","3f5563"][n%3]
	var burnt=n%5==4
	if burnt:low="3a302c"
	var top="b5aa8c" if not burnt else "54473d"
	for x in [-5.,5.]:bogie(g,x)
	g.box(Vector3(0,.98,0),Vector3(14.6,.26,2.5),"3b3a38")
	g.box(Vector3(0,1.62,0),Vector3(14.5,1.05,2.6),low)
	g.box(Vector3(0,2.52,0),Vector3(14.4,.8,2.36),"1e2224")
	g.box(Vector3(0,3.05,0),Vector3(14.5,.32,2.6),top)
	g.solid(Vector3(0,3.36,0),Vector3(14.7,.36,2.7),"77746a" if not burnt else "4b413b",.8,Vector3.ZERO,4)
	for s in [-1,1]:
		for k in 11:
			var x=k*1.4-7.
			g.box(Vector3(x,2.52,s*1.24),Vector3(.3 if k%5 else .5,.86,.12),top)
			if k<10 and (k*7+n*3+s)%5<2:g.box(Vector3(x+.7,2.5+.12*((k+n)%2),s*1.23),Vector3(1.05,.62-.24*((k+n)%2),.03),"41565a")
		g.box(Vector3(0,2.12,s*1.32),Vector3(14.4,.07,.05),"c9a95a" if not burnt else "4b413b")
		for x in [-6.3,6.3]:
			g.box(Vector3(x,2.05,s*1.33),Vector3(.86,1.9,.05),low if (n+int(x))%3 else "15181a")
			g.box(Vector3(x,.72,s*1.38),Vector3(.9,.08,.3),"57524c")
		P.grime(g,Vector3(-7.,3.1,s*1.33),Vector3(7.,3.1,s*1.33),.9,18,"4a3b30")
	for x in [-4.6,-1.6,1.4,4.4]:
		g.solid(Vector3(x,3.62,0),Vector3(.7,.26,.5),"5d5b56",.7,Vector3.ZERO,6)
		if (int(x)+n)%2:P.scab(g,Vector3(x+1.2,3.56,.3),1.4,.6,"6f4a34",n)
	g.box(Vector3(5.5,2.2,1.75),Vector3(.06,1.8,.85),low)
	buffers(g,7.3)

# A black tender engine that burned its last coal here.
static func engine(g,_n):
	var black="2f3130"
	var trim="8f3d2c"
	g.box(Vector3(0,1.05,0),Vector3(8.8,.22,2.4),trim)
	g.box(Vector3(-.2,.95,0),Vector3(8.2,.5,1.1),black)
	for x in [-1.9,-.1,1.7]:
		for s in [-1,1]:
			g.solid(Vector3(x,.76,s*.8),Vector3(1.46,.18,1.46),"6d3a2e",1.,Vector3(PI*.5,0,0),16)
			g.solid(Vector3(x,.76,s*.9),Vector3(.5,.06,.5),"8b8678",1.,Vector3(PI*.5,0,0),9)
			P.ring(g,Vector3(x,.76,s*.88),.7,.05,"57524c",16,Vector3.BACK)
	for s in [-1,1]:
		g.solid(Vector3(3.7,.46,s*.78),Vector3(.88,.16,.88),"57524c",1.,Vector3(PI*.5,0,0),12)
		g.box(Vector3(-.1,.72,s*1.02),Vector3(3.9,.12,.08),"8b8678")
		g.rod(Vector3(3.,.85,s*1.05),Vector3(4.1,.85,s*1.05),.32,black,1.,10)
		g.rod(Vector3(1.7,.8,s*1.06),Vector3(3.,.86,s*1.06),.05,"8b8678",1.,5)
		g.box(Vector3(.6,1.35,s*1.12),Vector3(6.2,.1,.5),black)
		g.rod(Vector3(-.6,2.7,s*.92),Vector3(4.,2.7,s*.92),.035,"8b8678",1.,5)
	g.rod(Vector3(-1.2,2.15,0),Vector3(4.2,2.15,0),.86,black,1.,16)
	g.rod(Vector3(4.2,2.15,0),Vector3(4.36,2.15,0),.8,"3b3c3a",.9,16)
	g.rod(Vector3(4.36,2.15,0),Vector3(4.44,2.15,0),.13,"8b8678",1.,8)
	for x in [-.6,.9,2.4,3.6]:g.rod(Vector3(x,2.15,0),Vector3(x+.07,2.15,0),.885,"57524c",1.,16)
	g.solid(Vector3(3.6,3.3,0),Vector3(.62,.8,.62),black,1.22,Vector3.ZERO,12)
	g.solid(Vector3(3.6,3.74,0),Vector3(.86,.1,.86),"57524c",1.,Vector3.ZERO,12)
	g.solid(Vector3(1.8,3.12,0),Vector3(.8,.5,.8),"8a7a45",.6,Vector3.ZERO,12)
	g.solid(Vector3(.3,3.1,0),Vector3(.66,.4,.66),black,.7,Vector3.ZERO,12)
	g.box(Vector3(-2.4,2.3,0),Vector3(2.,2.4,2.5),black)
	g.box(Vector3(-2.2,2.75,0),Vector3(1.2,.8,2.56),"15181a")
	g.solid(Vector3(-2.6,3.62,0),Vector3(2.6,.26,2.7),"3b3c3a",.86,Vector3.ZERO,4)
	for s in [-1,1]:g.box(Vector3(-2.5,1.7,s*1.27),Vector3(1.,.5,.02),"b0a589")
	g.box(Vector3(4.5,.6,0),Vector3(.3,.3,2.3),trim)
	g.solid(Vector3(4.6,1.4,0),Vector3(.3,.34,.34),"d9c27a",1.,Vector3(0,0,PI*.5),9)
	P.scab(g,Vector3(1.2,3.03,.2),1.5,.4,"6f4a34",2)
	buffers(g,4.4)

static func tender(g,n):
	for x in [-1.4,1.4]:
		for s in [-1,1]:g.solid(Vector3(x,.5,s*.78),Vector3(.95,.17,.95),"57524c",1.,Vector3(PI*.5,0,0),12)
	g.box(Vector3(0,1.,0),Vector3(5.,.3,2.4),"8f3d2c")
	for s in [-1,1]:g.box(Vector3(0,1.85,s*1.2),Vector3(5.,1.5,.12),"2f3130")
	for x in [-2.45,2.45]:g.box(Vector3(x,1.75,0),Vector3(.12,1.3,2.4),"2f3130")
	for k in 8:g.solid(Vector3(k*.6-2.1,2.15+.1*sin(k*2.),sin(k*2.)*.4),Vector3(1.3,.9,1.8),"232221" if k%2 else "2f2d2b",.5,Vector3(0,k+n,0),7)
	buffers(g,2.5)

# A yellow and green shunter with a hood and a cab.
static func shunter(g,n):
	var coat=["a07a32","4f6a52","7a4438"][n%3]
	bogie(g,-1.8)
	bogie(g,1.8)
	g.box(Vector3(0,1.02,0),Vector3(7.4,.3,2.5),"33312f")
	g.box(Vector3(1.2,1.95,0),Vector3(4.4,1.6,1.6),coat)
	g.box(Vector3(1.2,2.8,0),Vector3(4.3,.16,1.5),"57524c")
	for k in 6:
		for s in [-1,1]:g.box(Vector3(-.4+k*.6,1.95,s*.82),Vector3(.4,1.1,.05),Color(coat).darkened(.25))
	g.box(Vector3(-2.2,2.4,0),Vector3(1.9,2.6,2.4),coat)
	g.box(Vector3(-2.2,2.95,0),Vector3(1.96,.8,2.46),"20282b")
	for x in [-3.1,-1.3]:
		for z in [-1.16,1.16]:g.box(Vector3(x,2.95,z),Vector3(.16,.86,.14),coat)
	g.box(Vector3(-2.2,3.78,0),Vector3(2.3,.16,2.7),"57524c")
	P.hazard(g,Vector3(3.44,1.7,0),1.5,.7,5,P.WARN,P.IRON,Vector3(0,PI*.5,0))
	P.hazard(g,Vector3(0,1.02,1.27),7.,.26,15)
	g.rod(Vector3(.4,2.9,0),Vector3(.4,3.5,0),.14,SOOT,1.,8)
	for s in [-1,1]:
		for k in 4:g.rod(Vector3(-.8+k*1.4,1.2,s*1.15),Vector3(-.8+k*1.4,2.,s*1.15),.03,"c9a23f",1.,4)
		g.rod(Vector3(-.8,2.,s*1.15),Vector3(3.4,2.,s*1.15),.035,"c9a23f",1.,4)
	buffers(g,3.7)

# Flat wagon with a box or steel on it, and a hopper of ore.
static func flat(g,n):
	for x in [-3.,3.]:bogie(g,x)
	g.box(Vector3(0,.98,0),Vector3(8.8,.28,2.5),"4b4136")
	for k in 11:g.box(Vector3(k*.8-4.,1.14,0),Vector3(.74,.06,2.4),"6d5a48" if k%3 else "5f4e3f")
	if n%2:preload("res://old/street_props.gd").container(g,["3f6a78","8c4a33","6a5a45"][n%3],Vector3(.2,1.15,0),.02)
	else:
		for k in 7:g.rod(Vector3(-3.9+.2*(k%3),1.4+.36*(k/4),(k%4-1.5)*.5+.2*(k/4)),Vector3(3.7+.2*(k%2),1.4+.36*(k/4),(k%4-1.5)*.5+.2*(k/4)),.18,"7a5340" if k%2 else "6b6a62",1.,9)
		for x in [-2.8,2.8]:
			for z in [-1.15,1.15]:g.box(Vector3(x,1.7,z),Vector3(.14,1.2,.12),"4b4a46")
	buffers(g,4.4)

static func hopper(g,n):
	for x in [-3.,3.]:bogie(g,x)
	g.box(Vector3(0,.98,0),Vector3(8.8,.2,1.9),"3b3a38")
	var coat=["7a5a44","5b6562"][n%2]
	g.solid(Vector3(0,2.,0),Vector3(6.2,1.8,1.7),coat,1.42,Vector3.ZERO,4)
	for s in [-1,1]:
		for k in 6:g.box(Vector3(k*1.4-3.5,2.15,s*1.1),Vector3(.12,1.6,.12),Color(coat).darkened(.2),Vector3(s*.2,0,0))
		P.grime(g,Vector3(-4.,2.85,s*1.24),Vector3(4.,2.85,s*1.24),.8,12,P.RUST)
	for k in 9:g.solid(Vector3(k*.9-3.6,2.85,.2*sin(k*2.)),Vector3(1.6,.6,1.7),"5b4438" if k%2 else "6b4f40",.45,Vector3(0,k,0),7)
	buffers(g,4.4)

const LONG={"carriage":7.4,"engine":4.7,"tender":2.6,"shunter":3.8,"flat":4.5,"hopper":4.5}
static func draw(g,kind,n):
	match kind:
		"carriage":carriage(g,n)
		"engine":engine(g,n)
		"tender":tender(g,n)
		"shunter":shunter(g,n)
		"flat":flat(g,n)
		"hopper":hopper(g,n)
static func stock(b,kind,p,yaw,n):
	if kind is int:return Base.wagon(b,p,yaw,kind)
	var half=LONG[kind]
	if not room(b,p,yaw,half,1.4,.1,kind):return
	lay(b,"%s %d"%[kind,n],func(g):draw(g,kind,n),p,yaw)
	b.wall(p,yaw,Vector2(half+.2,1.32))

# ---- crossings and signals ------------------------------------------------------
# Half barriers, crossbucks and lamps on both sides of the rails.
static func crossing(b,road,p,wide):
	var near=b.area.near_road(p)
	for r in b.area.roads:
		if r.name==road:
			var l=b.area.Lane.new(r.points)
			var x=l.find(p)
			near={"p":l.at(x),"dir":l.dir(x),"half":r.half}
	var k=0
	for s in [-1,1]:
		k+=1
		var q=near.p+near.dir*s*wide+near.dir.orthogonal()*-s*(near.half+.9)
		var yaw=-near.dir.orthogonal().angle()+(PI if s<0 else 0.)
		if not b.open(q,[.4,.4],yaw,.1):continue
		var g=at(b,q,yaw)
		g.box(Vector3(0,.5,0),Vector3(.6,1.,.6),"5d635f")
		g.rod(Vector3(0,.2,0),Vector3(0,3.4,0),.08,"8b8678",1.,6)
		for t in [-.7,.7]:g.box(Vector3(0,3.1,.1),Vector3(1.7,.2,.05),"cfc6ac" if t>0 else "8f3d2c",Vector3(0,0,t))
		g.box(Vector3(0,2.2,.1),Vector3(.9,.36,.12),SOOT)
		for u in [-.26,.26]:g.rod(Vector3(u,2.2,.16),Vector3(u,2.2,.2),.13,"d8452f" if u*s>0 else "4f2622",1.,10)
		# One arm stands up, the other was driven through.
		if s<0:
			for j in 7:g.rod(Vector3(.1+j*.22,1.1+j*.82,0),Vector3(.32+j*.22,1.92+j*.82,0),.07,"9a4430" if j%2 else "d8cfb6",1.,5)
		else:
			for j in 3:g.rod(Vector3(.1+j*.8,1.1-.05*j,0),Vector3(.9+j*.8,1.05-.05*j,.1*j),.07,"9a4430" if j%2 else "d8cfb6",1.,5)
			g.rod(Vector3(3.,.1,1.6),Vector3(5.2,.1,2.4),.07,"d8cfb6",1.,5)
			g.rod(Vector3(3.6,.12,1.82),Vector3(4.4,.12,2.1),.074,"9a4430",1.,5)
		b.wall(q,yaw,Vector2(.4,.4))
		light(b,"flood",off(q,yaw,0,.4),yaw)

# Steel bridge with signal heads over the fan of the yard.
static func bridge(b,a,c,legs):
	var way=a.direction_to(c)
	var span=a.distance_to(c)
	var yaw=-way.angle()
	for u in legs:
		var q=a+way*span*u
		if not b.open(q,[.6,.6],yaw,.0):
			b.missed.append(["leg",q.round()])
			continue
		var g=at(b,q,yaw)
		g.box(Vector3(0,.2,0),Vector3(1.1,.4,1.1),"77736a")
		for x in [-.3,.3]:
			for z in [-.3,.3]:g.rod(Vector3(x,.3,z),Vector3(x,6.2,z),.07,IRONWORK,1.,5)
		for k in 6:
			for s in [-1,1]:g.rod(Vector3(-.3*s,.5+k*.95,.3),Vector3(.3*s,1.45+k*.95,.3),.03,IRONWORK,1.,4)
		b.wall(q,yaw,Vector2(.5,.5))
	var mid=(a+c)*.5
	var g=at(b,mid,yaw)
	for z in [-.35,.35]:P.truss(g,Vector3(-span*.5-.6,6.4,z),Vector3(span*.5+.6,6.4,z),.6,int(span/1.3),IRONWORK,.05)
	for k in int(span/1.):g.box(Vector3(k-span*.5+.5,6.75,0),Vector3(.94,.05,.8),"5d5b56")
	for k in int(span/5.4):
		var x=k*5.4-span*.5+2.7
		g.rod(Vector3(x,6.6,.5),Vector3(x,8.4,.5),.07,"8b8678",1.,6)
		g.solid(Vector3(x,7.9,.62),Vector3(.62,1.5,.1),SOOT,1.,Vector3.ZERO,8)
		for j in 3:
			g.rod(Vector3(x,8.35-j*.42,.68),Vector3(x,8.35-j*.42,.76),.14,["d8452f","6b5a2c","2c4430"][j] if (k*3)%4!=1 else ["4f2622","dca33a","2c4430"][j],1.,10)
			P.ring(g,Vector3(x,8.35-j*.42,.84),.16,.03,"232226",8,Vector3.BACK,0.,PI)

# Lattice post with a red arm.
static func semaphore(b,p,yaw,up):
	if not b.open(p,[.4,.4],yaw,.1):return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.15,0),Vector3(.9,.3,.9),"77736a")
	P.truss(g,Vector3(0,.2,0),Vector3(0,6.6,0),.36,9,"b0a589",.03,.8)
	P.ladder(g,Vector3(0,.3,-.4),Vector3(0,6.2,-.3),.3,16)
	g.box(Vector3(.85,6.3-.45*float(up<1),.12),Vector3(1.6,.34,.06),"9a3a2a",Vector3(0,0,-.5 if up<1 else 0.))
	g.box(Vector3(1.3,6.3-.7*float(up<1),.16),Vector3(.16,.34,.02),"d8cfb6",Vector3(0,0,-.5 if up<1 else 0.))
	g.solid(Vector3(-.25,6.2,.12),Vector3(.3,.34,.2),"d8452f",.9)
	g.solid(Vector3(0,6.9,0),Vector3(.26,.5,.26),"8f3d2c",.1,Vector3.ZERO,6)
	b.wall(p,yaw,Vector2(.3,.3))

# The box on stilts from which the whole yard was worked.
static func cabin(b,p,yaw):
	if not room(b,p,yaw,3.3,2.,.1,"cabin"):return
	var g=wood(b,p,yaw)
	g.box(Vector3(0,1.3,0),Vector3(6.,2.6,3.4),BRICK)
	for y in [.6,1.2,1.8,2.4]:g.box(Vector3(0,y,0),Vector3(6.04,.04,3.44),"5f3b30")
	for x in [-1.8,1.8]:g.box(Vector3(x,1.4,1.72),Vector3(.9,1.1,.04),"20282b")
	g.box(Vector3(0,2.72,0),Vector3(6.6,.2,4.),"6d6a64")
	g.box(Vector3(0,3.2,0),Vector3(6.1,.8,3.5),CREAM)
	g.box(Vector3(0,3.95,0),Vector3(5.9,.9,3.3),"1f2527")
	for x in 8:
		for s in [-1,1]:
			g.box(Vector3(x*.86-3.01,3.95,s*1.72),Vector3(.1,.95,.08),CREAM)
			if (x*3+int(s))%4==0:g.box(Vector3(x*.86-2.6,3.95,s*1.7),Vector3(.74,.8,.03),"4f6a70")
	for s in [-1,1]:
		for j in 3:g.box(Vector3(0,4.95-j*.02,s*(1.55-j*.6)-s*.1),Vector3(6.9,.1,.75),Color(["5b5f62","53575a","63676a"][j]).lightened(.02*j),Vector3(s*.42,0,0))
	g.box(Vector3(0,5.25,0),Vector3(7.,.14,.3),"44474a")
	g=at(b,p,yaw)
	for k in 9:g.box(Vector3(3.6+k*.24,2.6-k*.29,-.9),Vector3(.3,.07,1.),"6d5a48")
	g.rod(Vector3(3.5,3.6,-.4),Vector3(5.8,.9,-.4),.04,"c9a23f",1.,4)
	g.box(Vector3(0,2.95,2.05),Vector3(3.4,.5,.08),"43594c")
	b.wall(p,yaw,Vector2(3.1,1.8))
	b.wall(off(p,yaw,4.5,-.9),yaw,Vector2(1.2,.5))
	sign_(b,"LINE NINE YARD",Vector3(p.x,2.95,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,2.12),yaw,.006)
	light(b,"flood",off(p,yaw,-2.8,1.8),yaw)

# Portals and wires over the through lines.
static func wires(b,plan,skip):
	var last=null
	for k in 15:
		var s=-120.+k*18.
		var p=plan.on(s)
		var yaw=plan.yaw_at(s)
		var here=s>skip[0] and s<skip[1]
		if absf(p.x)>124.:continue
		var ok=not here
		for z in [-5.6,5.6]:
			if ok and (b.area.road_gap(off(p,yaw,0,z))<.8 or not b.open(off(p,yaw,0,z),[.25,.25],yaw,.1) or not b.area.inside(off(p,yaw,0,z))):ok=false
		var g=at(b,p,yaw)
		if ok:
			for z in [-5.6,5.6]:
				g.box(Vector3(0,.2,z),Vector3(.7,.4,.7),"77736a")
				g.box(Vector3(0,3.3,z),Vector3(.2,6.4,.26),IRONWORK)
				b.wall(off(p,yaw,0,z),yaw,Vector2(.25,.25))
			P.truss(g,Vector3(0,6.5,-5.8),Vector3(0,6.5,5.8),.4,9,IRONWORK,.04)
			for z in [-2.6,2.6]:
				g.rod(Vector3(0,6.4,z),Vector3(0,5.7,z),.04,"8b8678",1.,4)
				g.solid(Vector3(0,6.,z),Vector3(.16,.3,.16),"7a4a3a",.8,Vector3.ZERO,7)
		var tops=[-2.6,2.6].map(func(z):return Vector3(p.x,5.7,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,z))
		if last and not (k in [9,12]):
			g.at()
			for j in 2:
				for i in 4:g.rod(last[j].lerp(tops[j],i*.25)-Vector3(0,.8*i*.25*(1.-i*.25),0),last[j].lerp(tops[j],(i+1)*.25)-Vector3(0,.8*(i+1)*.25*(1.-(i+1)*.25),0),.016,"232226",1.,3)
		last=tops

# ---- station ------------------------------------------------------------------------
static func platform(b,plan,from,to,y,half,name):
	var n=int((to-from)/2.5)
	for k in n:
		var s=from+(k+.5)*2.5
		var p=plan.on(s,y)
		var yaw=plan.yaw_at(s)
		var g=earth(b,p,yaw)
		g.box(Vector3(0,.06,0),Vector3(2.48,.14,half*2.),"8b867a" if k%3 else "7f7a6f")
		for e in [-1,1]:
			g.box(Vector3(0,.14,e*(half-.12)),Vector3(2.48,.03,.24),"cfc6ac")
			if (k*3+e)%7:g.box(Vector3(0,.14,e*(half-.55)),Vector3(2.48,.02,.34),"b1833c")
		if k in [0,n-1]:g.box(Vector3(1.6 if k else -1.6,.02,0),Vector3(.8,.08,half*2.-.6),"77736a")
		if k%3==1:
			# Cast columns with brackets, the glass has gone from the roof.
			g=at(b,p,yaw)
			g.solid(Vector3(0,.3,0),Vector3(.5,.6,.5),GREEN,.8,Vector3.ZERO,8)
			g.rod(Vector3(0,.4,0),Vector3(0,3.6,0),.1,GREEN,.9,8)
			for e in [-1,1]:
				for j in 4:
					var a=j*PI/8.
					g.rod(Vector3(0,2.7+sin(a)*.8,e*(1.-cos(a))*.9),Vector3(0,2.7+sin(a+PI/8.)*.8,e*(1.-cos(a+PI/8.))*.9),.045,GREEN,1.,5)
				g.rod(Vector3(0,3.6,0),Vector3(0,3.9,e*(half+.1)),.06,GREEN,1.,5)
			b.wall(p,yaw,Vector2(.2,.2))
		g=at(b,p,yaw)
		if k>0 and k<n-1:
			for e in [-1,1]:g.box(Vector3(0,3.92,e*(half+.1)),Vector3(2.5,.12,.12),GREEN)
			g.box(Vector3(0,3.6,0),Vector3(2.5,.14,.12),GREEN)
			for j in 3:g.rod(Vector3(j*.83-.83,3.62,-half),Vector3(j*.83-.83,3.62,half),.025,GREEN,1.,3)
			# Valance boards hang on along the edge.
			for j in 5:
				if (k*5+j)%7>1:g.box(Vector3(j*.5-1.,3.74,half+.18),Vector3(.44,.34+.08*(j%2),.04),CREAM if j%2 else GREEN)
			if (k*7)%5<2:g.box(Vector3(.3,3.86,-half*.62),Vector3(1.6,.04,half*.7),"5f7c78",Vector3(-.12,0,.04*sin(k)))
		match k%6:
			0:
				if b.open(p,[1.1,.4],yaw,.3):
					g.box(Vector3(0,.6,0),Vector3(2.,.09,.5),"6d5a48")
					g.box(Vector3(0,.95,0),Vector3(2.,.4,.06),"6d5a48")
					for x in [-.8,.8]:g.box(Vector3(x,.35,0),Vector3(.09,.5,.5),GREEN)
					b.low(p,yaw,Vector2(1.,.3))
			2:P.suitcase(g,Vector3(.4,.14,.5),"7b4f38",Vector3(0,k,0))
			3:
				P.bag(g,Vector3(-.5,.14,-.6),"5f6b52",k)
				P.suitcase(g,Vector3(.2,.14,-.9),"5b6b74",Vector3(1.4,k,0))
			5:
				g.solid(Vector3(.2,.6,.0),Vector3(.62,.95,.62),"4f5f59",1.05,Vector3.ZERO,9)
				b.wall(off(p,yaw,.2,0),yaw,Vector2(.3,.3))
	# Name boards at both ends.
	for s in [from+6.,to-6.]:
		var p=plan.on(s,y)
		var yaw=plan.yaw_at(s)
		if not b.open(p,[1.6,.2],yaw,.05):continue
		var g=at(b,p,yaw)
		for x in [-1.5,1.5]:g.rod(Vector3(x,.1,0),Vector3(x,2.2,0),.06,GREEN,1.,6)
		g.box(Vector3(0,1.7,0),Vector3(3.3,.8,.1),GREEN)
		g.box(Vector3(0,1.7,.06),Vector3(3.1,.62,.02),"b5ab8c")
		sign_(b,name,Vector3(p.x,1.7,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.09),yaw,.0082,"3b3a33")
		b.low(p,yaw,Vector2(1.6,.14))

# Booking hall: tiled floor, ticket windows, a board that stopped mid-turn and
# the clock over the entrance. Doors lead through from the square to the trains.
static func station(b,p,yaw,half):
	b.own(p)
	var nx=int(half.x)
	var ny=int(half.y)
	for i in nx:
		for j in ny:
			if (i*7+j*5)%17==3:continue
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			var g=earth(b,q,yaw)
			for u in 2:
				for v in 2:g.box(Vector3((u-.5)*half.x/nx,.02,(v-.5)*half.y/ny),Vector3(half.x/nx-.03,.05,half.y/ny-.03),Color("9c9581" if (i*2+j*2+u+v)%2 else "5f6b60").darkened(.06*((i+j)%3)))
	var tint=Color(BRICK)
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.2,.5,.8],tint,3.6,1.6)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.2,.5,.8],tint,3.6,1.6)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],tint,3.6,1.2)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,3.6,1.2)
	# Stone bands and arches over the rear doors.
	for u in [-.6,0.,.6]:
		var g=wood(b,off(p,yaw,u*half.x,-half.y),yaw)
		for k in 9:
			var a=PI*(k+.5)/9.
			g.box(Vector3(cos(a)*1.75,2.2+sin(a)*1.3,0),Vector3(.6,.36,.44),"a59d8a" if k%2 else "8f8878",Vector3(0,0,a+PI*.5))
		for s in [-1,1]:g.box(Vector3(s*1.75,1.1,0),Vector3(.4,2.2,.44),"a59d8a")
	for i in range(1,6):
		if i==3:continue
		var x=(i/3.-1.)*half.x
		for z in [-half.y*.45,half.y*.45]:
			var q=off(p,yaw,x,z)
			var g=at(b,q,yaw)
			g.solid(Vector3(0,.3,0),Vector3(.6,.6,.6),"a59d8a",.8,Vector3.ZERO,8)
			g.rod(Vector3(0,.4,0),Vector3(0,4.6,0),.13,GREEN,.9,9)
			b.wall(q,yaw,Vector2(.25,.25))
		var g=at(b,off(p,yaw,x,0),yaw)
		P.truss(g,Vector3(0,4.7,-half.y),Vector3(0,4.7,half.y*(1. if i%2 else .4)),.7,7,GREEN,.045)
	for k in 7:
		var g=wood(b,off(p,yaw,(k-3)*half.x*.28,-half.y+1.),yaw)
		if k%3!=1:g.box(Vector3(0,5.05,0),Vector3(half.x*.27,.07,1.7),["5f6a66","6b5a48","57605e"][k%3],Vector3(-.2,0,.03*sin(k*2.)))
	# Ticket windows on the left, the board on the right.
	var q=off(p,yaw,-half.x*.45,-half.y+1.1)
	if b.open(q,[1.8,.5],yaw,.4):
		var g=wood(b,q,yaw)
		g.box(Vector3(0,.55,0),Vector3(3.6,1.1,.8),"5b4636")
		g.box(Vector3(0,1.14,.1),Vector3(3.8,.08,1.),"a59d8a")
		g.box(Vector3(0,2.6,-.2),Vector3(3.6,.6,.2),"43594c")
		for x in [-1.75,-.6,.6,1.75]:g.box(Vector3(x,1.75,-.2),Vector3(.1,1.2,.2),"43594c")
		for x in [-1.2,0.,1.2]:
			for k in 4:g.rod(Vector3(x+k*.2-.3,1.2,-.2),Vector3(x+k*.2-.3,2.3,-.2),.015,"c9a95a",1.,4)
		b.wall(q,yaw,Vector2(1.8,.42))
	q=off(p,yaw,half.x*.42,-half.y+.9)
	var g=at(b,q,yaw)
	for x in [-1.7,1.7]:g.rod(Vector3(x,0,0),Vector3(x,3.,0),.07,GREEN,1.,6)
	g.box(Vector3(0,2.5,0),Vector3(3.8,1.7,.22),"232726")
	for j in 5:
		for k in 9:
			if (j*5+k*3)%8==0:continue
			g.box(Vector3(k*.38-1.52,3.1-j*.3,.13),Vector3(.33,.22,.03),"cfc6ac" if (j*3+k*7)%5 else "8a7a45",Vector3(.4 if (j+k)%6==0 else 0.,0,0))
	for x in [-1.7,1.7]:b.wall(off(q,yaw,x,0),yaw,Vector2(.14,.14))
	for v in [[-.2,.2,["bench"]],[.25,-.1,["bench"]],[.62,.35,["bench"]],[-.75,.1,["trolley"]],[.05,.5,["bag"]],[-.4,.5,["bag"]],[.8,-.4,["crates"]]]:b.add(v[2],off(p,yaw,v[0]*half.x,v[1]*half.y),yaw+b.rng.randf_range(-.4,.4),.55)
	# Clock gable: two piers beside the middle door carry it.
	for s in [-1,1]:
		q=off(p,yaw,s*2.4,half.y+.25)
		g=wood(b,q,yaw)
		g.box(Vector3(0,2.1,0),Vector3(.9,4.2,.9),"8a5444")
		g.box(Vector3(0,.4,0),Vector3(1.1,.8,1.1),"a59d8a")
		g.box(Vector3(0,4.2,0),Vector3(1.1,.24,1.1),"a59d8a")
		b.wall(q,yaw,Vector2(.5,.5))
	g=wood(b,off(p,yaw,0,half.y+.25),yaw)
	g.box(Vector3(0,4.8,0),Vector3(5.8,1.,.7),"8a5444")
	g.solid(Vector3(0,6.2,0),Vector3(5.2,1.9,.7),"8a5444",.3,Vector3.ZERO,4)
	g.box(Vector3(0,5.32,0),Vector3(6.1,.16,.9),"a59d8a")
	g.box(Vector3(0,7.2,0),Vector3(1.9,.18,.9),"a59d8a")
	g=at(b,off(p,yaw,0,half.y+.65),yaw)
	g.rod(Vector3(0,6.1,-.05),Vector3(0,6.1,.05),.86,"33302f",1.,18)
	g.rod(Vector3(0,6.1,.04),Vector3(0,6.1,.09),.74,"d9d0b4",1.,18)
	for k in 12:g.box(Vector3(sin(k*TAU/12.)*.62,6.1+cos(k*TAU/12.)*.62,.1),Vector3(.05,.13,.02),SOOT,Vector3(0,0,-k*TAU/12.))
	g.box(Vector3(.2,6.05,.12),Vector3(.5,.07,.02),SOOT,Vector3(0,0,-.3))
	g.box(Vector3(.06,6.32,.12),Vector3(.05,.56,.02),SOOT,Vector3(0,0,-.2))
	var c=off(p,yaw,0,half.y+.66)
	sign_(b,"NINTH STREET",Vector3(c.x,4.8,c.y),yaw,.0095,"e6d3a0")
	for u in [-.6,0.,.6]:
		for s in [-1,1]:b.keep(off(p,yaw,u*half.x,s*(half.y+1.8)),Vector2(1.5,1.6),yaw)
	light(b,"flood",off(p,yaw,-3.4,half.y+1.),yaw)
	light(b,"flood",off(p,yaw,half.x*.7,half.y+.6),yaw)

# ---- roundhouse ------------------------------------------------------------------------
static func roundhouse(b,mid):
	# The pit was boarded over; the bridge stands across it.
	var g=earth(b,mid)
	g.solid(Vector3(0,.02,0),Vector3(15.6,.04,15.6),"4a433d",1.,Vector3.ZERO,24)
	for k in 28:
		var a=k*TAU/28.
		g=earth(b,mid+Vector2.from_angle(a)*8.,-a+PI*.5)
		g.box(Vector3(0,.08,0),Vector3(1.78,.18,.5),"8b8475" if k%3 else "7a7367")
		if k%2:g.solid(Vector3(.2,.05,1.2),Vector3(1.1,.05,.7),"5a5149",.8,Vector3(0,k,0),6)
	for k in 10:
		var a=k*2.4
		g=earth(b,mid+Vector2.from_angle(a)*(1.+k*.6),a)
		g.box(Vector3(0,.05,0),Vector3(2.4,.03,.24),"5f4e3f" if k%2 else "6d5a48")
	var spin=-.42
	g=at(b,mid,spin)
	g.box(Vector3(0,.09,0),Vector3(15.,.1,3.1),"5d5346")
	for k in 17:g.box(Vector3(k*.9-7.2,.15,0),Vector3(.8,.05,2.9),"6d5a48" if k%3 else "7a6650")
	for z in [-.76,.76]:g.box(Vector3(0,.22,z),Vector3(15.,.1,.11),"9a9792")
	for z in [-1.55,1.55]:g.box(Vector3(0,.17,z),Vector3(15.,.24,.14),"b1833c")
	for x in [-3.4,3.4]:
		for z in [-1.55,1.55]:
			g.rod(Vector3(x,.2,z),Vector3(x*.3,4.4,z*.3),.1,IRONWORK,1.,6)
			b.wall(off(mid,spin,x,z),spin,Vector2(.18,.18))
	g.rod(Vector3(-1.2,4.4,0),Vector3(1.2,4.4,0),.12,IRONWORK,1.,6)
	for s in [-1,1]:g.rod(Vector3(s*1.,4.4,0),Vector3(s*7.2,.4,0),.04,"232226",1.,4)
	var c=off(mid,spin,6.2,2.5)
	g=wood(b,c,spin)
	g.box(Vector3(0,1.2,0),Vector3(1.7,2.2,1.6),GREEN)
	g.box(Vector3(0,1.6,0),Vector3(1.76,.7,1.66),"20282b")
	g.box(Vector3(0,2.4,0),Vector3(2.1,.14,2.),"5d5b56")
	b.wall(c,spin,Vector2(.85,.8))
	light(b,"flood",off(c,spin,-1.2,.6),spin)
	# Six stalls in an arc: party walls, tracks with a pit, smoke hoods.
	var from=-2.72
	var wide=.385
	for i in 7:
		var a=from+i*wide
		var dir=Vector2.from_angle(a)
		for k in 5:
			var r=15.4+k*2.35
			var q=mid+dir*r
			# Taller at the back, broken towards the turntable.
			var h=(.9+k*.55)*b.rng.randf_range(.75,1.1)
			if i in [0,6]:h*=.8
			if b.rng.randf()<.12 and k<4:continue
			g=wood(b,q,-a)
			g.box(Vector3(0,h*.5,0),Vector3(2.4,h,.42),BRICKS[(i+k)%4])
			g.box(Vector3(.2,h+.06,0),Vector3(1.5,.16,.52),"8f8878" if k%2 else "845243",Vector3(0,.05*k,.05))
			if k%2:g.solid(Vector3(.4,.14,.7),Vector3(.9,.34,.6),"6b4a40",.6,Vector3(0,k,0),6)
			b.wall(q,-a,Vector2(1.2,.24))
		# Column and hood at the mouth of the stall.
		var q=mid+dir*13.7
		g=at(b,q,-a)
		g.box(Vector3(0,.3,0),Vector3(.7,.6,.7),"8b8475")
		g.rod(Vector3(0,.4,0),Vector3(0,4.8,0),.16,IRONWORK,.9,8)
		b.wall(q,-a,Vector2(.32,.32))
		if i<6:
			var e=mid+Vector2.from_angle(a+wide)*13.7
			var m=(q+e)*.5
			g=at(b,m,-(e-q).angle())
			P.truss(g,Vector3(-q.distance_to(e)*.5,4.7,0),Vector3(q.distance_to(e)*.5,4.7,0),.6,5,IRONWORK,.05)
		g=at(b,mid+dir*20.,-a)
		P.truss(g,Vector3(-6.2,4.9,0),Vector3(6.,4.4,0),.5,8,IRONWORK,.05)
	var kinds=["engine","","shunter","engine","","tender"]
	for i in 6:
		var a=from+(i+.5)*wide
		var dir=Vector2.from_angle(a)
		for k in 9:
			var q=mid+dir*(8.9+k*1.95)
			g=earth(b,q,-a)
			for s in [-1,1]:g.box(Vector3(0,.1,s*.76),Vector3(1.95,.11,.11),"9a9792")
			if k<3:
				for j in 2:g.box(Vector3(j*.9-.45,.04,0),Vector3(.27,.1,2.4),"4d3d33")
			else:
				g.box(Vector3(0,.03,0),Vector3(1.95,.05,.9),"231f1f")
				for s in [-1,1]:g.box(Vector3(0,.03,s*1.75),Vector3(1.9,.05,1.8+.1*k),"6b655d" if (k+i)%2 else "5f5a53")
		if kinds[i]!="":stock(b,kinds[i],mid+dir*(19.4 if kinds[i]!="engine" else 18.8),-a+(PI if i==3 else 0.),i)
		# Rear wall, open in two stalls.
		for k in 3:
			var c2=a+(k-1)*wide/3.
			if i in [1,4] and k==1:continue
			var q=mid+Vector2.from_angle(c2)*26.6
			var h=b.rng.randf_range(2.2,3.6)
			g=wood(b,q,-c2+PI*.5)
			g.box(Vector3(0,h*.5,0),Vector3(3.45,h,.44),BRICKS[(i+k)%4])
			if h>2.6:g.box(Vector3(0,1.9,.03),Vector3(1.4,1.3,.46),"1c2022")
			g.box(Vector3(0,h+.07,0),Vector3(3.5,.16,.6),"8f8878")
			b.wall(q,-c2+PI*.5,Vector2(1.72,.25))
		# Roof sheets that still hold over the rear half.
		for k in 3:
			if (i*3+k)%4==1:continue
			var q=mid+Vector2.from_angle(a+(k-1)*wide*.3)*(24.6-.5*(k%2))
			g=wood(b,q,-a)
			g.box(Vector3(0,4.7+.08*k,0),Vector3(2.6,.07,2.3),["5f5a53","6b4a3a","575a5c"][(i+k)%3],Vector3(0,.02*k,-.1))
	light(b,"embers",mid+Vector2.from_angle(from+1.5*wide)*17.,0.)

# Column of the water crane by the tracks.
static func crane(b,p,yaw):
	if not b.open(p,[.5,.5],yaw,.1):return
	var g=at(b,p,yaw)
	g.solid(Vector3(0,.25,0),Vector3(1.2,.5,1.2),"77736a",.9,Vector3.ZERO,10)
	g.rod(Vector3(0,.4,0),Vector3(0,3.2,0),.24,GREEN,.8,10)
	P.tube(g,[Vector3(0,3.1,0),Vector3(.4,3.5,0),Vector3(2.4,3.5,0),Vector3(2.7,3.2,0)],.14,GREEN,8)
	P.tube(g,[Vector3(2.7,3.2,0),Vector3(2.72,2.4,.05),Vector3(2.66,1.5,.1)],.17,"57483a",7)
	P.ring(g,Vector3(0,1.4,.3),.3,.04,"8f3d2c",10,Vector3.BACK)
	b.wall(p,yaw,Vector2(.5,.5))

# Timber stage with a chute and the last of the coal.
static func stage(b,p,yaw):
	if not room(b,p,yaw,5.4,2.5,.1,"stage"):return
	var g=wood(b,p,yaw)
	for x in [-4.6,-1.5,1.5,4.6]:
		for z in [-1.9,1.9]:g.rod(Vector3(x,0,z),Vector3(x,3.8,z),.17,"4d3d33",1.,6)
	for k in 12:g.box(Vector3(k*.86-4.7,2.4,0),Vector3(.8,.12,4.4),"6d5a48" if k%3 else "5d4c3d")
	g.box(Vector3(0,3.,-2.1),Vector3(10.,1.2,.12),"5d4c3d")
	for s in [-1,1]:g.box(Vector3(s*4.95,3.,0),Vector3(.12,1.2,4.2),"5d4c3d")
	for k in 7:g.solid(Vector3(k*1.2-3.6,2.9,-.6+.5*sin(k*2.)),Vector3(2.,1.2,2.2),"232221" if k%2 else "302e2c",.45,Vector3(0,k,0),7)
	g.box(Vector3(1.6,1.9,2.9),Vector3(1.4,.12,2.2),"57524c",Vector3(.6,0,0))
	for k in 6:g.solid(Vector3(1.6+cos(k*2.)*1.1,.2,3.6+sin(k*2.)*.7),Vector3(1.,.5,.9),"2b2928",.5,Vector3(0,k,0),6)
	for k in 9:g.solid(Vector3(sin(k*2.4)*4.,.25,cos(k*1.9)*1.6),Vector3(1.4,.6,1.2),"262524",.5,Vector3(0,k,0),6)
	b.wall(p,yaw,Vector2(5.1,2.2))

# ---- stores, wreck, camp ------------------------------------------------------------------
# Loading bank along a siding, with a hoist and a number.
static func bank(b,p,yaw,long,no):
	for k in int(long/2.4):
		var q=off(p,yaw,(k+.5)*2.4-long*.5,0)
		if not b.open(q,[1.1,.8],yaw,.0,true):continue
		var g=earth(b,q,yaw)
		g.box(Vector3(0,.07,0),Vector3(2.38,.16,1.9),"857e70" if k%2 else "7a7367")
		g.box(Vector3(0,.16,.86),Vector3(2.38,.03,.2),"b1833c" if k%3 else "6d6a5a")
		if k%4==1:
			g=at(b,off(q,yaw,0,-.6),yaw)
			g.rod(Vector3.ZERO,Vector3(0,3.4,0),.1,IRONWORK,1.,6)
			g.rod(Vector3(0,3.4,0),Vector3(0,3.1,2.),.08,IRONWORK,1.,5)
			g.rod(Vector3(0,2.4,0),Vector3(0,3.2,1.2),.05,IRONWORK,1.,4)
			b.wall(off(q,yaw,0,-.6),yaw,Vector2(.15,.15))
	sign_(b,no,Vector3(p.x,3.,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,-.4),yaw,.016,"c9b98a")

# The night mail left the rails beyond the crossing. Its tanks lie open.
static func wreck(b,plan):
	var list=[["engine",80.,1.4,-.5,.24],["carriage",90.,-4.6,.72,.16],[1,101.,2.6,-.62,0.],["carriage",112.,-2.,.34,-.2],[1,122.,5.,1.1,0.]]
	for i in list.size():
		var v=list[i]
		var p=plan.on(v[1],v[2])
		var yaw=plan.yaw_at(v[1])+v[3]
		if not b.area.inside(p):continue
		if v[0] is int:
			Base.wagon(b,p,yaw,v[0])
			continue
		if not room(b,p,yaw,LONG[v[0]],1.6,.0,"wreck"):continue
		var g=at(b,p,yaw)
		g.frame=g.frame*Transform3D(Basis.from_euler(Vector3(v[4],0,.05 if i%2 else -.04)),Vector3(0,-.25,0))
		if v[0]=="engine":engine(g,0)
		else:carriage(g,4 if i==3 else 1)
		b.wall(p,yaw,Vector2(LONG[v[0]]+.1,1.5))
	# Torn ballast, bent rail, acid in the hollow.
	for v in [[88.,3.,2.2],[96.,-2.,2.6],[106.,3.4,2.4],[116.,1.,1.8]]:
		var p=plan.on(v[0],v[1])
		if not b.area.inside(p):continue
		var g=earth(b,p,v[0])
		g.solid(Vector3(0,.04,0),Vector3(v[2]*2.,.02,v[2]*1.5),"7f8f3a",.9,Vector3.ZERO,11)
		g.solid(Vector3(.4,.055,.2),Vector3(v[2]*1.2,.02,v[2]*.8),"a3ad48",.85,Vector3.ZERO,9)
		for k in 7:g.solid(Vector3(cos(k*2.)*v[2]*1.1,.1,sin(k*2.)*v[2]*.9),Vector3(.8,.3,.6),"6d655d" if k%2 else "57504a",.5,Vector3(0,k,0),6)
		g=at(b,p,v[0]*.3)
		P.tube(g,[Vector3(-2.4,.1,1.),Vector3(-.8,.3,1.4),Vector3(.8,1.1,1.2),Vector3(1.6,2.1,.5)],.07,"8a6a50",5)
	light(b,"embers",plan.on(94.,-7.),0.)

# A carriage people live in: washing between the windows, a stove pipe, a step.
static func dwelling(b,p,yaw,n):
	if not b.open(p,[7.5,1.4],yaw,.1):
		b.missed.append(["dwelling",p.round()])
		return
	stock(b,"carriage",p,yaw,n)
	var g=at(b,off(p,yaw,0,1.4),yaw)
	g.rod(Vector3(-5.,3.,0),Vector3(3.,2.7,1.9),.015,"3a3836",1.,3)
	for k in 6:g.box(Vector3(-4.2+k*1.2,2.4-.05*k,.25+k*.24),Vector3(.5,.7,.03),["b7b2a4","7d8f98","8a4a3a","a8935a","6f7f62","a89a88"][k],Vector3(.1,.2,.05*sin(k*3.)))
	g.rod(Vector3(3.,0,1.9),Vector3(3.,2.8,1.9),.05,"5d4c3d",1.,5)
	b.wall(off(p,yaw,3.,3.3),yaw,Vector2(.12,.12))
	g.box(Vector3(6.3,.25,.4),Vector3(1.,.5,.6),"6d5a48")
	g.rod(Vector3(-2.,3.4,-1.4),Vector3(-2.,4.6,-1.4),.11,"33312f",1.,7)

# Gas lamp for the cobbled street.
static func gaslight(b,p):
	if not b.open(p,[.25,.25],0.,.1):return
	var g=at(b,p)
	g.solid(Vector3(0,.3,0),Vector3(.44,.6,.44),"33402f",.7,Vector3.ZERO,8)
	g.rod(Vector3(0,.4,0),Vector3(0,3.1,0),.06,"33402f",1.,7)
	g.rod(Vector3(-.4,2.7,0),Vector3(.4,2.7,0),.03,"33402f",1.,5)
	g.solid(Vector3(0,3.4,0),Vector3(.3,.6,.3),"d9c27a",1.5,Vector3.ZERO,6)
	g.solid(Vector3(0,3.82,0),Vector3(.6,.26,.6),"33402f",.2,Vector3.ZERO,6)
	b.wall(p,0.,Vector2(.14,.14))
	light(b,"flood",p,0.)

# Railwaymen's cottages, back to back with the lane: brick shells of one row.
static func terrace(b,p,yaw,n,k):
	var w=5.2
	var half=Vector2(n*w*.5,3.1)
	if not room(b,p,yaw,half.x,half.y,.1,"terrace"):return
	b.own(p)
	var tint=Color(BRICKS[k%4])
	for i in n:
		var x=(i+.5)*w-half.x
		var q=off(p,yaw,x,0)
		var g=earth(b,q,yaw)
		for u in 4:
			for v in 3:
				if (i*5+u*3+v)%9:g.box(Vector3((u-1.5)*w*.25,.02,(v-1)*half.y*.66),Vector3(w*.25-.03,.05,half.y*.66-.03),["7a6650","6d5a48","826c55"][(u+v+i)%3])
		g=wood(b,q,yaw)
		# Chimney breast on every other party wall, grate, a dresser.
		if i%2==0:
			g.box(Vector3(w*.5-.55,2.,-half.y+1.4),Vector3(.8,4.,1.5),tint.darkened(.1))
			g.box(Vector3(w*.5-.55,4.2,-half.y+1.4),Vector3(1.,.24,1.7),"8f8878")
			for s in [-1,1]:g.solid(Vector3(w*.5-.55,4.6,-half.y+1.4+s*.4),Vector3(.34,.6,.34),"9a5a42",.85,Vector3.ZERO,8)
			b.wall(off(q,yaw,w*.5-.55,-half.y+1.4),yaw,Vector2(.4,.75))
		g=at(b,q,yaw)
		match (i+k)%3:
			0:
				g.box(Vector3(-1.2,.4,-1.7),Vector3(1.4,.5,2.),"8f8a7c")
				g.box(Vector3(-1.2,.68,-2.4),Vector3(1.2,.16,.5),"b9b29c")
				b.low(off(q,yaw,-1.2,-1.7),yaw,Vector2(.7,1.))
			1:
				g.box(Vector3(-.4,.75,-.9),Vector3(1.5,.1,1.),"6d5a48")
				for u in [-.6,.6]:g.box(Vector3(-.4+u,.36,-.9),Vector3(.1,.72,.8),"5d4c3d")
				b.low(off(q,yaw,-.4,-.9),yaw,Vector2(.75,.5))
			2:
				g.box(Vector3(-1.6,.9,-2.5),Vector3(1.5,1.8,.5),"5d4c3d")
				for y in [.5,1.1]:g.box(Vector3(-1.6,y,-2.24),Vector3(1.3,.4,.04),"7a6650")
	var doors=[]
	for i in n:doors.append((i+.5)/n)
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,doors,tint,3.4,.95)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[(floorf(n*.5)+.5)/n],tint,3.4,.95)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[],tint,3.4)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[],tint,3.4)
	for i in range(1,n):
		var x=i*w-half.x
		b.ruin(p,yaw,Vector2(x,-half.y),Vector2(x,half.y),[.68] if (i+k)%2 else [],tint.darkened(.06),2.6,.95)
	for i in n*2:
		if (i*3+k)%5>2:continue
		var g=wood(b,off(p,yaw,(i+.5)*w*.5-half.x,-half.y+.9),yaw)
		g.box(Vector3(0,3.5,0),Vector3(w*.5-.05,.1,2.),"55585c" if i%2 else "4c4f55",Vector3(-.5,0,.02*sin(i*3.)))
	for s in [-1,1]:b.keep(off(p,yaw,0,s*(half.y+1.3)),Vector2(half.x-.4,1.1),yaw)

# ---- edges ----------------------------------------------------------------------------------
# A gate of old rails set upright with a crossbar, one leaf hanging.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	for s in [-1,1]:
		var q=off(near.p,yaw,s*wide,0)
		var g=wood(b,q,yaw)
		g.box(Vector3(0,1.5,0),Vector3(1.,3.,1.),BRICK)
		for y in [.6,1.2,1.8,2.4]:g.box(Vector3(0,y,0),Vector3(1.04,.04,1.04),"5f3b30")
		g.box(Vector3(0,3.1,0),Vector3(1.26,.24,1.26),"a59d8a")
		g.solid(Vector3(0,3.5,0),Vector3(.5,.6,.5),"a59d8a",.4,Vector3.ZERO,8)
		b.wall(q,yaw,Vector2(.55,.55))
		g=at(b,off(near.p,yaw,s*(wide-.5),1.3),yaw+s*.3)
		for k in 6:g.rod(Vector3(0,.2,k*.42-1.),Vector3(0,2.2-.1*(k%2),k*.42-1.),.035,"33402f",1.,4)
		for y in [.5,1.9]:g.box(Vector3(0,y,0),Vector3(.07,.09,2.3),"33402f")
		b.low(off(near.p,yaw,s*(wide-.5),1.3),yaw+s*.3,Vector2(.1,1.2))
	light(b,"flood",off(near.p,yaw,wide+.8,1.),yaw+PI)

# Brick arches on the far side, a parapet on the near one. Behind them stand the
# works and the back streets.
static func arch(g,n):
	var tint=Color(BRICKS[n%4])
	for s in [-1,1]:g.box(Vector3(s*2.05,1.5,0),Vector3(.9,3.,.8),tint)
	g.box(Vector3(0,3.,0),Vector3(5.,.7,.8),tint.darkened(.05))
	g.box(Vector3(0,1.2,-.25),Vector3(3.4,2.4,.2),"2a2726" if n%3 else "5d5346")
	for k in 7:
		var a=PI*(k+.5)/7.
		g.box(Vector3(cos(a)*1.6,1.5+sin(a)*1.1,.36),Vector3(.7,.3,.14),"8f8878" if k%2 else "845243",Vector3(0,0,a+PI*.5))
	g.box(Vector3(0,3.45,0),Vector3(5.1,.22,1.),"8f8878")
	P.grime(g,Vector3(-2.4,3.3,.42),Vector3(2.4,3.3,.42),1.2,7,"3b322c")
	if n%2:g.solid(Vector3(1.,.2,.9),Vector3(1.2,.5,.8),"5a4038",.5,Vector3(0,n,0),6)
static func parapet(g,n):
	var tint=Color(BRICKS[(n+1)%4])
	g.box(Vector3(0,.5,0),Vector3(2.55,1.,.4),tint)
	g.box(Vector3(0,1.04,0),Vector3(2.6,.14,.56),"8f8878")
	g.box(Vector3(-1.2,.65,0),Vector3(.5,1.3,.56),tint.darkened(.08))
	if n%3==0:g.solid(Vector3(.4,.16,.6),Vector3(.8,.34,.5),"6b4a40",.5,Vector3(0,n,0),6)

static func edge(b,plan):
	var land=b.area.shapes[0]
	var taken=[]
	var clear=func(p,room_):return b.area.road_gap(p)>room_ and plan.to_line(p,plan.line.points)>room_+4.2 and plan.RAILS.slice(12).all(func(r):return plan.to_line(p,r[0])>room_+1.2)
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var span=a.distance_to(c)
		var yaw=atan2(-out.x,-out.y)
		var tall=out.y<.25
		var n=maxi(1,roundi(span/(5. if tall else 2.55)))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.6
			if not clear.call(p,1.9 if tall else 1.) or b.area.entries.any(func(e):return e.distance_to(p)<(4.6 if tall else 3.4)):continue
			if tall:lay(b,"arch %d"%(k%5),func(g):arch(g,k%5),p,yaw,"shells")
			elif b.rng.randf()<.93:lay(b,"parapet %d"%(k%4),func(g):parapet(g,k%4),p,yaw,"shells")
		for row in 4:
			var m=maxi(1,int(span/7.2))
			for k in m:
				var p=a+way*(k+b.rng.randf_range(.25,.75))*span/m+out*(6.6+row*7.4+b.rng.randf_range(-.4,.8))
				if b.area.edge_gap(p)<5.2+row*6. or not clear.call(p,4.4) or taken.any(func(v):return v.distance_to(p)<6.7):continue
				taken.append(p)
				var kind="works" if p.y<-20. or p.x>104. and p.y<40. else "town"
				if row==0 and p.y>20. or p.x<-90. and p.y>0.:kind="homes"
				b.vista(kind,false,p,yaw)

static func furnish(b,plan):
	Dawn.weeds(b)
	plan.relief.dress(b)
	for r in plan.RAILS:track(b,r)
	# Set pieces first, then the trains find their gaps.
	station(b,Vector2(-5,31.6),0.,Vector2(14,4.6))
	platform(b,plan,-26.,38.,7.7,2.4,"NINTH STREET")
	platform(b,plan,-28.,40.,-7.3,2.2,"NINTH STREET")
	roundhouse(b,Vector2(plan.TABLE[0],plan.TABLE[1]))
	Base.hall(b,Vector2(5,-40),deg_to_rad(-1.),Vector2(17,5.2))
	Base.hall(b,Vector2(79,-67),deg_to_rad(84.),Vector2(10,5))
	Base.hall(b,Vector2(103,-80),deg_to_rad(82.),Vector2(9.6,4.8))
	bank(b,Vector2(86.2,-66),deg_to_rad(84.),19.,"STORE 1")
	bank(b,Vector2(96.4,-80),deg_to_rad(262.),17.,"STORE 2")
	for v in [["Crossing West",plan.on(-65.),16.],["Crossing East",plan.on(65.),13.],["Station Road",Vector2(65,37),6.]]:crossing(b,v[0],v[1],v[2])
	bridge(b,plan.on(-43.,-8.),plan.on(-43.,-44.),[0.,.76,1.])
	bridge(b,plan.on(52.,5.6),plan.on(52.,-23.),[0.,.44,1.])
	for v in plan.SEMAPHORES:semaphore(b,plan.on(v[0],v[1]),plan.yaw_at(v[0]),v[2])
	cabin(b,Vector2(plan.BOX[0],plan.BOX[1]),deg_to_rad(plan.BOX[2]))
	wires(b,plan,[-30.,48.])
	stage(b,Vector2(-104,-42),deg_to_rad(62.))
	Suburb.tower(b,Vector2(-76,-46))
	crane(b,Vector2(-88.6,-27),0.)
	load("res://old/area_rail_more.gd").furnish(b,plan)
	# The yard lies inside the bend, so metres shrink there: push the wagons apart.
	var last=null
	for i in plan.TRAINS.size():
		var v=plan.TRAINS[i].duplicate()
		if last and last[1]==v[1]:
			var need=.8+(LONG[v[2]] if v[2] is String else 4.6)+(LONG[last[2]] if last[2] is String else 4.6)
			var way=signf(v[0]-last[0])
			while plan.on(v[0],v[1]).distance_to(plan.on(last[0],last[1]))<need:v[0]+=way*.1
		last=v
		stock(b,v[2],plan.on(v[0],v[1]),plan.yaw_at(v[0])+(PI if v.size()>3 else 0.),i%7)
	for v in plan.SIDINGS:
		var l=b.area.Lane.new(plan.RAILS[v[0]][0])
		if v[2] is String and v[2]=="home":dwelling(b,l.at(v[1]),l.yaw(v[1]),int(v[1])%5)
		else:stock(b,v[2],l.at(v[1]),l.yaw(v[1]),int(v[1])%6)
	wreck(b,plan)
	for i in plan.TERRACES.size():
		var v=plan.TERRACES[i]
		terrace(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],i)
	for v in plan.GASLIGHTS:gaslight(b,b.area.roadside(Vector2(v[0],v[1]),.7)[0])
	for v in plan.SHUT:gate(b,Vector2(v[0],v[1]))
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	load("res://old/area_rail_more.gd").finish(b,plan)
