extends RefCounted
# Shared fittings for the regional landmarks. Everything is appended to the
# caller's mesh, so a landmark stays one surface and breaks as one object.
const Geo=preload("res://old/geometry.gd")
const IRON="3d3b3a"
const CAST="6d6a64"
const RUST="7b4a30"
const CHROME="a9aaa2"
const RUBBER="26232a"
const BONE="d6c8a0"
const WARN="d9a13f"
const WOOD="80593a"
const PLANK="a77e57"
const STONE="8f887c"
const SOOT="2a2625"
const GLASS="3f5a5e"

# Moves the drawing frame and returns the old one. Restore it when done.
static func turn(g,p,euler=Vector3.ZERO):
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(euler),p)
	return old

static func tube(g,points,r,tint,sides=6):
	for i in points.size()-1:g.rod(points[i],points[i+1],r,tint,1.,sides)

static func ring(g,p,radius,r,tint,count=12,normal=Vector3.UP,from=0.,to=TAU,sides=5):
	var b=Basis(Quaternion(Vector3.UP,normal))
	var last=null
	for i in count+1:
		var a=lerpf(from,to,float(i)/count)
		var q=p+b*Vector3(cos(a),0,sin(a))*radius
		if last!=null:g.rod(last,q,r,tint,1.,sides)
		last=q

# Square lattice from a to b. Each bay carries one diagonal per face.
static func truss(g,a,b,width,bays,tint,r=.045,end=1.):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),a)
	var h=a.distance_to(b)
	var c=[Vector3(-1,0,-1),Vector3(1,0,-1),Vector3(1,0,1),Vector3(-1,0,1)]
	for i in 4:
		g.rod(c[i]*width*.5,c[i]*width*.5*end+Vector3.UP*h,r,tint,1.,4)
		for j in bays:
			var lo=float(j)/bays
			var hi=float(j+1)/bays
			var p=c[(i+j)%4]*width*.5*lerpf(1.,end,lo)+Vector3.UP*h*lo
			var q=c[(i+j+1)%4]*width*.5*lerpf(1.,end,hi)+Vector3.UP*h*hi
			g.rod(p,q,r*.62,tint,1.,4)
	g.frame=old

# Axle runs along local X.
static func wheel(g,p,r=.45,width=.3,hub=CAST,flat=0.):
	p.y-=flat*.5
	var a=Vector3(width*.5,0,0)
	g.rod(p-a,p+a,r,RUBBER,1.,14)
	g.rod(p-a*1.1,p+a*1.1,r*.6,hub,1.,10)
	g.rod(p-a*1.24,p+a*1.24,r*.24,IRON,1.,7)
	for s in [-1,1]:
		for i in 5:
			var d=Vector2.from_angle(i*TAU/5.)*r*.42
			g.box(p+Vector3(s*width*.56,d.x,d.y),Vector3(.03,.05,.05),IRON)

static func ladder(g,a,b,width,rungs,tint=CAST,side=Vector3.RIGHT):
	for s in [-1,1]:g.rod(a+side*s*width*.5,b+side*s*width*.5,.03,tint,1.,5)
	for i in rungs:
		var p=a.lerp(b,(i+.5)/rungs)
		g.rod(p-side*width*.5,p+side*width*.5,.022,tint,1.,4)

# Diagonal paint on the +Z face of a plate.
static func hazard(g,p,width,height,count,tint=WARN,back=IRON,tilt=Vector3.ZERO):
	var old=turn(g,p,tilt)
	g.box(Vector3.ZERO,Vector3(width,height,.03),back)
	for i in count:g.solid(Vector3((i+.5)/count*width-width*.5,0,.018),Vector3(width/count*.52,height*.98,.012),tint,1.,Vector3.ZERO,4,Vector3(width/count*.34,0,0))
	g.frame=old

static func bolts(g,p,radius,count,tint=CHROME,size=.05,normal=Vector3.UP):
	var b=Basis(Quaternion(Vector3.UP,normal))
	for i in count:
		var q=p+b*(Vector3(cos(i*TAU/count),0,sin(i*TAU/count))*radius)
		g.rod(q,q+normal*size*1.1,size,tint,.85,6)

# Flakes on a horizontal or tilted panel, always in the same place.
static func flakes(g,p,span,count,tint=RUST,tilt=Vector3.ZERO,size=.2):
	var old=turn(g,p,tilt)
	for i in count:
		var q=Vector3(sin(i*2.4+.7)*span.x*.46,.006,cos(i*3.7+span.x)*span.y*.46)
		scab(g,q,size*(1.2+1.5*absf(sin(i*1.9))),size*(.2+.3*absf(cos(i*2.7))),tint,i*2.1+span.x,.35*sin(i*4.3)+(PI*.5 if i%4==3 else 0.))
	g.frame=old

# One rust run or paint chip: a jagged sliver with a darker core, facing +Y.
static func scab(g,p,length,width,tint,n,yaw=0.):
	var edge=[]
	var core=[]
	var b=Basis(Vector3.UP,yaw)
	for i in 9:
		var a=i*TAU/9.
		var r=.68+.32*sin(i*2.7+n)*cos(i*1.3+n*2.)
		var v=Vector3(cos(a)*width*.5*(.6+.7*absf(sin(i*4.1+n))),0,sin(a)*length*.5*r)
		edge.append(g.frame*(p+b*v))
		core.append(g.frame*(p+b*(v*.52+Vector3(0,.004,-.06*length))))
	var mid=g.frame*(p+b*Vector3(0,.004,-.06*length))
	for i in 9:
		var j=(i+1)%9
		g.tri(edge[i],edge[j],core[j],Color(tint))
		g.tri(edge[i],core[j],core[i],Color(tint))
		g.tri(mid,core[i],core[j],Color(tint).darkened(.3))

static func sandbags(g,from,to,rows=3,tint="77705a"):
	# Lapped courses of sagging bags, with a few torn and leaking.
	var count=maxi(1,roundi(from.distance_to(to)/.47))
	var yaw=-Vector2(to.x-from.x,to.z-from.z).angle()
	for j in rows+1:
		for i in count-(j%2):
			if j==rows and (i*3+count)%4!=0:continue
			var p=from.lerp(to,(i+.5+.5*(j%2))/count)
			var n=i*5.+j*3.
			var c=Color(tint).lightened(.05*((i*3+j*2)%4)-.07)
			g.solid(p+Vector3(.04*sin(n),.08+.148*j-.012*sin(n*2.),.05*cos(n*1.7)),Vector3(.52+.05*sin(n),.18,.33),c,.76,Vector3(.06*sin(n),yaw+.13*sin(n*1.3),.07*cos(n*.7)),8,Vector3(0,0,.02))
			if (i+j)%5==2:g.box(p+Vector3(0,.1+.148*j,0),Vector3(.05,.13,.35),c.darkened(.3),Vector3(0,yaw,0))

static func crate(g,p,size,tint="626246",yaw=0.):
	var old=turn(g,p,Vector3(0,yaw,0))
	g.box(Vector3(0,size.y*.5,0),size,tint)
	for s in [-1,1]:
		g.box(Vector3(s*size.x*.34,size.y*.5,0),Vector3(size.x*.09,size.y+.03,size.z+.03),Color(tint).darkened(.35))
		g.box(Vector3(s*size.x*.51,size.y*.62,0),Vector3(.03,.045,size.z*.32),CAST)
	g.box(Vector3(0,size.y*.93,0),Vector3(size.x+.025,.03,size.z+.025),Color(tint).darkened(.25))
	g.box(Vector3(0,size.y*.48,size.z*.51),Vector3(size.x*.36,size.y*.24,.012),BONE)
	g.box(Vector3(0,size.y*.76,size.z*.525),Vector3(.1,.12,.03),CHROME)
	g.frame=old

static func grass(g,p,k=1.,dry=true):
	g.leaf(true)
	for j in 4:
		var d=Vector2.from_angle(j*2.4+p.x)*k
		g.solid(p+Vector3(d.x*.06,.17*k,d.y*.06),Vector3(.11,.36*k,.05),(["b3a765","8b8440","cdb577","676a35"] if dry else ["6d7a3d","57672f","8d9150","3f4f2a"])[j],0.,Vector3.ZERO,4,Vector3(d.x*.17,.08*sin(j+p.z),d.y*.18))
	g.leaf(false)

static func rock(g,p,size,tint="8a7f70",turned=0.):
	g.solid(p+Vector3(0,size.y*.42,0),Vector3(size.x,size.y,size.z),tint,.52,Vector3(.09*sin(turned*3.),turned,.1*cos(turned*2.)),6,Vector3(size.x*.07,0,-size.z*.06))
	g.solid(p+Vector3(size.x*.12,size.y*.68,0),Vector3(size.x*.55,size.y*.55,size.z*.6),Color(tint).lightened(.1),.4,Vector3(.1,turned+.7,.12),5)

# Low, stained ground sheet that ties loose props together.
static func stain(g,p,size,tint=SOOT,turned=0.):
	var n=size.x*3.1+turned*7.+p.x
	var count=46
	var rim=[]
	var top=[]
	for i in count:
		var a=i*TAU/count
		var r=.84+.1*sin(a*3.+n)+.09*sin(a*7.+n*2.)+.05*sin(i*4.7+n)+.045*sin(i*i*1.9+n)
		var v=Vector3(cos(a)*size.x*.5,0,sin(a)*size.y*.5)*r
		rim.append(g.frame*(p+Vector3(0,.004,0)+v))
		top.append(g.frame*(p+Vector3(0,.016,0)+v*(.8+.07*sin(i*3.1+n))))
	var mid=g.frame*(p+Vector3(0,.018,0))
	for i in count:
		var j=(i+1)%count
		g.tri(rim[i],rim[j],top[j],Color(tint).lerp(Color("6e6350"),.3+.12*sin(i*2.)))
		g.tri(rim[i],top[j],top[i],Color(tint).lerp(Color("6e6350"),.22))
		g.tri(mid,top[i],top[j],Color(tint))
	# Trodden blotches inside, loose clumps thrown past the edge.
	for i in 9:
		var a=i*2.4+n*1.3
		var k=.12+.24*absf(sin(i*2.1+n))
		scab(g,p+Vector3(cos(a)*size.x*k,.02+.001*i,sin(a)*size.y*k),.35+.12*size.x*absf(cos(i*1.3)),.2+.05*size.y,Color(tint).darkened(.09) if i%2 else Color(tint).lerp(Color("857a64"),.17),i,a*1.7)
	for i in 16:
		var a=i*2.4+n
		var q=p+Vector3(cos(a)*size.x*.5,.012,sin(a)*size.y*.5)*(.93+.17*absf(sin(i*3.3+n)))
		scab(g,Vector3(q.x,p.y+.01,q.z),.2+.2*absf(sin(i*1.7)),.24,Color(tint).lerp(Color("6e6350"),.3),i,a)

static func bag(g,p,tint,yaw=0.):
	var old=turn(g,p,Vector3(0,yaw,0))
	g.solid(Vector3(0,.19,0),Vector3(.36,.38,.25),tint,.82,Vector3(.2,0,.1))
	g.box(Vector3(0,.15,.14),Vector3(.24,.19,.07),Color(tint).darkened(.25))
	g.rod(Vector3(-.1,.36,0),Vector3(.1,.38,0),.018,RUBBER,1.,4)
	g.frame=old

static func suitcase(g,p,tint,tilt=Vector3.ZERO):
	var old=turn(g,p,tilt)
	g.solid(Vector3(0,.13,0),Vector3(.66,.24,.46),tint,.96)
	for s in [-1,1]:g.box(Vector3(s*.2,.13,0),Vector3(.05,.26,.48),Color(tint).darkened(.35))
	tube(g,[Vector3(-.1,.13,.23),Vector3(-.08,.15,.31),Vector3(.08,.15,.31),Vector3(.1,.13,.23)],.018,RUBBER,4)
	g.frame=old

# Biohazard mark on a +Z face: three open horns, a hub ring and a centre gap.
static func trefoil(g,p,r,tint=SOOT):
	for i in 3:
		var out=PI*.5+i*TAU/3.
		horn(g,p+Vector3(cos(out),sin(out),0)*r*.5,r*.43,out+.55,out+TAU-.55,r*.24,tint)
	horn(g,p+Vector3(0,0,.004),r*.4,0.,TAU,r*.1,tint,false)
	var disc=[]
	for i in 8:disc.append(g.frame*(p+Vector3(cos(i*TAU/8.),sin(i*TAU/8.),0)*r*.13+Vector3(0,0,.006)))
	for i in range(1,7):g.tri(disc[0],disc[i+1],disc[i],Color(WARN))

static func horn(g,p,r,from,to,width,tint,taper=true):
	var last=[]
	for i in 15:
		var t=i/14.
		var a=lerpf(from,to,t)
		var w=width*(sin(t*PI)*.85+.12 if taper else 1.)
		var d=Vector3(cos(a),sin(a),0)
		var pair=[g.frame*(p+d*(r-w*.5)),g.frame*(p+d*(r+w*.5))]
		if last:
			g.tri(last[0],pair[1],last[1],Color(tint))
			g.tri(last[0],pair[0],pair[1],Color(tint))
		last=pair

# Grime along a seam or joint: a row of small dark runs down the local -Y side.
static func grime(g,a,b,drop,count,tint="4a3b30"):
	var old=g.frame
	for i in count:
		var q=a.lerp(b,(i+.5+.3*sin(i*3.7))/count)
		g.frame=old*Transform3D(Basis.from_euler(Vector3(PI*.5,0,0)),q)
		scab(g,Vector3(0,0,drop*.35),drop*(.7+.5*absf(sin(i*2.3))),.07+.05*absf(cos(i*1.9)),tint,i*1.7)
	g.frame=old
