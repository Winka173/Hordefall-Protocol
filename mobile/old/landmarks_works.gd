extends RefCounted
# Landmarks for yards, docks, rails, water and power. Ground at Y = 0, best side +Z.
const K=preload("res://old/landmark_parts.gd")

# Iron Yard. The shell the V8 came out of, stripped on stands beside bales.
static func donor(g):
	var paint="6c7a63"
	var primer="8b5a41"
	K.stain(g,Vector3(0,0,0),Vector2(5.9,3.4),"3b383d",.1)
	for x in [-1.62,1.35]:
		for s in [-1,1]:
			for i in 3:
				var a=Vector2.from_angle(i*TAU/3.+.5)*.24
				g.rod(Vector3(x+a.x,0,.78*s+a.y),Vector3(x,.5,.78*s),.03,"a43f2c",1.,5)
			g.rod(Vector3(x,.34,.78*s),Vector3(x,.62,.78*s),.05,K.CHROME,1.,7)
	for s in [-1,1]:
		g.box(Vector3(-.1,.7,.72*s),Vector3(4.6,.16,.14),K.IRON)
		g.solid(Vector3(-1.55,1.05,.92*s),Vector3(1.75,.62,.2),paint,.92)
		g.solid(Vector3(.25,.98,.95*s),Vector3(1.28,.72,.12),primer if s>0 else paint,.96)
		g.box(Vector3(.25,1.0,1.02*s),Vector3(1.1,.05,.03),Color(paint).darkened(.3))
		# Cut wheel arches with empty hubs behind them.
		K.ring(g,Vector3(1.62,.72,.95*s),.5,.055,paint,7,Vector3(0,0,1.),PI,TAU)
		g.rod(Vector3(1.62,.68,.55*s),Vector3(1.62,.68,.9*s),.15,K.RUST,1.,10)
		g.rod(Vector3(-1.62,.68,.55*s),Vector3(-1.62,.68,.96*s),.19,K.CAST,1.,12)
		K.bolts(g,Vector3(-1.62,.68,.96*s),.1,5,K.CHROME,.025,Vector3(0,0,s))
		g.box(Vector3(1.78,1.17,.86*s),Vector3(1.26,.18,.24),paint)
		g.rod(Vector3(.78,1.3,.86*s),Vector3(.32,1.92,.72*s),.05,paint)
		g.rod(Vector3(-.72,1.3,.88*s),Vector3(-.6,1.93,.74*s),.06,paint)
		K.tube(g,[Vector3(.32,1.92,.72*s),Vector3(-.6,1.93,.74*s)],.05,paint)
	g.box(Vector3(-.1,.72,0),Vector3(4.2,.1,1.4),"5b4a3d")
	for x in [-2.2,-.8,.62,2.3]:g.box(Vector3(x,.72,0),Vector3(.12,.18,1.6),K.RUST)
	g.box(Vector3(.66,1.08,0),Vector3(.08,.62,1.68),K.IRON)
	g.box(Vector3(.6,1.32,0),Vector3(.3,.1,1.62),"4a3b31")
	g.rod(Vector3(.36,1.36,.4),Vector3(.16,1.52,.4),.03,K.IRON)
	K.ring(g,Vector3(.12,1.55,.4),.2,.024,K.RUBBER,10,Vector3(-.6,.8,0).normalized())
	for z in [-.42,.42]:
		g.box(Vector3(-.36,.98,z),Vector3(.62,.2,.6),"7a5a40")
		g.box(Vector3(-.68,1.3,z),Vector3(.2,.62,.58),"7a5a40",Vector3(0,0,.2))
		for i in 3:g.solid(Vector3(-.42+.14*i,1.09,z+.12*sin(i*2.)),Vector3(.13,.05,.2),"c1ab80",.6,Vector3(0,i,0),5)
	g.solid(Vector3(-.14,1.97,0),Vector3(1.02,.09,1.62),paint,.92)
	K.flakes(g,Vector3(-.14,2.02,0),Vector2(.9,1.4),6,primer)
	g.box(Vector3(-1.62,1.36,0),Vector3(1.5,.05,1.62),primer)
	g.box(Vector3(-2.44,.92,0),Vector3(.12,.3,1.86),K.CHROME)
	# Empty bay: firewall loom, mounts, radiator support and a propped hood.
	for i in 5:K.tube(g,[Vector3(.72,1.2-.05*i,-.5+.22*i),Vector3(1.,.95,-.44+.2*i),Vector3(1.2,.84,-.5+.27*i)],.018,["b5472f",K.RUBBER,"c7a247","4c6b78",K.RUBBER][i],4)
	g.box(Vector3(2.36,1.03,0),Vector3(.1,.5,1.6),K.IRON)
	for i in 6:g.box(Vector3(2.4,.88+.07*i,0),Vector3(.05,.025,1.1),K.CAST)
	for s in [-1,1]:g.rod(Vector3(2.38,1.05,.62*s),Vector3(2.46,1.05,.62*s),.13,K.SOOT if s<0 else "cfc59a",1.,9)
	g.box(Vector3(1.32,1.95,-.1),Vector3(1.3,.05,1.56),paint,Vector3(0,0,.98))
	g.box(Vector3(1.36,1.91,-.1),Vector3(.95,.05,.12),Color(paint).darkened(.35),Vector3(0,0,.98))
	g.rod(Vector3(2.1,1.12,.7),Vector3(1.62,2.24,.6),.02,K.CHROME,1.,4)
	# Crushed bales: folded sheet layers in their old body colours.
	for v in [[Vector3(-3.55,0,-.35),.16,0],[Vector3(-3.42,.78,-.42),-.12,1],[Vector3(-3.6,0,1.02),.42,2]]:
		var old=K.turn(g,v[0],Vector3(0,v[1],.02*v[2]))
		for i in 4:
			var c=["8c4636","5d7270","a07a3a","78766a","6b4b3a","93866c"][(i*2+v[2])%6]
			g.solid(Vector3(.05*sin(i*2.+v[2]),.1+.185*i,.04*cos(i*3.)),Vector3(1.36-.06*(i%2),.2,1.08+.05*((i+1)%2)),c,.95,Vector3(.05*sin(i*3.),.05*cos(i*2.),.04*sin(i*5.)),7)
			for k in 3:g.box(Vector3(-.42+.4*k,.1+.185*i,.545),Vector3(.26,.07,.05),Color(c).darkened(.25*(k%2)+.1),Vector3(0,.2*sin(i+k*2.),.15*sin(k*3.+i)))
		for k in 2:g.box(Vector3(-.32+.64*k,.38,0),Vector3(.04,.79,1.16),K.IRON)
		g.frame=old

# Dry Dock. The crane tripped mid-lift and dropped a box on its corner.
static func dock_crane(g):
	var paint="a5532f"
	var pale="c29a55"
	var steel="5c5c58"
	for s in [-1,1]:
		g.box(Vector3(0,.06,1.42*s),Vector3(5.2,.12,.16),K.CAST)
		for i in 7:g.box(Vector3(-2.4+.8*i,.03,1.42*s),Vector3(.2,.07,.7),"5b4635")
		g.box(Vector3(0,.48,1.42*s),Vector3(3.3,.36,.42),paint)
		for x in [-1.25,-.75,.75,1.25]:g.rod(Vector3(x,.24,1.42*s-.14),Vector3(x,.24,1.42*s+.14),.2,steel,1.,10)
		for x in [-1.3,1.3]:
			g.rod(Vector3(x,.6,1.42*s),Vector3(x*.72,2.72,.95*s),.15,paint,.85,8)
			g.solid(Vector3(x,.7,1.42*s),Vector3(.5,.22,.5),steel,.8)
		g.rod(Vector3(-1.2,.75,1.4*s),Vector3(1.,2.6,.98*s),.055,steel)
		g.rod(Vector3(1.2,.75,1.4*s),Vector3(-1.,2.6,.98*s),.055,steel)
	g.box(Vector3(0,2.82,0),Vector3(2.5,.24,2.5),steel)
	g.solid(Vector3(0,3.02,0),Vector3(1.7,.2,1.7),K.IRON,1.,Vector3.ZERO,14)
	K.ladder(g,Vector3(-1.62,.3,.2),Vector3(-1.28,2.9,.2),.42,9,pale,Vector3.BACK)
	# Slewing house, cab with blown glazing, ballast and winch drum.
	var old=K.turn(g,Vector3(0,3.12,0),Vector3(0,-.12,0))
	g.box(Vector3(-.55,.72,0),Vector3(2.35,1.35,1.72),paint)
	g.box(Vector3(-.55,1.44,0),Vector3(2.5,.12,1.86),steel)
	for i in 6:g.box(Vector3(-1.55+.4*i,1.52,0),Vector3(.05,.06,1.8),"7d3f28")
	K.flakes(g,Vector3(-.55,1.52,0),Vector2(2.,1.5),8,K.RUST,Vector3.ZERO,.3)
	for i in 5:g.box(Vector3(-.95,.45+.13*i,.875),Vector3(.95,.06,.03),K.IRON)
	g.box(Vector3(-1.9,.62,0),Vector3(.55,1.05,1.84),"78746a")
	for i in 3:g.box(Vector3(-2.19,.32+.3*i,0),Vector3(.03,.06,1.6),K.WARN)
	g.box(Vector3(.95,.72,.62),Vector3(1.02,1.3,.92),pale)
	g.box(Vector3(1.0,.95,.64),Vector3(1.03,.66,.96),"2d3a3b")
	for x in [.52,1.44]:g.box(Vector3(x,.95,1.1),Vector3(.07,.72,.05),pale)
	for k in 3:g.solid(Vector3(.72+.26*k,.72,1.125),Vector3(.25,.22+.12*(k%2),.02),"88a09d",0.,Vector3.ZERO,4)
	g.box(Vector3(.95,1.42,.62),Vector3(1.12,.09,1.02),steel)
	g.rod(Vector3(-.2,1.7,-.5),Vector3(-.2,1.7,.5),.3,K.IRON,1.,12)
	for i in 7:g.rod(Vector3(-.2,1.7,-.4+.12*i),Vector3(-.2,1.7,-.36+.12*i),.32,"8a7f6a",1.,12)
	# Lattice jib, A-frame and stays.
	var root=Vector3(.85,.55,-.25)
	var tip=Vector3(5.1,4.15,-.25)
	K.truss(g,root,tip,.62,9,paint,.06,.52)
	for i in 3:g.box(root.lerp(tip,.3+.27*i),Vector3(.5,.12,.62),K.BONE if i%2 else "8d4329",Vector3(0,0,.7))
	g.box(tip,Vector3(.46,.3,.44),steel,Vector3(0,0,.7))
	var apex=Vector3(-.75,3.45,-.25)
	for s in [-1,1]:
		g.rod(Vector3(.2,1.5,-.25+.6*s),apex+Vector3(0,0,.14*s),.07,paint)
		g.rod(Vector3(-1.6,1.45,-.25+.6*s),apex+Vector3(0,0,.14*s),.05,paint)
		g.rod(apex+Vector3(0,0,.14*s),tip+Vector3(-.1,.15,.12*s),.022,K.CHROME,1.,4)
	g.rod(apex,Vector3(-.2,1.9,-.1),.02,K.CHROME,1.,4)
	g.solid(apex,Vector3(.36,.3,.44),steel,.8)
	g.solid(tip+Vector3(.1,.32,0),Vector3(.2,.26,.2),"e04a30",.8)
	for s in [-1,1]:g.rod(tip+Vector3(.12,-.1,.08*s),tip+Vector3(.12,-3.05,.08*s),.018,K.CHROME,1.,4)
	g.solid(tip+Vector3(.12,-3.2,0),Vector3(.34,.44,.3),K.WARN,.8)
	K.ring(g,tip+Vector3(.12,-3.58,0),.16,.045,K.IRON,9,Vector3.BACK,-1.2,3.6,6)
	g.frame=old
	# Container on its corner, one door torn off, crates in the mouth.
	old=K.turn(g,Vector3(4.75,1.12,.45),Vector3(.06,.32,-.2))
	box_container(g,Vector3(3.6,1.8,1.72),"47665f")
	g.frame=old
	g.box(Vector3(6.35,.1,1.75),Vector3(.9,.07,1.6),"3d5851",Vector3(.05,.4,.06))
	K.crate(g,Vector3(6.72,0,.55),Vector3(.72,.55,.6),"7d6240",.5)
	K.crate(g,Vector3(7.05,0,1.2),Vector3(.55,.42,.5),"626246",1.1)
	for i in 6:g.solid(Vector3(3.1+.35*i,.05,-.7+.24*sin(i*2.)),Vector3(.4,.1,.3),"6d6a62",.5,Vector3(.1,i,.1),5)

# Origin at the centre. Doors face +X.
static func box_container(g,size,paint):
	var dark=Color(paint).darkened(.3)
	g.box(Vector3.ZERO,size,paint)
	var n=int(size.x/.27)
	for s in [-1,1]:
		for i in n:g.box(Vector3(-size.x*.5+(i+.5)*size.x/n,0,size.z*.5*s),Vector3(.12,size.y*.88,.07),dark if i%2 else paint)
		g.box(Vector3(0,size.y*.5*s,0),Vector3(size.x+.05,.1,size.z+.08),dark)
		for x in [-1,1]:g.box(Vector3(x*size.x*.5,0,s*size.z*.5),Vector3(.14,size.y+.08,.14),dark)
	for i in 7:g.box(Vector3(-size.x*.5+(i+.5)*size.x/7.,size.y*.52,0),Vector3(.1,.05,size.z*.94),Color(paint).lightened(.08))
	K.flakes(g,Vector3(0,size.y*.55,0),Vector2(size.x*.9,size.z*.8),7,K.RUST,Vector3.ZERO,.3)
	g.box(Vector3(size.x*.505,0,-size.z*.24),Vector3(.04,size.y*.9,size.z*.44),paint)
	g.box(Vector3(size.x*.502,0,size.z*.24),Vector3(.04,size.y*.88,size.z*.44),K.SOOT)
	for z in [-.34,-.14]:g.rod(Vector3(size.x*.535,-size.y*.46,z*size.z),Vector3(size.x*.535,size.y*.46,z*size.z),.025,K.CHROME,1.,5)
	g.box(Vector3(-size.x*.22,size.y*.18,size.z*.54),Vector3(size.x*.3,.24,.02),K.BONE)

# Line Nine. Platform end with the signal frozen at danger over the rails.
static func signal_post(g):
	var tile="7f8478"
	var cream="b5ab8c"
	g.box(Vector3(0,.3,0),Vector3(6.6,.6,2.2),"696259")
	g.box(Vector3(0,.62,0),Vector3(6.7,.08,2.3),tile)
	for i in 6:
		for j in 2:
			if (i*2+j)%5!=2:g.box(Vector3(-2.75+1.1*i,.67,-.52+.94*j),Vector3(1.05,.03,.9),["8d9284","787d71"][(i+j)%2])
	for i in 11:g.box(Vector3(-3.+.6*i,.675,1.02),Vector3(.55,.03,.2),K.WARN if i!=6 else "6b6048")
	for i in 3:g.box(Vector3(3.55+.28*i,.45-.17*i,0),Vector3(.3,.18,1.5),"77705f")
	g.solid(Vector3(-2.9,.3,1.25),Vector3(.7,.55,.35),"5f584e",.5,Vector3(.2,.3,0),6)
	# Shelter with a sagging glazed roof, route map and bench.
	for x in [-2.7,.3]:
		for z in [-.85,.5]:g.rod(Vector3(x,.65,z),Vector3(x,3.02 if z<0 else 2.75,z),.055,"4c5f63",1.,7)
	for i in 5:
		if i==3:continue
		g.box(Vector3(-2.45+.62*i,2.95,-.16),Vector3(.57,.05,1.75),"6d8a88" if i%2 else "5b7576",Vector3(.2,0,0))
	for i in 6:g.box(Vector3(-2.76+.62*i,2.97,-.16),Vector3(.06,.08,1.85),"4c5f63",Vector3(.2,0,0))
	g.box(Vector3(-1.2,1.72,-.88),Vector3(2.9,1.6,.05),"33484b")
	for i in 4:g.box(Vector3(-2.6+.93*i,1.72,-.85),Vector3(.06,1.65,.05),"4c5f63")
	g.box(Vector3(-1.66,1.85,-.83),Vector3(.8,.92,.03),cream)
	K.tube(g,[Vector3(-1.98,2.1,-.8),Vector3(-1.7,1.95,-.8),Vector3(-1.55,1.66,-.8),Vector3(-1.34,1.6,-.8)],.022,"b5412c",4)
	K.tube(g,[Vector3(-1.98,1.66,-.8),Vector3(-1.72,1.72,-.8),Vector3(-1.5,2.1,-.8),Vector3(-1.34,2.14,-.8)],.022,"4c7a88",4)
	for i in 3:g.box(Vector3(-1.2,1.12,-.62+.15*i),Vector3(2.3,.05,.12),K.PLANK)
	for x in [-2.1,-.3]:g.box(Vector3(x,.88,-.47),Vector3(.08,.46,.42),K.IRON)
	K.suitcase(g,Vector3(-.35,.68,.32),"7b4f38",Vector3(0,.5,0))
	# Round platform clock stopped at ten past four.
	g.rod(Vector3(1.05,.65,-.5),Vector3(1.05,3.2,-.5),.07,K.IRON,.85,8)
	g.rod(Vector3(1.05,3.4,-.62),Vector3(1.05,3.4,-.38),.42,K.IRON,1.,16)
	g.rod(Vector3(1.05,3.4,-.39),Vector3(1.05,3.4,-.36),.36,"ded5b8",1.,16)
	g.box(Vector3(1.14,3.36,-.345),Vector3(.24,.045,.014),K.SOOT,Vector3(0,0,-.5))
	g.box(Vector3(1.1,3.53,-.345),Vector3(.03,.28,.014),K.SOOT,Vector3(0,0,-.34))
	# Main signal: plinth, lattice mast, hooded aspects, route feather, ladder.
	g.solid(Vector3(2.45,.86,-.35),Vector3(.95,.42,.95),K.STONE,.86)
	K.truss(g,Vector3(2.45,1.,-.35),Vector3(2.45,5.5,-.35),.4,8,"6f726a",.035,.9)
	K.ladder(g,Vector3(2.45,.7,-.95),Vector3(2.45,5.2,-.68),.36,14,K.CAST)
	g.box(Vector3(2.45,4.62,-.2),Vector3(1.05,.06,1.1),K.IRON)
	for x in [1.95,2.95]:
		K.tube(g,[Vector3(x,4.65,.32),Vector3(x,5.4,.32),Vector3(x,5.4,-.68)],.022,K.WARN,4)
	for v in [[2.2,5.35,0],[2.78,4.0,2]]:
		g.solid(Vector3(v[0],v[1],.02),Vector3(.62,1.56,.09),K.SOOT,1.,Vector3.ZERO,8)
		g.box(Vector3(v[0],v[1],.1),Vector3(.4,1.32,.16),K.IRON)
		for i in 3:
			var y=v[1]+.42-.42*i
			g.rod(Vector3(v[0],y,.17),Vector3(v[0],y,.2),.13,["e6432c","dca33a","5fae5b"][i] if i==v[2] else ["4f2622","594a25","2c4430"][i],1.,10)
			K.ring(g,Vector3(v[0],y,.29),.15,.028,K.RUBBER,8,Vector3.BACK,0.,PI)
	for i in 4:g.solid(Vector3(2.2+.13*i,6.22+.13*i,.05),Vector3(.13,.13,.1),"e8dfb8" if i<2 else K.CAST,.9)
	g.box(Vector3(2.45,2.55,-.08),Vector3(.62,.5,.05),cream)
	g.box(Vector3(2.45,2.55,-.05),Vector3(.38,.09,.02),K.SOOT)
	K.tube(g,[Vector3(2.62,4.6,-.3),Vector3(2.9,3.,-.2),Vector3(2.72,1.4,-.2),Vector3(3.05,.72,.1)],.028,K.RUBBER,5)

# Spillway. One leaf jammed half open; the river keeps pushing under it.
static func sluice(g):
	var wall="8d877a"
	var steel="55696a"
	var pale="b9ae8f"
	K.stain(g,Vector3(0,0,1.7),Vector2(4.6,2.8),"30484e",.1)
	K.stain(g,Vector3(-.2,.014,1.55),Vector2(3.2,1.7),"46656a",.25)
	for i in 7:g.solid(Vector3(-1.1+.36*i,.05,.72+.16*sin(i*2.)),Vector3(.34,.08,.5),"a9bfb8",.3,Vector3(0,i*.7,0),5)
	for x in [-2.4,0.,2.4]:
		g.box(Vector3(x,1.7,-.35),Vector3(.72 if x else .6,3.4,2.5),wall)
		g.solid(Vector3(x,1.7,.95),Vector3(.72 if x else .6,3.4,.6),wall,.95,Vector3.ZERO,8)
		g.box(Vector3(x,3.46,-.2),Vector3(.88,.16,2.95),"a39b8a")
		g.box(Vector3(x,.5,-.25),Vector3(.78 if x else .66,.85,2.66),"5c6153")
		for i in 3:g.solid(Vector3(x+.18*sin(i*3.),2.6-.55*i,1.262),Vector3(.24,.5,.02),"6b6d5e",.5,Vector3(0,0,.1*i),6)
		for i in 4:g.box(Vector3(x,.85+.6*i,1.27),Vector3(.34,.05,.03),K.BONE if i<3 else "a7402d")
	# Left leaf jammed at half height, right leaf shut.
	for side in [-1,1]:
		var x=1.2*side
		var y=1.72 if side<0 else 1.12
		g.box(Vector3(x,y,.18),Vector3(1.86,1.9,.12),steel)
		for i in 4:g.box(Vector3(x,y-.75+.5*i,.3),Vector3(1.86,.12,.2),Color(steel).darkened(.2))
		for k in [-.55,.55]:g.box(Vector3(x+k,y,.3),Vector3(.12,1.9,.18),Color(steel).darkened(.12))
		K.flakes(g,Vector3(x,y-.4,.25),Vector2(1.6,.9),6,K.RUST,Vector3(1.57,0,0),.3)
		g.box(Vector3(x,y-.98,.2),Vector3(1.86,.09,.2),K.RUBBER)
		for k in [-.55,.55]:
			g.rod(Vector3(x+k,y+.9,.2),Vector3(x+k,4.9,.2),.055,K.CHROME,1.,7)
			for i in 5:g.rod(Vector3(x+k,3.62+.24*i,.2),Vector3(x+k,3.68+.24*i,.2),.075,K.CAST,1.,7)
			g.solid(Vector3(x+k,3.95,.2),Vector3(.42,.42,.42),K.WARN,.8)
		g.rod(Vector3(x-.55,3.95,.2),Vector3(x+.55,3.95,.2),.07,K.CAST,1.,7)
		# Motor on the shut leaf; the jammed one was being cranked by hand.
		if side>0:
			g.rod(Vector3(x-.32,4.02,-.15),Vector3(x+.32,4.02,-.15),.24,"4b5d50",1.,10)
			for i in 5:g.rod(Vector3(x-.26+.13*i,4.02,-.15),Vector3(x-.22+.13*i,4.02,-.15),.265,K.IRON,1.,10)
		else:
			K.ring(g,Vector3(x,4.1,.72),.5,.05,"a7402d",14,Vector3.BACK)
			for i in 5:g.rod(Vector3(x,4.1,.72),Vector3(x+.5*cos(i*TAU/5.),4.1+.5*sin(i*TAU/5.),.72),.032,"a7402d")
			g.rod(Vector3(x,4.1,.2),Vector3(x,4.1,.78),.06,K.CAST,1.,7)
	# Catwalk with one rail kicked out, control box and tide staff.
	for i in 9:g.box(Vector3(-2.7+.67*i,3.62,-.95),Vector3(.63,.06,.95),K.IRON if i!=5 else "4f3a30",Vector3(0,0,.0 if i!=5 else .25))
	for i in 5:
		if i==3:continue
		g.rod(Vector3(-2.7+1.35*i,3.64,-1.4),Vector3(-2.7+1.35*i,4.6,-1.4),.035,K.WARN)
	for y in [4.15,4.58]:
		g.rod(Vector3(-2.7,y,-1.4),Vector3(0.,y,-1.4),.032,K.WARN)
		g.rod(Vector3(0.,y,-1.4),Vector3(1.6,y-.35,-1.55),.032,K.WARN)
	g.box(Vector3(2.55,4.05,-.4),Vector3(.5,.85,.4),"7d8172")
	g.box(Vector3(2.55,4.12,-.19),Vector3(.36,.45,.02),K.SOOT)
	for i in 4:g.solid(Vector3(2.44+.22*(i%2),4.02+.2*(i/2),-.17),Vector3(.08,.08,.03),["d8452d","d8a03a","4f7c53","4f7c53"][i],.9)
	# Drift: branches, a car door and a drum wedged against the open bay.
	for i in 6:g.rod(Vector3(-2.1+.34*i,.05+.05*i,1.15+.2*sin(i*2.)),Vector3(-1.5+.3*i,.4+.12*(i%3),.45+.2*cos(i*3.)),.055,"5a4431",.4,5)
	g.box(Vector3(-1.75,.42,1.1),Vector3(1.05,.75,.08),"8f4a37",Vector3(.7,.5,.3))
	g.box(Vector3(-1.72,.68,1.02),Vector3(.8,.32,.09),"394a4c",Vector3(.7,.5,.3))
	g.rod(Vector3(-.75,.3,1.35),Vector3(-.2,.36,1.75),.3,"9b3c2b",1.,12)
	g.rod(Vector3(-.56,.32,1.49),Vector3(-.42,.335,1.59),.31,"d1b684",1.,12)

# Silos. The auger ran until the bin burst and the grain buried its feet.
static func auger(g):
	var red="9c4631"
	var grain="c89f4e"
	var foot=Vector3(-3.1,.62,.35)
	var head=Vector3(2.35,5.05,-.35)
	var axis=(head-foot).normalized()
	g.rod(foot-axis*.35,head,.24,"a7a594",1.,10)
	for i in 6:g.rod(foot+axis*(.9+1.06*i),foot+axis*(1.02+1.06*i),.275,"77766c",1.,10)
	for i in 3:g.rod(foot+axis*(1.5+1.7*i),foot+axis*(1.95+1.7*i),.248,K.RUST,1.,10)
	# Lapped seams, dents, chipped bands and dust caked under the joints.
	var along=K.turn(g,foot,Vector3.ZERO)
	g.frame=along*Transform3D(Basis(axis,Vector3.BACK.cross(axis).normalized(),Vector3.BACK).orthonormalized(),foot)
	for i in 6:
		g.box(Vector3(.45+1.06*i,.0,.232),Vector3(.9,.02,.02),"7d7b6f")
		K.grime(g,Vector3(.62+1.06*i,.04,.246),Vector3(1.36+1.06*i,.04,.246),.17,4,"6b5a43")
	K.flakes(g,Vector3(3.,.246,0),Vector2(5.8,.26),17,K.RUST,Vector3.ZERO,.17)
	K.flakes(g,Vector3(3.,.02,.246),Vector2(5.8,.24),13,K.RUST,Vector3(PI*.5,0,0),.14)
	for v in [[1.25,.17],[3.4,.15],[4.6,.19]]:g.solid(Vector3(v[0],.19,.1),Vector3(.42,v[1],.3),"86847a",.6,Vector3(.4,0,.1),7)
	g.frame=along
	# Trussed underframe, axle, wheels and the winch cable that tilts it.
	var low=Vector3(0,-.75,0)
	K.tube(g,[foot+axis*.5,foot+axis*2.6+low,foot+axis*5.4+low*.8,head-axis*.3],.055,red)
	for i in 5:
		g.rod(foot+axis*(1.2+1.1*i),foot+axis*(1.75+1.1*i)+low*(.62+.1*(i%2)),.03,red)
		g.rod(foot+axis*(1.75+1.1*i)+low*(.62+.1*(i%2)),foot+axis*(2.3+1.1*i),.03,red)
	for s in [-1,1]:
		g.rod(Vector3(-.2,.46,1.15*s),foot+axis*4.3+low*.4,.06,red,.8)
		g.rod(Vector3(-.2,.46,1.15*s),foot+axis*1.6,.05,red,.8)
		var old=K.turn(g,Vector3(-.2,.46,1.22*s),Vector3(0,PI*.5,0))
		K.wheel(g,Vector3.ZERO,.46,.26,red,.0 if s>0 else .16)
		g.frame=old
	g.rod(Vector3(-.2,.46,-1.2),Vector3(-.2,.46,1.2),.06,K.IRON)
	# Drive: belt guard and motor near the head, spout with a torn sock.
	g.solid(head+Vector3(.08,.05,0),Vector3(.62,.5,.62),red,.8,Vector3(0,0,.7))
	g.rod(head-axis*.75+Vector3(0,.42,0),head-axis*.2+Vector3(0,.42,0),.19,"4d5b55",1.,9)
	g.box(head+Vector3(.18,.22,.34),Vector3(.36,.72,.1),K.WARN,Vector3(0,0,.7))
	g.rod(head+Vector3(.12,-.12,0),head+Vector3(.36,-.95,.02),.2,"8d8b7c",.86,9)
	g.solid(head+Vector3(.42,-1.24,.02),Vector3(.4,.65,.4),"5f6150",.72,Vector3(.05,0,.2),8,Vector3(0,0,0))
	# Wind-split bin skirt and the spilled cone below the spout.
	g.solid(Vector3(2.95,.62,-.1),Vector3(3.3,1.35,2.75),grain,.09,Vector3.ZERO,11,Vector3(-.12,0,.05))
	g.solid(Vector3(2.35,.22,.85),Vector3(2.6,.5,1.7),"d6b065",.2,Vector3(0,.4,0),9)
	K.stain(g,Vector3(2.3,.01,.2),Vector2(5.,3.7),"a5853f",.8)
	# Slumped faces, runnels and loose kernels break up the cone.
	for i in 13:
		var a=i*TAU/13.+.2
		var r=.55+.5*absf(sin(i*2.7))
		g.solid(Vector3(2.92+r*1.35*cos(a),.95-.62*r,-.08+r*1.15*sin(a)),Vector3(.75,.2,.42),["d6b065","b98f42","c89f4e"][i%3],.5,Vector3(.5*sin(a),-a,-.62*cos(a)*.7),6)
	for i in 26:
		var a=i*2.4
		K.scab(g,Vector3(2.5+(1.75+.55*sin(i*3.1))*cos(a),.022,.1+(1.5+.4*cos(i*2.3))*sin(a)),.3+.2*absf(sin(i)),.2,"c89f4e" if i%3 else "d6b065",i,a)
	for i in 7:
		var a=2.3+i*.36
		g.box(Vector3(2.95+1.62*cos(a),.62+.1*(i%2),-.1+1.36*sin(a)),Vector3(.62,1.25-.13*(i%3),.05),"9a9a8c" if i%2 else "858578",Vector3(.1*sin(i*2.),-a+PI*.5,0))
	g.rod(Vector3(3.2,1.02,.42),Vector3(3.75,2.02,.6),.03,K.PLANK)
	g.box(Vector3(3.08,.82,.38),Vector3(.36,.44,.05),K.CAST,Vector3(-.2,0,-.5))
	# Hopper at the foot, sacks and a dropped scoop.
	g.solid(Vector3(-3.35,.45,.42),Vector3(.75,.62,.75),red,1.9,Vector3.ZERO,4)
	g.solid(Vector3(-3.35,.72,.42),Vector3(1.25,.08,1.25),grain,.8,Vector3.ZERO,4)
	for s in [-1,1]:g.box(Vector3(-3.35+.62*s,.3,.42),Vector3(.08,.6,1.1),K.IRON)
	K.grime(g,Vector3(-3.95,.66,1.02),Vector3(-2.75,.66,1.02),.3,7,"5f3426")
	K.flakes(g,Vector3(-3.35,.5,1.0),Vector2(1.,.3),6,"b3a27a",Vector3(PI*.5,0,0),.12)
	for i in 5:
		var q=Vector3(-2.45+.62*(i%3),.2+.33*(i/3),1.55+.05*sin(i*2.))
		g.solid(q,Vector3(.62,.38,.46),["b39a6a","a58c5e","bda577"][i%3],.78,Vector3(.05,.2*sin(i*3.),.06))
		g.box(q+Vector3(0,.0,.225),Vector3(.26,.17,.03),"7a4632")
	g.solid(Vector3(-1.05,.06,1.75),Vector3(1.1,.12,.7),grain,.2,Vector3(0,.3,0),8)

# Stone Pit. The operator walked away with the bucket still in the face.
static func excavator(g):
	var paint="b98a30"
	var dark="2f2e2f"
	for s in [-1,1]:
		var z=1.02*s
		g.solid(Vector3(-.5,.48,z),Vector3(3.55,.5,.5),K.IRON,1.)
		for i in 4:g.rod(Vector3(-1.75+.83*i,.4,z-.28),Vector3(-1.75+.83*i,.4,z+.28),.25,"8a7a55",1.,9)
		# Tread shoes wrap both sprockets.
		for i in 26:
			var t=i/26.*(2.*3.1+TAU*.45)
			var q
			var a=0.
			if t<3.1:q=Vector2(-1.55+t,-.42)
			elif t<3.1+PI*.45:
				a=(t-3.1)/.45
				q=Vector2(1.55+.45*sin(a),-.42*cos(a))
			elif t<6.2+PI*.45:
				a=PI
				q=Vector2(1.55-(t-3.1-PI*.45),.42)
			else:
				a=PI+(t-6.2-PI*.45)/.45
				q=Vector2(-1.55+.45*sin(a),-.42*cos(a))
			g.box(Vector3(-.5+q.x,.47+q.y,z),Vector3(.3,.09,.66),dark if i%2 else "45403c",Vector3(0,0,a))
	g.box(Vector3(-.5,.62,0),Vector3(1.9,.4,1.7),K.IRON)
	g.solid(Vector3(-.5,.94,0),Vector3(1.6,.24,1.6),K.CAST,1.,Vector3.ZERO,14)
	# House slewed toward the face: engine deck, counterweight and cab.
	var old=K.turn(g,Vector3(-.5,1.04,0),Vector3(0,-.16,0))
	g.box(Vector3(-.35,.12,0),Vector3(3.1,.2,2.3),dark)
	g.solid(Vector3(-.75,.68,-.05),Vector3(2.1,1.,2.2),paint,.94)
	g.solid(Vector3(-1.85,.62,0),Vector3(.7,1.05,2.35),"8f6a28",.9)
	for i in 2:g.box(Vector3(-2.2,.42+.3*i,0),Vector3(.04,.1,2.),dark,Vector3(0,0,.05))
	for i in 6:g.box(Vector3(-1.2+.17*i,.78,1.08),Vector3(.09,.42,.04),dark)
	g.box(Vector3(-.9,1.2,-.3),Vector3(1.3,.07,1.3),"a87d2c")
	for i in 4:g.box(Vector3(-1.3+.25*i,1.26,-.3),Vector3(.12,.05,.9),dark)
	g.rod(Vector3(-1.2,1.2,.6),Vector3(-1.2,1.82,.6),.075,K.RUST,1.,8)
	K.flakes(g,Vector3(-.75,1.24,.2),Vector2(1.6,1.4),7,K.RUST)
	g.box(Vector3(.6,.92,.66),Vector3(1.25,1.5,.92),paint)
	g.box(Vector3(.66,1.12,.67),Vector3(1.26,.95,.96),"29363a")
	for x in [.03,1.26]:
		for z in [.2,1.13]:g.box(Vector3(x,1.12,z),Vector3(.08,1.1,.08),paint)
	for k in 4:g.solid(Vector3(.2+.28*k,.75,1.155),Vector3(.27,.2+.13*(k%2),.02),"8fa6a3",0.,Vector3.ZERO,4)
	g.box(Vector3(.62,1.72,.66),Vector3(1.42,.1,1.06),"8f6a28")
	for i in 5:g.box(Vector3(.15+.22*i,1.8,.66),Vector3(.07,.05,.95),dark)
	for z in [.35,.95]:g.box(Vector3(1.3,1.82,z),Vector3(.14,.14,.2),"e7dca8")
	# Boom, stick and rams. Pins stand proud at every joint.
	var j0=Vector3(.75,.42,-.42)
	var j1=Vector3(2.05,2.75,-.42)
	var j2=Vector3(3.55,2.5,-.42)
	var j3=Vector3(4.05,.72,-.42)
	beam(g,j0,j1,Vector2(.55,.4),paint)
	beam(g,j1,j2,Vector2(.5,.38),paint)
	beam(g,j2+Vector3(-.25,.45,0),j3,Vector2(.38,.3),paint)
	for p in [j0,j1,j2,j3]:g.rod(p-Vector3(0,0,.27),p+Vector3(0,0,.27),.1,K.CHROME,1.,9)
	for s in [-1,1]:
		var z=Vector3(0,0,.3*s)
		g.rod(j0+Vector3(.35,-.15,0)+z,j0.lerp(j1,.42)+z,.085,dark,1.,8)
		g.rod(j0.lerp(j1,.4)+z,j0.lerp(j1,.68)+z+Vector3(.05,0,0),.05,K.CHROME,1.,8)
	g.rod(j1+Vector3(.15,.42,0),j1.lerp(j2,.62)+Vector3(0,.42,0),.095,dark,1.,8)
	g.rod(j1.lerp(j2,.6)+Vector3(0,.42,0),j2+Vector3(-.25,.47,0),.055,K.CHROME,1.,8)
	g.rod(j2+Vector3(.12,.1,0),j2.lerp(j3,.55)+Vector3(.3,0,0),.08,dark,1.,8)
	g.rod(j2.lerp(j3,.5)+Vector3(.29,0,0),j3+Vector3(.3,.18,0),.05,K.CHROME,1.,8)
	K.tube(g,[j0+Vector3(.1,.3,.24),j0.lerp(j1,.5)+Vector3(-.3,.1,.24),j1+Vector3(-.12,.28,.24),j1.lerp(j2,.4)+Vector3(0,.36,.24)],.026,K.RUBBER,5)
	g.box(j1.lerp(j2,.5)+Vector3(0,.0,.205),Vector3(.7,.2,.02),K.BONE,Vector3(0,0,-.16))
	# Curved bucket biting into the heap.
	for i in 5:
		var a=.3+i*.52
		g.box(j3+Vector3(.12-.5*sin(a),-.32+.42*cos(a)-.05,0),Vector3(.08,.34,1.02),"6f6455",Vector3(0,0,a))
	for s in [-1,1]:
		g.solid(j3+Vector3(-.1,-.34,.5*s),Vector3(.8,.72,.05),"7d715f",.5)
		for i in 2:g.box(j3+Vector3(.28,-.62,.13*s+.25*s*i),Vector3(.34,.09,.09),K.CHROME,Vector3(0,0,.3))
	g.frame=old
	for v in [[Vector3(4.0,0,-1.35),Vector3(1.9,1.35,1.5),.4],[Vector3(4.65,0,.25),Vector3(1.55,1.,1.3),1.7],[Vector3(3.2,0,.75),Vector3(1.05,.72,.9),2.9],[Vector3(5.35,0,-.75),Vector3(1.3,.8,1.2),.9],[Vector3(2.6,0,-1.75),Vector3(.9,.55,.8),2.2]]:K.rock(g,v[0],v[1],["8d8172","7e7466","998c7a"][int(v[2]*3.)%3],v[2])
	for i in 10:K.rock(g,Vector3(2.1+.42*i,0,1.35+.35*sin(i*2.4)),Vector3(.3,.2,.27)*(1.+.4*sin(i*1.7)),"85796a",i*1.3)
	g.solid(Vector3(3.7,.07,-.35),Vector3(4.2,.13,3.2),"756955",.8,Vector3(0,.3,0),9)

static func beam(g,a,b,size,tint):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),(a+b)*.5)
	var h=a.distance_to(b)
	g.box(Vector3.ZERO,Vector3(size.x,h,size.y),tint)
	for s in [-1,1]:g.box(Vector3(0,0,s*size.y*.5),Vector3(size.x*1.08,h*.94,.03),Color(tint).darkened(.18))
	g.frame=old

# Reactor Zero. Head lifted for refuelling, never set down on the vessel.
static func reactor(g):
	var steel="8f8f84"
	var shell="6d7672"
	var lead="4a4f52"
	var glow="8fe0dc"
	g.solid(Vector3(0,.12,0),Vector3(5.1,.24,4.7),"7a7568",.97,Vector3.ZERO,8)
	for i in 12:
		var a=(i+.5)*TAU/12.
		g.box(Vector3(2.22*cos(a),.25,2.05*sin(a)),Vector3(.75,.03,.2),K.WARN if i%2 else K.IRON,Vector3(0,-a+PI*.5,0))
	# Open vessel flange with a lit pool, then the tilted head above it.
	g.solid(Vector3(0,.55,0),Vector3(3.4,.8,3.4),shell,.96,Vector3.ZERO,18)
	g.solid(Vector3(0,.98,0),Vector3(3.62,.2,3.62),steel,1.,Vector3.ZERO,18)
	g.solid(Vector3(0,1.085,0),Vector3(2.7,.03,2.7),"24383b",1.,Vector3.ZERO,18)
	g.solid(Vector3(0,1.105,0),Vector3(2.45,.02,2.45),"4fa6a5",1.,Vector3.ZERO,18)
	for i in 21:
		var q=Vector2((i%5)*.42-.84,(i/5)*.42-.84)
		if q.length()<1.05:g.box(Vector3(q.x,1.12,q.y),Vector3(.24,.03,.24),glow if (i*3)%7 else "2a4547")
	for i in 14:
		var a=i*TAU/14.
		if i in [3,4]:continue
		g.rod(Vector3(1.58*cos(a),1.05,1.58*sin(a)),Vector3(1.58*cos(a),1.36,1.58*sin(a)),.055,K.CHROME,1.,6)
	var old=K.turn(g,Vector3(-.28,2.02,-.38),Vector3(-.16,0,.2))
	g.solid(Vector3(0,0,0),Vector3(3.5,.26,3.5),steel,1.,Vector3.ZERO,18)
	K.bolts(g,Vector3(0,.13,0),1.58,14,K.IRON,.07)
	g.loft([[.12,3.02,3.02,0],[.45,2.85,2.85,0],[.78,2.3,2.3,0],[1.,1.45,1.45,0],[1.08,.6,.6,0]],shell,18)
	K.ring(g,Vector3(0,.42,0),1.43,.03,K.RUST,18)
	for i in 9:
		var r=0. if i==0 else (.52 if i<5 else 1.)
		var a=i*TAU/4.+(.0 if i<5 else .78)
		var y=1.02 if r<.1 else (.95 if r<.6 else .72)
		var p=Vector3(r*cos(a),y,r*sin(a))
		var h=1.05-.12*(i%3)
		g.rod(p,p+Vector3(0,h,0),.1,K.CHROME,1.,8)
		g.rod(p+Vector3(0,h*.45,0),p+Vector3(0,h*.72,0),.145,"a24a33" if i!=6 else K.SOOT,1.,8)
		g.rod(p+Vector3(0,h,0),p+Vector3(0,h+.1,0),.13,K.IRON,.7,8)
		if i%2:K.tube(g,[p+Vector3(0,h+.05,0),p+Vector3(.3*cos(a),h+.22,.3*sin(a)),Vector3(1.55*cos(a),.5,1.55*sin(a))],.022,K.RUBBER,4)
	for i in 3:
		var a=i*TAU/3.+.5
		g.rod(Vector3(1.6*cos(a),.1,1.6*sin(a)),Vector3(.1*cos(a),3.05,.1*sin(a)),.05,K.WARN,1.,6)
	g.solid(Vector3(0,3.08,0),Vector3(.55,.24,.55),K.WARN,.7)
	K.ring(g,Vector3(0,3.34,0),.2,.05,K.IRON,10,Vector3.BACK)
	g.frame=old
	for i in 3:
		var a=i*TAU/3.+1.1
		g.box(Vector3(1.75*cos(a),1.28,1.75*sin(a)),Vector3(.36,1.6,.36),lead,Vector3(0,-a,0))
	# Coolant legs, valve, lead shielding and the abandoned survey meter.
	for s in [-1,1]:
		K.tube(g,[Vector3(1.6*s,.6,.25),Vector3(2.55*s,.6,.35),Vector3(2.8*s,.35,.9)],.2,"587076",10)
		g.rod(Vector3(2.0*s,.6,.29),Vector3(2.13*s,.6,.3),.28,K.CAST,1.,10)
		g.rod(Vector3(2.45*s,.75,.34),Vector3(2.45*s,1.12,.34),.05,K.CHROME)
		K.ring(g,Vector3(2.45*s,1.14,.34),.22,.03,"a7402d",10)
	for i in 9:g.box(Vector3(-.95+.4*(i%5)+.2*(i/5),.36+.23*(i/5),2.12),Vector3(.38,.21,.24),Color(lead).lightened(.06*(i%3)),Vector3(0,.05*sin(i*3.),0))
	g.box(Vector3(1.45,.42,2.02),Vector3(.42,.3,.24),K.WARN,Vector3(0,.4,0))
	g.box(Vector3(1.45,.59,2.02),Vector3(.24,.03,.15),"dbe6c4",Vector3(0,.4,0))
	K.tube(g,[Vector3(1.62,.45,2.),Vector3(1.9,.28,2.15),Vector3(2.15,.28,1.95)],.025,K.RUBBER,4)

# Drone Factory. The arm still holds a rotor over an airframe with no nose.
static func robot_cell(g):
	var orange="bd6a2c"
	var dark="343639"
	var hull="7b8478"
	g.solid(Vector3(0,.09,0),Vector3(6.4,.18,3.6),"6c6b66",.98)
	for i in 10:
		g.box(Vector3(-2.85+.63*i,.19,1.66),Vector3(.32,.02,.16),K.WARN,Vector3(0,.4,0))
		g.box(Vector3(-2.85+.63*i,.19,-1.66),Vector3(.32,.02,.16),K.WARN,Vector3(0,.4,0))
	# Six-axis arm: pedestal, shoulder, counterbalance, elbow, wrist, claw.
	var a=Vector3(-1.95,1.05,-.35)
	var b=Vector3(-1.5,2.75,-.15)
	var c=Vector3(.05,3.05,.15)
	var d=Vector3(.42,2.3,.2)
	g.solid(Vector3(-1.95,.28,-.35),Vector3(1.35,.26,1.35),dark,.95,Vector3.ZERO,12)
	K.bolts(g,Vector3(-1.95,.4,-.35),.56,8)
	g.solid(Vector3(-1.95,.62,-.35),Vector3(.98,.52,.98),orange,.84,Vector3.ZERO,12)
	g.solid(a,Vector3(.85,.62,.75),orange,.9)
	g.rod(a-Vector3(0,0,.5),a+Vector3(0,0,.5),.3,dark,1.,12)
	for s in [-1,1]:beam(g,a+Vector3(0,0,.27*s),b+Vector3(0,0,.23*s),Vector2(.42,.16),orange)
	g.rod(a+Vector3(-.42,.1,0),b+Vector3(-.3,-.35,0),.09,K.CHROME,1.,8)
	g.rod(a+Vector3(-.42,.1,0),a.lerp(b,.5)+Vector3(-.36,0,0),.13,dark,1.,8)
	g.rod(b-Vector3(0,0,.42),b+Vector3(0,0,.42),.27,dark,1.,12)
	g.solid(b+Vector3(-.32,.12,0),Vector3(.72,.46,.52),orange,.85)
	beam(g,b+Vector3(.1,.05,0),c,Vector2(.36,.34),orange)
	g.rod(b.lerp(c,.52),b.lerp(c,.6),.24,dark,1.,10)
	g.solid(c,Vector3(.42,.42,.42),dark,.9)
	g.rod(c,d,.13,orange,.9,9)
	g.solid(d+Vector3(.02,-.1,0),Vector3(.32,.2,.32),dark,1.,Vector3.ZERO,10)
	for s in [-1,1]:
		K.tube(g,[d+Vector3(.12*s,-.16,0),d+Vector3(.3*s,-.32,0),d+Vector3(.22*s,-.52,0)],.045,K.CHROME,5)
	K.tube(g,[a+Vector3(.3,.35,.35),b+Vector3(.22,.35,.32),b.lerp(c,.6)+Vector3(0,.32,.12),c+Vector3(.12,.26,.05),d+Vector3(.22,.12,.05)],.045,K.RUBBER,6)
	g.box(a.lerp(b,.5)+Vector3(0,0,.36),Vector3(.2,.62,.02),K.BONE,Vector3(0,0,-.26))
	# Held rotor assembly.
	g.solid(d+Vector3(.03,-.62,0),Vector3(.3,.24,.3),K.CAST,.8,Vector3.ZERO,10)
	for i in 4:g.box(d+Vector3(.03,-.62,0)+Vector3(.42*cos(i*PI*.5+.3),0,.42*sin(i*PI*.5+.3)),Vector3(.7,.03,.13),dark,Vector3(.2,-(i*PI*.5+.3),0))
	# Airframe on a jig: skinned wing one side, bare ribs on the other.
	for x in [-.3,1.5]:
		for z in [-.55,.75]:g.rod(Vector3(x,.18,z),Vector3(x,.92,z*.7),.05,K.WARN)
		g.rod(Vector3(x,.92,-.42),Vector3(x,.92,.55),.05,K.WARN)
	g.solid(Vector3(.62,1.12,.08),Vector3(2.5,.36,.62),hull,.7)
	g.box(Vector3(.62,1.32,.08),Vector3(1.9,.05,.3),"5c665f")
	g.solid(Vector3(1.94,1.12,.08),Vector3(.12,.3,.5),K.SOOT,.9)
	for i in 5:K.tube(g,[Vector3(1.95,1.05+.05*i,-.08+.08*i),Vector3(2.25,1.-.04*i,-.12+.12*i),Vector3(2.32,.72,-.1+.13*i)],.015,["c23b27","c7a247","5fae5b","4c7a88",K.BONE][i],4)
	g.solid(Vector3(.35,1.14,-1.05),Vector3(1.1,.09,1.75),hull,.82,Vector3(0,-.18,0),4,Vector3(-.12,0,0))
	g.box(Vector3(.05,1.2,-1.55),Vector3(.5,.02,.24),"a2432f",Vector3(0,-.18,0))
	for i in 5:g.box(Vector3(.4-.06*i,1.14,.5+.3*i),Vector3(1.05-.1*i,.07,.035),K.BONE)
	for x in [.72,.12]:g.rod(Vector3(x,1.14,.35),Vector3(x-.18,1.14,1.75),.025,K.CHROME,1.,5)
	for s in [-1,1]:g.solid(Vector3(-.55,1.38,.08+.32*s),Vector3(.42,.62,.05),hull,.6,Vector3(.42*s,0,0),4,Vector3(-.12,0,0))
	# Conveyor of finished rotor pods and the stack light above the rail.
	g.box(Vector3(2.65,.62,-.2),Vector3(.95,.12,3.1),dark)
	for i in 11:g.rod(Vector3(2.24,.7,-1.6+.28*i),Vector3(3.06,.7,-1.6+.28*i),.055,K.CAST,1.,6)
	for z in [-1.5,1.1]:
		for x in [2.25,3.05]:g.rod(Vector3(x,.18,z),Vector3(x,.6,z),.05,K.CAST)
	for i in 3:
		var p=Vector3(2.65,.92,-1.25+.95*i)
		if i==2:p=Vector3(2.55,.36,1.62)
		g.solid(p,Vector3(.5,.24,.5),hull if i<2 else "6a6f66",.8,Vector3(0,.4*i,.0 if i<2 else .6),10)
		K.ring(g,p+Vector3(0,.13,0),.3,.028,K.WARN,10)
		for k in 3:g.box(p+Vector3(0,.15,0),Vector3(.55,.02,.07),dark,Vector3(0,k*PI/3.+i,0))
	g.rod(Vector3(-2.85,.18,1.35),Vector3(-2.85,2.2,1.35),.04,K.CAST)
	for i in 3:g.rod(Vector3(-2.85,2.2+.17*i,1.35),Vector3(-2.85,2.35+.17*i,1.35),.09,["47704c","b5872f","e4472e"][i],1.,9)
	g.box(Vector3(-2.85,1.2,1.35),Vector3(.5,.62,.3),K.WARN)
	g.solid(Vector3(-2.85,1.32,1.52),Vector3(.18,.18,.09),"c7331f",.9)
	for i in 6:g.rod(Vector3(-1.1+.35*i,.19,1.05+.2*sin(i*2.)),Vector3(-.95+.35*i,.19,1.15+.2*sin(i*2.)),.03,K.CHROME,1.,5)
