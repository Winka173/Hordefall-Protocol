extends RefCounted
# Small scenes for ground nobody had furnished: what people did there, left
# there and what happened since. Each is drawn once per place around its own
# middle, x to the right, z towards the front, and `n` gives another version.
# Everything stays under two metres, so nobody disappears behind it.
const P=preload("res://old/landmark_parts.gd")
const CLOTH=["6f7f7c","a08a5c","7a4438","5b6b52","8c8a7c","4f5f6b"]
const LINEN="bdb7a6"
const PAINT="b9b4a4"
const BLOOD="5a2a22"

# name: [half x, half z, draw nothing solid (a mark on a fighting ground)]
const SIZE={
	"triage":[3.6,2.3],"oxygen":[2.3,1.6],"queue":[3.4,2.2],"burnbin":[2.6,2.2],"wheelpark":[3.2,1.7],"washpoint":[2.7,1.9],
	"pool":[3.4,2.3],"grill":[3.,2.2],"swings":[3.,2.4],"moving":[3.4,2.1],"trampoline":[2.7,2.2],"digout":[2.7,2.2],
	"beds":[3.4,2.3],"haycart":[3.4,2.1],"herd":[3.6,2.2],"chop":[3.,2.],"hives":[2.8,1.8],"coop":[2.9,2.],"plough":[3.2,2.],"well":[2.4,2.2],
	"nets":[3.6,1.9],"pots":[2.9,2.],"buoys":[3.,2.],"trestle":[3.4,2.],"fishboxes":[3.,2.],
	"kitchen":[3.4,2.2],"nest":[3.2,2.4],"latrine":[2.8,1.8],"ammo":[3.,2.],"radio":[2.8,2.],"kitrow":[3.4,2.],"tentdown":[3.2,2.4],
	"pipes":[3.6,2.],"drums":[3.,2.],"reels":[3.2,2.],"weld":[3.,2.2],"manifold":[3.2,1.9],"spill":[3.4,2.],"skip":[3.,2.1],"mixer":[3.4,2.2],
	"cafe":[3.4,2.3],"snacks":[3.2,2.1],"roadworks":[3.6,2.],"shrine":[2.8,1.8],"luggage":[3.4,2.],"barricade":[3.6,2.],
	"tarp":[3.1,2.2],"hearth":[2.7,2.5],"watercart":[3.,1.9],
	"trunk":[3.8,1.8],"carcass":[2.8,2.],"survey":[3.,2.2],"drone":[2.8,2.2],"camp":[3.2,2.3],
	"decon":[3.2,2.],"dewars":[2.8,1.9],"cages":[3.2,1.9],"sensors":[3.,2.4],
	"press":[2.8,2.2],"barrels":[3.2,1.9],"longtable":[3.6,1.9],"orecart":[3.4,1.8],"cores":[3.2,1.9],"compressor":[3.2,1.9],
	"nestling":[2.8,2.3],"dragged":[3.4,2.],"mushrooms":[3.2,2.],"desks":[3.4,2.1],"goal":[3.2,2.2],
	"ruts":[4.6,3.6,1],"skids":[4.6,3.4,1],"pitch":[4.8,3.6,1],"drag":[4.6,2.4,1],"landing":[3.6,3.6,1],"ash":[3.,3.,1],"trail":[4.6,2.6,1],"casings":[3.4,3.,1],"chalk":[3.4,2.2,1],"slabs":[4.6,3.8,1]}

# The place a scene is drawn at. Pieces go to the builder's shared meshes.
class Spot:
	var b
	var p
	var yaw
	var n
	var y
	var burnt=false
	var units           # what bursts: see area_yards_react.gd
	func c(tint):return Color(tint).lerp(Color("2b2726"),.72) if burnt else Color(tint)
	func at(x,z):return p+Vector2(x,z).rotated(-yaw)
	func g(x=0.,z=0.,turn=0.,layer="hard",up=0.):
		b.own(p)
		var out=b.hard if layer=="hard" else (b.arena.stock if layer=="soil" else (b.shells if layer=="wood" else b.cast))
		var q=at(x,z)
		out.at(Vector3(q.x,y+up,q.y),yaw+turn)
		return out
	func low(x,z,hx,hz,turn=0.):b.low(at(x,z),yaw+turn,Vector2(hx,hz))
	func put(row,x,z,turn=0.):b.put(row,at(x,z),yaw+turn)
	func drum(x,z):
		var q=at(x,z)
		# Not beside another drum and not inside something that already stands there.
		if b.arena.barrels.any(func(v):return v[0].distance_to(q)<=1.1) or b.arena.walls.any(func(w):return b.arena.wreckage.distance_to_wall(q,w)<.36):return
		b.arena.drum(q)
	# A thing of its own that a shot can open: kind is gas, water or cold.
	func vessel(kind,x,z,half,draw,turn=0.):
		var geo=preload("res://old/geometry.gd").new()
		var q=at(x,z)
		geo.at(Vector3(q.x,y,q.y),yaw+turn)
		draw.call(geo)
		var first=b.arena.walls.size()
		b.low(q,yaw+turn,half)
		var t=b.arena.wreckage.register(b.arena,first,[geo.build(b.arena)],"pump" if kind=="gas" else "vat",42,{"gas":"8f4a34","water":"7f9296","cold":"c9d2d2"}[kind],q)
		# Gas goes up by itself like a petrol pump, the others need area_yards_react.gd.
		if kind!="gas":units.append([t,q,kind])

static func draw(name,b,p,yaw,n,burnt,units):
	var s=Spot.new()
	s.b=b
	s.p=p
	s.yaw=yaw
	s.n=n
	s.y=b.area.height(p)
	s.burnt=burnt
	s.units=units
	load("res://old/area_yards_sets.gd").call(name+"_",s)

# ---- small things used by several scenes -----------------------------------
static func legs(g,hx,hz,high,tint=P.IRON,r=.025):
	for x in [-hx,hx]:
		for z in [-hz,hz]:g.rod(Vector3(x,0,z),Vector3(x,high,z),r,tint,1.,4)
static func table(g,w,d,tint=P.PLANK,high=.74):
	legs(g,w*.5-.08,d*.5-.06,high)
	for k in 3:g.box(Vector3(0,high,(k-1)*d/3.),Vector3(w,.05,d/3.-.02),Color(tint).darkened(.07*k))
static func chair(g,tint,down=false):
	var old=P.turn(g,Vector3(0,.24 if down else 0.,0),Vector3(-1.5 if down else 0.,0,0))
	legs(g,.2,.2,.45)
	g.box(Vector3(0,.46,0),Vector3(.46,.05,.46),tint)
	g.box(Vector3(0,.78,-.21),Vector3(.46,.4,.05),tint,Vector3(-.12,0,0))
	g.frame=old
static func box_(g,p,size,tint="9a7a50",yaw=0.,open=false):
	var old=P.turn(g,p,Vector3(0,yaw,0))
	g.box(Vector3(0,size.y*.5,0),size,tint)
	g.box(Vector3(0,size.y*.5,size.z*.505),Vector3(size.x*.98,.05,.01),Color(tint).lightened(.2))
	if open:
		g.box(Vector3(0,size.y+.005,0),size*Vector3(.86,.02,.86),"33291f")
		for s in [-1,1]:g.box(Vector3(s*size.x*.62,size.y-.02,0),Vector3(size.x*.36,.02,size.z),Color(tint).lightened(.08),Vector3(0,0,-s*.5))
	else:g.box(Vector3(0,size.y+.006,0),Vector3(.07,.012,size.z),"c9b98d")
	g.frame=old
static func bottle(g,p,tint,h=1.15,down=false):
	var old=P.turn(g,p,Vector3(0,.4,PI*.5) if down else Vector3.ZERO)
	var lift=Vector3(.14 if down else 0.,0,0)
	g.solid(lift+Vector3(0,h*.5,0),Vector3(.25,h,.25),tint,1.,Vector3.ZERO,10)
	g.solid(lift+Vector3(0,h+.07,0),Vector3(.25,.14,.25),Color(tint).lightened(.15),.4,Vector3.ZERO,10)
	g.solid(lift+Vector3(0,h+.18,0),Vector3(.12,.12,.12),P.CAST,1.,Vector3.ZERO,6)
	g.frame=old
static func person(g,tint,n=0):
	# Someone who did not get up again, under a sheet or a coat.
	g.solid(Vector3(0,.15,.05),Vector3(.62,.3,1.05),tint,.62,Vector3(.03,.1,0),8)
	g.solid(Vector3(.04,.15,-.68),Vector3(.34,.28,.34),Color(tint).lightened(.06),.6,Vector3.ZERO,7)
	for k in [-1,1]:g.solid(Vector3(k*.15,.1,.82),Vector3(.2,.2,.62),Color(tint).darkened(.14),.75,Vector3(0,k*.12+n*.1,0),6)
static func jerrycan(g,p,tint,yaw=0.):
	var old=P.turn(g,p,Vector3(0,yaw,0))
	g.box(Vector3(0,.23,0),Vector3(.36,.44,.17),tint)
	for k in [-1,0,1]:g.box(Vector3(0,.49,k*.05),Vector3(.2,.035,.03),Color(tint).darkened(.2))
	g.box(Vector3(0,.23,.09),Vector3(.26,.3,.012),Color(tint).darkened(.15),Vector3(0,0,.7))
	g.frame=old
static func weeds(s,list):
	for v in list:P.grass(s.g(v[0],v[1],v[0],"soil"),Vector3.ZERO,1.1+.4*sin(v[0]*3.),int(v[0]*4.)%2==0)
static func soil(s,x,z,wide,deep,tint="5d5038"):P.stain(s.g(x,z,0.,"soil"),Vector3.ZERO,Vector2(wide,deep),s.c(tint),s.n)
static func paper(s,x,z,many=5):
	var g=s.g(x,z)
	for k in many:g.box(Vector3(sin(k*2.4+s.n)*.9,.02+.002*k,cos(k*3.1+s.n)*.7),Vector3(.21,.008,.28),["c4bca4","aaa38f"][k%2],Vector3(0,k*1.3,0))

# ---- hospital --------------------------------------------------------------
static func triage_(s):
	for i in 3:
		var x=(i-1)*2.2
		var g=s.g(x,.2,.06*sin(i*3.+s.n))
		if (i+s.n)%4==3:
			# Tipped over in a hurry, the mattress beside it.
			g.box(Vector3(0,.4,0),Vector3(.08,.76,1.86),"8d9693")
			g.box(Vector3(.6,.1,.1),Vector3(.78,.14,1.8),LINEN,Vector3(0,.3,0))
			s.low(x,.2,.3,.95)
			continue
		legs(g,.36,.85,.44,"8d9693")
		g.box(Vector3(0,.47,0),Vector3(.82,.08,1.92),["8fa09a","a8a08a","7f8f94"][i])
		g.box(Vector3(0,.56,-.72),Vector3(.56,.12,.36),LINEN)
		if (i+s.n)%2:g.solid(Vector3(.05,.56,.25),Vector3(.76,.16,1.05),[LINEN,"8a4a3a","6f8580"][(i+s.n)%3],.8,Vector3(0,.1,0),7)
		g.rod(Vector3(.62,0,-.7),Vector3(.62,1.75,-.7),.025,P.CHROME,1.,5)
		g.rod(Vector3(.5,1.72,-.7),Vector3(.74,1.72,-.7),.018,P.CHROME,1.,4)
		g.solid(Vector3(.5,1.55,-.7),Vector3(.16,.28,.06),"b9c4bc" if i else BLOOD,.7)
		# Tags: green waits, yellow soon, red now, black never.
		g.box(Vector3(0,.4,.98),Vector3(.3,.3,.02),["5f7a4a","b99a3c","9a3c2c","2b2a2c"][(i*3+s.n)%4])
		s.low(x,.2,.42,.95)
	var g=s.g(0,-1.75)
	for i in 4:
		g.rod(Vector3(i*1.7-2.55,0,.1*sin(i*3.)),Vector3(i*1.7-2.55,1.6,.1*sin(i*3.)),.03,P.CHROME,1.,5)
		if i<3 and (i+s.n)%3:g.box(Vector3(i*1.7-1.7,.95,.03),Vector3(1.6,1.15,.03),["7f9a98","8aa39b","91a19a"][i],Vector3(.04,.05*sin(i*2.),0))
	s.low(-.4,-1.75,2.4,.1)
	g=s.g(2.9,1.7,.4)
	g.solid(Vector3(0,.24,0),Vector3(.5,.48,.5),"b99a3c",1.1)
	for k in 6:g.solid(Vector3(sin(k*2.4)*.7,.05,cos(k*2.4)*.5),Vector3(.24,.08,.2),[LINEN,"8a4a3a","6f8f9a"][k%3],.7,Vector3(0,k,0),6)
	paper(s,-1.2,1.7)

static func oxygen_(s):
	# A pallet of cylinders behind a chain, the rest rolled away.
	var warm="7f938f" if s.n%2 else "5f7f8a"
	s.vessel("gas",-.4,-.3,Vector2(1.,.5),func(g):
		g.box(Vector3(0,.08,0),Vector3(2.1,.14,1.1),P.WOOD)
		for i in 10:
			if (i*3+s.n)%7==6:continue
			bottle(g,Vector3((i%5)*.38-.76,.15,(i/5)*.42-.21),[warm,"8a8d86","4f6a5a"][i%3])
		for y in [.55,1.05]:P.tube(g,[Vector3(-1.,y,.46),Vector3(0,y-.05,.5),Vector3(1.,y,.46)],.02,P.WARN,4)
		g.box(Vector3(0,.8,.52),Vector3(.5,.34,.02),"b9ae90"))
	var g=s.g(1.4,.7,.3+s.n)
	for k in 2:bottle(g,Vector3(k*.35-.2,.13,k*.5-.3),[warm,"8a8d86"][k],1.15,true)
	g=s.g(-1.7,.9,.2)
	P.wheel(g,Vector3(-.22,.18,0),.18,.08)
	P.wheel(g,Vector3(.22,.18,0),.18,.08)
	P.tube(g,[Vector3(-.2,.15,.1),Vector3(-.2,1.2,-.35),Vector3(.2,1.2,-.35),Vector3(.2,.15,.1)],.025,"a8402c",5)
	g.box(Vector3(0,.13,.25),Vector3(.42,.03,.32),"a8402c")
	for k in 3:s.g(.2+k*.5,1.3,k).box(Vector3(0,.02,0),Vector3(.3,.012,.16),"8fa39b")

static func queue_(s):
	# A desk, a rope that kept the line, and the shoes of those who stood in it.
	var g=s.g(-2.2,-1.1,.1)
	table(g,1.9,.75,"8f8a7c")
	g.box(Vector3(-.4,.87,0),Vector3(.5,.2,.36),"5f6f74")
	for k in 4:g.box(Vector3(.2+k*.14,.79+.02*k,.05*sin(k*3.)),Vector3(.26,.02,.34),"c4bca4",Vector3(0,k*.3,0))
	chair(s.g(-2.2,-1.8,.2,"wood"),"5f7077",s.n%3==0)
	s.low(-2.2,-1.1,.95,.4)
	for i in 6:
		var x=[-1.,1.2,2.9,-1.,1.2,2.9][i]
		var z=-.2 if i<3 else 1.2
		g=s.g(x,z)
		g.solid(Vector3(0,.03,0),Vector3(.36,.06,.36),P.IRON,.8)
		if (i+s.n)%5==4:
			g.rod(Vector3(.1,.06,0),Vector3(1.,.08,.3),.03,P.WARN,1.,5)
			continue
		g.rod(Vector3.ZERO,Vector3(0,.95,0),.03,P.WARN,1.,5)
		if i%3<2:P.tube(g,[Vector3(0,.9,0),Vector3(1.,.62,.05),Vector3(1.95,.88,0)],.018,"8a3f30",4)
	for i in 9:
		g=s.g(-1.2+i*.52,.5+.16*sin(i*4.+s.n),i*.4)
		for k in 2:
			if (i+k+s.n)%6==5:continue
			g.solid(Vector3(k*.16-.08,.05,0),Vector3(.11,.1,.28),["3b3230","6b4a34","5b6670","7a4438"][(i+s.n)%4],.7)
	P.suitcase(s.g(2.3,.5,.4,"wood"),Vector3.ZERO,CLOTH[s.n%6])

static func burnbin_(s):
	soil(s,0,0,4.4,3.6,"37322e")
	var g=s.g(-.5,-.2)
	g.solid(Vector3(0,.5,0),Vector3(.92,1.,.92),"5b4236",1.,Vector3.ZERO,12)
	g.solid(Vector3(0,.99,0),Vector3(.78,.04,.78),"1f1c1c",1.,Vector3.ZERO,12)
	for y in [.3,.68]:g.solid(Vector3(0,y,0),Vector3(.96,.05,.96),"473229",1.,Vector3.ZERO,12)
	for k in 4:g.box(Vector3(.47*cos(k*1.6),.2,.47*sin(k*1.6)),Vector3(.12,.12,.12),"1f1c1c")
	for k in 5:g.solid(Vector3(sin(k*2.4)*.3,1.05+.04*k,cos(k*2.4)*.26),Vector3(.4,.14,.3),["4b4440",LINEN,"37322e"][k%3],.6,Vector3(.3,k,.2),6)
	s.low(-.5,-.2,.45,.45)
	g=s.g(1.2,.4,.2,"wood")
	for k in 7:g.solid(Vector3(sin(k*2.2)*.7,.17+.13*(k/3),cos(k*1.7)*.5),Vector3(.62,.34,.5),["b99a3c","ab8f3f",LINEN][(k+s.n)%3],.62,Vector3(0,k*1.1,0),7)
	s.low(1.2,.4,.8,.6)
	g=s.g(-1.8,1.1,.5)
	for k in 4:g.solid(Vector3(k*.42-.6,.05,.1*sin(k*4.)),Vector3(.42,.09,.5),["7f9a98",LINEN,"6f8580"][k%3],.8,Vector3(0,k*.8,0),6)
	g=s.g(.4,1.5)
	jerrycan(g,Vector3.ZERO,"7a3a2c",.5)
	if s.n%2:jerrycan(g,Vector3(.5,0,.1),"5d6048",-.4)
	s.b.arena.fixtures.append(["embers",s.at(-.5,-.2),0.,null])

static func wheelpark_(s):
	for i in 4:
		if (i+s.n)%5==4:continue
		s.put(["wheelchair"],i*1.05-2.2,-.5+.1*sin(i*3.),.1*sin(i*4.+s.n))
	s.low(-.6,-.5,1.9,.3)
	# One got away and left two thin lines.
	var g=s.g(2.,.8,.5)
	for k in [-1,1]:g.box(Vector3(k*.3-1.,.015,.4),Vector3(2.4,.012,.05),"4a4543",Vector3(0,.1*k,0))
	var old=P.turn(g,Vector3(.4,.3,0),Vector3(0,.4,1.5))
	for k in [-1,1]:P.ring(g,Vector3(k*.3,0,0),.3,.028,P.RUBBER,10,Vector3.RIGHT)
	g.box(Vector3(0,.18,.05),Vector3(.5,.06,.5),"3f5a78")
	g.box(Vector3(0,.5,-.22),Vector3(.5,.55,.05),"3f5a78")
	g.frame=old
	g=s.g(-1.8,1.,.3)
	g.solid(Vector3(0,.05,0),Vector3(1.3,.08,.7),["8a4a3a","6f8580",LINEN][s.n%3],.9,Vector3(0,.3,0),7)
	P.suitcase(g,Vector3(.9,0,.1),CLOTH[(s.n+2)%6],Vector3(0,.7,0))

static func washpoint_(s):
	soil(s,.3,.7,4.6,2.6,"4f5048")
	s.vessel("water",-.9,-.7,Vector2(1.05,.55),func(g):
		legs(g,.8,.4,.66,P.CAST,.05)
		g.box(Vector3(0,.68,0),Vector3(1.9,.08,1.),P.PLANK)
		g.solid(Vector3(0,1.16,0),Vector3(1.8,.86,.95),"9aa7a4",.96)
		for x in [-.6,0.,.6]:g.box(Vector3(x,1.16,0),Vector3(.05,.9,1.),P.CAST)
		g.solid(Vector3(0,1.64,0),Vector3(.4,.12,.4),"4f6272",.9)
		P.tube(g,[Vector3(.7,.8,.45),Vector3(.7,.6,.62),Vector3(-.9,.6,.62)],.035,P.CAST,5))
	var g=s.g(-.9,.35)
	for k in 3:
		g.solid(Vector3(k*.75-.75,.62,0),Vector3(.5,.16,.42),["a9b2ac","8f9a98"][k%2],1.15)
		g.rod(Vector3(k*.75-.75,0,0),Vector3(k*.75-.75,.55,0),.04,P.CAST,1.,5)
	s.low(-.9,.35,1.1,.2)
	g=s.g(1.6,.2,.2)
	for k in 4:jerrycan(g,Vector3((k%2)*.5,0,(k/2)*.4),["4f6a78","6f7a5a","8a8d86"][(k+s.n)%3],k*.5)
	g.solid(Vector3(-.5,.12,.9),Vector3(.34,.26,.34),"4f6272",1.2,Vector3(0,0,.9 if s.n%2 else 0.),9)

# ---- homes -----------------------------------------------------------------
static func pool_(s):
	var tint=["4f7f96","5b8a80","8a6f9a"][s.n%3]
	soil(s,-.6,.1,4.4,4.,"4f5536")
	s.vessel("water",-.8,0,Vector2(1.45,1.45),func(g):
		g.solid(Vector3(0,.3,0),Vector3(3.3,.6,3.3),s.c(tint),.98,Vector3.ZERO,16)
		for y in [.08,.56]:P.ring(g,Vector3(0,y,0),1.63,.08,s.c("b9b7a6"),18)
		g.solid(Vector3(0,.585,0),Vector3(2.98,.03,2.98),"5f7f6a",1.,Vector3.ZERO,16)
		for k in 7:g.solid(Vector3(sin(k*2.4)*1.1,.61,cos(k*2.4)*1.),Vector3(.24,.02,.16),"7a7a3f",.6,Vector3(0,k,0),5)
		P.ring(g,Vector3(.5,.66,-.4),.32,.1,"b0603a",12))
	for k in 2:
		var g=s.g(1.75+.1*k,-.9+k*1.5,.2-.5*k,"wood")
		if (k+s.n)%3==0:
			g.box(Vector3(0,.1,0),Vector3(1.8,.06,.62),s.c("b7b2a4"),Vector3(.1,0,0))
			continue
		legs(g,.8,.25,.3,"9a978a")
		g.box(Vector3(.2,.33,0),Vector3(1.4,.05,.6),s.c(CLOTH[(k+s.n)%6]))
		g.box(Vector3(-.75,.52,0),Vector3(.62,.05,.6),s.c(CLOTH[(k+s.n)%6]),Vector3(0,0,-.75))
		s.low(1.75+.1*k,-.9+k*1.5,.85,.3,.2-.5*k)
	var g=s.g(-2.8,1.6)
	g.solid(Vector3(0,.16,0),Vector3(.32,.32,.32),s.c("a8402c"),1.,Vector3.ZERO,9)
	g.box(Vector3(.6,.05,.2),Vector3(.9,.05,.5),s.c("6f8f9a"),Vector3(0,.4,0))

static func grill_(s):
	var g=s.g(-1.7,-.6)
	s.vessel("gas",-1.7,-.6,Vector2(.75,.35),func(o):
		o.box(Vector3(0,.4,0),Vector3(1.2,.7,.5),s.c("55585a"))
		o.solid(Vector3(0,.95,0),Vector3(1.1,.42,.62),s.c("3b3e40"),.75,Vector3(-.2,0,0))
		for x in [-.85,.85]:o.box(Vector3(x,.78,0),Vector3(.5,.05,.5),s.c(P.PLANK))
		bottle(o,Vector3(.98,0,.3),s.c("9a4a34"),.55)
		P.tube(o,[Vector3(.98,.6,.3),Vector3(.7,.4,.42),Vector3(.45,.5,.3)],.02,P.RUBBER,4))
	g=s.g(.9,.1,.12*sin(s.n*2.),"wood")
	table(g,2.1,.85,s.c("8a6f4f"))
	for z in [-.75,.75]:
		if z>0. and s.n%3==0:continue
		g.box(Vector3(0,.43,z),Vector3(2.,.05,.3),s.c("8a6f4f").darkened(.1))
		for x in [-.8,.8]:g.box(Vector3(x,.21,z),Vector3(.08,.42,.26),s.c(P.WOOD))
	if s.n%3==0:g.box(Vector3(.2,.16,1.2),Vector3(2.,.05,.3),s.c("8a6f4f"),Vector3(1.2,.3,0))
	for k in 5:
		g.solid(Vector3(k*.4-.8,.785,.2*sin(k*4.)),Vector3(.26,.025,.26),"c9c4b4",.8,Vector3.ZERO,9)
		if k%2:g.solid(Vector3(k*.4-.72,.84,.2*sin(k*4.)+.05),Vector3(.12,.1,.1),"5a3a2a",.7)
	g.solid(Vector3(.1,.89,-.25),Vector3(.1,.24,.1),"4f6a45",.5,Vector3.ZERO,7)
	s.low(.9,.1,1.05,.85,.12*sin(s.n*2.))
	# The parasol went over with the guests.
	g=s.g(2.,1.4,.5+s.n,"wood")
	g.rod(Vector3(-1.2,.12,0),Vector3(.3,.5,0),.03,"b7b2a4",1.,5)
	g.solid(Vector3(.45,.55,0),Vector3(1.7,.34,1.7),s.c(["9a4a3a","4f7f96","a08a3c"][s.n%3]),.1,Vector3(0,0,-1.25),8)
	for k in 4:s.g(-.4+k*.5,1.6,k).box(Vector3(0,.03,0),Vector3(.2,.05,.2),["b9b29c","8c4a33"][k%2])

static func swings_(s):
	soil(s,0,.2,4.6,3.2,"6a5a40")
	var g=s.g()
	var c=s.c(["8a4a3a","4f6f7a","8a7a3a"][s.n%3])
	for x in [-1.9,1.9]:
		for z in [-.9,.9]:g.rod(Vector3(x,0,z),Vector3(x,1.95,0),.05,c,1.,6)
		g.rod(Vector3(x,.7,-.58),Vector3(x,.7,.58),.03,c,1.,5)
	g.rod(Vector3(-1.95,1.95,0),Vector3(1.95,1.95,0),.055,c,1.,6)
	for k in 2:
		var x=k*1.6-.8
		var bad=(k+s.n)%2==0
		g.rod(Vector3(x-.22,1.95,0),Vector3(x-.22,.5,.1*k),.014,P.CHROME,1.,3)
		if not bad:g.rod(Vector3(x+.22,1.95,0),Vector3(x+.22,.5,.1*k),.014,P.CHROME,1.,3)
		g.box(Vector3(x,.46 if not bad else .3,.1*k),Vector3(.5,.04,.2),"2f2c30",Vector3(0,0,-.9 if bad else 0.))
	for x in [-1.9,1.9]:s.low(x,0,.12,.85)
	g=s.g(.5,1.5,s.n)
	g.solid(Vector3(0,.15,0),Vector3(.3,.3,.3),["b0402c","4f7a92"][s.n%2],.5,Vector3(0,0,.4),8)
	g.solid(Vector3(-1.4,.07,.1),Vector3(.12,.13,.27),"a04a5a",.7)
	g.solid(Vector3(1.2,.14,.2),Vector3(.24,.26,.2),"8a6a4a",.7)
	g.solid(Vector3(1.2,.32,.2),Vector3(.18,.18,.17),"8a6a4a",.6)

static func moving_(s):
	# Packed for a lorry that did not come back.
	for i in 7:
		var x=(i%4)*.78-2.5
		var up=.0 if i<4 else .52
		box_(s.g(x+.1*sin(i*3.),-1.+.15*sin(i*2.+s.n),.0,"wood"),Vector3(0,up,0),Vector3(.7,.5,.55),s.c(["9a7a50","a58658","8d6f49"][(i+s.n)%3]),.12*sin(i*5.),i==(s.n%4)+3)
	s.low(-1.3,-1.,1.6,.4)
	var g=s.g(1.7,-.6,-.35,"wood")
	var c=s.c(CLOTH[s.n%6])
	g.box(Vector3(0,.28,0),Vector3(2.,.34,.8),c.darkened(.1))
	g.box(Vector3(0,.66,-.34),Vector3(2.,.62,.2),c)
	for x in [-.95,.95]:g.box(Vector3(x,.46,0),Vector3(.2,.5,.84),c)
	for x in [-.44,.44]:g.box(Vector3(x,.5,.04),Vector3(.82,.14,.66),c.lightened(.08),Vector3(0,.04*x,0))
	s.low(1.7,-.6,1.05,.45,-.35)
	g=s.g(-1.6,1.,.5+s.n,"wood")
	g.box(Vector3(0,.12,0),Vector3(1.9,.2,1.2),s.c(LINEN),Vector3(.02,0,.03))
	for k in 5:g.box(Vector3(k*.38-.76,.23,0),Vector3(.02,.012,1.2),"9a9484")
	g=s.g(.7,1.2)
	g.solid(Vector3(0,.05,0),Vector3(.32,.1,.32),P.IRON,.7)
	g.rod(Vector3(0,.1,0),Vector3(.15,1.4,0),.022,P.CAST,1.,5)
	g.solid(Vector3(.16,1.5,0),Vector3(.44,.34,.44),"b8a578",.6,Vector3(0,0,.2),9)
	g.box(Vector3(1.5,.22,.1),Vector3(.7,.42,.44),"3a3c40",Vector3(0,.4,0))
	g.box(Vector3(1.55,.24,.32),Vector3(.54,.3,.05),"5d6f74",Vector3(0,.4,0))
	paper(s,1.2,1.5,4)

static func trampoline_(s):
	var g=s.g(-.4,0,s.n*.4)
	P.ring(g,Vector3(0,.72,0),1.6,.05,s.c("4f6f7a"),18)
	g.solid(Vector3(0,.7,0),Vector3(2.7,.02,2.7),"242226",1.,Vector3(0,0,.03),14)
	for k in 14:g.rod(Vector3(cos(k*.449)*1.35,.7,sin(k*.449)*1.35),Vector3(cos(k*.449)*1.58,.72,sin(k*.449)*1.58),.014,P.CHROME,1.,3)
	for k in 6:g.rod(Vector3(cos(k*1.047)*1.55,0,sin(k*1.047)*1.55),Vector3(cos(k*1.047)*1.58,.72,sin(k*1.047)*1.58),.035,P.CAST,1.,5)
	# Something went through the middle.
	P.scab(g,Vector3(.2,.722,.1),1.1,.5,"6e6350",s.n)
	s.low(-.4,0,1.2,1.2)
	g=s.g(1.9,.9,.4)
	for k in 4:g.solid(Vector3(sin(k*2.)*.4,.05,cos(k*2.)*.4),Vector3(.12,.1,.26),["7a4438","5b6670"][k/2],.7,Vector3(0,k,0),6)
	g.solid(Vector3(-.2,.05,.7),Vector3(.7,.08,.5),s.c(CLOTH[s.n%6]),.8,Vector3(0,.6,0),6)
	weeds(s,[[-2.1,.8],[-1.9,-1.1],[1.3,-1.4]])

static func digout_(s):
	# Someone hid something here, someone else dug it up.
	soil(s,-.2,0,3.4,2.4,"4a3a2a")
	var g=s.g(0,0,0.,"soil")
	g.solid(Vector3(-.4,.024,0),Vector3(1.7,.03,1.1),"241c17",.9,Vector3.ZERO,9)
	for k in 8:P.rock(g,Vector3(cos(k*.8)*1.15-.4,.0,sin(k*.8)*.85),Vector3(.62,.36+.1*sin(k*3.),.5),["6b543a","5f4a33"][k%2],k)
	s.low(-.4,-.75,1.,.25)
	g=s.g(1.4,.5,.3)
	g.box(Vector3(0,.17,0),Vector3(.95,.34,.5),"5d6048")
	g.box(Vector3(0,.42,-.3),Vector3(.95,.05,.5),"535640",Vector3(-1.2,0,0))
	g.box(Vector3(0,.345,0),Vector3(.86,.012,.42),"1f1d1b")
	g.rod(Vector3(-2.6,.1,.6),Vector3(-1.3,.2,.9),.025,P.WOOD,1.,5)
	g.box(Vector3(-1.15,.2,.93),Vector3(.32,.03,.24),P.CAST,Vector3(0,-.2,.1))
	for k in 6:g.box(Vector3(sin(k*2.4)*.8,.02,.6+cos(k*2.)*.3),Vector3(.18,.01,.09),"8f9a7a",Vector3(0,k,0))
	s.put(["kennel"] if s.n%2 else ["stump"],2.,-1.2,.3)

# ---- farm and village ------------------------------------------------------
static func beds_(s):
	for i in 3:
		var x=(i-1)*2.15
		var g=s.g(x,-.1,.03*sin(i*3.),"soil")
		g.box(Vector3(0,.1,0),Vector3(1.4,.2,3.6),s.c("4e3d2b"))
		for k in [-1,1]:
			g.box(Vector3(k*.72,.15,0),Vector3(.07,.3,3.7),s.c("7d6446"))
			g.box(Vector3(0,.15,k*1.82),Vector3(1.4,.3,.07),s.c("74593c"))
		g.leaf(true)
		for k in 9:
			var q=Vector3((k%3)*.42-.42,.2,(k/3)*1.1-1.1+.1*sin(k*3.))
			match (i+s.n)%3:
				0:g.solid(q+Vector3(0,.13,0),Vector3(.42,.28,.42),s.c("5f7a48" if k%4 else "8a7a3a"),.5,Vector3(0,k,0),7)
				1:
					g.rod(q,q+Vector3(.05,1.1,0),.018,P.WOOD,1.,4)
					g.solid(q+Vector3(.03,.6,0),Vector3(.24,.95,.24),s.c("66753c" if k%3 else "8c7a3c"),.2,Vector3(0,k,0),6)
				2:
					g.solid(q+Vector3(0,.16,0),Vector3(.5,.24,.44),s.c("6c6f38"),.3,Vector3(0,k,0),6)
					if k%3==0:g.solid(q+Vector3(.1,.1,.2),Vector3(.3,.24,.3),"b0702c",.7,Vector3.ZERO,9)
		g.leaf(false)
		s.low(x,-.1,.72,1.8)
	var g=s.g(1.05,1.6,.3)
	g.solid(Vector3(0,.18,0),Vector3(.3,.34,.3),"5f7f86",.9,Vector3.ZERO,9)
	P.tube(g,[Vector3(.12,.1,0),Vector3(.38,.36,0)],.03,"5f7f86",5)
	P.tube(g,[Vector3(-.13,.1,0),Vector3(-.28,.26,0),Vector3(-.12,.36,0)],.018,"5f7f86",4)
	g.rod(Vector3(-1.9,.05,.3),Vector3(-.6,.09,.5),.02,P.WOOD,1.,5)

static func haycart_(s):
	var g=s.g(-1.1,-.3,.1*sin(s.n),"wood")
	for k in 5:g.box(Vector3(0,.72,(k-2)*.28),Vector3(2.7,.06,.26),s.c(["8a6b4c","7d6146"][k%2]))
	for z in [-.74,.74]:
		for k in 5:g.rod(Vector3(k*.62-1.24,.7,z),Vector3(k*.66-1.32,1.3,z*1.22),.03,s.c(P.WOOD),1.,4)
		g.rod(Vector3(-1.4,1.3,z*1.22),Vector3(1.4,1.3,z*1.22),.03,s.c(P.WOOD),1.,4)
	g.rod(Vector3(1.4,.66,.3),Vector3(2.7,.12,.3),.05,s.c(P.WOOD),1.,5)
	g.rod(Vector3(1.4,.66,-.3),Vector3(2.7,.12,-.3),.05,s.c(P.WOOD),1.,5)
	for z in [-.9,.9]:
		P.ring(g,Vector3(-.5,.55,z),.52,.05,s.c("5f4632"),14,Vector3.BACK)
		for k in 8:g.rod(Vector3(-.5,.55,z),Vector3(-.5+cos(k*.785)*.5,.55+sin(k*.785)*.5,z),.022,s.c("6b4f37"),1.,4)
	s.low(-1.1,-.3,1.4,.95)
	g=s.g(-1.1,-.3,.1*sin(s.n),"soil")
	for k in 7:g.solid(Vector3(sin(k*2.4)*.95,.98+.1*(k%3),cos(k*2.)*.42),Vector3(1.1,.52,.8),s.c(["c2a04e","b18f42","cdb060"][k%3]),.55,Vector3(.1,k,.1),7)
	for k in 9:g.solid(Vector3(1.5+sin(k*2.4)*1.2,.05,1.1+cos(k*2.)*.7),Vector3(.8,.1,.5),s.c("b89a4c"),.4,Vector3(0,k,0),6)
	s.put(["bales"],2.2,-1.,1.3+.2*s.n)
	g=s.g(.8,1.3)
	g.rod(Vector3.ZERO,Vector3(.35,1.5,-.2),.022,P.WOOD,1.,5)
	for k in 3:g.rod(Vector3(-.05+.05*k,.0,.02),Vector3(-.12+.12*k,-.02,.3),.012,P.CAST,1.,4)

static func herd_(s):
	# The fence went down under a herd. One of them stayed.
	soil(s,0,.5,6.,2.6,"57482f")
	for i in 4:
		var x=i*2.-3.
		var g=s.g(x,-1.1,.05*sin(i*4.),"wood")
		var down=i in [1,2]
		g.box(Vector3(-.95,.55,0),Vector3(.13,1.1,.13),s.c("6b563f"),Vector3(.9 if down else .04,0,.05))
		for y in [.4,.85]:
			if down:g.box(Vector3(.1,.06+.05*y,.5+y*.6),Vector3(2.,.11,.05),s.c("7d6446"),Vector3(0,.3*sin(i+y*5.),.04))
			else:g.box(Vector3(.05,y,0),Vector3(2.,.12,.05),s.c("7d6446"),Vector3(0,0,.03*sin(i*3.+y)))
		if not down:s.low(x,-1.1,1.,.1)
	var hide=["4b3a30","8a7a68","2f2b2a"][s.n%3]
	var g=s.g(.6,.7,.3+s.n,"wood")
	g.solid(Vector3(0,.36,0),Vector3(.95,.72,1.75),hide,.72,Vector3(0,0,.1),9)
	g.solid(Vector3(.1,.22,-1.15),Vector3(.36,.36,.62),Color(hide).lightened(.06),.7,Vector3(0,.3,0),8)
	for v in [[-.5,-.55],[-.5,.6],[-.62,-.3],[-.62,.78]]:g.rod(Vector3(v[0]*.7,.3,v[1]),Vector3(v[0]-.55,.14,v[1]+.1),.075,Color(hide).darkened(.1),.7,6)
	for k in [-1,1]:g.rod(Vector3(.1+k*.13,.38,-1.2),Vector3(.12+k*.34,.55,-1.3),.03,P.BONE,.3,5)
	if s.n%2:
		for k in 5:P.ring(g,Vector3(.1,.36,k*.22-.4),.42,.028,P.BONE,8,Vector3.BACK,.1,PI-.3)
	s.low(.6,.7,.5,.9,.3+s.n)
	g=s.g(-1.8,.9,0.,"soil")
	for k in 11:g.solid(Vector3(sin(k*2.4)*1.3,.014,cos(k*3.3)*.6),Vector3(.13,.014,.17),"3b3022",.8,Vector3(0,.4*sin(k),0),6)
	s.b.arena.fixtures.append(["bodies",s.at(.6,.7),0.,null])

static func chop_(s):
	soil(s,.4,.6,3.8,2.4,"8a7048")
	s.put(["logs"],-1.4,-1.,.05*s.n)
	var g=s.g(.9,.4,0.,"wood")
	g.solid(Vector3(0,.28,0),Vector3(.72,.56,.7),"6b4f37",.94,Vector3.ZERO,9)
	g.solid(Vector3(0,.57,0),Vector3(.62,.03,.6),"b08d5f",1.,Vector3.ZERO,9)
	g.rod(Vector3(.05,.6,.05),Vector3(.62,1.12,.2),.025,P.PLANK,1.,5)
	g.solid(Vector3(.03,.62,.04),Vector3(.1,.24,.2),P.CAST,.5,Vector3(0,0,-.5),4)
	s.low(.9,.4,.32,.32)
	for k in 14:
		var q=Vector3(sin(k*2.4)*1.1+.9,.09,cos(k*2.9)*.65+.7)
		if q.distance_to(Vector3(.9,.09,.4))<.5:continue
		g=s.g(0,0,0.,"wood")
		g.solid(q,Vector3(.2,.18,.55),["a07a50","8a6440"][k%2],.5,Vector3(0,k*1.3,.2),5)
	for k in 9:
		g=s.g(2.1,-.9,.04,"wood")
		g.solid(Vector3((k%3)*.03,.12+.2*(k/3),(k%3)*.26-.26),Vector3(1.2,.19,.24),["8a6440","9a744a","7a583a"][k%3],.85,Vector3(0,.05*sin(k*3.),0),6)
	s.low(2.1,-.9,.6,.4)

static func hives_(s):
	for i in 4:
		var g=s.g(i*1.25-1.9,-.4+.2*sin(i*2.+s.n),.15*sin(i*5.),"wood")
		var c=s.c(["b8b19c","8fa39b","b09a5c","9a8f86"][(i+s.n)%4])
		if (i+s.n)%5==3:
			for k in 3:g.box(Vector3(.1*k,.16+.05*k,.5*k-.3),Vector3(.62,.28,.56),c.darkened(.08*k),Vector3(.3*k,.4*k,.2))
			for k in 4:g.box(Vector3(.5+.1*k,.04+.02*k,.2),Vector3(.03,.24,.46),"a07a3c",Vector3(1.4,.2*k,0))
			s.low(i*1.25-1.9,-.3,.4,.6)
			continue
		legs(g,.24,.22,.26,s.c(P.WOOD),.035)
		for k in 3:g.box(Vector3(0,.4+.3*k,0),Vector3(.62-.02*k,.28,.56-.02*k),c.darkened(.05*k))
		g.box(Vector3(0,1.17,0),Vector3(.72,.07,.68),P.CAST)
		g.box(Vector3(0,.32,.3),Vector3(.3,.05,.06),"2a2422")
		P.rock(g,Vector3(.1,1.18,0),Vector3(.24,.14,.2),P.STONE,i)
		s.low(i*1.25-1.9,-.4+.2*sin(i*2.+s.n),.36,.34)
	weeds(s,[[-2.4,.6],[-1.3,.5],[.1,.7],[1.2,.4],[2.2,.7],[2.4,-.9]])
	var g=s.g(1.6,1.1,.4)
	g.solid(Vector3(0,.18,0),Vector3(.26,.36,.26),P.CHROME,.9,Vector3(0,0,1.4),9)
	g.solid(Vector3(-.7,.08,.1),Vector3(.5,.14,.44),"b8b19c",.4,Vector3.ZERO,9)
	s.b.arena.fixtures.append(["bodies",s.at(-.4,-.3),0.,null])

static func coop_(s):
	soil(s,.6,.5,4.,2.4,"6b5a3f")
	var g=s.g(-1.4,-.6,0.,"wood")
	legs(g,.75,.5,.4,s.c(P.WOOD),.05)
	g.box(Vector3(0,.82,0),Vector3(1.7,.84,1.15),s.c("8a5a42"))
	for k in 6:g.box(Vector3(k*.29-.72,.82,.585),Vector3(.26,.82,.03),s.c(["8a5a42","7d5039"][k%2]))
	for k in [-1,1]:g.box(Vector3(0,1.38,k*.32),Vector3(1.95,.06,.8),s.c("5b6a6a"),Vector3(k*.5,0,0))
	g.box(Vector3(.35,.76,.61),Vector3(.44,.56,.02),"1f1b1a")
	g.box(Vector3(.35,.22,.95),Vector3(.36,.04,.9),s.c(P.PLANK),Vector3(.5,0,0))
	s.low(-1.4,-.6,.9,.62)
	for i in 3:
		g=s.g(.4+i*.95,-1.1,.05*sin(i*3.))
		g.rod(Vector3(-.47,0,0),Vector3(-.47,.95,0),.03,s.c(P.WOOD),1.,4)
		if (i+s.n)%3==1:continue
		for k in 5:
			for m in [-1,1]:g.rod(Vector3(k*.19-.47,.04,0),Vector3(clampf(k*.19-.47+m*.4,-.47,.47),.9,0),.008,"8b8d88",1.,3)
	s.low(1.35,-1.1,1.4,.07)
	g=s.g(.8,.6)
	for k in 16:g.box(Vector3(sin(k*2.4)*1.5,.02,cos(k*3.1)*.8),Vector3(.15,.01,.05),["cfc9b8","a97a50"][k%2],Vector3(0,k*1.7,0))
	g.solid(Vector3(-.6,.06,0),Vector3(.9,.12,.3),"7f8a88",1.2,Vector3(0,.2,0),4)
	g.solid(Vector3(.9,.09,.3),Vector3(.3,.16,.4),"b7a88f",.5,Vector3(0,.7,0),7)

static func plough_(s):
	weeds(s,[[-2.2,.4],[-1.5,-.8],[-.6,.9],[.5,-1.],[1.3,.8],[2.3,-.4],[0,-.3],[1.9,1.2]])
	var g=s.g(0,0,.1*s.n)
	g.rod(Vector3(-2.3,.5,-.5),Vector3(2.1,.62,.5),.07,s.c("8a4a2f"),1.,6)
	g.rod(Vector3(-2.3,.5,.5),Vector3(2.1,.62,.5),.05,s.c("7b4a30"),1.,6)
	for k in 5:
		var x=k*.85-1.9
		var z=.2*x
		g.rod(Vector3(x,.55,z),Vector3(x+.16,.1,z),.045,P.RUST,1.,5)
		if (k+s.n)%2:g.solid(Vector3(x+.2,.2,z+.1),Vector3(.08,.42,.6),s.c("6f675c"),.5,Vector3(.4,.5,0),5)
		else:P.ring(g,Vector3(x+.2,.27,z+.1),.24,.03,s.c("6f675c"),10,Vector3(1,0,.4).normalized())
	for z in [-.7,.7]:P.wheel(g,Vector3(-2.2,.36,z),.36,.12,P.RUST)
	P.tube(g,[Vector3(2.1,.62,.5),Vector3(2.7,.3,.2),Vector3(2.9,.1,.2)],.05,P.RUST,5)
	for k in [-1,1]:P.tube(g,[Vector3(1.2,.6,.2),Vector3(1.4,1.2,.2+.1*k)],.03,s.c("8a4a2f"),4)
	s.low(0,0,2.4,.6,.1*s.n)
	s.put(["boulder",.6] if s.n%2 else ["stump"],2.5,-1.4)

static func well_(s):
	soil(s,0,.6,3.4,2.8,"4a4436")
	var g=s.g(0,-.4,0.,"cast")
	for j in 3:
		for k in 10:
			var a=k*.628+j*.3
			g.box(Vector3(cos(a)*.86,.14+.26*j,sin(a)*.86),Vector3(.5,.25,.28),s.c(["8d8578","7c7569","a0978a"][(k+j+s.n)%3]),Vector3(0,-a+PI*.5,0))
	g=s.g(0,-.4,0.,"wood")
	g.solid(Vector3(0,.62,0),Vector3(1.44,.02,1.44),"171516",1.,Vector3.ZERO,12)
	for x in [-.95,.95]:g.box(Vector3(x,.9,0),Vector3(.13,1.8,.13),s.c("6b563f"))
	g.rod(Vector3(-1.05,1.45,0),Vector3(1.2,1.45,0),.07,s.c(P.WOOD),1.,7)
	P.tube(g,[Vector3(1.2,1.45,0),Vector3(1.2,1.2,.2),Vector3(1.4,1.2,.2)],.03,P.CAST,4)
	g.rod(Vector3(.1,1.4,0),Vector3(.1,.75,.1),.015,"9a8a68",1.,4)
	for k in 5:g.box(Vector3(k*.44-.9,1.86,-.18),Vector3(.42,.04,.8),s.c("6f5a42"),Vector3(-.45,0,.02*sin(k)))
	s.low(0,-.4,.95,.9)
	g=s.g(.8,1.1,.3)
	g.solid(Vector3(0,.17,0),Vector3(.36,.34,.36),"6f7a7a",1.2,Vector3(0,0,1.3 if s.n%2 else 0.),9)
	s.vessel("water",-1.4,1.,Vector2(.7,.36),func(o):
		o.solid(Vector3(0,.26,0),Vector3(1.4,.5,.7),"7f8a88",1.12,Vector3.ZERO,8)
		o.solid(Vector3(0,.48,0),Vector3(1.4,.03,.7),"3f5a58",1.,Vector3.ZERO,8)
		for x in [-.45,.45]:o.box(Vector3(x,.1,0),Vector3(.1,.2,.76),P.WOOD),.2)

# ---- water's edge ----------------------------------------------------------
static func nets_(s):
	for i in 3:
		var g=s.g(i*2.3-2.3,-.6+.15*sin(i*2.))
		for x in [-1.,1.]:g.rod(Vector3(x,0,0),Vector3(x+.06*sin(i+x),1.7,0),.05,P.WOOD,1.,5)
		g.rod(Vector3(-1.1,1.65,0),Vector3(1.1,1.65,0),.035,P.WOOD,1.,5)
		if (i+s.n)%4==3:continue
		var c=["5f7a70","6a6a4a","4f6a78"][(i+s.n)%3]
		for k in 8:
			var x=k*.28-1.
			g.rod(Vector3(x,1.64,0),Vector3(x+.2*sin(k*2.+i),.25+.2*sin(k*1.3),.22),.012,c,1.,3)
			g.rod(Vector3(x,1.64,0),Vector3(x-.3,.4,.16),.012,c,1.,3)
		for y in [.6,1.,1.35]:P.tube(g,[Vector3(-1.,y,.12),Vector3(0,y-.14,.2),Vector3(1.,y,.12)],.012,c,3)
		for k in 5:g.solid(Vector3(k*.44-.9,.24,.22),Vector3(.15,.12,.15),"b0702c" if k%2 else "b9ae90",.7,Vector3.ZERO,7)
		s.low(i*2.3-2.3,-.55,1.05,.16)
	var g=s.g(-1.4,1.,.4,"soil")
	for k in 7:g.solid(Vector3(sin(k*2.4)*.7,.1+.05*(k%3),cos(k*2.4)*.45),Vector3(.8,.22,.6),["55695f","616146","4a5f68"][(k+s.n)%3],.5,Vector3(.1,k,0),7)
	g=s.g(1.3,1.,.2)
	for k in 6:g.solid(Vector3(k*.34-.8,.13,.1*sin(k*3.)),Vector3(.26,.24,.26),["b0502c","b9ae90"][k%2],.6,Vector3.ZERO,8)
	P.tube(g,[Vector3(-1.,.05,.1),Vector3(0,.05,.3),Vector3(1.2,.05,0)],.02,"9a8a68",4)

static func pots_(s):
	for i in 11:
		var x=(i%4)*.95-1.6+.1*sin(i*3.)
		var up=.46*(i/4)
		if i>=8 and (i+s.n)%2:continue
		var g=s.g(x+.15*(i/4),-.5+.1*sin(i*2.),.08*sin(i*5.))
		var c=["4f6a5a","7a4a34","5b6670"][(i+s.n)%3]
		g.box(Vector3(0,up+.03,0),Vector3(.86,.05,.6),P.CAST)
		for k in 5:P.tube(g,[Vector3(k*.2-.4,up+.04,-.28),Vector3(k*.2-.4,up+.32,-.24),Vector3(k*.2-.4,up+.42,0),Vector3(k*.2-.4,up+.32,.24),Vector3(k*.2-.4,up+.04,.28)],.014,c,3)
		for z in [-.24,0.,.24]:g.rod(Vector3(-.4,up+(.42 if z==0. else .32),z),Vector3(.4,up+(.42 if z==0. else .32),z),.014,c,1.,3)
	s.low(-.1,-.5,2.,.36)
	var g=s.g(1.,1.,.4)
	for k in 3:P.ring(g,Vector3(0,.04+.05*k,0),.44-.05*k,.035,"a08a5a",12)
	g.solid(Vector3(1.,.16,.1),Vector3(.32,.3,.32),"b0502c",.6,Vector3(0,0,.5),9)
	g=s.g(-1.6,1.,.1,"wood")
	box_(g,Vector3.ZERO,Vector3(.9,.36,.6),"8c9a9a",.1,true)
	for k in 6:g.solid(Vector3(.7+.18*k,.03,.2*sin(k*3.)),Vector3(.11,.05,.32),"8f9a98",.3,Vector3(0,k,0),5)

static func buoys_(s):
	for i in 3:
		var g=s.g(i*2.-2.,-.4+.2*sin(i*3.+s.n))
		var c=["9a3c2c","4f6a4a","b08c3a"][(i+s.n)%3]
		var tilt=[.5,-.35,.7][(i+s.n)%3]
		var old=P.turn(g,Vector3(0,.42,0),Vector3(.1,i,tilt))
		g.solid(Vector3.ZERO,Vector3(1.15,.62,1.15),s.c(c),.9,Vector3.ZERO,12)
		g.solid(Vector3(0,-.4,0),Vector3(1.04,.24,1.04),"4a4038",.5,Vector3(PI,0,0),12)
		for k in 4:g.rod(Vector3(cos(k*1.57)*.44,.3,sin(k*1.57)*.44),Vector3(cos(k*1.57)*.12,1.2,sin(k*1.57)*.12),.03,s.c(c).darkened(.2),1.,4)
		g.solid(Vector3(0,1.25,0),Vector3(.28,.2,.28),P.WARN,.7,Vector3.ZERO,7)
		P.flakes(g,Vector3(0,.32,0),Vector2(.8,.8),5,"7b6a50")
		g.frame=old
		s.low(i*2.-2.,-.4+.2*sin(i*3.+s.n),.6,.6)
	var g=s.g(.2,1.2)
	for k in 16:g.rod(Vector3(k*.22-1.8,.05,.2*sin(k*.8)),Vector3(k*.22-1.62,.06,.2*sin(k*.8+.8)),.05 if k%2 else .03,P.RUST,1.,5)
	g=s.g(2.4,1.3,.5)
	g.rod(Vector3(-.5,.1,0),Vector3(.6,.18,0),.06,P.CAST,1.,6)
	P.ring(g,Vector3(-.5,.12,0),.4,.05,P.CAST,8,Vector3.UP,PI*.5,PI*1.5)

static func trestle_(s):
	s.put(["boat",["8a8578","5f7a80","8a5a42"][s.n%3]],-.6,-.4,.05*s.n)
	var g=s.g(1.9,.9,.4)
	g.solid(Vector3(0,.16,0),Vector3(.28,.32,.28),"8c9a9a",1.,Vector3.ZERO,9)
	g.solid(Vector3(0,.33,0),Vector3(.24,.02,.24),["4f6f7a","9a4a3a"][s.n%2],1.,Vector3.ZERO,9)
	g.solid(Vector3(.5,.02,.2),Vector3(.8,.014,.5),["4f6f7a","9a4a3a"][s.n%2],.7,Vector3(0,.4,0),8)
	g=s.g(-1.8,1.1,.1,"wood")
	for k in 3:g.box(Vector3(0,.05+.05*k,.05*k),Vector3(2.2,.05,.2),P.PLANK,Vector3(0,.08*k,0))
	P.ladder(g,Vector3(2.4,.05,-.6),Vector3(2.1,1.15,-1.),.4,5,P.WOOD)
	for k in 8:g.solid(Vector3(.4+sin(k*2.4)*.8,.02,.3+cos(k*2.)*.4),Vector3(.16,.02,.1),"c2a878",.6,Vector3(0,k,0),5)

static func fishboxes_(s):
	soil(s,.4,.7,3.8,2.2,"4c5250")
	for i in 9:
		if i==8 and s.n%2:continue
		var g=s.g((i%3)*1.-1.9+.08*sin(i*5.),-.6+.05*sin(i*3.),.06*sin(i*4.),"wood")
		var up=.3*(i/3)
		var c=["6f8f9a","b7b2a4","a08a3c"][(i+s.n)%3]
		g.box(Vector3(0,up+.03,0),Vector3(.9,.05,.6),c)
		for k in [-1,1]:
			g.box(Vector3(0,up+.15,k*.29),Vector3(.9,.26,.04),c)
			g.box(Vector3(k*.44,up+.15,0),Vector3(.04,.26,.58),Color(c).darkened(.1))
		if i>=6:g.solid(Vector3(0,up+.2,0),Vector3(.78,.12,.5),"a9b5b3",.8)
	s.low(-.9,-.6,1.5,.34)
	s.vessel("cold",1.7,-.5,Vector2(.62,.5),func(g):
		g.box(Vector3(0,.55,0),Vector3(1.2,1.1,.9),"b9c2c0")
		g.box(Vector3(0,1.14,0),Vector3(1.26,.1,.96),"8fa0a4")
		g.box(Vector3(0,.7,.46),Vector3(.7,.4,.02),"5f8a9a")
		for k in 4:g.box(Vector3(k*.2-.3,.2,.46),Vector3(.12,.16,.02),"4b5456"))
	var g=s.g(.6,1.)
	for k in 9:g.solid(Vector3(sin(k*2.4)*1.1,.04,cos(k*2.9)*.5),Vector3(.12,.07,.36),["8f9a98","7a8486"][k%2],.3,Vector3(0,k*1.4,0),6)

# ---- army ------------------------------------------------------------------
static func kitchen_(s):
	var g=s.g(-1.7,-.7)
	g.box(Vector3(0,.55,0),Vector3(2.2,.5,1.),"5d6048")
	for x in [-.7,0.,.7]:
		g.solid(Vector3(x,.9,0),Vector3(.56,.3,.56),"6f7270",1.,Vector3.ZERO,10)
		if int(x*10.+s.n+20)%3:g.solid(Vector3(x,1.07,0),Vector3(.6,.05,.6),P.CHROME,.8,Vector3(0,0,.05),10)
		else:g.solid(Vector3(x,1.05,0),Vector3(.48,.02,.48),"5a4a34",1.,Vector3.ZERO,10)
	for z in [-.62,.62]:P.wheel(g,Vector3(0,.32,z),.32,.12)
	g.rod(Vector3(-1.2,.5,-.3),Vector3(-1.25,1.9,-.3),.08,"3f3d3a",1.,7)
	g.rod(Vector3(1.1,.45,0),Vector3(1.9,.15,0),.05,P.CAST,1.,5)
	s.low(-1.7,-.7,1.15,.6)
	for i in 2:
		g=s.g(1.5+.1*i,-.7+i*1.5,.1*sin(i+s.n),"wood")
		if i and s.n%2:
			g.box(Vector3(0,.42,0),Vector3(2.2,.74,.05),P.PLANK,Vector3(.25,0,0))
			s.low(1.6,.8,1.1,.25)
			continue
		table(g,2.2,.7,"7a7a5a")
		for k in 4:g.box(Vector3(k*.5-.75,.79,.1*sin(k*3.)),Vector3(.34,.03,.26),P.CAST,Vector3(0,.2*sin(k*4.),0))
		s.low(1.5+.1*i,-.7+i*1.5,1.1,.35)
	g=s.g(-1.3,1.2,.3)
	for k in 5:g.solid(Vector3(sin(k*2.)*.7,.05,cos(k*2.)*.4),Vector3(.16,.09,.16),"8f8a7c",.8,Vector3(0,0,.4*k),8)
	for k in 2:g.solid(Vector3(k*.55+.6,.27,.1),Vector3(.5,.54,.34),"8a7f5f",.8,Vector3(0,k,.05),7)
	jerrycan(g,Vector3(-1.1,0,-.1),"5d6048",.4)

static func nest_(s):
	s.b.arena.bags(s.at(0,1.1),s.yaw)
	P.sandbags(s.g(0,0,0.,"wood"),Vector3(-2.7,0,.9),Vector3(-2.7,0,-1.),3,"8a7a58")
	if s.n%3:P.sandbags(s.g(0,0,0.,"wood"),Vector3(2.7,0,.9),Vector3(2.7,0,-.6),2,"857554")
	s.low(-2.7,0,.2,.95)
	if s.n%3:s.low(2.7,.15,.2,.75)
	var g=s.g(.3,.2)
	for k in 3:g.rod(Vector3(0,.72,0),Vector3(cos(k*2.1+.5)*.6,0,sin(k*2.1+.5)*.6),.03,P.IRON,1.,4)
	g.box(Vector3(0,.84,.05),Vector3(.13,.18,.62),P.IRON)
	g.rod(Vector3(0,.86,.3),Vector3(0,.86,1.05),.028,"33302e",1.,6)
	g.box(Vector3(.2,.8,.1),Vector3(.24,.2,.3),"5d6048")
	for k in 16:g.rod(Vector3(-.5-.08*k*absf(sin(k*3.)),.03,-.2+.5*sin(k*2.4)),Vector3(-.42-.08*k*absf(sin(k*3.)),.035,-.16+.5*sin(k*2.4)),.024,"b08c3a",1.,4)
	s.put(["crates"],-1.6,-.9,.2*s.n)
	person(s.g(1.5,-.9,1.2,"wood"),"5d6048",s.n)

static func latrine_(s):
	for i in 3:
		var x=i*1.5-1.5
		var c=s.c(["4f6f7a","5b7a5f"][s.n%2]).darkened(.06*i)
		var g=s.g(x,-.5,.05*sin(i*4.))
		if (i+s.n)%4==2:
			g.box(Vector3(0,.55,.5),Vector3(1.1,1.05,1.9),c)
			g.box(Vector3(0,1.1,.5),Vector3(.9,.03,1.6),c.lightened(.15))
			g.solid(Vector3(.2,.02,1.7),Vector3(1.7,.014,1.),"3f4438",.8,Vector3.ZERO,9)
			s.low(x,0,.55,.95)
			continue
		g.box(Vector3(0,.95,0),Vector3(1.1,1.85,1.1),c)
		g.box(Vector3(0,1.91,0),Vector3(1.16,.1,1.16),"c4c2b6")
		g.box(Vector3(-.04 if i!=1 else -.55,.95,.57 if i!=1 else .95),Vector3(.8,1.6,.04),c.lightened(.12),Vector3(0,0. if i!=1 else -1.2,0))
		if i==1:g.box(Vector3(0,.9,.56),Vector3(.8,1.55,.02),"1f2022")
		for k in 3:g.box(Vector3(.0,1.6+.07*k,.56),Vector3(.5,.03,.03),c.darkened(.3))
		s.low(x,-.5,.56,.56)
	var g=s.g(2.2,.9)
	g.box(Vector3(0,.45,0),Vector3(.44,.9,.34),"8f8a7c")
	g.solid(Vector3(0,1.05,0),Vector3(.3,.34,.24),"6f8f9a",.9)
	for k in 4:g.solid(Vector3(-.7-.4*k,.06,.1*sin(k*3.)),Vector3(.13,.11,.13),"c4bca4",1.,Vector3(PI*.5,k,0),8)

static func ammo_(s):
	for i in 8:
		var g=s.g((i%4)*1.-2.+.06*sin(i*3.),-.7,.05*sin(i*4.+s.n))
		P.crate(g,Vector3(0,.42*(i/4),0),Vector3(.92,.4,.5),["5d6048","686444","4f5540"][(i+s.n)%3])
	s.low(-.5,-.7,1.95,.32)
	var g=s.g(1.4,.6,.3)
	P.crate(g,Vector3.ZERO,Vector3(1.1,.34,.6),"626246")
	g.box(Vector3(0,.36,0),Vector3(1.,.02,.5),"2a2725")
	for k in 4:g.rod(Vector3(-.4,.4,k*.13-.2),Vector3(.38,.4,k*.13-.2),.05,"8a7a3c",.7,7)
	g.box(Vector3(.2,.12,.75),Vector3(1.1,.04,.6),"57573f",Vector3(.1,.2,0))
	s.low(1.4,.6,.6,.36,.3)
	g=s.g(-1.2,.9)
	for k in 6:
		g.solid(Vector3(k*.3-.8,.28,.06*sin(k*3.)),Vector3(.17,.56,.17),"6f6a4a",1.,Vector3.ZERO,9)
		g.solid(Vector3(k*.3-.8,.66,.06*sin(k*3.)),Vector3(.17,.24,.17),"4f5540" if (k+s.n)%4 else "9a4a34",.15,Vector3.ZERO,9)
	s.low(-1.25,.9,.9,.14)
	if s.n%2:s.drum(2.5,-.7)

static func radio_(s):
	var g=s.g(-.6,-.3,.05*s.n,"wood")
	table(g,2.,.8,"6b6a4c")
	g.box(Vector3(-.45,1.,-.05),Vector3(.66,.46,.42),"4f5540")
	for k in 5:g.solid(Vector3(-.68+.12*k,.9+.18*(k%2),.17),Vector3(.07,.05,.07),"b9ae90" if k%2 else "2a2725",1.,Vector3(PI*.5,0,0),7)
	g.box(Vector3(.35,.8,.1),Vector3(.62,.02,.46),"b9ae90",Vector3(0,.2,0))
	g.box(Vector3(.35,.815,.1),Vector3(.3,.01,.03),"9a3c2c",Vector3(0,.7,0))
	P.tube(g,[Vector3(.0,.85,.2),Vector3(.1,.6,.5),Vector3(-.1,.3,.5),Vector3(0,.2,.5)],.014,P.RUBBER,4)
	s.low(-.6,-.3,1.,.42)
	chair(s.g(-.5,.7,2.8,"wood"),"5d6048",s.n%2==0)
	g=s.g(1.7,-.9)
	g.rod(Vector3.ZERO,Vector3(.1,1.95,0),.03,P.CAST,1.,5)
	for k in 3:
		g.rod(Vector3(.08,1.5,0),Vector3(cos(k*2.1)*1.,.02,sin(k*2.1)*1.),.008,P.CAST,1.,3)
		g.rod(Vector3(-.4,1.55+.13*k,0),Vector3(.55,1.55+.13*k,0),.014,P.CHROME,1.,3)
	s.put(["genset"],2.,.7,1.4) if s.n%3==0 else jerrycan(s.g(1.9,.8),Vector3.ZERO,"5d6048",.3)
	P.tube(s.g(),[Vector3(.2,.03,-.2),Vector3(.9,.03,.3),Vector3(1.7,.03,-.8)],.018,P.RUBBER,4)
	paper(s,-1.4,1.3,6)

static func kitrow_(s):
	# Boots, helmets and packs laid out for a roll call nobody answered.
	for i in 6:
		var x=i*1.1-2.75
		var g=s.g(x,.1+.05*sin(i*3.),.06*sin(i*5.+s.n))
		g.box(Vector3(0,.02,.1),Vector3(.8,.03,1.7),["6b6a4c","5d6048"][i%2])
		if (i*5+s.n)%6==5:continue
		g.solid(Vector3(0,.26,-.5),Vector3(.5,.5,.32),["5a5a40","666448"][i%2],.8,Vector3(-.15,0,0),7)
		g.solid(Vector3(0,.56,-.5),Vector3(.34,.2,.36),"4f5540",.5,Vector3.ZERO,9)
		for k in [-1,1]:g.solid(Vector3(k*.1,.12,.75),Vector3(.12,.24,.28),"2f2a28",.7)
		if i%2:g.box(Vector3(.26,.07,.1),Vector3(.09,.08,1.),"3b3a36",Vector3(0,.05,0))
	s.low(0,-.45,3.2,.22)
	var g=s.g(2.9,1.4,.4)
	g.rod(Vector3.ZERO,Vector3(0,1.7,0),.03,P.CAST,1.,5)
	g.box(Vector3(.36,1.4,0),Vector3(.7,.44,.02),"7a3a2c",Vector3(0,.2,-.1))

static func tentdown_(s):
	# A tent that was cut down with people in it.
	var c=["6e7052","7f7a5c","5f6a5a"][s.n%3]
	var g=s.g(0,0,.1*s.n,"wood")
	for i in 7:
		var x=i*.72-2.15
		g.solid(Vector3(x,.16+.16*absf(sin(i*1.7+s.n)),.2*sin(i*2.)),Vector3(1.1,.34+.34*absf(sin(i*1.7+s.n)),2.7-.2*(i%3)),Color(c).darkened(.05*(i%3)),.62,Vector3(.04*sin(i),.1*sin(i*3.),0),9)
	g.rod(Vector3(-2.5,.1,-.7),Vector3(-.6,1.35,-.2),.045,P.CAST,1.,5)
	g.rod(Vector3(2.3,0,.8),Vector3(1.5,1.1,.3),.045,P.CAST,1.,5)
	for k in 6:
		var x=k*1.05-2.6
		var z=1.7 if k%2 else -1.6
		g.rod(Vector3(x,0,z),Vector3(x,.2,z),.03,P.IRON,1.,4)
		P.tube(g,[Vector3(x,.16,z),Vector3(x*.8,.35,z*.6)],.01,"a08a5a",3)
	P.scab(g,Vector3(.3,.62,.3),1.3,.3,"2a2725",s.n,.6)
	P.scab(g,Vector3(-.9,.56,.1),.8,.6,BLOOD,s.n+3)
	s.low(0,0,2.5,1.15,.1*s.n)
	g=s.g(2.4,1.6,.4)
	g.solid(Vector3(0,.1,0),Vector3(.5,.18,1.3),"4f5f6b",.8,Vector3(0,.5,0),8)

# ---- works -----------------------------------------------------------------
static func pipes_(s):
	var g=s.g(-.2,-.5)
	for x in [-2.4,0.,2.4]:
		for z in [-.7,.7]:g.box(Vector3(x,.6,z),Vector3(.12,1.2,.12),s.c("8a6a3a"))
		g.box(Vector3(x,.28,0),Vector3(.14,.12,1.5),s.c("8a6a3a"))
		g.box(Vector3(x,.86,0),Vector3(.12,.1,1.4),s.c("8a6a3a"))
	for i in 9:
		var up=.45 if i<5 else 1.02
		if (i*3+s.n)%8==7:continue
		var z=(i%5)*.27-.52
		g.rod(Vector3(-2.8+.2*sin(i*3.),up,z),Vector3(2.7+.3*sin(i*2.),up,z),.11,s.c(["7a8486","8a5a40","5f6f74"][i%3]),1.,9)
	s.low(-.2,-.5,2.9,.8)
	# Two have rolled off.
	g=s.g(.6,1.3,.12+.1*s.n)
	for k in 2:g.rod(Vector3(-2.2,.12,k*.36),Vector3(2.,.12,k*.36+.1*k),.11,s.c("8a5a40" if k else "7a8486"),1.,9)

static func drums_(s):
	soil(s,.4,.5,4.4,2.6,"3f3a34")
	for i in 7:
		var x=(i%4)*.95-1.9
		var z=-.7+(i/4)*.95
		var g=s.g(x+.05*sin(i*4.),z)
		var c=s.c(["4f6a78","6f7a5a","8a8d86","9a7a3a"][(i+s.n)%4])
		var over=i==6
		var old=P.turn(g,Vector3(0,.42 if over else 0.,0),Vector3(0,.6,PI*.5) if over else Vector3.ZERO)
		g.solid(Vector3(0,.55 if not over else 0.,0),Vector3(.8,1.1,.8),c,1.,Vector3.ZERO,12)
		for k in [-1,0,1]:g.solid(Vector3(0,(.55 if not over else 0.)+k*.36,0),Vector3(.84,.05,.84),c.darkened(.2),1.,Vector3.ZERO,12)
		g.solid(Vector3(.2,1.12 if not over else .56,.1),Vector3(.14,.05,.14),P.IRON,1.,Vector3.ZERO,7)
		g.frame=old
		if over:g.solid(Vector3(-1.,.016,.2),Vector3(1.7,.014,1.1),["35302c","4a5a3a","5a4a2a"][s.n%3],.8,Vector3(0,s.n,0),10)
	s.low(-.5,-.7,1.9,.42)
	s.low(-1.,.25,1.4,.42)
	s.drum(2.2,-.6)
	if s.n%2:s.drum(2.3,.5)

static func reels_(s):
	for i in 3:
		var x=i*2.1-2.1
		var turn=[.1,1.2,-.4][(i+s.n)%3]
		if (i+s.n)%4==3:
			var g=s.g(x,-.2,turn,"wood")
			g.solid(Vector3(0,.09,0),Vector3(1.8,.1,1.8),"98714a",1.,Vector3.ZERO,14)
			g.solid(Vector3(0,.5,0),Vector3(1.1,.76,1.1),"33302f",1.,Vector3.ZERO,12)
			g.solid(Vector3(0,.93,0),Vector3(1.8,.1,1.8),"8a6440",1.,Vector3.ZERO,14)
			s.low(x,-.2,.75,.75)
		else:s.put(["spool"],x,-.2+.3*sin(i*2.),turn)
	var g=s.g(0,1.1)
	P.tube(g,[Vector3(-2.2,.05,-.7),Vector3(-1.4,.05,.1),Vector3(-.3,.05,-.2),Vector3(.8,.05,.3),Vector3(1.6,.05,-.1),Vector3(2.6,.05,.2)],.055,"2b2a2e",6)
	g.rod(Vector3(2.6,.05,.2),Vector3(2.76,.06,.23),.035,"a8623a",1.,6)
	g=s.g(-2.2,1.2,.6)
	g.box(Vector3(0,.15,0),Vector3(.6,.28,.3),"8a3f30")
	P.tube(g,[Vector3(-.2,.3,0),Vector3(-.2,.42,0),Vector3(.2,.42,0),Vector3(.2,.3,0)],.02,P.IRON,4)

static func weld_(s):
	soil(s,.3,.4,3.6,2.4,"37342f")
	var g=s.g(.7,-.4,.1*sin(s.n))
	for x in [-.9,.9]:
		for z in [-.35,.35]:g.rod(Vector3(x,0,z),Vector3(x*.8,.66,z*.6),.035,P.IRON,1.,4)
	g.box(Vector3(-.3,.72,0),Vector3(1.6,.07,1.),"6f6a62")
	g.box(Vector3(1.,.6,.1),Vector3(.9,.07,1.),"7b5a42",Vector3(.05,.1,-.3))
	P.scab(g,Vector3(.5,.765,0),1.,.12,"2a2422",s.n)
	s.low(.7,-.4,1.25,.5,.1*sin(s.n))
	s.vessel("gas",-1.6,-.7,Vector2(.4,.32),func(o):
		o.box(Vector3(0,.1,0),Vector3(.72,.06,.44),"4f6a78")
		bottle(o,Vector3(-.17,.13,0),s.c("8f3d2c"),1.2)
		bottle(o,Vector3(.17,.13,0),s.c("5f7f8a"),1.2)
		P.tube(o,[Vector3(-.36,.12,-.2),Vector3(-.36,1.3,-.28),Vector3(.36,1.3,-.28),Vector3(.36,.12,-.2)],.025,"4f6a78",5)
		for x in [-.42,.42]:P.wheel(o,Vector3(x,.16,-.16),.16,.07))
	g=s.g(-.6,.6)
	P.tube(g,[Vector3(-1.,.9,-1.),Vector3(-.7,.05,-.4),Vector3(.1,.05,.1),Vector3(.9,.05,-.3),Vector3(1.1,.75,-.6)],.022,"8a3f30",4)
	P.tube(g,[Vector3(-.8,.9,-1.),Vector3(-.5,.05,-.3),Vector3(.2,.05,.2),Vector3(1.,.05,-.2),Vector3(1.15,.75,-.6)],.022,"4f6a5a",4)
	g=s.g(1.5,1.,.5)
	g.solid(Vector3(0,.16,0),Vector3(.32,.32,.3),"3b3e40",.7,Vector3(.4,0,0),8)
	g.box(Vector3(0,.2,.15),Vector3(.2,.1,.02),"6f8f7a",Vector3(.4,0,0))
	for k in 5:g.box(Vector3(-1.4+.4*k,.05,.3*sin(k*3.)),Vector3(.3,.05,.14),"6f6a62",Vector3(0,k,0))
	person(s.g(-1.5,1.,1.4,"wood"),"5f6f74",s.n) if s.n%3==1 else null

static func manifold_(s):
	soil(s,.4,.7,4.8,2.4,"41463c")
	var c=["58757a","7a6a3a","8a4a34"][s.n%3]
	s.vessel("water",0,-.4,Vector2(2.4,.42),func(g):
		g.rod(Vector3(-2.7,.55,0),Vector3(2.7,.55,0),.24,c,1.,12)
		for k in 5:
			g.rod(Vector3(k*1.2-2.45,.55,0),Vector3(k*1.2-2.33,.55,0),.34,Color(c).darkened(.25),1.,12)
			if k<4:g.box(Vector3(k*1.2-1.8,.17,0),Vector3(.3,.34,.6),"85806f")
		for k in 3:
			var x=k*1.5-1.5
			g.rod(Vector3(x,.7,0),Vector3(x,1.15,0),.09,P.CAST,1.,7)
			P.ring(g,Vector3(x,1.18,0),.26,.035,"9a3c2c",10)
			for m in 2:g.rod(Vector3(x-.24*cos(m*1.57),1.18,-.24*sin(m*1.57)),Vector3(x+.24*cos(m*1.57),1.18,.24*sin(m*1.57)),.02,"9a3c2c",1.,4)
			g.rod(Vector3(x,.5,.2),Vector3(x,.3,.62),.12,c,1.,9))
	var g=s.g(1.5,1.)
	P.tube(g,[Vector3(0,.3,-.7),Vector3(.1,.08,-.2),Vector3(-.8,.07,.2),Vector3(-2.,.07,0),Vector3(-3.4,.07,.4)],.07,"6b5a40",6)
	g.box(Vector3(.9,.14,.2),Vector3(.62,.26,.3),"8a3f30",Vector3(0,.4,0))

static func spill_(s):
	# A forklift that stopped with its load, and the load that did not.
	var g=s.g(-1.7,-.4,.08*s.n)
	var c=s.c(["a8842c","9a5a2c"][s.n%2])
	g.solid(Vector3(-.2,.62,0),Vector3(1.6,.66,1.05),c,.94)
	g.solid(Vector3(-.85,.85,0),Vector3(.5,.55,1.05),"3b3a38",.85)
	for x in [-.6,.4]:
		for z in [-.44,.44]:g.rod(Vector3(x,.9,z),Vector3(x*.9,1.85,z),.035,P.IRON,1.,5)
	g.box(Vector3(-.1,1.87,0),Vector3(1.15,.06,1.),P.IRON)
	g.box(Vector3(-.2,1.02,0),Vector3(.44,.14,.5),P.RUBBER)
	for z in [-.3,.3]:
		g.box(Vector3(.75,.95,z),Vector3(.1,1.7,.1),P.IRON)
		g.box(Vector3(1.3,.14,z),Vector3(1.1,.05,.13),P.CAST)
	for x in [-.7,.45]:
		for z in [-.55,.55]:
			var old=P.turn(g,Vector3(x,.27,z),Vector3(0,PI*.5,0))
			P.wheel(g,Vector3.ZERO,.27,.16)
			g.frame=old
	s.low(-1.7,-.4,1.15,.6,.08*s.n)
	g=s.g(.9,-.3,.2,"wood")
	for k in 5:g.box(Vector3(0,.13,k*.24-.48),Vector3(1.2,.04,.18),P.PLANK,Vector3(0,0,.04))
	for k in 9:box_(s.g(.9+sin(k*2.4)*1.1,.1+cos(k*2.4)*.95,k*.9,"wood"),Vector3(0,.18 if k<3 else 0.,0),Vector3(.52,.36,.4),["9a7a50","a58658",LINEN][(k+s.n)%3],0.,k%3==1)
	s.low(.9,-.2,.8,.6)
	paper(s,2.2,1.1,5)

static func skip_(s):
	var c=s.c(["b08c3a","4f6a78","7a4636"][s.n%3])
	var g=s.g(-.6,-.4)
	for z in [-.85,.85]:
		g.solid(Vector3(0,.6,z),Vector3(3.2,1.1,.08),c,1.16,Vector3(-.0,0,0),4)
		for k in 4:g.box(Vector3(k*.85-1.27,.6,z*1.06),Vector3(.09,1.05,.07),c.darkened(.2))
	for x in [-1.62,1.62]:g.box(Vector3(x*1.03,.62,0),Vector3(.08,1.1,1.75),c.darkened(.08),Vector3(0,0,-.16*signf(x)))
	g.box(Vector3(0,.12,0),Vector3(3.,.08,1.7),c.darkened(.4))
	for k in 12:g.solid(Vector3(sin(k*2.4)*1.2,.8+.12*(k%4),cos(k*2.9)*.5),Vector3(.8,.3,.5),["8b8679","84584a","7a6447","6f7f7c"][(k+s.n)%4],.6,Vector3(.4*sin(k),k,.3*cos(k)),6)
	for k in 4:g.box(Vector3(k*.6-.9,1.25,.2*sin(k*3.)),Vector3(.12,.08,1.9),"7a6447",Vector3(.4,k*.8,.2))
	s.low(-.6,-.4,1.75,.95)
	g=s.g(1.9,.7,.4,"wood")
	g.solid(Vector3(0,.3,0),Vector3(.95,.36,.6),"4f6a5a",1.25,Vector3(0,0,.12),4)
	P.wheel(g,Vector3(-.68,.2,0),.2,.08)
	for z in [-.26,.26]:g.rod(Vector3(-.5,.24,z),Vector3(1.05,.52,z),.025,P.WOOD,1.,5)
	s.low(1.9,.7,.6,.35,.4)
	for k in 6:s.g(.2+k*.4,1.3+.2*sin(k*3.),k,"wood").box(Vector3(0,.07,0),Vector3(.26,.14,.14),["84584a","8b8679"][k%2])

static func mixer_(s):
	soil(s,-.6,.6,3.6,2.4,"8c877a")
	var g=s.g(-1.7,-.5,.2)
	for z in [-.4,.4]:g.rod(Vector3(-.6,0,z),Vector3(.2,.9,z*.7),.045,P.CAST,1.,5)
	for z in [-.45,.45]:P.wheel(g,Vector3(.5,.25,z),.25,.09)
	g.solid(Vector3(.1,1.,0),Vector3(.95,.95,.95),s.c("a8602c"),.7,Vector3(0,0,-.7),12)
	g.solid(Vector3(.42,1.28,0),Vector3(.62,.06,.62),"3f3a36",1.,Vector3(0,0,-.7),12)
	s.low(-1.7,-.5,.65,.55)
	for i in 3:
		g=s.g(.4+i*1.15,-.8,.04*sin(i*4.),"wood")
		g.box(Vector3(0,.07,0),Vector3(1.05,.12,.9),P.WOOD)
		for k in 9:
			if i==s.n%3 and k>4:continue
			g.box(Vector3((k%3)*.33-.33,.24+.2*(k/3),0),Vector3(.31,.18,.84),["8a5a45","94634c","7d5240"][(k+i)%3])
	s.low(1.55,-.8,1.7,.48)
	g=s.g(.2,1.,.1*s.n,"wood")
	for k in 5:g.solid(Vector3((k%3)*.62-.6,.13+.2*(k/3),(k/3)*.1),Vector3(.62,.22,.42),"a39d8d",.85,Vector3(0,.1*sin(k*3.),0),8)
	s.low(.2,1.,.95,.3,.1*s.n)
	# A wall somebody began and left at the fourth course.
	g=s.g(2.4,1.1,-.3,"wood")
	for k in 12:
		if k>8 and k%2:continue
		g.box(Vector3((k%4)*.42-.6+.2*((k/4)%2),.1+.19*(k/4),0),Vector3(.4,.17,.2),["8a5a45","94634c"][k%2])
	s.low(2.4,1.1,.85,.13,-.3)

# ---- streets ---------------------------------------------------------------
static func cafe_(s):
	for i in 3:
		var x=i*2.2-2.2
		var z=.5*sin(i*2.+s.n)
		var g=s.g(x,z,i*.7,"wood")
		if (i+s.n)%3==2:
			g.rod(Vector3(-.4,.4,0),Vector3(.3,.45,0),.035,P.IRON,1.,5)
			g.solid(Vector3(.4,.45,0),Vector3(.9,.05,.9),"8f9a98",1.,Vector3(0,0,1.4),12)
			chair(s.g(x-.7,z+.8,i,"wood"),s.c(CLOTH[i]),true)
			s.low(x,z,.4,.4)
			continue
		g.rod(Vector3.ZERO,Vector3(0,.72,0),.04,P.IRON,1.,6)
		g.solid(Vector3(0,.03,0),Vector3(.5,.05,.5),P.IRON,.7)
		g.solid(Vector3(0,.74,0),Vector3(.9,.05,.9),"8f9a98",1.,Vector3.ZERO,12)
		for k in 2:g.solid(Vector3(.2*cos(k*2.+i),.81,.2*sin(k*2.+i)),Vector3(.1,.1,.1),"cfc9b8",1.2)
		for k in 3:chair(s.g(x+cos(k*2.1+i)*.85,z+sin(k*2.1+i)*.85,-(k*2.1+i)+PI*.5+PI,"wood"),s.c(CLOTH[(i+s.n)%6]),(k+i+s.n)%5==0)
		s.low(x,z,.42,.42)
	var g=s.g(1.4,-1.7,.1)
	g.box(Vector3(-.0,.5,0),Vector3(.75,1.,.06),"4b3a2e",Vector3(-.2,0,0))
	g.box(Vector3(0,.5,.04),Vector3(.62,.82,.02),"2f3a36",Vector3(-.2,0,0))
	for k in 4:g.box(Vector3(.05*sin(k*3.),.75-.15*k,.08-.03*k),Vector3(.4-.08*(k%2),.03,.01),"c4bca4",Vector3(-.2,0,0))
	for k in 8:s.g(sin(k*2.4)*2.6,cos(k*3.)*1.6,k).box(Vector3(0,.015,0),Vector3(.16,.01,.16),"c4bca4")

static func snacks_(s):
	# A street kitchen on two wheels: its gas is still open.
	var g=s.g(-.5,-.4,.06*s.n)
	var c=s.c(["9a4a34","4f7a78","a08a3c"][s.n%3])
	g.box(Vector3(0,.72,0),Vector3(2.2,.75,1.),c)
	g.box(Vector3(0,1.12,0),Vector3(2.4,.07,1.2),P.CHROME)
	for x in [-1.05,1.05]:g.rod(Vector3(x,1.1,-.4),Vector3(x,1.95,-.4),.03,P.CHROME,1.,4)
	for k in 7:g.box(Vector3(k*.36-1.08,1.92,-.05),Vector3(.35,.04,1.05),c.lightened(.25) if k%2 else c,Vector3(.28,0,0))
	for z in [-.55,.55]:P.ring(g,Vector3(-.4,.4,z),.38,.045,P.RUBBER,12,Vector3.BACK)
	for k in 4:g.solid(Vector3(k*.4-.6,1.22,.2),Vector3(.24,.16,.24),["b0502c","b99a3c","8f8a7c","6f7a4a"][k],.9)
	g.box(Vector3(0,.72,.52),Vector3(1.2,.4,.02),"cfc0a0")
	s.low(-.5,-.4,1.2,.6,.06*s.n)
	s.vessel("gas",1.3,-.7,Vector2(.34,.3),func(o):
		bottle(o,Vector3(-.12,0,0),"8f4a34",.62)
		bottle(o,Vector3(.2,0,.1),"9aa29c",.62))
	for k in 2:
		g=s.g(.4+k*1.2,1.1+.2*k,.3-k*.8,"wood")
		legs(g,.2,.2,.42,P.CAST,.02)
		g.solid(Vector3(0,.44,0),Vector3(.44,.05,.44),["8a3f30","4f6a78"][k],1.,Vector3.ZERO,9)
	for k in 9:s.g(sin(k*2.4)*2.2,.8+cos(k*3.)*.7,k).solid(Vector3(0,.04,0),Vector3(.1,.12,.1),"c9c4b4",1.2,Vector3(1.5,0,0),7)

static func roadworks_(s):
	soil(s,0,.1,5.2,2.2,"4a3f33")
	var g=s.g(0,0,0.,"soil")
	g.box(Vector3(0,.022,0),Vector3(4.6,.03,1.),"231d19")
	for k in 9:P.rock(g,Vector3(k*.55-2.2,0,-1.+.1*sin(k*3.)),Vector3(.7,.42,.55),["6b5a44","5a4c3b","77716a"][k%3],k+s.n)
	s.low(0,-1.,2.5,.3)
	g=s.g(0,0)
	g.rod(Vector3(-2.4,.1,.15),Vector3(1.,.1,.2),.13,"8a5a40",1.,9)
	g.rod(Vector3(1.5,.1,.2),Vector3(2.4,.1,.25),.13,"8a5a40",1.,9)
	for k in 2:g.box(Vector3(-.9+.32*k,.13,0),Vector3(.28,.06,1.7),P.PLANK,Vector3(0,.05*k,0))
	for i in 4:
		if (i+s.n)%5==4:continue
		g=s.g(i*1.5-2.3,1.2+.1*sin(i*3.),.1*sin(i*4.))
		for x in [-.5,.5]:g.box(Vector3(x,.45,0),Vector3(.07,.9,.07),P.CAST)
		for k in 5:g.box(Vector3(k*.25-.5,.78,.04),Vector3(.24,.22,.03),"a8402c" if k%2 else "cfc7ad")
		s.low(i*1.5-2.3,1.2,.55,.08)
	g=s.g(3.,-.3,.3)
	g.rod(Vector3(0,.1,0),Vector3(-.2,1.1,.1),.03,P.WOOD,1.,5)
	g.rod(Vector3(.3,.06,.5),Vector3(-.5,.1,.9),.03,P.WOOD,1.,5)

static func shrine_(s):
	# The names of a street, a photo each, and candles until they ran out.
	var g=s.g(0,-.9,0.,"wood")
	for x in [-1.9,0.,1.9]:g.box(Vector3(x,.85,-.05),Vector3(.1,1.7,.1),P.WOOD)
	g.box(Vector3(0,1.05,0),Vector3(4.,1.15,.05),["6b5a48","5b6a6c"][s.n%2])
	for k in 14:g.box(Vector3((k%7)*.55-1.65,.8+.5*(k/7)+.04*sin(k*3.),.04),Vector3(.3,.36,.015),["cfc7ad","b9b29c","bfae8a"][k%3],Vector3(0,0,.1*sin(k*5.+s.n)))
	for k in 14:
		if k%4:g.box(Vector3((k%7)*.55-1.65,.83+.5*(k/7)+.04*sin(k*3.),.052),Vector3(.18,.18,.01),["5a5048","6f6257"][k%2])
	s.low(0,-.9,2.,.12)
	g=s.g(0,.1)
	for k in 13:
		var x=(k-6)*.34
		g.solid(Vector3(x,.1+.03*sin(k*3.),.18*sin(k*2.4)),Vector3(.11,.2+.1*absf(sin(k*2.)),.11),["d8cfb0","a8402c","c9c2a8"][k%3],.95,Vector3.ZERO,7)
	for k in 9:g.solid(Vector3((k-4)*.5,.12,.62+.12*sin(k*4.)),Vector3(.3,.24,.26),["a04a5a","b99a3c","8a7a90","c9b9a8","7a6a3a"][(k+s.n)%5],.5,Vector3(.4,k,0),6)
	g.solid(Vector3(1.8,.16,.9),Vector3(.28,.3,.24),"8a6a4a",.7)
	g.solid(Vector3(1.8,.38,.9),Vector3(.22,.22,.2),"8a6a4a",.6)
	s.b.arena.fixtures.append(["glow",s.at(0,.1),0.,["ffb45a",.5,2.6]])

static func luggage_(s):
	for i in 12:
		var a=i*2.4+s.n
		var x=sin(a)*(.6+.18*i)-.4
		var z=cos(a)*(.3+.11*i)
		var g=s.g(x,z,a,"wood")
		if i%4==3:P.bag(g,Vector3.ZERO,CLOTH[(i+s.n)%6])
		else:P.suitcase(g,Vector3(0,.0 if i%3 else .2,0),CLOTH[(i*5+s.n)%6],Vector3(1.4 if i%5==2 else 0.,0,0))
	s.low(-.4,0,1.2,.75)
	var g=s.g(2.,.6,.5,"wood")
	g.box(Vector3(0,.05,0),Vector3(.7,.06,.5),"7a3f30",Vector3(0,0,.05))
	g.box(Vector3(0,.25,-.35),Vector3(.7,.06,.5),"7a3f30",Vector3(1.2,0,0))
	for k in 7:g.solid(Vector3(sin(k*2.4)*.8,.05,.5+cos(k*2.4)*.5),Vector3(.42,.06,.34),CLOTH[(k+s.n)%6],.7,Vector3(0,k,0),6)
	s.put(["wheelchair"] if s.n%2 else ["bench"],-2.6,-1.1,.3)
	# Somebody's pram.
	g=s.g(1.6,-1.2,.8+s.n)
	g.solid(Vector3(0,.6,0),Vector3(.45,.34,.85),"3f4a58",1.15)
	g.solid(Vector3(0,.88,-.22),Vector3(.48,.34,.44),"37424f",.6)
	for x in [-.22,.22]:
		for z in [-.3,.34]:P.ring(g,Vector3(x,.16,z),.15,.022,P.RUBBER,9,Vector3.RIGHT)
	P.tube(g,[Vector3(-.2,.7,.4),Vector3(-.2,1.,.72),Vector3(.2,1.,.72),Vector3(.2,.7,.4)],.018,P.CHROME,4)
	s.low(1.6,-1.2,.3,.4)

static func barricade_(s):
	# Whatever the houses gave, pushed together in one night.
	for i in 6:
		var x=i*1.1-2.8
		var g=s.g(x,.15*sin(i*3.+s.n),.3*sin(i*4.+s.n),"wood")
		match (i+s.n)%5:
			0:
				g.box(Vector3(0,.75,0),Vector3(1.05,1.5,.5),"6b4f37",Vector3(0,0,.06))
				for k in 2:g.box(Vector3(k*.5-.25,.78,.26),Vector3(.44,1.3,.03),"7a5a3f",Vector3(0,0,.06))
			1:
				g.box(Vector3(0,.42,0),Vector3(1.2,.84,.62),"8d9693")
				for k in 2:g.solid(Vector3(k*.5-.25,.86,0),Vector3(.3,.04,.3),"2f2c2a",1.,Vector3.ZERO,8)
			2:
				table(g,1.3,.8,"7a5a3f")
				g.box(Vector3(.1,1.05,0),Vector3(1.2,.06,.7),"7a5a3f",Vector3(0,.2,.1))
				g.box(Vector3(0,.35,.1),Vector3(.9,.6,.4),"8a7a5a")
			3:
				for k in 5:box_(g,Vector3((k%2)*.5-.25,.36*(k/2),0),Vector3(.48,.34,.4),"9a7a50",.1*sin(k*3.))
			4:g.box(Vector3(0,.6,0),Vector3(1.1,1.15,.24),LINEN,Vector3(.2,0,.05))
	s.low(0,0,3.1,.42)
	var g=s.g(0,.5)
	for k in 5:g.box(Vector3(k*1.2-2.4,.5,.2),Vector3(.08,1.4,.08),P.PLANK,Vector3(.75,.1*sin(k*3.),0))
	P.tube(g,[Vector3(-3.,.9,-.3),Vector3(-1.5,1.3,-.2),Vector3(0,.95,-.3),Vector3(1.5,1.35,-.2),Vector3(3.,.9,-.3)],.02,P.CAST,4)
	if s.n%2:P.stain(s.g(.6,1.4),Vector3(0,.004,0),Vector2(2.,1.),BLOOD,s.n)

# ---- people on the move ----------------------------------------------------
static func tarp_(s):
	soil(s,0,.3,4.6,3.2,"5c5038")
	var c=["4f6f7a","6e7052","8a6a3a"][s.n%3]
	var g=s.g(0,-.5,0.,"wood")
	for x in [-1.8,1.8]:
		g.rod(Vector3(x,0,-.6),Vector3(x,1.55,-.6),.04,P.WOOD,1.,5)
		g.rod(Vector3(x*1.05,0,1.),Vector3(x,.85,.9),.035,P.WOOD,1.,5)
		P.tube(g,[Vector3(x,1.5,-.6),Vector3(x*1.35,0,-1.4)],.012,"a08a5a",3)
	for k in 6:g.box(Vector3(k*.62-1.55,1.2-.07*sin(k*1.1),.15),Vector3(.63,.03,1.75),Color(c).darkened(.05*(k%3)),Vector3(.42,0,.05*sin(k*2.)))
	for k in 2:
		g=s.g(k*1.5-.8,-.5,.08*k,"wood")
		g.solid(Vector3(0,.1,0),Vector3(.8,.2,1.8),["7a4438","4f5f6b","8c8a7c"][(k+s.n)%3],.8,Vector3.ZERO,8)
		g.solid(Vector3(0,.24,-.7),Vector3(.5,.14,.34),LINEN,.8)
	s.low(-1.8,-1.1,.12,.12)
	s.low(1.8,-1.1,.12,.12)
	g=s.g(1.6,1.3)
	for k in 7:P.rock(g,Vector3(cos(k*.9)*.36,0,sin(k*.9)*.36),Vector3(.24,.2,.2),"77716a",k)
	g.solid(Vector3(0,.04,0),Vector3(.5,.06,.5),"2a2725",.7,Vector3.ZERO,8)
	g.solid(Vector3(0,.24,0),Vector3(.28,.2,.28),"4b4f50",1.05,Vector3.ZERO,9)
	g=s.g(-1.7,1.3,.4,"wood")
	P.bag(g,Vector3.ZERO,CLOTH[s.n%6])
	box_(g,Vector3(.6,0,.1),Vector3(.5,.32,.36),"9a7a50",.3,true)
	jerrycan(g,Vector3(-.5,0,.2),"4f6a78",.6)

static func hearth_(s):
	soil(s,0,0,3.8,3.6,"4a4032")
	var g=s.g(0,0,0.,"soil")
	g.solid(Vector3(0,.03,0),Vector3(1.1,.06,1.1),"242020",.8,Vector3.ZERO,10)
	for k in 9:P.rock(g,Vector3(cos(k*.7)*.62,0,sin(k*.7)*.62),Vector3(.34,.28,.3),["77716a","6a635a"][k%2],k)
	for k in 5:g.rod(Vector3(cos(k*1.26)*.42,.06,sin(k*1.26)*.42),Vector3(-cos(k*1.26)*.05,.34,-sin(k*1.26)*.05),.05,"2f2724",.7,5)
	s.low(0,0,.5,.5)
	for i in 3:
		var a=i*2.1+s.n
		var q=Vector2.from_angle(a)*1.75
		g=s.g(q.x,q.y,-a+PI*.5,"wood")
		if (i+s.n)%3==0:chair(g,CLOTH[(i+s.n)%6],s.n%2==0)
		else:
			g.rod(Vector3(-.75,.2,0),Vector3(.75,.22,0),.2,"6a4c34",.95,8)
			for m in [-1,1]:g.rod(Vector3(m*.75,.21,0),Vector3(m*.77,.21,0),.16,"b08d5f",1.,8)
			s.low(q.x,q.y,.78,.2,-a+PI*.5)
	g=s.g()
	for k in 7:g.solid(Vector3(sin(k*2.4)*1.6,.06,cos(k*2.4)*1.3),Vector3(.13,.13,.13),["8f8a7c","8c4a33"][k%2],1.,Vector3(1.5*(k%2),k,0),8)
	if s.n%2:
		s.b.arena.fixtures.append(["embers",s.p,0.,null])
	else:person(s.g(-1.4,-1.3,.8,"wood"),"4f5f6b",s.n)

static func watercart_(s):
	soil(s,.6,.6,4.2,2.4,"4c4a3c")
	s.vessel("water",-.6,-.4,Vector2(1.4,.62),func(g):
		g.rod(Vector3(-1.3,.95,0),Vector3(1.3,.95,0),.52,s.c(["7f8a70","8a9a9c"][s.n%2]),1.,14)
		for x in [-1.3,1.3]:g.rod(Vector3(x,.95,0),Vector3(x*1.1,.95,0),.52,s.c("6f7a68"),.6,14)
		g.box(Vector3(0,.42,0),Vector3(2.7,.1,.8),P.IRON)
		for z in [-.62,.62]:P.ring(g,Vector3(.1,.36,z),.33,.07,P.RUBBER,12,Vector3.BACK)
		g.rod(Vector3(-1.4,.4,0),Vector3(-2.,.12,0),.05,P.IRON,1.,5)
		P.tube(g,[Vector3(1.45,.6,0),Vector3(1.6,.55,.0),Vector3(1.6,.3,0)],.05,P.CAST,6)
		g.box(Vector3(0,.95,.53),Vector3(.7,.3,.02),"5f8a9a"))
	# Buckets and bottles in the order their owners stood.
	for k in 8:
		var g=s.g(1.4+.16*k,-.3+.27*k,k)
		if k%3==2:jerrycan(g,Vector3.ZERO,["4f6a78","6f7a5a","b7b2a4"][(k+s.n)%3])
		else:g.solid(Vector3(0,.14,0),Vector3(.27,.28,.27),["6f8f9a","8a3f30","8f8a7c","5f7a5a"][(k+s.n)%4],1.2,Vector3(1.4 if (k+s.n)%4==3 else 0.,0,0),9)

# ---- woods and moor --------------------------------------------------------
static func trunk_(s):
	var g=s.g(0,-.2,.05*s.n,"wood")
	var c=s.c(["6a4c34","5f5648"][s.n%2])
	g.rod(Vector3(-3.3,.36,0),Vector3(.4,.36,0),.36,c,.94,10)
	g.rod(Vector3(.75,.34,.12),Vector3(3.2,.27,.3),.33,c,.8,10)
	for x in [-3.32,.42]:g.rod(Vector3(x-.01*signf(x),.36,0),Vector3(x+.02,.36,0),.29,"b08d5f",1.,10)
	for k in 5:g.rod(Vector3(k*1.1-2.6,.6,0),Vector3(k*1.1-2.4,1.05+.2*sin(k*3.),.3*sin(k*2.)),.05,c.darkened(.1),.4,5)
	s.low(-1.45,-.2,1.9,.34)
	s.low(2.,0,1.25,.3)
	g=s.g(0,-.2,0.,"soil")
	for k in 6:g.solid(Vector3(k*.9-2.6,.62+.06*sin(k),.1),Vector3(.5,.1,.4),"6f7a3f",.5,Vector3(0,k,0),7)
	for k in 5:g.solid(Vector3(-.4+.2*k,.06,.75+.12*sin(k*3.)),Vector3(.34,.03,.2),"b99a62",.6,Vector3(0,k,0),6)
	g=s.g(.6,1.,.3)
	g.box(Vector3(0,.17,0),Vector3(.5,.26,.24),"b0602c")
	g.box(Vector3(.6,.14,0),Vector3(.8,.12,.03),P.CAST)
	P.tube(g,[Vector3(-.2,.3,.1),Vector3(0,.42,.1),Vector3(.2,.3,.1)],.02,P.RUBBER,4)
	weeds(s,[[-2.8,.8],[-1.2,1.],[2.2,1.2],[2.9,-.8],[-2.2,-1.]])

static func carcass_(s):
	soil(s,0,0,3.,2.2,"4a2f24")
	var g=s.g(0,0,s.n*.8,"wood")
	for k in 7:P.ring(g,Vector3(0,.1,k*.18-.55),.4-.03*absf(k-3.),.025,P.BONE,8,Vector3.BACK,.15,PI-.15)
	P.tube(g,[Vector3(0,.12,-1.),Vector3(.05,.16,0),Vector3(0,.12,.9)],.05,"b9ab84",5)
	g.solid(Vector3(.1,.15,-1.25),Vector3(.24,.26,.5),P.BONE,.6)
	for k in [-1,1]:P.tube(g,[Vector3(.1+k*.08,.26,-1.2),Vector3(.1+k*.3,.5,-1.15),Vector3(.1+k*.36,.75,-1.3)],.02,"9a8a68",4)
	g.solid(Vector3(.25,.07,.35),Vector3(.7,.12,.8),"5b4636",.6,Vector3.ZERO,8)
	for k in 4:g.rod(Vector3(-.3+.2*k,.05,.9),Vector3(-.5+.35*k,.06,1.4),.03,P.BONE,.8,5)
	for k in 6:
		g=s.g(cos(k*1.05)*1.7,sin(k*1.05)*1.4,k,"soil")
		g.solid(Vector3(0,.014,0),Vector3(.18,.014,.24),"3a2a20",.8,Vector3.ZERO,6)
	s.put(["boulder",.8],2.,-1.1)
	s.put(["snag"],-2.1,-1.2) if s.n%2 else null
	s.b.arena.fixtures.append(["bodies",s.p,0.,null])

static func survey_(s):
	for i in 5:
		var g=s.g(i*1.3-2.6,-1.4+.2*sin(i*2.),0.,"wood")
		g.box(Vector3(0,.35,0),Vector3(.06,.7,.06),P.PLANK,Vector3(0,0,.1*sin(i*4.)))
		g.box(Vector3(.12,.62,0),Vector3(.24,.12,.01),"b0502c",Vector3(0,.3,0))
		if i<4:P.tube(g,[Vector3(0,.5,0),Vector3(.65,.42,.1),Vector3(1.3,.5,.2*sin((i+1)*2.)-.2*sin(i*2.))],.008,"cfc7ad",3)
	var g=s.g(-1.,.3)
	var down=s.n%2==0
	if not down:
		for k in 3:g.rod(Vector3(0,1.25,0),Vector3(cos(k*2.1)*.6,0,sin(k*2.1)*.6),.03,"b08c3a",1.,5)
		g.box(Vector3(0,1.38,0),Vector3(.24,.28,.24),"5b7a70")
		g.rod(Vector3(0,1.4,-.16),Vector3(0,1.4,.24),.06,P.IRON,1.,7)
	else:
		for k in 3:g.rod(Vector3(-.6,.1+.08*k,.1*k),Vector3(.7,.05,.3*k-.3),.03,"b08c3a",1.,5)
		g.box(Vector3(-.75,.14,0),Vector3(.28,.24,.24),"5b7a70",Vector3(0,.4,.2))
	g=s.g(1.4,.4,.2,"wood")
	table(g,1.5,.8,"8a7a5a")
	g.box(Vector3(0,.78,0),Vector3(1.,.012,.6),"b9b29c",Vector3(0,.1,0))
	P.tube(g,[Vector3(-.3,.79,.1),Vector3(0,.79,-.1),Vector3(.3,.79,.12)],.01,"4f7f96",3)
	for k in 2:g.rod(Vector3(-.5,.82,.2-.4*k),Vector3(.2,.82,.25-.4*k),.04,"c4bca4",1.,7)
	s.low(1.4,.4,.75,.4,.2)
	paper(s,.6,1.5,4)

static func drone_(s):
	soil(s,.4,0,4.,2.4,"3f372c")
	var g=s.g(0,0,.4+s.n)
	g.solid(Vector3(0,.3,0),Vector3(.5,.4,2.3),"8a8f8c",.7,Vector3(.12,0,.1),9)
	g.solid(Vector3(0,.4,1.15),Vector3(.44,.36,.5),"3b4042",.5,Vector3.ZERO,9)
	g.box(Vector3(-1.35,.34,.1),Vector3(2.1,.06,.5),"7f8583",Vector3(0,.1,.12))
	g.box(Vector3(1.6,.05,.7),Vector3(1.7,.06,.5),"7f8583",Vector3(0,.7,.02))
	for k in [-1,1]:g.box(Vector3(k*.35,.62,-1.05),Vector3(.05,.55,.4),"7f8583",Vector3(0,0,-k*.5))
	for k in 3:g.box(Vector3(cos(k*2.1)*.3,.42+sin(k*2.1)*.3,-1.3),Vector3(.5,.03,.08),P.IRON,Vector3(0,0,k*2.1))
	s.low(0,0,.45,1.2,.4+s.n)
	for k in 8:P.rock(s.g(0,0,0.,"soil"),Vector3(-2.2+.35*k,0,1.2+.16*sin(k*3.)),Vector3(.5,.26,.4),"5a4a36",k)
	g=s.g(1.7,-1.2,.3)
	g.box(Vector3(0,.1,0),Vector3(.5,.16,.4),"3b4042")
	for k in 3:g.rod(Vector3(k*.14-.14,.1,.2),Vector3(k*.2-.2,.02,.6),.012,["9a3c2c","b99a3c","4f6a78"][k],1.,3)

static func camp_(s):
	soil(s,.6,.8,3.8,2.,"5a4e38")
	var c=["7a5a34","4f6a5a","6a5a78"][s.n%3]
	var g=s.g(-1.1,-.4,.1*sin(s.n),"wood")
	# A ridge tent, open towards the fire, its back torn.
	for k in 5:
		for m in [-1,1]:
			if m>0 and (k+s.n)%5==0:continue
			g.box(Vector3(m*.52,.62,k*.44-.88),Vector3(.04,1.55,.45),Color(c).darkened(.05*(k%3)),Vector3(0,0,m*.72))
	for z in [-1.1,1.1]:
		for m in [-1,1]:g.rod(Vector3(m*1.05,0,z),Vector3(0,1.22,z),.025,P.CAST,1.,4)
	g.box(Vector3(0,.05,0),Vector3(1.7,.06,2.),"3f4a4c")
	g.solid(Vector3(-.2,.14,.1),Vector3(.62,.16,1.6),CLOTH[(s.n+1)%6],.8,Vector3.ZERO,8)
	s.low(-1.1,-.4,1.,1.05,.1*sin(s.n))
	g=s.g(1.3,.6)
	for k in 7:P.rock(g,Vector3(cos(k*.9)*.42,0,sin(k*.9)*.42),Vector3(.26,.22,.22),"77716a",k)
	g.solid(Vector3(0,.04,0),Vector3(.6,.06,.6),"2a2725",.7,Vector3.ZERO,8)
	for k in 3:g.rod(Vector3(cos(k*2.1)*.5,0,sin(k*2.1)*.5),Vector3(0,1.1,0),.02,P.WOOD,1.,4)
	g.rod(Vector3(0,1.1,0),Vector3(0,.55,0),.01,P.IRON,1.,3)
	g.solid(Vector3(0,.42,0),Vector3(.34,.26,.34),"3b3a38",1.05,Vector3.ZERO,9)
	s.put(["stump"],2.4,1.2)
	P.bag(s.g(2.3,-.5,.4,"wood"),Vector3.ZERO,CLOTH[s.n%6])

# ---- laboratories ----------------------------------------------------------
static func decon_(s):
	var g=s.g(0,-.2,0.,"cast")
	g.box(Vector3(0,.04,0),Vector3(5.2,.07,2.3),"8f938e")
	g=s.g(0,-.2)
	for k in 9:g.box(Vector3(k*.55-2.2,.085,0),Vector3(.07,.02,2.1),"565c5c")
	for x in [-1.5,.3]:
		P.tube(g,[Vector3(x,0,-1.05),Vector3(x,1.8,-1.05),Vector3(x,1.95,0),Vector3(x,1.8,1.05),Vector3(x,0,1.05)],.04,"b08c3a",6)
		for k in 3:g.solid(Vector3(x,1.82,k*.6-.6),Vector3(.16,.1,.16),P.CHROME,.5,Vector3(PI,0,0),7)
		for z in [-1.05,1.05]:s.low(x,z-.2,.1,.1)
	g.box(Vector3(-.6,1.,-1.08),Vector3(1.7,1.5,.03),"8fa6a6",Vector3(.05,0,.03))
	s.vessel("water",2.1,-.8,Vector2(.55,.55),func(o):
		o.solid(Vector3(0,.62,0),Vector3(1.1,1.2,1.1),"b7bfbb",1.,Vector3.ZERO,12)
		o.solid(Vector3(0,1.28,0),Vector3(1.1,.16,1.1),"8f9a98",.5,Vector3.ZERO,12)
		for y in [.3,.95]:P.ring(o,Vector3(0,y,0),.57,.03,P.CAST,12)
		P.tube(o,[Vector3(-.5,.2,0),Vector3(-.9,.1,.3),Vector3(-1.5,.1,.2)],.05,P.RUBBER,5))
	for k in 5:
		g=s.g(k*.8-2.2,1.5+.15*sin(k*3.),k,"wood")
		if (k+s.n)%3:g.solid(Vector3(0,.09,0),Vector3(.6,.16,.8),["b99a3c","b0aa98"][k%2],.6,Vector3(0,k,0),7)
		else:
			for m in 2:g.solid(Vector3(m*.18-.09,.14,0),Vector3(.13,.28,.3),"2f3a34",.75)

static func dewars_(s):
	soil(s,.6,.6,3.6,2.2,"6b7270")
	for i in 3:
		var x=i*1.05-1.9
		var g=s.g(x,-.6+.1*sin(i*3.))
		var over=(i+s.n)%4==3
		var old=P.turn(g,Vector3(0,.4 if over else 0.,0),Vector3(1.5,0,0) if over else Vector3.ZERO)
		g.solid(Vector3(0,.52,0),Vector3(.78,.95,.78),["b7bfbb","9aa7a6"][i%2],1.,Vector3.ZERO,12)
		g.solid(Vector3(0,1.1,0),Vector3(.78,.22,.78),"8f9a98",.42,Vector3.ZERO,12)
		g.solid(Vector3(0,1.27,0),Vector3(.26,.16,.26),"4f7f96",1.,Vector3.ZERO,9)
		g.frame=old
		for k in 4:P.wheel(g,Vector3(cos(k*1.57)*.3,.05,sin(k*1.57)*.3),.06,.05)
		s.low(x,-.6,.4,.4)
	s.vessel("cold",1.6,-.6,Vector2(.7,.5),func(g):
		g.solid(Vector3(0,.62,0),Vector3(1.3,1.1,.95),"c0c8c6",.98)
		g.box(Vector3(0,1.2,0),Vector3(1.2,.08,.86),"5f7f8a")
		g.box(Vector3(.3,.8,.49),Vector3(.44,.34,.02),"2f3a3e")
		for k in 3:g.rod(Vector3(-.5+.16*k,.3,.5),Vector3(-.5+.16*k,.9,.5),.03,P.CHROME,1.,5)
		g.solid(Vector3(-.2,.03,.8),Vector3(1.2,.04,.6),"cfdcdc",.6,Vector3.ZERO,8))
	var g=s.g(-.3,.9)
	for k in 9:g.solid(Vector3(sin(k*2.4)*1.1,.05,cos(k*3.)*.4),Vector3(.05,.16,.05),["8fb0b0","b06a5a"][k%2],1.,Vector3(1.5,k,0),6)
	g.box(Vector3(1.3,.1,.1),Vector3(.5,.18,.36),"8f9a98",Vector3(0,.4,0))

static func cages_(s):
	for i in 6:
		var x=(i%3)*1.5-1.5
		var up=.86*(i/3)
		if i>=3 and (i+s.n)%3==0:continue
		var g=s.g(x+.05*sin(i*3.),-.6,.04*sin(i*4.))
		g.box(Vector3(0,up+.04,0),Vector3(1.36,.07,.95),P.CAST)
		g.box(Vector3(0,up+.82,0),Vector3(1.36,.05,.95),P.CAST)
		var burst=(i+s.n)%2==0
		for k in 8:
			var bx=k*.19-.66
			if burst and k in [3,4,5]:g.rod(Vector3(bx,up+.06,.46),Vector3(bx+.2*(k-4),up+.4,.85),.016,P.CHROME,1.,4)
			else:g.rod(Vector3(bx,up+.06,.46),Vector3(bx,up+.82,.46),.016,P.CHROME,1.,4)
			g.rod(Vector3(bx,up+.06,-.46),Vector3(bx,up+.82,-.46),.016,P.CHROME,1.,4)
		g.solid(Vector3(.2,up+.1,0),Vector3(.8,.08,.6),"a08a50",.6)
		if not burst:g.solid(Vector3(-.2,up+.2,.05),Vector3(.34,.24,.5),["6b5a48","8f8a80"][i%2],.6,Vector3(0,i,0),7)
	s.low(0,-.6,2.25,.5)
	var g=s.g(.4,.9)
	for k in 10:g.solid(Vector3(k*.34-1.6,.014,.25*sin(k*2.)),Vector3(.12,.014,.16),BLOOD if k<5 else "4a3a2c",.8,Vector3(0,k,0),6)
	g=s.g(-1.8,1.2,.4)
	g.solid(Vector3(0,.1,0),Vector3(.44,.18,.44),P.CHROME,1.2,Vector3.ZERO,9)
	g.rod(Vector3(.6,.05,.1),Vector3(1.9,.08,-.2),.022,P.CAST,1.,5)
	P.ring(g,Vector3(2.05,.08,-.23),.16,.012,"9a3c2c",9)

static func sensors_(s):
	for i in 4:
		var a=i*1.57+s.n
		var q=Vector2.from_angle(a)*1.7
		var g=s.g(q.x,q.y,-a)
		var down=(i+s.n)%4==0
		for k in 3:g.rod(Vector3(0,1.1 if not down else .1,0),Vector3(cos(k*2.1)*.42,0,sin(k*2.1)*.42+(.8 if down else 0.)),.022,P.CAST,1.,4)
		g.box(Vector3(0,1.24 if not down else .14,0),Vector3(.3,.24,.36),"b7bfbb",Vector3(.1,0,0))
		g.solid(Vector3(0,1.24 if not down else .14,.2),Vector3(.18,.06,.18),"2f3a3e",.8,Vector3(PI*.5,0,0),9)
		P.tube(g,[Vector3(0,1.05 if not down else .1,0),Vector3(-.5,.04,.2),Vector3(-1.2,.04,-.1)],.016,"2b2a2e",4)
	s.low(0,0,.45,.35)
	var g=s.g(0,0,.3)
	g.box(Vector3(0,.3,0),Vector3(.9,.6,.6),"5f6a6c")
	g.box(Vector3(0,.62,-.05),Vector3(.8,.05,.5),"3b4042",Vector3(-.2,0,0))
	for k in 4:g.box(Vector3(k*.18-.27,.4,.31),Vector3(.1,.1,.02),["9a3c2c","5f8a5a","b99a3c","b7bfbb"][k])
	P.stain(s.g(1.,1.8),Vector3(0,.004,0),Vector2(1.4,1.),"4f4a40",s.n)

# ---- wine, stone, ore ------------------------------------------------------
static func press_(s):
	soil(s,.2,.4,3.6,3.,"5a3a38")
	var g=s.g(-.6,-.4,0.,"wood")
	g.solid(Vector3(0,.16,0),Vector3(2.,.3,2.),"7c7569",1.,Vector3.ZERO,14)
	for k in 16:g.box(Vector3(cos(k*.3927)*.66,.75,sin(k*.3927)*.66),Vector3(.2,.86,.05),["7a5a3f","6b4f37"][k%2],Vector3(0,-k*.3927+PI*.5,0))
	for y in [.48,1.02]:P.ring(g,Vector3(0,y,0),.71,.03,P.IRON,16)
	g.solid(Vector3(0,1.1,0),Vector3(1.24,.1,1.24),"8a6440",1.,Vector3.ZERO,12)
	g.rod(Vector3(0,.3,0),Vector3(0,1.75,0),.06,P.CAST,1.,8)
	g.rod(Vector3(-.95,1.5,.2),Vector3(1.05,1.5,-.2),.045,P.WOOD,1.,6)
	s.low(-.6,-.4,.95,.95)
	g=s.g(1.2,.5)
	g.solid(Vector3(0,.22,0),Vector3(.8,.44,.8),"7a5a3f",1.15,Vector3.ZERO,12)
	g.solid(Vector3(0,.43,0),Vector3(.8,.02,.8),"3a1f2a",1.,Vector3.ZERO,12)
	s.low(1.2,.5,.42,.42)
	for i in 3:
		g=s.g(1.7+.1*i,-1.3+.1*i,i*.5,"wood")
		box_(g,Vector3(0,.3*i,0),Vector3(.7,.28,.46),"8a6b4c",0.,i==2)
		if i==2:
			for k in 6:g.solid(Vector3(sin(k*2.4)*.22,.92,cos(k*2.4)*.13),Vector3(.18,.14,.16),"43283a",.6,Vector3.ZERO,6)
	s.low(1.8,-1.2,.4,.3)
	for k in 9:s.g(sin(k*2.4)*2.,1.+cos(k*2.9)*.7,k).solid(Vector3(0,.03,0),Vector3(.13,.06,.1),"43283a",.6,Vector3.ZERO,6)

static func barrels_(s):
	for i in 6:
		var x=(i%3)*1.25-1.5
		var over=i==5
		var row=i/3
		if i==4 and s.n%2:continue
		var g=s.g(x+(.62 if row else 0.),-.5 if not over else .9,.1*sin(i*3.)+(.8 if over else 0.),"wood")
		var up=.44+row*.78 if not over else .44
		var old=P.turn(g,Vector3(0,up,0),Vector3(PI*.5,0,0))
		g.loft([[-.55,.66,.66,0],[-.28,.82,.82,0],[0,.88,.88,0],[.28,.82,.82,0],[.55,.66,.66,0]],s.c(["7a5a3f","6b4f37","84623f"][(i+s.n)%3]),12)
		for y in [-.42,-.16,.16,.42]:P.ring(g,Vector3(0,y,0),.35+.09*(1.-absf(y)*1.6)+.03,.025,P.IRON,12)
		g.frame=old
	s.low(-.3,-.5,1.9,.55)
	s.low(1.6,.9,.55,.5)
	var g=s.g(2.,1.)
	g.solid(Vector3(0,.016,.3),Vector3(2.2,.014,1.2),"4a2430",.8,Vector3(0,s.n,0),11)
	g=s.g(-1.7,1.,.3)
	for k in 5:g.solid(Vector3(k*.24-.5,.15,.08*sin(k*4.)),Vector3(.11,.3,.11),["3f5a3f","5a4a2a"][k%2],.6,Vector3(0,0,1.4 if k==3 else 0.),8)

static func longtable_(s):
	# The table was laid for everybody. The chairs tell when they ran.
	for i in 3:
		var g=s.g(i*1.9-1.9,-.1,.03*sin(i*4.),"wood")
		table(g,1.9,.95,"8a6b4c")
		g.box(Vector3(0,.775,0),Vector3(1.9,.012,.6),"b7ae98",Vector3(0,.02,0))
		for k in 4:
			g.solid(Vector3(k*.45-.68,.8,.28 if k%2 else -.28),Vector3(.24,.025,.24),"c9c4b4",.8,Vector3.ZERO,9)
			g.solid(Vector3(k*.45-.5,.86,.16 if k%2 else -.16),Vector3(.08,.15,.08),"7f9a90",1.2,Vector3.ZERO,7)
		g.solid(Vector3(.1,.9,0),Vector3(.1,.28,.1),"3f5a3f",.5,Vector3.ZERO,7)
	s.low(0,-.1,2.85,.5)
	for i in 8:
		var z=1.05 if i%2 else -1.2
		if (i*3+s.n)%7==6:continue
		chair(s.g((i/2)*1.4-2.1+.1*sin(i*3.),z+.2*sin(i*2.+s.n),(PI if i%2 else 0.)+.4*sin(i*5.+s.n),"wood"),["8a6b4c","6f7f62"][s.n%2],(i+s.n)%3==0)

static func orecart_(s):
	var g=s.g(0,-.2,0.,"wood")
	for k in 9:g.box(Vector3(k*.75-3.,.04,0),Vector3(.2,.08,1.5),"5f4a39",Vector3(0,.05*sin(k*4.),0))
	g=s.g(0,-.2)
	for z in [-.45,.45]:g.box(Vector3(-.2,.13,z),Vector3(6.,.1,.06),P.RUST)
	var tip=s.n%2==0
	var old=P.turn(g,Vector3(-.6,.12 if not tip else .3,0),Vector3(.0 if not tip else 1.1,0,0))
	g.solid(Vector3(0,.62,0),Vector3(1.5,.75,.9),s.c("6f5a48"),1.25,Vector3.ZERO,4)
	g.box(Vector3(0,.99,0),Vector3(1.7,.04,1.),"2f2926")
	for x in [-.5,.5]:
		for z in [-.45,.45]:g.rod(Vector3(x,.2,z-.04),Vector3(x,.2,z+.04),.19,P.CAST,1.,10)
	for x in [-.72,.72]:g.box(Vector3(x,.62,0),Vector3(.07,.8,1.14),s.c("5a483a"))
	g.frame=old
	s.low(-.6,-.2,.9,.62)
	g=s.g(-.6,.9 if tip else -.2,0.,"soil")
	for k in 11:P.rock(g,Vector3(sin(k*2.4)*.8,0. if tip else 1.05,cos(k*2.4)*.45*(1. if tip else .6)),Vector3(.44,.32,.36),["7a6a58","8a7a4a","5f5a55"][k%3],k)
	g=s.g(2.,.9,.4)
	g.rod(Vector3(-.5,.05,0),Vector3(.5,.09,0),.025,P.WOOD,1.,5)
	P.tube(g,[Vector3(.45,.1,-.35),Vector3(.5,.13,0),Vector3(.45,.1,.35)],.035,P.CAST,5)
	g.solid(Vector3(-.9,.1,.1),Vector3(.32,.2,.36),"b08c3a",.6,Vector3.ZERO,9)

static func cores_(s):
	for i in 3:
		var g=s.g(i*1.9-1.9,-.4,.04*sin(i*5.+s.n),"wood")
		legs(g,.78,.4,.62,P.WOOD,.04)
		for j in 5:
			var z=j*.19-.38
			g.box(Vector3(0,.66,z-.095),Vector3(1.75,.09,.025),P.PLANK)
			for k in 4:
				if (k*3+j+i+s.n)%8==7:continue
				g.rod(Vector3(k*.42-.82,.7,z),Vector3(k*.42-.45,.7,z),.065,["8a8378","9a7a5a","6f6a68","a08a6a"][(k+j*2+i)%4],1.,7)
		g.box(Vector3(0,.63,0),Vector3(1.8,.04,1.),P.WOOD)
		s.low(i*1.9-1.9,-.4,.9,.5)
	var g=s.g(-1.2,1.,.3)
	for k in 7:g.rod(Vector3(k*.4-1.,.06,.2*sin(k*3.)),Vector3(k*.4-.7,.06,.2*sin(k*3.)+.1),.06,["8a8378","9a7a5a"][k%2],1.,7)
	g=s.g(1.8,1.,.5)
	g.box(Vector3(0,.18,0),Vector3(.7,.34,.4),"8a3f30")
	g.rod(Vector3(-.9,.06,.3),Vector3(.2,.08,.6),.03,P.WOOD,1.,5)

static func compressor_(s):
	soil(s,.4,.6,4.,2.2,"57503f")
	var g=s.g(-1.2,-.4,.06*s.n)
	var c=s.c(["a8842c","6f7f86","8a4a34"][s.n%3])
	g.solid(Vector3(0,.85,0),Vector3(2.2,.95,1.15),c,.92)
	for k in 6:g.box(Vector3(k*.26-.9,.85,.58),Vector3(.18,.5,.03),"33302e")
	g.rod(Vector3(-.7,1.3,-.2),Vector3(-.7,1.7,-.2),.07,"3f3d3a",1.,7)
	for z in [-.6,.6]:P.ring(g,Vector3(.1,.3,z),.27,.07,P.RUBBER,12,Vector3.BACK)
	g.rod(Vector3(1.1,.4,0),Vector3(2.,.12,0),.05,P.IRON,1.,5)
	s.low(-1.2,-.4,1.15,.65,.06*s.n)
	g=s.g(.6,.7)
	P.tube(g,[Vector3(-1.,.6,-.5),Vector3(-.5,.05,-.2),Vector3(.4,.05,.3),Vector3(1.1,.05,-.1),Vector3(1.5,.1,-.4)],.045,"8a3f30",6)
	g.box(Vector3(1.6,.3,-.6),Vector3(.2,.62,.2),P.CAST,Vector3(0,0,.4))
	g.rod(Vector3(1.75,0,-.65),Vector3(1.9,-.0,-.7),.04,P.IRON,1.,5)
	g.rod(Vector3(1.35,.55,-.6),Vector3(1.75,.75,-.6),.03,P.IRON,1.,5)
	for k in 7:P.rock(s.g(2.1,-.9,0.,"soil"),Vector3(sin(k*2.4)*.6,0,cos(k*2.4)*.4),Vector3(.55,.4,.46),["8a8378","77705f"][k%2],k)
	s.low(2.1,-.9,.65,.45)
	s.drum(-2.8,-.6)

# ---- what has moved in since ------------------------------------------------
static func nestling_(s):
	soil(s,0,0,4.4,3.8,"4f3a34")
	var g=s.g(0,0,0.,"wood")
	for k in 9:
		var a=k*2.4+s.n
		var q=Vector3(cos(a)*(.35+.13*k),0,sin(a)*(.3+.1*k))
		var h=.5+.5*absf(sin(k*1.7+s.n))
		if (k+s.n)%4==0:
			for m in 5:g.solid(q+Vector3(cos(m*1.26)*.3,.2,sin(m*1.26)*.3),Vector3(.24,.5,.1),"8a6a5a",.3,Vector3(sin(m*1.26)*.6,-m*1.26,-cos(m*1.26)*.6),6)
			g.solid(q+Vector3(0,.03,0),Vector3(.8,.05,.7),"6a7a3a",.7,Vector3.ZERO,9)
		else:
			g.solid(q+Vector3(0,h*.42,0),Vector3(.6,h*.85,.6),["8f6f60","7a5a50","9a7f6a"][k%3],.55,Vector3(.1*sin(k),k,0),9)
			g.solid(q+Vector3(0,h*.86,0),Vector3(.3,.12,.3),"a8984a",.6,Vector3.ZERO,7)
	s.low(0,0,.95,.8)
	for k in 7:
		var a=k*.9+.4
		P.tube(g,[Vector3(cos(a)*.7,.1,sin(a)*.6),Vector3(cos(a+.2)*1.5,.07,sin(a+.2)*1.2),Vector3(cos(a+.1)*2.4,.03,sin(a+.1)*1.8)],.05,"6b4a42",5)
	g=s.g(1.8,1.,.5+s.n)
	g.solid(Vector3(0,.07,0),Vector3(.2,.12,.3),"3b3230",.7)
	g.box(Vector3(-.4,.05,.2),Vector3(.34,.06,.26),"5b6670")

static func dragged_(s):
	# Chairs, a bicycle, a door: carried here and stuck together for the brood.
	for k in 9:
		var g=s.g(sin(k*2.4)*1.2,cos(k*2.4)*.6-.2,k*1.3+s.n,"wood")
		match k%4:
			0:chair(g,CLOTH[(k+s.n)%6],true)
			1:g.box(Vector3(0,.45,0),Vector3(.9,.06,1.8),"8a6b4c",Vector3(.5,0,.3))
			2:g.solid(Vector3(0,.4,0),Vector3(.8,.7,.5),"7a5a50",.6,Vector3(.2,0,.3),7)
			3:
				P.ring(g,Vector3(0,.4,0),.34,.03,P.RUBBER,12,Vector3(1,.4,0).normalized())
				g.rod(Vector3(0,.4,0),Vector3(.1,.6,.9),.03,"8a3f30",1.,5)
	var g=s.g(0,-.2,0.,"wood")
	for k in 9:
		var a=k*.7
		P.tube(g,[Vector3(cos(a)*1.7,.04,sin(a)*1.1),Vector3(cos(a+.3)*1.,.75+.2*sin(k*3.),sin(a+.3)*.6),Vector3(cos(a+2.4)*1.1,.3,sin(a+2.4)*.8)],.045,"8f6f60",5)
	s.low(0,-.2,1.6,.95)
	g=s.g(2.6,.8,.3,"soil")
	for k in 6:g.box(Vector3(-k*.5,.014,.1*sin(k*2.)),Vector3(.5,.012,.3),"4a3a30",Vector3(0,.2*sin(k),0))

static func mushrooms_(s):
	for i in 3:
		var g=s.g(0,i*1.25-1.3,.02*sin(i*3.),"soil")
		g.box(Vector3(0,.17,0),Vector3(4.8,.3,.8),s.c("4a3a2c"))
		for z in [-.42,.42]:g.box(Vector3(0,.19,z),Vector3(4.9,.38,.06),s.c("7a6448"))
		for k in 16:
			if (k*3+i+s.n)%7==6:continue
			var q=Vector3(k*.3-2.25,.32,.2*sin(k*2.4+i))
			var big=.16+.12*absf(sin(k*1.7))
			g.rod(q,q+Vector3(0,.14,0),.03,"c4bca4",1.,5)
			g.solid(q+Vector3(0,.17,0),Vector3(big,.09,big),["b9a88a","a08a70","c9bfa8"][(k+i)%3],.4,Vector3.ZERO,8)
		s.low(0,i*1.25-1.3,2.45,.42)
	var g=s.g(2.9,.4)
	g.solid(Vector3(0,.15,0),Vector3(.36,.28,.36),"6f7a7a",1.15,Vector3.ZERO,9)
	for k in 4:g.solid(Vector3(sin(k*2.)*.09,.3,cos(k*2.)*.09),Vector3(.14,.08,.14),"b9a88a",.4,Vector3.ZERO,7)

static func desks_(s):
	# A classroom carried out and stacked against a door that is gone.
	for i in 6:
		var x=(i%3)*1.45-1.6
		var g=s.g(x+.1*sin(i*4.),-.5+(i/3)*.95,.2*sin(i*3.+s.n),"wood")
		var over=(i+s.n)%4==1
		var old=P.turn(g,Vector3(0,.36 if over else 0.,0),Vector3(1.4,0,.1) if over else Vector3.ZERO)
		legs(g,.42,.22,.68,"5b6a6c")
		g.box(Vector3(0,.7,0),Vector3(1.05,.05,.6),"a07f55")
		g.box(Vector3(0,.55,0),Vector3(.9,.03,.5),"5b6a6c")
		g.frame=old
		s.low(x,-.5+(i/3)*.95,.52,.3)
	for k in 5:chair(s.g(k*1.15-2.2,1.4+.1*sin(k*3.),k*1.1+s.n,"wood"),["8a4a34","4f6a78","6f7a4a"][(k+s.n)%3],k%2==0)
	var g=s.g(2.7,-.6,.5)
	g.solid(Vector3(0,.26,0),Vector3(.3,.5,.26),["9a4a3a","4f7a92"][s.n%2],.8,Vector3(.4,0,0),7)
	paper(s,1.8,.9,7)

static func goal_(s):
	var g=s.g(0,-.9)
	var c="c4c2b6"
	P.tube(g,[Vector3(-1.7,0,0),Vector3(-1.7,1.75,0),Vector3(1.7,1.75,0),Vector3(1.7,0,0)],.05,c,7)
	for x in [-1.7,1.7]:P.tube(g,[Vector3(x,1.75,0),Vector3(x,0,-1.),Vector3(x,0,0)],.03,c,5)
	for k in 10:
		if (k*3+s.n)%7==6:continue
		g.rod(Vector3(k*.37-1.67,1.73,-.02),Vector3(k*.37-1.67,.05,-.98),.009,"9a9f98",1.,3)
	for y in [.4,.8,1.2]:g.rod(Vector3(-1.7,y,-1.+y*.57),Vector3(1.7,y,-1.+y*.57),.009,"9a9f98",1.,3)
	for x in [-1.7,1.7]:s.low(x,-1.2,.08,.5)
	g=s.g(.4,.7)
	g.solid(Vector3(0,.13,0),Vector3(.26,.26,.26),"c9c4b4",.5,Vector3(.3,.4,0),9)
	for k in 2:g.solid(Vector3(k*2.2-1.6,.12,.7),Vector3(.5,.22,.36),["7a4438","4f6a78"][(k+s.n)%2],.7,Vector3(0,k,0),7)
	g.box(Vector3(0,.018,-1.55),Vector3(4.6,.012,.1),PAINT)

# ---- marks on ground that has to stay open ----------------------------------
static func ruts_(s):
	var g=s.g(0,0,0.,"soil")
	for m in 2:
		for k in 13:
			var x=k*.7-4.2
			for z in [-.75,.75]:g.solid(Vector3(x,.012+.001*m,z+m*1.3-.6+.5*sin(k*.32+m*1.6+s.n)),Vector3(.86,.014,.34),["4f4330","5a4c36"][k%2],.85,Vector3(0,-.2*cos(k*.32+m*1.6+s.n),0),7)
	for k in 5:g.solid(Vector3(sin(k*2.4)*3.,.016,cos(k*2.)*1.5),Vector3(1.1,.012,.6),"3f3a30",.75,Vector3(0,k,0),9)
static func skids_(s):
	var g=s.g()
	for z in [-.75,.75]:
		for k in 16:
			var a=k*.13+s.n*.4
			g.box(Vector3(sin(a)*(4.2+z)-2.6,.014,cos(a)*(4.2+z)-3.),Vector3(.62,.01,.2),"3b3a3a",Vector3(0,a,0))
	for k in 9:g.box(Vector3(1.6+sin(k*2.4)*1.2,.03,-.4+cos(k*2.4)*.8),Vector3(.14,.03,.1),["8fa3a3","5a5f60"][k%2],Vector3(0,k,0))
	g.solid(Vector3(1.,.016,.4),Vector3(1.9,.012,1.1),"37332f",.8,Vector3(0,s.n,0),11)
static func pitch_(s):
	# A pitch chalked by children, with coats for goals.
	var g=s.g()
	for m in [-1,1]:
		for k in 7:
			if (k*3+m+s.n)%6:g.box(Vector3(k*1.3-3.9,.016,m*2.9),Vector3(1.2,.01,.09),PAINT)
			if k<4 and (k+m+s.n)%5:g.box(Vector3(m*4.5,.016,k*1.45-2.2),Vector3(.09,.01,1.35),PAINT)
		for z in [-.8,.8]:g.solid(Vector3(m*4.4,.08,z),Vector3(.44,.15,.34),CLOTH[int(m+z*2.+s.n+6)%6],.6,Vector3(0,z,0),7)
	g.box(Vector3(0,.016,0),Vector3(.09,.01,5.7),PAINT)
	g.solid(Vector3(1.4,.13,.9),Vector3(.26,.26,.26),"9a5a34",.5,Vector3(.3,.4,0),9)
static func drag_(s):
	var g=s.g()
	for k in 14:P.scab(g,Vector3(k*.6-4.,.012+.0005*k,.35*sin(k*.6+s.n)),.9,.34,Color(BLOOD).darkened(.03*(k%4)),k,PI*.5+.2*cos(k*.6+s.n))
	P.stain(g,Vector3(-4.1,.004,0),Vector2(1.8,1.4),BLOOD,s.n)
	for k in 4:g.solid(Vector3(k*2.-3.,.05,1.-.3*(k%2)),Vector3(.12,.1,.28),"3b3230",.7,Vector3(0,k,0),6)
	g.solid(Vector3(1.4,.06,-1.1),Vector3(.62,.1,.44),CLOTH[s.n%6],.7,Vector3(0,.6,0),6)
static func landing_(s):
	# Bed sheets and stones laid out for a helicopter.
	var g=s.g(0,0,0.,"wood")
	for k in [-1,1]:
		for m in 5:
			if (m*2+k+s.n)%7==6:continue
			g.box(Vector3((m-2)*1.05,.022,0).rotated(Vector3.UP,k*PI*.25),Vector3(1.05,.02,.6),[LINEN,"a8a190","b0a68c"][(m+k+3)%3],Vector3(0,k*PI*.25+.06*sin(m*4.),0))
			g.solid(Vector3((m-2)*1.05,.06,.26*k).rotated(Vector3.UP,k*PI*.25),Vector3(.2,.12,.17),P.STONE,.6,Vector3.ZERO,6)
	for k in 4:g.solid(Vector3(cos(k*1.57+.78)*3.1,.1,sin(k*1.57+.78)*3.1),Vector3(.16,.2,.16),"a8402c",1.,Vector3(0,0,1.4 if k==s.n%4 else 0.),8)
static func ash_(s):
	P.stain(s.g(0,0,0.,"soil"),Vector3(0,.004,0),Vector2(5.4,4.8),"2f2b29",s.n)
	P.stain(s.g(.3,.2,1.,"soil"),Vector3(0,.012,0),Vector2(3.,2.6),"6a6660",s.n+2)
	var g=s.g()
	for k in 14:g.box(Vector3(sin(k*2.4)*1.9,.05,cos(k*2.4)*1.6),Vector3(.55,.07,.09),"231f1e",Vector3(.1,k*1.3,.1))
	for k in 5:P.ring(g,Vector3(sin(k*2.)*1.2,.04,cos(k*2.)*1.),.26,.02,P.RUST,8,Vector3.UP,0.,4.)
static func trail_(s):
	var g=s.g(0,0,0.,"soil")
	for k in 22:
		var x=k*.42-4.4
		g.solid(Vector3(x,.013,.5*sin(x*.6+s.n)+(.14 if k%2 else -.14)),Vector3(.3,.012,.13),"4a4132",.8,Vector3(0,.3*cos(x*.6+s.n),0),7)
	g=s.g()
	for v in [[-3.2,.9],[-.6,-1.1],[1.9,.8],[3.6,-.6]]:
		var k=int(v[0]*2.+s.n+20)
		match k%4:
			0:P.bag(s.g(v[0],v[1],k,"wood"),Vector3.ZERO,CLOTH[k%6])
			1:s.g(v[0],v[1],k,"wood").solid(Vector3(0,.05,0),Vector3(.8,.09,.6),CLOTH[k%6],.7,Vector3.ZERO,7)
			2:P.suitcase(s.g(v[0],v[1],k,"wood"),Vector3.ZERO,CLOTH[k%6])
			3:s.g(v[0],v[1],k).solid(Vector3(0,.12,0),Vector3(.2,.24,.18),"8a6a4a",.6,Vector3(1.4,0,0),7)
static func casings_(s):
	var g=s.g()
	for k in 46:
		var q=Vector3(sin(k*2.4)*(.3+.05*k),.022,cos(k*2.4)*(.25+.04*k))
		g.rod(q,q+Vector3(.09*cos(k*1.7),.004,.09*sin(k*1.7)),.018,["b08c3a","9a7a34"][k%2],1.,4)
	for k in 3:P.stain(s.g(cos(k*2.1+s.n)*2.2,sin(k*2.1+s.n)*1.9,k),Vector3(0,.004,0),Vector2(1.4,1.),BLOOD,k+s.n)
	g=s.g(.4,.3,.6)
	g.box(Vector3(0,.05,0),Vector3(.09,.08,.9),"33302e")
	g.box(Vector3(0,.05,-.5),Vector3(.1,.12,.34),P.WOOD)
static func chalk_(s):
	var g=s.g()
	for k in 7:
		var x=k*.62-2.4
		for z in ([0.] if k%3!=2 else [-.3,.3]):
			for m in [-1,1]:
				g.box(Vector3(x,.016,z+m*.27),Vector3(.56,.01,.04),["c4bca4","b08a8a","8fa3b0"][k%3])
				g.box(Vector3(x+m*.28,.016,z),Vector3(.04,.01,.54),["c4bca4","b08a8a","8fa3b0"][k%3])
	# A house as children draw it. Nothing round: rings on the floor are banned.
	for m in [-1,1]:
		g.box(Vector3(1.9+m*.55,.016,1.3),Vector3(.05,.01,.9),"b9a03c")
		g.box(Vector3(1.9+m*.33,.016,.62),Vector3(.9,.01,.05),"b08a8a",Vector3(0,-m*.72,0))
		g.box(Vector3(1.9,.016,1.3+m*.45),Vector3(1.1,.01,.05),"b9a03c")
	g.box(Vector3(1.9,.016,1.52),Vector3(.24,.01,.44),"8fa3b0")
	for k in 4:g.box(Vector3(-1.6+.3*k,.03,1.2+.1*sin(k*3.)),Vector3(.16,.04,.04),["c4bca4","b08a8a","8fa3b0","b9a03c"][k],Vector3(0,k,0))
static func slabs_(s):
	# Poured ground: joints, a drain, a tarred seam, a word of paint worn off.
	var g=s.g()
	for k in 4:g.box(Vector3(k*2.9-4.35,.01,0),Vector3(.06,.014,7.),"57554f")
	for k in 3:g.box(Vector3(0,.01,k*3.2-3.2),Vector3(8.8,.014,.06),"57554f")
	for k in 9:g.box(Vector3(k*.95-3.9,.016,.5*sin(k*.9+s.n)),Vector3(1.02,.012,.12),"343230",Vector3(0,-.45*cos(k*.9+s.n),0))
	g.box(Vector3(1.4,.02,-1.6),Vector3(1.1,.03,.6),"3b4042")
	for k in 6:g.box(Vector3(1.+k*.16,.04,-1.6),Vector3(.06,.02,.5),"6c7272")
	for k in 5:
		if (k+s.n)%4:g.box(Vector3(k*.7-3.4,.016,2.2),Vector3(.18,.012,1.5),"b08c3a",Vector3(0,.7,0))
	P.stain(s.g(-1.8,-1.4),Vector3(0,.004,0),Vector2(2.2,1.6),"3f3c38",s.n)
