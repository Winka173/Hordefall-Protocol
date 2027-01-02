extends RefCounted
# Set pieces of the Underground Bunker and the rock it is cut from. `b` is the
# builder in area_build.gd. Local x runs right and z towards the camera at a yaw
# of 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Own=preload("res://old/area_depot_kit.gd")
const Depot=preload("res://old/area_depot_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const M=preload("res://old/area_modern.gd")
# Half the ground each piece needs, for the checks of the plan.
const ROOMY=["platform"]
const FOOT={"lift":Vector2(6.6,6.6),"vault":Vector2(5.4,2.),"engine":Vector2(5.2,1.9),"board":Vector2(4.2,.8),"grow":Vector2(3.3,.9),"train":Vector2(7.1,1.5),"bunks":Vector2(2.3,1.1),"plan_table":Vector2(2.7,2.7),"screens":Vector2(6.2,.7),"shelf":Vector2(3.2,.9),"borer":Vector2(6.2,3.9),"drawers":Vector2(4.4,.8),"fan":Vector2(3.,1.),"pumphouse":Vector2(3.,2.4),"tower":Vector2(1.9,1.9),"vat":Vector2(1.9,1.9)}
const CONC=["8f8c82","86837a","989589"]
const STEEL="8b9092"
const INK="2f3436"
const YEL="c39a3a"
const RED="a34434"
const GREEN="5d7a68"

static func off(p,yaw,x,z):return Own.off(p,yaw,x,z)
static func light(b,p,tint,high=2.6,reach=4.):Own.light(b,"glow",p,0.,[tint,high,reach])

# ---- the rock --------------------------------------------------------------------
# plan.field says how far a corner of the grid lies inside open ground, negative
# in the rock. Its zero line becomes a wall, lined with concrete and striped in the
# colour of the hall. The rock is high where the camera looks at its face and
# knee high on the far side, so nobody is ever hidden behind it.
static func rise(n):return lerpf(1.05,3.3,smoothstep(-.35,.45,n))

static func face(g,a,c,d,e,tint,out):
	if (d-a).cross(c-a).dot(out)<0.:
		g.tri(a,d,c,tint)
		g.tri(a,e,d,tint)
	else:
		g.tri(a,c,d,tint)
		g.tri(a,d,e,tint)

static func rock(b):
	var f=b.plan
	var s=f.CELL
	var nx=f.wide
	var ny=f.deep
	var d=f.field
	var solid=PackedByteArray()
	var sort=func(i,j):return Vector2(clampf(d[j*nx+mini(i+1,nx-1)],-6.,6.)-clampf(d[j*nx+maxi(i-1,0)],-6.,6.),clampf(d[mini(j+1,ny-1)*nx+i],-6.,6.)-clampf(d[maxi(j-1,0)*nx+i],-6.,6.))
	var tops=PackedFloat32Array()
	tops.resize(nx*ny)
	for j in ny:
		for i in nx:
			var v=d[j*nx+i]
			if v>=0.:continue
			var n=sort.call(i,j)
			tops[j*nx+i]=lerpf(rise(n.y/maxf(.01,n.length())),3.5+.35*sin(i*1.7+j*.9)*(1.-smoothstep(5.,6.7,-v)),smoothstep(0.,4.2,-v))
	var up=Vector3.UP
	var run=0
	# Rock far from any hall is level: long strips instead of a sheet per square.
	var strip=Rect2()
	for j in ny-1:
		for i in nx-1:
			var k0=j*nx+i
			if d[k0]<-6.75 and d[k0+1]<-6.75 and d[k0+nx]<-6.75 and d[k0+nx+1]<-6.75:
				var o=f.origin+Vector2(i,j)*s
				var key=floorf((o.x+s*.5)/b.CHUNK)
				if strip.size.x>0. and strip.size.x<s*5. and strip.end.x>o.x-.1 and strip.position.y==o.y and floorf((strip.position.x+s*.5)/b.CHUNK)==key:strip.size.x+=s
				else:
					slab(b,strip)
					strip=Rect2(o,Vector2(s,s))
				continue
			var ids=[j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i]
			var full=0
			for k in ids:full+=int(d[k]<0.)
			if full==0:continue
			var at=[Vector2(i,j),Vector2(i+1,j),Vector2(i+1,j+1),Vector2(i,j+1)].map(func(q):return f.origin+q*s)
			var mid=(at[0]+at[2])*.5
			var ring=[]
			var cut=[]
			for k in 4:
				var a=d[ids[k]]
				var c=d[ids[(k+1)%4]]
				if a<0.:ring.append(Vector3(at[k].x,tops[ids[k]],at[k].y))
				if (a<0.)!=(c<0.):
					var u=a/(a-c)
					var q=at[k].lerp(at[(k+1)%4],u)
					var n=sort.call(i+[0,1,1,0][k],j+[0,0,1,1][k]).lerp(sort.call(i+[1,1,0,0][k],j+[0,1,1,0][k]),u)
					var h=rise(n.y/maxf(.01,n.length()))
					ring.append(Vector3(q.x,h,q.y))
					cut.append(ring.back())
			b.own(mid)
			var raw=f.raw(mid)
			var earth=b.arena.stock
			earth.at()
			var c=Color("584a3b" if raw else "3b3835").darkened(.09+.05*sin(i*.31+j*.17)+.05*sin(j*.43-i*.12)+.05*Own.hash_(i,j))
			for k in range(1,ring.size()-1):
				if (ring[k+1]-ring[0]).cross(ring[k]-ring[0]).dot(up)<0.:earth.tri(ring[0],ring[k+1],ring[k],c)
				else:earth.tri(ring[0],ring[k],ring[k+1],c)
			if full==4:continue
			var home=b.area.inside(mid)
			for k in range(0,cut.size()-1,2):
				run+=1
				lining(b,cut[k],cut[k+1],mid,raw,home,run)
	slab(b,strip)
	# Behind the walls: squares half as wide, joined to as few boxes as possible.
	var w2=nx*2
	var h2=ny*2
	solid.resize(w2*h2)
	for j in h2:
		for i in w2:
			# Open floor and squares that touch it need no look at the outline.
			var k0=(j>>1)*nx+(i>>1)
			if i>>1<nx-1 and j>>1<ny-1 and minf(minf(d[k0],d[k0+1]),minf(d[k0+nx],d[k0+nx+1]))>=-1.:continue
			var p=f.origin+Vector2(i+.5,j+.5)*s*.5
			solid[j*w2+i]=int(f.gap(p)<-1. and b.area.inside(p))
	for j in h2:
		for i in w2:
			if not solid[j*w2+i]:continue
			var w=1
			while i+w<w2 and solid[j*w2+i+w]:w+=1
			var h=1
			while j+h<h2:
				var ok=true
				for k in w:
					if not solid[(j+h)*w2+i+k]:
						ok=false
						break
				if not ok:break
				h+=1
			for y in h:
				for x in w:solid[(j+y)*w2+i+x]=0
			b.wall(f.origin+Vector2(i+w*.5,j+h*.5)*s*.5,0.,Vector2(w,h)*s*.25)

static func slab(b,r):
	if r.size.x<=0.:return
	b.own(r.position+Vector2(b.plan.CELL*.5,b.plan.CELL*.5))
	var g=b.arena.stock
	g.at()
	var a=Vector3(r.position.x,3.5,r.position.y)
	var c=Color("3b3835").darkened(.09+.05*sin(a.x*.1+a.z*.06)+.05*Own.hash_(a.x,a.z))
	face(g,a,a+Vector3(r.size.x,0,0),a+Vector3(r.size.x,0,r.size.y),a+Vector3(0,0,r.size.y),c,Vector3.UP)

# One stretch of wall from a to c, both given at their upper edge.
static func lining(b,a,c,mid,raw,home,run):
	var p=Vector2(a.x+c.x,a.z+c.z)*.5
	var way=Vector2(c.x-a.x,c.z-a.z)
	var long=way.length()
	if long<.05:return
	way/=long
	var out=way.orthogonal()
	if b.plan.gap(p+out*.8)<b.plan.gap(p-out*.8):out=-out
	var n=Vector3(out.x,0,out.y)
	if home:b.wall(p-out*.5,-way.angle(),Vector2(long*.5+.12,.55))
	var foot=func(q,y):return Vector3(q.x,minf(y,q.y),q.z)
	if raw:
		face(b.arena.stock,foot.call(a,0.),foot.call(c,0.),c,a,Color("6a5844").darkened(.12*Own.hash_(run,3.)),n)
		if run%3==0:Own.earth(b,p+out*.5,run).solid(Vector3(0,.16,0),Vector3(1.1,.5,.8),["6a5844","5d4d3c"][run%2],.6,Vector3(.1,0,.2),6)
		return
	var g=b.cast
	g.at()
	var tint=Color(CONC[run%3]).darkened(.05+.1*Own.hash_(run,7.))
	face(g,foot.call(a,0.),foot.call(c,0.),c,a,tint,n)
	# Coping, then the stripe that says which hall one is in.
	var lip=n*.16
	face(g,a+lip+Vector3(0,.05,0),c+lip+Vector3(0,.05,0),c-n*.5+Vector3(0,.05,0),a-n*.5+Vector3(0,.05,0),"a5a298",Vector3.UP)
	face(g,a+lip-Vector3(0,.16,0),c+lip-Vector3(0,.16,0),c+lip+Vector3(0,.05,0),a+lip+Vector3(0,.05,0),"7f7c72",n)
	var tall=minf(a.y,c.y)
	if tall<1.5:return
	var tone=Color(b.plan.stripe(p+out*2.))
	var near=n*.03
	face(g,foot.call(a,1.05)+near,foot.call(c,1.05)+near,foot.call(c,1.4)+near,foot.call(a,1.4)+near,tone.darkened(.12*Own.hash_(run,1.)),n)
	if tall<2.4:return
	var m=b.hard
	m.at()
	m.rod(foot.call(a,2.55)+n*.2,foot.call(c,2.55)+n*.2,.1,"7a4a34" if run%7<3 else STEEL,1.,6)
	m.rod(foot.call(a,2.25)+n*.14,foot.call(c,2.25)+n*.14,.05,INK,1.,5)
	if run%7==3 and home:
		m.at(Vector3(p.x,0,p.y),atan2(out.x,out.y))
		m.box(Vector3(0,2.1,.2),Vector3(1.1,.22,.2),"e8dcb4")
		m.box(Vector3(0,2.26,.16),Vector3(1.24,.12,.3),INK)
		light(b,p+out*1.5,b.plan.lamp(p+out*2.),2.,4.2)
	elif run%11==5:
		m.at(Vector3(p.x,0,p.y),atan2(out.x,out.y))
		m.box(Vector3(0,1.75,.12),Vector3(1.,.7,.18),"5d6466")
		for k in 4:m.box(Vector3(0,1.5+k*.16,.22),Vector3(.86,.05,.03),INK)
	m.at()

# ---- the well -----------------------------------------------------------------------
# The great lift, hung up a man's height above its pit with a lorry on it. The one
# place where daylight reaches the floor.
static func lift(b,p,_yaw):
	var g=Own.cast(b,p)
	g.solid(Vector3(0,.24,0),Vector3(13.6,.48,13.6),CONC[1],1.,Vector3.ZERO,8)
	g.solid(Vector3(0,.5,0),Vector3(10.4,.06,10.4),"1d1f20",1.,Vector3.ZERO,8)
	var m=Own.at(b,p)
	for k in 8:
		var a=k*TAU/8.+PI/8.
		P.hazard(m,Vector3(cos(a)*6.24,.26,sin(a)*6.24),4.6,.36,9,YEL,INK,Vector3(0,PI*.5-a,0))
	for k in 4:
		var a=k*PI*.5+PI*.25
		var q=Vector3(cos(a)*5.7,0,sin(a)*5.7)
		P.truss(m,q,q+Vector3(0,11.,0),1.1,7,"8a4a36",.08)
		m.rod(q*.9+Vector3(0,1.7,0),q*.9+Vector3(0,10.8,0),.035,INK,1.,4)
		b.wall(p+Vector2(q.x,q.z),PI*.25,Vector2(.8,.8))
	for k in 4:
		var a=k*PI*.5+PI*.25
		var c=a+PI*.5
		if k!=0:m.rod(Vector3(cos(a)*5.7,11.,sin(a)*5.7),Vector3(cos(c)*5.7,11.,sin(c)*5.7),.2,"8a4a36",1.,6)
	m.solid(Vector3(0,11.,-3.9),Vector3(2.4,.5,2.4),STEEL,1.,Vector3(PI*.5,0,0),14)
	m.solid(Vector3(0,11.,-3.6),Vector3(.8,.3,.8),INK,1.,Vector3(PI*.5,0,0),8)
	# The platform, one cable gone, so it leans.
	var old=P.turn(m,Vector3(0,1.6,0),Vector3(.07,0,.1))
	m.solid(Vector3.ZERO,Vector3(9.8,.4,9.8),"6f7672",1.,Vector3.ZERO,8)
	for k in 5:m.box(Vector3((k-2)*1.8,.24,0),Vector3(.12,.06,8.2),"5d6466")
	for s in [-1,1]:m.box(Vector3(s*3.4,.24,0),Vector3(.3,.05,8.),YEL)
	m.box(Vector3(.2,1.5,-.4),Vector3(2.3,.3,5.6),INK)
	m.box(Vector3(.2,2.4,1.7),Vector3(2.3,1.7,1.5),"5f6646")
	m.box(Vector3(.2,2.7,2.47),Vector3(1.9,.7,.05),"26333a")
	m.box(Vector3(.2,2.5,-1.4),Vector3(2.4,1.7,3.6),"76735a")
	for z in [1.7,-1.,-2.4]:
		for s in [-1,1]:P.wheel(m,Vector3(.2+s*1.,.75,z),.5,.3)
	m.frame=old
	b.wall(p,0.,Vector2(5.,5.))
	b.wall(p,PI*.25,Vector2(5.,5.))
	for k in [1,3]:light(b,p+Vector2.from_angle(k*PI*.5)*8.4,"dfeaff",5.,7.)

# A fan as high as two men, set into the wall of a hall.
static func fan(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(0,2.6,-.5),Vector3(6.,5.2,1.),CONC[0])
	var m=Own.at(b,p,yaw)
	var old=P.turn(m,Vector3(0,2.7,.06),Vector3(PI*.5,0,0))
	m.solid(Vector3.ZERO,Vector3(4.8,.2,4.8),"1d2021",1.,Vector3.ZERO,20)
	P.ring(m,Vector3(0,.2,0),2.4,.16,"6d7476",20)
	for k in 6:
		var a=k*TAU/6.+.3
		m.box(Vector3(cos(a)*1.25,.2,sin(a)*1.25),Vector3(2.,.07,.75),"8b8d84",Vector3(.4,-a,0))
	m.solid(Vector3(0,.3,0),Vector3(.9,.4,.9),"5d6466",.8,Vector3.ZERO,10)
	m.frame=old
	for k in 3:m.box(Vector3((k-1)*1.5,2.7,.5),Vector3(.09,4.8,.06),"4f5658")
	b.wall(off(p,yaw,0,-.4),yaw,Vector2(3.,.7))

# ---- the gate --------------------------------------------------------------------------
# A round door on a hinge as thick as a man, swung back against the wall. Its
# frame stands beside, the bolts are out: it was opened from inside.
static func vault(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var old=P.turn(g,Vector3(0,4.2,0),Vector3(PI*.5,0,0))
	g.solid(Vector3.ZERO,Vector3(8.,1.1,8.),"7b8078",1.,Vector3.ZERO,24)
	g.solid(Vector3(0,.7,0),Vector3(6.6,.4,6.6),"8e938b",.96,Vector3.ZERO,24)
	g.solid(Vector3(0,.95,0),Vector3(3.,.3,3.),"6d7274",.9,Vector3.ZERO,16)
	for k in 12:
		var a=k*TAU/12.
		g.rod(Vector3(cos(a)*3.7,.1,sin(a)*3.7),Vector3(cos(a)*4.5,.1,sin(a)*4.5),.28,"a9ada6",1.,8)
		g.rod(Vector3(cos(a)*1.4,1.,sin(a)*1.4),Vector3(cos(a)*3.1,.95,sin(a)*3.1),.09,YEL if k%3==0 else "5d6466",1.,5)
	P.ring(g,Vector3(0,1.3,0),1.1,.1,YEL,16)
	for k in 3:g.rod(Vector3(0,1.3,0),Vector3(cos(k*TAU/3.)*1.1,1.3,sin(k*TAU/3.)*1.1),.07,YEL,1.,5)
	g.frame=old
	g.box(Vector3(-4.6,3.6,-.2),Vector3(1.,6.8,1.5),"5d6466")
	for y in [1.6,5.4]:g.rod(Vector3(-4.6,y-.6,.7),Vector3(-4.6,y+.6,.7),.42,"6d7274",1.,10)
	g.box(Vector3(0,.12,0),Vector3(9.6,.24,2.4),INK)
	b.wall(p,yaw,Vector2(5.1,.9))
	light(b,off(p,yaw,0,2.6),"ffcf8a",3.4,6.)
	Depot.Country_words(b,p,yaw,Vector3(0,6.9,1.),"25",.02,"d8d2bd")

# Blast doors across a tunnel, run back into the wall on both sides.
static func door(b,p,yaw,word="",tint=YEL):
	var near=b.area.near_road(p)
	yaw=-near.dir.angle()+PI*.5
	p=near.p
	var w=near.half+.7
	for s in [-1,1]:
		var q=off(p,yaw,s*(w+.6),0)
		var g=Own.cast(b,q,yaw)
		g.box(Vector3(0,1.6,0),Vector3(1.3,3.2,1.6),CONC[1])
		var m=Own.at(b,q,yaw)
		P.hazard(m,Vector3(0,1.6,.82),1.1,2.6,3,tint,INK)
		P.hazard(m,Vector3(0,1.6,-.82),1.1,2.6,3,tint,INK,Vector3(0,PI,0))
		m.box(Vector3(-s*.7,1.5,0),Vector3(.5,2.9,.5),"6f7672")
		m.box(Vector3(0,3.35,0),Vector3(.7,.3,.7),"d8b25a")
		b.wall(q,yaw,Vector2(.85,.8))
		light(b,off(q,yaw,-s*.6,1.8),"ff6a4a",2.6,3.)
	if word:M.words(b,off(p,yaw,0,2.6),0.,word,tint,1.5)

# ---- machines ------------------------------------------------------------------------------
# Ship's diesel, eight cylinders, a gallery along its side. State 1 lies open.
static func engine(b,p,yaw,n=0):
	Own.cast(b,p,yaw).box(Vector3(0,.2,0),Vector3(10.2,.4,3.6),CONC[1])
	Own.lay(b,"diesel %d"%(n%2),func(g):
		g.box(Vector3(-.6,1.1,0),Vector3(7.6,1.4,2.),GREEN)
		g.box(Vector3(-.6,2.1,0),Vector3(7.4,.7,1.4),Color(GREEN).darkened(.12))
		for k in 8:
			var x=-3.9+k*.94
			if n%2 and k in [4,5]:
				g.rod(Vector3(x,2.4,0),Vector3(x,2.5,0),.3,"1d1f20",1.,10)
				continue
			g.box(Vector3(x,2.75,0),Vector3(.72,.7,1.1),"a9ada6")
			g.solid(Vector3(x,3.2,0),Vector3(.4,.24,.6),RED if k%4==1 else "7b8078",.8,Vector3.ZERO,8)
			g.rod(Vector3(x,2.9,-.5),Vector3(x,3.3,-1.),.12,"8a6a50",1.,6)
			g.box(Vector3(x,1.1,1.03),Vector3(.6,.8,.06),"4f6a5a")
		g.rod(Vector3(-4.2,3.3,-1.),Vector3(3.4,3.3,-1.),.26,"8a6a50",1.,9)
		P.tube(g,[Vector3(3.4,3.3,-1.),Vector3(4.2,3.8,-1.),Vector3(4.2,5.4,-1.)],.3,"8a6a50",9)
		g.rod(Vector3(3.3,1.4,0),Vector3(4.9,1.4,0),.95,"6f7a7c",1.,14)
		g.rod(Vector3(-4.7,1.3,0),Vector3(-4.4,1.3,0),1.,"5d6466",1.,16)
		for s in [-1,1]:g.rod(Vector3(-4.6,.5,s*1.7),Vector3(4.6,.5,s*1.7),.05,YEL,1.,4)
		P.grime(g,Vector3(-4.,2.,1.05),Vector3(3.,2.,1.05),1.,10),p,yaw,"hard",.4)
	b.wall(p,yaw,Vector2(5.,1.6))
	light(b,off(p,yaw,0,2.4),"ffcf8a",2.4,4.)

# Switchboards with their dials, a few still lit.
static func board(b,p,yaw,lit=true):
	Own.lay(b,"switchboard %s"%lit,func(g):
		for k in 5:
			var x=(k-2)*1.6
			g.box(Vector3(x,1.25,0),Vector3(1.54,2.5,.8),"7f8a86" if k%2 else "747f7b")
			for i in 3:g.solid(Vector3(x-.45+i*.45,2.,.42),Vector3(.34,.05,.34),"d8d4c4",1.,Vector3(PI*.5,0,0),10)
			for i in 4:g.box(Vector3(x-.5+i*.32,1.45,.43),Vector3(.12,.12,.05),["5f9a5a","d8b25a",RED,INK][(i+k)%4 if lit else 3])
			for i in 2:g.box(Vector3(x-.25+i*.5,.9,.46),Vector3(.1,.34,.12),INK)
			g.box(Vector3(x,.35,.42),Vector3(1.2,.5,.04),"5d6466"),p,yaw)
	b.wall(p,yaw,Vector2(4.05,.5))
	if lit:light(b,off(p,yaw,0,1.4),"9dffb0",1.6,3.4)

# Growing rack on two floors under magenta tubes. Dead ones have gone brown.
static func grow(b,p,yaw,n=0):
	if not b.open(p,[3.1,.7],yaw,.1):
		b.missed.append(["grow",p])
		return
	Own.lay(b,"rack %d"%(n%4),func(g):
		var alive=n%4!=2
		for x in [-3.,0.,3.]:
			for z in [-.55,.55]:g.rod(Vector3(x,0,z),Vector3(x,2.1,z),.04,"a9ada6",1.,5)
		for f in 2:
			var y=.5+f*.8
			g.box(Vector3(0,y,0),Vector3(6.1,.16,1.24),"c3c6bd")
			g.box(Vector3(0,y+.09,0),Vector3(5.9,.03,1.06),"3f4a3a")
			for k in 13:
				var h=Own.hash_(k+n*5.,f)
				if h<.14:continue
				g.solid(Vector3((k-6)*.46,y+.24+.08*h,.2*sin(k*2.)),Vector3(.5,.32+.2*h,.8),(["6f8a3f","7f9a45","5d7a38"] if alive else ["7a6a42","6b5a3a","857546"])[k%3],.35,Vector3(0,k,.1),6)
				if alive and h>.8:g.solid(Vector3((k-6)*.46,y+.36,.4),Vector3(.16,.16,.16),"b5472f",.8,Vector3.ZERO,6)
		for z in [-.3,.3]:g.box(Vector3(0,2.12,z),Vector3(5.8,.08,.12),"e89ad8" if alive else "6d6a70")
		g.rod(Vector3(-3.2,.3,-.6),Vector3(3.2,.3,-.6),.07,"3f6a78",1.,6),p,yaw)
	b.low(p,yaw,Vector2(3.1,.62))
	if n%4!=2 and n%2==0:light(b,off(p,yaw,0,1.6),"ff7ad8",1.4,3.6)

static func vat(b,p,yaw):
	Own.lay(b,"vat",func(g):
		g.rod(Vector3(0,.2,0),Vector3(0,3.2,0),1.5,"a8b0a6",1.,14)
		g.solid(Vector3(0,3.5,0),Vector3(3.,.6,3.),"98a096",.4,Vector3.ZERO,14)
		for y in [.8,2.]:g.rod(Vector3(0,y,0),Vector3(0,y+.12,0),1.54,"6f7672",1.,14)
		g.box(Vector3(0,1.4,1.5),Vector3(.5,1.6,.06),"4a7a4a")
		P.tube(g,[Vector3(1.4,.6,0),Vector3(2.,.6,0),Vector3(2.,.1,.6)],.1,"3f6a78",6),p,yaw)
	b.wall(p,yaw,Vector2(1.4,1.4))

# ---- station ---------------------------------------------------------------------------------
# One car of the underground railway along x. Kind 1 has its doors open and
# light in it, kind 2 has burnt.
static func train(b,p,yaw,n=0):
	if not b.open(p,[7.,1.3],yaw,.0):b.missed.append(["train",p])
	Own.lay(b,"tube %d"%(n%3),func(g):
		var burnt=n%3==2
		var coat=Color("4b403b" if burnt else "a8412f")
		g.box(Vector3(0,.75,0),Vector3(13.8,.4,2.4),INK)
		g.box(Vector3(0,1.35,0),Vector3(14.,.9,2.6),coat)
		g.box(Vector3(0,2.2,0),Vector3(13.9,.8,2.5),"4d4844" if burnt else "d2ccb8")
		g.solid(Vector3(0,2.95,0),Vector3(14.,.7,2.6),"57504b" if burnt else "9aa09a",.93,Vector3.ZERO,4)
		for s in [-1,1]:
			for k in 9:
				var x=(k-4)*1.5
				if k in [1,4,7]:g.box(Vector3(x,1.75,s*1.31),Vector3(1.2,1.8,.05),("e8d9a0" if n%3==1 else "3a4042") if s>0 else "3a4042")
				else:g.box(Vector3(x,2.2,s*1.31),Vector3(1.1,.62,.05),"191a1b" if burnt else ("d8c98a" if n%3==1 else "26333a"))
			for x in [-4.6,4.6]:
				for d in [-.8,.8]:g.solid(Vector3(x+d,.42,s*.76),Vector3(.8,.16,.8),"55504a",1.,Vector3(PI*.5,0,0),12)
			g.box(Vector3(s*7.02,2.1,0),Vector3(.05,.9,2.),"26333a")
			g.box(Vector3(s*7.03,1.2,.8),Vector3(.05,.22,.3),"e8d9a0")
		for k in 4:g.box(Vector3((k-1.5)*3.2,3.36,0),Vector3(1.6,.16,1.2),"6f7672")
		P.grime(g,Vector3(-6.8,2.6,1.33),Vector3(6.8,2.6,1.33),1.2,14),p,yaw)
	b.wall(p,yaw,Vector2(7.05,1.35))
	if n%3==1:light(b,off(p,yaw,0,2.4),"ffe0a0",1.8,5.)

# Tiles with a yellow edge, columns, benches. z is towards the track at -half.y.
static func platform(b,p,yaw,long,wide=5.):
	for i in int(long/2.4):
		for j in 2:
			var q=off(p,yaw,(i+.5)*2.4-long*.5,(j-.5)*wide*.5)
			var h=Own.hash_(q.x,q.y)
			if b.area.road_gap(q)<.4:continue
			Own.cast(b,q,yaw).box(Vector3(0,.03,0),Vector3(2.36,.1,wide*.5-.04),Color("a7a596" if (i+j)%2 else "9b998b").darkened(.12*h))
		var e=off(p,yaw,(i+.5)*2.4-long*.5,-wide*.5+.3)
		Own.cast(b,e,yaw).box(Vector3(0,.09,0),Vector3(2.36,.03,.4),YEL)
		if i%4==1:
			var q=off(p,yaw,(i+.5)*2.4-long*.5,.4)
			if b.area.road_gap(q)<.8:continue
			var g=Own.cast(b,q,yaw)
			g.solid(Vector3(0,1.7,0),Vector3(.9,3.4,.9),"3f6a78",1.,Vector3.ZERO,8)
			g.solid(Vector3(0,3.3,0),Vector3(1.8,.3,1.8),CONC[2],1.,Vector3.ZERO,8)
			b.wall(q,yaw,Vector2(.42,.42))
			light(b,off(q,yaw,0,1.6),"ffe6b8",3.,4.4)

# ---- command -----------------------------------------------------------------------------------
# The map everybody stood round, lit from below, pins and a spilt cup on it.
static func plan_table(b,p,yaw):
	var g=Own.at(b,p,yaw)
	g.solid(Vector3(0,.45,0),Vector3(4.6,.9,4.6),"4a5154",1.04,Vector3.ZERO,8)
	g.solid(Vector3(0,.94,0),Vector3(5.,.1,5.),INK,1.,Vector3.ZERO,8)
	g.solid(Vector3(0,1.,0),Vector3(4.3,.05,4.3),"3f8aa8",1.,Vector3.ZERO,8)
	for k in 9:g.solid(Vector3(sin(k*2.4)*1.3,1.04,cos(k*1.7)*1.2),Vector3(.9+.3*sin(k),.03,.6),"6fb0a0" if k%3 else "5a94a8",.8,Vector3(0,k,0),6)
	for k in 14:
		var q=Vector3(sin(k*1.9)*1.6,1.03,cos(k*2.7)*1.6)
		g.rod(q,q+Vector3(0,.24,0),.05,RED if k%3 else "e8d9a0",.3,5)
	b.low(p,yaw,Vector2(2.2,2.2))
	light(b,p+Vector2(0,1.2),"6fd0ff",1.6,6.)

# Twelve metres of screens. Three still show the same moment.
static func screens(b,p,yaw):
	var g=Own.at(b,p,yaw)
	g.box(Vector3(0,.4,0),Vector3(12.2,.8,1.),"4a5154")
	for i in 6:
		for j in 2:
			var h=Own.hash_(i+p.x,j)
			var x=(i-2.5)*2.
			g.box(Vector3(x,1.55+j*1.4,-.1),Vector3(1.94,1.34,.3),INK)
			g.box(Vector3(x,1.55+j*1.4,.07),Vector3(1.76,1.16,.03),"57b0c8" if h>.66 else ("8a3a34" if h>.5 else "1f2729"))
			if h>.66:
				for k in 4:g.box(Vector3(x-.2+.1*k,1.2+j*1.4+k*.2,.1),Vector3(1.1-.2*k,.05,.02),"cfeef4")
	b.wall(p,yaw,Vector2(6.1,.5))
	light(b,off(p,yaw,-2.,2.),"6fd0ff",2.,5.)
	light(b,off(p,yaw,3.,2.),"ff5a4a",2.,4.)

# ---- living ---------------------------------------------------------------------------------------
static func bunks(b,p,yaw,n=0):
	if not b.open(p,[2.1,.95],yaw,.1):
		b.missed.append(["bunks",p])
		return
	Own.lay(b,"bunks %d"%(n%3),func(g):
		for x in 2:
			var c=(x-.5)*2.1
			for s in [-1,1]:
				for z in [-1,1]:g.rod(Vector3(c+s*.45,0,z*.95),Vector3(c+s*.45,2.5,z*.95),.035,"7b8688",1.,5)
			for f in 3:
				var y=.42+f*.78
				g.box(Vector3(c,y,0),Vector3(.94,.06,1.94),"6d7476")
				if (x*3+f+n)%5==0:continue
				g.box(Vector3(c,y+.1,0),Vector3(.86,.14,1.86),["8f8a66","6e7d5a","5f7077"][(f+n)%3])
				g.box(Vector3(c,y+.2,-.7),Vector3(.6,.1,.34),"cfc8b6")
				if (x+f+n)%3==0:g.box(Vector3(c+.44,y-.1,.3),Vector3(.05,.5,.9),"8a4a3a",Vector3(0,0,.1))
			P.ladder(g,Vector3(c,.1,1.),Vector3(c,2.4,1.),.36,7),p,yaw)
	b.wall(p,yaw,Vector2(1.6,1.))

static func shelf(b,p,yaw,n=0):
	if not b.open(p,[3.,.7],yaw,.1):
		b.missed.append(["shelf",p])
		return
	Own.lay(b,"shelf %d"%(n%4),func(g):
		for x in [-3.,-1.,1.,3.]:
			for z in [-.55,.55]:g.rod(Vector3(x,0,z),Vector3(x,2.9,z),.05,"3f6a78",1.,4)
		for f in 3:
			var y=.2+f*1.
			for z in [-.55,.55]:g.box(Vector3(0,y,z),Vector3(6.1,.12,.07),"b5672f")
			g.box(Vector3(0,y+.05,0),Vector3(6.,.04,1.1),"7b8078")
			for k in 6:
				var h=Own.hash_(k+n*7.,f+n)
				if h<.24:continue
				g.box(Vector3((k-2.5)*.98,y+.12+.28*h+.1,0),Vector3(.84,.3+.56*h,.9),["8a7a55","77654a","5f6248","9a8a6a","6b7a80"][int(h*23.)%5],Vector3(0,(h-.5)*.2,0)),p,yaw)
	b.wall(p,yaw,Vector2(3.05,.62))

# Cold drawers, two pulled out.
static func drawers(b,p,yaw):
	var g=Own.at(b,p,yaw)
	g.box(Vector3(0,1.3,-.2),Vector3(8.6,2.6,1.1),"8f9a98")
	for i in 7:
		for j in 3:
			var x=(i-3)*1.2
			var y=.5+j*.8
			if [i,j] in [[2,0],[5,1]]:
				g.box(Vector3(x,y,1.2),Vector3(1.,.12,1.8),"a9ada6")
				g.solid(Vector3(x,y+.22,1.1),Vector3(.56,.32,1.6),"b5ae9c",.6,Vector3.ZERO,8)
				continue
			g.box(Vector3(x,y,.38),Vector3(1.1,.7,.06),"a3adab" if (i+j)%2 else "99a3a1")
			g.box(Vector3(x,y+.1,.44),Vector3(.3,.07,.06),INK)
	b.wall(p,yaw,Vector2(4.3,.8))
	b.low(off(p,yaw,-1.2,1.4),yaw,Vector2(.5,.8))
	light(b,off(p,yaw,1.,2.),"9fe4f2",1.8,4.4)

# A painted sky on panels, a few have come down.
static func sky(b,a,c):
	for v in M.along([a,c],3.):
		var p=v[0]
		if b.area.road_gap(p)<.6 or not b.open(p,[1.3,.2],v[1],.0,true):continue
		var h=Own.hash_(p.x,p.y)
		var g=Own.cast(b,p,v[1])
		if h<.1:
			g.box(Vector3(0,.1,1.2),Vector3(2.9,.1,2.8),"7fa8bc",Vector3(.06,.1,0))
			continue
		g.box(Vector3(0,1.8,0),Vector3(v[3]-.04,3.6,.16),Color("86b0c4").lerp(Color("b9d0d2"),.4*h))
		g.box(Vector3(0,.5,.1),Vector3(v[3]-.04,1.,.06),"8fa45a")
		for k in 2:g.solid(Vector3(sin(v[2]+k*2.)*.9,1.1+.1*k,.1),Vector3(1.6,.7,.08),"7d9450",.4,Vector3.ZERO,7)
		if h>.4:
			for k in 3:g.solid(Vector3((k-1)*.6,2.5+.2*sin(k*3.+v[2]),.1),Vector3(1.1,.45,.06),"e4e6dc",.7,Vector3.ZERO,8)
		b.wall(p,v[1],Vector2(v[3]*.5,.16))

# ---- the dig ------------------------------------------------------------------------------------------
# Boring machine, its toothed head at the rock face, belt behind it.
static func borer(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var old=P.turn(g,Vector3(4.8,3.3,0),Vector3(0,0,PI*.5))
	g.solid(Vector3.ZERO,Vector3(7.,1.,7.),"b98f35",.92,Vector3.ZERO,20)
	for k in 8:
		var a=k*TAU/8.
		g.box(Vector3(cos(a)*1.7,-.6,sin(a)*1.7),Vector3(3.,.3,.5),"5d5238",Vector3(0,-a,0))
		for i in 3:g.solid(Vector3(cos(a)*(.9+i*1.),-.86,sin(a)*(.9+i*1.)),Vector3(.4,.4,.4),"a9ada6",.3,Vector3(PI,0,0),6)
	g.solid(Vector3(0,-.7,0),Vector3(1.3,.6,1.3),RED,.7,Vector3(PI,0,0),10)
	g.frame=old
	g.rod(Vector3(-1.4,3.2,0),Vector3(4.2,3.2,0),3.,"8a8f88",1.,18)
	for x in [-1.,1.,3.]:g.rod(Vector3(x,3.2,0),Vector3(x+.24,3.2,0),3.1,"6d7274",1.,18)
	g.box(Vector3(-3.6,2.,0),Vector3(4.4,2.4,2.6),"b98f35")
	g.box(Vector3(-4.6,3.6,.4),Vector3(1.6,1.2,1.6),"33474a")
	for s in [-1,1]:
		for k in 5:g.solid(Vector3(-5.4+k*2.1,.5,s*2.1),Vector3(1.,.7,1.),"26272a",1.,Vector3(PI*.5,0,0),10)
	b.wall(p,yaw,Vector2(5.8,3.1))
	light(b,off(p,yaw,-4.6,2.4),"ffcf8a",3.,5.)

# ---- borrowed ----------------------------------------------------------------------------------------------
static func pumphouse(b,p,yaw):Depot.pumphouse(b,p,yaw)
static func tower(b,p,yaw):
	# Watch cabin of the gate hall on a concrete foot.
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(0,1.1,0),Vector3(3.2,2.2,3.2),CONC[1])
	g.box(Vector3(0,4.3,0),Vector3(3.8,.24,3.8),CONC[2])
	var m=Own.at(b,p,yaw)
	for s in [-1,1]:
		m.box(Vector3(s*1.55,3.2,0),Vector3(.06,1.9,2.9),"33474a")
		m.box(Vector3(0,3.2,s*1.55),Vector3(2.9,1.9,.06),"3b535a")
		for z in [-1,1]:m.box(Vector3(s*1.55,3.2,z*1.55),Vector3(.2,2.,.2),STEEL)
	P.hazard(m,Vector3(0,1.8,1.62),3.,.4,8)
	b.wall(p,yaw,Vector2(1.6,1.6))
	light(b,off(p,yaw,0,2.6),"ffcf8a",3.4,4.4)
