extends RefCounted
# Set pieces of Iron Yard. `b` is the builder in area_build.gd. Local x runs to
# the right and z towards the camera when the yaw is 0, metres everywhere.
const Kit=preload("res://old/area_modern.gd")
const FK=preload("res://old/area_fort_kit.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Base=preload("res://old/area_parts.gd")
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const IRON="4a4544"
const RUST=["7a4c38","6b4636","84583f"]
const STEEL="6d7577"
const DARK="2f3234"
const EMBER="e8702c"
const HEAT="ffb35a"
const COAT=["6b7a80","8b5344","8d8a7c","5d6b56","a19a88","7a6a45","6d4a4a"]
const FURNACE=Vector2(-26,-52)
const TOWER=Vector2(31,-69)

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func lay(b,key,draw,p,yaw,y=0.,into="hard"):
	key="iron "+key
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.cast),p,yaw,y+b.area.height(p))
static func earth(b,p,yaw=0.):return Pine.earth(b,p,yaw,b.area.height(p))
# Lit parts keep their colour at night. One node per piece.
static func shine(b,g,p,yaw=0.,y=0.):
	var node=g.build(b.arena)
	node.material_override=Kit.lit()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(p.x,y,p.y)
	node.rotation.y=yaw
static func light(b,p,yaw):b.arena.fixtures.append(["flood",p,yaw,null])

static func furnish(b,plan):
	Pine.plant(b)
	furnace(b,FURNACE)
	tap(b)
	stoves(b)
	casting(b,Vector2(-72,-26),Vector2(16,8))
	hall_yard(b)
	ore(b)
	conveyor(b)
	bridge(b,plan.DECK)
	for i in plan.PITS.size():pit(b,plan.PITS[i],i)
	pots(b)
	arch(b)
	press(b,Vector2(126,82))
	magnet(b,Vector2(135.6,90.4),Vector2(119,86))
	for v in [[[24,66],[8,80],[12,98],[30,109],[46,108]],[[54,107],[62,105],[82,94],[100,84]],[[30,74],[25,87],[34,98]],[[57,76],[65,87],[61,98]],[[70,75],[87,81]],[[-15,92],[-9,111],[13,125]],[[44,127],[72,124.6],[95,111.6]]]:canyon(b,v)
	camp(b)
	for v in plan.SHUT:Base.gate(b,Vector2(v[0],v[1]))
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.markers(b)
	FK.plots(b,func(p):return ground(b,p))
	for v in [[0,0,12,10],[-60,-6,7,4],[-118,-66,9,9],[62,-111,9,6],[122,99,8,3],[97,-4,4.4,40]]:b.keep(Vector2(v[0],v[1]),Vector2(v[2],v[3]))

static func ground(b,p):
	var name=b.area.district(p).name
	if name=="WORKERS' YARD":return ["857d73",["rail","pale"][int(absf(p.y))%2]]
	return ["7b7a7b",["wire","pale",null][int(absf(p.x))%3]]

# ---- blast furnace -------------------------------------------------------------
# Nineteen metres of plate over a hearth that burned through.
static func furnace(b,p):
	var g=Kit.cast(b,p)
	g.solid(Vector3(0,.35,0),Vector3(13.4,.7,13.4),"77726c",.94,Vector3.ZERO,12)
	g=Kit.hard(b,p)
	g.solid(Vector3(0,2.5,0),Vector3(8.2,4.,8.2),"5a4a43",1.04,Vector3.ZERO,18)
	g.solid(Vector3(0,5.6,0),Vector3(8.5,2.4,8.5),"6b4c3e",1.12,Vector3.ZERO,18)
	g.solid(Vector3(0,10.4,0),Vector3(9.4,7.4,9.4),"70503f",.6,Vector3.ZERO,18)
	g.solid(Vector3(0,14.9,0),Vector3(5.6,1.6,5.6),"5d4a42",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,16.4,0),Vector3(5.6,1.5,5.6),"7a5a48",.42,Vector3.ZERO,16)
	g.solid(Vector3(0,17.8,0),Vector3(2.2,1.6,2.2),IRON,1.2,Vector3.ZERO,12)
	for k in 7:
		var y=7.2+k*1.05
		g.solid(Vector3(0,y,0),Vector3.ONE*(9.44-.5*k)*Vector3(1,0,1)+Vector3(0,.12,0),"55413a",1.,Vector3.ZERO,18)
	for k in 14:
		var a=k*TAU/14.
		var c=a+.18
		P.grime(g,Vector3(sin(a)*4.3,4.4,cos(a)*4.3),Vector3(sin(c)*4.3,4.4,cos(c)*4.3),2.2,3,"8a5a3c")
	# Blast ring and its blowpipes.
	P.ring(g,Vector3(0,5.4,0),5.7,.5,"6d7577",24,Vector3.UP,0.,TAU,8)
	for k in 12:
		var d=Vector3(cos(k*TAU/12.),0,sin(k*TAU/12.))
		g.rod(d*5.6+Vector3(0,5.2,0),d*4.3+Vector3(0,3.1,0),.17,"7f8788",.8,6)
	# Floors with railings, narrower as they climb.
	for v in [[7.4,6.3],[11.,5.2],[15.7,4.1]]:
		g.solid(Vector3(0,v[0],0),Vector3(v[1]*2.,.16,v[1]*2.),"4f5557",1.,Vector3.ZERO,16)
		P.ring(g,Vector3(0,v[0]+1.,0),v[1]-.1,.045,"b1833c",16)
		for k in 16:
			var d=Vector3(cos(k*TAU/16.),0,sin(k*TAU/16.))*(v[1]-.1)
			g.rod(d+Vector3(0,v[0],0),d+Vector3(0,v[0]+1.,0),.035,"b1833c",1.,4)
	for k in 4:
		var d=Vector3(cos(k*PI*.5+PI*.25),0,sin(k*PI*.5+PI*.25))
		g.rod(d*6.3+Vector3(0,.4,0),d*5.6+Vector3(0,15.6,0),.27,"5a625f",.8,8)
		g.box(d*6.3+Vector3(0,.5,0),Vector3(1.2,1.,1.2),"77726c",Vector3(0,PI*.25,0))
	# Uptakes, the great downcomer and the dust catcher it feeds.
	for s in [-1,1]:P.tube(g,[Vector3(s*1.6,16.,0),Vector3(s*2.2,18.6,0),Vector3(0,20.2,0)],.5,"7a5a48",10)
	P.tube(g,[Vector3(0,20.2,0),Vector3(6.,18.,-3.),Vector3(12.4,9.6,-6.4)],.8,"7a5a48",12)
	P.ring(g,Vector3(6.,18.,-3.),.9,.14,IRON,12,Vector3(.7,-.7,-.3).normalized())
	P.truss(g,Vector3(0,18.4,0),Vector3(0,22.6,0),.8,5,"b1833c",.05,.5)
	# Burnt opening over the tap, bricks showing.
	for k in 9:g.box(Vector3(sin(k*2.)*1.5,1.4+.27*k,4.16),Vector3(.9,.24,.3),["8a5a45","74493a","a0735a"][k%3],Vector3(0,.1*sin(k*3.),.06*cos(k*2.)))
	g.solid(Vector3(0,1.5,4.35),Vector3(1.5,1.7,.3),"1f1c1c",.7,Vector3.ZERO,8)
	P.ladder(g,Vector3(3.2,.6,5.7),Vector3(2.8,15.6,3.4),.55,30)
	var glow=Geo.new()
	glow.solid(Vector3(0,1.4,4.5),Vector3(.9,1.1,.12),HEAT,.7,Vector3.ZERO,8)
	for k in 5:
		var a=PI*.5+(k-2)*.42
		glow.solid(Vector3(cos(a)*4.36,3.1,sin(a)*4.36),Vector3(.26,.26,.26),EMBER,1.,Vector3.ZERO,7)
	glow.solid(Vector3(0,22.7,0),Vector3(.3,.3,.3),"ff4a2a",.8,Vector3.ZERO,8)
	shine(b,glow,p)
	for v in [[0,4.1,4.1],[PI*.25,4.1,4.1]]:b.wall(p,v[0],Vector2(v[1],v[2]))
	for k in 4:b.wall(p+Vector2.from_angle(k*PI*.5+PI*.25)*6.3,PI*.25,Vector2(.62,.62))
	b.arena.fixtures.append(["mast",p,0.,20.9])
	b.arena.fixtures.append(["embers",p+Vector2(0,5.4),0.,null])
	# Dust catcher.
	var q=p+Vector2(12.4,-6.4)
	g=Kit.hard(b,q)
	g.solid(Vector3(0,7.4,0),Vector3(4.8,4.6,4.8),"6b4c3e",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,4.,0),Vector3(1.2,2.4,1.2),"5d4a42",4.,Vector3.ZERO,16)
	g.solid(Vector3(0,10.2,0),Vector3(4.8,1.2,4.8),"7a5a48",.3,Vector3.ZERO,16)
	for k in 4:
		var d=Vector3(cos(k*PI*.5+PI*.25),0,sin(k*PI*.5+PI*.25))*2.5
		g.rod(Vector3(d.x,0,d.z),Vector3(d.x,7.,d.z),.17,"5a625f",1.,7)
		b.wall(q+Vector2(d.x,d.z),0.,Vector2(.3,.3))
	g.solid(Vector3(0,.4,0),Vector3(3.,.8,3.),"5b514b",.1,Vector3.ZERO,9)

# Three hot-blast stoves, the main between them, and the stack behind.
static func stoves(b):
	for i in 3:
		var p=Vector2(-38.5+i*7.2,-73.4+.6*(i%2))
		var h=[11.6,12.4,10.8][i]
		var g=Kit.hard(b,p)
		g.solid(Vector3(0,.3,0),Vector3(6.2,.6,6.2),"77726c",.96,Vector3.ZERO,12)
		g.solid(Vector3(0,h*.5,0),Vector3(5.2,h,5.2),["6d5a50","75604f","66554e"][i],1.,Vector3.ZERO,16)
		g.solid(Vector3(0,h+.8,0),Vector3(5.2,1.6,5.2),"80685a",.42,Vector3.ZERO,16)
		for k in 4:g.solid(Vector3(0,1.6+k*h*.23,0),Vector3(5.28,.14,5.28),"4f4540",1.,Vector3.ZERO,16)
		for k in 5:P.grime(g,Vector3(sin(k*.5-1.)*2.64,h-.6,cos(k*.5-1.)*2.64),Vector3(sin(k*.5-.8)*2.64,h-.6,cos(k*.5-.8)*2.64),3.,3,"8a5a3c")
		P.tube(g,[Vector3(1.2,1.8,2.4),Vector3(1.2,1.8,4.2),Vector3(1.2,4.8,4.2)],.42,"6d7577",8)
		b.wall(p,0.,Vector2(2.2,2.2))
		b.wall(p,PI*.25,Vector2(2.2,2.2))
	var g=Kit.hard(b,Vector2(-30,-69.6))
	P.tube(g,[Vector3(-8.6,4.8,0),Vector3(9.6,4.8,0),Vector3(6.,5.4,12.)],.55,"6d7577",10)
	for x in [-8.,-1.,8.6]:
		g.rod(Vector3(x,0,0),Vector3(x,4.4,0),.18,"5a625f",1.,7)
		b.wall(Vector2(-30+x,-69.6),0.,Vector2(.22,.22))
	var c=Vector2(-14,-78.6)
	if b.open(c,[1.5,1.5],0.,.3):
		g=Kit.cast(b,c)
		g.solid(Vector3(0,.6,0),Vector3(3.6,1.2,3.6),"77726c",.95,Vector3.ZERO,12)
		g.solid(Vector3(0,8.4,0),Vector3(2.7,15.,2.7),"80604f",.66,Vector3.ZERO,14)
		for y in [12.6,14.4]:g.solid(Vector3(0,y,0),Vector3(2.12,.9,2.12),"a59b8c" if y<14. else "8a4434",.97,Vector3.ZERO,14)
		b.wall(c,0.,Vector2(1.3,1.3))

# ---- the frozen tap --------------------------------------------------------------
# Iron ran down the channel, over the pig beds and set. Heat still shows in the
# cracks. Nothing here stands higher than a boot, so all of it can be crossed.
static func channel(b,glow,mid,points,wide):
	for v in Kit.along(points,1.15):
		var p=v[0]
		var g=Kit.cast(b,p,v[1])
		if b.area.laid(p):continue
		for s in [-1,1]:g.box(Vector3(0,.13,s*(wide*.5+.17)),Vector3(v[3]+.02,.3,.3),["6f6a63","7a746b"][int(v[2])%2])
		g=Kit.hard(b,p,v[1])
		g.box(Vector3(.08*sin(v[2]*3.),.09,.05*cos(v[2]*2.)),Vector3(v[3]*.84,.12,wide*.8),["3b3535","443c3a","332f30"][int(v[2]*2.)%3],Vector3(.03*sin(v[2]*5.),.12*sin(v[2]*4.),0))
		# Drawn in the frame of the node, which stands at mid.
		glow.at(Vector3(p.x-mid.x,.05,p.y-mid.y),v[1])
		glow.box(Vector3.ZERO,Vector3(v[3]+.02,.05,wide*.96),Color(EMBER).lerp(Color("8c2f1c"),clampf(v[2]/30.,0.,.85)))
		glow.at()

static func pigs_(g,n):
	for k in 6:
		if (k+n)%5==4:continue
		g.solid(Vector3(k*.62-1.55,.13,.02*sin(k+n)),Vector3(.4,.24,1.9),["4c4644","433e3e","57504c"][(k+n)%3],.76,Vector3(.02*sin(k*2.),.05*sin(k*3.+n),0),4)
	g.box(Vector3(0,.12,-1.16),Vector3(3.8,.2,.26),"3f3a3a")

static func tap(b):
	var mid=Vector2(-14,-30)
	var glow=Geo.new()
	channel(b,glow,mid,[[-26,-46.6],[-25,-39],[-18,-33],[-9,-31],[2,-30.4],[8,-30]],.9)
	channel(b,glow,mid,[[-25,-39],[-28,-32.4],[-27,-24]],.7)
	channel(b,glow,mid,[[-9,-31],[-8,-24],[-9.6,-17.4]],.7)
	for v in [[-22.6,-28],[-17.8,-28],[-13.2,-28],[-22.6,-24.4],[-17.8,-24.4],[-13.2,-24.4],[-22.6,-20.8],[-17.8,-20.8],[-3.6,-27.4],[1.4,-27.4],[6.4,-27.4],[-3.6,-23.8],[1.4,-23.8]]:
		var q=Vector2(v[0],v[1])
		var n=int(absf(q.x*2.+q.y))%5
		lay(b,"pigs %d"%n,func(g):pigs_(g,n),q,.02*sin(q.x))
	# Where it left the sand: a skin of iron over the floor.
	var spill=Vector2(-10.6,-13.6)
	var g=Kit.hard(b,spill)
	for k in 26:
		var a=k*2.4
		var r=.72*sqrt(k)
		var q=Vector3(cos(a)*r*1.5,0,sin(a)*r)
		g.solid(q+Vector3(0,.05,0),Vector3(1.25,.1,.96),["3b3535","443c3a","332f30","4d4543"][k%4],.86,Vector3(.03*sin(k*2.),k*1.1,0),6)
	glow.at(Vector3(spill.x-mid.x,.025,spill.y-mid.y))
	glow.solid(Vector3.ZERO,Vector3(7.6,.04,4.8),"b0451f",.96,Vector3.ZERO,16)
	glow.at()
	shine(b,glow,mid)
	# Moulds and bars stacked waist high around the call point: cover, not walls.
	for v in [[6.8,-1.6,.3],[-7.4,-.8,-.2],[2.6,7.4,.1],[-3.4,6.9,-.25]]:
		var q=Vector2(v[0],v[1])
		lay(b,"moulds",moulds_,q,v[2])
		b.low(q,v[2],Vector2(1.05,.56))
	Kit.hatch(b,Vector2(0,10.6),0.,Vector2(5,.7),Kit.YELLOW)
	Kit.words(b,Vector2(0,13.4),0.,"HOT METAL",Kit.PAINT,1.3)
	Kit.drain(b,Vector2(-30,-9),Vector2(-14,-9))
	FK.stains(b,Vector2(12,6),1.)
	FK.stains(b,Vector2(-18,2),2.)
static func moulds_(g):
	for s in [-1,1]:
		g.solid(Vector3(s*.52,.5,0),Vector3(.94,1.,1.06),["5b5350","675d57"][int(s>0)],.84,Vector3(0,.05*s,0),4)
		g.box(Vector3(s*.52,1.,0),Vector3(.5,.05,.6),"2a2726",Vector3(0,.05*s,0))
	g.box(Vector3(-.4,1.1,.05),Vector3(.3,.2,1.),"57504c",Vector3(0,.4,0))

# ---- casting hall ------------------------------------------------------------------
static func casting(b,p,half):
	var look=Kit.LOOKS["plant"].duplicate()
	look[0]="7c6256"
	look[1]="6b534a"
	look[2]="98887a"
	var nx=int(half.x)
	var ny=int(half.y)
	for i in nx:
		for j in ny:
			var q=p+Vector2(((i+.5)/nx*2.-1.)*half.x,((j+.5)/ny*2.-1.)*half.y)
			if Kit.wear(q,6.)<.04:continue
			Kit.cast(b,q).box(Vector3(0,.012,0),Vector3(half.x*2./nx-.03,.05,half.y*2./ny-.03),Color("615c5a" if (i+j)%2 else "575351").darkened(.14*Kit.wear(q)))
	Kit.partition(b,p,0.,Vector2(-half.x,half.y),half,[.16,.5,.84],look,4.4,2.,"#w")
	Kit.partition(b,p,0.,Vector2(half.x,-half.y),-half,[.26,.74],look,4.8,1.8,"w#")
	Kit.partition(b,p,0.,-half,Vector2(-half.x,half.y),[.5],look,4.4,1.9)
	Kit.partition(b,p,0.,half,Vector2(half.x,-half.y),[.5],look,4.4,1.9)
	# Columns, crane rails and what is left of the roof along the back.
	for i in 5:
		var x=(i-2)*half.x*.44
		for s in [-1,1]:
			var q=p+Vector2(x,s*half.y*.66)
			var g=Kit.hard(b,q)
			var h=7.2 if s<0 else 3.2-.7*(i%2)
			g.box(Vector3(0,h*.5,0),Vector3(.4,h,.4),"6a4a3c")
			g.box(Vector3(0,.3,0),Vector3(.8,.6,.8),"77726c")
			b.wall(q,0.,Vector2(.4,.4))
		if i<4:
			var g=Kit.hard(b,p+Vector2(x+half.x*.22,-half.y*.66))
			g.box(Vector3(0,6.7,0),Vector3(half.x*.45,.5,.3),"b1833c" if i!=2 else "8f6a30")
			g.box(Vector3(0,7.6,-1.3),Vector3(half.x*.42,.12,3.),["6f7a78","7a5a48","66706e","84583f"][i],Vector3(.24,0,.03*sin(i*3.)))
			P.truss(g,Vector3(-half.x*.22,7.3,0),Vector3(half.x*.22,7.3,0),.5,5,"6a4a3c",.04)
	# The ladle fell from its hook and froze as it poured.
	var q=p+Vector2(1.4,-.8)
	var g=Kit.hard(b,q,.3)
	var old=P.turn(g,Vector3(0,1.9,0),Vector3(0,0,-1.12))
	g.solid(Vector3(0,.2,0),Vector3(3.5,3.4,3.5),"5b504a",1.14,Vector3.ZERO,16)
	g.solid(Vector3(0,1.92,0),Vector3(4.2,.24,4.2),"6d6058",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,2.05,0),Vector3(3.4,.06,3.4),"241f1f",1.,Vector3.ZERO,16)
	for y in [-.8,.4]:g.solid(Vector3(0,y,0),Vector3(3.86+.2*y,.2,3.86+.2*y),"463d39",1.,Vector3.ZERO,16)
	for s in [-1,1]:g.rod(Vector3(0,.6,s*1.8),Vector3(0,.6,s*2.5),.28,"8f8a80",1.,10)
	g.frame=old
	b.wall(q,.3,Vector2(1.9,1.8))
	g=Kit.hard(b,q+Vector2(4.4,.9))
	for k in 24:
		var a=k*2.4
		var r=.62*sqrt(k)
		g.solid(Vector3(cos(a)*r*1.4,.07,sin(a)*r),Vector3(1.2,.14,.9),["3b3535","443c3a","332f30","4d4543"][k%4],.8,Vector3(.05*sin(k*2.),k*1.1,0),6)
	var glow=Geo.new()
	glow.solid(Vector3(0,.035,0),Vector3(7.4,.05,4.6),"c25322",.96,Vector3.ZERO,16)
	shine(b,glow,q+Vector2(4.4,.9))
	# Travelling crane with its hook run out over the spill.
	g=Kit.hard(b,p+Vector2(4.6,0))
	for s in [-1,1]:P.truss(g,Vector3(s*.9,7.4,-half.y*.7),Vector3(s*.9,6.1,half.y*.2),.6,6,"b1833c",.05)
	g.box(Vector3(0,7.9,-3.4),Vector3(2.4,.9,1.6),STEEL)
	g.rod(Vector3(0,7.4,-3.4),Vector3(.2,3.4,-3.),.04,DARK,1.,4)
	g.solid(Vector3(.2,3.2,-3.),Vector3(.5,.6,.3),"b1833c",.7,Vector3.ZERO,8)
	# Moulds wait in a row on their cars.
	for k in 6:
		var m=p+Vector2(-13.4+k*2.1,3.1)
		if k==3 or not b.open(m,[.7,.7],0.,.05):continue
		var c=Kit.hard(b,m,.04*sin(k*3.))
		c.solid(Vector3(0,1.05,0),Vector3(1.2,1.7,1.2),["5b5350","675d57","514a48"][k%3],.86,Vector3.ZERO,8)
		c.box(Vector3(0,.14,0),Vector3(1.5,.24,1.5),DARK)
		c.solid(Vector3(0,1.92,0),Vector3(.8,.06,.8),"241f1f",1.,Vector3.ZERO,8)
		b.low(m,0.,Vector2(.72,.72))
	Base.rails(b,p+Vector2(-half.x+1.,4.4),p+Vector2(-1.,4.4))
	b.keep(p,half+Vector2(.4,.4))

static func coil_(g,n):
	for k in 3:
		if n==1 and k==2:continue
		g.rod(Vector3(k*1.24-1.24,.6,-.55),Vector3(k*1.24-1.24,.6,.55),.6,["7f8788","8b7466","737c7e"][(k+n)%3],1.,16)
		for s in [-1,1]:g.rod(Vector3(k*1.24-1.24,.6,s*.56),Vector3(k*1.24-1.24,.6,s*.565),.24,"26282a",1.,10)
		g.box(Vector3(k*1.24-1.24,.6,0),Vector3(1.23,.08,.08),"b1833c",Vector3(0,0,k*.7))
	g.box(Vector3(0,.07,0),Vector3(3.8,.14,.9),"6b563f")
static func billet_(g,n):
	for j in 4:
		for k in 5:g.box(Vector3(.1*sin(j*3.+k+n),.14+j*.24,k*.27-.54),Vector3(4.6,.2,.22),RUST[(j+k+n)%3])
	for s in [-1,1]:g.box(Vector3(s*1.5,.5,0),Vector3(.1,1.1,1.5),DARK)
static func stock(b,kind,p,yaw,n):
	var half=Vector2(1.95,.62) if kind=="coil" else Vector2(2.35,.72)
	if not b.open(p,[half.x,half.y],yaw,.1):return
	n%=3
	if kind=="coil":lay(b,"coil %d"%n,func(g):coil_(g,n),p,yaw)
	else:lay(b,"billet %d"%n,func(g):billet_(g,n),p,yaw)
	b.low(p,yaw,half)
static func hall_yard(b):
	for i in 3:
		stock(b,"coil",Vector2(-85.4+i*4.8,-14.2),0.,i)
		if i!=1:stock(b,"coil",Vector2(-85.4+i*4.8,-11.),0.,i+1)
	for i in 3:stock(b,"billet",Vector2(-66+i*5.6,-14.),0.,i)
	Base.gantry(b,Vector2(-56.5,-3),PI*.5)
	Kit.kerb(b,[[-90,2],[-66,9.6]],[[9,5.]])
	Kit.chain(b,[[-94,-44],[-92.4,-12]],[[14,4.]],false,.4)
	Kit.words(b,Vector2(-72,-7.6),0.,"KEEP CLEAR",Kit.YELLOW,1.2)
	Kit.hatch(b,Vector2(-72,-16.2),0.,Vector2(2.6,.9),Kit.YELLOW)

# ---- ore -----------------------------------------------------------------------------
static func heap(b,p,r,h,tint):
	var g=earth(b,p)
	var c=Color(tint)
	g.solid(Vector3(0,.18,0),Vector3(r*2.3,.36,r*2.24),c.darkened(.14),.84,Vector3.ZERO,22)
	g.solid(Vector3(0,h*.32,0),Vector3(r*1.94,h*.64,r*1.9),c,.56,Vector3(0,.3,0),20)
	g.solid(Vector3(.3,h*.78,-.2),Vector3(r*1.06,h*.46,r*1.02),c.lightened(.05),.08,Vector3(0,.8,0),16)
	for k in 18:
		# Gullies where it slid, and lumps at the foot.
		var a=k*TAU/18.+.2*sin(k*3.)
		var d=Vector3(cos(a),0,sin(a))
		g.solid(d*r*.68+Vector3(0,h*.3,0),Vector3(r*.26,h*.5,r*.3),c.darkened(.05+.08*(k%3)),.3,Vector3(0,-a,.12*sin(k)),6)
		g.solid(d*r*(1.05+.12*(k%3))+Vector3(0,.16,0),Vector3(.8,.44,.7),c.darkened(.1*(k%2)),.5,Vector3(0,k,0),6)
	b.wall(p,0.,Vector2(r*.72,r*.72))
	b.wall(p,PI*.25,Vector2(r*.72,r*.72))
static func ore(b):
	heap(b,Vector2(48,-92),10.6,6.6,"8a4a38")
	heap(b,Vector2(79,-96),9.4,5.4,"39383a")
	heap(b,Vector2(105,-88),7.6,4.6,"b0a897")
	reclaimer(b,Vector2(92,-77.4),-.62)
	# Bunkers under the transfer tower, one for every colour.
	for i in 3:
		var p=Vector2(37.6+i*5.,-69.4)
		var g=Kit.cast(b,p)
		if not b.open(p,[2.2,1.6],0.,.05):continue
		for s in [-1,1]:g.box(Vector3(s*2.3,1.,0),Vector3(.3,2.,3.),"807a72")
		g.box(Vector3(0,1.2,-1.5),Vector3(4.6,2.4,.3),"8a847b")
		var e=earth(b,p)
		e.solid(Vector3(0,.6,-.5),Vector3(3.9,1.2,2.),["8a4a38","39383a","b0a897"][i],.4,Vector3.ZERO,8)
		b.low(p+Vector2(0,-.4),0.,Vector2(2.4,1.2))

# A wheel of buckets on a long arm.
static func reclaimer(b,p,yaw):
	if not b.open(p,[3.,2.],yaw,.1):
		b.missed.append(["reclaimer",p])
		return
	var g=Kit.hard(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(0,.6,s*1.6),Vector3(5.4,1.,.9),DARK)
		for k in 5:g.rod(Vector3(k*1.1-2.2,.45,s*1.15),Vector3(k*1.1-2.2,.45,s*2.08),.42,"55504c",1.,10)
	g.box(Vector3(0,1.7,0),Vector3(3.8,1.2,3.),"9a7434")
	g.solid(Vector3(0,2.6,0),Vector3(3.,.6,3.),IRON,1.,Vector3.ZERO,14)
	g.box(Vector3(-.6,3.8,0),Vector3(3.4,1.8,2.4),"a37b38")
	g.box(Vector3(1.4,4.,.9),Vector3(1.2,1.4,1.2),"6d7577")
	g.box(Vector3(2.02,4.1,.9),Vector3(.05,.9,1.),"26333a")
	P.truss(g,Vector3(1.,3.9,-.3),Vector3(9.4,3.2,-.3),1.,8,"a37b38",.06,.7)
	P.truss(g,Vector3(-1.,4.2,0),Vector3(-6.2,5.,0),1.,5,"a37b38",.06,.8)
	g.box(Vector3(-6.4,4.5,0),Vector3(1.6,1.6,2.),"77726c")
	P.truss(g,Vector3(-.6,4.6,0),Vector3(-.6,8.,0),.7,4,"a37b38",.05,.4)
	for q in [Vector3(9.2,3.8,-.3),Vector3(-6.2,5.4,0)]:g.rod(Vector3(-.6,8.,0),q,.045,DARK,1.,4)
	P.ring(g,Vector3(9.8,2.6,-.3),2.,.2,IRON,16,Vector3(0,0,1))
	for k in 10:
		var d=Vector3(cos(k*TAU/10.),sin(k*TAU/10.),0)
		if k%5!=2:g.rod(Vector3(9.8,2.6,-.3),Vector3(9.8,2.6,-.3)+d*2.,.06,"6d6058",1.,4)
		g.box(Vector3(9.8,2.6,-.3)+d*2.2,Vector3(.7,.5,.9),"7a5a48",Vector3(0,0,k*TAU/10.))
	b.wall(p,yaw,Vector2(2.8,2.1))
	b.wall(off(p,yaw,9.8,-.3),yaw,Vector2(1.9,.5))

# Roofed belt on trestles. y falls or climbs from one end to the other.
static func span(b,a,c,y0,y1,skip=[]):
	var way=a.direction_to(c)
	var far=a.distance_to(c)
	var n=maxi(1,roundi(far/4.))
	var yaw=-way.angle()
	for k in n:
		if k in skip:continue
		var u=(k+.5)/n
		var g=Kit.hard(b,a.lerp(c,u),yaw)
		var y=lerpf(y0,y1,u)
		var tilt=Vector3(0,0,atan2(y1-y0,far))
		var w=far/n
		g.box(Vector3(0,y,0),Vector3(w+.04,.16,1.9),"4a4f50",tilt)
		for s in [-1,1]:
			g.box(Vector3(0,y+.1,s*.98),Vector3(w+.04,.3,.1),"7a5a48",tilt)
			g.rod(Vector3(-w*.5,y-.1,s*.98),Vector3(-w*.5,y+2.,s*.98),.06,"6b4636",1.,4)
			g.rod(Vector3(-w*.5,y+.1,s*.98),Vector3(w*.5,y+1.9,s*.98),.045,"6b4636",1.,4)
			g.rod(Vector3(-w*.5,y+2.,s*.98),Vector3(w*.5,y+2.,s*.98),.06,"6b4636",1.,4)
		g.box(Vector3(0,y+.24,0),Vector3(w,.08,1.),"242527",tilt)
		if Kit.wear(Vector2(k,far))>.3:g.box(Vector3(0,y+2.34,-.5),Vector3(w*.96,.06,1.3),["6f7a78","7a5a48","66706e"][k%3],tilt+Vector3(-.3,0,0))
		if k%3==2:g.solid(Vector3(0,y+.42,0),Vector3(1.6,.4,.8),"8a4a38",.3,Vector3.ZERO,7)
static func trestle(b,p,yaw,y):
	if b.area.road_gap(p)<1.2 or not b.open(p,[.5,1.7],yaw,.1):return
	var g=Kit.hard(b,p,yaw)
	for s in [-1,1]:
		g.rod(Vector3(0,.2,s*1.5),Vector3(0,y-.1,s*.7),.17,"6b4636",.85,6)
		g.box(Vector3(0,.25,s*1.5),Vector3(.8,.5,.8),"77726c")
		b.wall(off(p,yaw,0,s*1.5),yaw,Vector2(.4,.4))
	for k in 2:
		var lo=lerpf(1.5,.7,(k+.3)/2.5)
		g.rod(Vector3(0,y*(.12+.4*k),-lo),Vector3(0,y*(.5+.4*k),lo*.8),.06,"6b4636",1.,4)
		g.rod(Vector3(0,y*(.12+.4*k),lo),Vector3(0,y*(.5+.4*k),-lo*.8),.06,"6b4636",1.,4)

static func conveyor(b):
	var from=Vector2(108,-101)
	span(b,from,TOWER,7.4,10.4,[8,9])
	for k in [.02,.17,.33,.55,.7,.86]:trestle(b,from.lerp(TOWER,k),-(TOWER-from).angle(),lerpf(7.4,10.4,k))
	# The stretch that came down lies on the black heap's side.
	var way=from.direction_to(TOWER)
	var a=from.lerp(TOWER,.41)
	var g=Kit.hard(b,a+Vector2(0,3.4),-way.angle()+.2)
	g.box(Vector3(0,1.4,0),Vector3(7.4,.16,1.9),"4a4f50",Vector3(.2,0,.34))
	for s in [-1,1]:
		P.truss(g,Vector3(-3.6,.6,s),Vector3(3.6,3.,s),.5,6,"6b4636",.045)
	b.low(a+Vector2(0,3.4),-way.angle()+.2,Vector2(3.4,1.2))
	# Transfer tower: a tin box on legs over the lane.
	g=Kit.hard(b,TOWER)
	for x in [-1,1]:
		for z in [-1,1]:
			g.box(Vector3(x*2.,4.6,z*2.),Vector3(.34,9.2,.34),"6b4636")
			b.wall(TOWER+Vector2(x,z)*2.,0.,Vector2(.36,.36))
		g.rod(Vector3(x*2.,.6,-2.),Vector3(x*2.,8.6,2.),.07,"6b4636",1.,4)
	g.box(Vector3(0,11.4,0),Vector3(5.4,4.6,5.),"6c7674")
	for k in 9:g.box(Vector3(k*.62-2.48,11.4,2.53),Vector3(.1,4.5,.06),"58615f")
	for k in 4:g.box(Vector3(k*1.2-1.8,12.4,2.56),Vector3(.8,.9,.05),"26333a" if k!=1 else "8d9a9a")
	P.flakes(g,Vector3(.6,10.4,2.58),Vector2(4.,2.),10,P.RUST,Vector3(PI*.5,0,0),.4)
	g.box(Vector3(0,13.9,0),Vector3(5.8,.2,5.4),"7a5a48",Vector3(.06,0,0))
	Plots.words(b,"9",Vector3(TOWER.x+1.6,10.6,TOWER.y+2.62),0.,.03)
	# On to the furnace throat.
	var top=FURNACE+Vector2(3.4,-1.)
	span(b,TOWER+Vector2(-2.6,.6),top,11.,16.4)
	for k in [.24,.5,.76]:trestle(b,(TOWER+Vector2(-2.6,.6)).lerp(top,k),-(top-TOWER).angle(),lerpf(11.,16.4,k))

# ---- belt nine ---------------------------------------------------------------------------
# The return belt once crossed the reservoir on this deck. Plates, a rail, a
# strip of belt still lying to one side.
static func bridge(b,deck):
	var a=Vector2(98,-50)
	var c=Vector2(96,42)
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var far=a.distance_to(c)
	var n=int(far/2.)
	for k in n:
		var p=a.lerp(c,(k+.5)/n)
		var g=Kit.hard(b,p,yaw)
		for j in 4:
			var q=off(p,yaw,0,j*1.95-2.93)
			var s=Kit.wear(q,3.)
			if s<.05:continue
			g.box(Vector3(0,.02+.015*s,j*1.95-2.93),Vector3(far/n-.05,.08,1.9),Color(["5c6264","676c6c","6e5a4e"][int(s*2.99)]).darkened(.1*s))
		if not b.wet(p):continue
		for s in [-1,1]:
			g.rod(Vector3(-1.,.9,s*3.9),Vector3(1.,.9,s*3.9),.05,"b1833c",1.,4)
			g.rod(Vector3(-1.,.5,s*3.9),Vector3(1.,.5,s*3.9),.035,"8f6a30",1.,4)
			g.rod(Vector3(-1.,0,s*3.9),Vector3(-1.,.95,s*3.9),.06,"8f6a30",1.,5)
			g.box(Vector3(0,-.3,s*3.9),Vector3(2.,.6,.3),"6b4636")
			if k%6==2:g.rod(Vector3(0,-.4,s*3.4),Vector3(0,-3.,s*3.6),.4,"5d5550",1.,8)
	# The belt itself, on its rollers, in three lengths.
	for v in [[.16,.3],[.42,.55],[.68,.84]]:
		var from=a.lerp(c,v[0])+way.orthogonal()*2.6
		var to=a.lerp(c,v[1])+way.orthogonal()*2.6
		var m=int(from.distance_to(to)/2.2)
		for k in m:
			var p=from.lerp(to,(k+.5)/m)
			lay(b,"belt %d"%(k%3),func(g):belt_(g,k%3),p,yaw)
			b.low(p,yaw,Vector2(1.1,.62))
	# A dead ore barge and the spray heads of the cooling loop.
	var ship=Vector2(127,-6)
	b.own(ship)
	var g=Kit.hard(b,ship,.5)
	g.box(Vector3(0,-.9,0),Vector3(15.,1.7,5.4),"6b4636",Vector3(.05,0,.03))
	g.box(Vector3(0,.05,0),Vector3(12.4,.2,3.8),"2c2a2a",Vector3(.05,0,.03))
	for s in [-1,1]:g.box(Vector3(0,.16,s*2.4),Vector3(14.6,.5,.3),"7a5a48",Vector3(.05,0,.03))
	g.solid(Vector3(2.,.2,0),Vector3(7.,1.3,3.),"8a4a38",.2,Vector3.ZERO,9)
	for i in 5:
		var q=Vector2(62+i*6.,-8+3.*sin(i*2.))
		g=Kit.hard(b,q)
		g.rod(Vector3(0,-1.6,0),Vector3(0,.6,0),.16,"6d7577",1.,7)
		for s in [-1,1]:g.rod(Vector3(0,.5,0),Vector3(s*1.2,.7,.3),.07,"6d7577",1.,5)
static func belt_(g,n):
	g.box(Vector3(0,.72,0),Vector3(2.24,.07,1.),"26272a")
	for s in [-1,1]:
		g.box(Vector3(0,.68,s*.56),Vector3(2.2,.2,.09),"8f6a30")
		g.rod(Vector3(-.8,0,s*.5),Vector3(-.8,.66,s*.5),.05,"6b4636",1.,5)
	for j in 3:g.rod(Vector3(j*.75-.75,.6,-.5),Vector3(j*.75-.75,.6,.5),.07,"77797a",1.,7)
	if n!=1:g.solid(Vector3(.2,.86,0),Vector3(1.5,.3,.7),["8a4a38","","39383a"][n],.4,Vector3.ZERO,7)

# ---- slag -----------------------------------------------------------------------------------
# Crust over the last pour: dark plates, heat in the joints. The rim can be
# walked; the hot middle is fenced by its own lip.
static func pit(b,v,n):
	var p=Vector2(v[0],v[1])
	var y=-b.plan.DEEP
	var r=Vector2(v[2],v[3])*.5
	b.own(p)
	var g=b.hard
	g.at(Vector3(p.x,y,p.y))
	var i=0
	for j in range(-6,7):
		for k in range(-9,10):
			var q=Vector2(k*1.2+.6*float(absi(j)%2),j*1.05)
			var u=(q/r).length()
			if u>1.02:continue
			i+=1
			var s=Kit.wear(p+q,3.)
			g.solid(Vector3(q.x+.12*sin(i*2.),.12+.1*s,q.y+.1*cos(i*3.)),Vector3(1.32-.2*s*(1.-u*.5),.2+.12*s,1.2-.16*s),["332f30","3e3837","2b292b","494140"][i%4],.8,Vector3(.07*sin(i*3.),i*1.3,.07*cos(i*2.)),6)
	g.at()
	var glow=Geo.new()
	glow.solid(Vector3(0,.06,0),Vector3(r.x*1.9,.08,r.y*1.9),["d8602a","c8531f","a83f1c","8a3218"][n%4],.98,Vector3.ZERO,20)
	shine(b,glow,p,0.,y)
	for k in 20:
		var a=k*TAU/20.
		var q=p+Vector2(cos(a)*r.x*1.08,sin(a)*r.y*1.08)
		if Kit.wear(q,3.)<.12:continue
		earth(b,q,-a).solid(Vector3(0,.16,0),Vector3(.8,.5,1.7),["4b4543","554e4a","403b3b"][k%3],.6,Vector3(0,.2*sin(k),0),7)
	b.low(p,0.,Vector2(r.x*.94,r.y*.6))
	b.low(p,0.,Vector2(r.x*.62,r.y*.94))
	b.arena.fixtures.append(["embers",p,0.,null])
	b.keep(p,r*1.1)

static func pot_(g,n):
	g.box(Vector3(0,.62,0),Vector3(4.2,.3,1.5),DARK)
	for s in [-1,1]:
		for x in [-1.4,1.4]:g.rod(Vector3(x,.4,s*.6),Vector3(x,.4,s*.8),.4,"5d5550",1.,10)
		g.box(Vector3(s*1.6,1.2,0),Vector3(.3,1.2,1.7),"5a625f")
	var old=P.turn(g,Vector3(0,1.7,0),Vector3([0.,.25,1.5][n],0,0))
	g.solid(Vector3(0,0,0),Vector3(1.7,1.7,1.7),"6a5a52",1.5,Vector3.ZERO,14)
	g.solid(Vector3(0,.9,0),Vector3(2.7,.2,2.7),"7a675c",1.,Vector3.ZERO,14)
	g.solid(Vector3(0,.98,0),Vector3(2.2,.06,2.2),"2b2525",1.,Vector3.ZERO,14)
	for s in [-1,1]:g.rod(Vector3(s*1.1,.2,0),Vector3(s*1.7,.2,0),.2,"8f8a80",1.,8)
	g.frame=old
	if n==2:g.solid(Vector3(0,.2,1.9),Vector3(2.2,.5,2.),"3b3535",.4,Vector3.ZERO,9)
static func pots(b):
	Base.track(b,[[-77,50],[-77.4,60],[-77,76],[-76,95]])
	for v in [[-77.3,56.5,0],[-77.2,68,1],[-76.9,78.6,2],[-76.4,87,0]]:
		var p=Vector2(v[0],v[1])
		if not b.open(p,[2.1,1.1],PI*.5,.05):
			b.missed.append(["pot",p])
			continue
		lay(b,"pot %d"%v[2],func(g):pot_(g,v[2]),p,PI*.5)
		b.low(p,PI*.5,Vector2(2.1,.95))
	# Water for quenching, and the wall it stands behind.
	Kit.jersey(b,[[-110,74],[-110,90]],[[8,4.]])
	Kit.tape(b,[[-54,60],[-50,62],[-46,62.4]])
	for v in [[-52,102],[-88,60],[-24,78]]:FK.stains(b,Vector2(v[0],v[1]),v[0])

# ---- scrap -----------------------------------------------------------------------------------
static func flat_(g,n):
	var c=Color(COAT[n])
	g.solid(Vector3(0,.26,0),Vector3(4.3,.42,1.86),c.darkened(.08),.94,Vector3.ZERO,4)
	g.box(Vector3(-.2+.2*sin(n*2.),.5,.04),Vector3(2.3,.14,1.6),c.lightened(.05),Vector3(.03*sin(n),0,.04*cos(n*2.)))
	for s in [-1,1]:
		g.box(Vector3(-.2,.44,s*.86),Vector3(1.9,.12,.06),"22282b")
		for x in [-1.35,1.4]:g.solid(Vector3(x,.2,s*.9),Vector3(.62,.12,.62),"242225",1.,Vector3(PI*.5,0,0),9)
		g.box(Vector3(s*2.16,.26,0),Vector3(.1,.26,1.7),"8b8d86" if s>0 else "5d5a55",Vector3(0,.04*s,0))
	for k in 3:g.box(Vector3(k*1.3-1.3,.5+.02*k,.5*sin(k+n)),Vector3(.7,.05,.5),RUST[k],Vector3(.08,k,.06))
static func cube_(g,n):
	for k in 5:g.box(Vector3(.03*sin(k*2.+n),.13+k*.22,.03*cos(k*3.)),Vector3(1.24,.21,1.24),Color(COAT[(k*2+n)%7]).darkened(.16),Vector3(.02*sin(k),.04*sin(k*2.+n),0))
	for k in 5:g.box(Vector3(.5*sin(k*2.4+n),.2+k*.2,.63),Vector3(.4,.12,.04),RUST[k%3],Vector3(0,0,.4*sin(k)))

# Cars laid on cars. Low where a stack would hide the road behind it.
static func canyon(b,line):
	for v in Kit.along(line,4.75):
		var p=v[0]
		var yaw=v[1]+.06*sin(v[2])
		if b.area.road_gap(p)<1.3 or not b.open(p,[2.2,1.],yaw,.05):continue
		var near=b.area.near_road(p)
		var tall=6 if near.p.y>p.y-1. or near.gap>7. else 3
		var n=tall-int(Kit.wear(p,2.)*2.6)
		for k in n:
			var c=int(absf(p.x*3.+p.y*7.)+k*3)%7
			lay(b,"flat %d"%c,func(g):flat_(g,c),p+Vector2(.12*sin(k*2.+p.x),.1*cos(k*3.)),yaw+.07*sin(k*2.4+p.y)+(PI if k%2 else 0.),k*.56)
		b.wall(p,yaw,Vector2(2.2,.95))
		if Kit.wear(p,4.)<.3:
			var q=off(p,yaw,.4,1.9)
			if b.area.road_gap(q)>.6 and b.open(q,[.6,.6],yaw,.05):b.put(["tyres"],q,yaw)

# Two stacks and a bus laid over them: the way in.
static func arch(b):
	var lane=b.area.roads.filter(func(r):return r.name=="Canyon Road")[0]
	var way=b.area.Lane.new(lane.points)
	var mid=way.at(14.)
	var yaw=way.yaw(14.)+PI*.5
	for s in [-1,1]:
		var p=off(mid,yaw,s*4.7,0)
		for k in 7:lay(b,"flat %d"%((k*3+s+7)%7),func(g):flat_(g,(k*3+s+7)%7),p+Vector2(.1*sin(k*2.),0),yaw+PI*.5+.05*sin(k*3.),k*.56)
		b.wall(p,yaw+PI*.5,Vector2(2.2,.95))
	b.own(mid)
	var g=b.hard
	g.at(Vector3(mid.x,3.75,mid.y),yaw)
	Plots.bus(g,1,"9a7a3a")
	g.at()
	Plots.words(b,"IRON YARD SALVAGE",Vector3(mid.x,5.3,mid.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,1.3),yaw,.012)
	Kit.words(b,Vector2(31,48.6),.5,"SCALE",Kit.PAINT,1.3)
	Kit.chain(b,[[4,28],[14,34]],[],false,.6)
	Kit.chain(b,[[38,60],[36,72]],[[6,4.]],false,.7)

# ---- crusher -----------------------------------------------------------------------------------
# A school bus, half of it already flat.
static func press(b,p):
	var g=Kit.cast(b,p)
	g.box(Vector3(0,.25,0),Vector3(15.,.5,5.4),"77726c")
	g=Kit.hard(b,p)
	g.box(Vector3(-2.6,.75,0),Vector3(8.4,.5,3.8),IRON)
	for x in [-6.4,1.2]:
		for z in [-2.2,2.2]:g.box(Vector3(x,3.3,z),Vector3(.8,5.8,.6),"a37b38")
		g.box(Vector3(x,6.1,0),Vector3(1.,.7,5.),"8f6a30")
	g.box(Vector3(-2.6,6.2,-2.2),Vector3(8.2,.6,.6),"8f6a30")
	for x in [-4.6,-.6]:
		g.rod(Vector3(x,2.4,0),Vector3(x,6.8,0),.3,P.CHROME,1.,12)
		g.rod(Vector3(x,5.,0),Vector3(x,7.4,0),.52,"55504c",1.,12)
	g.box(Vector3(-2.6,2.1,0),Vector3(7.,.6,3.6),"6d6058",Vector3(0,0,.05))
	P.hazard(g,Vector3(-2.6,2.1,1.83),6.8,.5,14)
	# What lies under the plate.
	for k in 4:g.box(Vector3(-2.7+.1*k,1.15+k*.17,.05*sin(k*2.)),Vector3(7.2-.2*k,.16,2.7),["b08a2f","26333a","b08a2f","8f6a30"][k],Vector3(.02*sin(k),.02*cos(k),.02))
	# The rest of the bus, bent upwards.
	var old=P.turn(g,Vector3(3.9,2.1,0),Vector3(0,0,.13))
	g.box(Vector3(0,0,0),Vector3(5.2,1.9,2.4),"b08a2f")
	g.box(Vector3(0,1.04,0),Vector3(5.,.2,2.2),"c09a42")
	for y in [-.5,-.2]:g.box(Vector3(0,y,0),Vector3(5.22,.07,2.45),"2c2d2b")
	for s in [-1,1]:
		for k in 4:g.box(Vector3(k*1.15-1.6,.45,s*1.21),Vector3(.9,.66,.04),"26333a" if k!=1 else "7f8f90")
		P.wheel(g,Vector3(1.4,-1.1,s*1.1),.5,.32)
	g.box(Vector3(3.,-.45,0),Vector3(1.,1.,2.),"a5812c")
	g.box(Vector3(2.62,.5,0),Vector3(.05,.8,2.),"26333a")
	g.frame=old
	b.wall(p+Vector2(-2.6,0),0.,Vector2(4.4,2.6))
	b.wall(p+Vector2(3.9,0),0.,Vector2(3.3,1.3))
	# Bales come out to the west and queue for a lorry that never came.
	for i in 5:
		for j in 3:
			var q=p+Vector2(-9.4-i*1.6,-3.+j*2.9)
			if (i*3+j)%4==1 or b.area.road_gap(q)<.8 or not b.open(q,[.62,.62],0.,.03):continue
			var n=(i*2+j)%7
			lay(b,"cube %d"%n,func(g2):cube_(g2,n),q,.1*sin(i*3.+j))
			if (i+j)%2:lay(b,"cube %d"%((n+3)%7),func(g2):cube_(g2,(n+3)%7),q,.2+.1*i,1.12)
			b.wall(q,0.,Vector2(.64,.64))
	Kit.hatch(b,p+Vector2(0,4.2),0.,Vector2(7,1.),Kit.YELLOW)
	Kit.words(b,p+Vector2(0,6.6),0.,"STAND BACK",Kit.YELLOW,1.3)
	Kit.chain(b,[[113,71.6],[137,70.6]],[[7,4.],[19,5.]],false,.5)
	light(b,p+Vector2(7,-3.4),.4)

# Lattice crane; a car still hangs from its magnet.
static func magnet(b,p,to):
	if not b.open(p,[1.6,1.6],0.,.0,true):b.missed.append(["magnet",p])
	var yaw=-(to-p).angle()
	var far=p.distance_to(to)
	var g=Kit.cast(b,p,yaw)
	g.box(Vector3(0,.35,0),Vector3(4.,.7,4.),"77726c")
	g=Kit.hard(b,p,yaw)
	P.truss(g,Vector3(0,.6,0),Vector3(0,12.,0),1.8,9,"a37b38",.1)
	g.solid(Vector3(0,12.2,0),Vector3(2.8,.5,2.8),IRON,1.,Vector3.ZERO,14)
	g.box(Vector3(1.6,11.3,1.2),Vector3(1.6,1.8,1.5),"6d7577")
	g.box(Vector3(2.42,11.4,1.2),Vector3(.05,1.1,1.3),"26333a")
	P.truss(g,Vector3(0,13.,0),Vector3(far+2.,13.,0),1.1,14,"a37b38",.07,.7)
	P.truss(g,Vector3(0,13.,0),Vector3(-6.,13.,0),1.1,5,"a37b38",.07)
	g.box(Vector3(-6.,12.2,0),Vector3(2.,1.8,1.8),"77726c")
	P.truss(g,Vector3(0,13.,0),Vector3(0,16.4,0),.9,3,"a37b38",.06,.3)
	for x in [far+1.4,-5.8]:g.rod(Vector3(0,16.4,0),Vector3(x,13.5,0),.05,DARK,1.,4)
	g.box(Vector3(far,12.3,0),Vector3(1.2,.5,1.2),STEEL)
	g.rod(Vector3(far,12.2,0),Vector3(far,7.6,0),.05,DARK,1.,4)
	g.solid(Vector3(far,7.2,0),Vector3(2.4,.6,2.4),"55504c",.86,Vector3.ZERO,16)
	g.solid(Vector3(far,6.85,0),Vector3(2.5,.16,2.5),"b1833c",1.,Vector3.ZERO,16)
	var old=P.turn(g,Vector3(far,5.9,0),Vector3(.1,.5,.26))
	g.box(Vector3(0,0,0),Vector3(4.2,.7,1.8),"6d4a4a")
	g.box(Vector3(-.2,.55,0),Vector3(2.2,.6,1.6),"5d3f40")
	for s in [-1,1]:
		g.box(Vector3(-.2,.55,s*.81),Vector3(1.9,.42,.03),"26333a")
		for x in [-1.35,1.35]:P.wheel(g,Vector3(x,-.3,s*.8),.34,.22)
	g.frame=old
	b.wall(p,yaw,Vector2(1.3,1.3))

# ---- strike camp ---------------------------------------------------------------------------------
# A month of waiting between the clock and the furnace.
static func helmets_(g,n):
	for k in 5:
		var q=Vector3(k*.58-1.16,2.34+.03*sin(k*2.+n),.02)
		g.solid(q,Vector3(.3,.2,.36),["c39a37","b9b4a4","8b5344","6b7a80"][(k+n)%4],.5,Vector3(.2*sin(k+n),k*.3,0),9)
		g.solid(q-Vector3(0,.08,0),Vector3(.38,.04,.46),["c39a37","b9b4a4","8b5344","6b7a80"][(k+n)%4],1.,Vector3(.2*sin(k+n),k*.3,0),9)
static func camp(b):
	# Clock gate over the road: it stopped when the walkout began.
	var near=b.area.near_road(Vector2(-133,-81),2.5)
	var yaw=-near.dir.angle()+PI*.5
	if front(yaw).y<0.:yaw+=PI
	var g=Kit.cast(b,near.p,yaw)
	for s in [-1,1]:
		var x=s*(near.half+1.2)
		g.box(Vector3(x,2.4,0),Vector3(1.4,4.8,1.6),"80513f")
		for y in [.4,2.6,4.7]:g.box(Vector3(x,y,0),Vector3(1.6,.24,1.8),"a59b8c")
		b.wall(off(near.p,yaw,x,0),yaw,Vector2(.8,.9))
	g.box(Vector3(0,5.2,0),Vector3(near.half*2.+3.8,.9,1.2),"80513f")
	g.box(Vector3(0,5.72,0),Vector3(near.half*2.+4.1,.16,1.4),"a59b8c")
	g.box(Vector3(0,7.,0),Vector3(2.6,2.6,1.4),"8a5846")
	g.solid(Vector3(0,8.7,0),Vector3(3.1,1.,2.),"5b6063",.3,Vector3.ZERO,4)
	g=Kit.hard(b,near.p,yaw)
	g.rod(Vector3(0,7.,.7),Vector3(0,7.,.76),1.,"2f3234",1.,18)
	g.box(Vector3(0,7.35,.84),Vector3(.09,.7,.03),"26292a")
	g.box(Vector3(0,6.75,.84),Vector3(.12,.5,.03),"26292a")
	var glow=Geo.new()
	glow.rod(Vector3(0,7.,.76),Vector3(0,7.,.8),.9,"d9cfa8",1.,18)
	shine(b,glow,near.p,yaw)
	Plots.words(b,"IRON YARD WORKS",Vector3(near.p.x,5.2,near.p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.64),yaw,.011)
	# Helmets left along the fence, one for everybody who did not go back in.
	var line=[[-107,-79],[-108,-38]]
	var holes=[[14,5.],[33,4.]]
	Kit.chain(b,line,holes,false)
	for v in Kit.along(line,3.):
		if Kit.gap(v[2],v[3],holes) or b.area.road_gap(v[0])<.6:continue
		var n=int(v[2])%4
		lay(b,"helmets %d"%n,func(g2):helmets_(g2,n),v[0],v[1])
	FK.marquee(b,Vector2(-117,-65),0.,Vector2(3.4,2.4),"7d6a55")
	# Placards around the fires.
	for i in 9:
		var q=Vector2(-122,-70)+Vector2.from_angle(i*2.4)*(2.4+.4*i)
		if b.area.road_gap(q)<.6 or not b.open(q,[.3,.3],0.,.1):continue
		var s=Kit.hard(b,q,.5*sin(i*2.))
		s.rod(Vector3(0,0,0),Vector3(.1*sin(i),1.7,0),.03,"6b563f",1.,4)
		s.box(Vector3(.1*sin(i),1.6,.03),Vector3(.9,.6,.04),["b9b4a4","a34a3a","c9bd94"][i%3],Vector3(-.1,0,.12*sin(i*3.)))
		for k in 2:s.box(Vector3(.1*sin(i),1.68-.17*k,.06),Vector3(.62-.16*k,.07,.01),"33302e",Vector3(-.1,0,.12*sin(i*3.)))
	Plots.coach(b,Vector2(-116,-33.5),.16,0,"6b7a80")
	Kit.block(b,Vector2(-114,-117),0.,Vector2(10,5),3,"depot",FK.fitter(["mess","mess","office"]),["8a8172","7a7264"])
	Plots.words(b,"CANTEEN",Vector3(-114,3.9,-121.4),0.,.016)
	Kit.brick(b,[[-160,-64],[-157,-78],[-146,-92]],[[12,5.]],true,"7d4f41")
	Kit.kerb(b,[[-131,-44],[-104,-44]],[[10,5.]])
static func front(yaw):return Vector2(sin(yaw),cos(yaw))
