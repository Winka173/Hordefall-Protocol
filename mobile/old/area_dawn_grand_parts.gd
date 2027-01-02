extends RefCounted
# The eight outer districts of Dawn Field, see area_dawn_grand.gd. Pieces follow
# the height of the ground they stand on. With a yaw of 0 local x runs to the
# right and z towards the camera.
const D=preload("res://old/area_dawn_parts.gd")
const Camp=preload("res://old/area_dawn_camp.gd")
const K=preload("res://old/area_modern.gd")
const P=preload("res://old/landmark_parts.gd")
const Fort=preload("res://old/area_fort_kit.gd")
const Yard=preload("res://old/area_suburb_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Garage=preload("res://old/garage.gd")
const Geo=preload("res://old/geometry.gd")
const WHITE="cfcbbd"
const STEEL="6d7472"
const CONC=["8b867a","7f7a6f","969085"]

static func steel(b,p,yaw=0.):return D.at(b,p,yaw,b.area.height(p))
static func earth(b,p,yaw=0.):return D.earth(b,p,yaw,b.area.height(p))
static func cast(b,p,yaw=0.):return K.cast(b,p,yaw,b.area.height(p))
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func hash_(a,c):return D.hash_(a,c)

static func build(b,plan):
	jam(b,plan)
	hill(b,plan)
	arsenal(b,plan)
	solar(b)
	tents(b)
	cargo(b,plan)
	bones(b)
	quarters(b,plan)
	# The gates of the first fence are check points inside the field now.
	for v in [[92,-146],[-160,-13],[-68.6,125],[131.6,56.6]]:D.gate(b,Vector2(v[0],v[1]))

# ---- the last jam ----------------------------------------------------------
# Everybody drove east and nobody got off the bank. Two rows stand bumper to
# bumper on the outer lanes; tanks pushed the middle free on the last day.
const CARS=["sedan","hatch","wagon","suv","van","pickup","minibus","taxi","coupe","sedan","suv"]
static func jam(b,plan):
	var tints=["8f3f30","b8a27a","6f7f86","4f6b72","8a8a80","c0b8a4","3f4d5c","7a4a52","9a7c3a"]
	var k=0
	var x=-119.
	while x<85.:
		k+=1
		x+=5.9
		if absf(x+66.)<5.6 or absf(x+20.)<1.6 or absf(x-52.)<1.6:continue
		for l in 2:
			if b.rng.randf()<.1:continue
			var y=(-4.1 if l==0 else 4.1)+b.rng.randf_range(-.2,.3)*(1 if l else -1)
			var long=x+l*1.7+b.rng.randf_range(-.25,.25)
			var p=Vector2(long,plan.crown(long)+y)
			var turn=atan2(1.,plan.crown(long+1.)-plan.crown(long))+b.rng.randf_range(-.07,.07)
			var kind=CARS[b.rng.randi_range(0,CARS.size()-1)]
			var state=[1,1,1,2,2,3][b.rng.randi_range(0,5)]
			if k in [10,27] and l==k%2:kind=["box","army"][int(k==27)]
			D.machine(b,kind,p,turn,state,tints[b.rng.randi_range(0,8)] if kind!="army" else "6b6a4c",tints[b.rng.randi_range(0,8)])
			if b.rng.randf()<.3:
				# What the people put down when they began to walk.
				var q=p+Vector2(b.rng.randf_range(-1.5,1.5),(1. if l==0 else -1.)*1.7)
				if b.open(q,[.5,.4],0.,.05):Camp.suitcase(steel(b,q,k*.8+l),Vector3.ZERO,0.,k+l*3,true)
	# Guard rails on both shoulders. Every so often one is torn away.
	for s in [-1,1]:
		var n=66
		for i in n:
			var u=-124.+i*3.2
			var p=Vector2(u,plan.crown(u)+s*6.3)
			if i%8 in [3,4] or s>0 and absf(u+66.)<6.5 or absf(u-28.)<2.6 or b.area.height(p)<.8 or not b.open(p,[1.4,.1],0.,.0):continue
			var yaw=-atan2(plan.crown(u+1.)-plan.crown(u),1.)
			var g=steel(b,p,yaw)
			for v in [.42,.66]:g.box(Vector3(0,v,0),Vector3(3.24,.17,.07),"8b8d84" if v<.5 else "9a9c93",Vector3(.25 if v<.5 else -.25,0,0))
			g.box(Vector3(-1.5,.36,-s*.08),Vector3(.12,.74,.12),"5d635f")
			b.low(p,yaw,Vector2(1.62,.12))
	# A sign bridge: two arrows still alight over the lanes that did not move.
	for v in [[-20.,1],[52.,0]]:
		var mid=plan.crown(v[0])
		for s in [-1,1]:
			var p=Vector2(v[0],mid+s*6.9)
			var g=steel(b,p)
			g.box(Vector3(0,.3,0),Vector3(.9,.6,.9),CONC[0])
			g.rod(Vector3(0,.5,0),Vector3(0,6.2,0),.17,STEEL,.9,8)
			b.wall(p,0.,Vector2(.45,.45))
		var g=D.at(b,Vector2(v[0],mid),0.,b.area.height(Vector2(v[0],mid)))
		P.truss(g,Vector3(0,6.2,-7.),Vector3(0,6.2,7.),.6,10,STEEL,.05)
		for l in 4:
			g.box(Vector3(.4,6.1,(l-1.5)*2.75),Vector3(.16,1.4,2.2),"1f3a33")
			var on=l==v[1]
			for t in [-1,1]:g.box(Vector3(.5,6.1,(l-1.5)*2.75),Vector3(.03,1.2,.2),"ffb23e" if on else "a04a34",Vector3(t*(.7 if not on else .35),0,0))
	# Steps up the grass where most of them left the road.
	for j in 11:
		var y=-160.6+j*.5
		var g=cast(b,Vector2(28,y))
		g.box(Vector3(0,-.12,0),Vector3(2.8,.34,.52),CONC[j%3])
		if j%5==0:
			for s in [-1,1]:steel(b,Vector2(28+s*1.5,y)).rod(Vector3.ZERO,Vector3(0,1.,0),.05,WHITE,1.,5)
	# Under the bank run two old culverts, their mouths face the camera.
	for u in [-44.,6.,68.]:
		var p=Vector2(u,-155.4)
		var g=K.cast(b,p,0.)
		g.box(Vector3(0,.8,-.7),Vector3(5.,1.8,.6),CONC[1])
		g.box(Vector3(0,1.75,-.6),Vector3(5.3,.2,.8),CONC[2])
		g.solid(Vector3(0,.75,-.36),Vector3(1.5,.1,1.5),"1b1a1c",1.,Vector3(PI*.5,0,0),14)
		for j in 5:g.rod(Vector3((j-2)*.3,.05,-.28),Vector3((j-2)*.3+(.1 if j==3 else 0.),1.45,-.28),.03,"7b4a30",1.,4)
		for s in [-1,1]:g.box(Vector3(s*2.5,.5,.1),Vector3(.35,1.,1.4),CONC[0],Vector3(0,s*.3,0))
		b.wall(p+Vector2(0,-.7),0.,Vector2(2.5,.4))

# ---- radar hill ------------------------------------------------------------
# The white dome is seen from every road in the west. Panels are gone where the
# shells went in, the dish behind them still points at the horizon.
static func hill(b,plan):
	dome(b,plan.HILL+Vector2(-5,-7),5.2)
	D.radar(b,Vector2(-180,-136),.8,5.)
	b.wall(Vector2(-180,-136),.8,Vector2(2.4,1.3))
	for v in [[-190,-118,10.],[-209,-133,-80.],[-184,-146,170.]]:D.nest(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),b.area.height(Vector2(v[0],v[1])))
	# A lattice mast with drums, and its cable house.
	var p=Vector2(-186,-126)
	var g=steel(b,p)
	P.truss(g,Vector3.ZERO,Vector3(0,12.,0),1.5,11,"9a5a3a",.06,.35)
	for v in [[8.,.7],[9.8,-.6]]:g.solid(Vector3(.5*signf(v[1]),v[0],.6),Vector3(1.5,.5,1.5),WHITE,1.,Vector3(PI*.5,v[1],0),14)
	g.solid(Vector3(0,12.2,0),Vector3(.3,.3,.3),"ff4a3a",1.,Vector3.ZERO,8)
	b.wall(p,0.,Vector2(.85,.85))
	var q=Vector2(-190.6,-136.)
	g=cast(b,q,.2)
	g.box(Vector3(0,1.3,0),Vector3(4.4,2.6,3.),"a39d8e")
	g.box(Vector3(0,2.7,0),Vector3(4.8,.2,3.4),"77726a")
	g.box(Vector3(.8,1.1,1.52),Vector3(1.1,2.1,.06),"4d5a52")
	g.box(Vector3(-1.,1.6,1.52),Vector3(1.2,.8,.06),"2b2d2c")
	for k in 3:g.box(Vector3(-1.,1.35+k*.24,1.57),Vector3(1.2,.06,.04),STEEL)
	b.wall(q,.2,Vector2(2.2,1.5))
	D.light(b,"mast",p,0.,12.)
	# Sand bags where the slope begins, the way they fell back: three lines.
	for ring in [[23.,9],[33.,11]]:
		for k in ring[1]:
			if k%4==2:continue
			var a=.2+k*1.9/ring[1]
			var r=plan.HILL+Vector2.from_angle(a)*ring[0]
			if b.area.road_gap(r)<1.2 or not b.open(r,[1.7,.5],-a+PI*.5,.1):continue
			P.sandbags(earth(b,r,-a-PI*.5),Vector3(-1.6,0,0),Vector3(1.6,0,0),3,"857a5c")
			b.low(r,-a-PI*.5,Vector2(1.7,.35))

static func dome(b,p,r):
	var g=cast(b,p)
	g.solid(Vector3(0,.8,0),Vector3(r*2.05,1.6,r*2.05),"a39d8e",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,1.65,0),Vector3(r*2.2,.16,r*2.2),"77726a",1.,Vector3.ZERO,16)
	g.box(Vector3(1.,.95,r*1.01),Vector3(1.3,1.9,.12),"4d5a52")
	var rings=[0.,.3,.62,.95,1.24,PI*.5]
	var n=14
	var at_=func(i,k):return Vector3(cos(rings[i])*cos(k*TAU/n)*r,1.7+sin(rings[i])*r,cos(rings[i])*sin(k*TAU/n)*r)
	for i in 5:
		for k in n:
			var o=.5*(i%2)
			var u=.5*((i+1)%2)
			var a=at_.call(i,k+o)
			var c=at_.call(i,k+1+o)
			var e=at_.call(i+1,k+u+(1. if o>0. else 0.))
			var f=at_.call(i+1,k+u+(1. if o>0. else 0.)-1.)
			for t in [[a,c,e],[a,e,f]]:
				var mid=(t[0]+t[1]+t[2])/3.
				var out=(mid-Vector3(0,1.7,0)).normalized()
				var gone=out.x>.25 and out.z>.1 and out.y<.86 and hash_(k*3.+i,7.)<.62 or hash_(k,i*5.)<.05
				if gone:
					g.rod(t[0],t[1],.05,"5d635f",1.,4)
					g.rod(t[1],t[2],.05,"5d635f",1.,4)
					continue
				Garage.face(g,t,Color("d6d2c4").darkened(.16*hash_(k+i*9.,3.)+.06*float(i==0)),out)
	# The dish inside shows through the holes.
	g=steel(b,p,.7)
	g.rod(Vector3(0,1.6,0),Vector3(0,4.,0),.3,"6d6a64",.8,8)
	g.solid(Vector3(0,4.4,.6),Vector3(4.6,.9,4.6),"9a958a",.3,Vector3(1.1,0,0),14)
	for v in [[0.,r,r*.42],[PI*.5,r,r*.42],[PI*.25,r*.92,r*.42],[-PI*.25,r*.92,r*.42]]:b.wall(p,v[0],Vector2(v[1],v[2]))
	for k in 7:
		var q=p+Vector2(4.5+k*.7,3.6+2.*sin(k*2.))
		if b.open(q,[.5,.5],0.,0.):Garage.face(steel(b,q,k),[Vector3(-.9,.05,-.5),Vector3(.9,.09,-.4),Vector3(.1,.2,.9)],"cfcbbd",Vector3.UP)

# ---- the arsenal -----------------------------------------------------------
# The west road was cut two metres into the ground so that nothing that blows
# up can reach the field. Doors of four stores open into the cutting.
const STORES=[-236.,-214.,-196.,-184.]
static func arsenal(b,plan):
	for s in [-1,1]:
		var x=-246.
		while x<-173.:
			var u=x
			x+=2.4
			var p=Vector2(u,plan.cut(u)+s*7.3)
			var deep=-b.area.height(Vector2(u,plan.cut(u)+s*5.))
			if deep<.35 or absf(u-plan.ARM)<5.7 or plan.STEPS.any(func(v):return v[1]==s and absf(v[0]-u)<2.3):continue
			var yaw=-.137
			var g=K.cast(b,p,yaw)
			var tint=Color(CONC[int(hash_(u,s)*3.)])
			g.box(Vector3(0,.15-deep*.5,s*.1),Vector3(2.38,deep+.35,.42),tint.darkened(.08))
			g.box(Vector3(0,.4,s*.12),Vector3(2.42,.2,.66),tint.lightened(.06))
			if s<0:
				g.box(Vector3(0,-deep*.5,-.12),Vector3(.12,deep,.06),tint.darkened(.25))
				g.box(Vector3(.6,-deep*.35,-.12),Vector3(.7,.5,.03),"6b6253")
			b.low(p,yaw,Vector2(1.24,.3))
			if int(u)%3==0:continue
			var h=D.at(b,p,yaw)
			h.rod(Vector3(-1.1,.45,s*.2),Vector3(-1.1,1.4,s*.2),.045,"b99a3f",1.,5)
			for v in [.95,1.4]:h.rod(Vector3(-1.1,v,s*.2),Vector3(1.2,v,s*.2),.035,"b99a3f",1.,4)
	# Side walls of the ramps that lead north and south.
	for s in [-1,1]:
		for k in 14:
			var y=-49.+k*4.
			for e in [-1,1]:
				var p=Vector2(plan.ARM+e*4.8,y)
				var deep=-b.area.height(Vector2(plan.ARM,y))
				if s>0 or deep<.35 or absf(y-plan.cut(p.x))<8.4:continue
				var g=K.cast(b,p,PI*.5)
				g.box(Vector3(0,.15-deep*.5,0),Vector3(3.98,deep+.35,.42),CONC[k%3])
				g.box(Vector3(0,.4,0),Vector3(4.02,.2,.6),CONC[2])
				b.low(p,PI*.5,Vector2(2.02,.3))
	# Steps cast into the slopes.
	for v in plan.STEPS:
		for k in 9:
			var p=Vector2(v[0],plan.cut(v[0])+v[1]*(7.1+k*.56))
			cast(b,p).box(Vector3(0,-.1,0),Vector3(2.9,.3,.58),CONC[(k+1)%3])
	for i in STORES.size():store(b,plan,STORES[i],i)
	# South of the road lie the older stores with their doors to the camera.
	for v in [[-244,16,0],[-208,30,1],[-190,14,0]]:igloo(b,Vector2(v[0],v[1]),v[2])
	for v in [["army",-212,-15.6,82,2],["semi",-190,-18.4,84,1],["apc",-234,-27.4,95,3],["jeep",-229.,-39,2,1],["mrap",-178,4,40,2],["tank",-172,-42,200,3]]:D.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4])
	Fort.rocket(b,Vector2(-219,-14.6),.3)
	Fort.bladder(b,Vector2(-180,28),.2,.5)
	D.nest(b,Vector2(-216,-34),deg_to_rad(200.))
	D.nest(b,Vector2(-232,-6),deg_to_rad(20.))

# A store in the north wall of the cutting. One door is open, its racks are bare.
static func store(b,plan,x,i):
	var y=plan.cut(x)-7.
	var g=K.cast(b,Vector2(x,y),-.137,-plan.DEEP)
	g.box(Vector3(0,1.7,0),Vector3(6.4,3.5,.7),"9a9484")
	g.box(Vector3(0,3.55,.1),Vector3(6.8,.3,1.1),"857f71")
	for s in [-1,1]:g.box(Vector3(s*3.,1.5,.6),Vector3(.45,3.,1.),"857f71")
	var wide=i==1
	g.box(Vector3(0,1.35,.36),Vector3(3.6,2.7,.06),"1b1a1c" if wide else "4d5a52")
	if wide:
		for s in [-1,1]:g.box(Vector3(s*2.6,1.35,1.),Vector3(1.8,2.7,.14),"4d5a52",Vector3(0,s*-.9,0))
		for k in 3:g.box(Vector3(0,.6+k*.8,.42),Vector3(3.,.06,.05),"6d6a64")
	else:
		for s in [-1,1]:
			g.box(Vector3(s*.9,1.35,.42),Vector3(1.7,2.6,.08),"56645b")
			for v in [.7,2.]:g.box(Vector3(s*.9,v,.48),Vector3(1.7,.14,.06),"6d7a70")
	P.hazard(g,Vector3(0,2.95,.4),3.6,.34,9)
	for k in 6:g.box(Vector3(-2.4,.3+k*.36,.38),Vector3(.5,.05,.04),"5d4d3b")
	b.wall(Vector2(x,y),-.137,Vector2(3.4,.5))
	# The earth over it, on the ground above.
	mound(b,Vector2(x,y-4.6),Vector2(3.5,3.6),1.5)
	D.light(b,"flood",Vector2(x+2.4,y+1.),0.)

static func mound(b,p,half,h):
	var g=earth(b,p)
	for k in 4:
		var u=1.-k*.17
		g.solid(Vector3(0,h*(k+.5)/4.,0),Vector3(half.x*2.2*u,h/4.+.12,half.y*2.2*u),["6b6a3e","737044","7a7446","6d6d40"][k],.86,Vector3(0,.2*k,0),12)
	for k in 6:P.grass(g,Vector3(cos(k*1.1)*half.x*.6,h*.8,sin(k*1.1)*half.y*.6),1.1,k%2>0)
	g=D.at(b,p)
	g.rod(Vector3(.8,h*.7,0),Vector3(.8,h+.9,0),.16,"8b867a",1.,8)
	g.solid(Vector3(.8,h+1.,0),Vector3(.7,.18,.7),"6d6a64",.5,Vector3.ZERO,8)
	b.wall(p,0.,half*.95)

static func igloo(b,p,open_):
	if not b.open(p,[5.2,5.],0.,.2):
		b.missed.append(["igloo",p])
		return
	mound(b,p+Vector2(0,-1.2),Vector2(4.8,3.8),2.7)
	var g=K.cast(b,p+Vector2(0,2.7))
	g.box(Vector3(0,1.5,0),Vector3(6.2,3.,.6),"9a9484")
	g.box(Vector3(0,3.05,0),Vector3(6.6,.26,.9),"857f71")
	g.box(Vector3(0,1.25,.32),Vector3(3.,2.4,.06),"1b1a1c" if open_ else "4d5a52")
	for s in [-1,1]:
		g.box(Vector3(s*3.7,.7,.9),Vector3(1.6,1.4,.4),CONC[1],Vector3(0,-s*.5,0))
		g.box(Vector3(s*(2.3 if open_ else .76),1.25,.44 if not open_ else .9),Vector3(1.4,2.3,.1),"56645b",Vector3(0,-s*(.9 if open_ else 0.),0))
	b.wall(p+Vector2(0,2.7),0.,Vector2(3.2,.45))
	b.keep(p+Vector2(0,5.),Vector2(1.6,1.6))

# ---- the solar field -------------------------------------------------------
# Rows of panels that never saw another morning. Bodies go round them, shots
# pass over. A helicopter came down across two rows.
static func solar(b):
	var crash=Vector2(-176,111)
	for j in 9:
		for i in 11:
			var p=Vector2(-244+i*7.4+(j%2)*1.2,97+j*6.8)
			if (i*5+j*3)%9==0 or not b.area.inside(p) or b.area.room(p)<5. or b.area.road_gap(p)<2.2 or p.distance_to(crash)<9. or p.x>-163.:continue
			if not b.open(p,[3.,.9],0.,.3):continue
			panels(b,p,i*7+j)
	Fort.heli(b,crash,deg_to_rad(124.),true)
	for k in 12:
		var q=crash+Vector2.from_angle(k*2.4)*(3.4+k*.42)
		if b.open(q,[.7,.5],0.,.05):steel(b,q,k*1.3).box(Vector3(0,.12,0),Vector3(1.4,.04,.9),["2b3f58","35485c","5d635f","3b332c"][k%4],Vector3(.15*sin(k),0,.12))
	# The converter house hums again as soon as somebody finds the switch.
	var p=Vector2(-190,136)
	if b.open(p,[3.4,1.6],0.,.2):
		var g=cast(b,p)
		g.box(Vector3(0,1.25,0),Vector3(6.4,2.5,2.8),"8f9a8c")
		g.box(Vector3(0,2.6,0),Vector3(6.8,.2,3.2),"6d6a64")
		for k in 4:
			g.box(Vector3((k-1.5)*1.5,1.2,1.42),Vector3(1.3,2.,.06),"5f6f66")
			g.box(Vector3((k-1.5)*1.5,1.9,1.47),Vector3(.7,.12,.02),"6fae62" if k%2 else "b5432e")
		b.wall(p,0.,Vector2(3.2,1.4))
		D.light(b,"flood",p+Vector2(0,1.6),0.)

static func panels(b,p,n):
	var key="dawn panels %d"%(n%4)
	if not b.stamps.has(key):
		var g=Geo.new()
		var v=n%4
		for x in [-2.2,2.2]:
			g.rod(Vector3(x,0,-.45),Vector3(x,1.45,-.45),.06,"8b8d84",1.,5)
			g.rod(Vector3(x,0,.4),Vector3(x,.75,.4),.06,"8b8d84",1.,5)
		for k in 4:
			var c=Vector3((k-1.5)*1.56,1.1,0)
			if v==1 and k==2:continue
			var tilt=Vector3(.72 if not (v==2 and k==0) else 1.3,0,.0 if v!=3 or k else .22)
			var old=P.turn(g,c,tilt)
			g.box(Vector3.ZERO,Vector3(1.5,.06,1.7),"b9bcb2")
			g.box(Vector3(0,.04,0),Vector3(1.42,.02,1.62),["24364f","2b3f58","223349"][(k+v)%3])
			for s in [-.36,0.,.36]:g.box(Vector3(s,.055,0),Vector3(.025,.012,1.62),"6f8296")
			for s in [-.4,0.,.4]:g.box(Vector3(0,.055,s),Vector3(1.42,.012,.025),"6f8296")
			if (k+v)%3==1:P.scab(g,Vector3(.2,.07,.2),.9,.1,"c9ccc4",k+v*2.)
			g.frame=old
		if Geo.lazy:g.dispatch()
		b.stamps[key]=[g,null,null,[]]
	b.own(p)
	b.copy(b.stamps[key],b.hard,p,0.,b.area.height(p))
	b.low(p,0.,Vector2(3.1,.55))

# ---- the tent city ---------------------------------------------------------
# Eight thousand people waited here for a seat. The buses made the last ring.
static func tents(b):
	var mid=Vector2(10,144)
	for k in 8:
		# Open to the north and to the south, where the path runs through.
		if k in [2,6]:continue
		var a=k*TAU/8.
		var p=mid+Vector2.from_angle(a)*Vector2(12.6,10.6)
		D.machine(b,"bus" if k%3 else "minibus",p,-a+(.12 if k%2 else -.1),[1,2,1,3,1,2,1,2][k],["b8a27a","6f7f86","8f3f30","c0b8a4"][k%4],"d8cfb6")
	# The fire in the middle of the ring still gives light.
	var g=earth(b,mid)
	for k in 9:g.solid(Vector3(cos(k*.7)*1.1,.14,sin(k*.7)*1.1),Vector3(.5,.32,.42),"6f675b",.7,Vector3(0,k,0),6)
	for k in 5:g.rod(Vector3(cos(k*1.3)*.8,.1,sin(k*1.3)*.8),Vector3(-cos(k*1.3)*.2,.7,-sin(k*1.3)*.2),.09,"3a2e26",.7,5)
	b.low(mid,0.,Vector2(.9,.9))
	D.light(b,"flood",mid+Vector2(0,1.4),0.)
	for v in [[-3.4,2.6,40],[3.6,2.2,-50],[3.2,-3.,220]]:b.add(["bench"],mid+Vector2(v[0],v[1]),deg_to_rad(v[2]),.1)
	Fort.marquee(b,Vector2(44,151),0.,Vector2(6.4,3.4),"b9ad8c",true)
	Fort.marquee(b,Vector2(-34,181),0.,Vector2(5.4,3.2),"a89f80",true)
	Fort.marquee(b,Vector2(84,179),0.,Vector2(6.,3.2),"b9ad8c",false)
	Camp.ward(b,Vector2(70,151),deg_to_rad(90.),Vector2(3.6,5.4))
	var tint=["bda880","7f8a62","c3ae86","4f7a78","a89f80","8f8064"]
	for j in 5:
		var y=[141.,149.5,157.5,176.,183.][j]
		for i in 26:
			var p=Vector2(-58+i*6.6+(j%2)*2.4,y+.7*sin(i*2.3))
			if p.distance_to(mid)<19. or not b.area.inside(p) or b.area.room(p)<3. or b.area.road_gap(p)<1.9 or b.area.district(p).name!="TENT CITY":continue
			var h=hash_(i*3.1,j*7.7)
			if h<.6:b.add(["tent",tint[(i+j*2)%6]],p,(PI*.5 if h<.12 else 0.)+.16*sin(i*1.7+j),.5)
			elif h<.7:b.add(["laundry"],p,h*9.,.3)
			elif h<.76:b.add(["bed"],p,h*30.,.3)

# ---- the cargo city --------------------------------------------------------
# A sorting hall on a floor as high as a lorry's bed. Its roof was sold for
# scrap before the end, so only the frames stand.
static func cargo(b,plan):
	var box=plan.HALL
	var c=box.get_center()
	var hx=box.size.x*.5
	var hz=box.size.y*.5
	var top=plan.FLOOR
	# Edge of the floor, open where a ramp runs up.
	for s in [-1,1]:
		for k in 16:
			var x=(k+.5)*3.-hx
			var ramp=absf(absf(x)-15.)<2.9
			var p=c+Vector2(x,s*(hz+.12))
			if ramp:continue
			var g=K.cast(b,p,0. if s>0 else PI)
			g.box(Vector3(0,top*.5,0),Vector3(3.,top,.4),CONC[k%3])
			g.box(Vector3(0,top-.12,.24),Vector3(2.9,.2,.1),"b99a3f" if k%2 else "3b3a38")
			if s<0:
				# The far side keeps its wall, with windows burst.
				g.box(Vector3(0,top+.5,0),Vector3(3.,1.,.26),"a29a88")
				g.box(Vector3(0,top+3.,0),Vector3(3.,.5,.26),"8d8676")
				for t in [-1,1]:g.box(Vector3(t*1.35,top+1.9,0),Vector3(.3,1.8,.26),"a29a88")
				if k%3:g.box(Vector3(.3,top+1.9,0),Vector3(1.6,1.7,.05),"4b6267")
				b.wall(p,0.,Vector2(1.5,.3))
			else:
				for t in [-.9,.9]:g.box(Vector3(t,.55,.34),Vector3(.3,.8,.24),"26282b")
				b.low(p,0.,Vector2(1.5,.24))
		for k in 8:
			var z=(k+.5)*3.-hz
			if absf(z)<3.4:continue
			var p=c+Vector2(s*(hx+.12),z)
			var g=K.cast(b,p,PI*.5)
			g.box(Vector3(0,top*.5,0),Vector3(3.,top,.4),CONC[k%3])
			g.box(Vector3(0,top+.55,0),Vector3(3.,1.1,.24),"a29a88")
			b.low(p,PI*.5,Vector2(1.5,.26))
	for x in [-15.,15.]:
		for s in [-1,1]:
			for e in [-1,1]:
				var p=c+Vector2(x+e*2.7,s*(hz+2.5))
				K.cast(b,p).box(Vector3(0,.35,0),Vector3(.24,1.,5.),CONC[1])
				b.low(p,0.,Vector2(.14,2.4))
	# Portal frames, light enough to see everybody under them.
	for k in 7:
		var x=k*8.-hx
		for s in [-1,1]:
			var p=c+Vector2(x,s*(hz-.5))
			var g=D.at(b,p,0.,top)
			g.box(Vector3(0,2.5,0),Vector3(.3,5.,.3),"8f4633" if k%2 else "7d3f30")
			b.wall(p,0.,Vector2(.22,.22))
		if k!=3:P.truss(D.at(b,c+Vector2(x,0),0.,top),Vector3(0,5.,-hz+.5),Vector3(0,5.,hz-.5),.5,12,"8f4633",.045)
	# Belts wind through the hall; what was on them is still there.
	for v in [[-13.,-5.,11.,0.],[9.,-5.,12.,0.],[-9.,4.6,9.,0.],[13.,4.6,8.,0.]]:
		var p=c+Vector2(v[0],v[1])
		var g=D.at(b,p,0.,top)
		var n=int(v[2]/1.4)
		for k in n:
			var x=((k+.5)/n-.5)*v[2]
			g.box(Vector3(x,.62,0),Vector3(v[2]/n-.04,.12,1.1),"2b2d2e")
			for s in [-1,1]:g.box(Vector3(x,.66,s*.6),Vector3(v[2]/n-.02,.2,.08),"b1833c")
			if k%2:
				for s in [-1,1]:g.box(Vector3(x,.3,s*.5),Vector3(.1,.6,.1),STEEL)
			var h=hash_(k,v[0])
			if h<.5:P.crate(g,Vector3(x,.68,0),Vector3(.7,.4+h*.6,.6),["8a7452","7a6a48","6b7052"][k%3],h*2.)
			elif h<.62:Camp.suitcase(g,Vector3(x,.68,0),h*9.,k,true)
		b.low(p,0.,Vector2(v[2]*.5,.7))
	for v in [[-19.,-8.6,0],[-6.,-9.6,1],[3.,-9.6,2],[20.,-9.,3],[-20.,8.,4],[2.4,8.6,5]]:rack(b,c+Vector2(v[0],v[1]),top,v[2])
	for v in [[-2.,-1.,30],[17.,.4,80]]:
		var p=c+Vector2(v[0],v[1])
		if b.open(p,[1.4,.8],0.,.1):lifter(b,p,deg_to_rad(v[2]),top)
	for x in [-15.,0.,15.]:D.light(b,"flood",c+Vector2(x,-hz+1.),0.)
	# Lorries backed up to the dock, then the yard with its crane.
	for v in [["semi",176,127.6,0,1],["box",168,125.,0,2],["box",183.6,125.,0,1],["semi",155,128.,0,3],["garbage",198,126.,0,1],["van",146,96,80,2],["semi",220,108,20,1],["pickup",232,112,70,1]]:D.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4],["8f4633","6f7f86","b8a27a","4f6b72"][int(v[1])%4],"c9bd96")
	Base.crane(b,Vector2(230,151),deg_to_rad(6.))

static func rack(b,p,top,n):
	if not b.open(p,[1.6,.6],0.,.05):return
	var g=D.at(b,p,0.,top)
	for x in [-1.4,0.,1.4]:
		for z in [-.42,.42]:g.box(Vector3(x,1.,z),Vector3(.09,2.,.09),"3f6a78")
	for y in [.3,1.1,1.9]:
		g.box(Vector3(0,y,0),Vector3(2.9,.07,.95),"a5603f")
		for j in 3:
			if (n+j+int(y*3))%3:g.box(Vector3(j*.92-.92,y+.27,.04*(j-1)),Vector3(.7,.46,.68),["8a7452","7a6a48","6b7052"][(j+n)%3],Vector3(0,.12*(j-1),0))
	b.wall(p,0.,Vector2(1.5,.5))

static func lifter(b,p,yaw,top):
	var g=D.at(b,p,yaw,top)
	g.box(Vector3(0,.65,-.2),Vector3(1.1,.7,1.7),"c08a2e")
	g.box(Vector3(0,1.05,-.8),Vector3(1.05,.5,.5),"3b3a38")
	for s in [-1,1]:
		for z in [-.75,.5]:g.rod(Vector3(s*.45,.3,z),Vector3(s*.65,.3,z),.3,"26232a",1.,10)
		g.rod(Vector3(s*.5,1.,-.6),Vector3(s*.45,2.1,-.3),.04,"3b3a38",1.,4)
		g.rod(Vector3(s*.5,.9,.6),Vector3(s*.45,2.1,.2),.04,"3b3a38",1.,4)
		g.box(Vector3(s*.3,1.3,.8),Vector3(.1,2.5,.12),"4d5147")
		g.box(Vector3(s*.3,.16,1.4),Vector3(.13,.06,1.2),"8b8d84")
	g.box(Vector3(0,2.12,-.05),Vector3(1.1,.06,.9),"c08a2e")
	P.crate(g,Vector3(0,.2,1.4),Vector3(1.,.8,.9),"8a7452",.1)
	b.low(p,yaw,Vector2(.75,1.3))

# ---- the boneyard ----------------------------------------------------------
# Old transports, cut up for parts. Every hull is one of a few shared meshes.
static func bones(b):
	for v in [["whole",184,9,8],["nose",206,4,-14],["tail",228,5,190],["ribs",240,44,80],["whole",186,48,186],["tail",216,46,30],["giant",236,-20,64]]:hull(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]))
	for v in [[196,20,30],[172,0,80],[220,18,160],[204,60,10],[156,20,95]]:wings(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	for v in [[176,-6,20],[179,-7,40],[198,28.8,100],[232,20,10],[222,56,200],[168,42,70]]:
		var p=Vector2(v[0],v[1])
		if not b.open(p,[1.1,2.],deg_to_rad(v[2]),.05) or b.area.road_gap(p)<1.4:continue
		var g=steel(b,p,deg_to_rad(v[2]))
		D.engine(g,Vector3(0,.62,0),false)
		b.low(p,deg_to_rad(v[2]),Vector2(.7,1.9))
	# The saw that opened them stands over the last cut.
	Base.gantry(b,Vector2(206,11),deg_to_rad(4.))
	for v in [["semi",150,2,10,2],["pickup",194,33.6,70,1],["garbage",246,30,0,2]]:D.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4],"b8a27a")

static func hull(b,kind,p,yaw):
	var s=1.32 if kind=="giant" else 1.
	var key="dawn hull "+kind
	if not b.stamps.has(key):
		var g=Geo.new()
		match kind:
			"whole","giant":
				D.body(g,-11.4,10.3,func(z,j):return z>8. and j in [2,3,4,5] or z<4. and z>1.6 and j in [2,3] or hash_(int(z*2.),j)<.05,[false,false],2.3)
				D.tail(g)
				if kind=="giant":
					var f=g.frame
					g.box(Vector3(0,4.42,.9),Vector3(4.4,.55,3.),D.HULL)
					for e in [-1,1]:
						g.frame=f*Transform3D(Basis.IDENTITY,Vector3(e*1.9,4.5,.8))
						D.wing(g,11.6,e<0,float(e),"8b8d84")
					g.frame=f
				else:
					for e in [-1,1]:D.plate(g,[Vector3(e*1.9,4.45,2.),Vector3(e*3.6,4.5,1.7),Vector3(e*3.3,4.5,-.9),Vector3(e*1.9,4.45,-1.)],.34,"8b8d84")
			"nose":D.body(g,-1.,10.3,func(z,j):return z>7.6 and j in [2,3,4,5] or hash_(int(z*2.),j+3.)<.08,[true,false],3.1)
			"tail":
				D.body(g,-11.4,-1.5,func(z,j):return hash_(int(z*2.),j+7.)<.1,[false,true],4.4)
				D.tail(g)
			"ribs":D.body(g,-6.,7.,func(z,j):return j in [1,2,3,4,5] or hash_(int(z*2.),j)<.3,[true,true],5.2)
		# Cradles of old sleepers under the belly.
		for z in ([-5.,5.] if kind in ["whole","giant"] else ([4.,7.] if kind=="nose" else ([-7.,-3.] if kind=="tail" else [-3.,4.]))):
			for y in 2:g.box(Vector3(0,.12+y*.24,z+.3*y),Vector3(3.4-.8*y,.24,.34),"5d4d3b",Vector3(0,.06*y,0))
		b.stamps[key]=g.mesh(Geo.Paint.AIRCRAFT)
	var node=MeshInstance3D.new()
	node.mesh=b.stamps[key]
	node.position=Vector3(p.x,0,p.y)
	node.rotation.y=yaw
	node.scale=Vector3.ONE*s
	b.arena.add_child(node)
	var span={"whole":[-8.,9.4],"giant":[-8.,9.4],"nose":[-1.,9.4],"tail":[-8.,-1.5],"ribs":[-6.,7.]}[kind]
	b.wall(off(p,yaw,0,(span[0]+span[1])*.5*s),yaw,Vector2(1.75,(span[1]-span[0])*.5)*s)

# Wings stacked flat on trestles, chest high: cover one can shoot over.
static func wings(b,p,yaw):
	if not b.open(p,[5.6,1.6],yaw,.2) or b.area.road_gap(p)<4.:
		b.missed.append(["wings",p])
		return
	var g=steel(b,p,yaw)
	for k in 3:
		var y=.42+k*.42
		var s=1.-k*.1
		D.plate(g,[Vector3(-5.6*s,y,1.4),Vector3(5.4*s,y,.7),Vector3(5.4*s,y,-.8),Vector3(-5.6*s,y,-1.3)],.26,["6f7466","8b8d84","7d827a"][k])
		D.plate(g,[Vector3(3.6*s,y+.02,.8),Vector3(4.5*s,y+.02,.75),Vector3(4.5*s,y+.02,-.85),Vector3(3.6*s,y+.02,-.9)],.29,"a5532f" if k!=1 else "b1833c")
	for x in [-4.,0.,4.]:g.box(Vector3(x,.14,0),Vector3(.3,.28,2.6),"5d4d3b")
	b.low(p,yaw,Vector2(5.4,1.3))

# ---- the family quarters ---------------------------------------------------
# Lawns, a pool without water, a water tower. The street of the people who
# worked here, left on an ordinary morning.
static func quarters(b,plan):
	Yard.tower(b,Vector2(225,-161))
	var c=plan.POOL
	# Rim of the pool: coping stones and rails, open at the shallow end.
	for s in [-1,1]:
		for k in 9:
			var p=c+Vector2((k+.5)*1.9-8.,s*5.25)
			var g=K.cast(b,p)
			g.box(Vector3(0,.08,0),Vector3(1.86,.2,.6),"b9b3a2" if k%2 else "aaa493")
			g.box(Vector3(0,-.6,-s*.22),Vector3(1.88,1.3,.12),"8fb4b6" if k%3 else "7fa0a4")
			b.low(p,0.,Vector2(.96,.3))
	for v in [-3.6,4.4]:
		var p=c+Vector2(9.6,v)
		K.cast(b,p).box(Vector3(0,.0,0),Vector3(.6,.5,2.2),"aaa493")
		b.low(p,0.,Vector2(.3,1.1))
	for k in 7:
		var p=c+Vector2(8.6+k*.7,1.+1.5*sin(k*2.1))
		cast(b,p,k).solid(Vector3(0,.08,0),Vector3(.9,.35,.7),"9a9484" if k%2 else "8fb4b6",.6,Vector3(.2,k,.1),6)
	var g=D.at(b,c+Vector2(-9.,-5.9))
	for s in [-.3,.3]:P.tube(g,[Vector3(s,0,0),Vector3(s,1.,0),Vector3(s,1.1,.5),Vector3(s,.2,.7)],.04,"c9ccc4",5)
	# A springboard over the deep end.
	g=K.cast(b,c+Vector2(4.,-6.4))
	g.box(Vector3(0,.5,-.3),Vector3(.8,1.,1.2),"b9b3a2")
	g.box(Vector3(0,1.08,.9),Vector3(.5,.08,3.4),"d9d4c4",Vector3(.05,0,0))
	b.low(c+Vector2(4.,-6.7),0.,Vector2(.45,.7))
	for v in [[-11.5,7.8,0],[-7.,8.4,1],[-1.,8.6,2],[6.5,8.4,0],[-12.,-8.4,2]]:
		var p=c+Vector2(v[0],v[1])
		if b.open(p,[1.6,1.6],0.,.1):
			Yard.lay(b,"terrace %d"%v[2],Yard.terrace.bind(v[2]),p,.3*v[2])
			b.low(p,0.,Vector2(.75,.75))
	# Behind the houses: a trampoline, grills, a garage row.
	for v in [[182,-170,0],[222,-168,1],[245,-128,0]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[1.9,1.9],0.,.2):
			Yard.lay(b,"trampoline %d"%v[2],Yard.trampoline.bind(v[2]),p,0.,"hard")
			b.low(p,0.,Vector2(1.7,1.7))
	for v in [[180,-160.4,0,0],[202.4,-161.,0,1],[241,-104,-90,2],[156,-107,90,3]]:
		var p=Vector2(v[0],v[1])
		var yaw=deg_to_rad(v[2])
		if not b.open(p,[1.9,2.5],yaw,.3) or b.area.road_gap(p)<3.:
			b.missed.append(["garage",p])
			continue
		Yard.lay(b,"garage %d"%v[3],Yard.garage.bind(v[3]),p,yaw)
		b.wall(p,yaw,Vector2(1.85,2.45))
	for v in [["sedan",186,-153.6,70,1],["wagon",220,-138,150,2],["suv",231,-114,0,1],["minibus",172,-104,4,1],["taxi",206,-94,75,3],["army",150,-147,100,2],["apc",178,-66,10,1],["sedan",160,-128,60,2]]:D.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4],["8f3f30","4f6b72","b8a27a","7a4a52"][int(v[1])%4])
	# The two outer pads.
	for v in [[190,-62,"26"],[-138,-148,"08"]]:Fort.pad(b,Vector2(v[0],v[1]),0.,6.4)
	D.windsock(b,Vector2(204,-71))
	D.windsock(b,Vector2(-146,-158))
