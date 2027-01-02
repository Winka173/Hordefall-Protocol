extends RefCounted
# Set pieces of the Silos. `b` is the builder in area_build.gd. Local x runs to
# the right and z towards the camera when the yaw is 0.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Props=preload("res://old/street_props.gd")
const Yards=preload("res://old/area_silos_plots.gd")
const GRAIN=["a57f42","957039","b08a4c"]
const GREY=["aca390","a1988a","b5ab98"]
const TIMBER=["7d6a52","6f5d48","8a7760"]
const RED="8a3f30"

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

static func lay(b,key,draw,p,yaw,into="shells"):
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw,b.area.height(p))

static func furnish(b,plan):
	Pine.plant(b)
	elevator(b,Vector2(17,-31))
	for v in [[38.4,-31.],[45.4,-37.],[38.6,-39.4]]:Base.silo(b,Vector2(v[0],v[1]))
	spouts(b)
	Base.track(b,plan.TRACK)
	var line=b.area.Lane.new(b.area.smooth(plan.TRACK.map(func(q):return Vector2(q[0],q[1]))))
	for v in plan.WAGONS:
		if v[1]==3:hopper(b,line.at(v[0]),line.yaw(v[0]))
		else:Base.wagon(b,line.at(v[0]),line.yaw(v[0]),v[1])
	crossings(b,line)
	heap(b,Vector2(1.4,-37.),3.6)
	scale(b,Vector2(24.3,-7.5),deg_to_rad(11.))
	for v in plan.HALLS:
		var p=Vector2(v[0],v[1])
		match v[5]:
			"barn":Pine.shed(b,p,deg_to_rad(v[2]),Vector2(v[3],v[4]),"barn")
			"store":store(b,p,deg_to_rad(v[2]),Vector2(v[3],v[4]))
			_:Base.hall(b,p,deg_to_rad(v[2]),Vector2(v[3],v[4]))
	pivot(b,Vector2(-111,7.6),PI*.5-.12,2)
	harvester(b,Vector2(-46.6,15.4),.1)
	duster(b,Vector2(97,-55),-.5)
	wallow(b,plan.PIT)
	for v in [[24,53.4,.2],[28.4,54.,.12],[33.4,54.6,.3]]:nurse(b,Vector2(v[0],v[1]),v[2])
	b.put(["windpump"],Vector2(66.4,-25.6),.3)
	b.keep(Vector2(66.4,-25.6),Vector2(1.6,1.6))
	Base.silo(b,Vector2(-13.4,77.6))
	Pine.scarecrow(b,Vector2(-36.4,21))
	for v in plan.RAILS:rails(b,v)
	for v in plan.RANKS:rank(b,Vector2(v[0][0],v[0][1]),Vector2(v[1][0],v[1][1]))
	orchard(b,Vector2(-88,69))
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in plan.SHUT:gate(b,Vector2(v[0],v[1]))
	Yards.furnish(b,load("res://old/area_silos_parts.gd"))
	for f in plan.FIELDS:field(b,f)
	# No tree or bush comes up between the rows.
	for f in plan.FIELDS:
		if f[0]!="stubble":b.keep(Vector2(f[1],f[2]),Vector2(f[4],f[5])*.94,deg_to_rad(f[3]))
	Pine.wires(b,b.area.roads[0],[Vector2(900,900),Vector2(900,900)])
	Pine.markers(b)

# ---- the elevator ----------------------------------------------------------
# Two rows of concrete bins below a gallery, with the head house at one end.
# One bin has burst and its wheat has run out over the court.
static func elevator(b,p):
	var g=at(b,p)
	g.box(Vector3(0,.12,0),Vector3(22.6,.26,11.2),"847d70")
	for i in 4:
		for s in [-1,1]:
			var c=Vector3((i-1.5)*4.9+1.6,0,s*2.5)
			var open=i==3 and s>0
			var tint=Color(GREY[(i+int(s)+1)%3])
			if not open:g.rod(c,c+Vector3(0,7.8,0),2.42,tint,1.,20)
			else:
				# The torn shell: staves of the wall stand around the grain.
				for k in 20:
					var a=k*TAU/20.
					var gone=sin(a)>.35 and absf(cos(a))<.8
					var h=7.8 if not gone else 1.1+.7*absf(sin(k*2.3))
					g.box(c+Vector3(cos(a)*2.3,h*.5,sin(a)*2.3),Vector3(.18,h,.78),tint.darkened(.05*(k%3)),Vector3(0,-a,0))
					if gone:g.box(c+Vector3(cos(a)*2.3,5.9+.5*sin(k*3.),sin(a)*2.3),Vector3(.18,3.7,.78),tint,Vector3(0,-a,0))
				g.solid(c+Vector3(0,1.6,.4),Vector3(4.3,3.6,4.2),GRAIN[1],.3,Vector3(.12,0,0),12)
			for y in [.9,2.6,4.3,6.]:
				if not open:P.ring(g,c+Vector3(0,y,0),2.43,.035,"857d70",20)
			for k in 3:
				if s>0 and not open:P.grime(g,c+Vector3(-1.2+k*.9,7.4,2.3),c+Vector3(-.6+k*.9,7.4,2.3),2.4,3,"6f665a")
	for i in 3:g.box(Vector3((i-1)*4.9+1.6,3.9,0),Vector3(1.6,7.7,1.7),"8b8476")
	# Spill, broken slabs, and the wheat-ear emblem on the bin beside it.
	for k in 9:
		var u=k/9.
		g.solid(Vector3(9.4+sin(k*2.1)*(.6+u*1.6),.24-.12*u,5.4+u*4.2),Vector3(4.6-1.4*u,.9-.6*u,2.4),GRAIN[k%3],.4,Vector3(0,k,0),9)
	for k in 6:g.box(Vector3(8.+k*.7,.2,7.2+.8*sin(k*2.4)),Vector3(1.2,.2,.8),GREY[k%3],Vector3(.2*sin(k),k*1.3,.15))
	var ear=Vector3(.0+1.6-2.45,4.9,2.5+2.46)
	g.solid(ear,Vector3(1.9,.05,1.9),"8f3f2c",1.,Vector3(PI*.5,0,0),18)
	for k in 5:
		for s in [-1,1]:g.solid(ear+Vector3(s*.2,-.45+k*.25,.04),Vector3(.14,.32,.05),"e0c583",.4,Vector3(0,0,-s*.6),5)
	# Gallery over the bins and the head house.
	g=at(b,p)
	g.box(Vector3(1.6,8.75,0),Vector3(20.,1.8,2.7),"8d9088")
	g.box(Vector3(1.6,9.72,0),Vector3(20.4,.16,3.1),"6e4a3c")
	for k in 9:
		g.box(Vector3(-7.4+k*2.2,8.85,1.37),Vector3(1.1,.75,.05),"26333a" if k%4 else "8f9ea0")
		g.box(Vector3(-6.3+k*2.2,8.75,1.38),Vector3(.09,1.8,.06),"6f736b")
	for s in [-1,1]:
		for y in [8.2,8.7]:g.rod(Vector3(-8.2,y,s*3.9),Vector3(11.2,y,s*3.9),.03,"8a7a45",1.,4)
		for k in 9:g.rod(Vector3(-8.+k*2.4,7.8,s*3.9),Vector3(-8.+k*2.4,8.7,s*3.9),.03,"6b6a62",1.,4)
	g=at(b,p+Vector2(-10.2,0))
	g.box(Vector3(0,5.7,0),Vector3(4.4,11.4,5.),"a59c8b")
	for y in [2.6,5.4,8.2]:g.box(Vector3(0,y,0),Vector3(4.5,.12,5.1),"857d70")
	g.box(Vector3(0,11.5,0),Vector3(4.8,.3,5.4),"6e4a3c")
	for k in 4:g.box(Vector3(-1.1+(k%2)*2.2,6.8+(k/2)*2.8,2.53),Vector3(1.,1.3,.06),"26333a")
	P.grime(g,Vector3(-2.1,11.2,2.54),Vector3(2.1,11.2,2.54),2.6,9,"6f665a")
	P.ladder(at(b,p+Vector2(-10.2,0)),Vector3(1.75,.3,2.62),Vector3(1.75,11.3,2.62),.46,20)
	# Receiving shed: trucks drove through and tipped into a grate.
	g=wood(b,p+Vector2(-10.2,4.7))
	for x in [-2.1,2.1]:
		for z in [-1.6,1.7]:g.box(Vector3(x,1.75,z),Vector3(.24,3.5,.24),"5f4833")
	for k in 6:g.box(Vector3((k-2.5)*.84,3.7-.0*k,.1),Vector3(.8,.07,4.2),"7a4a3a" if k%2 else "86513f",Vector3(.16,0,0))
	for k in 7:g.box(Vector3((k-3)*.5,.27,.1),Vector3(.08,.06,2.6),P.IRON)
	b.wall(p+Vector2(1.6,0),0.,Vector2(9.9,4.9))
	b.wall(p+Vector2(-10.2,0),0.,Vector2(2.3,2.6))
	for x in [-2.1,2.1]:b.wall(p+Vector2(-10.2+x,6.4),0.,Vector2(.16,.16))
	b.low(p+Vector2(9.2,6.6),0.,Vector2(2.6,1.7))

# Pipes from the head house down to the steel bins beside it.
static func spouts(b):
	var g=at(b,Vector2(38,-34))
	for v in [[.4,3.],[7.4,-3.],[.6,-5.4]]:
		var top=Vector3(-9.2,10.2,3.)
		var tip=Vector3(v[0],8.7,v[1])
		g.rod(top,tip,.17,"8f938b",1.,7)
		for k in 4:g.rod(top.lerp(tip,.18+k*.22),top.lerp(tip,.2+k*.22),.22,P.RUST,1.,7)
	P.truss(g,Vector3(-9.2,9.8,3.),Vector3(.4,8.9,3.),.55,9,"6b7572",.04)

# Sheet-metal store with what was left inside when the doors were pulled off.
static func store(b,p,yaw,half):
	Base.hall(b,p,yaw,half)
	for k in 6:
		var q=off(p,yaw,(k-2.5)*half.x*.3,-half.y*.55)
		if b.open(q,[1.1,.8],yaw,.7):
			var g=at(b,q,yaw)
			g.solid(Vector3(0,.55,0),Vector3(2.6,1.2,2.1),GRAIN[k%3],.12,Vector3.ZERO,10)
			b.low(q,yaw,Vector2(1.,.8))

static func heap(b,p,r):
	var g=at(b,p)
	g.solid(Vector3(0,r*.29,0),Vector3(r*2.1,r*.62,r*1.8),GRAIN[0],.1,Vector3.ZERO,14)
	for k in 14:
		var a=k*TAU/14.
		g.solid(Vector3(cos(a)*r*.86,.12,sin(a)*r*.74),Vector3(1.3,.34,.9),GRAIN[k%3],.4,Vector3(0,-a,0),7)
	# Tarpaulin weighed down with tyres, half pulled away.
	g=wood(b,p)
	for k in 4:g.box(Vector3(-r*.42,r*.36+.0*k,(k-1.5)*r*.32),Vector3(r*1.05,.05,r*.34),"4f6a78" if k%2 else "465f6c",Vector3(0,0,.55))
	g=at(b,p)
	for k in 4:P.ring(g,Vector3(-r*.3-.2*k,r*.46-.13*k,(k-1.5)*r*.33),.3,.11,"232226",10,Vector3(-.5,1,0).normalized())
	b.wall(p,0.,Vector2(r*.86,r*.6))
	b.wall(p,0.,Vector2(r*.6,r*.78))

static func scale(b,p,yaw):
	var g=at(b,p,yaw)
	g.box(Vector3(0,.05,0),Vector3(10.4,.1,3.2),"5f635f")
	for k in 9:g.box(Vector3((k-4)*1.14,.11,0),Vector3(.07,.03,3.1),"8b8f86")
	for s in [-1,1]:
		for k in 5:g.box(Vector3((k-2)*2.2,.16,s*1.55),Vector3(1.8,.16,.14),"b1833c" if k%2 else "4d4a45")
	g=at(b,off(p,yaw,-6.6,-2.),yaw)
	g.box(Vector3(0,1.5,0),Vector3(.16,3.,.16),"5b6468")
	g.box(Vector3(0,3.1,0),Vector3(1.7,.8,.18),"2a3335")
	g.box(Vector3(0,3.1,.1),Vector3(1.3,.36,.03),"8a5b2c")
	b.wall(off(p,yaw,-6.6,-2.),yaw,Vector2(.16,.16))
	b.keep(p,Vector2(5.4,1.8),yaw)

static func hopper(b,p,yaw):
	if not b.open(p,[4.4,1.4],yaw,.1):
		b.missed.append(["wagon",p.round()])
		return
	var g=at(b,p,yaw)
	g.box(Vector3(0,.95,0),Vector3(8.8,.2,1.5),"3b3a38")
	for x in [-3.4,-2.4,2.4,3.4]:
		for s in [-1,1]:g.solid(Vector3(x,.48,s*.76),Vector3(.8,.16,.8),"55504a",1.,Vector3(PI*.5,0,0),12)
	var tint=Color(["8c8578","7a5a48","6d7a74"][int(absf(p.x))%3])
	for x in [-2.6,0.,2.6]:g.solid(Vector3(x,1.45,0),Vector3(2.5,1.1,2.5),tint.darkened(.15),1.,Vector3(PI,0,0),4)
	g.box(Vector3(0,2.7,0),Vector3(8.5,1.7,2.6),tint)
	for k in 12:
		for s in [-1,1]:g.box(Vector3(k*.75-4.12,2.7,s*1.33),Vector3(.09,1.7,.07),tint.darkened(.24))
	g.box(Vector3(0,3.62,0),Vector3(8.7,.16,2.7),tint.lightened(.08))
	for x in [-2.8,0.,2.8]:g.box(Vector3(x,3.78,0),Vector3(2.,.14,.9),tint.darkened(.1),Vector3(0,0,.1 if x>1. else 0.))
	g.box(Vector3(1.4,2.75,1.38),Vector3(2.4,.6,.02),"cfc7ad")
	P.grime(g,Vector3(-4.1,3.4,1.38),Vector3(4.1,3.4,1.38),1.1,14,P.RUST)
	b.wall(p,yaw,Vector2(4.6,1.3))
	g=at(b,off(p,yaw,1.2,1.9),yaw)
	g.solid(Vector3(0,.16,0),Vector3(2.4,.36,1.2),GRAIN[0],.3,Vector3.ZERO,9)

# Crossbucks where a road goes over the rails.
static func crossings(b,line):
	var was=false
	var x=3.
	while x<line.hi:
		var p=line.at(x)
		var near=b.area.near_road(p,2.9)
		var on=near.gap<0. and b.area.inside(p)
		if on and not was:
			var yaw=-near.dir.angle()+PI*.5
			for s in [-1,1]:
				var q=near.p+near.dir*s*4.2+near.dir.orthogonal()*s*(near.half+1.3)
				if not b.open(q,[.3,.3],0.,.1):continue
				var g=at(b,q,yaw if absf(sin(yaw))<.7 else 0.)
				g.rod(Vector3.ZERO,Vector3(0,2.9,0),.06,"b9b4a4",1.,6)
				for t in [-1,1]:g.box(Vector3(0,2.7,.07),Vector3(1.7,.24,.05),"cfc7ad",Vector3(0,0,t*.75))
				for t in [-1,1]:g.solid(Vector3(t*.42,1.9,.1),Vector3(.34,.1,.34),"8f3f2c",1.,Vector3(PI*.5,0,0),10)
				b.wall(q,0.,Vector2(.14,.14))
		was=on
		x+=.5

# ---- crops -----------------------------------------------------------------
static func stalks(g,v):
	g.leaf(true)
	for i in 8:
		var q=Vector3((i-3.5)*.31+.06*sin(i*3.+v),0,.13*sin(i*5.+v*2.))
		var h=1.5+.26*sin(i*2.3+v*1.7)
		g.rod(q,q+Vector3(.08*sin(i+v),h,.05),.036,"8d8440",.6,3)
		for k in 4:
			var a=i*2.1+k*2.2+v
			var tip=q+Vector3(cos(a)*.5,h*(.34+.17*k)-.1,sin(a)*.36)
			var root=q+Vector3(0,h*(.3+.17*k),0)
			var w=Vector3(-sin(a),0,cos(a))*.1
			var c=Color(["6f8a3c","93984a","5d7a35","b09a4c"][(i*3+k)%4])
			g.tri(root-w,tip,root+w,c)
			g.tri(root+w,tip,root-w,c)
		g.solid(q+Vector3(.08*sin(i+v),h+.1,.05),Vector3(.15,.4,.15),"d1ab5c",.2,Vector3.ZERO,3)
		if i%2:g.solid(q+Vector3(.08,h*.55,.06),Vector3(.13,.36,.13),"d8ab44",.5,Vector3(.3,0,.4),4)
	g.leaf(false)

# A mat of straw carries the ears, so the crop is one body of gold from above.
static func ears(g,v):
	for i in 8:
		var q=Vector3(((i%4)-1.5)*.62+.12*sin(i*3.+v),.16+.04*sin(i*2.+v),(.42 if i<4 else -.42)+.1*cos(i*2.3+v))
		g.solid(q,Vector3(1.+.14*sin(i*5.+v),.44+.1*sin(i*3.+v),1.12),["8d6f34","99793a","826530"][(i+v)%3],.32,Vector3(.08*sin(i+v),i*1.3,.08*cos(i*2.)),7)
	g.leaf(true)
	for i in 38:
		var q=Vector3(fmod(i*.618+v*.3,1.)*2.5-1.25,.2,fmod(i*.7549+v*.2,1.)*1.8-.9)
		var h=.5+.14*sin(i*2.3+v)
		var a=i*1.9
		var w=Vector3(cos(a),0,sin(a))*.05
		var tip=q+Vector3(.12+.05*sin(i*3.),h,.04)
		var c=Color(["a3813c","b08c43","937339"][(i+v)%3])
		g.tri(q-w,tip,q+w,c)
		g.tri(q+w,tip,q-w,c)
		var e=Color(["c9a251","b8923f"][i%2])
		var u=Vector3(cos(a+1.),0,sin(a+1.))*.08
		var top=tip+Vector3(.1,.24,.02)
		g.tri(tip-u,top,tip+u,e)
		g.tri(tip+u,top,tip-u,e)
	g.leaf(false)

static func field(b,f):
	var mid=Vector2(f[1],f[2])
	var yaw=deg_to_rad(f[3])
	var half=Vector2(f[4],f[5])
	var step=Vector2(2.45,1.05) if f[0]=="corn" else Vector2(2.2,1.45)
	if f[0]=="stubble":step=Vector2(2.4,1.3)
	if f[0]=="plough":step=Vector2(3.1,1.15)
	var nx=int(half.x*2./step.x)
	var ny=int(half.y*2./step.y)
	# Where a herd has milled about, everything lies flat.
	var flat=[]
	for k in 1+int(half.x*half.y/140.):flat.append([Vector2(b.rng.randf_range(-.75,.75)*half.x,b.rng.randf_range(-.7,.7)*half.y),b.rng.randf_range(2.,3.4)])
	if mid==Vector2(-34,-30.6):flat.append([Vector2.ZERO,5.4])
	for j in ny:
		for i in nx:
			var q=Vector2((i+.5-nx*.5)*step.x,(j+.5-ny*.5)*step.y)
			# Wheel tracks along the rows and one across keep the way open.
			var lane=absf(fposmod(q.y+half.y+4.6,9.2)-4.6)<1.15 or absf(q.x-half.x*.12-1.1*sin(q.y*.4))<1.7
			var p=off(mid,yaw,q.x,q.y)
			if f[0] in ["corn","wheat"] and (lane or flat.any(func(v):return v[0].distance_to(q)<v[1]+.4*sin(q.x*2.+q.y))):
				if f[0]=="corn" and not lane and (i+j)%2==0 and b.area.inside(p):
					var g=wood(b,p,b.rng.randf()*TAU)
					for k in 3:g.rod(Vector3(-.6,.05,(k-1)*.3),Vector3(.7,.09,(k-1)*.4+.1),.035,"8d8440" if k%2 else "a08f4a",.6,3)
				continue
			if b.rng.randf()<.06 or not b.area.inside(p) or b.area.room(p)<.8 or b.area.road_gap(p)<.9:continue
			match f[0]:
				"corn":
					if b.open(p,[1.,.3],yaw,.1):
						var v=b.rng.randi_range(0,2)
						lay(b,"maize %d"%v,func(g):stalks(g,v),p,yaw+b.rng.randf_range(-.06,.06),"stock")
				"wheat":
					if b.open(p,[.9,.5],yaw,.05):
						var v=b.rng.randi_range(0,2)
						lay(b,"wheat %d"%v,func(g):ears(g,v),p,yaw+b.rng.randf_range(-.08,.08),"hard")
				"plough":
					var g=earth(b,p,yaw)
					g.solid(Vector3(0,.07,0),Vector3(3.2,.2+.05*sin(i*3.+j),.62),["5a4431","66503a","6f5942"][(i*2+j)%3],.5,Vector3(0,b.rng.randf_range(-.03,.03),0),6)
					if (i*3+j)%4==0:P.rock(g,Vector3(b.rng.randf_range(-1.,1.),.1,.2),Vector3(.5,.26,.4),"5a4431",i+j)
				"stubble":
					var g=earth(b,p,yaw)
					for k in 5:g.solid(Vector3((k-2)*.46,.1,.04*sin(k*3.)),Vector3(.12,.24,.1),"c4a45c" if (k+i)%2 else "ab8d4c",.3,Vector3(.1*sin(k*2.),0,.15*sin(k*3.+i)),3)
	if f[0]=="stubble":
		for k in 7:
			var p=off(mid,yaw,((k%4)-1.5)*half.x*.5,(-.5 if k<4 else .5)*half.y)
			if b.rng.randf()<.8 and b.open(p,[.9,.8],yaw,.7) and b.area.road_gap(p)>1.4:
				lay(b,"bale %d"%(k%2),func(g):bale(g,k%2),p,yaw+b.rng.randf_range(-.5,.5))
				b.wall(p,yaw,Vector2(.8,.75))

static func bale(g,n):
	g.rod(Vector3(-.72,.78,0),Vector3(.72,.78,0),.8,"b89648" if n else "a98840",1.,14)
	for x in [-.5,0.,.5]:P.ring(g,Vector3(x,.78,0),.805,.02,"7d6636",14,Vector3.RIGHT,0.,TAU,3)
	for s in [-1,1]:
		for r in [.2,.42,.62]:P.ring(g,Vector3(s*.73,.78,0),r,.02,"8a7038",12,Vector3.RIGHT,0.,TAU,3)

# Watering arm on wheels. It stopped half way round its circle.
static func pivot(b,p,yaw,spans):
	var steel="8f938b"
	if b.open(p,[.9,.9],yaw,.1):
		var g=at(b,p,yaw)
		for s in [-1,1]:
			for t in [-1,1]:g.rod(Vector3(s*.95,0,t*.95),Vector3(s*.2,3.4,t*.2),.07,steel,1.,5)
		g.rod(Vector3.ZERO,Vector3(0,3.7,0),.13,"5f7d86",1.,8)
		g.box(Vector3(.7,1.1,0),Vector3(.5,.7,.3),"b1833c")
		b.wall(p,yaw,Vector2(.85,.85))
	for k in spans:
		var from=off(p,yaw,k*9.6,0)
		var g=at(b,from,yaw)
		g.rod(Vector3(0,3.3,0),Vector3(4.8,3.75,0),.11,steel,1.,7)
		g.rod(Vector3(4.8,3.75,0),Vector3(9.6,3.3,0),.11,steel,1.,7)
		for s in [-1,1]:
			g.rod(Vector3(.3,3.2,0),Vector3(4.8,2.75,s*.55),.035,steel,1.,4)
			g.rod(Vector3(4.8,2.75,s*.55),Vector3(9.3,3.2,0),.035,steel,1.,4)
			for j in 5:g.rod(Vector3(1.6+j*1.6,3.5,0),Vector3(1.6+j*1.6+.4,2.95,s*.45),.025,"7a7e76",1.,4)
		for j in 6:
			var x=.9+j*1.55
			g.rod(Vector3(x,3.4,0),Vector3(x+.05*sin(j*3.),1.5+.2*sin(j*2.),.1),.018,"2c2b2c",1.,3)
			g.solid(Vector3(x,1.4+.2*sin(j*2.),.1),Vector3(.14,.1,.14),"5f7d86",.5,Vector3.ZERO,6)
		var foot=off(p,yaw,(k+1)*9.6,0)
		if not b.area.inside(foot):continue
		g=at(b,foot,yaw)
		for s in [-1,1]:
			g.rod(Vector3(0,3.3,0),Vector3(0,.75,s*1.5),.07,steel,1.,5)
			g.rod(Vector3(0,.5,s*1.5-.14),Vector3(0,.5,s*1.5+.14),.52,"232226",1.,12)
			g.rod(Vector3(0,.5,s*1.5-.16),Vector3(0,.5,s*1.5+.16),.24,"b1833c",1.,8)
			b.wall(off(foot,yaw,0,s*1.5),yaw,Vector2(.5,.25))
		g.rod(Vector3(0,.8,-1.5),Vector3(0,.8,1.5),.06,steel,1.,5)

# ---- machines --------------------------------------------------------------
static func harvester(b,p,yaw):
	if not b.open(p,[3.6,2.6],yaw,.0):
		b.missed.append(["harvester",p])
		return
	var g=at(b,p,yaw)
	var body="a5803a"
	g.solid(Vector3(-.7,1.9,0),Vector3(4.6,1.9,2.4),body,.94,Vector3.ZERO,4)
	g.box(Vector3(-.7,1.7,1.23),Vector3(3.6,.9,.06),"8d6c30")
	g.box(Vector3(-.7,1.7,-1.23),Vector3(3.6,.9,.06),"8d6c30")
	g.box(Vector3(-1.2,3.,0),Vector3(2.4,.5,2.),"3b3a38")
	g.solid(Vector3(-1.2,3.1,0),Vector3(2.2,.5,1.8),GRAIN[1],.3,Vector3.ZERO,8)
	g.box(Vector3(1.75,2.5,0),Vector3(1.5,1.6,1.8),"2a3a3e")
	for s in [-1,1]:
		for x in [1.05,2.45]:g.box(Vector3(x,2.5,s*.88),Vector3(.12,1.7,.12),body)
	g.box(Vector3(1.75,3.36,0),Vector3(1.9,.14,2.1),"c9bfa8",Vector3(0,0,.04))
	for s in [-1,1]:
		g.rod(Vector3(1.3,.85,s*1.1),Vector3(1.3,.85,s*1.7),.86,"232226",1.,16)
		g.rod(Vector3(1.3,.85,s*1.68),Vector3(1.3,.85,s*1.74),.44,"b9a578",1.,10)
		g.rod(Vector3(-2.2,.5,s*.9),Vector3(-2.2,.5,s*1.3),.5,"232226",1.,12)
	# Header with its reel, one end dropped.
	g.box(Vector3(3.,.75,0),Vector3(1.2,.5,1.),"8d6c30",Vector3(0,0,-.35))
	g.box(Vector3(3.9,.5,0),Vector3(.8,.7,5.4),"8a3f30",Vector3(.05,0,0))
	for k in 6:
		var a=k*TAU/6.
		g.rod(Vector3(4.6+cos(a)*.6,.95+sin(a)*.6,-2.5),Vector3(4.6+cos(a)*.6,.95+sin(a)*.6,2.5),.04,"b1833c",1.,4)
		for z in [-2.5,0.,2.5]:g.rod(Vector3(4.6,.95,z),Vector3(4.6+cos(a)*.6,.95+sin(a)*.6,z),.03,"6f5a34",1.,4)
	for k in 12:g.box(Vector3(4.6,.25,(k-5.5)*.44),Vector3(.7,.05,.06),P.CHROME)
	g.rod(Vector3(-.4,2.9,-.9),Vector3(-3.4,3.9,-2.2),.2,body,1.,8)
	P.ladder(g,Vector3(2.,.7,1.32),Vector3(1.8,1.9,1.12),.42,4)
	P.flakes(g,Vector3(-.7,1.9,1.25),Vector2(3.4,1.2),14,P.RUST,Vector3(PI*.5,0,0),.24)
	b.wall(p,yaw,Vector2(3.,1.5))
	b.wall(off(p,yaw,4.1,0),yaw,Vector2(.9,2.7))
	b.keep(p,Vector2(5.4,3.2),yaw)

# The crop duster that came down in the maize.
static func duster(b,p,yaw):
	if not b.open(p,[3.4,1.2],yaw,.1):
		b.missed.append(["duster",p])
		return
	b.keep(p,Vector2(5.6,4.6),yaw)
	for k in 12:
		var q=off(p,yaw,-4.4-k*.62,.5*sin(k*2.))
		if b.area.inside(q):P.rock(earth(b,q),Vector3(0,-.06,0),Vector3(.9,.36,.7)*b.rng.randf_range(.7,1.2),["5a4431","4a382a"][k%2],k)
	var g=at(b,p,yaw)
	var paint="bd9338"
	g.solid(Vector3(0,.8,0),Vector3(5.6,1.1,1.1),paint,.86,Vector3(0,0,-.12),8)
	g.rod(Vector3(2.5,.6,0),Vector3(3.6,.42,0),.46,"3b3a38",.8,12)
	g.box(Vector3(3.75,.6,0),Vector3(.08,2.2,.2),"5f4833",Vector3(.9,0,.3))
	g.box(Vector3(.5,1.5,0),Vector3(1.2,.6,.8),"2a3a3e",Vector3(0,0,-.12))
	g.box(Vector3(.3,1.84,0),Vector3(1.2,.08,.9),"8d6c30",Vector3(0,0,-.12))
	# One wing holds, the other lies torn off behind it.
	g.box(Vector3(.7,.55,2.6),Vector3(1.5,.16,4.2),paint,Vector3(.09,0,0))
	g.box(Vector3(.7,.6,4.2),Vector3(1.52,.17,.5),"8a3f30",Vector3(.09,0,0))
	g.box(Vector3(-1.3,.2,-2.9),Vector3(1.5,.16,3.4),paint,Vector3(-.06,.7,.05))
	for k in 5:g.box(Vector3(.7,.68-.09*(k*.7),1.+k*.7),Vector3(1.48,.03,.05),"8d6c30",Vector3(.09,0,0))
	g.box(Vector3(-2.8,1.7,0),Vector3(.9,1.4,.09),"8a3f30",Vector3(0,0,.3))
	g.box(Vector3(-2.7,1.15,0),Vector3(.8,.08,2.4),paint,Vector3(.05,0,-.1))
	g.rod(Vector3(.1,.35,-1.),Vector3(.1,.35,4.4),.04,P.CHROME,1.,5)
	P.stain(earth(b,p,yaw),Vector3(2.,.01,.4),Vector2(5.,3.4),"3b332a",.8)
	b.wall(p,yaw,Vector2(3.4,.6))
	b.low(off(p,yaw,.7,2.6),yaw,Vector2(.8,2.))
	b.low(off(p,yaw,-1.3,-2.9),yaw+.7,Vector2(.75,1.6))

# White ammonia tank on a cart. The yard kept several in a row.
static func nurse(b,p,yaw):
	if not b.open(p,[1.3,.7],yaw,.2):
		b.missed.append(["nurse",p])
		return
	var g=at(b,p,yaw)
	g.rod(Vector3(-1.5,1.25,0),Vector3(1.5,1.25,0),.68,"cfcabb",1.,14)
	for s in [-1,1]:
		g.solid(Vector3(s*1.62,1.25,0),Vector3(1.3,.3,1.3),"c2bcab",.5,Vector3(0,0,-s*PI*.5),14)
		for x in [-1.,1.]:g.rod(Vector3(x,.36,s*.62),Vector3(x,.36,s*.86),.36,"232226",1.,12)
	g.box(Vector3(0,.55,0),Vector3(3.4,.14,.7),"5f635f")
	g.box(Vector3(0,1.25,.69),Vector3(1.5,.36,.02),"b1833c")
	g.box(Vector3(1.1,1.25,.68),Vector3(.4,.4,.02),"4f7a5a",Vector3(0,0,PI*.25))
	g.solid(Vector3(0,1.98,0),Vector3(.5,.26,.5),"8a3f30",.8,Vector3.ZERO,8)
	P.tube(g,[Vector3(.2,2.,0),Vector3(.6,1.7,.6),Vector3(.9,.7,.95),Vector3(1.3,.05,1.3),Vector3(2.,.04,1.2)],.03,"2c2b2c",4)
	b.wall(p,yaw,Vector2(1.7,.8))

# ---- pasture ---------------------------------------------------------------
# Cracked mud of the dugout, and the cattle that came for water.
static func wallow(b,box):
	var mid=box.get_center()
	for k in 44:
		var p=mid+Vector2.from_angle(k*2.4)*sqrt(k/44.)*box.size*.46
		var y=b.area.height(p)
		if k%3==0:earth(b,p,k*1.1,y).box(Vector3(0,.02,0),Vector3(1.1,.07,.9),["76624a","6a5741","806c52"][k%3],Vector3(.04*sin(k*2.),0,.05*cos(k*3.)))
		elif k%9==4:earth(b,p,k,y).solid(Vector3(0,.014,0),Vector3(2.4,.03,1.5),"4a5146",.93,Vector3.ZERO,10)
	for v in [[62.6,-11.4,.4],[70.4,-5.8,2.2],[72.4,-17.6,1.2],[86,-22,3.],[56.6,-2.4,.2]]:
		var p=Vector2(v[0],v[1])
		if b.open(p,[1.1,.6],v[2],.2):
			lay(b,"cow %d"%(int(v[0])%2),func(g):cow(g,int(v[0])%2),p,v[2])
			b.low(p,v[2],Vector2(1.,.5))

static func cow(g,n):
	var hide="5a3f30" if n else "3a3430"
	g.solid(Vector3(0,.42,0),Vector3(2.,.85,1.05),hide,.7,Vector3(0,0,.03),9)
	g.solid(Vector3(.2,.62,.12),Vector3(.9,.5,.8),"b8ad98",.6,Vector3(0,.4,0),7)
	g.solid(Vector3(1.25,.26,.2),Vector3(.75,.42,.42),hide,.7,Vector3(0,.4,-.2),7)
	g.solid(Vector3(1.62,.2,.34),Vector3(.3,.28,.3),"9a8470",.8,Vector3(0,.4,0),6)
	for v in [[-.7,.55],[-.45,.75],[.55,.6],[.8,.7]]:g.rod(Vector3(v[0],.4,.35),Vector3(v[0]-.1,.12,v[1]+.65),.085,hide,.7,5)
	for k in 4:g.box(Vector3(-.2+k*.16,.72,-.3),Vector3(.05,.35,.35),"c9bfa8",Vector3(-.5,0,0))
	g.solid(Vector3(-.1,.015,.3),Vector3(2.3,.02,1.6),"3a211c",.8,Vector3(0,.6,0),9)

static func bay(g,n):
	# Three metres of post and rail, silver with age.
	for x in [-1.45,0.]:g.box(Vector3(x,.6,0),Vector3(.17,1.25,.17),TIMBER[n%3],Vector3(.03*sin(n+x),0,.03))
	for k in 3:
		if (k+n*2)%5==4:
			g.box(Vector3(.3,.2,.2),Vector3(2.4,.12,.08),TIMBER[k],Vector3(0,.2,.16))
			continue
		g.box(Vector3(0,.35+k*.36,.05),Vector3(3.,.13,.07),TIMBER[(k+n)%3],Vector3(0,0,.012*sin(k*3.+n)))

# Fence along points. Where a gap is given a gate leaf stands open.
static func rails(b,v):
	var run=0.
	for i in v[0].size()-1:
		var a=Vector2(v[0][i][0],v[0][i][1])
		var c=Vector2(v[0][i+1][0],v[0][i+1][1])
		var n=maxi(1,roundi(a.distance_to(c)/3.))
		var yaw=-(c-a).angle()
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			var x=run+a.distance_to(p)
			if v[1].any(func(u):return absf(x-u)<2.4) or b.rng.randf()<.05 or b.area.road_gap(p)<.8 or not b.open(p,[1.3,.15],yaw,.05):continue
			lay(b,"bay %d"%(k%4),func(g):bay(g,k%4),p,yaw)
			b.low(p,yaw,Vector2(1.5,.12))
		run+=a.distance_to(c)

static func poplar(g,h,n):
	g.rod(Vector3.ZERO,Vector3(0,h*.4,0),.16,"6a5a46",.7,6)
	for k in 4:
		var u=k/4.
		g.solid(Vector3(.06*sin(n+k),h*(.28+.2*k),.06*cos(n*2.+k)),Vector3(1.5-.9*u*u,h*.36,1.4-.8*u*u),["4f5f33","64723c","596a37","77803f"][(k+int(n))%4],.42,Vector3(0,n+k,0),7)

static func rank(b,a,c):
	var n=int(a.distance_to(c)/2.7)
	for k in n+1:
		var p=a.lerp(c,float(k)/n)+Vector2(b.rng.randf_range(-.3,.3),b.rng.randf_range(-.3,.3))
		if k%6==4 or not b.area.inside(p) or b.area.road_gap(p)<1.2 or not b.open(p,[.6,.6],0.,.3):continue
		var h=Pine.clearance(b,p,5.8+b.rng.randf_range(-.8,.8))
		var step=clampi(roundi(h),2,7)
		lay(b,"poplar %d %d"%[step,k%2],func(g):poplar(g,step,k%2*1.7),p,b.rng.randf()*TAU,"stock")
		b.wall(p,0.,Vector2(.4,.4))
		if k%3==1:Pine.shrub(b,p+Vector2(1.2,.4))

static func fruit(g,n):
	Props.tree(g,"oak",2.7,n)
	for k in 9:g.solid(Vector3(cos(k*2.4+n)*.95,1.6+.5*sin(k*1.9),sin(k*2.4+n)*.95),Vector3(.17,.17,.17),"9c3a2c" if k%3 else "b98a3a",.7,Vector3.ZERO,5)

static func orchard(b,mid):
	for j in 4:
		for i in 4:
			var p=mid+Vector2((i-1.5)*4.6+.5*(j%2),(j-1.5)*5.)
			if b.rng.randf()<.1 or not b.area.inside(p) or b.area.room(p)<2. or b.area.road_gap(p)<1.6 or not b.open(p,[1.,1.],0.,.5):continue
			lay(b,"fruit %d"%((i+j)%3),func(g):fruit(g,(i+j)%3*2.1),p,b.rng.randf()*TAU,"stock")
			b.wall(p,0.,Vector2(.35,.35))
			for k in 4:earth(b,p+Vector2.from_angle(k*1.9)*1.2).solid(Vector3(0,.06,0),Vector3(.15,.14,.15),"7d2f26",.7,Vector3.ZERO,5)

# ---- edges -----------------------------------------------------------------
# Tall posts with a cross beam, a steer skull and a cattle grid.
static func gate(b,v):
	var near=b.area.near_road(v,2.5)
	var yaw=-near.dir.angle()+PI*.5
	var wide=near.half+1.2
	for s in [-1,1]:
		var q=off(near.p,yaw,s*wide,0)
		var g=wood(b,q,yaw)
		g.rod(Vector3(0,-.1,0),Vector3(0,4.3,0),.22,"6b4c35",.85,8)
		g.rod(Vector3(s*1.,0,0),Vector3(0,2.3,0),.1,"5f452f",1.,6)
		b.wall(q,yaw,Vector2(.35,.35))
		for k in 3:
			var r=off(near.p,yaw,s*(wide+1.7+k*3.),0)
			if not b.open(r,[1.3,.15],yaw,.05):continue
			lay(b,"bay %d"%k,func(g2):bay(g2,k),r,yaw)
			b.low(r,yaw,Vector2(1.5,.12))
	var g=wood(b,near.p,yaw)
	g.rod(Vector3(-wide-.6,4.05,0),Vector3(wide+.6,4.15,0),.17,"6b4c35",.92,8)
	g.box(Vector3(0,3.45,0),Vector3(3.2,.7,.09),"8a3f30",Vector3(0,0,-.03))
	for k in 6:g.box(Vector3(k*.44-1.1,3.45,.06),Vector3(.26,.32,.02),"d1c7ab",Vector3(0,0,-.03))
	for x in [-1.3,1.3]:g.rod(Vector3(x,4.05,0),Vector3(x,3.75,0),.02,P.IRON,1.,4)
	g=at(b,near.p,yaw)
	for k in 7:g.box(Vector3(0,.02,(k-3)*.3),Vector3(near.half*2.,.04,.12),"6b6a62")

static func strip(g,n):
	# A bed of standing crop seen from afar.
	for i in 14:
		var q=Vector3((i-6.5)*.5,0,.35*sin(i*2.+n))
		g.solid(q+Vector3(0,.45,0),Vector3(.7,.9+.3*sin(i*1.7+n),.9),["9a8a42","ad9448","86833f"][(i+n)%3],.5,Vector3(0,i,0),5)

static func edge(b):
	var land=b.area.shapes[0]
	var taken=[]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		if b.wet((a+c)*.5+out*2.5):continue
		var span=a.distance_to(c)
		var yaw=-way.angle()
		var n=maxi(1,roundi(span/3.))
		var trees=i%3!=1
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.3
			if b.area.entries.any(func(e):return e.distance_to(p)<3.2) or Pine.tarred(b,p):continue
			lay(b,"bay %d"%(k%4),func(g):bay(g,k%4),p,yaw)
			if k%2:Pine.shrub(b,p+out*1.3)
			if trees and k%5!=2:
				var q=p+out*3.2+way*b.rng.randf_range(-.6,.6)
				if Pine.tarred(b,q) or b.area.edge_gap(q)<2.:continue
				# Nothing tall between the camera and the land.
				var step=2+k%2 if out.y>.25 else 5+k%3
				lay(b,"poplar %d %d"%[step,k%2],func(g):poplar(g,step,k%2*1.7),q,k*1.3,"stock")
		# The next fields, a tree line, and roofs far off.
		for row in 6:
			var m=maxi(1,int(span/7.2))
			for k in m:
				var p=a+way*(k+.5)*span/m+out*([6.2,8.,9.8,11.6,17.,25.][row])
				if b.area.edge_gap(p)<[5.,6.4,8.,9.6,14.,21.][row] or Pine.tarred(b,p) or b.area.road_gap(p)<3.6 or b.wet(p):continue
				if row<4:
					if i%2==0 and not Pine.tarred(b,p+way*3.) and not Pine.tarred(b,p-way*3.):lay(b,"strip %d"%(k%3),func(g):strip(g,k%3),p,yaw,"stock")
					elif row==1 and k%2:b.vista("silos",true,p,yaw)
				elif taken.all(func(v):return v.distance_to(p)>7.):
					taken.append(p)
					if row==4:lay(b,"oak %d"%(k%3),func(g):Props.tree(g,"oak",3.8+.5*(k%3),k*2.1),p,k*1.3,"stock")
					else:b.vista("silos" if k%3 else "homes",false,p,yaw)
