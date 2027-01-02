extends RefCounted
# The plots of Silos that hold one scene each: the stockyard where people were
# sorted in cattle pens, the tunnel gardens where some lived on, the fort of
# straw bales, the ring of scarecrows, the row of dead harvesters.
const P=preload("res://old/landmark_parts.gd")
const Plots=preload("res://old/area_plots.gd")
const Pine=preload("res://old/area_pine_parts.gd")

static func at(b,p,yaw=0.,y=0.):return Plots.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Plots.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Plots.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)

static func furnish(b,parts):
	stockyard(b,Vector2(80,101))
	tunnels(b,Vector2(-118,76))
	fort(b,parts,Vector2(-82,-92))
	effigies(b,Vector2(-34,-30.6))
	for v in [[-8,107,-1.62],[4,107.6,-1.5],[16,107,-1.7]]:parts.harvester(b,Vector2(v[0],v[1]),v[2])
	elevator_yard(b)
	Plots.fence(b,"stone",[[-57,75],[-57.6,97.6],[-14,98.4],[-12.4,89]],[[13.,4.6],[38.,5.],[58.,4.]],1.2)
	Plots.fence(b,"mesh",[[21,49.4],[19.4,66.6],[29,77.6]],[[9.,4.6]],1.2)

static func elevator_yard(b):
	Plots.fence(b,"wire",[[-3.4,-46],[-2.8,-9.4],[12,-3.8],[34,-9.4],[46.4,-21.4],[49.6,-40]],[[5.,4.6],[33.5,9.],[50.,7.],[78.,5.],[105.,5.]],.9)
	Plots.leaves(b,Vector2(10.4,-4.4),-.36,7.)
	Plots.strip_light(b,Vector2(-1.4,-24),.6)
	Plots.strip_light(b,Vector2(30.6,-10.8),2.6)
	Plots.hatch(b,Vector2(7,-22.2),0.,Vector2(2.6,1.7))
	for v in [[13,-19,1.57],[24,-12.6,1.57]]:Plots.arrow(b,Vector2(v[0],v[1]),v[2])
	Plots.cover(b,Vector2(17.,-14.6),1)

# ---- stockyard -------------------------------------------------------------
static func stockyard(b,p):
	# Two rows of pens with an alley between; a letter on a board at each.
	for i in 5:
		for s in [-1,1]:
			var x=p.x+(i-2)*8.
			var y=p.y+s*5.6
			var c=Vector2(x,y)
			var n=i*2+(1 if s>0 else 0)
			# Side and outer rails; the alley side has a gate folded back.
			Plots.fence(b,"pen",[[x-4.,y-3.7],[x-4.,y+3.7]],[[3.7,2.6]] if i and (i+s)%2 else [],.6)
			if i==4:Plots.fence(b,"pen",[[x+4.,y-3.7],[x+4.,y+3.7]],[[3.7,2.6]] if s>0 else [],.6)
			Plots.fence(b,"pen",[[x-4.,y+s*3.9],[x+4.,y+s*3.9]],[[4.,2.6]] if n in [1,4,7,8] else [],.6)
			Plots.fence(b,"pen",[[x-4.,y-s*3.9],[x+4.,y-s*3.9]],[[4.,3.2]],.6)
			var g=wood(b,Vector2(x-1.9,y-s*3.9))
			for t in [-.4,.4]:g.box(Vector3(t,1.3,0),Vector3(.09,2.6,.09),"5f4833")
			g.box(Vector3(0,2.3,.06),Vector3(1.1,1.,.07),"cfc7ad")
			Plots.words(b,"ABCDEFGHJK"[n],Vector3(x-1.9,2.3,y-s*3.9+.12),0.,.011,"8a3f30")
			match n%5:
				0:for k in 4:Plots.cot(b,c+Vector2(k*1.5-2.3,s*1.6),.05*k,k)
				1:Plots.shroud(b,c+Vector2(0,s*1.2),0.,1,4)
				2:
					b.add(["trough"],c+Vector2(-1.4,s*2.),PI*.5,.2)
					b.add(["bales"],c+Vector2(2.,s*1.4),.3,.2)
				3:
					for k in 5:
						var q=c+Vector2(k*1.1-2.2,s*(2.2-.4*(k%2)))
						var g2=at(b,q,k*1.3)
						P.suitcase(g2,Vector3(0,.3,0),["6b4c35","4f6a78","8a4a3a","5d6b5a"][k%4])
					b.add(["bodies"],c+Vector2(.4,-s*.8),0.,.1)
				4:for k in 3:b.add(["bed" if k else "crates"],c+Vector2(k*2.-2.,s*1.6),.2*k,.1)
			P.stain(earth(b,c),Vector3.ZERO,Vector2(5.4,4.6),"4a3a2a",n)
	# Concrete alley with drains, straw trodden into it.
	for k in 14:
		var g=earth(b,p+Vector2(k*2.9-18.8,0))
		g.box(Vector3(0,.02,0),Vector3(2.86,.05,2.7),["8b8679","827d71","938e80"][k%3])
		if k%4==1:Plots.cover(b,p+Vector2(k*2.9-18.8,0),1)
	# Ramp onto a cattle lorry at the east end.
	var q=p+Vector2(25.,0)
	var g=wood(b,q)
	for k in 6:g.box(Vector3(k*.7-2.,.1+k*.17,0),Vector3(.68,.1,1.9),"6f5d48",Vector3(0,0,.24))
	for s in [-1,1]:
		for k in 3:g.rod(Vector3(-2.2,.5+k*.35,s*1.),Vector3(2.,1.45+k*.35,s*1.),.05,"7e7a70",1.,5)
	b.low(q,0.,Vector2(2.2,1.))
	q=p+Vector2(31.6,0)
	if b.open(q,[4.4,1.3],0.,.05):
		g=wood(b,q)
		g.box(Vector3(-.8,.95,0),Vector3(7.2,.2,2.3),"3b3a38")
		for s in [-1,1]:
			for y in 4:g.box(Vector3(-.8,1.35+y*.5,s*1.15),Vector3(7.2,.34,.07),["7a5a44","86654d"][y%2])
			for x in 5:g.box(Vector3(x*1.8-4.4,2.1,s*1.17),Vector3(.1,2.1,.08),"5f4833")
		g=at(b,q)
		g.box(Vector3(3.9,1.6,0),Vector3(1.9,1.9,2.2),"4f6a78")
		g.box(Vector3(4.4,2.1,0),Vector3(.95,.7,2.24),"26333a")
		for x in [-3.4,-2.3,3.6]:
			for s in [-1,1]:P.wheel(g,Vector3(x,.5,s*1.05),.5,.3)
		b.wall(q,0.,Vector2(4.8,1.25))
	# Auctioneer's stand over the alley, the loudhailers still on it.
	q=p+Vector2(-23.4,0)
	g=wood(b,q)
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*1.2,1.6,z*1.2),Vector3(.2,3.2,.2),"5f4833")
	g.box(Vector3(0,2.3,0),Vector3(2.8,.14,2.8),"7a5a40")
	g.box(Vector3(0,2.8,1.35),Vector3(2.8,.9,.1),"8a3f30")
	g.box(Vector3(0,4.4,0),Vector3(3.4,.14,3.4),"6e4a3c",Vector3(.12,0,0))
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*1.2,3.8,z*1.2),Vector3(.12,1.4,.12),"5f4833")
	for s in [-1,1]:P.horn(at(b,q),Vector3(s*.9,3.6,1.4),.3,0.,TAU,.2,"9aa09b")
	P.ladder(g,Vector3(-1.5,0,0),Vector3(-1.4,2.4,0),.5,6,"5f4833",Vector3.BACK)
	Plots.words(b,"KEEP LEFT",Vector3(q.x,2.82,q.y+1.42),0.,.008,"e0d6b8")
	b.low(q,0.,Vector2(1.3,1.3))
	Plots.strip_light(b,p+Vector2(-18.6,1.9),.4)
	b.keep(p,Vector2(21.,10.))

# ---- tunnel gardens --------------------------------------------------------
static func hoop(g,n):
	# Two metres of tunnel, its film torn away on the near side.
	var r=2.3
	for k in 8:
		var a=PI*k/8.
		var c=PI*(k+1)/8.
		g.rod(Vector3(cos(a)*r,sin(a)*r,0),Vector3(cos(c)*r,sin(c)*r,0),.05,"9aa09b",1.,5)
		if (k*3+n*5)%8>(4 if n%4 else 1):continue
		var m=(a+c)*.5
		g.box(Vector3(cos(m)*(r+.03),sin(m)*(r+.03),1.),Vector3(.03,r*.41,2.02),["a3ada0","949f93","b0b7a8"][(k+n)%3],Vector3(0,0,m))
	if n%3==0:
		for k in 3:g.box(Vector3(2.1+.2*k,.5,.4+k*.5),Vector3(.02,1.,.4),"a3ada0",Vector3(.2*k,.4,.5))
	g.rod(Vector3(0,r,0),Vector3(0,r,2.),.035,"9aa09b",1.,4)

static func bed(g,n):
	for s in [-1,1]:g.box(Vector3(s*.5,.16,0),Vector3(.07,.32,1.96),"6f5d48")
	g.box(Vector3(0,.13,0),Vector3(.95,.26,1.9),"4a3828")
	if n==3:return
	for k in 5:
		var p=Vector3(.12*sin(k*3.),.28,k*.38-.76)
		if n==1:
			g.rod(p,p+Vector3(0,1.,0),.02,"6f5d48",1.,3)
			for j in 3:g.solid(p+Vector3(.1*sin(j*2.),.4+j*.26,.08*cos(j*3.)),Vector3(.34,.26,.3),["55703a","6b7f3e"][j%2],.5,Vector3(0,j,0),5)
			g.solid(p+Vector3(.14,.5,.1),Vector3(.11,.11,.11),"a33c2a",.7,Vector3.ZERO,6)
		else:g.solid(p+Vector3(0,.1,0),Vector3(.4,.3,.4),["6f8a45","55703a","8a9050"][(k+n)%3],.4,Vector3(0,k,0),7)

static func tunnels(b,p):
	for i in 4:
		var x=p.x+(i-1.5)*6.1
		var long=8 if i!=2 else 6
		for k in long+1:
			var q=Vector2(x,p.y-9.+k*2.)
			if not b.area.inside(q):continue
			var burnt=i==1 and k in [5,6]
			if k<long and not burnt:Plots.lay(b,"hoop %d"%((k+i*2)%6),func(g):hoop(g,(k+i*2)%6),q,0.)
			# Sides hold but for the gaps where the film was cut.
			for s in [-1,1]:
				if k<long and not burnt and (k+i+s)%4!=1:b.low(q+Vector2(s*2.25,1.),0.,Vector2(.1,1.))
		for k in long:
			for s in [-1,1]:
				var q=Vector2(x+s*1.45,p.y-8.+k*2.)
				if (k+i*3+s)%5==0 or i==1 and k in [5,6]:continue
				if i==3 and k>2:
					if s>0 and k%2:Plots.cot(b,q,0.,k)
					elif k%3==0:b.add(["crates"],q,.1,.05)
					continue
				Plots.lay(b,"veg %d"%((k*3+i+s+1)%4),func(g):bed(g,(k*3+i+s+1)%4),q,0.,"shells")
	# Rain tanks, stove and table of those who stayed.
	var c=p+Vector2(0,13.6)
	for v in [[-9.6,.4],[-7.6,.6]]:
		var q=c+Vector2(v[0],v[1])
		var g=at(b,q)
		g.rod(Vector3.ZERO,Vector3(0,1.7,0),.8,"4f6a78",1.,14)
		for y in [.4,.85,1.3]:P.ring(g,Vector3(0,y,0),.81,.04,"3f5866",14)
		b.wall(q,0.,Vector2(.75,.75))
	var g=wood(b,c)
	g.box(Vector3(0,.78,0),Vector3(3.6,.1,1.),"7a5a40")
	for s in [-1,1]:
		g.box(Vector3(s*1.5,.38,0),Vector3(.12,.76,.8),"5f4833")
		g.box(Vector3(0,.44,s*1.),Vector3(3.4,.08,.35),"6f5d48")
	for k in 5:g.solid(Vector3(k*.6-1.2,.9,.2*sin(k*2.)),Vector3(.26,.12,.26),"b9ae90",.8,Vector3.ZERO,8)
	b.low(c,0.,Vector2(1.8,1.1))
	Plots.light(b,"embers",c+Vector2(4.4,.4),0.)
	b.put(["embers"],c+Vector2(4.4,.4),0.)
	b.put(["laundry"],c+Vector2(8.6,-.4),.2)
	Plots.fence(b,"stone",[[p.x-13.6,p.y-12.],[p.x-13.6,p.y+16.6],[p.x+13.6,p.y+17.],[p.x+13.6,p.y-12.],[p.x-13.6,p.y-12.]],[[14.,4.6],[42.,5.],[70.,4.6],[98.,4.]],1.)
	b.keep(p+Vector2(0,1),Vector2(12.6,14.6))

# ---- straw -----------------------------------------------------------------
static func fort(b,parts,p):
	# Two courses of round bales in a ring, a platform and a flag.
	for k in 17:
		if k in [3,4,11,12]:continue
		var a=k*TAU/17.
		var q=p+Vector2(cos(a),sin(a))*7.6
		var yaw=-a+PI*.5
		if not b.open(q,[.8,.7],yaw,.0):continue
		parts.lay(b,"bale %d"%(k%2),func(g):parts.bale(g,k%2),q,yaw)
		b.wall(q,yaw,Vector2(.85,.75))
		if k%3!=1 and sin(a)<.5:
			b.copy(b.stamps["bale %d"%(k%2)],b.shells,p+Vector2(cos(a+.1),sin(a+.1))*7.5,yaw+.1,1.42)
	var g=wood(b,p+Vector2(0,-3.4))
	for x in [-1,1]:
		for z in [-1,1]:g.box(Vector3(x*1.3,1.1,z),Vector3(.18,2.2,.18),"5f4833")
	for k in 6:g.box(Vector3(k*.5-1.25,2.2,0),Vector3(.46,.1,2.3),["7a5a40","6b4c35"][k%2])
	for s in [-1,1]:g.box(Vector3(0,2.8,s*1.1),Vector3(2.9,.12,.08),"6f5d48")
	g.rod(Vector3(1.3,2.,-1.),Vector3(1.3,6.6,-1.),.06,"6f5d48",1.,6)
	for k in 4:g.box(Vector3(1.75+k*.42,6.-.05*k,-1.+.1*sin(k*2.)),Vector3(.43,.9,.03),"8a3f30" if k%2 else "cfc7ad",Vector3(0,.3*sin(k*2.),0))
	P.ladder(g,Vector3(-1.5,0,.6),Vector3(-1.4,2.3,.6),.5,6,"5f4833",Vector3.BACK)
	b.low(p+Vector2(0,-3.4),0.,Vector2(1.4,1.1))
	for v in [[["bed"],-3.6,1.,.3],[["bed"],-3.8,3.2,.1],[["crates"],3.8,-1.8,.2],[["embers"],.4,1.8,0.],[["bags"],4.4,2.6,1.4],[["cart"],1.6,4.8,.4]]:
		var q=p+Vector2(v[1],v[2])
		if b.open(q,[.8,.6],v[3],.05):b.put(v[0],q,v[3])
	Plots.light(b,"embers",p+Vector2(.4,1.8),0.)
	# Dead that came as far as the straw.
	for k in 6:
		var q=p+Vector2.from_angle(k*1.05+.4)*(10.4+sin(k*3.))
		if b.open(q,[.5,.9],0.,.1) and b.area.inside(q):Plots.lay(b,"shroud %d"%(k%3),func(g2):Plots.corpse(g2,k%3),q,k*1.7)
	b.keep(p,Vector2(7.,7.))

# Scarecrows in the clothes of the family, all looking inwards.
static func effigies(b,p):
	for k in 7:
		var a=k*TAU/7.+.2
		var q=p+Vector2(cos(a)*4.4,sin(a)*3.8)
		var g=wood(b,q,-a-PI*.5)
		g.rod(Vector3.ZERO,Vector3(0,2.5,0),.07,"5f4833",1.,6)
		g.rod(Vector3(-.95,1.75,0),Vector3(.95,1.75,0),.05,"5f4833",1.,5)
		g.solid(Vector3(0,1.4,0),Vector3(.62,.95,.36),["4f6a78","8a4a3a","6d5b7a","5d6b5a"][k%4],.75,Vector3.ZERO,8)
		for s in [-1,1]:g.box(Vector3(s*.6,1.68,0),Vector3(.62,.24,.2),["4f6a78","8a4a3a","6d5b7a","5d6b5a"][k%4],Vector3(0,0,-s*.1))
		g.solid(Vector3(0,2.2,.03),Vector3(.36,.42,.36),"b9a578",.8,Vector3.ZERO,8)
		g.solid(Vector3(0,2.48,0),Vector3(.72,.2,.72),"8a6f3c",.5,Vector3.ZERO,9)
		for j in 4:g.box(Vector3(j*.12-.18,.85,.05),Vector3(.04,.3,.03),GRAINY[j%2],Vector3(0,0,.2*sin(j*3.)))
		b.low(q,0.,Vector2(.14,.14))
	var g=earth(b,p)
	g.solid(Vector3(0,.1,0),Vector3(2.4,.3,2.2),"2d2624",.5,Vector3.ZERO,10)
	Plots.light(b,"embers",p,0.)
const GRAINY=["c79a4a","b58a40"]
