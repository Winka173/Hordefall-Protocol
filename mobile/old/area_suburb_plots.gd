extends RefCounted
# The fenced plots of Dead Suburb. Each holds one scene: the drained pool turned
# into a ward, the fire house with its engine through the door, the chapel that
# ran out of graves, the substation where the fire began, the street under
# fumigation sheets, the bus wall at the school.
const P=preload("res://old/landmark_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const POOL=Rect2(-104,86.5,24,11)

static func at(b,p,yaw=0.,y=0.):return Plots.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Plots.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Plots.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

static func furnish(b):
	lido(b)
	firehouse(b,Vector2(42,104))
	chapel(b,Vector2(-14,-126))
	substation(b,Vector2(133,-27))
	for v in [[-150,-66,1.2],[-128,-68,-1.95],[-124,-103,.62]]:sheeted(b,Vector2(v[0],v[1]),v[2])
	school(b)
	shops(b)
	digging(b)
	coaches(b,Vector2(128,78))
	park(b)

# ---- swim club -------------------------------------------------------------
static func depth(p):
	if not POOL.has_point(p):return 0.
	var q=p-POOL.position
	var side=minf(minf(q.y,POOL.size.y-q.y),POOL.size.x-q.x)
	return -1.7*smoothstep(1.,20.,q.x)*smoothstep(0.,.9,side)

static func lido(b):
	var c=POOL.get_center()
	var h=POOL.size*.5
	# Tiled sides and coping.
	for s in [-1,1]:
		for k in 12:
			var p=c+Vector2(k*2.-11.,s*(h.y-.1))
			var d=1.7*smoothstep(1.,20.,k*2.+1.)+.2
			var g=at(b,p)
			g.box(Vector3(0,-d*.5+.04,0),Vector3(2.,d,.2),["8fa9a8","86a1a1"][k%2])
			for y in 3:if y*.4<d-.2:g.box(Vector3(0,-.2-y*.4,-s*.11),Vector3(2.,.03,.02),"6d8787")
			g.box(Vector3(0,.07,s*.25),Vector3(1.96,.14,.8),["b5b0a0","aaa595","bdb8a9"][k%3])
			if k%3==1:g.box(Vector3(0,.145,s*.3),Vector3(.5,.02,.3),"7f3b2f")
	for k in 6:
		var g=at(b,c+Vector2(h.x-.1,k*1.9-4.75))
		g.box(Vector3(0,-.85,0),Vector3(.2,1.9,1.9),"86a1a1")
		g.box(Vector3(.25,.07,0),Vector3(.8,.14,1.86),"b5b0a0")
	# Lane lines run down the slope.
	for j in 4:
		for k in 10:
			var p=c+Vector2(k*2.1-9.6,(j-1.5)*2.3)
			if (k*3+j)%7==6:continue
			at(b,p,0.,b.area.height(p)).box(Vector3(0,.05,0),Vector3(1.9,.04,.22),"3f5f6c",Vector3(0,0,-.085))
	# What is left of the water, at the deep end.
	for v in [[8.2,-1.6,5.,3.4],[9.,2.2,3.6,3.]]:
		var p=c+Vector2(v[0],v[1])
		at(b,p,.4,b.area.height(p)).solid(Vector3(0,.1,0),Vector3(v[2],.06,v[3]),"40523f",.92,Vector3.ZERO,12)
	# The ward: rows of cots, drips from the lane ropes.
	for i in 6:
		for j in 3:
			if (i*5+j*3)%7==4:continue
			Plots.cot(b,c+Vector2(i*2.5-8.,(j-1)*2.9+.2*sin(i*2.)),PI*.5*0.+.06*sin(i+j*2.),i+j)
	for i in 5:
		var p=c+Vector2(i*2.5-6.7,-2.6+(i%2)*2.9)
		if b.open(p,[.2,.2],0.,.1):
			var g=at(b,p,i,b.area.height(p))
			g.rod(Vector3.ZERO,Vector3(0,1.9,0),.03,"9aa09b",1.,5)
			g.solid(Vector3(.16,1.65,0),Vector3(.2,.34,.1),"b9a86a" if i%2 else "8a4a3a",.8,Vector3.ZERO,6)
	Plots.shroud(b,c+Vector2(8.4,0),.1,2,3)
	# Diving tower and the guard's high chair.
	var t=c+Vector2(h.x+2.6,0)
	var g=at(b,t)
	for s in [-1,1]:g.box(Vector3(.4,2.1,s*.7),Vector3(.3,4.2,.24),"b3ada0")
	g.box(Vector3(-.6,4.2,0),Vector3(4.4,.18,1.7),"aaa595")
	g.box(Vector3(-2.4,4.33,0),Vector3(3.,.08,.6),"3f6f7c",Vector3(0,0,-.05))
	g.box(Vector3(-1.2,2.3,0),Vector3(3.2,.14,1.),"aaa595")
	P.ladder(g,Vector3(1.4,0,.0),Vector3(1.4,5.1,0),.5,12)
	for s in [-1,1]:
		g.rod(Vector3(-1.2,4.3,s*.8),Vector3(-1.2,5.2,s*.8),.035,"8d9693",1.,5)
		g.rod(Vector3(-1.2,5.2,s*.8),Vector3(1.4,5.2,s*.8),.035,"8d9693",1.,5)
	b.low(t+Vector2(.4,0),0.,Vector2(.5,1.))
	for v in [[-5.,-7.,0.],[4.,7.,PI]]:
		var p=c+Vector2(v[0],v[1])
		g=wood(b,p,v[2])
		for x in [-.5,.5]:
			for z in [-.4,.4]:g.box(Vector3(x,1.,z),Vector3(.1,2.,.1),"9a4a38")
		g.box(Vector3(0,2.,0),Vector3(1.2,.1,1.),"b9ae90")
		g.box(Vector3(0,2.5,-.45),Vector3(1.2,.9,.08),"9a4a38")
		b.low(p,0.,Vector2(.6,.5))
	# Changing rooms: a row of doors in faded colours under a flat concrete lid.
	var hall=c+Vector2(0,-13.4)
	b.ruin(hall,0.,Vector2(-11,-2.6),Vector2(11,-2.6),[.5],Color("a9a391"),2.9,1.3)
	b.ruin(hall,0.,Vector2(-11,2.6),Vector2(-11,-2.6),[],Color("a9a391"),2.9,1.)
	b.ruin(hall,0.,Vector2(11,-2.6),Vector2(11,2.6),[],Color("a9a391"),2.9,1.)
	g=at(b,hall)
	g.box(Vector3(0,3.,-1.6),Vector3(22.6,.2,2.4),"b3ada0")
	for k in 9:
		var x=(k-4)*2.4
		if k==4:continue
		b.wall(hall+Vector2(x-1.2,-1.),0.,Vector2(.06,1.5))
		g.box(Vector3(x-1.2,1.1,-1.),Vector3(.1,2.2,3.),"98a3a0")
		var ajar=k%3==1
		g.box(Vector3(x-(.7 if ajar else 0.),1.15,.55+(.5 if ajar else 0.)),Vector3(1.,1.8,.06),["8a4a3a","3f6f7c","a8863f"][k%3],Vector3(0,1.1 if ajar else 0.,0))
		if not ajar:b.wall(hall+Vector2(x,.55),0.,Vector2(1.15,.08))
	Plots.words(b,"LINDEN SWIM CLUB",Vector3(hall.x,3.45,hall.y-.3),0.,.012)
	Plots.light(b,"flood",hall+Vector2(6,2.),0.)
	# Loungers dragged into a heap by the gate, parasols folded beside them.
	for v in [[-14.6,-3.,.3],[-15.2,-1.2,.9],[-14.4,.8,-.4],[-5.4,8.1,.1],[1.,-7.4,.2],[9.,8.2,-.2]]:
		var p=c+Vector2(v[0],v[1])
		if not b.open(p,[1.,.4],v[2],.05):continue
		g=wood(b,p,v[2])
		g.box(Vector3(-.2,.3,0),Vector3(1.5,.08,.62),"c4bfae")
		g.box(Vector3(.8,.5,0),Vector3(.7,.07,.62),"b4ae9c",Vector3(0,0,.7))
		for x in [-.8,.4]:g.box(Vector3(x,.15,0),Vector3(.06,.3,.6),"7d6a52")
		b.low(p,v[2],Vector2(.9,.3))
	for v in [[-9.,7.8],[6.6,-7.6]]:
		var p=c+Vector2(v[0],v[1])
		if not b.open(p,[.3,.3],0.,.05):continue
		g=wood(b,p)
		g.rod(Vector3.ZERO,Vector3(0,2.6,0),.05,"7d6a52",1.,6)
		for k in 8:
			var a=k*TAU/8.
			g.tri(Vector3(0,2.7,0),Vector3(cos(a)*1.5,2.1,sin(a)*1.5),Vector3(cos(a+TAU/8.)*1.5,2.1,sin(a+TAU/8.)*1.5),Color("a34b38" if k%2 else "cfc7ad"))
		b.low(p,0.,Vector2(.15,.15))
	b.put(["genset"],c+Vector2(-14.6,4.6),.3)
	b.put(["bin"],c+Vector2(-8.4,-7.4),0.)
	b.put(["wheelchair"],c+Vector2(-12.6,-2.),2.)
	b.put(["papers"],c+Vector2(-13.,1.5),0.)
	Plots.fence(b,"rail",[[-111.4,80],[-111.4,100.6],[-88,103.4],[-75,101.4],[-74.6,76.6]],[[15.,4.6],[35.,5.],[62.,4.]])
	Plots.leaves(b,Vector2(-97.4,102.2),-.12,5.,"rail")
	b.keep(c,Vector2(17.,8.6))

# ---- fire house ------------------------------------------------------------
static func engine(g,n):
	var red="8c3527"
	g.box(Vector3(-1.4,1.55,0),Vector3(6.,1.8,2.3),red)
	g.box(Vector3(2.75,1.5,0),Vector3(2.1,1.9,2.3),Color(red).lightened(.06))
	g.box(Vector3(2.9,2.55,0),Vector3(1.7,.3,2.1),"cfc7ad")
	g.box(Vector3(3.82,1.95,0),Vector3(.05,.8,2.),"26333a")
	for s in [-1,1]:
		g.box(Vector3(2.9,1.95,s*1.16),Vector3(1.3,.75,.04),"26333a")
		g.box(Vector3(-.6,.98,s*1.17),Vector3(8.2,.2,.04),"cfc7ad")
		for k in 4:
			g.box(Vector3(k*1.35-3.7,1.65,s*1.17),Vector3(1.2,1.1,.04),"8f9692")
			for j in 4:g.box(Vector3(k*1.35-3.7,1.25+j*.25,s*1.2),Vector3(1.16,.03,.02),"6f7672")
		for x in [-2.7,2.4]:P.wheel(g,Vector3(x,.55,s*1.05),.55,.34,"9a9d95")
	g.box(Vector3(-.4,.7,0),Vector3(8.6,.24,2.1),"33342f")
	g.box(Vector3(3.95,.85,0),Vector3(.3,.5,2.3),"9aa09b")
	for s in [-1,1]:g.solid(Vector3(2.9,2.82,s*.6),Vector3(.5,.28,.4),"4f6fa0",.7,Vector3.ZERO,7)
	var top=Vector3(3.4,2.75,0) if n==0 else Vector3(4.2,6.6,0)
	for s in [-1,1]:g.rod(Vector3(-4.2,2.65,s*.36),top+Vector3(0,0,s*.36),.06,"a7a798",1.,5)
	for k in 15:
		var q=Vector3(-4.2,2.65,0).lerp(top,(k+.5)/15.)
		g.rod(q-Vector3(0,0,.36),q+Vector3(0,0,.36),.03,"a7a798",1.,4)
	P.flakes(g,Vector3(-1.4,1.6,1.2),Vector2(5.,1.4),10,P.RUST,Vector3(PI*.5,0,0),.2)

static func truck(b,p,yaw,n):
	Plots.lay(b,"engine %d"%n,func(g):engine(g,n),p,yaw)
	b.wall(p,yaw,Vector2(4.4,1.2))

static func firehouse(b,p):
	var hx=13.
	var hz=5.6
	var wall=Color("8b8a83")
	b.ruin(p,0.,Vector2(-hx,-hz),Vector2(hx,-hz),[.18,.86],wall,3.6,1.3)
	b.ruin(p,0.,Vector2(-hx,hz),Vector2(-hx,-hz),[.5],wall,3.4,1.2)
	b.ruin(p,0.,Vector2(hx,-hz),Vector2(hx,hz),[],wall,3.4,1.2)
	b.ruin(p,0.,Vector2(5.4,-hz),Vector2(5.4,hz),[.6],wall,2.6,1.2)
	b.ruin(p,0.,Vector2(5.4,hz),Vector2(hx,hz),[.35],wall,3.,1.2)
	var g=at(b,p)
	for i in 14:
		for j in 6:g.box(Vector3(i*1.86-12.1,.015,j*1.86-4.65),Vector3(1.84,.03,1.84),["8f8d84","87857c","959389"][(i*3+j*2)%3])
	# Piers and lintel of the three bays, with the name across them.
	for x in [-13.,-6.9,-.8,5.3]:
		g=at(b,p+Vector2(x,hz))
		g.box(Vector3(0,1.8,0),Vector3(.62,3.6,.62),"8a3f30")
		for y in [.5,1.]:g.box(Vector3(0,y,0),Vector3(.64,.16,.64),"cfc7ad")
		b.wall(p+Vector2(x,hz),0.,Vector2(.32,.32))
	g=at(b,p+Vector2(-3.8,hz))
	g.box(Vector3(0,4.,0),Vector3(19.,.8,.66),"8a3f30")
	g.box(Vector3(0,4.46,0),Vector3(19.3,.14,.9),"b3ada0")
	Plots.words(b,"FIRE HOUSE 7",Vector3(p.x-3.8,4.02,p.y+hz+.36),0.,.011,"e0d6b8")
	# First door hangs half down, the second was driven through.
	for k in 4:g.box(Vector3(-6.1,3.4-k*.34,.05),Vector3(5.2,.31,.07),["a7a798","989a8d"][k%2],Vector3(0,0,.02*k))
	for v in [[.4,.3,2.6,.3],[-1.6,1.9,3.4,-.5],[1.6,3.1,2.2,1.]]:g.box(Vector3(v[0],.12,v[1]),Vector3(v[2],.06,.4),"a7a798",Vector3(.1,v[3],.06))
	truck(b,p+Vector2(-9.9,-.4),-PI*.5,0)
	truck(b,p+Vector2(-2.6,13.2),-1.05,1)
	P.stain(at(b,p+Vector2(-3.4,8.)),Vector3.ZERO,Vector2(4.,7.),"2f2e30")
	# Kit on its hooks, hoses in their rack, the pole.
	for k in 7:
		if k==3:continue
		g=wood(b,p+Vector2(-5.4+k*1.5,-hz+.55))
		g.box(Vector3(0,1.2,0),Vector3(1.3,2.2,.5),"6d6157")
		g.box(Vector3(0,1.25,.27),Vector3(.8,1.2,.2),["a8863f","4d4b45","a8863f"][k%3])
		g.box(Vector3(0,1.05,.38),Vector3(.8,.1,.02),"cfc7ad")
		g.solid(Vector3(0,2.05,.2),Vector3(.42,.28,.46),"8c3527" if k%2 else "b08c3a",.7,Vector3.ZERO,8)
		b.wall(p+Vector2(-5.4+k*1.5,-hz+.6),0.,Vector2(.65,.35))
	g=at(b,p+Vector2(2.6,-.6))
	g.rod(Vector3.ZERO,Vector3(0,3.6,0),.07,"b9a868",1.,8)
	P.ring(g,Vector3(0,.04,0),.7,.05,"b08c3a",14)
	b.low(p+Vector2(2.6,-.6),0.,Vector2(.12,.12))
	for v in [[8.,-3.6],[10.6,-3.6],[8.,.2],[10.8,.4]]:Plots.cot(b,p+Vector2(v[0],v[1]),0.,int(v[0]))
	b.put(["crates"],p+Vector2(11.4,3.4),.1)
	# Hose tower with the hoses still hung out to dry.
	var t=p+Vector2(17.4,-1.6)
	g=at(b,t)
	g.box(Vector3(0,5.,0),Vector3(3.,10.,3.),"8b8a83")
	for y in [2.6,5.2,7.8]:g.box(Vector3(0,y,0),Vector3(3.06,.12,3.06),"757469")
	g.box(Vector3(0,10.1,0),Vector3(3.5,.24,3.5),"8a3f30")
	g.box(Vector3(0,7.6,1.53),Vector3(1.2,3.4,.06),"26333a")
	for k in 4:g.box(Vector3(k*.36-.54,5.4-.3*(k%2),1.62),Vector3(.16,6.8,.08),["b9a578","a8925f"][k%2])
	g.solid(Vector3(0,10.7,0),Vector3(.9,.9,.9),"8c3527",.6,Vector3.ZERO,10)
	b.wall(t,0.,Vector2(1.55,1.55))
	Plots.light(b,"mast",t,0.,10.6)
	# Apron.
	Plots.hatch(b,p+Vector2(-9.9,9.4),0.,Vector2(2.7,3.2))
	Plots.hatch(b,p+Vector2(2.4,9.4),0.,Vector2(2.7,3.2))
	Plots.bays(b,p+Vector2(13.6,12.6),0.,4)
	b.put(["car","6b7f78"],p+Vector2(12.2,12.4),.04)
	Plots.cover(b,p+Vector2(5.6,14.6),1)
	Plots.cover(b,p+Vector2(-13.,14.),2)
	P.tube(at(b,p),[Vector3(-1.,.08,8.6),Vector3(3.,.08,9.8),Vector3(5.4,.08,8.4),Vector3(8.6,.08,10.),Vector3(11.,.08,8.2)],.07,"b9a578",5)
	# Sandbag post before the gate: they meant to hold this one.
	b.put(["bags"],p+Vector2(8.,17.),.1)
	b.put(["hydrant"],p+Vector2(-15.4,16.8),0.)
	b.put(["bodies"],p+Vector2(6.6,11.8),0.)
	var a=p
	Plots.fence(b,"palisade",[[a.x-20,a.y+17.6],[a.x-20,a.y-9.],[a.x+24.,a.y-9.4],[a.x+24.,a.y+16.]],[[13.,4.6],[60.,4.6],[84.,4.]])
	Plots.booth(b,p+Vector2(-17.4,14.4),0.)
	Plots.fence(b,"bollard",[[a.x-14.,a.y+18.4],[a.x+20.,a.y+18.4]],[[4.2,6.4],[16.4,6.4],[27.6,6.4]])
	b.keep(p+Vector2(0,4),Vector2(21.,15.))

# ---- chapel ----------------------------------------------------------------
static func headstone(g,n):
	var c=["8d8a80","7b786e","9a968a","6f6d66"][n%4]
	g.box(Vector3(0,.07,.1),Vector3(.9,.14,.5),c)
	if n%3==2:
		g.box(Vector3(0,.7,0),Vector3(.18,1.3,.16),c)
		g.box(Vector3(0,.95,0),Vector3(.7,.18,.16),c)
	else:
		g.box(Vector3(0,.48,0),Vector3(.7,.8,.18),c,Vector3(.08*sin(n*2.),0,.1*sin(n*3.)))
		g.rod(Vector3(0,.86,-.09),Vector3(0,.86,.09),.35,c,1.,12)
	g.solid(Vector3(0,.08,1.1),Vector3(.95,.26,1.9),"5d4a36" if n%4==1 else "5f6a3f",.7,Vector3.ZERO,8)

static func chapel(b,p):
	var white=Color("a8a292")
	b.ruin(p,0.,Vector2(-5,-8),Vector2(5,-8),[],white,3.6,1.4)
	b.ruin(p,0.,Vector2(-5,8),Vector2(-5,-8),[.7],white,3.2,1.4)
	b.ruin(p,0.,Vector2(5,-8),Vector2(5,8),[.3],white,3.2,1.4)
	b.ruin(p,0.,Vector2(-5,8),Vector2(5,8),[.5],white,3.,1.6)
	var g=wood(b,p)
	for i in 10:g.box(Vector3(i*1.-4.5,.02,0),Vector3(.98,.05,15.6),["6b543d","75604a","614b36"][i%3])
	g.box(Vector3(0,.06,.5),Vector3(1.5,.04,14.6),"7b3a30")
	# Roof beams left standing over the nave.
	for z in [-6.,-2.6,.8]:
		for s in [-1,1]:g.rod(Vector3(s*5.,3.3,z),Vector3(0,6.4,z),.13,"54422f",1.,5)
	g.rod(Vector3(0,6.4,-6.4),Vector3(0,6.4,1.4),.13,"54422f",1.,5)
	for k in 5:g.box(Vector3(-2.6,5.05,-5.8+k*1.4),Vector3(5.9 if k%2 else 4.4,.08,1.3),"6e4a3c" if k%2 else "5f4034",Vector3(0,0,.56))
	# Window with what is left of its colours, altar, candles.
	for k in 9:g.box(Vector3((k%3-1)*.55,2.3+(k/3)*.62,-7.84),Vector3(.5,.56,.08),["3f6f7c","a8863f","8a4a3a","5f7a56"][(k*5)%4])
	g.box(Vector3(0,.55,-6.4),Vector3(2.4,1.1,.9),"a8a292")
	g.box(Vector3(0,1.13,-6.4),Vector3(2.6,.08,1.1),"cfc7ad")
	g.box(Vector3(0,2.,-7.6),Vector3(.14,1.7,.14),"54422f")
	g.box(Vector3(0,2.3,-7.6),Vector3(.9,.14,.14),"54422f")
	b.low(p+Vector2(0,-6.4),0.,Vector2(1.2,.5))
	Plots.light(b,"embers",p+Vector2(1.6,-6.2),0.)
	for j in 5:
		for s in [-1,1]:
			if j==2 and s>0:continue
			var q=p+Vector2(s*2.9,j*2.1-3.4)
			g=wood(b,q,.06*sin(j*3.+s))
			g.box(Vector3(0,.45,0),Vector3(3.,.1,.5),"6b4c35")
			g.box(Vector3(0,.8,.28),Vector3(3.,.75,.08),"5f452f")
			for x in [-1.4,1.4]:g.box(Vector3(x,.45,.05),Vector3(.1,.9,.6),"5f452f")
			b.low(q,0.,Vector2(1.45,.3))
	# Bell tower, the one tall thing on the hill.
	var t=p+Vector2(-6.9,6.4)
	g=at(b,t)
	g.box(Vector3(0,3.6,0),Vector3(3.5,7.2,3.5),"a8a292")
	for y in [2.4,4.8]:g.box(Vector3(0,y,0),Vector3(3.6,.14,3.6),"8f8a7a")
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*1.5,8.3,z*1.5),Vector3(.42,2.2,.42),"a8a292")
	g.box(Vector3(0,7.25,0),Vector3(3.9,.2,3.9),"8f8a7a")
	g.box(Vector3(0,9.5,0),Vector3(3.9,.2,3.9),"8f8a7a")
	g.solid(Vector3(0,8.3,0),Vector3(1.3,1.2,1.3),"8a6a35",.55,Vector3.ZERO,12)
	g.solid(Vector3(0,11.9,0),Vector3(4.2,4.8,4.2),"4f5a5c",.02,Vector3(0,PI*.25,0),4)
	g.rod(Vector3(0,14.2,0),Vector3(0,15.4,0),.06,"b9a868",1.,5)
	g.box(Vector3(0,15.,0),Vector3(.6,.08,.08),"b9a868")
	g.box(Vector3(0,1.2,1.78),Vector3(1.2,2.2,.08),"5f452f")
	g.solid(Vector3(0,5.9,1.8),Vector3(1.3,.06,1.3),"cfc7ad",1.,Vector3(PI*.5,0,0),16)
	for v in [[.0,.3,0.],[.2,0,1.9]]:g.box(Vector3(v[0],5.9+v[1]*.6,1.85),Vector3(.07,.5,.03),"26333a",Vector3(0,0,v[2]))
	b.wall(t,0.,Vector2(1.8,1.8))
	# Graveyard to the right, and the trench beside it where the stones ran out.
	for j in 4:
		for i in 5:
			var q=p+Vector2(9.6+i*2.7,-6.4+j*4.1)
			if (i*3+j)%7==5 or not b.open(q,[.6,1.2],0.,.1):continue
			Plots.lay(b,"stone %d"%((i*5+j*3)%7),func(g2):headstone(g2,(i*5+j*3)%7),q,.06*sin(i*2.+j),"shells")
			b.low(q,0.,Vector2(.42,.24))
	Plots.shroud(b,p+Vector2(-14.6,-1.),.04,3,5)
	g=earth(b,p+Vector2(-14.6,-7.4))
	for k in 7:g.solid(Vector3(k*1.6-4.8,.25,.3*sin(k*2.)),Vector3(2.4,.9,1.9),["5d4a36","6b563f"][k%2],.4,Vector3(0,k,0),8)
	b.low(p+Vector2(-14.6,-7.4),0.,Vector2(5.4,.8))
	for v in [[-19.6,6.,.4],[-17.6,6.4,.2]]:
		var q=p+Vector2(v[0],v[1])
		g=wood(b,q,v[2])
		g.box(Vector3(0,.35,0),Vector3(.8,.6,2.1),"6b4c35")
		g.box(Vector3(.12,.7,.1),Vector3(.86,.1,2.16),"7a5a40",Vector3(0,.12,0))
		b.low(q,v[2],Vector2(.45,1.05))
	b.keep(p+Vector2(0,9.6),Vector2(1.8,4.))
	Plots.fence(b,"stone",[[p.x-22,p.y+12.6],[p.x-22,p.y-11.],[p.x+22,p.y-11.],[p.x+22,p.y+12.4],[p.x-22,p.y+12.6]],[[11.,4.],[46.,4.],[79.,4.],[113.,5.]])
	# Lychgate.
	var q=p+Vector2(0,12.5)
	g=wood(b,q)
	for s in [-1,1]:
		for z in [-.7,.7]:g.box(Vector3(s*2.3,1.3,z),Vector3(.2,2.6,.2),"54422f")
		g.box(Vector3(s*1.35,3.1,0),Vector3(3.1,.1,2.4),"6e4a3c",Vector3(0,0,-s*.5))
		b.low(q+Vector2(s*2.3,0),0.,Vector2(.14,.8))
	b.keep(p+Vector2(0,1),Vector2(23.,12.4))

# ---- substation ------------------------------------------------------------
static func transformer(g,n):
	var c="6f7f7c" if n<2 else "39383a"
	g.box(Vector3(0,.12,0),Vector3(4.2,.26,3.2),"8b8679")
	g.box(Vector3(0,1.3,0),Vector3(2.6,2.1,1.7),c)
	for s in [-1,1]:
		for k in 7:g.box(Vector3(k*.36-1.08,1.2,s*1.08),Vector3(.09,1.7,.42),Color(c).darkened(.12))
	for k in 3:
		for y in 5:g.solid(Vector3(k*.8-.8,2.5+y*.2,0),Vector3(.34-.03*y,.16,.34-.03*y),"7a4a35",.7,Vector3.ZERO,8)
		g.rod(Vector3(k*.8-.8,3.4,0),Vector3(k*.8-.8,3.75,0),.05,"9aa09b",1.,5)
	g.rod(Vector3(-1.1,2.75,-.5),Vector3(1.1,2.75,-.5),.27,Color(c).lightened(.06),1.,10)
	g.box(Vector3(0,1.5,1.33),Vector3(.5,.45,.03),"b08c3a")
	if n>1:
		g.box(Vector3(1.2,1.3,.9),Vector3(.9,1.6,.1),"2a2624",Vector3(.3,.6,.2))
		P.flakes(g,Vector3(0,2.38,0),Vector2(2.4,1.5),12,P.RUST)

static func substation(b,p):
	for v in [[-7.,-7.6,0],[-7.,.4,1],[-7.,8.4,2]]:
		var q=p+Vector2(v[0],v[1])
		Plots.lay(b,"transformer %d"%v[2],func(g):transformer(g,v[2]),q,PI*.5)
		b.wall(q,PI*.5,Vector2(1.8,1.4))
		if v[2]==2:
			P.stain(at(b,q),Vector3.ZERO,Vector2(9.,8.),"232124")
			Plots.light(b,"embers",q+Vector2(2.4,.8),0.)
		else:
			# Concrete blast walls between the machines.
			var g=earth(b,q+Vector2(0,4.))
			g.box(Vector3(0,1.5,0),Vector3(5.,3.,.34),"8b8679")
			b.wall(q+Vector2(0,4.),0.,Vector2(2.5,.2))
	# Bus bars on portals, one down.
	for k in 3:
		var q=p+Vector2(1.6,-9.+k*8.)
		var g=at(b,q)
		for s in [-1,1]:
			P.truss(g,Vector3(s*2.6,0,0),Vector3(s*2.6,5.4,0),.5,6,"7f8a88",.04)
			b.wall(q+Vector2(s*2.6,0),0.,Vector2(.3,.3))
		P.truss(g,Vector3(-2.6,5.2,0),Vector3(2.6,5.2,0),.5,6,"7f8a88",.04)
		for j in 3:
			for y in 4:g.solid(Vector3((j-1)*1.7,4.9-y*.2,0),Vector3(.32,.13,.32),"7a4a35",.8,Vector3.ZERO,8)
		if k<2:
			for j in 3:g.rod(Vector3((j-1)*1.7,4.1,0),Vector3((j-1)*1.7+(.4 if j==1 and k else 0.),4.1 if not(j==1 and k) else .1,8.),.035,"b9a868",1.,5)
	# Control room: windowless concrete with a steel door and cabinets inside.
	var c=p+Vector2(8.,8.6)
	var wall=Color("8f8d84")
	b.ruin(c,0.,Vector2(-3.4,-2.6),Vector2(3.4,-2.6),[],wall,2.9,1.2)
	b.ruin(c,0.,Vector2(-3.4,2.6),Vector2(-3.4,-2.6),[.5],wall,2.7,1.2)
	b.ruin(c,0.,Vector2(3.4,-2.6),Vector2(3.4,2.6),[],wall,2.7,1.2)
	b.ruin(c,0.,Vector2(-3.4,2.6),Vector2(3.4,2.6),[.3],wall,2.4,1.2)
	for k in 5:
		var g=at(b,c+Vector2(k*1.2-2.2,-1.9))
		g.box(Vector3(0,1.05,0),Vector3(1.1,2.1,.7),"5f6d6b")
		for j in 4:g.box(Vector3(-.3+(j%2)*.5,1.6-.35*(j/2),.37),Vector3(.3,.22,.02),"8a4a3a" if (k+j)%4==0 else "b9ae90")
		b.wall(c+Vector2(k*1.2-2.2,-1.9),0.,Vector2(.55,.4))
	for v in [[9.,-9.],[9.6,-5.4]]:b.put(["spool"],p+Vector2(v[0],v[1]),v[0])
	b.put(["hulk"],p+Vector2(7.6,.6),.4)
	b.put(["scrap"],p+Vector2(9.4,-1.6+5.),1.)
	Plots.fence(b,"palisade",[[p.x-11.4,p.y-13],[p.x-11.4,p.y+14.6],[p.x+12.,p.y+14.],[p.x+13.,p.y-13.],[p.x-11.4,p.y-13]],[[6.,4.],[40.,4.4],[64.,4.8],[90.,3.6]])
	b.put(["cone"],p+Vector2(13.4,2.),0.)
	b.keep(p,Vector2(12.,13.4))

# ---- the street under sheets -----------------------------------------------
# Houses wrapped whole to kill what was in the walls. Then the money ran out.
static func sheeted(b,p,yaw):
	if not b.open(p,[4.4,3.6],yaw,.1):
		b.missed.append(["sheeted",p])
		return
	var g=wood(b,p,yaw)
	var pair=[["8c4a38","b8ad92"],["3f6a70","b8ad92"],["a07a35","6b5a4a"]][int(absf(p.x+p.y))%3]
	for k in 9:
		var c=pair[k%2]
		var x=(k-4)*1.
		for s in [-1,1]:
			g.box(Vector3(x,1.5,s*(3.5+.06*sin(k*2.))),Vector3(1.01,3.,.12),c,Vector3(s*-.04,0,0))
			g.box(Vector3(x,3.95,s*1.85),Vector3(1.01,.12,4.05),Color(c).lightened(.05),Vector3(s*.47,0,0))
			g.solid(Vector3(x,.16,s*3.8),Vector3(1.05,.34,.4),"8d8266",.7,Vector3(0,.2*sin(k*3.),0),7)
		if k%2:g.box(Vector3(x+.5,1.5,3.6),Vector3(.05,2.9,.06),"4d4a45")
	for s in [-1,1]:
		for k in 7:
			var z=(k-3)*1.
			g.box(Vector3(s*4.5,1.5+(1.-absf(z)/3.6)*.85,z),Vector3(.12,3.+(1.-absf(z)/3.6)*1.7,1.01),pair[k%2])
			g.solid(Vector3(s*4.75,.16,z),Vector3(.4,.34,1.05),"8d8266",.7,Vector3.ZERO,7)
	# Zip door sprayed shut, warning board, gas bottles and their hose.
	g.box(Vector3(0,1.15,3.68),Vector3(1.3,2.2,.04),"2f2c2d",Vector3(.04,0,0))
	for t in [-1,1]:g.box(Vector3(0,1.3,3.74),Vector3(1.7,.14,.03),"8a2f25",Vector3(.04,0,t*.85))
	g.box(Vector3(2.4,1.2,3.8),Vector3(.9,.7,.05),"b08c3a",Vector3(-.1,0,0))
	g=at(b,p,yaw)
	for k in 3:
		g.rod(Vector3(-2.4-k*.42,0,4.5),Vector3(-2.4-k*.42,1.25,4.5),.18,["6f7f7c","8a6a35"][k%2],1.,10)
		g.solid(Vector3(-2.4-k*.42,1.32,4.5),Vector3(.2,.2,.2),P.RUST,.6,Vector3.ZERO,7)
	P.tube(g,[Vector3(-2.4,1.2,4.5),Vector3(-1.9,.1,5.),Vector3(-1.2,.06,4.6),Vector3(-1.4,.3,3.8)],.05,"2c2b2c",5)
	b.wall(p,yaw,Vector2(4.6,3.75))
	b.low(off(p,yaw,-2.8,4.5),yaw,Vector2(.7,.2))
	var q=off(p,yaw,0,6.4)
	if b.open(q,[1.5,.4],yaw,.1):b.put(["barrier"],q,yaw+.1)

# ---- plots that were there already -----------------------------------------
static func school(b):
	for v in [[53,-14.8,.04],[53,-30.4,-.03],[78.8,-26.,1.54]]:Plots.coach(b,Vector2(v[0],v[1]),v[2],int(v[0]))
	Plots.fence(b,"mesh",[[45.6,-46.6],[46.4,-12.4],[80.6,-10.8]],[[7.,3.6],[53.,4.6]])
	Plots.leaves(b,Vector2(65,-11.6),-.05,4.6)
	# Cots in the corner the buses close off from the road.
	for k in 5:Plots.cot(b,Vector2(59.+k*1.9,-25.8),0.,k)

static func trolleys(g,n):
	for k in 5:
		var x=k*.52-1.04
		g.box(Vector3(x,.72,0),Vector3(.86,.05,.6),"8d9693")
		for s in [-1,1]:
			g.box(Vector3(x,.95,s*.3),Vector3(.9,.05,.03),"9aa09b")
			for j in 4:g.box(Vector3(x-.3+j*.2,.83,s*.3),Vector3(.02,.24,.02),"8d9693")
			g.rod(Vector3(x-.3,.1,s*.26),Vector3(x+.3,.7,s*.26),.02,"8d9693",1.,4)
		g.box(Vector3(x+.46,1.08,0),Vector3(.06,.06,.64),"8a3f30" if (k+n)%2 else "3f6f7c")
	g.rod(Vector3(-1.5,.9,.34),Vector3(1.6,.95,.34),.035,"4d4a45",1.,4)

# Trolleys chained into a wall around the counter of whoever traded here.
static func shops(b):
	var c=Vector2(61.6,57.6)
	for k in 10:
		var a=k*TAU/10.+.35
		if k in [2,6,7]:continue
		var q=c+Vector2(cos(a)*6.2,sin(a)*4.7)
		var yaw=-a+PI*.5
		if not b.open(q,[1.3,.3],yaw,.05):continue
		Plots.lay(b,"trolleys %d"%(k%2),func(g):trolleys(g,k%2),q,yaw)
		b.low(q,yaw,Vector2(1.4,.32))
	var g=wood(b,c,-.5)
	for s in [-1,1]:g.box(Vector3(s*1.5,.5,0),Vector3(.2,1.,.7),"5f4833")
	g.box(Vector3(0,1.02,0),Vector3(3.6,.1,.95),"7a5a40")
	for k in 6:g.box(Vector3(k*.5-1.3,1.2,.1*sin(k*2.)),Vector3(.3,.28,.3),["8a4a3a","a8894e","5d7a68","62748a"][k%4],Vector3(0,k,0))
	for s in [-1,1]:g.rod(Vector3(s*1.7,0,-.5),Vector3(s*1.7,2.5,-.5),.05,"5f4833",1.,6)
	g.box(Vector3(0,2.45,.1),Vector3(4.,.06,1.9),"4f6a78",Vector3(.18,0,0))
	b.low(c,-.5,Vector2(1.8,.5))
	Plots.light(b,"embers",c+Vector2(1.6,1.8),0.)
	# Bays, arrows and planted islands of the car park.
	Plots.bays(b,Vector2(52.4,50.6),deg_to_rad(-30.),3)
	Plots.bays(b,Vector2(71.,60.4),deg_to_rad(-26.),4)
	Plots.bays(b,Vector2(48.6,60.6),0.,3,2.7,5.)
	Plots.arrow(b,Vector2(68.4,53.6),deg_to_rad(62.))
	Plots.arrow(b,Vector2(56.6,48.4),deg_to_rad(242.))
	Plots.cover(b,Vector2(65.6,63.),1)
	Plots.cover(b,Vector2(55.,60.6),2)
	Plots.fence(b,"kerb",[[43.6,48.],[41.6,64.4]],[[5.,6.]])
	Plots.fence(b,"brick",[[88.4,56.4],[88.,66.6],[75.4,75.8]],[[5.6,5.],[17.,4.]])

# The show homes were never built. Their ground took in the dead of four streets.
static func digging(b):
	Plots.fence(b,"hoard",[[-108,17.6],[-86,22.4],[-74.6,28.]],[[12.,5.],[28.,4.]])
	Plots.fence(b,"hoard",[[-66,33],[-63.4,46]],[[7.,4.]])
	Plots.shroud(b,Vector2(-75.4,47.6),.35,2,5)
	for k in 9:
		var q=off(Vector2(-75.4,47.6),.35,k*1.3-5.2,-3.6)
		if b.open(q,[.6,.5],0.,0.):earth(b,q).solid(Vector3(0,.3,0),Vector3(2.,1.1,1.7),["6b5138","5c4630"][k%2],.4,Vector3(0,k,0),8)
	b.low(off(Vector2(-75.4,47.6),.35,0,-3.6),.35,Vector2(5.4,.6))
	var p=Vector2(-86.6,48.4)
	if b.open(p,[2.2,1.6],.2,.1):
		var g=at(b,p,.2)
		var c="b0862f"
		for s in [-1,1]:
			g.box(Vector3(0,.5,s*1.15),Vector3(4.,.85,.6),"3a3836")
			for k in 9:g.box(Vector3(k*.46-1.84,.95,s*1.15),Vector3(.1,.08,.64),"55504a")
			for x in [-1.9,1.9]:g.rod(Vector3(x,.5,s*.85),Vector3(x,.5,s*1.45),.44,"3a3836",1.,12)
		g.box(Vector3(-.3,1.25,0),Vector3(3.2,.5,2.5),c)
		g.box(Vector3(-1.2,1.95,0),Vector3(1.6,1.1,2.4),Color(c).darkened(.08))
		g.box(Vector3(.5,2.2,.7),Vector3(1.4,1.6,1.1),"26333a")
		g.box(Vector3(.5,3.05,.7),Vector3(1.6,.12,1.3),c)
		g.rod(Vector3(1.,1.7,-.4),Vector3(4.2,4.2,-.4),.24,c,.8,6)
		g.rod(Vector3(4.2,4.2,-.4),Vector3(6.,1.5,-.4),.2,c,.8,6)
		g.rod(Vector3(1.6,1.5,-.4),Vector3(3.3,3.4,-.4),.09,"a7a798",1.,6)
		g.box(Vector3(6.,1.1,-.4),Vector3(.9,.9,1.1),"55504a",Vector3(0,0,.4))
		for k in 4:g.box(Vector3(6.2,.6,k*.3-.85),Vector3(.12,.35,.14),"8d9693",Vector3(0,0,.4))
		b.wall(p,.2,Vector2(2.2,1.5))

# The coach park behind the shops. The luggage stands in line, nobody came back.
static func coaches(b,p):
	for v in [[-4.,-10.4,.03],[9.6,-10.,-.04],[11.6,4.,1.52]]:Plots.coach(b,p+Vector2(v[0],v[1]),v[2],int(v[0]),"8f9a95" if v[1]>0. else "b08a2f")
	Plots.bays(b,p+Vector2(2.,-10.),PI*.5,3,3.6,11.)
	for j in 3:
		for i in 9:
			if (i*5+j*7)%8==3:continue
			var q=p+Vector2(i*1.15-10.8,j*1.5-3.6+.12*sin(i*2.+j))
			var tint=["6b4c35","4f6a78","8a4a3a","5d6b5a","8f8159"][(i+j*2)%5]
			P.suitcase(at(b,q,.3*sin(i*3.+j)),Vector3(0,.3,0),tint)
	b.low(p+Vector2(-6.2,-2.1),0.,Vector2(5.2,.2))
	b.low(p+Vector2(-6.2,-.6),0.,Vector2(5.2,.2))
	Plots.arrow(b,p+Vector2(4.6,-4.),PI*.5)
	Plots.arrow(b,p+Vector2(5.4,8.),-PI*.5)
	Plots.zebra(b,p+Vector2(-6.,-5.6),0.,4.6,1.6)
	Plots.cover(b,p+Vector2(4.2,2.4),2)
	Plots.strip_light(b,p+Vector2(-12.6,-5.),.8)
	var stop=p+Vector2(-8.4,8.6)
	if b.open(stop,[2.4,.9],0.,.1):
		var g=at(b,stop)
		for x in [-2.2,0.,2.2]:g.rod(Vector3(x,0,-.6),Vector3(x,2.4,-.6),.06,"6f7a7c",1.,6)
		g.box(Vector3(0,2.45,0),Vector3(5.,.12,1.9),"5f7a80",Vector3(.06,0,0))
		g.box(Vector3(-1.1,1.3,-.62),Vector3(2.1,1.7,.04),"3b535a")
		g.box(Vector3(.6,.5,-.2),Vector3(2.6,.1,.5),"8a7760")
		Plots.words(b,"ALL ABOARD AT 6",Vector3(stop.x,2.7,stop.y+.95),0.,.007)
		b.low(stop+Vector2(0,-.6),0.,Vector2(2.3,.15))
	Plots.fence(b,"brick",[[p.x-15,p.y+14.],[p.x-14.6,p.y-14.6],[p.x+16.,p.y-14.6],[p.x+16.6,p.y+14.]],[[14.,5.],[44.,6.],[72.,4.6]])
	b.keep(p+Vector2(-1.,-3.),Vector2(13.,10.))

static func park(b):
	Plots.fence(b,"rail",[[-47.4,33.4],[-46.4,45.],[-31.,47.],[-25.2,41.],[-25.6,31.4]],[[6.6,3.6],[20.,4.],[39.,4.]],.7)
	# Notes and candles for the missing along the fence.
	for k in 9:
		var q=Vector2(-45.+k*1.6,46.3+.18*k)
		var g=at(b,q)
		g.solid(Vector3(0,.12,.35),Vector3(.12,.24,.12),"cfc3a0",.9,Vector3.ZERO,6)
		if k%2:g.box(Vector3(0,.9,.24),Vector3(.36,.46,.02),["cfc7ad","b9ae90"][k%4/2],Vector3(0,0,.1*sin(k*2.)))
