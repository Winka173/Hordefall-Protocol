extends RefCounted
# Set pieces of Lockdown. `b` is the builder in area_build.gd. Local x runs to
# the right and z towards the camera when the yaw is 0, metres everywhere.
const Kit=preload("res://old/area_modern.gd")
const FK=preload("res://old/area_fort_kit.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Monuments=preload("res://old/monuments.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const WALL=["9a9a94","92938e","a19f97"]
const BLOCK=["8d8f8b","858883","96958f"]
const STEEL="7f8788"
const DARK="34393b"
const ORANGE=["b5622f","a8582b","bd6c38"]
const DOOR="5b6a6d"

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func lay(b,key,draw,p,yaw,into="hard"):
	key="jail "+key
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.cast),p,yaw,b.area.height(p))
static func light(b,p,yaw):b.arena.fixtures.append(["flood",p,yaw,null])
# Height of a wall that leaves by `out`: low towards the camera, tall behind.
static func tall(out,low,side,back):return low if out.y>.33 else (back if out.y<-.33 else side)

static func furnish(b,plan):
	Pine.plant(b)
	var trace=PackedVector2Array(FK.pts(plan.WALL))
	hub(b,plan.HUB,plan.WINGS)
	for w in plan.WINGS:wing(b,plan.HUB,w)
	breach(b,trace[7])
	outer(b,trace)
	lock(b)
	var wire=Array(Geometry2D.offset_polygon(trace,-7.,Geometry2D.JOIN_MITER)[0])
	wire.append(wire[0])
	razor(b,wire,[[Vector2(10,23),3.],[Vector2(-58,23),2.6],[Vector2(-98,-44),4.],[Vector2(-100,-20),2.4],[Vector2(-40,-102),3.],[Vector2(67,-62),2.6],[Vector2(36,23),2.4]])
	yard(b)
	courts(b)
	infirmary(b)
	forecourt(b)
	visitors(b)
	shops(b,Vector2(115,-82),Vector2(13,7.5))
	garden(b)
	graves(b)
	farm(b)
	for v in plan.SHUT:post(b,Vector2(v[0],v[1]))
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.markers(b)
	for v in [[0,0,15,12],[2,-28,15,9],[-16,-81,9,3.4],[58,-21,14,7],[118,24,9,5],[-141.1,2,7,11],[-79,84,27,15]]:b.keep(Vector2(v[0],v[1]),Vector2(v[2],v[3]))

# ---- the wall ----------------------------------------------------------------
static func outer(b,trace):
	var n=trace.size()
	for i in n:
		var a=trace[i]
		var c=trace[(i+1)%n]
		var out=a.direction_to(c).orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out,trace):out=-out
		if i==n-1:
			# The landmark gate stands in this side.
			run(b,a,Vector2(13.7,30),out,i)
			run(b,Vector2(6.3,30),c,out,i)
		elif i==6:run(b,a,Vector2(81.2,-21),out,i)
		elif i==7:run(b,Vector2(78.6,-7.2),c,out,i)
		else:run(b,a,c,out,i)
	for i in n:
		if i==7:continue
		var in_=(b.plan.HUB-trace[i]).normalized()
		watch(b,trace[i],atan2(in_.x,in_.y) if i%2 else atan2(-in_.x,-in_.y),i%3!=1)

static func run(b,a,c,out,seed_):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var m=maxi(1,roundi(a.distance_to(c)/3.))
	var w=a.distance_to(c)/m
	var face=1. if b.front(yaw).dot(out)>0. else -1.
	var h=tall(out,2.4,3.2,4.1)
	for k in m:
		var p=a+way*(k+.5)*w
		if b.area.road_gap(p)<w*.5+.15:continue
		var g=Kit.cast(b,p,yaw)
		var tint=Color(WALL[(k+seed_)%3])
		g.box(Vector3(0,h*.5,0),Vector3(w-.05,h,.44),tint)
		g.box(Vector3(0,.22,0),Vector3(w,.44,.8),tint.darkened(.22))
		g.box(Vector3(-w*.5,h*.5,face*.1),Vector3(.42,h+.1,.7),tint.darkened(.1))
		# The round cap no hand can hold on to.
		g.rod(Vector3(-w*.5,h+.08,0),Vector3(w*.5,h+.08,0),.34,tint.lightened(.08),1.,8)
		if k%3==0:P.grime(g,Vector3(-w*.35,h-.2,face*.23),Vector3(w*.4,h-.2,face*.23),1.1,4,"62635d")
		if k%4==1:g.box(Vector3(.1,1.25,face*.24),Vector3(1.5,.5,.03),"b9a24d" if k%8==1 else "a7a89f")
		b.wall(p,yaw,Vector2(w*.5,.34))

# A guard post on a concrete stem, glass all round.
static func watch(b,p,yaw,lit):
	var g=Kit.cast(b,p,yaw)
	g.solid(Vector3(0,.3,0),Vector3(3.2,.6,3.2),"84857f",.9,Vector3.ZERO,8)
	g.solid(Vector3(0,3.3,0),Vector3(2.1,6.,2.1),"999993",.86,Vector3.ZERO,8)
	g.solid(Vector3(0,6.35,0),Vector3(4.4,.5,4.4),"8a8b86",1.1,Vector3.ZERO,8)
	g.solid(Vector3(0,7.05,0),Vector3(3.7,.9,3.7),"7b8688",1.,Vector3.ZERO,8)
	g.solid(Vector3(0,9.05,0),Vector3(4.7,.3,4.7),"70797b",.92,Vector3.ZERO,8)
	g.solid(Vector3(0,9.4,0),Vector3(3.2,.5,3.2),"626b6d",.3,Vector3.ZERO,8)
	g=Kit.hard(b,p,yaw)
	g.solid(Vector3(0,8.2,0),Vector3(3.3,1.4,3.3),Kit.GLASS[1],1.,Vector3.ZERO,8)
	for k in 8:
		var d=Vector3(cos(k*TAU/8.+.39),0,sin(k*TAU/8.+.39))
		g.rod(d*1.72+Vector3(0,7.4,0),d*1.72+Vector3(0,9.,0),.06,DARK,1.,5)
		g.rod(d*2.15+Vector3(0,6.6,0),d*2.15+Vector3(0,7.5,0),.035,STEEL,1.,4)
	P.ring(g,Vector3(0,7.5,0),2.15,.04,STEEL,8)
	P.ladder(g,Vector3(0,.3,1.12),Vector3(0,6.4,1.02),.5,14)
	g.box(Vector3(0,6.95,2.2),Vector3(.9,.7,.5),DARK,Vector3(.4,0,0))
	g.box(Vector3(0,6.85,2.46),Vector3(.74,.54,.04),"e9dba4",Vector3(.4,0,0))
	g.rod(Vector3(.6,9.6,0),Vector3(.6,11.,0),.04,DARK,.5,4)
	b.wall(p,yaw,Vector2(1.15,1.15))
	b.wall(p,yaw+PI*.25,Vector2(1.15,1.15))
	if lit:light(b,off(p,yaw,0,1.4),yaw)

# Second fence, with coils on top and at its foot.
static func razor_bay(g,n):
	for s in [-1,1]:g.rod(Vector3(s*1.5,0,0),Vector3(s*1.5,2.7,0),.055,STEEL,1.,6)
	g.box(Vector3(0,.07,0),Vector3(3.,.16,.28),"8b8a83")
	for y in [.2,1.4,2.55]:g.rod(Vector3(-1.5,y,0),Vector3(1.5,y,0),.026,STEEL,1.,4)
	for k in 7:
		var x=k*.43-1.29
		if n==3 and k in [2,3]:continue
		for s in [-1,1]:g.rod(Vector3(x-s*.36,.2,0),Vector3(x+s*.36,2.52,0),.011,"8d9494",1.,3)
	for coil in 2:
		var y=2.86 if coil==0 else .42
		var z=0. if coil==0 else .42
		var last=null
		for k in 22:
			var a=k*TAU/5.5
			var q=Vector3(k*3./21.-1.5,y+cos(a)*.27,z+sin(a)*.27)
			if last!=null:g.rod(last,q,.016,"a3a8a4" if k%4 else "8a6a50",1.,3)
			last=q
	if n==1:g.box(Vector3(.2,1.6,.05),Vector3(.8,.55,.02),"b9a24d")
	if n==2:
		# Somebody's jacket stayed in the coils.
		g.box(Vector3(.5,2.6,.2),Vector3(.62,.66,.06),ORANGE[0],Vector3(.3,0,.2))
		g.box(Vector3(.14,2.3,.24),Vector3(.18,.62,.05),ORANGE[1],Vector3(.2,0,.4))
static func razor(b,line,holes=[]):
	for v in Kit.along(line,3.):
		if holes.any(func(h):return h[0].distance_to(v[0])<h[1]) or not Kit.fits(b,v[0],v[3]*.42,v[1]):continue
		var n=int(v[2]/3.)
		lay(b,"razor %d"%(n%4 if n%4!=2 or n%12==2 else 0),func(g):razor_bay(g,n%4 if n%4!=2 or n%12==2 else 0),v[0],v[1])
		b.low(v[0],v[1],Vector2(v[3]*.5,.14))

# Two posts and a beam where a road goes through the wall. Local x runs across it.
static func portal(b,p,yaw,half,text):
	var g=Kit.cast(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*half,2.4,0),Vector3(1.1,4.8,1.3),"8d8e88")
		g.box(Vector3(s*half,.3,0),Vector3(1.4,.6,1.6),"7a7b76")
		b.wall(off(p,yaw,s*half,0),yaw,Vector2(.6,.7))
	g.box(Vector3(0,4.9,0),Vector3(half*2.+1.4,.8,.9),"979790")
	g=Kit.hard(b,p,yaw)
	P.hazard(g,Vector3(0,4.9,.47),half*1.1,.5,9)
	for s in [-1,1]:
		for k in 4:g.box(Vector3(s*half,.7+k*.8,.67),Vector3(1.12,.36,.03),Kit.YELLOW if k%2 else DARK)
	g.solid(Vector3(half,5.5,0),Vector3(.4,.5,.4),"d8402a",.7,Vector3.ZERO,9)
	if text:Plots.words(b,text,Vector3(p.x,5.75,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.3),yaw,.0105)

# ---- the fan -----------------------------------------------------------------
static func hub(b,p,wings):
	var g=Kit.cast(b,p)
	g.solid(Vector3(0,.0,0),Vector3(23.6,.05,23.6),"767b7c",1.,Vector3.ZERO,36)
	g.solid(Vector3(0,.02,0),Vector3(17.6,.05,17.6),"8a8f8e",1.,Vector3.ZERO,36)
	g.solid(Vector3(0,.04,0),Vector3(9.4,.05,9.4),"6d7273",1.,Vector3.ZERO,28)
	for r in [8.9,4.8]:P.ring(g,Vector3(0,.05,0),r,.06,"b9a24d",40,Vector3.UP,0.,TAU,4)
	var tints=["a34a3a","4d7488","5f7d55","b08a3a"]
	for i in wings.size():
		var d=Vector2.from_angle(deg_to_rad(wings[i][0]))
		var side=d.orthogonal()*.55
		for s in [-1,1]:FK.paint(b,p+d*5.+side*s,p+d*12.+side*s,.2,tints[i],0.,true)
		Kit.words(b,p+d*9.6+Vector2(0,.7),0.,wings[i][3],tints[i],2.4)
	for k in 33:
		var a=k*TAU/33.
		var d=Vector2.from_angle(a)
		if absf(d.x)<.27 or k in [2,14] or wings.any(func(w):return absf(angle_difference(a,deg_to_rad(w[0])))<.39):continue
		var h=tall(d,1.05,2.2,3.4)
		var q=p+d*11.7
		var yaw=atan2(d.x,d.y)
		bay(b,q,yaw,2.24,h*(.6 if k%7==3 else 1.),k,1.)
	eye(b,p)
	for v in [[-6.4,3.2,.6],[6.6,2.6,-.7],[5.4,-5.6,2.4],[-5.6,-5.2,-2.5]]:FK.desk(b,p+Vector2(v[0],v[1]),v[2],.6)
	for v in [[-3.,7.4],[7.8,-1.],[-8.2,-1.4]]:b.put(["papers"],p+Vector2(v[0],v[1]),v[0])

# One length of cell-block wall: a slit window with bars where it is tall enough.
static func bay(b,p,yaw,w,h,n,face):
	var g=Kit.cast(b,p,yaw)
	var c=Color(BLOCK[absi(n)%3])
	g.box(Vector3(0,h*.5,0),Vector3(w-.03,h,.36),c)
	g.box(Vector3(0,.2,0),Vector3(w,.4,.5),c.darkened(.25))
	if n%5==2:
		for k in 3:g.box(Vector3((k-1)*w*.28,h+.08,0),Vector3(w*.24,.2+.12*k,.3),c.darkened(.08),Vector3(0,0,.1*(k-1)))
		for k in 3:g.rod(Vector3((k-1)*w*.3,h-.1,0),Vector3((k-1)*w*.3+.08,h+.5+.15*(k%2),.05),.018,"6b4636",1.,4)
	else:g.box(Vector3(0,h+.05,0),Vector3(w,.12,.46),c.lightened(.1))
	if h>2.:
		g.box(Vector3(0,h*.68,face*.19),Vector3(1.05,.62,.04),"24292b")
		g.box(Vector3(0,h*.68-.36,face*.24),Vector3(1.25,.08,.16),c.lightened(.12))
		for k in 4:g.rod(Vector3(k*.26-.39,h*.68-.32,face*.23),Vector3(k*.26-.39,h*.68+.32,face*.23),.024,STEEL,1.,4)
	b.wall(p,yaw,Vector2(w*.5,.2))

static func rubble(b,p,yaw,n):
	var g=Kit.cast(b,p,yaw)
	for k in 9:
		var a=k*2.4+n
		var r=.3+.17*k
		g.solid(Vector3(cos(a)*r,.12,sin(a)*r),Vector3(.7-.04*k,.3,.52),BLOCK[k%3],.7,Vector3(.2*sin(a),k,.15),6)
	for k in 3:g.rod(Vector3(k*.5-.6,.1,.1),Vector3(k*.5-.3,.75+.1*k,.4),.02,"6b4636",1.,4)

static func bars_(g,_n):
	for y in [.12,1.15,2.2]:g.box(Vector3(0,y,0),Vector3(1.12,.07,.07),STEEL)
	for k in 6:g.rod(Vector3(k*.2-.5,.1,0),Vector3(k*.2-.5,2.2,0),.027,"8f9696",1.,5)
	# The door that slid open over them.
	for k in 5:g.rod(Vector3(k*.21-.36,.12,.12),Vector3(k*.21-.36,2.1,.12),.022,DOOR,1.,4)
	g.box(Vector3(.05,1.1,.13),Vector3(1.,.34,.06),DOOR)
static func bunk_(g,n):
	for x in [-.4,.4]:
		for z in [-.92,.92]:g.box(Vector3(x,.8,z),Vector3(.06,1.6,.06),"6f7677")
	for y in [.42,1.3]:
		var down=n==2 and y>1.
		var t=Vector3(.42,0,.1) if down else Vector3.ZERO
		g.box(Vector3(0,y-(.3 if down else 0.),0),Vector3(.8,.06,1.86),"7f8788",t)
		if n!=1 or y<1.:g.box(Vector3(.02,y+.09-(.3 if down else 0.),.05),Vector3(.74,.13,1.7),["a9a48f","8f9a92","9c8f78"][n],t)
	if n==0:g.box(Vector3(.1,.6,.45),Vector3(.8,.08,.8),ORANGE[0],Vector3(0,.2,.1))
static func pan_(g,_n):
	g.solid(Vector3(0,.22,0),Vector3(.42,.44,.5),"a7aca8",1.1,Vector3.ZERO,10)
	g.box(Vector3(0,.6,.22),Vector3(.5,.5,.16),"9aa09d")
	g.solid(Vector3(0,.46,-.04),Vector3(.3,.02,.36),"2d3233",1.,Vector3.ZERO,10)

# A cell block seen from above, roof gone: corridor in the middle, cells on both
# sides with their fronts slid open. Two cells per side have no outer wall left.
static func wing(b,hub_,w):
	var a=deg_to_rad(w[0])
	var yaw=-a
	var d=Vector2.from_angle(a)
	var hx=(w[2]-w[1])*.5
	var p=hub_+d*(w[1]+w[2])*.5
	var side=off(Vector2.ZERO,yaw,0,1)
	var nx=int(hx)
	for i in nx:
		for j in 4:
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*hx,(j-1.5)*2.1)
			if Kit.wear(q,6.)<.05:continue
			var c=Color("9aa19d" if j in [1,2] else "7e8583").darkened(.14*Kit.wear(q))
			var g=Kit.cast(b,q,yaw)
			g.box(Vector3(0,.015,0),Vector3(hx*2./nx-.03,.05,2.07),c)
			if j==1:g.box(Vector3(0,.05,.95),Vector3(hx*2./nx-.2,.02,.14),"b9a24d")
	var n=roundi(hx*2./3.)
	var cw=hx*2./n
	var between=lerpf(1.2,2.05,absf(side.y))
	for s in [-1,1]:
		var high=tall(side*s,1.05,2.3,3.4)
		for k in n:
			var x=-hx+(k+.5)*cw
			var gone=k in w[4] if s>0 else (k+3)%n in w[4]
			if gone:rubble(b,off(p,yaw,x,s*4.7),yaw,k)
			else:
				bay(b,off(p,yaw,x,s*4.2),yaw,cw,high,k+int(w[0]),s)
				lay(b,"bars",func(g):bars_(g,0),off(p,yaw,x-cw*.5+.62,s*1.5),yaw)
				b.low(off(p,yaw,x-cw*.5+.62,s*1.5),yaw,Vector2(.52,.08))
			if not gone and (k*5+s+int(w[0]))%4!=1:
				var kind=(k+int(w[0]))%3
				lay(b,"bunk %d"%kind,func(g):bunk_(g,kind),off(p,yaw,x+.38,s*3.5),yaw+PI*.5)
				b.low(off(p,yaw,x+.38,s*3.5),yaw,Vector2(.94,.42))
			if not gone:lay(b,"pan",func(g):pan_(g,0),off(p,yaw,x-1.05,s*3.7),yaw+(PI if s<0 else 0.),"cast")
			# What is left of the upper gallery, along the back only.
			if high>3. and not gone and Kit.wear(off(p,yaw,x,0),2.1)<.7:
				var g=Kit.cast(b,off(p,yaw,x,s*3.7),yaw)
				g.box(Vector3(0,3.2,0),Vector3(cw-.04,.18,1.1),"84877f")
				g=Kit.hard(b,off(p,yaw,x,s*3.2),yaw)
				for e in 4:g.rod(Vector3((e-1.5)*cw*.25,3.3,0),Vector3((e-1.5)*cw*.25,4.2,0),.025,STEEL,1.,4)
				g.rod(Vector3(-cw*.5,4.2,0),Vector3(cw*.5,4.2,0),.03,STEEL,1.,4)
		for k in n+1:
			var end_=k==0 or k==n
			var h=between if not end_ else tall(d*(-1. if k==0 else 1.),1.05,2.2,3.)
			var q=off(p,yaw,-hx+k*cw,s*2.88)
			var g=Kit.cast(b,q,yaw+PI*.5)
			g.box(Vector3(0,h*.5,0),Vector3(2.5,h,.3 if end_ else .2),Color(BLOCK[k%3]).lightened(.06))
			g.box(Vector3(0,h+.04,0),Vector3(2.56,.09,.4 if end_ else .28),"a3a59d")
			b.wall(q,yaw+PI*.5,Vector2(1.3,.17 if end_ else .11))
	b.keep(p,Vector2(hx+1.,5.),yaw)

# The one tower that sees into every block.
static func eye(b,p):
	var g=Kit.cast(b,p)
	g.box(Vector3(0,5.2,0),Vector3(1.7,10.4,1.7),"8b8e8a")
	for k in 4:g.box(Vector3(0,1.9+k*2.4,.87),Vector3(.7,1.1,.04),"30393b")
	for k in 4:
		var d=Vector3(cos(k*PI*.5+PI*.25),0,sin(k*PI*.5+PI*.25))
		g.rod(d*4.1,d*2.3+Vector3(0,10.2,0),.34,"979892",.8,8)
		g.solid(d*4.1+Vector3(0,.2,0),Vector3(1.2,.4,1.2),"7b7d78",.9,Vector3.ZERO,8)
		g.rod(d*3.2+Vector3(0,5.2,0),Vector3(0,5.6,0),.14,"8b8e8a",1.,6)
		b.wall(p+Vector2(d.x,d.z)*4.,PI*.25,Vector2(.42,.42))
	g.solid(Vector3(0,10.5,0),Vector3(5.6,.7,5.6),"878a86",1.32,Vector3.ZERO,12)
	g.solid(Vector3(0,11.2,0),Vector3(6.6,.8,6.6),"7b8688",1.,Vector3.ZERO,12)
	g.solid(Vector3(0,13.55,0),Vector3(8.2,.34,8.2),"6c7577",.9,Vector3.ZERO,12)
	g.solid(Vector3(0,14.2,0),Vector3(6.4,1.,6.4),"59676c",.3,Vector3.ZERO,12)
	g=Kit.hard(b,p)
	g.solid(Vector3(0,12.45,0),Vector3(6.1,1.9,6.1),Kit.GLASS[0],1.12,Vector3.ZERO,12)
	for k in 12:
		var d=Vector3(cos(k*TAU/12.),0,sin(k*TAU/12.))
		g.rod(d*3.15+Vector3(0,11.5,0),d*3.5+Vector3(0,13.4,0),.07,DARK,1.,5)
		g.rod(d*4.1+Vector3(0,10.9,0),d*4.1+Vector3(0,12.,0),.035,STEEL,1.,4)
	P.ring(g,Vector3(0,12.,0),4.1,.045,STEEL,16)
	P.ring(g,Vector3(0,10.9,0),4.1,.1,STEEL,16)
	for v in [.9,2.6,4.4]:
		var d=Vector3(cos(v),0,sin(v))
		g.solid(d*4.3+Vector3(0,12.4,0),Vector3(.9,.9,.8),DARK,.8,Vector3(.5,PI*.5-v,0),10)
	P.truss(g,Vector3(0,14.6,0),Vector3(0,18.4,0),.5,5,"a34a3a",.04,.4)
	var glow=Geo.new()
	for v in [.9,2.6]:
		var d=Vector3(cos(v),0,sin(v))
		glow.solid(d*4.75+Vector3(0,12.2,0),Vector3(.62,.1,.62),"efe3b6",1.,Vector3(1.9,PI*.5-v,0),10)
	glow.solid(Vector3(0,18.5,0),Vector3(.3,.3,.3),"ff4a2a",.8,Vector3.ZERO,8)
	shine(b,glow,p)
	b.wall(p,0.,Vector2(.95,.95))
	light(b,p+Vector2(2.6,6.4),0.)
	light(b,p+Vector2(-6.4,2.4),-.9)
	b.arena.fixtures.append(["mast",p,0.,16.8])

# Lit parts keep their colour at night. One node per piece.
static func shine(b,g,p,yaw=0.):
	var node=g.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(p.x,0,p.y)
	node.rotation.y=yaw

static func courts(b):
	# Fences close the courts between two blocks, each cut open once.
	Kit.chain(b,[[-61,-69],[-46,-88]],[[12,5.]])
	Kit.chain(b,[[12,-86],[27,-71]],[[10,5.]])
	# Bed sheets knotted into a rope still hang from the third block.
	var d=Vector2.from_angle(deg_to_rad(312))
	var q=Vector2(-16,-60)+d*24.+d.orthogonal()*4.7
	var g=Kit.cast(b,q)
	for k in 7:g.solid(Vector3(.1*sin(k*2.),.2+k*.5,.1*k),Vector3(.24,.56,.2),["c3beae","a9b0ae","b7ab95"][k%3],.6,Vector3(0,0,.2*sin(k)),6)
	for k in 5:suit(b,Vector2(-54+k*3.1,-73-k*3.+sin(k*2.)),k*1.3)
	# The kitchen boiler and its pipes.
	g=Kit.hard(b,Vector2(-9.6,-83.4))
	g.rod(Vector3(-1.5,1.1,0),Vector3(1.5,1.1,0),1.,"7a5a48",1.,14)
	for x in [-1.,1.]:g.rod(Vector3(x-.06,1.1,0),Vector3(x+.06,1.1,0),1.06,DARK,1.,14)
	P.tube(g,[Vector3(1.,2.1,0),Vector3(1.,3.2,0),Vector3(2.6,3.2,.4)],.22,"8b8d84",8)
	b.wall(Vector2(-9.6,-83.4),0.,Vector2(1.7,1.05))

# ---- yard --------------------------------------------------------------------
static func suit_(g,n):
	var c=ORANGE[n%3]
	g.box(Vector3(0,.05,0),Vector3(.56,.07,.68),c)
	for s in [-1,1]:
		g.box(Vector3(s*.15,.04,.72),Vector3(.24,.06,.84),Color(c).darkened(.08),Vector3(0,s*.08+.1*sin(n*3.),0))
		g.box(Vector3(s*.44,.04,-.06+.1*(n%2)),Vector3(.18,.05,.66),Color(c).darkened(.04),Vector3(0,-s*(.5+.3*(n%2)),0))
	g.box(Vector3(0,.09,-.1),Vector3(.34,.01,.14),"d6d1c0")
	if n%3==1:g.solid(Vector3(.05,.075,.1),Vector3(.4,.02,.5),"4a221b",.8,Vector3.ZERO,8)
static func suit(b,p,yaw):
	var n=int(absf(p.x*3.+p.y))%6
	lay(b,"suit %d"%n,func(g):suit_(g,n),p,yaw,"cast")

static func weights_(g):
	g.box(Vector3(0,.5,.3),Vector3(.5,.12,1.5),"6d4c40")
	for s in [-1,1]:
		g.box(Vector3(s*.5,.6,-.5),Vector3(.1,1.2,.1),STEEL)
		for k in 2:g.rod(Vector3(s*(.9+.13*k),1.2,-.5),Vector3(s*(1.+.13*k),1.2,-.5),.34-.06*k,DARK,1.,12)
		g.solid(Vector3(s*.9,.1,1.),Vector3(.6,.12,.6),DARK,1.,Vector3.ZERO,12)
	g.rod(Vector3(-1.2,1.2,-.5),Vector3(1.2,1.2,-.5),.03,P.CHROME,1.,6)
	for z in [-.3,.9]:g.box(Vector3(0,.24,z),Vector3(.4,.48,.1),DARK)

static func yard(b):
	# The last count: a square for each man, some with only the clothes on it.
	for i in 9:
		for j in 5:
			var q=Vector2(-9.6+i*2.6,-34+j*2.8)
			var g=Kit.cast(b,q)
			if Kit.wear(q)>.1:
				for s in [-1,1]:
					g.box(Vector3(0,.02,s*.55),Vector3(1.2,.02,.1),Kit.PAINT)
					g.box(Vector3(s*.55,.02,0),Vector3(.1,.02,1.2),Kit.PAINT)
				g.box(Vector3(.3,.025,.3),Vector3(.24,.02,.32),"b9a24d")
			if (i*7+j*5)%5 in [1,3] or i==8 and j<3:suit(b,q,sin(i*3.+j)*.5)
	# Weights: benches and bars set in concrete.
	for v in [[26,-3,.1],[30,-4,-.1],[34,-2.6,.2],[27.4,4,.0]]:
		var q=Vector2(v[0],v[1])
		if not b.open(q,[1.2,1.1],v[2],.1):continue
		lay(b,"weights",weights_,q,v[2])
		b.low(q,v[2],Vector2(1.1,.95))
	# Stand beside the ball court, two seats high.
	var s=Vector2(39.4,-34.6)
	if b.open(s,[3.4,1.2],-.1,.1):
		var g=Kit.cast(b,s,-.1)
		for k in 3:g.box(Vector3(0,.25+k*.38,.8-k*.75),Vector3(6.4,.2,.7),"918f86")
		for x in [-2.6,0.,2.6]:g.box(Vector3(x,.4,0),Vector3(.2,.8,2.2),"7d7c75")
		b.low(s,-.1,Vector2(3.2,1.1))
	# The way down for the armoury side.
	Kit.palisade(b,[[-84,-38],[-68,-9],[-45,13]],[[8,4.],[33,5.],[52,5.]],"5f6a6c")
	Kit.drain(b,Vector2(-14,13.4),Vector2(14,13.4))
	Kit.manhole(b,Vector2(-9,-14))
	Kit.words(b,Vector2(0,14.6),0.,"STAY INSIDE THE LINE",Kit.YELLOW,1.2)
	FK.frame(b,Vector2(0,0),0.,Vector2(15,12),.22,Kit.YELLOW)
	for v in [[-52,-30],[-70,-58],[24,-94],[-34,8]]:FK.stains(b,Vector2(v[0],v[1]),v[0])

# ---- lorry lock --------------------------------------------------------------
static func lock(b):
	portal(b,Vector2(-7,30),0.,4.9,"ONE GATE AT A TIME")
	portal(b,Vector2(-107.8,-42),PI*.5,3.4,"")
	portal(b,Vector2(59,-87),-atan2(38.,34.),5.2,"SHOPS")
	Kit.slide(b,Vector2(-6,52),0.,8.6)
	Kit.slide(b,Vector2(-9,23.4),.35,8.4,.8)
	# Two prison buses never got out from between the gates.
	Plots.coach(b,Vector2(-14.4,41),PI*.5,1,"6f7c80")
	Plots.coach(b,Vector2(.4,38.4),1.36,0,"6f7c80")
	Kit.chain(b,[[-18.4,31.5],[-18.4,52]],[[4.5,1.]],true)
	Kit.chain(b,[[4.6,31.5],[4.6,52]],[[16.6,1.]],true)
	Kit.chain(b,[[-18.4,52],[-10.8,52]],[],true)
	Kit.booth(b,Vector2(-21.4,54.4),0.,4.,1.1,"PRISON CONTROL")
	Kit.hatch(b,Vector2(-6.8,47.6),0.,Vector2(3.4,1.4),Kit.YELLOW)
	Kit.hatch(b,Vector2(-7.4,33.4),0.,Vector2(3.4,1.4),Kit.YELLOW)
	Kit.words(b,Vector2(-6.6,42.),0.,"STOP",Kit.PAINT,2.4)
	Kit.bollards(b,Vector2(7,33.6),Vector2(13.2,33.6),2.1)
	Kit.drain(b,Vector2(-10,37),Vector2(-3.4,37))
	watch(b,Vector2(-23.4,31.6),0.,true)

# Holding cages in front of the lock, and the desk they waited for.
static func forecourt(b):
	for i in 3:
		var x=-48.+i*8.4
		Kit.chain(b,[[x-3.4,50],[x-3.4,43],[x+3.4,43],[x+3.4,50],[x-3.4,50]],[[25.7,.5],[3.4,.5] if i==1 else [12.1,.5]],false)
		for k in 3:
			if (k+i)%3!=2:suit(b,Vector2(x-1.8+k*1.6,45.6+k%2*1.4),k+i)
		b.add(["bench"],Vector2(x,44.4),0.,.1)
	Kit.hatch(b,Vector2(-39.6,53.6),0.,Vector2(13,1.1))
	Kit.jersey(b,[[-58,51],[-58,57]])
	Kit.jersey(b,[[26,54.6],[44,54.6]],[[9,5.]])
	Kit.tactile(b,Vector2(21,46),Vector2(21,56))
	Kit.zebra(b,Vector2(10,60.6),0.,6.,6.4)
	Kit.pylon(b,Vector2(44,36.6),0.,"INTAKE","police",4.4)
	for x in [-19,7]:Kit.zebra(b,Vector2(-5,88. if x<0 else 108.),PI*.5,5.,5.6)

# ---- infirmary ---------------------------------------------------------------
static func infirmary(b):
	Kit.block(b,Vector2(60,-35),0.,Vector2(9,5),3,"hospital",FK.fitter(["ward","lab","ward"]))
	FK.frame(b,Vector2(59,-22),0.,Vector2(11,6),.14)
	FK.paint(b,Vector2(59,-28),Vector2(59,-16),.14)
	for x in [53.6,63.]:
		Kit.tunnel(b,Vector2(x,-22),0.,9.,3.8)
		for k in 3:FK.cot(b,Vector2(x+1.2,-25+k*2.8),.06*(k-1),.4+.2*k)
	Kit.tape(b,[[48,-15],[52,-14.6],[57,-15.2]])
	Kit.hatch(b,Vector2(51,-6.6),0.,Vector2(3.4,1.3),"a33a2d")
	Kit.chain(b,[[47.6,-53],[47.6,-30]],[[8,4.],[19,4.]],false,.5)
	Plots.shroud(b,Vector2(60,.4),0.,2,3)
	Kit.words(b,Vector2(59,-14.8),0.,"NO VISITS",Kit.PAINT,1.2)

# ---- visiting hall -------------------------------------------------------------
# Glass between two rows of stools, a telephone on each side of it.
static func booth_(b,_r,p,yaw,_half):
	var q=off(p,yaw,-.9,-.2)
	var g=Kit.cast(b,q,yaw)
	g.box(Vector3(0,.42,0),Vector3(3.4,.84,.5),"6d757a")
	g.box(Vector3(0,.88,0),Vector3(3.6,.08,1.),"a59f8c")
	g=Kit.hard(b,q,yaw)
	for k in 3:
		g.box(Vector3(k*1.14-1.14,1.45,0),Vector3(1.06,1.02,.04),Kit.GLASS[k%3])
		for s in [-1,1]:
			g.box(Vector3(k*1.14-.72,1.35,s*.14),Vector3(.14,.36,.1),"26292a")
			g.solid(Vector3(k*1.14-1.14,.46,s*.95),Vector3(.42,.08,.42),"3f4a4c",1.,Vector3.ZERO,10)
			g.rod(Vector3(k*1.14-1.14,0,s*.95),Vector3(k*1.14-1.14,.44,s*.95),.05,STEEL,1.,5)
	for k in 4:g.box(Vector3(k*1.14-1.71,1.3,0),Vector3(.08,1.3,.6),STEEL)
	g.box(Vector3(.3,1.4,.03),Vector3(.24,.3,.01),"8a3a30",Vector3(0,0,.3))
	b.low(q,yaw,Vector2(1.75,.45))

static func visitors(b):
	Kit.block(b,Vector2(70,79),0.,Vector2(13,5),4,"office",func(b2,r,q,y,h):booth_(b2,r,q,y,h))
	Kit.pylon(b,Vector2(104.6,87),-.5,"VISITORS","police",4.6)
	for v in [[19.4,74.4,0.,.55],[19.4,84.6,PI,.45],[19.4,98.6,0.,.35]]:Kit.parking(b,Vector2(v[0],v[1]),v[2],8,v[3])
	Kit.arrow(b,Vector2(12,79.6),PI*.5)
	Kit.arrow(b,Vector2(26,91.6),-PI*.5)
	Kit.kerb(b,[[7.6,70.6],[31.6,70.6],[33.2,104]],[[34,6.]])
	Kit.kerb(b,[[7.6,70.6],[7.6,104]],[[9,6.],[21,5.]])
	# The fence of letters: ribbons, photographs, candles along its foot.
	var line=[[45,70],[96,70]]
	var holes=[[8,3.],[26,4.],[45,3.]]
	Kit.palisade(b,line,holes)
	for v in Kit.along(line,1.1):
		if b.area.road_gap(v[0])<.4 or Kit.gap(v[2],3.,holes):continue
		var n=int(v[2]*3.)
		var g=Kit.cast(b,v[0])
		for k in 2:
			if (n+k)%4==0:continue
			g.box(Vector3(k*.5-.3,.8+.3*float((n+k)%4),-.12),Vector3(.26+.06*float(n%2),.34,.02),["d6d1c0","b9a98a","a34a3a","6f8a94","c9b45f"][(n+k*2)%5],Vector3(0,0,.14*sin(n+k)))
		if n%3==0:
			g.solid(Vector3(.1,.12,-.5),Vector3(.18,.24,.18),"d8d0b4",.9,Vector3.ZERO,8)
			g.solid(Vector3(.34,.09,-.62),Vector3(.18,.18,.18),"a84f3f",.9,Vector3.ZERO,8)
		if n%5==1:
			for k in 3:g.solid(Vector3(-.2+k*.14,.16,-.6),Vector3(.12,.3,.12),["b5a24a","a85a5a","c9c4b2"][k],.3,Vector3(.4,k,0),5)
	Kit.brick(b,[[86,66.8],[86,85]],[[9,4.]],true,"7a5a48")

# ---- workshops -----------------------------------------------------------------
static func press_(g,n):
	var c=["5f7468","6f7068","53666e"][n]
	g.box(Vector3(0,.3,0),Vector3(1.5,.6,1.2),DARK)
	g.box(Vector3(0,1.5,-.35),Vector3(1.4,2.,.5),c)
	g.box(Vector3(0,2.35,.1),Vector3(1.4,.6,1.2),c)
	g.rod(Vector3(0,1.5,.25),Vector3(0,2.1,.25),.16,P.CHROME,1.,8)
	g.box(Vector3(0,1.4,.25),Vector3(.8,.14,.6),"8b8d84")
	g.box(Vector3(0,.7,.3),Vector3(1.,.2,.7),"77786f")
	g.rod(Vector3(.8,2.3,-.3),Vector3(1.02,2.3,-.3),.44,DARK,1.,12)
	g.box(Vector3(-.5,1.9,.42),Vector3(.24,.3,.06),"b9a24d")
	P.hazard(g,Vector3(0,.32,.62),1.4,.2,8)
static func plates_(g,n):
	for k in 16:
		var a=k*2.4+n
		var r=.13*sqrt(k)*1.5
		g.box(Vector3(cos(a)*r*1.4,.03+.035*(16-k)*.5,sin(a)*r),Vector3(.52,.02,.26),["d3cfbf","c9ab4a","5f7f94","c9c4b2"][(k+n)%4],Vector3(.12*sin(k*3.),k*1.7,.1*cos(k*2.)))

static func shops(b,p,half):
	b.own(p)
	var look=Kit.LOOKS["depot"]
	var nx=int(half.x)
	var ny=int(half.y)
	for i in nx:
		for j in ny:
			var q=p+Vector2(((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			if Kit.wear(q,6.)<.04:continue
			Kit.cast(b,q).box(Vector3(0,.012,0),Vector3(half.x*2./nx-.03,.05,half.y*2./ny-.03),Color("7e807b" if (i+j)%2 else "74766f").darkened(.13*Kit.wear(q)))
	Kit.partition(b,p,0.,Vector2(-half.x,half.y),half,[.18,.5,.82],look,3.4,1.8,"lw")
	Kit.partition(b,p,0.,Vector2(half.x,-half.y),-half,[.28,.72],look,3.8,1.6,"wl")
	Kit.partition(b,p,0.,-half,Vector2(-half.x,half.y),[.5],look,3.4,1.7)
	Kit.partition(b,p,0.,half,Vector2(half.x,-half.y),[.5],look,3.4,1.7)
	# Saw-tooth roof, only over the back.
	for i in 6:
		var x=((i+.5)/6.*2.-1.)*half.x
		var w=half.x/3.
		var g=Kit.hard(b,p+Vector2(x,-half.y+1.1))
		if i!=3:
			g.box(Vector3(.2,4.6,0),Vector3(w*.94,.1,2.6),["6f7f7e","7a6a58"][i%2],Vector3(0,0,.42))
			g.box(Vector3(-w*.46,4.5,0),Vector3(.08,1.5,2.5),Kit.GLASS[i%3])
		g.box(Vector3(0,3.75,1.2),Vector3(w,.2,.2),"6b4a3c")
		if i in [1,4]:P.truss(g,Vector3(0,3.9,0),Vector3(0,3.9,half.y*1.3),.5,7,"6b4a3c",.04)
	var k=0
	for z in [-3.4,2.6]:
		for x in [-9.4,-3.2,3.2,9.4]:
			k+=1
			var q=p+Vector2(x,z)
			var n=k%3
			lay(b,"press %d"%n,func(g):press_(g,n),q,PI if z>0 else 0.)
			b.low(q,0.,Vector2(.85,.66))
			lay(b,"plates %d"%(k%4),func(g):plates_(g,k%4),q+Vector2(1.9,.5),k*1.1,"cast")
	for v in [[-6.4,-.4],[.4,-.6],[6.2,.2],[11.4,-.6],[-11.2,.6]]:lay(b,"plates 1",func(g):plates_(g,1),p+Vector2(v[0],v[1]),v[0],"cast")
	FK.paint(b,p+Vector2(-half.x+1,-1.),p+Vector2(half.x-1,-1.),.14,Kit.YELLOW)
	FK.paint(b,p+Vector2(-half.x+1,.8),p+Vector2(half.x-1,.8),.14,Kit.YELLOW)
	b.keep(p,half+Vector2(.4,.4))
	# Loading bays and the timber yard beyond.
	Kit.parking(b,Vector2(114,-68.4),0.,4,0.,5.,6.)
	Kit.chain(b,[[94,-108],[94,-132],[124,-132],[126,-111]],[[10,5.],[38,5.],[64,5.]])
	for v in [[103,-128],[110,-128]]:planks(b,Vector2(v[0],v[1]),.05)
	Kit.marks(b,Vector2(108,-70),.2)
static func planks_(g):
	for j in 5:
		for k in 4:g.box(Vector3(.05*sin(j*3.+k),.2+j*.22,k*.46-.69),Vector3(3.,.14,.4),["a88a5c","9a7c50","b39668"][(j+k)%3])
		for s in [-1,1]:g.box(Vector3(s,.09+j*.22,0),Vector3(.1,.08,1.9),"6b563f")
static func planks(b,p,yaw):
	if not b.open(p,[1.6,1.1],yaw,.1):return
	lay(b,"planks",planks_,p,yaw,"stock")
	b.low(p,yaw,Vector2(1.55,1.))

# ---- warden's hill ---------------------------------------------------------------
# A clipped garden kept by men who are gone. Walks cross in the middle.
static func ground(b,p):
	var name=b.area.district(p).name
	if name=="WARDEN'S HILL" and p.distance_to(Vector2(-141,-17))>9.:return ["9b9382",["pale","rail"][int(absf(p.x))%2]]
	return ["8a8577","wire"] if name=="BREACH FIELD" else null

static func garden(b):
	var mid=Vector2(-141.1,2)
	for sx in [-1,1]:
		for sy in [-1,1]:
			var c=mid+Vector2(sx*4.1,sy*5.6)
			for v in [[0,2.9*sy,0.,3.4],[0,-2.6*sy,0.,3.4]]:
				var q=c+Vector2(v[0],v[1])
				if b.open(q,[v[3]*.5,.3] if v[2]==0. else [v[3]*.5,.3],v[2],.05):b.put(["hedge",v[3]],q,v[2])
			var g=Pine.earth(b,c)
			g.solid(Vector3(0,.04,0),Vector3(3.4,.08,3.),"5a452f",.95,Vector3.ZERO,10)
			for k in 9:
				var q=Vector3(cos(k*2.4)*sqrt(k)*.48,.2,sin(k*2.4)*sqrt(k)*.44)
				g.solid(q,Vector3(.4,.4,.4),"49592f",.5,Vector3.ZERO,6)
				g.solid(q+Vector3(0,.24,0),Vector3(.22,.16,.22),["a34a3a","c9b9a0","b5714f"][(k+sx+sy+2)%3],.7,Vector3.ZERO,6)
	for sx in [-1,1]:
		for z in [-9.,11.6]:
			var q=mid+Vector2(sx*3.2,z)
			if not b.open(q,[.5,.5],0.,.05):continue
			var g=Pine.earth(b,q)
			g.box(Vector3(0,.3,0),Vector3(.9,.6,.9),"a39d8d")
			g.solid(Vector3(0,1.3,0),Vector3(1.1,1.5,1.1),"4b5e31",.1,Vector3.ZERO,9)
			b.low(q,0.,Vector2(.45,.45))
	Kit.brick(b,[[-148.2,13.6],[-134,13.6]],[[7.2,5.]],true,"7d4f41")
	Kit.brick(b,[[-148.2,-9.4],[-148.2,13.6]],[[16,3.]],true,"7d4f41")
	Kit.brick(b,[[-134,-9.4],[-134,13.6]],[[8,3.]],true,"7d4f41")
	FK.plots(b,func(p):return ground(b,p))

static func stone_(g,n):
	var lean=Vector3([0.,-.1,.06,.22][n],0,[0.,.05,-.08,.1][n])
	g.solid(Vector3(0,.12,1.),Vector3(1.05,.26,1.9),"7d6a4b",.7,Vector3.ZERO,8)
	g.box(Vector3(0,.42,0),Vector3(.6,.84,.16),["a3a197","989689","aca99c","8f8d82"][n],lean)
	g.box(Vector3(0,.55,.09),Vector3(.34,.18,.02),"4b4a45",lean)

# Stones without names, only numbers, and the grave that stayed open.
static func graves(b):
	var k=0
	for j in 4:
		for i in 15:
			var q=Vector2(-104.6+i*3.4+.8*(j%2),74.6+j*5.)
			k+=1
			if k%11==4 or b.area.road_gap(q)<1.6 or not b.open(q,[.5,1.1],0.,.15):continue
			var n=k%4
			lay(b,"stone %d"%n,func(g):stone_(g,n),q,.04*sin(k*3.),"stock")
			b.low(q,0.,Vector2(.32,.14))
	Plots.shroud(b,Vector2(-69,98),0.,1,9,Vector2(1.6,2.))
	for s in [-1,1]:
		for i in 7:
			var q=Vector2(-76.5+i*2.5,98+s*3.)
			if b.area.road_gap(q)<.8:continue
			var g=Pine.earth(b,q)
			if s<0 or i%3:g.solid(Vector3(0,.16,0),Vector3(2.4,.44,1.1),["7d6446","72593d","866c4c"][i%3],.5,Vector3(0,.2*sin(i*2.),0),8)
	twin(b,15,Vector2(-60,88.6),.35)

# Another copy of a regional landmark, drawn once.
static func twin(b,id,p,yaw):
	if not b.open(p,[3.,1.8],yaw,.1):
		b.missed.append(["twin",p])
		return
	var key="twin %d"%id
	if not b.stamps.has(key):b.stamps[key]=[Monuments.draw(id),null,null,null]
	b.own(p)
	b.copy(b.stamps[key],b.hard,p,yaw)
	for v in Monuments.LIST[id][5]:b.wall(off(p,yaw,v[0],v[1]),yaw,Vector2(v[2],v[3])*.5)

# ---- breach and farm ---------------------------------------------------------------
static func breach(b,p):
	# The lorry that opened the wall is still in it.
	FK.vehicle(b,[74.6,-20.4,62,"garbage",3],"8f5a34")
	for v in [[81.4,-20.2,2.],[80.2,-8.2,2.1],[84.6,-19.,1.3],[84.4,-8.8,1.5]]:
		var q=Vector2(v[0],v[1])
		var g=Kit.cast(b,q)
		for k in 14:
			var a=k*2.4
			var r=v[2]*sqrt((k+.5)/14.)*1.15
			var s=.5+.55*absf(sin(k*1.9))
			g.box(Vector3(cos(a)*r,.18+(1.-r/v[2]/1.2)*.8,sin(a)*r),Vector3(s*1.3,s*.6,s),WALL[k%3],Vector3(.4*sin(k*2.),k*1.3,.4*cos(k*3.)))
		for k in 6:g.rod(Vector3(k*.5-1.2,.4,.2*sin(k)),Vector3(k*.55-1.3,1.5+.3*sin(k*2.),.4*cos(k*2.)),.022,"6b4636",1.,4)
		b.low(q,.4,Vector2(v[2]*.72,v[2]*.72))
	for k in 13:Kit.cast(b,p+Vector2(sin(k*2.7)*5.,cos(k*3.9)*4.)).box(Vector3(0,.06,0),Vector3(.5,.16,.4),WALL[k%3],Vector3(.1,k,.1))
	# Orange clothes thrown off on the run, thinner towards the woods.
	for k in 22:
		var u=k/22.
		suit(b,Vector2(lerpf(87.,152.,sqrt(u)),lerpf(-10.,8.,u)+sin(k*4.1)*(2.+7.*u)),k*1.7)

static func farm(b):
	for box in [Rect2(104,15.4,34,27)]:
		for j in int(box.size.y/1.7):
			for i in int(box.size.x/4.2):
				var q=box.position+Vector2((i+.5)*4.2,(j+.5)*1.7)
				if b.area.road_gap(q)<1.2 or q.distance_to(Vector2(122,30))<4.6 or Kit.wear(q,5.)<.1:continue
				var g=Pine.earth(b,q)
				g.solid(Vector3(0,.08,0),Vector3(4.3,.24,.8),["75593c","6d5237","7e6243"][(i+j)%3],.6,Vector3(0,.02*sin(i*3.),0),6)
				if (i*3+j*5)%4==0:
					for k in 4:g.solid(Vector3(k-1.5,.3,0),Vector3(.44,.3,.44),["6b7a3a","5a6b34"][k%2],.4,Vector3(0,k,0),6)
	for y in [-21.6,-15.2]:
		Kit.tunnel(b,Vector2(115,y),PI*.5,14.,4.,"b4baa8")
		for k in 5:
			var g=Pine.earth(b,Vector2(109.4+k*2.6,y-1.1))
			g.box(Vector3(0,.2,0),Vector3(2.2,.4,.8),"6b5138")
			for e in 4:g.solid(Vector3(e*.5-.75,.55,0),Vector3(.4,.4,.4),["5f7a3a","6f8240","8a8a4a"][(e+k)%3],.4,Vector3(0,e,0),6)
			b.low(Vector2(109.4+k*2.6,y-1.1),0.,Vector2(1.1,.42))
	tank(b,Vector2(134,-7))
	Kit.chain(b,[[-50,-134],[-50,-140.6],[-26,-143],[-26,-134],[-50,-134]],[[36,3.],[52,4.]],true)
	for k in 5:b.add(["kennel"],Vector2(-46+k*4.4,-139.4),.1*sin(k*2.),.1)

# The water tower of the farm, taller than every tree around it.
static func tank(b,p):
	var g=Kit.hard(b,p)
	for x in [-1,1]:
		for z in [-1,1]:
			g.rod(Vector3(x*2.5,0,z*2.5),Vector3(x*1.7,9.,z*1.7),.16,"7a5a48",1.,7)
			g.box(Vector3(x*2.5,.2,z*2.5),Vector3(.9,.4,.9),"8b8a83")
			b.wall(p+Vector2(x,z)*2.5,0.,Vector2(.4,.4))
	for y in [3.,6.]:
		var r=lerpf(2.5,1.7,y/9.)
		for k in 4:
			var a=k*PI*.5
			var q=Vector3(r,y,r).rotated(Vector3.UP,a)
			var e=Vector3(r,y,r).rotated(Vector3.UP,a+PI*.5)
			g.rod(q,e,.07,"7a5a48",1.,5)
			g.rod(q,e+Vector3(0,-2.8,0),.035,"8d6a55",1.,4)
	g.solid(Vector3(0,9.2,0),Vector3(5.4,.3,5.4),"5f5a50",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,11.3,0),Vector3(5.,4.,5.),"8f9a98",1.,Vector3.ZERO,18)
	for y in [9.8,11.4,13.]:g.solid(Vector3(0,y,0),Vector3(5.08,.12,5.08),"6d7877",1.,Vector3.ZERO,18)
	g.solid(Vector3(0,13.9,0),Vector3(5.4,1.3,5.4),"7a4a3c",.08,Vector3.ZERO,18)
	for k in 9:P.grime(g,Vector3(sin(k*.7)*2.53,13.,cos(k*.7)*2.53),Vector3(sin(k*.7+.2)*2.53,13.,cos(k*.7+.2)*2.53),1.8,3,P.RUST)
	P.tube(g,[Vector3(0,9.,0),Vector3(0,.4,0)],.2,"6d7877",8)
	P.ladder(g,Vector3(.3,.2,2.7),Vector3(.3,9.2,2.),.5,18)

# ---- edges ---------------------------------------------------------------------------
# A closed road out: blocks set in a bend, a booth, stripes on the tar.
static func post(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var out=1. if b.area.inside(off(near.p,yaw,0,-7)) else -1.
	for s in [-1,1]:
		Kit.jersey(b,[off(near.p,yaw,s*(near.half+.5),out),off(near.p,yaw,s*(near.half+5.4),out)])
		Kit.jersey(b,[off(near.p,yaw,s*2.-1.1,out*(3.2 if s<0 else 6.8)),off(near.p,yaw,s*2.+1.1,out*(3.2 if s<0 else 6.8))])
	var q=off(near.p,yaw,near.half+2.7,-out*2.8)
	if b.open(q,[1.2,1.1],yaw,.2):Kit.booth(b,q,yaw+(PI if out>0 else 0.),4.,1.1,"NO ENTRY")
	Kit.hatch(b,off(near.p,yaw,0,-out*5.),yaw,Vector2(near.half-.4,1.1),Kit.YELLOW)

static func edge(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var span=a.distance_to(c)
		var hill=b.area.district((a+c)*.5-out*3.).name=="WARDEN'S HILL"
		var n=maxi(1,roundi(span/(3.4 if hill else 3.)))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.45
			if b.area.road_gap(p)<1. or b.area.entries.any(func(e):return e.distance_to(p)<3.):continue
			var yaw=-way.angle() if out.y<0. else -way.angle()+PI
			if hill and k%6!=4:b.put(["hedge",3.4],p,yaw)
			elif hill:Pine.shrub(b,p+out*.4)
			else:lay(b,"razor %d"%(k%2),func(g):razor_bay(g,k%2),p,yaw)
		for row in 5:
			var step=[3.4,3.6,4.,4.6,5.2][row]
			var m=maxi(1,int(span/step))
			for k in m:
				var d=3.6+row*3.3+b.rng.randf_range(0.,2.)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span/m)+out*d
				if b.rng.randf()>.14:Pine.grown(b,land,p,d,row>1)
