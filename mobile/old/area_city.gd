extends RefCounted
# What downtown and the mall share: cars drawn once and copied, whole blocks of
# offices, sunken floors, light boxes, roadblocks and the city past the fence.
# `b` is the builder in area_build.gd. Set pieces are written in the metres of
# the drawing: at() and T() turn a point and a heading into the world.
const Kit=preload("res://old/area_modern.gd")
const Plots=preload("res://old/area_plots.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const RUBBER="26232a"
const BAR="6b4636"

static var A=0.
static func at(x,y):return Vector2(x,y).rotated(A)
static func T(deg=0.):return deg_to_rad(deg)-A
static func pts(list):return list.map(func(v):return at(v[0],v[1]))
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func hash_(p,k=3.1):return fposmod(sin(p.x*12.9898*k+p.y*78.233)*4375.85,1.)

# A small thing drawn once per variant and copied from then on.
static func lay(b,key,draw,p,yaw,into="hard"):
	b.own(p)
	if not b.stamps.has(key):
		var g=Geo.new()
		draw.call(g)
		if Geo.lazy:g.dispatch()
		b.stamps[key]=[g,null,null,null]
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else b.get(into),p,yaw,b.area.height(p))

# Walls are only felt within nine metres of their middle, so a large body is
# made of several.
static func mass(b,p,yaw,half):
	var nx=maxi(1,ceili(half.x/5.4))
	var ny=maxi(1,ceili(half.y/5.4))
	var h=Vector2(half.x/nx,half.y/ny)
	for i in nx:
		for j in ny:b.wall(off(p,yaw,(i*2+1-nx)*h.x,(j*2+1-ny)*h.y),yaw,h)

# ---- light -----------------------------------------------------------------
# Lit panels are gathered per square and built at the end, one mesh each.
static var neon={}
static func glow(p,yaw=0.,y=0.):
	var key=Vector2i((p/40.).floor())
	if not neon.has(key):neon[key]=Geo.new()
	neon[key].at(Vector3(p.x,y,p.y),yaw)
	return neon[key]
static func light_up(b):
	for key in neon:
		var node=neon[key].build(b.arena)
		node.material_override=Kit.lit()
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neon.clear()

static func plate(b,p,y,text,tint,size,yaw=0.,forward=0.):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=Kit.FONT
	label.font_size=72
	label.pixel_size=size
	label.outline_size=0
	label.modulate=Color(tint)
	label.text=text
	var q=off(p,yaw,0.,forward)
	label.position=Vector3(q.x,y,q.y)
	label.rotation.y=yaw

# A light box on one post: dark case, coloured rim, letters.
static func sign_(b,p,yaw,text,tint,high=3.6,wide=2.4):
	if not b.open(p,[.3,.3],yaw,.05):return
	var g=Kit.hard(b,p,yaw)
	g.rod(Vector3.ZERO,Vector3(0,high,0),.08,"4b5254",1.,6)
	g.box(Vector3(0,high,0),Vector3(wide,.95,.26),"23262a")
	b.low(p,yaw,Vector2(.14,.14))
	var l=glow(p,yaw)
	for s in [-1,1]:
		l.box(Vector3(0,high+s*.42,.14),Vector3(wide-.1,.05,.04),tint)
		l.box(Vector3(s*(wide*.5-.05),high,.14),Vector3(.05,.86,.04),tint)
	plate(b,p,high,text,tint,.0088,yaw,.15)

# ---- vehicles --------------------------------------------------------------
const COATS=["7d4a3c","68757a","8d8a7c","4d5862","a19a88","5d6b56","8f7440","74645c"]
# Nose along +x. One in seven has burnt out, some carry a household on the roof.
static func auto(g,n):
	var c=Color(COATS[n%8])
	var van=n%5==3
	var burnt=n%7==6
	if burnt:c=Color("3a3231")
	var glass="1d1b1c" if burnt else Kit.GLASS[n%3]
	g.solid(Vector3(0,.48,0),Vector3(4.62,.44,1.96),c.darkened(.16),1.02)
	g.solid(Vector3(0,.8,0),Vector3(4.56,.3,1.92),c,.96)
	if van:
		g.solid(Vector3(-.35,1.5,0),Vector3(3.7,1.2,1.88),c,.94)
		g.box(Vector3(1.32,1.6,0),Vector3(.5,.62,1.56),glass,Vector3(0,0,-.5))
		for s in [-1,1]:
			g.box(Vector3(.5,1.62,s*.94),Vector3(1.1,.52,.04),glass)
			g.box(Vector3(-1.1,1.5,s*.945),Vector3(1.6,.9,.03),c.darkened(.12))
	else:
		g.solid(Vector3(-.3,1.2,0),Vector3(2.62,.56,1.72),glass,.8)
		g.solid(Vector3(-.36,1.5,0),Vector3(1.86,.07,1.46),c.lightened(.04),.95)
		for s in [-1,1]:
			for x in [-1.25,-.25,.72]:g.box(Vector3(x,1.18,s*.8),Vector3(.08,.62,.07),c,Vector3(-s*.18,0,.3 if x<-1. else (-.4 if x>.5 else 0.)))
	for x in [-1.44,1.44]:
		for s in [-1,1]:
			g.rod(Vector3(x,.33 if not burnt else .26,s*.72),Vector3(x,.33 if not burnt else .26,s*1.),.34 if not burnt else .26,RUBBER,1.,10)
			g.rod(Vector3(x,.33,s*1.),Vector3(x,.33,s*1.02),.19,"8a8a84",1.,8)
	for s in [-1,1]:
		g.box(Vector3(2.27,.8,s*.66),Vector3(.08,.16,.4),"d8cfae" if not burnt else "2a2625")
		g.box(Vector3(-2.27,.82,s*.7),Vector3(.08,.16,.34),"8a2f26" if not burnt else "2a2625")
		g.box(Vector3(s*2.3,.44,0),Vector3(.14,.2,1.8),"3d3f40")
	if burnt:
		g.solid(Vector3(0,.012,0),Vector3(5.4,.014,2.9),"262324",.8,Vector3(0,n,0),10)
		P.flakes(g,Vector3(1.5,.97,0),Vector2(1.2,1.4),6)
		return
	if n%3==0:
		# A door left open towards the lane.
		var s=1. if n%2 else -1.
		g.box(Vector3(.36,.82,s*1.34),Vector3(.09,.7,.92),c.darkened(.08),Vector3(0,s*.35,0))
	if n%4==1:
		g.box(Vector3(-.35,1.58,0),Vector3(1.7,.05,1.3),"4a4c4c")
		P.suitcase(g,Vector3(-.75,1.62,-.2),"7a4a38")
		P.suitcase(g,Vector3(.1,1.62,.1),"5a6b70",Vector3(0,.5,0))
		g.solid(Vector3(-.4,1.95,.1),Vector3(1.,.3,.8),"8d8768",.7,Vector3(0,.3,0),7)
	P.flakes(g,Vector3(0,.97,.4),Vector2(3.6,.7),4)

static func parked(b,p,yaw,n=-1,margin=.06):
	if not b.open(p,[2.32,1.],yaw,margin):return false
	if n<0:n=int(hash_(p)*56.)
	lay(b,"auto %d"%(n%56),func(g):auto(g,n%56),p,yaw)
	b.wall(p,yaw,Vector2(2.3,.98))
	return true

# Painted bays with standing cars. Every fifth is one of the loose vehicles
# that can be shot to pieces.
static func bays(b,p,yaw,n,share,wide=2.9,deep=5.4):
	Kit.parking(b,p,yaw,n,0.,wide,deep)
	for i in n:
		var q=off(p,yaw,(i+.5-n*.5)*wide,.1)
		var u=hash_(q)
		if u>share:continue
		var turn=yaw+PI*.5+(PI if u<share*.3 else 0.)+.08*sin(q.x*3.)
		if i%5==2:b.add(["car",COATS[int(u*80.)%8]],q,turn,.05)
		else:parked(b,q,turn)

# ---- whole buildings -------------------------------------------------------
# A block nobody enters. The tall front looks at the camera and its own depth
# hides behind it, so no ground one walks on is lost to sight.
static func pile(b,p,yaw,half,floors,kind,n=0,sills="gggg"):
	var look=Kit.LOOKS[kind]
	var g=Kit.cast(b,p,yaw)
	var top=floors*3.
	g.box(Vector3(0,top*.5,0),Vector3(half.x*2.-.2,top,half.y*2.-.2),Color(look[1]).darkened(.08))
	g.box(Vector3(0,.2,0),Vector3(half.x*2.+.3,.4,half.y*2.+.3),"7f7e78")
	var parts=maxi(1,roundi(half.x*2./9.))
	var w=half.x*2./parts
	for f in floors:
		for i in parts:
			var word=sills if f==0 else ["wwww","wwbw","wbww","wwww"][(i*3+f+n)%4]
			Kit.bays(g,Vector3((i+.5)*w-half.x,0,half.y-.06),0.,w,word,look,f*3+i+n,f*3.+(.35 if f==0 else 0.),f*3.+3.)
		for s in [-1,1]:Kit.bays(g,Vector3(s*(half.x-.06),0,0),s*PI*.5,half.y*2.,"w#ww" if f else "#w#d",look,f+n+s+2,f*3.+(.35 if f==0 else 0.),f*3.+3.)
		g.box(Vector3(0,f*3.+1.8,-half.y),Vector3(half.x*2.-1.,1.1,.1),Kit.GLASS[f%3])
		if f:g.box(Vector3(0,f*3.,half.y+.06),Vector3(half.x*2.+.1,.2,.34),look[2])
	g.box(Vector3(0,top+.06,0),Vector3(half.x*2.-.4,.14,half.y*2.-.4),"77796f")
	var nx=int(half.x/2.)
	var ny=int(half.y/2.)
	for i in nx:
		for j in ny:
			if (i*5+j*3+n)%4:g.box(Vector3(((i+.5)/nx*2.-1.)*(half.x-.4),top+.15,((j+.5)/ny*2.-1.)*(half.y-.4)),Vector3(half.x*2./nx-.12,.05,half.y*2./ny-.12),["84857f","747772","7c7e79"][(i+j)%3])
	for s in [-1,1]:
		g.box(Vector3(0,top+.4,s*half.y),Vector3(half.x*2.+.2,.8,.24),look[0])
		g.box(Vector3(s*half.x,top+.4,0),Vector3(.24,.8,half.y*2.),look[0])
	for i in maxi(1,int(half.x/6.)):Kit.unit(g,Vector3(-half.x*.7+i*6.,top+.1,-half.y*.3+(i%2)*2.),1.3)
	mass(b,p,yaw,half)

# ---- floors below the street -----------------------------------------------
# Walls round a sunken floor. box lies in the drawing. Each way down is
# [side, from, to, length]: side 0 south, 1 east, 2 north, 3 west.
static func down(box,p,deep,ways):
	if not box.has_point(p):return 0.
	var drop=1.
	for w in ways:
		var x=p.x if w[0]%2==0 else p.y
		if x<w[1] or x>w[2]:continue
		var into=[box.end.y-p.y,box.end.x-p.x,p.y-box.position.y,p.x-box.position.x][w[0]]
		drop=minf(drop,clampf(into/w[3],0.,1.))
	return -deep*drop

static func basin(b,box,deep,ways,tint="9a9c96",line="4b7a86"):
	var ends=[[Vector2(box.position.x,box.end.y),box.end,Vector2(0,-1)],[Vector2(box.end.x,box.position.y),box.end,Vector2(-1,0)],[box.position,Vector2(box.end.x,box.position.y),Vector2(0,1)],[box.position,Vector2(box.position.x,box.end.y),Vector2(1,0)]]
	for side in 4:
		var e=ends[side]
		for v in Kit.along([e[0],e[1]],1.7):
			var q=v[0]
			var x=q.x if side%2==0 else q.y
			if ways.any(func(w):return w[0]==side and x>w[1] and x<w[2]):continue
			var yaw=atan2(e[2].x,e[2].y)-A
			var g=Kit.cast(b,at(q.x,q.y),yaw)
			var c=Color(tint).darkened(.05*(int(v[2])%3))
			g.box(Vector3(0,.09,0),Vector3(v[3],.22,.8),c.lightened(.1))
			g.box(Vector3(0,-deep*.5,.32),Vector3(v[3]-.03,deep+.1,.18),c)
			g.box(Vector3(0,-.42,.43),Vector3(v[3],.18,.04),line)
			if int(v[2])%5==1:P.grime(g,Vector3(-.6,-.1,.44),Vector3(.6,-.1,.44),deep*.7,4,"4d4f49")
			b.low(at(q.x,q.y)+Vector2(e[2].x,e[2].y).rotated(A)*.2,yaw,Vector2(v[3]*.5,.32))
		for w in ways:
			if w[0]!=side:continue
			# Cheeks beside the way down, and rails on them.
			for x in [w[1],w[2]]:
				var from=Vector2(x,e[0].y) if side%2==0 else Vector2(e[0].x,x)
				var yaw=atan2(e[2].x,e[2].y)-A
				var q=from+e[2]*(w[3]*.42)
				var g=Kit.cast(b,at(q.x,q.y),yaw)
				g.box(Vector3(0,-deep*.5+.1,0),Vector3(.3,deep+.4,w[3]*.84),Color(tint).darkened(.12))
				var h=Kit.hard(b,at(q.x,q.y),yaw)
				for k in 4:h.rod(Vector3(0,.2,(k-1.5)*w[3]*.24),Vector3(0,1.05,(k-1.5)*w[3]*.24),.03,Kit.STEEL,1.,5)
				h.rod(Vector3(0,1.05,-w[3]*.4),Vector3(0,1.05,w[3]*.4),.035,Kit.STEEL,1.,5)
				b.low(at(q.x,q.y),yaw,Vector2(.18,w[3]*.42))
			var mid=(w[1]+w[2])*.5
			var foot=Vector2(mid,e[0].y) if side%2==0 else Vector2(e[0].x,mid)
			b.keep(at((foot+e[2]*w[3]*.4).x,(foot+e[2]*w[3]*.4).y),Vector2((w[2]-w[1])*.5,w[3]*.8+2.),atan2(e[2].x,e[2].y)-A)
			# Treads.
			for k in int(w[3]/.7):
				var q=foot+e[2]*(k+.5)*.7
				Kit.cast(b,at(q.x,q.y),atan2(e[2].x,e[2].y)-A,b.area.height(at(q.x,q.y))).box(Vector3(0,.02,0),Vector3(w[2]-w[1]-.4,.08,.6),["8f908a","84857f"][k%2])

# ---- debris ----------------------------------------------------------------
# Broken concrete with bars in it. Large lumps stop bodies.
static func rubble(b,p,r,n,tint="8b8982"):
	var g=Kit.cast(b,p)
	for k in n:
		var a=k*2.4+p.x
		var d=r*sqrt((k+.3)/n)
		var size=(1.5-.9*float(k)/n)*clampf(r*.4,.6,1.3)
		if k%4==1:g.box(Vector3(cos(a)*d,.16+size*.2,sin(a)*d),Vector3(size*1.5,.2,size*1.1),Color(tint).lightened(.05),Vector3(.35*sin(k*2.),k,.3*cos(k*1.)))
		else:g.solid(Vector3(cos(a)*d,size*.26,sin(a)*d),Vector3(size*1.2,size*.7,size),Color(tint).darkened(.05*(k%4)),.62,Vector3(.2*sin(k*1.),k,.1),6)
	for k in maxi(1,n/6):g.rod(Vector3(cos(k*2.)*r*.4,.2,sin(k*2.)*r*.4),Vector3(cos(k*2.)*r*.6,1.1+.3*(k%3),sin(k*2.+.4)*r*.6),.025,BAR,1.,4)

static func heap(b,p,r,tint="8b8982"):
	if not b.open(p,[r*.8,r*.8],0.,.1):return
	rubble(b,p,r,int(10+r*5.),tint)
	b.low(p,0.,Vector2(r*.6,r*.6))

# ---- roads out -------------------------------------------------------------
static func checkpoint(b,v,text="ROAD CLOSED"):
	var near=b.area.near_road(v,2.9)
	var yaw=-near.dir.angle()+PI*.5
	var out=1. if b.area.inside(off(near.p,yaw,0,-8)) else -1.
	for s in [-1,1]:
		Kit.jersey(b,[off(near.p,yaw,s*(near.half+.4),out),off(near.p,yaw,s*(near.half+6.),out)])
		Kit.jersey(b,[off(near.p,yaw,s*near.half*.55-1.4,out*(3.2 if s<0 else 7.4)),off(near.p,yaw,s*near.half*.55+1.4,out*(3.2 if s<0 else 7.4))])
	var q=off(near.p,yaw,near.half+3.,-out*3.)
	if b.open(q,[1.4,1.2],yaw,.2):Kit.booth(b,q,yaw+(PI if out>0 else 0.),minf(6.,near.half+1.),1.1,text)
	Kit.hatch(b,off(near.p,yaw,0,-out*5.),yaw,Vector2(near.half-.4,1.2),Kit.YELLOW)

# ---- the city past the fence -----------------------------------------------
static func highrise(g,n,floors):
	var tint=[Color("8b8a85"),Color("988d82"),Color("77838a"),Color("91857a"),Color("7f7d86")][n%5]
	var w=9.+n%3*2.
	var h=floors*2.9+.6
	g.box(Vector3(0,h*.5,0),Vector3(w,h,8.),tint)
	for f in floors:
		for s in [-1,1]:
			g.box(Vector3(0,f*2.9+1.9,s*4.02),Vector3(w-.8,1.2,.06),Color("33434a").darkened(.1*(f%2)))
			g.box(Vector3(s*w*.5,f*2.9+1.9,0),Vector3(.06,1.2,7.),"33434a")
		for k in int(w/1.5):
			if (k*3+f*5+n)%9==0:g.box(Vector3((k+.5)*1.5-w*.5,f*2.9+1.9,4.06),Vector3(1.2,1.15,.04),"1c2023")
			g.box(Vector3(k*1.5-w*.5+.4,f*2.9+1.9,4.08),Vector3(.18,1.3,.06),tint.lightened(.08))
	g.box(Vector3(0,h+.05,0),Vector3(w-.5,.12,7.5),"7c7e79")
	for s in [-1,1]:
		g.box(Vector3(0,h+.25,s*4.),Vector3(w,.6,.2),tint.lightened(.1))
		g.box(Vector3(s*w*.5,h+.25,0),Vector3(.2,.6,8.),tint.lightened(.06))
	Kit.unit(g,Vector3(-w*.2,h+.1,-1.),1.3)
	if n%2:g.box(Vector3(w*.25,h+.8,1.),Vector3(2.4,1.5,2.4),tint.darkened(.1))
	else:
		g.solid(Vector3(w*.24,h+1.7,.6),Vector3(2.,1.9,2.),"6f5a48",.96,Vector3.ZERO,12)
		g.solid(Vector3(w*.24,h+2.9,.6),Vector3(2.2,.5,2.2),"54504c",.1,Vector3.ZERO,12)
		for k in 4:g.rod(Vector3(w*.24+(k%2-.5)*1.4,h,.6+(k/2-.5)*1.4),Vector3(w*.24+(k%2-.5)*1.4,h+.9,.6+(k/2-.5)*1.4),.06,"4a4a48",1.,4)

# Fences on the outline, one kind per stretch, and streets of blocks behind.
# Low towards the camera, taller at the back.
static func edge(b,kinds,extra=0):
	var land=b.area.shapes[0]
	var taken=[]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*1.):out=-out
		var line=[a+out*.4,c+out*.4]
		var gaps=[]
		for e in b.area.entries:
			var u=(e-a).dot(way)
			if (e-a-way*u).length()<9. and u>-2. and u<a.distance_to(c)+2.:gaps.append([u,5.])
		match kinds[i%kinds.size()]:
			"hoarding":Kit.hoarding(b,line,gaps,"5b6a6c")
			"chain":Kit.chain(b,line,gaps,true,.6)
			"jersey":Kit.jersey(b,line,gaps)
			"brick":Kit.brick(b,line,gaps,true,"77594d")
			"palisade":Kit.palisade(b,line,gaps)
		for row in 2:
			var n=maxi(1,int(a.distance_to(c)/13.))
			for k in n:
				var p=a+way*(k+.5)*a.distance_to(c)/n+out*(11.+row*13.)
				if b.area.edge_gap(p)<7.5+row*9. or Pine.tarred(b,p) or b.area.road_gap(p)<6. or taken.any(func(v):return v.distance_to(p)<12.4):continue
				taken.append(p)
				var v=int(Kit.wear(p,2.7)*8.)
				var floors=1+row if out.y>.25 else 2+extra+v%4+(1 if out.y<-.4 else 0)
				lay(b,"highrise %d %d"%[v%6,floors],func(g):highrise(g,v%6,floors),p,-way.angle() if out.y<0. else -way.angle()+PI,"cast")
