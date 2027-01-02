extends RefCounted
# Set pieces of the Stone Pit. The two steps go down 1.2 metres each, so shots
# pass over their lips and bodies need the ramps.
const W=preload("res://old/area_wild_parts.gd")
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Base=preload("res://old/area_parts.gd")
const Country=preload("res://old/area_country_parts.gd")
const Props=preload("res://old/street_props.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const ROCK=["8d8576","81796c","989080","756e62"]
const PLANT="b08a3a"
const RED="8a4a34"

static func at(b,p,yaw=0.,y=0.):return W.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return W.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return W.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return W.off(p,yaw,x,z)

static func furnish(b,plan):
	Dawn.weeds(b)
	Pine.plant(b)
	steps(b,plan)
	crusher(b,Vector2(-40,-12))
	for v in plan.CONES:cone(b,Vector2(v[0],v[1]),v[2],v[3])
	belt(b,Vector2(-43.4,-13.2),Vector2(-51.4,-15.6),7.6,5.2)
	belt(b,Vector2(-36.8,-14.),Vector2(-23.4,-19.),8.6,5.6)
	belt(b,Vector2(-37.6,-9.),Vector2(-28.4,-.4),6.,3.8)
	feeder(b,Vector2(-40,-.6))
	for v in plan.HALLS:Base.hall(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	Plots.fence(b,"mesh",[[-60,-27],[-24,-30],[-20,-4]],[[18.,5.],[44.,4.6]],.9)
	Plots.fence(b,"mesh",[[-128,-10],[-127,19]],[[14.,5.]],.9)
	hole(b)
	face(b,plan)
	tunnel(b,Vector2(-114,-118))
	lane(b,plan)
	saint(b,Vector2(54,52))
	yard(b,plan)
	derrick(b,Vector2(33,58))
	for i in plan.TIPS.size():
		var v=plan.TIPS[i]
		cone(b,Vector2(v[0],v[1]),v[2],v[3])
	ropeway(b)
	dumper(b,Vector2(66,-103),deg_to_rad(12.),true)
	dumper(b,Vector2(104,78),deg_to_rad(64.),false)
	for v in [[30,-52,.4],[124,-96,2.4]]:rig(b,Vector2(v[0],v[1]),v[2])
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for i in plan.SHUT.size():W.gate(b,plan.SHUT[i],["STONE CO  NO 4","SOUTH LANE","SPOIL ROAD"][i])

# ---- the steps -------------------------------------------------------------
# One length of cut rock, hung from the upper level. +z looks into the pit.
static func cut(g,n):
	for i in 3:
		var x=(i-1)*1.06
		var c=Color(ROCK[(i+n)%4])
		g.box(Vector3(x,-.36,-.28+.1*sin(i*2.+n)),Vector3(1.05,.82,.9),c,Vector3(.05*sin(n+i),.06*sin(i*3.+n),0))
		g.box(Vector3(x+.12,-.96,.02+.12*sin(i*3.+n)),Vector3(1.12,.6,.9),c.darkened(.12),Vector3(-.04,.08*sin(i*2.+n),.03))
		if (i+n)%2:g.rod(Vector3(x+.3,-.04,.17),Vector3(x+.3,-.78,.2),.05,"5f584d",1.,5)
	g.solid(Vector3(.4*sin(n*2.),-1.1,.7),Vector3(1.1,.4,.7),ROCK[(n+2)%4],.5,Vector3(0,n,0),6)
	for k in 4:g.solid(Vector3(-1.2+k*.8,-1.12,.9+.3*sin(k*2.+n)),Vector3(.4,.26,.36),ROCK[(k+n)%4],.6,Vector3(0,k,0),5)

static func steps(b,plan):
	for i in 2:
		var mid=plan.RINGS[i][0]
		var a=0.
		var k=0
		while a<TAU:
			var r=plan.lip(i,a)
			var p=mid+Vector2.from_angle(a)*(r-.5)
			var q=mid+Vector2.from_angle(a+.02)*(plan.lip(i,a+.02)-.5)
			var way=p.direction_to(q)
			a+=3.05/r
			k+=1
			if not b.area.inside(p) or plan.ramp(i,p):continue
			var yaw=-way.angle()
			if Vector2(0,1).rotated(-yaw).dot(mid-p)<0.:yaw+=PI
			W.lay(b,"cut %d"%(k%4),func(g):cut(g,k%4),p,yaw,"stock",-plan.STEP*i)
			b.low(p,yaw,Vector2(1.62,.4))
		for deg in plan.RINGS[i][2]:
			var d=Vector2.from_angle(deg_to_rad(deg))
			var r=plan.lip(i,deg_to_rad(deg))
			for s in [-1,1]:
				for j in 3:
					var p=mid+d*(r-1.5-j*3.)+d.orthogonal()*s*(plan.HALF+.35)
					if not b.area.inside(p):continue
					var g=earth(b,p,-d.angle(),-plan.STEP*i)
					var h=(j+.5)*.4
					g.box(Vector3(0,-h*.5-.1,0),Vector3(3.05,h+.35,.6),ROCK[(j+i)%4],Vector3(0,0,-.02*j))
					g.box(Vector3(.4,.1,.05*s),Vector3(1.5,.24,.7),ROCK[(j+2)%4],Vector3(0,.05*j,0))
					b.low(p,-d.angle(),Vector2(1.55,.28))
			# Marker posts, red over white, show the way down from afar.
			for s in [-1,1]:
				var p=mid+d*(r+.8)+d.orthogonal()*s*(plan.HALF+.5)
				if not b.area.inside(p) or not b.open(p,[.2,.2],0.,.02):continue
				var g=at(b,p,0.,b.area.height(p))
				g.rod(Vector3.ZERO,Vector3(0,1.7,0),.09,"c9c2ae",1.,7)
				for y in [.5,1.2]:g.rod(Vector3(0,y,0),Vector3(0,y+.3,0),.096,RED,1.,7)
				b.low(p,0.,Vector2(.14,.14))

static func cone(b,p,r,tint):
	var g=earth(b,p)
	var c=Color(tint)
	g.solid(Vector3(0,r*.36,0),Vector3(r*2.1,r*.72,r*2.),c,.42,Vector3(0,r,0),13)
	g.solid(Vector3(.05*r,r*.86,-.04*r),Vector3(r*.92,r*.34,r*.86),c.lightened(.05),.12,Vector3(0,r*2.,0),11)
	for k in 9:
		var a=k*.7+r
		g.solid(Vector3(cos(a)*r*.72,r*.3,sin(a)*r*.7),Vector3(r*.4,r*.52,r*.3),c.darkened(.05*(k%3)),.12,Vector3(0,-a,.62),5)
	for k in 14:P.rock(g,Vector3(cos(k*2.4)*r*(1.+.12*sin(k*2.)),0,sin(k*2.4)*r*(.98+.1*cos(k*3.))),Vector3.ONE*(.25+.22*absf(sin(k*1.7))),c.lightened(.04*(k%3)),k)
	b.wall(p,0.,Vector2(r*.86,r*.56))
	b.wall(p,0.,Vector2(r*.56,r*.84))

# ---- the plant -------------------------------------------------------------
# Jaw crusher in a steel tower, thirteen metres, with the hopper at its head.
static func crusher(b,p):
	var g=at(b,p)
	for s in [-1,1]:
		for t in [-1,1]:
			g.box(Vector3(s*2.9,.3,t*2.5),Vector3(1.1,.6,1.1),"8a867b")
			g.rod(Vector3(s*2.9,.5,t*2.5),Vector3(s*2.5,9.4,t*2.1),.19,"6a5a45",1.,6)
			b.wall(p+Vector2(s*2.9,t*2.5),0.,Vector2(.5,.5))
	for y in [3.2,6.2,9.3]:
		for t in [-1,1]:
			g.box(Vector3(0,y,t*2.35),Vector3(5.8,.24,.2),"6a5a45")
			g.box(Vector3(t*2.7,y,0),Vector3(.2,.24,4.8),"6a5a45")
	for t in [-1,1]:
		for j in 2:
			g.rod(Vector3(-2.8,.7+j*3.,t*2.42),Vector3(2.7,3.2+j*3.,t*2.32),.07,"5a4c3b",1.,4)
			g.rod(Vector3(2.8,.7+j*3.,t*2.42),Vector3(-2.7,3.2+j*3.,t*2.32),.07,"5a4c3b",1.,4)
	# The jaw house, its flywheels and a cracked guard.
	g.box(Vector3(0,4.8,0),Vector3(3.9,2.7,3.3),PLANT)
	g.box(Vector3(0,3.2,0),Vector3(4.2,.3,3.6),"4b4a46")
	for s in [-1,1]:
		g.rod(Vector3(s*2.05,5.,.1),Vector3(s*2.5,5.,.1),1.35,"55504a",1.,18)
		g.rod(Vector3(s*2.5,5.,.1),Vector3(s*2.62,5.,.1),.4,P.RUST,1.,10)
	for k in 5:P.grime(g,Vector3(-1.8+k*.8,6.,1.68),Vector3(-1.2+k*.8,6.,1.68),1.6,3,P.RUST)
	Plots.words(b,"JAW 1",Vector3(p.x,5.1,p.y+1.72),0.,.013,"3b3530")
	# Boarded cabin with a lit window, stairs up its side.
	g.box(Vector3(0,7.5,0),Vector3(4.6,2.3,3.9),"7d776b")
	for k in 9:g.box(Vector3(k*.5-2.,7.5,1.97),Vector3(.05,2.3,.05),"67625a")
	g.box(Vector3(-1.1,7.7,1.99),Vector3(1.2,.8,.06),"e0b565")
	g.box(Vector3(1.,7.7,1.99),Vector3(1.2,.8,.06),"26302f")
	g.box(Vector3(0,8.75,0),Vector3(5.,.16,4.4),"6f5446",Vector3(.05,0,0))
	# The hopper: a steel funnel, heaped with stone that never fell.
	g.solid(Vector3(0,10.6,0),Vector3(2.8,2.2,2.4),"8a6a3a",1.9,Vector3.ZERO,4)
	for s in [-1,1]:
		g.box(Vector3(s*2.6,11.9,0),Vector3(.14,.6,4.4),"6a5030")
		g.box(Vector3(0,11.9,s*2.25),Vector3(5.3,.6,.14),"6a5030")
	for k in 12:g.solid(Vector3(cos(k*2.4)*(1.9-.1*k),11.9+.09*k,sin(k*2.4)*(1.5-.08*k)),Vector3(1.3,.9,1.1),ROCK[k%4],.6,Vector3(.2*k,k,0),6)
	for j in 3:
		var s=1. if j%2 else -1.
		P.ladder(g,Vector3(-s*2.2,.3+j*3.1,2.9),Vector3(s*2.2,3.3+j*3.,2.9),.7,10,"8a8578",Vector3.BACK)
		g.box(Vector3(s*2.5,3.25+j*3.,2.9),Vector3(1.2,.08,1.),"6d6a64")
	# Dust and fallen stone in the drop zone below.
	for k in 10:P.rock(g,Vector3(sin(k*2.4)*1.7,0,cos(k*1.9)*1.4),Vector3.ONE*(.5+.3*absf(sin(k*2.))),ROCK[k%4],k)
	b.wall(p,0.,Vector2(1.9,1.6))
	Plots.light(b,"flood",p+Vector2(0,3.4),0.)

# A covered belt from a to c. ha and hc are the heights of its ends. One walks
# below it, only its legs are in the way.
static func belt(b,a,c,ha,hc):
	var mid=(a+c)*.5
	var way=c-a
	var yaw=-way.angle()
	var l=way.length()
	var g=at(b,mid,yaw)
	var from=Vector3(-l*.5,ha,0)
	var to=Vector3(l*.5+.4,hc,0)
	var lean=atan2(hc-ha,l)
	P.truss(g,from,to,1.05,maxi(4,int(l)),"8a6a3a",.05)
	g.box((from+to)*.5+Vector3(0,.62,0),Vector3(from.distance_to(to),.07,.95),P.RUBBER,Vector3(0,0,lean))
	for k in int(l*1.1):
		var u=(k+.5)/int(l*1.1)
		if k%3!=2:g.solid(from.lerp(to,u)+Vector3(0,.76,.1*sin(k*2.)),Vector3(.6,.3,.5),ROCK[k%4],.5,Vector3(0,k,0),5)
	for u in [.3,.86]:
		var q=from.lerp(to,u)
		for s in [-1,1]:
			g.rod(Vector3(q.x,0,s*1.05),Vector3(q.x,q.y-.4,s*.45),.09,"5a4c3b",1.,6)
			b.wall(off(mid,yaw,q.x,s*1.),yaw,Vector2(.16,.16))
		g.rod(Vector3(q.x,q.y*.5,-.8),Vector3(q.x,q.y*.5,.8),.05,"5a4c3b",1.,4)
	g.rod(to+Vector3(0,.5,-.6),to+Vector3(0,.5,.6),.26,"55504a",1.,10)
	for k in 5:g.solid(to+Vector3(.35+.05*k,-.2-k*.5,.1*sin(k*3.)),Vector3(.34,.4,.3),ROCK[k%4],.6,Vector3(k,k,0),5)

# Where the trucks tipped: a ramp of sleepers and a grid over the belt.
static func feeder(b,p):
	var g=wood(b,p)
	for s in [-1,1]:
		for j in 4:g.box(Vector3(0,.17+j*.32,s*1.9),Vector3(5.2-.1*j,.3,.3),W.TIMBER[(j+int(s))&3])
		b.wall(p+Vector2(0,s*1.9),0.,Vector2(2.6,.2))
	g=at(b,p)
	for k in 9:g.box(Vector3(-2.2+k*.55,1.15,0),Vector3(.1,.12,3.6),"5a5650")
	for k in 7:g.solid(Vector3(sin(k*2.)*1.6,1.2,cos(k*3.)*1.),Vector3(.9,.7,.8),ROCK[k%4],.6,Vector3(.2,k,0),6)
	g.solid(Vector3(0,.5,0),Vector3(4.6,.9,3.2),"6b655a",.8,Vector3.ZERO,4)
	b.wall(p,0.,Vector2(2.4,1.7))

# ---- machines --------------------------------------------------------------
static func big_wheel(g,p,r=.95):P.wheel(g,p,r,.7,PLANT)

# Rigid hauler, nose to +z. The tipped one has slid off the bench.
static func dumper(b,p,yaw,tipped):
	if not b.open(p,[2.1,3.9],yaw,.05):
		b.missed.append(["dumper",p.round()])
		return
	var g=at(b,p,yaw,b.area.height(p))
	var old=g.frame
	if tipped:g.frame=old*Transform3D(Basis.from_euler(Vector3(0,0,.42)),Vector3(-.3,.5,0))
	for s in [-1,1]:
		big_wheel(g,Vector3(s*1.45,.95,2.3))
		for x in [1.2,1.85]:big_wheel(g,Vector3(s*x,.95,-1.7))
	g.box(Vector3(0,1.3,.3),Vector3(1.6,.5,6.6),"4b4a46")
	g.box(Vector3(0,2.,2.9),Vector3(3.,1.3,1.6),PLANT)
	g.box(Vector3(0,2.,3.75),Vector3(1.7,1.,.1),"33342f")
	for k in 6:g.box(Vector3(0,1.6+k*.16,3.82),Vector3(1.6,.05,.05),"6d6a64")
	g.box(Vector3(-.8,3.2,2.4),Vector3(1.3,1.3,1.4),PLANT)
	g.box(Vector3(-.8,3.35,3.12),Vector3(1.1,.75,.05),"26333a")
	g.box(Vector3(-.1,3.35,2.4),Vector3(.05,.7,1.1),"26333a")
	# The body: a scoop with ribs and a canopy over the cab.
	var up=turned(g,Vector3(0,1.7,-3.),Vector3(-.55 if not tipped else -.1,0,0))
	g.box(Vector3(0,.2,2.2),Vector3(3.3,.2,4.8),"a07c35")
	for s in [-1,1]:
		g.box(Vector3(s*1.7,.95,2.2),Vector3(.16,1.5,4.8),"a8843a",Vector3(0,0,-s*.12))
		for k in 4:g.box(Vector3(s*1.86,.95,.4+k*1.2),Vector3(.14,1.5,.18),"86692f",Vector3(0,0,-s*.12))
	g.box(Vector3(0,1.1,4.6),Vector3(3.5,1.7,.16),"a07c35",Vector3(.2,0,0))
	g.box(Vector3(0,1.95,5.2),Vector3(3.5,.12,1.4),"a8843a")
	P.flakes(g,Vector3(0,.32,2.2),Vector2(3.,4.4),16,P.RUST,Vector3.ZERO,.3)
	g.frame=up
	if tipped:
		for k in 9:g.solid(Vector3(-2.4-.25*k*absf(sin(k)),.4,-2.6+k*.5),Vector3(1.2,.8,1.),ROCK[k%4],.6,Vector3(.1,k,.1),6)
	g.frame=old
	P.hazard(g,Vector3(0,1.15,3.9),2.8,.24,9)
	b.wall(p,yaw,Vector2(1.95,3.8))

static func turned(g,p,euler):return P.turn(g,p,euler)

# Tracked drill with its mast up.
static func rig(b,p,yaw):
	if not b.open(p,[1.3,1.9],yaw,.05):
		b.missed.append(["rig",p.round()])
		return
	var g=at(b,p,yaw,b.area.height(p))
	for s in [-1,1]:
		g.box(Vector3(s*.95,.4,0),Vector3(.5,.7,3.2),"33342f")
		for k in 4:g.rod(Vector3(s*1.22,.4,-1.1+k*.75),Vector3(s*1.25,.4,-1.1+k*.75),.26,"5a5650",1.,9)
	g.box(Vector3(0,1.1,-.5),Vector3(1.7,.9,2.),RED)
	g.box(Vector3(-.4,1.9,-.1),Vector3(.8,.8,.9),"26333a")
	P.truss(g,Vector3(.2,.5,1.7),Vector3(.2,6.8,1.3),.5,9,RED,.05)
	g.rod(Vector3(.2,-.6,1.95),Vector3(.2,5.8,1.6),.08,P.CHROME,1.,7)
	g.box(Vector3(.2,4.6,1.7),Vector3(.5,.8,.5),"4b4a46")
	for k in 5:g.solid(Vector3(.2+.4*sin(k*2.),.08,2.1+.3*cos(k*2.)),Vector3(.5,.18,.4),ROCK[2],.5,Vector3(0,k,0),6)
	b.wall(p,yaw,Vector2(1.3,1.9))

# ---- blue hole -------------------------------------------------------------
static func hole(b):
	# The digger that stayed too long: roof, boom and bucket above the water.
	var p=Vector2(112,-68)
	var g=at(b,p,.5,-3.1)
	var old=P.turn(g,Vector3.ZERO,Vector3(.1,0,-.16))
	g.box(Vector3(0,.5,0),Vector3(4.6,1.9,3.8),PLANT)
	g.box(Vector3(1.4,1.9,.9),Vector3(1.5,1.4,1.5),PLANT)
	for v in [[1.4,1.68,1.2,.05],[2.18,.9,.05,1.2]]:g.box(Vector3(v[0],2.,v[1]),Vector3(v[2],.9,v[3]),"26333a")
	P.tube(g,[Vector3(1.8,1.,-.6),Vector3(4.4,5.4,-.6),Vector3(7.4,5.8,-.6)],.42,"a07c35",6)
	P.tube(g,[Vector3(7.4,5.8,-.6),Vector3(9.4,2.6,-.6)],.32,"a07c35",6)
	g.rod(Vector3(2.4,1.4,-.6),Vector3(5.,4.6,-.1),.14,P.CHROME,1.,7)
	g.solid(Vector3(9.6,1.8,-.6),Vector3(1.7,1.6,1.7),"6d5a34",.6,Vector3(0,0,.5),4)
	for k in 5:g.solid(Vector3(10.1,1.,-1.2+k*.32),Vector3(.2,.6,.2),"5a5650",.2,Vector3(0,0,.3),4)
	P.ring(g,Vector3(0,1.5,0),3.4,.06,"9aa7a3",20)
	g.frame=old
	# The pump raft at the end of the jetty, hose back to the shore.
	W.skirt_at(b,b.plan.JETTY,-2.4)
	for k in 7:W.lay(b,"span 50 %d"%[0,1,3,0,2,1,0][k],func(g2):W.span(g2,4.4,[0,1,3,0,2,1,0][k]),Vector2(77.4+k*2.4,-63.5),0.,"shells",-2.38)
	p=Vector2(97.4,-63.4)
	g=wood(b,p,0.,-2.9)
	for s in [-1,1]:
		for k in 3:g.rod(Vector3(-1.6+k*1.6,.0,s*1.5-.6),Vector3(-1.6+k*1.6,.0,s*1.5+.6),.42,["4a6a78","8a4a34","4a6a78"][k],1.,10)
	for k in 8:g.box(Vector3(-2.2+k*.63,.5,0),Vector3(.58,.12,4.2),W.TIMBER[k%4])
	g=at(b,p,0.,-2.35)
	g.box(Vector3(0,.55,0),Vector3(1.7,1.,1.1),"5f7a4f")
	g.rod(Vector3(-1.,.6,0),Vector3(-1.5,.6,0),.42,"55504a",1.,12)
	var hose=[Vector3(-1.4,.5,.3)]
	for k in 9:hose.append(Vector3(-3.-k*2.4,.12+.05*(k%2),1.3+.35*sin(k*1.3)))
	P.tube(g,hose,.15,"9c5a2f",7)
	b.wall(p,0.,Vector2(2.2,2.))
	# Warning stripes of old water levels, a line of clothes on the sand.
	for v in [[82,-49,.3,0],[74.6,-80,1.2,2]]:W.fallen(b,Vector2(v[0],v[1]),v[2],v[3])
	for k in 6:
		var q=Vector2(77.4+.7*sin(k*2.),-57.4+k*.95)
		if b.area.inside(q):earth(b,q,k,b.area.height(q)).box(Vector3(0,.05,0),Vector3(.55,.07,.4),["6a7f86","8a4a38","cfc8b6"][k%3],Vector3(0,k*.7,0))

# Shore of the lake, laid on the pit floor two steps below the rim.
static func shoreline(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		if not b.wet((a+c)*.5+out*2.5):continue
		var n=maxi(1,int(a.distance_to(c)/2.))
		for k in n:
			var p=a+way*(k+.5)*a.distance_to(c)/n
			if b.area.inside(p+out*1.4):continue
			var y=b.area.height(p-out*.6)
			W.lay(b,"shore %d"%(k%4),func(g):
				for j in 3:g.solid(Vector3(.6*sin(j*2.4+k%4),-.16-.22*j,.1+j*.62),Vector3(1.5-.2*j,.7,1.1),Color(ROCK[(j+k)%4]).darkened(.12*j),.6,Vector3(0,j*2.+k%4,.1),6)
				for j in 3:g.solid(Vector3(-.8+j*.8,-.02,-.4+.2*sin(j*3.)),Vector3(.36,.2,.3),ROCK[j],.6,Vector3(0,j,0),5),p,-way.angle()+(0. if Vector2(0,1).rotated(way.angle()).dot(out)>0. else PI),"stock",y)
	# The far end of the lake runs under a wall of rock.
	for k in 14:
		var p=Vector2(172+3.*sin(k*2.),-90+k*3.6)
		var g=earth(b,p,k*.7,-3.)
		g.solid(Vector3(0,2.+.6*sin(k),0),Vector3(6.,5.4+sin(k*2.),6.),ROCK[k%4],.7,Vector3(0,k,0),7)

# ---- blasting face ---------------------------------------------------------
static func face(b,plan):
	# Wired charges in the wall behind the ledge, all of them running to a box.
	var last=Vector3.ZERO
	var points=[[50,-136.6],[56,-138],[62,-137.6],[68,-136.8],[74,-135.4],[80,-134],[86,-132.8],[92,-131.]]
	for k in points.size():
		var p=Vector2(points[k][0],points[k][1])
		var g=at(b,p,.12)
		var y=1.2+.5*sin(k*2.)
		for j in 3:g.rod(Vector3(-.15+j*.15,y-.25,-.3),Vector3(-.15+j*.15,y+.25,-.3),.075,"a33a2a",1.,7)
		g.box(Vector3(0,y,-.22),Vector3(.52,.1,.1),"3b3a38")
		g.box(Vector3(.1,y+.36,-.24),Vector3(.12,.12,.06),"ff5a3a")
		var here=Vector3(p.x,y,p.y-.2)
		if k:
			var h=at(b,Vector2.ZERO)
			var mid=(here+last)*.5-Vector3(0,.6,0)
			h.rod(last,mid,.025,"d8a23a",1.,4)
			h.rod(mid,here,.025,"d8a23a",1.,4)
		last=here
	var box=Vector2(43,-129.6)
	var g=at(b,box,.5)
	g.box(Vector3(0,.35,0),Vector3(.6,.7,.45),"7a3a2a")
	g.rod(Vector3(0,.7,0),Vector3(0,1.15,0),.04,P.CHROME,1.,6)
	g.box(Vector3(0,1.16,0),Vector3(.55,.07,.07),"3b3a38")
	b.low(box,.5,Vector2(.35,.3))
	W.fallen(b,box+Vector2(.3,2.2),1.9,1)
	g=at(b,Vector2.ZERO)
	P.tube(g,[Vector3(43,.4,-129.8),Vector3(45,.05,-132.5),Vector3(48,.05,-135),Vector3(50,1.,-136.8)],.03,"d8a23a",4)
	# Siren mast and the board nobody obeys any more.
	var p=Vector2(98,-119.6)
	if b.open(p,[.4,.4],0.,.05):
		g=at(b,p)
		g.rod(Vector3.ZERO,Vector3(0,6.2,0),.12,"6f6a5f",.8,7)
		for s in [-1,1]:g.solid(Vector3(s*.5,6.1,0),Vector3(.8,.8,.8),RED,.4,Vector3(0,0,s*PI*.5),9)
		g.box(Vector3(0,2.2,.14),Vector3(1.5,1.,.07),"c9a23f")
		Plots.words(b,"SHOT 14:00\nCLEAR FACE",Vector3(p.x,2.2,p.y+.19),0.,.0052,"33302b")
		b.wall(p,0.,Vector2(.2,.2))
	for v in [[56,-128.6],[78,-126.6],[34,-125]]:
		p=Vector2(v[0],v[1])
		if b.open(p,[.3,.2],0.,.05):
			g=at(b,p)
			g.rod(Vector3.ZERO,Vector3(0,1.5,0),.05,"6f6a5f",1.,5)
			P.hazard(g,Vector3(0,1.4,.05),.9,.5,5)

# ---- tunnel ----------------------------------------------------------------
static func ore(g,n):
	for x in [-.7,.7]:
		for s in [-1,1]:g.solid(Vector3(x,.32,s*.5),Vector3(.5,.12,.5),"55504a",1.,Vector3(PI*.5,0,0),10)
	g.box(Vector3(0,.55,0),Vector3(2.,.16,1.1),"4b3f36")
	g.solid(Vector3(0,1.02,0),Vector3(1.8,.85,1.05),["7b4a34","6a5a45","70503c"][n],1.18,Vector3.ZERO,4)
	for k in 6:g.solid(Vector3(-.6+k*.24,1.45,.15*sin(k*2.)),Vector3(.6,.4,.6),ROCK[(k+n)%4] if n!=1 else "35322f",.6,Vector3(0,k,0),6)
	for s in [-1,1]:g.rod(Vector3(s*1.,.6,0),Vector3(s*1.3,.6,0),.07,P.IRON,1.,6)

static func tunnel(b,p):
	# Mountain over the portal. The mouth looks at the camera, seven metres wide.
	var g=earth(b,p)
	for k in 19:
		var x=-13.+k*1.45
		var high=5.6+2.4*cos(x*.16)+.8*sin(k*2.)
		if absf(x)<3.9:continue
		g.solid(Vector3(x,high*.5-.2,-6.4+.6*sin(k*3.)),Vector3(4.2,high,5.2),ROCK[k%4],.62,Vector3(0,k*1.3,0),7)
		if k%2:P.rock(g,Vector3(x,0,-3.2+.5*sin(k)),Vector3(1.9,1.3,1.5),ROCK[(k+1)%4],k)
	for k in 9:g.solid(Vector3(-5.+k*1.25,7.6+.7*sin(k*2.),-7.4),Vector3(3.4,3.2,5.4),ROCK[(k+2)%4],.6,Vector3(0,k*1.7,0),7)
	for s in [-1,1]:b.wall(p+Vector2(s*8.4,-5.2),0.,Vector2(4.6,2.6))
	g=wood(b,p)
	# Dressed stone ring with a date stone, timbers behind it going into the dark.
	for k in 13:
		var a=k*PI/12.
		g.box(Vector3(cos(a)*3.75,2.4+sin(a)*3.2,-3.4),Vector3(.95,.86,1.1),"a49b88" if k%2 else "918976",Vector3(0,0,a+PI*.5))
	for s in [-1,1]:
		for j in 4:g.box(Vector3(s*3.75,.32+j*.62,-3.4),Vector3(.95,.6,1.1),"918976" if j%2 else "a49b88")
		b.wall(p+Vector2(s*3.75,-3.4),0.,Vector2(.5,.6))
	g.box(Vector3(0,6.3,-3.2),Vector3(1.7,.9,.9),"b0a793")
	Plots.words(b,"1911",Vector3(p.x,6.3,p.y-2.72),0.,.0085,"4a443a")
	for j in 4:
		var z=-4.6-j*1.5
		for s in [-1,1]:g.box(Vector3(s*2.9,2.,z),Vector3(.34,4.,.34),Color("6b5642").darkened(.16*j))
		g.box(Vector3(0,4.1,z),Vector3(6.4,.36,.36),Color("6b5642").darkened(.16*j))
	g.box(Vector3(0,2.6,-10.2),Vector3(7.,5.2,.3),"14130f")
	for s in [-1,1]:g.box(Vector3(s*3.4,2.6,-7.2),Vector3(.3,5.2,6.),"1f1c18")
	# The last barricade: doors, bunks and carts, scratched from the inside.
	for k in 7:
		var x=-2.7+k*.9
		g.box(Vector3(x,1.1+.12*sin(k*2.),-5.4),Vector3(.82,2.2+.3*sin(k*3.),.16),["7a5a44","5f6a5a","8a7a5a"][k%3],Vector3(.06*sin(k),0,.09*sin(k*2.)))
		if k%2:for_scratch(g,Vector3(x,1.3,-5.3))
	g.box(Vector3(0,1.3,-5.2),Vector3(5.8,.22,.18),W.TIMBER[0],Vector3(0,0,.07))
	b.wall(p+Vector2(0,-5.4),0.,Vector2(3.4,.3))
	for s in [-1,1]:Plots.light(b,"embers",p+Vector2(s*4.6,-1.6),0.)
	b.wall(p+Vector2(0,-9.6),0.,Vector2(6.,1.))
	# Narrow rails out to the yard, three carts, one overturned.
	Base.track(b,[[-114,-121],[-114.4,-112],[-117.6,-100],[-124,-92],[-131,-88]])
	for v in [[-114.2,-114.6,1.6,0],[-119.6,-97.6,.95,1],[-108.4,-108,.3,2]]:
		var q=Vector2(v[0],v[1])
		if b.open(q,[1.1,.6],v[2],.0):
			W.lay(b,"ore %d"%v[3],func(h):ore(h,v[3]),q,v[2])
			b.wall(q,v[2],Vector2(1.1,.6))
	# Helmets on a board: one hook for every man still inside.
	var q=Vector2(-104.6,-116)
	g=wood(b,q,-.35)
	for s in [-1,1]:g.rod(Vector3(s*1.6,0,0),Vector3(s*1.6,2.4,0),.08,W.TIMBER[1],1.,6)
	g.box(Vector3(0,1.6,0),Vector3(3.6,1.5,.1),"6b5a48")
	for j in 3:
		for k in 7:
			if (j*7+k)%5==3:continue
			g.solid(Vector3(-1.5+k*.5,2.1-j*.48,.14),Vector3(.3,.2,.3),["c9a23f","b04a32","cfc8b6"][(j+k)%3],.6,Vector3(.9,0,0),8)
	b.wall(q,-.35,Vector2(1.8,.15))

static func for_scratch(g,p):
	for k in 4:g.box(p+Vector3(-.2+k*.1,.1*sin(k),0),Vector3(.03,.6,.02),"d1bfa0",Vector3(0,0,.12))

# ---- miners' lane ----------------------------------------------------------
# One company, one plan: the same two rooms of stone nine times over.
static func lane(b,plan):
	for i in plan.COTTAGES.size():
		var v=plan.COTTAGES[i]
		var p=Vector2(v[0],v[1])
		var yaw=deg_to_rad(v[2])
		if not Country.closed(b,"casa",p,yaw,7.2,5.2,2.7,i):continue
		Plots.words(b,str(i+1),Vector3(p.x,2.35,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,2.68),yaw,.008,"d8d2bd")
		if i%3==1:Plots.light(b,"chimney",p,yaw)
		# Low garden wall in front, with the gap at the door.
		var g=earth(b,p,yaw)
		for k in 7:
			var x=-3.6+k*1.2
			if k in [2,4] or b.area.road_gap(off(p,yaw,x,5.2))<.7:continue
			for j in 2:g.solid(Vector3(x,.22+j*.32,5.2),Vector3(1.1,.34,.44),ROCK[(k+j+i)%4],.86,Vector3(0,.1*sin(k*2.+j),0),5)
			b.low(off(p,yaw,x,5.2),yaw,Vector2(.6,.22))

# ---- saint's yard ----------------------------------------------------------
# Nine metres of a saint, freed to the waist. The rest is still a block with
# chisel rows, and somebody has begun to pray to it.
static func saint(b,p):
	var stone="b3aa97"
	var g=wood(b,p,.12)
	for j in 3:
		for i in 3:g.box(Vector3((i-1)*1.55,.75+j*1.15,-.1*j),Vector3(1.5,1.12,3.2-.2*j),Color(stone).darkened(.05*((i+j)%3)+.04))
	for k in 16:g.box(Vector3(-2.1+(k%8)*.6,.9+1.4*(k/8),1.56),Vector3(.07,1.2,.06),"8f8674",Vector3(0,0,.35))
	g.solid(Vector3(0,4.9,-.2),Vector3(3.1,2.6,1.9),stone,.86,Vector3.ZERO,10)
	for k in 7:g.solid(Vector3(-1.2+k*.4,4.7,.72+.1*sin(k*2.)),Vector3(.3,2.6,.36),Color(stone).darkened(.05*(k%2)),.7,Vector3(.04,0,.05*(k-3)),6)
	for s in [-1,1]:
		g.rod(Vector3(s*1.35,5.7,-.1),Vector3(s*1.6,4.4,.7),.46,stone,.8,8)
		g.rod(Vector3(s*1.6,4.4,.7),Vector3(s*.2,5.1,1.35),.36,stone,.7,8)
	g.solid(Vector3(0,5.45,1.45),Vector3(.5,.9,.34),stone,.5,Vector3(.15,0,0),7)
	g.solid(Vector3(0,6.35,-.15),Vector3(1.1,.6,1.),stone,.9)
	g.solid(Vector3(0,7.35,0),Vector3(1.45,1.7,1.5),stone,.82,Vector3.ZERO,11)
	g.solid(Vector3(0,7.3,.72),Vector3(.24,.5,.3),"bdb4a1",.5,Vector3.ZERO,5)
	for s in [-1,1]:g.box(Vector3(s*.3,7.5,.72),Vector3(.26,.08,.1),"6b6456")
	g.box(Vector3(0,6.95,.7),Vector3(.4,.06,.1),"6b6456")
	# Half of the head is still raw stone.
	g.box(Vector3(.75,7.9,-.2),Vector3(.9,1.7,1.6),"9a917f",Vector3(0,.1,-.08))
	for s in [-1,1]:P.tube(g,[Vector3(s*.72,8.,.1),Vector3(s*.95,6.9,.1),Vector3(s*1.35,6.,.1)],.3,Color(stone).darkened(.04),6)
	P.ring(g,Vector3(0,8.7,-.5),1.15,.1,"c9a24a",18,Vector3.BACK,.2,PI-.5)
	# Scaffold on the left, planks at two heights.
	for x in [-3.6,-2.4]:
		for z in [-1.4,1.7]:g.rod(Vector3(x,0,z),Vector3(x,7.6,z),.07,"7a6447",1.,5)
	for y in [2.6,5.4]:
		for k in 3:g.box(Vector3(-3.3+k*.35,y,.15),Vector3(.32,.08,3.5),W.TIMBER[k])
		for z in [-1.4,1.7]:g.rod(Vector3(-3.7,y,z),Vector3(-2.2,y,z),.05,"7a6447",1.,4)
	P.ladder(g,Vector3(-3.,0,2.7),Vector3(-3.,5.6,1.8),.5,13,"7a6447")
	g.rod(Vector3(-3.6,.2,1.7),Vector3(-3.6,5.2,-1.4),.05,"7a6447",1.,4)
	b.wall(p,.12,Vector2(2.4,1.65))
	b.wall(off(p,.12,-3.,.1),.12,Vector2(.75,1.7))
	# Candles, helmets and photographs at its foot.
	for k in 17:
		var q=Vector3(-1.9+k*.24,0,2.1+.32*absf(sin(k*2.)))
		g.rod(q,q+Vector3(0,.16+.12*absf(sin(k*1.7)),0),.045,"d8d0b8",1.,5)
		g.solid(q+Vector3(0,.3+.1*absf(sin(k*1.7)),0),Vector3(.06,.13,.06),"ffb347",.1,Vector3.ZERO,4)
	for k in 4:g.solid(Vector3(-1.4+k*.95,.1,3.),Vector3(.32,.22,.36),["c9a23f","b04a32"][k%2],.6,Vector3(0,k,.2),8)
	Plots.light(b,"embers",off(p,.12,0,2.3),0.)
	for v in [[-1.6,5.4,.2,0],[1.4,5.8,-.1,2],[3.9,4.4,.6,1]]:W.fallen(b,p+Vector2(v[0],v[1]),v[2],v[3])

# Sawn blocks in staggered rows: a maze with lanes of four metres.
static func block(g,n):
	var c=Color(["a39a88","938a78","aaa190"][n%3])
	var h=[1.35,2.3,1.35,1.9][n]
	for x in [-.8,.8]:g.box(Vector3(x,.09,0),Vector3(.24,.18,1.9),"5a4433")
	g.box(Vector3(0,.18+h*.5,0),Vector3(2.8,h,1.7),c)
	for k in 7:g.box(Vector3(-1.2+k*.4,.18+h*.5,.86),Vector3(.05,h*.94,.04),c.darkened(.16))
	g.box(Vector3(1.05,.18+h*.92,.6),Vector3(.8,h*.2,.6),c.lightened(.05),Vector3(.05,.2,.04))
	g.box(Vector3(-.5,.18+h*.62,.88),Vector3(.7,.34,.03),"b04a32" if n%2 else "4a6a78")
	if n==1:g.box(Vector3(.1,.18+h+.02,0),Vector3(2.2,.05,1.2),"7f8a5a")
	for k in 4:g.solid(Vector3(-1.5+k*1.,.1,1.05+.2*sin(k*2.)),Vector3(.4,.22,.3),c.darkened(.05),.6,Vector3(0,k,0),5)

static func yard(b,plan):
	var no=0
	for j in 5:
		for i in 9:
			no+=1
			var p=Vector2(24.+i*7.4+3.7*(j%2),43.+j*6.6)
			if b.area.district(p).name!="SAINT'S YARD" or p.distance_to(Vector2(54,52))<8.4 or p.distance_to(Vector2(33,58))<6. or (no*7)%11==4:continue
			var yaw=.07*sin(no*3.)+(PI*.5 if no%5==2 else 0.)
			if not W.clear(b,p,Vector2(1.5,1.),yaw,.5,1.):continue
			W.lay(b,"block %d"%(no%4),func(g):block(g,no%4),p,yaw,"shells")
			if no%4 in [1,3]:b.wall(p,yaw,Vector2(1.42,.9))
			else:b.low(p,yaw,Vector2(1.42,.9))

# Timber derrick, a block with an angel's wing hanging in its chain.
static func derrick(b,p):
	var g=wood(b,p,.3)
	g.box(Vector3(0,.2,0),Vector3(2.2,.4,2.2),"5a4433")
	g.rod(Vector3(0,.3,0),Vector3(0,9.6,0),.24,"7a6447",.7,8)
	g.rod(Vector3(0,1.4,.2),Vector3(5.6,7.4,1.6),.18,"857050",.75,7)
	for v in [[-4.4,-3.2],[3.4,-4.2],[-3.6,4.]]:
		g.rod(Vector3(0,9.4,0),Vector3(v[0],0,v[1]),.03,"4b4a46",1.,4)
		g.solid(Vector3(v[0],.2,v[1]),Vector3(.6,.5,.6),ROCK[1],.8,Vector3.ZERO,6)
	g.rod(Vector3(0,9.4,0),Vector3(5.6,7.4,1.6),.035,"4b4a46",1.,4)
	g.rod(Vector3(5.6,7.3,1.6),Vector3(5.6,3.7,1.6),.035,"4b4a46",1.,4)
	g.box(Vector3(5.6,2.9,1.6),Vector3(1.5,1.5,1.1),"aaa190",Vector3(.1,.5,.08))
	for k in 6:g.solid(Vector3(5.6-.6+k*.24,3.1+.1*k,2.2),Vector3(.2,1.3-.1*k,.16),"bdb4a1",.5,Vector3(.1,.5,.2+.12*k),5)
	P.ring(g,Vector3(-.5,1.1,0),.55,.06,P.IRON,14,Vector3.RIGHT)
	b.wall(p,.3,Vector2(1.1,1.1))

# Pylons carry tubs from the plant to the tips, one tub dangles by one hook.
static func ropeway(b):
	var points=[Vector2(88,24),Vector2(103,38),Vector2(117,68),Vector2(123,87)]
	var tops=[]
	for i in points.size():
		var p=points[i]
		if b.area.road_gap(p)<.9 or not b.open(p,[.9,.9],0.,.05):
			var spot=b.area.roadside(p,1.6)[0]
			if b.open(spot,[.9,.9],0.,.05) and b.area.inside(spot):p=spot
			else:
				b.missed.append(["pylon",p])
				continue
		var g=at(b,p,.6)
		P.truss(g,Vector3.ZERO,Vector3(0,7.6,0),1.3,6,"6a5a45",.07,.4)
		g.box(Vector3(0,7.7,0),Vector3(3.2,.24,.3),"6a5a45")
		for s in [-1,1]:P.wheel(g,Vector3(s*1.4,7.9,0),.36,.12,P.RUST)
		b.wall(p,.6,Vector2(.75,.75))
		tops.append(p)
	for i in tops.size()-1:
		var a=tops[i]
		var c=tops[i+1]
		var side=a.direction_to(c).orthogonal()*1.3
		var g=at(b,(a+c)*.5)
		var half=(c-a)*.5
		for s in [-1,1]:
			var last=null
			for k in 9:
				var u=k/8.*2.-1.
				var q=Vector3(half.x*u+side.x*s,8.-1.1*(1.-u*u),half.y*u+side.y*s)
				if last!=null:g.rod(last,q,.03,"3b3a38",1.,4)
				last=q
				if k==(3 if s<0 else 6):
					var lean=.5 if i==1 and s<0 else .04
					g.rod(q,q-Vector3(0,1.,0),.05,P.IRON,1.,4)
					g.solid(q-Vector3(0,1.5,0),Vector3(1.2,.9,1.),P.RUST,1.2,Vector3(0,-half.angle(),lean),4)

# ---- outside ---------------------------------------------------------------
# To the north the rock face stands in rising benches, elsewhere spoil, scrub
# and boulders. Nothing tall between the camera and the pit.
static func edge(b):
	Country.round_(b,3.6,func(p,out,yaw,_l,k,i):
		if b.wet(p+out*2.) or Pine.tarred(b,p+out*2.):return
		var north=out.y<-.25 and p.y<-50.
		for row in (4 if north else 3):
			var q=p+out*(1.7+row*3.4)
			if b.area.inside(q) or b.area.edge_gap(q)<(1.2 if row==0 else 2.2):continue
			if p.distance_to(Vector2(-114,-126))<13. and p.y<-118.:continue
			var n=(k*3+i*5+row)%4
			if north:
				var high=[2.8,5.4,7.6,9.4][row]+.7*sin(k*2.+i)
				if p.x<-86.:high*=.75
				earth(b,q,yaw+.1*sin(k*3.)).solid(Vector3(0,high*.5-.2,0),Vector3(5.,high,4.4),ROCK[n],.78,Vector3(0,.2*sin(k*2.),0),6)
				if row==0:
					var g=earth(b,q,yaw)
					for j in 3:g.box(Vector3(-1.4+j*1.3,high*.45,1.9 if out.y<0. else -1.9),Vector3(1.2,high*(.7+.1*sin(j*2.+k)),.7),ROCK[(n+j)%4],Vector3(-.08,.1*sin(j+k),0))
				continue
			if n==0:Props.draw(earth(b,q,yaw),"boulder",[.9+.3*sin(k*2.)],k*2.3)
			elif n==2:Props.draw(earth(b,q,yaw),"heap",[["6b5a48","857d71","5f564b"][k%3],1.3+.5*row],k)
			elif n==3 and row:Props.tree(earth(b,q,yaw),"snag",W.ceiling(b,q,b.area.edge_gap(q),4.6),k*1.3)
			else:Pine.shrub(b,q))
