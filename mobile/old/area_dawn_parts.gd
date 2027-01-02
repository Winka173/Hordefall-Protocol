extends RefCounted
# Set pieces of Dawn Field. `b` is the builder in area_build.gd. With a yaw of 0
# local x runs to the right and z towards the camera, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Props=preload("res://old/street_props.gd")
const Garage=preload("res://old/garage.gd")
const Geo=preload("res://old/geometry.gd")
const HULL="6f7466"             # paint of the transports
const BELLY="8f8f82"
const BAND="a5532f"
const INSIDE="4a4a40"
const SHEET=["767c78","6d7370","7f837c","746a5c"]
const CONCRETE=["8b867a","7f7a6f","969085"]
const PAINT="cbc4ad"

static func at(b,p,yaw=0.,y=0.):return Parts.at(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,y,p.y),yaw)
	return b.shells
static func earth(b,p,yaw=0.,y=0.):
	b.own(p)
	b.arena.stock.at(Vector3(p.x,y,p.y),yaw)
	return b.arena.stock
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func turned(g,p,yaw=0.,y=0.):g.at(Vector3(p.x,y,p.y),yaw)
static func wall(b,p,yaw,x,z,hx,hz):b.wall(off(p,yaw,x,z),yaw,Vector2(hx,hz))
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
# Lights the air layer knows how to draw at night, see air.gd collect().
static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])

# ---- aircraft ----------------------------------------------------------------
# Stations of a transport from the tail to the nose: z, radius, height of the axis.
const LINE=[[-11.4,.3,4.15],[-9.6,.8,3.75],[-6.8,1.45,3.05],[-3.6,1.95,2.5],[6.6,1.95,2.4],[8.2,1.72,2.3],[9.5,1.15,2.1],[10.3,.3,1.95]]
const SIDES=14
static func station(z):
	for i in LINE.size()-1:
		if z<=LINE[i+1][0]:
			var u=clampf((z-LINE[i][0])/(LINE[i+1][0]-LINE[i][0]),0.,1.)
			return [lerpf(LINE[i][1],LINE[i+1][1],u),lerpf(LINE[i][2],LINE[i+1][2],u)]
	return [LINE.back()[1],LINE.back()[2]]
static func rim(z,j,torn=0.):
	var s=station(z)
	var a=j*TAU/SIDES
	return Vector3(cos(a)*s[0],s[1]+sin(a)*s[0],z+torn)

# A length of fuselage. `gone` says which plates are missing, `torn` which ends
# are ripped instead of cut at a frame.
static func body(g,from,to,gone,torn,n,burn=0.):
	var count=maxi(2,roundi((to-from)/1.3))
	for i in count:
		var z0=lerpf(from,to,float(i)/count)
		var z1=lerpf(from,to,float(i+1)/count)
		var mid=(z0+z1)*.5
		var s=station(mid)
		for j in SIDES:
			if gone.call(mid,j):continue
			var bite=[0.,0.,0.,0.]
			if i==0 and torn[0]:bite=[hash_(j,n)*1.1,hash_((j+1)%SIDES,n)*1.1,0.,0.]
			if i==count-1 and torn[1]:bite=[0.,0.,-hash_((j+1)%SIDES,n+3)*1.1,-hash_(j,n+3)*1.1]
			var q=[rim(z0,j,bite[0]),rim(z0,(j+1)%SIDES,bite[1]),rim(z1,(j+1)%SIDES,bite[2]),rim(z1,j,bite[3])]
			var a=(j+.5)*TAU/SIDES
			var out=Vector3(cos(a),sin(a),0)
			var tint=Color(HULL if sin(a)>-.3 else BELLY).darkened(.13*hash_(i*3+j,n)).lightened(.05*float(sin(a)>.6))
			if mid>2.2 and mid<3.4 and sin(a)>-.3:tint=Color(BAND).darkened(.12*hash_(i,j))
			if burn>0. and hash_(i,j*2+n)<burn:tint=tint.lerp(Color("2a2625"),.72)
			elif hash_(i*7,j+n)<.09:tint=tint.lerp(Color("7b4a30"),.45)
			Garage.face(g,q,tint,out)
			Garage.face(g,q.map(func(v):return v-out*.05),Color(INSIDE).darkened(.12*(j%3)),-out)
			# Windows along both sides, some still whole.
			if j in [0,6] and i%2==0 and mid<6. and mid>-6.:
				var c=(q[0]+q[1]+q[2]+q[3])*.25+out*.02
				g.box(c,Vector3(.05,.36,.34),"9fb4b0" if hash_(i,j)<.3 else "20282b")
		if i%2==0 or i==count-1:
			var z=z0 if i else z0+float(torn[0])*.6
			var last=null
			for j in SIDES+1:
				if gone.call(z+.1,j%SIDES) and gone.call(z+.1,(j+SIDES-1)%SIDES):
					last=rim(z,j)
					continue
				var p=rim(z,j)
				p.x*=.97
				if last!=null:g.rod(last,p,.05,"5c5e50",1.,4)
				last=p

static func glass(g):
	for v in [[-.95,-.45],[-.42,.42],[.45,.95]]:
		var a=[Vector3(v[0],3.75,8.05),Vector3(v[1],3.75,8.05),Vector3(v[1]*.86,2.98,9.12-absf(v[1])*.2),Vector3(v[0]*.86,2.98,9.12-absf(v[0])*.2)]
		Garage.face(g,a,"2b3f47",Vector3(0,.8,1))
	for s in [-1,1]:Garage.face(g,[Vector3(s*1.05,3.6,8.05),Vector3(s*1.62,2.95,7.7),Vector3(s*1.5,2.7,8.6),Vector3(s*.92,2.98,9.05)],"33484e",Vector3(s,.4,.5))
	g.box(Vector3(0,3.82,8.0),Vector3(2.2,.09,.14),"4d5147")

# Four corners of a wing or fin, a thickness, and rows of control flaps.
static func plate(g,q,thick,tint):
	var up=(q[2]-q[0]).cross(q[1]-q[0]).normalized()
	if up.y<-.2:up=-up
	var mid=(q[0]+q[1]+q[2]+q[3])*.25
	var top=q.map(func(v):return v+up*thick*.5)
	var low=q.map(func(v):return v-up*thick*.5)
	var c=Color(tint)
	Garage.face(g,top,c,up)
	Garage.face(g,low,c.darkened(.25),-up)
	for i in 4:
		var j=(i+1)%4
		Garage.face(g,[top[i],top[j],low[j],low[i]],c.darkened(.12),(q[i]+q[j])*.5-mid)

# One wing with its engines, from the root at the origin out to one side.
static func wing(g,span,whole,s=1.,tint=HULL):
	for k in 5:
		if not whole and k==4:break
		var x0=span*k/5.
		var x1=span*(k+1)/5.
		var w0=lerpf(2.3,1.2,k/5.)
		var w1=lerpf(2.3,1.2,(k+1)/5.)
		plate(g,[Vector3(s*x0,.02*x0,w0*.62),Vector3(s*x1,.02*x1,w1*.62),Vector3(s*x1,.02*x1,-w1*.55),Vector3(s*x0,.02*x0,-w0*.55)],.34-.04*k,Color(tint).darkened(.05*(k%2)))
		plate(g,[Vector3(s*(x0+.05),.02*x0-.03,-w0*.58),Vector3(s*(x1-.05),.02*x1-.03,-w1*.58),Vector3(s*(x1-.05),.02*x1-.12,-w1),Vector3(s*(x0+.05),.02*x0-.12,-w0)],.12,Color(tint).darkened(.18))
		if k<4:
			for i in 3:P.scab(g,Vector3(s*(x0+.6+i*.7),.02*x0+.22,.4*sin(i*4.+k)),.5,.14,"7b4a30" if i%2 else "3d3b3a",i+k*3.)
	if whole:plate(g,[Vector3(s*span*.92,.3,.8),Vector3(s*span,.32,.75),Vector3(s*span,.32,-1.1),Vector3(s*span*.92,.3,-1.2)],.36,BAND)
	for x in ([4.1,8.] if whole else [4.1]):engine(g,Vector3(s*x,-.25,.5),whole)

static func engine(g,p,blades=true):
	g.rod(p+Vector3(0,0,-1.9),p+Vector3(0,0,1.),.42,HULL,1.35,10)
	g.rod(p+Vector3(0,0,1.),p+Vector3(0,0,1.5),.56,"5c6056",.72,10)
	g.rod(p+Vector3(0,0,1.5),p+Vector3(0,0,1.95),.26,"3d3b3a",.3,8)
	g.box(p+Vector3(0,-.42,1.1),Vector3(.4,.22,.5),"26262a")
	for k in 4:
		var a=k*PI*.5+.5
		var d=Vector3(cos(a),sin(a),0)
		if not blades and k==1:continue
		g.box(p+d*.95+Vector3(0,0,1.62),Vector3(.24,1.5,.07),"35363a",Vector3(0,.3,a-PI*.5))
		g.box(p+d*1.62+Vector3(0,0,1.62),Vector3(.24,.2,.075),"d9a13f",Vector3(0,.3,a-PI*.5))

static func tail(g):
	plate(g,[Vector3(0,4.4,-6.6),Vector3(0,8.3,-9.9),Vector3(0,8.4,-11.6),Vector3(0,4.4,-11.)],.34,HULL)
	plate(g,[Vector3(.01,6.7,-8.5),Vector3(.01,7.6,-9.3),Vector3(.01,7.6,-11.45),Vector3(.01,6.7,-11.3)],.38,BAND)
	for s in [-1,1]:
		plate(g,[Vector3(s*.3,4.4,-8.9),Vector3(s*4.9,4.55,-9.7),Vector3(s*4.9,4.55,-11.),Vector3(s*.3,4.4,-11.3)],.2,Color(HULL).darkened(.08))
		plate(g,[Vector3(s*4.,4.56,-9.6),Vector3(s*4.95,4.58,-9.75),Vector3(s*4.95,4.58,-11.),Vector3(s*4.,4.56,-11.1)],.23,BAND)

# The last transport. It taxied out with its ramp still down and never left.
static func transport(b,p,yaw):
	var g=Geo.new()
	turned(g,p,yaw)
	body(g,-11.4,10.3,func(z,j):return z<-3.4 and z>-7.6 and j in [9,10,11,12],[false,false],1.7)
	glass(g)
	tail(g)
	# Wing box over the fuselage, both wings reach out from it.
	var f=g.frame
	g.box(Vector3(0,4.42,.9),Vector3(4.4,.55,3.),HULL)
	for s in [-1,1]:
		g.frame=f*Transform3D(Basis.IDENTITY,Vector3(s*1.9,4.5,.8))
		wing(g,11.6,true,float(s))
	g.frame=f
	# Undercarriage, nose wheel folded: the nose rests low on a jack.
	for s in [-1,1]:
		g.solid(Vector3(s*1.85,1.2,.4),Vector3(1.,1.1,4.4),HULL,.8,Vector3.ZERO,8)
		for z in [-.8,1.5]:
			g.rod(Vector3(s*1.75,.55,z),Vector3(s*2.2,.55,z),.55,"26232a",1.,14)
			g.rod(Vector3(s*2.2,.55,z),Vector3(s*2.23,.55,z),.26,"8b8678",1.,8)
	for s in [-.3,.3]:g.rod(Vector3(s-.12,.42,7.6),Vector3(s+.12,.42,7.6),.42,"26232a",1.,12)
	g.rod(Vector3(0,.5,7.6),Vector3(0,1.4,7.4),.1,"8b8678")
	# Loading ramp with ribs, and what was carried up it.
	plate(g,[Vector3(-1.35,.08,-9.7),Vector3(1.35,.08,-9.7),Vector3(1.35,1.2,-5.6),Vector3(-1.35,1.2,-5.6)],.14,"5c6056")
	for k in 7:g.box(Vector3(0,.22+k*.15,-9.3+k*.55),Vector3(2.5,.05,.09),"8b8678",Vector3(-.27,0,0))
	P.crate(g,Vector3(-.5,1.25,-4.9),Vector3(1.,.8,.8),"6b6a4c",.2)
	P.suitcase(g,Vector3(.7,.7,-7.3),"8c4a33",Vector3(-.27,.4,0))
	for k in 6:P.bag(g,Vector3([-2.2,1.9,-.6,2.6,-1.5,.8][k],0,[-9.2,-10.3,-11.6,-8.6,-12.4,-13.][k]),["8c4a33","3f6a78","6b7052","b1833c","5b4a3b","7a3f38"][k],k*1.7)
	g.build(b.arena,Geo.Paint.AIRCRAFT)
	for s in [-1,1]:wall(b,p,yaw,s*1.3,1.8,.75,8.4)
	wall(b,p,yaw,0,2.5,1.4,7.6)
	light(b,"mast",off(p,yaw,0,-10.8),yaw,6.9)
	light(b,"flood",off(p,yaw,0,-6.6),yaw+PI)

# The other one came down short of the runway and broke in three. People can
# walk through the middle piece, both ends are open and the roof is off.
static func crash(b,p,yaw):
	var g=Geo.new()
	turned(g,p,yaw,-.45)
	body(g,-3.2,5.6,func(z,j):return j in [9,10,11] or (j in [2,3,4,5] and z>-1.8 and z<4.6) or hash_(roundf(z*2.),j)<.06,[true,true],5.3,.4)
	turned(g,p,yaw)
	for k in 8:
		if k in [2,6]:continue
		g.box(Vector3(0,.03,-2.6+k*1.05),Vector3(2.3,.05,1.),"5f6156" if k%2 else "545549")
	for s in [-1,1]:
		for k in 3:
			if s>0 and k==1:continue
			seat(g,Vector3(s*1.02,0,-1.6+k*2.1),s)
		wall(b,p,yaw,s*1.85,1.2,.28,4.2)
	# Tail behind it, rolled on its side.
	var t=off(p,yaw,-2.6,-15.5)
	var turn=yaw+.42
	turned(g,t,turn)
	var f=g.frame
	g.frame=f*Transform3D(Basis.from_euler(Vector3(.06,0,.34)),Vector3(.4,-1.5,8.))
	body(g,-11.4,-4.4,func(z,j):return j in [9,10,11] or hash_(roundf(z*2.),j+4)<.05,[false,true],8.1,.25)
	tail(g)
	g.frame=f
	wall(b,t,turn,.5,1.2,1.35,2.9)
	wall(b,t,turn,0,-2.1,.7,1.2)
	# Nose ahead, turned away, cockpit burnt.
	var c=off(p,yaw,2.4,9.4)
	turn=yaw-.62
	turned(g,c,turn)
	f=g.frame
	g.frame=f*Transform3D(Basis.from_euler(Vector3(.05,0,-.2)),Vector3(0,-.75,-7.6))
	body(g,6.,10.3,func(z,j):return j in [10,11] or hash_(roundf(z*2.),j+9)<.08,[true,false],2.4,.55)
	glass(g)
	g.frame=f
	wall(b,c,turn,0,.5,1.7,2.3)
	# Wings lie where they tore off.
	var w=off(p,yaw,5.4,-1.)
	turned(g,w,yaw-.5,.5)
	wing(g,11.6,true)
	b.wall(off(w,yaw-.5,5.6,0),yaw-.5,Vector2(5.5,1.35))
	w=off(p,yaw,-4.6,2.6)
	turned(g,w,yaw+PI-.35,.36)
	wing(g,10.4,false)
	b.wall(off(w,yaw+PI-.35,4.2,0),yaw+PI-.35,Vector2(4.1,1.3))
	# One engine went on alone.
	var e=off(p,yaw,-6.4,13.6)
	turned(g,e,yaw+1.1)
	engine(g,Vector3(0,.5,0),false)
	b.wall(e,yaw+1.1,Vector2(.6,1.8))
	light(b,"embers",e,0.)
	for v in [[0,-5.6],[3.4,6.2],[7.6,1.4],[-1.,-12.4]]:light(b,"embers",off(p,yaw,v[0],v[1]),0.)
	g.build(b.arena,Geo.Paint.AIRCRAFT)
	# Plates, seats and luggage thrown forward along the slide.
	for k in 46:
		var x=b.rng.randf_range(-9.,9.)
		var z=b.rng.randf_range(-19.,17.)
		var q=off(p,yaw,x,z)
		if not b.open(q,[.6,.5],0.,.05) or b.area.road_gap(q)<.4:continue
		g=wood(b,q,b.rng.randf()*TAU,b.area.height(q))
		match k%6:
			0,1:
				var s=b.rng.randf_range(.7,1.5)
				g.solid(Vector3(0,.1,0),Vector3(s,.05,s*.8),Color(HULL).darkened(b.rng.randf()*.4),.8,Vector3(b.rng.randf_range(-.2,.2),0,b.rng.randf_range(-.2,.2)),5)
			2:seat(g,Vector3.ZERO,1)
			3:P.suitcase(g,Vector3(0,.16,0),["8c4a33","3f6a78","b1833c"][k%3],Vector3(PI*.5,0,.1))
			4:
				g.rod(Vector3(-.8,.09,0),Vector3(.7,.16,.2),.05,"5c5e50",1.,4)
				g.rod(Vector3(-.4,.09,.3),Vector3(.5,.2,-.3),.04,"8b8678",1.,4)
			5:P.bag(g,Vector3.ZERO,["6b7052","5b4a3b","7a3f38"][k%3],k)

static func seat(g,p,s):
	g.box(p+Vector3(0,.4,0),Vector3(.62,.1,.6),"7c5a3f")
	g.box(p+Vector3(s*.3,.75,0),Vector3(.1,.75,.6),"8f6a48",Vector3(0,0,-s*.12))
	for z in [-.22,.22]:g.rod(p+Vector3(-.2*s,0,z),p+Vector3(.2*s,.38,z),.03,"5c5e50",1.,4)

# ---- runway -------------------------------------------------------------------
const DIGITS={"0":[0,1,2,4,5,6],"1":[2,5],"2":[0,2,3,4,6],"3":[0,2,3,5,6],"4":[1,2,3,5],"6":[0,1,3,4,5,6],"8":[0,1,2,3,4,5,6]}
# Paint is a flat quad a little above the tar, broken where it has worn off.
static func stripe(b,p,yaw,hx,hz,tint=PAINT,wear=.12):
	var g=wood(b,p,yaw)
	var n=maxi(1,int(hx/1.1))
	var m=maxi(1,int(hz/1.1))
	for i in n:
		for j in m:
			if b.rng.randf()<wear:continue
			var x=((i+.5)/n*2.-1.)*hx
			var z=((j+.5)/m*2.-1.)*hz
			var w=hx/n*(1. if b.rng.randf()<.8 else .7)
			var d=hz/m*(1. if b.rng.randf()<.85 else .7)
			Garage.face(g,[Vector3(x-w,.026,z-d),Vector3(x+w,.026,z-d),Vector3(x+w,.026,z+d),Vector3(x-w,.026,z+d)],Color(tint).darkened(b.rng.randf()*.22+.1),Vector3.UP)

static func number(b,p,yaw,text):
	for i in text.length():
		var c=(i-(text.length()-1)*.5)*4.4
		for v in DIGITS[text[i]]:
			var s=[[0,-3.2,1.5,.35],[-1.2,-1.6,.35,1.5],[1.2,-1.6,.35,1.5],[0,0,1.5,.35],[-1.2,1.6,.35,1.5],[1.2,1.6,.35,1.5],[0,3.2,1.5,.35]][v]
			stripe(b,off(p,yaw,c+s[0],s[1]),yaw,s[2],s[3],PAINT,.08)

static func runway(b,r,names,dead=false):
	var lane=b.area.Lane.new(r.points)
	var worn=.34 if dead else .1
	var x=22.
	while x<lane.hi-22.:
		stripe(b,lane.at(x),lane.yaw(x),3.2,.22,PAINT,worn)
		x+=11.
	x=3.
	while x<lane.hi-3.:
		for s in [-1,1]:
			var p=lane.at(x,s*(r.half-.75))
			# No edge line where another strip or a taxiway opens.
			if b.area.roads.any(func(o):return not is_same(o,r) and o.half>1. and o.box.grow(4.).has_point(p) and b.gap_to(o,p)<.3):continue
			stripe(b,p,lane.yaw(x),2.6,.13,PAINT,worn*1.4)
		x+=5.4
	for e in 2:
		var from=5.5 if e==0 else lane.hi-5.5
		var yaw=lane.yaw(from)+(-PI*.5 if e==0 else PI*.5)
		for k in 8:
			var y=(k-3.5)*r.half*.23
			if absf(y)>.3:stripe(b,lane.at(from,y),lane.yaw(from),3.,.42,PAINT,worn)
		number(b,lane.at(from+(8.6 if e==0 else -8.6)),yaw,names[e])
		if not dead:
			for s in [-1,1]:stripe(b,lane.at(from+(31. if e==0 else -31.),s*3.2),lane.yaw(from),4.,.7,PAINT,worn)
	# Rubber of twenty years of landings.
	for k in (30 if dead else 70):
		var q=b.rng.randf_range(14.,lane.hi-14.)
		var y=b.rng.randf_range(-3.6,3.6)
		var g=wood(b,lane.at(q,y),lane.yaw(q)+b.rng.randf_range(-.03,.03))
		var l=b.rng.randf_range(2.4,5.)
		Garage.face(g,[Vector3(-l,.02,-.16),Vector3(l,.02,-.1),Vector3(l,.02,.1),Vector3(-l,.02,.16)],Color("3a3740"),Vector3.UP)

# Yellow guide line of a taxiway, with a hold bar where it meets a runway.
static func guide(b,r):
	var lane=b.area.Lane.new(r.points)
	var x=5.
	while x<lane.hi-4.:
		var p=lane.at(x)
		if not b.area.roads.any(func(o):return o.half>5. and b.gap_to(o,p)<.4):stripe(b,p,lane.yaw(x),1.25,.09,"b99a3f",.1)
		x+=2.6
	for e in [0,1]:
		x=0. if e==0 else lane.hi
		for k in 40:
			x+=.5 if e==0 else -.5
			if b.area.roads.all(func(o):return o.half<5. or b.gap_to(o,lane.at(x))>1.6):break
		if x<2. or x>lane.hi-2.:continue
		for s in [0.,.55]:stripe(b,lane.at(x+(s if e==0 else -s)),lane.yaw(x)+PI*.5,r.half-.5,.12,"b99a3f",.06)

# Edge lamps. The bulbs are small bodies, their pools on the tar one draw call.
static func bulb(b,p,yaw,tint,share,spots,bar=false):
	if not b.area.inside(p) or not bar and b.area.near_road(p).gap<.3 or not b.open(p,[.16,.16],0.,.25,true):return
	var on=b.rng.randf()<share
	var g=at(b,p,yaw)
	g.solid(Vector3(0,.07,0),Vector3(.34,.14,.34),"4d4b48",.8,Vector3.ZERO,8)
	g.rod(Vector3(0,.12,0),Vector3(0,.34,0),.05,"d9a13f",1.,5)
	var c=Color(tint)
	g.solid(Vector3(0,.42,0),Vector3(.22,.18,.22),c.lightened(.35) if on else Color("4a4c50"),.55,Vector3.ZERO,8)
	if on:spots.append([p,c])

static func lamps(b,rows,glows=[]):
	var spots=[]
	for row in rows:
		var r=row[0]
		var lane=b.area.Lane.new(r.points)
		var x=row[3]
		while x<lane.hi-1.:
			for s in [-1,1]:bulb(b,lane.at(x,s*(r.half+row[4])),lane.yaw(x),row[1],row[5],spots)
			x+=row[2]
		# A bar of green or red across both ends of a runway.
		if row.size()>6:
			for e in 2:
				for k in 9:bulb(b,lane.at(1.4 if e==0 else lane.hi-1.4,(k-4)*r.half*.24),lane.yaw(1.),row[6+e],.85,spots,true)
	# Embers and lamps that still burn: [x, y, height, size, colour].
	for v in glows:spots.append([Vector2(v[0],v[1]),Color(v[4]),v[3],v[2]])
	var disc=GradientTexture2D.new()
	disc.gradient=Gradient.new()
	disc.gradient.offsets=PackedFloat32Array([0.,.16,.45,1.])
	disc.gradient.colors=PackedColorArray([Color(1,1,1,.95),Color(1,1,1,.42),Color(1,1,1,.10),Color(1,1,1,0)])
	disc.fill=GradientTexture2D.FILL_RADIAL
	disc.fill_from=Vector2(.5,.5)
	disc.fill_to=Vector2(1.,.5)
	disc.width=64
	disc.height=64
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo=true
	mat.albedo_texture=disc
	mat.albedo_color=Color(1,1,1,.8)
	var quad=PlaneMesh.new()
	quad.size=Vector2(5.2,5.2)
	quad.material=mat
	var many=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.use_colors=true
	many.mesh=quad
	many.instance_count=spots.size()
	for i in spots.size():
		many.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*(spots[i][2] if spots[i].size()>2 else 1.)),Vector3(spots[i][0].x,spots[i][3] if spots[i].size()>2 else .54,spots[i][0].y)))
		many.set_instance_color(i,spots[i][1])
	var node=MultiMeshInstance3D.new()
	node.multimesh=many
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.arena.add_child(node)

# Rows of lamps on low frames before a threshold, out in the grass.
static func approach(b,r,first):
	var lane=b.area.Lane.new(r.points)
	for k in 5:
		var x=-7.-k*6.
		var p=lane.at(0.)+lane.dir(0.)*x if first else lane.at(lane.hi)-lane.dir(lane.hi)*x
		var yaw=lane.yaw(0. if first else lane.hi)+PI*.5
		var g=at(b,p,yaw)
		g.box(Vector3(0,.8,0),Vector3(5.6 if k else 9.,.1,.12),"b1833c")
		for i in (5 if k else 9):
			var z=(i-(2 if k else 4))*1.05
			g.rod(Vector3(z,0,0),Vector3(z,.85,0),.045,"8b8678",1.,4)
			g.solid(Vector3(z,.98,0),Vector3(.24,.2,.3),"f4e2ad" if hash_(i,k)<.6 else "4a4c50",.8,Vector3.ZERO,8)

# ---- buildings ------------------------------------------------------------------
# Arched hangar. Its mouth opens to the apron. The skin holds on along the back,
# the front half is bare frames, so whoever walks in stays in sight.
static func hangar(b,p,yaw,half,no,what):
	var hx=half.x
	var hz=half.y
	var top=4.6
	var foot=1.7
	var arch=func(k,n,z):
		var a=PI*k/n
		return Vector3(-cos(a)*hx,foot+sin(a)*top,z)
	# The slabs are painted ground, only the lane is laid on.
	for s in [-1,1]:
		for k in 5:stripe(b,off(p,yaw,s*2.7,(k-2)*hz*.38),yaw,.09,hz*.15,"b99a3f",.05)
	var ribs=6
	for i in ribs+1:
		var z=(float(i)/ribs*2.-1.)*hz
		var g=at(b,off(p,yaw,0,z),yaw)
		for k in 10:
			var a=arch.call(k,10,0.)
			var c=arch.call(k+1,10,0.)
			g.rod(a,c,.1,"5d635f",1.,5)
			if i in [0,ribs]:continue
			g.rod(a*Vector3(.93,.93,1),c*Vector3(.93,.93,1),.05,"6e746e",1.,4)
			g.rod(a,c*Vector3(.93,.93,1),.04,"6e746e",1.,4)
		for s in [-1,1]:
			g.box(Vector3(s*hx,foot*.5,0),Vector3(.3,foot,.3),"5d635f")
			g.box(Vector3(s*hx,.12,0),Vector3(.7,.24,.6),"7f7a6f")
	for i in ribs:
		var z0=(float(i)/ribs*2.-1.)*hz
		var z1=(float(i+1)/ribs*2.-1.)*hz
		var mid=off(p,yaw,0,(z0+z1)*.5)
		var g=wood(b,mid,yaw)
		var d=(z1-z0)*.5
		for k in 10:
			# Torn edge: the crown is gone first, some plates hang on longer.
			var keep=i<2 or i==2 and b.rng.randf()<.7 or i==3 and b.rng.randf()<(.45 if k in [0,1,8,9] else .15) or i>3 and k in [0,9] and b.rng.randf()<.5
			if not keep or i<3 and b.rng.randf()<.045:continue
			var a=arch.call(k,10,-d)
			var c=arch.call(k+1,10,-d)
			var e=arch.call(k+1,10,d)
			var h=arch.call(k,10,d)
			var n=((a+c)*.5-Vector3(0,foot,-d)).normalized()
			var tint=Color(SHEET[(i*3+k*5+no)%4]).darkened(b.rng.randf()*.12)
			var lift=n*(.1+b.rng.randf()*.05)
			Garage.face(g,[a+lift,c+lift,e+lift,h+lift],tint,n)
			Garage.face(g,[a+lift*.4,c+lift*.4,e+lift*.4,h+lift*.4],Color("55564f"),-n)
			for r in 3:
				var u=(r+.5)/3.
				g.rod(a.lerp(h,u)+lift*1.3,c.lerp(e,u)+lift*1.3,.035,tint.darkened(.22),1.,3)
			if b.rng.randf()<.3:P.stain(g,(a+e)*.5+lift*1.6,Vector2(.4,.5),"7b4a30") if n.y>.9 else null
		for s in [-1,1]:
			if s==[-1,1][no%2] and i==3:continue
			g.box(Vector3(s*(hx+.08),foot*.5,0),Vector3(.1,foot,d*2.-.05),Color(SHEET[(i+no)%4]).darkened(.12))
			wall(b,p,yaw,s*hx,(z0+z1)*.5,.24,d)
	# Back wall in sheets with a strip of windows and a door on one side.
	var door=hx*.5*(1. if no%2 else -1.)
	var back=wood(b,off(p,yaw,0,-hz),yaw)
	var m=int(hx*2./1.15)
	for k in m:
		var x=((k+.5)/m*2.-1.)*hx
		var h=foot+top*sqrt(maxf(0.,1.-x*x/hx/hx))
		if absf(x-door)<1.2:
			back.box(Vector3(x,(h+2.5)*.5,0),Vector3(hx*2./m,h-2.5,.12),Color(SHEET[k%4]).darkened(.16))
			continue
		back.box(Vector3(x,h*.5,0),Vector3(hx*2./m-.03,h,.12),Color(SHEET[(k*3+no)%4]).darkened(.16+.05*(k%2)))
		if h>4.4:back.box(Vector3(x,3.7,.08),Vector3(.8,.8,.05),"8fa5a3" if (k*7+no)%5==0 else "273238")
	var a0=(-hx+door-1.2)*.5
	var a1=(hx+door+1.2)*.5
	wall(b,p,yaw,a0,-hz,(door-1.2+hx)*.5,.2)
	wall(b,p,yaw,a1,-hz,(hx-door-1.2)*.5,.2)
	# Sliding doors pushed to both sides, header with the number.
	for s in [-1,1]:
		for k in 2:
			var x=s*(hx-1.1-k*1.35)
			var g=wood(b,off(p,yaw,x,hz+.2+k*.18),yaw)
			g.box(Vector3(0,1.75,0),Vector3(1.9,3.5,.12),Color("5a6664" if no%2 else "5f7270").darkened(.06*k))
			for j in 4:g.box(Vector3(j*.5-.75,1.75,.08),Vector3(.05,3.4,.05),"4b4e4b")
			g.box(Vector3(0,.3,.075),Vector3(1.86,.5,.04),"b1833c")
		wall(b,p,yaw,s*(hx-1.5),hz+.3,1.75,.3)
	var g=at(b,off(p,yaw,0,hz),yaw)
	P.truss(g,Vector3(-hx*.86,3.75,0),Vector3(hx*.86,3.75,0),.5,12,"5d635f",.05)
	g.box(Vector3(0,4.95,.12),Vector3(3.8,1.5,.1),"3b4a4d")
	for s in [-1,1]:g.rod(Vector3(s*1.6,4.,.05),Vector3(s*1.6,5.7,.05),.05,"5d635f",1.,4)
	var glyph=str(no)
	for v in DIGITS[glyph]:
		var s=[[0,.5,.6,.14],[-.24,.25,.14,.6],[.24,.25,.14,.6],[0,0,.6,.14],[-.24,-.25,.14,.6],[.24,-.25,.14,.6],[0,-.5,.6,.14]][v]
		g.box(Vector3(1.1+s[0],4.95+s[1],.2),Vector3(s[2],s[3],.04),"d8cfb6")
	for k in 3:g.box(Vector3(-1.45+k*.62,4.95,.2),Vector3(.3,1.,.03),"b1833c",Vector3(0,0,-.5))
	light(b,"flood",off(p,yaw,-hx*.55,hz-.6),yaw)
	stores(b,p,yaw,half,what)

static func stores(b,p,yaw,half,what):
	var put=func(row,x,z,turn=0.):b.add(row,off(p,yaw,x,z),yaw+turn,.35)
	if what=="plane":
		plane(b,off(p,yaw,1.2,-1.4),yaw+.5,false)
		put.call(["crates"],-half.x+2.,-half.y+2.)
		put.call(["genset"],half.x-2.,half.y-3.2,PI*.5)
		put.call(["spool"],-half.x+2.,1.6)
		put.call(["pallets"],half.x-2.2,-half.y+2.4)
	elif what=="ward":
		# The evacuation hospital: cots in rows, screens, a lamp still up.
		for k in 5:
			for s in [-1,1]:
				if k==2 and s>0:continue
				put.call(["bed"],s*(half.x-2.6),(k-2)*2.3,PI*.5)
				if k%2:put.call(["bed"],s*(half.x-5.6),(k-2)*2.3,PI*.5+.1)
		put.call(["bodies"],0,-half.y+2.2)
		put.call(["genset"],half.x*.4,-half.y+2.2)
		put.call(["papers"],-1.6,1.)
		put.call(["wheelchair"],1.4,2.6,1.)
	else:
		for s in [-1,1]:
			for k in 3:
				var q=off(p,yaw,s*(half.x-1.9),(k-1)*3.6-1.)
				if b.open(q,[.5,1.5],yaw,.3):Parts.rack(b,q,yaw+PI*.5,k+s)
		put.call(["crates"],-2.2,-half.y+2.2)
		put.call(["pallets"],2.6,-half.y+2.4)
		put.call(["scrap"],1.4,-1.6,.6)
		put.call(["coils"],-2.6,2.4)

# The small twin-engined machine of the older airfield, one mesh for all of them.
static func plane(b,p,yaw,wreck):
	var key="dawn plane %s"%wreck
	if not b.stamps.has(key):b.stamps[key]=preload("res://old/airbase.gd").aircraft(wreck).mesh(Geo.Paint.AIRCRAFT)
	var node=MeshInstance3D.new()
	node.mesh=b.stamps[key]
	node.position=Vector3(p.x,-.62 if wreck else 0.,p.y)
	node.rotation.y=yaw
	b.arena.add_child(node)
	for v in [[0,-.4,.85,4.3],[-3.,0.,2.1,1.2],[3.,0.,2.1,1.2]]:wall(b,p,yaw,v[0],v[1],v[2],v[3])

# Control tower: tapered shaft, gallery and a glazed cab that leans outwards.
static func tower(b,p,yaw):
	var g=wood(b,p,yaw)
	g.box(Vector3(0,.12,0),Vector3(6.6,.24,6.6),"7f7a6f")
	for k in 4:
		var h=1.55
		g.solid(Vector3(0,.2+h*(k+.5),0),Vector3(5.-.22*k,h,5.-.22*k),Color(["b3a88e","a99d84"][k%2]),.955,Vector3.ZERO,4)
	for k in 4:g.box(Vector3(0,1.72+k*1.55,0),Vector3(5.-.2*k,.1,5.-.2*k),"8b8069")
	# Blood-red bands so it reads from afar, then stains and slit windows.
	g.box(Vector3(0,5.1,0),Vector3(4.42,.55,4.42),"8f4633")
	for s in 3:g.box(Vector3(.9,1.9+s*1.5,2.4-.1*s),Vector3(.7,.8,.1),"273238")
	for k in 7:P.grime(g,Vector3(k*.6-2.1,6.2,2.18),Vector3(k*.6-1.7,6.2,2.18),1.4+.5*sin(k*2.),2,"5d5342")
	g.box(Vector3(-1.1,1.25,2.44),Vector3(1.3,2.2,.14),"4d5a52")
	g.box(Vector3(-1.1,2.55,2.9),Vector3(1.8,.1,1.),"6d6a64")
	g=at(b,p,yaw)
	# Outside stair to the gallery.
	for k in 13:
		g.box(Vector3(2.95,.35+k*.47,2.1-k*.34),Vector3(.9,.07,.32),"8b8678")
		if k%3==0:g.rod(Vector3(3.36,.35+k*.47,2.1-k*.34),Vector3(3.36,1.35+k*.47,2.1-k*.34),.03,"b1833c",1.,4)
	g.rod(Vector3(3.36,1.35,2.1),Vector3(3.36,7.,-2.),.035,"b1833c",1.,4)
	g.rod(Vector3(2.55,.2,2.2),Vector3(2.55,6.,-2.),.07,"5d635f",1.,4)
	g.box(Vector3(0,6.5,0),Vector3(6.8,.2,6.8),"6d6a64")
	for s in [-1,1]:
		for h in [.5,1.]:
			g.rod(Vector3(-3.3,6.6+h,s*3.3),Vector3(3.3,6.6+h,s*3.3),.035,"b1833c",1.,4)
			g.rod(Vector3(s*3.3,6.6+h,-3.3),Vector3(s*3.3,6.6+h,3.3),.035,"b1833c",1.,4)
		for k in 5:g.rod(Vector3(k*1.65-3.3,6.6,s*3.3),Vector3(k*1.65-3.3,7.6,s*3.3),.035,"b1833c",1.,4)
	# Cab: eight panes that lean out, two of them broken.
	g.solid(Vector3(0,7.,0),Vector3(5.,.9,5.),"5f7270",1.,Vector3.ZERO,8)
	for k in 8:
		var a=(k+.5)*TAU/8.
		var c=a+TAU/8.
		var lo=[Vector3(cos(a)*2.3,7.45,sin(a)*2.3),Vector3(cos(c)*2.3,7.45,sin(c)*2.3)]
		var hi=[Vector3(cos(a)*2.85,9.1,sin(a)*2.85),Vector3(cos(c)*2.85,9.1,sin(c)*2.85)]
		g.rod(lo[0],hi[0],.08,"3d3b3a",1.,5)
		if k in [2,5]:
			Garage.face(g,[lo[0],lo[1],hi[1].lerp(lo[1],.7)],"58747b",Vector3(cos((a+c)*.5),0,sin((a+c)*.5)))
			continue
		Garage.face(g,[lo[0],lo[1],hi[1],hi[0]],"c9a75e" if k in [0,1] else "3f5a5e",Vector3(cos((a+c)*.5),0,sin((a+c)*.5)))
	g.solid(Vector3(0,9.25,0),Vector3(6.6,.3,6.6),"5a4a40",1.,Vector3.ZERO,8)
	g.solid(Vector3(0,9.5,0),Vector3(5.8,.3,5.8),"8f4633",.7,Vector3.ZERO,8)
	for v in [[-1.4,.6,2.6],[.9,-.9,3.6],[1.5,.8,1.8]]:g.rod(Vector3(v[0],9.6,v[1]),Vector3(v[0],9.6+v[2],v[1]),.04,"8b8678",1.,4)
	g.solid(Vector3(-.4,10.1,-.5),Vector3(1.5,.5,1.5),"bfb79f",.25,Vector3(.7,.4,0),12)
	wall(b,p,yaw,0,0,2.6,2.6)
	wall(b,p,yaw,2.95,.9,.5,1.6)
	light(b,"mast",off(p,yaw,.9,-.9),0.,11.6)
	light(b,"flood",off(p,yaw,-3.,3.1),yaw)

# ---- fuel farm ------------------------------------------------------------------
static func tank(b,p,torn=false,no=0):
	var g=wood(b,p)
	var r=3.9
	var h=4.4
	var n=20
	var coat=Color(["b7ae98","a8a190","aca68f"][no%3])
	for k in n:
		var a=k*TAU/n
		var c=(k+1)*TAU/n
		var out=Vector3(cos((a+c)*.5),0,sin((a+c)*.5))
		var split=torn and k in [2,3,4,5]
		for y in 4:
			if split and y>0 and (y>1 or k in [3,4]):continue
			var y0=h*y/4.
			var y1=h*(y+1)/4.
			var tint=coat.darkened(.05*((k*3+y)%3))
			if y==2:tint=Color("4f5f63").darkened(.06*(k%2))
			if torn and (split or hash_(k,y)<.4):tint=tint.lerp(Color("2f2725"),.7)
			var q=[Vector3(cos(a)*r,y0,sin(a)*r),Vector3(cos(c)*r,y0,sin(c)*r),Vector3(cos(c)*r,y1,sin(c)*r),Vector3(cos(a)*r,y1,sin(a)*r)]
			Garage.face(g,q,tint,out)
			if torn:Garage.face(g,q,"2f2a29",-out)
		if k%2==0 and not split:g.box(out*r+Vector3(0,h*.5,0),Vector3(.09,h,.09),coat.darkened(.25),Vector3(0,-a,0))
	if torn:
		# Peeled plates in front of the split, black floor, half a roof.
		for v in [[1.2,.3,4.9,.5],[-.6,.25,5.3,-.3],[2.6,.5,3.9,1.1]]:g.solid(Vector3(v[0],v[1],v[2]),Vector3(1.9,.08,1.5),"6a4a3c",.7,Vector3(.25,v[3],.15),5)
		g.solid(Vector3(0,.04,0),Vector3(7.4,.06,7.4),"231f1f",.95,Vector3.ZERO,14)
		for k in 5:g.box(Vector3(k*1.2-2.6,h-.2,-1.4),Vector3(1.1,.08,4.4),Color("4a3a32").lightened(.05*(k%2)),Vector3(.12,0,.2*sin(k*2.)))
		light(b,"embers",p,0.)
	else:
		g.solid(Vector3(0,h+.35,0),Vector3(r*2.06,.7,r*2.06),coat.lightened(.06),.3,Vector3.ZERO,n)
		g.solid(Vector3(0,h+.8,0),Vector3(1.1,.3,1.1),"6d6a64",.9,Vector3.ZERO,10)
		for k in 10:P.grime(g,Vector3(cos(k*.63)*r*1.01,h,sin(k*.63)*r*1.01),Vector3(cos(k*.63+.16)*r*1.01,h,sin(k*.63+.16)*r*1.01),1.6,2,P.RUST)
		# Stair that winds up the side.
		for k in 13:
			var a=.5+k*.13
			g.box(Vector3(cos(a)*(r+.42),.3+k*.34,sin(a)*(r+.42)),Vector3(.8,.07,.42),"8b8678",Vector3(0,-a,0))
			if k%2:g.rod(Vector3(cos(a)*(r+.8),.3+k*.34,sin(a)*(r+.8)),Vector3(cos(a)*(r+.8),1.2+k*.34,sin(a)*(r+.8)),.03,"b1833c",1.,4)
		P.trefoil(g,Vector3(0,3.,r+.03),.5) if no==9 else null
	g.solid(Vector3(0,.1,0),Vector3(r*2.35,.2,r*2.35),"7f7a6f",.97,Vector3.ZERO,n)
	b.wall(p,0.,Vector2(3.1,3.1))
	b.wall(p,PI*.25,Vector2(3.1,3.1))

# Pipes on sleepers from a to c, with a valve wheel in the middle.
static func pipe(b,a,c):
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var n=maxi(1,int(a.distance_to(c)/2.6))
	for k in n:
		var w=a.distance_to(c)/n
		var q=a+way*w*(k+.5)
		if b.area.road_gap(q)<.6:continue
		var g=at(b,q,yaw)
		for z in [-.34,.04,.42]:g.rod(Vector3(-w*.5,.42,z),Vector3(w*.5,.42,z),.13,["a5532f","8b8678","b1833c"][int(z*3.+1.)],1.,7)
		g.box(Vector3(0,.14,.04),Vector3(.24,.28,1.3),"6d6a64")
		if k==n/2:
			g.rod(Vector3(0,.5,.04),Vector3(0,1.05,.04),.05,"5d635f",1.,5)
			P.ring(g,Vector3(0,1.08,.04),.27,.035,"8f3d2c",10)
		b.low(q,yaw,Vector2(w*.5,.62))

# ---- dispersal --------------------------------------------------------------------
# Earth bank with a concrete face around three sides of a parking stand.
static func revetment(b,p,yaw,half,net=true):
	for v in [[0,-half.y,0.,half.x+1.4],[-half.x,.4,PI*.5,half.y-.4],[half.x,.4,PI*.5,half.y-.4]]:
		var n=int(v[3]*2./1.9)
		for k in n:
			var u=((k+.5)/n*2.-1.)*v[3]
			var q=off(p,yaw,v[0]+(u if v[2]==0. else 0.),v[1]+(0. if v[2]==0. else u))
			var g=earth(b,q,yaw+v[2])
			var h=1.75+.25*sin(k*2.1+v[0])
			g.solid(Vector3(0,h*.5-.1,0),Vector3(2.3,h,2.9),["76683f","6d6440","806f47"][k%3],.52,Vector3(.03*sin(k),0,0),8)
			if k%2:P.grass(g,Vector3(.3*sin(k*3.),h-.2,.2),1.4,k%3>0)
			var inward=-1. if v[2]==0. or v[0]<0. else 1.
			if v[2]==0.:inward=1.
			var c=wood(b,q,yaw+v[2])
			var side=1.32*(inward if v[2]==0. else (1. if v[0]<0. else -1.))
			c.box(Vector3(0,.95,side),Vector3(1.84,1.9,.2),CONCRETE[(k+int(absf(p.x)))%3])
			c.box(Vector3(0,.1,side*1.12),Vector3(1.84,.24,.6),"77726a")
		wall(b,p,yaw,v[0],v[1],v[3]+.2 if v[2]==0. else 1.35,1.35 if v[2]==0. else v[3]+.1)
	b.keep(off(p,yaw,0,1.),Vector2(half.x-1.2,half.y+1.6),yaw)
	if not net:return
	# Camouflage net on poles over the rear half, sagging and holed.
	var g=at(b,p,yaw)
	var rows=[-half.y+.6,-half.y*.5,-half.y*.05]
	for z in rows:
		for x in [-1.,-.33,.33,1.]:
			if z>rows[0]:g.rod(Vector3(x*(half.x-1.7),0,z),Vector3(x*(half.x-1.7),3.3,z),.05,"6d5940",1.,4)
	for i in 9:
		for j in 6:
			if b.rng.randf()<.2:continue
			var x0=(i/9.*2.-1.)*(half.x-1.2)
			var x1=((i+1)/9.*2.-1.)*(half.x-1.2)
			var z0=lerpf(rows[0]-.6,rows[2],j/6.)
			var z1=lerpf(rows[0]-.6,rows[2],(j+1)/6.)
			var sag=func(x,z):return Vector3(x,3.3-.35*absf(sin(x*1.3))-.25*absf(cos(z*1.1)),z)
			var q=[sag.call(x0,z0),sag.call(x1,z0),sag.call(x1,z1),sag.call(x0,z1)]
			var tint=Color(["59603a","636039","525839","6a653e"][b.rng.randi_range(0,3)])
			Garage.face(g,q,tint,Vector3.UP)

# Search radar on a trailer frame with a lattice dish.
static func radar(b,p,yaw,up=0.):
	var g=at(b,p,yaw,up)
	g.box(Vector3(0,.9,0),Vector3(4.6,.4,2.3),"5f6646")
	g.box(Vector3(-1.4,1.8,0),Vector3(1.6,1.5,2.),"6b6a4c")
	for s in [-1,1]:
		for x in [-1.6,1.6]:
			g.rod(Vector3(x,.45,s*.9),Vector3(x,.45,s*1.25),.45,"26232a",1.,12)
			g.rod(Vector3(x*1.2,.8,s),Vector3(x*1.5,.05,s*2.),.07,"5d635f",1.,4)
	g.rod(Vector3(.9,1.,0),Vector3(.9,3.6,0),.24,"6d6a64",.8,8)
	var old=P.turn(g,Vector3(.9,4.7,.3),Vector3(-.25,.5,0))
	for k in 7:
		var y=(k-3)*.42
		for j in 6:
			var x=j*.75-2.25
			var z=func(u,v):return .10*u*u+.16*v*v
			g.rod(Vector3(x,y,z.call(x,y)),Vector3(x+.75,y,z.call(x+.75,y)),.035,"b7ae98",1.,4)
	for j in 7:
		var x=j*.75-2.25
		for k in 6:
			var y=(k-3)*.42
			g.rod(Vector3(x,y,.10*x*x+.16*y*y),Vector3(x,y+.42,.10*x*x+.16*(y+.42)*(y+.42)),.035,"a5532f" if j in [0,6] else "b7ae98",1.,4)
	g.rod(Vector3(0,-1.1,.1),Vector3(0,.0,1.7),.05,"5d635f",1.,4)
	g.solid(Vector3(0,.05,1.75),Vector3(.4,.4,.5),"6d6a64",.7,Vector3(PI*.5,0,0),8)
	g.frame=old
	wall(b,p,yaw,0,0,2.4,1.3)

static func windsock(b,p,up=0.):
	var g=at(b,p,0.,up)
	g.solid(Vector3(0,.12,0),Vector3(1.1,.24,1.1),"8b867a",.9,Vector3.ZERO,8)
	g.rod(Vector3(0,.2,0),Vector3(0,5.2,0),.07,"d8cfb6",.8,6)
	for y in [1.4,2.9,4.4]:g.rod(Vector3(0,y,0),Vector3(0,y+.5,0),.085,BAND,1.,6)
	for j in 6:g.rod(Vector3(-.5*j,5.2-.12*j*j*.25,.12*j),Vector3(-.5*(j+1),5.2-.12*(j+1)*(j+1)*.25,.12*(j+1)),.36-.04*j,"b5532e" if j%2==0 else "d6c8a0",.89,10)
	b.wall(p,0.,Vector2(.35,.35))

# ---- landing point ------------------------------------------------------------------
# Corner chevrons and an H burnt into the slabs. No ring: the ground stays free.
static func landing(b,p,yaw):
	for s in [-1,1]:
		stripe(b,off(p,yaw,s*1.05,0),yaw,.24,1.9,PAINT,.1)
		for t in [-1,1]:
			stripe(b,off(p,yaw,s*4.4,t*5.2),yaw,1.3,.17,"b99a3f",.05)
			stripe(b,off(p,yaw,s*5.55,t*4.2),yaw,.17,1.3,"b99a3f",.05)
	stripe(b,p,yaw,.9,.24,PAINT,.05)

# Sandbag post with a heavy gun shield, facing outwards.
static func nest(b,p,yaw,y=0.):
	var g=earth(b,p,yaw,y)
	for v in [[Vector3(-1.7,0,-.4),Vector3(-1.1,0,1.1)],[Vector3(-1.1,0,1.1),Vector3(1.1,0,1.1)],[Vector3(1.1,0,1.1),Vector3(1.7,0,-.4)]]:P.sandbags(g,v[0],v[1],4,"857a5c")
	g=at(b,p,yaw,y)
	g.rod(Vector3(0,.0,.2),Vector3(0,.95,.2),.07,"3d3b3a",1.,6)
	g.box(Vector3(0,1.15,.2),Vector3(.22,.24,1.),"3d3b3a")
	g.rod(Vector3(0,1.18,.6),Vector3(0,1.2,1.9),.05,"2a2829",1.,6)
	g.box(Vector3(0,1.25,.75),Vector3(1.,.8,.06),"5f6646",Vector3(-.15,0,0))
	g.box(Vector3(.4,.25,-.5),Vector3(.6,.4,.4),"6b6a4c",Vector3(0,.4,0))
	for k in 9:g.rod(Vector3(sin(k*2.)*.7,.04,-.4+cos(k*3.)*.5),Vector3(sin(k*2.)*.7+.1,.04,-.35+cos(k*3.)*.5),.03,"b1833c",1.,4)
	wall(b,p,yaw,0,.9,1.5,.4)
	light(b,"flood",off(p,yaw,-2.6,.2),yaw)

# A machine from the garage in a chosen state, so it can be shot apart later.
static func machine(b,kind,p,yaw,state,coat="6b6a4c",trim="d8cfb6"):
	var foot=Garage.FOOT[kind]
	if not b.open(p,[foot.x,foot.y],yaw,.15):
		b.missed.append([kind,p])
		return
	var t=Garage.put(b.arena,p,yaw,kind,state,Garage.look(coat,trim,state,b.rng))
	var y=b.area.height(p)
	if y!=0.:t.parts[0].position.y=y

# ---- edges --------------------------------------------------------------------------
# Chain link with leaning wire on top. Towers stand at the corners, and beyond it
# lies dry open country with a few trees, so the outline is felt and not walled in.
static func edge(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		var span=a.distance_to(c)
		var n=maxi(1,roundi(span/3.))
		for k in n:
			var w=span/n
			var p=a+way*(k+.5)*w+out*.4
			if b.area.road_gap(p)<1.2:continue
			var g=at(b,p,-way.angle())
			var o=1. if Vector2(0,1).rotated(way.angle()).dot(out)>0. else -1.
			var down=b.rng.randf()<.07 or b.area.entries.any(func(e):return e.distance_to(p)<4.5)
			if down:
				# Pushed flat by the horde.
				g.box(Vector3(0,.12,o*.9),Vector3(w,.04,1.9),"6d6f68",Vector3(.05*o,0,.03))
				for j in 4:g.rod(Vector3((j-1.5)*w*.26,.16,0),Vector3((j-1.5)*w*.26+.2,.2,o*1.9),.02,"8b8d84",1.,3)
				continue
			g.rod(Vector3(-w*.5,0,0),Vector3(-w*.5,2.35,0),.06,"74776f",1.,5)
			g.rod(Vector3(-w*.5,2.3,0),Vector3(-w*.5,2.75,o*.42),.045,"74776f",1.,4)
			for y in [.12,2.3]:g.rod(Vector3(-w*.5,y,0),Vector3(w*.5,y,0),.035,"8b8d84",1.,4)
			for j in 7:
				var x=(j/7.-.5)*w
				g.rod(Vector3(x,.12,0),Vector3(x+w/7.,2.3,0),.013,"82857c",1.,3)
				g.rod(Vector3(x+w/7.,.12,0),Vector3(x,2.3,0),.013,"82857c",1.,3)
			for j in 3:g.rod(Vector3(-w*.5,2.42+j*.15,o*(.14+j*.14)),Vector3(w*.5,2.42+j*.15,o*(.14+j*.14)),.014,"9a8f7a",1.,3)
			if (k+i)%7==3:
				g.box(Vector3(0,1.4,-o*.06),Vector3(.8,.55,.03),"b1833c")
				g.box(Vector3(0,1.4,-o*.08),Vector3(.62,.12,.02),"3d3b3a")
		# Country beyond: stubble, scrub and thin rows of trees.
		for row in 4:
			var m=int(span/(4.6+row*1.4))
			for k in m:
				var p=a+way*(k+b.rng.randf_range(.1,.9))*span/maxi(1,m)+out*(3.+row*5.+b.rng.randf_range(0.,4.))
				if b.area.edge_gap(p)<2. or b.area.road_gap(p)<5. or b.area.laid(p):continue
				var h=b.rng.randf()
				# A clear view stays open before the runway ends.
				if row<2 and h<.55:shrub(b,p)
				elif row>0 and h<.62:tree(b,p,b.rng.randf_range(3.4,5.6) if out.y<.3 else 2.6)
				elif row==0 and h>.9:P.rock(earth(b,p),Vector3.ZERO,Vector3(1.1,.7,.9),"827b70",k)

static func tree(b,p,h):
	var step=clampi(roundi(h),2,6)
	var v=int(absf(p.x*3.1+p.y*1.7))%3
	var dead=v==2
	var key="dawn tree %d %d"%[step,v]
	if not b.stamps.has(key):
		var g=Geo.new()
		Props.tree(g,"snag" if dead else "pine",float(step),v*2.1,false)
		b.stamps[key]=[g,null,null,[]]
	b.own(p)
	var code=b.arena.timber.pick(p,float(step),b.stamps[key][0].plant)
	b.copy(b.stamps[key],b.arena.stock,p,b.rng.randf()*TAU,0.,code)
	b.arena.timber.grow(p,float(step),null,0.,code)

static func shrub(b,p):
	var v=int(absf(p.x+p.y*2.))%3
	var key="dawn shrub %d"%v
	if not b.stamps.has(key):
		var g=Geo.new()
		g.leaf(true)
		for k in 3:
			var a=k*2.4+v
			g.Soft.leaves(g,Vector3(cos(a)*.4,.3,sin(a)*.4),Vector3(1.,.74,.9),["5f6038","6f6a3d","55573a"][(k+v)%3],k+v,26)
		g.leaf(false)
		b.stamps[key]=[g.vertices,g.normals,g.colors,[]]
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock,p,b.rng.randf()*TAU)

# Checkpoint where a road leaves the field: concrete blocks, a raised bar.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.
	var g=wood(b,near.p,yaw)
	for s in [-1,1]:
		for k in 3:
			var x=s*(wide+.6+k*1.55)
			g.box(Vector3(x,1.1,0),Vector3(1.48,2.2,.5),CONCRETE[(k+int(s))%3])
			g.box(Vector3(x,.16,0),Vector3(1.48,.32,1.1),"77726a")
			g.box(Vector3(x,1.75,.27),Vector3(1.4,.26,.03),"b1833c" if k!=1 else "3d3b3a")
		wall(b,near.p,yaw,s*(wide+2.1),0,2.3,.5)
	g=at(b,near.p,yaw)
	g.box(Vector3(-wide+.1,.6,1.),Vector3(.4,1.2,.4),"5d635f")
	for k in 6:
		var a=1.05
		g.rod(Vector3(-wide+.1+cos(a)*k*.9,1.1+sin(a)*k*.9,1.),Vector3(-wide+.1+cos(a)*(k+1)*.9,1.1+sin(a)*(k+1)*.9,1.),.07,"a5432f" if k%2 else "d8cfb6",1.,5)
	b.wall(off(near.p,yaw,-wide+.1,1.),yaw,Vector2(.25,.25))
	light(b,"flood",off(near.p,yaw,wide+.9,1.4),yaw+PI)

static func drum(b,p):
	if b.open(p,[.45,.45],0.,.3) and b.area.road_gap(p)>.5:
		b.own(p)
		b.arena.drum(p)
	else:b.missed.append(["drum",p])

# Fill rows name "reeds","low": knee-high dry scrub without a wall.
static func weeds(b):
	for v in 3:
		var g=Geo.new()
		g.leaf(true)
		for k in 3:
			var a=k*2.4+v
			g.Soft.leaves(g,Vector3(cos(a)*.5,.22,sin(a)*.5),Vector3(1.,.54,.9),["5f6038","6f6a3d","6a6238"][(k+v)%3],k+v,24)
		g.leaf(false)
		for k in 9:P.grass(g,Vector3(sin(k*2.4+v)*1.1,0,cos(k*2.4+v)*.9),1.3,k%3>0)
		b.stamps[str(["reeds","low"],v)]=[g.vertices,g.normals,g.colors,[]]
