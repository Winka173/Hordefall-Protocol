extends RefCounted
# What the shared modern kit lacks and Fort Bastion and Reactor Zero both need:
# painted lines, landing pads, ward and office furniture, closed blocks, tents and
# paved plots under houses. `b` is the builder in area_build.gd. Local x runs right, z towards the camera.
const M=preload("res://old/area_modern.gd")
const WHITE="c9c5b4"
const YELLOW="c39a3a"
const RED="a34434"
const STEEL="7b8078"
const RUST="7a4a34"
const CONC=["99968a","8f8c80","a3a094"]
const PANEL=["b3afa1","a9a596","bdb9ac"]

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
static func flat(b,p,yaw=0.):
	b.own(p)
	b.arena.stock.at(Vector3(p.x,b.area.height(p),p.y),yaw)
	return b.arena.stock
static func metal(b,p,yaw=0.):
	b.own(p)
	b.hard.at(Vector3(p.x,b.area.height(p),p.y),yaw)
	return b.hard
static func shed(b,p,yaw=0.):
	b.own(p)
	b.shells.at(Vector3(p.x,b.area.height(p),p.y),yaw)
	return b.shells
static func pts(list):return list.map(func(q):return Vector2(q[0],q[1]))

# A painted line, worn in places. It stops at roads unless told otherwise.
static func paint(b,a,c,wide=.16,tint=WHITE,dash=0.,over=false):
	var span=a.distance_to(c)
	var way=a.direction_to(c)
	var step=1.3 if dash==0. else dash*2.
	var n=maxi(1,roundi(span/step))
	for k in n:
		var p=a+way*(k+.5)*span/n
		var wear=hash_(p.x,p.y)
		if wear<.1 or not over and b.area.laid(p):continue
		var g=flat(b,p,-way.angle())
		var long=span/n*(1. if dash==0. else .5)
		if wear<.3:long*=.6
		g.box(Vector3(0,.014,0),Vector3(long-.02,.026,wide),Color(tint).darkened(.04+wear*.24))
static func frame(b,p,yaw,half,wide=.16,tint=WHITE):
	var q=[off(p,yaw,-half.x,-half.y),off(p,yaw,half.x,-half.y),off(p,yaw,half.x,half.y),off(p,yaw,-half.x,half.y)]
	for i in 4:paint(b,q[i],q[(i+1)%4],wide,tint)

# Oil, tyre marks, a manhole. Dark and flat, in small groups.
static func stains(b,p,yaw,n=3):
	for k in n:
		var q=p+Vector2.from_angle(k*2.4+p.x)*(.5+k*.8)
		var g=flat(b,q,k*1.7+p.y)
		g.solid(Vector3(0,.008,0),Vector3(1.5+hash_(q.x,k)*1.2,.012,.9+hash_(k,q.y)),"45433f",.96,Vector3.ZERO,9)
	for s in [-1,1]:
		for k in 5:
			var g=flat(b,off(p,yaw,s*.8+sin(k*.5)*.3,k*1.5-3.),yaw)
			g.box(Vector3(0,.012,0),Vector3(.22,.014,1.5),"4a4844",Vector3(0,cos(k*.5)*.1,0))
static func cot(b,p,yaw,h):
	var g=metal(b,p,yaw)
	for x in [-.4,.4]:
		for z in [-.95,.95]:g.box(Vector3(x,.35,z),Vector3(.05,.7,.05),"a9adab")
	g.box(Vector3(0,.42,0),Vector3(.9,.12,1.95),"c4c2b4")
	g.box(Vector3(0,.52,-.68),Vector3(.7,.12,.4),"d6d3c5")
	g.box(Vector3(.05,.51,.3),Vector3(.94,.07,1.2),"5e7f86" if h<.7 else "7b3b34",Vector3(0,(h-.5)*.4,0))
	g.rod(Vector3(-.62,0,-.8),Vector3(-.62,1.75,-.8),.025,"a9adab",1.,4)
	g.box(Vector3(-.62,1.6,-.7),Vector3(.18,.26,.08),"c9b9a0")
	if h>.5:
		g.box(Vector3(.85,1.,0),Vector3(.04,1.5,1.9),"7f9a94")
	b.low(p,yaw,Vector2(.45,.95))
static func desk(b,p,yaw,h):
	var g=metal(b,p,yaw)
	g.box(Vector3(0,.74,0),Vector3(1.7,.07,.8),"8b7355")
	for s in [-.76,.76]:g.box(Vector3(s,.36,0),Vector3(.06,.72,.7),"5a605e")
	g.box(Vector3(.35,1.02,-.15),Vector3(.62,.42,.05),"262c2e",Vector3(-.1,h,0))
	g.box(Vector3(-.4,.79,.1),Vector3(.3,.03,.4),"cfcbbb",Vector3(0,h*2.,0))
	g.solid(Vector3(.1,.42,.8),Vector3(.5,.1,.5),"37403f",1.,Vector3.ZERO,8)
	g.box(Vector3(.1,.8,1.04),Vector3(.46,.6,.07),"37403f",Vector3(.1,0,0))
	b.low(p,yaw,Vector2(.85,.42))
static func table(b,p,yaw,_h):
	var g=metal(b,p,yaw)
	g.box(Vector3(0,.76,0),Vector3(2.,.07,.8),"9f9a88")
	for z in [-.75,.75]:g.box(Vector3(0,.44,z),Vector3(2.,.06,.3),"77705c")
	for s in [-.8,.8]:g.box(Vector3(s,.38,0),Vector3(.07,.76,1.5),"5a605e")
	for k in 3:g.box(Vector3((k-1)*.6,.81,.1*(k-1)),Vector3(.36,.03,.26),"b7b3a5")
	b.low(p,yaw,Vector2(1.,.5))
static func bench(b,p,yaw,h):
	var g=metal(b,p,yaw)
	g.box(Vector3(0,.45,0),Vector3(1.9,.9,.75),"b3b9b5")
	g.box(Vector3(0,.93,0),Vector3(2.,.06,.85),"4f5a5a")
	g.box(Vector3(-.5,1.2,0),Vector3(.6,.5,.5),"d0d2c8")
	g.box(Vector3(-.5,1.22,.26),Vector3(.4,.26,.02),"5fae8e" if h>.6 else "2b3335")
	for k in 3:g.solid(Vector3(.2+k*.24,1.05,.1),Vector3(.12,.2,.12),["8fb6b8","b59b4a","9a4a3a"][k],.8,Vector3.ZERO,6)
	b.low(p,yaw,Vector2(.95,.4))

# A closed block of one or two floors with ribbon windows and a flat roof. The
# ground it hides from the camera is taken out of play.
static func tall(b,p,yaw,half,floors,sign="",glazed=false):
	var high=.5+floors*2.9
	var g=shed(b,p,yaw)
	g.box(Vector3(0,.2,0),Vector3(half.x*2.+.3,.4,half.y*2.+.3),"77756b")
	g.box(Vector3(0,high*.5,0),Vector3(half.x*2.,high,half.y*2.),PANEL[0])
	g.box(Vector3(0,high+.02,0),Vector3(half.x*2.-.4,.1,half.y*2.-.4),"6d6b63")
	for s in [-1,1]:
		g.box(Vector3(0,high+.2,s*(half.y-.1)),Vector3(half.x*2.+.1,.5,.26),PANEL[1])
		g.box(Vector3(s*(half.x-.1),high+.2,0),Vector3(.26,.5,half.y*2.),PANEL[2])
	var n=maxi(2,roundi(half.x/1.3))
	var m=b.hard
	m.at(Vector3(p.x,0,p.y),yaw)
	for f in floors:
		var y=1.85+f*2.9
		g.box(Vector3(0,y+1.05,half.y+.03),Vector3(half.x*2.+.06,.16,.16),"8d8a7e")
		for k in n:
			var x=((k+.5)/n*2.-1.)*half.x
			var h=hash_(k+p.x,f+p.y)
			var w=half.x*2./n
			g.box(Vector3(x-w*.5,y,half.y+.05),Vector3(.18,1.9,.2),PANEL[1])
			if f==0 and k==n/2:
				m.box(Vector3(x,1.25,half.y+.04),Vector3(w*.8,2.2,.1),"2f3a3c")
				g.box(Vector3(x,2.75,half.y+1.),Vector3(w+1.4,.16,2.),"8d8a7e")
				for s in [-1,1]:m.rod(Vector3(x+s*(w*.5+.4),0,half.y+1.8),Vector3(x+s*(w*.5+.4),2.7,half.y+1.8),.06,"4a4f4c")
				continue
			if h<.16:g.box(Vector3(x,y,half.y+.06),Vector3(w*.8,1.1,.08),"7a6447",Vector3(0,0,(h-.08)*.8))
			else:
				m.box(Vector3(x,y+(-.3 if glazed else 0.),half.y+.03),Vector3(w*.84,1.8 if glazed else 1.15,.08),["33474a","42605f","54757a","1f2526"][int(h*13.)%4])
				if h>.8:m.box(Vector3(x,y-.75,half.y+.12),Vector3(.8,.5,.3),"a9a596")
		for s in [-1,1]:
			for k in 2:m.box(Vector3(s*(half.x+.02),y,(k-.5)*half.y),Vector3(.08,1.1,half.y*.6),"33474a")
	for k in maxi(2,int(half.x/3.)):
		var x=(k-half.x/6.)*2.8
		g.box(Vector3(x,high+.45,-half.y*.2),Vector3(1.6,.8,1.3),"a9a596")
		m.solid(Vector3(x,high+.88,-half.y*.2),Vector3(.95,.06,.95),"353937",1.,Vector3.ZERO,10)
	g.box(Vector3(half.x*.7,high+.8,half.y*.3),Vector3(2.,1.5,2.),PANEL[2])
	if sign:
		m.box(Vector3(0,high-.35,half.y+.16),Vector3(.8+sign.length()*.5,.86,.1),"2f3a3c")
		var label=Label3D.new()
		b.arena.add_child(label)
		label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
		label.font_size=80
		label.pixel_size=.0105
		label.modulate=Color("d8e6e2")
		label.text=sign
		label.position=Vector3(p.x,high-.35,p.y)+Vector3(sin(yaw),0,cos(yaw))*(half.y+.24)
		label.rotation.y=yaw
	b.wall(p,yaw,half+Vector2(.15,.15))
	b.keep(p-Vector2(0,high*.6),half+Vector2(.6,high*.6),yaw)

# A square landing pad: slabs, a painted H, corner lights and tie-downs.
static func pad(b,p,yaw,r=7.,name="H",burnt=false):
	for i in 5:
		for j in 5:
			var q=off(p,yaw,(i-2)*r*.4,(j-2)*r*.4)
			var h=hash_(q.x,q.y)
			var g=flat(b,q,yaw)
			var col=Color("7f7d75").darkened(h*.09)
			if burnt and Vector2(i-2,j-2).length()<1.6:col=Color("3b3734").darkened(h*.2)
			g.box(Vector3(0,.012,0),Vector3(r*.4-.06,.03,r*.4-.06),col)
	for s in 4:
		var a=yaw+s*PI*.5
		for e in [-1,1]:
			var g=flat(b,off(p,a,e*r*.72,r*.93),a)
			g.box(Vector3(0,.034,0),Vector3(r*.5,.02,.28),YELLOW)
		var g=metal(b,off(p,a,r*.96,r*.96),a)
		g.solid(Vector3(0,.12,0),Vector3(.34,.24,.34),"4a4f4c",.8,Vector3.ZERO,8)
		g.solid(Vector3(0,.28,0),Vector3(.2,.12,.2),"d8b25a",.7,Vector3.ZERO,8)
	if not burnt:
		var g=flat(b,p,yaw)
		for s in [-1,1]:g.box(Vector3(s*r*.24,.036,0),Vector3(r*.12,.02,r*.85),WHITE)
		g.box(Vector3(0,.036,0),Vector3(r*.4,.02,r*.12),WHITE)
	if name!="H":M.words(b,off(p,yaw,-r*.68,r*.7),yaw,name,YELLOW,1.3)

# Frame tent with a taut skin, long enough for a ward. Doors at both ends stay
# shut; people walk around it.
static func marquee(b,p,yaw,half,tint="8a8a70",cross=false):
	if not b.open(p,[half.x,half.y],yaw,.1):
		b.missed.append(["marquee",p])
		return
	var g=metal(b,p,yaw)
	var n=maxi(2,roundi(half.x/1.3))
	for k in n:
		var x=((k+.5)/n*2.-1.)*half.x
		var w=half.x*2./n-.05
		var c=Color(tint).darkened(.05*(k%2))
		for s in [-1,1]:
			g.box(Vector3(x,1.,s*half.y),Vector3(w,2.,.07),c.darkened(.12))
			g.box(Vector3(x,2.55,s*half.y*.5),Vector3(w,.07,half.y*1.12),c if s>0 else c.lightened(.05),Vector3(s*atan2(1.1,half.y),0,0))
			g.rod(Vector3(x,1.95,s*half.y),Vector3(x,.05,s*(half.y+.9)),.018,"c9c0a0",1.,3)
			if k%2:g.box(Vector3(x,1.2,s*(half.y+.05)),Vector3(w*.5,.6,.03),"3a4440")
	for s in [-1,1]:
		g.box(Vector3(s*half.x,1.1,0),Vector3(.08,2.2,half.y*2.),Color(tint).darkened(.2))
		g.box(Vector3(s*(half.x+.04),1.,0),Vector3(.06,2.,1.1),"2c302c")
	if cross:
		for v in [Vector3(2.,.05,.6),Vector3(.6,.05,2.)]:g.box(Vector3(0,2.66,half.y*.5),v*Vector3(1,1,.9),RED,Vector3(atan2(1.1,half.y),0,0))
	b.wall(p,yaw,half)

# A paved forecourt under every house that would otherwise stand on grass, with
# a kerb, a path from the door and a low boundary that is open in front.
static func plots(b,kinds):
	for h in b.arena.get_meta("district").buildings:
		var kind=kinds.call(h[0])
		if kind==null:continue
		var size=h[4].footprint*Vector2(3.9,3.)
		var half=Vector2(size.x+1.2,size.y+2.)
		var mid=off(h[0],h[3],0,1.3)
		var nx=int(half.x/.95)
		var nz=int(half.y/.95)
		for i in nx:
			for j in nz:
				var x=((i+.5)/nx*2.-1.)*half.x
				var z=((j+.5)/nz*2.-1.)*half.y
				if absf(x)<size.x-.6 and absf(z+1.3)<size.y-.5:continue
				var q=off(mid,h[3],x,z)
				var k=hash_(q.x,q.y)
				if k<.05 or not b.area.inside(q) or b.area.road_gap(q)<.4:continue
				var g=flat(b,q,h[3]+(k-.5)*.02)
				g.box(Vector3(0,.006+k*.012,0),Vector3(half.x*2./nx-.06,.05,half.y*2./nz-.06),Color(kind[0]).darkened(k*.14))
		if not kind[1]:continue
		var e=half+Vector2(.5,.4)
		var line=[[-1,1],[-1,-1],[1,-1],[1,1]].map(func(v):return off(mid,h[3],v[0]*e.x,v[1]*e.y))
		var gates=[[e.y*2.+e.x*.5,2.8],[e.y*3.+e.x*2.,2.8]]
		match kind[1]:
			"rail":M.brick(b,line,gates)
			"wire":M.chain(b,line,gates,false)
			"pale":M.palisade(b,line,gates)

# Furnishes the rooms of M.block: what stands in room r is named by the list.
static func fitter(kinds):
	return func(b,r,p,yaw,half):
		var kind=kinds[r%kinds.size()]
		if kind=="":return
		var n=maxi(1,int(half.x*2./2.5))
		for j in 2:
			for i in n:
				var q=off(p,yaw,((i+.5)/n*2.-1.)*(half.x-.3),(j*2.-1.)*half.y*.52)
				var h=hash_(q.x,q.y)
				if h<.14:continue
				var spin=yaw+(h-.5)*.24
				match kind:
					"ward":cot(b,q,spin,h)
					"office":desk(b,q,spin,h)
					"mess":table(b,q,spin,h)
					"lab":bench(b,q,spin,h)
					_:
						if b.open(q,[.8,.7],spin,.05):b.put([["crates"],["pallets"],["genset"],["spool"]][int(h*4.)%4],q,spin)

# The edge of a paved plot, all the way round. Outside the map nothing is laid.
static func rim(b,poly):
	var q=pts(poly)
	for i in q.size():
		var line=[q[i],q[(i+1)%q.size()]]
		var from=null
		for k in 41:
			var p=line[0].lerp(line[1],k/40.)
			var ok=b.area.inside(p) and k<40
			if ok and from==null:from=p
			elif not ok and from!=null:
				M.kerb(b,[from,p])
				from=null

# ---- machines of the new grounds -------------------------------------------
const Heli=preload("res://old/heli_model.gd")
const Garage=preload("res://old/garage.gd")
# A parked or crashed helicopter. The skid model is about 2.2 wide and 9 long.
static func heli(b,p,yaw,burnt=false,y=1.5):
	var parts=["wreck"] if burnt else ["hull","rotor"]
	for part in parts:
		var node=Heli.place(b.arena,part,Heli.EVAC)
		node.position=Vector3(p.x,b.area.height(p)+(y-.4 if burnt else y),p.y)+(Vector3(0,2,-.2).rotated(Vector3.UP,yaw) if part=="rotor" else Vector3.ZERO)
		node.rotation=Vector3(.05 if burnt else 0.,yaw,.16 if burnt else 0.)
	b.wall(off(p,yaw,0,.2),yaw,Vector2(1.2,2.7))
	b.low(off(p,yaw,0,-4.6),yaw,Vector2(.4,2.2))
	b.keep(p,Vector2(3.,6.),yaw)

# Vehicles in the owner's paint: [x, y, degrees, kind, state].
static func vehicle(b,v,coat="5f6646"):
	var p=Vector2(v[0],v[1])
	var yaw=deg_to_rad(v[2])
	var foot=Garage.FOOT[v[3]]
	if not b.open(p,[foot.x,foot.y],yaw,.1):
		b.missed.append([v[3],p])
		return
	b.own(p)
	var dice=Garage.dice(b.arena,p,"fort")
	var ink=Garage.livery(v[3],coat,dice)
	Garage.put(b.arena,p,yaw,v[3],v[4],Garage.look(ink[0],ink[1],v[4],dice))

# Missile launcher: eight-wheeled chassis, four tubes raised over the tail. A
# spent one has empty tubes and a scorched pad.
static func launcher(b,p,yaw,up=.7,spent=false):
	if spent:
		for k in 5:flat(b,off(p,yaw,sin(k*2.)*.7,3.+k*.8),yaw+k).solid(Vector3(0,.012,0),Vector3(2.4-.2*k,.016,2.),"2f2b28",.9,Vector3.ZERO,9)
	var g=metal(b,p,yaw)
	g.box(Vector3(0,1.05,0),Vector3(2.5,.5,8.4),"545a41")
	g.box(Vector3(0,1.85,-3.5),Vector3(2.5,1.5,1.7),"5f6646")
	g.box(Vector3(0,2.1,-4.37),Vector3(2.1,.7,.06),"31464d")
	for s in [-1,1]:
		g.box(Vector3(s*1.27,2.05,-3.5),Vector3(.05,.6,1.),"31464d")
		for z in [-3.2,-1.7,1.5,3.]:
			g.solid(Vector3(s*1.05,.6,z),Vector3(1.2,.5,1.2),"26272a",1.,Vector3(0,0,PI*.5),12)
			g.solid(Vector3(s*1.32,.6,z),Vector3(.6,.06,.6),"5f6646",1.,Vector3(0,0,PI*.5),8)
		g.box(Vector3(s*1.7,.35,3.9),Vector3(.3,.7,.3),"4a4f3c")
		g.box(Vector3(s*1.7,.05,3.9),Vector3(.8,.1,.8),"77756b")
	var way=Vector3(0,sin(up),-cos(up))
	var lift=Vector3(0,cos(up),sin(up))
	for x in [-.62,.62]:
		for k in 2:
			var a=Vector3(x,1.75,3.3)+lift*(k*1.12)
			g.box(a+way*3.1,Vector3(1.08,1.02,6.2),["6b7250","626948"][k],Vector3(up,0,0))
			for d in [.4,3.,5.8]:g.box(a+way*d,Vector3(1.16,1.1,.14),"4a4f3c",Vector3(up,0,0))
			g.box(a+way*6.22,Vector3(.86,.8,.04),"1d1f1e" if spent else "a34434",Vector3(up,0,0))
	g.rod(Vector3(0,1.3,-.6),Vector3(0,1.75,3.3)+way*3.4,.12,"9aa2a2",1.,6)
	b.wall(p,yaw,Vector2(1.5,4.3))
	b.keep(off(p,yaw,0,0),Vector2(2.2,5.),yaw)

# The round that fell out of its tube and never went off.
static func rocket(b,p,yaw):
	var g=metal(b,p,yaw)
	g.rod(Vector3(-2.7,.42,0),Vector3(1.9,.36,0),.34,"b9b6a6",1.,12)
	g.rod(Vector3(1.9,.36,0),Vector3(3.1,.3,0),.34,"a34434",.08,12)
	for x in [-2.,.4,1.5]:g.rod(Vector3(x,.405-.013*x,0),Vector3(x+.16,.403-.013*x,0),.352,"c39a3a" if x>0. else "33383a",1.,12)
	for k in 4:
		var a=k*PI*.5+.5
		g.box(Vector3(-2.4,.42+sin(a)*.5,cos(a)*.5),Vector3(.8,.05,.6),"6f7466",Vector3(-a,0,0))
	for k in 7:flat(b,off(p,yaw,-3.4-k*.7,sin(k)*.2),yaw).box(Vector3(0,.014,0),Vector3(.7,.02,.5),"3a3632")
	b.low(p,yaw,Vector2(2.9,.4))

# Bladder tank in a low earth bund, slack where it has leaked.
static func bladder(b,p,yaw,full=1.):
	var g=metal(b,p,yaw)
	for k in 5:
		var s=1.-k*.13
		g.solid(Vector3(0,.16+k*.17*full,0),Vector3(6.6*s,.2*full+.04,4.4*s),Color("575c45").lightened(.03*k),.95,Vector3.ZERO,14)
	g.solid(Vector3(0,.95*full+.05,0),Vector3(.7,.12,.7),"2c2f2d",1.,Vector3.ZERO,10)
	b.low(p,yaw,Vector2(2.9,1.9))
	for s in [-1,1]:
		for k in 6:
			var e=shed(b,off(p,yaw,(k-2.5)*1.4,s*2.9),yaw)
			e.solid(Vector3(0,.2,0),Vector3(1.5,.44,.7),["887551","7d6c4c"][k%2],.7,Vector3.ZERO,8)
		b.low(off(p,yaw,0,s*2.9),yaw,Vector2(4.2,.3))
