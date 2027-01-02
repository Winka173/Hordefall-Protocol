extends RefCounted
# Landmarks for forest, marsh, snow, ash and the hive. Ground at Y = 0, best side +Z.
const K=preload("res://old/landmark_parts.gd")

# Black Pine. Supper was still on the tripod when the helicopter came down.
static func camp(g):
	var canvas="857450"
	var inner="4a4231"
	K.stain(g,Vector3(0,0,.2),Vector2(5.4,3.9),"6b5a3c",.1)
	# Ridge tent, near fly rolled and one guy line slack.
	var r0=Vector3(-2.35,1.72,-.85)
	var r1=Vector3(.05,1.62,-.95)
	for r in [r0,r1]:
		for s in [-1,1]:g.rod(Vector3(r.x,0,r.z+.95*s),r+Vector3(0,.12,-.05*s),.045,"8a6a45",.8,6)
	g.rod(r0-Vector3(.15,0,0),r1+Vector3(.2,0,0),.04,"8a6a45")
	for s in [-1,1]:
		for i in 6:
			var a=r0.lerp(r1,i/6.)
			var b=r0.lerp(r1,(i+1)/6.)
			var lo=Vector3(0,-1.62,1.12*s)
			if s>0 and i in [4]:lo=Vector3(0,-.75,.52)
			var sag=Vector3(0,-.07*sin(i*2.),0)
			var c=Color([canvas,"7f6e4a","8c7b57"][i%3])
			for v in [[a,b,a+lo+sag],[b,b+lo+sag,a+lo+sag],[a,a+lo+sag,b],[b,a+lo+sag,b+lo+sag]]:g.tri(g.frame*v[0],g.frame*v[1],g.frame*v[2],c)
			g.box(a+lo*.5,Vector3(.035,.05,1.9),Color(canvas).darkened(.25),Vector3(atan2(1.62,1.12)*s,0,0))
	g.solid(Vector3(-1.1,.9,-.92),Vector3(.62,.42,.03),"8b5a3d",.9,Vector3(.95,0,.1),4)
	g.box(Vector3(-1.2,.06,-.9),Vector3(2.2,.06,1.7),inner)
	g.solid(Vector3(-1.25,.17,-.65),Vector3(1.75,.2,.6),"7a4436",.8)
	g.solid(Vector3(-2.,.24,-.65),Vector3(.4,.18,.45),"b3a27a",.75)
	for v in [[r0,Vector3(-3.05,0,-.9)],[r1,Vector3(.95,0,-1.1)]]:
		g.rod(v[0],v[1],.012,K.BONE,1.,3)
		g.rod(v[1]-Vector3(0,.02,0),v[1]+Vector3(.03,.2,0),.03,K.WOOD)
	# Fire ring, tripod, blackened pot and glowing heart.
	for i in 9:K.rock(g,Vector3(1.35+.62*cos(i*TAU/9.),0,.55+.62*sin(i*TAU/9.)),Vector3(.32,.24,.28),"857b6b",i*1.4)
	g.solid(Vector3(1.35,.05,.55),Vector3(.95,.08,.95),K.SOOT,.8,Vector3.ZERO,9)
	for i in 6:g.rod(Vector3(1.35+.48*cos(i*1.05),.08,.55+.48*sin(i*1.05)),Vector3(1.35-.1*cos(i*1.05),.3,.55-.1*sin(i*1.05)),.06,"4a3a2e" if i%2 else K.SOOT,.7,6)
	for i in 4:g.solid(Vector3(1.35+.14*cos(i*1.57),.15,.55+.14*sin(i*1.57)),Vector3(.15,.12,.15),"e5742c" if i%2 else "c94a22",.5,Vector3.ZERO,5)
	for i in 3:g.rod(Vector3(1.35+.85*cos(i*2.09+.4),0,.55+.85*sin(i*2.09+.4)),Vector3(1.35,1.85,.55),.032,"7d6040",.8,6)
	g.rod(Vector3(1.35,1.75,.55),Vector3(1.35,.92,.55),.012,K.CHROME,1.,3)
	g.solid(Vector3(1.35,.68,.55),Vector3(.46,.36,.46),K.SOOT,1.14,Vector3.ZERO,10)
	K.ring(g,Vector3(1.35,.86,.55),.25,.018,K.CAST,10,Vector3.BACK,0.,PI)
	# Split log seats, rucksack, rifle case, map crate and the bear hang.
	for v in [[Vector3(.35,.24,1.55),.12],[Vector3(2.45,.24,1.2),1.15]]:
		var d=Vector3(cos(v[1]),0,-sin(v[1]))*.72
		g.rod(v[0]-d,v[0]+d,.23,"6b4c35",.95,9)
		g.rod(v[0]+d,v[0]+d*1.02,.19,"c19a66",1.,9)
		g.rod(v[0]-d*1.02,v[0]-d,.2,"c19a66",1.,9)
		g.box(v[0]+Vector3(0,.2,0),Vector3(1.3,.05,.28),"b38b5b",Vector3(0,v[1],0))
	K.bag(g,Vector3(-.25,0,.85),"8b4a35",.4)
	K.bag(g,Vector3(-2.55,0,.65),"55603f",1.2)
	g.box(Vector3(-1.35,.22,1.15),Vector3(.72,.44,.5),"7d6240",Vector3(0,.2,0))
	g.box(Vector3(-1.35,.455,1.15),Vector3(.62,.012,.44),"cdbf95",Vector3(0,.32,0))
	K.tube(g,[Vector3(-1.55,.47,1.1),Vector3(-1.35,.47,1.22),Vector3(-1.15,.47,1.05)],.012,"b5412c",3)
	g.solid(Vector3(-1.12,.55,1.28),Vector3(.14,.2,.14),"e8b04a",.8,Vector3.ZERO,7)
	g.rod(Vector3(2.55,0,-.75),Vector3(2.45,3.1,-.7),.075,"6b4c35",.7,7)
	g.rod(Vector3(2.47,2.85,-.7),Vector3(1.75,3.02,-.6),.045,"6b4c35",.7)
	g.rod(Vector3(1.8,3.,-.6),Vector3(1.8,2.35,-.6),.012,K.BONE,1.,3)
	g.solid(Vector3(1.8,2.08,-.6),Vector3(.36,.55,.34),"5c6b4a",.5)
	for i in 5:
		g.rod(Vector3(2.95,.12+.22*(i/3),-.35+.24*(i%3)+.12*(i/3)),Vector3(3.6,.12+.22*(i/3),-.3+.24*(i%3)+.12*(i/3)),.115,"6b4c35",.95,7)
		g.rod(Vector3(2.93,.12+.22*(i/3),-.35+.24*(i%3)+.12*(i/3)),Vector3(2.95,.12+.22*(i/3),-.35+.24*(i%3)+.12*(i/3)),.1,"c19a66",1.,7)

# Toxic Marsh. The airboat outran the slick and then its drums let go.
static func airboat(g):
	var hull="7c8a7c"
	var red="a2452f"
	var slime="93a53c"
	K.stain(g,Vector3(0,0,.2),Vector2(7.4,4.3),"3f4531",.1)
	K.stain(g,Vector3(-.5,.013,.5),Vector2(5.2,2.8),"5c6a34",.3)
	K.stain(g,Vector3(2.1,.026,1.05),Vector2(2.4,1.4),slime,.2)
	for i in 8:g.solid(Vector3(1.6+.24*i,.07,1.2+.3*sin(i*2.)),Vector3(.24,.12,.22),"b9c65a",.4,Vector3(0,i,0),7)
	# Flat hull with a raked bow, gunwale and patched aluminium deck.
	var old=K.turn(g,Vector3(.0,.12,-.1),Vector3(.03,.12,.055))
	g.box(Vector3(-.3,.28,0),Vector3(4.2,.42,2.05),hull)
	g.solid(Vector3(2.3,.36,0),Vector3(1.15,.3,2.0),hull,.92,Vector3(0,0,.34),4)
	for s in [-1,1]:
		g.box(Vector3(-.2,.56,1.02*s),Vector3(4.45,.17,.09),red)
		g.box(Vector3(-.3,.3,1.04*s),Vector3(4.,.07,.03),"5d6a5f")
	for i in 6:g.box(Vector3(-1.95+.66*i,.505,0),Vector3(.6,.03,1.85),["8f978a","7f887b","969d8e"][i%3])
	g.box(Vector3(1.55,.53,-.5),Vector3(.62,.03,.5),K.RUST,Vector3(0,.3,0))
	for i in 7:g.solid(Vector3(-2.1+.7*i,.13,1.07),Vector3(.5,.28,.02),"4b5a34",.7,Vector3(0,0,.1*i),6)
	# Raised helm chair, stick and foot pedals.
	for s in [-1,1]:
		for x in [.05,.85]:g.rod(Vector3(x,.5,.38*s),Vector3(x*.7+.1,1.5,.3*s),.04,K.CHROME)
	g.box(Vector3(.42,1.55,0),Vector3(.72,.12,.72),"8d6a40")
	g.box(Vector3(.1,1.95,0),Vector3(.12,.72,.7),"8d6a40",Vector3(0,0,.15))
	g.solid(Vector3(.45,1.64,.05),Vector3(.5,.06,.45),"b3a27a",.5,Vector3(0,.2,0),5)
	g.rod(Vector3(.65,.5,.5),Vector3(.8,1.75,.52),.03,K.CHROME)
	g.rod(Vector3(.79,1.7,.52),Vector3(.82,1.88,.52),.05,red)
	g.box(Vector3(1.1,.95,0),Vector3(.12,.07,.8),K.IRON)
	# Aero engine, chain guard and the wire cage around a bent propeller.
	for s in [-1,1]:
		for x in [-1.75,-.75]:g.rod(Vector3(x,.5,.62*s),Vector3(-1.25,1.72,.22*s),.05,red)
	g.solid(Vector3(-1.2,1.68,0),Vector3(.95,.46,.5),"5b5a55",.9)
	for s in [-1,1]:
		for i in 3:
			g.rod(Vector3(-1.5+.3*i,1.76,.2*s),Vector3(-1.5+.3*i,1.95,.62*s),.12,"77756b",.9,8)
			for k in 3:g.rod(Vector3(-1.5+.3*i,1.81+.04*k,.32*s+.09*k*s),Vector3(-1.5+.3*i,1.825+.04*k,.35*s+.09*k*s),.15,K.IRON,1.,8)
		K.tube(g,[Vector3(-.95,1.7,.45*s),Vector3(-1.5,1.5,.55*s),Vector3(-1.85,1.62,.5*s)],.05,K.RUST,6)
	var c=Vector3(-2.05,1.85,0)
	for x in [-.24,.24]:
		K.ring(g,c+Vector3(x,0,0),1.38,.045,red,20,Vector3.RIGHT)
		for r in [.55,.98]:K.ring(g,c+Vector3(x,0,0),r,.018,K.CHROME,14,Vector3.RIGHT,0.,TAU,3)
	for i in 14:
		var a=i*TAU/14.
		var d=Vector3(0,cos(a),sin(a))
		g.rod(c+Vector3(-.24,0,0)+d*1.38,c+Vector3(.24,0,0)+d*1.38,.028,red,1.,4)
		if i in [3,4]:continue
		for x in [-.24,.24]:g.rod(c+Vector3(x,0,0)+d*.12,c+Vector3(x,0,0)+d*1.38,.016,K.CHROME,1.,3)
	g.rod(c-Vector3(.13,0,0),c+Vector3(.3,0,0),.13,K.IRON,1.,9)
	for i in 3:
		var a=i*TAU/3.+.35
		g.box(c+Vector3(0,.62*cos(a),.62*sin(a)),Vector3(.07,1.15 if i else .8,.2),"6a4a32",Vector3(a,.35,0))
		if i:g.box(c+Vector3(0,1.12*cos(a),1.12*sin(a)),Vector3(.075,.16,.205),K.WARN,Vector3(a,.35,0))
	for s in [-1,1]:
		g.box(Vector3(-2.72,1.62,.5*s),Vector3(.62,1.75,.05),"b2ac90",Vector3(0,.35,0))
		g.box(Vector3(-2.72,2.2,.5*s),Vector3(.64,.3,.06),red,Vector3(0,.35,0))
		g.rod(Vector3(-2.5,.55,.5*s),Vector3(-2.5,2.6,.5*s),.035,K.IRON)
	# Lashed drums, one burst through the gunwale.
	for v in [[Vector3(1.35,1.02,.45),Vector3.ZERO],[Vector3(1.75,1.02,-.35),Vector3(.08,0,.05)]]:drum(g,v[0],v[1])
	g.frame=old
	drum(g,Vector3(2.35,.4,1.35),Vector3(1.45,.6,0))
	g.solid(Vector3(2.62,.3,1.72),Vector3(.5,.42,.4),slime,.4,Vector3.ZERO,7)
	# Reeds, a drowned stump and a warning stake.
	for i in 11:
		var p=Vector3(-3.3+.23*i,0,1.6+.35*sin(i*2.3))
		for k in 3:g.rod(p+Vector3(.09*k,0,.05*k),p+Vector3(.09*k+.14*sin(i+k),1.05+.3*sin(i*1.7+k),.05*k),.022,"7a7f42" if k%2 else "5f6a35",.4,4)
		if i%2:g.rod(p+Vector3(.1*sin(i*1.),.86,0),p+Vector3(.13*sin(i*1.),1.18,0),.055,"6b4630",.9,6)
	g.solid(Vector3(3.15,.38,-1.25),Vector3(.75,.8,.7),"57483a",.55,Vector3(0,.3,.1),7)
	for i in 4:g.rod(Vector3(3.15,.2,-1.25),Vector3(3.15+.85*cos(i*1.6),.0,-1.25+.75*sin(i*1.6)),.13,"57483a",.25,6)
	g.rod(Vector3(3.3,0,.35),Vector3(3.42,1.85,.3),.05,K.WOOD)
	g.box(Vector3(3.4,1.6,.36),Vector3(.72,.6,.05),K.WARN,Vector3(0,-.1,-.1))
	g.solid(Vector3(3.4,1.66,.395),Vector3(.24,.24,.02),K.SOOT,.8)
	g.box(Vector3(3.4,1.47,.395),Vector3(.15,.1,.02),K.SOOT)

static func drum(g,p,tilt):
	var old=K.turn(g,p,tilt)
	g.rod(Vector3(0,-.48,0),Vector3(0,.48,0),.34,"5d7042",1.,12)
	for y in [-.46,-.16,.16,.46]:g.rod(Vector3(0,y-.025,0),Vector3(0,y+.025,0),.36,"47552f",1.,12)
	g.box(Vector3(0,.02,.345),Vector3(.3,.3,.02),K.WARN,Vector3(0,0,.785))
	g.frame=old

# White Silence. It kept ploughing the same road until the drift won.
static func snowcat(g):
	var orange="b4552c"
	var dark="323236"
	var snow="c9d0d0"
	var shade="a7b3ba"
	K.stain(g,Vector3(-.2,.01,-.1),Vector2(9.4,5.8),shade)
	K.stain(g,Vector3(.3,.04,.1),Vector2(7.4,4.4),snow,.6)
	var old=K.turn(g,Vector3(0,.05,0),Vector3(.0,.1,-.05))
	for s in [-1,1]:
		var z=1.22*s
		g.solid(Vector3(-.2,.52,z),Vector3(4.2,.6,.62),dark,1.)
		for i in 5:g.rod(Vector3(-1.75+.78*i,.42,z-.36),Vector3(-1.75+.78*i,.42,z+.36),.3,"6e655b",1.,10)
		for i in 21:
			var x=-2.15+.2*i
			for y in [.12,.93]:g.box(Vector3(x,y,z),Vector3(.13,.08,.84),K.IRON if i%2 else "4a4644")
		for i in 5:
			var a=-PI*.5+PI*(i+.5)/5.
			g.box(Vector3(1.92+.42*cos(a),.52+.42*sin(a),z),Vector3(.09,.24,.84),K.IRON,Vector3(0,0,a))
			g.box(Vector3(-2.3-.42*cos(a),.52+.42*sin(a),z),Vector3(.09,.24,.84),K.IRON,Vector3(0,0,-a))
	g.box(Vector3(-.2,.86,0),Vector3(3.9,.3,1.7),dark)
	g.solid(Vector3(-1.55,1.45,0),Vector3(1.7,.95,1.9),orange,.93)
	g.solid(Vector3(.45,1.72,0),Vector3(2.15,1.5,2.1),orange,.86)
	# Cab glazing, iced on the weather side.
	g.box(Vector3(1.4,2.02,0),Vector3(.08,.72,1.6),"31474d",Vector3(0,0,.12))
	g.box(Vector3(1.45,2.02,0),Vector3(.07,.78,.09),orange,Vector3(0,0,.12))
	for s in [-1,1]:
		for x in [0.05,.85]:g.box(Vector3(x,2.02,.97*s),Vector3(.66,.62,.06),"31474d" if s>0 else shade,Vector3(.09*s,0,0))
		g.box(Vector3(.45,1.28,1.06*s),Vector3(1.9,.1,.04),K.BONE)
		K.tube(g,[Vector3(1.3,2.3,1.*s),Vector3(1.7,2.35,1.3*s)],.025,dark,4)
		g.box(Vector3(1.72,2.22,1.32*s),Vector3(.07,.42,.24),dark)
	g.solid(Vector3(.45,2.56,0),Vector3(2.,.13,2.),"8a4023",.94)
	g.solid(Vector3(.25,2.72,-.15),Vector3(1.85,.3,1.75),snow,.62,Vector3(0,0,.05),9)
	for i in 4:g.box(Vector3(1.42,2.68,-.66+.44*i),Vector3(.16,.2,.28),"f0dfa4" if i in [1,2] else K.SOOT)
	g.rod(Vector3(-.35,2.6,.7),Vector3(-.35,3.05,.7),.03,dark)
	g.solid(Vector3(-.35,3.1,.7),Vector3(.24,.24,.24),"e8952f",.7,Vector3.ZERO,8)
	for i in 6:g.box(Vector3(-2.42,1.2+.1*i,0),Vector3(.04,.045,1.3),dark)
	g.rod(Vector3(-1.2,1.9,-.65),Vector3(-1.2,2.75,-.65),.08,K.RUST,1.,8)
	g.solid(Vector3(-1.62,1.98,.1),Vector3(1.4,.22,1.6),snow,.7,Vector3(0,.2,-.04),8)
	# Blade on push arms; plate ribs, worn cutting edge and a bent wing.
	for s in [-1,1]:
		g.rod(Vector3(1.3,.72,.62*s),Vector3(2.85,.62,.62*s),.09,K.WARN,1.,7)
		g.rod(Vector3(1.55,1.25,.4*s),Vector3(2.75,.95,.4*s),.06,K.CHROME,1.,7)
	for i in 4:
		var a=-.5+.33*i
		g.box(Vector3(3.0+.12*i*i*.3,.28+.3*i,0),Vector3(.1,.34,3.4),K.WARN if i<3 else "8f6a28",Vector3(0,0,-a*.8))
	for i in 6:g.box(Vector3(2.88,.75,-1.45+.58*i),Vector3(.14,1.05,.07),"7d5d25")
	g.box(Vector3(3.0,.1,0),Vector3(.14,.16,3.44),K.CHROME)
	g.box(Vector3(3.2,.75,1.95),Vector3(.1,1.1,.75),K.WARN,Vector3(0,.55,.1))
	K.flakes(g,Vector3(3.12,.75,-.2),Vector2(.7,2.8),9,K.RUST,Vector3(0,0,-1.45),.24)
	# Panel seams, handles, chipped edges and melt runs below the glass.
	for s in [-1,1]:
		var side=K.turn(g,Vector3(0,0,1.03*s),Vector3(.05*s,0 if s>0 else PI,0))
		for x in [-.1,.92]:g.box(Vector3(x*s,1.5,.03),Vector3(.022,.9,.02),"6b3420")
		g.box(Vector3(.42*s,1.1,.045),Vector3(1.95,.022,.02),"6b3420")
		g.box(Vector3(.78*s,1.56,.05),Vector3(.2,.045,.05),K.CHROME)
		K.grime(g,Vector3(-.3*s,1.68,.045),Vector3(1.2*s,1.68,.045),.5,8,"6a3a28")
		K.grime(g,Vector3(-.4*s,1.24,.05),Vector3(1.3*s,1.24,.05),.3,6,"8c8474")
		K.flakes(g,Vector3(.4*s,1.16,.05),Vector2(1.7,.36),7,"9f9a8c",Vector3(PI*.5,0,0),.12)
		g.frame=side
		side=K.turn(g,Vector3(-1.55,1.42,.955*s),Vector3(.03*s,0 if s>0 else PI,0))
		for x in [-.62,0.,.62]:g.box(Vector3(x,.02,.02),Vector3(.022,.8,.02),"6b3420")
		for i in 5:g.box(Vector3(-.32,.24-.09*i,.03),Vector3(.44,.03,.02),dark)
		g.solid(Vector3(.33,-.08,.012),Vector3(.42,.3,.03),"8f4426",.55,Vector3(0,0,.2),7)
		K.grime(g,Vector3(-.75,.36,.035),Vector3(.75,.36,.035),.42,7,"63402f")
		K.flakes(g,Vector3(0,-.32,.03),Vector2(1.4,.3),6,K.RUST,Vector3(PI*.5,0,0),.16)
		g.frame=side
	g.frame=old
	# Drift climbing the far track, ploughed ridge and marker canes.
	for v in [[Vector3(-1.7,.4,-1.55),Vector3(3.8,1.15,1.7),.1],[Vector3(.6,.3,-1.9),Vector3(3.4,.8,1.5),.4],[Vector3(-3.05,.3,.3),Vector3(1.6,.85,2.5),.2],[Vector3(3.95,.42,-.35),Vector3(1.5,.95,3.9),.05],[Vector3(4.35,.26,1.5),Vector3(1.3,.62,1.5),.5]]:g.solid(v[0],v[1],snow,.34,Vector3(0,v[2],0),9,Vector3(-.15,0,-.12))
	for i in 9:g.solid(Vector3(3.5+.3*(i%3),.14,-1.5+.42*i),Vector3(.45,.34,.4),snow if i%2 else shade,.6,Vector3(.2,i,.2),6)
	for v in [Vector3(-3.3,0,1.8),Vector3(1.2,0,2.05)]:
		g.rod(v,v+Vector3(.08,1.95,0),.035,"b5442f",1.,6)
		g.rod(v+Vector3(.05,1.3,0),v+Vector3(.065,1.55,0),.045,K.BONE,1.,6)
	g.box(Vector3(-.9,.3,1.95),Vector3(.75,.42,.5),"5c6b72",Vector3(.1,.3,.06))
	g.solid(Vector3(-.9,.56,1.95),Vector3(.8,.16,.55),snow,.7,Vector3(0,.3,0),8)

# Ashland. The watcher called it in, then the fire came up the ladder.
static func lookout(g):
	var soot="4b433d"
	var burnt="6d5745"
	var wood="97764f"
	var ember="d8602a"
	K.stain(g,Vector3(0,0,.2),Vector2(6.4,5.4),"463f39",.2)
	K.stain(g,Vector3(.8,.012,.9),Vector2(3.4,2.4),"655a50",.5)
	# Four splayed legs, two bracing lifts, front right leg burnt thin.
	var legs=[Vector3(-1.7,0,-1.5),Vector3(1.7,0,-1.5),Vector3(1.75,0,1.4),Vector3(-1.7,0,1.4)]
	var caps=[Vector3(-1.05,3.9,-1.0),Vector3(1.05,3.8,-1.0),Vector3(1.05,3.62,.95),Vector3(-1.05,3.8,.95)]
	for i in 4:
		var mid=legs[i].lerp(caps[i],.52)
		g.rod(legs[i],mid,.15 if i!=2 else .1,soot if i in [2,1] else burnt,.92,8)
		g.rod(mid,caps[i],.14 if i!=2 else .12,burnt if i==2 else wood,.95,8)
		g.solid(legs[i]+Vector3(0,.1,0),Vector3(.5,.24,.5),K.STONE,.8)
		var j=(i+1)%4
		for v in [[.05,.48],[.5,.95]]:
			if i==1 and v[0]>.4:continue
			g.rod(legs[i].lerp(caps[i],v[0]),legs[j].lerp(caps[j],v[1]),.055,soot if (i+int(v[0]*10.))%2 else burnt,1.,5)
			if not(i==2 and v[0]<.4):g.rod(legs[j].lerp(caps[j],v[0]),legs[i].lerp(caps[i],v[1]),.055,burnt,1.,5)
		g.rod(legs[i].lerp(caps[i],.5),legs[j].lerp(caps[j],.5),.06,soot,1.,5)
	for i in 5:g.solid(Vector3(1.72-.02*i,.4+.32*i,1.31-.05*i),Vector3(.05,.17,.05),ember,.5,Vector3(0,0,.1),5)
	# Listing cabin: scorched boards, blown windows and half a roof.
	var old=K.turn(g,Vector3(0,3.82,-.02),Vector3(.07,.03,-.075))
	g.box(Vector3(0,.06,0),Vector3(3.1,.16,2.9),burnt)
	for i in 8:
		if i==6:continue
		g.box(Vector3(-1.35+.39*i,.16,0),Vector3(.35,.05,2.85),soot if i>4 else ["97764f","a98a62"][i%2])
	for v in [[Vector3(-1.02,0,-.95),1.8],[Vector3(1.02,0,-.95),1.7],[Vector3(1.02,0,.95),.85],[Vector3(-1.02,0,.95),1.75]]:g.box(v[0]+Vector3(0,v[1]*.5+.15,0),Vector3(.15,v[1],.15),soot if v[1]<1. else burnt)
	for s in [0,1,2]:
		var f=K.turn(g,Vector3.ZERO,Vector3(0,[0.,PI*.5,PI][s],0))
		for i in 9:
			var h=.72
			if s==0:h=[.72,.7,.72,.6,.66,.4,.25,.5,.18][i]
			g.solid(Vector3(-.9+.225*i,.18+h*.5,.98),Vector3(.2,h,.06),(soot if s==0 and i>3 or i%4==0 else ["9a7a55","7f6449","a98a62"][i%3]),.9 if h>.65 else .4,Vector3.ZERO,4)
		if s:
			g.box(Vector3(0,.95,1.0),Vector3(2.1,.09,.16),burnt)
			g.box(Vector3(0,1.72,.98),Vector3(2.1,.14,.12),burnt)
			for x in [-.5,.5]:g.box(Vector3(x,1.33,.98),Vector3(.07,.7,.07),burnt)
			for k in 3:g.solid(Vector3(-.75+.7*k,1.12,.99),Vector3(.3,.26,.02),"7d9290",.1,Vector3.ZERO,4)
		g.frame=f
	for i in 8:
		var x=-1.55+.44*i
		for s in [-1,1]:
			if s>0 and i>3 or i==7:continue
			g.box(Vector3(x,2.12,.72*s),Vector3(.42,.06,1.72),["8f7256",soot,"a18362"][(i+int(s))%3],Vector3(.42*s,0,0))
	for i in 5:
		if i==1:continue
		g.rod(Vector3(.0+.38*i,2.46,0),Vector3(.0+.38*i,1.72+.1*(i%2),1.45-.24*i),.05,soot,.6,5)
	g.rod(Vector3(-1.7,2.5,0),Vector3(1.5,2.42,0),.075,burnt)
	# Fire finder on its stand, bunk frame and an antenna bent by the heat.
	g.rod(Vector3(.1,.16,.05),Vector3(.1,.95,.05),.07,K.IRON)
	g.rod(Vector3(.1,.95,.05),Vector3(.1,1.0,.05),.34,"9b8a58",1.,14)
	g.box(Vector3(.1,1.12,.05),Vector3(.55,.18,.05),K.IRON,Vector3(0,.6,0))
	K.tube(g,[Vector3(-1.3,2.4,-.6),Vector3(-1.35,3.3,-.6),Vector3(-1.1,3.8,-.45),Vector3(-.7,3.75,-.3)],.028,K.IRON,5)
	for s in [0,1]:g.rod(Vector3(-1.5,.16,1.4),Vector3(-1.5,1.02,1.4),.04,burnt)
	g.rod(Vector3(-1.5,1.,1.4),Vector3(.3,.95,1.42),.04,burnt)
	for i in 4:g.solid(Vector3(.75+.28*i,.24+.1*(i%2),.98),Vector3(.12,.05,.08),ember,.6,Vector3.ZERO,5)
	g.frame=old
	# Collapsed stair flight and burnt timbers heaped at the foot.
	var a=Vector3(-1.95,3.55,.95)
	var b=Vector3(-3.05,1.55,1.75)
	K.ladder(g,a,b,.7,6,burnt,Vector3(.35,0,.94).normalized())
	K.ladder(g,Vector3(-2.7,.25,2.35),Vector3(-1.05,.16,2.55),.7,5,soot,Vector3(0,.12,.99).normalized())
	for i in 9:
		var y=i*.7
		var q=Vector3(.75+.85*sin(i*2.4),.12+.09*(i%3),.95+.6*cos(i*1.8))
		g.rod(q-Vector3(cos(y),.05,sin(y))*.75,q+Vector3(cos(y),.12*(i%2),sin(y))*.75,.085,soot if i%2 else burnt,.6,6)
	for i in 7:g.solid(Vector3(.8+.7*sin(i*2.),.1,1.+.5*cos(i*2.7)),Vector3(.2,.09,.17),ember if i%2 else "8c3a20",.5,Vector3(0,i,0),5)
	g.box(Vector3(1.9,.35,.35),Vector3(.85,.62,.55),"6e6a62",Vector3(.2,.5,.15))
	g.box(Vector3(2.15,.62,.55),Vector3(.7,.04,.4),"8b8579",Vector3(.6,.5,.1))

# Hive Territory. Rib spires closed over whatever the containers held.
static func nest(g):
	var flesh="7a3b42"
	var pale="a05f56"
	var bone="b7a382"
	var pod="b9c257"
	for i in 9:
		var a=i*TAU/9.
		g.solid(Vector3(2.3*cos(a),.07,1.75*sin(a)),Vector3(2.4,.16+.06*(i%3),1.7),["5b2f36","6b373d","4f2a31"][i%3],.5,Vector3(0,-a,0),7)
	g.solid(Vector3(0,.35,0),Vector3(4.6,.75,3.5),"64343b",.72,Vector3.ZERO,11)
	# Seven hooked ribs, each a tapering chain of bone and gristle.
	for i in 7:
		var a=i*TAU/7.+.35
		var out=Vector3(cos(a),0,sin(a)*.82)
		var h=[5.4,4.2,3.1,2.5,3.3,4.6,5.0][i]
		var last=null
		for j in 8:
			var t=j/7.
			var q=out*lerpf(2.,.25,t*t)+out*sin(t*PI)*.75+Vector3(.12*sin(i*3.+j),.2+h*sin(t*1.45),.0)
			if last!=null:
				g.rod(last,q,lerpf(.36,.07,t),bone if j%3 else pale,.86,8)
				if j<6:g.solid(q,Vector3.ONE*lerpf(.75,.2,t),flesh,.7,Vector3(.3*i,a,.2*j),7)
				if j in [2,4]:g.solid(q+out*.24,Vector3(.16,.55,.16),bone,.05,Vector3(-.9*sin(a),0,.9*cos(a))*-1.,5)
			last=q
	# Brood sac, membrane veins and lit egg pods.
	g.loft([[.4,2.1,1.8,0],[1.,2.5,2.1,.1],[1.75,2.2,1.9,.15],[2.45,1.45,1.3,.05],[2.95,.6,.55,0]],flesh,12)
	for i in 9:
		var a=i*TAU/9.
		K.tube(g,[Vector3(1.32*cos(a),.7,1.15*sin(a)+.1),Vector3(1.3*cos(a+.15),1.3,1.1*sin(a+.15)+.12),Vector3(1.05*cos(a+.05),2.,.92*sin(a+.05)+.12),Vector3(.45*cos(a+.3),2.75,.4*sin(a+.3))],.06,pale if i%2 else "8f4a4b",5)
	for i in 12:
		var a=.3+i*.42
		var y=.85+.42*(i%4)
		var r=1.24-.17*absf(y-1.3)
		var p=Vector3(r*cos(a),y,r*.86*sin(a)+.14)
		g.solid(p,Vector3(.42,.44,.36),pod if i%3 else "d9a04a",.62,Vector3(.4*sin(a),a,.3),8)
		g.solid(p+Vector3(cos(a),.1,sin(a))*.17,Vector3(.18,.2,.17),"e2e489" if i%3 else "f0c878",.5,Vector3.ZERO,6)
	# Cocoons along the skirt; one still has a boot sticking out.
	for v in [[Vector3(1.75,.0,1.45),.25,-.1],[Vector3(-1.95,.0,1.35),-.3,.18]]:
		var old=K.turn(g,v[0],Vector3(.12,v[1],v[2]))
		g.loft([[0,.5,.42,0],[.45,.78,.66,0],[1.15,.7,.6,.03],[1.7,.42,.38,.06],[1.9,.14,.14,.08]],"b09a7c",9)
		for i in 5:K.ring(g,Vector3(0,.3+.3*i,.02),.38-.03*absf(i-1.5),.03,"cbbb9b",9,Vector3(.2*sin(i*2.),1.,.2*cos(i*3.)).normalized(),0.,TAU,4)
		g.solid(Vector3(.05,1.25,.24),Vector3(.24,.3,.14),"6a4a3e",.7)
		g.frame=old
	g.rod(Vector3(2.05,.42,1.75),Vector3(2.35,.3,2.05),.1,"4b5a44",1.,7)
	g.solid(Vector3(2.44,.24,2.12),Vector3(.2,.2,.38),K.RUBBER,.8,Vector3(0,.7,0))
	# Creeping tendrils and a swallowed barrier.
	for i in 8:
		var a=i*TAU/8.+.2
		var points=[]
		for j in 5:points.append(Vector3((2.1+.5*j)*cos(a+.12*sin(j*2.+i)),.16-.025*j,(1.55+.42*j)*sin(a+.12*sin(j*2.+i))))
		for j in 4:g.rod(points[j],points[j+1],.17-.033*j,"6b373d" if j%2 else "7a3b42",.8,6)
	g.box(Vector3(-2.75,.55,-.35),Vector3(.3,.9,1.5),"8f8a7c",Vector3(0,.3,.35))
	for i in 3:g.box(Vector3(-2.62,.62,-.75+.42*i),Vector3(.3,.3,.2),K.WARN,Vector3(.6,.3,.35))
