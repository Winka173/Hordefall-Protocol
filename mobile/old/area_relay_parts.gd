extends RefCounted
# Set pieces of Relay 07. `b` is the builder in area_build.gd. Local x runs right
# and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const M=preload("res://old/area_modern.gd")
const Own=preload("res://old/area_depot_kit.gd")
# One can stand in these, so furniture may.
const ROOMY=["bowl","cage","radome","control","power","aerostat"]
# Half the ground each piece needs, for the checks of the plan.
const FOOT={"bowl":Vector2(18.4,18.4),"cage":Vector2(3.6,3.6),"dish":Vector2(3.6,3.6),"shed_dish":Vector2(4.6,4.),"mast":Vector2(.8,.8),"radome":Vector2(1.,1.),"aerostat":Vector2(11.5,4.6),"control":Vector2(13.,7.),"power":Vector2(15.,7.6),"relay":Vector2(2.8,2.8),"tank":Vector2(4.8,4.8),"burn":Vector2(2.6,2.2),"fans":Vector2(6.,1.8),"post":Vector2(1.7,1.7),"barrack":Vector2(8.,3.4)}
const WHITE="c4c2b4"
const PALE=["b9b7a9","c4c2b4","adab9e"]
const DARK="3a3f3e"
const STEEL="7d8480"
const RED="9c4632"
const TEAL="5c7672"
const AMBER="c39a3a"

static func face(g,a,c,d,e,tint,back=null):
	Own.quad(g,a,c,d,e,Color(tint))
	Own.quad(g,e,d,c,a,Color(back) if back!=null else Color(tint).darkened(.35))

# ---- the ear ---------------------------------------------------------------
# A reflector as wide as a square, laid into the rock and lined with panels. The
# receiver hung over it on three pylons until its cables let go.
static func bowl(b,p,yaw,r=17.):
	var plan=b.plan
	var rows=6
	for j in rows:
		var n=10+j*6
		var lo=1.6+(r-1.6)*j/rows
		var hi=1.6+(r-1.6)*(j+1)/rows
		for i in n:
			var a=(i+.5*(j%2))*TAU/n
			var c=a+TAU/n
			var mid=p+Vector2.from_angle((a+c)*.5)*(lo+hi)*.5
			var h=Own.hash_(i*3.1+j,j*7.7)
			# Where the receiver came down and where the weather got under it.
			if h<.1 or mid.distance_to(p+Vector2(3.4,2.))<3.6 or j>2 and absf(angle_difference(a,2.55))<.24:continue
			b.own(mid)
			var g=b.hard
			g.at()
			var q=[[lo,a+.012],[hi,a+.012],[hi,c-.012],[lo,c-.012]].map(func(v):
				var w=p+Vector2.from_angle(v[1])*v[0]
				return Vector3(w.x,plan.height(w)+.09+(.12*h if h>.86 else 0.),w.y))
			var tint=Color(PALE[(i*5+j)%3]).darkened(.05+.2*h+.05*(rows-j)).lerp(Color("7f8a63"),.35 if h>.7 else 0.)
			g.tri(q[0],q[1],q[2],tint)
			g.tri(q[0],q[2],q[3],tint)
			g.tri(q[2],q[1],q[0],tint)
			g.tri(q[3],q[2],q[0],tint)
			if h>.55 and h<.7:
				var e=Own.at(b,mid,-(a+c)*.5,.1)
				e.box(Vector3(0,.03,0),Vector3(1.4,.02,.16),"7a4a34",Vector3(0,h*9.,0))
	# Concrete rim with a walk on it, open where ramps lead down.
	for k in 44:
		var a=k*TAU/44.
		var q=p+Vector2.from_angle(a)*(r+.7)
		if [.6,1.95,3.3,4.9,5.7].any(func(v):return absf(angle_difference(a,v))<.13):continue
		var spin=PI*.5-a
		var g=Own.cast(b,q,spin)
		var w=(r+.7)*TAU/44.
		g.box(Vector3(0,.3,0),Vector3(w,.75,1.),Color(Own.CONC[k%3]).darkened(.05))
		g.box(Vector3(0,.7,0),Vector3(w,.1,1.2),Own.CONC[2])
		if k%2==0:
			var m=Own.at(b,q,spin)
			m.rod(Vector3(0,.7,.4),Vector3(0,1.6,.4),.04,STEEL,1.,4)
			if k%6:m.rod(Vector3(0,1.55,.4),Vector3(w*2.,1.5,.4),.03,STEEL,1.,4)
		b.low(q,spin,Vector2(w*.5,.5))
	# Pylons outside the rim, heads leaning in, cables torn or run down into it.
	var hub=p+Vector2(3.4,2.)
	for k in 3:
		var a=[-1.57,.72,2.42][k]
		var q=p+Vector2.from_angle(a)*(r+4.4)
		var g=Own.at(b,q)
		var lean=Vector2.from_angle(a+PI)*1.6
		Own.cast(b,q).box(Vector3(0,.4,0),Vector3(2.6,.8,2.6),Own.CONC[k],Vector3(0,a,0))
		P.truss(g,Vector3(0,.7,0),Vector3(lean.x,11.,lean.y),1.5,8,[RED,WHITE][k%2],.075,.45)
		g.solid(Vector3(lean.x,11.2,lean.y),Vector3(1.,.5,1.),DARK,.8)
		g.rod(Vector3(lean.x,11.4,lean.y),Vector3(lean.x,12.6,lean.y),.05,"d8b25a",.6,5)
		b.wall(q,a,Vector2(1.15,1.15))
		var reach=[1.,.55,.8][k]
		for s in [-1,1]:
			var last=Vector3(lean.x,11.,lean.y)
			var to=q.lerp(hub,reach)+Vector2(s*1.2,s*.7)
			for j in 7:
				var u=(j+1)/7.
				var v=q.lerp(to,u)
				var at_=Vector3(v.x-q.x,maxf(plan.height(v)+.12,11.*(1.-u*2.3)-.5*u),v.y-q.y)
				g.rod(last,at_,.05,"2c2c2b",1.,4)
				last=at_
		if k==1:Own.light(b,"glow",q,0.,["ff6a4a",1.,3.])
	receiver(b,hub,.5)
	# Rain gathers around the drain.
	for k in 4:Own.earth(b,p+Vector2.from_angle(k*1.9)*1.1,0.).solid(Vector3(0,.12+.004*k,0),Vector3(3.6,.04,2.8),["5b7376","4c6468"][k%2],.9,Vector3(0,k,0),10)

# Triangle of lattice with the receiver house, on its side in the panels.
static func receiver(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var old=P.turn(g,Vector3(0,.7,0),Vector3(.2,0,-.16))
	var c=[Vector3(-3.4,0,1.9),Vector3(3.4,0,1.9),Vector3(0,0,-3.4)]
	for i in 3:
		P.truss(g,c[i],c[(i+1)%3],.7,6,STEEL,.06)
		g.solid(c[i],Vector3(.9,1.,.9),DARK,1.,Vector3.ZERO,8)
	g.box(Vector3(0,.5,0),Vector3(3.2,.12,2.6),"6b6f69")
	g.solid(Vector3(-.2,1.5,-.2),Vector3(2.8,1.9,2.8),WHITE,.35,Vector3(.1,0,.1),12)
	g.solid(Vector3(-.2,.8,-.2),Vector3(3.,.5,3.),PALE[2],1.,Vector3(.1,0,.1),12)
	g.rod(Vector3(1.,.6,.6),Vector3(2.4,2.3,1.6),.24,RED,.5,8)
	for k in 4:g.rod(Vector3(-1.+k*.5,.6,1.2),Vector3(-1.4+k*.9,.1,3.+.4*sin(k*2.)),.035,["8f3d2c","2c2c2b","c39a3a","4c7a88"][k],1.,4)
	g.frame=old
	b.wall(p,yaw,Vector2(1.9,1.7))
	for i in 3:
		var q=c[i]
		b.low(Own.off(p,yaw,q.x*.75,q.z*.75),yaw,Vector2(.9,.8))
	Own.light(b,"glow",Own.off(p,yaw,2.4,1.6),0.,["ff7a4a",1.1,3.2])

# ---- steerable dishes ----------------------------------------------------------
# Paraboloid facing local +z after the tilt. gone: share of the outer panels lost.
static func plate(g,r,gone,n):
	var m=16
	for j in 4:
		var lo=r*j/4.
		var hi=r*(j+1)/4.
		for i in m:
			var h=Own.hash_(i*2.3+n,j*5.1)
			if j==3 and h<gone or j==2 and h<gone*.45:continue
			var q=[]
			for v in [[lo,i],[hi,i],[hi,i+1],[lo,i+1]]:
				var a=v[1]*TAU/m
				q.append(Vector3(v[0]*cos(a),v[0]*sin(a),.36*v[0]*v[0]/r))
			face(g,q[0],q[1],q[2],q[3],Color(PALE[(i*3+j)%3]).darkened(.14*h),"77786f")
	for j in [2,4]:P.ring(g,Vector3(0,0,.36*r*j*j/16.-.06),r*j/4.,.05,STEEL if j==2 else WHITE,m,Vector3.BACK)
	for i in 8:
		var a=i*TAU/8.
		g.rod(Vector3(0,0,-.5),Vector3(r*cos(a),r*sin(a),.36*r-.1),.06,STEEL,.6,4)
	for i in 3:
		var a=i*TAU/3.+.5
		g.rod(Vector3(r*.8*cos(a),r*.8*sin(a),.23*r),Vector3(.1*cos(a),.1*sin(a),r*.86),.05,STEEL,1.,4)
	g.rod(Vector3(0,0,r*.76),Vector3(0,0,r*.98),.3,RED,.7,9)
	g.rod(Vector3(0,0,0),Vector3(0,0,.5),.3,DARK,1.,9)

static func dish(b,p,yaw,turn=0.,tilt=-.8,gone=0.,r=4.4):
	var base=Own.cast(b,p,yaw)
	base.solid(Vector3(0,.3,0),Vector3(6.4,.6,6.4),Own.CONC[0],.9,Vector3.ZERO,10)
	base.solid(Vector3(0,1.5,0),Vector3(2.9,2.,2.9),Own.CONC[2],.7,Vector3.ZERO,12)
	var g=Own.at(b,p,yaw)
	g.solid(Vector3(0,2.7,0),Vector3(2.5,.5,2.5),DARK,1.,Vector3.ZERO,14)
	P.bolts(g,Vector3(0,2.95,0),1.05,10,P.CHROME,.06)
	g.box(Vector3(0,1.2,1.42),Vector3(.8,1.7,.1),TEAL)
	P.ladder(g,Vector3(1.5,.5,.3),Vector3(1.1,2.8,.3),.5,7,AMBER,Vector3.BACK)
	var old=P.turn(g,Vector3(0,2.9,0),Vector3(0,turn-yaw,0))
	g.box(Vector3(0,.4,-.2),Vector3(2.6,.7,1.7),"8c8c80")
	for s in [-1,1]:
		g.solid(Vector3(s*1.25,1.3,-.2),Vector3(.4,2.2,1.3),"8c8c80",.7,Vector3.ZERO,4)
		g.rod(Vector3(s*.9,2.1,-.2),Vector3(s*1.6,2.1,-.2),.34,DARK,1.,10)
	g.box(Vector3(0,1.4,-1.5),Vector3(1.5,1.1,.9),TEAL)
	g.frame=g.frame*Transform3D(Basis.from_euler(Vector3(tilt,0,0)),Vector3(0,2.1,-.1))
	plate(g,r,gone,int(absf(p.x+p.y)))
	g.frame=old
	b.wall(p,yaw,Vector2(2.3,2.3))
	b.wall(p,yaw+PI*.25,Vector2(2.3,2.3))
	if gone>.2:
		for k in 5:
			var q=p+Vector2.from_angle(k*1.3+.4)*(3.9+.5*(k%2))
			if b.open(q,[.8,.7],0.,.0):Own.at(b,q,k).box(Vector3(0,.07,0),Vector3(1.4,.05,1.),PALE[k%3],Vector3(.1,0,.08))

# One that was pulled off its foot. It lies like a bowl and gives cover.
static func shed_dish(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var old=P.turn(g,Vector3(0,1.5,0),Vector3(-1.12,.0,.34))
	plate(g,4.4,.26,7)
	g.frame=old
	for v in [[-1.9,.3,1.5,1.7],[1.6,.2,1.9,1.5]]:b.wall(Own.off(p,yaw,v[0],v[1]),yaw,Vector2(v[2],v[3]))
	for k in 5:Own.earth(b,Own.off(p,yaw,sin(k*2.)*3.6,2.6+.4*cos(k*3.)),k).solid(Vector3(0,.16,0),Vector3(1.,.5,.8),Own.ROCK[k%4],.6,Vector3(0,k,0),6)

# ---- the cage --------------------------------------------------------------------
# Direction finder: a ring of tall poles, an inner ring under a curtain of wire
# and the hut in which someone listened. One can walk between all poles.
static func cage(b,p,_yaw,r=22.):
	for ring in 2:
		var n=[40,24][ring]
		var rad=[r,r*.62][ring]
		var h=[4.6,6.6][ring]
		for k in n:
			var a=k*TAU/n
			var c=(k+1)*TAU/n
			var q=p+Vector2.from_angle(a)*rad
			var to=p+Vector2.from_angle(c)*rad
			if Own.hash_(k,ring+p.x)<.06 or b.area.road_gap(q)<.5 or not b.open(q,[.3,.3],0.,.05,true):continue
			var g=Own.at(b,q,-a)
			var down=Own.hash_(k+3.,ring)<.08
			var tip=Vector3(-.4 if not down else -h*.7,h if not down else h*.55,0)
			g.solid(Vector3(0,.15,0),Vector3(.8,.3,.8),"8f8c80",.8,Vector3.ZERO,8)
			g.rod(Vector3.ZERO,tip,.13 if ring else .1,"7a6a55" if ring==0 else STEEL,.6,6)
			b.wall(q,0.,Vector2(.2,.2))
			if down:continue
			if ring==0:
				# Arms of a sleeve dipole.
				for s in [-1,1]:g.rod(Vector3(-.3,h*.62,0),Vector3(-.3,h*.62+.5*s,s*.9),.05,WHITE,1.,5)
				g.solid(Vector3(-.4,h,0),Vector3(.3,.2,.3),RED,.8,Vector3.ZERO,6)
				if k%8==0:g.rod(Vector3(0,.2,0),Vector3(-1.4,.1,0),.05,"2c2c2b",1.,4)
			else:
				var way=Vector2(to-q).rotated(a)
				var d=Vector3(way.x,0,way.y)
				for y in [2.6,4.4,h-.1]:
					if Own.hash_(k*5.,y)<.16:continue
					g.rod(tip*(y/h),d+Vector3(-.4*y/h,y+.0,0).rotated(Vector3.UP,-(c-a)),.022,"4b4f4c",1.,3)
				for j in 4:
					var u=(j+.5)/4.
					if Own.hash_(k+j*.3,9.)<.3:continue
					g.rod(tip.lerp(d+tip,u),d*u+Vector3(-.17,2.7+.5*sin(k+j*2.),0),.014,"4b4f4c",1.,3)
	# Cable channels run out from the hut like the spokes of a wheel.
	for k in 8:
		var a=k*TAU/8.+.2
		M.drain(b,p+Vector2.from_angle(a)*4.6,p+Vector2.from_angle(a)*(r*.62-.8))
	var g=Own.cast(b,p,.2)
	g.solid(Vector3(0,.15,0),Vector3(8.,.3,8.),"8f8c80",1.,Vector3.ZERO,8)
	g.solid(Vector3(0,1.6,0),Vector3(6.2,2.8,6.2),"a19d8d",1.,Vector3.ZERO,8)
	g.solid(Vector3(0,3.1,0),Vector3(7.,.3,7.),"77756b",1.,Vector3.ZERO,8)
	var m=Own.at(b,p,.2)
	for k in 8:
		var a=(k+.5)*TAU/8.
		var d=Vector3(cos(a),0,sin(a))
		if k==1:m.box(d*2.9+Vector3(0,1.25,0),Vector3(.12,2.1,1.1),TEAL,Vector3(0,-a,0))
		else:m.box(d*2.88+Vector3(0,2.,0),Vector3(.1,.6,1.5),"33474a",Vector3(0,-a,0))
	P.truss(m,Vector3(0,3.2,0),Vector3(0,7.4,0),.7,5,RED,.05,.5)
	for k in 6:m.rod(Vector3(0,6.6,0),Vector3(cos(k*1.05)*1.4,6.2,sin(k*1.05)*1.4),.03,WHITE,1.,4)
	b.wall(p,.2,Vector2(2.8,2.8))
	b.wall(p,.2+PI*.25,Vector2(2.6,2.6))
	Own.light(b,"glow",p+Vector2(1.6,4.),0.,["bfe0d4",1.6,4.2])

# ---- masts -----------------------------------------------------------------------
# Guyed lattice mast in the colours aircraft can see.
static func mast(b,p,yaw,h=15.):
	Own.cast(b,p,yaw).box(Vector3(0,.25,0),Vector3(2.2,.5,2.2),Own.CONC[1])
	var g=Own.at(b,p,yaw)
	for k in 5:P.truss(g,Vector3(0,.4+k*h/5.,0),Vector3(0,.4+(k+1)*h/5.,0),.95,3,RED if k%2==0 else WHITE,.065)
	for k in 3:g.rod(Vector3(-1.5,h*(.55+.16*k),0),Vector3(1.5,h*(.55+.16*k),0),.04,STEEL,1.,4)
	for v in [[.5,.5,.9],[-.6,.66,.7],[.5,.8,.6]]:g.rod(Vector3(v[0],h*v[1],.4),Vector3(v[0],h*v[1],.8),v[2],WHITE,.9,12)
	g.box(Vector3(0,1.2,.8),Vector3(1.,1.4,.5),TEAL)
	b.wall(p,yaw,Vector2(.75,.75))
	for k in 3:
		var a=yaw+k*TAU/3.+.5
		var d=Vector2.from_angle(a)*7.4
		var q=p+d
		if b.area.road_gap(q)<.8 or not b.open(q,[.7,.7],0.,.1):continue
		for y in [.6,.95]:g.rod(Vector3(0,h*y,0),Basis(Vector3.UP,-yaw)*Vector3(d.x,.5,d.y),.018,"4b4f4c",1.,3)
		Own.cast(b,q,-a).box(Vector3(0,.35,0),Vector3(1.2,.7,1.),Own.CONC[k])
		Own.at(b,q,-a).box(Vector3(0,.62,.52),Vector3(.9,.2,.04),AMBER)
		b.low(q,-a,Vector2(.6,.5))
	Own.light(b,"glow",p+Vector2(0,1.),0.,["ff5a3a",.8,3.])

# The tallest came down across the road and was cut there to let lorries pass.
static func downed(b,a,c,wide=1.5):
	var n=int(a.distance_to(c)/2.4)
	var way=(c-a)/n
	var yaw=-way.angle()
	for k in n:
		var q=a+way*(k+.5)
		if b.area.road_gap(q)<1.1:continue
		var x=way.length()*.5
		var w=wide*lerpf(1.,.7,float(k)/n)*.5
		var bend=.25*sin(k*1.9)
		var tint=RED if (k/3)%2 else WHITE
		var g=Own.at(b,q,yaw)
		for y in [.1,w*2.]:
			for z in [-w,w]:g.rod(Vector3(-x,y+bend*.3,z),Vector3(x,y,z+bend*.3),.075,tint,1.,5)
			g.rod(Vector3(-x,y,-w if k%2 else w),Vector3(x,y,w if k%2 else -w),.045,tint,1.,4)
		for z in [-w,w]:g.rod(Vector3(-x,.1 if k%2 else w*2.,z),Vector3(x,w*2. if k%2 else .1,z),.045,tint,1.,4)
		if k%5==2:g.rod(Vector3(0,w,w),Vector3(.1,w+.1,w+.45),.95,PALE[k%3],.9,12)
		if k%4==1:Own.earth(b,q,k).solid(Vector3(0,.1,w+.5),Vector3(2.,.4,1.),Own.SOIL[k%3],.5,Vector3(0,k,0),7)
		b.low(q,yaw,Vector2(x,w+.1))

# ---- balls -----------------------------------------------------------------------
# A radome of triangular panels. Burst, its near side is gone and the antenna
# inside stands open.
static func radome(b,p,yaw,r=7.,burst=false):
	var g=Own.cast(b,p,yaw)
	var high=r*.42
	var foot=r*.9
	for k in 18:
		var a=(k+.5)*TAU/18.
		if burst and sin(a)>.1 and absf(cos(a))<.62:continue
		var d=Vector3(cos(a),0,sin(a))
		g.box(d*foot+Vector3(0,.5,0),Vector3(.5,1.,foot*TAU/18.+.04),Color(Own.CONC[k%3]),Vector3(0,-a,0))
		if burst:b.wall(Own.off(p,yaw,d.x*foot,d.z*foot),yaw-a,Vector2(.3,foot*PI/18.))
	if not burst:
		b.wall(p,yaw,Vector2(foot,foot)*.74)
		b.wall(p,yaw+PI*.25,Vector2(foot,foot)*.74)
		b.wall(p,yaw+PI*.125,Vector2(foot,foot)*.72)
		b.wall(p,yaw-PI*.125,Vector2(foot,foot)*.72)
	else:Own.floor_(b,p,yaw,Vector2(foot*.68,foot*.68),"85837a",AMBER)
	var m=Own.at(b,p,yaw)
	var cols=16
	var bands=6
	var ball=func(i,j):
		var u=lerpf(-.42,PI*.5,j/float(bands))
		var a=(i+.5*(j%2))*TAU/cols
		return Vector3(cos(a)*cos(u),0,sin(a)*cos(u))*r*.985+Vector3(0,high+sin(u)*r*.92,0)
	for j in bands:
		for i in cols:
			for t in 2:
				var tri=[ball.call(i,j),ball.call(i+1,j),ball.call(i+(1 if j%2 else 0),j+1)] if t==0 else [ball.call(i+(0 if j%2 else 1),j),ball.call(i+1+(0 if j%2==0 else 0),j+1),ball.call(i,j+1)]
				if t==1 and j%2:tri=[ball.call(i+1,j),ball.call(i+2,j+1),ball.call(i+1,j+1)]
				if t==1 and j%2==0:tri=[ball.call(i+1,j),ball.call(i+1,j+1),ball.call(i,j+1)]
				var mid=(tri[0]+tri[1]+tri[2])/3.
				var h=Own.hash_(i*3.+t*.5+p.x,j*7.)
				if burst and (mid.z>-r*.12+.5*sin(i*2.) or h<.08):continue
				if not burst and h<.03:continue
				var tint=Color(PALE[(i+j+t)%3]).darkened(.12*h)
				if h>.93:tint=Color("6f7f7c")
				var f=m.frame
				m.tri(f*tri[2],f*tri[1],f*tri[0],tint)
				if burst:m.tri(f*tri[0],f*tri[1],f*tri[2],tint.darkened(.3))
				if j<bands-1 and (not burst or h>.3):m.rod(tri[0],tri[1],.045,"8d8c82",1.,3)
				if j<bands-1:m.rod(tri[1],tri[2],.045,"8d8c82",1.,3)
	if not burst:
		m.solid(Vector3(0,high+r*.93,0),Vector3(.5,.4,.5),RED,.7,Vector3.ZERO,8)
		m.box(Vector3(0,1.1,foot+.1),Vector3(1.4,2.,.3),TEAL)
		return
	# The antenna, its shards around it.
	m.solid(Vector3(0,.7,-1.6),Vector3(2.2,1.2,2.2),DARK,.8,Vector3.ZERO,10)
	var old=P.turn(m,Vector3(0,2.,-1.6),Vector3(-.5,.35,0))
	plate(m,r*.38,.14,3)
	m.frame=old
	b.wall(Own.off(p,yaw,0,-1.6),yaw,Vector2(1.1,1.1))
	for k in 12:
		var a=.35+k*.21
		var q=Own.off(p,yaw,cos(a)*(r+.6+(k%3)*.8),sin(a)*(r+.4+(k%4)*.7))
		if b.area.road_gap(q)>.3:Own.at(b,q,k*1.3).solid(Vector3(0,.08+.1*(k%2),0),Vector3(1.6,.06,1.5),PALE[k%3],1.,Vector3(.16*(k%3),0,.1),3)
	Own.light(b,"glow",Own.off(p,yaw,0,.6),0.,["d6e6ff",2.4,4.8])

# ---- balloon ----------------------------------------------------------------------
# The watch balloon sank on its cable and lies half empty on the heath.
static func aerostat(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var n=13
	var m=9
	var skin=func(i,j):
		var u=i/float(n)*2.-1.
		var full=sqrt(maxf(0.,1.-pow(absf(u),2.3)))
		var a=j/float(m)*PI
		var sag=1.-.42*smoothstep(-.2,.9,u)+.1*sin(i*2.1+j)
		return Vector3(u*11.,sin(a)*4.4*full*sag,-cos(a)*4.2*full*(1.+.1*sin(i*1.7+j*2.)))
	for i in n:
		for j in m:
			var tint=Color("b9b8ae" if (i/2)%2 else "a8a79c").darkened(.07*Own.hash_(i,j))
			if i in [4,5]:tint=Color("8f5a48")
			if i==9 and j in [2,3]:
				tint=Color("4d4c48")
			Own.quad(g,skin.call(i,j+1),skin.call(i+1,j+1),skin.call(i+1,j),skin.call(i,j),tint)
	for v in [[9.6,2.,-1.6,.5],[9.4,1.2,1.9,-1.1],[10.2,.4,.2,1.4]]:g.solid(Vector3(v[0],v[1],v[2]),Vector3(3.4,.16,2.6),"8f5a48",.6,Vector3(v[3],.3,.2),4)
	for x in [-6.,-2.,2.,6.]:
		var k=int(x)
		for s in [-1,1]:g.rod(Vector3(x,1.2,s*3.9),Vector3(x+.6,.05,s*(5.8+.4*sin(k))),.025,"c9c0a0",1.,3)
	# Its camera ball rolled out from under it.
	g.solid(Vector3(-3.2,.6,4.9),Vector3(1.4,1.2,1.4),DARK,.8,Vector3(.3,0,.2),10)
	g.solid(Vector3(-3.2,.7,5.5),Vector3(.6,.6,.4),"54757a",.8,Vector3(1.3,0,0),9)
	for v in [[-6.4,3.,2.2],[-1.4,4.,3.6],[4.6,3.4,2.8],[9.,1.6,1.6]]:b.wall(Own.off(p,yaw,v[0],0),yaw,Vector2(v[1]*.85,v[2]))
	# Winch lorry's cable leads to it over the ground.
	for k in 9:g.rod(Vector3(-8.+k*.8,.05,5.+1.2*sin(k*.9)),Vector3(-7.2+k*.8,.05,5.+1.2*sin((k+1)*.9)),.04,"2c2c2b",1.,4)

# ---- halls -------------------------------------------------------------------------
# Operations room: rows of desks before a wall of screens, two still lit.
static func control(b,p,yaw):
	var half=Vector2(13.,7.)
	M.block(b,p,yaw,half,1,"office",func(_b,_r,_q,_y,_h):
		var wall=Own.at(b,Own.off(p,yaw,0,-half.y+.45),yaw)
		for i in 9:
			var h=Own.hash_(i,3.)
			var x=(i-4)*2.3
			if i in [2,7]:continue
			wall.box(Vector3(x,1.75,0),Vector3(2.16,1.5,.12),DARK)
			wall.box(Vector3(x,1.75,.08),Vector3(2.,1.34,.04),"6fa79c" if i in [3,5] else ("3a5457" if h>.4 else "202a2c"))
			if i in [3,5]:
				for k in 5:wall.box(Vector3(x-.7+k*.35,1.5+.4*absf(sin(k*2.+i)),.11),Vector3(.06,.5*absf(sin(k*1.3+i))+.1,.02),"d3e6d2")
			if i==6:wall.box(Vector3(x+.1,1.7,.12),Vector3(1.1,.9,.03),"1a1c1c",Vector3(0,0,.4))
		for row in 3:
			for i in 7:
				if i==3 or (i*3+row)%8==5:continue
				var q=Own.off(p,yaw,(i-3)*3.2,-3.4+row*2.7)
				if not b.open(q,[1.3,.45],yaw,.2):continue
				Own.lay(b,"desk %d"%((i+row)%3),func(g):console(g,(i+row)%3),q,yaw)
				b.low(q,yaw,Vector2(1.35,.42))
		)
	Own.light(b,"glow",Own.off(p,yaw,-2.,-4.),yaw,["8fd8c8",3.4,5.])
	Own.light(b,"glow",Own.off(p,yaw,7.,1.),yaw,["8fd8c8",1.8,4.4])

static func console(g,n):
	g.box(Vector3(0,.4,0),Vector3(2.6,.8,.7),"5b625f")
	g.box(Vector3(0,.82,.06),Vector3(2.7,.06,.86),"8b8c82")
	for i in 3:
		if (i+n)%4==3:continue
		g.box(Vector3((i-1)*.86,1.12,-.16),Vector3(.74,.5,.08),DARK,Vector3(-.12,.1*(i-1),0))
		g.box(Vector3((i-1)*.86,1.12,-.11),Vector3(.64,.4,.03),["54857d","2a3a3c","233032"][(i+n)%3],Vector3(-.12,.1*(i-1),0))
	g.box(Vector3(.2,.87,.24),Vector3(.7,.03,.22),"b9b8ac")
	g.solid(Vector3(-.3+.3*n,.34,1.),Vector3(.6,.12,.6),"3f4a4c",.9,Vector3(0,n,0),6)
	g.box(Vector3(-.3+.3*n,.7,1.26),Vector3(.56,.6,.1),"3f4a4c",Vector3(.14,.2*n,0))
	g.rod(Vector3(-.3+.3*n,0,1.),Vector3(-.3+.3*n,.3,1.),.06,DARK,1.,5)
	if n:g.box(Vector3(-1.,.88,.1),Vector3(.3,.02,.4),"d3cfc1",Vector3(0,.4,0))

# Diesel hall. Four sets, the last one burnt out.
static func power(b,p,yaw):
	var half=Vector2(15.,7.6)
	Own.steel_hall(b,p,yaw,half,["7f8a86","738079","4d5956","807e76",AMBER],func(_b,_p,_y,_h):
		for i in 4:
			var q=Own.off(p,yaw,(i-1.5)*7.2,-3.)
			var bad=i==3
			Own.lay(b,"diesel %s"%bad,func(g):diesel(g,bad),q,yaw+PI*.5)
			b.wall(q,yaw,Vector2(1.15,2.9))
		for i in 6:
			var q=Own.off(p,yaw,(i-2.5)*4.4+.6,5.9)
			if absf(q.x-p.x)<1. or not b.open(q,[1.,.45],yaw,.1):continue
			Own.lay(b,"switch",func(g):cabinet(g),q,yaw+PI)
			b.low(q,yaw,Vector2(1.,.4))
		,5.2,[.2,.5,.8])
	M.words(b,Own.off(p,yaw,-10.,9.4),yaw,"POWER",AMBER,1.5)
	for x in [-9.,2.]:Own.light(b,"glow",Own.off(p,yaw,x,.8),yaw,["ffd493",2.8,5.])
	Own.light(b,"embers",Own.off(p,yaw,10.8,.6))

static func diesel(g,burnt):
	var coat="3b3430" if burnt else "5f7f6c"
	g.box(Vector3(0,.2,0),Vector3(5.8,.4,2.),"6b675e")
	P.hazard(g,Vector3(0,.2,1.02),5.6,.2,14)
	g.solid(Vector3(-1.,1.1,0),Vector3(3.2,1.4,1.4),coat,.94,Vector3.ZERO,4)
	for i in 6:
		for s in [-1,1]:g.solid(Vector3(-2.2+i*.5,2.,s*.36),Vector3(.38,.5,.42),"8b8c82" if not burnt else "2f2a28",.85,Vector3(s*.35,0,0),6)
	g.rod(Vector3(-2.4,2.3,0),Vector3(.6,2.3,0),.16,"7a4a34",1.,8)
	P.tube(g,[Vector3(.4,2.3,0),Vector3(.9,2.7,0),Vector3(.9,5.,-.3)],.2,"7a4a34",8)
	g.rod(Vector3(.8,1.1,0),Vector3(2.5,1.1,0),.68,"77807d" if not burnt else "3f3a36",1.,14)
	for k in 4:g.rod(Vector3(1.+k*.42,1.1,0),Vector3(1.08+k*.42,1.1,0),.74,"5b625f",1.,14)
	g.box(Vector3(1.7,1.95,0),Vector3(1.,.5,.8),AMBER if not burnt else "4a4038")
	g.box(Vector3(-2.8,1.2,0),Vector3(.3,1.5,1.5),DARK)
	if burnt:
		for k in 6:g.solid(Vector3(sin(k*2.)*2.4,.02,1.2+.3*cos(k)),Vector3(1.8,.03,1.2),"2a2625",.8,Vector3(0,k,0),8)

static func cabinet(g):
	g.box(Vector3(0,.95,0),Vector3(1.9,1.9,.6),"8c9188")
	for s in [-1,1]:
		g.box(Vector3(s*.47,1.,.31),Vector3(.86,1.7,.04),"9aa096")
		g.box(Vector3(s*.47,1.45,.34),Vector3(.5,.3,.03),"2a3a3c")
		g.solid(Vector3(s*.47,1.1,.35),Vector3(.12,.05,.12),RED if s>0 else "4f8a62",1.,Vector3(PI*.5,0,0),7)

# Bank of coolers for the hall.
static func fans(b,p,yaw):
	var g=Own.at(b,p,yaw)
	for i in 4:
		var x=(i-1.5)*2.9
		g.box(Vector3(x,1.4,0),Vector3(2.7,1.1,2.6),"8d938c")
		for s in [-1,1]:
			for z in [-1.,1.]:g.box(Vector3(x+s*1.2,.45,z),Vector3(.14,.9,.14),DARK)
			for k in 6:g.box(Vector3(x-1.1+k*.44,1.4,s*1.32),Vector3(.3,.9,.04),"6d746e")
		g.rod(Vector3(x,1.95,0),Vector3(x,2.3,0),1.1,"a3a89f",1.,14)
		g.solid(Vector3(x,2.31,0),Vector3(1.9,.04,1.9),"262b2b",1.,Vector3.ZERO,14)
		for k in 4:g.box(Vector3(x,2.35,0),Vector3(1.8,.05,.2),"7d8480",Vector3(.2,k*PI*.25+i,0))
	b.wall(p,yaw,Vector2(5.8,1.35))

# Concrete relay tower with drum aerials, the sign of the place.
static func relay(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(0,.25,0),Vector3(6.,.5,6.),Own.CONC[1])
	for k in 6:g.box(Vector3(0,.5+k*1.7+.85,0),Vector3(3.2-.12*k,1.68,3.2-.12*k),Color(Own.CONC[k%3]).darkened(.03*(k%2)))
	for y in [6.4,9.6]:g.box(Vector3(0,y,0),Vector3(5.2,.3,5.2),Own.CONC[2])
	P.grime(g,Vector3(-1.4,6.2,1.62),Vector3(1.4,6.2,1.62),3.,8,"6a675e")
	var m=Own.at(b,p,yaw)
	m.box(Vector3(0,1.6,1.66),Vector3(1.2,2.2,.1),TEAL)
	for y in [6.6,9.8]:
		for s in [-1,1]:
			m.rod(Vector3(s*2.5,y+.8,-2.5),Vector3(s*2.5,y+.8,2.5),.04,AMBER,1.,4)
			m.rod(Vector3(-2.5,y+.8,s*2.5),Vector3(2.5,y+.8,s*2.5),.04,AMBER,1.,4)
			for z in [-2.5,0.,2.5]:m.rod(Vector3(s*2.5,y,z),Vector3(s*2.5,y+.8,z),.035,AMBER,1.,4)
	for v in [[-1.2,7.6,2.3,0.,.95],[1.1,7.8,2.3,.3,.8],[2.3,8.,-.4,1.4,1.],[-2.3,7.6,.2,-1.5,.9],[0.,10.8,2.1,.2,.9]]:
		var d=Vector3(sin(v[3]),0,cos(v[3]))
		m.rod(Vector3(v[0],v[1],v[2]),Vector3(v[0],v[1],v[2])+d*.5,v[4],WHITE,.92,14)
		m.rod(Vector3(v[0],v[1],v[2])+d*.5,Vector3(v[0],v[1],v[2])+d*.54,v[4]*.94,"8f8d80",.98,14)
	P.truss(m,Vector3(0,10.6,0),Vector3(0,14.4,0),1.,4,RED,.06,.3)
	b.wall(p,yaw,Vector2(2.9,2.9))
	Own.light(b,"flood",Own.off(p,yaw,0,3.3),yaw)

static func tank(b,p,_yaw,torn=false,no=0):Dawn.tank(b,p,torn,no)

# Where they burnt the files: a pit of grates, drums and paper all around.
static func burn(b,p,yaw):
	var g=Own.earth(b,p,yaw)
	g.solid(Vector3(0,.02,0),Vector3(6.4,.03,5.4),"2f2a28",.9,Vector3.ZERO,12)
	for k in 7:g.solid(Vector3(sin(k*2.3)*1.2,.2+.08*(k%3),cos(k*1.7)*.8),Vector3(1.3,.4,1.),["3a3430","5a5248","b9b29c"][k%3],.6,Vector3(.1,k,.1),6)
	for k in 26:
		var a=k*2.4
		var d=.8+.17*k
		g.box(Vector3(cos(a)*d,.03+.002*k,sin(a)*d*.85),Vector3(.3,.015,.22),["cfc9b6","b9b29c","6b5f50"][k%3],Vector3(0,k*1.1,0))
	var m=Own.at(b,p,yaw)
	for v in [[-2.,-.9],[2.,.6]]:
		m.solid(Vector3(v[0],.6,v[1]),Vector3(.95,1.2,.95),"7a4a34",1.,Vector3.ZERO,12)
		m.solid(Vector3(v[0],1.18,v[1]),Vector3(.8,.1,.8),"2a2625",1.,Vector3.ZERO,12)
	b.low(p,yaw,Vector2(1.3,.9))
	Own.light(b,"embers",p)

static func barrack(b,p,yaw,sign="",floors=2,long=7.6):Kit.tall(b,p,yaw,Vector2(long,3.2),floors,sign)
static func post(b,p,yaw):Fort.post(b,p,yaw)

# Outcrops between the districts, taller at the back of the picture.
static func rocks(b,points,h=2.4):
	for v in M.along(points,2.6):
		var p=v[0]
		if b.area.road_gap(p)<1.9 or not b.open(p,[1.2,.9],v[1],.1,true):continue
		Own.crag(b,p,v[1],v[3],h*(.7+.6*Own.hash_(p.x,p.y)),int(absf(p.x*2.+p.y)))
		b.wall(p,v[1],Vector2(v[3]*.62,1.05))
