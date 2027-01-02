extends RefCounted
# Set pieces of Reactor Zero. `b` is the builder in area_build.gd. Local x runs
# to the right and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Props=preload("res://old/street_props.gd")
const Geo=preload("res://old/geometry.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const CONC=["8b8879","827f72","939081"]      # ground paint: reads as stone
const WALL=["a09c8d","98947f","a8a494"]      # house paint: reads as render
const RUST="7a4a34"
const STEEL="6f7672"
const TEAL="56706c"

static func at(b,p,yaw=0.,y=0.):return Parts.at(b,p,yaw,y)
static func shed(b,p,yaw=0.,y=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,y,p.y),yaw)
	return b.shells
static func earth(b,p,yaw=0.,y=0.):
	b.own(p)
	b.arena.stock.at(Vector3(p.x,y,p.y),yaw)
	return b.arena.stock
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func side(a):return atan2(cos(a),sin(a))      # yaw of a piece on a circle, z outwards

# ---- cooling towers --------------------------------------------------------
# Radius of the shell by height, both as shares.
static func waist(u):return lerpf(1.,.60,sin(minf(u/.76,1.)*PI*.5)) if u<.76 else lerpf(.60,.68,(u-.76)/.24)

# Hollow concrete tower on crossed legs, streaked by rain. Stands off the map.
static func cooler(b,p,r,h,n,torn=0.):
	var g=earth(b,p)
	var sides=30
	var rows=9
	var foot=2.4
	for k in 24:
		var a=k*TAU/24.
		var d=Vector3(cos(a),0,sin(a))
		for s in [-1,1]:
			var e=Vector3(cos(a+s*.13),0,sin(a+s*.13))
			g.rod(d*r*1.05,e*r*1.0+Vector3(0,foot,0),.24,CONC[k%3],1.,5)
	g.solid(Vector3(0,.3,0),Vector3(r*2.3,.6,r*2.3),"77746a",.97,Vector3.ZERO,24)
	g.solid(Vector3(0,1.5,0),Vector3(r*1.8,1.6,r*1.8),"25292b",1.,Vector3.ZERO,20)
	var last=[]
	for j in rows+1:
		var u=float(j)/rows
		var ring=[]
		for i in sides:
			var a=i*TAU/sides
			var y=foot+u*(h-foot)
			if j>=rows-1 and torn>0.:y-=torn*h*.13*maxf(0.,sin(a*2.+n)+.5*sin(a*5.+n))
			ring.append(Vector3(cos(a)*r*waist(u),y,sin(a)*r*waist(u)))
		if j:
			for i in sides:
				var c=Color("908c7e")
				var streak=sin(i*2.3+n)+.6*sin(i*5.1)
				if streak>.7:c=c.darkened(.16+.10*u)
				elif streak<-.9:c=c.lightened(.05)
				if (i+j*2)%2:c=c.darkened(.025)
				if j in [6,7]:c=Color("8a5a4a" if j==7 else "b0a994").darkened(.05*(i%3))
				var e=(i+1)%sides
				var t=g.frame
				g.tri(t*last[i],t*last[e],t*ring[e],c)
				g.tri(t*last[i],t*ring[e],t*ring[i],c)
				# The far inside shows over the near rim.
				if j>rows-3:
					g.tri(t*(last[i]*Vector3(.96,1,.96)),t*(ring[e]*Vector3(.96,1,.96)),t*(last[e]*Vector3(.96,1,.96)),"3d4241")
					g.tri(t*(last[i]*Vector3(.96,1,.96)),t*(ring[i]*Vector3(.96,1,.96)),t*(ring[e]*Vector3(.96,1,.96)),"3d4241")
		last=ring
	for i in sides:
		var e=(i+1)%sides
		var q=[last[i],last[e]]
		g.rod(q[0],q[1],.22,"a19d8e",1.,5)
	g.solid(Vector3(0,h*.74,0),Vector3(r*1.12,.05,r*1.12),"1c2022",1.,Vector3.ZERO,20)
	P.ladder(at(b,p),Vector3(.5,foot,r*.98),Vector3(.5,h*.72,r*.62),.6,24,RUST)

# The third tower came down. One walks between its legs and what is left standing.
static func stump(b,p,r,gaps):
	for k in 30:
		var a=k*TAU/30.
		var d=Vector2.from_angle(a)
		var open_=gaps.any(func(v):return absf(angle_difference(a,v))<.27)
		var q=p+d*r
		var yaw=side(a)
		if open_:
			if k%2:earth(b,q,yaw).solid(Vector3(.3,.02,0),Vector3(1.6,.12,1.2),CONC[k%3],.7,Vector3(0,k,0),7)
			continue
		var tall=lerpf(1.3,4.6,smoothstep(.35,-.6,d.y))*(.72+.28*sin(k*2.7)+.14*sin(k*5.))
		var w=TAU*r/30.
		var g=earth(b,q,yaw)
		for s in [-1,1]:g.rod(Vector3(0,0,.3),Vector3(s*w*.5,1.05,0),.17,CONC[k%3],1.,5)
		g.box(Vector3(0,1.05+tall*.5,-tall*.09),Vector3(w+.05,tall,.34),Color("8e8a7c").darkened(.05*(k%3)),Vector3(-.16,0,0))
		if k%2:g.box(Vector3(w*.2,1.1+tall,-tall*.17),Vector3(w*.5,.6,.32),"837f71",Vector3(-.16,0,.3*sin(k)))
		var m=at(b,q,yaw)
		for j in 3:m.rod(Vector3((j-1)*w*.3,1.+tall,-tall*.17),Vector3((j-1)*w*.36+.1,1.6+tall+.3*sin(k+j),-tall*.17-.25),.025,RUST,1.,3)
		b.wall(q,yaw,Vector2(w*.52,.42))
	# Plates of the shell lie where they fell, the basin holds water.
	for v in [[-4.6,-3.2,.5,3.6],[3.8,-4.6,-.4,3.2],[5.2,2.4,.9,2.6]]:
		var q=p+Vector2(v[0],v[1])*r/11.5
		var g=earth(b,q,v[2])
		for j in 4:g.box(Vector3((j-1.5)*v[3]*.42,.55+.22*sin(j*2.),.12*j*j*.3),Vector3(v[3]*.42,.3,2.2),Color("8e8a7c").darkened(.05*j),Vector3(.32,.1*(j-1.5),.12*(j-1.5)))
		for j in 5:g.solid(Vector3(sin(j*2.)*v[3]*.8,.14,cos(j*3.)*1.6),Vector3(.7,.36,.6),CONC[j%3],.5,Vector3(0,j,0),6)
		b.wall(q,v[2],Vector2(v[3]*.8,1.05))
	var g=earth(b,p)
	for k in 5:
		var q=Vector3(sin(k*2.4)*2.4,-.4+.004*k,1.5+cos(k*2.4)*2.)
		g.solid(q,Vector3(5.4,.05,4.4),["3e5a5a","45625f","38504f"][k%3],.9,Vector3(0,k*1.1,0),10)

# ---- the reactor -------------------------------------------------------------
# What is left of the containment: a thick ring, high at the back, four ways in
# and the ribs of the dome reaching over the open vessel.
static func containment(b,p,r,gaps):
	var n=40
	for k in n:
		var a=k*TAU/n
		var d=Vector2.from_angle(a)
		var q=p+d*r
		var yaw=side(a)
		var near=INF
		for v in gaps:near=minf(near,absf(angle_difference(a,v)))
		if near<.24:continue
		var tall=lerpf(1.15,5.4,smoothstep(.3,-.55,d.y))*(.80+.2*sin(k*1.9)+.1*sin(k*4.3))
		if near<.42:tall=minf(tall,1.7)
		var w=TAU*r/n
		var g=shed(b,q,yaw)
		g.box(Vector3(0,minf(tall,2.4)*.5,.16),Vector3(w+.12,minf(tall,2.4),.74),Color(WALL[k%3]).darkened(.04*(k%2)))
		var s=earth(b,q,yaw)
		if tall>2.4:s.box(Vector3(0,1.2+tall*.5,.16),Vector3(w+.12,tall-2.4,.74),Color(CONC[k%3]).lightened(.03))
		s.box(Vector3(0,.22,.3),Vector3(w+.1,.44,1.15),Color(CONC[1]).darkened(.12))
		s.box(Vector3(w*.2*sin(k*3.),tall+.12,.1),Vector3(w*.6,.36,.62),CONC[k%3],Vector3(.1,.2*sin(k),.2*sin(k*2.)))
		var m=at(b,q,yaw)
		m.box(Vector3(0,tall*.46,-.26),Vector3(w+.06,tall*.9,.1),"5d6f6b" if k%4 else "6d5a48")
		if k%2:for j in 3:m.rod(Vector3((j-1)*.4,tall,.1),Vector3((j-1)*.5,tall+.55+.25*sin(k+j*2.),.1-.3*(j%2)),.024,RUST,1.,3)
		if k%5==2 and tall<2.:P.hazard(m,Vector3(0,.95,.56),w*.8,.26,5)
		if tall>1.25:b.wall(q,yaw,Vector2(w*.54,.55))
		else:b.low(q,yaw,Vector2(w*.54,.55))
	for a in [-2.75,-2.25,-1.75,-1.25,-.75,-.3]:
		var d=Vector3(cos(a),0,sin(a))
		var m=at(b,p)
		var reach=.62+.2*sin(a*5.)
		var last=d*r+Vector3(0,4.2,0)
		for j in range(1,6):
			var u=j/5.*reach
			var next=d*r*cos(u*PI*.5)+Vector3(0,4.2+4.6*sin(u*PI*.5),0)
			m.rod(last,next,.15,RUST if j%2 else "6a4a3c",1.,6)
			last=next
	for u in [.2,.42]:
		var last=null
		for k in 13:
			var a=lerpf(-2.8,-.32,k/12.)
			var q=Vector3(cos(a)*r*cos(u*PI*.5),4.2+4.6*sin(u*PI*.5),sin(a)*r*cos(u*PI*.5))
			if last and k%5!=3:at(b,p).rod(last,q,.08,"6a4a3c",1.,5)
			last=q
	# Service floor in rings, a painted border, drains and bootprints of soot.
	for ring in [[4.4,14],[7.,22],[9.6,30]]:
		for k in ring[1]:
			if b.rng.randf()<.09:continue
			var a=k*TAU/ring[1]
			var q=p+Vector2.from_angle(a)*ring[0]
			var g=earth(b,q,side(a))
			g.box(Vector3(0,.015,0),Vector3(TAU*ring[0]/ring[1]-.06,.05,2.5),Color("858579").darkened(.03+b.rng.randf()*.16))
			if ring[0]==4.4:at(b,q,side(a)).box(Vector3(0,.045,-.9),Vector3(TAU*3.5/ring[1]*.8,.02,.26),P.WARN if k%2 else "3b3a37")

# Three lagged pipes on portals from the vessel to the turbines.
static func rack(b,a,c,high=3.5):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var span=a.distance_to(c)
	var n=int(span/5.2)
	for k in n+1:
		var p=a+way*span*k/n
		var fits=b.area.near_road(p,1.).gap>.3 and b.area.inside(p) and b.open(p,[.3,1.5],yaw,.1)
		var g=at(b,p,yaw)
		if fits:
			for s in [-1,1]:
				g.box(Vector3(0,high*.5,s*1.2),Vector3(.2,high,.2),RUST)
				g.box(Vector3(0,.12,s*1.2),Vector3(.6,.24,.6),"85806f")
				b.wall(off(p,yaw,0,s*1.2),yaw,Vector2(.26,.26))
			g.rod(Vector3(0,.4,-1.2),Vector3(0,high-.3,1.2),.05,RUST,1.,4)
		g.box(Vector3(0,high,0),Vector3(.22,.24,3.),RUST)
	for k in n:
		var p=a+way*span*(k+.5)/n
		var g=at(b,p,yaw)
		var w=span/n*.5
		for j in 3:
			var z=(j-1)*.82
			var r=[.32,.26,.32][j]
			if k==n/2 and j==0:
				# A joint has let go and hangs.
				g.rod(Vector3(-w,high+.4,z),Vector3(-.4,high-.2,z-.3),r,"a19d8e",1.,8)
				continue
			g.rod(Vector3(-w,high+.42,z),Vector3(w,high+.42,z),r,["a19d8e",TEAL,"8f8a78"][j],1.,8)
			g.rod(Vector3(w-.12,high+.42,z),Vector3(w,high+.42,z),r*1.25,P.CAST,1.,8)

# ---- turbine hall ------------------------------------------------------------
static func turbines(b,p,yaw,half):
	var tint=Color("8c8a7c")
	var nx=int(half.x/1.5)
	var ny=int(half.y/1.4)
	for i in nx:
		for j in ny:
			if b.rng.randf()<.05:continue
			var q=off(p,yaw,((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			earth(b,q,yaw).box(Vector3(0,.012,0),Vector3(half.x*2./nx-.05,.05,half.y*2./ny-.05),Color("807d73" if (i+j)%2 else "77756c").darkened(b.rng.randf()*.12))
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.2,.5,.8],tint,3.6,2.)
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.3,.7],tint,3.6,1.8)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],tint,3.6,1.9)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.5],tint,3.6,1.9)
	for i in range(0,7):
		var x=(i/6.*2.-1.)*(half.x-.5)
		var g=at(b,off(p,yaw,x,-half.y+.6),yaw)
		g.box(Vector3(0,3.,0),Vector3(.34,6.,.34),RUST)
		g.box(Vector3(0,4.4,.5),Vector3(.3,.24,1.),RUST)
		b.wall(off(p,yaw,x,-half.y+.6),yaw,Vector2(.2,.2))
		if i in [1,2,5]:P.truss(g,Vector3(0,6.,0),Vector3(0,6.2,half.y*1.1),.6,7,RUST,.05,.5)
		if i<6 and i!=3:
			for k in 2:g.box(Vector3(half.x/6.,6.1+.1*k,.4+k*1.2),Vector3(half.x/3.-.1,.07,1.15),["6b5a4c","596862"][(i+k)%2],Vector3(.1,0,.03*sin(i*3.)))
	# Rail and bridge of the crane along the back.
	at(b,p,yaw).box(Vector3(0,4.6,-half.y+1.2),Vector3(half.x*1.94,.26,.24),"8a6f3a")
	for v in [[-8.6,-3.6,false],[6.4,-3.6,true],[-4.6,4.,false]]:machine(b,off(p,yaw,v[0],v[1]),yaw,v[2])
	for v in [[13.8,4.6,"spool"],[9.,5.2,"crates"],[-13.6,5.,"pallets"]]:b.add([v[2]],off(p,yaw,v[0],v[1]),yaw,.5)

# One turbine and its generator, the casing of some already lifted off.
static func machine(b,p,yaw,bare):
	earth(b,p,yaw).box(Vector3(0,.24,0),Vector3(10.6,.48,3.1),CONC[1])
	var g=at(b,p,yaw)
	for s in [-1,1]:P.hazard(g,Vector3(0,.25,1.57*s),10.4,.22,18,P.WARN,P.IRON,Vector3.ZERO if s>0 else Vector3(0,PI,0))
	g.rod(Vector3(-5.,1.4,0),Vector3(5.,1.4,0),.2,P.CHROME,1.,8)
	# Generator.
	g.rod(Vector3(-4.6,1.4,0),Vector3(-1.6,1.4,0),1.12,TEAL,1.,14)
	for k in 4:g.rod(Vector3(-4.5+k*.92,1.4,0),Vector3(-4.38+k*.92,1.4,0),1.2,Color(TEAL).darkened(.25),1.,14)
	g.box(Vector3(-3.1,2.62,0),Vector3(1.7,.5,1.1),STEEL)
	g.box(Vector3(-3.1,.75,1.02),Vector3(2.4,.6,.2),STEEL)
	# Stages, wider to the outlet.
	for k in 3:
		var x=-.6+k*1.9
		var r=.82+.24*k
		if bare and k>0:
			for j in 4:
				var u=x+j*.4-.6
				g.rod(Vector3(u,1.4,0),Vector3(u+.08,1.4,0),r*.55,"7f8480",1.,12)
				for i in 11:
					var a=i*TAU/11.+j*.2
					g.box(Vector3(u+.04,1.4+cos(a)*r*.78,sin(a)*r*.78),Vector3(.07,r*.5,.14),"9b9f98",Vector3(a,.3,0))
		else:
			g.rod(Vector3(x-.8,1.4,0),Vector3(x+.8,1.4,0),r,"8f8a78",1.06,14)
			g.box(Vector3(x,1.4,0),Vector3(1.7,.16,r*2.3),"77725f")
			for s in [-1,1]:
				for j in 4:g.solid(Vector3(x-.6+j*.4,1.52,s*r*1.08),Vector3(.12,.12,.12),P.IRON,1.,Vector3.ZERO,6)
		g.rod(Vector3(x+.82,1.4,0),Vector3(x+.98,1.4,0),r*.8,P.CAST,1.,12)
	P.tube(g,[Vector3(.2,2.2,0),Vector3(.2,3.,0),Vector3(.2,3.1,-1.),Vector3(.2,.5,-1.5)],.22,"a19d8e",8)
	P.grime(g,Vector3(-4.2,2.2,.8),Vector3(4.,2.4,.9),.7,12,P.RUST)
	b.wall(p,yaw,Vector2(5.3,1.5))

# ---- switchyard ----------------------------------------------------------------
# Lattice portal with strings of insulators, wires running on to the next one.
static func portal(b,p,yaw,wide,next=null):
	var g=at(b,p,yaw)
	for s in [-1,1]:
		P.truss(g,Vector3(s*wide*.5,0,0),Vector3(s*wide*.5,6.4,0),.9,7,"7d8078",.055,.55)
		g.rod(Vector3(s*wide*.5,6.3,0),Vector3(s*wide*.5,7.6,0),.05,"7d8078",.5,4)
		g.box(Vector3(s*wide*.5,.12,0),Vector3(1.3,.24,1.3),"85806f")
		b.wall(off(p,yaw,s*wide*.5,0),yaw,Vector2(.5,.5))
	P.truss(g,Vector3(-wide*.5,6.1,0),Vector3(wide*.5,6.1,0),.7,int(wide/1.2),"7d8078",.05)
	for k in 3:
		var x=(k-1)*wide*.29
		for j in 6:g.solid(Vector3(x,5.6-j*.17,0),Vector3(.3,.07,.3),"7b5140" if j%2 else "9a6a52",.7,Vector3.ZERO,8)
		g.rod(Vector3(x,5.7,0),Vector3(x,4.6,0),.03,P.IRON,1.,4)
		if next!=null and not (k==1 and int(p.y)%3==0):
			var to=off(next,yaw,x,0)-p
			var end=Vector3(to.x,0,to.y)
			var h=at(b,p)
			var from=Basis(Vector3.UP,yaw)*Vector3(x,4.6,0)
			for j in 6:
				var u=j/6.
				var v=(j+1)/6.
				h.rod(from.lerp(end+Vector3(0,4.6,0),u)-Vector3(0,3.2*u*(1.-u),0),from.lerp(end+Vector3(0,4.6,0),v)-Vector3(0,3.2*v*(1.-v),0),.026,"33322f",1.,3)

# Porcelain posts with a bus bar on top.
static func bars(b,p,yaw,n):
	for k in n:
		var q=off(p,yaw,(k-(n-1)*.5)*2.2,0)
		if not b.open(q,[.35,.35],yaw,.2):continue
		var g=at(b,q,yaw)
		g.box(Vector3(0,.5,0),Vector3(.44,1.,.44),"85806f")
		for j in 6:g.solid(Vector3(0,1.1+j*.2,0),Vector3(.4-.02*j,.1,.4-.02*j),"8f5c46" if j%2 else "734736",.72,Vector3.ZERO,8)
		g.rod(Vector3(0,2.2,0),Vector3(0,2.5,0),.06,P.CHROME,1.,6)
		if k<n-1:g.rod(Vector3(0,2.45,0),Vector3(2.2,2.45,0),.045,P.CHROME,1.,5)
		b.wall(q,yaw,Vector2(.25,.25))

# A transformer: its own mesh and hit points. area_reactor_yard.gd makes it burst.
static func transformer(b,p,yaw):
	if not b.open(p,[1.5,1.2],yaw,.15):
		b.missed.append(["transformer",p])
		return
	earth(b,p,yaw).box(Vector3(0,.12,0),Vector3(3.6,.24,2.8),CONC[1])
	if not b.stamps.has("transformer"):
		var g=Geo.new()
		g.solid(Vector3(0,1.3,0),Vector3(2.2,1.9,1.4),"5f6f6b",.96,Vector3.ZERO,4)
		g.box(Vector3(0,2.3,0),Vector3(2.4,.14,1.6),"4d5956")
		for s in [-1,1]:
			for k in 7:g.box(Vector3(k*.3-.9,1.25,s*.92),Vector3(.07,1.5,.42),"55645f" if k%2 else "4a5754")
			g.rod(Vector3(-1.,.5,s*1.1),Vector3(1.,.5,s*1.1),.07,"4d5956",1.,6)
			g.rod(Vector3(-1.,2.,s*1.1),Vector3(1.,2.,s*1.1),.07,"4d5956",1.,6)
		for x in [-.7,0.,.7]:
			g.rod(Vector3(x,2.3,-.1),Vector3(x,3.3,-.2),.09,"734736",.8,7)
			for j in 5:g.solid(Vector3(x,2.5+j*.17,-.12-.02*j),Vector3(.34,.08,.34),"9a6a52" if j%2 else "7b5140",.7,Vector3.ZERO,8)
			g.solid(Vector3(x,3.4,-.2),Vector3(.12,.2,.12),P.CHROME,.6)
		g.rod(Vector3(-1.2,2.75,.55),Vector3(.9,2.75,.55),.26,"6b7a75",1.,10)
		g.box(Vector3(-1.24,1.1,0),Vector3(.3,1.3,.9),"7a7a5c")
		P.hazard(g,Vector3(0,1.4,1.16),1.2,.3,7)
		b.stamps["transformer"]=g.mesh(Geo.Paint.MACHINE)
	var node=MeshInstance3D.new()
	node.mesh=b.stamps["transformer"]
	node.position=Vector3(p.x,.2,p.y)
	node.rotation.y=yaw
	b.arena.add_child(node)
	var first=b.arena.walls.size()
	b.arena.walls.append([p,yaw,Vector2(1.25,1.15)])
	var t=b.arena.wreckage.register(b.arena,first,[node],"rig",90,"5f6f6b",p)
	b.plan.live.append([t,p,Vector2(sin(yaw),cos(yaw))])

# A pylon brought down across the ground, its arms bent under it.
static func fallen(b,p,yaw,long):
	var n=int(long/2.)
	for k in n:
		var x=(k+.5)*2.-long*.5
		var q=off(p,yaw,x,0)
		var g=at(b,q,yaw)
		var w=lerpf(1.,.32,float(k)/n)
		for y in [.12,1.7*w]:
			for z in [-.8*w,.8*w]:g.rod(Vector3(-1.02,y,z),Vector3(1.02,y+.05*sin(k*2.),z),.07,"7d8078",1.,5)
		for z in [-.8*w,.8*w]:g.rod(Vector3(-1.,.12 if k%2 else 1.7*w,z),Vector3(1.,1.7*w if k%2 else .12,z),.04,"8c6a52",1.,4)
		g.rod(Vector3(-1.,1.7*w,-.8*w),Vector3(1.,1.7*w,.8*w),.04,"7d8078",1.,4)
		if k in [n-2,n-4]:
			g.rod(Vector3(0,.5,-2.6),Vector3(0,.7,2.6),.09,"7d8078",1.,5)
			for s in [-1,1]:
				for j in 4:g.solid(Vector3(.1,.5-.08*j,s*(2.5+.1*j)),Vector3(.28,.08,.28),"9a6a52",.7,Vector3(.8*s,0,0),8)
		b.low(q,yaw,Vector2(1.,.8*w+.1))

# ---- water ---------------------------------------------------------------------
# Road bridge over the canal: slabs, kerbs, a pipe rail.
static func deck(b,a,c,wide):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var n=int(a.distance_to(c)/1.6)
	for k in n:
		var w=a.distance_to(c)/n
		var p=a+way*(k+.5)*w
		var g=earth(b,p,yaw)
		g.box(Vector3(0,-.25,0),Vector3(w,.44,wide),Color("5c5a62").darkened(.03*(k%3)))
		for s in [-1,1]:
			g.box(Vector3(0,.12,s*wide*.5),Vector3(w-.04,.36,.5),CONC[k%3])
			g.box(Vector3(0,-.9,s*wide*.46),Vector3(w,.9,.3),Color(CONC[1]).darkened(.3))
			var m=at(b,p,yaw)
			m.rod(Vector3(0,.2,s*wide*.5),Vector3(0,1.1,s*wide*.5),.05,"a07a34",1.,5)
			for y in [.65,1.1]:if (k*5+s)%9:m.rod(Vector3(-w*.5,y,s*wide*.5),Vector3(w*.5,y,s*wide*.5),.04,"a07a34",1.,4)
	for s in [-1,1]:b.low((a+c)*.5+way.orthogonal()*s*wide*.5,yaw,Vector2(a.distance_to(c)*.5,.26))

# Steel grating over the basin beside the two outfall pipes.
static func catwalk(b,a,c,wide):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var n=int(a.distance_to(c)/1.2)
	for k in n:
		var w=a.distance_to(c)/n
		var p=a+way*(k+.5)*w
		var g=at(b,p,yaw)
		g.box(Vector3(0,.0,0),Vector3(w-.05,.08,wide),"6a6f69" if k%4 else "7a5f4c")
		for s in [-1,1]:
			g.box(Vector3(0,-.18,s*wide*.5),Vector3(w,.3,.12),RUST)
			if k%2:g.rod(Vector3(0,0,s*wide*.5),Vector3(0,1.,s*wide*.5),.04,"a07a34",1.,4)
			g.rod(Vector3(-w*.5,1.,s*wide*.5),Vector3(w*.5,1.,s*wide*.5),.04,"a07a34",1.,4)
		for j in 2:
			var z=-wide*.5-.75-j*1.05
			g.rod(Vector3(-w*.5,-.1,z),Vector3(w*.5,-.1,z),.46,TEAL if j else "8f8a78",1.,10)
			if k%4==0:g.rod(Vector3(-.12,-.1,z),Vector3(.12,-.1,z),.56,P.CAST,1.,10)
		if k%6==3:g.rod(Vector3(0,-2.4,0),Vector3(0,-.2,0),.34,"6f6c62",1.,8)
	for s in [-1,1]:b.low((a+c)*.5+way.orthogonal()*s*wide*.5,yaw,Vector2(a.distance_to(c)*.5,.14))

# Three lifting gates at the head of the canal.
static func sluice(b,p,wide):
	var g=earth(b,p)
	for k in 4:
		g.box(Vector3((k-1.5)*wide/3.,1.3,0),Vector3(.6,4.2,1.7),CONC[k%3])
	g.box(Vector3(0,3.5,0),Vector3(wide+1.,.4,2.1),CONC[2])
	var m=at(b,p)
	for k in 3:
		var x=(k-1)*wide/3.
		m.box(Vector3(x,[.4,-.4,1.3][k],.2),Vector3(wide/3.-.6,2.2,.16),"5f6f6b")
		for j in 3:m.box(Vector3(x,[.4,-.4,1.3][k]-.7+j*.7,.32),Vector3(wide/3.-.6,.12,.12),"4d5956")
		m.rod(Vector3(x,1.,.2),Vector3(x,4.6,.2),.07,P.CHROME,1.,6)
		m.box(Vector3(x,4.,0),Vector3(.8,.7,.8),"8a6f3a")
		P.ring(m,Vector3(x,4.2,.5),.34,.04,"8f3d2c",12,Vector3.BACK)
	for y in [4.1,4.5]:m.rod(Vector3(-wide*.5,y,1.),Vector3(wide*.5,y,1.),.035,"a07a34",1.,4)
	b.wall(p,0.,Vector2(wide*.5+.4,1.))

# ---- rail and yard ---------------------------------------------------------------
# Flat wagon with a finned cask for spent fuel.
static func cask(b,p,yaw,open_=false):
	if not b.open(p,[4.4,1.4],yaw,.1):
		b.missed.append(["cask",p])
		return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.95,0),Vector3(8.8,.24,2.3),"3b3a38")
	for x in [-3.2,-2.2,2.2,3.2]:
		for s in [-1,1]:g.solid(Vector3(x,.48,s*.76),Vector3(.8,.16,.8),"55504a",1.,Vector3(PI*.5,0,0),12)
	for x in [-1.9,1.9]:g.box(Vector3(x,1.3,0),Vector3(.5,.6,2.2),"6f7672")
	g.rod(Vector3(-2.4,2.2,0),Vector3(2.4,2.2,0),1.05,"a9a798",1.,16)
	for k in 9:g.rod(Vector3(k*.44-1.8,2.2,0),Vector3(k*.44-1.7,2.2,0),1.2,"8f8d80",1.,16)
	for s in [-1,1]:
		if s>0 and open_:
			g.rod(Vector3(2.4,2.2,0),Vector3(2.46,2.2,0),.8,"1f2426",1.,14)
			g.rod(Vector3(3.6,1.4,.4),Vector3(3.8,1.5,.5),1.05,"8f3d2c",1.,16)
			continue
		g.rod(Vector3(s*2.4,2.2,0),Vector3(s*3.1,2.2,0),1.34,"8f3d2c",1.,16)
	P.trefoil(g,Vector3(0,2.2,1.24),.4)
	b.wall(p,yaw,Vector2(4.6,1.3))

# Panel block of the workers' town, three floors, balconies and one torn corner.
static func flats(b,p,yaw,long,floors=3):
	if not b.open(p,[long*.5,2.9],yaw,.1):b.missed.append(["flats",p])
	var n=int(long/2.6)
	var w=long/n
	var c=WALL[int(absf(p.x))%3]
	for k in n:
		var q=off(p,yaw,(k+.5)*w-long*.5,0)
		var top=floors-(1 if k==n-1 else 0)
		var g=shed(b,q,yaw)
		for f in top:
			var y=f*2.35
			g.box(Vector3(0,y+1.17,0),Vector3(w-.05,2.3,5.4),Color(c).darkened(.03*((k+f)%3)))
			g.box(Vector3(0,y+2.32,0),Vector3(w,.09,5.55),"6f6b60")
			for s in [-1,1]:
				var gone=(k*3+f*5+s)%7==0
				g.box(Vector3(-.1,y+1.35,s*2.72),Vector3(1.3,1.1,.06),"20272a" if gone else "3f565a")
				if not gone:g.box(Vector3(-.1,y+1.35,s*2.76),Vector3(.07,1.1,.05),"b3ad9b")
				elif f==0:g.box(Vector3(-.1,y+1.3,s*2.78),Vector3(1.6,.2,.06),"7a6447",Vector3(0,0,.2))
				if f and k%3==1 and s>0:
					g.box(Vector3(0,y+.1,3.2),Vector3(w-.3,.12,1.),"85806f")
					g.box(Vector3(0,y+.55,3.66),Vector3(w-.3,.8,.07),["6f5a48","5b6f6a","7a4a3a"][(k+f)%3])
		var e=earth(b,q,yaw)
		e.box(Vector3(0,top*2.35+.1,0),Vector3(w,.18,5.6),"6b6960")
		if k==n-1:
			for j in 5:e.box(Vector3(sin(j*2.)*.8,top*2.35+.3,j*1.-2.),Vector3(.9,.5,.8),CONC[j%3],Vector3(.2*j,j,.3))
			for j in 7:e.solid(Vector3(1.4+.4*sin(j*3.),.2,j*.9-2.6),Vector3(1.,.5,.9),CONC[j%3],.5,Vector3(0,j,0),7)
		if k==1:
			g.box(Vector3(0,1.05,2.8),Vector3(1.2,2.1,.12),"4f3a30")
			e.box(Vector3(0,2.3,3.4),Vector3(1.9,.14,1.4),"85806f")
			e.box(Vector3(0,.1,3.3),Vector3(1.9,.2,1.1),CONC[1])
		if k==n/2:g.box(Vector3(0,top*2.35+.8,0),Vector3(1.5,1.2,1.6),"8a8676")
	b.wall(p,yaw,Vector2(long*.5,2.8))

# ---- edges -----------------------------------------------------------------------
# Plant fence: concrete feet, mesh, three strands leaning out, now and then a sign.
static func fence(b,p,yaw,w,n):
	var key="plant fence %d"%(n%4)
	if not b.stamps.has(key):
		b.stamps[key]=Pine.stamp(func(g):
			for s in [-1,1]:g.box(Vector3(s*1.5,1.15,0),Vector3(.13,2.3,.13),"85806f")
			g.box(Vector3(0,.12,0),Vector3(3.,.24,.3),"7b776b")
			for y in [.3,2.1]:g.rod(Vector3(-1.5,y,0),Vector3(1.5,y,0),.03,"77776d",1.,4)
			for k in 8:
				g.rod(Vector3(-1.5+k*.38,.3,0),Vector3(-1.5+minf(3.,k*.38+1.4),.3+minf(1.8,(3.-k*.38)*1.3),0),.013,"8a8a80",1.,3)
				g.rod(Vector3(1.5-k*.38,.3,0),Vector3(1.5-minf(3.,k*.38+1.4),.3+minf(1.8,(3.-k*.38)*1.3),0),.013,"8a8a80",1.,3)
			for k in 3:g.rod(Vector3(-1.5,2.3+k*.14,-.1-k*.12),Vector3(1.5,2.3+k*.14-(.2 if n%4==3 else 0.),-.1-k*.12),.014,"6b6a62",1.,3)
			if n%4==1:
				g.box(Vector3(0,1.4,.06),Vector3(.8,.7,.03),"b08a34")
				P.trefoil(g,Vector3(0,1.4,.09),.24),[])
	b.own(p)
	b.copy(b.stamps[key],b.hard,p,yaw)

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
		var home=b.plan.village((a+c)*.5)
		var n=maxi(1,roundi(span/(3.4 if home else 3.)))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.45
			if b.area.road_gap(p)<1. or b.wet(p):continue
			var yaw=-way.angle() if out.y<0. else -way.angle()+PI
			if home and k%5!=2:b.put(["hedge",3.4],p,yaw)
			elif home:Pine.shrub(b,p+out*.4)
			else:fence(b,p,yaw,span/n,k+i*3)
		for row in 5:
			var gap=[3.6,3.8,4.2,4.8,5.4][row]
			var m=maxi(1,int(span/gap))
			for k in m:
				var d=3.2+row*3.3+b.rng.randf_range(0.,2.)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span/m)+out*d
				if b.plan.TOWERS.any(func(v):return Vector2(v[0],v[1]).distance_to(p)<v[2]+4.):continue
				if b.rng.randf()<.30:
					# Dead wood close to the plant.
					if b.area.road_gap(p)>2.4 and not b.wet(p) and not b.area.inside(p):b.put(["snag",1],p,b.rng.randf()*TAU)
				elif b.rng.randf()>.14:Pine.grown(b,land,p,d,row>1)

# Checkpoint of the plant: booths, a barrier arm and a portal for lorries.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	var g=at(b,near.p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*(wide+.2),2.3,0),Vector3(.4,4.6,.4),"a07a34")
		for k in 4:g.box(Vector3(s*(wide+.2),.5+k*1.1,0),Vector3(.43,.45,.43),"3b3a37")
		b.wall(off(near.p,yaw,s*(wide+.2),0),yaw,Vector2(.35,.35))
	P.truss(g,Vector3(-wide-.2,4.5,0),Vector3(wide+.2,4.5,0),.6,9,"7d8078",.05)
	for x in [-1.8,1.8]:
		g.box(Vector3(x,3.7,.1),Vector3(1.1,.9,.3),"55645f")
		g.box(Vector3(x,3.7,.27),Vector3(.8,.6,.04),"a9c9c0" if x>0 else "2a3234")

# ---- town pool and dry store -----------------------------------------------
# A drained swimming pool: tiles with lane lines on the sunken ground, coping,
# starting blocks and rows of cots where the water was.
static func pool(b,r):
	for i in int(r.size.x):
		for j in int(r.size.y):
			var p=r.position+Vector2(i+.5,j+.5)
			var h=Kit.hash_(p.x,p.y)
			if h<.03:continue
			var g=Kit.flat(b,p)
			var tint=Color("7fa7ab").darkened(.06*float((i+j)%2)+.14*h)
			if j%3==1 and i>2 and i<r.size.x-3:tint=Color("35525c")
			g.box(Vector3(0,.02,0),Vector3(.97,.05,.97),tint)
	for e in [[r.position,Vector2(r.end.x,r.position.y)],[Vector2(r.position.x,r.end.y),r.end],[r.position,Vector2(r.position.x,r.end.y)],[Vector2(r.end.x,r.position.y),r.end]]:Kit.M.kerb(b,e,[],"c4c6bd")
	for k in 4:
		var p=Vector2(r.end.x+.9,r.position.y+2.+k*3.)
		var g=Kit.metal(b,p)
		g.box(Vector3(0,.35,0),Vector3(.8,.7,.8),"b9bbb2")
		g.box(Vector3(0,.74,0),Vector3(.9,.08,.9),"3c8783",Vector3(0,0,.12))
		b.low(p,0.,Vector2(.4,.4))
	for i in 7:
		for j in 3:
			var p=r.position+Vector2(3.6+i*2.7,2.7+j*3.7)
			var h=Kit.hash_(p.x*3.,p.y)
			if h>.24:Kit.cot(b,p,(h-.5)*.4,h)
	b.keep(r.get_center(),r.size*.5)
	# The high chair of the lifeguard looks over all of it.
	var g=Kit.metal(b,r.position+Vector2(-1.4,r.size.y*.5),PI*.5)
	for s in [-1,1]:
		for z in [-1,1]:g.rod(Vector3(s*.7,0,z*.6),Vector3(s*.4,2.6,z*.4),.05,"c9c5b4",1.,5)
	g.box(Vector3(0,2.6,0),Vector3(1.,.1,.9),"b0402c")
	g.box(Vector3(0,3.,-.4),Vector3(1.,.8,.08),"b0402c")
	b.low(r.position+Vector2(-1.4,r.size.y*.5),0.,Vector2(.7,.8))

# Storage cask of ribbed concrete, taller than a man. The split one leaks light.
static func dry(b,p,split=false):
	var g=earth(b,p)
	g.solid(Vector3(0,.1,0),Vector3(3.1,.2,3.1),"77756b",1.,Vector3.ZERO,16)
	if split:
		for k in 9:
			if k in [2,3]:continue
			var a=k*TAU/9.
			g.box(Vector3(cos(a)*1.15,1.2+.5*sin(k*3.),sin(a)*1.15),Vector3(.9,2.4+sin(k*3.),.3),CONC[k%3],Vector3(0,PI*.5-a,0))
		g.solid(Vector3(0,.5,0),Vector3(1.7,.8,1.7),"2c3a34",.9,Vector3.ZERO,12)
		g.solid(Vector3(2.4,.4,1.),Vector3(2.4,.5,2.4),CONC[1],1.,Vector3(.2,0,.5),14)
		for kind in ["flood","vents"]:b.arena.fixtures.append([kind,p,0.,null])
	else:
		g.solid(Vector3(0,2.1,0),Vector3(2.5,4.,2.5),CONC[int(absf(p.x))%3],.98,Vector3.ZERO,16)
		g.solid(Vector3(0,4.2,0),Vector3(2.7,.24,2.7),"77756b",.94,Vector3.ZERO,16)
		for k in 4:
			var a=k*PI*.5+.4
			g.box(Vector3(cos(a)*1.22,.7,sin(a)*1.22),Vector3(.7,.5,.14),"2b2d2c",Vector3(0,PI*.5-a,0))
		var m=b.hard
		m.at(Vector3(p.x,0,p.y))
		m.box(Vector3(0,2.7,1.26),Vector3(.62,.62,.04),"c39a3a")
		m.solid(Vector3(0,2.7,1.29),Vector3(.36,.03,.36),"2b2d2c",1.,Vector3(PI*.5,0,0),3)
	b.wall(p,0.,Vector2(1.25,1.25))
