extends RefCounted
# What the three wild regions share: the marsh, the quarry and the burn scar.
# `b` is the builder in area_build.gd. Repeated pieces are drawn once as a stamp
# and copied. Local x runs to the right, z towards the camera at yaw 0.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Props=preload("res://old/street_props.gd")
const TIMBER=["7a6a52","6d5e49","857457","5f523f"]

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func vec(points):return points.map(func(q):return Vector2(q[0],q[1]))

# A stamp at a height of its own, or on the ground when none is given.
static func lay(b,key,draw,p,yaw,into="hard",y=null):
	key="wild "+key
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw,b.area.height(p) if y==null else y)

# Off the roads, on the land and clear of walls.
static func clear(b,p,half,yaw,margin=.3,road=.6):
	return b.area.inside(p) and b.area.road_gap(p)>road and b.open(p,[half.x,half.y],yaw,margin)

# ---- planks ----------------------------------------------------------------
# 2.4 metres of path on posts. v==2 has lost its rail.
static func span(g,wide,v):
	for i in 5:
		if v==3 and i==2:
			g.box(Vector3(0,.0,wide*.24),Vector3(.43,.1,wide*.5),TIMBER[2],Vector3(0,.06,0))
			continue
		g.box(Vector3((i-2)*.48,-.02+.014*sin(i*4.+v),.09*sin(i*2.3+v*2.)),Vector3(.44,.1,wide),TIMBER[(i+v*3)%4],Vector3(0,.02*sin(i*3.+v),0))
	for s in [-1,1]:
		var z=s*(wide*.5-.08)
		g.box(Vector3(0,-.2,s*wide*.34),Vector3(2.44,.22,.16),"54452f")
		g.rod(Vector3(-1.1,-2.,z),Vector3(-1.1,.2 if v==2 else .95,z),.1,"5a4a36",.9,7)
		if v==2:continue
		g.solid(Vector3(-1.1,.97,z),Vector3(.24,.06,.24),"9a8a68",.7,Vector3.ZERO,6)
		g.rod(Vector3(-1.1,.82,z),Vector3(.1,.68,z),.022,"a39468",1.,4)
		g.rod(Vector3(.1,.68,z),Vector3(1.3,.82,z),.022,"a39468",1.,4)

# The outline of the land already ends at the planks, so they need no walls.
static func walk(b,a,c,wide):
	var n=ceili(a.distance_to(c)/2.4)
	var yaw=-(c-a).angle()
	for k in n:
		var v=[0,1,3,0,2,1,0][(k+int(absf(a.x)))%7]
		lay(b,"span %d %d"%[roundi(wide*10.),v],func(g):span(g,wide,v),a.lerp(c,(k+.5)/n),yaw,"shells",0.)

# Edge beam and piles around a platform, left out where it meets land or planks.
static func skirt(b,poly):skirt_at(b,poly,0.)
static func skirt_at(b,poly,y):
	var points=vec(poly)
	for i in points.size():
		var a=points[i]
		var c=points[(i+1)%points.size()]
		var out=a.direction_to(c).orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out*.4,PackedVector2Array(points)):out=-out
		var n=maxi(1,roundi(a.distance_to(c)/2.4))
		var yaw=-(c-a).angle()
		var turn=0. if out.dot(Vector2.DOWN.rotated(-yaw))>0. else PI
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			if b.area.inside(p+out*.8):continue
			lay(b,"skirt %d"%(k%3),func(g):
				g.box(Vector3(0,-.04,-.1),Vector3(2.44,.14,.36),TIMBER[k%3])
				g.box(Vector3(0,-.32,.06),Vector3(2.44,.3,.14),"54452f")
				for x in [-.9,.7]:g.rod(Vector3(x,-2.,.08),Vector3(x,.12+.5*float(k%3==1 and x<0.),.08),.13,"5a4a36",.92,7)
				g.rod(Vector3(-.9,-1.3,.1),Vector3(.7,-.4,.1),.05,"4c3f2e",1.,4)
				if k%3==2:
					g.rod(Vector3(-.2,.0,.12),Vector3(-.2,-1.4,.3),.02,"a39468",1.,3)
					g.solid(Vector3(-.2,-1.3,.34),Vector3(.5,.4,.5),"8a5a38",.8,Vector3(.2,0,0),7),p,yaw+turn,"shells",y)

# ---- placing things over the land ------------------------------------------
# Points of the plan that must stay free of trees and rocks: [point, radius].
static func spoken(b,extra=[]):
	var plan=b.plan
	var out=[[Vector2.ZERO,13.],[Vector2(plan.START[0],plan.START[1]),8.]]
	for v in plan.PROPS:out.append([Vector2(v[1],v[2]),1.9])
	for v in plan.PLACES+plan.HOLES+plan.ENTRIES:out.append([Vector2(v[0],v[1]),3.4])
	for v in plan.POSTS+plan.EVACS:out.append([Vector2(v[0],v[1]),6.])
	for v in plan.OPEN:out.append([Vector2(v[0],v[1]),v[2]])
	for g in plan.SLOTS:
		for v in g.at:out.append([Vector2(v[0],v[1]),6.4])
	for d in plan.DISTRICTS:out.append([Vector2(d.at[0],d.at[1]),4.])
	for v in plan.SITES:out.append([b.area.roadside(Vector2(v[0],v[1]),2.7)[0],4.6])
	return out+extra

# Calls place(point) on a loose grid, share(point) says how often.
static func scatter(b,step,share,place,away):
	var box=b.area.drawing
	for j in int(box.size.y/step):
		for i in int(box.size.x/step):
			var p=box.position+Vector2(i+.5*(j%2),j)*step+Vector2(b.rng.randf(),b.rng.randf())*step*.6
			var luck=b.rng.randf()
			if not b.area.inside(p) or luck>share.call(p) or b.area.road_gap(p)<1.5 or b.area.room(p)<1.6:continue
			if away.any(func(v):return v[0].distance_squared_to(p)<v[1]*v[1]):continue
			place.call(p)

# Trees along the rim. Between the camera and the land they stay low.
static func belt(b,rows,gap,place):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var span_=a.distance_to(c)
		for row in rows:
			var m=maxi(1,int(span_/(gap+row*.5)))
			for k in m:
				var d=2.+row*gap+b.rng.randf_range(0.,gap*.7)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span_/m)+out*d
				if Pine.tarred(b,p):continue
				var free_=b.area.edge_gap(p)
				if free_<minf(1.4,d*.7):continue
				place.call(p,free_,out,row)

# How high something may stand at p before it hides land behind it.
static func ceiling(b,p,free_,tall):
	var q=b.area.hold(p)
	return minf(tall,1.5+free_*.6) if p.y-q.y>.3*free_ else tall

# ---- small shared scenes ---------------------------------------------------
# A cart track barrier of two crossed poles and a hanging lamp.
static func gate(b,v,name,board="5e4a34"):
	var near=b.area.near_road(Vector2(v[0],v[1]),2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+.9
	for s in [-1,1]:
		var q=off(near.p,yaw,s*wide,0)
		var g=wood(b,q,yaw)
		g.rod(Vector3(0,-.1,0),Vector3(0,3.9,0),.21,"6b5a45",.85,8)
		g.rod(Vector3(s*.9,0,0),Vector3(0,2.1,0),.1,"5f5040",1.,6)
		b.wall(q,yaw,Vector2(.34,.34))
	var g=wood(b,near.p,yaw)
	g.rod(Vector3(-wide-.5,3.7,0),Vector3(wide+.5,3.8,0),.16,"6b5a45",.92,8)
	g.box(Vector3(0,3.1,0),Vector3(4.2,.74,.09),board,Vector3(0,0,.03))
	var q=near.p
	Plots.words(b,name,Vector3(q.x,3.1,q.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.08),yaw,.0072,"cfc3a2")

# Somebody lies here under a sheet or a coat.
static func fallen(b,p,yaw,n=0):
	if b.open(p,[.5,1.],yaw,.1):lay(b,"fallen %d"%(n%3),func(g):Plots.corpse(g,n%3),p,yaw,"stock")

# Two flat metres of rope and pegs with rags, for graves and digs.
static func marker(g,n):
	g.rod(Vector3.ZERO,Vector3(.05*sin(n),1.15,0),.045,"7a6447",.8,5)
	g.box(Vector3(.02,.82,0),Vector3(.62,.09,.06),"7a6447",Vector3(0,0,.12*sin(n*2.)))
	if n%2:g.solid(Vector3(.05,1.18,.02),Vector3(.32,.2,.3),["8f7a4c","6b7052","8a4a38"][n%3],.7,Vector3(.1,0,.1),7)
	g.solid(Vector3(0,.1,.75),Vector3(.75,.3,1.5),"5f4c38",.6,Vector3.ZERO,8)
	for k in 4:P.rock(g,Vector3(.4*(1 if k%2 else -1),0,.2+k*.35),Vector3(.24,.18,.22),"7d766a",k+n)

static func graves(b,p,yaw,rows,cols):
	for j in rows:
		for i in cols:
			var q=off(p,yaw,(i-(cols-1)*.5)*1.9,(j-(rows-1)*.5)*2.9)
			var n=(i*3+j*5)%6
			if clear(b,q,Vector2(.5,.9),yaw,.1):lay(b,"grave %d"%n,func(g):marker(g,n),q,yaw+.08*sin(i*3.+j),"shells")
