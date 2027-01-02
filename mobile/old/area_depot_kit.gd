extends RefCounted
# Pieces shared by the plans that stand on area_depot_base.gd: earth banks, crags,
# big halls cut open towards the camera, groves, gates and the edge of the map.
# `b` is the builder in area_build.gd. Local x runs right and z towards the
# camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Country=preload("res://old/area_country_parts.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const Plant=preload("res://old/area_reactor_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const M=preload("res://old/area_modern.gd")
const TURF=["76794a","6e7344","807d50","726d48"]
const SOIL=["6f6044","6b5b40","736544"]
const ROCK=["77756b","6d6b62","82806f","716a5c"]
const CONC=["99968a","8f8c80","a3a094"]
const STEEL="7b8078"
const RUST="7a4a34"
const YELLOW="c39a3a"

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
static func at(b,p,yaw=0.,y=0.):return Parts.at(b,p,yaw,b.area.height(p)+y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,b.area.height(p)+y)
static func cast(b,p,yaw=0.,y=0.):return M.cast(b,p,yaw,b.area.height(p)+y)
static func shed(b,p,yaw=0.,y=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,b.area.height(p)+y,p.y),yaw)
	return b.shells
static func wall(b,p,yaw,x,z,hx,hz):b.wall(off(p,yaw,x,z),yaw,Vector2(hx,hz))
static func low(b,p,yaw,x,z,hx,hz):b.low(off(p,yaw,x,z),yaw,Vector2(hx,hz))
static func light(b,kind,p,yaw=0.,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])
# Drawn once per key and copied from then on.
static func lay(b,key,draw,p,yaw,into="hard",y=0.):Country.lay(b,"own "+key,draw,p,yaw,into,y)
static func quad(g,a,c,d,e,tint):
	var t=g.frame
	g.tri(t*a,t*c,t*d,tint)
	g.tri(t*a,t*d,t*e,tint)

# ---- earth -----------------------------------------------------------------
# A turfed bank along points. Gaps are [metres along, width].
static func bank(b,points,gaps=[],h=1.7,w=2.5,bare=false):
	var tints=SOIL if bare else TURF
	for v in M.along(points,2.5):
		var p=v[0]
		if M.gap(v[2],v[3],gaps) or b.area.road_gap(p)<w*.5+.3 or not b.area.inside(p) or not b.open(p,[v[3]*.4,w*.3],v[1],-.1,true):continue
		var way=Vector2.from_angle(-v[1])
		var x=v[3]*.5+.03
		var tall=[-1,1].map(func(s):
			var q=p+way*s*x
			return h*(.9+.16*sin(q.x*.9+q.y*1.3)))
		var g=cast(b,p,v[1])
		var turf=earth(b,p,v[1])
		var n=int(absf(p.x*3.+p.y*7.))
		var c=Color(tints[n%tints.size()])
		var t=w*.2
		quad(g,Vector3(-x,tall[0],-t),Vector3(x,tall[1],-t),Vector3(x,tall[1],t),Vector3(-x,tall[0],t),c.lightened(.07))
		quad(g,Vector3(-x,tall[0],t),Vector3(x,tall[1],t),Vector3(x,-.05,w),Vector3(-x,-.05,w),c)
		quad(g,Vector3(x,tall[1],-t),Vector3(-x,tall[0],-t),Vector3(-x,-.05,-w),Vector3(x,-.05,-w),c.darkened(.06))
		quad(g,Vector3(-x,tall[0],-t),Vector3(-x,tall[0],t),Vector3(-x,-.05,w),Vector3(-x,-.05,-w),c.darkened(.16))
		quad(g,Vector3(x,tall[1],t),Vector3(x,tall[1],-t),Vector3(x,-.05,-w),Vector3(x,-.05,w),c.darkened(.16))
		for k in 1 if bare else 5:P.grass(turf,Vector3(sin(n+k*2.)*x*.8,h*[.95,.45,.05,.7,.24][k],[0.,.62,1.05,.4,.84][k]*w*(1 if (n+k)%4 else -1)),1.25,(n+k)%3>0)
		if n%6==2:g.solid(Vector3(.2,h*.3,w*.7),Vector3(.7,.4,.6),ROCK[n%4],.6,Vector3(0,n,.1),6)
		if h>1.1:b.wall(p,v[1],Vector2(x,w*.5))
		else:b.low(p,v[1],Vector2(x,w*.5))

# A mound of turf over something, open in front: rows of [z, height, width].
static func mound(g,hx,rows,h,n,tints=TURF):
	var prof=[[-1.,0.],[-.8,.42],[-.46,.84],[0.,1.],[.46,.84],[.8,.42],[1.,0.]]
	var last=null
	for r in rows:
		var ring=prof.map(func(q):return Vector3(q[0]*hx*r[2],q[1]*h*r[1]*(1.+.06*sin(q[0]*7.+r[0]*2.+n))-.04,r[0]))
		if last:
			for i in 6:
				var c=Color(tints[int(absf(i*3.+r[0]+n))%tints.size()]).lightened(.05*prof[i][1])
				quad(g,last[i],last[i+1],ring[i+1],ring[i],c)
		last=ring

# Rock faces along a line, high at the back of the picture and low in front.
static func crag(b,p,yaw,w,h,n):
	var g=earth(b,p,yaw)
	for k in 3:
		var s=[1.,.72,.5][k]
		g.solid(Vector3(sin(n+k*2.)*w*.22,h*(.28+.3*k),-.5-k*.45+.3*sin(n*2.+k)),Vector3(w*1.5*(1.-.14*k),h*.66*s+.5,2.2),Color(ROCK[(n+k)%4]).darkened(.05*k),.74,Vector3(.1*sin(n+k),n*1.7+k,.1*cos(n*2.)),7)
	for k in 2:g.solid(Vector3(sin(n*3.+k*4.)*w*.45,.2,1.1+.3*k),Vector3(.9,.6,.8),ROCK[(n+k+1)%4],.6,Vector3(.2,n+k,.1),6)
	if n%2:P.grass(g,Vector3(.3,h*.8,.2),1.3,true)

# ---- trees -------------------------------------------------------------------
# [outline, metres between trees, kinds]. A kind is a height for a pine or a name.
static func grove(b,v):
	var poly=PackedVector2Array(v[0].map(func(q):return Vector2(q[0],q[1])))
	var box=Rect2(poly[0],Vector2.ZERO)
	for q in poly:box=box.expand(q)
	var step=float(v[1])
	for j in int(box.size.y/step)+1:
		for i in int(box.size.x/step)+1:
			var p=box.position+Vector2(i+.5*(j%2),j)*step+Vector2(b.rng.randf(),b.rng.randf())*step*.8
			var kind=v[2][b.rng.randi_range(0,v[2].size()-1)]
			if not Geometry2D.is_point_in_polygon(p,poly) or not b.area.inside(p) or b.area.road_gap(p)<1.8 or not b.open(p,[.8,.8],0.,.3):continue
			# Low where the crown would hide a road from the camera.
			if kind is float and b.area.road_gap(p-Vector2(0,kind*1.15))<.4:kind=2.6
			if kind is String and kind in ["oak","snag"] and b.area.road_gap(p-Vector2(0,4.))<.2:kind="bush"
			if kind is float:b.put(["pine",kind],p,b.rng.randf()*TAU)
			elif kind=="bush":Pine.shrub(b,p)
			elif kind=="burnt":b.put(["snag",1],p,b.rng.randf()*TAU)
			else:b.put([kind],p,b.rng.randf()*TAU)

# ---- halls cut open ------------------------------------------------------------
# A steel hall one runs through. The back half keeps wall and roof: from the
# camera they only cover ground behind the hall. look: panel, second panel, frame,
# floor, trim. `bays` are doors in front and back, as shares of the length.
static func steel_hall(b,p,yaw,half,look,fit,high=5.,bays=[.2,.5,.8],round_=false):
	floor_(b,p,yaw,half,look[3],look[4])
	var n=maxi(3,roundi(half.x/1.6))
	var w=half.x*2./n
	var door=func(x,list,wide):return list.any(func(v):return absf(v*half.x*2.-half.x-x)<wide)
	# Height of the shell at a depth: a barrel or a shallow pitch.
	var top=func(z):return high*sqrt(maxf(0.,1.-pow(z/half.y,2.)*.98)) if round_ else high+.9*(1.-absf(z)/half.y)
	var solid=[]
	for k in n:
		var x=-half.x+(k+.5)*w
		var tone=.05*(k%2)+.06*hash_(k,p.x)
		var c=Color(look[k%2]).darkened(tone)
		# Back wall.
		if not door.call(x,[.5],1.9):
			solid.append(x)
			if not round_:
				var g=shed(b,off(p,yaw,x,-half.y),yaw)
				g.box(Vector3(0,.4,0),Vector3(w,.8,.36),"77756b")
				g.box(Vector3(0,high*.5+.3,0),Vector3(w-.03,high-.5,.16),c)
				if k%3!=1:
					var m=at(b,off(p,yaw,x,-half.y),yaw)
					m.box(Vector3(0,high*.7,.1),Vector3(w*.8,.9,.06),["33474a","42605f","1f2526"][int(hash_(k,p.y)*3.)])
					for s in [-1,0,1]:m.box(Vector3(s*w*.27,high*.7,.14),Vector3(.06,.95,.05),look[2])
		# Roof sheets, back half only. Some have gone.
		var steps=5
		for j in steps:
			var h=hash_(k*3.1+p.x,j+p.y)
			if h<.1 or j==steps-1 and h<.5:continue
			var u=lerpf(-1.,-.1,float(j)/steps)
			var v=lerpf(-1.,-.1,float(j+1)/steps)
			var a=Vector3(0,top.call(u*half.y),u*half.y)
			var e=Vector3(0,top.call(v*half.y),v*half.y)
			var g=shed(b,off(p,yaw,x,(a.z+e.z)*.5),yaw)
			g.box(Vector3(0,(a.y+e.y)*.5+.1,0),Vector3(w-.02,.07,a.distance_to(e)+.05),c.darkened(.08*(j%2)),Vector3(-atan2(e.y-a.y,e.z-a.z),0,.02*sin(k*3.+j)))
	# Frames, whole at both ends and along the back, some broken off in front.
	for k in n+1:
		var x=-half.x+k*w
		var g=at(b,off(p,yaw,x,0),yaw)
		var reach=1. if k in [0,n] else [1.,.3,1.,.62][k%4]
		var last=null
		for j in 11:
			var z=lerpf(-1.,1.,j/10.)
			if z>reach:break
			var q=Vector3(0,top.call(z*half.y),z*half.y)
			if last:
				g.rod(last,q,.1,look[2],1.,5)
				if not round_ and j%2:g.rod(last+Vector3(0,-.6,0),q,.045,look[2],1.,4)
			if not round_ and last:g.rod(last+Vector3(0,-.6,0),q+Vector3(0,-.6,0),.06,look[2],1.,4)
			last=q
		for s in [-1,1]:
			if s>0 and reach<1.:continue
			g.box(Vector3(0,.12,s*half.y),Vector3(.6,.24,.6),"85806f")
			if not round_:g.box(Vector3(0,high*.5,s*half.y),Vector3(.26,high,.3),look[2])
	# Along the back between the doors.
	runs(b,p,yaw,-half.y,solid,w,.26,true)
	# Knee high in front, with wide doors, and rail posts beside each.
	var low_=[]
	for k in n:
		var x=-half.x+(k+.5)*w
		if door.call(x,bays,2.3):continue
		low_.append(x)
		var g=shed(b,off(p,yaw,x,half.y),yaw)
		g.box(Vector3(0,.45,0),Vector3(w,.9,.3),Color(look[1]).darkened(.12*hash_(k,3.)))
		g.box(Vector3(0,.94,0),Vector3(w,.1,.4),look[2])
	runs(b,p,yaw,half.y,low_,w,.24,false)
	for v in bays:
		var x=v*half.x*2.-half.x
		var g=cast(b,off(p,yaw,x,half.y),yaw)
		for k in 7:g.box(Vector3(k*.62-1.86,.05,.1),Vector3(.3,.03,.7),look[4],Vector3(0,.5,0))
	# Gables: panels up to the shell behind the side door, a low wall before it.
	for s in [-1,1]:
		var m=maxi(2,int((half.y-1.9)/1.2))
		for k in m:
			var d=(half.y-1.9)/m
			var z=-half.y+(k+.5)*d
			var g=shed(b,off(p,yaw,s*half.x,z),yaw)
			var h=maxf(.8,top.call(z)-.1)
			g.box(Vector3(0,h*.5,0),Vector3(.2,h,d-.02),Color(look[k%2]).darkened(.08))
			g=shed(b,off(p,yaw,s*half.x,-z),yaw)
			g.box(Vector3(0,.45,0),Vector3(.3,.9,d),look[1])
		wall(b,p,yaw,s*half.x,-(half.y+1.9)*.5,.2,(half.y-1.9)*.5)
		low(b,p,yaw,s*half.x,(half.y+1.9)*.5,.2,(half.y-1.9)*.5)
		# A sliding door run back along the gable.
		var g=at(b,off(p,yaw,s*(half.x+.3),-2.9),yaw)
		g.box(Vector3(0,1.6,0),Vector3(.12,3.1,3.),look[4])
		for z in [-1.,0.,1.]:g.box(Vector3(s*.08,1.6,z),Vector3(.05,3.,.1),look[2])
	if fit:fit.call(b,p,yaw,half)

# Joins neighbouring panels into one box for bodies.
static func runs(b,p,yaw,z,list,w,thick,tall):
	var from=null
	var last=0.
	for x in list+[1e9]:
		if from!=null and x>last+w*1.5:
			if tall:wall(b,p,yaw,(from+last)*.5,z,(last-from+w)*.5,thick)
			else:low(b,p,yaw,(from+last)*.5,z,(last-from+w)*.5,thick)
			from=null
		if from==null:from=x
		last=x

# Poured slabs with worn joints and a painted lane through the middle.
static func floor_(b,p,yaw,half,tint,line):
	var nx=maxi(2,roundi(half.x/1.4))
	var ny=maxi(2,roundi(half.y/1.4))
	for i in nx:
		for j in ny:
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			var h=hash_(q.x,q.y)
			if h<.04:continue
			cast(b,q,yaw).box(Vector3(0,.012,0),Vector3(half.x*2./nx-.04,.05,half.y*2./ny-.04),Color(tint).darkened(.03+h*.13))
	for s in [-1,1]:Kit.paint(b,off(p,yaw,-half.x+.4,s*1.7),off(p,yaw,half.x-.4,s*1.7),.14,line)

# ---- gates and the edge ----------------------------------------------------------
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	var g=cast(b,near.p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*(wide+.5),1.5,0),Vector3(1.2,3.,1.2),CONC[1])
		g.box(Vector3(s*(wide+.5),3.1,0),Vector3(1.45,.22,1.45),CONC[2])
		g.box(Vector3(s*(wide+2.4),1.1,0),Vector3(2.7,2.2,.3),CONC[0])
		b.wall(off(near.p,yaw,s*(wide+1.7),0),yaw,Vector2(1.9,.55))
	var m=at(b,near.p,yaw)
	for s in [-1,1]:
		P.hazard(m,Vector3(s*(wide+.5),1.5,.62),1.1,.4,5)
		m.box(Vector3(s*(wide+.5),3.4,0),Vector3(.5,.36,.5),"d8b25a")
		# The wings of the gate stand open.
		for y in [.3,1.2,2.1]:m.rod(Vector3(s*wide,y,.7),Vector3(s*(wide+.3),y,3.6),.05,STEEL,1.,5)
		for k in 7:m.rod(Vector3(s*(wide+.04*k),.2,.7+k*.48),Vector3(s*(wide+.04*k),2.2,.7+k*.48),.03,STEEL,1.,4)
		b.low(off(near.p,yaw,s*(wide+.15),2.1),yaw,Vector2(.2,1.5))

# The outline: what stands on it says plan.rim(p), behind it the wood goes on. The
# fence is torn where the dead come through.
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
		var kind=b.plan.rim((a+c)*.5)
		var wide={"plant":3.,"slab":1.8,"hedge":3.4,"crag":2.6,"none":4.}[kind]
		var n=maxi(1,roundi(span/wide))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.45
			if b.area.road_gap(p)<1.6 or b.wet(p):continue
			var yaw=-way.angle() if out.y<0. else -way.angle()+PI
			var torn=b.area.entries.any(func(e):return e.distance_to(p)<4.6)
			match kind:
				"crag":
					if not torn:crag(b,p+out*.9,yaw,span/n,1.3 if out.y>.3 else 2.6+1.3*hash_(p.x,p.y),k+i*5)
				"none":Pine.shrub(b,p+out*.6)
				_:
					if torn:continue
					if kind=="hedge":b.put(["hedge",3.4],p,yaw)
					elif kind=="slab":Fort.slab(b,p,yaw,span/n,2.2 if out.y<.3 else 1.5,k+i)
					else:Plant.fence(b,p,yaw,span/n,k+i*3)
		for row in 5:
			var step=[3.2,3.5,3.9,4.5,5.1][row]
			var m=maxi(1,int(span/step))
			for k in m:
				var d=3.2+row*3.3+b.rng.randf_range(0.,2.)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span/m)+out*d
				if b.rng.randf()<.12:continue
				var what=b.plan.beyond(p)
				if what=="pines" or what=="mixed" and b.rng.randf()<.7:Pine.grown(b,land,p,d,row>1)
				elif what!="bare" and b.area.road_gap(p)>2.4 and not b.wet(p) and not b.area.inside(p):b.put(["snag",1] if what=="burnt" else ["oak"],p,b.rng.randf()*TAU)
