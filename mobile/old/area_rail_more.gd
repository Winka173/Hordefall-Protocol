extends RefCounted
# Set pieces of the outer districts of Line Nine: the box terminal with its
# travelling crane, the yard of wrapped new cars, the traction substation and the
# parcel centre that burst its doors.
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Fill=preload("res://old/area_fill_parts.gd")
const Reactor=preload("res://old/area_reactor_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Yards=preload("res://old/area_fill_yards.gd")
const Town=preload("res://old/area_fill_town.gd")
const Kit=preload("res://old/area_modern.gd")
const YELLOW="b98f35"
const FILM=["c9c8bf","d3d0c5","bfc3c0","cdc5b4"]
const BOXES=["8c4a33","3f6a78","b1833c","4f6a50","6a5a45","7a4636","5b6f74"]

static func at(b,p,yaw=0.,y=0.):return Pine.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func room(b,p,yaw,x,z,margin,what):return Fill.room(b,p,yaw,x,z,margin,what)
static func light(b,kind,p,yaw=0.):b.arena.fixtures.append([kind,p,yaw,null])

# ---- box terminal --------------------------------------------------------------
# Portal crane over two tracks and a truck lane, thirteen metres to the girder. The
# box on its ropes swung open.
static func portal(b,p,yaw):
	for s in [-1,1]:
		for x in [-3.6,3.6]:
			var q=off(p,yaw,x,s*11.)
			if not b.open(q,[.9,.6],yaw,.0,true):b.missed.append(["crane leg",q.round()])
			var g=at(b,q,yaw)
			g.box(Vector3(0,.55,0),Vector3(2.,.7,.8),"3b3f3e")
			for k in 2:g.rod(Vector3(k-.5,.4,-.3),Vector3(k-.5,.4,.3),.38,"5d5b56",1.,10)
			g.box(Vector3(-x*.12,6.6,0),Vector3(.7,11.6,.7),YELLOW,Vector3(0,0,signf(x)*.07))
			for k in 3:g.box(Vector3(-x*.03*k,2.+k*.7,.37),Vector3(.72,.3,.03),"3a3732")
			P.hazard(g,Vector3(0,.55,.42*s),1.9,.3,7)
			b.wall(q,yaw,Vector2(1.,.45))
		var g=at(b,off(p,yaw,0,s*11.),yaw)
		g.box(Vector3(0,4.6,0),Vector3(6.6,.5,.5),YELLOW)
		g.rod(Vector3(-3.,1.,0),Vector3(3.,4.4,0),.12,YELLOW,1.,6)
		g.box(Vector3(0,12.3,0),Vector3(6.4,.8,.8),YELLOW)
		P.ladder(g,Vector3(3.9,.8,.5*s),Vector3(3.2,12.,.5*s),.5,18)
	var g=at(b,p,yaw)
	for x in [-1.8,1.8]:
		g.box(Vector3(x,13.,0),Vector3(.7,1.5,30.),YELLOW)
		g.box(Vector3(x,13.,0),Vector3(.74,.3,30.02),"8f6c2a")
		for k in 12:g.box(Vector3(x+.36*signf(x),13.,k*2.5-13.7),Vector3(.04,1.4,.1),"8f6c2a")
		g.rod(Vector3(x*1.5,14.6,-15.),Vector3(x*1.5,14.6,15.),.04,"7f837a",1.,4)
	for z in [-15.,15.]:g.box(Vector3(0,13.,z),Vector3(4.,1.2,.5),YELLOW)
	g.box(Vector3(0,14.2,3.4),Vector3(4.,1.,3.),"6f7672")
	g.box(Vector3(2.9,11.6,3.4),Vector3(1.5,1.8,1.7),"c9c1aa")
	g.box(Vector3(2.9,11.7,4.27),Vector3(1.3,1.,.05),"2b3a3f")
	for s in [-1,1]:
		for t in [-1,1]:g.rod(Vector3(s*.9,13.4,3.4+t*.7),Vector3(s*2.2,7.7,3.4+t*.9),.035,"232226",1.,3)
	g.box(Vector3(0,7.5,3.4),Vector3(5.6,.3,.5),YELLOW)
	for s in [-1,1]:g.box(Vector3(s*2.7,7.4,3.4),Vector3(.3,.3,2.3),YELLOW)
	# The box itself, floor gone, hanging a little askew.
	g=wood(b,p,yaw)
	var t=Vector3(.05,0,.09)
	g.box(Vector3(0,6.1,3.4),Vector3(6.,2.4,2.4),"3f6a78",t)
	for k in 14:
		for s in [-1,1]:g.box(Vector3(k*.42-2.75,6.1+.09*(k*.42-2.75),3.4+s*1.22),Vector3(.12,2.2,.06),"365c69",t)
	g.box(Vector3(3.5,6.3,4.9),Vector3(.08,2.3,1.2),"365c69",Vector3(0,.5,.09))
	light(b,"flood",off(p,yaw,-3.6,11.8),yaw)
	light(b,"flood",off(p,yaw,3.6,-10.),yaw)

# What fell out of it: cartons in a drift with the wrapping blown about.
static func drift(b,p,r,n,wall=true):
	var g=wood(b,p)
	for k in n:
		var a=k*2.4
		var d=r*sqrt((k+.5)/n)
		var h=maxf(0.,(1.-d/r)*1.1)
		var s=Vector3(.55+.35*absf(sin(k*1.7)),.4+.25*absf(cos(k*2.3)),.45+.3*absf(sin(k*3.1)))
		g.box(Vector3(cos(a)*d,h+s.y*.5-.05,sin(a)*d*.8),s,["a98a5f","9a7b52","b79a6d","8a6d49"][k%4],Vector3(.25*sin(k*2.)*float(d<r*.8),k*1.3,.2*cos(k)*float(d<r*.8)))
		if k%3==0:g.box(Vector3(cos(a)*d,h+s.y-.03,sin(a)*d*.8),Vector3(s.x+.02,.02,.08),"c9b98a",Vector3(.25*sin(k*2.)*float(d<r*.8),k*1.3,.2*cos(k)*float(d<r*.8)))
	for k in int(n*.3):
		var a=k*1.9+.7
		g.box(Vector3(cos(a)*r*(1.1+.3*sin(k)),.02,sin(a)*r*(.95+.3*cos(k))),Vector3(.5,.015,.36),"d3cdbb" if k%2 else "a98a5f",Vector3(0,k,0))
	if wall and r>1.4:b.low(p,0.,Vector2(r*.6,r*.5))

# Box carrier on four man-high wheels, arm up.
static func stacker(b,p,yaw):
	if not room(b,p,yaw,3.4,1.9,.1,"stacker"):return
	var g=at(b,p,yaw)
	var c="a5603f"
	g.box(Vector3(-.4,1.6,0),Vector3(5.6,1.1,2.),c)
	g.box(Vector3(-2.7,2.,0),Vector3(1.2,1.5,2.6),"4b4a47")
	for v in [[1.8,.95],[-2.1,.75]]:
		for s in [-1,1]:Town.tyre(g,Vector3(v[0],v[1],s*1.4),v[1],.7,"c9b98a")
	g.box(Vector3(-.5,2.9,.3),Vector3(1.4,1.5,1.4),"3b3f3e")
	g.box(Vector3(.22,3.,.3),Vector3(.05,1.2,1.2),"5f7a82")
	g.box(Vector3(.6,4.2,-.5),Vector3(7.4,.6,.6),c,Vector3(0,0,.42))
	g.box(Vector3(3.2,5.4,-.5),Vector3(2.4,.44,.44),"8b8d84",Vector3(0,0,.42))
	g.rod(Vector3(1.,2.1,-.5),Vector3(2.2,4.6,-.5),.14,P.CHROME,1.,7)
	g.box(Vector3(4.3,5.3,-.5),Vector3(.5,.4,5.4),YELLOW)
	for s in [-1,1]:g.box(Vector3(4.3,4.9,-.5+s*2.6),Vector3(.3,.7,.3),YELLOW)
	P.hazard(g,Vector3(-3.32,1.9,0),.06,.5,1)
	b.wall(p,yaw,Vector2(3.1,1.8))

# Stacked boxes, up to three high. Doors of the end one stand open.
static func pile(b,p,yaw,n,high):
	if not room(b,p,yaw,3.05,1.25,.02,"boxes"):return
	for j in high:
		var g=wood(b,off(p,yaw,.1*sin(n+j*2.),.05*cos(n*2.+j)),yaw+.02*sin(n*3.+j),j*2.55)
		var c=Color(BOXES[(n*3+j*2)%7])
		g.box(Vector3(0,1.3,0),Vector3(6.,2.4,2.36),c)
		for k in 13:
			for s in [-1,1]:g.box(Vector3(k*.46-2.76,1.3,s*1.2),Vector3(.16,2.2,.05),c.darkened(.12))
		for s in [-1,1]:
			for t in [-1,1]:g.box(Vector3(s*2.95,1.3,t*1.15),Vector3(.14,2.55,.14),c.darkened(.25))
		g.box(Vector3(.3,1.7,1.24),Vector3(1.6,.4,.02),"cfc6ac" if (n+j)%2 else c.lightened(.2))
		P.flakes(g,Vector3(0,2.52,0),Vector2(5.4,2.),7,P.RUST,Vector3.ZERO,.3)
		for k in 3:g.box(Vector3(3.04,1.3,k*.7-.7),Vector3(.04,2.2,.05),"8b8d84")
	b.wall(p,yaw,Vector2(3.,1.2))

# ---- new cars in white film ---------------------------------------------------------
static func wrapped(g,n):
	var c=Color(FILM[n%4])
	g.solid(Vector3(0,.55,0),Vector3(1.9,.7,4.4),c,.92,Vector3.ZERO,4)
	g.box(Vector3(0,.62,0),Vector3(1.84,.66,4.36),c)
	g.solid(Vector3(0,1.22,-.2),Vector3(1.76,.6,2.5),c.lightened(.04),.74,Vector3(0,PI*.25,0) if false else Vector3.ZERO,4)
	g.box(Vector3(0,1.16,-.2),Vector3(1.6,.52,2.),c.darkened(.04))
	for s in [-1,1]:
		for z in [-1.4,1.4]:g.rod(Vector3(s*.72,.34,z),Vector3(s*.96,.34,z),.34,"33302e",1.,10)
	# Tape, a delivery note, and a flap that came loose.
	for z in [-1.7,-.2,1.5]:g.box(Vector3(0,.99 if absf(z)>1. else 1.5,z),Vector3(1.86 if absf(z)>1. else 1.3,.02,.09),"8fa2a4")
	g.box(Vector3(.3,1.0,1.75),Vector3(.36,.02,.5),"b98f35" if n%3 else "9a4a3a")
	if n%4==1:
		g.box(Vector3(-1.1,.5,.7),Vector3(.5,.02,1.6),c.lightened(.05),Vector3(0,.2,.9))
		g.box(Vector3(-.93,.7,.4),Vector3(.03,.5,1.8),["7a4438","4f6b72","a08a5c"][n%3])
static func cars(b,p,yaw,cols,rows,skip):
	for j in rows:
		for i in cols:
			var k=i*7+j*3+cols
			if k%skip==2:continue
			var q=off(p,yaw,(i-(cols-1)*.5)*2.75,(j-(rows-1)*.5)*5.4)
			if not b.open(q,[1.,2.3],yaw,.0) or b.area.road_gap(q)<2.8 or not b.area.inside(q):continue
			var spin=yaw+(.35 if k%11==5 else .02*sin(k))
			if k%13==6:
				b.arena.car(q,spin,["7a4438","5b7378","a08a5c"][k%3])
				continue
			Fill.lay(b,"wrapped %d"%(k%4),func(g):wrapped(g,k%4),q,spin,"shells")
			b.wall(q,spin,Vector2(.95,2.2))
	Yards.bays(b,off(p,yaw,-cols*1.375,0),yaw,cols,2.75,5.,"c9bf9f",99)

# Two-deck wagon for cars, ramp down at one end.
static func transporter(b,p,yaw,ramp):
	if not room(b,p,yaw,7.2,1.4,.0,"transporter"):return
	var g=at(b,p,yaw)
	for y in [1.,2.95]:
		g.box(Vector3(0,y,0),Vector3(14.,.16,2.5),"6b6f6a" if y<2. else "5f6460")
		for s in [-1,1]:g.box(Vector3(0,y+.2,s*1.28),Vector3(14.,.36,.06),"8a4a36")
	for k in 8:
		for s in [-1,1]:g.box(Vector3(k*1.94-6.8,2.,s*1.28),Vector3(.14,2.,.1),"8a4a36")
	for x in [-5.4,-4.2,4.2,5.4]:
		for s in [-1,1]:Town.tyre(g,Vector3(x,.45,s*.75),.45,.14)
	b.wall(p,yaw,Vector2(7.,1.3))
	for v in [[-4.6,3.05,0],[0.,3.05,1],[4.6,3.05,2],[-2.4,1.1,3]]:
		b.shells.at(Vector3.ZERO)
		var q=off(p,yaw,v[0],0)
		wrapped(wood(b,q,yaw+PI*.5,v[1]-.02),v[2])
	if ramp and b.open(off(p,yaw,9.4,0),[2.,1.3],yaw,.0,true):
		g=at(b,p,yaw)
		for s in [-1,1]:g.box(Vector3(9.1,.55,s*.7),Vector3(4.4,.1,.6),"8b8d84",Vector3(0,0,-.24))
		b.low(off(p,yaw,8.7,0),yaw,Vector2(1.6,1.1))

# ---- substation --------------------------------------------------------------------------
# Steel portal with strings of insulators and the bars they carry.
static func busbar(b,a,c,n):
	var mid=(a+c)*.5
	var yaw=-(c-a).angle()
	var half=a.distance_to(c)*.5
	for s in [-1,1]:
		var q=off(mid,yaw,s*half,0)
		if not b.open(q,[.5,.5],yaw,.0,true):continue
		var g=at(b,q,yaw)
		g.box(Vector3(0,.2,0),Vector3(1.2,.4,1.2),"8b877d")
		P.truss(g,Vector3(0,.3,0),Vector3(0,7.4,0),.6,8,"8b9189",.05)
		b.wall(q,yaw,Vector2(.5,.5))
	var g=at(b,mid,yaw)
	P.truss(g,Vector3(-half,7.4,0),Vector3(half,7.4,0),.7,int(half),"8b9189",.05)
	for k in n:
		var x=(k+.5)*half*2./n-half
		for j in 6:g.solid(Vector3(x,7.-j*.22,0),Vector3(.36,.1,.36),"7b5140" if j%2 else "9a6a52",.7,Vector3.ZERO,8)
		g.solid(Vector3(x,5.7,0),Vector3(.2,.16,.2),P.CHROME,.8)

static func bars(b,a,c,sag=.7,y=5.7):
	var g=at(b,a)
	var pts=[]
	for k in 7:
		var t=k/6.
		pts.append(Vector3((c.x-a.x)*t,y-sag*sin(t*PI),(c.y-a.y)*t))
	P.tube(g,pts,.035,"4b4a47",4)

# A live arc that never went out. Glowing bolt and a cold lamp, one of each kind.
static func arc(b,p,y,h,lamp):
	var node=MeshInstance3D.new()
	var mesh=ImmediateMesh.new()
	var paint=StandardMaterial3D.new()
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color=Color(.62,.86,1.)*1.6
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,paint)
	for s in 3:
		var last=Vector3.ZERO
		for k in range(1,9):
			var v=Vector3(.34*sin(k*2.7+s*1.9),h*k/8.,.3*cos(k*3.3+s*2.3)) if k<8 else Vector3(0,h,0)
			for w in [Vector3(.035,0,0),Vector3(0,0,.035)]:
				for q in [last-w,v-w,v+w,last-w,v+w,last+w]:mesh.surface_add_vertex(q)
			last=v
	mesh.surface_end()
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.arena.add_child(node)
	node.position=Vector3(p.x,y,p.y)
	if lamp:
		var l=OmniLight3D.new()
		l.light_color=Color("8fc4e8")
		l.light_energy=2.6
		l.omni_range=13.
		b.arena.add_child(l)
		l.position=Vector3(p.x,y+h*.5,p.y)

static func breaker(b,p,yaw):
	if not b.open(p,[1.1,.6],yaw,.1):return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.1,0),Vector3(2.4,.2,1.4),"8b877d")
	for x in [-.8,0,.8]:
		g.rod(Vector3(x,.2,0),Vector3(x,1.2,0),.07,"8b9189",1.,6)
		for j in 5:g.solid(Vector3(x,1.3+j*.2,0),Vector3(.34,.1,.34),"7b5140" if j%2 else "9a6a52",.7,Vector3.ZERO,8)
		g.rod(Vector3(x,2.3,0),Vector3(x,2.6,.4),.05,P.CHROME,1.,5)
	g.box(Vector3(0,.75,.3),Vector3(.7,.9,.35),"6f7a74")
	P.trefoil(g,Vector3(0,.9,.49),.1)
	b.wall(p,yaw,Vector2(1.1,.5))

# Switch house: flat roof, air units, louvres and a warning band.
static func block(b,p,yaw,half,h,name,tint="8f8f88"):
	if not room(b,p,yaw,half.x,half.y,.1,"block"):return
	var g=Kit.cast(b,p,yaw)
	g.box(Vector3(0,h*.5,0),Vector3(half.x*2.,h,half.y*2.),tint)
	var n=int(half.x/1.1)
	for k in n+1:
		for s in [-1,1]:g.box(Vector3(k*half.x*2./n-half.x,h*.5,s*(half.y+.01)),Vector3(.05,h,.03),Color(tint).darkened(.25))
	g.box(Vector3(0,h+.06,0),Vector3(half.x*2.-.4,.1,half.y*2.-.4),"55534f")
	for s in [-1,1]:
		g.box(Vector3(0,h+.2,s*half.y),Vector3(half.x*2.+.2,.44,.24),Color(tint).lightened(.08))
		g.box(Vector3(s*half.x,h+.2,0),Vector3(.24,.44,half.y*2.),Color(tint).lightened(.08))
	g.box(Vector3(0,.5,half.y+.02),Vector3(half.x*2.,.5,.03),"b98f35")
	g=at(b,p,yaw)
	for k in 2:
		g.box(Vector3(half.x*(.45-.9*k),h+.6,-half.y*.3),Vector3(1.7,1.,1.4),"868a82")
		g.solid(Vector3(half.x*(.45-.9*k),h+1.13,-half.y*.3),Vector3(1.1,.06,1.1),"3b3e3c",1.,Vector3.ZERO,12)
	P.tube(g,[Vector3(-half.x*.45,h+.4,.2),Vector3(0,h+.4,.4),Vector3(half.x*.45,h+.4,.2)],.12,"9a9c94",7)
	for x in [-.55,.55]:g.box(Vector3(x*half.x,1.25,half.y+.04),Vector3(1.3,2.3,.06),"56625c")
	for k in 6:g.box(Vector3(0,1.6+k*.2,half.y+.05),Vector3(half.x*.6,.1,.05),"4f5753",Vector3(.4,0,0))
	b.wall(p,yaw,half)
	light(b,"flood",off(p,yaw,half.x*.5,half.y+.5),yaw)
	Town.text(b,name,Vector3(p.x,h-.35,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,half.y+.06),yaw,.0085,"2b2a28")

# ---- parcel centre --------------------------------------------------------------------------
# Belt on legs with parcels still riding it. Bodies pass where the belt was cut.
static func belt(b,a,c,y=1.05):
	var yaw=-(c-a).angle()
	var n=maxi(1,int(a.distance_to(c)/2.2))
	var way=(c-a)/n
	for k in n:
		var p=a+way*(k+.5)
		if not b.open(p,[way.length()*.5-.05,.55],yaw,.0):continue
		var g=at(b,p,yaw)
		var w=way.length()
		g.box(Vector3(0,y,0),Vector3(w,.1,.95),"33343a")
		for s in [-1,1]:
			g.box(Vector3(0,y+.05,s*.52),Vector3(w,.24,.08),"b98f35" if s>0 else "8f949a")
			g.rod(Vector3(-w*.4,0,s*.45),Vector3(-w*.4,y,s*.45),.05,"7f837a",1.,5)
		for j in 5:g.rod(Vector3((j-2)*w*.2,y-.1,-.46),Vector3((j-2)*w*.2,y-.1,.46),.06,"8f949a",1.,6)
		var e=wood(b,p,yaw)
		for j in 2:
			if (k*3+j)%5!=2:e.box(Vector3(j*1.-.5,y+.26,.12*sin(k*2.+j)),Vector3(.6,.4+.1*j,.5),["a98a5f","b79a6d","8a6d49"][(k+j)%3],Vector3(0,k+j,0))
		b.low(p,yaw,Vector2(w*.5,.5))

# Steel-panel hall with its roof peeled off, docks along the front (+z).
static func hub(b,p,yaw,half):
	b.own(p)
	var nx=int(half.x/1.5)
	var ny=int(half.y/1.5)
	for i in nx:
		for j in ny:
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			var g=earth(b,q,yaw)
			g.box(Vector3(0,.012,0),Vector3(half.x*2./nx-.04,.05,half.y*2./ny-.04),Color("8f9291").darkened(.03*((i*3+j)%4)))
			if j==ny/2:g.box(Vector3(0,.04,.9),Vector3(half.x*2./nx,.02,.12),"b98f35")
			if j==1 and i%3==1:g.box(Vector3(0,.04,0),Vector3(1.4,.02,1.4),"5b7f86")
	var tint=Color("7f8b8e")
	var docks=[]
	var n=int(half.x/2.2)
	for k in n:docks.append((k+.5)/n)
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,docks,tint,3.6,1.15)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.2,.55,.85],tint,4.4,1.5)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],tint,4.,1.6)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.4],tint,4.,1.6)
	for k in n:
		var x=(docks[k]*2.-1.)*half.x
		var g=at(b,off(p,yaw,x,half.y),yaw)
		for s in [-1,1]:g.box(Vector3(s*1.3,1.4,.1),Vector3(.3,2.8,.4),"2f3133")
		g.box(Vector3(0,2.9,.1),Vector3(2.9,.5,.5),"2f3133")
		g.box(Vector3(0,3.3,.3),Vector3(.8,.6,.04),"b98f35")
		g.box(Vector3(1.75,2.3,.3),Vector3(.18,.5,.12),"9a4a3a" if k%2 else "5f7f52")
	for i in range(1,int(half.x/4.)):
		var x=float(i)/int(half.x/4.)*half.x*2.-half.x
		var g=at(b,off(p,yaw,x,0),yaw)
		for z in [-half.y*.5,half.y*.45]:
			var q=off(p,yaw,x,z)
			if not b.open(q,[.2,.2],yaw,.0,true):continue
			g=at(b,q,yaw)
			g.box(Vector3(0,2.5,0),Vector3(.3,5.,.3),"b98f35")
			g.box(Vector3(0,.5,0),Vector3(.5,1.,.5),"3a3732")
			b.wall(q,yaw,Vector2(.25,.25))
		g=at(b,off(p,yaw,x,0),yaw)
		if i%2:P.truss(g,Vector3(0,5.1,-half.y),Vector3(0,5.1,half.y*.6),.7,9,"8f949a",.045)
	var g=wood(b,p,yaw)
	for k in 9:
		if k%4!=2:g.box(Vector3((k+.5)*half.x*2./9.-half.x,5.4,-half.y+1.3),Vector3(half.x*2./9.-.05,.1,2.5+.8*sin(k*2.)),["8f9a9c","7f8b8e"][k%2],Vector3(.08*sin(k),0,.06*sin(k*3.)))
	Town.text(b,"NINTH PARCEL",Vector3(p.x,5.,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,-half.y+.3),yaw,.018,"d8c48a")

# ---- all of it --------------------------------------------------------------------------------
static func furnish(b,plan):
	portal(b,Vector2(12,-113),.0)
	drift(b,Vector2(12.5,-108.6),2.4,46)
	for v in plan.BOXROWS:
		var yaw=deg_to_rad(v[2])
		for k in v[3]:
			if (k*5+int(absf(v[0])))%7==3:continue
			pile(b,off(Vector2(v[0],v[1]),yaw,(k-(v[3]-1)*.5)*6.5,0),yaw,k+int(absf(v[1])),1+(k*2+int(absf(v[0])))%3)
	stacker(b,Vector2(-35,-124),.1)
	stacker(b,Vector2(40,-128),2.9)
	for v in plan.LOTS:cars(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],v[4],v[5])
	for v in plan.TRANSPORTERS:transporter(b,plan.on(v[0],v[1]),plan.yaw_at(v[0]),v[2])
	# Substation: two portals, a row of transformers, arcs over the burst one.
	busbar(b,Vector2(139,-20),Vector2(157,-20),5)
	busbar(b,Vector2(139,-6),Vector2(157,-6),5)
	for k in 5:bars(b,Vector2(140.8+k*3.6,-20),Vector2(140.8+k*3.6,-6))
	for k in 4:Reactor.transformer(b,Vector2(141+k*4.7,-12.6),0.)
	for k in 4:breaker(b,Vector2(141+k*4.7,-16.8),0.)
	for k in 3:breaker(b,Vector2(142.+k*5.,-8.6),0.)
	arc(b,Vector2(145.7,-12.6),3.6,2.2,true)
	arc(b,Vector2(155.1,-12.8),3.5,2.,false)
	block(b,Vector2(148,-31),deg_to_rad(8),Vector2(6.,2.8),3.8,"FEEDER 9")
	block(b,Vector2(131,-22),deg_to_rad(84),Vector2(3.6,2.4),3.4,"RELAY ROOM","7d8a86")
	hub(b,Vector2(12,108),0.,Vector2(20,8.6))
	for v in plan.BELTS:belt(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	for v in plan.DRIFTS:drift(b,Vector2(v[0],v[1]),v[2],int(v[2]*20.))
	for v in plan.TRAILERS:Dawn.machine(b,v[3],Vector2(v[0],v[1]),deg_to_rad(v[2]),v[4],v[5])
	block(b,Vector2(-150,51),deg_to_rad(4),Vector2(5.6,3.),4.2,"AUTO LOGISTICS","8a9296")

static func finish(b,plan):
	for h in b.arena.get_meta("district").buildings:
		var kind=plan.YARDS.get(b.area.district(h[0]).name)
		if kind:Yards.house(b,h,kind)
	for v in plan.PAVED:Yards.slabs(b,v[0],deg_to_rad(v[1]),v[2])
	for v in plan.BAYS:Yards.bays(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],v[4],v[5])
	# Paint and iron in the floor where people and lorries used to go.
	for k in 4:Kit.hatch(b,Vector2(-5.8+k*9.2,118.6),0.,Vector2(1.3,1.))
	for v in [[-24.,40.9,14.,40.9],[-30.,28.4,-20.,27.4]]:Kit.tactile(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	for v in [[-4,-107,20,-107],[-150,44,-151,20],[-8,125,30,124]]:Kit.drain(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]))
	for v in [[-20,46],[8,45],[-10,-102],[30,-104],[-154,6],[-132,8],[20,123]]:
		if b.area.road_gap(Vector2(v[0],v[1]))>.8:Kit.manhole(b,Vector2(v[0],v[1]))
	for v in [[-17,-103,10],[28,-102,-6],[-122,8,80],[-156,4,90],[4,123,5]]:Kit.marks(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),6.)
	for v in plan.WALLS:Yards.boundary(b,v[0],v[1],v[2])
