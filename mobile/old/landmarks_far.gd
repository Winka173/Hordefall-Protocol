extends RefCounted
# Landmarks for the regions past Dawn Field. Ground at Y = 0, best side +Z.
const K=preload("res://old/landmark_parts.gd")

# Four corners in order around the panel. The face always looks along out.
static func quad(g,a,b,c,d,out,tint):
	var col=Color(tint)
	if (c-a).cross(b-a).dot(out)<0.:
		var swap=b
		b=d
		d=swap
	g.tri(g.frame*a,g.frame*b,g.frame*c,col)
	g.tri(g.frame*a,g.frame*c,g.frame*d,col)

# Red Mesa. The crew stopped the beam by hand. It started again without them.
static func pumpjack(g):
	var green="4f7a6c"
	var dark="35544c"
	var red="b0432a"
	var black="1d191a"
	K.stain(g,Vector3(.4,0,.1),Vector2(9.,4.7),"8f5334",.1)
	K.stain(g,Vector3(2.9,.012,.45),Vector2(3.1,2.6),black,.4)
	K.stain(g,Vector3(-1.7,.013,1.3),Vector2(2.,1.1),"2a2120",.2)
	# Concrete pad, skid rails and cross sleepers.
	g.box(Vector3(-.7,.1,0),Vector3(6.4,.22,2.1),"a08672")
	for i in 5:g.solid(Vector3(-3.3+1.35*i,.12,1.02+.05*sin(i*3.)),Vector3(.55,.2,.24),"8a6f5c",.6,Vector3(0,i,0),6)
	for s in [-1,1]:
		g.box(Vector3(-.75,.33,.62*s),Vector3(6.2,.06,.3),dark)
		g.box(Vector3(-.75,.42,.62*s),Vector3(6.2,.16,.08),dark)
		g.box(Vector3(-.75,.51,.62*s),Vector3(6.2,.05,.3),green)
	for i in 6:g.box(Vector3(-3.5+1.12*i,.42,0),Vector3(.16,.2,1.2),dark)
	# Samson post: four splayed legs, lift braces, ladder and bearing cap.
	var top=Vector3(0,3.62,0)
	for sx in [-1,1]:
		for sz in [-1,1]:
			var foot=Vector3(.98*sx,.52,.7*sz)
			var head=top+Vector3(.16*sx,-.1,.2*sz)
			g.rod(foot,head,.105,green,.8,6)
			g.box(foot,Vector3(.42,.09,.36),dark)
			K.bolts(g,foot+Vector3(0,.05,0),.13,4,K.CAST,.03)
		g.rod(Vector3(.62*sx,1.65,-.5),Vector3(.62*sx,1.65,.5),.055,dark,1.,5)
		g.rod(Vector3(.38*sx,2.6,-.36),Vector3(.38*sx,2.6,.36),.05,dark,1.,5)
	for sz in [-1,1]:
		g.rod(Vector3(-.62,1.65,.5*sz),Vector3(.62,1.65,.5*sz),.055,dark,1.,5)
		g.rod(Vector3(-.9,.7,.66*sz),Vector3(.62,1.65,.5*sz),.045,dark,1.,5)
		g.rod(Vector3(-.38,2.6,.36*sz),Vector3(.38,2.6,.36*sz),.05,dark,1.,5)
	K.ladder(g,Vector3(.35,.5,.8),Vector3(.16,3.4,.36),.4,10,K.WARN)
	for i in 3:K.ring(g,Vector3(.3-.05*i,1.6+.65*i,.68-.1*i),.3,.018,K.WARN,8,Vector3.UP,0.,PI,4)
	g.box(top,Vector3(.72,.2,.66),dark)
	g.rod(top+Vector3(0,.16,-.42),top+Vector3(0,.16,.42),.15,K.CAST,1.,10)
	# Walking beam stopped nose down, webbed and stencilled.
	var old=K.turn(g,top+Vector3(0,.42,0),Vector3(0,0,-.2))
	for y in [-.2,.2]:g.box(Vector3(-.05,y,0),Vector3(5.7,.07,.44),green)
	g.box(Vector3(-.05,0,0),Vector3(5.6,.36,.11),dark)
	for i in 8:
		for s in [-1,1]:g.box(Vector3(-2.55+.72*i,0,.12*s),Vector3(.05,.34,.14),green)
	for s in [-1,1]:
		g.box(Vector3(.95,0,.062*s),Vector3(1.05,.2,.012),"d9cba4")
		K.grime(g,Vector3(-2.4,.17,.075*s),Vector3(2.5,.17,.075*s),.3,9,K.RUST)
	K.flakes(g,Vector3(-.2,.236,0),Vector2(5.,.36),11,"8c5a36",Vector3.ZERO,.22)
	# Horsehead: a curved plate box with a worn hazard face.
	var last=null
	for i in 9:
		var a=lerpf(-.82,.86,i/8.)
		var p=Vector3(2.15+.95*cos(a),1.22*sin(a)-.05,0)
		if last!=null:
			var mid=(p+last)*.5
			var tilt=atan2(p.y-last.y,p.x-last.x)
			g.box(mid,Vector3(p.distance_to(last)+.03,.1,.56),K.WARN if i%2 else black,Vector3(0,0,tilt))
			for s in [-1,1]:quad(g,Vector3(2.05,-.1,.24*s),Vector3(2.05,.14,.24*s),Vector3(p.x,p.y,.24*s),Vector3(last.x,last.y,.24*s),Vector3(0,0,s),red if i%3 else "9a3a26")
		last=p
	for s in [-1,1]:
		g.rod(Vector3(2.1,-.92,.2*s),Vector3(2.1,.95,.2*s),.05,"8b3322",1.,5)
		K.flakes(g,Vector3(2.62,.05,.25*s),Vector2(.6,1.3),7,"6b2a1c",Vector3(PI*.5*s,0,0),.2)
	g.solid(Vector3(2.55,1.0,.0),Vector3(.44,.36,.3),"d8cba6",.7,Vector3(0,.1,-.3))
	for s in [-1,1]:
		g.solid(Vector3(2.62,1.0,.155*s),Vector3(.12,.12,.03),black,.8,Vector3(PI*.5,0,0),6)
		K.tube(g,[Vector3(2.45,1.14,.12*s),Vector3(2.35,1.3,.42*s),Vector3(2.5,1.52,.6*s)],.045,"c4b48c",5)
	g.box(Vector3(-2.75,-.02,0),Vector3(.34,.42,.86),dark)
	g.frame=old
	var nose=top+Vector3(0,.42,0)+Basis(Vector3.BACK,-.2)*Vector3(3.05,-.7,0)
	var tail=top+Vector3(0,.42,0)+Basis(Vector3.BACK,-.2)*Vector3(-2.75,-.1,0)
	# Bridle, polished rod and a leaking wellhead.
	var well=Vector3(nose.x+.02,0,0)
	for s in [-1,1]:g.rod(nose+Vector3(0,.35,.16*s),well+Vector3(0,1.84,.13*s),.022,K.CHROME,1.,4)
	g.box(well+Vector3(0,1.84,0),Vector3(.16,.1,.44),K.CAST)
	g.rod(well+Vector3(0,1.1,0),well+Vector3(0,2.05,0),.035,K.CHROME,1.,6)
	g.solid(well+Vector3(0,.16,0),Vector3(.95,.32,.95),"7c6353",.92)
	g.rod(well+Vector3(0,.3,0),well+Vector3(0,1.15,0),.15,red,1.,9)
	for y in [.42,.72,1.08]:
		g.rod(well+Vector3(0,y-.035,0),well+Vector3(0,y+.035,0),.25,K.CAST,1.,10)
		K.bolts(g,well+Vector3(0,y+.03,0),.2,6,K.CHROME,.024)
	for v in [[Vector3(.0,.6,0),Vector3(.75,.6,0)],[Vector3(0,.9,0),Vector3(-.15,.9,.72)]]:
		g.rod(well+v[0],well+v[1],.085,red,1.,8)
		K.ring(g,well+v[1]+(v[1]-v[0]).normalized()*.06,.19,.03,K.WARN,10,(v[1]-v[0]).normalized())
	K.tube(g,[well+Vector3(.72,.6,0),well+Vector3(.9,.5,.25),well+Vector3(.9,.12,.7),well+Vector3(.2,.12,1.5),well+Vector3(-1.4,.12,1.95)],.075,"7a5140",7)
	g.solid(well+Vector3(.9,.06,.7),Vector3(.3,.1,.3),K.CAST)
	for i in 6:g.solid(well+Vector3(.35*sin(i*2.4),.05+.02*(i%3),.62+.24*cos(i*2.4)),Vector3(.3,.05,.24),black,.6,Vector3(0,i,0),7)
	# Gearbox, two crank arms and half-moon counterweights.
	var hub=Vector3(-1.95,1.42,0)
	g.box(Vector3(-1.95,.72,0),Vector3(1.05,.5,.72),dark)
	g.solid(Vector3(-1.95,1.36,0),Vector3(1.3,.98,.74),green,.86)
	g.box(Vector3(-1.95,1.9,0),Vector3(.5,.12,.4),dark)
	for i in 5:g.box(Vector3(-2.35+.2*i,1.34,.38),Vector3(.06,.66,.05),dark)
	g.rod(hub+Vector3(0,0,-1.02),hub+Vector3(0,0,1.02),.13,K.CAST,1.,9)
	for s in [-1,1]:
		var arm=K.turn(g,hub+Vector3(0,0,.72*s),Vector3(0,0,-.62))
		g.box(Vector3(.38,0,0),Vector3(1.75,.26,.13),red)
		for i in 7:
			var a=-PI*.5+PI*i/6.
			g.solid(Vector3(.86+.36*cos(a),.42*sin(a),.13*s),Vector3(.4,.46,.24),black if i%2 else "2f2a29",1.,Vector3(0,0,a),6)
		g.box(Vector3(.86,0,.16*s),Vector3(.42,.9,.24),"2f2a29")
		K.hazard(g,Vector3(.92,0,.29),.62,.16,4) if s>0 else null
		K.bolts(g,Vector3(-.2,0,.1*s),.08,4,K.CHROME,.03,Vector3(0,0,s))
		g.frame=arm
		# Pitman arm up to the tail bearing.
		g.rod(hub+Vector3(-.1,.16,.93*s),tail+Vector3(0,0,.42*s),.06,K.WARN,1.,6)
		g.rod(hub+Vector3(-.1,.16,.85*s),hub+Vector3(-.1,.16,1.03*s),.14,K.CAST,1.,8)
	g.rod(tail+Vector3(0,0,-.5),tail+Vector3(0,0,.5),.09,K.CAST,1.,8)
	# Motor, belt guard, starter box and its cut cable.
	g.box(Vector3(-3.3,.66,-.1),Vector3(.85,.22,.9),dark)
	g.rod(Vector3(-3.3,1.05,-.5),Vector3(-3.3,1.05,.34),.33,"a3532f",1.,12)
	for i in 6:g.rod(Vector3(-3.3,1.05,-.42+.14*i),Vector3(-3.3,1.05,-.38+.14*i),.37,"7f3f27",1.,12)
	g.box(Vector3(-2.68,1.2,.52),Vector3(1.75,.8,.1),K.WARN,Vector3(0,0,.24))
	for i in 7:g.box(Vector3(-3.3+.21*i,1.05+.05*i,.58),Vector3(.05,.6,.03),black,Vector3(0,0,.24))
	g.box(Vector3(-3.72,.98,.88),Vector3(.44,.68,.26),"8d8f86")
	g.box(Vector3(-3.72,1.02,1.02),Vector3(.3,.38,.02),"d9cba4")
	g.solid(Vector3(-3.72,1.1,1.04),Vector3(.13,.03,.13),"c63b23",1.,Vector3(PI*.5,0,0),8)
	g.rod(Vector3(-3.72,0,.88),Vector3(-3.72,.7,.88),.04,K.IRON)
	K.tube(g,[Vector3(-3.72,.64,.96),Vector3(-3.6,.1,1.22),Vector3(-3.0,.05,1.5),Vector3(-2.35,.05,1.38),Vector3(-1.9,.05,1.62)],.035,K.RUBBER,5)
	# What the crew left: hard hats, a pipe wrench through the crank, a chair.
	g.rod(Vector3(-1.1,.55,.98),Vector3(-1.75,2.05,1.05),.05,"b0432a",1.,6)
	g.box(Vector3(-1.78,2.1,1.05),Vector3(.24,.16,.09),K.CHROME,Vector3(0,0,.4))
	for v in [[Vector3(.75,.55,.86),"d9a13f"],[Vector3(1.55,.03,1.55),"c8c2ae"]]:
		g.solid(v[0]+Vector3(0,.09,0),Vector3(.3,.18,.34),v[1],.55)
		g.solid(v[0]+Vector3(0,.02,.03),Vector3(.38,.03,.44),v[1])
	K.crate(g,Vector3(1.05,0,1.7),Vector3(.72,.34,.4),"9a3a26",.3)
	for i in 3:g.rod(Vector3(-.4+.16*i,.09,1.62+.1*i),Vector3(1.0-.1*i,.09,2.02+.06*i),.07,"6d5548" if i%2 else "84604a",1.,7)
	g.rod(Vector3(4.1,0,.95),Vector3(4.16,1.75,.95),.045,K.WOOD)
	g.box(Vector3(4.16,1.5,1.0),Vector3(.82,.62,.05),K.WARN,Vector3(0,-.1,.06))
	g.solid(Vector3(4.16,1.57,1.04),Vector3(.22,.03,.24),black,.8,Vector3(PI*.5,0,0))
	for s in [-1,1]:g.box(Vector3(4.16,1.38,1.04),Vector3(.4,.05,.02),black,Vector3(0,0,.5*s))
	for i in 7:K.grass(g,Vector3(-3.9+.17*i*i,0,-1.35+.12*sin(i*3.)),1.1,true)

# Salt Strand. Seven weeks at sea to stay clean, then the tide took her home.
static func trawler(g):
	var teal="2e6470"
	var white="d2cdb9"
	var foul="8a3426"
	var dark="22292c"
	K.stain(g,Vector3(0,0,.5),Vector2(10.6,5.4),"b3a98f",.1)
	K.stain(g,Vector3(.2,.012,1.7),Vector2(6.,2.2),"6f7f7c",.3)
	for i in 9:g.solid(Vector3(-3.9+.95*i,.12,1.05+.22*sin(i*2.3)),Vector3(1.4,.42+.12*sin(i*3.),.95),"cbbf9f" if i%2 else "bcae8c",.45,Vector3(0,i,0),8)
	var old=K.turn(g,Vector3(0,.3,-.35),Vector3(.2,.03,-.035))
	# Hull from sections: along, half beam, keel height, sheer height.
	var ribs=[[-4.1,.86,.62,2.05],[-3.2,1.2,.12,1.92],[-2.1,1.36,0.,1.82],[-.9,1.42,0.,1.8],[.3,1.4,0.,1.84],[1.5,1.24,.02,1.98],[2.6,.92,.1,2.22],[3.5,.5,.32,2.5],[4.25,.06,.75,2.82]]
	for s in [-1,1]:
		for i in ribs.size()-1:
			var a=ribs[i]
			var b=ribs[i+1]
			var line=func(r):return [Vector3(r[0],r[2],0),Vector3(r[0],r[2]+.16,s*r[1]*.55),Vector3(r[0],lerpf(r[2],r[3],.36),s*r[1]*.93),Vector3(r[0],lerpf(r[2],r[3],.5),s*r[1]*.97),Vector3(r[0],lerpf(r[2],r[3],.84),s*r[1]),Vector3(r[0],r[3],s*r[1]*1.02)]
			var p=line.call(a)
			var q=line.call(b)
			for k in 5:
				# The breach amidships leaves the frames showing.
				if s>0 and i in [2,3] and k in [1,2,3]:continue
				quad(g,p[k],q[k],q[k+1],p[k+1],Vector3(0,.2-.3*int(k<2),s),[foul,foul,"d8cdb0",teal,white][k])
			if i<ribs.size()-1:g.rod(p[5],q[5],.075,"6e5138",1.,6)
			g.rod(p[4]+Vector3(0,0,.02*s),q[4]+Vector3(0,0,.02*s),.04,"27515b",1.,5)
	quad(g,Vector3(-4.1,.62,0),Vector3(-4.1,.8,-.7),Vector3(-4.1,2.05,-.88),Vector3(-4.1,2.05,.88),Vector3.LEFT,teal)
	quad(g,Vector3(-4.1,.62,0),Vector3(-4.1,2.05,.88),Vector3(-4.1,.8,.7),Vector3(-4.1,.7,.3),Vector3.LEFT,teal)
	# Deck planking and the dark hold behind the breach.
	for i in 11:g.box(Vector3(-3.55+.62*i,1.52+.012*i*maxf(0.,i-6.),0),Vector3(.59,.06,2.*[1.05,1.2,1.28,1.32,1.33,1.31,1.24,1.1,.9,.66,.42][i]),["8a7355","7b654a","978062"][i%3])
	g.box(Vector3(-.95,.86,.1),Vector3(2.5,1.1,1.6),"171b1d")
	for i in 5:K.tube(g,[Vector3(-1.95+.5*i,.22,.85),Vector3(-1.95+.5*i,.72,1.2),Vector3(-1.95+.5*i,1.55,1.32)],.05,"6b4c35",5)
	for i in 7:g.solid(Vector3(-2.05+.36*i,[.4,1.36][i%2],1.33+.1*sin(i*4.)),Vector3(.36,.44,.05),[teal,foul,"8e4a2e"][i%3],.25,Vector3(.5*sin(i*2.),0,.5*sin(i*3.)),4)
	for s in [-1,1]:
		K.grime(g,Vector3(-3.6,1.62,1.36*s) if s>0 else Vector3(-1.6,1.6,-1.46),Vector3(-2.3,1.58,1.43*s) if s>0 else Vector3(1.,1.62,-1.44),.6,5,K.RUST)
	K.grime(g,Vector3(.5,1.62,1.45),Vector3(2.1,1.8,1.14),.75,7,K.RUST)
	for i in 5:g.box(Vector3(2.55+.24*i,2.02+.06*i,.93-.115*i),Vector3(.15,.22,.03),dark if i!=2 else foul,Vector3(0,.42,.1))
	for i in 14:g.solid(Vector3(-3.4+.5*i,.32+.1*sin(i*2.),1.02+.1*sin(i*.45)-.0085*i*i),Vector3(.16,.12,.1),"b9b39c",.4,Vector3(1.2,0,i),5)
	# Wheelhouse aft: glazed front, bridge wing lights, funnel, radar mast.
	g.box(Vector3(-2.55,2.12,0),Vector3(2.05,1.2,1.9),white)
	g.box(Vector3(-2.35,3.12,0),Vector3(1.5,.9,1.6),white)
	g.box(Vector3(-2.35,3.63,0),Vector3(1.85,.12,1.95),teal)
	for i in 4:g.box(Vector3(-1.585,3.2,-.57+.38*i),Vector3(.04,.46,.31),"39565c" if i!=1 else "10161a")
	for s in [-1,1]:
		for i in 3:g.box(Vector3(-2.8+.45*i,3.2,.815*s),Vector3(.36,.44,.04),"39565c" if i!=2 else "10161a")
		g.box(Vector3(-2.55,2.72,.97*s),Vector3(2.1,.08,.06),teal)
		for x in [-3.1,-2.4]:
			g.rod(Vector3(x,2.2,.93*s),Vector3(x,2.2,.98*s),.17,"a88b4a",1.,10)
			g.rod(Vector3(x,2.2,.95*s),Vector3(x,2.2,1.*s),.12,"25383d",1.,10)
		g.box(Vector3(-1.9,3.78,.82*s),Vector3(.24,.18,.12),"b0432a" if s<0 else "3f8a54")
		K.tube(g,[Vector3(-3.55,2.75,.9*s),Vector3(-3.55,3.25,.9*s),Vector3(-2.95,3.25,.9*s)],.025,K.CHROME,4)
		K.grime(g,Vector3(-3.3,2.64,.96*s),Vector3(-1.7,2.64,.96*s),.55,6,"8a6a4a")
	g.box(Vector3(-1.72,2.05,.52),Vector3(.62,1.1,.06),"5a4330",Vector3(0,.7,0))
	g.box(Vector3(-1.51,2.04,.35),Vector3(.03,1.02,.6),"10161a")
	g.solid(Vector3(-3.25,3.3,0),Vector3(.62,1.15,.62),teal,.9,Vector3(0,0,.1),10)
	g.solid(Vector3(-3.3,3.7,0),Vector3(.64,.2,.64),K.WARN,.98,Vector3(0,0,.1),10)
	g.solid(Vector3(-3.32,3.88,0),Vector3(.5,.06,.5),K.SOOT,1.,Vector3(0,0,.1),10)
	g.rod(Vector3(-2.3,3.65,0),Vector3(-2.3,5.7,0),.07,white,.6,7)
	g.rod(Vector3(-2.3,4.7,-.65),Vector3(-2.3,4.7,.65),.03,white,1.,5)
	g.box(Vector3(-2.3,5.0,0),Vector3(.12,.13,1.15),dark,Vector3(0,.6,0))
	g.rod(Vector3(-2.3,5.65,0),Vector3(-2.05,6.3,0),.015,K.CHROME,1.,3)
	for v in [Vector3(4.1,2.85,0),Vector3(-4.05,2.1,-.7)]:g.rod(Vector3(-2.3,5.55,0),v,.014,"3a3a3a",1.,3)
	# Derrick, winch, net drum with a half-hauled net over the low rail.
	for s in [-1,1]:g.rod(Vector3(1.25,1.7,.95*s),Vector3(1.1,3.95,.12*s),.075,K.WARN,1.,6)
	g.rod(Vector3(1.12,3.95,-.3),Vector3(1.12,3.95,.3),.08,K.WARN)
	g.rod(Vector3(1.1,3.9,0),Vector3(.2,2.5,1.75),.055,K.WARN,1.,6)
	g.rod(Vector3(.2,2.5,1.75),Vector3(.2,1.7,1.85),.016,K.CHROME,1.,3)
	g.solid(Vector3(.2,1.62,1.85),Vector3(.14,.22,.14),K.CAST,.5)
	for s in [-1,1]:g.rod(Vector3(.0,2.0,.62*s),Vector3(.0,2.0,.72*s),.52,K.CAST,1.,12)
	g.rod(Vector3(0,2.,-.62),Vector3(0,2.,.62),.38,"4d7466",1.,12)
	for i in 6:K.ring(g,Vector3(0,2.,-.5+.2*i),.39,.035,"6c9080",11,Vector3.BACK,0.,TAU,4)
	for i in 9:
		var x=-.62+.17*i
		K.tube(g,[Vector3(x*.5,2.36,.5),Vector3(x,1.95,1.42),Vector3(x*1.3,1.1,1.66+.05*sin(i*2.)),Vector3(x*1.6,.25,2.0+.12*cos(i*3.))],.018,"5c8272",3)
	for j in 6:
		var y=1.9-.31*j
		K.tube(g,[Vector3(-.62-.07*j,y,1.44+.09*j),Vector3(0,y-.09,1.5+.09*j),Vector3(.74+.08*j,y,1.44+.09*j)],.016,"5c8272",3)
	for i in 6:g.solid(Vector3(-.85+.36*i,.34+.1*(i%2),2.02+.08*sin(i*3.)),Vector3(.2,.2,.2),"d9702c" if i%3 else "e0b23c",.75,Vector3.ZERO,7)
	# Bow rail, anchor and windlass.
	for s in [-1,1]:
		var before=null
		for i in 5:
			var r=ribs[4+i] if i<5 else ribs[8]
			var p=Vector3(r[0],r[3]+.55,s*r[1]*.98)
			g.rod(p-Vector3(0,.55,0),p,.022,K.CHROME,1.,4)
			if before!=null:g.rod(before,p,.024,K.CHROME,1.,4)
			before=p
	g.rod(Vector3(2.55,2.02,-.3),Vector3(2.55,2.02,.3),.17,K.CAST,1.,9)
	g.box(Vector3(2.55,1.86,0),Vector3(.5,.2,.5),dark)
	K.tube(g,[Vector3(3.55,2.2,.5),Vector3(3.75,1.2,1.0),Vector3(3.4,.35,1.9),Vector3(2.7,.0,2.5)],.035,K.RUST,5)
	# Rudder and a fouled screw at the stern.
	g.box(Vector3(-4.35,.85,0),Vector3(.44,1.2,.09),foul,Vector3(0,.25,0))
	for i in 3:g.box(Vector3(-4.2,.42+.24*cos(i*2.09),.24*sin(i*2.09)),Vector3(.06,.42,.2),"a5823f",Vector3(i*2.09,.4,0))
	g.frame=old
	# Spilled hold: ice, fish boxes, and the red survival suit nobody filled.
	for v in [[Vector3(-1.9,0,2.0),.3,"4f7f96"],[Vector3(-1.15,0,2.35),-.4,"b8562f"],[Vector3(-1.75,.3,2.1),.7,"b8562f"],[Vector3(-2.7,0,1.75),1.1,"4f7f96"]]:fishbox(g,v[0],v[1],v[2])
	for i in 12:g.solid(Vector3(-1.6+.75*sin(i*2.4),.05,1.75+.42*cos(i*2.4)),Vector3(.2,.12,.17),"d5dfdf" if i%3 else "b9ccd0",.5,Vector3(0,i,.2),5)
	for i in 7:g.solid(Vector3(-1.3+.6*sin(i*2.9),.09,2.1+.4*cos(i*1.9)),Vector3(.34,.05,.1),"93a3a5",.35,Vector3(0,i*1.3,0),6)
	g.solid(Vector3(2.0,.12,2.2),Vector3(.5,.2,.85),"c8472a",.7,Vector3(0,.5,0))
	for s in [-1,1]:g.solid(Vector3(2.0+.36*s,.09,2.3),Vector3(.2,.14,.7),"c8472a",.7,Vector3(0,.5+.4*s,0),6)
	g.solid(Vector3(2.55,.05,2.55),Vector3(.62,.09,.24),K.CAST,.7,Vector3(0,.6,0))
	g.rod(Vector3(2.45,.12,2.3),Vector3(2.75,.3,2.9),.05,K.CAST)
	K.ladder(g,Vector3(-3.35,0,1.95),Vector3(-3.1,2.1,1.05),.45,7,K.WOOD)
	for i in 8:K.grass(g,Vector3(3.2+.22*i,0,1.3-.32*i),1.2,i%2==0)

static func fishbox(g,p,yaw,tint):
	var old=K.turn(g,p,Vector3(0,yaw,0))
	g.box(Vector3(0,.03,0),Vector3(.72,.05,.46),tint)
	for s in [-1,1]:
		g.box(Vector3(0,.15,.22*s),Vector3(.74,.25,.035),tint)
		g.box(Vector3(.355*s,.15,0),Vector3(.035,.25,.44),Color(tint).darkened(.15))
	for i in 4:g.solid(Vector3(-.22+.15*i,.13,.03*sin(i*3.)),Vector3(.09,.08,.36),"9fb0b0" if i%2 else "82979a",.5,Vector3(0,.2*sin(i*2.),0),6)
	g.frame=old

# Vesper Hill. Whoever rings it lives a little longer. Everyone else comes.
static func campanile(g):
	var stone=["c9b48b","b79f76","d3c29c","a98f69","bfa67e"]
	var trim="d8caa6"
	var tile="b4573a"
	var bronze="8a6f3a"
	K.stain(g,Vector3(.4,0,.5),Vector2(7.2,5.4),"8f7c5d",.1)
	# Paving apron with sprung flags.
	for i in 21:
		var p=Vector3(-2.4+.86*(i%7)+.1*sin(i*3.),.03,1.55+.62*(i/7)+.05*cos(i*2.))
		if i in [6,13,16]:continue
		g.box(p,Vector3(.8,.07+.03*(i%2),.56),stone[(i*3)%5],Vector3(.03*sin(i),.05*sin(i*2.),0))
	g.box(Vector3(0,.16,0),Vector3(3.3,.32,3.1),"a08a66")
	g.box(Vector3(0,.42,0),Vector3(3.0,.22,2.8),trim)
	# Coursed ashlar shaft, quoins proud, one corner sprung open at the top.
	var half=1.25
	g.box(Vector3(0,2.35,0),Vector3(2*half-.24,3.7,2*half-.24),"8d7855")
	for j in 12:
		var y=.68+.31*j
		for f in 4:
			var turn=K.turn(g,Vector3.ZERO,Vector3(0,f*PI*.5,0))
			var x=-half
			var k=0
			while x<half-.05:
				var w=minf([.62,.44,.78,.52][(k+j*2+f)%4],half-x)
				var edge=k==0 or x+w>=half-.05
				var skip=f==0 and absf(x+w*.5)<.62 and j<6 or f in [0,1] and j>9 and x+w*.5>.55-.5*(j-10) and f==0
				if not skip:
					var deep=.05*sin(j*3.7+k*2.1+f)
					g.box(Vector3(x+w*.5,y,half-.04+.04*deep+(.05 if edge and j%2 else 0.)),Vector3(w-.025,.285,.2),Color(stone[(j*3+k*2+f)%5]).darkened(.07*absf(sin(j*5.+k))))
				x+=w
				k+=1
			g.frame=turn
	# Arched door: planks torn out, candles and photographs on the step.
	for i in 9:
		var a=PI*i/8.
		g.solid(Vector3(-.66*cos(a),1.72+.66*sin(a),half+.02),Vector3(.24,.3,.3),trim if i!=4 else "e6dbbd",.86,Vector3(0,0,PI*.5-a),4)
	for s in [-1,1]:
		for j in 4:g.box(Vector3(.7*s,.7+.29*j,half+.02),Vector3(.24+.05*(j%2),.27,.3),trim)
	g.box(Vector3(0,1.5,half-.24),Vector3(1.2,1.9,.06),"1c1512")
	for i in 5:
		if i==3:continue
		g.box(Vector3(-.44+.22*i,1.32-.1*(i%2),half-.12),Vector3(.19,1.6-.2*(i%2),.06),"6b472e" if i%2 else "7a5335",Vector3(0,0,.03*sin(i*5.)))
	g.box(Vector3(-.12,1.02,half-.06),Vector3(1.05,.09,.05),K.IRON,Vector3(0,0,.04))
	g.box(Vector3(.75,.5,half+.62),Vector3(.2,1.35,.06),"6b472e",Vector3(1.1,.5,0))
	for i in 9:
		var p=Vector3(-1.05+.26*i,.33,half+.42+.1*sin(i*2.6))
		g.solid(p+Vector3(0,.07+.02*(i%3),0),Vector3(.09,.14+.05*(i%3),.09),"b03a2c" if i%3 else "e4dcc4",.95,Vector3.ZERO,6)
		if i%2:g.solid(p+Vector3(0,.18+.05*(i%3),0),Vector3(.05,.1,.05),"ffcf6a",.1,Vector3.ZERO,5)
	for i in 4:g.box(Vector3(-1.2+.19*i,.42,half+.27),Vector3(.15,.2,.02),["e2d7b9","8c8878","c9a86a","e2d7b9"][i],Vector3(-.3,.1*i,0))
	# Stopped clock on the street side and slit lights.
	var face=Vector3(0,3.42,half+.12)
	g.rod(face-Vector3(0,0,.05),face+Vector3(0,0,.03),.62,"6d5b41",1.,12)
	g.rod(face,face+Vector3(0,0,.05),.53,"e5dcc0",1.,12)
	for i in 4:g.box(face+Vector3(cos(i*PI*.5)*.44,sin(i*PI*.5)*.44,.06),Vector3(.1,.035,.02),"3a2d22",Vector3(0,0,i*PI*.5))
	g.box(face+Vector3(.12,.1,.08),Vector3(.34,.045,.02),"3a2d22",Vector3(0,0,.7))
	g.box(face+Vector3(-.03,.2,.085),Vector3(.44,.03,.02),"3a2d22",Vector3(0,0,1.75))
	K.tube(g,[face+Vector3(-.4,.3,.07),face+Vector3(-.12,.05,.075),face+Vector3(-.2,-.3,.07)],.012,"3a2d22",3)
	for f in [1,3]:
		var turn=K.turn(g,Vector3.ZERO,Vector3(0,f*PI*.5,0))
		g.box(Vector3(0,2.5,half+.06),Vector3(.26,.95,.05),"1c1512")
		g.box(Vector3(0,3.02,half+.07),Vector3(.44,.1,.1),trim)
		g.box(Vector3(0,2.0,half+.08),Vector3(.46,.09,.14),trim)
		g.frame=turn
	# Belfry: cornice, piers, open arches and the half of the roof that held.
	for i in 11:
		for f in 4:
			if f==0 and i>7:continue
			var turn=K.turn(g,Vector3.ZERO,Vector3(0,f*PI*.5,0))
			g.box(Vector3(-1.3+.26*i,4.2,half+.12),Vector3(.13,.17,.2),trim)
			g.frame=turn
	g.box(Vector3(-.08,4.36,-.06),Vector3(2.78,.15,2.72),trim)
	g.box(Vector3(0,4.46,0),Vector3(2.5,.08,2.5),"9c8560")
	var piers=[Vector3(-1.02,0,-1.02),Vector3(1.02,0,-1.02),Vector3(-1.02,0,1.02),Vector3(1.02,0,1.02)]
	for i in 4:
		var h=[5,5,5,2][i]
		for j in h:g.box(piers[i]+Vector3(.02*sin(j*3.),4.64+.29*j,.02*cos(j*2.+i)),Vector3(.48-.03*(j%2),.275,.48-.03*(j%2)),stone[(i+j*2)%5],Vector3(0,.04*sin(j*4.+i),0))
	for v in [[piers[0],piers[1],0],[piers[0],piers[2],1]]:
		for i in 7:
			var a=PI*i/6.
			var mid=(v[0]+v[1])*.5
			var off=(v[1]-v[0]).normalized()*(-.72*cos(a))
			g.solid(mid+off+Vector3(0,5.62+.5*sin(a),0),Vector3(.26,.3,.34) if v[2]==0 else Vector3(.34,.3,.26),trim if i%2 else "c4b088",.9,Vector3(0,0,PI*.5-a) if v[2]==0 else Vector3(-(PI*.5-a),0,0),4)
		var c=(v[0]+v[1])*.5
		g.box(c+Vector3(0,6.24,0),Vector3(2.5,.2,.5) if v[2]==0 else Vector3(.5,.2,2.5),trim)
	var peak=Vector3(-.12,7.25,-.12)
	for f in 4:
		var turn=K.turn(g,Vector3(-.06,0,-.06),Vector3(0,f*PI*.5,0))
		var wide=1.42
		for i in 5:
			for k in 6:
				# Only the back and left slopes kept their tiles.
				if f==0 and (i<4 or k<4) or f==1 and k+i<6 and i<3:continue
				var t=(i+.5)/5.
				var reach=wide*(1.-t)
				var x=(k-2.5)/2.5*reach*.93
				if absf(x)>reach:continue
				g.solid(Vector3(x,6.34+.95*t,reach+.02),Vector3(maxf(.12,reach*.36),.07,.36),Color(tile).lightened(.06*((i*3+k*2+f)%4)-.08),.96,Vector3(.6,0,0),4)
		if f in [2,3]:g.rod(Vector3(-wide,6.36,wide),Vector3(0,7.32,0),.07,"8e4630",.8,6)
		g.frame=turn
	g.rod(Vector3(1.25,6.1,.9),peak,.06,"5a3d28",.8,6)
	g.rod(Vector3(.3,6.2,1.22),peak,.06,"5a3d28",.8,6)
	g.rod(peak,peak+Vector3(0,.75,0),.035,K.IRON,1.,5)
	g.box(peak+Vector3(0,.55,0),Vector3(.36,.045,.045),K.IRON)
	g.rod(peak,peak+Vector3(0,.12,0),.11,bronze,1.,8)
	# The small bell still hangs. The big one is nose down in the paving.
	g.rod(Vector3(-1.0,5.95,-.1),Vector3(1.0,5.95,-.35),.08,"5a3d28",1.,7)
	bell(g,Vector3(-.2,5.02,-.2),.46,Vector3(.16,0,.1),"a28546")
	K.ring(g,Vector3(.55,5.9,-.3),.34,.035,K.RUST,12,Vector3.RIGHT)
	K.tube(g,[Vector3(.6,5.6,-.28),Vector3(.72,4.4,1.36),Vector3(.95,2.5,1.62),Vector3(1.1,1.1,1.7)],.02,"cdbb8b",4)
	bell(g,Vector3(2.05,.08,1.42),.98,Vector3(.42,.3,-.34),bronze)
	g.rod(Vector3(1.6,.28,2.2),Vector3(3.15,.42,1.72),.13,"5a3d28",1.,7)
	for i in 3:g.box(Vector3(2.05+.4*i,.33+.03*i,2.07-.12*i),Vector3(.08,.32,.32),K.IRON,Vector3(0,.3,.1))
	# Fallen corner stones, tiles and the ladder used to reach the rope.
	for i in 19:
		var a=i*2.4
		var r=.45+.075*i
		var p=Vector3(1.75+r*cos(a)*.95,.1+.16*(1.-r/1.9),.55+r*sin(a)*.8)
		if p.z>2.5 or p.x<1.38 and p.z<1.35:continue
		g.box(p,Vector3(.46-.012*i,.26,.34),stone[i%5],Vector3(.3*sin(i*2.),i*1.1,.3*cos(i*3.)))
	for i in 10:g.solid(Vector3(1.9+.95*sin(i*2.1),.12,.5+.95*cos(i*1.7)),Vector3(.3,.06,.24),tile if i%2 else "8e4630",.9,Vector3(.2,i,.2),4)
	K.ladder(g,Vector3(-1.75,.05,1.95),Vector3(-1.02,4.45,1.36),.46,13,K.PLANK)
	# Ivy up the shaded side and a stone bench below it.
	for i in 20:
		var y=.5+.18*i
		var z=-.95+.8*absf(sin(i*1.7))+.028*i
		g.solid(Vector3(-half-.1,y,z),Vector3(.13,.4,.42),["4b5f2e","5d7237","3d5028"][i%3],.5,Vector3(.3*sin(i*2.),i,.2),5)
	for i in 11:g.solid(Vector3(-1.1+.095*i+.12*sin(i*3.),.55+.24*i-.011*i*i,half+.13),Vector3(.3,.3,.1),["4b5f2e","5d7237","6d8240"][i%3],.5,Vector3(.2,0,i),5)
	g.box(Vector3(-2.2,.42,.35),Vector3(.5,.14,1.5),trim)
	for z in [-.2,.9]:g.box(Vector3(-2.2,.18,z),Vector3(.42,.36,.2),"a98f69")
	K.bag(g,Vector3(-2.2,.49,.55),"6b4a5c",.4)

static func bell(g,p,k,tilt,tint):
	var old=K.turn(g,p,tilt)
	g.loft([[0,1.06*k,1.06*k,0],[.06*k,1.12*k,1.12*k,0],[.2*k,.92*k,.92*k,0],[.5*k,.72*k,.72*k,0],[.82*k,.62*k,.62*k,0],[.98*k,.44*k,.44*k,0],[1.03*k,.16*k,.16*k,0]],tint,11)
	for y in [.14,.24,.8]:K.ring(g,Vector3(0,y*k,0),(.52 if y<.2 else (.46 if y<.5 else .33))*k,.022*k,Color(tint).lightened(.2),16,Vector3.UP,0.,TAU,4)
	K.ring(g,Vector3(0,1.08*k,0),.1*k,.035*k,Color(tint).darkened(.2),8,Vector3.BACK)
	g.box(Vector3(.0,.52*k,.36*k),Vector3(.22*k,.26*k,.02*k),Color(tint).lightened(.25))
	K.tube(g,[Vector3(-.2*k,.08*k,.53*k),Vector3(-.14*k,.3*k,.44*k),Vector3(-.22*k,.44*k,.38*k),Vector3(-.16*k,.62*k,.36*k)],.016*k,"2d2415",3)
	g.solid(Vector3(0,-.03*k,0),Vector3(.2*k,.22*k,.2*k),K.IRON,.7,Vector3.ZERO,8)
	g.frame=old
