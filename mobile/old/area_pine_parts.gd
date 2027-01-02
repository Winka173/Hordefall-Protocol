extends RefCounted
# Set pieces of Black Pine. `b` is the builder in area_build.gd. Local x runs to
# the right and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Props=preload("res://old/street_props.gd")
const Geo=preload("res://old/geometry.gd")
const Pump=-.73                 # scenery.gd always lays its pumps this way
const HIDE="647660"             # paint of the crashed machine
const TIMBER=["7a6447","6d5940","857050","5f4e39"]
const BARK="5a4130"
const CUT="c09a66"

static func at(b,p,yaw=0.,y=0.):return Parts.at(b,p,yaw,y)
# Same place, but in the paint of the ground, or of boards and masonry.
static func earth(b,p,yaw=0.,y=0.):
	b.own(p)
	b.arena.stock.at(Vector3(p.x,y,p.y),yaw)
	return b.arena.stock
static func wood(b,p,yaw=0.,y=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,y,p.y),yaw)
	return b.shells
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

# ---- trees -----------------------------------------------------------------
const NEEDLES=[["2c3c2e","3a4b33","4d5b38"],["31412f","42513a","59633c"],["333d2a","4a5033","6a6538"]]
# A black pine: a bare foot, then ragged skirts that get smaller.
static func pine(g,h,n,tiers=5):
	g.leaf(true,Geo.tone(h,n))
	var lean=Vector3(sin(n*3.)*.05,0,cos(n*2.)*.05)*h
	g.rod(Vector3.ZERO,lean*.8+Vector3(0,h*.8,0),.05*h*.62,BARK,.4,6)
	var tint=NEEDLES[int(n*7.)%3]
	var last=0.
	for k in tiers:
		var u=float(k)/tiers
		var y0=h*(.17+.66*u)
		var y1=y0+h*(.40-.15*u)
		var r=h*(.285-.215*u)*(1.+.10*sin(n*5.+k*2.))
		var peak=lean*(y1/h)+Vector3(0,minf(y1,h*1.02),0)
		var ring=[]
		for i in 12:
			var a=i*TAU/12.+k*.7+n
			var far=r*((1.08+.14*sin(i*2.7+n)) if i%2 else .62)
			ring.append(g.frame*(lean*(y0/h)+Vector3(cos(a)*far,y0-(.05*h if i%2 else -.03*h),sin(a)*far)))
		for i in 12:g.tri(ring[i],ring[(i+1)%12],g.frame*peak,Color(tint[1 if i%2 else 0]).lerp(Color(tint[2]),.16*k+(.18 if i%4==1 else 0.)))
		last=y1
	for k in 3:
		var a=k*2.1+n
		g.rod(Vector3(0,.05,0),Vector3(cos(a)*.34,-.03,sin(a)*.34),.08,BARK,.3,4)
	g.leaf(false)

static func bush(g,n):
	g.leaf(true)
	for k in 4:
		var a=k*2.4+n
		var r=.0 if k==0 else .48
		var h=.75 if k==0 else .5
		var c=Color(["45512f","566035","6b6b3a"][(k+int(n))%3])
		g.Soft.leaves(g,Vector3(cos(a)*r,h*.42,sin(a)*r),Vector3(1.02,h*1.05,.94),c,n+k,26)
	for k in 7:
		var a=k*.9+n*2.
		var q=Vector3(cos(a),0,sin(a))
		g.tri(g.frame*(q*.35+Vector3(0,.3,0)+q.cross(Vector3.UP)*.16),g.frame*(q*1.05+Vector3(0,.62+.2*sin(k*3.),0)),g.frame*(q*.35+Vector3(0,.3,0)-q.cross(Vector3.UP)*.16),Color("7c7a42"))
		g.tri(g.frame*(q*.35+Vector3(0,.3,0)-q.cross(Vector3.UP)*.16),g.frame*(q*1.05+Vector3(0,.62+.2*sin(k*3.),0)),g.frame*(q*.35+Vector3(0,.3,0)+q.cross(Vector3.UP)*.16),Color("7c7a42"))
	g.leaf(false)

# Fill puts plain rows down, so the local trees take the place of the common ones.
static func plant(b):
	for v in 3:
		for h in [2.6,3.4,4.4,5.]:b.stamps[str(["pine",h],v)]=stamp(func(g):pine(g,h*1.12,v*2.3+h),[[0,0,.5,.5]])
		b.stamps[str(["reeds","bush"],v)]=stamp(func(g):bush(g,v*2.3+.7),[])

static func stamp(draw,walls):
	var g=Geo.new()
	draw.call(g)
	if Geo.lazy:g.dispatch()   # a worker draws it, see geometry.gd
	return [g,null,null,walls]

static func tree(b,p,h,coarse=false):
	var step=clampi(roundi(h/.6),3,12)
	var v=int(absf(p.x*3.1+p.y*1.7))%3
	var key="black %d %d %s"%[step,v,coarse]
	if not b.stamps.has(key):b.stamps[key]=stamp(func(g):pine(g,step*.6,v*1.9+step,3 if coarse else 5),[])
	b.own(p)
	var code=b.arena.timber.pick(p,step*.6,b.stamps[key][0].plant)
	b.copy(b.stamps[key],b.arena.stock,p,b.rng.randf()*TAU,b.area.height(p),code)
	b.arena.timber.grow(p,step*.6,null,b.area.height(p),code)

static func shrub(b,p):
	b.own(p)
	b.copy(b.stamps[str(["reeds","bush"],int(absf(p.x+p.y*2.))%3)],b.arena.stock,p,b.rng.randf()*TAU,b.area.height(p))

# Trees stand low where they would cover a road from the camera.
static func clearance(b,p,h):
	while h>2.2 and b.area.road_gap(p-Vector2(0,h*1.15))<.3:h-=.7
	return h

static func fits(b,p,half,yaw):
	if not b.open(p,[half.x+.5,half.y+.5],yaw,.1):return false
	for k in 10:
		var q=off(p,yaw,cos(k*TAU/10.)*(half.x+.4),sin(k*TAU/10.)*(half.y+.4))
		if b.area.road_gap(q)<.9 or not b.area.inside(q):return false
	return true

# A closed clump. Nobody walks in, so nobody gets lost behind the trunks.
static func thicket(b,p,half,yaw):
	for k in 4:
		if fits(b,p,half,yaw):break
		half*=.82
		if k==3 or half.y<1.2:
			b.missed.append(["thicket",p])
			return
	for z in range(-3,4):
		for x in range(-4,5):
			var q=Vector2((x+.5*(absi(z)%2))*1.85,z*1.6)+Vector2(b.rng.randf_range(-.35,.35),b.rng.randf_range(-.3,.3))
			var far=(q/half).length()
			if far>1.:continue
			var spot=off(p,yaw,q.x,q.y)
			tree(b,spot,clearance(b,spot,lerpf(5.9,3.2,far*far)+b.rng.randf_range(-.5,.6)))
	var n=int((half.x+half.y)*2.1)
	for k in n:
		var a=(k+b.rng.randf()*.5)*TAU/n
		var q=off(p,yaw,cos(a)*(half.x+.35),sin(a)*(half.y+.35))
		match k%5:
			0,1,3:shrub(b,q)
			2:P.rock(earth(b,q),Vector3.ZERO,Vector3(.9,.6,.8)*b.rng.randf_range(.7,1.2),"827b70",k)
	b.wall(p,yaw,half*Vector2(.92,.62))
	b.wall(p,yaw,half*Vector2(.62,.92))

# More clumps wherever the plan has room, so the valley stays a forest. Lanes of
# three metres and more remain between them.
const DENSE=[.5,.5,.3,.45,.35,.45,0.,.14]
static func grove(b):
	var plan=b.plan
	var away=[[Vector2.ZERO,19.]]
	for v in plan.PROPS:away.append([Vector2(v[1],v[2]),1.7])
	for v in plan.PLACES+plan.HOLES+plan.ENTRIES:away.append([Vector2(v[0],v[1]),3.4])
	for v in plan.OPEN:away.append([Vector2(v[0],v[1]),v[2]])
	for g in plan.SLOTS:
		for v in g.at:away.append([Vector2(v[0],v[1]),5.4])
	for d in plan.DISTRICTS:away.append([Vector2(d.at[0],d.at[1]),4.])
	for v in plan.SITES:away.append([b.area.roadside(Vector2(v[0],v[1]),2.7)[0],4.4])
	# Set pieces keep their light and the view of them.
	for v in plan.WALK+plan.LANTERNS:away.append([Vector2(v[0],v[1]),2.6])
	for v in plan.GIANTS:away.append([Vector2(v[0],v[1]),v[2]+3.])
	for v in plan.DECKS+plan.HALLS:away.append([Vector2(v[0],v[1]),v[3]+1.4])
	for v in [plan.CRADLE,plan.MARK]:away.append([Vector2(v[0],v[1]),6.])
	var box=b.area.drawing
	for j in int(box.size.y/6.2):
		for i in int(box.size.x/6.2):
			var p=box.position+Vector2(i+.5*(j%2),j)*6.2+Vector2(b.rng.randf(),b.rng.randf())*3.2
			var half=Vector2(b.rng.randf_range(1.9,3.3),b.rng.randf_range(1.7,2.5))
			var yaw=b.rng.randf()*PI
			if b.rng.randf()>DENSE[plan.DISTRICTS.find(b.area.district(p))] or not b.area.inside(p) or b.area.height(p)<0.:continue
			if away.any(func(v):return v[0].distance_to(p)<v[1]+half.y):continue
			if b.open(p,[half.x+1.9,half.y+1.9],yaw,.1) and fits(b,p,half,yaw):thicket(b,p,half,yaw)

# ---- edges -----------------------------------------------------------------
# Slash, boulders and closed forest around the valley.
static func edge(b):
	var land=b.area.shapes[0]
	# Outward corners get a fan of their own, or the wood would show gaps there.
	for i in land.size():
		var v0=land[i-1].direction_to(land[i])
		var v1=land[i].direction_to(land[(i+1)%land.size()])
		if v0.cross(v1)<.12:continue
		var from=v0.orthogonal()
		for row in 6:
			var d=2.2+row*2.9
			var m=int(d*absf(v0.angle_to(v1))/3.)
			for k in m:
				var out=from.rotated(v0.angle_to(v1)*(k+b.rng.randf_range(.3,.9))/m)
				grown(b,land,land[i]+out*(d+b.rng.randf_range(0.,1.6)),d,row>2)
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		if b.wet((a+c)*.5+out*2.5):continue
		var span=a.distance_to(c)
		var n=maxi(1,int(span/1.7))
		for k in n:
			var p=a+way*(k+b.rng.randf_range(.2,.8))*span/n+out*b.rng.randf_range(.5,1.3)
			if tarred(b,p) or b.area.inside(p):continue
			match b.rng.randi_range(0,8):
				0,1:P.rock(earth(b,p),Vector3.ZERO,Vector3(1.7,1.1,1.4)*b.rng.randf_range(.7,1.3),["827b70","756f66","8d8576"][k%3],k)
				2:trunk(b,p,-way.angle()+b.rng.randf_range(-.4,.4),b.rng.randf_range(1.6,2.6))
				_:shrub(b,p)
		for row in 6:
			var gap=[2.6,2.8,3.,3.3,3.6,4.,4.4][row]
			var m=maxi(1,int(span/gap))
			for k in m:
				var d=1.9+row*2.9+b.rng.randf_range(0.,1.9)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span/m)+out*d
				if b.rng.randf()>.05:grown(b,land,p,d,row>2)

# The painted road runs on past the last point of the road net.
static func tarred(b,p):
	return b.area.road_gap(p)<2.4 or [Vector2.ZERO,Vector2(2.4,0),Vector2(-2.4,0),Vector2(0,2.4),Vector2(0,-2.4)].any(func(o):return b.area.laid(p+o))

# One tree of the border. Those between the camera and the valley stay small.
static func grown(b,land,p,d,coarse):
	if tarred(b,p) or b.wet(p) or Geometry2D.is_point_in_polygon(p,land):return
	var free=99.
	var up=99.
	for j in land.size():
		var q=Geometry2D.get_closest_point_to_segment(p,land[j],land[(j+1)%land.size()])
		if q.distance_to(p)<free:
			free=q.distance_to(p)
			up=p.y-q.y
	if free<minf(1.8,d*.8):return
	var h=b.rng.randf_range(3.8,6.6)
	if up>.3*free:h=minf(h,1.7+free*.55)
	tree(b,p,h,coarse)

static func trunk(b,p,yaw,half,r=.2):
	var g=wood(b,p,yaw)
	g.rod(Vector3(-half,r*.9,0),Vector3(half,r*1.1,0),r,BARK,.7,8)
	g.rod(Vector3(-half-.02,r*.9,0),Vector3(-half+.01,r*.9,0),r*.86,CUT,1.,8)
	for k in 3:g.rod(Vector3(half*(k*.4-.2),r,0),Vector3(half*(k*.4-.05),r+.4,.35*(1 if k%2 else -1)),.045,BARK,.4,4)

# A timber gate stands open where a road leaves the valley.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	for s in [-1,1]:
		var q=off(near.p,yaw,s*wide,0)
		var g=wood(b,q,yaw)
		g.rod(Vector3(0,-.1,0),Vector3(0,3.7,0),.24,"6b4c35",.85,8)
		g.rod(Vector3(s*.9,0,0),Vector3(0,2.1,0),.12,"5f452f",1.,6)
		for k in 4:P.rock(g,Vector3(cos(k*1.7)*.5,0,sin(k*1.7)*.5),Vector3(.5,.36,.44),"827b70",k)
		b.wall(q,yaw,Vector2(.4,.4))
		for k in 4:
			var r=off(near.p,yaw,s*(wide+1.1+k*1.9),0)
			if b.area.inside(r+Vector2(0,.0)) and not b.open(r,[.8,.2],yaw,.05):continue
			g=wood(b,r,yaw)
			g.box(Vector3(.85*s,.55,0),Vector3(.16,1.1,.16),"6d5940")
			for y in [.45,.85]:g.rod(Vector3(-.95,y,0),Vector3(.95,y+.06*sin(k*2.),0),.075,TIMBER[k%4],.9,6)
			b.wall(r,yaw,Vector2(.95,.15))
	var g=wood(b,near.p,yaw)
	g.rod(Vector3(-wide-.5,3.5,0),Vector3(wide+.5,3.6,0),.19,"6b4c35",.92,8)
	g.box(Vector3(.3,2.95,0),Vector3(3.4,.72,.09),"5e4a34",Vector3(0,0,.04))
	g.box(Vector3(.3,2.95,.055),Vector3(3.1,.5,.02),"b9a578",Vector3(0,0,.04))
	for k in 7:g.box(Vector3(k*.36-.8,2.95+.04*sin(k*2.),.075),Vector3(.2,.28,.015),"3b3128",Vector3(0,0,.04))
	for x in [-1.1,1.7]:g.rod(Vector3(x,3.5,0),Vector3(x,3.3,0),.02,P.IRON,1.,4)

# ---- creek -----------------------------------------------------------------
# Log bridge from one bank to the other.
static func bridge(b,a,c,wide):
	var way=a.direction_to(c)
	var span=a.distance_to(c)
	var yaw=-way.angle()
	var mid=(a+c)*.5
	var big=wide>5.
	for s in ([-.42,-.14,.14,.42] if big else [-.34,.34]):
		var g=wood(b,off(mid,yaw,0,s*wide),yaw)
		g.rod(Vector3(-span*.5-.5,-.36,0),Vector3(span*.5+.5,-.36,0),.24,"5a4433",1.,8)
	var n=int(span/(.46 if big else .4))
	for k in n:
		var g=wood(b,a+way*(k+.5)*span/n,yaw)
		var c2=Color(TIMBER[(k*3+k/4)%4]).lightened(.05*sin(k*1.7))
		var nudge=.12*sin(k*2.3)
		if k%11==7 and big:
			# A repair with fresh boards.
			g.box(Vector3(0,.0,-wide*.2+nudge),Vector3(span/n-.05,.12,wide*.62),"a5845a")
			g.box(Vector3(0,-.02,wide*.31),Vector3(span/n-.05,.12,wide*.36),c2)
		else:g.box(Vector3(0,-.02+.012*sin(k*4.),nudge),Vector3(span/n-.05,.12,wide),c2,Vector3(0,.015*sin(k*5.),0))
	if big:
		# Worn running boards for the wheels.
		for z in [-1.15,1.15]:
			for k in int(span/2.6):
				wood(b,a+way*(k+.5)*2.6,yaw).box(Vector3(0,.06,z),Vector3(2.5,.05,.85),"8b7657" if k%2 else "7d694b",Vector3(0,.01*sin(k*3.),0))
	for s in [-1,1]:
		var m=maxi(2,int(span/2.1))
		for k in m+1:
			var g=wood(b,off(a+way*k*span/m,yaw,0,s*(wide*.5-.1)),yaw)
			g.rod(Vector3(0,-1.6 if k%2==0 else -.3,0),Vector3(0,1.02,0),.1,"5f4833",.9,7)
			g.solid(Vector3(0,1.05,0),Vector3(.24,.07,.24),"b9a578",.7,Vector3.ZERO,7)
			if k<m:
				for y in [.5,.9]:g.rod(Vector3(0,y,0),Vector3(span/m,y+.05*sin(k*3.+y),0),.065,TIMBER[(k+int(y*2))%4],.95,6)
				if k%2:g.rod(Vector3(0,-.3,0),Vector3(span/m,.5,0),.05,"5f4833",1.,5)
		b.low(off(mid,yaw,0,s*(wide*.5-.05)),yaw,Vector2(span*.5+.2,.14))
	if big:
		# Trestles in the water.
		for x in [-.22,.22]:
			for z in [-.36,0.,.36]:
				wood(b,off(mid,yaw,x*span,z*wide),yaw).rod(Vector3(0,-1.9,0),Vector3(0,-.4,0),.2,"4e3b2c",.9,8)
			wood(b,off(mid,yaw,x*span,0),yaw).rod(Vector3(0,-.62,-wide*.48),Vector3(0,-.62,wide*.48),.18,"5a4433",1.,7)

# Where the creek goes under the road: a stone head wall around two pipes.
static func culvert(b,p,wide,yaw=0.):
	var g=wood(b,p,yaw)
	for j in 4:
		for i in 9:
			var x=(i-4.+.5*(j%2))*wide/9.
			if absf(x)>wide*.5+.3:continue
			if j<3 and absf(absf(x)-1.9)<1.05:continue
			g.solid(Vector3(x,-1.25+.46*j,.1),Vector3(wide/9.-.04,.44,.7),["857d70","776f64","90887a"][(i+j*2)%3],.93,Vector3(0,.03*sin(i*2.+j),0),4)
	for s in [-1,1]:
		P.ring(g,Vector3(s*1.9,-.85,.42),.86,.13,"8f8779",14,Vector3.BACK)
		g.rod(Vector3(s*1.9,-.85,-1.4),Vector3(s*1.9,-.85,.2),.84,"15181a",1.,14)
		for k in 3:g.solid(Vector3(s*4.6+k*.5*s,-.7+.1*k,1.1+k*.8),Vector3(1.5,1.2,1.3),"7f776b",.6,Vector3(0,k*1.3+s,.1),6)
	g=at(b,p,yaw)
	for x in 4:g.box(Vector3(x*.44-.66-1.9,-.8,.62),Vector3(.05,1.6,.05),P.RUST)
	# Guard rail above the drop.
	for k in 6:
		g.box(Vector3((k-2.5)*2.,.42,-.7),Vector3(.12,.9,.16),"5b5a55")
		if k<5:
			for y in [.5,.72]:g.box(Vector3((k-2.)*2.,y,-.6),Vector3(1.98,.15,.06),"a7a699" if (k+int(y*4.))%3 else "8c6a52",Vector3(.0,.02*sin(k*2.),0))
	b.low(off(p,yaw,0,-.66),yaw,Vector2(5.2,.2))

# ---- crash site ------------------------------------------------------------
# The machine itself is placed by the story. Here lies what it broke.
static func crash(b):
	plant(b)
	b.wall(Vector2(-3.4,-1.9),1.19,Vector2(1.06,2.34))
	b.keep(Vector2(-6.4,-3.4),Vector2(5.4,3.2),-.4)
	# Trees topped on the way down, in a lane towards the clearing.
	for v in [[-28,-20.6,2.6,.5],[-24.6,-10.4,1.9,2.6],[-17,-13.4,1.2,.9],[-15.4,-4.4,.9,2.9],[-10.4,-11.6,.8,.4],[-26,-6.6,2.4,2.2],[-13,-16,1.4,.7]]:
		var p=Vector2(v[0],v[1])
		if b.area.road_gap(p)<.8 or not b.open(p,[.5,.5],0.,.2):continue
		var g=wood(b,p)
		g.rod(Vector3.ZERO,Vector3(.1,v[2],.04),.24,BARK,.86,8)
		for k in 5:g.solid(Vector3(cos(k*1.3)*.12+.1,v[2]+.18,sin(k*1.3)*.12),Vector3(.1,.45+.2*sin(k*2.),.09),CUT,.1,Vector3(.2*cos(k*1.3),0,.2*sin(k*1.3)),4)
		b.wall(p,0.,Vector2(.3,.3))
		# Its crown lies beyond the stump, pointing the way the machine went.
		var q=p+Vector2(1.7,1.4).rotated(v[3]*.12)
		if b.area.road_gap(q)<1. or q.length()<7.6:continue
		g=wood(b,q,-.70-.1*v[3])
		g.rod(Vector3(-1.6,.24,0),Vector3(1.4,.16,.1),.17,BARK,.4,7)
		for k in 9:
			var x=-.7+k*.3
			for s in [-1,1]:g.solid(Vector3(x,.24,s*(.62-.05*k)),Vector3(.5,.26,1.2-.1*k),NEEDLES[k%3][1],.3,Vector3(s*.3,0,0),5)
	# Furrow with thrown clods.
	for k in 34:
		var x=-20.+k*.62
		var side=1. if k%2 else -1.
		var p=Vector2(x,x*.62+2.2)+Vector2(-.53,.85)*side*b.rng.randf_range(1.3,2.3)
		if b.area.road_gap(p)<.4 or p.length()<2.2:continue
		P.rock(earth(b,p),Vector3(0,-.05,0),Vector3(b.rng.randf_range(.4,1.1),b.rng.randf_range(.24,.5),.6),["4f3d2d","5f4a35","6e573d"][k%3],k)
	# A rotor blade standing in the ground, a cowling, a door and a seat.
	var g=at(b,Vector2(7.6,-1.4),.5)
	g.box(Vector3(0,1.5,0),Vector3(.36,3.6,.07),"3a3f3c",Vector3(.16,0,.28))
	g.box(Vector3(-.5,3.05,.27),Vector3(.38,.5,.08),"c9a23f",Vector3(.16,0,.28))
	for k in 5:P.rock(g,Vector3(cos(k*1.3)*.4,0,sin(k*1.3)*.3),Vector3(.4,.26,.3),"5f4a35",k)
	b.wall(Vector2(7.6,-1.4),0.,Vector2(.25,.25))
	g=at(b,Vector2(-1.8,-8.4),2.)
	g.solid(Vector3(0,.3,0),Vector3(1.7,.5,1.3),HIDE,.7,Vector3(.2,0,.35))
	g.box(Vector3(.3,.4,.5),Vector3(1.,.5,.05),"2d3432",Vector3(.2,0,.35))
	g=at(b,Vector2(3.6,5.4),.9)
	g.box(Vector3(0,.07,0),Vector3(1.5,.08,1.1),HIDE,Vector3(.03,0,.04))
	g.box(Vector3(.1,.13,-.1),Vector3(.8,.03,.6),"23445a",Vector3(.03,0,.04))
	g=at(b,Vector2(-8.4,5.2),2.4)
	g.box(Vector3(0,.35,0),Vector3(.6,.14,.6),"4a4a3a",Vector3(.3,0,.2))
	g.box(Vector3(0,.7,-.35),Vector3(.6,.8,.12),"4a4a3a",Vector3(.1,0,.2))
	for v in [[9.6,3.4,.4],[-9.8,2.2,1.9],[2.2,-10.4,2.7],[5.4,8.,.2]]:
		g=at(b,Vector2(v[0],v[1]),v[2])
		g.box(Vector3(0,.05,0),Vector3(.9,.05,.5),HIDE if v[2]>1. else "394046",Vector3(.06,0,.1))
		g.box(Vector3(.5,.04,.4),Vector3(.3,.05,.24),"e56126",Vector3(0,.5,.06))

# ---- mill ------------------------------------------------------------------
# A stack of trunks between posts: cover one walks around.
static func deck(b,p,yaw,half,high):
	if not b.open(p,[half+.2,1.6],yaw,.3):
		b.missed.append(["deck",p])
		return
	var g=wood(b,p,yaw)
	for x in [-.6,.6]:g.box(Vector3(x*half,.1,0),Vector3(.3,.2,3.),"5a4433")
	var r=.36
	for j in high:
		for i in 4-j:
			var z=(i-(3-j)*.5)*r*2.04
			var y=.2+r+j*r*1.76
			var q=.28*sin(i*2.7+j*1.3+p.x)
			var tint=Color(["6b4f3a","5d4433","775a42"][(i+j*2)%3])
			var k=.92+.1*sin(i*3.+j)
			g.rod(Vector3(-half+q,y,z),Vector3(half+q,y,z+.03),r*k,tint,.93,9)
			for s in [-1,1]:
				g.rod(Vector3(s*half+q,y,z+(.03 if s>0 else 0.)),Vector3(s*(half+.03)+q,y,z),r*k*(.86 if s<0 else .8),CUT,1.,9)
				g.rod(Vector3(s*(half+.03)+q,y,z),Vector3(s*(half+.045)+q,y,z),r*k*.36,"8f6b43",1.,7)
			if (i+j)%2:g.box(Vector3(q+half*.3*sin(i*2.),y+r*k*.93,z),Vector3(1.1,.05,.22),"8a6a4a",Vector3(0,.05,0))
	for x in [-.75,.75]:
		for s in [-1,1]:g.rod(Vector3(x*half,0,s*1.55),Vector3(x*half,1.5,s*1.42),.09,"5f4833",.9,6)
	for k in 5:g.box(Vector3(b.rng.randf_range(-half,half),.03,b.rng.randf_range(1.3,2.)*(1 if k%2 else -1)),Vector3(.5,.04,.16),"8a6a4a",Vector3(0,k*1.1,0))
	b.wall(p,yaw,Vector2(half+.1,1.5))

# Tepee burner for the mill's waste: a rusted steel cone under a wire dome.
static func burner(b,p):
	var g=at(b,p)
	var rows=[[0.,3.7],[1.9,3.3],[3.8,2.8],[5.7,2.25],[7.4,1.75]]
	for j in 4:
		for i in 16:
			if j==3 and i in [4,5] or j==0 and i in [3,4]:continue
			var a=i*TAU/16.
			var c=(i+1)*TAU/16.
			var lo=rows[j]
			var hi=rows[j+1]
			var q=[Vector3(cos(a)*lo[1],lo[0],sin(a)*lo[1]),Vector3(cos(c)*lo[1],lo[0],sin(c)*lo[1]),Vector3(cos(c)*hi[1],hi[0],sin(c)*hi[1]),Vector3(cos(a)*hi[1],hi[0],sin(a)*hi[1])]
			var tint=Color(["7b4a34","8a5a3e","6a4334","93674a"][(i*3+j*5)%4]).darkened(.05*j)
			g.tri(g.frame*q[0],g.frame*q[1],g.frame*q[2],tint)
			g.tri(g.frame*q[0],g.frame*q[2],g.frame*q[3],tint)
			for t in [[2,1,0],[3,2,0]]:g.tri(g.frame*q[t[0]],g.frame*q[t[1]],g.frame*q[t[2]],Color("2a2220"))
			if i%2==0:g.rod(q[0]*1.01,q[3]*1.01,.07,"4c3429",1.,4)
	for v in rows.slice(1):P.ring(g,Vector3(0,v[0],0),v[1]+.03,.07,"4c3429",16)
	for k in 8:
		var a=k*TAU/8.
		g.rod(Vector3(cos(a)*1.75,7.4,sin(a)*1.75),Vector3(cos(a)*.9,8.6,sin(a)*.9),.035,"3f3a37",1.,4)
		g.rod(Vector3(cos(a)*.9,8.6,sin(a)*.9),Vector3(0,9.,0),.035,"3f3a37",1.,4)
	P.ring(g,Vector3(0,8.2,0),1.25,.03,"3f3a37",16)
	# Charge door, ash and a feed trough on stilts.
	for x in [-.95,.95]:g.box(Vector3(x+1.6,1.,3.05),Vector3(.18,2.1,.3),"4c3429",Vector3(0,-.4,0))
	for k in 9:g.solid(Vector3(1.5+.5*sin(k*2.),.08,2.8+k*.22),Vector3(1.4-.1*k,.26,1.),"37322f" if k%2 else "57504a",.4,Vector3(0,k,0),7)
	for k in 6:
		var u=k/6.
		var q=Vector3(-3.2-k*1.1,5.6-u*4.4,-.6-k*.25)
		g.box(q,Vector3(1.3,.1,.9),"6b5a46",Vector3(0,.22,.72))
		for s in [-1,1]:g.box(q+Vector3(0,.2,s*.45),Vector3(1.35,.34,.07),"7a6a52",Vector3(0,.22,.72))
		if k%2:
			for s in [-1,1]:g.rod(Vector3(q.x,0,q.z+s*.8),Vector3(q.x,q.y,q.z+s*.35),.09,"5a4433",1.,6)
	b.wall(p,0.,Vector2(3.3,2.4))
	b.wall(p,0.,Vector2(2.4,3.3))
	b.wall(p,PI*.25,Vector2(3.2,2.3))
	b.wall(p+Vector2(-7.6,-1.7),-.2,Vector2(2.,.7))

# Mud floor of the drained pond with stranded trunks and a slide to the mill.
static func ground_pond(b,box):
	var mid=box.get_center()
	for k in 60:
		var p=mid+Vector2.from_angle(k*2.4)*sqrt(k/60.)*Vector2(9.4,9.4)
		if k%3==0:P.rock(earth(b,p,0.,b.area.height(p)),Vector3(0,-.05,0),Vector3(.7,.3,.6),["5f5140","6d5d49","4f4436"][k%3],k)
		elif k%7==1:
			var g=earth(b,p,k,b.area.height(p))
			g.solid(Vector3(0,.012,0),Vector3(2.6,.03,1.7),"3f4640",.93,Vector3.ZERO,10)
	for v in [[-3.6,-2.6,.5,2.4],[2.6,2.6,1.2,2.2],[-.6,-5.6,-.2,2.6],[4.4,-2.4,2.3,1.9],[-4.4,3.4,2.8,2.]]:
		var p=mid+Vector2(v[0],v[1])
		if not b.open(p,[v[3],.4],v[2],.3):continue
		var g=wood(b,p,v[2],b.area.height(p))
		g.rod(Vector3(-v[3],.2,0),Vector3(v[3],.34,0),.33,"5d4433",.9,9)
		g.rod(Vector3(v[3],.34,0),Vector3(v[3]+.03,.34,0),.26,CUT,1.,9)
		g.box(Vector3(0,.02,.4),Vector3(v[3]*1.7,.16,.5),"4f4436")
		b.low(p,v[2],Vector2(v[3],.34))
	# Log slide on the north bank.
	var ramp=mid+Vector2(3.4,-12.4)
	var g=at(b,ramp,PI*.5-.12,0.)
	for k in 7:
		var x=3.-k
		var y=.75 if x<0. else lerpf(.75,-.75,x/3.)
		g.box(Vector3(x,y,0),Vector3(1.05,.12,1.2),"6b5a46" if k%2 else "7a6a52",Vector3(0,0,0. if x<0. else -.45))
		for s in [-1,1]:g.box(Vector3(x,y+.24,s*.62),Vector3(1.05,.4,.1),"5a5650",Vector3(0,0,0. if x<0. else -.45))
		if k%2:
			for s in [-1,1]:g.box(Vector3(x,y*.5-.3,s*.6),Vector3(.14,y+.9,.14),"5a4433")
	g.rod(Vector3(3.,-.5,.1),Vector3(-3.,1.,.1),.05,"3a2f28",1.,4)
	g.rod(Vector3(-2.6,1.24,0),Vector3(.6,1.2,0),.3,"6b4f3a",.92,9)
	b.low(ramp,PI*.5-.12,Vector2(3.4,.75))

# A long timber building, sheathing torn open, roof left along the back.
static func shed(b,p,yaw,half,what):
	var red=what=="barn"
	var tint=Color("7a3f31" if red else ("7c6a50" if what=="saw" else "6f6252"))
	b.own(p)
	var stock=b.arena.stock
	var nx=int(half.x/.9)
	for i in nx:
		var g=wood(b,off(p,yaw,((i+.5)/nx*2.-1.)*half.x,0.),yaw)
		for j in 4:
			if b.rng.randf()<.05:continue
			g.box(Vector3(.01*j,.02,(j-1.5)*half.y*.5),Vector3(half.x*2./nx-.05,.06,half.y*.5-.04),Color("8b7657" if not red else "7d6a4e").darkened(.06+b.rng.randf()*.2))
	var x=b.rng.randf_range(.24,.32)
	planks(b,p,yaw,Vector2(-half.x,half.y),half,[x,.72],tint,1.7)
	planks(b,p,yaw,Vector2(half.x,-half.y),-half,[b.rng.randf_range(.35,.6)],tint,1.6)
	planks(b,p,yaw,-half,Vector2(-half.x,half.y),[.5],tint,1.6)
	planks(b,p,yaw,half,Vector2(half.x,-half.y),[.5],tint,1.6)
	var bays=int(half.x/2.2)
	var peak=4.9 if red else 4.3
	for i in bays+1:
		var u=(float(i)/bays*2.-1.)*(half.x-.12)
		var g=wood(b,off(p,yaw,u,0.),yaw)
		var c=TIMBER[(i*2)%4]
		for s in [-1,1]:
			g.box(Vector3(0,1.6,s*(half.y-.1)),Vector3(.24,3.2,.24),c)
			if i>0 and i<bays:
				g.box(Vector3(0,1.7,s*half.y*.4),Vector3(.2,3.4,.2),c)
				b.wall(off(p,yaw,u,s*half.y*.4),yaw,Vector2(.14,.14))
			if s<0 or i%3!=1:g.rod(Vector3(0,3.2,s*half.y),Vector3(0,peak,0),.1,c,1.,5)
			g.rod(Vector3(0,3.25,s*half.y*.4),Vector3(0,peak-.5,s*half.y*.14),.07,c,1.,4)
		g.box(Vector3(0,3.2,0),Vector3(.18,.2,half.y*2.),c)
		if i<bays:
			var w=(half.x*2.-.24)/bays
			for z in [[-half.y,3.2],[0.,peak]]:g.rod(Vector3(0,z[1],z[0]),Vector3(w,z[1],z[0]),.09,TIMBER[(i+1)%4],1.,5)
			# Tin roof, only behind the ridge, so the floor stays in view.
			if b.rng.randf()<.8:
				var r=at(b,off(p,yaw,u+w*.5,0.),yaw)
				var slope=atan2(peak-3.2,half.y)
				for k in 3:
					if b.rng.randf()<.2:continue
					var v=(k+.5)/3.
					var sheet=Color(["8d6a55","7b7a72","80503f"][(i+k)%3])
					r.box(Vector3(b.rng.randf_range(-.05,.05),lerpf(3.3,peak+.1,v),-half.y*(1.-v)-.1),Vector3(w-.04,.05,half.y/3.+.24),sheet,Vector3(-slope,0,b.rng.randf_range(-.03,.03)))
					for q in 3:r.box(Vector3((q-1)*w*.3,lerpf(3.3,peak+.1,v)+.05,-half.y*(1.-v)-.1),Vector3(.06,.04,half.y/3.+.22),sheet.darkened(.18),Vector3(-slope,0,0))
	if red:
		# Hay door above the back wall and white trim.
		var g=wood(b,p,yaw)
		for s in [-1,1]:
			for k in 6:g.box(Vector3(s*(half.x-.05),3.1+(peak-3.1)*(1.-absf(k-2.5)/3.)*.5,(k-2.5)*half.y*.3),Vector3(.1,(peak-3.1)*(1.-absf(k-2.5)/3.)+.2,half.y*.29),tint.darkened(.05*(k%3)))
	goods(b,p,yaw,half,what,x)

static func planks(b,p,yaw,a,c,doors,tint,wide):
	var span=a.distance_to(c)
	var way=(c-a)/span
	var up=((a+c)*.5).rotated(-yaw).y
	var tall=.95 if up>1. else (2.9 if up<-1. else 1.7)
	var spin=yaw-way.angle()
	var from=0.
	for v in doors+[2.]:
		var to=minf(span,v*span-wide)
		if to-from>.4:
			b.wall(off(p,yaw,(a+way*(from+to)*.5).x,(a+way*(from+to)*.5).y),spin,Vector2((to-from)*.5,.13))
			var n=maxi(1,int((to-from)/.44))
			var w=(to-from)/n
			for k in n:
				var q=a+way*(from+w*(k+.5))
				var g=wood(b,off(p,yaw,q.x,q.y),spin)
				var h=tall*(b.rng.randf_range(.82,1.04) if b.rng.randf()<.86 else b.rng.randf_range(.3,.7))
				g.box(Vector3(0,h*.5,0),Vector3(w-.035,h,.07),tint.darkened(b.rng.randf()*.24),Vector3(0,0,b.rng.randf_range(-.02,.02)))
				if k%3==0:
					for y in ([.35,tall*.8] if tall>1. else [.4]):g.box(Vector3(w,y,-.07),Vector3(w*3.,.14,.08),tint.darkened(.3))
		from=v*span+wide

static func goods(b,p,yaw,half,what,_door):
	match what:
		"saw":
			# The head rig: carriage with a trunk on it, the blade behind a guard.
			var q=off(p,yaw,.4,-.35)
			var g=at(b,q,yaw)
			for s in [-1,1]:g.box(Vector3(0,.1,s*.42),Vector3(8.4,.12,.1),"6d6a64")
			g.box(Vector3(-1.4,.42,0),Vector3(3.8,.24,1.1),"5b6a58")
			for x in [-2.8,-1.4,0.]:g.box(Vector3(x,.8,-.42),Vector3(.18,.7,.16),"3d3b3a")
			g.rod(Vector3(-3.4,.92,.02),Vector3(.7,.92,.02),.42,"6b4f3a",.94,10)
			g.rod(Vector3(.7,.92,.02),Vector3(.74,.92,.02),.37,CUT,1.,10)
			g.rod(Vector3(1.5,1.,-.04),Vector3(1.5,1.,.04),.95,"a9aaa2",1.,22)
			for k in 22:g.box(Vector3(1.5+cos(k*TAU/22.)*.97,1.+sin(k*TAU/22.)*.97,0),Vector3(.11,.11,.05),"8d8a86",Vector3(0,0,k*TAU/22.+.4))
			g.box(Vector3(2.5,.6,-.2),Vector3(1.1,1.2,1.2),"6b7a6a")
			g.solid(Vector3(2.5,1.3,-.2),Vector3(.7,.34,.7),"3f4745",.8)
			g.rod(Vector3(2.5,.95,.3),Vector3(1.55,1.,.1),.07,"26232a",1.,6)
			for k in 7:g.solid(Vector3(1.4+.5*sin(k*2.),.1,.9+.12*k),Vector3(1.2,.3-.02*k,.9),"b08a55" if k%2 else "c39c64",.35,Vector3(0,k,0),7)
			b.wall(q,yaw,Vector2(3.6,.55))
			for v in [[-.72,.72,0],[.66,-.68,1],[-.68,-.7,1],[.78,.66,2]]:
				var s=off(p,yaw,v[0]*half.x,v[1]*half.y)
				if b.open(s,[1.4,.7],yaw,.7):stack(b,s,yaw,v[2])
		"lumber":
			for i in 4:
				for s in [-1,1]:
					var q=off(p,yaw,(i-1.5)*half.x*.5,s*half.y*.7)
					if b.rng.randf()<.86 and b.open(q,[1.4,.7],yaw,.7):stack(b,q,yaw,i+int(s))
		"barn":
			for i in 5:
				var q=off(p,yaw,(i-2)*half.x*.38,-half.y*.72)
				if not b.open(q,[1.5,.9],yaw,.35):continue
				if i%2:b.put(["bales"],q,yaw)
				else:
					var g=wood(b,q,yaw)
					for x in [-1.2,1.2]:g.box(Vector3(x,.6,.1),Vector3(.09,1.2,1.7),"6d5940")
					for y in [.4,.75,1.1]:g.box(Vector3(0,y,.92),Vector3(2.4,.13,.06),"7a6447",Vector3(0,0,.03*sin(i+y*3.)))
					for k in 6:g.solid(Vector3(sin(k*2.)*.8,.1,cos(k*1.7)*.5),Vector3(.8,.22,.6),"b0924a",.4,Vector3(0,k,0),6)
					b.wall(q+Vector2(0,.9).rotated(-yaw),yaw,Vector2(1.25,.1))
			var q=off(p,yaw,half.x*.5,half.y*.12)
			if b.open(q,[1.9,1.1],yaw,.8):b.put(["tractor"],q,yaw+.3)
			q=off(p,yaw,-half.x*.62,half.y*.62)
			if b.open(q,[1.3,1.],yaw,.8):b.put(["bales"],q,yaw+.2)

# Sawn boards on bearers, stickered for drying.
static func stack(b,p,yaw,n):
	var g=wood(b,p,yaw)
	var high=[4,6,3][absi(n)%3]
	for x in [-1.,1.]:g.box(Vector3(x,.1,0),Vector3(.16,.2,1.2),"5a4433")
	for j in high:
		for z in 4:g.box(Vector3(.05*sin(j*2.+z),.28+j*.2,(z-1.5)*.3),Vector3(2.7-.1*absf(sin(z+j)),.13,.27),["b8945e","a88655","c4a26c"][(j+z+absi(n))%3])
		if j%2:
			for x in [-.9,0.,.9]:g.box(Vector3(x,.38+j*.2-.02,0),Vector3(.09,.05,1.22),"7a6447")
	b.wall(p,yaw,Vector2(1.4,.65))

# ---- roadhouse -------------------------------------------------------------
# The frame over the pumps. Most of the roof has gone, so nobody hides below.
static func canopy(b,mid,_yaw):
	var yaw=Pump
	for z in [-2.6,2.6]:b.put(["pumps"],off(mid,yaw,0,z),yaw)
	for x in [-3.6,3.6]:
		for z in [-2.6,2.6]:
			var g=at(b,off(mid,yaw,x,z),yaw)
			g.box(Vector3(0,.2,0),Vector3(.62,.4,.62),"8d8478")
			g.box(Vector3(0,2.2,0),Vector3(.26,4.2,.26),"c9bfa8")
			g.box(Vector3(0,1.1,0),Vector3(.29,.5,.29),"8f3d2c")
			b.wall(off(mid,yaw,x,z),yaw,Vector2(.3,.3))
	var g=at(b,mid,yaw)
	for z in [-3.8,3.8]:
		g.box(Vector3(0,4.45,z),Vector3(10.4,.62,.12),"b9b09a")
		g.box(Vector3(0,4.45,z+.08*signf(z)),Vector3(10.4,.2,.05),"8f3d2c")
		for k in 5:P.grime(g,Vector3(k*2.-5.,4.3,z+.08*signf(z)),Vector3(k*2.-4.,4.3,z+.08*signf(z)),.3,3,P.RUST)
	for x in [-5.2,5.2]:
		g.box(Vector3(x,4.45,0),Vector3(.12,.62,7.7),"b9b09a")
		g.box(Vector3(x+.08*signf(x),4.45,0),Vector3(.05,.2,7.7),"8f3d2c")
	for x in [-3.6,-1.2,1.2,3.6]:g.box(Vector3(x,4.4,0),Vector3(.12,.24,7.5),"6d6a64")
	for v in [[-4.4,-3.,.02],[-3.4,-3.,.0],[-2.4,-3.,-.03],[-4.4,-1.4,.05],[4.5,-3.,.03],[3.5,-3.,.12]]:g.box(Vector3(v[0],4.62,v[1]),Vector3(.96,.05,1.5),"8f8a7c" if v[2]>0. else "7d776b",Vector3(0,0,v[2]))
	# One sheet has come down and leans on a column.
	g.box(Vector3(4.7,.95,2.9),Vector3(1.9,.05,1.),"8f8a7c",Vector3(.1,.2,1.))
	for x in [-2.2,2.2]:g.box(Vector3(x,4.2,0),Vector3(1.4,.1,.3),"d8d2bd")

static func drum(b,p):
	if b.open(p,[.45,.45],0.,.35) and b.area.road_gap(p)>.6:
		b.own(p)
		b.arena.drum(p)
		b.arena.barrels.back()[1].position.y=b.area.height(p)
	else:b.missed.append(["drum",p])

# Price board by the road.
static func price(b,p,yaw):
	if not b.open(p,[1.5,.4],yaw,.2):
		b.missed.append(["price",p])
		return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.2,0),Vector3(2.8,.4,.8),"8d8478")
	for s in [-1,1]:g.box(Vector3(s*1.05,2.6,0),Vector3(.2,4.8,.2),"6d6a64")
	g.box(Vector3(0,5.3,0),Vector3(3.,1.5,.4),"8f3d2c")
	g.box(Vector3(0,5.3,.22),Vector3(2.7,1.2,.04),"c9bfa8")
	g.solid(Vector3(-.75,5.3,.26),Vector3(.8,.05,.8),"8f3d2c",1.,Vector3(PI*.5,0,0),14)
	for k in 5:g.box(Vector3(k*.3-.05,5.3,.25),Vector3(.18,.5 if k%2 else .62,.03),"3b3128")
	for j in 3:
		g.box(Vector3(0,4.15-j*.62,0),Vector3(2.3,.56,.3),"3d3b3a")
		for k in 4:g.box(Vector3(k*.44-.66,4.15-j*.62,.17),Vector3(.28,.36,.02),"d8d2bd" if (k+j)%4 else "55514b")
	b.wall(p,yaw,Vector2(1.4,.4))

# ---- ranger camp -----------------------------------------------------------
# Steel fire tower with a timber cab.
static func tower(b,p,high=8.2):
	var g=at(b,p,.35)
	var foot=2.3
	var top=1.25
	for j in 4:
		var u=j/4.
		var v=(j+1)/4.
		var a=lerpf(foot,top,u)
		var c=lerpf(foot,top,v)
		for k in 4:
			var d=[Vector3(-1,0,-1),Vector3(1,0,-1),Vector3(1,0,1),Vector3(-1,0,1)]
			var e=d[(k+1)%4]
			g.rod(d[k]*a+Vector3(0,high*u,0),d[k]*c+Vector3(0,high*v,0),.1,"7a776d",1.,6)
			g.rod(d[k]*c+Vector3(0,high*v,0),e*c+Vector3(0,high*v,0),.06,"6d6a62",1.,4)
			g.rod(d[k]*a+Vector3(0,high*u,0),e*c+Vector3(0,high*v,0),.045,"8c6a52" if j%2 else "6d6a62",1.,4)
	for s in [-1,1]:
		for t in [-1,1]:
			g.box(Vector3(s*foot,.14,t*foot),Vector3(.8,.3,.8),"8f887c")
			b.wall(off(p,.35,s*foot,t*foot),.35,Vector2(.4,.4))
	# Flights of stairs inside the legs.
	for j in int((high-.4)/2.6):
		for k in 8:
			var u=(k+.5)/8.
			var side=-1. if j%2 else 1.
			g.box(Vector3((u-.5)*2.*side,.3+j*2.6+u*2.6,(.6 if j%2 else -.6)),Vector3(.3,.06,.7),"7a6447")
		g.rod(Vector3(-1.*(-1. if j%2 else 1.),.3+j*2.6,.95 if j%2 else -.95),Vector3((-1. if j%2 else 1.),2.9+j*2.6,.95 if j%2 else -.95),.04,"6d6a62",1.,4)
	g.box(Vector3(0,high+.1,0),Vector3(4.4,.16,4.4),"6d5940")
	for s in [-1,1]:
		for k in 5:
			g.box(Vector3(s*2.1,high+.6,k-2.),Vector3(.07,1.,.07),"6d5940")
			g.box(Vector3(k-2.,high+.6,s*2.1),Vector3(.07,1.,.07),"6d5940")
		g.box(Vector3(s*2.1,high+1.1,0),Vector3(.09,.08,4.3),"7a6447")
		g.box(Vector3(0,high+1.1,s*2.1),Vector3(4.3,.08,.09),"7a6447")
	g.box(Vector3(0,high+.75,0),Vector3(2.7,1.2,2.7),"5b6a4c")
	g.box(Vector3(0,high+1.75,0),Vector3(2.5,.9,2.5),"2c3a3e")
	for s in [-1,1]:
		for t in [-1,1]:g.box(Vector3(s*1.27,high+1.75,t*1.27),Vector3(.16,.95,.16),"b9b09a")
		g.box(Vector3(0,high+1.75,s*1.27),Vector3(.09,.95,.07),"b9b09a")
		g.box(Vector3(s*1.27,high+1.75,0),Vector3(.07,.95,.09),"b9b09a")
	g.solid(Vector3(0,high+2.65,0),Vector3(3.7,.95,3.7),"7a4030",.12,Vector3.ZERO,4)
	g.rod(Vector3(0,high+3.,0),Vector3(0,high+4.6,0),.03,"3d3b3a",.6,4)

# ---- village and farm ------------------------------------------------------
# Small boarded chapel with a leaning steeple, front towards the green.
static func chapel(b,p,yaw):
	if not b.open(p,[2.9,4.2],yaw,.2):b.missed.append(["chapel",p])
	b.keep(off(p,yaw,0,5.6),Vector2(1.6,1.8),yaw)
	var g=wood(b,p,yaw)
	var wall_="c4bca6"
	g.box(Vector3(0,.22,0),Vector3(5.7,.44,8.3),"857d70")
	g.box(Vector3(0,1.9,0),Vector3(5.2,3.,7.8),wall_)
	for k in 7:
		for s in [-1,1]:g.box(Vector3(s*2.62,.6+k*.42,0),Vector3(.05,.05,7.8),"a59d88")
	for s in [-1,1]:
		var slope=.86
		for k in 4:
			for j in 6:
				if (k*7+j*5+int(s))%17==3:continue
				g.box(Vector3(s*(2.75-k*.72),3.62+k*.72*tan(slope)*.86,(j-2.5)*1.42),Vector3(1.1,.09,1.4),Color(["5a5048","665a4f","4f4740"][(k*2+j)%3]),Vector3(0,0,-s*slope))
		g.solid(Vector3(0,4.5,s*3.86),Vector3(5.2,2.4,.12),wall_,.02,Vector3.ZERO,4)
		for j in 3:
			g.box(Vector3(s*2.62,2.1,(j-1)*2.3),Vector3(.08,1.6,.8),"2e3a3c")
			g.box(Vector3(s*2.66,2.1,(j-1)*2.3),Vector3(.06,.24,1.),"8b7657",Vector3(.2*(j-1),0,0))
	# Tower over the door.
	g.box(Vector3(0,3.4,4.3),Vector3(2.2,6.,1.9),wall_)
	for y in [1.6,3.2,4.8]:g.box(Vector3(0,y,5.27),Vector3(2.24,.06,.06),"a59d88")
	g.box(Vector3(0,1.35,5.28),Vector3(1.2,2.2,.08),"5d3d2c")
	for y in [.9,1.7]:g.box(Vector3(0,y,5.35),Vector3(1.6,.2,.06),"8b7657",Vector3(0,0,.12*(y-1.3)))
	g.box(Vector3(0,.2,5.8),Vector3(1.9,.24,1.),"857d70")
	g.box(Vector3(0,5.6,5.27),Vector3(1.1,1.,.06),"2a2a28")
	for k in 4:g.box(Vector3(0,5.25+k*.24,5.32),Vector3(1.1,.08,.1),"7a7264",Vector3(.5,0,0))
	g.box(Vector3(0,6.5,4.3),Vector3(2.5,.2,2.2),"a59d88")
	g.solid(Vector3(.05,8.1,4.3),Vector3(2.4,3.2,2.1),"5a5048",.04,Vector3(0,0,-.04),4)
	g.box(Vector3(.12,10.1,4.3),Vector3(.09,1.1,.09),"3d3b3a",Vector3(0,0,-.1))
	g.box(Vector3(.14,10.25,4.3),Vector3(.6,.09,.09),"3d3b3a",Vector3(0,0,-.1))
	b.wall(p,yaw,Vector2(2.75,4.))
	b.wall(off(p,yaw,0,4.6),yaw,Vector2(1.15,.8))

static func scarecrow(b,p):
	var g=wood(b,p,.3)
	g.rod(Vector3.ZERO,Vector3(0,2.2,0),.07,"6d5940",.9,6)
	g.rod(Vector3(-1.,1.62,0),Vector3(1.,1.72,0),.05,"6d5940",.9,5)
	g.solid(Vector3(0,1.35,0),Vector3(.75,.95,.4),"5f6b74",.8,Vector3.ZERO,8)
	for s in [-1,1]:g.solid(Vector3(s*.62,1.6,0),Vector3(.6,.26,.24),"5f6b74",.9,Vector3(0,0,.1*s),6)
	g.solid(Vector3(0,2.1,0),Vector3(.4,.44,.4),"b49a64",.8,Vector3(0,0,.12),8)
	g.solid(Vector3(.03,2.36,0),Vector3(.8,.07,.8),"8b7440",.9,Vector3(0,0,.12),10)
	g.solid(Vector3(.04,2.5,0),Vector3(.4,.26,.4),"8b7440",.7,Vector3(0,0,.12),8)
	for k in 5:g.rod(Vector3(sin(k*1.4)*.2,.95,cos(k*1.4)*.12),Vector3(sin(k*1.4)*.34,.55,cos(k*1.4)*.2),.04,"b0924a",.4,4)
	b.wall(p,0.,Vector2(.2,.2))

# Standing maize in rows, broken where the horde walked through.
static func corn(b,box):
	for v in 3:
		b.stamps["corn %d"%v]=stamp(func(g):
			g.leaf(true)
			for i in 7:
				var q=Vector3((i-3)*.36+.06*sin(i*3.+v),0,.08*sin(i*5.+v*2.))
				var h=1.35+.35*sin(i*2.3+v*1.7)
				g.rod(q,q+Vector3(.08*sin(i+v),h,.05),.032,"8f8443",.6,4)
				for k in 3:
					var a=i*2.1+k*2.2+v
					var tip=q+Vector3(cos(a)*.42,h*(.45+.2*k)-.1,sin(a)*.3)
					var root=q+Vector3(0,h*(.35+.2*k),0)
					var w=Vector3(-sin(a),0,cos(a))*.06
					var c=Color(["8c8a45","a39a52","77793c"][(i+k)%3])
					g.tri(g.frame*(root-w),g.frame*tip,g.frame*(root+w),c)
					g.tri(g.frame*(root+w),g.frame*tip,g.frame*(root-w),c)
				g.solid(q+Vector3(.08*sin(i+v),h+.06,.05),Vector3(.1,.3,.1),"b89a55",.2,Vector3.ZERO,4)
			g.leaf(false),[])
	for j in int(box.size.y/1.15):
		for i in int(box.size.x/2.45):
			var p=box.position+Vector2((i+.5)*2.45,(j+.5)*1.15)
			# Trodden lanes: one through the middle, one across.
			var lane=absf(p.x-box.get_center().x-2.*sin(p.y*.3))
			var across=absf(p.y-box.get_center().y+1.4*sin(p.x*.4))
			if lane<1.7 or across<1.5 or b.rng.randf()<.08:continue
			if not b.area.inside(p) or not b.open(p,[1.,.3],0.,.1) or b.area.road_gap(p)<1.:continue
			b.own(p)
			b.copy(b.stamps["corn %d"%b.rng.randi_range(0,2)],b.arena.stock,p,b.rng.randf_range(-.06,.06))

# ---- roadside --------------------------------------------------------------
# Poles with sagging wires along the county road, kept out of the crash.
static func wires(b,r,skip):
	var lane=b.area.Lane.new(r.points)
	var last=null
	var x=8.
	while x<lane.hi-4.:
		var p=lane.at(x,-(r.half+2.1))
		var yaw=lane.yaw(x)
		x+=21.
		if p.distance_to(skip[0])<15.:
			last=null
			continue
		var ok=p.distance_to(skip[1])>5. and b.open(p,[.3,.3],0.,.25) and b.area.near_road(p).gap>1.
		if not ok:
			last=null
			continue
		var g=wood(b,p,yaw)
		g.rod(Vector3.ZERO,Vector3(0,6.6,0),.15,"5f4833",.75,7)
		for y in [6.2,5.6]:
			g.box(Vector3(0,y,0),Vector3(.12,.13,1.9),"6d5940")
			for z in [-.8,.8]:g.solid(Vector3(0,y+.14,z),Vector3(.1,.16,.1),"b9c2b4",.7,Vector3.ZERO,6)
		b.wall(p,yaw,Vector2(.18,.18))
		var tops=[-.8,.8].map(func(z):return Vector3(p.x,6.36,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,z))
		if last:
			var h=at(b,p)
			h.at()
			for k in 2:
				for j in 5:
					var u=j/5.
					var v=(j+1)/5.
					h.rod(last[k].lerp(tops[k],u)-Vector3(0,3.4*u*(1.-u),0),last[k].lerp(tops[k],v)-Vector3(0,3.4*v*(1.-v),0),.018,"2a2829",1.,3)
		last=tops

# White-topped posts and worn edge lines show where the tar runs, day and night.
static func markers(b):
	for r in b.area.roads:
		if r.ground or r.half<2.9:continue
		var lane=b.area.Lane.new(r.points)
		var n=int(lane.hi/2.4)
		for k in n:
			var at_=(k+.5)*lane.hi/n
			var mid=lane.at(at_)
			var far=b.area.roads.filter(func(o):return not is_same(o,r) and o.box.grow(9.).has_point(mid))
			for s in [-1,1]:
				var p=lane.at(at_,s*(r.half-.42))
				if b.rng.randf()<.14 or not b.area.inside(p) or far.any(func(o):return b.gap_to(o,p)<.7):continue
				var g=wood(b,p,lane.yaw(at_))
				var w=lane.hi/n*.5*b.rng.randf_range(.72,1.)
				var c=Color("c3b792").darkened(b.rng.randf()*.28)
				var q=[Vector3(-w,.022,-.07),Vector3(w,.022,-.07),Vector3(w,.022,.07),Vector3(-w,.022,.07)]
				g.tri(g.frame*q[0],g.frame*q[1],g.frame*q[2],c)
				g.tri(g.frame*q[0],g.frame*q[2],g.frame*q[3],c)
		var x=6.
		while x<lane.hi-3.:
			for s in [-1,1]:
				var p=lane.at(x,s*(r.half+.75))
				if not b.area.inside(p) or b.area.near_road(p).gap<.6 or not b.open(p,[.12,.12],0.,.3) or b.rng.randf()<.12:continue
				var g=wood(b,p,lane.yaw(x))
				var tilt=Vector3(b.rng.randf_range(-.12,.12),0,b.rng.randf_range(-.12,.12))
				g.box(Vector3(0,.42,0),Vector3(.13,.9,.13),"6f665a",tilt)
				g.box(Vector3(0,.78,0).rotated(Vector3.RIGHT,tilt.x),Vector3(.145,.2,.145),"d8d2bd",tilt)
			x+=9.
