extends RefCounted
# Set pieces of the Dry Dock, one function for each district, in the order one
# walks them. All of them take a Site: at() and yaw() turn metres and degrees of
# the drawing in area_dock.gd into the world. Things that repeat are drawn once
# with lay() and copied. Collision is always written beside the drawing: wall()
# stops bodies and shots, low() stops bodies only.
const Kit=preload("res://old/area_modern.gd")      # walls, paint, fences of modern plots
const Base=preload("res://old/area_parts.gd")      # ship, cranes, rails, tanks
const Plots=preload("res://old/area_plots.gd")     # coaches, cots, the wrapped dead
const Area=preload("res://old/area.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Props=preload("res://old/street_props.gd")
const WHITE="cfcdc0"
const AMBER="c39a37"
const STEEL="8b9092"
const DARK="34393b"
const CRANE="b9772f"
const HULL="7b3f31"
const TINTS=["8c4a33","3f6a78","b1833c","4f6a50","6a5a45","7a4636","5b6f74","87888a"]

class Site:
	var b
	var plan
	func _init(builder,p):
		b=builder
		plan=p
	func at(x,y):return Vector2(x,y).rotated(plan.TURN)
	func yaw(degrees):return deg_to_rad(degrees)-plan.TURN
	func line(points):return points.map(func(v):return at(v[0],v[1]))
	# Where to draw: machines and steel, poured concrete, or brick and boards.
	func hard(x,y,degrees=0.,up=0.):return Kit.hard(b,at(x,y),yaw(degrees),up)
	func cast(x,y,degrees=0.,up=0.):return Kit.cast(b,at(x,y),yaw(degrees),up)
	# Half sizes along and across the turned piece.
	func wall(x,y,degrees,along,across):b.wall(at(x,y),yaw(degrees),Vector2(along,across))
	func low(x,y,degrees,along,across):b.low(at(x,y),yaw(degrees),Vector2(along,across))
	func open(x,y,along,across,degrees=0.,margin=.1):return b.open(at(x,y),[along,across],yaw(degrees),margin)
	func keep(x,y,along,across):b.keep(at(x,y),Vector2(along,across),yaw(0.))
	# A lamp of its own for something that is drawn elsewhere.
	func light(kind,x,y,degrees=0.,opt=null):b.arena.fixtures.append([kind,at(x,y),yaw(degrees),opt])

# A piece drawn once for each key and copied from then on.
static func lay(s,key,draw,x,y,degrees=0.,into="hard"):
	var b=s.b
	var p=s.at(x,y)
	key="port "+key
	b.own(p)
	if not b.stamps.has(key):
		var g=Geo.new()
		draw.call(g)
		if Geo.lazy:g.dispatch()
		b.stamps[key]=[g,null,null,[]]
	b.copy(b.stamps[key],b.get(into),p,s.yaw(degrees),b.area.height(p))

static func furnish(b,plan):
	var s=Site.new(b,plan)
	customs(s)
	dock(s)
	berths(s)
	square(s)
	yard(s)
	cold(s)
	canteen(s)
	fuel(s)
	for v in plan.HALLS:
		if v[5]=="shed":Base.hall(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	fences(s)
	# Gates on the land side, ferry ramps at the ends of the quays.
	for v in plan.SHUT.slice(0,4):Base.gate(b,Vector2(v[0],v[1]))
	for v in [[98.2,-119.4],[.4,-126.6],[-72,-108.4]]:Base.ramp(b,s.at(v[0],v[1]))
	for v in [[-28,-60],[-44,-46],[24,-114],[54,-106],[56,-46],[-80,-116],[132,-104],[134,-34],[-60,132]]:Base.adrift(b,s.at(v[0],v[1]),int(v[0]))

# ---- paint and edges used in several districts -----------------------------
# A painted line in strokes, worn through here and there.
static func stripe(s,a,c,tint,wide=.16,step=2.4):
	for v in Kit.along([s.at(a[0],a[1]),s.at(c[0],c[1])],step):
		if Kit.wear(v[0])<.07 or s.b.area.near_road(v[0],2.7).gap<.1:continue
		Kit.cast(s.b,v[0],v[1]).box(Vector3(0,.018,0),Vector3(v[3]-.06,.02,wide),Color(tint).darkened(.22*Kit.wear(v[0],9.)))

# Yellow and black blocks: mind the drop.
static func brink(s,a,c):
	var n=0
	for v in Kit.along([s.at(a[0],a[1]),s.at(c[0],c[1])],1.2):
		n+=1
		if Kit.wear(v[0],5.)<.06 or s.b.area.road_gap(v[0])<.1:continue
		Kit.cast(s.b,v[0],v[1]).box(Vector3(0,.02,0),Vector3(v[3]-.02,.03,.42),AMBER if n%2 else "3d3f3f")

# ---- customs gate ----------------------------------------------------------
# Six lanes under one canopy. Five signs show a cross, one still shows an arrow.
const ISLANDS=[45.,39.4,28.6,23.,17.4,11.8]
static func customs(s):
	var b=s.b
	for y in ISLANDS:
		lay(s,"island",func(g):island(g),-126,y,0.,"cast")
		s.low(-126,y,0.,7.,.95)
		for x in [-132.4,-119.6]:
			var g=s.hard(x,y)
			g.rod(Vector3(0,0,0),Vector3(0,5.3,0),.17,STEEL,1.,8)
			g.box(Vector3(0,.7,0),Vector3(.44,1.,.44),AMBER)
	for v in [[39.4,1.2,"PASS"],[23.,.04,"STOP"],[45.,.45,"STOP"]]:Kit.booth(b,s.at(-127,v[0]),s.yaw(90),4.2,v[1],v[2])
	# The canopy: two long trusses, cross beams, and sheets along the back only,
	# so nobody is hidden under it.
	for x in [-132.4,-119.6]:
		for k in 3:P.truss(s.hard(x,11.2+k*11.4+5.7,90),Vector3(-5.7,5.4,0),Vector3(5.7,5.4,0),.7,6,"6c7a7c",.06)
	for k in 8:
		var y=11.8+k*4.75
		s.hard(-126,y).box(Vector3(0,5.72,0),Vector3(13.6,.18,.16),"5f6c6e")
		if k<1 or k%4==2:
			for j in 3:s.cast(-126,y-.6).box(Vector3(j*4.4-4.4,5.9,0),Vector3(4.2,.08,3.3 if k<1 else 1.3),["7f8f91","748486","8a9899"][j],Vector3(.03*sin(k+j*2.),0,.04*sin(k*2.+j)))
	signs(s)
	scanner(s,-126,14.6)
	# People went through the tent, one at a time.
	Kit.tunnel(b,s.at(-143,20.2),s.yaw(90),8.,3.4)
	Kit.tape(b,s.line([[-137.6,22.6],[-135.6,22.2],[-134,22.4]]))
	Kit.tape(b,s.line([[-150,23],[-153,25.4],[-156,25.8],[-158.6,29.6]]))
	# Everything was opened. Two rows of tables stand where the queue ended.
	for k in 6:
		var x=-108.6+(k%3)*4.2
		var y=44.6+(k/3)*4.6
		if not s.open(x,y,1.5,.6):continue
		lay(s,"search %d"%(k%2),func(g):search(g,k%2),x,y,4.*sin(k*2.))
		s.low(x,y,0.,1.25,.45)
	for v in [[25.8,-1],[20.2,-1],[42.2,1],[47.8,1]]:
		Kit.arrow(b,s.at(-113.4,v[0]),s.yaw(90))
		stripe(s,[-116.4,v[0]+2.8*v[1]],[-108,v[0]+2.8*v[1]],WHITE)
		stripe(s,[-157,v[0]+2.8*v[1]],[-134,v[0]+2.8*v[1]],WHITE)
	stripe(s,[-133.6,29.4],[-133.6,12],AMBER,.4)
	stripe(s,[-133.6,38.8],[-133.6,50],AMBER,.4)
	Kit.words(b,s.at(-104.5,37.2),s.yaw(0),"NOTHING TO DECLARE",WHITE,1.1)
	Kit.hatch(b,s.at(-149.5,48.2),s.yaw(0),Vector2(9.6,4.4),AMBER)
	Kit.drain(b,s.at(-136.6,10),s.at(-136.6,29))
	Kit.manhole(b,s.at(-100,26.8))
	for v in [[-152,33.8],[-109,36.4],[-140,47.8]]:Kit.marks(b,s.at(v[0],v[1]),s.yaw(90),6.)
	s.keep(-126,20.2,12,1.6)
	s.keep(-126,14.6,11,1.4)

static func island(g):
	g.box(Vector3(0,.11,0),Vector3(14.,.24,1.9),"a3a29a")
	for x in [-1,1]:
		g.solid(Vector3(x*7.,.11,0),Vector3(1.9,.24,1.9),"a3a29a",1.,Vector3.ZERO,10)
		for k in 4:g.box(Vector3(x*(5.2+k*.5),.24,0),Vector3(.26,.02,1.86),AMBER if k%2 else "3d3f3f")
		g.rod(Vector3(x*7.2,.2,0),Vector3(x*7.2,1.2,0),.16,AMBER,1.,8)
		g.rod(Vector3(x*7.2,.7,0),Vector3(x*7.2,.9,0),.17,DARK,1.,8)
	g.box(Vector3(2.9,.75,0),Vector3(.7,1.1,.5),"5d6a6c")
	g.box(Vector3(2.9,1.36,0),Vector3(.8,.1,.6),DARK)

# The light boxes above the lanes. All of them share one mesh.
static func signs(s):
	var glow=Geo.new()
	for y in [47.8,42.2,34.,25.8,20.2,14.6]:
		var g=s.hard(-118.9,y,90)
		g.box(Vector3(0,4.55,0),Vector3(1.6,1.15,.22),DARK)
		for x in [-.6,.6]:g.rod(Vector3(x,5.1,0),Vector3(x,5.7,0),.04,STEEL,1.,4)
		var p=s.at(-118.9,y)
		glow.at(Vector3(p.x,4.55,p.y),s.yaw(90))
		if y==34.:
			glow.box(Vector3(0,.12,.13),Vector3(.2,.72,.04),"f1ecd2")
			for k in [-1,1]:glow.box(Vector3(k*.18,-.22,.13),Vector3(.2,.56,.04),"f1ecd2",Vector3(0,0,-k*.8))
		else:
			for k in [-1,1]:glow.box(Vector3(0,0,.13),Vector3(.2,1.05,.04),"c23b2c",Vector3(0,0,k*.785))
	var node=glow.build(s.b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.light("flood",-119,34,90)

# A drive-through scanner. The lane inside it is free.
static func scanner(s,x,y):
	for k in [-1,1]:
		var g=s.cast(x,y+k*2.75)
		g.box(Vector3(0,2.1,0),Vector3(2.8,4.2,1.),WHITE)
		g.box(Vector3(0,.35,k*.02),Vector3(2.9,.7,1.1),"5d6a6c")
		for j in 5:g.box(Vector3(j*.5-1.,1.05,.52),Vector3(.24,.3,.03),AMBER if j%2 else DARK,Vector3(0,0,.4))
		s.wall(x,y+k*2.75,0.,1.45,.55)
	var g=s.cast(x,y)
	g.box(Vector3(0,4.4,0),Vector3(2.8,.7,6.5),"b9bbb3")
	g.box(Vector3(1.42,4.4,0),Vector3(.05,.4,3.),"4b7284")
	P.trefoil(s.hard(x,y+3.3),Vector3(-.2,2.7,.01),.5)

static func search(g,n):
	g.box(Vector3(0,.86,0),Vector3(2.4,.07,.86),STEEL)
	for x in [-1.05,1.05]:
		for z in [-.34,.34]:g.box(Vector3(x,.42,z),Vector3(.06,.84,.06),"5d6a6c")
	g.box(Vector3(0,.3,0),Vector3(2.1,.05,.7),"5d6a6c")
	P.suitcase(g,Vector3(-.6,.9,0),["7a3f30","4d6470"][n])
	g.box(Vector3(-.6,1.2,-.4),Vector3(.7,.5,.08),["7a3f30","4d6470"][n],Vector3(-.4,0,0))
	for k in 5:g.box(Vector3(.1+k*.22,.93,.1*sin(k*2.+n)),Vector3(.26,.08,.3),["b7b2a4","9a4a3a","6f7f62","c2a35a","7d8f98"][k],Vector3(0,k*.9,0))
	for k in 4:g.box(Vector3(sin(k*2.4+n)*1.2,.03,.8+.3*cos(k*3.)),Vector3(.3,.04,.24),["9a4a3a","cfc6ab","7d8f98","a07a4a"][k],Vector3(0,k*1.3,0))

# ---- dry dock --------------------------------------------------------------
# Half a ship, cut open like a loaf. One walks through her: in at the cut from
# the south ramp, or straight across through the holes in both sides.
static func dock(s):
	var b=s.b
	var t=Base.Turned.new(b,s.plan.TURN)
	Base.pit(t,s.plan.PIT,s.plan.DEPTH,s.plan.RAMPS)
	half_ship(s,-107.,-s.plan.DEPTH)
	# Steel plates lead from ramp to ramp through her.
	for k in 33:
		var x=-127.4+k*1.15
		var p=s.at(x,-61.5)
		var g=Kit.hard(b,p,s.yaw(0),b.area.height(p))
		var tilt=0.
		if x<-122.:tilt=-atan2(s.plan.DEPTH,6.)
		if x>-96.:tilt=atan2(s.plan.DEPTH,6.)
		g.box(Vector3(0,.05,0),Vector3(1.12,.06,2.6),"6f7674" if k%2 else "646b69",Vector3(0,.02*sin(k*3.),tilt))
		for j in 2:g.box(Vector3(0,.085,j*1.9-.95),Vector3(1.1,.02,.1),AMBER,Vector3(0,0,tilt))
	for v in [[-83,-46],[-83,-82]]:Base.crane(b,s.at(v[0],v[1]),s.yaw(90))
	for x in [-84.8,-81.2]:Base.rails(b,s.at(x,-98),s.at(x,-27))
	propeller(s,-155.6,-73.)
	for v in [[-131,-85],[-131,-78]]:plates(s,v[0],v[1],90)
	plates(s,-139.4,-61.,0.)
	for v in [[[-128.8,-93],[-128.8,-66]],[[-128.8,-57],[-128.8,-29.2]],[[-89.2,-93],[-89.2,-66]],[[-89.2,-57],[-89.2,-29.2]],[[-128.8,-29.2],[-113,-29.2]],[[-101,-29.2],[-89.2,-29.2]]]:brink(s,v[0],v[1])
	stripe(s,[-75.4,-98],[-75.4,-24],AMBER,.2)
	Kit.words(b,s.at(-101,-26.4),s.yaw(0),"DOCK 1",WHITE,1.8)
	Kit.drain(b,s.at(-126,-75),s.at(-126,-32))
	# Night work: two floods look into the cut.
	s.light("flood",-98,-31.4,200)
	s.light("flood",-116,-31.4,160)
	for v in [[-98,-28.6],[-116,-28.6]]:mast(s,v[0],v[1])
	s.keep(-107,-61.5,20,2.)
	s.keep(-107,-34,4.4,8.)

# Where she is how wide: [along the dock, half width].
const RIBS=[[-86.,.35],[-84.2,2.],[-81.,4.1],[-76.,6.],[-70.,6.9],[-64.6,7.3],[-58.4,7.5],[-52.,7.5],[-46.,7.5],[-40.,7.5]]
const TUCK=[.62,.86,.97,1.,1.02,1.05]
static func half_ship(s,x,floor_y):
	var b=s.b
	for i in RIBS.size()-1:
		var a=RIBS[i]
		var c=RIBS[i+1]
		var mid=(a[0]+c[0])*.5
		var g=Kit.hard(b,s.at(x,mid),s.yaw(0),floor_y)
		var bow=c[0]<=-76.
		var torn=a[0]==-64.6
		for side in [-1,1]:
			# The near side is cut down to the turn of the bilge, the far one stands.
			var top=5 if bow or side<0 else 1
			if torn:
				# The hole: jagged plates left and right of it, a beam above it.
				for k in 5:g.tri(g.frame*Vector3(side*7.4,.1+k*.3,-3.1),g.frame*Vector3(side*7.4,.4+k*.3,-3.1),g.frame*Vector3(side*(7.4+.3*sin(k*2.)),.2+k*.3,-2.4+.4*sin(k*3.)),Color(HULL).darkened(.2))
				if side<0:g.box(Vector3(-7.6,5.1,0),Vector3(.3,.5,6.4),"3c474a",Vector3(.03,0,0))
				continue
			for k in top:
				var skin=Color(HULL if k<2 else ("c4b79a" if k==2 and i%2 else "2f393d")).darkened(.06*((i*2+k)%3))
				var tall=.5+k*1.02
				var q=[Vector3(side*a[1]*TUCK[k],tall,a[0]-mid),Vector3(side*c[1]*TUCK[k],tall,c[0]-mid),Vector3(side*c[1]*TUCK[k+1],tall+1.02,c[0]-mid),Vector3(side*a[1]*TUCK[k+1],tall+1.02,a[0]-mid)]
				if k==0:
					q[0].y=0.
					q[1].y=0.
				for v in [[0,1,2],[0,2,3],[2,1,0],[3,2,0]]:g.tri(g.frame*q[v[0]],g.frame*q[v[1]],g.frame*q[v[2]],skin)
				if k==top-1:g.rod(q[3],q[2],.09,"a0503a" if side>0 and not bow else "9a9486",1.,4)
			# Frames every two metres. On the near side only their stumps are left.
			var n=maxi(1,int((c[0]-a[0])/2.))
			for j in n:
				var u=(j+.5)/n
				var w=lerpf(a[1],c[1],u)
				var z=lerpf(a[0],c[0],u)-mid
				g.rod(Vector3(side*w*.6,.12,z),Vector3(side*w*.93,1.5,z),.09,"8f4a30",1.,4)
				if top>1:g.rod(Vector3(side*w*.93,1.5,z),Vector3(side*w*1.,5.4,z),.09,"8f4a30",1.,4)
				else:g.rod(Vector3(side*w*.93,1.5,z),Vector3(side*w*.97,1.9+.7*absf(sin(z*3.+i)),z),.08,"a0503a",.4,4)
		if bow:g.box(Vector3(0,5.45,0),Vector3(minf(a[1],c[1])*1.9,.14,c[0]-a[0]),"5c4a3e")
		else:
			# Tank top: dark plates with a lane of light ones down the middle.
			for j in 3:g.box(Vector3((j-1)*4.2,.035,0),Vector3(4.1,.05,c[0]-a[0]-.06),["5d4f46","6c6a62","57493f"][j])
	# Closed bow behind a bulkhead, sides as walls with the hole left open.
	for i in 3:s.wall(x,(RIBS[i][0]+RIBS[i+1][0])*.5,0.,(RIBS[i][1]+RIBS[i+1][1])*.5,(RIBS[i+1][0]-RIBS[i][0])*.5)
	s.wall(x,-75.8,0.,6.4,.3)
	s.wall(x-7.,-70.3,90.,5.6,.45)
	s.low(x+7.,-70.3,90.,5.6,.45)
	s.wall(x-7.5,-49.2,90.,9.1,.35)
	s.low(x+7.5,-49.2,90.,9.1,.35)
	var g=Kit.hard(b,s.at(x,-75.8),s.yaw(0),floor_y)
	g.box(Vector3(0,2.7,0),Vector3(12.4,5.4,.18),"6d5a4c")
	for k in 6:g.box(Vector3(k*2.2-5.5,2.7,.14),Vector3(.14,5.2,.16),"57483d")
	g.box(Vector3(0,1.2,.16),Vector3(1.3,2.2,.08),"4a3a31")
	P.ring(g,Vector3(0,1.3,.24),.3,.04,STEEL,12,Vector3.BACK)
	P.grime(g,Vector3(-5.6,5.,.2),Vector3(5.6,5.,.2),1.6,14,P.RUST)
	for k in 4:g.box(Vector3(-4.6,1.2+k*.8,.16),Vector3(.5,.14,.03),WHITE)
	# Tween deck along the far side, broken off towards the cut.
	for k in 5:
		g=Kit.hard(b,s.at(x-5.9,-56.6+k*3.2),s.yaw(0),floor_y)
		var deep=[2.8,2.8,2.4,2.6,1.7][k]
		g.box(Vector3(deep*.5-1.4,3.,0),Vector3(deep,.14,3.1),"6b5a4c" if k%2 else "74604f",Vector3(.02*sin(k*2.),0,-.03*k))
		g.rod(Vector3(deep-1.5,0,0),Vector3(deep-1.5,3.,0),.08,"8f4a30",1.,6)
		for j in 2:g.rod(Vector3(deep-1.4,3.05,j*1.2-.6),Vector3(deep-1.4,3.9,j*1.2-.6),.03,STEEL,1.,4)
		b.wall(s.at(x-7.4+deep,-56.6+k*3.2),s.yaw(0),Vector2(.12,.12))
	P.ladder(Kit.hard(b,s.at(x-4.4,-59.2),s.yaw(0),floor_y),Vector3(0,.1,0),Vector3(0,3.1,-.4),.5,8)
	# The cut itself: bright steel where the torch went through, keel and decks.
	g=Kit.hard(b,s.at(x,-39.9),s.yaw(0),floor_y)
	for side in [-1,1]:
		for k in (5 if side<0 else 1):g.rod(Vector3(side*7.5*TUCK[k],.5+k*1.02 if k else .05,0),Vector3(side*7.5*TUCK[k+1],1.52+k*1.02,0),.12,"b8623a",1.,5)
	g.box(Vector3(0,.05,0),Vector3(12.6,.12,.24),"b8623a")
	for v in [[-2.6,1.6],[2.4,1.2],[5.,.8]]:
		# Slabs that fell when she was cut, low enough to shoot over.
		var q=s.at(x+v[0]*2.,-36.4+absf(v[0])*.3)
		if absf(v[0]*2.)<4.6 or not b.open(q,[1.2,.6],s.yaw(0),.1):continue
		var h=Kit.hard(b,q,s.yaw(12.*v[0]),b.area.height(q))
		h.box(Vector3(0,.3,0),Vector3(v[1]*1.8,.12,1.6),HULL,Vector3(.16,0,.1))
		h.box(Vector3(.1,.5,0),Vector3(v[1]*1.4,.1,1.2),"2f393d",Vector3(-.1,.4,-.08))
		b.low(q,s.yaw(12.*v[0]),Vector2(v[1]*.9,.8))
	# Shores between ship and dock wall, scaffold on the near side.
	for z in [-82.,-70.,-54.,-46.]:
		g=Kit.hard(b,s.at(x-7.5,z),s.yaw(0),floor_y)
		g.rod(Vector3(-3.4,.1,0),Vector3(-.1,3.6,0),.14,"8a7452",1.,6)
		g.box(Vector3(-3.5,.12,0),Vector3(.7,.24,.5),"6b5138")
	g=Kit.hard(b,s.at(x+9.4,-49.),s.yaw(0),floor_y)
	for k in 4:
		for v in [-.55,.55]:g.rod(Vector3(v,0,k*2.6-3.9),Vector3(v,2.7,k*2.6-3.9),.045,P.CHROME,1.,5)
	g.box(Vector3(0,1.7,0),Vector3(1.2,.08,8.),"8a7452")
	b.wall(s.at(x+9.4,-49.),s.yaw(0),Vector2(.65,4.1))

static func mast(s,x,y):
	if not s.open(x,y,.3,.3):return
	var g=s.hard(x,y)
	g.rod(Vector3.ZERO,Vector3(0,4.5,0),.12,STEEL,.8,7)
	for k in [-1,1]:g.box(Vector3(k*.45,4.5,-.1),Vector3(.7,.4,.24),"d9d0b0",Vector3(.4,0,0))
	s.low(x,y,0.,.18,.18)

# Her screw waits on a cradle, as tall as a house door.
static func propeller(s,x,y):
	var g=s.hard(x,y,30)
	for k in 5:
		var a=k*TAU/5.+.3
		g.solid(Vector3(cos(a)*1.75,1.+.18*sin(k*2.),sin(a)*1.75),Vector3(2.7,.16,1.3),"b08a3c" if k%2 else "a27d35",.8,Vector3(.42,-a,0),8)
	g.solid(Vector3(0,1.05,0),Vector3(1.2,1.5,1.2),"8f6d34",.7,Vector3.ZERO,12)
	for k in 4:g.box(Vector3([-1.5,1.5,0,0][k],.4,[0,0,-1.5,1.5][k]),Vector3(.5,.8,.5),"6b5138")
	s.wall(x,y,30,1.9,1.9)

static func plates(s,x,y,degrees):
	if not s.open(x,y,2.2,1.1,degrees):return
	lay(s,"plates",func(g):plates_(g),x,y,degrees)
	s.low(x,y,degrees,2.05,1.)

static func plates_(g):
	for k in 7:g.box(Vector3(.06*sin(k*3.),.14+k*.13,.05*sin(k*2.)),Vector3(4.,.09,1.9),["6d4a3a","5f5148","7a5540"][k%3],Vector3(0,.03*sin(k*2.),0))
	for k in [-1,1]:g.box(Vector3(k*1.3,.05,0),Vector3(.2,.1,2.1),"6b5138")

# ---- ship berths -----------------------------------------------------------
# The freighter was boarded from the pier. The quay crane came down across her
# basin, and one walks to the tank farm over its boom.
static func berths(s):
	var b=s.b
	var t=Base.Turned.new(b,s.plan.TURN)
	Base.ship(t)
	Base.gangway(b,s.at(15.4,-56.3),s.at(28.8,-56.3),3.2)
	Base.gangway(b,s.at(15.4,-88.3),s.at(29.4,-88.3),3.2)
	Base.fallen(b,s.at(68.6,-71.4),s.at(43,-74))
	for v in [[-31,-26.6,0],[-10.4,-90,90],[11.4,-74,-90]]:Base.crane(b,s.at(v[0],v[1]),s.yaw(v[2]))
	tall_crane(s,36.)
	for v in [[[-54,-28.4],[-20,-27.2]],[[20,-28],[64,-29.4]],[[-14.9,-120],[-14.9,-34]],[[-13.1,-120],[-13.1,-34]],[[14.3,-120],[14.3,-36]],[[16.6,-120],[16.6,-36]]]:Base.rails(b,s.at(v[0][0],v[0][1]),s.at(v[1][0],v[1][1]))
	for v in [[[-16.2,-118],[-16.2,-32]],[[17.4,-118],[17.4,-60]],[[-54,-30],[-20,-28.6]],[[22,-28.2],[64,-30]]]:brink(s,v[0],v[1])
	# Berth numbers and keep-clear fields under the hooks.
	for v in [[-6.4,-50,"4"],[6.8,-94,"5"]]:Kit.words(b,s.at(v[0],v[1]),s.yaw(0),v[2],AMBER,2.6)
	Kit.hatch(b,s.at(-8,-114),s.yaw(0),Vector2(3.4,3.),AMBER)
	Kit.hatch(b,s.at(36,-17.2),s.yaw(0),Vector2(5.,1.3),AMBER)
	Kit.drain(b,s.at(4.6,-30),s.at(5.4,-116))
	Kit.manhole(b,s.at(-5.4,-36))
	for v in [[-1.4,-46],[1.6,-80]]:Kit.marks(b,s.at(v[0],v[1]),s.yaw(4),7.)

# The landmark: a container crane 21 metres high, its boom over the ship.
static func tall_crane(s,x):
	var b=s.b
	for y in [-28.2,-12.9]:
		for k in [-1,1]:
			var g=s.hard(x+k*7.,y)
			g.box(Vector3(0,.55,0),Vector3(2.8,.9,.9),"3b4145")
			for j in 4:g.rod(Vector3(j*.7-1.05,.3,-.3),Vector3(j*.7-1.05,.3,.3),.3,"232226",1.,9)
			g.box(Vector3(0,7.2,0),Vector3(.85,12.6,.85),CRANE)
			for j in 3:g.box(Vector3(0,3.+j*3.6,.45),Vector3(.9,.1,.06),"8f5a26")
			P.hazard(g,Vector3(0,1.7,.45),.8,.7,4)
			s.wall(x+k*7.,y,0.,1.45,.5)
		# Sill and portal beams between the legs.
		var g=s.hard(x,y)
		g.box(Vector3(0,5.4,0),Vector3(13.6,.7,.6),CRANE)
		g.box(Vector3(0,13.2,0),Vector3(15.,.9,.8),CRANE)
	for k in [-1,1]:
		var g=s.hard(x+k*7.,-20.5)
		g.box(Vector3(0,5.4,0),Vector3(.6,.7,14.6),CRANE)
		for v in [[-7.,5.6,0.,13.],[7.,5.6,0.,13.]]:g.rod(Vector3(0,v[1],v[0]),Vector3(0,v[3],v[2]),.16,"a5682a",1.,6)
		g.box(Vector3(0,13.2,0),Vector3(.7,.8,15.6),CRANE)
	# Boom in three pieces, so each is culled with the ground below it.
	for v in [[-6.,-26.],[-26.,-46.],[-46.,-66.]]:
		var mid=(v[0]+v[1])*.5
		for k in [-1,1]:P.truss(s.hard(x+k*1.5,mid),Vector3(0,14.2,10.),Vector3(0,14.2,-10.),1.1,9,CRANE,.08)
		for j in 5:s.hard(x,mid).box(Vector3(0,13.7,j*4.-8.),Vector3(3.2,.12,.24),"8f5a26")
	var g=s.hard(x,-27.)
	for k in [-1,1]:
		g.rod(Vector3(k*4.5,13.4,0),Vector3(k*.7,21.,2.),.22,CRANE,.8,7)
		g.rod(Vector3(k*.7,21.,2.),Vector3(k*1.5,14.6,-30.),.05,DARK,1.,4)
		g.rod(Vector3(k*.7,21.,2.),Vector3(k*1.5,14.6,-16.),.05,DARK,1.,4)
		g.rod(Vector3(k*.7,21.,2.),Vector3(k*1.5,14.6,17.),.05,DARK,1.,4)
	g.box(Vector3(0,21.,2.),Vector3(2.2,.5,.6),CRANE)
	g=s.hard(x,-12.)
	g.box(Vector3(0,16.,0),Vector3(4.4,2.6,5.),"6f7672")
	g.box(Vector3(0,17.4,0),Vector3(4.7,.2,5.3),"8f3d2c")
	for k in 4:g.box(Vector3(2.23,16.,k*1.1-1.6),Vector3(.05,1.,.7),DARK)
	g=s.hard(x+1.8,-50.)
	g.box(Vector3(0,12.6,0),Vector3(1.6,1.7,1.8),"c9bfa8")
	g.box(Vector3(0,12.3,.92),Vector3(1.4,1.,.05),"243036")
	# The last box still hangs over the open hold.
	g=s.hard(x,-60.5)
	for k in [-1,1]:
		for j in [-1,1]:g.rod(Vector3(k*2.4,9.2,j*.8),Vector3(k*.9,13.6,j*.5),.035,"232226",1.,3)
	g.box(Vector3(0,9.2,0),Vector3(6.,.26,2.2),AMBER)
	box_(g,"3f6a78",Vector3(0,6.5,0),.06)
	s.light("mast",x,-25,0.,19.6)
	for v in [[x-7.,-13.6,20],[x+7.,-13.6,-20],[x,-28,180]]:s.light("flood",v[0],v[1],v[2])

# ---- harbour square --------------------------------------------------------
# Six bus lanes, A to F. Five are empty, and in the last stand the coaches that
# never left. The luggage is still in line.
static func square(s):
	var b=s.b
	for i in 7:stripe(s,[-46.4+i*4.6,20.4],[-46.4+i*4.6,46.6],WHITE,.18)
	for i in 6:
		Kit.words(b,s.at(-44.1+i*4.6,43.8),s.yaw(0),"ABCDEF"[i],WHITE,2.4)
		if i%2==0:Kit.arrow(b,s.at(-44.1+i*4.6,22.8),s.yaw(180))
	Plots.coach(b,s.at(-21.1,27.4),s.yaw(90),0,"8d9a94")
	Plots.coach(b,s.at(-21.2,39.),s.yaw(88),1,"8d9a94")
	Plots.coach(b,s.at(-42.6,34.),s.yaw(66),1,"b08a2f")
	# Crowd barriers and the queue of bags beside the last lanes.
	for i in 14:
		var x=-28.+(i%2)*-4.6
		var y=23.4+(i/2)*3.4
		if i in [5,8] or not s.open(x,y,.15,1.1):continue
		lay(s,"barrier %d"%int(i%5==4),func(g):crowd(g,i%5==4),x,y,90)
		s.low(x,y,90,1.1,.12)
	for i in 9:
		var x=-26.4+.5*sin(i*2.)
		var y=22.6+i*2.5
		if s.open(x,y,.5,.5):lay(s,"cases %d"%(i%3),func(g):cases(g,i%3),x,y,i*40.)
	Kit.kerb(b,s.line([[-47.6,18.4],[-47.6,48.4],[-18.2,48.4]]),[[14,5]])
	Kit.kerb(b,s.line([[-18.2,48.4],[-18.2,41]]))
	# Terminal: three waiting rooms with a view of the lanes.
	Kit.block(b,s.at(-27,-5.6),s.yaw(0),Vector2(10.5,4.9),3,"office",func(b2,r,p,yaw,half):waiting(b2,r,p,yaw,half))
	Kit.pylon(b,s.at(-13.4,-1.6),s.yaw(0),"FERRIES","office",5.2)
	Kit.tactile(b,s.at(-37,.4),s.at(-19,.4))
	Kit.zebra(b,s.at(-34,9.5),s.yaw(16.),7.,3.)
	Kit.zebra(b,s.at(-3.2,15.4),s.yaw(-17.),7.6,3.)
	# The relay stands in a ring of blocks with gaps to all sides.
	for v in [[-8.4,-4.6,40],[8.6,11.6,-24],[-9.4,12.4,30],[11.4,-6.8,0]]:
		var p=s.at(v[0],v[1])
		var yaw=s.yaw(v[2])
		var way=Vector2(cos(yaw),-sin(yaw))*1.7
		if b.area.road_gap(p)>1.2:Kit.jersey(b,[p-way,p+way])
	anchor(s,12.6,19.6)
	for v in [[-52,-3,2.6],[-50,40,2.4]]:
		var p=s.at(v[0],v[1])
		if b.open(p,[v[2],1.],s.yaw(90),.2):Kit.island(b,p,s.yaw(90),Vector2(v[2],1.),1)
	Kit.bollards(b,s.at(-24,-15.6),s.at(-8,-15.6),2.2)
	Kit.bollards(b,s.at(7,-15.8),s.at(20,-15.8),2.2)
	for v in [[-12,8],[6,-6]]:Kit.manhole(b,s.at(v[0],v[1]))
	s.keep(-39.6,32,1.8,12)
	s.keep(-30.4,32,1.7,12)
	s.keep(3,3,8,8)

static func waiting(b,r,p,yaw,half):
	for k in 4:
		var q=Kit.off(p,yaw,(k%2-.5)*half.x*.95,-half.y*.55+(k/2)*2.3)
		if not b.open(q,[1.,.4],yaw,.55):continue
		var g=Kit.hard(b,q,yaw)
		var tint=["4b7284","8f6a3a","5d6a6c"][r%3]
		for j in 3:
			g.box(Vector3(j*.62-.62,.48,0),Vector3(.54,.07,.5),tint)
			g.box(Vector3(j*.62-.62,.78,-.26),Vector3(.54,.5,.06),tint,Vector3(-.14,0,0))
		g.box(Vector3(0,.36,0),Vector3(1.9,.06,.08),DARK)
		for x in [-.8,.8]:g.box(Vector3(x,.18,0),Vector3(.07,.36,.44),DARK)
		b.low(q,yaw,Vector2(.95,.32))
	b.add([["trolley"],["cart"],["bag"]][r%3],Kit.off(p,yaw,half.x*.2,half.y*.3),yaw+.6,.6)
	var g=Kit.hard(b,Kit.off(p,yaw,0,-half.y+.3),yaw)
	g.box(Vector3(0,2.1,0),Vector3(2.2,.9,.12),DARK)
	for k in 3:g.box(Vector3(-.2*k,2.36-.26*k,.08),Vector3(1.6-.4*k,.1,.02),"d8b45a")

static func crowd(g,down):
	var old=g.frame
	if down:g.frame=old*Transform3D(Basis(Vector3.RIGHT,1.4),Vector3(0,.1,.3))
	for y in [.25,1.05]:g.rod(Vector3(-1.1,y,0),Vector3(1.1,y,0),.03,P.CHROME,1.,5)
	for k in 9:g.rod(Vector3(k*.27-1.08,.25,0),Vector3(k*.27-1.08,1.05,0),.014,P.CHROME,1.,3)
	for x in [-.8,.8]:g.box(Vector3(x,.03,0),Vector3(.07,.05,.7),STEEL)
	g.frame=old

static func cases(g,n):
	P.suitcase(g,Vector3(-.25,0,0),["7a3f30","4d6470","9a7a45"][n],Vector3(0,.3*n,0))
	P.suitcase(g,Vector3(.3,0,.25),["9a7a45","5d6b56","7a3f30"][n],Vector3(0,1.1,0))
	if n!=1:P.suitcase(g,Vector3(-.15,.24,.03),["4d6470","","b7b2a4"][n],Vector3(0,.6,.04))
	if n==2:P.bag(g,Vector3(.5,0,-.35),"8a5236")

# The old anchor on its plinth, the place where people said they would meet.
static func anchor(s,x,y):
	if not s.open(x,y,1.5,1.5):return
	var g=s.cast(x,y)
	g.box(Vector3(0,.2,0),Vector3(2.8,.4,2.8),"a3a29a")
	g.box(Vector3(0,.6,0),Vector3(1.9,.5,1.9),"8f8e88")
	g=s.hard(x,y,-20)
	g.box(Vector3(0,2.6,0),Vector3(.3,3.6,.3),"3a4448",Vector3(0,0,.12))
	g.box(Vector3(.2,4.,0),Vector3(.24,.26,2.),"3a4448")
	P.ring(g,Vector3(.24,4.6,0),.34,.07,"3a4448",12,Vector3.BACK)
	for k in [-1,1]:
		g.rod(Vector3(-.2,.95,0),Vector3(k*1.2-.15,1.6,0),.15,"3a4448",.9,7)
		g.solid(Vector3(k*1.3-.15,1.85,0),Vector3(.5,.7,.44),"3a4448",.1,Vector3(0,0,-k*.5),4)
	s.wall(x,y,0.,1.4,1.4)

# ---- container yard --------------------------------------------------------
# A maze under the gantry crane. Its floodlights mark the court in the middle.
static func yard(s):
	var b=s.b
	maze(s)
	gantry(s,57.2)
	for v in [[13.8,36],[24.,36],[34.4,36],[57.,34.6],[68.4,34.6]]:
		# One arrow and a line lead down each alley.
		stripe(s,[v[1]+4.,v[0]],[96,v[0]],AMBER,.14,3.2)
	Kit.words(b,s.at(57.2,26.4),s.yaw(0),"HOOK",AMBER,2.4)
	Kit.hatch(b,s.at(57.2,29.4),s.yaw(0),Vector2(7.6,6.4),AMBER)
	# Boxes that slid off their pile and lean on their neighbours.
	for v in [[12.4,40.4,8,-.34,"8c4a33"],[23.8,67.4,86,.3,"4f6a50"]]:
		if not s.open(v[0],v[1],3.,1.5,v[2],.05):continue
		var g=s.hard(v[0],v[1],v[2])
		var old=P.turn(g,Vector3(0,.5,0),Vector3(v[3],0,.05))
		box_(g,v[4])
		g.frame=old
		s.wall(v[0],v[1],v[2],3.,1.4)
	# West strip: the yard office counts what goes in and out.
	Kit.parking(b,s.at(12.6,72.4),s.yaw(0),4,.5,2.9,5.2)
	Kit.words(b,s.at(23.6,37),s.yaw(90),"SLOW",WHITE,2.2)
	# Trailer park and scales by the east gate.
	Kit.parking(b,s.at(126.4,13.4),s.yaw(0),8,.0,3.8,12.)
	for v in [[113.1,12.6,0],[120.7,13.4,1],[124.5,12.8,0],[135.9,13.6,1]]:trailer(s,v[0],v[1],90,v[2])
	var g=s.hard(133,31.6,7.)
	g.box(Vector3(0,.03,0),Vector3(14.,.05,3.4),"5f6664")
	for k in 9:g.box(Vector3(k*1.6-6.4,.06,0),Vector3(.1,.02,3.3),"474d4c")
	Kit.booth(b,s.at(143.4,37.2),s.yaw(90),7.,1.15,"WEIGH")
	for v in [[92,46],[30,62],[66,46]]:Kit.marks(b,s.at(v[0],v[1]),s.yaw(90 if v[0]!=30 else 0),6.)
	Kit.drain(b,s.at(36,48.9),s.at(98,48.9))
	Kit.manhole(b,s.at(26.8,22))
	s.keep(57.2,29.4,6.4,5.)

# A container with little detail: ribs only where the camera looks.
static func box_(g,tint,p=Vector3.ZERO,yaw=0.,cool=false):
	var old=P.turn(g,p,Vector3(0,yaw,0))
	var c=Color(tint)
	g.box(Vector3(0,1.3,0),Vector3(5.94,2.46,2.34),c)
	for y in [.1,2.52]:
		for z in [-1,1]:g.box(Vector3(0,y,z*1.18),Vector3(6.06,.17,.12),c.darkened(.24))
		for x in [-1,1]:g.box(Vector3(x*2.98,y,0),Vector3(.12,.17,2.3),c.darkened(.24))
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*2.96,1.3,z*1.17),Vector3(.15,2.6,.15),c.darkened(.28))
	for k in 11:g.box(Vector3(k*.53-2.65,1.3,1.19),Vector3(.2,2.2,.06),c.darkened(.1+.05*(k%3)))
	if cool:
		g.box(Vector3(3.,1.3,0),Vector3(.12,2.1,1.9),"5d6a6c")
		g.rod(Vector3(3.04,1.7,0),Vector3(3.1,1.7,0),.5,DARK,1.,10)
		g.box(Vector3(3.08,.7,0),Vector3(.05,.5,1.5),"3d4448")
	else:
		for z in [-.8,-.3,.3,.8]:g.rod(Vector3(3.02,.3,z),Vector3(3.02,2.3,z),.03,P.CHROME,1.,4)
	for k in 6:g.box(Vector3(k*.98-2.45,2.55,0),Vector3(.3,.04,2.1),c.lightened(.05 if k%2 else 0.))
	P.grime(g,Vector3(-2.8,2.35,1.225),Vector3(2.8,2.35,1.225),.8,6,P.RUST)
	for k in 3:P.scab(g,Vector3(sin(k*2.4)*2.4,2.58,cos(k*1.9)*.8),.9,.3,P.RUST,k,k)
	g.box(Vector3(1.1,1.7,1.235),Vector3(1.4,.42,.02),"cfc7ad")
	g.frame=old

# Open at both ends and without its roof: a short cut through the row.
static func shell_(g,tint):
	var c=Color(tint)
	g.box(Vector3(0,.06,0),Vector3(6.,.1,2.3),"6a5239")
	for z in [-1,1]:
		g.box(Vector3(0,1.3 if z<0 else .7,z*1.16),Vector3(6.,2.5 if z<0 else 1.3,.08),c)
		for x in [-1,1]:g.box(Vector3(x*2.96,1.3,z*1.16),Vector3(.15,2.6,.15),c.darkened(.28))
		g.box(Vector3(0,2.54,z*1.16),Vector3(6.,.12,.12),c.darkened(.24))
	for k in 5:g.box(Vector3(k*1.2-2.4,1.3,-1.1),Vector3(.2,2.3,.06),c.darkened(.15))
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*3.45,1.3,z*1.35),Vector3(1.05,2.4,.07),c.darkened(.12),Vector3(0,x*z*.35,0))

static func maze(s):
	var b=s.b
	for row in s.plan.MAZE:
		for i in row[1].length():
			var kind=row[1][i]
			if kind==".":continue
			var x=s.plan.COLUMN+i*6.6
			var y=row[0]
			if not s.open(x,y,3.02,1.2,0.,.02):
				b.missed.append(["container",Vector2(x,y)])
				continue
			var n=b.rng.randi_range(0,7)
			var turn=b.rng.randf_range(-1.2,1.2)
			if kind=="o":
				lay(s,"open %d"%(n%3),func(g):shell_(g,TINTS[n%3]),x,y,0.)
				for z in [-1.16,1.16]:s.wall(x,y+z,0.,3.,.08)
				continue
			if kind=="r":lay(s,"cooled",func(g):box_(g,"b9bbb3",Vector3.ZERO,0.,true),x,y,turn)
			else:lay(s,"box %d"%n,func(g):box_(g,TINTS[n]),x,y,turn)
			s.wall(x,y,0.,3.03,1.23)
			if kind=="2":
				var m=(n+3)%8
				var p=s.at(x+.15*sin(n),y)
				b.copy(stamp(b,"box %d"%m,func(g):box_(g,TINTS[m])),b.hard,p,s.yaw(turn*1.6),2.6)

# The stamp behind lay(), for pieces that stand on others.
static func stamp(b,key,draw):
	key="port "+key
	if not b.stamps.has(key):
		var g=Geo.new()
		draw.call(g)
		if Geo.lazy:g.dispatch()
		b.stamps[key]=[g,null,null,[]]
	return b.stamps[key]

# The gantry spans the maze from alley to alley, 54 metres. Seen from the
# square its beam and lights tell where the yard lies.
static func gantry(s,x):
	var b=s.b
	for y in [22.2,69.6]:
		Base.rails(b,s.at(38,y),s.at(94,y))
		for k in [-1,1]:
			var g=s.hard(x+k*4.6,y)
			g.box(Vector3(0,.5,0),Vector3(2.6,.8,.8),"3b4145")
			for j in 3:g.rod(Vector3(j*.8-.8,.28,-.26),Vector3(j*.8-.8,.28,.26),.28,"232226",1.,9)
			g.rod(Vector3(0,.8,0),Vector3(-k*2.6,12.4,0),.3,AMBER,.9,8)
			P.hazard(g,Vector3(0,.55,.42),1.6,.5,6)
			s.wall(x+k*4.6,y,0.,1.35,.42)
		var g=s.hard(x,y)
		g.rod(Vector3(-3.6,5.,0),Vector3(3.6,5.,0),.18,AMBER,1.,7)
		g.box(Vector3(0,12.6,0),Vector3(5.6,.6,.7),AMBER)
	for v in [[17.,35.],[35.,53.],[53.,77.]]:
		var half=(v[1]-v[0])*.5
		for k in [-1,1]:P.truss(s.hard(x+k*1.5,v[0]+half),Vector3(0,13.2,-half),Vector3(0,13.2,half),1.1,int(half),AMBER,.07)
	var g=s.hard(x,36.)
	g.box(Vector3(0,14.4,0),Vector3(4.2,1.2,2.6),"6f7672")
	for k in [-1,1]:g.rod(Vector3(k*.8,13.8,0),Vector3(k*.8,8.2,0),.035,"232226",1.,3)
	g.box(Vector3(0,8.1,0),Vector3(6.,.26,2.2),"8f5a26")
	g=s.hard(x+2.6,41.)
	g.box(Vector3(0,11.8,0),Vector3(1.7,1.7,1.9),"c9bfa8")
	g.box(Vector3(0,11.6,.97),Vector3(1.5,1.1,.05),"e4c675")
	for v in [[x,22.6,0],[x,69.,180],[x,40.,180]]:s.light("flood",v[0],v[1],v[2])
	s.light("mast",x,46,0.,12.4)

# A box trailer on its legs, its nose to the left. n 1 stands open at the back.
static func trailer(s,x,y,degrees,n):
	if not s.open(x,y,5.4,1.3,degrees,.05):
		s.b.missed.append(["trailer",Vector2(x,y)])
		return
	lay(s,"trailer %d"%n,func(g):trailer_(g,n),x,y,degrees)
	s.wall(x,y,degrees,5.2,1.2)

static func trailer_(g,n):
	var c=Color(["b9bbb3","7c8a93"][n])
	g.box(Vector3(0,2.3,0),Vector3(10.4,2.5,2.4),c)
	g.box(Vector3(0,.95,0),Vector3(10.2,.22,1.2),DARK)
	for k in 9:g.box(Vector3(k*1.2-4.8,2.3,1.22),Vector3(.1,2.4,.05),c.darkened(.14))
	g.box(Vector3(0,3.58,0),Vector3(10.4,.08,2.3),c.lightened(.08))
	g.box(Vector3(0,2.5,1.24),Vector3(5.,.5,.03),["3f6f78","a2492f"][n])
	for k in 2:
		for z in [-1,1]:g.rod(Vector3(3.2+k*1.2,.5,z*.8),Vector3(3.2+k*1.2,.5,z*1.12),.5,P.RUBBER,1.,12)
	for z in [-1,1]:g.box(Vector3(-3.6,.45,z*.7),Vector3(.16,.9,.16),STEEL)
	if n==1:
		g.box(Vector3(5.16,2.3,0),Vector3(.1,2.3,2.1),"1f2426")
		for z in [-1,1]:g.box(Vector3(5.7,2.3,z*1.3),Vector3(1.1,2.4,.07),c.darkened(.1),Vector3(0,-z*.3,0))
	else:
		for z in [-.6,.6]:g.box(Vector3(5.23,2.3,z),Vector3(.05,2.3,1.1),c.darkened(.1))
	P.grime(g,Vector3(-4.8,3.4,1.24),Vector3(4.8,3.4,1.24),1.,9,"5f5f58")

# ---- cold store ------------------------------------------------------------
# The compressors never stopped. Fog rolls out of the last doors, and in the
# fourth hall the port laid its dead between ice and fish.
static func cold(s):
	var b=s.b
	Kit.block(b,s.at(52,108.5),s.yaw(0),Vector2(22,7.5),4,"lab",func(b2,r,p,yaw,half):chill(b2,r,p,yaw,half),["b2bfc3","a3b1b6"],3.5)
	for v in s.plan.TRACKS:Base.track(b,v)
	var lanes=s.plan.TRACKS.map(func(v):return Area.Lane.new(Area.smooth(v.map(func(q):return Vector2(q[0],q[1])))))
	for w in s.plan.WAGONS:Base.wagon(b,lanes[w[0]].at(w[1]),lanes[w[0]].yaw(w[1]),w[2])
	# Dock doors: a painted bay for each, trailers backed up to the shut ones.
	for k in 6:
		var x=31.2+k*8.3
		for v in [-1.9,1.9]:stripe(s,[x+v,117.6],[x+v,128.6],WHITE,.16,2.2)
	for v in [[44.6,123.2,-90,0],[59.4,123.4,-90,1]]:trailer(s,v[0],v[1],v[2],v[3])
	for x in [31.8,38.,44.6,52.,59.4,66.,72.6]:
		var g=s.cast(x,116.3)
		for k in [-1,1]:g.box(Vector3(k*1.75,.5,.2),Vector3(.3,1.,.5),"2f3435")
		g.box(Vector3(0,.02,.6),Vector3(3.2,.03,.9),AMBER if int(x)%2 else "8f8e88")
	# Fog and frost where the seals have gone.
	for v in [[66,118],[74.6,114],[52,117.6]]:s.light("vents",v[0],v[1])
	for k in 16:
		var g=s.cast(46.+k*2.1,117.+1.5*sin(k*2.4),k*40.)
		g.solid(Vector3(0,.014,0),Vector3(2.2+sin(k*3.),.014,1.3),"b9c6ca" if k%2 else "c6d0d2",.85,Vector3.ZERO,9)
	# Machine yard: condensers in a row, and the pipes to the roof.
	for k in 3:
		var p=s.at(83.4,104.+k*3.6)
		if not b.open(p,[1.3,1.2],s.yaw(90),.2):continue
		Kit.unit(Kit.hard(b,p,s.yaw(90)),Vector3.ZERO,1.5)
		b.wall(p,s.yaw(90),Vector2(1.25,1.))
	for k in 3:P.tube(s.hard(78,103.+k*3.6),[Vector3(4.2,1.,0),Vector3(1.6,1.,0),Vector3(1.6,3.2,0),Vector3(-4.4,3.2,0)],.11,["c9d2d2","9aa8a8","c9d2d2"][k],7)
	s.light("vents",83.4,107)
	Kit.pylon(b,s.at(23.4,126.6),s.yaw(20),"COLD STORE","lab",5.4)
	Kit.words(b,s.at(52,130),s.yaw(0),"KEEP SHUT",WHITE,1.5)
	Kit.drain(b,s.at(29,129.4),s.at(77,129.4))
	for v in [[20,130.6],[80,130.4],[108,104]]:Kit.marks(b,s.at(v[0],v[1]),s.yaw(84 if v[0]!=108 else 20),7.)
	stripe(s,[8,99.4],[28,99.8],"3c8783",.3)
	stripe(s,[76,99.8],[92,98.8],"3c8783",.3)
	s.keep(52,121.5,5.,7.)

static func chill(b,r,p,yaw,half):
	match r:
		0:
			# Racks of boxes, each with a skin of frost.
			for k in 3:
				var q=Kit.off(p,yaw,-half.x+2.+k*3.4,-half.y*.4)
				if b.open(q,[.5,1.5],yaw+PI*.5,.55):Base.rack(b,q,yaw+PI*.5,k)
		1:
			# Sides of beef on their rails. They swing free of the floor.
			for k in 3:
				var q=Kit.off(p,yaw,-half.x*.6+k*half.x*.6,-.4)
				var g=Kit.hard(b,q,yaw)
				g.box(Vector3(0,2.9,0),Vector3(.12,.16,half.y*1.7),STEEL)
				for j in 5:
					var z=(j-2)*half.y*.36
					if (j+k)%4==3:continue
					g.rod(Vector3(0,2.85,z),Vector3(0,2.4,z),.03,P.CHROME,1.,4)
					g.solid(Vector3(0,1.75,z),Vector3(.5,1.4,.36),["8c4038","9a4c40","7c3831"][(j+k)%3],.66,Vector3(.05*sin(j),j*.7,.04*sin(k+j)),8)
					g.box(Vector3(.12,1.8,z),Vector3(.3,1.,.38),"c9b7a2",Vector3(0,j*.7,0))
		2:
			# A burst pipe froze where it ran.
			var g=Kit.cast(b,p,yaw)
			for k in 7:g.solid(Vector3(sin(k*2.4)*half.x*.5,.05+.03*(k%3),cos(k*2.4)*half.y*.5),Vector3(3.,.09,2.2),["c9d6da","b7c8ce","d6dfe0"][k%3],.8,Vector3(0,k,0),9)
			for k in 8:g.solid(Vector3((k-3.5)*.8,2.5,-half.y+.5),Vector3(.2,1.2+.5*sin(k*2.),.2),"cfdce0",.05,Vector3(PI,0,0),5)
			P.tube(Kit.hard(b,p,yaw),[Vector3(-half.x*.8,3.,-half.y+.5),Vector3(half.x*.8,3.,-half.y+.5)],.12,"9aa8a8",7)
			b.add(["crates"],Kit.off(p,yaw,half.x*.45,-half.y*.5),yaw,.6)
		3:
			Plots.shroud(b,p,yaw,3,5,Vector2(1.7,2.9))
			for k in 5:
				var g=Kit.cast(b,Kit.off(p,yaw,(k-2)*1.7,half.y*.66),yaw)
				g.box(Vector3(0,.03,0),Vector3(.7,.02,.4),WHITE)
				g.box(Vector3(0,.045,0),Vector3(.1+.08*(k%3),.02,.24),DARK)

# ---- dockers' canteen ------------------------------------------------------
# Two hundred people held out here. Tables screwed over the windows, cots
# between the counters, and a wall in the yard with a line for every day: 41.
static func canteen(s):
	var b=s.b
	Kit.block(b,s.at(-60,71),s.yaw(0),Vector2(15,6.5),3,"school",func(b2,r,p,yaw,half):mess(b2,r,p,yaw,half),["9a8f7c","857a69"])
	Kit.pylon(b,s.at(-80.4,49.6),s.yaw(-30),"CANTEEN","school",4.8)
	# Tables tipped against the front, with gaps at the doors.
	for k in 5:
		var x=[-71.,-64.6,-55.4,-49.6,-46.6][k]
		var y=[78.8,79.1,78.9,79.2,68.][k]
		var turn=[4,-5,3,-8,88][k]
		if not s.open(x,y,1.3,.35,turn,.05):continue
		lay(s,"tipped",func(g):tipped(g),x,y,turn)
		s.low(x,y,turn,1.25,.3)
	tally(s,-68.6,83.4)
	court(s)
	# Cots under the open sky, once the rooms were full.
	for k in 8:Plots.cot(b,s.at(-47.6+(k%4)*2.1,83.2+(k/4)*3.),s.yaw(4.*sin(k*3.)),k)
	# Water queue: canisters from the tank to the door.
	for k in 9:
		var x=-41.6-.75*k
		if s.open(x,78.+.2*sin(k*2.),.2,.2):lay(s,"canister %d"%(k%3),func(g):canister(g,k%3),x,78.+.2*sin(k*2.),k*30.)
	for v in [[-88,50,-26,4.4],[-36,53.4,0.,4.]]:
		var p=s.at(v[0],v[1])
		if b.open(p,[v[3],1.1],s.yaw(v[2]),.2):Kit.island(b,p,s.yaw(v[2]),Vector2(v[3],1.1),2)
	Kit.kerb(b,s.line([[-98,62],[-84,55],[-80,62],[-82,74],[-98,78],[-98,62]]))
	Kit.kerb(b,s.line([[-38,58],[-20,58],[-20,68],[-38,68],[-38,58]]))
	# Between the hostels: a place to park, a place to smoke.
	Kit.parking(b,s.at(-64.6,111.4),s.yaw(180),4,.5,2.8,5.)
	Kit.manhole(b,s.at(-52,84.6))
	s.keep(-61,90.5,8.,4.6)

static func mess(b,r,p,yaw,half):
	match r:
		0:
			# Kitchen: a long range, pots, the hatch.
			var q=Kit.off(p,yaw,0,-half.y+1.3)
			var g=Kit.hard(b,q,yaw)
			g.box(Vector3(0,.48,0),Vector3(half.x*1.6,.94,1.),P.CHROME)
			g.box(Vector3(0,.98,0),Vector3(half.x*1.64,.07,1.08),"6b7072")
			for k in 4:g.solid(Vector3(k*1.7-2.5,1.22,.05),Vector3(.7,.44,.7),["8d9698","7b8486","a03a2a","8d9698"][k],1.,Vector3.ZERO,12)
			g.box(Vector3(0,2.5,-.2),Vector3(half.x*1.5,.5,1.1),"7b8486")
			b.wall(q,yaw,Vector2(half.x*.82,.54))
		1:
			for k in 6:Plots.cot(b,Kit.off(p,yaw,(k%3-1)*2.6,-half.y+1.6+(k/3)*2.6),yaw,k)
		2:
			for k in 3:
				var q=Kit.off(p,yaw,(k-1)*3.,-half.y*.36)
				if not b.open(q,[.9,.9],yaw,.6):continue
				var g=Kit.hard(b,q,yaw)
				g.box(Vector3(0,.76,0),Vector3(1.6,.07,.8),"8a7452")
				for x in [-.7,.7]:g.box(Vector3(x,.38,0),Vector3(.07,.76,.7),DARK)
				for z in [-.75,.75]:g.box(Vector3(0,.44,z),Vector3(1.5,.06,.3),"7a4a35")
				for j in 3:g.solid(Vector3(j*.5-.5,.86,.1*sin(j*3.)),Vector3(.22,.12,.22),["cfcdc0","4b7284","cfcdc0"][j],.8,Vector3.ZERO,8)
				b.low(q,yaw,Vector2(.8,.42))

static func tipped(g):
	g.box(Vector3(0,.72,0),Vector3(2.4,1.3,.08),"8a7452",Vector3(-.16,0,0))
	for x in [-.9,.9]:
		g.box(Vector3(x,.95,-.45),Vector3(.06,.06,.8),DARK)
		g.box(Vector3(x,.3,-.4),Vector3(.06,.06,.8),DARK)
	for k in 5:g.box(Vector3(k*.5-1.,.7+.2*sin(k*2.),.1),Vector3(.09,.3,.02),"4a3627",Vector3(-.16,0,.3*sin(k*3.)))

static func tally(s,x,y):
	if not s.open(x,y,3.4,.3):return
	var g=s.cast(x,y)
	g.box(Vector3(0,.12,0),Vector3(6.6,.24,.6),"85847e")
	g.box(Vector3(0,1.25,0),Vector3(6.4,2.1,.22),"b4ad9b")
	g.box(Vector3(0,2.34,0),Vector3(6.6,.12,.36),"8f8e88")
	for k in 9:
		var q=Vector3((k%5)*1.16-2.7,1.78-(k/5)*.86,.13)
		for j in (4 if k<8 else 1):g.box(q+Vector3(j*.17,0,0),Vector3(.05,.58,.02),"3a2f2c",Vector3(0,0,.05*sin(k*3.+j)))
		if k<8:g.box(q+Vector3(.26,0,.012),Vector3(.8,.05,.02),"7c2f25",Vector3(0,0,.5))
	s.wall(x,y,0.,3.2,.2)

static func canister(g,n):
	var c=["4f6f82","8a4a3a","c8c2b2"][n]
	g.box(Vector3(0,.24,0),Vector3(.32,.44,.2),c)
	g.box(Vector3(0,.5,0),Vector3(.2,.05,.07),c)
	g.solid(Vector3(.1,.5,0),Vector3(.08,.1,.08),DARK,1.,Vector3.ZERO,6)

# A handball court in faded paint. The goals became stretchers.
static func court(s):
	for v in [[[-71.4,84.8],[-50.6,84.8]],[[-71.4,96.2],[-50.6,96.2]],[[-71.4,84.8],[-71.4,96.2]],[[-50.6,84.8],[-50.6,96.2]],[[-61,84.8],[-61,96.2]]]:stripe(s,v[0],v[1],WHITE,.12,2.)
	for k in 18:
		var a=k*TAU/18.
		if k%7==3:continue
		s.cast(-61.+cos(a)*2.4,90.5+sin(a)*2.4,90.-rad_to_deg(a)).box(Vector3(0,.02,0),Vector3(.74,.02,.1),WHITE)
	var g=s.hard(-50.4,90.5,-90)
	for x in [-1.5,1.5]:g.rod(Vector3(x,0,0),Vector3(x,2.,0),.05,"c23b2c",1.,6)
	g.rod(Vector3(-1.5,2.,0),Vector3(1.5,2.,0),.05,WHITE,1.,6)
	for x in [-1.5,1.5]:s.low(-50.4,90.5+x,0.,.1,.1)

# ---- fuel jetty ------------------------------------------------------------
# Tanks in a basin, one of them peeled open by fire. A pipe rack runs out to the
# loading arms, and the last arm still burns: the night light of the east quay.
static func fuel(s):
	var b=s.b
	for v in [[81.6,-93.6],[90.2,-93.6],[81.6,-83.8],[90.2,-74.4]]:Base.silo(b,s.at(v[0],v[1]))
	burnt_tank(s,81.6,-74.4)
	Base.bund(Base.Turned.new(b,s.plan.TURN),Rect2(76.5,-98.5,18.5,29))
	Kit.words(b,s.at(86,-68),s.yaw(0),"NO FLAME",AMBER,1.5)
	# Pipe rack: along the jetty, then along the head of it.
	for v in [[[104.8,-55.4],[150.6,-55.4]],[[150.6,-55.4],[150.6,-89]]]:rack(s,v[0],v[1])
	for v in [[164.4,-62,0],[164.4,-70,1],[164.4,-80,2]]:arm(s,v[0],v[1],v[2])
	barge(s,132,-67.4)
	catwalk(s,[113.4,-91.9],[149.6,-91.9])
	for v in [[[118,-45.2],[166,-45.2]],[[165.8,-46],[165.8,-97]],[[116.6,-56.4],[148,-56.4]]]:brink(s,v[0],v[1])
	stripe(s,[118,-54.2],[149,-54.2],"a33a2d",.24)
	stripe(s,[151.6,-88],[151.6,-55],"a33a2d",.24)
	Kit.hatch(b,s.at(158.6,-83.6),s.yaw(0),Vector2(3.6,2.6),"a33a2d")
	for v in [[92,-60],[110,-50],[88,-34]]:Kit.manhole(b,s.at(v[0],v[1]))
	Kit.drain(b,s.at(106,-116),s.at(106.6,-80))
	# What ran out of the tank, down to the quay road.
	for k in 9:
		var g=s.hard(78.4-.4*k+sin(k*2.),-68.6+k*1.5,k*50.)
		g.solid(Vector3(0,.012,0),Vector3(3.4,.012,2.),"262424" if k%2 else "2e2b2a",.85,Vector3.ZERO,10)
	s.keep(158,-74,5.,8.)
	s.keep(69,-71.4,3.,2.6)
	s.keep(111.4,-91.9,2.6,2.)

static func burnt_tank(s,x,y):
	var b=s.b
	for k in 16:
		var a=k*TAU/16.
		# Torn down towards the south-east, curled outwards at the top.
		var h=7.-5.4*maxf(0.,cos(a-.9))+.5*sin(k*2.7)
		var g=s.hard(x+cos(a)*2.95,y+sin(a)*2.95,90.-rad_to_deg(a))
		g.box(Vector3(0,h*.5,0),Vector3(1.2,h,.14),["4a3a31","3a322e","5f4334"][k%3])
		g.box(Vector3(0,h+.22,.2),Vector3(1.1,.5,.12),"6b4434",Vector3(.7+.2*sin(k*2.),0,.1*sin(k*3.)))
		if k%3==0:g.box(Vector3(0,h*.6,.1),Vector3(1.22,.1,.05),"2a2625")
	var g=s.hard(x,y)
	g.solid(Vector3(0,.3,0),Vector3(5.4,.6,5.4),"2a2625",.7,Vector3.ZERO,12)
	for k in 6:g.box(Vector3(cos(k*1.1)*1.4,1.,sin(k*1.1)*1.4),Vector3(1.8,.08,.9),"4a3a31",Vector3(.6,k*1.4,.3))
	s.light("embers",x,y)
	s.wall(x,y,0.,2.5,2.5)
	s.wall(x,y,45.,2.5,2.5)

static func rack(s,a,c):
	var line=Kit.along([s.at(a[0],a[1]),s.at(c[0],c[1])],4.6)
	for v in line:
		var g=Kit.hard(s.b,v[0],v[1])
		var w=v[3]
		for z in [-.62,.62]:g.rod(Vector3(0,0,z),Vector3(0,3.3,z),.09,"6c7a7c",1.,6)
		for y in [2.2,3.1]:g.box(Vector3(0,y,0),Vector3(.14,.14,1.7),"6c7a7c")
		for k in 4:
			var y=2.42 if k<2 else 3.32
			var z=(k%2-.5)*.8
			if Kit.wear(v[0],7.)<.12 and k==1:continue
			g.rod(Vector3(-w*.5,y,z),Vector3(w*.5,y,z),[.19,.15,.17,.12][k],["a33a2d","b9bbb3","6f7f62","c39a37"][k],1.,8)
			g.rod(Vector3(-.12,y,z),Vector3(.12,y,z),.24,"5d6a6c",1.,8)
		s.b.low(v[0],v[1],Vector2(.2,.75))

static func arm(s,x,y,n):
	if not s.open(x,y,1.,1.):return
	var g=s.hard(x,y)
	var c="5f4334" if n==2 else ["a33a2d","b9bbb3"][n]
	g.box(Vector3(0,.3,0),Vector3(1.7,.6,1.7),"8f8e88")
	g.rod(Vector3(0,.5,0),Vector3(0,5.2,0),.24,c,.9,8)
	g.rod(Vector3(0,5.2,0),Vector3(3.4,7.4 if n<2 else 3.4,.6),.16,c,.8,7)
	g.rod(Vector3(3.4,7.4 if n<2 else 3.4,.6),Vector3(4.6,1.6 if n<2 else .2,.8),.13,c,.9,7)
	g.box(Vector3(-1.,5.7,-.2),Vector3(1.,.8,.7),"5d6a6c")
	P.ring(g,Vector3(0,1.5,.36),.34,.04,AMBER,10,Vector3.BACK)
	s.wall(x,y,0.,.85,.85)
	if n<2:return
	for k in 5:g.solid(Vector3(sin(k*2.4)*1.6,.012+.002*k,1.6+cos(k*2.4)),Vector3(2.4,.012,1.6),"262424",.85,Vector3(0,k,0),9)
	s.light("embers",x,y+1.8)
	s.b.put(["embers"],s.at(x-.4,y+2.2),0.)
	s.b.arena.lamp(s.at(x-2.4,y+3.4))

# The tanker barge beside the jetty. Fire broke her back.
static func barge(s,x,y):
	for k in 7:
		var sag=[0.,-.1,-.3,-.75,-.4,-.15,0.][k]
		var g=s.hard(x+(k-3)*4.2,y,0.,-1.3+sag)
		var burnt=k in [2,3,4]
		var wide=8. if k>0 and k<6 else 6.6
		g.box(Vector3(0,.2,0),Vector3(4.16,1.9,wide),"3a322e" if burnt else HULL,Vector3(0,0,.03*(k-3)))
		g.box(Vector3(0,1.2,0),Vector3(4.18,.12,wide+.1),"4a4340" if burnt else "7a7a70",Vector3(0,0,.03*(k-3)))
		for z in [-1,1]:g.rod(Vector3(-2.1,1.75,z*wide*.48),Vector3(2.1,1.75,z*wide*.48),.04,STEEL,1.,4)
		if k in [1,2,5]:g.solid(Vector3(0,1.5,1.6),Vector3(1.5,.6,1.5),"5d6a6c",.9,Vector3.ZERO,12)
		if k!=3:
			for z in [-.5,.2]:g.rod(Vector3(-2.1,1.55,z),Vector3(2.1,1.55,z),.12,["a33a2d","6f7f62"][int(z>0.)],1.,7)
		else:
			for j in 6:g.box(Vector3(sin(j*2.)*1.2,1.3,cos(j*2.3)*2.6),Vector3(1.4,.08,1.),"5f4334",Vector3(.7*sin(j),j,.5))
	var g=s.hard(x-13.4,y,0.,-1.3)
	g.box(Vector3(0,2.4,0),Vector3(3.6,2.4,5.6),"b9b2a0")
	g.box(Vector3(0,3.7,0),Vector3(4.,.16,6.),"8f3d2c")
	for k in 3:g.box(Vector3(1.83,2.8,k*1.7-1.7),Vector3(.05,.8,1.3),"243036")
	g.solid(Vector3(-.8,4.6,1.),Vector3(.9,1.7,.9),"2f3438",.9,Vector3.ZERO,10)
	s.light("embers",x,y)

# Grating over open water, with rails.
static func catwalk(s,a,c):
	var b=s.b
	var from=s.at(a[0],a[1])
	var to=s.at(c[0],c[1])
	for v in Kit.along([from,to],1.5):
		var g=Kit.hard(b,v[0],v[1])
		var w=v[3]
		g.box(Vector3(0,-.02,0),Vector3(w-.03,.07,3.1),"6f7674" if int(v[2])%2 else "666d6b")
		for k in 5:g.box(Vector3((k-2)*w*.19,.025,0),Vector3(.05,.02,3.),"4d5453")
		for z in [-1.6,1.6]:
			g.box(Vector3(0,-.08,z),Vector3(w,.22,.12),"5a6260")
			g.rod(Vector3(0,0,z),Vector3(0,1.05,z),.04,AMBER,1.,5)
			for y in [.55,1.05]:g.rod(Vector3(-w*.5,y,z),Vector3(w*.5,y,z),.03,AMBER,1.,4)
		if int(v[2]/1.5)%4==1:
			for z in [-1.3,1.3]:g.rod(Vector3(0,-2.6,z),Vector3(0,0,z),.16,"4a5453",1.,7)
	var way=from.direction_to(to)
	var n=5
	for k in n:
		for z in [-1.6,1.6]:b.low(from.lerp(to,(k+.5)/n)+way.orthogonal()*z,-way.angle(),Vector2(from.distance_to(to)/n*.5,.1))

# ---- plots -----------------------------------------------------------------
# Every plot has its boundary, and every boundary two ways through at least.
# Roads and doorsteps are left out by the kit; the pairs below are more gaps:
# [metres along the line, width].
static func fences(s):
	var b=s.b
	# Customs: steel palisade, the port begins behind it.
	Kit.palisade(b,s.line([[-114.2,57],[-114.2,49]]))
	Kit.palisade(b,s.line([[-142,8],[-121,8]]),[[6,4.4]])
	Kit.palisade(b,s.line([[-86,16],[-80,-8]]),[[14,4.4]])
	Kit.slide(b,s.at(-114.2,34),s.yaw(-90),10.,.95)
	# Dry dock: palisade towards the road, open where the plates came in.
	Kit.palisade(b,s.line([[-96,-12.6],[-79,-19.4],[-66,-19.4]]),[[8,4.4],[24,4.4]],"6d5f50")
	Kit.palisade(b,s.line([[-66.8,-45],[-68.4,-62]]),[],"6d5f50")
	Kit.palisade(b,s.line([[-142,-22],[-142.6,-27]]),[],"6d5f50")
	# Canteen: low brick with rails inside the loop.
	Kit.brick(b,s.line([[-76.4,49.6],[-99.6,60],[-106.6,78],[-93.4,91.4],[-64,99],[-35,97],[-17.6,91.4]]),[[14,4.6],[37,4.6],[62,4.6],[90,5.],[118,5.]])
	Kit.brick(b,s.line([[-10.6,50],[-9.6,68],[-8.4,72]]),[[12,5.]])
	# Container yard: chain-link with barbed wire along the ring road.
	Kit.chain(b,s.line([[33.8,2.],[50,-3.],[70,-7.],[82,3.4]]),[[12,4.6],[42,4.6]],true,.25)
	Kit.chain(b,s.line([[96.6,58],[86.8,75.]]),[[10,4.6]],true,.2)
	Kit.chain(b,s.line([[108.6,3.6],[108.6,22]]),[[10,5.]],true,.2)
	Kit.jersey(b,s.line([[113,23.4],[119,23.6]]))
	Kit.jersey(b,s.line([[134.4,23.4],[142,22.8]]))
	# Cold store: rails on one side, the street on the other.
	Kit.chain(b,s.line([[7,88.4],[30,87.8],[60,89.]]),[[13,4.6],[38,4.6]],true,.25)
	Kit.palisade(b,s.line([[7.4,100.2],[7.8,126]]),[[5,4.4]],"51707a")
	Kit.palisade(b,s.line([[106.4,90.6],[115.6,109]]),[[13,4.4]],"51707a")
	# Tank farm: chain-link on the road, blocks where the quarantine line stood.
	Kit.chain(b,s.line([[72,-36],[72,-60]]),[[13.5,4.6]],true,.1)
	Kit.chain(b,s.line([[106.4,-64],[106.8,-86]]),[[11,4.2]],true,.1)
	Kit.jersey(b,s.line([[118.6,-56.8],[118.6,-54.4]]))
	Kit.jersey(b,s.line([[118.6,-47.6],[118.6,-45]]))
	Kit.bollards(b,s.at(152,-46.6),s.at(162,-46.6),2.2)
