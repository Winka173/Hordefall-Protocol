extends RefCounted
# Landmarks for bases, prisons and laboratories. Ground at Y = 0, best side +Z.
const K=preload("res://old/landmark_parts.gd")
const OLIVE="626246"

# Lockdown. Block C slid open once; a jumpsuit is still caught in the wire.
static func sally_gate(g):
	var steel="5a656b"
	var pale="a49c86"
	g.box(Vector3(0,.06,0),Vector3(7.4,.12,2.1),"77736a")
	for i in 13:g.box(Vector3(-3.4+.57*i,.125,.98),Vector3(.3,.02,.13),K.WARN,Vector3(0,.5,0))
	for x in [-3.1,-.1,3.1]:
		g.box(Vector3(x,1.75,-.1),Vector3(.52,3.4,.62),"8a8475")
		g.box(Vector3(x,.35,-.1),Vector3(.66,.6,.76),"6d685d")
		g.box(Vector3(x,3.52,-.1),Vector3(.68,.16,.78),pale)
		for i in 2:g.solid(Vector3(x+.1*sin(i*3.),1.1+1.2*i,.22),Vector3(.3,.42,.02),"736d60",.6,Vector3(0,0,i),6)
	g.box(Vector3(0,3.28,-.1),Vector3(6.3,.42,.34),steel)
	g.box(Vector3(-1.6,3.3,.1),Vector3(2.3,.52,.06),K.SOOT)
	for x in [-2.35,-2.,-1.7,-1.4,-1.05,-.75]:g.box(Vector3(x,3.3,.14),Vector3(.17,.27 if x!=-1.7 else .05,.02),K.BONE)
	# Left bay barred, right leaf rolled back behind it with one bar pried.
	for i in 9:
		var x=-2.72+.29*i
		if i==6:K.tube(g,[Vector3(x,.2,-.1),Vector3(x+.13,1.35,.12),Vector3(x+.02,3.1,-.1)],.045,steel,6)
		else:g.rod(Vector3(x,.2,-.1),Vector3(x,3.1,-.1),.042,steel,1.,6)
	for y in [.35,1.2,2.05,2.9]:g.box(Vector3(-1.6,y,-.1),Vector3(2.55,.09,.1),steel)
	for i in 8:g.rod(Vector3(-2.55+.3*i,.24,-.42),Vector3(-2.55+.3*i,2.95,-.42),.036,"6b757a",1.,5)
	for y in [.3,1.65,2.9]:g.box(Vector3(-1.45,y,-.42),Vector3(2.35,.08,.08),"6b757a")
	g.box(Vector3(-.62,1.45,-.36),Vector3(.32,.52,.16),"4a5358")
	g.rod(Vector3(-.62,1.45,-.28),Vector3(-.62,1.45,-.2),.08,K.CHROME,1.,8)
	g.box(Vector3(1.5,.14,-.42),Vector3(2.7,.07,.1),K.IRON)
	# Turnstile cage closes a third of the open bay.
	g.rod(Vector3(2.45,.1,-.1),Vector3(2.45,2.85,-.1),.07,K.CAST,1.,8)
	for j in 6:
		for i in 3:
			var a=i*TAU/3.+.35
			g.rod(Vector3(2.45,.5+.38*j,-.1),Vector3(2.45+.5*cos(a),.5+.38*j,-.1+.5*sin(a)),.026,K.CHROME,1.,5)
	# Razor coils along the beam, orange cloth snagged on them.
	for i in 21:
		var x=-3.1+.31*i
		K.ring(g,Vector3(x,3.84,-.1),.27,.017,K.CHROME,7,Vector3(.86,.12*sin(i*2.),.5).normalized(),0.,TAU,3)
	g.rod(Vector3(-3.2,3.84,-.1),Vector3(3.2,3.84,-.1),.016,K.IRON,1.,3)
	for x in [-2.,.6,2.]:g.rod(Vector3(x,3.5,-.1),Vector3(x,4.1,-.1),.025,K.IRON,1.,4)
	g.solid(Vector3(1.25,3.58,.12),Vector3(.62,.72,.09),"c2682f",.62,Vector3(.12,0,.14),7)
	g.solid(Vector3(1.02,3.02,.16),Vector3(.24,.72,.08),"b35c2a",.7,Vector3(.08,0,.12),6)
	g.solid(Vector3(1.42,3.1,.15),Vector3(.24,.6,.08),"b35c2a",.6,Vector3(.05,0,-.16),6)
	g.solid(Vector3(1.7,3.72,.1),Vector3(.2,.5,.07),"c2682f",.6,Vector3(0,0,1.),6)
	# Beacon, horn, keypad pedestal and a guard's riot shield left standing.
	g.solid(Vector3(3.1,3.75,-.1),Vector3(.32,.3,.32),"d8402a",.75,Vector3.ZERO,9)
	g.solid(Vector3(3.1,3.62,-.1),Vector3(.42,.07,.42),K.IRON,1.,Vector3.ZERO,9)
	g.rod(Vector3(-3.1,2.7,.2),Vector3(-3.1,2.62,.62),.09,"8b8a7c",2.4,9)
	g.box(Vector3(.55,.62,.62),Vector3(.14,1.1,.14),K.IRON)
	g.box(Vector3(.55,1.24,.66),Vector3(.38,.46,.2),"767a70",Vector3(-.35,0,0))
	for i in 9:g.box(Vector3(.47+.08*(i%3),1.14+.085*(i/3),.735-.03*(i/3)),Vector3(.05,.05,.03),K.BONE if i!=4 else "d8452d",Vector3(-.35,0,0))
	var old=K.turn(g,Vector3(-3.62,.62,.72),Vector3(-.28,.35,0))
	g.solid(Vector3(0,0,0),Vector3(.72,1.2,.05),"57666b",.94)
	g.box(Vector3(0,.3,.035),Vector3(.5,.17,.02),"8da0a0")
	g.box(Vector3(0,-.02,.04),Vector3(.5,.16,.014),K.BONE)
	g.frame=old
	K.stain(g,Vector3(1.2,.12,.35),Vector2(1.5,.8),"5a2f28",.2)

# Fort Bastion. The crew fired until the last pallet and left the breech open.
static func howitzer(g):
	var paint=OLIVE
	var dark="36372f"
	K.stain(g,Vector3(0,0,-.1),Vector2(7.2,5.2),"6f5f46",.1)
	# Horseshoe of sandbags, open toward the road.
	K.sandbags(g,Vector3(-3.4,0,-1.9),Vector3(-3.55,0,1.1),4)
	K.sandbags(g,Vector3(-3.2,0,-2.25),Vector3(3.2,0,-2.3),3,"7f7760")
	K.sandbags(g,Vector3(3.45,0,-1.9),Vector3(3.5,0,.9),3)
	# Carriage, spades and split trails.
	for s in [-1,1]:
		var old=K.turn(g,Vector3(.35,.62,.98*s),Vector3(0,PI*.5,0))
		K.wheel(g,Vector3.ZERO,.62,.34,"72714d")
		g.frame=old
		var tail=Vector3(-2.75,.2,1.35*s)
		beam_between(g,Vector3(.1,.62,.4*s),tail,.24,paint)
		g.box(tail+Vector3(-.18,.06,0),Vector3(.12,.6,.62),K.CAST,Vector3(0,0,.35))
		K.tube(g,[tail+Vector3(.5,.18,0),tail+Vector3(.45,.5,.08*s),tail+Vector3(.15,.5,.08*s),tail+Vector3(.1,.2,0)],.03,dark,5)
		g.rod(Vector3(.35,.62,.0),Vector3(.35,.62,.98*s),.12,dark,1.,8)
	g.solid(Vector3(.2,.72,0),Vector3(1.05,.42,1.05),paint,.85)
	# Shield plates with vision slit and bolted edge.
	for s in [-1,1]:
		g.box(Vector3(.62,1.35,.62*s),Vector3(.07,1.35,.72),paint,Vector3(0,.16*s,-.12))
		g.box(Vector3(.67,1.5,.62*s),Vector3(.03,.09,.42),K.SOOT,Vector3(0,.16*s,-.12))
		for i in 4:g.rod(Vector3(.64+.02*i,.86+.33*i,.92*s),Vector3(.68+.02*i,.86+.33*i,.92*s),.03,K.CHROME,1.,6)
		K.flakes(g,Vector3(.67,1.1,.62*s),Vector2(.6,.5),3,K.RUST,Vector3(0,0,-1.57),.16)
	# Cradle, recuperators and barrel at firing elevation.
	var old=K.turn(g,Vector3(.15,1.18,0),Vector3(0,0,.44))
	g.box(Vector3(.45,-.02,0),Vector3(2.2,.3,.46),paint)
	for z in [-.14,.14]:g.rod(Vector3(-.3,.32,z),Vector3(1.75,.32,z),.09,dark,1.,8)
	g.rod(Vector3(-.85,.1,0),Vector3(1.4,.1,0),.21,paint,.88,12)
	g.rod(Vector3(1.4,.1,0),Vector3(4.25,.1,0),.15,paint,.8,12)
	for x in [1.42,2.5,3.6]:g.rod(Vector3(x,.1,0),Vector3(x+.12,.1,0),.185,dark,1.,12)
	g.rod(Vector3(4.2,.1,0),Vector3(4.72,.1,0),.2,dark,.95,10)
	for i in 2:g.box(Vector3(4.34+.2*i,.1,0),Vector3(.08,.13,.5),K.SOOT)
	g.rod(Vector3(4.72,.1,0),Vector3(4.74,.1,0),.11,K.SOOT,1.,10)
	for i in 3:g.rod(Vector3(3.05+.14*i,.1,0),Vector3(3.11+.14*i,.1,0),.146,K.BONE,1.,12)
	g.box(Vector3(-1.02,.1,0),Vector3(.42,.52,.52),dark)
	g.box(Vector3(-1.05,-.32,.0),Vector3(.3,.34,.4),K.CHROME)
	g.rod(Vector3(-1.24,.1,0),Vector3(-1.2,.1,0),.15,K.SOOT,1.,10)
	g.frame=old
	K.ring(g,Vector3(.05,1.15,.62),.24,.03,K.CHROME,10,Vector3.BACK)
	g.rod(Vector3(.05,1.15,.3),Vector3(.05,1.15,.62),.035,K.CHROME)
	# Shells in a rack, open crates and a drift of spent casings.
	K.crate(g,Vector3(-2.55,0,-1.35),Vector3(1.3,.46,.7),"6c6a48",.08)
	for i in 5:shell(g,Vector3(-3.02+.23*i,.55,-1.35),Vector3(1.57,.08,0),.095)
	K.crate(g,Vector3(2.35,0,-1.45),Vector3(1.15,.5,.72),OLIVE,-.15)
	K.crate(g,Vector3(2.5,.5,-1.42),Vector3(.95,.42,.62),"70683f",.12)
	for i in 4:shell(g,Vector3(1.32+.24*i,0,-1.72),Vector3(0,0,.03*sin(i*3.)),.1)
	for i in 13:
		var a=i*2.4
		var q=Vector3(-1.45+.26*(i%6)+.08*sin(a),.09+.12*(i/9),1.55+.28*cos(a))
		var d=Vector3(cos(a*.7),0,sin(a*.7))*.29
		g.rod(q-d,q+d,.085,"b08f45",1.,8)
		g.rod(q+d,q+d*1.03,.066,K.SOOT,1.,8)
	g.rod(Vector3(2.75,0,.35),Vector3(2.75,2.55,.35),.03,K.IRON)
	for i in 4:g.box(Vector3(2.99+.22*i,2.28-.05*i,.35+.06*sin(i*1.6)),Vector3(.25,.4-.05*i,.02),"8f4a33" if i%2==0 else "b0a27c",Vector3(0,.3*sin(i*2.),-.12))

static func beam_between(g,a,b,size,tint):
	var old=g.frame
	g.frame=old*Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),(a+b)*.5)
	g.box(Vector3.ZERO,Vector3(size,a.distance_to(b),size),tint)
	g.frame=old

static func shell(g,p,tilt,r=.1):
	var old=K.turn(g,p,tilt)
	g.rod(Vector3.ZERO,Vector3(0,r*4.6,0),r,"6b6b46",1.,9)
	g.rod(Vector3(0,r*4.6,0),Vector3(0,r*7.4,0),r,"6b6b46",.28,9)
	g.rod(Vector3(0,r*3.7,0),Vector3(0,r*4.2,0),r*1.05,K.WARN,1.,9)
	g.rod(Vector3(0,r*.3,0),Vector3(0,r*.6,0),r*1.06,"a86a3a",1.,9)
	g.frame=old

# Blacksite. The glass broke outward and the harness is still buckled.
static func specimen(g):
	var pale="a7aba0"
	var dark="34393d"
	var teal="5fb9ad"
	g.solid(Vector3(0,.12,0),Vector3(5.8,.24,3.8),"5d6163",.96)
	for i in 8:g.box(Vector3(-2.45+.7*i,.25,1.72),Vector3(.34,.02,.16),K.WARN,Vector3(0,.5,0))
	# Machinery base with stepped collar, clamps and cooling fins.
	g.solid(Vector3(0,.56,-.2),Vector3(2.9,.66,2.9),dark,.92,Vector3.ZERO,12)
	g.solid(Vector3(0,.95,-.2),Vector3(2.62,.16,2.62),pale,1.,Vector3.ZERO,16)
	for i in 12:
		var a=(i+.5)*TAU/12.
		g.box(Vector3(1.36*cos(a),.58,-.2+1.36*sin(a)),Vector3(.13,.5,.2),K.CAST,Vector3(0,-a,0))
	for i in 5:g.box(Vector3(-.4+.2*i,.6,1.15),Vector3(.1,.1,.04),["d8452d","d8a03a",teal,teal,K.SOOT][i])
	# Residual fluid, ribs, then sixteen panes with a jagged hole in front.
	g.solid(Vector3(0,1.22,-.2),Vector3(2.02,.42,2.02),"3f8d86",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,1.44,-.2),Vector3(1.98,.03,1.98),teal,1.,Vector3.ZERO,16)
	for i in 16:
		var a=(i+.5)*TAU/16.
		var d=Vector3(cos(a),0,sin(a))
		if i%4==0:g.box(Vector3(0,2.65,-.2)+d*1.1,Vector3(.1,3.4,.12),pale,Vector3(0,-a,0))
		var front=i in [2,3,4,5]
		if not front:g.box(Vector3(0,2.65,-.2)+d*1.05,Vector3(.035,3.3,.4),"47757a" if i%3 else "54878a",Vector3(0,-a,0))
		else:
			var h=[.9,.45,.3,.75][i-2]
			g.solid(Vector3(0,1.05+h*.5,-.2)+d*1.05,Vector3(.4,h,.035),"6fa3a2",.15,Vector3(0,-a+PI*.5,0),4,Vector3(.08*sin(i*2.),0,0))
			g.solid(Vector3(0,4.3-h*.45,-.2)+d*1.05,Vector3(.4,h*.9,.035),"6fa3a2",.1,Vector3(PI,-a+PI*.5,0),4,Vector3(.09*cos(i*3.),0,0))
	# Coil rings; the middle one sprang off its clamps.
	for v in [[1.75,0.,0.],[2.75,.1,-.13],[3.7,0.,0.]]:
		var old=K.turn(g,Vector3(0,v[0],-.2),Vector3(v[1],0,v[2]))
		K.ring(g,Vector3.ZERO,1.24,.1,"a8683a" if v[1] else "8d5a35",18,Vector3.UP,0.,TAU,6)
		for i in 4:g.box(Vector3(1.26*cos(i*PI*.5+.4),0,1.26*sin(i*PI*.5+.4)),Vector3(.3,.32,.26),dark,Vector3(0,-(i*PI*.5+.4),0))
		g.frame=old
	# Cap, hoses, vapour stack and the empty restraint inside.
	g.solid(Vector3(0,4.38,-.2),Vector3(2.62,.26,2.62),pale,.92,Vector3.ZERO,16)
	g.solid(Vector3(0,4.66,-.2),Vector3(1.7,.32,1.7),dark,.7,Vector3.ZERO,12)
	g.rod(Vector3(.2,4.7,-.4),Vector3(.2,5.35,-.4),.16,K.CAST,1.,9)
	for i in 3:
		var a=2.5+i*1.1
		K.tube(g,[Vector3(.55*cos(a),4.72,-.2+.55*sin(a)),Vector3(1.5*cos(a),4.7,-.2+1.4*sin(a)),Vector3(1.75*cos(a),3.2,-.2+1.6*sin(a)),Vector3(1.8*cos(a),.3,-.2+1.6*sin(a))],.085,[K.RUBBER,"5d6f58",K.RUBBER][i],7)
	g.rod(Vector3(-.2,4.25,-.2),Vector3(-.2,2.75,-.1),.025,K.CHROME,1.,4)
	g.rod(Vector3(.2,4.25,-.2),Vector3(.26,3.05,-.05),.025,K.CHROME,1.,4)
	K.ring(g,Vector3(0,2.7,-.05),.26,.045,"8a5a38",10,Vector3(.1,1.,.2).normalized())
	K.tube(g,[Vector3(-.2,2.7,.1),Vector3(-.24,2.2,.15),Vector3(-.1,1.9,.2)],.035,"8a5a38",5)
	K.tube(g,[Vector3(.24,2.72,.1),Vector3(.32,2.35,.2),Vector3(.2,2.1,.24)],.035,"8a5a38",5)
	# Shards and a fluid trail lead away from the hole.
	K.stain(g,Vector3(.2,.235,1.45),Vector2(1.9,.9),"3f7f79",.2)
	K.stain(g,Vector3(.6,0,2.3),Vector2(1.5,1.1),"35665f",.5)
	for i in 11:g.solid(Vector3(.2+.85*sin(i*2.4),.27 if i%3 else .05,1.5+.16*(i%6)),Vector3(.24,.03,.17),"86b5b2",.1,Vector3(.15*sin(i),i*.8,.1),4)
	for i in 3:g.box(Vector3(.5+.34*i,.03,2.75+.42*i),Vector3(.16,.012,.36),"4d958c",Vector3(0,.55,0))
	# Operator console, overturned chair and cryogen bottles.
	var old=K.turn(g,Vector3(-2.15,.24,.75),Vector3(0,.45,0))
	g.box(Vector3(0,.45,0),Vector3(1.15,.9,.55),pale)
	g.box(Vector3(0,.98,.06),Vector3(1.2,.08,.72),dark,Vector3(.3,0,0))
	for i in 10:g.box(Vector3(-.44+.1*i,1.04-.03*(i%2),.12+.1*(i%2)),Vector3(.06,.03,.06),[teal,"d8a03a",K.BONE,"d8452d"][i%4],Vector3(.3,0,0))
	for s in [-1,1]:
		g.box(Vector3(.29*s,1.38,-.16),Vector3(.52,.42,.07),dark,Vector3(-.12,-.15*s,0))
		g.box(Vector3(.29*s,1.38,-.115),Vector3(.44,.33,.02),"1f3b3a" if s<0 else teal,Vector3(-.12,-.15*s,0))
	g.frame=old
	for i in 3:
		var p=Vector3(1.95+.36*(i%2),.24,-1.05+.42*i)
		g.rod(p,p+Vector3(0,1.25,0),.18,["91a0a0","b7b3a0","91a0a0"][i],1.,10)
		g.rod(p+Vector3(0,1.25,0),p+Vector3(0,1.42,0),.18,pale,.35,10)
		g.rod(p+Vector3(0,.8,0),p+Vector3(0,.95,0),.19,"4c7a88",1.,10)

# Biohazard Lab. The wash never drained and three suits came back empty.
static func decon(g):
	var yellow="c79a35"
	var sheet="a6ab96"
	g.box(Vector3(0,.1,0),Vector3(6.4,.2,2.7),"6b7069")
	for i in 15:g.box(Vector3(-2.8+.4*i,.21,0),Vector3(.07,.04,2.3),"8f958a")
	K.stain(g,Vector3(-.4,.21,.2),Vector2(3.6,1.9),"7f9f97",.1)
	for i in 14:g.solid(Vector3(-1.9+.25*i,.26,.45+.55*sin(i*2.2)),Vector3(.34,.17,.31),"c9d3c4",.45,Vector3(0,i,0),7)
	# Inflated hoops, sagging where the pump failed.
	for i in 5:
		var x=-2.8+1.4*i
		var sag=.34 if i==3 else 0.
		var last=null
		for j in 11:
			var a=PI*j/10.
			var q=Vector3(x+sag*sin(a)*.6,.2+(2.35-sag)*sin(a),-1.25*cos(a))
			if last!=null:g.rod(last,q,.13,yellow if i%2==0 else K.BONE,1.,7)
			last=q
	for i in 4:
		var x=-2.1+1.4*i
		for j in [0,1,2,3,6]:
			if j==6 and i>1 or i==2 and j==3:continue
			var a=PI*(j+.5)/8.
			var c=sheet if (i+j)%2 else "959c8b"
			g.box(Vector3(x,.2+2.24*sin(a),-1.18*cos(a)),Vector3(1.36,.035,.9),c,Vector3(-atan2(2.24*cos(a),1.18*sin(a)),0,0))
	g.solid(Vector3(1.05,.95,1.15),Vector3(.7,1.2,.04),sheet,.3,Vector3(.1,0,.2),5)
	# Spray bars, hoses and an amber lamp at the dirty end.
	for z in [-.85,.72]:
		g.rod(Vector3(-2.7,1.55,z),Vector3(1.4,1.55,z),.035,K.CHROME)
		for i in 5:g.rod(Vector3(-2.4+.9*i,1.55,z),Vector3(-2.4+.9*i,1.45,z*.82),.05,"b5472f",.5,7)
	K.tube(g,[Vector3(-2.7,1.55,-.85),Vector3(-3.1,1.2,-1.),Vector3(-3.35,.3,-.8),Vector3(-3.6,.12,-.1)],.05,K.RUBBER,6)
	g.solid(Vector3(-3.75,.42,.25),Vector3(.8,.8,.75),"5c7f86",.96,Vector3.ZERO,10)
	g.solid(Vector3(-3.75,.85,.25),Vector3(.5,.12,.5),K.IRON,.9,Vector3.ZERO,10)
	g.solid(Vector3(-2.8,2.72,0),Vector3(.24,.22,.24),"f0a63a",.7,Vector3.ZERO,8)
	# Suit rail beside the exit. The third suit is slashed.
	for x in [2.3,4.35]:g.rod(Vector3(x,0,1.62),Vector3(x,2.3,1.62),.05,K.CAST)
	g.rod(Vector3(2.25,2.28,1.62),Vector3(4.4,2.28,1.62),.045,K.CAST)
	for i in 3:suit(g,Vector3(2.65+.66*i,2.2,1.64),[.1,-.15,.3][i],i==2)
	# Waste drums, trefoil board and shed gloves.
	for i in 3:
		var p=[Vector3(3.55,0,-.75),Vector3(4.25,0,-.3),Vector3(4.1,.34,.72)][i]
		var tilt=Vector3.ZERO if i<2 else Vector3(1.5,.4,0)
		g.solid(p+Vector3(0,.5 if i<2 else .0,0),Vector3(.68,1.,.68),yellow,1.,tilt,12)
		if i<2:
			for y in [.12,.52,.92]:g.solid(p+Vector3(0,y,0),Vector3(.72,.05,.72),"8a6a28",1.,Vector3.ZERO,12)
			g.box(p+Vector3(0,.7,.345),Vector3(.46,.44,.02),K.WARN)
			K.trefoil(g,p+Vector3(0,.68,.362),.24)
	K.stain(g,Vector3(3.6,0,1.05),Vector2(1.4,.9),"9aa93f",.4)
	g.rod(Vector3(-3.3,0,-1.25),Vector3(-3.3,2.9,-1.25),.05,K.CAST)
	g.box(Vector3(-3.3,2.75,-1.18),Vector3(1.2,1.2,.05),"e0ae45")
	for s in [-1,1]:
		g.box(Vector3(-3.3,2.75+.57*s,-1.15),Vector3(1.2,.06,.02),K.SOOT)
		g.box(Vector3(-3.3+.57*s,2.75,-1.15),Vector3(.06,1.2,.02),K.SOOT)
	K.trefoil(g,Vector3(-3.3,2.69,-1.145),.54)
	for i in 4:g.solid(Vector3(1.9+.3*i,.05,1.85+.12*sin(i*3.)),Vector3(.2,.06,.13),"4f7f8a",.6,Vector3(0,i*1.3,0),6)

static func suit(g,p,yaw,cut):
	var old=K.turn(g,p,Vector3(0,yaw,0))
	var c="cfa63e"
	g.rod(Vector3(-.2,.02,0),Vector3(.2,.02,0),.02,K.CHROME)
	g.solid(Vector3(0,-.18,0),Vector3(.34,.36,.28),c,.82)
	g.box(Vector3(0,-.17,.135),Vector3(.25,.16,.04),"39494c")
	g.solid(Vector3(0,-.72,0),Vector3(.5,.75,.26),c,.84)
	g.box(Vector3(0,-.72,.125),Vector3(.045,.7,.03),K.BONE)
	for s in [-1,1]:
		g.solid(Vector3(.29*s,-.74,0),Vector3(.17,.76,.19),c,1.2,Vector3(0,0,.1*s))
		g.solid(Vector3(.33*s,-1.16,0),Vector3(.15,.16,.13),"4f7f8a",.9)
		if cut and s>0:g.solid(Vector3(.13,-1.28,0),Vector3(.2,.35,.2),c,.6,Vector3(0,0,.15),5)
		else:
			g.solid(Vector3(.13*s,-1.45,0),Vector3(.21,.78,.22),c,1.05)
			g.solid(Vector3(.13*s,-1.88,.05),Vector3(.21,.16,.33),K.RUBBER,.85)
	if cut:
		for i in 3:g.solid(Vector3(-.1+.1*i,-.75-.08*i,.14),Vector3(.045,.42,.02),"6b2a24",.4,Vector3(0,0,.4),4)
	g.frame=old

# Weapons Depot. Forklift abandoned with a full pallet above head height.
static func depot(g):
	var yellow="b8892f"
	var dark="323235"
	K.stain(g,Vector3(0,0,.1),Vector2(8.4,3.9),"5b584f",.05)
	var old=K.turn(g,Vector3(-2.25,0,0),Vector3(0,.1,0))
	g.solid(Vector3(-.35,.72,0),Vector3(1.9,.62,1.2),yellow,.97)
	g.solid(Vector3(-1.2,.86,0),Vector3(.5,.95,1.24),dark,.88)
	for i in 3:g.box(Vector3(-1.46,.62+.2*i,0),Vector3(.03,.07,.9),yellow)
	g.box(Vector3(-.55,1.12,0),Vector3(.72,.2,.7),dark)
	g.box(Vector3(-.9,1.45,0),Vector3(.14,.6,.62),dark,Vector3(0,0,.15))
	g.rod(Vector3(.2,1.,0),Vector3(-.05,1.42,0),.03,K.IRON)
	K.ring(g,Vector3(-.07,1.45,0),.17,.022,dark,9,Vector3(-.5,.85,0).normalized())
	for s in [-1,1]:
		K.tube(g,[Vector3(.48,.95,.54*s),Vector3(.3,2.32,.5*s),Vector3(-1.05,2.32,.5*s),Vector3(-1.25,1.2,.54*s)],.05,dark,6)
		for x in [.42,-1.05]:
			var f=K.turn(g,Vector3(x,.38 if x>0 else .32,.62*s),Vector3(0,PI*.5,0))
			K.wheel(g,Vector3.ZERO,.38 if x>0 else .32,.24,yellow)
			g.frame=f
	for i in 6:g.box(Vector3(.2-.24*i,2.34,0),Vector3(.05,.05,1.),dark)
	g.solid(Vector3(-1.05,2.44,.35),Vector3(.18,.18,.18),"e09a35",.75,Vector3.ZERO,8)
	# Mast with chains, forks and a pallet of shells.
	for s in [-1,1]:
		g.box(Vector3(.86,1.62,.36*s),Vector3(.13,3.1,.12),dark)
		g.box(Vector3(.92,2.0,.24*s),Vector3(.09,2.9,.09),K.CAST)
		g.rod(Vector3(.9,.4,.12*s),Vector3(.9,3.1,.12*s),.022,K.CHROME,1.,4)
		g.box(Vector3(1.55,1.72,.3*s),Vector3(1.3,.07,.14),K.CHROME)
		g.box(Vector3(.98,2.05,.3*s),Vector3(.09,.7,.14),K.CHROME)
	for y in [.5,1.75,3.12]:g.box(Vector3(.86,y,0),Vector3(.15,.1,.84),dark)
	g.box(Vector3(1.0,1.95,0),Vector3(.07,.1,.95),dark)
	for i in 5:g.box(Vector3(1.18+.23*i,1.86,0),Vector3(.18,.05,1.25),K.PLANK)
	for z in [-.5,0,.5]:g.box(Vector3(1.62,1.79,z),Vector3(1.15,.1,.1),K.WOOD)
	for i in 4:
		for j in 3:
			if i==3 and j==2:continue
			shell(g,Vector3(1.24+.25*i,1.89,-.38+.34*j),Vector3.ZERO,.115)
	g.rod(Vector3(1.05,2.34,-.56),Vector3(2.18,2.34,-.56),.012,K.CHROME,1.,3)
	g.rod(Vector3(1.05,2.34,.56),Vector3(2.18,2.34,.56),.012,K.CHROME,1.,3)
	g.frame=old
	# Bomb cradles: finned bodies with yellow bands and red tail caps.
	for v in [Vector3(1.55,0,-.75),Vector3(1.75,0,.6)]:
		for x in [-.85,.85]:
			g.box(v+Vector3(x,.16,0),Vector3(.16,.32,1.15),K.WOOD)
			for s in [-1,1]:g.box(v+Vector3(x,.42,.48*s),Vector3(.14,.35,.13),K.WOOD,Vector3(-.4*s,0,0))
		bomb(g,v+Vector3(0,.62,0),"5f6146")
	bomb(g,Vector3(1.65,1.18,-.08),"57593f")
	# Stacked crates, one split, loose rounds and the no-smoking board.
	K.crate(g,Vector3(3.55,0,-.7),Vector3(1.2,.55,.75),"66653f",.06)
	K.crate(g,Vector3(3.5,.55,-.66),Vector3(1.15,.5,.7),"6e6a48",-.1)
	K.crate(g,Vector3(3.62,1.05,-.72),Vector3(.9,.42,.6),"5c5e40",.3)
	K.crate(g,Vector3(3.7,0,.55),Vector3(1.05,.46,.7),"7d6240",.5)
	g.box(Vector3(3.35,.18,1.35),Vector3(1.05,.05,.68),K.PLANK,Vector3(.3,.35,.1))
	for i in 16:g.rod(Vector3(3.0+.5*sin(i*2.4),.05,1.2+.42*cos(i*1.9)),Vector3(3.12+.5*sin(i*2.4),.05,1.3+.42*cos(i*1.9)),.03,"b8944a",.7,6)
	g.rod(Vector3(.35,0,-1.35),Vector3(.35,2.5,-1.35),.045,K.CAST)
	g.box(Vector3(.35,2.25,-1.3),Vector3(.95,.8,.05),K.BONE)
	K.ring(g,Vector3(.35,2.25,-1.265),.29,.045,"b5382a",14,Vector3.BACK)
	g.box(Vector3(.35,2.25,-1.26),Vector3(.56,.07,.03),"b5382a",Vector3(0,0,-.78))
	g.box(Vector3(.35,2.25,-1.27),Vector3(.34,.08,.02),K.SOOT)

static func bomb(g,p,tint):
	g.rod(p-Vector3(.75,0,0),p+Vector3(.5,0,0),.29,tint,1.,12)
	g.rod(p+Vector3(.5,0,0),p+Vector3(1.05,0,0),.29,tint,.3,12)
	g.rod(p+Vector3(1.05,0,0),p+Vector3(1.17,0,0),.09,K.CHROME,.6,8)
	g.rod(p-Vector3(.75,0,0),p-Vector3(1.25,0,0),.29,tint,.45,12)
	g.rod(p+Vector3(.34,0,0),p+Vector3(.44,0,0),.3,K.WARN,1.,12)
	for i in 4:
		var a=i*PI*.5+.78
		g.box(p+Vector3(-1.12,.24*sin(a),.24*cos(a)),Vector3(.42,.03,.34),Color(tint).darkened(.2),Vector3(-a+PI*.5,0,0))
	for x in [-.25,.2]:K.ring(g,p+Vector3(x,.3,0),.07,.02,K.IRON,7,Vector3.BACK)

# Underground Bunker. The vault is ajar by one body's width.
static func vault(g):
	var stone="8d8677"
	var steel="a3a8a2"
	var dark="363a3d"
	# Earth berm over the portal, cut flat at the face.
	for i in 7:
		var a=PI*(i+.5)/7.
		g.solid(Vector3(3.35*cos(a),.3+1.5*sin(a),-1.5),Vector3(2.4,2.+1.25*sin(a),3.),["6e6440","7b6d47","5f5a38"][i%3],.55,Vector3(0,.3*sin(i*2.),-.25*cos(a)),7)
	g.solid(Vector3(0,2.6,-1.75),Vector3(4.6,1.75,2.7),"77693f",.5,Vector3.ZERO,9)
	for i in 11:K.grass(g,Vector3(-3.+.6*i,2.1+1.1*sin(PI*(i+.7)/12.),-1.05-.3*(i%3)),1.35)
	g.box(Vector3(0,1.95,-.1),Vector3(5.5,3.9,.85),stone)
	g.box(Vector3(0,3.98,-.05),Vector3(5.8,.22,1.05),"a19a89")
	for s in [-1,1]:
		g.solid(Vector3(3.05*s,1.35,.35),Vector3(.75,2.7,1.75),stone,.72,Vector3.ZERO,4,Vector3(-.12*s,0,-.28))
		g.box(Vector3(2.35*s,3.3,.36),Vector3(.5,.34,.12),dark)
		g.solid(Vector3(2.35*s,3.3,.48),Vector3(.3,.2,.14),"e9b54a" if s<0 else K.SOOT,.8)
		for i in 3:g.solid(Vector3(2.35*s+.12*sin(i*4.),2.2-.6*i,.335),Vector3(.5,.6,.02),"756f61",.6,Vector3(0,0,i),6)
	# Hazard surround, dark throat, stepped frame ring.
	for i in 14:
		var a=PI*(i+.5)/14.
		g.box(Vector3(1.86*cos(a),1.72+1.86*sin(a),.345),Vector3(.24,.42,.03),K.WARN if i%2 else K.SOOT,Vector3(0,0,a))
	g.rod(Vector3(0,1.72,.3),Vector3(0,1.72,.38),1.62,"191b1e",1.,24)
	K.ring(g,Vector3(0,1.72,.4),1.62,.15,steel,24,Vector3.BACK,0.,TAU,6)
	for i in 4:g.rod(Vector3(0,1.72,.375),Vector3(0,1.72,.385),1.3-.3*i,["4a5052","343a3d","23282b","171a1d"][i],1.,18)
	for i in 3:g.box(Vector3(0,.42+.1*i,.39+.004*i),Vector3(1.7-.4*i,.05,.02),"6d6a5c")
	g.box(Vector3(-.2,2.35,.4),Vector3(.7,.09,.03),"d9b765")
	# Round door on its hinge column: teeth, face plates, wheel and bolts.
	g.rod(Vector3(1.86,.35,.62),Vector3(1.86,3.15,.62),.17,dark,1.,10)
	for y in [.95,2.5]:g.box(Vector3(1.86,y,.62),Vector3(.52,.42,.52),steel)
	var old=K.turn(g,Vector3(1.86,1.72,.62),Vector3(0,.82,0))
	var c=Vector3(-1.72,0,.1)
	g.box(Vector3(-.35,.78,.08),Vector3(.8,.3,.26),dark)
	g.box(Vector3(-.35,-.78,.08),Vector3(.8,.3,.26),dark)
	g.rod(c-Vector3(0,0,.24),c+Vector3(0,0,.24),1.42,steel,1.,24)
	g.rod(c+Vector3(0,0,.24),c+Vector3(0,0,.34),1.2,"bcbfb6",1.,20)
	K.ring(g,c+Vector3(0,0,.34),1.2,.05,"6f7573",20,Vector3.BACK,0.,TAU,5)
	for z in [-.1,.08]:K.ring(g,c+Vector3(0,0,z),1.43,.025,"6f7573",24,Vector3.BACK,0.,TAU,4)
	g.rod(c+Vector3(0,0,.34),c+Vector3(0,0,.4),.62,"7d8481",1.,16)
	for i in 14:
		var a=i*TAU/14.
		g.box(c+Vector3(1.5*cos(a),1.5*sin(a),0),Vector3(.26,.34,.42),steel,Vector3(0,0,a))
		if i%2:
			g.rod(c+Vector3(.76*cos(a),.76*sin(a),.36),c+Vector3(1.4*cos(a),1.4*sin(a),.36),.075,"6a7072",1.,7)
			g.box(c+Vector3(1.02*cos(a),1.02*sin(a),.4),Vector3(.14,.24,.14),"5b6264",Vector3(0,0,a))
		g.rod(c+Vector3(1.0*cos(a+.2),1.0*sin(a+.2),.33),c+Vector3(1.0*cos(a+.2),1.0*sin(a+.2),.39),.055,"4b5153",1.,6)
	K.ring(g,c+Vector3(0,0,.62),.56,.062,"b5442f",16,Vector3.BACK)
	for i in 5:g.rod(c+Vector3(0,0,.56),c+Vector3(.56*cos(i*TAU/5.),.56*sin(i*TAU/5.),.62),.045,"b5442f")
	g.rod(c+Vector3(0,0,.38),c+Vector3(0,0,.64),.1,K.CHROME,1.,9)
	K.flakes(g,c+Vector3(0,0,.352),Vector2(1.9,1.9),9,"6e533e",Vector3(PI*.5,0,0),.14)
	g.frame=old
	# Threshold plate, gouged track, keypad, supply trolley and dropped torch.
	g.box(Vector3(0,.07,1.35),Vector3(4.4,.14,2.1),"6d685d")
	K.ring(g,Vector3(1.86,.15,.62),2.9,.035,K.IRON,9,Vector3.UP,PI*.55,PI*.98)
	g.box(Vector3(-2.35,1.45,.4),Vector3(.44,.6,.16),dark)
	g.box(Vector3(-2.35,1.58,.49),Vector3(.32,.18,.02),"6fb47c")
	for i in 6:g.box(Vector3(-2.46+.11*(i%3),1.38-.12*(i/3),.49),Vector3(.07,.07,.03),K.BONE)
	g.box(Vector3(-2.2,.42,1.65),Vector3(1.05,.09,.7),K.CAST,Vector3(0,.3,0))
	for i in 4:g.rod(Vector3(-2.6+.8*(i%2),.17,1.45+.42*(i/2)),Vector3(-2.52+.8*(i%2),.17,1.45+.42*(i/2)),.14,K.RUBBER,1.,9)
	K.crate(g,Vector3(-2.35,.46,1.68),Vector3(.62,.42,.5),"5c5e40",.35)
	K.crate(g,Vector3(-1.86,.46,1.55),Vector3(.32,.3,.4),"8f4a33",.2)

# Missile Complex. Elevation stopped at fifty degrees, umbilical still attached.
static func launcher(g):
	var paint="5d6350"
	var dark="33353a"
	var white="b9b7a4"
	K.stain(g,Vector3(-.4,0,0),Vector2(9.4,3.8),"57534c",.0)
	g.box(Vector3(-.4,.92,0),Vector3(6.4,.3,1.5),dark)
	g.box(Vector3(-.4,1.12,0),Vector3(6.5,.12,2.1),paint)
	for s in [-1,1]:
		for x in [-2.7,-1.75,-.8,1.75]:
			var f=K.turn(g,Vector3(x,.55,.86*s),Vector3(0,PI*.5,0))
			K.wheel(g,Vector3.ZERO,.55,.38,paint)
			g.frame=f
		g.box(Vector3(-1.75,1.2,1.02*s),Vector3(3.1,.05,.32),paint)
		for x in [-3.3,.7]:
			g.box(Vector3(x,.85,1.25*s),Vector3(.24,.2,.8),K.WARN)
			g.rod(Vector3(x,.9,1.62*s),Vector3(x,.1,1.62*s),.075,K.CHROME,1.,8)
			g.solid(Vector3(x,.05,1.62*s),Vector3(.55,.1,.55),K.IRON,.9)
	# Cab with armoured shutters, dish and one shattered pane.
	g.solid(Vector3(3.05,1.42,0),Vector3(1.45,1.5,2.05),paint,.9,Vector3.ZERO,8,Vector3(-.08,0,0))
	g.box(Vector3(3.7,1.72,0),Vector3(.08,.52,1.62),"2a3639",Vector3(0,0,.11))
	g.box(Vector3(3.74,1.72,0),Vector3(.07,.58,.09),paint,Vector3(0,0,.11))
	for k in 3:g.solid(Vector3(3.74,1.5,.25+.2*k),Vector3(.02,.2+.1*(k%2),.18),"869c9a",.1,Vector3.ZERO,4)
	for s in [-1,1]:
		g.box(Vector3(3.05,1.72,.99*s),Vector3(.75,.46,.05),"2a3639")
		g.box(Vector3(3.76,1.05,.72*s),Vector3(.08,.2,.26),"d9cd9c" if s>0 else K.SOOT)
	g.box(Vector3(3.82,.78,0),Vector3(.16,.3,2.),dark)
	for i in 4:g.box(Vector3(3.91,.78,-.72+.48*i),Vector3(.02,.28,.2),K.WARN,Vector3(.5,0,0))
	g.box(Vector3(3.,2.24,0),Vector3(1.2,.09,1.7),"6b715b")
	K.flakes(g,Vector3(3.,2.29,0),Vector2(1.,1.5),5)
	# Erector: twin rails, cross frames, hydraulics and the round itself.
	var old=K.turn(g,Vector3(-2.75,1.35,0),Vector3(0,0,.86))
	for s in [-1,1]:
		g.box(Vector3(2.7,.0,.46*s),Vector3(5.6,.22,.14),paint)
		for i in 7:g.box(Vector3(.3+.82*i,.12,.46*s),Vector3(.1,.06,.2),K.IRON)
	for i in 6:g.box(Vector3(.35+.98*i,-.05,0),Vector3(.13,.12,1.),dark)
	for i in 5:g.rod(Vector3(.35+.98*i,-.05,-.46 if i%2 else .46),Vector3(1.33+.98*i,-.05,.46 if i%2 else -.46),.035,dark,1.,5)
	var r=.42
	var y=.56
	g.rod(Vector3(-.15,y,0),Vector3(4.4,y,0),r,white,1.,16)
	g.rod(Vector3(4.4,y,0),Vector3(5.4,y,0),r,paint,.62,16)
	g.rod(Vector3(5.4,y,0),Vector3(6.05,y,0),r*.62,"a23a2a",.12,16)
	for x in [.4,2.15,4.32]:g.rod(Vector3(x,y,0),Vector3(x+.1,y,0),r*1.02,dark,1.,16)
	g.rod(Vector3(3.3,y,0),Vector3(3.55,y,0),r*1.015,"a23a2a",1.,16)
	g.rod(Vector3(-.5,y,0),Vector3(-.15,y,0),r*1.05,K.CAST,.72,12)
	g.rod(Vector3(-.52,y,0),Vector3(-.5,y,0),r*.86,K.SOOT,1.,12)
	for i in 4:
		if i==1:continue
		var a=i*PI*.5+.785
		var d=Vector3(0,sin(a),cos(a))
		g.solid(Vector3(.3,y,0)+d*(r+.26),Vector3(1.05,.6,.06),paint,.5,Vector3(-a+PI*.5,0,0),4,Vector3(-.22,0,0))
		g.solid(Vector3(3.95,y,0)+d*(r+.13),Vector3(.5,.32,.05),paint,.5,Vector3(-a+PI*.5,0,0),4,Vector3(-.12,0,0))
	for x in [1.1,3.0]:
		K.ring(g,Vector3(x,y,0),r+.05,.055,K.WARN,14,Vector3.RIGHT)
		for s in [-1,1]:g.rod(Vector3(x,y,(r+.05)*s),Vector3(x,.05,.46*s),.05,K.WARN)
	for k in 3:g.box(Vector3(2.55+.2*k,y,r+.004),Vector3(.11,.3,.02),K.SOOT)
	g.frame=old
	for s in [-1,1]:
		var from=Vector3(.35,1.25,.62*s)
		var to=Vector3(-.72,3.5,.5*s)
		g.rod(from,from.lerp(to,.55),.13,dark,1.,9)
		g.rod(from.lerp(to,.52),to,.075,K.CHROME,1.,9)
		g.solid(from,Vector3(.36,.3,.26),K.IRON,.85)
	# Umbilical, cable reel, console and the fin that fell off.
	K.tube(g,[Vector3(-.7,3.9,.45),Vector3(.5,3.1,.95),Vector3(1.35,1.6,1.),Vector3(1.45,1.22,.85)],.055,K.RUBBER,7)
	g.box(Vector3(1.6,1.52,.45),Vector3(.8,.72,.85),"6a7059")
	g.box(Vector3(1.6,1.6,.89),Vector3(.6,.36,.02),K.SOOT)
	for i in 5:g.box(Vector3(1.38+.11*i,1.62+.08*(i%2),.905),Vector3(.06,.06,.02),["d8452d","d8a03a","5fae5b","5fae5b",K.BONE][i])
	var f=K.turn(g,Vector3(2.35,.5,1.72),Vector3(0,.3,0))
	for x in [-.32,.32]:g.rod(Vector3(x-.03,0,0),Vector3(x+.03,0,0),.5,K.PLANK,1.,14)
	g.rod(Vector3(-.3,0,0),Vector3(.3,0,0),.36,K.RUBBER,1.,14)
	for i in 4:g.rod(Vector3(-.2+.13*i,0,0),Vector3(-.15+.13*i,0,0),.38,"3a363d",1.,14)
	g.frame=f
	g.solid(Vector3(-3.65,.07,1.75),Vector3(1.1,.06,.62),paint,.5,Vector3(0,.5,.06),4,Vector3(-.2,0,0))
	g.solid(Vector3(-3.7,.02,.1),Vector3(2.2,.04,1.9),K.SOOT,.7,Vector3.ZERO,9)
	g.box(Vector3(-4.05,.55,0),Vector3(.12,1.25,2.),K.CAST,Vector3(0,0,-.62))
	for z in [-.7,.7]:g.rod(Vector3(-3.95,.4,z),Vector3(-4.6,.02,z),.06,K.IRON)

# Dawn Field. The stairs were driven out for a plane that never stopped.
static func airstairs(g):
	var paint="b7ab8a"
	var blue="4a6674"
	var dark="34363a"
	g.solid(Vector3(.0,.62,0),Vector3(5.4,.44,1.75),dark,1.)
	g.solid(Vector3(2.15,1.2,0),Vector3(1.55,1.05,1.85),paint,.9,Vector3.ZERO,8,Vector3(-.1,0,0))
	g.box(Vector3(2.86,1.42,0),Vector3(.08,.52,1.45),"2b3a3e",Vector3(0,0,.13))
	for s in [-1,1]:
		g.box(Vector3(2.15,1.42,.89*s),Vector3(.8,.44,.06),"2b3a3e")
		g.box(Vector3(2.95,.86,.62*s),Vector3(.06,.2,.3),"e7dcac")
		g.box(Vector3(-.4,.92,.9*s),Vector3(3.8,.3,.05),blue)
		for x in [-1.7,1.95]:
			var f=K.turn(g,Vector3(x,.46,.8*s),Vector3(0,PI*.5,0))
			K.wheel(g,Vector3.ZERO,.46,.3,paint)
			g.frame=f
		for x in [-2.35,1.05]:
			g.rod(Vector3(x,.6,.8*s),Vector3(x,.08,1.22*s),.06,K.CAST)
			g.solid(Vector3(x,.05,1.22*s),Vector3(.38,.08,.38),K.IRON,.9)
	g.solid(Vector3(2.1,1.84,0),Vector3(.3,.2,.3),"e79a34",.7,Vector3.ZERO,8)
	# Flight of steps climbs from the tail to a platform above the cab.
	var foot=Vector3(-3.3,.35,0)
	var top=Vector3(1.55,3.35,0)
	var run=top-foot
	for i in 14:
		var p=foot+run*((i+.5)/14.)
		g.box(p,Vector3(.38,.06,1.22),"8a8e87" if i!=8 else K.SOOT)
		g.box(p+Vector3(-.18,.005,0),Vector3(.05,.07,1.24),K.WARN)
		g.box(p+Vector3(.17,.1,0),Vector3(.03,.17,1.2),"5f6562")
	for s in [-1,1]:
		var z=Vector3(0,0,.66*s)
		beam_between(g,foot+z,top+z,.17,paint)
		g.box((foot+top)*.5+z+Vector3(0,.42,0),Vector3(run.length()*.96,.52,.04),paint if s<0 else "a99d7e",Vector3(0,0,atan2(run.y,run.x)))
		g.box((foot+top)*.5+z*1.05+Vector3(0,.44,0),Vector3(run.length()*.9,.13,.03),blue,Vector3(0,0,atan2(run.y,run.x)))
		g.rod(foot+z+Vector3(0,.95,0),top+z+Vector3(0,.95,0),.04,K.CHROME)
		for i in 6:g.rod(foot+run*(i/5.)+z,foot+run*(i/5.)+z+Vector3(0,.95,0),.03,K.CHROME)
		g.rod(Vector3(-.9,.85,.62*s),Vector3(-.35,2.1,.62*s),.07,dark)
		g.rod(Vector3(1.45,.85,.62*s),Vector3(1.45,3.25,.62*s),.08,dark)
	g.box(top+Vector3(.72,0,0),Vector3(1.6,.12,1.7),"787d77")
	for s in [-1,1]:
		for x in [.1,1.4]:g.rod(top+Vector3(x,0,.8*s),top+Vector3(x,1.02,.8*s),.035,K.WARN)
		for h in [.55,1.02]:g.rod(top+Vector3(.1,h,.8*s),top+Vector3(1.4,h,.8*s),.03,K.WARN)
	g.box(top+Vector3(1.53,-.03,0),Vector3(.12,.22,1.7),K.RUBBER)
	# Torn banner, dropped luggage up the steps and a marshalling wand.
	g.box(Vector3(-.85,1.2,.96),Vector3(2.5,.52,.03),"b5442f",Vector3(.04,0,.05))
	for i in 5:g.box(Vector3(-1.72+.42*i,1.17+.02*i,.985),Vector3(.24,.3 if i%2 else .2,.012),K.BONE,Vector3(.04,0,.05))
	g.solid(Vector3(.42,1.0,.97),Vector3(.32,.5,.03),"b5442f",.2,Vector3(0,0,-.6),5)
	K.suitcase(g,foot+run*.33+Vector3(0,.09,.15),"7a4a35",Vector3(0,.5,.12))
	K.suitcase(g,foot+run*.68+Vector3(0,.09,-.2),"4c6b78",Vector3(.3,1.2,.2))
	for v in [[Vector3(-3.95,0,.55),"8b5a3d",.3],[Vector3(-4.35,0,-.35),"4f6353",1.4],[Vector3(-3.6,0,1.35),"9a4233",2.2]]:K.suitcase(g,v[0],v[1],Vector3(0,v[2],0))
	K.suitcase(g,Vector3(-4.3,.3,.42),"b09a66",Vector3(.5,.9,.4))
	K.bag(g,Vector3(-2.9,0,1.6),"4b6e7f",.6)
	for i in 7:g.solid(Vector3(-4.+.32*i,.03,1.75+.28*sin(i*2.)),Vector3(.32,.03,.27),["cfc4a4","8b5a48","5f7886"][i%3],.6,Vector3(0,i,0),6)
	g.rod(Vector3(-2.2,.06,1.75),Vector3(-1.72,.06,1.92),.045,"f07a2a",.8,7)

# Relay 07. The dish still tracks nothing; panels blew off its lower edge.
static func radar(g):
	var paint="66694f"
	var white="b4b2a0"
	var dark="34363a"
	K.stain(g,Vector3(-.3,0,.2),Vector2(6.6,4.),"5c574c",.1)
	# Low trailer, jacks, drawbar and equipment racks.
	g.box(Vector3(-.2,.72,0),Vector3(4.9,.26,2.),dark)
	g.box(Vector3(-.2,.88,0),Vector3(5.,.08,2.1),paint)
	for s in [-1,1]:
		for x in [-1.05,-.05]:
			var f=K.turn(g,Vector3(x,.42,.95*s),Vector3(0,PI*.5,0))
			K.wheel(g,Vector3.ZERO,.42,.28,paint)
			g.frame=f
		for x in [-2.5,2.1]:
			g.box(Vector3(x,.7,1.2*s),Vector3(.18,.16,.62),K.WARN)
			g.rod(Vector3(x,.78,1.46*s),Vector3(x,.1,1.46*s),.07,K.CHROME,1.,8)
			g.solid(Vector3(x,.05,1.46*s),Vector3(.5,.09,.5),K.PLANK,.95,Vector3.ZERO,4)
	K.tube(g,[Vector3(2.25,.7,.5),Vector3(3.4,.55,0),Vector3(2.25,.7,-.5)],.075,dark,6)
	g.box(Vector3(1.55,1.42,0),Vector3(1.35,1.,1.65),paint)
	g.box(Vector3(1.55,1.95,0),Vector3(1.45,.07,1.76),dark)
	for i in 2:
		g.box(Vector3(1.23+.64*i,1.42,.835),Vector3(.56,.8,.03),"74785c")
		for k in 4:g.box(Vector3(1.23+.64*i,1.2+.1*k,.855),Vector3(.38,.04,.02),dark)
	g.box(Vector3(2.02,1.42,.95),Vector3(.05,.8,.55),"74785c",Vector3(0,.5,0))
	g.box(Vector3(1.87,1.55,.86),Vector3(.4,.3,.02),"7bc59a")
	# Pedestal, bearing, yoke arms and elevation gear.
	g.solid(Vector3(-1.1,1.25,0),Vector3(1.35,.72,1.35),dark,.82,Vector3.ZERO,12)
	g.solid(Vector3(-1.1,1.68,0),Vector3(1.2,.16,1.2),K.CAST,1.,Vector3.ZERO,14)
	K.bolts(g,Vector3(-1.1,1.76,0),.5,10,K.IRON,.045)
	var old=K.turn(g,Vector3(-1.1,1.76,0),Vector3(0,.35,0))
	for s in [-1,1]:
		beam_between(g,Vector3(.62*s,0,-.1),Vector3(.74*s,1.45,-.1),.26,paint)
		g.rod(Vector3(.6*s,1.45,-.1),Vector3(.95*s,1.45,-.1),.2,dark,1.,10)
	g.box(Vector3(0,.12,-.1),Vector3(1.45,.26,.7),paint)
	g.box(Vector3(0,.5,-.45),Vector3(.62,.62,.45),dark)
	# Dish frame faces local +Z after the tilt.
	g.frame=g.frame*Transform3D(Basis.from_euler(Vector3(-.62,0,0)),Vector3(0,1.45,0))
	var radius=2.15
	for i in 16:
		var a=i*TAU/16.
		var last=null
		for j in 5:
			var r=radius*j/4.
			var q=Vector3(r*cos(a),r*sin(a),.09+.17*r*r-.05)
			if last!=null and i%2==0:g.rod(last-Vector3(0,0,.09),q-Vector3(0,0,.09),.032,dark,1.,4)
			last=q
	for j in [2,4]:
		var r=radius*j/4.
		K.ring(g,Vector3(0,0,.17*r*r-.05),r,.04,dark if j==2 else white,20,Vector3.BACK)
	for j in 4:
		var lo=radius*j/4.
		var hi=radius*(j+1)/4.
		for i in 16:
			if j==3 and i in [10,11,12] or j==2 and i==11:continue
			var a=i*TAU/16.
			var b=(i+1)*TAU/16.
			var p=[]
			for v in [[lo,a],[hi,a],[hi,b],[lo,b]]:p.append(g.frame*Vector3(v[0]*cos(v[1]),v[0]*sin(v[1]),.04+.17*v[0]*v[0]))
			var c=Color([white,"a3a290","9b9a89"][(i*3+j)%3])
			if (i*5+j*3)%17==0:c=Color(K.RUST)
			g.tri(p[0],p[2],p[1],c)
			g.tri(p[0],p[3],p[2],c)
			g.tri(p[0],p[1],p[2],c.darkened(.45))
			g.tri(p[0],p[2],p[3],c.darkened(.45))
	for i in 3:
		var a=i*TAU/3.+.5
		g.rod(Vector3(1.75*cos(a),1.75*sin(a),.55),Vector3(.1*cos(a),.1*sin(a),1.75),.035,dark,1.,5)
	g.rod(Vector3(0,0,1.55),Vector3(0,0,1.95),.15,"a7402d",.7,9)
	g.rod(Vector3(0,0,0),Vector3(0,0,1.55),.05,dark)
	g.box(Vector3(0,-.2,-.35),Vector3(.9,.72,.45),paint)
	g.frame=old
	# Fallen panels, cable run, generator cart with an exhaust stain.
	for i in 3:g.solid(Vector3(-2.2+.75*i,.06,1.95+.24*sin(i*2.)),Vector3(.75,.05,.55),"a3a290",.7,Vector3(.08,.7*i+.3,.05),4)
	K.tube(g,[Vector3(1.9,.8,.9),Vector3(2.3,.05,1.4),Vector3(1.4,.04,1.9),Vector3(.4,.04,1.55),Vector3(-.3,.04,2.)],.045,K.RUBBER,5)
	g.box(Vector3(-3.4,.62,-.5),Vector3(1.05,.8,.8),K.WARN)
	g.box(Vector3(-3.4,1.05,-.5),Vector3(1.12,.07,.87),dark)
	for i in 5:g.box(Vector3(-3.6+.1*i,.65,-.09),Vector3(.05,.42,.02),dark)
	for s in [-1,1]:g.rod(Vector3(-3.4+.4*s,.2,-.12),Vector3(-3.4+.4*s,.2,-.02),.2,K.RUBBER,1.,9)
	g.rod(Vector3(-3.1,1.05,-.65),Vector3(-3.1,1.45,-.65),.05,K.RUST)
	K.tube(g,[Vector3(-2.9,.5,-.4),Vector3(-2.7,.05,.1),Vector3(-2.3,.7,.3)],.04,K.RUBBER,5)
