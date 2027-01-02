extends RefCounted
# Set pieces of Fort Bastion. `b` is the builder in area_build.gd. Local x runs
# to the right and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Props=preload("res://old/street_props.gd")
const Monuments=preload("res://old/monuments.gd")
const Garage=preload("res://old/garage.gd")
const Geo=preload("res://old/geometry.gd")
const BRICK=["7d5243","74493c","855a49"]
const QUOIN="9c9486"          # greyer than the plaster paints, so it reads as stone
const TURF=["6f6044","6b5b40","736544"]
const CONC=["8b8677","827d70","938d7d"]
const DRAB="5f6248"

static func at(b,p,yaw=0.,y=0.):return Parts.at(b,p,yaw,y)
static func stone(b,p,yaw=0.,y=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,y,p.y),yaw)
	return b.shells
static func earth(b,p,yaw=0.,y=0.):
	b.own(p)
	b.arena.stock.at(Vector3(p.x,y,p.y),yaw)
	return b.arena.stock
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

# ---- the star --------------------------------------------------------------
# Where the roads cut the trace: [point, yaw of the wall, width, is a gate].
static func openings(area,trace):
	var out=[]
	for r in area.roads:
		for i in r.points.size()-1:
			for k in trace.size():
				var a=trace[k]
				var c=trace[(k+1)%trace.size()]
				var q=Geometry2D.segment_intersects_segment(r.points[i],r.points[i+1],a,c)
				if q!=null:out.append([q,-a.direction_to(c).angle(),(r.half+1.1)*2. if r.ground==0 else 8.4,r.ground==0])
	return out

static func ramparts(b,trace,holes):
	for i in trace.size():
		var a=trace[i]
		var c=trace[(i+1)%trace.size()]
		var way=a.direction_to(c)
		var span=a.distance_to(c)
		var yaw=-way.angle()
		# Lower where the wall stands between the camera and the yard.
		var tall=lerpf(2.7,1.75,smoothstep(-.35,.55,-way.x))
		var cuts=[]
		for h in holes:
			var q=Geometry2D.get_closest_point_to_segment(h[0],a,c)
			if q.distance_to(h[0])<.3:cuts.append([a.distance_to(q)-h[2]*.5,a.distance_to(q)+h[2]*.5,h[3]])
		cuts.sort_custom(func(u,v):return u[0]<v[0])
		cuts.append([span,span,true])
		var from=0.
		var worn=false
		for cut in cuts:
			var wide=cut[0]-from
			var n=maxi(1,roundi(wide/2.4))
			for k in n if wide>.4 else 0:
				var w=wide/n
				var x=from+(k+.5)*w
				var h=1.
				if worn and from>0.:h=minf(h,.34+.2*k)
				if not cut[2]:h=minf(h,.34+.2*(n-1-k))
				course(b,a+way*x,yaw,w,tall*minf(1.,h),h<1.,k)
			from=cut[1]
			worn=not cut[2]
		# Cut stone on the corners, a sentry turret on every salient.
		var g=earth(b,a,yaw)
		for k in 4:g.box(Vector3(0,.35+k*tall/4.,-.7),Vector3(1.75-(k%2)*.3,tall/4.-.04,1.5+(k%2)*.3),Color(QUOIN).darkened(.05*(k%3)))
		g.box(Vector3(0,tall+.3,-.7),Vector3(2.1,.2,2.),QUOIN)
		b.wall(a+way.orthogonal()*-.4,yaw,Vector2(.95,1.1))
		if i%5==2:turret(b,a+way.orthogonal()*-.9,tall)

# One bay: battered brick outside, stone cap, and a turfed bank behind it.
static func course(b,p,yaw,w,h,broken,k):
	var n=int(absf(p.x*3.+p.y*7.))
	var c=Color(BRICK[n%3])
	var g=stone(b,p,yaw)
	g.box(Vector3(0,h*.5,-.85),Vector3(w+.02,h,.62),c,Vector3(.09,0,0))
	var e=earth(b,p,yaw)
	e.box(Vector3(0,.22,-1.12),Vector3(w+.02,.44,.5),Color(QUOIN).darkened(.2))
	if broken:
		for j in 3:g.box(Vector3((j-1)*w*.32,h+.1,-.8),Vector3(w*.28,.34*((n+j)%3)*.6+.1,.5),c.lightened(.05*j),Vector3(.1,.2*sin(n+j),.12*sin(j*3.+n)))
	else:
		e.box(Vector3(0,h*.72,-1.),Vector3(w,.12,.5),QUOIN)
		e.box(Vector3(0,h+.08,-.78),Vector3(w-.03,.2,.86),Color(QUOIN).lightened(.05*(n%2)))
		# Embrasures in the parapet.
		if k%3!=1:g.box(Vector3(0,h+.42,-.8),Vector3(w-.02,.52,.6),c.darkened(.08))
		if n%4==0:P.stain(g,Vector3(.2,h*.5,-1.2),Vector2(.4,1.),"4c4a38")
	for j in 2:if (n+j)%3==0:g.box(Vector3((j-.5)*w*.6,h*(.35+.2*j),-1.17),Vector3(.7,.2,.06),Color(c).darkened(.25))
	g=earth(b,p,yaw)
	var top=h*.8
	var v=[Vector3(-w*.5-.02,top,-.6),Vector3(w*.5+.02,top,-.6),Vector3(w*.5+.02,top*.96,.45),Vector3(-w*.5-.02,top*.96,.45),Vector3(w*.5+.02,-.05,1.55),Vector3(-w*.5-.02,-.05,1.55)]
	var t=Color(TURF[n%3])
	quad(g,v[0],v[1],v[2],v[3],Color("85754f").darkened(.06*(n%3)))
	quad(g,v[3],v[2],v[4],v[5],t)
	for s in [0,1]:
		var q=[v[1],v[2],v[4],Vector3(w*.5+.02,-.05,-.6)] if s else [v[0],Vector3(-w*.5-.02,-.05,-.6),v[5],v[3]]
		g.tri(g.frame*q[0],g.frame*q[2],g.frame*q[1],t.darkened(.2))
		g.tri(g.frame*q[0],g.frame*q[3],g.frame*q[2],t.darkened(.2))
	for j in 3:P.grass(g,Vector3(sin(n+j*2.)*w*.4,top*[.42,.7,.1][j],[1.,.6,1.5][j]),1.25,(n+j)%3>0)
	if not broken and n%5==1:P.sandbags(g,Vector3(-.9,top,-.35),Vector3(.9,top,-.35),2)
	if h>1.1:b.wall(off(p,yaw,0,.05),yaw,Vector2(w*.5+.03,1.2))
	else:b.low(off(p,yaw,0,-.2),yaw,Vector2(w*.5+.03,.9))

static func quad(g,a,c,d,e,tint):
	var t=g.frame
	g.tri(t*a,t*c,t*d,tint)
	g.tri(t*a,t*d,t*e,tint)

static func turret(b,p,h):
	var g=stone(b,p,0.)
	g.solid(Vector3(0,h*.5+.3,0),Vector3(1.9,h+.6,1.9),BRICK[0],1.1,Vector3.ZERO,10)
	earth(b,p).solid(Vector3(0,h+.75,0),Vector3(2.5,.3,2.5),QUOIN,1.,Vector3.ZERO,10)
	g.solid(Vector3(0,h+1.55,0),Vector3(2.1,1.4,2.1),BRICK[2],1.,Vector3.ZERO,10)
	for k in 5:g.box(Vector3(cos(k*TAU/5.+.6)*1.02,h+1.6,sin(k*TAU/5.+.6)*1.02),Vector3(.1,.6,.34),"22201f",Vector3(0,-k*TAU/5.-.6,0))
	g.solid(Vector3(0,h+2.6,0),Vector3(2.6,.9,2.6),"5b554b",.12,Vector3.ZERO,10)
	g.solid(Vector3(0,h+3.1,0),Vector3(.26,.4,.26),QUOIN,.6)

# Two towers and an arch over the road, the wings of the gate torn open.
static func gatehouse(b,h,out):
	var yaw=h[1]
	var g=stone(b,h[0],yaw)
	var e=earth(b,h[0],yaw)
	var w=h[2]*.5
	for s in [-1,1]:
		var x=s*(w+.95)
		g.box(Vector3(x,1.9,-.1),Vector3(2.3,3.8,2.8),BRICK[1])
		for k in 5:
			e.box(Vector3(x-s*1.05,.4+k*.76,-1.42),Vector3(.55-(k%2)*.16,.62,.24),Color(QUOIN).darkened(.04*k))
			e.box(Vector3(x-s*1.05,.4+k*.76,1.22),Vector3(.55-(k%2)*.16,.62,.24),Color(QUOIN).darkened(.04*k))
		e.box(Vector3(x,3.9,-.1),Vector3(2.65,.26,3.15),QUOIN)
		for u in [-.85,0.,.85]:
			for z in [-1.35,1.15]:g.box(Vector3(x+u,4.3,z),Vector3(.55,.6,.42),BRICK[2])
		for z in [-1.53,1.33]:g.box(Vector3(x,2.3,z),Vector3(.24,1.1,.06),"22201f")
		b.wall(off(h[0],yaw,x,-.1),yaw,Vector2(1.2,1.42))
		# A wing of the gate on its last hinge.
		var a=Vector3(s*w,1.4,1.6+(.5 if s<0 else 0.))
		var m=at(b,h[0],yaw)
		var old=P.turn(m,a,Vector3(0,s*(.24 if s>0 else .5),(.0 if s>0 else .08)))
		m.box(Vector3(0,0,.7),Vector3(.16,2.6,2.7),"4a5040")
		for y in [-.9,0.,.9]:m.box(Vector3(-s*.1,y,.7),Vector3(.06,.16,2.72),"33352d")
		for z in [-.4,.7,1.8]:m.box(Vector3(-s*.1,0,z),Vector3(.06,2.6,.12),"33352d")
		m.frame=old
		b.wall(off(h[0],yaw,s*w,2.5),yaw,Vector2(.16,1.1))
	# Arch in seven stones, thin enough to see the road through.
	for k in 9:
		var a=PI*(k+.5)/9.
		g.box(Vector3(-cos(a)*w*1.02,2.9+sin(a)*1.5,-.1),Vector3(w*.42,.62,1.15),Color(BRICK[k%3]),Vector3(0,0,PI*.5-a))
	g.box(Vector3(0,4.9,-.1),Vector3(w*1.7,.5,1.),BRICK[0])
	e.box(Vector3(0,5.22,-.1),Vector3(w*1.8,.16,1.2),QUOIN)
	e.box(Vector3(0,4.6,.62),Vector3(1.5,1.1,.12),QUOIN)
	g.box(Vector3(0,4.6,.7),Vector3(1.1,.75,.06),"6b3a30")
	for k in 4:at(b,h[0],yaw).rod(Vector3((k-1.5)*w*.42,4.6,-.4),Vector3((k-1.5)*w*.42,3.5+.2*(k%2),-.4),.05,P.IRON,1.,4)
	for s in [-1,1]:
		var q=off(h[0],yaw,s*(w+.2)*.98,out*4.6)
		if b.open(q,[.8,.5],yaw,.05):b.put(["bags"],q,yaw)

# What the shells brought down: bricks fanned outwards, lanes free between them.
static func breach(b,h):
	for k in 26:
		var z=b.rng.randf_range(-6.,5.)
		var x=b.rng.randf_range(-1.,1.)*(h[2]*.5+.6+absf(z)*.2)
		var p=off(h[0],h[1],x,z)
		var g=stone(b,p,b.rng.randf()*TAU,b.area.height(p))
		var s=b.rng.randf_range(.3,.9)
		if absf(x)<1.9:s*=.35
		if k%3:g.box(Vector3(0,s*.2,0),Vector3(s,s*.55,s*.7),Color(BRICK[k%3]).darkened(b.rng.randf()*.2),Vector3(b.rng.randf()*.5,0,b.rng.randf()*.4))
		else:g.solid(Vector3(0,s*.16,0),Vector3(s*1.5,s*.5,s*1.2),"7d6a55",.55,Vector3.ZERO,7)
	for s in [-1,1]:
		var p=off(h[0],h[1],s*(h[2]*.5+.1),.6)
		var g=earth(b,p,h[1])
		for j in 6:g.solid(Vector3(sin(j*2.4)*.8,.22,cos(j*2.4)*1.1),Vector3(1.1,.6,.9),[BRICK[0],"80705a",QUOIN][j%3],.5,Vector3(0,j,0),7)
		b.low(p,h[1],Vector2(.7,1.2))

# ---- inside ----------------------------------------------------------------
# Magazine under turf: concrete face, steel doors, a mound over the vault.
static func magazine(b,p,yaw,blown=false):
	if not b.open(p,[3.,3.4],yaw,.1):
		b.missed.append(["magazine",p])
		return
	var g=earth(b,p,yaw)
	if not blown:
		for k in 4:
			var r=[1.,.86,.62,.3][k]
			g.solid(Vector3(0,[.45,1.2,1.85,2.3][k],-.5),Vector3(7.4*r,.95,7.*r),TURF[k%3],.84,Vector3.ZERO,12)
		for k in 14:P.grass(g,Vector3(sin(k*2.4)*2.4,1.1+.5*absf(cos(k)),cos(k*2.4)*2.-.6),1.2,k%3>0)
	else:
		for k in 11:
			var a=k*TAU/11.
			if k in [2,3]:continue
			g.solid(Vector3(cos(a)*2.8,.5,sin(a)*2.7-.4),Vector3(2.1,1.3+.5*sin(k*3.),1.8),TURF[k%3] if k%2 else "5c4a36",.5,Vector3(0,k,0),8)
		P.stain(g,Vector3(0,0,-.3),Vector2(5.2,5.),"2b2622",.3)
	for s in [-1,1]:
		g.box(Vector3(s*2.1,1.25,2.9),Vector3(1.9,2.5,.45),CONC[0])
		g.box(Vector3(s*3.3,.8,3.4),Vector3(.4,1.6,1.5),CONC[1],Vector3(0,s*.35,0))
	if not blown:
		g.box(Vector3(0,2.45,2.9),Vector3(6.2,.5,.5),CONC[2])
		g.box(Vector3(0,2.76,2.95),Vector3(6.5,.14,.8),QUOIN)
		for s in [-1,1]:
			g.box(Vector3(s*.56,1.1,2.88),Vector3(1.06,2.2,.14),DRAB)
			for y in [.4,1.1,1.8]:g.box(Vector3(s*.56,y,2.97),Vector3(1.06,.09,.04),"44463a")
		g.solid(Vector3(0,3.2,-.8),Vector3(.5,.9,.5),"6d6a64",.9)
		P.hazard(at(b,p,yaw),Vector3(0,2.45,3.17),3.,.26,9)
	else:
		g.box(Vector3(-.6,.5,1.4),Vector3(2.6,.4,1.2),CONC[2],Vector3(.5,.3,.2))
		g.box(Vector3(1.7,.6,-.6),Vector3(.5,2.6,.4),CONC[1],Vector3(.4,.2,.9))
		for k in 5:at(b,p,yaw).rod(Vector3(k*.7-1.4,.4,.8),Vector3(k*.8-1.8,1.5+.4*sin(k*2.),.3),.03,P.RUST,1.,4)
	b.wall(off(p,yaw,0,.0),yaw,Vector2(3.1,3.1))

# Lattice guard tower with a roofed post and a searchlight.
static func post(b,p,yaw):
	if not b.open(p,[1.7,1.7],yaw,.1):
		b.missed.append(["post",p])
		return
	var g=at(b,p,yaw)
	for x in [-1,1]:
		for z in [-1,1]:
			g.rod(Vector3(x*1.45,0,z*1.45),Vector3(x*1.05,4.2,z*1.05),.1,"5d5f50",1.,6)
			g.box(Vector3(x*1.45,.14,z*1.45),Vector3(.6,.28,.6),"8b8677")
	for k in 4:
		var old=P.turn(g,Vector3.ZERO,Vector3(0,k*PI*.5,0))
		g.rod(Vector3(-1.4,.4,1.42),Vector3(1.15,3.6,1.1),.05,"6d6a5c",1.,4)
		g.rod(Vector3(1.4,.4,1.42),Vector3(-1.15,3.6,1.1),.05,"6d6a5c",1.,4)
		g.box(Vector3(0,4.85,1.45),Vector3(3.1,.95,.12),DRAB if k%2 else "565a42")
		g.box(Vector3(1.42,5.6,1.42),Vector3(.12,1.4,.12),"4b4d3f")
		g.frame=old
	g.box(Vector3(0,4.3,0),Vector3(3.2,.16,3.2),"6d5940")
	g.solid(Vector3(0,6.5,0),Vector3(4.1,.7,4.1),"6b6a52",.25,Vector3.ZERO,4)
	g.rod(Vector3(1.2,5.3,1.5),Vector3(1.2,5.6,1.75),.06,P.IRON,1.,4)
	g.rod(Vector3(1.2,5.7,1.55),Vector3(1.2,5.6,2.),.34,P.IRON,1.2,10)
	g.rod(Vector3(1.2,5.6,2.),Vector3(1.2,5.595,2.02),.34,"efe3b6",1.,10)
	P.ladder(g,Vector3(-.4,0,1.6),Vector3(-.4,4.3,1.4),.45,11)
	b.wall(p,yaw,Vector2(1.6,1.6))

# Copies of the landmark gun stand on the bastions.
static func gun(b,p,yaw):
	if not b.open(p,[3.,2.2],yaw,.1):
		b.missed.append(["gun",p])
		return
	if not b.stamps.has("howitzer"):b.stamps["howitzer"]=Pine.stamp(func(g):Monuments.Military.howitzer(g),[])
	b.own(p)
	b.copy(b.stamps["howitzer"],b.hard,p,yaw)
	for v in Monuments.LIST[19][5]:b.wall(p+Vector2(v[0],v[1]).rotated(-yaw),yaw,Vector2(v[2],v[3])*.5)

# Parade ground: slab lines, a saluting base with a torn roof, three masts.
static func parade(b,p):
	for k in 7:
		for j in 9:
			var q=p+Vector2(k*4.-12.,j*2.7-10.8)
			if not b.open(q,[.9,.2],0.,0.,true):continue
			var g=earth(b,q)
			if b.rng.randf()<.82:g.box(Vector3(0,.022,0),Vector3(1.7,.02,.13),Color("bdb18c").darkened(b.rng.randf()*.3))
	var s=p+Vector2(-1.,-12.4)
	if not b.open(s,[4.3,1.6],0.,.1):b.missed.append(["stand",s])
	else:
		earth(b,s).box(Vector3(0,.4,0),Vector3(8.6,.8,3.),CONC[0])
		var g=stone(b,s)
		g.box(Vector3(0,.84,0),Vector3(8.8,.12,3.2),"7a6447")
		for k in 3:g.box(Vector3(0,.14+k*.2,2.4-k*.3),Vector3(2.2,.28+k*.4,.32),CONC[k])
		for x in [-4.1,-1.4,1.4,4.1]:g.box(Vector3(x,2.1,-1.3),Vector3(.14,2.6,.14),"5d4836")
		for x in [-4.1,1.4]:g.box(Vector3(x,1.95,1.3),Vector3(.14,2.3,.14),"5d4836")
		for k in 7:
			if k==5:continue
			g.box(Vector3(k*1.24-3.72,3.3,-.1 if k<4 else -.7),Vector3(1.2,.07,3.1 if k<4 else 1.9),["6f5a48","5f6a58"][k%2],Vector3(.1,0,.03*sin(k*3.)))
		for k in 5:
			g.box(Vector3(k*1.7-3.4,1.3,1.5),Vector3(1.6,.55,.06),["7a3f35","b7a67d"][k%2])
		b.wall(s,0.,Vector2(4.35,1.55))
	for k in 3:b.add(["flagpole"],p+Vector2(5.6+k*2.3,-12.6),0.,.05)

# The regiment's obelisk in the middle of the yard, ringed by the last stand.
static func obelisk(b,p):
	var g=earth(b,p,.2)
	for k in 3:g.box(Vector3(0,.16+k*.3,0),Vector3(3.4-k*.8,.32,3.4-k*.8),Color(CONC[k]).lightened(.04))
	g.box(Vector3(0,1.6,0),Vector3(1.3,1.5,1.3),QUOIN)
	g.box(Vector3(0,2.4,0),Vector3(1.6,.16,1.6),QUOIN)
	g.solid(Vector3(0,4.4,0),Vector3(1.35,3.9,1.35),Color(QUOIN).lightened(.03),.62,Vector3(0,PI*.25,0),4)
	g.solid(Vector3(0,6.6,0),Vector3(.84,.6,.84),QUOIN,.05,Vector3(0,PI*.25,0),4)
	var m=at(b,p,.2)
	for s in [-1,1]:
		m.box(Vector3(0,1.6,s*.67),Vector3(.9,.9,.05),"6b5a35")
		m.box(Vector3(s*.67,1.6,0),Vector3(.05,.9,.9),"6b5a35")
	for k in 4:P.ring(m,Vector3(-.9+k*.6,.5,1.75),.26,.07,["4d5a36","56613a"][k%2],9,Vector3(0,.4,1.))
	b.wall(p,.2,Vector2(1.5,1.5))
	for k in 5:
		var a=k*TAU/5.+.5
		var q=p+Vector2.from_angle(a)*4.6
		if b.open(q,[1.2,.5],-a+PI*.5,.05,true):b.put(["bags"],q,-a+PI*.5)

# ---- wire, walls and wrecks --------------------------------------------------
# Precast wall with coiled wire. Gaps are [distance along, width].
static func screen(b,line,gaps,tall=2.2):
	var run=0.
	for i in line.size()-1:
		var a=Vector2(line[i][0],line[i][1])
		var c=Vector2(line[i+1][0],line[i+1][1])
		var way=a.direction_to(c)
		var n=maxi(1,roundi(a.distance_to(c)/1.7))
		for k in n:
			var w=a.distance_to(c)/n
			var x=run+(k+.5)*w
			var p=a+way*(k+.5)*w
			if gaps.any(func(v):return absf(v[0]-x)<v[1]*.5) or b.area.road_gap(p)<1.2 or not b.open(p,[w*.5,.3],-way.angle(),-.02,true):continue
			slab(b,p,-way.angle(),w,tall,int(x))
		run+=a.distance_to(c)

static func slab(b,p,yaw,w,h,n):
	var lean=.0 if n%7 else .12
	stone(b,p,yaw).box(Vector3(0,h*.5,0),Vector3(w-.05,h,.22),["a09a8b","999383","a7a192"][n%3],Vector3(lean,0,0))
	var g=earth(b,p,yaw)
	g.box(Vector3(0,.18,0),Vector3(w-.05,.36,1.),Color(CONC[n%3]).darkened(.12))
	if n%3==1:P.stain(g,Vector3(.1,.04,.7),Vector2(1.,.5),"5a5142")
	if n%5==2:g.box(Vector3(0,h*.62,.13),Vector3(w*.6,.3,.03),"a07a34")
	var m=at(b,p,yaw)
	for k in 3:
		var x=(k-1)*w*.34
		for j in 5:
			var a0=j*TAU/5.
			var a1=(j+1)*TAU/5.
			m.rod(Vector3(x+j*w*.066,h+.3+sin(a0)*.27,cos(a0)*.27),Vector3(x+(j+1)*w*.066,h+.3+sin(a1)*.27,cos(a1)*.27),.016,"77756c",1.,3)
	b.wall(p,yaw,Vector2(w*.5,.32))

static func armour(b,v):
	var p=Vector2(v[0],v[1])
	var yaw=deg_to_rad(v[2])
	var foot=Garage.FOOT[v[3]]
	if not b.open(p,[foot.x,foot.y],yaw,.1):
		b.missed.append([v[3],p])
		return
	b.own(p)
	var dice=Garage.dice(b.arena,p,"fort")
	var state=v[4]
	var ink=Garage.livery(v[3],"5f6646",dice)
	Garage.put(b.arena,p,yaw,v[3],state,Garage.look(ink[0],ink[1],state,dice))

# Shell holes: the ground sheet sinks here, this adds the torn rim.
static func crater(b,v):
	var p=Vector2(v[0],v[1])
	for k in 9:
		var a=k*TAU/9.+v[2]
		var q=p+Vector2.from_angle(a)*(v[2]*1.02)
		if b.area.road_gap(q)<.3:continue
		earth(b,q,a).solid(Vector3(0,.04,0),Vector3(v[2]*.6,.34+.14*sin(k*3.),v[2]*.42),"6a563f" if k%2 else "78634a",.4,Vector3(0,k,0),7)

# ---- river -----------------------------------------------------------------
# Stone bridge, its third arch gone.
static func bridge(b,a,c,wide):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var span=a.distance_to(c)
	var n=int(span/1.5)
	for k in n+3:
		var p=a+way*(k+.5)*span/n
		var done=k>=n
		var g=earth(b,p,yaw,-.9*(k-n+1) if done else 0.)
		if done:
			g.box(Vector3(0,-.2,sin(k*2.)*1.4),Vector3(1.4,.7,wide*.4),CONC[k%3],Vector3(.2,.3*k,-.4))
			continue
		g.box(Vector3(0,-.18,0),Vector3(span/n+.02,.36,wide+.5),Color(QUOIN).darkened(.12+.04*(k%3)))
		for s in [-1,1]:
			if (k*7+s)%11==3:continue
			g.box(Vector3(0,.42,s*(wide*.5+.1)),Vector3(span/n-.03,.86,.42),Color(QUOIN).darkened(.04*(k%4)))
			g.box(Vector3(0,.9,s*(wide*.5+.1)),Vector3(span/n,.14,.56),Color(QUOIN).lightened(.05))
		if k%5==4:
			for s in [-1,1]:g.solid(Vector3(0,-1.,s*(wide*.5+.4)),Vector3(2.1,2.4,1.8),Color(QUOIN).darkened(.25),.7,Vector3.ZERO,8)
	for s in [-1,1]:b.low((a+c)*.5+way.orthogonal()*s*(wide*.5+.1),yaw,Vector2(span*.5,.3))
	b.low(c-way*.5,yaw,Vector2(.4,wide*.5))
	for k in 3:b.put(["barrier"],c-way*2.4+way.orthogonal()*(k-1)*1.9,yaw+PI*.5+.2*(k-1))

static func jetty(b,a,c,wide):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var n=int(a.distance_to(c)/.42)
	for k in n:
		var p=a+way*(k+.5)*a.distance_to(c)/n
		var g=stone(b,p,yaw)
		if k%9!=6:g.box(Vector3(0,-.03,.05*sin(k*3.)),Vector3(.37,.09,wide),["7d6a4e","75603f","857050"][k%3],Vector3(0,.03*sin(k*5.),0))
		if k%5==0:
			for s in [-1,1]:g.rod(Vector3(0,-1.5,s*wide*.5),Vector3(0,.9 if k%10 else .5,s*wide*.5),.11,"5d4836",1.,6)
	for s in [-1,1]:b.low((a+c)*.5+way.orthogonal()*s*wide*.5,yaw,Vector2(a.distance_to(c)*.5-.5,.12))

static func well(b,p):
	for k in 10:earth(b,p).box(Vector3(cos(k*TAU/10.)*1.05,.42,sin(k*TAU/10.)*1.05),Vector3(.32,.84,.66),Color(QUOIN).darkened(.05*(k%4)),Vector3(0,-k*TAU/10.,0))
	var g=stone(b,p)
	g.solid(Vector3(0,.5,0),Vector3(1.8,.1,1.8),"1f2a2c",1.,Vector3.ZERO,10)
	for s in [-1,1]:g.box(Vector3(s*1.15,1.3,0),Vector3(.16,2.6,.16),"5d4836")
	g.rod(Vector3(-1.2,1.7,0),Vector3(1.2,1.7,0),.11,"6d5940",1.,6)
	for s in [-1,1]:g.box(Vector3(0,2.75,s*.5),Vector3(3.,.08,1.3),"6b4a3e",Vector3(s*.6,0,0))
	b.wall(p,0.,Vector2(1.2,1.1))

# ---- edges -----------------------------------------------------------------
# The army fenced its ground with slabs. The village ends in hedges and trees.
static func edge(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		if b.wet((a+c)*.5+out*2.5):continue
		var span=a.distance_to(c)
		var home=b.plan.village((a+c)*.5)
		var n=maxi(1,roundi(span/(3.4 if home else 1.8)))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.45
			if b.area.road_gap(p)<1. or b.wet(p):continue
			var yaw=-way.angle() if out.y<0. else -way.angle()+PI
			if home:
				if k%4==2:Pine.shrub(b,p+out*.4)
				else:b.put(["hedge",3.4],p,yaw)
			elif b.rng.randf()<.94:slab(b,p,yaw,span/n,2.2 if out.y<.3 else 1.5,k+i)
		for row in 5:
			var gap=[3.2,3.4,3.8,4.4,5.][row]
			var m=maxi(1,int(span/gap))
			for k in m:
				var d=2.8+row*3.3+b.rng.randf_range(0.,2.)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span/m)+out*d
				if b.rng.randf()>.12:Pine.grown(b,land,p,d,row>1)

# Posts of the outer fence where a road goes through, with a lifted boom.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	var g=earth(b,near.p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*(wide+.4),1.4,0),Vector3(1.1,2.8,1.1),CONC[1])
		g.box(Vector3(s*(wide+.4),2.9,0),Vector3(1.35,.2,1.35),QUOIN)
		b.wall(off(near.p,yaw,s*(wide+.4),0),yaw,Vector2(.55,.55))
	var m=at(b,near.p,yaw)
	m.box(Vector3(-wide,.7,.9),Vector3(.5,1.4,.5),"6d6a64")
	for k in 8:m.rod(Vector3(-wide+k*.36,1.2+k*.62,.9),Vector3(-wide+(k+1)*.36,1.2+(k+1)*.62,.9),.09,"b9b09a" if k%2 else "8f3d2c",1.,6)
