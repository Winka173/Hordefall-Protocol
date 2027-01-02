extends RefCounted
# What each district of Black Pine is remembered for: the tail with its strobe
# and the lantern walk, the lodge, the trunk on its cable, the giants and the
# hollow one, the island, the ranger post, the ring of stakes, the wall of
# doors. `b` is the builder in area_build.gd. Local x runs to the right and z
# towards the camera when the yaw is 0. Repeated parts are drawn once.
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Kit=preload("res://old/area_modern.gd")
const Plots=preload("res://old/area_plots.gd")
const Geo=preload("res://old/geometry.gd")
const LOGS=["6d4f39","7a5a41","604530"]
const TIMBER=["7a6447","6d5940","857050","5f4e39"]
const STONE=["8d8578","7c7569","9a9285"]
const BONE="cbbf9f"
const GLOW="ffd27a"

static func at(b,p,yaw=0.,y=0.):return Pine.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
# Wheels of what stands along local x.
static func tyre(g,p,r,wide):
	var old=P.turn(g,p,Vector3(0,PI*.5,0))
	P.wheel(g,Vector3.ZERO,r,wide)
	g.frame=old
static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])

static func lay(b,key,draw,p,yaw,into="shells"):
	key="pine "+key
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw,b.area.height(p))

static func furnish(b,plan):
	walk(b,plan.WALK)
	Pine.crash(b)
	tail(b,Vector2(12.6,-6.4),-.45)
	arch(b,Vector2(2.7,-9.6),-.26,"LODGE",1.9,false)
	signpost(b,Vector2(-8.6,8.6))
	chute(b,Vector2(14.4,-19),.4)
	chute(b,Vector2(-1,-20.6),2.)
	Pine.tower(b,Vector2(-14,29.4),10.6)
	light(b,"flood",Vector2(-14,31.4),0.)
	light(b,"mast",Vector2(-14,29.4),0.,13.4)
	for v in plan.HALLS:
		var p=Vector2(v[0],v[1])
		if v[5]=="lodge":lodge(b,p,deg_to_rad(v[2]),Vector2(v[3],v[4]))
		else:Pine.shed(b,p,deg_to_rad(v[2]),Vector2(v[3],v[4]),v[5])
	court(b)
	mill(b)
	for v in plan.GIANTS:giant(b,v)
	cradle(b,Vector2(plan.CRADLE[0],plan.CRADLE[1]),.0125,15.)
	for v in plan.SPANS:
		var from=Vector2(v[0][0],v[0][1])
		var to=Vector2(v[1][0],v[1][1])
		match v[3]:
			"dam":dam(b,from,to,v[2])
			"trunk":
				Pine.bridge(b,from,to,v[2])
				fallen(b,from,to,v[2])
			_:Pine.bridge(b,from,to,v[2])
	Pine.culvert(b,Vector2(33,17),10.)
	Pine.culvert(b,Vector2(34,.4),10.,PI)
	lake(b,plan)
	trappers(b,Vector2(-110,95))
	post(b)
	camp(b,Vector2(126,-72),16.)
	village(b)
	for v in plan.LANTERNS:lantern(b,Vector2(v[0],v[1]))
	Pine.ground_pond(b,plan.PIT)
	for v in plan.DECKS:Pine.deck(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],v[4])
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in plan.SHUT:Pine.gate(b,Vector2(v[0],v[1]))
	Pine.wires(b,b.area.roads[0],[Vector2(-3,-2),Vector2(33,9)])
	Pine.markers(b)
	for v in plan.WOODS:Pine.thicket(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]),deg_to_rad(v[4]))
	Pine.grove(b)

# ---- small things used everywhere ------------------------------------------
# A post with a hurricane lamp. It counts as a street lamp, so it can be shot
# and carries the warm light that marks a place worth walking to.
static func lantern(b,p):
	if not b.open(p,[.16,.16],0.,.05,true):
		b.missed.append(["lantern",p])
		return
	var arena=b.arena
	var first=arena.walls.size()
	var g=Geo.new()
	g.at(Vector3(p.x,0,p.y))
	g.rod(Vector3(0,-.1,0),Vector3(.04,4.9,0),.12,TIMBER[int(absf(p.x))%4],.8,7)
	g.rod(Vector3(-.3,4.72,0),Vector3(1.42,4.8,0),.07,"5f4e39",.9,6)
	g.rod(Vector3(.03,3.9,0),Vector3(.8,4.74,0),.05,"5f4e39",1.,5)
	g.rod(Vector3(1.24,4.78,0),Vector3(1.24,4.6,0),.015,P.IRON,1.,4)
	g.solid(Vector3(1.24,4.54,0),Vector3(.36,.14,.36),"4a3a30",.4,Vector3.ZERO,8)
	g.solid(Vector3(1.24,4.36,0),Vector3(.26,.28,.26),GLOW,.8,Vector3.ZERO,8)
	g.solid(Vector3(1.24,4.18,0),Vector3(.34,.1,.34),"4a3a30",1.,Vector3.ZERO,8)
	for k in 4:P.rock(g,Vector3(cos(k*1.6)*.26,0,sin(k*1.6)*.26),Vector3(.3,.24,.28),STONE[k%3],k)
	arena.walls.append([p,0.,Vector2(.14,.14)])
	arena.wreckage.register(arena,first,[g.build(arena)],"pole",60,TIMBER[1],p)

# Boards on bearers, kept clear along the whole line.
static func walk(b,line):
	var lane=b.area.Lane.new(b.area.smooth(line.map(func(q):return Vector2(q[0],q[1]))))
	var n=int(lane.hi/2.)
	for k in n:
		var x=(k+.5)*lane.hi/n
		var v=3 if k%7==4 else k%3
		b.keep(lane.at(x),Vector2(1.2,1.35),lane.yaw(x))
		lay(b,"walk %d"%v,func(g):boards(g,v),lane.at(x),lane.yaw(x))

static func boards(g,v):
	for z in [-.8,.8]:g.box(Vector3(0,.03,z),Vector3(2.1,.08,.16),"4e3f31")
	for k in 6:
		if v==3 and k==2:continue
		var loose=.12 if v==3 and k==3 else .012*sin(k*3.+v)
		g.box(Vector3(k*.345-.86,.09,.05*sin(k*2.3+v)),Vector3(.32,.05,2.3),Color(TIMBER[(k*3+v)%4]).lightened(.06*sin(k+v)),Vector3(loose,.02*sin(k*5.+v),0))

# Two posts and a beam. `horned` piles antlers on it.
static func arch(b,p,yaw,text,wide,horned):
	var g=wood(b,p,yaw)
	for s in [-1,1]:
		g.rod(Vector3(s*wide,-.1,0),Vector3(s*wide,3.5,0),.17,"6b4c35",.9,8)
		g.rod(Vector3(s*wide,2.6,0),Vector3(s*(wide-.8),3.4,0),.08,"5f452f",1.,6)
		for k in 4:P.rock(g,Vector3(s*wide+cos(k*1.6)*.32,0,sin(k*1.6)*.32),Vector3(.4,.3,.36),STONE[k%3],k)
		b.wall(off(p,yaw,s*wide,0),yaw,Vector2(.2,.2))
	g.rod(Vector3(-wide-.5,3.45,0),Vector3(wide+.5,3.52,0),.17,"6b4c35",.94,8)
	g.box(Vector3(0,2.95,.03),Vector3(1.9,.56,.08),"5e4a34",Vector3(0,0,.03))
	for x in [-.7,.7]:g.rod(Vector3(x,3.4,0),Vector3(x,3.2,.03),.02,P.IRON,1.,4)
	if horned:
		for k in 9:antlers(g,Vector3((k-4)*wide*.26,3.6+.08*(k%2),.1*sin(k*2.)),.8+.2*sin(k*3.),.5*sin(k*1.7))
	Plots.words(b,text,Vector3(p.x,2.95,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.1),yaw,.0085,"e2cf98")

static func antlers(g,p,k,spin):
	var old=P.turn(g,p,Vector3(0,spin,0))
	for s in [-1,1]:
		var a=Vector3(s*.06,0,0)
		var c=Vector3(s*.5,.34,.06)*k
		var d=Vector3(s*.62,.86,.14)*k
		g.rod(a,c,.045*k,BONE,.8,5)
		g.rod(c,d,.036*k,BONE,.3,5)
		g.rod(c*.6,c*.6+Vector3(s*.04,.4,.2)*k,.03*k,BONE,.3,4)
		g.rod(c,c+Vector3(s*.34,.22,.16)*k,.03*k,BONE,.3,4)
	g.frame=old

# Pointed boards where the lodge path, the road and the lake track meet.
static func signpost(b,p):
	if not b.open(p,[.3,.3],0.,.1):return
	var g=wood(b,p)
	g.rod(Vector3.ZERO,Vector3(.05,3.,0),.11,"6b4c35",.9,7)
	for v in [["MILL",-1,2.6],["RANGERS",1,2.05]]:
		g.box(Vector3(v[1]*.62,v[2],.1),Vector3(1.5,.4,.07),"7a6447",Vector3(0,0,.03*v[1]))
		g.solid(Vector3(v[1]*1.5,v[2]+.02,.1),Vector3(.42,.4,.07),"7a6447",.05,Vector3(0,0,-v[1]*PI*.5),4)
		Plots.words(b,v[0],Vector3(p.x+v[1]*.62,v[2],p.y+.15),0.,.0068,"e2cf98")
	b.wall(p,0.,Vector2(.14,.14))

static func hearth(b,p):
	for k in 9:P.rock(earth(b,p),Vector3(cos(k*.7)*.95,0,sin(k*.7)*.95),Vector3(.5,.34,.42),STONE[k%3],k)
	b.put(["embers"],p,p.x)
	b.low(p,0.,Vector2(.8,.8))

# A table laid for a meal nobody finished, benches on both sides.
static func table(b,p,yaw,half):
	if not b.open(p,[half,1.1],yaw,.1):
		b.missed.append(["table",p])
		return
	var g=wood(b,p,yaw)
	for z in 3:g.box(Vector3(0,.8,(z-1)*.34),Vector3(half*2.,.08,.32),TIMBER[z])
	for x in [-.8,.8]:
		for s in [-1,1]:g.rod(Vector3(x*half,0,s*.44),Vector3(x*half,.78,-s*.3),.06,"5f4e39",1.,5)
	for s in [-1,1]:
		var down=s>0 and sin(p.x)>.2
		g.box(Vector3(0,.2 if down else .46,s*1.02),Vector3(half*1.7,.08,.34),TIMBER[2],Vector3(1.3 if down else 0.,0,0))
		if not down:
			for x in [-.7,.7]:g.box(Vector3(x*half,.22,s*1.02),Vector3(.1,.44,.3),"5f4e39")
	var n=int(half*2.2)
	for k in n:
		var x=(k+.5)/n*2.*half-half
		var s=1. if k%2 else -1.
		g.solid(Vector3(x,.86,s*.28),Vector3(.3,.04,.3),"c9c2ae" if k%3 else "8a7a5c",.8,Vector3(0,0,.3 if k%4==3 else 0.),8)
		if k%3:g.solid(Vector3(x+.24,.93,s*.12),Vector3(.12,.18,.12),"7d8f90" if k%2 else "8a5a3a",.9,Vector3.ZERO,7)
	for x in [-.4,.45]:
		g.solid(Vector3(x*half,.92,0),Vector3(.08,.2,.08),"e6dcc0",1.,Vector3.ZERO,6)
		g.solid(Vector3(x*half,1.05,0),Vector3(.06,.1,.06),"ffb35c",.2,Vector3.ZERO,5)
	g.solid(Vector3(.1*half,.92,.02),Vector3(.7,.18,.34),"7a4a34",.6,Vector3(0,.2,0),8)
	b.low(p,yaw,Vector2(half,1.1))

# ---- crash site ------------------------------------------------------------
# The tail boom lies apart from the wreck. Its strobe still works and is the
# first thing in sight.
static func tail(b,p,yaw):
	var hide=Pine.HIDE
	var g=at(b,p,yaw)
	g.rod(Vector3(-2.8,.62,0),Vector3(2.5,1.05,0),.56,hide,.42,10)
	g.rod(Vector3(-1.2,.76,0),Vector3(-.7,.8,0),.5,"c9a23f",.98,10)
	g.rod(Vector3(-2.84,.62,0),Vector3(-2.78,.62,0),.5,"1d1a1b",1.,10)
	for k in 7:g.solid(Vector3(-2.95,.62+cos(k*.9)*.5,sin(k*.9)*.5),Vector3(.5,.16,.06),"4a5148",.2,Vector3(sin(k*2.)*.4,0,.5*cos(k*3.)),4)
	g.box(Vector3(2.7,1.85,0),Vector3(.9,1.8,.12),hide,Vector3(0,0,-.32))
	g.box(Vector3(2.86,2.3,0),Vector3(.7,.34,.13),"b05a35",Vector3(0,0,-.32))
	g.box(Vector3(1.7,1.05,0),Vector3(.7,.08,2.6),"5a6354",Vector3(.1,0,.08))
	for k in 2:g.box(Vector3(2.75,1.5,.22),Vector3(.14,2.3,.04),"3a3f3c",Vector3(0,0,k*PI*.5+.5))
	g.solid(Vector3(2.75,1.5,.2),Vector3(.24,.2,.24),"2d3432",1.,Vector3(PI*.5,0,0),8)
	g.solid(Vector3(3.02,2.78,0),Vector3(.2,.16,.2),"ff5a34",.7,Vector3.ZERO,8)
	for k in 9:P.rock(earth(b,p,yaw),Vector3(-3.4+k*.5,0,-.7-.2*sin(k*2.)),Vector3(.5,.3,.4),["4f3d2d","5f4a35"][k%2],k)
	light(b,"mast",off(p,yaw,3.02,0),yaw,1.03)
	b.wall(off(p,yaw,-.1,0),yaw,Vector2(2.9,.55))
	# What fell out of it, scattered back towards the wreck.
	for v in [[-4.4,1.6,.4],[-3.4,2.6,1.7],[-1.6,2.1,2.6]]:
		var q=off(p,yaw,v[0],v[1])
		var k=int(v[2]*2.)
		P.suitcase(at(b,q,v[2]),Vector3.ZERO,["b05a35","6b7052","4f6a78"][k%3],Vector3(0,0,.1))

# A cargo parachute caught on a broken pine, its crate below.
static func chute(b,p,yaw):
	if not b.open(p,[1.2,1.2],yaw,.1):
		b.missed.append(["chute",p])
		return
	lay(b,"chute",func(g):
		g.rod(Vector3.ZERO,Vector3(.1,3.5,0),.22,Pine.BARK,.7,8)
		for k in 4:g.solid(Vector3(cos(k*1.6)*.12+.1,3.6,sin(k*1.6)*.12),Vector3(.1,.5+.2*sin(k*2.),.09),Pine.CUT,.1,Vector3(.2*cos(k),0,.2*sin(k)),4)
		var rim=[]
		for i in 12:
			var a=i*TAU/12.
			var r=2.1+.5*sin(i*2.1)
			rim.append(Vector3(cos(a)*r,.35+1.1*absf(sin(i*1.3)),sin(a)*r*.8))
		for i in 12:
			var c=Color("b0683a" if i%2 else "c3b595")
			var mid=rim[i].lerp(rim[(i+1)%12],.5)*Vector3(.6,1,.6)+Vector3(0,1.5,0)
			var top=Vector3(.1,3.45,0)
			for t in [[rim[i],rim[(i+1)%12],mid],[rim[i],mid,top],[mid,rim[(i+1)%12],top]]:
				g.tri(t[0],t[1],t[2],c)
				g.tri(t[2],t[1],t[0],c.darkened(.3))
		for i in 4:g.rod(rim[i*3],Vector3(2.5,.9,1.5),.014,"8a8676",1.,3)
	,p,yaw)
	b.wall(p,0.,Vector2(.3,.3))
	var q=off(p,yaw,2.5,1.5)
	if b.open(q,[.6,.6],yaw,.05):
		P.crate(at(b,q,yaw+.3),Vector3(0,.45,0),Vector3(1.1,.9,.9),"6b7052")
		b.wall(q,yaw+.3,Vector2(.58,.48))

# ---- lodge -----------------------------------------------------------------
# Whole logs laid on each other, from a to c in the frame of p. Doors are given
# as shares of the length, `wide` is half of an opening.
static func logwall(b,p,yaw,a,c,doors,high,wide=1.5):
	var span=a.distance_to(c)
	var way=(c-a)/span
	var spin=yaw-way.angle()
	var from=0.
	for v in doors+[2.]:
		var to=minf(span,v*span-wide)
		if to-from>.4:
			var m=a+way*(from+to)*.5
			b.wall(off(p,yaw,m.x,m.y),spin,Vector2((to-from)*.5,.2))
			var n=maxi(1,roundi((to-from)/2.4))
			var w=(to-from)/n
			var rows=int(high/.32)
			for k in n:
				var q=a+way*(from+w*(k+.5))
				var g=wood(b,off(p,yaw,q.x,q.y),spin)
				for j in rows:
					if j==rows-1 and b.rng.randf()<.3:continue
					var y=.17+j*.32
					var o=.02*sin(j*3.+k)
					g.rod(Vector3(-w*.5-.03,y,o),Vector3(w*.5+.03,y,o),.175,LOGS[(j*2+k)%3],.97,7)
					if k==0:g.rod(Vector3(-w*.5-.05,y,o),Vector3(-w*.5-.02,y,o),.15,Pine.CUT,1.,7)
					if k==n-1:g.rod(Vector3(w*.5+.02,y,o),Vector3(w*.5+.05,y,o),.15,Pine.CUT,1.,7)
		from=v*span+wide

# The great hall: open towards the camera, a table laid for the hunt, a stone
# chimney that still burns and the trophies along the back.
static func lodge(b,p,yaw,half):
	for i in 10:
		for j in 4:
			if b.rng.randf()<.03:continue
			var g=wood(b,off(p,yaw,((i+.5)/10.*2.-1.)*half.x,(j-1.5)*half.y*.5),yaw)
			g.box(Vector3(0,.02,0),Vector3(half.x*.2-.04,.06,half.y*.5-.03),Color("7f694c").darkened(.05+b.rng.randf()*.16))
	logwall(b,p,yaw,Vector2(-half.x,half.y),half,[.5],.96,1.9)
	logwall(b,p,yaw,Vector2(half.x,-half.y),-half,[.7],3.2)
	logwall(b,p,yaw,-half,Vector2(-half.x,half.y),[.6],1.92)
	logwall(b,p,yaw,half,Vector2(half.x,-half.y),[.5],1.92)
	# Cold room on the left with what hangs in it.
	logwall(b,p,yaw,Vector2(-5.4,-half.y),Vector2(-5.4,-.6),[],1.92)
	var g=wood(b,off(p,yaw,-7.4,-3.2),yaw)
	g.rod(Vector3(-2.,2.5,0),Vector3(2.,2.5,0),.09,"5f4e39",1.,6)
	for k in 3:
		g.rod(Vector3(k*1.2-1.2,2.5,0),Vector3(k*1.2-1.2,2.1,0),.015,P.IRON,1.,3)
		g.solid(Vector3(k*1.2-1.2,1.5,0),Vector3(.44,1.2,.36),["7d4438","8a5344","6f3a31"][k],.5,Vector3(0,k,.05*sin(k*2.)),8)
	# Posts, rafters, and the roof where it still holds on along the back.
	for i in 5:
		var x=(i-2)*half.x*.48
		g=wood(b,off(p,yaw,x,-1.4),yaw)
		if i in [1,3]:
			g.rod(Vector3.ZERO,Vector3(0,4.3,0),.16,LOGS[i%3],.95,8)
			b.wall(off(p,yaw,x,-1.4),yaw,Vector2(.18,.18))
			antlers(g,Vector3(0,2.7,.18),.9,0.)
		g.rod(Vector3(0,3.4,-half.y+1.4),Vector3(0,4.4,0),.11,"5f4e39",1.,6)
		if i!=2:g.rod(Vector3(0,4.4,0),Vector3(0,3.5,2.2+.8*(i%2)),.11,"5f4e39",.8,6)
	for k in 8:
		if k==5:continue
		for j in 3:
			if b.rng.randf()<.12:continue
			g=wood(b,off(p,yaw,(k-3.5)*half.x*.25,-half.y+.2+j*1.05),yaw)
			g.box(Vector3(0,3.45+j*.31,0),Vector3(half.x*.25+.04,.09,1.16),Color(["5a5048","665a4f","4f4740"][(k+j)%3]),Vector3(-.28,0,b.rng.randf_range(-.03,.03)))
	g=wood(b,off(p,yaw,0,-half.y+.34),yaw)
	for k in 7:
		var x=[-8.4,-6.6,-1.7,-.2,4.9,6.4,7.9][k]
		g.solid(Vector3(x,2.35,.06),Vector3(.5,.6,.08),"5a4030",.8,Vector3.ZERO,7)
		if k%3==1:g.solid(Vector3(x,2.35,.3),Vector3(.3,.46,.5),"6b5138",.6,Vector3(.5,0,0),7)
		antlers(g,Vector3(x,2.5,.2),.9 if k%2 else 1.2,0.)
	# Chimney.
	var stack=off(p,yaw,2.3,-half.y+.9)
	g=wood(b,stack,yaw)
	for j in 5:
		for i in 5:
			if j<3 and i in [1,2,3]:continue
			g.solid(Vector3((i-2)*.62+.1*sin(j*2.),.25+j*.48,.05),Vector3(.64,.5,1.2),STONE[(i+j*2)%3],.94,Vector3(0,.05*sin(i*3.+j),0),4)
	for j in 6:
		for i in 3:g.solid(Vector3((i-1)*.6+.1*(j%2),2.65+j*.48,-.1),Vector3(.62,.5,1.),STONE[(i+j)%3],.94,Vector3(0,.05*sin(i*2.+j),0),4)
	g.box(Vector3(0,1.62,.62),Vector3(2.9,.16,.4),"5f4e39")
	g.box(Vector3(0,.7,-.4),Vector3(1.8,1.4,.1),"1d1a1b")
	antlers(g,Vector3(0,2.1,.7),1.7,0.)
	for k in 5:g.solid(Vector3((k-2)*.3,.16+.1*(k%2),.1),Vector3(.34,.3,.3),"ff8a3c" if k%2 else "c24a22",.4,Vector3(0,k,0),6)
	light(b,"embers",stack+Vector2(0,.5),yaw)
	b.wall(stack,yaw,Vector2(1.6,.7))
	table(b,off(p,yaw,-.4,1.5),yaw,3.4)
	# A bar with bottles on the right, blankets for those who slept here.
	g=wood(b,off(p,yaw,7.2,-2.6),yaw)
	g.box(Vector3(0,.55,0),Vector3(2.8,1.1,.6),"6d4f39")
	g.box(Vector3(0,1.13,.04),Vector3(3.,.09,.8),"8a6a4a")
	for k in 6:g.solid(Vector3(k*.42-1.05,1.3,.1*sin(k*2.)),Vector3(.1,.3,.1),["5b7a5a","8a5a2c","6f8a90"][k%3],.5,Vector3(0,0,1.4 if k==4 else 0.),6)
	b.wall(off(p,yaw,7.2,-2.6),yaw,Vector2(1.45,.4))
	for v in [[7.6,3.1,"6e7d5a"],[5.9,3.3,"8a4a3a"]]:
		g=wood(b,off(p,yaw,v[0],v[1]),yaw+.1*v[0])
		g.solid(Vector3(0,.12,0),Vector3(.8,.12,1.9),v[2],.9,Vector3.ZERO,8)
		g.solid(Vector3(0,.2,-.7),Vector3(.5,.14,.34),"c9bfa4",.8,Vector3.ZERO,7)

# The setts before the lodge: a dry stone wall with three ways in, a fire and a
# frame of game that was never cut down.
static func court(b):
	arch(b,Vector2(8,-43.2),0.,"ANTLER LODGE",2.3,true)
	Plots.fence(b,"stone",[[-6,-58],[-6.4,-49],[1,-42.8],[16,-42.8],[23.4,-49],[22,-60]],[[4.5,3.4],[25.7,5.4],[49,3.6]])
	hearth(b,Vector2(16.6,-52.4))
	b.put(["bench"],Vector2(16.6,-50.4),PI)
	b.put(["bench"],Vector2(19.2,-52.6),-PI*.5)
	var p=Vector2(-1.6,-54.6)
	if b.open(p,[2.,.5],.9,.1):
		var g=wood(b,p,.9)
		for s in [-1,1]:
			for z in [-.6,.6]:g.rod(Vector3(s*1.8,0,z),Vector3(s*1.8,2.5,-z*.1),.08,"5f4e39",1.,6)
		g.rod(Vector3(-2.2,2.42,0),Vector3(2.2,2.42,0),.09,"6d5940",1.,6)
		for k in 4:
			g.solid(Vector3(k*.95-1.4,1.55,0),Vector3(.42,1.5,.5),["7a5a42","6b4c38","84644a","5f4433"][k],.4,Vector3(0,k*.7,0),8)
			antlers(g,Vector3(k*.95-1.4,.8,.1),.6,k)
		b.wall(p,.9,Vector2(2.,.5))

# ---- mill ------------------------------------------------------------------
static func mill(b):
	Pine.burner(b,Vector2(-88,-59.4))
	spar(b,Vector2(-128,-34),Vector2(-92.6,-33.4))
	logtruck(b,Vector2(-100.4,-38.2),.04)

# A stripped pine as a crane mast. From its cable a trunk still hangs over the
# yard, and nobody has dared to let it down.
static func spar(b,p,q):
	var g=wood(b,p)
	g.rod(Vector3.ZERO,Vector3(.2,12.6,0),.42,"7d684c",.6,9)
	for y in [10.8,11.9]:g.rod(Vector3(.17,y,0),Vector3(.18,y+.2,0),.36,P.RUST,1.,9)
	for k in 5:P.rock(g,Vector3(cos(k*1.3)*.6,0,sin(k*1.3)*.6),Vector3(.6,.4,.5),STONE[k%3],k)
	b.wall(p,0.,Vector2(.45,.45))
	g=at(b,p)
	for a in [2.4,3.9,5.2]:g.rod(Vector3(.2,12.2,0),Vector3(cos(a)*8.,.2,sin(a)*7.),.022,"2a2829",1.,3)
	P.ring(g,Vector3(.5,11.6,0),.3,.06,"4b4a46",10,Vector3.BACK)
	# The far end: two crossed legs.
	g=wood(b,q)
	for s in [-1,1]:g.rod(Vector3(0,0,s*1.5),Vector3(0,5.8,-s*.2),.17,"6d5940",.9,7)
	for s in [-1,1]:b.wall(q+Vector2(0,s*1.5),0.,Vector2(.2,.2))
	var from=Vector3(p.x+.5,11.4,p.y)
	var to=Vector3(q.x,5.7,q.y)
	var last=from
	for k in range(1,13):
		var u=k/12.
		var next=from.lerp(to,u)-Vector3(0,7.*u*(1.-u),0)
		b.own(Vector2(next.x,next.z))
		b.hard.at()
		b.hard.rod(last,next,.03,"2a2829",1.,4)
		last=next
	var mid=from.lerp(to,.55)-Vector3(0,1.73,0)
	g=wood(b,Vector2(mid.x,mid.z),.35,mid.y-2.3)
	g.rod(Vector3(-3.8,0,0),Vector3(3.8,.35,0),.52,"6b4f3a",.86,10)
	g.rod(Vector3(-3.84,0,0),Vector3(-3.8,0,0),.46,Pine.CUT,1.,10)
	g.rod(Vector3(3.8,.35,0),Vector3(3.84,.35,0),.4,Pine.CUT,1.,10)
	g=at(b,Vector2(mid.x,mid.z),.35,mid.y-2.3)
	for x in [-1.8,1.8]:
		g.rod(Vector3(x,.2,0),Vector3(0,2.3,0),.03,"4b4a46",1.,4)
		P.ring(g,Vector3(x,.16,0),.56,.04,"4b4a46",10,Vector3.RIGHT)
	g.solid(Vector3(0,2.34,0),Vector3(.5,.4,.24),P.RUST,.8)

# A trailer still loaded, chained and never driven off.
static func logtruck(b,p,yaw):
	if not b.open(p,[5.4,1.3],yaw,.05,true):
		b.missed.append(["logtruck",p])
		return
	var g=at(b,p,yaw)
	g.box(Vector3(-.9,.86,0),Vector3(8.,.2,1.1),"3b3a38")
	for x in [-4.1,-2.9,1.]:
		for s in [-1,1]:tyre(g,Vector3(x,.5,s*.95),.5,.34)
	for s in [-1,1]:tyre(g,Vector3(4.2,.5,s*.98),.5,.32)
	g.box(Vector3(4.,1.7,0),Vector3(2.,1.9,2.2),"8a4a34")
	g.box(Vector3(5.1,1.2,0),Vector3(.5,.9,2.),"7a4030")
	g.box(Vector3(5.02,2.1,0),Vector3(.06,.7,1.9),"26333a")
	for s in [-1,1]:g.box(Vector3(4.2,2.1,s*1.12),Vector3(1.1,.66,.05),"26333a")
	g.box(Vector3(3.9,2.7,0),Vector3(1.8,.12,2.1),"9a5a3c")
	g.rod(Vector3(2.85,1.,.9),Vector3(2.85,3.3,.9),.09,"4b4a46",1.,7)
	for x in [-4.,-1.,1.8]:
		for s in [-1,1]:g.rod(Vector3(x,.9,s*1.2),Vector3(x,2.5,s*1.24),.07,P.RUST,1.,5)
	P.grime(g,Vector3(3.2,2.6,1.12),Vector3(4.9,2.6,1.12),.8,6,P.RUST)
	g=wood(b,p,yaw)
	for v in [[-.8,0],[0.,0],[.8,0],[-.4,1],[.42,1],[0.,2]]:
		var z=v[0]
		var y=1.36+v[1]*.66
		g.rod(Vector3(-4.7+.2*sin(z*5.),y,z),Vector3(2.5+.2*cos(z*4.),y+.03,z),.38,LOGS[int(absf(z*5.)+v[1])%3],.94,9)
		g.rod(Vector3(-4.76+.2*sin(z*5.),y,z),Vector3(-4.7+.2*sin(z*5.),y,z),.33,Pine.CUT,1.,9)
	b.wall(p,yaw,Vector2(5.3,1.25))

# ---- the giants ------------------------------------------------------------
# [x, y, radius, height, kind], see area_pine.gd.
static func giant(b,v):
	var p=Vector2(v[0],v[1])
	var r=v[2]
	var h=v[3]
	var kind=v[4]
	var n=p.x*.31+p.y*.17
	b.wall(p,0.,Vector2.ONE*r*.84)
	b.wall(p,PI*.25,Vector2.ONE*r*.84)
	var g=wood(b,p)
	g.solid(Vector3(0,h*.5,0),Vector3(r*2.,h,r*2.),"5a4434",.88,Vector3.ZERO,14)
	# Bark in deep ridges, moss on the shaded side.
	for k in 18:
		var a=k*TAU/18.+n
		var y=h*(.5+.04*sin(k*3.))
		var q=Vector3(cos(a)*r*.95,y,sin(a)*r*.95)
		g.box(q,Vector3(.2,h*(.92+.06*sin(k*2.)),r*.26),["6b5140","4d392c","5f4736"][k%3],Vector3(0,-a,.06*r/h))
		if sin(a)<-.1 and k%2:g.solid(Vector3(cos(a)*r*1.03,h*.3,sin(a)*r*1.03),Vector3(.3,h*.5,.7),"55603a",.5,Vector3(0,-a,0),7)
	for k in 8:
		var a=k*TAU/8.+n+.2*sin(k*3.)
		var far=r*(1.5+.35*absf(sin(k*2.+n)))
		g.rod(Vector3(cos(a)*r*.7,.75,sin(a)*r*.7),Vector3(cos(a+.1)*far,.02,sin(a+.1)*far),r*.24,["5a4434","4d392c"][k%2],.25,6)
	match kind:
		0,3:
			g.solid(Vector3(0,h+.02,0),Vector3(r*1.72,.06,r*1.72),"a9855a",1.,Vector3.ZERO,14)
			for k in 4:P.ring(g,Vector3(.05*k,h+.05,.03*k),r*(.2+.19*k),.022,"8a6844",14,Vector3.UP,0.,TAU,3)
			for k in 3:
				var a=k*2.2+n
				g.box(Vector3(cos(a)*r*.4,h+.06,sin(a)*r*.4),Vector3(r*.7,.02,.05),"5a4030",Vector3(0,-a,0))
			if kind==0:
				# Boards the fellers stood on, still in their notches.
				g.box(Vector3(r*1.15,h*.6,.3),Vector3(1.5,.08,.3),TIMBER[0],Vector3(0,0,.05))
				g.box(Vector3(-.4,h*.62,r*1.1),Vector3(.3,.08,1.3),TIMBER[2],Vector3(.06,.2,0))
			else:seat(b,p,r,h)
		1,2:
			g.solid(Vector3(0,h+.02,0),Vector3(r*1.5,.08,r*1.5),"2b211c",1.,Vector3.ZERO,12)
			for k in 13:
				var a=k*TAU/13.+n
				var tall=.7+1.3*absf(sin(k*1.7+n))
				g.solid(Vector3(cos(a)*r*.8,h+tall*.42,sin(a)*r*.8),Vector3(r*.4,tall,.3),["8a6a48","6b5140","a9855a"][k%3],.12,Vector3(.12*sin(a),PI*.5-a,-.1*cos(a)),4)
			if kind==2:
				# Half felled: the notch, the long saw and a heap of chips.
				g.solid(Vector3(0,1.2,r*.8),Vector3(r*1.3,.7,r*.7),"a9855a",.7,Vector3.ZERO,8)
				g.solid(Vector3(0,1.24,r*.98),Vector3(r*1.1,.5,r*.5),"3a2b22",.8,Vector3.ZERO,8)
				var s=at(b,p)
				s.box(Vector3(.3,1.24,r*1.12),Vector3(4.2,.26,.03),"a5a59b",Vector3(0,0,.04))
				for k in 14:s.solid(Vector3(k*.3-1.65,1.08+.012*k,r*1.12),Vector3(.2,.14,.03),"8d8a86",.05,Vector3(PI,0,0),4)
				for x in [-1.9,2.5]:s.rod(Vector3(x,1.1,r*1.12),Vector3(x,1.6,r*1.12),.045,"8a6a4a",1.,6)
				for k in 12:
					var q=Vector3(sin(k*2.)*1.4,.05,r*1.5+.5*cos(k*3.))
					g.box(q,Vector3(.4,.08,.24),"b8945e",Vector3(0,k,.2*sin(k)))

# The stump that served as a table, with logs to sit on.
static func seat(b,p,r,h):
	for k in 5:
		var a=k*TAU/5.+.3
		var q=p+Vector2.from_angle(a)*(r+1.7)
		if b.area.road_gap(q)<.5 or not b.open(q,[.35,.35],0.,.05):continue
		var g=wood(b,q)
		g.rod(Vector3.ZERO,Vector3(0,.62,0),.34,LOGS[k%3],.98,9)
		g.rod(Vector3(0,.62,0),Vector3(0,.65,0),.29,Pine.CUT,1.,9)
		b.low(q,0.,Vector2(.3,.3))
	var g=wood(b,p)
	for k in 6:
		var a=k*1.05
		g.solid(Vector3(cos(a)*r*.55,h+.13,sin(a)*r*.55),Vector3(.16,.2,.16),["7d8f90","8a5a3a","c9c2ae"][k%3],.9,Vector3(0,0,1.4 if k==2 else 0.),7)
	g.box(Vector3(.2,h+.07,-.2),Vector3(1.3,.02,.9),"cdbf95",Vector3(0,.3,0))
	g.solid(Vector3(-.6,h+.3,.3),Vector3(.24,.44,.24),GLOW,.8,Vector3.ZERO,7)
	light(b,"embers",p+Vector2(-.6,.3),0.)

# The giant that came down: hollow, open to the sky on the side of the camera,
# and wide enough for two to walk through.
static func cradle(b,p,yaw,long):
	var n=int(long/1.9)
	var r=2.65
	for k in n:
		var q=off(p,yaw,((k+.5)/n-.5)*long,0)
		var g=wood(b,q,yaw)
		var w=long/n
		g.box(Vector3(0,.02,0),Vector3(w+.02,.06,4.1),["4a382b","54402f"][k%2])
		for s in [-1,1]:
			var arc=[.87,1.36,1.85,2.3] if s<0 else [.87,1.3]
			for j in arc.size():
				# The rim is torn, more so at both ends.
				if j==arc.size()-1 and (k*5+j)%3==0 or j>1 and k in [0,n-1]:continue
				var a=arc[j]
				var turn=atan2(s*sin(a),-cos(a))
				var way=Vector3(0,-cos(a),s*sin(a))
				g.box(Vector3(0,1.72,0)+way*r,Vector3(w+.04,.4,1.34),["5a4434","4d392c","6b5140"][(k+j)%3],Vector3(turn,0,0))
				g.box(Vector3(0,1.72,0)+way*(r-.24),Vector3(w+.02,.08,1.22),["8a6a48","7a5a3e"][(k+j)%2],Vector3(turn,0,0))
				if (k*3+j)%4==1:g.solid(Vector3(.2,1.72,0)+way*(r+.22),Vector3(1.4,.16,.9),"55603a",.8,Vector3(turn,0,0),7)
		if k%2==0:
			for j in 3:g.solid(Vector3(j*.4-.4,1.+.34*j,-r+.5),Vector3(.5,.1,.4),["c9a26a","b98a52","d6bd8a"][j],.8,Vector3.ZERO,7)
	for s in [-1,1]:b.wall(off(p,yaw,0,s*2.5),yaw,Vector2(long*.5,.35))
	for e in [-1,1]:
		var g=wood(b,off(p,yaw,e*long*.5,0),yaw)
		for k in 7:
			var a=.9+k*.22
			g.solid(Vector3(e*.35,1.72-cos(a)*r,-sin(a)*r),Vector3(1.1+.5*sin(k*2.),.24,.4),["8a6a48","5a4434"][k%2],.15,Vector3(0,0,-e*PI*.5),4)

# ---- ways over the water ---------------------------------------------------
# The beavers' own bridge: mud and sticks with a trodden crown.
static func dam(b,from,to,wide):
	var way=from.direction_to(to)
	var span=from.distance_to(to)
	var yaw=-way.angle()
	var n=int(span/1.1)
	for k in n:
		var g=earth(b,from+way*(k+.5)*span/n,yaw)
		g.solid(Vector3(0,-.62,.1*sin(k*2.)),Vector3(span/n+.5,1.3,wide+1.8),["57442f","4d3c2b","614d36"][k%3],.72,Vector3(0,.06*sin(k*3.),0),8)
		for j in 7:
			var s=1. if j%2 else -1.
			var z=s*(wide*.42+.36*fmod(j*.618+k*.37,1.)*2.)
			var a=k*1.3+j*2.1
			wood(b,from+way*(k+.5)*span/n,yaw).rod(Vector3(-.8*cos(a),-.5+.12*j,z-.4*sin(a)),Vector3(.9*cos(a),.1+.08*j,z+.5*sin(a)),.07,["7a6447","5a4636","8f7a5c"][(j+k)%3],.6,5)
	for s in [-1,1]:b.low(off((from+to)*.5,yaw,0,s*(wide*.5-.05)),yaw,Vector2(span*.5+.2,.14))
	# The lodge of the builders upstream.
	var home=from.lerp(to,.5)-Vector2(0,6.6)
	var g=earth(b,home,0.,-1.5)
	g.solid(Vector3(0,.8,0),Vector3(4.4,1.8,3.8),"4d3c2b",.3,Vector3.ZERO,10)
	for k in 26:
		var a=k*2.4
		wood(b,home,0.,-1.5).rod(Vector3(cos(a)*2.3,.2,sin(a)*2.),Vector3(cos(a+.6)*.5,1.9,sin(a+.6)*.5),.06,TIMBER[k%4],.6,5)

# The pine that fell across the arm of the lake and carries the boards.
static func fallen(b,from,to,wide):
	var way=from.direction_to(to)
	var yaw=-way.angle()
	var span=from.distance_to(to)
	var g=wood(b,off((from+to)*.5,yaw,0,-wide*.5-.55),yaw)
	g.rod(Vector3(-span*.5-.6,.1,0),Vector3(span*.5+2.4,-.2,0),.86,Pine.BARK,.55,12)
	for k in 9:
		var x=-span*.3+k*span*.085
		var s=-1. if k%2 else -.3
		g.rod(Vector3(x,.2,0),Vector3(x+.7,1.+.2*sin(k*2.),s*1.4),.11,"5a4434",.3,5)
	for k in 9:
		var a=k*TAU/9.
		g.rod(Vector3(-span*.5-.6,.2,0),Vector3(-span*.5-1.1,.3+cos(a)*1.9,sin(a)*1.7),.2,"4d392c",.2,5)
	g.solid(Vector3(-span*.5-.75,.4,0),Vector3(.7,2.2,2.2),"5b452f",.8,Vector3(0,0,.1),9)
	for k in 10:
		var u=k/10.
		for s in [-1,1]:g.solid(Vector3(span*.5-1.6+u*3.6,.2-.2*u,s*(.9-.6*u)),Vector3(.7,.3,1.6-u),Pine.NEEDLES[k%3][1],.3,Vector3(s*.3,0,0),5)

# ---- mirror lake -----------------------------------------------------------
static func lake(b,plan):
	island(b,plan.ISLAND)
	seaplane(b,Vector2(24.4,72.4),.42)
	for v in [[-42.4,61.6,-.86],[-42,70,-1.1],[-44.4,93.4,1.4],[49.4,96,-1.5]]:canoes(b,Vector2(v[0],v[1]),v[2])
	var p=Vector2(plan.HALLS[3][0],plan.HALLS[3][1])
	var yaw=deg_to_rad(plan.HALLS[3][2])
	for v in [[-2.9,-1.7,"3f6a78",.1],[2.4,-1.9,"9b4b34",-.12]]:
		var q=off(p,yaw,v[0],v[1])
		if b.open(q,[2.2,.9],yaw,.3,true):b.put(["boat",v[2]],q,yaw+v[3])
	# Hulls that never made it, and one that still floats.
	for v in [[-24,72,.5],[31,64,2.2],[-12,112,1.1],[26,104,2.8]]:
		var g=at(b,Vector2(v[0],v[1]),v[2],-1.5)
		g.solid(Vector3(0,.1,0),Vector3(4.2,.5,1.5),["7a4a36","55696c","6b7052"][int(v[2])%3],.7,Vector3(.5,0,.16),8)
		g.box(Vector3(0,.42,.1),Vector3(3.2,.05,1.),"3a3029",Vector3(.5,0,.16))
	for k in 26:
		# Lily leaves in the quiet corners.
		var a=k*2.4
		var c=[Vector2(-22,64),Vector2(33,53),Vector2(-30,102)][k%3]
		var g=earth(b,c+Vector2.from_angle(a)*sqrt(k)*1.1,a,-1.46)
		g.solid(Vector3.ZERO,Vector3(.8,.03,.7),["4f6540","5f7547","6b7a45"][k%3],.95,Vector3.ZERO,8)
		if k%5==0:g.solid(Vector3(.1,.12,0),Vector3(.24,.2,.24),"d9cfc0",.5,Vector3.ZERO,7)

# Letters of pale stone nobody answered.
const SOS=[[[1.4,-1.1],[.7,-1.3],[0,-1.],[.1,-.4],[.7,-.05],[1.3,.3],[1.4,.9],[.7,1.3],[0,1.1]],
	[[.7,-1.3],[.1,-.8],[0,0],[.1,.8],[.7,1.3],[1.3,.8],[1.4,0],[1.3,-.8]]]
static func island(b,line):
	var land=line.map(func(q):return Vector2(q[0],q[1]))
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var out=-a.direction_to(c).orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out,PackedVector2Array(land)):out=-out
		var n=int(a.distance_to(c)/1.5)
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			var free=not b.area.shapes.slice(2).any(func(s):return Geometry2D.is_point_in_polygon(p,s))
			P.rock(earth(b,p+out*.1),Vector3(0,-.85 if free else -1.1,0),Vector3(1.9,1.1,1.6),STONE[(k+i)%3],k+i)
			P.rock(earth(b,p+out*.9),Vector3(0,-1.6,0),Vector3(1.7,1.,1.4),STONE[(k+i+1)%3],k*2.+i)
			if free and (k+i)%2:b.put(["reeds",[1.6,.8]],p+out*1.8,a.direction_to(c).angle())
	for j in 3:
		for v in SOS[j%2]:
			var p=Vector2(1.6+j*2.4+v[0],88.6+v[1])
			P.rock(earth(b,p),Vector3(0,-.05,0),Vector3(.5,.26,.46),"d8d2c0",v[0]*7.+v[1])
	hearth(b,Vector2(-1.4,80))
	b.add(["tent","b0683a"],Vector2(12.4,78.4),.5,.1)
	b.add(["crates"],Vector2(1,75.6),.2,.1)
	b.add(["logs"],Vector2(-3.6,78),1.3,.1)
	b.add(["bag"],Vector2(9,81.6),.4,.1)
	b.add(["oak"],Vector2(14,88.6),0.,.1)
	b.add(["pine",5.],Vector2(-4.6,90),0.,.1)
	b.add(["pine",3.4],Vector2(1.6,93.6),0.,.1)

# A yellow floatplane, one wing in the water. It lies on the water's floor.
static func seaplane(b,p,yaw):
	var cream="c9bfa4"
	var sun="c08a2e"
	var g=at(b,p,yaw,-1.42)
	for s in [-1,1]:
		g.solid(Vector3(.2,.3,s*1.15),Vector3(5.8,.6,.72),cream,.8,Vector3(.05*s,0,.02),8)
		g.solid(Vector3(3.4,.42,s*1.15),Vector3(1.2,.5,.6),cream,.4,Vector3(0,0,-.5),7)
		for x in [-.8,1.4]:g.rod(Vector3(x,.6,s*1.1),Vector3(x*.8,1.5,s*.4),.06,"6d6a64",1.,5)
	g.rod(Vector3(-.6,2.,0),Vector3(2.5,1.95,0),.72,sun,.86,12)
	g.rod(Vector3(-.6,2.,0),Vector3(-4.9,2.35,0),.7,sun,.3,12)
	g.rod(Vector3(2.5,1.95,0),Vector3(3.2,1.93,0),.62,"3b3a38",.8,12)
	g.rod(Vector3(3.2,1.93,0),Vector3(3.5,1.93,0),.2,cream,.3,8)
	g.box(Vector3(3.36,1.93,0),Vector3(.06,2.3,.18),"2d2a29",Vector3(.7,0,0))
	g.box(Vector3(1.5,2.5,0),Vector3(1.6,.6,1.2),"2a3b42",Vector3(0,0,-.1))
	g.rod(Vector3(-1.6,2.1,0),Vector3(-1.1,2.06,0),.7,"8a3f30",1.02,12)
	# Wings: the near one snapped at the strut.
	g.box(Vector3(.7,2.95,-2.9),Vector3(1.7,.16,5.6),sun)
	g.box(Vector3(.7,2.96,-4.9),Vector3(1.72,.17,.7),"8a3f30")
	g.box(Vector3(.7,2.9,1.1),Vector3(1.7,.16,2.2),sun,Vector3(.12,0,0))
	g.box(Vector3(.9,1.5,3.3),Vector3(1.7,.16,3.1),sun,Vector3(.85,.1,0))
	for s in [-1,1]:g.rod(Vector3(.7,1.7,s*.6),Vector3(.7,2.85,s*2.1),.05,"6d6a64",1.,5)
	g.box(Vector3(-4.7,3.1,0),Vector3(1.,1.5,.12),sun,Vector3(0,0,.3))
	g.box(Vector3(-4.6,2.5,0),Vector3(.9,.1,3.),sun)
	P.grime(g,Vector3(-3.,2.4,.6),Vector3(1.,2.3,.72),.7,8,P.RUST)
	# Moored to a stake on the island.
	g=at(b,Vector2(17.4,78.2))
	g.rod(Vector3.ZERO,Vector3(.1,1.,0),.09,"5f4833",.9,6)
	var end=off(p,yaw,-2.,1.)-Vector2(17.4,78.2)
	g.rod(Vector3(.1,.9,0),Vector3(end.x,-.8,end.y),.03,"a08a5a",1.,4)

static func canoes(b,p,yaw):
	if not b.open(p,[2.4,.9],yaw,.1):
		b.missed.append(["canoes",p])
		return
	lay(b,"canoes",func(g):
		for x in [-1.3,1.3]:
			for s in [-1,1]:g.rod(Vector3(x,0,s*.7),Vector3(x,1.7,s*.5),.07,"5f4e39",1.,5)
			for y in [.5,1.2]:g.rod(Vector3(x,y,-.8),Vector3(x,y,.8),.06,"6d5940",1.,5)
		for j in 3:
			var c=["7d3f31","4f6a5a","a08a4c"][j]
			var y=[.78,.78,1.46][j]
			var z=[-.36,.36,0.][j]
			for k in 6:
				var a=[-2.4,-1.9,-1.,1.,1.9,2.4,2.4][k]
				var e=[-2.4,-1.9,-1.,1.,1.9,2.4,2.4][k+1]
				if e<=a:continue
				var w=[.2,.5,.64,.5,.2,.1][k]
				g.solid(Vector3((a+e)*.5,y,z),Vector3(e-a+.03,.34,w),c,.45,Vector3.ZERO,4)
			g.rod(Vector3(-2.4,y+.16,z),Vector3(2.4,y+.16,z),.03,"c9bfa4",1.,4)
	,p,yaw,"hard")
	b.wall(p,yaw,Vector2(2.3,.8))

# Skins on their frames around a fire, and a hut for the smoke.
static func trappers(b,c):
	hearth(b,c+Vector2(4.4,-4.2))
	for k in 6:
		var a=-2.9+k*.62
		var p=c+Vector2(cos(a)*11.6,sin(a)*9.)
		if b.area.road_gap(p)<1.4 or not b.open(p,[1.4,.5],-a+PI*.5,.2):
			b.missed.append(["hide",p.round()])
			continue
		var v=k%3
		lay(b,"hide %d"%v,func(g):hide(g,v),p,.25*sin(k*2.))
		b.wall(p,.25*sin(k*2.),Vector2(1.3,.16))
	var h=c+Vector2(-9.6,1.4)
	if b.open(h,[1.6,1.6],.3,.1):
		var g=wood(b,h,.3)
		g.solid(Vector3(0,1.3,0),Vector3(2.6,2.6,2.6),"5f4e39",.86,Vector3.ZERO,4)
		for k in 6:g.box(Vector3(k*.44-1.1,1.2,1.24),Vector3(.38,2.3,.06),LOGS[k%3],Vector3(-.09,0,0))
		g.solid(Vector3(0,3.,0),Vector3(3.2,1.,3.2),"4f4740",.2,Vector3.ZERO,4)
		g.box(Vector3(.3,1.,1.34),Vector3(.9,1.8,.06),"2b211c",Vector3(-.09,0,0))
		light(b,"embers",h+Vector2(0,1.9),0.)
		b.wall(h,.3,Vector2(1.35,1.35))
static func hide(g,v):
	for s in [-1,1]:g.rod(Vector3(s*1.2,0,0),Vector3(s*1.15,2.3,0),.07,TIMBER[v],1.,6)
	for y in [.35,2.15]:g.rod(Vector3(-1.4,y,0),Vector3(1.4,y+.05*s_(v),0),.06,TIMBER[v+1],1.,6)
	var c=["8a6a48","a08a68","6b4c38"][v]
	g.solid(Vector3(0,1.25,0),Vector3(1.7,.05,1.4),c,.9,Vector3(PI*.5,0,0),9)
	g.solid(Vector3(0,1.25,.03),Vector3(1.1,.04,.9),Color(c).lightened(.16),.9,Vector3(PI*.5,0,0),8)
	for k in 8:
		var a=k*TAU/8.
		g.rod(Vector3(cos(a)*.8,1.25+sin(a)*.66,0),Vector3(cos(a)*1.15,1.25+sin(a)*.9,0),.014,"c3b78f",1.,3)
static func s_(v):return 1. if v%2 else -1.

# ---- ranger post -----------------------------------------------------------
# The one plot with slabs and a fence. Tourists were stopped at the bar, lined
# up in their campers and examined in the tent.
static func post(b):
	Kit.chain(b,[[91,3],[98,8],[123,12],[141,9],[141,-40],[91,-40],[91,3]],[[14.7,7.4],[60,5.],[126,5.6],[173,5.6]],true,.22)
	Kit.slide(b,Vector2(104,9),-.16,7.,.78)
	Kit.booth(b,Vector2(98.2,3.6),0.,5.,.9,"STOP")
	b.keep(Vector2(104,6),Vector2(3.4,5.))
	b.keep(Vector2(91,-19),Vector2(2.6,2.8))
	b.keep(Vector2(116,-40),Vector2(2.8,2.6))
	Kit.parking(b,Vector2(98.6,-30),0.,4,.5,2.8,5.2)
	Kit.arrow(b,Vector2(104,1.4),PI)
	Kit.arrow(b,Vector2(97.4,-14),PI*.5)
	Kit.hatch(b,Vector2(112,-20.6),0.,Vector2(2.6,1.2))
	Kit.drain(b,Vector2(93,-21.4),Vector2(107,-21.4))
	Kit.manhole(b,Vector2(115.4,-6))
	Kit.words(b,Vector2(104,-4),0.,"STOP",Kit.PAINT,1.8)
	b.put(["helipad"],Vector2(126,-6),0.)
	for v in [[119,-13],[133,-13],[119,1],[133,1]]:
		var g=at(b,Vector2(v[0],v[1]))
		g.solid(Vector3(0,.12,0),Vector3(.4,.24,.4),Kit.YELLOW,.7,Vector3.ZERO,8)
		g.solid(Vector3(0,.28,0),Vector3(.2,.12,.2),"9fd6b0",.6,Vector3.ZERO,7)
	for v in [[120.2,-28],[120.2,-25],[128,-28.4],[128,-25.2]]:Plots.cot(b,Vector2(v[0],v[1]),0.,int(v[0]+v[1]))
	Kit.tunnel(b,Vector2(124,-26.6),0.,8.,4.2,"b9beae")
	Kit.tape(b,[[117.6,-21],[121,-20.6],[127.4,-20.6],[130.4,-21.6]])
	for v in [[95.6,-6.6,.1,0],[114.6,6.4,-.12,1],[131,5.4,.2,2]]:camper(b,Vector2(v[0],v[1]),v[2],v[3])
	Kit.jersey(b,[[108.6,-2],[108.6,4.6]])
	for v in [[93.6,-38,.7],[139,6,PI+.6],[118,-14.6,.2]]:Plots.strip_light(b,Vector2(v[0],v[1]),v[2])
	b.put(["mast",9.],Vector2(137.4,-1.4),0.)

# A camping van with its awning out and the door left open.
static func camper(b,p,yaw,n):
	if not b.open(p,[3.4,1.3],yaw,.05):
		b.missed.append(["camper",p])
		return
	var c=["c9c0a8","b9b8a6","c4a98a"][n]
	var g=at(b,p,yaw)
	g.box(Vector3(-.5,1.55,0),Vector3(4.7,2.1,2.2),c)
	g.box(Vector3(2.5,1.2,0),Vector3(1.5,1.4,2.1),c)
	g.box(Vector3(2.,2.35,0),Vector3(1.7,.6,2.1),Color(c).darkened(.06),Vector3(0,0,.12))
	g.box(Vector3(-.3,1.1,0),Vector3(5.12,.3,2.23),["8a4a34","4f6a5a","5a6f80"][n])
	g.box(Vector3(3.2,1.6,0),Vector3(.06,.6,1.8),"26333a",Vector3(0,0,.2))
	for s in [-1,1]:
		for x in [-2.1,-.6]:g.box(Vector3(x,1.85,s*1.12),Vector3(1.,.62,.04),"2a3b42")
		for x in [-1.9,2.3]:tyre(g,Vector3(x,.42,s*.96),.42,.28)
	g.box(Vector3(.75,1.4,1.12),Vector3(.8,1.7,.04),"1d2224")
	g.box(Vector3(1.4,1.4,1.45),Vector3(.05,1.7,.74),c,Vector3(0,.4,0))
	g.box(Vector3(-1.,2.45,1.75),Vector3(3.,.05,1.3),["b0683a","6e7d5a","8a5a4a"][n],Vector3(.22,0,.03))
	for x in [-2.4,.4]:g.rod(Vector3(x,0,2.3),Vector3(x,2.3,2.3),.03,"8b9092",1.,4)
	g.box(Vector3(-1.4,2.72,0),Vector3(.8,.24,.7),"8b9092")
	P.grime(g,Vector3(-2.7,2.5,1.12),Vector3(1.6,2.5,1.12),.9,9,"6b5a46")
	g.solid(Vector3(-1.4,.4,2.),Vector3(.5,.4,.5),"4f6f82",1.,Vector3.ZERO,4)
	b.wall(p,yaw,Vector2(3.2,1.15))

# ---- last camp -------------------------------------------------------------
# Sharpened trunks in a ring, points outward. On one side the ring lies flat.
static func camp(b,c,r):
	var n=int(TAU*r/2.4)
	for k in n:
		var a=k*TAU/n
		var p=c+Vector2.from_angle(a)*r
		var yaw=-a-PI*.5
		if b.area.road_gap(p)<1.1 or not b.area.inside(p):continue
		if a>.42 and a<1.02:
			if k%2:lay(b,"stakes flat",func(g):stakes(g,3),p+Vector2.from_angle(a)*-.8,yaw+.3*sin(k),"shells")
			continue
		if not b.open(p,[1.,.3],yaw,.02):continue
		var v=k%3
		lay(b,"stakes %d"%v,func(g):stakes(g,v),p,yaw)
		b.low(p,yaw,Vector2(1.25,.3))
	hut_ring(b,c)
	bonfire(b,c+Vector2(3.4,1.))
	table(b,c+Vector2(1.4,7.6),.12,2.4)
	table(b,c+Vector2(4.6,-6.),-.3,2.1)
	stand(b,c+Vector2(5.8,-12.4))
	# What came through the gap.
	for k in 7:
		var q=c+Vector2.from_angle(.72)*(9.+k*1.6)+Vector2(sin(k*2.)*1.2,cos(k*3.))
		P.rock(earth(b,q),Vector3(0,-.04,0),Vector3(.8,.24,.6),["4a3a2a","5b4632"][k%2],k)

static func stakes(g,v):
	# Seen from inside the ring: -z leans outward.
	for k in 6:
		var x=k*.42-1.05
		if v==3:
			g.rod(Vector3(x,.14,-1.3+.3*sin(k*2.)),Vector3(x+.3*sin(k*3.),.2,1.+.3*cos(k)),.13,LOGS[k%3],.1,6)
			continue
		var h=1.35+.35*absf(sin(k*2.3+v))
		g.rod(Vector3(x,-.1,.35),Vector3(x+.05*sin(k*3.+v),h,-.55),.14,LOGS[(k+v)%3],.8,6)
		g.rod(Vector3(x+.05*sin(k*3.+v),h,-.55),Vector3(x+.06*sin(k*3.+v),h+.42,-.83),.115,Pine.CUT,.05,6)
	if v!=3:
		g.rod(Vector3(-1.25,.7,.08),Vector3(1.25,.74,.08),.09,"5a4636",1.,6)
		if v==1:g.box(Vector3(.2,1.,.02),Vector3(.7,.44,.04),"8a7a5c",Vector3(-.5,0,.1))

static func hut_ring(b,c):
	var tints=["927c54","7f8a62","4f7a78","a5603f","8c8068","6f7a5a"]
	var i=0
	for a in [-2.36,-.82,-.26,.12,1.7,3.42,2.98]:
		var p=c+Vector2.from_angle(a)*10.6
		i+=1
		if b.area.road_gap(p)<1.9:continue
		b.add(["tent",tints[i%6]],p,-(c-p).angle(),.1)
	b.add(["bed"],c+Vector2(-6.4,3.4),.6,.1)
	b.add(["laundry"],c+Vector2(8.6,5.4),1.2,.1)

static func bonfire(b,p):
	var g=wood(b,p)
	for k in 11:
		var a=k*TAU/11.
		g.rod(Vector3(cos(a)*1.5,0,sin(a)*1.5),Vector3(cos(a+.3)*.16,2.7+.4*sin(k*2.),sin(a+.3)*.16),.13,"2b2421" if k%3 else "4d392c",.6,6)
	for k in 9:g.solid(Vector3(sin(k*2.4)*.8,.12,cos(k*2.4)*.8),Vector3(.5,.24,.4),["ff8a3c","5d2a1c","c24a22"][k%3],.5,Vector3(0,k,0),6)
	for k in 14:P.rock(earth(b,p),Vector3(cos(k*.45)*2.,0,sin(k*.45)*2.),Vector3(.5,.32,.44),STONE[k%3],k)
	light(b,"embers",p,0.)
	b.wall(p,0.,Vector2(1.3,1.3))
	# A sofa carried out here, and trunks to sit on.
	for v in [[-3.4,1.4,1.2],[1.,3.5,.1],[-1.6,-3.4,2.9]]:
		var q=p+Vector2(v[0],v[1])
		if not b.open(q,[1.1,.4],v[2],.05):continue
		if v[2]>2.:
			var s=at(b,q,v[2])
			s.box(Vector3(0,.3,0),Vector3(2.1,.44,.9),"7a3f38")
			s.box(Vector3(0,.7,-.38),Vector3(2.1,.7,.24),"6b362f",Vector3(-.15,0,0))
			for x in [-1.,1.]:s.box(Vector3(x,.52,0),Vector3(.24,.5,.9),"6b362f")
			b.low(q,v[2],Vector2(1.1,.5))
		else:
			Pine.trunk(b,q,v[2],1.2,.24)
			b.low(q,v[2],Vector2(1.2,.25))

# A hunting stand beside the gate: four legs, a box and a ladder.
static func stand(b,p):
	if not b.open(p,[1.2,1.2],0.,.1):
		b.missed.append(["stand",p])
		return
	var g=wood(b,p,.2)
	for x in [-1,1]:
		for z in [-1,1]:g.rod(Vector3(x*1.1,0,z*1.1),Vector3(x*.85,4.,z*.85),.11,LOGS[1],.9,7)
		g.rod(Vector3(x*1.05,.6,1.05),Vector3(x*.9,3.4,-.9),.05,"5f4e39",1.,5)
	g.box(Vector3(0,4.,0),Vector3(2.3,.14,2.3),"6d5940")
	for s in [-1,1]:
		g.box(Vector3(s*1.05,4.5,0),Vector3(.09,.9,2.1),"5f5a40")
		g.box(Vector3(0,4.5,s*1.05),Vector3(2.1,.9,.09),"5f5a40")
	for x in [-1,1]:g.rod(Vector3(x,4.,-1.),Vector3(x,6.,-1.),.06,"5f4e39",1.,5)
	g.box(Vector3(0,5.95,-.5),Vector3(2.7,.1,1.6),"4f4740",Vector3(-.2,0,0))
	P.ladder(g,Vector3(0,.1,1.7),Vector3(0,4.1,1.1),.5,9,"6d5940")
	for x in [-1,1]:
		for z in [-1,1]:b.wall(off(p,.2,x*1.1,z*1.1),.2,Vector2(.16,.16))
	light(b,"flood",p+Vector2(0,1.),0.)

# ---- hollow lane -----------------------------------------------------------
# Every door of the village stands around the chapel. Towards the camera they
# lie on their side, so whoever is inside stays in sight.
const DOORS=["7d4a3a","4f6a70","8a7a4c","a49a84","55604a","6a5a62","8a5a3a"]
static func village(b):
	Pine.chapel(b,Vector2(107,78),0.)
	var c=Vector2(107,82.4)
	var r=11.
	var n=int(TAU*r/2.7)
	for k in n:
		var a=(k+.5)*TAU/n
		if [PI*.5,PI*1.16,TAU-.1].any(func(v):return absf(a-v)*r<2.5):continue
		var p=c+Vector2.from_angle(a)*r
		var yaw=-a-PI*.5
		var v=k%4+(4 if sin(a)>.3 else 0)
		if not b.open(p,[1.2,.2],yaw,.02):continue
		lay(b,"doors %d"%v,func(g):doors(g,v%4,v>3),p,yaw)
		if v>3:b.low(p,yaw,Vector2(1.35,.2))
		else:b.wall(p,yaw,Vector2(1.35,.2))
	for v in [PI*.5,PI*1.16,TAU-.1]:b.keep(c+Vector2.from_angle(v)*r,Vector2(1.9,1.9),0.)
	well(b,Vector2(96,97.6))
	# Candles on the steps, long burnt down, and shoes in a row.
	var g=wood(b,Vector2(107,87.6))
	for k in 11:
		var h=.1+.12*absf(sin(k*2.))
		g.solid(Vector3((k-5)*.26,h*.5,.2*sin(k*3.)),Vector3(.09,h,.09),"e6dcc0",.9,Vector3.ZERO,6)
		if k%3==0:g.solid(Vector3((k-5)*.26,h+.05,.2*sin(k*3.)),Vector3(.05,.09,.05),"ffb35c",.2,Vector3.ZERO,5)
	light(b,"embers",Vector2(107,87.6),0.)

static func doors(g,v,flat):
	if flat:
		for j in 2:
			var c=DOORS[(v*2+j*3)%7]
			var x=.04*sin(v+j)
			g.box(Vector3(x,.24+j*.44+.0,.05*j),Vector3(2.5,.42,.09),c,Vector3(.06*(j*2-1),0,.02*sin(v*2.+j)))
			for k in 2:g.box(Vector3(x-.6+k*1.2,.24+j*.44,.06+.05*j),Vector3(.9,.24,.03),Color(c).darkened(.14))
			g.solid(Vector3(x+1.05,.24+j*.44,.12),Vector3(.09,.09,.12),"b9a04c",.8,Vector3.ZERO,6)
		for x in [-1.05,1.05]:g.rod(Vector3(x,0,-.16),Vector3(x,1.1,-.12),.07,"5f4e39",1.,6)
		return
	for j in 3:
		var c=DOORS[(v*3+j*2)%7]
		var x=j*.88-.88
		var y=1.02+.05*sin(v*3.+j)
		var lean=Vector3(.05*sin(j*2.+v),0,.05*sin(j*3.+v*2.))
		var old=P.turn(g,Vector3(x,y,.04*(j%2)),lean)
		g.box(Vector3.ZERO,Vector3(.84,2.04,.09),c)
		for s in [-1,1]:
			# Panels on both faces.
			for q in 2:g.box(Vector3((q-.5)*.36,-.46,s*.05),Vector3(.26,.76,.03),Color(c).darkened(.16))
			if (v+j)%3:
				for q in 2:g.box(Vector3((q-.5)*.36,.5,s*.05),Vector3(.26,.8,.03),Color(c).darkened(.16))
			else:g.box(Vector3(0,.56,s*.05),Vector3(.56,.6,.03),"2a3b42")
			g.solid(Vector3(.33,0,s*.09),Vector3(.08,.08,.1),"b9a04c",.8,Vector3.ZERO,6)
		if (v+j)%4==0:g.box(Vector3(0,.2,.075),Vector3(.3,.16,.02),"d8d2bd")
		g.frame=old
	g.box(Vector3(0,1.5,-.14),Vector3(2.7,.16,.08),"6d5940",Vector3(0,0,.03))
	for x in [-.9,.95]:g.rod(Vector3(x,1.6,-.12),Vector3(x,0,-.95),.06,"5f4e39",1.,5)

static func well(b,p):
	if not b.open(p,[1.,1.],0.,.05):
		b.missed.append(["well",p])
		return
	var g=wood(b,p)
	for j in 2:
		for k in 10:
			var a=(k+.5*j)*TAU/10.
			g.solid(Vector3(cos(a)*.95,.22+j*.42,sin(a)*.95),Vector3(.6,.42,.36),STONE[(k+j)%3],.92,Vector3(0,PI*.5-a,0),4)
	g.solid(Vector3(0,.5,0),Vector3(1.5,.06,1.5),"14181a",1.,Vector3.ZERO,12)
	for s in [-1,1]:g.rod(Vector3(s*1.05,0,0),Vector3(s*1.,2.4,0),.09,"5f4e39",1.,6)
	g.rod(Vector3(-1.2,1.7,0),Vector3(1.2,1.7,0),.1,"6d5940",1.,7)
	for s in [-1,1]:g.box(Vector3(0,2.5,s*.42),Vector3(2.5,.08,1.),"5a5048",Vector3(s*.6,0,0))
	g.rod(Vector3(.2,1.7,0),Vector3(.2,1.1,0),.02,"a08a5a",1.,4)
	g.solid(Vector3(.2,.98,0),Vector3(.34,.32,.34),"7a6447",1.15,Vector3.ZERO,8)
	b.wall(p,0.,Vector2(1.05,1.05))
