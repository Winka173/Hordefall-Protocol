extends RefCounted
# Landmarks for the towns, roads and clinics. Ground at Y = 0, best side +Z.
const K=preload("res://old/landmark_parts.gd")

# Dead Suburb. One swing still hangs straight and somebody left the tricycle.
static func playground(g):
	var red="9c4637"
	var blue="4c6b78"
	var cream="d0be92"
	K.stain(g,Vector3(-.3,0,.3),Vector2(7.6,4.9),"7d6a49",.2)
	K.stain(g,Vector3(-1.7,.012,-.3),Vector2(3.4,1.9),"65563f",.1)
	for x in [-3.25,-.15]:
		for s in [-1,1]:
			g.rod(Vector3(x,0,-.55+.86*s),Vector3(x,2.62,-.55),.062,red,1.,7)
			g.rod(Vector3(x,.0,-.55+.86*s),Vector3(x,.09,-.55+.86*s),.11,K.STONE,.8,7)
		g.rod(Vector3(x,1.02,-1.07),Vector3(x,1.02,-.03),.036,red)
		g.solid(Vector3(x,2.62,-.55),Vector3(.2,.2,.2),"6f3227")
	g.rod(Vector3(-3.36,2.62,-.55),Vector3(-.04,2.62,-.55),.066,red,1.,8)
	for i in 4:g.rod(Vector3(-3.+i*.8,2.62,-.55),Vector3(-2.83+i*.8,2.62,-.55),.071,cream,1.,8)
	# A straight swing, and one hanging from its last chain.
	for s in [-1,1]:
		g.rod(Vector3(-2.42+s*.25,2.6,-.55),Vector3(-2.42+s*.25,.58,-.38),.017,K.CHROME,1.,4)
	g.box(Vector3(-2.42,.56,-.37),Vector3(.6,.05,.26),K.RUBBER,Vector3(.08,0,0))
	g.rod(Vector3(-1.23,2.6,-.55),Vector3(-1.2,.72,-.5),.017,K.CHROME,1.,4)
	g.box(Vector3(-1.13,.45,-.47),Vector3(.58,.05,.26),K.RUBBER,Vector3(.1,.2,1.25))
	K.tube(g,[Vector3(-1.02,.19,-.42),Vector3(-.95,.03,-.2),Vector3(-.72,.03,-.05),Vector3(-.78,.03,.2)],.017,K.CHROME,4)
	g.rod(Vector3(-.74,2.6,-.55),Vector3(-.74,2.3,-.55),.017,K.CHROME,1.,4)
	# Play tower with a shingled hood, ladder and dented slide.
	for x in [1.36,2.74]:
		for z in [-1.4,-.12]:
			g.box(Vector3(x,1.34,z),Vector3(.13,2.68,.13),K.WOOD)
			g.box(Vector3(x,.12,z),Vector3(.18,.24,.18),"4d3b2d")
	for i in 5:g.box(Vector3(2.05,1.4,-1.3+i*.27),Vector3(1.5,.07,.25),K.PLANK if i%2 else "957048")
	for z in [-1.4,-.12]:
		for i in 2:g.box(Vector3(2.05,1.72+i*.3,z),Vector3(1.4,.11,.05),blue if z<-1. or i else cream)
	g.box(Vector3(2.76,1.86,-.76),Vector3(.05,.56,1.24),blue)
	for i in 3:g.rod(Vector3(2.78,1.86,-1.12+i*.36),Vector3(2.8,1.86,-1.12+i*.36),.12,[cream,red,cream][i],1.,9)
	g.solid(Vector3(2.05,3.02,-.76),Vector3(1.98,.72,1.86),red,.07,Vector3.ZERO,4)
	for i in 4:g.box(Vector3(2.05+[-.62,.62,0,0][i],2.9,-.76+[0,0,-.58,.58][i]),Vector3(.05,.05,.05)+[Vector3(0,0,1.1),Vector3(0,0,1.1),Vector3(1.1,0,0),Vector3(1.1,0,0)][i],"b35b45")
	g.box(Vector3(2.4,3.12,-.45),Vector3(.38,.03,.3),"d9c59a",Vector3(.5,.1,-.1))
	K.ladder(g,Vector3(2.05,0,-2.12),Vector3(2.05,1.5,-1.47),.62,5,blue)
	var top=Vector3(2.05,1.42,-.02)
	var low=Vector3(2.05,.27,1.86)
	var tilt=atan2(top.y-low.y,low.z-top.z)
	g.box((top+low)*.5,Vector3(.7,.05,top.distance_to(low)),"c5bfae",Vector3(tilt,0,0))
	g.box(top.lerp(low,.6)+Vector3(-.05,.035,0),Vector3(.46,.012,.7),"e3dcc6",Vector3(tilt,0,0))
	for s in [-1,1]:g.box((top+low)*.5+Vector3(.37*s,.09,0),Vector3(.06,.2,top.distance_to(low)+.04),red,Vector3(tilt,0,0))
	g.box(Vector3(2.05,.25,2.1),Vector3(.7,.05,.52),"c5bfae")
	for s in [-1,1]:g.rod(Vector3(2.05+.3*s,0,2.05),Vector3(2.05+.3*s,.24,2.05),.04,blue)
	# Sandbox: split timbers, spilled sand, bucket and a dump truck.
	g.solid(Vector3(-1.6,.07,1.72),Vector3(2.2,.13,1.55),"c6a870",.94,Vector3.ZERO,8)
	g.solid(Vector3(-1.25,.17,1.62),Vector3(.85,.2,.62),"d4b87f",.25,Vector3.ZERO,7)
	for v in [[-1.6,.93,2.4,0.],[-1.6,2.5,2.4,.03],[-2.75,1.72,1.6,1.57],[-.42,1.8,1.5,1.48]]:
		g.box(Vector3(v[0],.14,v[1]),Vector3(v[2],.26,.17),K.WOOD,Vector3(0,v[3],0))
		g.box(Vector3(v[0],.28,v[1]),Vector3(v[2],.03,.2),K.PLANK,Vector3(0,v[3],0))
	g.solid(Vector3(-2.18,.29,1.42),Vector3(.24,.27,.24),red,1.3,Vector3(.12,0,.2),9)
	g.box(Vector3(-1.95,.23,2.1),Vector3(.52,.1,.24),"d0a040",Vector3(0,.5,0))
	g.box(Vector3(-2.08,.36,2.17),Vector3(.26,.2,.26),"d0a040",Vector3(0,.5,.22))
	for i in 4:g.rod(Vector3(-2.12+.3*(i%2),.17,2.02+.25*(i/2)),Vector3(-2.1+.3*(i%2),.17,2.08+.25*(i/2)),.08,K.RUBBER,1.,8)
	# Tricycle on its side and a bear propped against the swing leg.
	var old=K.turn(g,Vector3(.62,.2,1.62),Vector3(1.25,.7,0))
	g.rod(Vector3(-.05,0,.42),Vector3(.05,0,.42),.26,K.RUBBER,1.,12)
	g.rod(Vector3(-.06,0,.42),Vector3(.06,0,.42),.17,K.BONE,1.,8)
	for s in [-1,1]:
		g.rod(Vector3(.24*s-.04,-.09,-.34),Vector3(.24*s+.04,-.09,-.34),.17,K.RUBBER,1.,10)
		g.rod(Vector3(0,.42,.27),Vector3(.24*s,.47,.2),.022,K.CHROME)
	K.tube(g,[Vector3(0,0,.42),Vector3(0,.42,.28),Vector3(0,.2,.12),Vector3(0,0,-.34)],.037,blue)
	g.rod(Vector3(-.24,-.09,-.34),Vector3(.24,-.09,-.34),.026,K.CHROME)
	g.solid(Vector3(0,.23,-.16),Vector3(.2,.07,.28),K.SOOT,.8)
	g.frame=old
	for v in [[Vector3(-.36,.16,.62),.22],[Vector3(-.36,.37,.6),.18],[Vector3(-.45,.47,.6),.07],[Vector3(-.27,.47,.6),.07],[Vector3(-.45,.08,.74),.1],[Vector3(-.27,.08,.74),.1]]:g.solid(v[0],Vector3.ONE*v[1]*1.25,"8a5f3c",.7,Vector3(.1,0,.1),7)
	for i in 7:K.grass(g,Vector3(-3.4+i*1.1,0,-1.95+.45*sin(i*2.)),.9+.3*sin(i*1.3))

# Ground Zero. The signal mast sheared at the plinth and took the cab with it.
static func signals(g):
	var pole="5c6356"
	var yellow="bb8c34"
	K.stain(g,Vector3(0,0,.1),Vector2(6.4,2.6),"655e5a",.1)
	g.solid(Vector3(-2.5,.24,-.5),Vector3(.98,.48,.98),K.STONE,.86)
	for s in [Vector3(-2.1,.32,-.1),Vector3(-2.9,.2,-.2),Vector3(-1.95,.1,.5)]:g.solid(s,Vector3(.32,.24,.27),"a29a8a",.6,Vector3(.3,s.x,.2),5)
	K.bolts(g,Vector3(-2.5,.48,-.5),.34,4,K.CHROME,.05)
	var top=Vector3(-2.04,5.15,-.28)
	g.rod(Vector3(-2.5,.45,-.5),Vector3(-2.38,1.6,-.45),.19,pole,.86,9)
	g.rod(Vector3(-2.38,1.6,-.45),top,.16,pole,.72,9)
	g.solid(top+Vector3(.02,.09,.01),Vector3(.3,.14,.3),K.IRON,.5)
	for y in [.95,3.4]:g.rod(Vector3(-2.45+y*.09,y,-.47),Vector3(-2.44+y*.09,y+.09,-.468),.2,K.IRON,1.,9)
	# Mast arm folded at the bracket, tip resting on the roof below it.
	var elbow=Vector3(-.35,4.92,.12)
	var tip=Vector3(2.7,2.05,.62)
	g.rod(top-Vector3(0,.25,0),elbow,.105,pole,.92,8)
	g.rod(elbow,tip,.095,pole,.6,8)
	g.solid(elbow,Vector3(.25,.23,.23),K.RUST,.8,Vector3(0,.3,.4))
	g.rod(top-Vector3(.03,1.5,0),elbow-Vector3(.5,.13,.03),.035,pole)
	var d=(tip-elbow).normalized()
	for i in 3:
		var p=elbow+(tip-elbow)*([.02,.44,.9][i])
		head(g,p+Vector3(.02,-.62 if i<2 else -.35,.12),Vector3(.05*i,.16,[.05,.21,-.95][i]),yellow,i)
		g.rod(p,p+Vector3(.01,-.16,.08),.034,K.IRON)
	g.box(elbow+Vector3(-.75,.02,.13),Vector3(1.05,.27,.035),"45634c",Vector3(0,-.13,.07))
	g.box(elbow+Vector3(-.75,.02,.152),Vector3(.78,.075,.012),K.BONE,Vector3(0,-.13,.07))
	head(g,Vector3(-2.02,2.5,-.18),Vector3(0,.5,-.06),yellow,1,2)
	# Controller cabinet, door open on a tangle of cut looms.
	var old=K.turn(g,Vector3(-.95,0,-.82),Vector3(0,.1,0))
	g.box(Vector3(0,.08,0),Vector3(.98,.16,.72),K.STONE)
	g.box(Vector3(0,.86,0),Vector3(.86,1.42,.56),"8a8d7e")
	g.box(Vector3(0,1.6,0),Vector3(.95,.07,.66),"6d7065")
	g.box(Vector3(0,.88,.285),Vector3(.74,1.2,.02),K.SOOT)
	for i in 4:g.box(Vector3(-.05,.5+i*.24,.31),Vector3(.52,.12,.05),["66735e","8b5437","4d5f66","66735e"][i])
	for i in 8:g.box(Vector3(-.26+.07*i,.62+.24*(i%4),.342),Vector3(.03,.03,.014),"cbd46a" if i%3 else "c04a30")
	g.box(Vector3(.62,.88,.5),Vector3(.045,1.3,.78),"8a8d7e",Vector3(0,.55,0))
	for i in 5:K.tube(g,[Vector3(-.2+.1*i,.56+.1*(i%3),.33),Vector3(-.16+.1*i,.24,.55),Vector3(-.3+.17*i,.03,.72+.06*i),Vector3(-.4+.24*i,.025,1.+.07*sin(i*2.))],.016,["b5472f","4c6b78","c7a247",K.RUBBER,"5d7550"][i],4)
	g.frame=old
	# Hydrant snapped at the flange and two newspaper boxes.
	g.solid(Vector3(1.05,.07,-.95),Vector3(.44,.13,.44),"74382c",.8,Vector3.ZERO,9)
	old=K.turn(g,Vector3(1.42,.2,-.74),Vector3(.2,.5,1.35))
	g.rod(Vector3(0,-.32,0),Vector3(0,.22,0),.16,"9c3d2b",.95,9)
	g.solid(Vector3(0,.31,0),Vector3(.38,.2,.38),"b04a33",.35,Vector3.ZERO,9)
	g.rod(Vector3(-.26,.02,0),Vector3(.26,.02,0),.09,"b04a33",1.,8)
	g.frame=old
	for i in 2:
		old=K.turn(g,Vector3(2.35+.66*i,0,-.92+.08*i),Vector3(0,-.12+.2*i,0 if i==0 else -.05))
		g.box(Vector3(0,.34,0),Vector3(.1,.68,.1),K.IRON)
		g.box(Vector3(0,.88,0),Vector3(.52,.62,.44),["4a6a7a","a8472f"][i])
		g.box(Vector3(0,1.02,.225),Vector3(.41,.27,.02),K.SOOT)
		g.box(Vector3(0,1.0,.24),Vector3(.32,.2,.012),"d8cfb5")
		g.box(Vector3(0,.7,.228),Vector3(.36,.07,.02),K.BONE)
		g.box(Vector3(0,1.21,-.02),Vector3(.55,.05,.47),K.IRON,Vector3(.1,0,0))
		g.frame=old
	for i in 9:g.solid(Vector3(.3+sin(i*2.4)*1.5,.025,.55+.55*cos(i*1.7)),Vector3(.26,.012,.19),"cfc6ab" if i%3 else "c5852f",.9,Vector3(0,i*.8,.06),4)

static func head(g,p,tilt,tint,lit,lamps=3):
	var old=K.turn(g,p,tilt)
	g.box(Vector3(0,0,-.02),Vector3(.5,.34*lamps+.1,.05),K.RUBBER)
	g.box(Vector3(0,0,.1),Vector3(.33,.33*lamps,.24),tint)
	for i in lamps:
		var y=(lamps-1)*.165-i*.33
		var on=i==lit
		var c=["d6452e","e5a734","62b35c"][i if lamps==3 else i*2] if on else ["5d2a23","6b5426","2f4a34"][i if lamps==3 else i*2]
		g.rod(Vector3(0,y,.2),Vector3(0,y,.235),.12,c,1.,10)
		g.box(Vector3(0,y+.13,.3),Vector3(.29,.025,.2),K.RUBBER,Vector3(.15,0,0))
		for s in [-1,1]:g.box(Vector3(.13*s,y+.06,.28),Vector3(.02,.14,.15),K.RUBBER)
	g.frame=old

# Mercy Clinic. Surgery moved outdoors when the wards filled up.
static func triage(g):
	var pipe="9da096"
	var canvas="b9b193"
	var drape="4f7c74"
	K.stain(g,Vector3(0,0,.1),Vector2(6.,4.4),"757363",.0)
	for i in 5:
		for j in 3:
			if (i*2+j)%7!=3:g.box(Vector3(-2.2+i*1.1,.03,-1.12+j*1.08),Vector3(1.04,.03,1.02),"8f9384" if (i+j)%2 else "81887a")
	for x in [-2.6,0.,2.6]:
		for z in [-1.65,1.65]:
			if x>0 and z>0:continue
			g.rod(Vector3(x,0,z),Vector3(x,2.55,z),.047,pipe,1.,7)
			g.solid(Vector3(x,.03,z),Vector3(.3,.05,.3),K.IRON,.9)
			g.rod(Vector3(x,2.55,z),Vector3(x,3.1,0),.036,pipe)
	K.tube(g,[Vector3(-2.6,3.1,0),Vector3(2.6,3.1,0)],.045,pipe)
	g.rod(Vector3(-2.6,2.55,-1.65),Vector3(2.6,2.55,-1.65),.036,pipe)
	g.rod(Vector3(-2.6,2.55,1.65),Vector3(0,2.55,1.65),.036,pipe)
	# The front right post folded and pulled the canvas off half the frame.
	K.tube(g,[Vector3(2.6,0,1.65),Vector3(2.52,.98,1.62),Vector3(2.06,.42,2.25)],.047,pipe)
	K.tube(g,[Vector3(0,2.55,1.65),Vector3(1.1,2.2,1.72),Vector3(2.06,.42,2.25)],.036,pipe)
	for s in [-1,1]:
		var t=Vector3(s*.323,0,0)
		g.box(Vector3(-1.32,2.86,.85*s),Vector3(2.72,.05,1.83),canvas,t)
		for i in 4:g.box(Vector3(-2.5+i*.8,2.9,.85*s),Vector3(.05,.03,1.83),"d3cbae",t)
		g.box(Vector3(-1.32,2.47,1.76*s),Vector3(2.72,.24,.04),"a39b7f",Vector3(-.12*s,0,0))
		for v in [Vector3(.42,.06,.62),Vector3(1.24,.055,.24)]:g.box(Vector3(-1.32,2.905,.72*s),v,"a13a2b",t)
		for i in 5:g.solid(Vector3(.12+.09*(i%2),2.86-.25*absf(-1.2+i*.5+.1)*.3,s*(.25+i*.32)),Vector3(.42+.1*(i%3),.035,.29),canvas,.2,Vector3(s*.323,0,-.3),5,Vector3(.16,-.05,0))
	g.solid(Vector3(1.6,.62,2.02),Vector3(1.6,.07,1.1),"9c9479",.7,Vector3(.35,.2,-.72),7)
	g.solid(Vector3(2.5,.09,2.45),Vector3(.95,.13,.72),"aaa285",.6,Vector3(0,.5,0),7)
	# Table on a hydraulic column, straps, drape and the lamp still over it.
	g.solid(Vector3(.85,.08,-.1),Vector3(.95,.15,.6),K.IRON,.86)
	g.rod(Vector3(.85,.1,-.1),Vector3(.85,.78,-.1),.13,K.CHROME,1.,9)
	g.box(Vector3(.85,.84,-.1),Vector3(2.0,.08,.68),K.CAST)
	g.box(Vector3(.62,.93,-.1),Vector3(1.32,.11,.62),"3f5c58")
	g.box(Vector3(1.62,.99,-.1),Vector3(.5,.11,.56),"3f5c58",Vector3(0,0,.23))
	g.box(Vector3(.3,.995,-.08),Vector3(.62,.02,.7),"c9c7b0")
	g.box(Vector3(.3,.76,.26),Vector3(.6,.44,.02),"bdbba4",Vector3(.06,0,.04))
	g.solid(Vector3(.36,1.012,.02),Vector3(.33,.012,.36),"7c2b22",.7,Vector3(0,.4,0),7)
	g.box(Vector3(.47,.74,.275),Vector3(.13,.31,.016),"7c2b22")
	for x in [.62,1.12]:g.box(Vector3(x,.995,-.1),Vector3(.07,.03,.7),"6e4a30")
	g.rod(Vector3(2.35,.05,-1.15),Vector3(2.35,2.4,-1.15),.055,K.CHROME,.9,8)
	g.solid(Vector3(2.35,.06,-1.15),Vector3(.72,.1,.72),K.IRON,.7,Vector3.ZERO,10)
	K.tube(g,[Vector3(2.35,2.36,-1.15),Vector3(1.6,2.62,-.85),Vector3(.95,2.32,-.2)],.043,K.CHROME,7)
	var old=K.turn(g,Vector3(.92,2.16,-.12),Vector3(.24,.4,.12))
	g.solid(Vector3(0,.06,0),Vector3(.95,.12,.95),"c9c8b4",.72,Vector3.ZERO,12)
	g.solid(Vector3(0,-.01,0),Vector3(.98,.03,.98),K.CAST,1.,Vector3.ZERO,12)
	for i in 6:
		var a=Vector2.from_angle(i*TAU/6.)*.3
		g.solid(Vector3(a.x,-.035,a.y),Vector3(.21,.03,.21),"f4e7ac" if i!=2 else K.SOOT,1.,Vector3.ZERO,9)
	g.frame=old
	# Monitor, drip stands, folding screen, oxygen and the instrument tray.
	g.box(Vector3(-.62,.52,-1.),Vector3(.62,.9,.5),"868d80")
	for i in 3:g.box(Vector3(-.62,.27+i*.26,-.74),Vector3(.53,.2,.03),"a4a898")
	g.box(Vector3(-.62,1.22,-1.02),Vector3(.55,.42,.34),"4b5752")
	g.box(Vector3(-.62,1.23,-.84),Vector3(.43,.29,.02),"1e312c")
	K.tube(g,[Vector3(-.8,1.22,-.825),Vector3(-.7,1.22,-.825),Vector3(-.66,1.33,-.825),Vector3(-.61,1.13,-.825),Vector3(-.57,1.22,-.825),Vector3(-.44,1.22,-.825)],.009,"8fe08c",4)
	for v in [[-.18,.72],[1.95,.62]]:
		g.rod(Vector3(v[0],0,v[1]),Vector3(v[0],1.95,v[1]),.024,K.CHROME,1.,5)
		for i in 4:g.rod(Vector3(v[0],.09,v[1]),Vector3(v[0]+.27*cos(i*1.57+.4),.03,v[1]+.27*sin(i*1.57+.4)),.018,K.CHROME,1.,4)
		g.rod(Vector3(v[0]-.17,1.93,v[1]),Vector3(v[0]+.17,1.93,v[1]),.014,K.CHROME,1.,4)
		g.solid(Vector3(v[0]+.14,1.71,v[1]),Vector3(.18,.34,.07),"c4c9a8",.7)
		g.box(Vector3(v[0]+.14,1.65,v[1]+.036),Vector3(.13,.16,.012),"a63f30" if v[0]<0 else "7ea08d")
		K.tube(g,[Vector3(v[0]+.14,1.53,v[1]),Vector3(v[0]+.22,1.05,v[1]+.03),Vector3(.62 if v[0]<0 else 1.35,1.02,.1)],.011,"a63f30" if v[0]<0 else "c9d0bb",4)
	for i in 3:
		old=K.turn(g,Vector3(-2.24+.82*i,0,-.2+.24*(i%2)),Vector3(0,.55 if i%2 else -.55,0))
		for s in [-1,1]:g.rod(Vector3(.42*s,0,0),Vector3(.42*s,1.72,0),.022,pipe,1.,5)
		g.rod(Vector3(-.42,1.7,0),Vector3(.42,1.7,0),.02,pipe,1.,5)
		if i<2:g.box(Vector3(0,.98,0),Vector3(.8,1.4,.025),drape)
		else:g.solid(Vector3(-.12,1.26,0),Vector3(.55,.84,.025),drape,.55,Vector3(0,0,.1),5)
		for k in 3:
			if i<2:g.box(Vector3(-.25+.25*k,.98,.02),Vector3(.03,1.38,.02),Color(drape).darkened(.25))
		g.frame=old
	for i in 3:
		var p=Vector3(-2.3+.3*i,0,-1.26)
		g.rod(p,p+Vector3(0,1.05,0),.13,["5e7f6c","5e7f6c","97999a"][i],1.,9)
		g.rod(p+Vector3(0,1.05,0),p+Vector3(0,1.21,0),.07,K.CHROME,.8,7)
	g.box(Vector3(1.75,.86,.78),Vector3(.62,.03,.42),K.CHROME,Vector3(0,.3,0))
	for s in [-1,1]:g.rod(Vector3(1.75+.22*s,.86,.78),Vector3(1.75-.22*s,.03,.78),.018,K.CHROME,1.,4)
	for i in 6:g.rod(Vector3(1.55+.075*i,.89,.66+.02*(i%3)),Vector3(1.59+.075*i,.89,.9),.011,"dfe0d6" if i%3 else "7c2b22",1.,4)
	g.solid(Vector3(-1.3,.3,1.25),Vector3(.5,.58,.5),"a33e2c",1.14,Vector3.ZERO,9)
	for i in 5:g.solid(Vector3(-1.3+.12*sin(i*2.),.61+.03*i,1.25+.11*cos(i*2.)),Vector3(.21,.1,.2),"cfc4ab" if i%2 else "8a3a2c",.6,Vector3(.2*i,i,.2),6)

# Dead Mall. The carousel stopped with the power and half its canopy blew in.
static func carousel(g):
	var red="a2432f"
	var cream="d5c292"
	var gold="b98d3d"
	g.solid(Vector3(0,.11,0),Vector3(6.1,.22,6.1),"6f5b48",.99,Vector3.ZERO,16)
	g.solid(Vector3(0,.27,0),Vector3(5.7,.14,5.7),"8e6b45",1.,Vector3.ZERO,16)
	for i in 16:
		var a=(i+.5)*TAU/16.
		g.box(Vector3(cos(a)*2.95,.13,sin(a)*2.95),Vector3(.05,.2,1.1),red if i%2 else cream,Vector3(0,-a,0))
	for i in 24:
		var a=i*TAU/24.
		g.box(Vector3(cos(a)*1.9,.348,sin(a)*1.9),Vector3(1.75,.014,.035),"5e452f",Vector3(0,-a,0))
	# Mirrored drum with a gilt cornice; several mirrors are gone.
	g.solid(Vector3(0,1.62,0),Vector3(1.6,2.6,1.6),"7c4a35",1.,Vector3.ZERO,12)
	for i in 12:
		var a=(i+.5)*TAU/12.
		var d=Vector3(cos(a),0,sin(a))
		g.box(d*.79+Vector3(0,1.72,0),Vector3(.03,1.36,.33),["9fb0a8","879d98","2f2f2e"][0 if i%4<2 else (1 if i%4==2 else 2)],Vector3(0,-a,0))
		g.rod(d.rotated(Vector3.UP,.262)*.81+Vector3(0,.4,0),d.rotated(Vector3.UP,.262)*.81+Vector3(0,2.8,0),.035,gold,1.,5)
	for y in [.44,2.52,2.86]:g.solid(Vector3(0,y,0),Vector3(1.86,.13,1.86),gold,.94,Vector3.ZERO,12)
	# Twelve canopy gores. Three are missing and one hangs from its rib.
	var peak=Vector3(0,4.5,0)
	for i in 12:
		var a=i*TAU/12.+.13
		var b=a+TAU/12.
		var p=Vector3(cos(a)*2.72,3.02,sin(a)*2.72)
		var q=Vector3(cos(b)*2.72,3.02,sin(b)*2.72)
		g.rod(p,peak,.04,"5e452f",1.,4)
		g.rod(p,q,.045,gold,1.,5)
		if i in [2,3,9]:
			if i==9:
				for v in [[p,p.lerp(peak,.45),p+Vector3(.15,-1.1,.1)],[p,p+Vector3(.15,-1.1,.1),p.lerp(peak,.45)]]:g.tri(g.frame*v[0],g.frame*v[1],g.frame*v[2],Color(cream))
			continue
		var c=Color(red if i%2 else cream)
		for v in [[peak,q,p],[peak-Vector3(0,.04,0),p-Vector3(0,.04,0),q-Vector3(0,.04,0)]]:
			g.tri(g.frame*v[0],g.frame*v[2],g.frame*v[1],c if v[0]==peak else c.darkened(.45))
		var m=(p+q)*.5
		g.box(m+Vector3(0,-.16,0),Vector3(.04,.36,1.42),red if i%2==0 else cream,Vector3(0,-(a+b)*.5,0))
		g.solid(m+Vector3(0,-.36,0),Vector3(.045,.14,.7),red if i%2==0 else cream,.2,Vector3(PI,-(a+b)*.5,0),4)
		if i%2:g.solid(m*1.012+Vector3(0,.02,0),Vector3(.13,.13,.13),"f0d58a" if i!=5 else K.SOOT,.8,Vector3.ZERO,6)
	g.solid(peak+Vector3(0,.12,0),Vector3(.44,.34,.44),gold,.3,Vector3.ZERO,8)
	g.rod(peak+Vector3(0,.2,0),peak+Vector3(0,.95,0),.028,gold)
	g.solid(peak+Vector3(.3,.76,0),Vector3(.55,.3,.02),red,.15,Vector3(0,0,-1.57),4)
	var tints=["d2c3a1","6e4a36","a8a294","3f3a38","c49a63","8d5b42","b7b1a2"]
	for i in 7:
		var a=.42+i*TAU/7.
		var r=1.98 if i%2 else 1.62
		var fallen=i==2
		var pole=Vector3(cos(a)*r,0,sin(a)*r)
		if not fallen:g.rod(pole+Vector3(0,.34,0),pole+Vector3(0,3.2,0),.032,gold,1.,6)
		var lift=.72+.26*sin(i*2.1)
		var old=K.turn(g,pole+Vector3(0,.52 if fallen else lift+.32,0),Vector3(1.4 if fallen else 0.,-a,0))
		horse(g,tints[i],[red,"4c6b78",gold,"5a7350"][i%4])
		g.frame=old
	# Toppled trolley and paper cups on the steps.
	var old=K.turn(g,Vector3(-2.15,.3,3.0),Vector3(.25,.5,1.3))
	for s in [-1,1]:
		for i in 4:g.rod(Vector3(-.4,.35+.12*i,.27*s),Vector3(.42,.4+.12*i,.31*s),.014,K.CHROME,1.,4)
		for i in 5:g.rod(Vector3(-.4+.2*i,.3,.27*s),Vector3(-.4+.2*i,.8,.3*s),.012,K.CHROME,1.,4)
		for x in [-.36,.3]:g.rod(Vector3(x,.0,.2*s-.03),Vector3(x,.0,.2*s+.03),.08,K.RUBBER,1.,8)
	for i in 5:g.rod(Vector3(-.4+.2*i,.32,-.27),Vector3(-.4+.2*i,.32,.27),.012,K.CHROME,1.,4)
	g.rod(Vector3(-.52,.88,-.3),Vector3(-.52,.88,.3),.03,red)
	g.frame=old

# Faces local +Z, saddle at the origin.
static func horse(g,tint,cloth):
	g.solid(Vector3(0,0,0),Vector3(.33,.4,.98),tint,.8)
	g.solid(Vector3(0,.02,-.4),Vector3(.35,.4,.3),tint,.8)
	g.rod(Vector3(0,.08,.36),Vector3(0,.55,.62),.14,tint,.66,7)
	g.rod(Vector3(0,.58,.54),Vector3(0,.42,.88),.1,tint,.68,7)
	for i in 4:g.box(Vector3(0,.26+.11*i,.34+.065*i),Vector3(.06,.17,.11),"4e3527",Vector3(-.4,0,0))
	g.solid(Vector3(0,.21,-.03),Vector3(.38,.09,.42),cloth,.8)
	g.box(Vector3(0,.02,-.03),Vector3(.37,.34,.36),cloth)
	g.solid(Vector3(0,.32,-.17),Vector3(.24,.13,.09),"b98d3d",.6)
	for s in [-1,1]:
		K.tube(g,[Vector3(.1*s,-.12,.36),Vector3(.11*s,-.36,.56),Vector3(.11*s,-.55,.4)],.055,tint,5)
		K.tube(g,[Vector3(.1*s,-.12,-.4),Vector3(.12*s,-.38,-.46),Vector3(.12*s,-.6,-.66)],.055,tint,5)
	K.tube(g,[Vector3(0,.12,-.52),Vector3(0,.02,-.72),Vector3(0,-.28,-.78)],.055,"4e3527",5)

# Silent Campus. Rear door open, tyres down, the bags never made it on.
static func school_bus(g):
	var yellow="bf9035"
	var dark="2b2a2d"
	var pale="d1a748"
	K.stain(g,Vector3(0,0,.2),Vector2(9.4,4.),"5a5548",.05)
	var old=K.turn(g,Vector3(0,-.03,0),Vector3(.022,0,-.012))
	g.box(Vector3(-.5,.62,0),Vector3(6.6,.36,2.1),K.IRON)
	g.solid(Vector3(-.75,1.32,0),Vector3(6.15,1.12,2.42),yellow,.985)
	g.box(Vector3(-.75,2.16,0),Vector3(6.0,.72,2.3),dark)
	g.solid(Vector3(-.75,2.68,0),Vector3(6.15,.34,2.4),yellow,.9)
	g.solid(Vector3(-.75,2.87,0),Vector3(5.8,.1,1.9),pale,.8)
	# Bonnet, grille and split screen.
	g.solid(Vector3(2.86,1.13,0),Vector3(1.32,.86,1.94),yellow,.88,Vector3.ZERO,8,Vector3(-.06,0,0))
	g.box(Vector3(2.8,1.58,0),Vector3(1.1,.03,.34),"a87a2b")
	g.box(Vector3(3.52,1.08,0),Vector3(.06,.56,1.1),dark)
	for i in 5:g.box(Vector3(3.56,.88+i*.1,0),Vector3(.04,.035,1.02),K.CHROME)
	for s in [-1,1]:
		g.rod(Vector3(3.5,1.12,.76*s),Vector3(3.58,1.12,.76*s),.14,"e4d9a8" if s>0 else K.SOOT,1.,9)
		g.box(Vector3(2.33,2.12,.55*s),Vector3(.05,.72,.98),"4b6164" if s>0 else "38474a",Vector3(0,0,.12))
		for y in [1.02,1.5]:g.box(Vector3(-.75,y,1.215*s),Vector3(6.1,.075,.03),dark)
		for i in 9:
			var x=-3.62+i*.72
			g.box(Vector3(x,2.16,1.165*s),Vector3(.1,.78,.06),yellow)
			if i==8:continue
			var broken=(i*3+int(s))%5==0
			if not broken:g.box(Vector3(x+.36,2.0 if (i+int(s))%3 else 2.12,1.16*s),Vector3(.62,.36 if (i+int(s))%3 else .6,.03),"4d6467")
			else:
				for k in 3:g.solid(Vector3(x+.2+.16*k,1.88,1.16*s),Vector3(.16,.22+.1*(k%2),.02),"7b9190",0.,Vector3.ZERO,4)
			g.box(Vector3(x+.36,2.2,1.17*s),Vector3(.62,.03,.03),K.CAST)
		for x in [-2.75,2.62]:
			K.ring(g,Vector3(x,.52,1.17*s),.62,.06,"7d5c26",8,Vector3(0,0,1.),PI,TAU)
			var f=K.turn(g,Vector3(x,.5,.98*s),Vector3(0,PI*.5+(.2 if x>0 else 0.),0))
			K.wheel(g,Vector3.ZERO,.52,.36,K.CAST,.14 if s>0 and x<0 else 0.)
			g.frame=f
		g.box(Vector3(3.62,.56,.05*s),Vector3(.16,.24,2.2),K.IRON)
		for v in [[2.36,2.72],[-3.8,2.72]]:
			g.box(Vector3(v[0],v[1],.62*s),Vector3(.12,.24,.72),dark)
			g.rod(Vector3(v[0]-.07,v[1],.42*s),Vector3(v[0]+.07,v[1],.42*s),.09,"c23b27",1.,9)
			g.rod(Vector3(v[0]-.07,v[1],.8*s),Vector3(v[0]+.07,v[1],.8*s),.09,"dd9a35",1.,9)
	# Crossing arm sign, mirrors, roof hatch, ladder of rivet lines and rust.
	g.rod(Vector3(1.72,1.78,1.24),Vector3(1.72,1.78,1.66),.03,K.IRON)
	g.rod(Vector3(1.7,1.78,1.62),Vector3(1.74,1.78,1.62),.3,"b23625",1.,8)
	g.rod(Vector3(1.69,1.78,1.62),Vector3(1.755,1.78,1.62),.25,"c7452f",1.,8)
	g.box(Vector3(1.76,1.78,1.62),Vector3(.014,.09,.36),K.BONE)
	for s in [-1,1]:
		K.tube(g,[Vector3(2.4,1.9,1.05*s),Vector3(2.95,2.1,1.36*s)],.024,K.IRON,4)
		g.box(Vector3(2.98,2.02,1.38*s),Vector3(.07,.4,.24),K.SOOT)
	for x in [-2.5,.6]:
		g.box(Vector3(x,2.95,0),Vector3(.74,.07,.66),pale if x>0 else K.SOOT)
		if x<0:g.box(Vector3(x-.42,3.16,0),Vector3(.06,.62,.66),pale,Vector3(0,0,.5))
	for i in 7:g.box(Vector3(-3.3+i*.84,2.925,0),Vector3(.035,.03,1.9),"9b732c")
	K.flakes(g,Vector3(-.75,2.935,0),Vector2(5.4,1.7),16)
	# Sills weep onto the flanks, rust starts at the skirt and wheel arches.
	for s in [-1,1]:
		var side=K.turn(g,Vector3(-.75,0,1.222*s),Vector3(0,0 if s>0 else PI,0))
		K.grime(g,Vector3(-2.9,1.74,0),Vector3(2.9,1.74,0),.34,15,"7a5426")
		K.grime(g,Vector3(-2.9,1.0,.012),Vector3(2.9,1.0,.012),.26,11,K.RUST)
		K.flakes(g,Vector3(0,.86,.004),Vector2(5.8,.22),12,K.RUST,Vector3(PI*.5,0,0),.17)
		for x in [-1.9,.1,1.9]:g.box(Vector3(x,1.3,0),Vector3(.02,.82,.014),"8d6722")
		g.solid(Vector3(1.05,1.27,0),Vector3(.7,.3,.03),"a67c2c",.6,Vector3(0,0,.1),7)
		g.frame=side
	# Rear emergency door swung open, step and the alarm lamp above it.
	g.box(Vector3(-3.84,1.62,0),Vector3(.05,1.72,.94),K.SOOT)
	g.box(Vector3(-4.2,1.62,.55),Vector3(.86,1.66,.06),yellow,Vector3(0,.35,0))
	g.box(Vector3(-4.2,2.06,.59),Vector3(.6,.52,.03),"4d6467",Vector3(0,.35,0))
	g.box(Vector3(-4.,.6,0),Vector3(.3,.07,.95),K.CAST)
	g.solid(Vector3(-3.86,2.62,0),Vector3(.12,.16,.2),"d8432c",.8)
	for s in [-1,1]:g.rod(Vector3(-3.83,1.12,.88*s),Vector3(-3.89,1.12,.88*s),.1,"a12e20",1.,9)
	g.frame=old
	# Backpacks, a lunch tin, exercise books and one shoe behind the bus.
	for v in [[Vector3(-4.9,0,.75),"4b6e7f",.4],[Vector3(-5.25,0,-.25),"a04433",1.7],[Vector3(-4.65,0,1.55),"5f7a4a",2.8],[Vector3(-1.3,0,1.85),"8d6a9a",.9]]:K.bag(g,v[0],v[1],v[2])
	for i in 8:g.box(Vector3(-4.6+.62*sin(i*2.2),.025,.35+1.1*cos(i*1.6)),Vector3(.3,.018,.22),["d5ccb2","b3543f","d5ccb2","647f88"][i%4],Vector3(0,i*.9,0))
	g.box(Vector3(-4.35,.1,-.75),Vector3(.32,.2,.17),"b5462f",Vector3(0,.4,0))
	for i in 4:K.grass(g,Vector3(-2.4+i*1.7,0,1.55+.1*sin(i*4.)),.95)

# Last Fill. The canopy buckled over the island; its price board outlived it.
static func forecourt(g):
	var white="c9c1a6"
	var red="a53f2c"
	var green="5e7d63"
	g.solid(Vector3(.6,.1,.1),Vector3(6.6,.2,1.5),K.STONE,.98)
	for i in 11:g.box(Vector3(-2.45+i*.61,.12,.86),Vector3(.3,.19,.05),K.WARN if i%2 else K.IRON)
	# Upright column at the left, folded column at the right.
	g.box(Vector3(-1.5,1.9,.1),Vector3(.4,3.5,.4),white)
	g.box(Vector3(-1.5,.55,.1),Vector3(.52,.75,.52),red)
	for s in [-1,1]:g.box(Vector3(-1.5+.23*s,2.2,.1),Vector3(.07,2.5,.3),K.CAST)
	g.box(Vector3(2.5,.72,.1),Vector3(.4,1.1,.4),white,Vector3(0,0,-.12))
	g.box(Vector3(2.98,1.42,.1),Vector3(.38,.95,.38),white,Vector3(0,0,-.95))
	g.solid(Vector3(2.62,1.22,.1),Vector3(.5,.34,.46),K.RUST,.7,Vector3(0,.2,.4),6)
	# One rigid slab: fascia, dirty roof sheets, ribs, lights and a tear.
	var old=K.turn(g,Vector3(.75,2.72,.1),Vector3(.03,0,-.42))
	g.box(Vector3(0,0,0),Vector3(6.,.16,4.1),"85806f")
	for s in [-1,1]:
		g.box(Vector3(0,.12,2.05*s),Vector3(6.1,.6,.1),white)
		g.box(Vector3(0,.0,2.11*s),Vector3(6.12,.2,.03),red)
		g.box(Vector3(3.05*s,.12,0),Vector3(.1,.6,4.2),white)
		g.box(Vector3(3.11*s,.0,0),Vector3(.03,.2,4.2),red)
	for i in 9:
		if i==6:continue
		g.box(Vector3(-2.64+i*.66,.115,0),Vector3(.63,.07,3.9),["a49c86","978f7a","afa68e"][i%3])
		g.box(Vector3(-2.31+i*.66,.17,0),Vector3(.05,.06,3.9),"6f6a5c")
	for i in 5:g.box(Vector3(1.32,.02,-1.6+i*.8),Vector3(.7,.05,.09),K.RUST)
	g.solid(Vector3(1.32,.2,.7),Vector3(.52,.05,1.1),"8f8874",.4,Vector3(.5,.2,.9),5)
	# Rust follows the ribs, water stains pool at the low end, paint curls off.
	for i in 8:
		for k in 5:K.scab(g,Vector3(-2.38+i*.66,.16,-1.75+k*.83+.2*sin(i*3.+k)),.4+.45*absf(sin(i*2.+k*3.)),.09+.09*absf(cos(i+k*2.)),"6f4a34" if (i+k)%3 else "8a5a3a",i+k*1.7,.06*sin(k*4.))
	K.flakes(g,Vector3(1.6,.156,0),Vector2(2.2,3.4),10,"7d7462",Vector3.ZERO,.42)
	K.flakes(g,Vector3(-1.3,.225,0),Vector2(.9,.9),6,"a49c86",Vector3.ZERO,.16)
	for s in [-1,1]:
		var side=K.turn(g,Vector3(0,0,2.104*s),Vector3(0,0 if s>0 else PI,0))
		K.grime(g,Vector3(-2.9,.38,0),Vector3(2.9,.38,0),.24,14,"6d5a46")
		K.flakes(g,Vector3(0,.02,.025),Vector2(5.8,.16),9,"cfc6ab",Vector3(PI*.5,0,0),.11)
		for x in [-1.5,0.,1.5]:g.box(Vector3(x,.12,0),Vector3(.02,.58,.02),"8a8371")
		g.frame=side
	g.solid(Vector3(2.1,.13,-1.1),Vector3(1.1,.09,.9),"8b836f",.55,Vector3(.06,.3,-.05),9)
	g.solid(Vector3(3.02,.12,1.2),Vector3(.16,.44,.5),"a79f88",.6,Vector3(0,0,.12),7)
	for i in 5:
		var a=PI*.5+i*TAU/5.
		g.solid(Vector3(-1.3+.45*cos(a),.19,.45*sin(a)),Vector3(.5,.03,.5),red,0.,Vector3(0,-a+PI*.5,0),4,Vector3(0,0,.0))
	g.solid(Vector3(-1.3,.195,0),Vector3(.72,.05,.72),"c65a3b",1.,Vector3.ZERO,5)
	for x in [-1.8,1.9]:
		for z in [-1.,1.]:g.box(Vector3(x,-.1,z),Vector3(.9,.05,.44),"e7dcae" if x<0 else K.SOOT)
	K.tube(g,[Vector3(2.4,-.1,.6),Vector3(2.5,-.45,.62),Vector3(2.3,-.7,.75)],.018,K.RUBBER,4)
	g.frame=old
	for x in [-.55,.95]:
		old=K.turn(g,Vector3(x,.2,.1),Vector3(0,0,-.05 if x>0 else 0.))
		g.solid(Vector3(0,.62,0),Vector3(.66,1.24,.46),green)
		g.box(Vector3(0,1.42,0),Vector3(.76,.46,.5),white)
		g.box(Vector3(0,1.7,0),Vector3(.82,.09,.56),red)
		for s in [-1,1]:
			g.box(Vector3(0,1.46,.256*s),Vector3(.58,.26,.014),K.SOOT)
			for i in 2:g.box(Vector3(.04,1.52-.12*i,.266*s),Vector3(.34,.07,.01),"d9d29a" if x<0 else "6d6b55")
		g.box(Vector3(.36,.95,.12),Vector3(.1,.24,.12),K.IRON)
		K.tube(g,[Vector3(.36,1.3,0),Vector3(.62,.95,.12),Vector3(.58,.3,.25),Vector3(.42,.86,.18)],.034,K.RUBBER,5)
		g.frame=old
	K.tube(g,[Vector3(-.95,.5,.5),Vector3(-1.05,.04,1.05),Vector3(-.4,.03,1.5),Vector3(.3,.03,1.35)],.036,K.RUBBER,6)
	g.box(Vector3(.42,.07,1.35),Vector3(.3,.1,.1),"b9493a",Vector3(0,.3,0))
	K.stain(g,Vector3(.4,0,1.55),Vector2(2.4,1.3),"302d34",.3)
	# Price board on two posts, bulbs out on the bottom row.
	old=K.turn(g,Vector3(-3.35,0,-.7),Vector3(0,.22,.045))
	for s in [-1,1]:g.box(Vector3(.62*s,2.2,0),Vector3(.16,4.4,.18),K.CAST)
	g.box(Vector3(0,.18,0),Vector3(1.9,.36,.7),K.STONE)
	g.box(Vector3(0,4.55,0),Vector3(1.9,.95,.34),red)
	g.box(Vector3(0,3.1,0),Vector3(1.8,1.86,.26),K.IRON)
	for i in 3:
		g.box(Vector3(0,3.68-.58*i,.14),Vector3(1.62,.47,.03),white if i<2 else "8f8873")
		g.box(Vector3(-.55,3.68-.58*i,.165),Vector3(.38,.3,.014),[red,green,"4b5a63"][i])
		for k in 3:g.box(Vector3(-.06+.28*k,3.68-.58*i,.165),Vector3(.17,.3 if (i+k)%2 else .22,.014),K.SOOT)
	for i in 6:
		var y=4.06+.98*(i%2)
		g.solid(Vector3(-.76+.3*i,y,.18),Vector3(.1,.1,.08),"f2dc94" if i!=3 else K.SOOT,.8)
	g.frame=old

# Tollway. Barrier snapped by the last car that did not stop.
static func toll_booth(g):
	var cream="b7ab8a"
	var green="43634d"
	var red="a8422e"
	g.solid(Vector3(0,.12,0),Vector3(7.4,.24,1.9),K.STONE,.985)
	for i in 12:g.box(Vector3(-3.38+i*.615,.14,.96),Vector3(.31,.21,.04),K.WARN if i%2 else K.IRON)
	# Glazed booth: skirt, posts, sills, drawer, roof with a lane lamp.
	g.box(Vector3(-.2,.76,-.05),Vector3(2.3,1.05,1.45),cream)
	g.box(Vector3(-.2,.98,-.05),Vector3(2.33,.2,1.48),green)
	g.box(Vector3(-.2,.5,.69),Vector3(1.5,.32,.03),"8f856b")
	g.box(Vector3(-.2,1.75,-.05),Vector3(2.04,1.,1.2),"26302f")
	for x in [-1.28,-.2,.88]:
		for z in [-.72,.62]:g.box(Vector3(x,1.76,z),Vector3(.12,1.06,.12),"857b62")
	for v in [[-.74,.625,0],[.34,.625,1],[-.74,-.725,0],[.34,-.725,0]]:
		if v[2]==0:g.box(Vector3(v[0],1.76,v[1]),Vector3(.95,.94,.03),"54696a")
		else:
			for k in 5:g.solid(Vector3(v[0]-.4+.2*k,1.42,v[1]),Vector3(.2,.24+.17*(k%3),.02),"87a09c",0.,Vector3(0,0,.1*sin(k*3.)),4)
	g.box(Vector3(.34,1.28,.8),Vector3(.72,.06,.42),K.CHROME)
	g.box(Vector3(.34,1.13,.98),Vector3(.5,.24,.05),"6a6d66")
	g.box(Vector3(.62,1.36,.86),Vector3(.2,.12,.14),K.SOOT)
	g.box(Vector3(-.2,2.38,-.02),Vector3(2.9,.2,2.),"6e6553")
	g.box(Vector3(-.2,2.5,-.02),Vector3(2.7,.07,1.82),green)
	for i in 6:g.box(Vector3(-1.36+i*.47,2.55,-.02),Vector3(.05,.05,1.8),"36503f")
	K.flakes(g,Vector3(-.2,2.55,-.02),Vector2(2.4,1.6),7)
	g.box(Vector3(-.95,2.76,-.3),Vector3(.72,.42,.6),"8a8674")
	for i in 4:g.box(Vector3(-.95,2.62+.09*i,.01),Vector3(.6,.035,.02),K.IRON)
	g.box(Vector3(.62,2.82,.3),Vector3(.82,.62,.2),K.IRON)
	for s in [-1,1]:g.box(Vector3(.62,2.82,.42),Vector3(.62,.11,.03),"d8452d",Vector3(0,0,.72*s))
	# Broken arm: counterweight box, red-and-white stub and the snapped length.
	g.box(Vector3(1.75,.72,.35),Vector3(.44,.98,.44),K.WARN)
	g.box(Vector3(1.75,1.24,.35),Vector3(.5,.09,.5),K.IRON)
	g.rod(Vector3(1.75,1.02,.35),Vector3(1.75,1.02,.68),.13,K.CAST,1.,9)
	for i in 3:g.box(Vector3(1.82+.33*i,1.1+.24*i,.72),Vector3(.38,.13,.07),red if i%2 else K.BONE,Vector3(0,0,.63))
	g.box(Vector3(1.42,.82,.72),Vector3(.4,.24,.1),K.IRON,Vector3(0,0,.63))
	var old=K.turn(g,Vector3(3.1,.09,1.75),Vector3(0,.5,.02))
	for i in 5:g.box(Vector3(-.76+.38*i,0,0),Vector3(.38,.13,.07),red if i%2 else K.BONE,Vector3(.03*i,0,0))
	for i in 3:g.solid(Vector3(-1.02,.0,-.03+.03*i),Vector3(.18,.05,.03),K.BONE,.1,Vector3(0,.3*(i-1),0),4,Vector3(-.05,0,0))
	g.frame=old
	# Crash cushion of dented drums at the nose of the island.
	for i in 5:
		var p=Vector3(-2.35-.62*(i/2),.24,-.36+.72*(i%2) if i<4 else 0.)
		if i==4:p.x=-3.5
		g.solid(p+Vector3(0,.46,0),Vector3(.6,.92,.6),"b98a32",.97,Vector3(.05*sin(i*4.),0,.07*cos(i*3.)),11)
		for y in [.3,.62]:g.solid(p+Vector3(0,y,0),Vector3(.62,.11,.62),K.IRON,1.,Vector3.ZERO,11)
		g.solid(p+Vector3(0,.93,0),Vector3(.5,.03,.5),"7f6026",1.,Vector3.ZERO,11)
	# Cantilever sign behind the booth, reflective arrow half peeled.
	g.solid(Vector3(2.75,.3,-.55),Vector3(.7,.6,.7),K.STONE,.85)
	g.rod(Vector3(2.75,.4,-.55),Vector3(2.75,5.2,-.55),.15,K.CAST,.82,9)
	for y in [4.35,5.05]:g.rod(Vector3(2.9,y,-.55),Vector3(-.7,y,-.55),.07,K.CAST,.9,7)
	for i in 5:g.rod(Vector3(2.6-.66*i,4.35 if i%2 else 5.05,-.55),Vector3(1.94-.66*i,5.05 if i%2 else 4.35,-.55),.04,K.CAST,1.,5)
	g.box(Vector3(.62,4.68,-.38),Vector3(2.9,1.36,.09),green)
	for v in [[Vector3(.62,5.33,-.325),Vector3(2.74,.05,.02)],[Vector3(.62,4.03,-.325),Vector3(2.74,.05,.02)],[Vector3(-.73,4.68,-.325),Vector3(.05,1.3,.02)],[Vector3(1.97,4.68,-.325),Vector3(.05,1.3,.02)]]:g.box(v[0],v[1],K.BONE)
	g.box(Vector3(1.6,4.66,-.325),Vector3(.12,.7,.02),K.BONE)
	for s in [-1,1]:g.box(Vector3(1.6+.13*s,4.42,-.325),Vector3(.12,.4,.02),K.BONE,Vector3(0,0,-.8*s))
	for i in 6:g.solid(Vector3(-.2+.42*sin(i*2.3)+.3*i,4.2+.2*(i%4),-.33),Vector3(.24,.16,.012),K.RUST if i%2 else "38523f",.6,Vector3(0,0,i),6)
	for i in 14:g.rod(Vector3(.2+.7*sin(i*2.4),.26,.85+.22*cos(i*3.1)),Vector3(.2+.7*sin(i*2.4),.275,.85+.22*cos(i*3.1)),.045,"c7a247" if i%2 else K.CHROME,1.,7)

# Quarantine Zone. Blast walls sprayed shut, one shoved over from inside.
static func checkpoint(g):
	var wall="98917f"
	var orange="b5622f"
	K.stain(g,Vector3(0,0,.1),Vector2(7.6,3.9),"5f5a4d",.05)
	for i in 3:
		var fallen=i==2
		var old=K.turn(g,Vector3(-2.7+1.62*i,.0 if not fallen else .34,-.55 if not fallen else .55),Vector3(0 if not fallen else 1.43,.03*(i-1)+(.16 if fallen else 0.),0.))
		g.solid(Vector3(0,.22,0),Vector3(1.55,.44,1.25),wall,.55,Vector3.ZERO,4)
		g.solid(Vector3(0,1.55,0),Vector3(1.52,2.4,.36),wall,.95,Vector3.ZERO,4)
		g.solid(Vector3(.05,2.55,0),Vector3(.6,.45,.2),"aaa28e",.4,Vector3(0,.2,.1),5)
		for s in [-1,1]:
			K.ring(g,Vector3(.42*s,2.76,0),.12,.022,K.RUST,7,Vector3.BACK,0.,PI)
			g.box(Vector3(.755*s,1.5,0),Vector3(.03,2.2,.3),"6f6a5c")
			# Sprayed hazard cross; paint ran at the ends.
			g.box(Vector3(0,1.62,.19),Vector3(1.32,.17,.012),orange,Vector3(0,0,.82*s))
		for k in 3:g.box(Vector3(-.42+.37*k,1.12-.1*(k%2),.194),Vector3(.045,.34,.01),orange)
		for k in 4:g.solid(Vector3(-.5+.34*k,.62+.2*(k%2),.2),Vector3(.2,.24,.012),"7b7464",.6,Vector3(0,0,k),6)
		g.frame=old
	# Taped fence, body bags, a decon footbath and hand sprayer.
	for i in 3:
		var old=K.turn(g,Vector3(-2.45+1.05*i,0,1.35),Vector3(0,1.5+.06*i,0))
		g.solid(Vector3(0,.16,0),Vector3(1.75,.3,.6),"3a3f40",.7,Vector3.ZERO,8)
		g.solid(Vector3(.62,.25,0),Vector3(.38,.26,.42),"3f4546",.6)
		g.box(Vector3(0,.32,0),Vector3(1.4,.02,.035),K.CHROME)
		g.box(Vector3(-.42,.315,.0),Vector3(.24,.02,.2),K.WARN if i else K.BONE)
		for x in [-.35,.25]:g.box(Vector3(x,.17,0),Vector3(.06,.33,.63),K.IRON)
		g.frame=old
	g.box(Vector3(.95,.1,1.62),Vector3(1.1,.2,.75),"47605f")
	g.box(Vector3(.95,.19,1.62),Vector3(.95,.03,.6),"8f9b52")
	# Light tower: trailer, engine, outriggers, telescoping mast, four heads.
	var old=K.turn(g,Vector3(2.75,0,-.35),Vector3(0,-.18,0))
	g.box(Vector3(0,.5,0),Vector3(1.9,.14,1.2),K.IRON)
	g.solid(Vector3(-.1,.98,0),Vector3(1.55,.85,1.05),K.WARN,.95)
	for i in 6:g.box(Vector3(-.4,.74+.1*i,.53),Vector3(.7,.045,.03),K.IRON)
	g.box(Vector3(.36,.98,.53),Vector3(.42,.4,.03),"4a4d49")
	for i in 3:g.box(Vector3(.25+.11*i,1.04,.55),Vector3(.05,.05,.02),["c23b27","e0b24a","74b06a"][i])
	g.rod(Vector3(-.62,1.4,-.2),Vector3(-.62,1.78,-.2),.05,K.RUST)
	for s in [-1,1]:
		var f=K.turn(g,Vector3(-.1,.34,.68*s),Vector3(0,PI*.5,0))
		K.wheel(g,Vector3.ZERO,.34,.2)
		g.frame=f
		for x in [-.85,.85]:
			g.rod(Vector3(x,.5,.5*s),Vector3(x*1.3,.5,1.05*s),.045,K.CAST)
			g.rod(Vector3(x*1.3,.62,1.05*s),Vector3(x*1.3,.04,1.05*s),.04,K.CHROME)
			g.solid(Vector3(x*1.3,.03,1.05*s),Vector3(.3,.05,.3),K.IRON,.9)
	K.tube(g,[Vector3(.95,.5,0),Vector3(1.8,.42,0)],.06,K.IRON)
	g.rod(Vector3(.62,.5,0),Vector3(.62,2.6,0),.1,K.CAST,1.,8)
	g.rod(Vector3(.62,2.5,0),Vector3(.6,4.35,0),.07,K.CHROME,1.,8)
	g.box(Vector3(.6,4.4,0),Vector3(1.75,.09,.09),K.IRON)
	for i in 4:
		var q=Vector3(-.16+.5*i,4.52 if i<3 else 4.28,.08)
		var f=K.turn(g,q,Vector3(.5,(i-1.5)*.16,0 if i<3 else -.7))
		g.box(Vector3(0,0,0),Vector3(.42,.36,.16),K.CAST)
		g.box(Vector3(0,0,.09),Vector3(.35,.29,.02),"fff0c0" if i in [0,1] else "57574f")
		for s in [-1,1]:g.box(Vector3(.23*s,0,.1),Vector3(.02,.4,.2),K.IRON)
		g.frame=f
	K.tube(g,[Vector3(.7,4.3,0),Vector3(.78,3.2,.1),Vector3(.7,2.2,.05),Vector3(.5,1.4,.1)],.018,K.RUBBER,4)
	g.frame=old
	# Loudspeaker post with the warning placard.
	g.rod(Vector3(1.35,0,-1.),Vector3(1.38,3.,-1.),.05,K.IRON,1.,7)
	for s in [-1,1]:g.rod(Vector3(1.38+.05*s,2.9,-1.),Vector3(1.38+.44*s,3.02,-.86),.07,"8a8d7e",2.6,9)
	g.box(Vector3(1.37,2.05,-.93),Vector3(.98,.98,.05),"e0ae45",Vector3(0,0,.785))
	K.trefoil(g,Vector3(1.37,2.01,-.898),.38)
