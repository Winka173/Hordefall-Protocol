extends RefCounted
# Set pieces of the Dead Suburb. `b` is the builder in area_build.gd. Local x
# runs to the right and z towards the camera when the yaw is 0.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Props=preload("res://old/street_props.gd")
const STONE=["8f897c","857f73","99927f"]
const BOARD=["7d6a52","6f5d48","8a7760","66573f"]
const PAINT=["8d6f58","7b8a86","a08f6c","8a5a48","74806a","9a8f80"]

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

# A piece drawn once per variant and copied from then on.
static func stamp(b,key,draw):
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	return b.stamps[key]
static func lay(b,key,draw,p,yaw,into="shells"):
	var s=stamp(b,key,draw)
	b.own(p)
	b.copy(s,b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw,b.area.height(p))

static var away=[]
# Ground for extras of a garden: nothing there yet, and no site or cache planned.
static func clear(b,p,half,yaw,margin=.3):
	if not b.open(p,[half.x,half.y],yaw,margin) or away.any(func(v):return v[0].distance_to(p)<v[1]+half.y):return false
	return b.area.height(p)==0. and b.area.road_gap(p)>half.length()*.7+.5 and b.area.room(p)>half.length()*.6

static func furnish(b,plan):
	Pine.plant(b)
	away=[]
	for v in plan.PLACES+plan.HOLES+plan.ENTRIES:away.append([Vector2(v[0],v[1]),1.9])
	for v in plan.SITES:away.append([b.area.roadside(Vector2(v[0],v[1]),2.7)[0],3.6])
	for v in plan.OPEN:away.append([Vector2(v[0],v[1]),v[2]*.8])
	for h in b.arena.get_meta("district").buildings:
		if h[0].distance_to(Vector2(plan.LOT[0],plan.LOT[1]))<1.:b.doorway(h)
	drain(b,plan)
	for v in plan.HALLS:
		var p=Vector2(v[0],v[1])
		var half=Vector2(v[3],v[4])
		match v[5]:
			"frame":frame(b,p,deg_to_rad(v[2]),half)
			"school":school(b,p,deg_to_rad(v[2]),half)
			"market":market(b,p,deg_to_rad(v[2]),half)
	for v in plan.burnt:burnt(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	preload("res://old/area_suburb_plots.gd").furnish(b)
	field(b,Vector2(63,1))
	tower(b,Vector2(73,-82))
	for v in plan.SHUT:gate(b,Vector2(v[0],v[1]))
	for r in b.area.roads:
		if r.half>6.:turning(b,r)
	for h in b.arena.get_meta("district").buildings:
		if b.area.id==0:homestead(b,h,plan)
	for k in 40:
		var q=Vector2(-74,-42)+Vector2.from_angle(k*2.4)*1.1*sqrt(k)
		if clear(b,q,Vector2(1.6,1.6),0.) or k==39:
			treehouse(b,q)
			break
	# A court of lock-up garages behind the shops.
	for k in 4:
		var q=Vector2(107.-.4*k,71.6+k*4.3)
		if not b.open(q,[2.5,1.9],0.,.05):continue
		lay(b,"garage %d"%k,func(g):garage(g,k),q,-PI*.5)
		b.wall(q,-PI*.5,Vector2(1.85,2.45))
		b.keep(q-Vector2(4.6,0),Vector2(2.,2.))
	fallen(b,Vector2(98,-52),.5)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.wires(b,b.area.roads[0],[Vector2(900,900),Vector2(900,900)])

# ---- storm drain -----------------------------------------------------------
static func drain(b,plan):
	var line=b.area.Lane.new(b.area.smooth(plan.DRAIN.map(func(q):return Vector2(q[0],q[1]))))
	var was=null
	var x=0.
	while x<line.hi:
		var p=line.at(x)
		var solid=plan.gap(p,2.9)<1.
		var yaw=line.yaw(x)
		if was!=null and solid!=was:
			# The face of the pipe looks along the open channel.
			var face=line.dir(x)*(-1. if solid else 1.)
			outfall(b,p,atan2(face.x,face.y),false)
		was=solid
		x+=.5
	outfall(b,line.at(1.),atan2(line.dir(1.).x,line.dir(1.).y),true)
	outfall(b,line.at(line.hi-2.),atan2(-line.dir(line.hi-2.).x,-line.dir(line.hi-2.).y),true)
	x=1.2
	var k=0
	while x<line.hi-1.:
		k+=1
		var yaw=line.yaw(x)
		for s in [-1,1]:
			var q=line.at(x,s*4.35)
			if plan.gap(q,2.9)<.7 or plan.gap(q)<-.2 or not b.area.inside(q):continue
			var g=earth(b,q,yaw)
			if (k*7+s)%11==3:
				# A coping stone has slid down the slope.
				g.solid(Vector3(.2,-.5,-s*1.3),Vector3(1.5,.24,.5),STONE[k%3],.9,Vector3(s*.5,.4,0),4)
				continue
			g.box(Vector3(0,.07,0),Vector3(2.2,.22,.42),STONE[k%3],Vector3(0,0,.012*sin(k*2.)))
			if k%2:g.box(Vector3(1.12,-.62,-s*1.55),Vector3(.13,.1,2.9),"6f6a60",Vector3(-s*.48,0,0))
			# Railings survive in short runs.
			if (k/4)%4==1+int(s>0) and b.open(off(q,yaw,0,s*.3),[1.1,.12],yaw,.05):
				g=at(b,off(q,yaw,0,s*.3),yaw)
				for y in [.6,1.05]:g.rod(Vector3(-1.15,y,0),Vector3(1.15,y+.03*sin(k*3.),0),.035,"8a7a45" if y>1. else "6b6a62",1.,5)
				for v in [-1.1,0.]:g.rod(Vector3(v,0,0),Vector3(v,1.08,0),.04,"6b6a62",1.,5)
				b.low(off(q,yaw,0,s*.3),yaw,Vector2(1.15,.08))
		var mid=line.at(x,.7*sin(k*1.3))
		if plan.gap(mid,2.9)>1.4:
			var g=earth(b,mid,yaw,b.area.height(mid))
			# What still runs: a thread of dirty water, silt, and rubbish.
			g.solid(Vector3(0,.02,0),Vector3(2.7,.02,.75+.35*sin(k*1.9)),"43504a" if k%3 else "4d5a50",.93,Vector3.ZERO,9)
			if k%4==2:g.solid(Vector3(.3,.05,1.1),Vector3(1.7,.14,.9),"6c5f49",.5,Vector3(0,k,0),8)
			if k%5==1:
				for j in 3:g.box(Vector3(cos(j*2.+k)*.8,.05,.9*sin(j*2.6)),Vector3(.5,.04,.13),"7a6447",Vector3(0,j*1.3+k,0))
		x+=2.35
	for v in [[6.4,-34,.6],[-8.4,27,2.2],[-29,77,1.1]]:b.put(["cart"],Vector2(v[0],v[1]),v[2])

# Concrete head wall with twin pipes. The big ones close the drain at its ends.
static func outfall(b,p,yaw,big):
	var g=earth(b,p,yaw)
	var h=2.3 if big else 1.55
	var tint="8a8478"
	for s in [-1,1]:
		g.box(Vector3(s*3.35,-1.4+h*.5,0),Vector3(1.9,h,.6),tint)
		g.box(Vector3(s*3.9,-1.4+h*.45,1.),Vector3(.4,h*.8,1.8),"7d776b",Vector3(0,s*.35,0))
	g.box(Vector3(0,-1.4+h*.5,0),Vector3(.7,h,.6),tint)
	g.box(Vector3(0,-1.4+h-.12,0),Vector3(8.8,.34 if big else .26,.8),"989182")
	for s in [-1,1]:
		g.rod(Vector3(s*1.35,-.72,-.5),Vector3(s*1.35,-.72,.32),.62,"14181a",1.,14)
		P.ring(g,Vector3(s*1.35,-.72,.33),.66,.1,"8f897c",14,Vector3.BACK)
		if s<0 or big:
			for k in 5:g.rod(Vector3(s*1.35+(k-2)*.26,-1.4,.42),Vector3(s*1.35+(k-2)*.26,-.1-.07*absf(k-2),.42),.035,P.RUST,1.,5)
		P.grime(g,Vector3(s*1.35-.8,.3,.33),Vector3(s*1.35+.8,.3,.33),.9,5,"4a4c3e")
	g=at(b,p,yaw)
	for k in 5:
		g.rod(Vector3((k-2)*2.,h-1.4,-.1),Vector3((k-2)*2.,h-.55,-.1),.04,"6b6a62",1.,5)
	for y in [h-1.,h-.58]:g.rod(Vector3(-4.1,y,-.1),Vector3(4.1,y,-.1),.035,"8a7a45",1.,5)
	b.low(p,yaw,Vector2(4.3,.3))

# ---- streets ---------------------------------------------------------------
# The round end of a close: kerb ring, chalk drawings and a basketball hoop.
static func turning(b,r):
	var mid=r.points[1]
	for k in 30:
		var a=k*TAU/30.
		var q=mid+Vector2.from_angle(a)*(r.half+.1)
		if b.area.roads.any(func(o):return not is_same(o,r) and b.gap_to(o,q)<.3) or k%13==5:continue
		var g=earth(b,q,-a+PI*.5)
		g.box(Vector3(0,.05,0),Vector3(r.half*TAU/30.-.05,.14,.22),Color("a59f90").darkened(.1*absf(sin(k*2.))))
	var g=earth(b,mid+Vector2(1.6,1.4),.4)
	for k in 7:
		# Hopscotch.
		for s in ([-.27,.27] if k in [2,5] else [0.]):
			for e in [[0,.25,.5,.04],[0,-.25,.5,.04],[.25,0,.04,.5],[-.25,0,.04,.5]]:
				g.box(Vector3(s+e[0],.02,k*.52-1.8+e[1]),Vector3(e[2],.008,e[3]),["c9c3b4","b98a86","8fa9ad"][k%3])
	for k in 9:g.box(Vector3(-2.8+.6*cos(k*.7),.02,.4+.6*sin(k*.7)),Vector3(.4,.008,.06),"c7ab62",Vector3(0,-k*.7+PI*.5,0))
	var hoop=mid+Vector2(-r.half-1.9,-1.2)
	if clear(b,hoop,Vector2(.4,.4),0.):
		g=at(b,hoop,PI*.5)
		g.rod(Vector3.ZERO,Vector3(0,3.,0),.07,"6b6a62",1.,6)
		g.rod(Vector3(0,2.8,0),Vector3(0,3.1,.6),.05,"6b6a62",1.,5)
		g.box(Vector3(0,3.2,.62),Vector3(1.5,.95,.06),"b9b4a4")
		P.ring(g,Vector3(0,2.9,.95),.27,.03,"a4532f",10)
		b.wall(hoop,0.,Vector2(.16,.16))

# Low brick walls with ball caps where a road enters the estate, and the
# barricade the police left behind.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.9
	for s in [-1,1]:
		var q=off(near.p,yaw,s*wide,0)
		var g=wood(b,q,yaw)
		g.box(Vector3(0,.95,0),Vector3(.95,1.9,.95),"7c4c3c")
		for y in [.3,.75,1.2,1.65]:g.box(Vector3(0,y,0),Vector3(.98,.05,.98),"5f3b30")
		g.box(Vector3(0,1.98,0),Vector3(1.2,.16,1.2),"a59f90")
		g.solid(Vector3(0,2.3,0),Vector3(.5,.5,.5),"a59f90",.7,Vector3.ZERO,10)
		b.wall(q,yaw,Vector2(.5,.5))
		q=off(near.p,yaw,s*(wide+2.4),0)
		if b.open(q,[1.8,.25],yaw,.05):
			g=wood(b,q,yaw)
			g.box(Vector3(0,.5,0),Vector3(3.7,1.,.4),"7c4c3c")
			g.box(Vector3(0,1.04,0),Vector3(3.8,.14,.56),"a59f90")
			for k in 3:g.box(Vector3(0,.25+k*.27,0),Vector3(3.72,.04,.43),"5f3b30")
			b.wall(q,yaw,Vector2(1.85,.25))
	# Beyond the outline, so nobody has to climb it.
	var out=near.dir if not b.area.inside(near.p+near.dir*14.) else -near.dir
	for k in 5:
		var q=near.p+out*(9.+.5*absf(k-2))+near.dir.orthogonal()*(k-2)*2.1
		if b.area.inside(q):continue
		b.put(["barrier"],q,yaw+.12*(k-2))

# ---- gardens ---------------------------------------------------------------
static func panel(g,n):
	# Two and a half metres of tall board fence, grey, with a board or two gone.
	for x in [-1.2,1.2]:g.box(Vector3(x,.8,-.06),Vector3(.12,1.65,.12),"5d4d3b")
	for y in [.35,1.25]:g.box(Vector3(0,y,-.05),Vector3(2.45,.1,.06),"5d4d3b")
	for k in 9:
		if (k*3+n*5)%11==4:continue
		var h=1.55-.06*absf(sin(k*2.+n))-(.7 if (k+n*4)%13==7 else 0.)
		g.box(Vector3((k-4)*.272,h*.5+.04,.02),Vector3(.25,h,.045),BOARD[(k+n)%4],Vector3(0,0,.025*sin(k*3.+n)))

static func garage(g,n):
	var tint=Color(PAINT[n%6])
	g.box(Vector3(0,.06,.2),Vector3(4.1,.12,5.4),"8a8478")
	g.box(Vector3(0,1.25,0),Vector3(3.6,2.4,4.8),tint)
	for k in 6:
		for s in [-1,1]:g.box(Vector3(s*1.82,.4+k*.38,0),Vector3(.04,.04,4.8),tint.darkened(.18))
	for s in [-1,1]:
		for j in 4:g.box(Vector3(s*1.02,2.86,(j-1.5)*1.32),Vector3(2.35,.09,1.3),Color(["5a4a44","66544a","544c4a"][(j+n)%3]),Vector3(0,0,-s*.42))
		g.solid(Vector3(0,2.42+.42,s*2.37),Vector3(3.6,.85,.08),tint.darkened(.08),.02,Vector3.ZERO,4)
		g.box(Vector3(s*1.62,1.15,2.44),Vector3(.22,2.3,.1),"c5bda8")
	g.box(Vector3(0,3.28,0),Vector3(.2,.12,5.4),"4b4340")
	# Roller door, bent or left half open.
	var up=[0.,.75,.25][n%3]
	g.box(Vector3(0,1.1,2.42),Vector3(2.9,2.1,.03),"1d2022")
	for k in 5:
		var y=.24+k*.42
		if y<up:continue
		g.box(Vector3(0,y,2.46+(.05 if k==2 and n%2 else 0.)),Vector3(2.9,.4,.05),"b5ad99" if (k+n)%3 else "a59c88",Vector3(.06*sin(k*2.+n),0,.0 if n%3 else .03))
	P.grime(g,Vector3(-1.4,2.1,2.5),Vector3(1.4,2.1,2.5),.7,6,"6b5a48")

static func pool(g,n):
	g.solid(Vector3(0,.42,0),Vector3(4.2,.85,4.2),["5f7d86","70879a","6f8a7a"][n%3],1.,Vector3.ZERO,16)
	g.solid(Vector3(0,.8,0),Vector3(3.9,.12,3.9),["3f5a4c","4d6650","39514f"][n%3],1.,Vector3.ZERO,16)
	P.ring(g,Vector3(0,.87,0),2.05,.09,"c9c2ae",16)
	for k in 12:g.box(Vector3(cos(k*TAU/12.)*2.12,.42,sin(k*TAU/12.)*2.12),Vector3(.08,.85,.16),"c9c2ae",Vector3(0,-k*TAU/12.,0))
	for k in 6:g.solid(Vector3(cos(k*2.)*1.1,.88,sin(k*2.7)*1.2),Vector3(.5,.03,.35),"6d7a3e" if k%2 else "7f6b3f",.8,Vector3(0,k,0),6)
	P.ring(g,Vector3(.6,.92,-.5),.42,.13,"b5563c",12)
	for s in [-.25,.25]:g.rod(Vector3(s,0,2.5),Vector3(s,1.3,2.1),.03,P.CHROME,1.,5)
	for k in 3:g.box(Vector3(0,.3+k*.3,2.42-k*.09),Vector3(.5,.04,.1),P.CHROME)

static func trampoline(g,n):
	P.ring(g,Vector3(0,.75,0),1.75,.1,"3f5f86" if n%2 else "7a4a3c",16)
	g.solid(Vector3(0,.72,0),Vector3(3.3,.03,3.3),"232528",1.,Vector3.ZERO,16)
	for k in 6:
		var a=k*TAU/6.
		g.rod(Vector3(cos(a)*1.75,0,sin(a)*1.75),Vector3(cos(a)*1.75,2.1 if k%3 else .75,sin(a)*1.75),.035,"8d8b84",1.,5)
	for k in 6:
		if k%3 and (k+1)%3:g.box(Vector3(cos((k+.5)*TAU/6.)*1.5,1.4,sin((k+.5)*TAU/6.)*1.5),Vector3(1.7,1.1,.015),"55595a",Vector3(0,-(k+.5)*TAU/6.+PI*.5,.05))

static func terrace(g,n):
	for x in 3:
		for z in 3:
			if (x*3+z+n)%7==5:continue
			g.box(Vector3(x*1.1-1.1,.03,z*1.1-1.1),Vector3(1.04,.06,1.04),["9a8f7d","8b8171","a4987f"][(x+z*2)%3])
	g.solid(Vector3(0,.72,0),Vector3(1.5,.07,1.5),"b8b09c",1.,Vector3.ZERO,12)
	g.rod(Vector3.ZERO,Vector3(0,.7,0),.05,P.IRON,1.,6)
	g.rod(Vector3(0,.7,0),Vector3(.35,2.2,.1),.03,P.WOOD,1.,5)
	g.solid(Vector3(.38,2.25,.1),Vector3(2.6,.55,2.6),["9a4f3a","4f7274","a3843f"][n%3],.05,Vector3(.1,0,-.2),8)
	for k in 3:
		var q=Vector3(cos(k*2.1+n)*1.15,0,sin(k*2.1+n)*1.15)
		var down=k==1
		g.box(q+Vector3(0,.4 if not down else .15,0),Vector3(.5,.05,.5),"c2bba6",Vector3(0,k*2.,1.4 if down else 0.))
		if not down:g.box(q*1.2+Vector3(0,.72,0),Vector3(.5,.6,.05),"c2bba6",Vector3(0,-k*2.1-n+PI*.5,0))

static func grill(g,_n):
	g.solid(Vector3(0,.85,0),Vector3(.75,.45,.75),"2c2b2c",.8,Vector3.ZERO,10)
	for k in 3:g.rod(Vector3(cos(k*2.1)*.35,0,sin(k*2.1)*.35),Vector3(cos(k*2.1)*.2,.7,sin(k*2.1)*.2),.025,P.IRON,1.,4)
	g.box(Vector3(.7,.45,0),Vector3(.5,.9,.5),"7a6447")

# Path, drive, garage, fences and one thing in the garden, for every home.
static func homestead(b,h,plan):
	var p=h[0]
	var yaw=h[3]
	var size=h[4].footprint*Vector2(3.75,2.8)
	var here=b.area.district(p).name
	var n=int(absf(p.x*3.+p.y*7.))
	var lit=here in ["ORCHARD LANES","WILLOW PARK","NEW PLOTS"] or here=="CORNER SHOPS" and p.y>72.
	# Path to the footway.
	for k in 9:
		var q=off(p,yaw,.0,size.y+2.1+k*.95)
		if b.area.road_gap(q)<1.9:break
		at(b,q,yaw).box(Vector3(.05*sin(k*2.),.03,0),Vector3(1.35,.05,.86),["7f7a6f","757067","88826f"][k%3],Vector3(0,.04*sin(k*3.),0))
	if not lit:return
	for s in ([1,-1] if n%2 else [-1,1]):
		var q=off(p,yaw,s*(size.x+2.7),-.6)
		if not clear(b,q,Vector2(1.95,2.6),yaw,.25):continue
		lay(b,"garage %d"%(n%6),func(g):garage(g,n%6),q,yaw)
		b.wall(q,yaw,Vector2(1.85,2.45))
		var last=q
		for k in 8:
			var r=off(q,yaw,0,3.3+k*1.32)
			if b.area.road_gap(r)<.3 or b.area.near_road(r).road.ground:break
			at(b,r,yaw).box(Vector3(0,.028,0),Vector3(2.9,.05,1.27),["757168","6d6a62","7b776d"][(k+n)%3],Vector3(0,.01*sin(k*2.),0))
			if k==2:last=r
		if n%3 and clear(b,last,Vector2(1.2,2.3),yaw,.15):b.put(["car",["7f4337","6b7f78","8f7a4a","59646e","84876f"][n%5]]+([true] if n%4==0 else []),last,yaw)
		else:b.keep(last,Vector2(1.5,3.4),yaw)
		break
	var mail=off(p,yaw,1.5,size.y+4.4)
	if b.area.road_gap(mail)>.4 and b.open(mail,[.2,.2],0.,.1,true):b.put(["mailbox"],mail,yaw+PI)
	# Something to do in the garden behind.
	var pick=n%6
	for k in 5:
		var q=off(p,yaw,[0.,-2.2,2.2,-4.,4.][k],-(size.y+3.9))
		var half=[Vector2(2.2,2.2),Vector2(1.9,1.9),Vector2(1.7,1.7),Vector2(1.7,.7),Vector2(2.2,2.2),Vector2(1.5,1.2)][pick]
		if not clear(b,q,half,yaw,.5):continue
		match pick:
			0,4:
				lay(b,"pool %d"%(n%3),func(g):pool(g,n%3),q,yaw,"hard")
				b.low(q,yaw,Vector2(2.1,1.3))
				b.low(q,yaw,Vector2(1.3,2.1))
			1:
				lay(b,"trampoline %d"%(n%2),func(g):trampoline(g,n%2),q,yaw,"hard")
				b.low(q,yaw,Vector2(1.6,1.6))
			2:
				lay(b,"terrace %d"%(n%3),func(g):terrace(g,n%3),q,yaw)
				b.low(q,yaw,Vector2(.75,.75))
			3:b.put(["laundry"],q,yaw)
			5:b.put(["shed"],q,yaw)
		var r=off(q,yaw,2.9 if pick<5 else 2.2,.6)
		if clear(b,r,Vector2(.6,.5),yaw,.3):
			lay(b,"grill",func(g):grill(g,0),r,yaw,"hard")
			b.low(r,yaw,Vector2(.5,.45))
		break
	front(b,p,yaw,size,n)
	# Boundary: back and both sides, one panel left out of each, others rotted away.
	var deep=size.y+7.6
	var wide=size.x+4.9
	var hedge=n%4==1
	for side in 3:
		var count=int(wide*2./2.5) if side==0 else 4
		var hole=(n/3+side*2)%count
		for k in count:
			if k==hole or b.rng.randf()<.07:continue
			var q=off(p,yaw,(k-(count-1)*.5)*2.5,-deep) if side==0 else off(p,yaw,(wide if side==1 else -wide),-deep+1.3+k*2.5)
			var turn=yaw+(0. if side==0 else PI*.5)
			if b.area.district(q).name=="BURNT ROW" or not clear(b,q,Vector2(1.2,.14),turn,.12) or b.area.road_gap(q)<1.9:continue
			if hedge:
				lay(b,"hedge %d"%(k%3),func(g):Props.draw(g,"hedge",[2.6],k%3),q,turn,"stock")
				b.low(q,turn,Vector2(1.25,.34))
			else:
				lay(b,"panel %d"%(k%4),func(g):panel(g,k%4),q,turn)
				b.wall(q,turn,Vector2(1.22,.1))
		b.keep(off(p,yaw,(hole-(count-1)*.5)*2.5,-deep) if side==0 else off(p,yaw,(wide if side==1 else -wide),-deep+1.3+hole*2.5),Vector2(1.,1.),yaw)

# Low boundary along the footway, open at the path and the drive.
static func front(b,p,yaw,size,n):
	var Plots=preload("res://old/area_plots.gd")
	var kind=["brick","hedge","rail","hedge","brick"][n%5]
	for k in 7:
		var x=(k-3)*2.5
		if absf(x)<1.6:continue
		var q=off(p,yaw,x,size.y+2.4)
		for i in 24:
			if b.area.road_gap(q)<2.6:break
			q=off(q,yaw,0,.3)
		var near=b.area.near_road(q,2.)
		if near.gap>3.1:continue
		var turn=-near.dir.angle()
		if not clear(b,q,Vector2(1.2,.14),turn,.04) and not b.open(q,[1.2,.2],turn,.04):continue
		if kind=="hedge":
			lay(b,"hedge %d"%(k%3),func(g):Props.draw(g,"hedge",[2.6],k%3),q,turn,"stock")
			b.low(q,turn,Vector2(1.25,.3))
		else:
			var v=(k+n)%4
			Plots.lay(b,"%s %d"%[kind,v],func(g):Plots.bay(g,kind,v),q,turn,"shells" if kind=="brick" else "hard")
			b.low(q,turn,Vector2(1.25,.2))

# ---- what fire and money left ----------------------------------------------
static func burnt(b,p,yaw):
	if not b.open(p,[4.1,3.2],yaw,.2):
		b.missed.append(["burnt",p])
		return
	var half=Vector2(3.9,2.9)
	for i in 6:
		for j in 5:
			if b.rng.randf()<.16:continue
			var g=earth(b,off(p,yaw,(i-2.5)*1.28,(j-2)*1.14),yaw)
			g.box(Vector3(0,.02,0),Vector3(1.24,.05,1.1),Color(["38312d","2e2927","4a3f37"][(i+j*2)%3]).lightened(b.rng.randf()*.05),Vector3(0,.03*sin(i*3.+j),0))
	var tint=Color(["4b423c","55463d","403a37"][int(absf(p.x))%3])
	for w in [[Vector2(-1,1),Vector2(1,1),[.5]],[Vector2(1,-1),Vector2(-1,-1),[.3]],[Vector2(-1,-1),Vector2(-1,1),[.6]],[Vector2(1,1),Vector2(1,-1),[]]]:b.ruin(p,yaw,w[0]*half,w[1]*half,w[2],tint,1.9,1.15)
	# The chimney stands, the roof lies across the rooms.
	var c=off(p,yaw,2.4,-1.7)
	var g=wood(b,c,yaw)
	g.box(Vector3(0,.7,0),Vector3(1.7,1.4,1.1),"5e4036")
	g.box(Vector3(0,.5,.57),Vector3(.9,.8,.06),"161415")
	for k in 7:g.box(Vector3(.01*sin(k*3.),1.7+k*.5,0),Vector3(1.-.03*k,.48,.85-.02*k),["6b473b","5e4036","74503f"][k%3],Vector3(0,.02*sin(k*2.),0))
	g.box(Vector3(0,5.05,0),Vector3(1.,.14,.9),"3c3431")
	b.wall(c,yaw,Vector2(.85,.55))
	g=wood(b,p,yaw)
	for k in 7:
		var a=k*1.7+p.x
		g.rod(Vector3(-2.6+k*.8,.12,cos(a)*1.6),Vector3(-1.4+k*.7,.35+.6*absf(sin(a)),-cos(a)*1.9),.085,"241f1e" if k%2 else "352d2a",.7,5)
	for k in 5:g.solid(Vector3(sin(k*2.4)*2.4,.08,cos(k*2.4)*1.7),Vector3(1.4,.22,1.),"57504a" if k%2 else "302b29",.4,Vector3(0,k,0),7)
	if b.open(off(p,yaw,-1.6,-1.6),[1.,.6],yaw,.3):b.put(["bed"],off(p,yaw,-1.6,-1.6),yaw)
	b.put(["embers"],off(p,yaw,.6,.4),yaw)
	b.keep(off(p,yaw,0,4.6),Vector2(1.2,1.6),yaw)

# A house that stopped at its timber: slab, studs, plates and half the rafters.
static func frame(b,p,yaw,half):
	var pine=["b08f62","a5835a","bc9b6c","977650"]
	var g=at(b,p,yaw)
	g.box(Vector3(0,.03,0),Vector3(half.x*2.+.5,.1,half.y*2.+.5),"928c80")
	for k in 9:g.box(Vector3(b.rng.randf_range(-1.,1.)*half.x*.8,.1,b.rng.randf_range(-1.,1.)*half.y*.8),Vector3(1.1,.04,.14),pine[k%4],Vector3(0,k*1.1,0))
	var doors={0:[half.x*.9-1.1,half.x*.9+1.1],1:[half.y-1.05,half.y+1.05],3:[half.y-1.05,half.y+1.05]}
	var corners=[Vector2(-half.x,half.y),half,Vector2(half.x,-half.y),-half]
	for e in 4:
		var a=corners[e]
		var c=corners[(e+1)%4]
		var way=a.direction_to(c)
		var span=a.distance_to(c)
		var spin=yaw-way.angle()
		var hole=doors.get(e,[99.,99.])
		var from=0.
		for to in [hole[0],span]:
			if to>span:to=span
			if to-from>.5:b.low(off(p,yaw,(a+way*(from+to)*.5).x,(a+way*(from+to)*.5).y),spin,Vector2((to-from)*.5,.1))
			from=hole[1]
			if from>span:break
		var n=int(span/.62)
		for k in n+1:
			var u=k*span/n
			if u>hole[0]+.1 and u<hole[1]-.1 or (k*5+e*3+int(absf(p.x)))%13==6:continue
			var q=a+way*u
			wood(b,off(p,yaw,q.x,q.y),spin).box(Vector3(0,1.3,0),Vector3(.09,2.5,.14),pine[(k+e)%4],Vector3(0,0,.015*sin(k*3.)))
		var mid=(a+c)*.5
		g=wood(b,off(p,yaw,mid.x,mid.y),spin)
		for y in [2.52,2.62]:g.box(Vector3(0,y,0),Vector3(span+.1,.09,.15),pine[e])
		if e in [1,2]:
			# Sheathing got as far as one corner.
			for j in 2:g.box(Vector3((j-.5)*1.24+(span*.25 if e==1 else -span*.3),1.3,-.1),Vector3(1.2,2.3,.03),["c0a273","b39465"][j])
	var m=int(half.x*2./.95)
	for k in m:
		if k<m/3 or (k*3)%7==5:continue
		var x=-half.x+(k+.5)*half.x*2./m
		g=wood(b,off(p,yaw,x,0),yaw)
		for s in [-1,1]:g.rod(Vector3(0,2.6,s*(half.y+.3)),Vector3(0,4.4,0),.07,pine[k%4],1.,4)
		g.box(Vector3(0,2.68,0),Vector3(.08,.14,half.y*2.),pine[(k+1)%4])
	g=wood(b,off(p,yaw,half.x*.3,0),yaw)
	g.box(Vector3(0,4.42,0),Vector3(half.x*1.3,.18,.07),pine[2])
	for v in [[-.55,-.6,["boards"]],[.6,-.55,["pallets"]],[-.6,.5,["crates"]]]:
		var q=off(p,yaw,v[0]*half.x,v[1]*half.y)
		if b.rng.randf()<.8:b.add(v[2],q,yaw,.55)
	b.keep(off(p,yaw,0,half.y+2.),Vector2(1.4,1.8),yaw)

# ---- school and supermarket ------------------------------------------------
static func lino(b,p,yaw,half,tints):
	var nx=int(half.x*2./1.5)
	var ny=int(half.y*2./1.5)
	for i in nx:
		for j in ny:
			if b.rng.randf()<.06:continue
			var g=at(b,off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y),yaw)
			g.box(Vector3(0,.015,0),Vector3(half.x*2./nx-.03,.05,half.y*2./ny-.03),Color(tints[(i+j)%2]).darkened(b.rng.randf()*.16))

static func desk(g,n):
	g.box(Vector3(0,.68,0),Vector3(1.1,.06,.55),"a8875a" if n else "977648",Vector3(0,.08*n,0))
	for s in [-1,1]:g.box(Vector3(s*.48,.34,0),Vector3(.05,.68,.45),"5b6468")
	g.box(Vector3(.05,.42,.62),Vector3(.45,.05,.42),"8b5a3c",Vector3(0,.3*n,.0))
	g.box(Vector3(.05,.7,.82),Vector3(.45,.42,.05),"8b5a3c",Vector3(.1,.3*n,0))
	if n==0:g.box(Vector3(.2,.72,0),Vector3(.3,.03,.22),"c9c2ab",Vector3(0,.4,0))

static func school(b,p,yaw,half):
	var brick=Color("85503f")
	lino(b,p,yaw,half,["a39c84","7f8c80"])
	var long=half.x>10.
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.2,.5,.8] if long else [.3,.72],brick,3.,1.5)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.34,.72] if long else [.5],brick,3.2,1.3)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],brick,3.,1.2)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],brick,3.,1.2)
	var rooms=3 if long else 2
	var w=half.x*2./rooms
	for r in rooms:
		var x=-half.x+(r+.5)*w
		if r:b.ruin(p,yaw,Vector2(x-w*.5,-half.y),Vector2(x-w*.5,half.y),[.62],Color("9a937f"),2.4,1.25)
		var g=wood(b,off(p,yaw,x+w*.12,-half.y+.3),yaw)
		if r==1 and long:
			# Entrance hall with lockers along the back.
			for k in 8:
				if k==4:continue
				g=at(b,off(p,yaw,x-w*.38+k*.82,-half.y+.62),yaw)
				g.box(Vector3(0,1.,0),Vector3(.78,2.,.6),["4f6f72","5a7a7c","48666a"][k%3])
				g.box(Vector3(.1*(k%2),1.,.33+(.2 if k%3==1 else 0.)),Vector3(.68,1.86,.04),"688487",Vector3(0,.7 if k%3==1 else 0.,0))
				b.wall(off(p,yaw,x-w*.38+k*.82,-half.y+.62),yaw,Vector2(.4,.32))
			for v in [[-.3,.45,["bench"]],[.3,.5,["planter"]]]:b.add(v[2],off(p,yaw,x+v[0]*w,v[1]*half.y),yaw,.8)
			continue
		g.box(Vector3(0,1.7,.02),Vector3(3.2,1.25,.08),"6b5334")
		g.box(Vector3(0,1.7,.07),Vector3(3.,1.08,.04),"2f463d")
		for k in 4:g.box(Vector3(k*.6-.9,1.8+.12*sin(k*2.),.1),Vector3(.4,.03,.01),"c5cbbb",Vector3(0,0,.1*sin(k*3.)))
		for i in 3:
			for j in 2:
				var q=off(p,yaw,x+(i-1)*1.95+b.rng.randf_range(-.2,.2),-half.y*.28+j*2.1+b.rng.randf_range(-.2,.2))
				if b.rng.randf()<.8 and b.open(q,[.6,.5],yaw,.6):
					var n=b.rng.randi_range(0,1)
					lay(b,"desk %d"%n,func(g2):desk(g2,n),q,yaw+b.rng.randf_range(-.3,.3))
					b.low(q,yaw,Vector2(.55,.4))
	if long:
		# Porch over the middle door: two columns and a slab with the school's crest.
		for s in [-1,1]:
			var q=off(p,yaw,s*2.5,half.y+2.4)
			var g=wood(b,q,yaw)
			g.box(Vector3(0,1.7,0),Vector3(.5,3.4,.5),"b3a88f")
			b.wall(q,yaw,Vector2(.28,.28))
		var g=wood(b,off(p,yaw,0,half.y+1.6),yaw)
		g.box(Vector3(0,3.5,.7),Vector3(6.2,.3,.9),"a59a82")
		g.box(Vector3(0,3.95,1.),Vector3(3.6,.8,.14),brick.darkened(.1))
		g.solid(Vector3(0,3.98,1.1),Vector3(.62,.05,.62),"c9a95a",1.,Vector3(PI*.5,0,0),12)
		for s in [-1,1]:
			for k in 4:g.box(Vector3(s*(.55+k*.28),3.98,1.09),Vector3(.18,.34-.03*k,.03),"d1c7ab")
		b.keep(off(p,yaw,0,half.y+3.),Vector2(1.8,2.6),yaw)

static func shelf(g,n):
	g.box(Vector3(0,.1,0),Vector3(3.,.2,.95),"6b7072")
	g.box(Vector3(0,.95,0),Vector3(3.,1.6,.08),"8d9089")
	for s in [-1,1]:
		for y in [.45,.95,1.45]:
			g.box(Vector3(0,y,s*.27),Vector3(2.96,.05,.42),"a7a798")
			for k in 6:
				if (k*5+int(y*4.)+n*3+s)%4<2:continue
				g.box(Vector3(k*.46-1.15,y+.17,s*.27),Vector3(.32,.3,.26),["8a4a3a","a8894e","5d7a68","62748a","b5ab92"][(k+n+int(y*6.))%5],Vector3(0,.2*sin(k*2.),0))

static func market(b,p,yaw,half):
	lino(b,p,yaw,half,["b0a88f","9d9780"])
	var tint=Color("9c8d70")
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.24,.76],tint,3.,1.9)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.28,.72],tint,3.,1.9)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],tint,3.,1.4)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,3.,1.4)
	for i in 5:
		for s in [-1,1]:
			var q=off(p,yaw,(i-2)*4.3,s*2.35-.1)
			if not b.open(q,[1.5,.5],yaw,.7) or b.rng.randf()<.14:continue
			var over=b.rng.randf()<.18
			lay(b,"shelf %d"%(i%3),func(g):shelf(g,i%3),q,yaw+(b.rng.randf_range(-.4,.4) if over else 0.),"hard")
			b.wall(q,yaw,Vector2(1.5,.5))
	for v in [[-.9,.72,["cart"]],[-.1,.1,["cart"]],[.55,-.05,["cart"]],[.9,-.7,["cooler"]],[-.9,-.7,["crates"]]]:b.add(v[2],off(p,yaw,v[0]*half.x,v[1]*half.y),yaw+b.rng.randf_range(-.4,.4),.5)
	# Striped awning on what is left of the front, seen from the street.
	for s in [-1,1]:
		var g=at(b,off(p,yaw,s*half.x*.0+s*2.7,half.y+.7),yaw)
		for k in 8:g.box(Vector3((k-3.5)*.62,2.25,0),Vector3(.6,.05,1.5),"9a4636" if k%2 else "cfc6ac",Vector3(.32,0,.01*sin(k*3.)))
		for x in [-2.4,2.4]:g.rod(Vector3(x,0,.62),Vector3(x,2.05,.62),.04,"6b6a62",1.,5)

# ---- landmarks of the estate -----------------------------------------------
static func field(b,mid):
	var g
	for v in [[0,-6.6,25.,.12],[0,6.6,25.,.12],[-12.5,0,.12,13.2],[12.5,0,.12,13.2],[0,0,.12,13.2],[-10.,-3.,.1,.0],[-9.6,0,.1,6.4],[9.6,0,.1,6.4],[-11.,-3.2,2.9,.1],[-11.,3.2,2.9,.1],[11.,-3.2,2.9,.1],[11.,3.2,2.9,.1]]:
		if v[2]*v[3]==0.:continue
		var n=maxi(1,int(maxf(v[2],v[3])/1.6))
		for k in n:
			if b.rng.randf()<.16:continue
			var u=(k+.5)/n-.5
			g=earth(b,mid+Vector2(v[0]+(u*v[2] if v[2]>1. else 0.),v[1]+(u*v[3] if v[3]>1. else 0.)))
			g.box(Vector3(0,.014,0),Vector3(v[2]/n-.06 if v[2]>1. else v[2],.012,v[3]/n-.06 if v[3]>1. else v[3]),Color("c4bda6").darkened(b.rng.randf()*.2))
	for k in 18:
		if k%7==3:continue
		g=earth(b,mid+Vector2.from_angle(k*TAU/18.)*2.4,-k*TAU/18.+PI*.5)
		g.box(Vector3(0,.014,0),Vector3(.8,.012,.1),"b9b29b")
	for s in [-1,1]:
		var q=mid+Vector2(s*12.7,0)
		g=at(b,q,PI*.5)
		for x in [-1.8,1.8]:
			g.rod(Vector3(x,0,0),Vector3(x,1.9,0),.055,"c9c4b4",1.,6)
			g.rod(Vector3(x,1.9,0),Vector3(x,0,s*1.),.035,"8d8b84",1.,4)
			b.wall(q+Vector2(0,x),0.,Vector2(.1,.1))
		g.rod(Vector3(-1.8,1.9,0),Vector3(1.8,1.9 if s>0 else 1.55,0),.055,"c9c4b4",1.,6)
		for k in 9:g.rod(Vector3(k*.44-1.76,1.88,0),Vector3(k*.44-1.76,.05,s*.95),.012,"a7a698",1.,3)
		for k in 4:g.rod(Vector3(-1.8,1.6-k*.45,s*.22*k),Vector3(1.8,1.6-k*.45,s*.22*k),.012,"a7a698",1.,3)
	# Bleachers with the evacuation notices still on the rail.
	for i in 3:
		var q=mid+Vector2((i-1)*5.4,-9.7)
		if not b.open(q,[2.5,1.2],0.,.2):continue
		g=at(b,q)
		for j in 4:
			g.box(Vector3(0,.35+j*.36,.9-j*.62),Vector3(5.,.07,.42),["8a7a5c","7d6d51","948363"][(i+j)%3],Vector3(0,0,.02 if j==2 and i==1 else 0.))
			for x in [-2.2,0.,2.2]:g.box(Vector3(x,.17+j*.18,.9-j*.62),Vector3(.07,.34+j*.36,.07),"5b6468")
		b.low(q,0.,Vector2(2.5,1.2))
	var q=mid+Vector2(15.6,-7.6)
	if b.open(q,[1.6,.4],0.,.2):
		g=at(b,q)
		for x in [-1.3,1.3]:g.box(Vector3(x,1.5,0),Vector3(.14,3.,.14),"5b6468")
		g.box(Vector3(0,3.1,0),Vector3(3.4,1.5,.2),"37503f")
		for s in [-1,1]:g.box(Vector3(s*.85,3.,.12),Vector3(.7,.7,.03),"1d2320")
		g.box(Vector3(0,3.65,.12),Vector3(2.8,.18,.03),"c9c2ab")
		b.wall(q,0.,Vector2(1.45,.14))

# The estate's water tower, seen from all over the hill.
static func tower(b,p):
	var g=at(b,p)
	for k in 6:
		var a=k*TAU/6.+.3
		var foot=Vector3(cos(a)*2.7,0,sin(a)*2.7)
		var top=Vector3(cos(a)*2.,7.,sin(a)*2.)
		g.rod(foot,top,.13,"7d8784",1.,6)
		var c=(k+1)*TAU/6.+.3
		for j in 2:
			var u=.12+j*.42
			var v=u+.4
			g.rod(foot.lerp(top,u),Vector3(cos(c)*2.7,0,sin(c)*2.7).lerp(Vector3(cos(c)*2.,7.,sin(c)*2.),v),.04,P.RUST,1.,4)
			g.rod(foot.lerp(top,v),Vector3(cos(c)*2.7,0,sin(c)*2.7).lerp(Vector3(cos(c)*2.,7.,sin(c)*2.),v),.05,"6b7572",1.,4)
		b.wall(p+Vector2(foot.x,foot.z),0.,Vector2(.3,.3))
	g.rod(Vector3.ZERO,Vector3(0,7.2,0),.32,"6b7572",1.,8)
	b.wall(p,0.,Vector2(.4,.4))
	g.solid(Vector3(0,7.1,0),Vector3(4.6,1.3,4.6),"8f9c98",1.25,Vector3.ZERO,18)
	g.solid(Vector3(0,8.7,0),Vector3(5.8,2.2,5.8),"9aa7a2",1.,Vector3.ZERO,18)
	g.solid(Vector3(0,10.4,0),Vector3(5.9,1.3,5.9),"7a4a3a",.12,Vector3.ZERO,18)
	for y in [7.75,9.75]:g.solid(Vector3(0,y,0),Vector3(5.92,.12,5.92),"6b7572",1.,Vector3.ZERO,18)
	P.ring(g,Vector3(0,7.5,0),3.3,.05,"5b6468",18)
	for k in 9:P.grime(g,Vector3(sin(k*.7)*2.93,9.5,cos(k*.7)*2.93),Vector3(sin(k*.7+.24)*2.93,9.5,cos(k*.7+.24)*2.93),1.6,3,P.RUST)
	P.ladder(g,Vector3(.3,.3,2.75),Vector3(.3,8.,3.),.46,15)

# A pole brought down by the fire. Its wires still lie across the verge.
static func fallen(b,p,yaw):
	if not b.open(p,[2.6,.4],yaw,.1):return
	var g=wood(b,p,yaw)
	g.rod(Vector3(-3.4,.5,0),Vector3(3.2,.2,.1),.16,"4a3c30",.8,7)
	g.box(Vector3(2.7,.4,.1),Vector3(.13,.13,1.9),"4a3c30",Vector3(.4,.1,0))
	g.solid(Vector3(1.4,.45,.5),Vector3(.7,.95,.7),"6b7572",.95,Vector3(1.3,0,.2),10)
	for s in [-1,1]:P.tube(g,[Vector3(2.7,.5,.1+s*.8),Vector3(3.6,.05,1.2*s),Vector3(4.8,.04,1.*s+.8),Vector3(5.6,.04,2.2*s)],.02,"232226",4)
	b.wall(p,yaw,Vector2(3.1,.3))

static func treehouse(b,p):
	if not b.open(p,[1.5,1.5],0.,.2):
		b.missed.append(["treehouse",p])
		return
	var g=wood(b,p,.4)
	g.rod(Vector3.ZERO,Vector3(.1,3.4,0),.5,"5f4733",.7,9)
	for k in 5:
		var a=k*TAU/5.
		g.rod(Vector3(0,2.,0),Vector3(cos(a)*1.9,4.6,sin(a)*1.7),.15,"5f4733",.5,6)
	g.box(Vector3(0,2.15,.1),Vector3(3.,.12,2.7),"8a7354")
	g.box(Vector3(0,2.8,-.95),Vector3(2.4,1.3,.09),"9a7f58")
	for s in [-1,1]:g.box(Vector3(s*1.2,2.8,-.2),Vector3(.09,1.3,1.5),"8a6f4c")
	g.box(Vector3(0,3.6,-.2),Vector3(2.9,.09,2.),"7a4a3a",Vector3(.2,0,0))
	for k in 6:g.box(Vector3(1.05,.3+k*.33,1.45-.04*k),Vector3(.6,.07,.07),"a48a60",Vector3(0,0,.06*sin(k*3.)))
	for s in [-.28,.28]:g.rod(Vector3(1.05+s,0,1.5),Vector3(1.05+s,2.2,1.3),.03,"6d5940",1.,4)
	g=earth(b,p)
	for k in 5:
		var a=k*TAU/5.+.4
		g.solid(Vector3(cos(a)*1.8,4.9+.2*sin(k*2.),sin(a)*1.6-.4),Vector3(2.4,1.5,2.2),["4d5a2e","6b7236","5d6832"][k%3],.5,Vector3(.2,k,.1),7)
	b.wall(p,0.,Vector2(.6,.6))

# ---- edges -----------------------------------------------------------------
static func edge(b):
	var land=b.area.shapes[0]
	var taken=[]
	var roofs=[]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var span=a.distance_to(c)
		var yaw=-way.angle()
		var ash=b.area.district((a+c)*.5).name=="BURNT ROW"
		var ravine=false
		var n=maxi(1,roundi(span/2.5))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.45
			if b.area.entries.any(func(e):return e.distance_to(p)<3.4) or Pine.tarred(b,p):continue
			var pick=int(absf(sin(floorf(p.x/9.)*1.7+floorf(p.y/9.)*2.9))*10.)
			if ravine:
				P.rock(earth(b,p),Vector3(0,-.1,0),Vector3(2.4,1.5,1.9)*b.rng.randf_range(.7,1.2),["827b70","756f66","8d8576"][k%3],k)
				if k%2:Pine.shrub(b,p+out*1.4)
			elif ash:
				if k%3:lay(b,"char %d"%(k%2),func(g):charred(g,k%2),p,yaw)
				else:P.rock(earth(b,p),Vector3.ZERO,Vector3(1.3,.7,1.),"5b534b",k)
			elif pick<4:lay(b,"hedge %d"%(k%3),func(g):Props.draw(g,"hedge",[2.6],k%3),p,yaw,"stock")
			elif b.rng.randf()<.9:lay(b,"panel %d"%(k%4),func(g):panel(g,k%4),p,yaw)
		# Gardens, roofs and old trees of the streets nobody goes to.
		for row in 4:
			var m=maxi(1,int(span/[3.4,8.6,9.4,5.][row]))
			for k in m:
				var p=a+way*(k+b.rng.randf_range(.3,.7))*span/m+out*([3.2,9.4,18.,27.][row]+b.rng.randf_range(-.6,.9))
				if b.area.edge_gap(p)<[2.2,7.6,15.,23.][row] or Pine.tarred(b,p) or b.area.road_gap(p)<([1.4,5.2,5.2,5.2][row]):continue
				if ash and row!=2:
					if taken.any(func(v):return v.distance_to(p)<3.):continue
					taken.append(p)
					b.vista("dead",true,p,b.rng.randf()*TAU)
				elif row in [0,3] or ravine or roofs.any(func(v):return v.distance_to(p)<9.) or taken.any(func(v):return v.distance_to(p)<4.4):
					if taken.any(func(v):return v.distance_to(p)<3.) or roofs.any(func(v):return v.distance_to(p)<4.6):continue
					taken.append(p)
					oak(b,p,out.y>.3 and row<2)
				else:
					roofs.append(p)
					home(b,p,atan2(-out.x,-out.y))

static func oak(b,p,small):
	var k=int(absf(p.x*2.+p.y))%3
	lay(b,"oak %d %s"%[k,small],func(g):Props.tree(g,"oak",(2.6 if small else 4.2)+k*.5,k*2.1),p,b.rng.randf()*TAU,"stock")

static func home(b,p,yaw):
	var v=b.rng.randi_range(0,3)
	lay(b,"home %d"%v,func(g):Props.home(g,v,true),p,yaw+b.rng.randf_range(-.06,.06))

static func charred(g,n):
	for x in [-1.2,1.2]:g.box(Vector3(x,.6,0),Vector3(.12,1.2-.4*n,.12),"2b2624")
	for k in 9:
		if (k*3+n*4)%5<2:continue
		var h=.4+.8*absf(sin(k*2.3+n))
		g.box(Vector3((k-4)*.272,h*.5,.02),Vector3(.23,h,.045),"332c29" if k%2 else "453a33",Vector3(0,0,.05*sin(k*3.)))
