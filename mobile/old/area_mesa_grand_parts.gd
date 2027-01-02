extends "res://old/area_country_parts.gd"
# The outer districts of Red Mesa, see area_mesa_grand.gd. Pieces follow the
# height of the ground they stand on. With a yaw of 0 local x runs to the right
# and z towards the camera.
const D=preload("res://old/area_dawn_parts.gd")
const Mesa=preload("res://old/area_mesa_parts.gd")
const Fill=preload("res://old/area_fill_parts.gd")
const Yards=preload("res://old/area_fill_yards.gd")
const Town=preload("res://old/area_fill_town.gd")
const Fort=preload("res://old/area_fort_kit.gd")
const Yard=preload("res://old/area_suburb_parts.gd")
const K=preload("res://old/area_modern.gd")
const RED=["8f4f35","9c5a3c","84452f","a56544"]
const CONC=["8b867a","7f7a6f","969085"]
const WHITE="d6d2c4"
const STEEL="6d7472"
const RUST="8a4f33"

static func steel(b,p,yaw=0.,y=0.):return at(b,p,yaw,b.area.height(p)+y)
static func soil(b,p,yaw=0.):return earth(b,p,yaw,b.area.height(p))
static func plank(b,p,yaw=0.):return wood(b,p,yaw,b.area.height(p))
static func cast(b,p,yaw=0.):return K.cast(b,p,yaw,b.area.height(p))
static func hash_(a,c):return D.hash_(a,c)
static func lane(b,name):
	for r in b.area.roads:
		if r.name==name:return b.area.Lane.new(r.points)
static func machines(b,list):
	for v in list:D.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4],v[5] if v.size()>5 else "8a8a80",v[6] if v.size()>6 else "d8cfb6")

static func build(b,plan):
	for v in 3:b.stamps[str(["reeds","calm"],v)]=[PackedVector3Array(),PackedVector3Array(),PackedColorArray(),[]]
	lake(b)
	caddies(b)
	crater(b,plan)
	mine(b,plan)
	wind(b)
	ford(b,plan)
	rodeo(b,plan)
	backlot(b)
	acres(b)
	weigh(b)
	arch(b)
	for v in [[126,-172,"1"],[-140,8,"2"],[142,176,"3"]]:Fort.pad(b,Vector2(v[0],v[1]),0.,6.2,"H",v[2]=="1")
	for v in [[plan.CRATER,"7fc8a8"],[Vector2(70,158),"ffc070"],[plan.ARENA,"ffb45a"],[Vector2(-150,144),"ff9a5a"],[Vector2(-206,112),"ffcf8a"],[Vector2(-150,-160),"ffb060"]]:Mesa.glow(b,v[0],v[1])

# ---- the dry lake ----------------------------------------------------------
# They came every August to be the fastest on earth. The last meeting never
# broke up: cars on the line, a clock that waits, tents in a row.
static func lake(b):
	var l=lane(b,"Salt Loop")
	var x=30.
	while x<l.hi-26.:
		for s in [-1,1]:
			var q=l.at(x,s*4.1)
			if hash_(x,s)<.86:cast(b,q,l.yaw(x)).box(Vector3(0,.012,0),Vector3(3.1,.014,.22),"4b403a")
		if int(x/3.2)%9==4:cast(b,l.at(x,.4),l.yaw(x)+.02).box(Vector3(0,.012,0),Vector3(9.,.012,.5),"8c7c68")
		x+=3.2
	# Mud that dried into plates.
	for k in 74:
		var p=Vector2(-236+hash_(k,1.)*164.,-186+hash_(k,2.)*34.)
		if not b.area.inside(p) or b.area.road_gap(p)<2.2:continue
		var g=soil(b,p,k)
		var r=1.1+hash_(k,3.)
		for j in 5:
			var a=j*TAU/6.
			var c=a+TAU/6.
			var m=Vector3((cos(a)+cos(c))*.5*r,.012,(sin(a)+sin(c))*.5*r)
			g.box(m,Vector3(r*.96,.012,.07),"a8926e",Vector3(0,-(a+c)*.5+PI*.5,0))
	# Start and finish: a banner over the course.
	for v in [[44.,"START"],[l.hi*.62,"FINISH"]]:
		var mid=l.at(v[0])
		var yaw=l.yaw(v[0])
		for s in [-1,1]:
			var q=l.at(v[0],s*6.)
			var g=steel(b,q)
			g.box(Vector3(0,.25,0),Vector3(1.1,.5,1.1),CONC[0])
			g.rod(Vector3(0,.4,0),Vector3(0,5.9,0),.14,WHITE,.9,7)
			for j in 5:g.rod(Vector3(0,.9+j,0),Vector3(0,1.4+j,0),.15,"a5432f",1.,7)
			b.wall(q,0.,Vector2(.5,.5))
		var g=steel(b,mid,yaw)
		g.box(Vector3(0,5.5,0),Vector3(.12,1.1,12.),"d8c9a0")
		for j in 24:
			for i in 2:
				if (i+j)%2:g.box(Vector3(0,5.05+i*.9,(j-11.5)*.5),Vector3(.15,.22,.5),"2b2a2c")
		words(b,v[1],Vector3(mid.x,5.5,mid.y)+Vector3(-.12,0,0).rotated(Vector3.UP,yaw),yaw-PI*.5,.012,"8f3d2c")
	# Timing tower.
	var p=Vector2(-150,-162.6)
	if room(b,p,0.,1.5,1.5,.05,"timing tower"):
		var g=steel(b,p)
		for s in [-1,1]:
			for e in [-1,1]:g.rod(Vector3(s*1.4,0,e*1.4),Vector3(s*1.05,4.9,e*1.05),.11,STEEL,1.,6)
			for y in [1.6,3.3]:
				g.rod(Vector3(-1.25,y,s*1.25),Vector3(1.25,y,s*1.25),.06,STEEL,1.,5)
				g.rod(Vector3(s*1.25,y,-1.25),Vector3(s*1.25,y,1.25),.06,STEEL,1.,5)
			g.rod(Vector3(-1.4,.1,s*1.35),Vector3(1.1,3.3,s*1.2),.045,STEEL,1.,4)
		P.ladder(g,Vector3(0,0,1.7),Vector3(0,4.9,1.4),.6,12)
		g=plank(b,p)
		g.box(Vector3(0,5.,0),Vector3(3.6,.16,3.6),"7a5b3e")
		g.box(Vector3(0,5.7,0),Vector3(3.,1.3,3.),"c9bda0")
		for s in [-1,1]:
			g.box(Vector3(0,6.6,s*1.4),Vector3(3.,.5,.1),"2e4247")
			g.box(Vector3(s*1.4,6.6,0),Vector3(.1,.5,3.),"2e4247")
		g.box(Vector3(0,7.,0),Vector3(3.8,.16,3.8),"a5432f")
		words(b,"412.6 MPH",Vector3(p.x,5.75,p.y+1.56),0.,.012,"8f3d2c")
		b.wall(p,0.,Vector2(1.45,1.45))
		light(b,"flood",p+Vector2(0,1.9),0.)
	for v in [[-138,-163,PI],[-129.6,-163,PI],[-168,-162.6,PI]]:Town.bleacher(b,Vector2(v[0],v[1]),v[2])
	streamliner(b,Vector2(-186,-160.4),.1,"b5432e",0)
	streamliner(b,Vector2(-108,-158.4),-.5,"3f6a78",1)
	streamliner(b,Vector2(-214,-178.),.6,"c9a33c",2)
	machines(b,[["coupe",-174,-152.6,8,1,"b5432e","e2cf9d"],["coupe",-147,-152.4,-10,2,"4f7a78","e2cf9d"],["hatch",-133,-152.6,176,1,"c08a2e","2b2a2c"],["pickup",-120,-151.6,12,1,"6f7f86"],["box",-198,-154,70,2,"d6c8a0","a5432f"],["minibus",-90,-152,80,1,"9a7c3a"],["semi",-140,-181.6,86,2,"b5432e","e2cf9d"]])
	D.plane(b,Vector2(-94,-180),2.3,true)
	D.plane(b,Vector2(-232,-170),.5,false)
	D.windsock(b,Vector2(-206,-184))
	Yards.boundary(b,"rope",[[-196,-163.6],[-160,-165.],[-120,-165.4],[-104,-163.]],[[16,3.],[44,3.],[70,3.]],.12)

# A car that is all tank and nose. The third one got airborne.
static func streamliner(b,p,yaw,tint,n):
	if not room(b,p,yaw,4.6,1.1,.1,"streamliner"):return
	var g=steel(b,p,yaw)
	var c=Color(tint)
	var tilt=Vector3(0,0,.5 if n==2 else 0.)
	var f=P.turn(g,Vector3(0,.72,0),tilt)
	g.rod(Vector3(-2.4,0,0),Vector3(2.2,0,0),.6,c,1.,10)
	g.rod(Vector3(2.2,0,0),Vector3(4.7,-.12,0),.6,c.lightened(.05),.16,10)
	g.rod(Vector3(-4.,.04,0),Vector3(-2.4,0,0),.42,c.darkened(.12),1.42,10)
	g.rod(Vector3(-4.3,.04,0),Vector3(-3.9,.04,0),.34,"33302f",1.1,10)
	g.solid(Vector3(.2,.56,0),Vector3(1.5,.5,.66),"2e4247",.6,Vector3.ZERO,8)
	g.box(Vector3(-3.1,.95,0),Vector3(1.5,1.2,.08),c.darkened(.05),Vector3(0,0,-.2))
	for e in [-1,1]:
		g.box(Vector3(.2,0,e*.6),Vector3(3.8,.3,.03),"e2cf9d")
		g.box(Vector3(-2.7,-.1,e*.75),Vector3(1.4,.07,.9),c.darkened(.1))
		for x in [-2.7,1.9]:
			g.rod(Vector3(x,-.38,e*.62),Vector3(x,-.38,e*.9),.34,"26232a",1.,11)
			g.rod(Vector3(x,-.38,e*.64),Vector3(x,-.38,e*.92),.19,"b9bcb2",1.,9)
	words(b,["07","66","13"][n],Vector3(p.x,1.05,p.y)+Vector3(1.4,-.3,.62).rotated(Vector3.UP,yaw),yaw,.009,"33302f")
	g.frame=f
	b.low(p,yaw,Vector2(4.3,.9))

# ---- buried cars -----------------------------------------------------------
static func caddies(b):
	var tints=["b5432e","4f7a78","c9a33c","7a4a6a","d6c8a0","3f6a78","a5603f","6b7f52","8f8a86"]
	for k in 9:
		var p=Vector2(-58+k*4.7,-176-.35*k)
		if absf(p.x+14.6)<6. or not room(b,p,0.,1.2,1.4,.1,"buried car"):continue
		lay(b,"caddy %d"%k,func(g):caddy(g,tints[k],k),p,.06*sin(k*3.))
		b.wall(p,0.,Vector2(1.05,1.))
	words(b,"BURY ME WITH THE RADIO ON",Vector3(-39,.95,-171.6),0.,.0105,"e2cf9d")
	var g=plank(b,Vector2(-39,-171.8))
	for s in [-1,1]:g.rod(Vector3(s*3.6,0,0),Vector3(s*3.6,1.5,0),.09,"6b4c35",1.,6)
	for k in 2:g.box(Vector3(.1*k,.7+k*.5,.02),Vector3(8.8,.47,.07),["6b4a33","5f412c"][k])

static func caddy(g,tint,n):
	var c=Color(tint)
	var f=P.turn(g,Vector3(0,.9,0),Vector3(-1.02+.09*sin(n*2.),0,0))
	# Nose in the ground, the fins up. z runs to the tail.
	g.box(Vector3(0,0,.4),Vector3(1.95,.55,4.4),c)
	g.box(Vector3(0,.44,.2),Vector3(1.6,.5,2.),c.darkened(.1))
	g.box(Vector3(0,.47,.2),Vector3(1.64,.3,1.7),"2b3336")
	g.box(Vector3(0,.72,.2),Vector3(1.5,.08,1.9),c.lightened(.08))
	for s in [-1,1]:
		g.box(Vector3(s*.9,.42,2.),Vector3(.13,.5,1.4),c.lightened(.04),Vector3(-.16,0,0))
		g.solid(Vector3(s*.9,.42,2.72),Vector3(.2,.28,.12),"b5432e",.8,Vector3.ZERO,7)
		g.box(Vector3(s*.99,-.04,.3),Vector3(.04,.1,4.),"c9ccc4")
		g.rod(Vector3(s*.82,-.26,1.45),Vector3(s*1.02,-.26,1.45),.38,"26232a",1.,10)
		g.rod(Vector3(s*.84,-.26,1.45),Vector3(s*1.04,-.26,1.45),.2,"d6d2c4",1.,9)
	g.box(Vector3(0,-.1,2.66),Vector3(2.,.18,.14),"c9ccc4")
	for k in 4:g.box(Vector3(-.6+k*.4,.29+.004*k,1.6-.7*(k%2)),Vector3(.5,.02,.4),["e2cf9d","7a4a6a","5fa09a","d98a3a"][(k+n)%4],Vector3(0,k*1.3+n,0))
	g.frame=f
	for k in 5:g.solid(Vector3(cos(k*1.3)*1.1,.1,-.6+sin(k*1.3)*.9),Vector3(.9,.34,.8),RED[k%4],.6,Vector3(0,k,0),6)

# ---- the crater ------------------------------------------------------------
static func crater(b,plan):
	var c=plan.CRATER
	# The stone itself: black iron, split in three, still the coldest thing around.
	for v in [[0.,0.,2.7,1.9,2.3,.2],[2.3,.9,1.5,1.1,1.6,1.1],[-1.7,1.7,1.2,.9,1.1,2.4]]:
		var p=c+Vector2(v[0],v[1])
		var g=soil(b,p,v[5])
		g.solid(Vector3(0,v[3]*.5-.15,0),Vector3(v[2],v[3]+.3,v[4]),"37333a",.62,Vector3(.16,0,.12),7)
		g.solid(Vector3(.2,v[3]*.8,.1),Vector3(v[2]*.6,v[3]*.5,v[4]*.6),"4a4048",.5,Vector3(0,.7,.2),6)
		for k in 3:g.box(Vector3(.3*sin(k*2.4),v[3]*(.4+.2*k),v[4]*(.42-.09*k)),Vector3(v[2]*.4,.05,.12),"7fc8a8",Vector3(.4,k*.5,.5*sin(k*3.)))
		b.wall(p,v[5],Vector2(v[2],v[4])*.42)
	# Glass and slag thrown out in rays.
	for k in 62:
		var a=k*2.4
		var r=5.+hash_(k,4.)*24.
		var p=c+Vector2.from_angle(a)*r
		if not b.area.inside(p) or b.area.road_gap(p)<1. or not b.open(p,[.5,.5],0.,.05):continue
		var s=.35+.75*hash_(k,5.)
		var g=soil(b,p,k)
		P.rock(g,Vector3.ZERO,Vector3(s*1.2,s*.8,s),["57494a","6a4a3c","463c40",RED[k%4]][k%4],k)
		if s>.8 and r>9.:b.low(p,0.,Vector2(s*.5,s*.42))
	# The path on the crest, with a rail towards the drop where visitors stood.
	for k in 15:
		var a=.42+k*.165
		var p=c+Vector2.from_angle(a)*18.2
		if k in [6,7,8]:continue
		var yaw=-a-PI*.5
		var g=steel(b,p,yaw)
		for s in [-1,1]:g.rod(Vector3(s*1.4,-.1,0),Vector3(s*1.4,1.05,0),.05,"b99a3f",1.,5)
		for y in [.55,1.]:g.rod(Vector3(-1.45,y,0),Vector3(1.45,y+(.0 if k%5 else -.3),0),.04,"b99a3f",1.,4)
		b.low(p,yaw,Vector2(1.5,.1))
	for a in [1.02,2.12]:
		var p=c+Vector2.from_angle(a)*20.2
		var g=steel(b,p,a)
		g.rod(Vector3(0,0,0),Vector3(0,1.15,0),.09,"4f5f63",.8,8)
		g.rod(Vector3(-.5,1.2,0),Vector3(.4,1.4,0),.17,"8d9693",.8,9)
		b.low(p,0.,Vector2(.2,.2))
	# Ways up, laid with sleepers.
	for v in [[PI*.5,9],[PI,7],[0.,7]]:
		for k in v[1]:
			var r=27.-k*.95
			var p=c+Vector2.from_angle(v[0])*r
			if not b.area.inside(p):continue
			soil(b,p,-v[0]+PI*.5).box(Vector3(0,.04,0),Vector3(3.4,.18,.3),"9a7a58" if k%2 else "8a6a4a",Vector3(.3 if v[0]>1. else 0.,.03*sin(k*3.),0))
	closed(b,"adobe",Vector2(80,-134.6),0.,5.6,3.8,2.9,1)
	words(b,"METEOR CRATER",Vector3(80,3.1,-132.6),0.,.011,"e2cf9d")

# ---- the copper pit --------------------------------------------------------
static func mine(b,plan):
	var top=Vector2(196,-94)
	belt(b,Vector2(208,-124),-4.,top+Vector2(1.,-2.),6.4,"b1833c")
	belt(b,top+Vector2(2.6,.6),5.2,plan.TIP+Vector2(-1.,0),5.6,"8f7a45")
	for v in [[204.6,-113.6,-1.],[201,-105,1.4],[214,-87.4,4.4]]:
		var p=Vector2(v[0],v[1])
		var g=steel(b,p)
		var h=v[2]-b.area.height(p)
		for s in [-1,1]:
			g.rod(Vector3(s*1.1,0,0),Vector3(s*.5,h,0),.12,"7d3f30",1.,6)
			g.box(Vector3(s*1.1,.1,0),Vector3(.6,.4,.6),CONC[1])
		g.rod(Vector3(-.9,h*.4,0),Vector3(.9,h*.4,0),.07,"7d3f30",1.,5)
		b.wall(p,0.,Vector2(1.3,.4))
	# Crusher house: sheet iron on a steel frame, half of it gone.
	if room(b,top,0.,3.2,2.8,.1,"crusher"):
		var g=plank(b,top)
		g.box(Vector3(0,.4,0),Vector3(6.6,.8,5.8),CONC[0])
		g.box(Vector3(0,3.,-1.2),Vector3(5.8,4.6,2.8),RUST)
		g.box(Vector3(-1.6,3.,1.2),Vector3(2.6,4.6,2.4),"7a4630")
		g.box(Vector3(0,6.,-.6),Vector3(4.2,2.2,3.6),"94583a")
		g.box(Vector3(0,7.2,-.6),Vector3(4.8,.2,4.2),"5d5047",Vector3(.08,0,0))
		for k in 11:g.box(Vector3(-2.75+k*.55,3.,.22),Vector3(.07,4.5,.05),"6d3a28")
		for k in 7:g.box(Vector3(-2.75+k*.38,3.,2.43),Vector3(.06,4.5,.05),"6d3a28")
		g.box(Vector3(1.4,1.7,.3),Vector3(1.8,2.,.1),"26211f")
		for k in 3:g.box(Vector3(-1.6,2.+k*1.3,2.46),Vector3(1.4,.6,.04),"2e3b3c")
		g=steel(b,top)
		for x in [.1,2.7]:
			g.rod(Vector3(x,.8,2.4),Vector3(x,5.2,2.4),.12,"4d4a46",1.,6)
			g.rod(Vector3(x,1.,2.4),Vector3(x,4.6,.2),.06,"4d4a46",1.,5)
		g.box(Vector3(1.4,5.2,1.6),Vector3(3.,.14,2.),"5d5a55")
		P.hazard(g,Vector3(1.4,1.,2.92),2.6,.3,8)
		words(b,"COPPER QUEEN No 2",Vector3(top.x-.1,6.2,top.y+1.24),0.,.0095,"e2cf9d")
		b.wall(top,0.,Vector2(3.2,2.8))
		light(b,"flood",top+Vector2(2.,3.4),0.)
	hauler(b,Vector2(219,-127.6),-.5,0)
	hauler(b,Vector2(162,-112),.35,1)
	shovel(b,Vector2(202,-137.6),.5)
	headframe(b,Vector2(230,-171))
	# Turquoise seep on the floor, bags and rods along the bench.
	for v in [[211,-141,2.4],[222,-134,1.7],[200,-122,1.4]]:
		var rim=PackedVector2Array()
		var core=PackedVector2Array()
		for k in 18:
			var a=Vector2.from_angle(k*TAU/18.)*Vector2(1.1,.75)*v[2]*(1.+.14*sin(k*TAU/9.+v[0])+.09*sin(k*TAU/6.+v[1]))
			rim.append(Vector2(v[0],v[1])+a)
			core.append(Vector2(v[0]+.1,v[1])+a*.7)
		var low=b.area.height(Vector2(v[0],v[1]))
		sheet(b,rim,low+.03,Color(.72,.80,.68,.4))
		sheet(b,core,low+.045,Color(.20,.56,.52,.78))
	for v in [[198.4,-155.6,.2],[226,-153,-.4],[186,-140.6,1.5],[234.6,-134,1.6]]:
		var p=Vector2(v[0],v[1])
		if not b.open(p,[1.5,.7],v[2],.1) or b.area.road_gap(p)<.6:continue
		var g=soil(b,p,v[2])
		for k in 5:g.solid(Vector3(-1.1+k*.55,.28+.3*float(k%2==1),.1*sin(k*2.)),Vector3(.85,.62,.9),["8f7a5a","a48c68"][k%2],.8,Vector3(0,k*.3,0),7)
		b.low(p,v[2],Vector2(1.5,.55))
	machines(b,[["ram",164.6,-104,20,2,"b1833c"],["garbage",215,-100,24,3,"8a6a4a"],["pickup",238,-62,40,1,"b1833c"],["mixer",152,-112,200,2,"b1833c"]])
	Yards.boundary(b,"chain",[[180,-165],[196,-168],[222,-168],[244,-156]],[[22,2.6],[46,2.4]])
	Yards.boundary(b,"palisade",[[204,-97],[222,-103]],[[9,2.]])

# A belt on a lattice bridge between two points in the air.
static func belt(b,a,y,c,z,tint):
	var way=a.direction_to(c)
	var long=a.distance_to(c)
	var mid=(a+c)*.5
	var yaw=-way.angle()
	var g=at(b,mid,yaw,(y+z)*.5)
	var tilt=atan2(z-y,long)
	var len_=Vector2(long,z-y).length()
	var f=P.turn(g,Vector3.ZERO,Vector3(0,0,tilt))
	P.truss(g,Vector3(-len_*.5,-.35,0),Vector3(len_*.5,-.35,0),1.1,int(len_/1.9),"7d3f30",.05)
	g.box(Vector3(0,.36,0),Vector3(len_,.06,1.),"2b2a2c")
	for s in [-1,1]:g.box(Vector3(0,.42,s*.58),Vector3(len_,.16,.07),tint)
	for k in int(len_/2.1):
		if hash_(k,y)<.6:g.solid(Vector3(-len_*.5+k*2.1+.7,.5,.1*sin(k*3.)),Vector3(.9,.34,.7),["6f8378","8a6a4c","5f7a72"][k%3],.5,Vector3(0,k,0),6)
	g.frame=f

# A mine lorry: wheels as high as a man, a bed like a roof over the cab.
static func hauler(b,p,yaw,n):
	if not room(b,p,yaw,2.3,4.1,.1,"hauler"):return
	lay(b,"hauler %d"%n,func(g):
		var c=Color("c08a2e" if n==0 else "a5712a")
		for s in [-1,1]:
			for z in [-2.4,2.3]:
				var k=1. if not (n==1 and s==1 and z>0.) else .55
				g.rod(Vector3(s*1.25,1.05*k,z),Vector3(s*2.15,1.05*k,z),1.08*k,"26232a",1.,14)
				g.rod(Vector3(s*1.3,1.05*k,z),Vector3(s*2.2,1.05*k,z),.5*k,c.darkened(.2),1.,10)
		g.box(Vector3(0,1.5,0),Vector3(2.,.7,7.4),"4d4a46")
		g.box(Vector3(0,2.2,2.9),Vector3(3.6,1.4,1.6),c)
		g.box(Vector3(-.95,3.4,2.7),Vector3(1.5,1.2,1.5),c.lightened(.06))
		g.box(Vector3(-.95,3.5,3.48),Vector3(1.3,.7,.05),"2e4247")
		g.box(Vector3(.9,2.95,3.),Vector3(1.6,.1,1.6),"4d4a46")
		for k in 5:g.box(Vector3(0,1.75+k*.2,3.73),Vector3(1.9,.08,.05),"33302f")
		for s in [-1,1]:g.solid(Vector3(s*1.45,1.8,3.73),Vector3(.36,.36,.1),"d6d2c4",1.,Vector3.ZERO,8)
		P.ladder(g,Vector3(1.4,.6,3.85),Vector3(1.4,2.9,3.8),.5,7)
		# The bed.
		var f=P.turn(g,Vector3(0,2.5,-1.2),Vector3(.1 if n==0 else -.32,0,0))
		g.box(Vector3(0,.1,-.3),Vector3(4.,.22,5.4),c.darkened(.12))
		for s in [-1,1]:
			g.box(Vector3(s*2.,.75,-.3),Vector3(.18,1.3,5.4),c)
			for k in 5:g.box(Vector3(s*2.12,.75,-2.6+k*1.15),Vector3(.12,1.3,.16),c.darkened(.2))
		g.box(Vector3(0,.9,2.4),Vector3(4.1,1.7,.18),c)
		g.box(Vector3(0,1.7,3.2),Vector3(4.1,.14,1.8),c.darkened(.06))
		if n==0:
			for k in 9:g.solid(Vector3(-1.2+1.2*(k%3),.7+.2*float(k==4),-2.2+1.6*(k/3)),Vector3(1.9,1.1,1.8),["6f8378","8a6a4c","5f7a72","7a5a44"][k%4],.55,Vector3(0,k,0),6)
		g.frame=f
		for k in 6:P.scab(g,Vector3(-1.4+.5*k,2.94,2.5+.2*sin(k*2.)),.6,.16,"7a4a30",k),p,yaw,"shells")
	b.wall(p,yaw,Vector2(2.1,3.9))

# The shovel that dug it: a house on tracks, a boom, a bucket with teeth.
static func shovel(b,p,yaw):
	if not room(b,p,yaw,2.2,2.6,.1,"shovel"):return
	var g=steel(b,p,yaw)
	for s in [-1,1]:
		g.box(Vector3(s*1.5,.5,0),Vector3(.9,1.,4.4),"33302f")
		for k in 9:g.box(Vector3(s*1.5,1.02,-2.+k*.5),Vector3(.96,.08,.3),"4d4a46")
	g.solid(Vector3(0,1.2,0),Vector3(2.4,.4,2.4),"4d4a46",1.,Vector3.ZERO,12)
	g=plank(b,p,yaw)
	g.box(Vector3(0,2.6,-.6),Vector3(3.6,2.4,4.),"a5432f")
	g.box(Vector3(0,3.9,-.6),Vector3(3.8,.16,4.2),"6d3a28")
	g.box(Vector3(-1.1,2.9,1.7),Vector3(1.3,1.6,1.),"b5532e")
	g.box(Vector3(-1.1,3.1,2.22),Vector3(1.1,.8,.05),"2e4247")
	for k in 6:g.box(Vector3(1.82,2.6,-2.2+k*.6),Vector3(.05,1.6,.1),"7a3324")
	g=steel(b,p,yaw)
	P.truss(g,Vector3(.5,1.8,1.4),Vector3(.5,6.6,6.4),.8,8,"8f7a45",.06,.6)
	g.rod(Vector3(.5,4.,3.5),Vector3(.5,1.5,6.6),.16,"4d4a46",1.,7)
	g.rod(Vector3(.5,6.5,6.3),Vector3(.5,1.9,6.9),.03,"26232a",1.,4)
	g.rod(Vector3(.5,6.5,6.3),Vector3(.2,3.9,-1.6),.03,"26232a",1.,4)
	g.box(Vector3(.5,.95,6.9),Vector3(1.7,1.4,.14),"6d6a64",Vector3(.2,0,0))
	for s in [-1,1]:g.box(Vector3(.5+s*.82,.9,7.4),Vector3(.12,1.3,1.1),"6d6a64")
	g.box(Vector3(.5,.3,7.4),Vector3(1.7,.14,1.1),"6d6a64")
	for k in 5:g.box(Vector3(-.2+k*.35,.3,8.05),Vector3(.14,.12,.4),"9a958a")
	b.wall(p,yaw,Vector2(2.1,2.6))
	b.low(off(p,yaw,.5,7.2),yaw,Vector2(.9,.8))
	words(b,"BIG IRENE",Vector3(p.x,3.,p.y)+Vector3(1.86,0,-.6).rotated(Vector3.UP,yaw),yaw+PI*.5,.008,"e2cf9d")

static func headframe(b,p):
	if not room(b,p,0.,2.4,2.4,.1,"headframe"):return
	var g=plank(b,p)
	for s in [-1,1]:
		for e in [-1,1]:g.rod(Vector3(s*1.9,0,e*1.9),Vector3(s*.8,8.6,e*.6),.17,"6b4c35",.85,6)
		g.rod(Vector3(s*1.7,0,5.2),Vector3(s*.7,7.8,.8),.15,"6b4c35",.85,6)
		for y in [2.2,4.4,6.6]:
			var w=1.9-1.1*y/8.6
			g.rod(Vector3(-w,y,s*w),Vector3(w,y,s*w),.09,"7a5b3e",1.,5)
			g.rod(Vector3(s*w,y,-w),Vector3(s*w,y,w),.09,"7a5b3e",1.,5)
	g.box(Vector3(0,8.7,0),Vector3(2.2,.2,2.),"5f4833")
	g=steel(b,p)
	P.ring(g,Vector3(0,9.7,0),1.05,.08,RUST,16,Vector3.RIGHT)
	for k in 6:g.rod(Vector3(0,9.7,0),Vector3(0,9.7+sin(k*TAU/6.),cos(k*TAU/6.)),.03,RUST,1.,4)
	g.rod(Vector3(0,9.7,1.),Vector3(0,.4,0),.025,"26232a",1.,3)
	cast(b,p).box(Vector3(0,.2,0),Vector3(3.,.5,3.),CONC[2])
	g=cast(b,p)
	g.box(Vector3(0,.47,0),Vector3(1.9,.04,1.9),"17161a")
	b.wall(p,0.,Vector2(2.,2.))
	for s in [-1,1]:b.wall(p+Vector2(s*1.6,5.),0.,Vector2(.25,.3))

# ---- the wind towers -------------------------------------------------------
static func wind(b):
	for v in [[194,-46,.2,0],[241,-51,-.15,1],[238,-14,.1,2],[186,6,-.3,3],[172,-50,.3,4]]:turbine(b,Vector2(v[0],v[1]),v[2],v[3])
	# One came down over its own cable trench.
	var line=[[198,-32,.42],[205,-28.8,.44],[228,-2,.9]]
	for i in 3:
		var p=Vector2(line[i][0],line[i][1])
		var yaw=-line[i][2]
		if not room(b,p,yaw,3.4,.9,.1,"tower length") or b.area.road_gap(p)<4.:continue
		var g=steel(b,p,yaw)
		var r=.95-.13*i
		g.rod(Vector3(-3.3,r*.9,0),Vector3(3.3,r*.9,0),r,WHITE,.88,14)
		for e in [-1,1]:g.rod(Vector3(e*3.24,r*.9,0),Vector3(e*3.34,r*.9,0),r*.86,"3b3836",1.,14)
		for k in 5:g.box(Vector3(-2.6+k*1.3,r*1.72,.2*sin(k*3.)),Vector3(.6,.05,.3),"a5795a",Vector3(0,k,0))
		b.low(p,yaw,Vector2(3.3,r*.9))
	for v in [[196,-24.4,.3],[230,-24,1.2]]:
		var p=Vector2(v[0],v[1])
		if not room(b,p,v[2],3.4,.6,.05,"blade"):continue
		blade(steel(b,p,v[2]),Vector3(-3.3,.3,0),6.6,0.)
		b.low(p,v[2],Vector2(3.2,.45))
	# Transformers behind mesh: the hum stopped, the oil did not.
	for k in 3:
		var p=Vector2(186.4+k*4.2,-15.6)
		if not room(b,p,0.,1.3,1.,.1,"transformer"):continue
		lay(b,"transformer",func(g):
			g.box(Vector3(0,.2,0),Vector3(2.6,.4,2.),CONC[1])
			g.box(Vector3(0,1.3,0),Vector3(1.7,1.8,1.2),"6b7a74")
			for e in [-1,1]:
				for j in 5:g.box(Vector3(e*1.02,1.25,-.5+j*.25),Vector3(.36,1.5,.06),"5a6862")
			for j in 3:
				for y in 4:g.solid(Vector3(-.5+j*.5,2.3+y*.16,0),Vector3(.26-.02*y,.1,.26-.02*y),"8a4f33",.8,Vector3.ZERO,8)
				g.rod(Vector3(-.5+j*.5,2.2,0),Vector3(-.5+j*.5,3.1,0),.04,"b9bcb2",1.,5)
			P.hazard(g,Vector3(0,.9,.63),1.2,.3,6)
			g.solid(Vector3(.4,.42,1.),Vector3(1.6,.02,.8),"2b2624",.9,Vector3.ZERO,8),p,0.)
		b.wall(p,0.,Vector2(1.2,.85))
	P.truss(steel(b,Vector2(190.6,-20)),Vector3(-6.,5.,0),Vector3(6.,5.,0),.6,9,STEEL,.05)
	for s in [-1,1]:
		var p=Vector2(190.6+s*6.,-20)
		P.truss(steel(b,p),Vector3.ZERO,Vector3(0,5.2,0),.7,5,STEEL,.05,.6)
		b.wall(p,0.,Vector2(.4,.4))
	Yards.boundary(b,"chain",[[181,-24],[200,-26],[201,-8],[183,-5],[181,-24]],[[9,2.2,"slide"],[27,1.6],[48,2.]])
	machines(b,[["pickup",212,-12,20,1,"d6d2c4"],["van",232,-34,120,2,"d6d2c4"]])

static func turbine(b,p,yaw,n):
	if not room(b,p,0.,1.7,1.7,.1,"turbine"):return
	var g=cast(b,p)
	g.solid(Vector3(0,.2,0),Vector3(3.6,.5,3.6),CONC[n%3],.94,Vector3.ZERO,14)
	g=steel(b,p,yaw)
	var h=9.8
	g.rod(Vector3(0,.4,0),Vector3(0,h,0),.95,WHITE,.55,14)
	for k in 3:g.rod(Vector3(0,2.6+k*2.6,0),Vector3(0,2.68+k*2.6,0),.92-.12*k,"b3afa2",1.,14)
	g.box(Vector3(0,1.4,.88),Vector3(.7,1.6,.16),"5d6b6a")
	g.box(Vector3(0,h+.3,-.5),Vector3(1.1,1.1,3.),"c9c5b6")
	g.box(Vector3(0,h+.9,-1.),Vector3(.7,.2,1.6),"b3afa2")
	g.solid(Vector3(0,h+.3,1.2),Vector3(.9,.9,.8),"b5432e",.5,Vector3(PI*.5,0,0),10)
	var f=g.frame
	for k in 3:
		if n==3 and k==1:continue
		g.frame=f*Transform3D(Basis(Vector3(0,0,1),k*TAU/3.+n*.55),Vector3(0,h+.3,1.3))
		blade(g,Vector3(.35,0,0),6.2 if not (n==1 and k==2) else 2.6,.5)
	g.frame=f
	b.wall(p,0.,Vector2(.95,.95))
	b.wall(p,PI*.25,Vector2(.95,.95))

static func blade(g,from,long,turn):
	for k in 4:
		var u=(k+.5)/4.
		var w=lerpf(.95,.32,u)
		g.box(from+Vector3(long*u,0,0),Vector3(long*.25+.02,.16-.03*k,w),WHITE if k!=3 else "b5432e",Vector3(turn*(1.-u)+PI*.5*float(turn>0.),0,0))

# ---- still and running water -------------------------------------------------
# One clear sheet, so that the bed shows through it.
static func sheet(b,poly,y,tint):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in Geometry2D.triangulate_polygon(poly):st.add_vertex(Vector3(poly[i].x,y,poly[i].y))
	var mat=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=tint
	mat.roughness=.35
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	show_(b,st.commit(),mat)

static func show_(b,mesh,mat):
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.arena.add_child(node)

# Streaks that drift to the east: [where it begins, width, length, how white].
static func streaks(b,rows,y):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows.size():
		var v=rows[i]
		st.set_color(Color(v[3],.3,fposmod(i*.37,1.),.9))
		for c in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:
			st.set_uv(Vector2(c[0],c[1]))
			st.add_vertex(Vector3(minf(v[0].x+c[1]*v[2],214.),y,v[0].y+(c[0]-.5)*v[1]))
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/area_spillway.gdshader")
	mat.set_shader_parameter("grain",b.arena.ground_material.get_shader_parameter("grain"))
	show_(b,st.commit(),mat)

# ---- the ford --------------------------------------------------------------
# The bridge that stood here went with the flood. Everybody drives through the bed.
static func ford(b,plan):
	var bank=[]
	for k in 9:bank.append(Vector2(195.9+k*2.28,15.8+.7*sin(k*1.7)))
	for k in 9:bank.append(Vector2(213.9-k*2.28,46.6+.8*sin(k*2.1+1.)))
	sheet(b,PackedVector2Array(bank),-plan.DIP+.24,Color(.22,.33,.33,.66))
	var rows=[]
	for k in 16:rows.append([Vector2(196.4+hash_(k,6.)*9.,18.5+k*1.7),2.6+hash_(k,7.)*2.,6.+hash_(k,8.)*4.,.34+.3*hash_(k,9.)])
	streaks(b,rows,-plan.DIP+.27)
	# Posts that tell how deep it is, stones between them.
	for s in [0,1]:
		for k in 9:
			var y=11.+k*5.
			var p=Vector2([196.3,213.4][s],y)
			if not b.area.inside(p):continue
			var g=steel(b,p)
			g.rod(Vector3.ZERO,Vector3(0,1.5,0),.09,WHITE,1.,6)
			for j in 2:g.rod(Vector3(0,.5+j*.6,0),Vector3(0,.8+j*.6,0),.1,"b5432e",1.,6)
			for j in 2:P.rock(soil(b,p+Vector2(.2*sin(k*2.),1.6+j*1.4),k+j),Vector3.ZERO,Vector3(1.1,.7,.9),RED[(k+j)%4],k+j)
			b.low(p+Vector2(0,1.6),PI*.5,Vector2(1.9,.4))
	# What the old bridge left: two stumps and a length of deck, tipped.
	for v in [[222.6,12.4],[223,50.]]:
		var g=K.cast(b,Vector2(v[0],v[1]),0.)
		g.box(Vector3(0,.3,0),Vector3(5.6,1.2,2.6),CONC[1])
		for k in 4:g.rod(Vector3(-2.+k*1.3,.8,0),Vector3(-1.9+k*1.3,1.7,.3*sin(k*3.)),.03,RUST,1.,4)
		b.wall(Vector2(v[0],v[1]),0.,Vector2(2.8,1.3))
	var deck=Vector2(224,31)
	var g=K.cast(b,deck,.2,-3.)
	g.box(Vector3(0,.3,0),Vector3(6.2,.7,13.),CONC[2],Vector3(.2,0,.16))
	g.box(Vector3(0,.7,0),Vector3(.2,.05,12.),"c9a95a",Vector3(.2,0,.16))
	machines(b,[["van",199.7,37,8,3,"6f7f86"],["wagon",215,60,80,2,"b8a27a"],["semi",187,60,96,2,"a5603f"]])
	words(b,"IMPASSABLE WHEN FLOODED",Vector3(195,1.9,6.6),0.,.008,"e2cf9d")
	g=plank(b,Vector2(195,6.4))
	for s in [-1,1]:g.rod(Vector3(s*1.7,0,0),Vector3(s*1.7,2.2,0),.08,"6b4c35",1.,6)
	g.box(Vector3(0,1.9,.03),Vector3(4.2,.6,.08),"5f412c")

# ---- the rodeo -------------------------------------------------------------
static func rodeo(b,plan):
	var c=plan.ARENA
	var n=36
	for k in n:
		# A gate at each end, one to the camera, one to the pens.
		if k in [8,9,17,18,27,0,35]:continue
		var a=(k+.5)*TAU/n
		var p=c+Vector2(cos(a)*18.4,sin(a)*13.4)
		var q=c+Vector2(cos(a+.01)*18.4,sin(a+.01)*13.4)
		var yaw=-(q-p).angle()
		if not b.area.inside(p) or b.area.road_gap(p)<.8:continue
		lay(b,"rodeo rail %d"%(k%3),func(g):
			for s in [-1,1]:g.rod(Vector3(s*1.32,0,0),Vector3(s*1.32,1.5,0),.09,"6b4c35",.9,6)
			for y in [.45,.9,1.35]:
				if k%3==1 and y==.9:g.rod(Vector3(-1.4,y,0),Vector3(.6,.1,.4),.055,"b5a58a",1.,5)
				else:g.rod(Vector3(-1.42,y,0),Vector3(1.42,y+.03*sin(y*9.+k),0),.055,"b5a58a" if y<1. else "c9bda0",1.,5),p,yaw)
		b.low(p,yaw,Vector2(1.42,.12))
	# Four chutes in the east, gates half open.
	for k in 4:
		var p=c+Vector2(21.6,-5.4+k*3.6)
		if not room(b,p,0.,2.,1.5,.0,"chute"):continue
		var g=plank(b,p)
		for x in [-1.9,1.9]:
			g.rod(Vector3(x,0,-1.6),Vector3(x,2.,-1.6),.1,"6b4c35",1.,6)
		for y in [.5,1.,1.5]:g.box(Vector3(0,y,-1.6),Vector3(3.8,.18,.08),"b5a58a" if k%2 else "a5937a")
		g.box(Vector3(-2.,1.,-.4+.3*(k%2)),Vector3(.1,1.4,2.),"a5432f",Vector3(0,.35*(k%2),0))
		words(b,str(k+1),Vector3(p.x-2.1,1.5,p.y-.2),-PI*.5,.012,"e2cf9d")
		b.low(p+Vector2(0,-1.6),0.,Vector2(1.9,.12))
	# The box of the man with the microphone.
	var p=c+Vector2(-7.,-17.6)
	if room(b,p,0.,1.7,1.4,.0,"announcer"):
		var g=plank(b,p)
		for s in [-1,1]:
			for e in [-1,1]:g.rod(Vector3(s*1.4,0,e*1.),Vector3(s*1.4,2.6,e*1.),.12,"6b4c35",1.,6)
		g.box(Vector3(0,2.7,0),Vector3(3.6,.16,2.8),"7a5b3e")
		g.box(Vector3(0,3.3,1.2),Vector3(3.4,1.,.1),"a5432f")
		for s in [-1,1]:g.box(Vector3(s*1.65,3.6,0),Vector3(.1,1.7,2.4),"8f3d2c")
		g.box(Vector3(0,3.7,-1.2),Vector3(3.4,2.,.1),"8f3d2c")
		g.box(Vector3(0,4.8,.1),Vector3(4.,.12,3.2),"c9bda0",Vector3(.12,0,0))
		words(b,"SILVER SPUR",Vector3(p.x,3.3,p.y+1.28),0.,.013,"e2cf9d")
		b.wall(p,0.,Vector2(1.6,1.2))
		light(b,"flood",p+Vector2(0,1.8),0.)
	for v in [[212,168.4,PI],[220.6,169.4,PI],[230,168.,PI-.2],[198.4,140.6,PI*.5+.3]]:Town.bleacher(b,Vector2(v[0],v[1]),v[2])
	# Ox skull over the way in.
	var q=Vector2(200,153)
	for s in [-1,1]:
		var e=q+Vector2(0,s*3.2)
		if b.open(e,[.3,.3],0.,.0):
			plank(b,e).rod(Vector3.ZERO,Vector3(0,4.6,0),.2,"5f4833",.9,8)
			b.wall(e,0.,Vector2(.25,.25))
	var g=plank(b,q,PI*.5)
	g.box(Vector3(0,4.4,0),Vector3(7.6,.5,.24),"5f412c")
	g.solid(Vector3(0,5.1,0),Vector3(.7,.9,.5),"d6cdb2",.6,Vector3(PI,0,0),8)
	for s in [-1,1]:P.tube(g,[Vector3(s*.3,5.2,0),Vector3(s*1.1,5.3,0),Vector3(s*1.5,5.9,0)],.1,"c9bda0",6)
	for v in [[-6,2],[0,-5],[6,3]]:Pine.drum(b,c+Vector2(v[0],v[1]))
	# Bunting from post to post, most of it on the ground.
	Town.bunting(b,c+Vector2(-15,-13),c+Vector2(-2,-16),4.4)
	Town.bunting(b,c+Vector2(4,-15.6),c+Vector2(17,-9),4.4,true)
	machines(b,[["pickup",197,168,20,1,"6f7f86"],["box",204,180,80,2,"a5432f","e2cf9d"],["pickup",236,176,200,2,"b8a27a"],["minibus",244,130,10,2,"8f3f30"],["suv",190,160,16,1,"4f6b72"]])
	Yards.boundary(b,"pale",[[190,176],[204,174],[222,178],[238,172]],[[9,2.],[27,2.4,"swing"],[42,2.]])

# ---- the back lot ----------------------------------------------------------
# A street of fronts. From the road it is a town, from the camera it is props.
static func backlot(b):
	var names=["SALOON","BANK","JAIL","UNDERTAKER","HOTEL","ASSAY OFFICE","GENERAL STORE","TELEGRAPH","BARBER","LIVERY","LAND CLAIMS"]
	for k in 6:front(b,Vector2(42+k*9.6,153.4),0.,names[k],k)
	for k in 5:front(b,Vector2(49+k*9.8,171.6),PI,names[6+k],k+6)
	# Lamps on scaffolds, a crane for the camera, chairs with names.
	for v in [[36,160,.5],[76,177,2.9],[94,176,2.6]]:
		var p=Vector2(v[0],v[1])
		if not room(b,p,v[2],1.,1.,.05,"film lamp"):continue
		var g=steel(b,p,v[2])
		for s in [-1,1]:
			for e in [-1,1]:g.rod(Vector3(s*.9,0,e*.9),Vector3(s*.9,3.8,e*.9),.06,"9a9c93",1.,5)
			for y in [1.2,2.5,3.7]:
				g.rod(Vector3(-.9,y,s*.9),Vector3(.9,y,s*.9),.05,"9a9c93",1.,4)
				g.rod(Vector3(s*.9,y,-.9),Vector3(s*.9,y,.9),.05,"9a9c93",1.,4)
		g.box(Vector3(0,3.8,0),Vector3(2.1,.08,2.1),"7a5b3e")
		g.rod(Vector3(0,4.7,-.3),Vector3(0,4.6,.7),.55,"33353a",1.1,12)
		g.rod(Vector3(0,4.6,.68),Vector3(0,4.6,.74),.52,"ffe2a8",1.,12)
		b.wall(p,v[2],Vector2(.95,.95))
		light(b,"flood",p,v[2])
	var p=Vector2(98.6,168.2)
	if room(b,p,.3,2.2,1.,.05,"camera crane"):
		var g=steel(b,p,.3)
		g.box(Vector3(0,.5,0),Vector3(3.,.3,1.7),"4d5147")
		for x in [-1.1,1.1]:
			for s in [-1,1]:g.rod(Vector3(x,.35,s*.8),Vector3(x,.35,s*1.),.35,"26232a",1.,10)
		g.rod(Vector3(0,.6,0),Vector3(0,1.8,0),.25,"b1833c",1.,8)
		P.truss(g,Vector3(1.6,1.4,0),Vector3(-6.4,4.4,0),.42,11,"b1833c",.04)
		g.box(Vector3(1.8,1.3,0),Vector3(.9,.9,.9),"33353a")
		g.box(Vector3(-6.8,4.5,0),Vector3(.9,.5,.5),"26282b")
		g.rod(Vector3(-7.2,4.45,0),Vector3(-7.6,4.35,0),.2,"5d6b6a",1.,9)
		b.low(p,.3,Vector2(1.6,.95))
	for k in 4:
		var q=Vector2(61+k*2.2,177.4+.3*sin(k*2.))
		if not b.open(q,[.4,.4],0.,.05):continue
		var g=plank(b,q,PI+.2*sin(k*3.))
		for s in [-1,1]:
			g.rod(Vector3(s*.3,0,-.3),Vector3(s*.3,.75,.3),.03,"9a7a50",1.,4)
			g.rod(Vector3(s*.3,0,.3),Vector3(s*.3,1.35,-.3),.03,"9a7a50",1.,4)
		g.box(Vector3(0,.62,0),Vector3(.6,.04,.5),"33353a")
		g.box(Vector3(0,1.15,-.26),Vector3(.62,.26,.04),"33353a")
	# A painted horizon that never matched the real one.
	var v=Vector2(29,170)
	for k in 4:
		var q=v+Vector2(.3*sin(k*2.),(k-1.5)*3.1)
		if not b.open(q,[1.4,.2],PI*.5,.0) or b.area.road_gap(q)<1.:continue
		var g=plank(b,q,PI*.5)
		g.box(Vector3(0,2.5,0),Vector3(3.,4.8,.08),["7fa3b0","86a9b2","7fa3b0","8fb0b4"][k])
		g.box(Vector3(0,1.,.05),Vector3(3.,1.8,.02),"b5683f")
		for j in 3:g.solid(Vector3(-1.+j,1.9+.4*sin(j*2.+k*3.),.05),Vector3(1.4,.9+.4*(j%2),.03),"a5573a",.6,Vector3.ZERO,6)
		for s in [-1,1]:g.rod(Vector3(s*1.2,4.,-.05),Vector3(s*1.2,0,-1.5),.06,"8a7050",1.,4)
		b.wall(q,PI*.5,Vector2(1.5,.12))
	# The gallows has a mattress under it.
	p=Vector2(60,147.8)
	if room(b,p,0.,1.8,1.4,.1,"gallows"):
		var g=plank(b,p)
		g.box(Vector3(0,1.1,0),Vector3(3.4,.14,2.6),"7a5b3e")
		for s in [-1,1]:
			for e in [-1,1]:g.rod(Vector3(s*1.5,0,e*1.1),Vector3(s*1.5,1.1,e*1.1),.1,"5f4833",1.,6)
		g.rod(Vector3(-1.2,1.1,0),Vector3(-1.2,4.4,0),.13,"5f4833",1.,6)
		g.rod(Vector3(-1.3,4.3,0),Vector3(1.1,4.3,0),.11,"5f4833",1.,6)
		g.rod(Vector3(.6,4.3,0),Vector3(.6,3.,0),.03,"b09a70",1.,4)
		P.ring(g,Vector3(.6,2.75,0),.24,.03,"b09a70",9,Vector3.BACK)
		for k in 5:g.box(Vector3(2.1+k*.32,.9-k*.2,0),Vector3(.34,.1,1.2),"8a6a48")
		b.low(p,0.,Vector2(1.7,1.3))
	machines(b,[["box",12,174,96,1,"3f6a78","e2cf9d"],["van",20,182,80,1,"d6d2c4"],["coupe",116,168,80,1,"8f3f30"],["semi",34,186,88,1,"b1833c"],["taxi",0,172,84,2,"c9a33c"],["bus",124,150,20,2,"9b8a6c"]])
	Yards.boundary(b,"rope",[[40,157],[60,156.8],[80,156.8],[98,157]],[[8,2.2],[22,2.2],[36,2.2],[50,2.2]],.2)

# One wall with a door to run through, a false gable, and struts behind it.
static func front(b,p,yaw,name,n):
	var w=[8.6,7.4,8.,7.,8.8][n%5]
	if not room(b,p,yaw,w*.5,.9,.0,"front"):return
	var c=Color(["8a5a48","9b8a6c","6f7f7a","7d6a5a","a08a62","75524a","5f6f73"][n%7])
	var h=4.2+.5*(n%3)
	var g=plank(b,p,yaw)
	var side=(w-1.6)*.5
	for s in [-1,1]:
		var x=s*(.8+side*.5)
		g.box(Vector3(x,h*.5,0),Vector3(side,h,.16),c)
		for k in int(side/.5):g.box(Vector3(s*(.95+k*.5),h*.5,.09),Vector3(.05,h,.03),c.darkened(.18))
		g.box(Vector3(x,1.75,.11),Vector3(1.3,1.5,.05),"d8cfb6")
		g.box(Vector3(x,1.75,.14),Vector3(1.1,1.3,.04),"2e3b3c" if (n+s)%3 else "7a5b3e")
		if (n+s)%3:
			g.box(Vector3(x,1.75,.17),Vector3(.05,1.3,.03),"d8cfb6")
			g.box(Vector3(x,1.75,.17),Vector3(1.1,.05,.03),"d8cfb6")
		# Struts and sand bags hold it up.
		g.rod(Vector3(x,h*.8,-.1),Vector3(x,.05,-2.3),.07,"a5895f",1.,5)
		g.rod(Vector3(x,h*.4,-.1),Vector3(x,.5,-1.7),.05,"a5895f",1.,4)
		g.solid(Vector3(x,.16,-2.2),Vector3(.8,.32,.5),"8f8064",.7,Vector3(0,s,0),7)
		b.wall(off(p,yaw,x,0),yaw,Vector2(side*.5,.16))
		b.low(off(p,yaw,x,-1.6),yaw,Vector2(.14,.7))
		g.rod(Vector3(s*(w*.5-.3),0,1.7),Vector3(s*(w*.5-.3),2.9,1.7),.08,"8a7050",1.,6)
	g.box(Vector3(0,(h+2.5)*.5,0),Vector3(1.6,h-2.5,.16),c)
	g.box(Vector3(0,h+.35,0),Vector3(w*(.7 if n%3==1 else 1.),.9,.2),c.lightened(.06))
	if n%3==2:g.box(Vector3(0,h+.95,0),Vector3(w*.5,.5,.2),c.lightened(.1))
	g.box(Vector3(0,3.02,.95),Vector3(w,.1,1.9),"6b4c35",Vector3(.14,0,0))
	g.box(Vector3(0,.1,.95),Vector3(w,.2,1.9),"8a6a48")
	for s in [-1,1]:g.box(Vector3(s*.5,1.3,.16+.1*s),Vector3(.7,.9,.05),"7a5b3e",Vector3(0,s*.6,0))
	words(b,name,Vector3(p.x,h+.36,p.y)+Vector3(0,0,.13).rotated(Vector3.UP,yaw),yaw,.0135 if name.length()<9 else .0095,"e2cf9d")
	if yaw>1.:words(b,"SET %d"%(n-3),Vector3(p.x,h*.5,p.y)+Vector3(1.6,0,-.1).rotated(Vector3.UP,yaw),0.,.012,"5f412c")

# ---- Paradise Acres --------------------------------------------------------
static func acres(b):
	var n=0
	for row in [[138.6,0.,-216.,9.8],[153.6,PI,-206.,9.8],[177.6,PI,-198.,11.],[160.,0.,-186.,11.4]]:
		var x=row[2]
		while x<-70.:
			var p=Vector2(x,row[0]+1.2*sin(x*.13))
			x+=row[3]
			n+=1
			if b.area.district(p).name!="PARADISE ACRES" or b.area.road_gap(p)<2.4:continue
			var yaw=row[1]+.12*sin(n*2.3)
			if n%5==4:continue
			if n%3==0:mobile(b,p,yaw,n)
			else:
				if not room(b,p,yaw,2.8,1.3,.4,"trailer"):continue
				var k=n%4
				lay(b,"acres trailer %d"%k,func(g):Far.trailer(g,["a9aca5","b9ad8c","8fa39f","b59a86"][k]),p,yaw)
				b.wall(off(p,yaw,-.15,0),yaw,Vector2(2.65,1.05))
			# A bit of fence and what they called a garden.
			for s in [-1,1]:
				var q=off(p,yaw,s*4.3,1.6)
				if b.open(q,[.1,1.4],yaw,.05) and b.area.road_gap(q)>.8 and hash_(n,s)<.6:
					lay(b,"acres fence",func(g):
						for j in 6:g.box(Vector3(0,.42,-1.3+j*.52),Vector3(.05,.84-.1*(j%3),.3),"d6d2c4")
						for y in [.25,.6]:g.box(Vector3(.04,y,0),Vector3(.04,.08,2.9),"b9b3a2"),q,yaw)
					b.low(q,yaw,Vector2(.1,1.4))
			for j in 2:
				var q=off(p,yaw,-2.6+j*.8+1.8*float(n%2),3.4+.4*j)
				if b.area.road_gap(q)>.5 and b.open(q,[.2,.2],0.,.0):
					var g=steel(b,q,n+j*2.)
					g.rod(Vector3.ZERO,Vector3(0,.6,0),.02,"4d4a46",1.,4)
					g.solid(Vector3(0,.72,0),Vector3(.5,.24,.22),"d98a94",.6,Vector3(0,0,.2),7)
					P.tube(g,[Vector3(.2,.78,0),Vector3(.36,1.,0),Vector3(.32,1.16,0),Vector3(.46,1.12,0)],.035,"d98a94",5)
	Yard.tower(b,Vector2(-238,164))
	var p=Vector2(-223.4,130)
	for s in [-1,1]:
		var q=p+Vector2(s*4.4,0)
		if not b.open(q,[.4,.4],0.,.0):continue
		plank(b,q).box(Vector3(0,2.2,0),Vector3(.5,4.4,.5),"b98a6a")
		b.wall(q,0.,Vector2(.3,.3))
	var g=plank(b,p)
	g.box(Vector3(0,4.6,0),Vector3(9.6,1.1,.2),"4f7a78")
	g.box(Vector3(0,5.2,0),Vector3(9.8,.12,.3),"e2cf9d")
	g.box(Vector3(0,4.,0),Vector3(9.8,.12,.3),"e2cf9d")
	words(b,"PARADISE ACRES",Vector3(p.x,4.6,p.y+.13),0.,.0155,"f0e2b8")
	machines(b,[["pickup",-212,156.6,80,2,"8a5a48"],["wagon",-172,158.8,96,1,"b8a27a"],["hatch",-136,161,80,2,"4f6b72"],["minibus",-92,170.6,84,3,"9a7c3a"],["moto",-157,155,30,1],["sedan",-76,142,20,2,"7a4a52"],["coupe",-196,184,70,3,"6f7f86"]])

# A house that came on a lorry: skirt, steps, a box in the window that dripped.
static func mobile(b,p,yaw,n):
	if not room(b,p,yaw,4.2,1.6,.3,"mobile home"):return
	var k=n%4
	lay(b,"mobile home %d"%k,func(g):
		var c=Color(["b9ad8c","8fa39f","b58a76","9aa08a"][k])
		g.box(Vector3(0,.25,0),Vector3(8.,.5,2.8),"6d6a64")
		g.box(Vector3(0,1.55,0),Vector3(8.2,2.1,3.),c)
		g.box(Vector3(0,1.05,0),Vector3(8.24,.34,3.04),["8f3d2c","3f6a78","6b7f52","7a5b3e"][k])
		g.box(Vector3(0,2.7,0),Vector3(8.5,.22,3.3),"a5a096")
		g.box(Vector3(0,2.84,0),Vector3(8.1,.1,2.),"8d887c")
		for j in 7:g.box(Vector3(-3.9+j*1.3,1.9,1.52),Vector3(.05,1.3,.03),c.darkened(.12))
		for x in [-3.,-1.5,2.9]:
			g.box(Vector3(x,1.75,1.53),Vector3(1.,.8,.05),"d6d2c4")
			g.box(Vector3(x,1.75,1.56),Vector3(.84,.64,.04),"2e3b3c" if (k+int(x))%3 else "7a5b3e")
		g.box(Vector3(.9,1.5,1.54),Vector3(.95,1.9,.06),"7a4a3a")
		g.box(Vector3(2.9,1.35,1.7),Vector3(.7,.5,.4),"c9c5b6")
		for j in 3:g.box(Vector3(.9,.12+.16*j,2.4-.32*j),Vector3(1.4,.2,.4),"8a6a48")
		g.box(Vector3(.9,2.75,2.2),Vector3(2.4,.08,1.4),["b0522f","4f7a78"][k%2],Vector3(.16,0,0))
		for s in [-1,1]:g.rod(Vector3(.9+s*1.1,0,2.8),Vector3(.9+s*1.1,2.6,2.8),.04,"d6d2c4",1.,5)
		for j in 5:g.box(Vector3(-3.3+j*1.6,2.91,.3*sin(j*2.+k)),Vector3(1.,.03,.7),["8a5a3c","6d6a64"][j%2],Vector3(0,j,0))
		for j in 3:P.wheel(g,Vector3(-3.4+j*.5,2.98,-.4),.3,.14) if j==k else null
		g.rod(Vector3(-2.6,2.8,-.6),Vector3(-2.6,4.,-.6),.03,"8d9693",1.,4)
		g.solid(Vector3(-2.6,3.8,-.4),Vector3(.9,.12,.9),"c9c5b6",.4,Vector3(1.1,0,0),10),p,yaw,"shells")
	b.wall(p,yaw,Vector2(4.1,1.5))

# ---- the weigh station -----------------------------------------------------
static func weigh(b):
	var l=lane(b,"Scale Lane")
	var mid=l.find(Vector2(-209,121))
	# Two gantries over the lane, a green arrow and a red cross that stayed on.
	for e in [-9.,9.]:
		var x=mid+e
		var yaw=l.yaw(x)
		for s in [-1,1]:
			var q=l.at(x,s*4.7)
			if not b.open(q,[.5,.5],yaw,.0):continue
			var g=steel(b,q,yaw)
			g.box(Vector3(0,.4,0),Vector3(1.,.8,1.),CONC[0])
			P.hazard(g,Vector3(-.52,.4,0),.9,.5,5,"c9a33c","33302f",Vector3(0,-PI*.5,0))
			g.box(Vector3(0,3.,0),Vector3(.4,5.4,.4),"7d8784")
			b.wall(q,yaw,Vector2(.5,.5))
		var c=l.at(x)
		var g=steel(b,c,yaw)
		g.box(Vector3(0,5.5,0),Vector3(1.1,.5,10.4),"5d6b6a")
		g.box(Vector3(0,5.8,0),Vector3(2.6,.1,10.8),"8d8a82")
		for k in 5:g.box(Vector3(-.58,5.1,(k-2)*1.9),Vector3(.1,.6,1.2),"2b3336")
		words(b,"ALL TRUCKS" if e<0. else "PULL IN",Vector3(c.x,5.5,c.y)+Vector3(-.6,0,0).rotated(Vector3.UP,yaw),yaw-PI*.5,.012,"ffcf6a")
	for e in [-5.,5.]:
		var q=l.at(mid+e)
		Fill.scale(b,q,l.yaw(mid+e)+PI*.5)
	for s in [-1,1]:
		var q=l.at(mid,s*6.4)
		if b.open(q,[1.2,1.2],l.yaw(mid),.1):Fill.booth(b,q,l.yaw(mid)+(PI if s<0 else 0.))
	Yards.bays(b,Vector2(-188,107),.3,3,4.4,12.)
	machines(b,[["semi",-201,108.6,108,1,"a5432f","e2cf9d"],["semi",-187,103.6,104,2,"3f6a78"],["semi",-214,107,112,3,"6b7052"],["garbage",-176,103,100,2,"7f8a62"],["mixer",-188,125.4,62,1,"c0b8a4"],["police",-181,95,112,1,"3f4d5c","d6d2c4"],["box",-236,126,20,2,"c0b8a4"]])
	# Somebody's onions, somebody's televisions: loads thrown off to be lighter.
	for k in 16:
		var q=Vector2(-198+(k%8)*3.4,113.4-(k/8)*3.+sin(k*2.3))
		if not b.open(q,[.6,.6],0.,.1) or b.area.road_gap(q)<.8:continue
		P.crate(plank(b,q,k),Vector3.ZERO,Vector3(.9,.7,.8),["8a7452","7a6a48","6b7052"][k%3],.1*k)
		b.low(q,float(k),Vector2(.5,.45))
	K.jersey(b,[[-236,100.6],[-222,95.4],[-208,91.4]],[[14,4.]])
	light(b,"flood",Vector2(-196,104),PI)
	light(b,"flood",Vector2(-222,126),PI)

# ---- the arch --------------------------------------------------------------
# Wind cut it, and it will outlast everybody. The gun nest below did not.
static func arch(b):
	var a=Vector2(-227,-21)
	var c=Vector2(-211.6,-15.6)
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var half=a.distance_to(c)*.5
	var mid=(a+c)*.5
	var g=soil(b,mid,yaw)
	var n=17
	for k in n:
		var t=PI*k/(n-1.)
		var thick=2.1+1.5*pow(absf(cos(t)),1.6)
		var p=Vector3(-cos(t)*half,sin(t)*6.4-.2,.5*sin(k*1.7))
		g.solid(p,Vector3(thick+.6,thick*.95,thick*1.05),Far.BANDS[(k*3)%8],.86,Vector3(.1*sin(k),k*.5,.1*cos(k*2.)),8)
		if k%2:g.solid(p+Vector3(0,-thick*.38,.3),Vector3(thick*.9,.34,thick),"c98d5e",.9,Vector3(0,k,0),8)
	for v in [a,c]:
		b.wall(v,yaw,Vector2(1.7,1.7))
		for k in 5:P.rock(soil(b,v+Vector2.from_angle(k*1.3)*2.5,k),Vector3.ZERO,Vector3(1.2,.8,1.),RED[k%4],k)
	# Rail at the drop, a board that explains it, bags on the crown.
	for k in 6:
		var p=Vector2(-234+k*3.1,1.6+.55*k)
		if b.area.height(p)<2.4 or not b.open(p,[1.4,.1],-.17,.0):continue
		var h=plank(b,p,-.17)
		for s in [-1,1]:h.rod(Vector3(s*1.4,0,0),Vector3(s*1.4,1.,0),.07,"6b4c35",1.,6)
		for y in [.5,.92]:h.rod(Vector3(-1.5,y,0),Vector3(1.5,y,0),.05,"8a6a48",1.,5)
		b.low(p,-.17,Vector2(1.5,.1))
	D.nest(b,Vector2(-201,-22),1.1,b.area.height(Vector2(-201,-22)))
	D.nest(b,Vector2(-205,-3),.2,b.area.height(Vector2(-205,-3)))
	words(b,"RED ARCH  0.2 MI",Vector3(-183.6,1.5,-9.4),0.,.008,"e2cf9d")
	g=plank(b,Vector2(-183.6,-9.6))
	for s in [-1,1]:g.rod(Vector3(s*1.1,0,0),Vector3(s*1.1,1.8,0),.07,"6b4c35",1.,6)
	g.box(Vector3(0,1.5,.03),Vector3(2.8,.5,.06),"5f412c")
	closed(b,"adobe",Vector2(-172,42.6),PI,5.8,4.,3.,2)
	for v in [[-158,-14,.4,1],[-148,12,2.6,2],[-162,24,1.4,0]]:
		var p=Vector2(v[0],v[1])
		if not room(b,p,v[2],2.8,1.3,.3,"camper"):continue
		lay(b,"acres trailer %d"%v[3],func(h):Far.trailer(h,["a9aca5","b9ad8c","8fa39f","b59a86"][v[3]]),p,v[2])
		b.wall(off(p,v[2],-.15,0),v[2],Vector2(2.65,1.05))
	machines(b,[["suv",-152,-10,60,1,"6b7f52"],["wagon",-168,8,20,2,"b58a76"],["jeep",-190,-36,150,2,"6b6a4c"]])
	Yards.boundary(b,"rope",[[-172,-18],[-160,-20],[-146,-12]],[[8,2.4],[20,2.]],.2)
