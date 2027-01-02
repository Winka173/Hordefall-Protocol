extends RefCounted
# Models of the tide Alphas (40, 41) and the iron Alphas (42, 43). Each has its
# own body on the shared skeleton. The two sockets are the weak points.
const Breed=preload("res://old/breed_rig.gd")
const Geo=preload("res://old/geometry.gd")
const FLESH=Geo.Paint.BODY+Geo.Paint.MUTATION
const CLOTH=Geo.Paint.BURLAP
const STEEL=Geo.Paint.MACHINE
const SLICK=Geo.Paint.BODY+Geo.Paint.GROWTH
const SIZE=[2.02,2.,2.02,1.94]
const IRON="474d50"
const DARK="202427"
const RUST="84452a"
const BONE="d2c6a3"

const Horror=preload("res://old/horror_rig.gd")
static func dress(z,id):
	if id>43:return Horror.titan(z,id)
	for n in z.torso.get_children():
		if str(n.get_meta("salvage",["",""])[1]).begins_with("7boss"):n.visible=false
	z.torso.scale=Vector3.ONE
	z.head.scale=Vector3.ONE
	z.scale=Vector3.ONE*SIZE[id-40]
	[harbormaster,leviathan,ironclad,overseer][id-40].call(z)

static func socket(z,id,side,at,paint,fn):
	var n=Breed.add(z,z.torso,"socket%d/%d"%[id,side],paint,fn)
	n.position=at
	z.sockets.append(n)
	return n

static func chain(g,from,to,n,r,col="6d6257"):
	for j in n:
		var p=from.lerp(to,(j+.5)/n)
		g.solid(p,Vector3(r*2.1,from.distance_to(to)/n*1.25,r*.8),Color(col).darkened(.13*(j%2)),.9,Vector3(0,PI*.5*(j%2),0),6)

static func tentacle(g,root,way,length,r,col,seed,steps=6):
	var p=root
	var dir=way.normalized()
	for j in steps:
		var next=p+dir*length/steps
		g.rod(p,next,r*(1.-float(j)/steps),Color(col).lightened(.035*(j%2)),1.-1./maxf(1.2,steps-j),7)
		if j<steps-1:g.solid(next+Vector3(0,-.4,.6).normalized()*r*(1.-float(j)/steps)*.8,Vector3.ONE*r*.7*(1.-float(j)/steps),"d8c3ae",.6,Vector3(.7,0,0),6)
		p=next
		dir=(dir+Vector3(sin(seed+j*1.7)*.34,-.1+.24*cos(seed*2.+j),cos(seed+j*1.3)*.3)).normalized()

static func anchor(g):
	# Shank runs down from the wrist. Stock across, two flukes below.
	g.rod(Vector3.ZERO,Vector3(0,-.88,0),.062,RUST,1.25,8)
	g.rod(Vector3(-.3,-.13,0),Vector3(.3,-.13,0),.042,"6a4a37",1.,8)
	for s in [-1,1]:g.solid(Vector3(.3*s,-.13,0),Vector3.ONE*.11,"6a4a37",.8)
	g.solid(Vector3(0,-.9,0),Vector3(.2,.2,.19),"6d3a24",.7)
	for s in [-1,1]:
		var last=Vector3(0,-.93,0)
		for j in 5:
			var a=(j+1)*.27
			var next=Vector3(sin(a)*.5*s,-.95+(1.-cos(a))*.52,0)
			g.rod(last,next,.085-.008*j,"7d422a" if j%2 else RUST,.94,8)
			last=next
		g.solid(last+Vector3(-.03*s,.07,0),Vector3(.27,.3,.1),"8e5637",.1,Vector3(0,0,.35*s),4)
	Breed.barnacles(g,Vector3(0,-.6,.06),.1,9)
	Breed.weeds(g,Vector3(0,-.13,.05),.5,7,.3)

static func harbormaster(z):
	var coat="866a31"
	var skin="7d9490"
	Breed.put(z,z.torso,"mantle40/torso",CLOTH,func(g):
		g.loft([[-.2,.72,.62,0],[-.05,.68,.58,0],[.12,.78,.64,.02],[.34,.86,.68,.03],[.52,.92,.62,-.02],[.68,.78,.52,-.06],[.8,.44,.38,-.04]],coat,12)
		# Split oilskin over a drowned belly.
		g.loft([[-.04,.3,.16,.24],[.14,.42,.2,.27],[.32,.4,.18,.27],[.46,.26,.12,.24]],"90a59b",9)
		for j in 4:g.rod(Vector3(-.17,.02+j*.12,.36),Vector3(.17,.05+j*.12,.36),.017,"4f3a2a",.9,5)
		for s in [-1,1]:
			g.box(Vector3(.22*s,.22,.31),Vector3(.075,.62,.05),"6f5724",Vector3(-.03,0,.07*s))
			g.solid(Vector3(.36*s,.62,-.02),Vector3(.42,.3,.5),coat,.68,Vector3(0,0,-.2*s))
			g.solid(Vector3(.36*s,.76,-.04),Vector3(.32,.08,.4),"7d6226",.8,Vector3(0,0,-.25*s))
		for j in 9:
			var a=j*TAU/9.
			g.solid(Vector3(.35*cos(a),-.27,.3*sin(a)),Vector3(.23,.32,.07),Color(coat).darkened(.1*(j%3)),.8,Vector3(.16*sin(a),PI*.5-a,-.16*cos(a)),5)
		g.solid(Vector3(0,.02,0),Vector3(.8,.09,.68),"3a2c1f")
		Breed.weeds(g,Vector3(0,.02,.34),.7,11,.4)
		Breed.weeds(g,Vector3(0,.72,-.32),.7,10,.55)
		Breed.barnacles(g,Vector3(-.4,.7,.16),.13,14,Vector3(-.3,.6,.7).normalized()))
	Breed.add(z,z.torso,"mantle40/tackle",STEEL,func(g):
		chain(g,Vector3(-.42,.72,.2),Vector3(.3,.04,.36),13,.05)
		chain(g,Vector3(-.42,.72,.2),Vector3(-.3,.1,-.34),11,.05)
		# Cargo net with floats across the back.
		for j in 5:g.rod(Vector3(-.36+.18*j,.68,-.31),Vector3(-.28+.14*j,-.06,-.36),.017,"8f7a50",1.,4)
		for j in 5:g.rod(Vector3(-.37,.08+.13*j,-.345),Vector3(.37,.1+.13*j,-.345),.017,"8f7a50",1.,4)
		for v in [Vector3(-.2,.2,-.4),Vector3(.08,.44,-.41),Vector3(.24,.12,-.4)]:
			g.solid(v,Vector3(.17,.17,.17),"c05a2c",.75)
			g.solid(v,Vector3(.185,.05,.185),"d9d3bf")
		# Two mooring posts carry the lamps.
		for s in [-1,1]:
			g.rod(Vector3(.33*s,.6,-.2),Vector3(.45*s,1.06,-.27),.06,"4c3a2c",.85,8)
			g.rod(Vector3(.45*s,1.06,-.27),Vector3(.62*s,1.1,-.2),.03,IRON,1.,6)
			for y in [.3,.6]:g.rod(Vector3(.33*s,.6,-.2).lerp(Vector3(.45*s,1.06,-.27),y),Vector3(.33*s,.6,-.2).lerp(Vector3(.45*s,1.06,-.27),y+.1),.07,"8f7a50",1.,8))
	Breed.put(z,z.head,"mantle40/head",CLOTH,func(g):
		g.loft([[-.15,.3,.3,.06],[-.04,.36,.36,.04],[.09,.36,.37,.01],[.2,.28,.3,-.02]],skin,10)
		g.solid(Vector3(0,-.01,.2),Vector3(.1,.13,.12),"8ba39b",.6)
		for s in [-1,1]:
			g.solid(Vector3(.095*s,.065,.175),Vector3(.12,.085,.06),"15201f",.8)
			g.solid(Vector3(.095*s,.062,.2),Vector3(.062,.05,.03),"ffe08a",.8)
			g.solid(Vector3(.09*s,.115,.2),Vector3(.15,.04,.07),"5f7672",.7,Vector3(0,0,-.25*s))
		# Beard of arms.
		for j in 9:
			var x=(j-4)*.055
			tentacle(g,Vector3(x,-.1-.03*absf(cos(j*1.)),.2-.02*absf(j-4)),Vector3(x*1.7,-1.,.32),.42+.09*(j%3),.042,"5f7f7a" if j%2 else "708d84",j*1.9,6)
		# Sou'wester with a torn brim.
		g.loft([[.1,.46,.48,-.02],[.24,.42,.44,-.03],[.34,.24,.28,-.05]],"b38c3a",10)
		for j in 10:
			var a=j*TAU/10.
			if j==2:continue
			var far=.36+.16*maxf(0.,-sin(a))
			g.solid(Vector3(far*.78*cos(a),.12-.035*absf(cos(a))-.05*maxf(0.,-sin(a)),far*.8*sin(a)-.02),Vector3(.27,.035,.25),Color("a07c30").darkened(.08*(j%2)),.9,Vector3(.24*sin(a),-a+PI*.5,.0),6))
	var cage=func(g,light):
		g.solid(Vector3(0,.02,0),Vector3(.21,.27,.21),light,.85,Vector3.ZERO,8)
		g.solid(Vector3(0,.02,0),Vector3(.12,.2,.12),"fff6d8",.8,Vector3.ZERO,8)
		for j in 6:
			var a=j*TAU/6.
			g.rod(Vector3(.14*cos(a),-.14,.14*sin(a)),Vector3(.13*cos(a),.18,.13*sin(a)),.017,IRON,1.,5)
		for y in [-.15,.03,.17]:g.solid(Vector3(0,y,0),Vector3(.31,.035,.31),"3b4144",.95,Vector3.ZERO,10)
		g.solid(Vector3(0,.25,0),Vector3(.25,.12,.25),RUST,.25,Vector3.ZERO,8)
		g.rod(Vector3(0,.3,0),Vector3(0,.38,0),.02,IRON)
	socket(z,40,-1,Vector3(-.64,.93,-.18),STEEL,func(g):cage.call(g,"ff6b4a"))
	socket(z,40,1,Vector3(.64,.93,-.18),STEEL,func(g):cage.call(g,"7ff0a0"))
	Breed.put(z,z.arms[0],"mantle40/claw",CLOTH,func(g):
		g.loft([[-.34,.25,.27,0],[-.16,.32,.34,0],[.08,.34,.36,-.02],[.16,.18,.2,-.02]],coat,9)
		g.solid(Vector3(0,-.33,0),Vector3(.32,.09,.34),"6f5724",.9)
		g.rod(Vector3(0,-.32,0),Vector3(.02,-.58,.12),.12,"a55a45",1.15,9)
		g.solid(Vector3(.03,-.74,.2),Vector3(.4,.36,.32),"b4573d",.82,Vector3(.35,0,0))
		for j in 6:g.solid(Vector3(-.12+.06*j,-.66-.05*(j%2),.36),Vector3(.05,.05,.06),"d79a7c",.3,Vector3(.8,0,0),5)
		for s in [-1,1]:
			var last=Vector3(.03+.12*s,-.86,.27)
			for j in 4:
				var next=last+Vector3((.075-.055*j)*s,-.125,.075)
				g.rod(last,next,.095-.02*j,"b4573d" if j<2 else "5f2f28",.8,7)
				g.solid(next+Vector3(-.05*s,.02,0),Vector3(.05,.06,.06),"e5cfae",.4)
				last=next
			g.rod(last,last+Vector3(-.09*s,-.1,.05),.036,"3b2422",.05,6))
	Breed.put(z,z.arms[1],"mantle40/arm",CLOTH,func(g):
		g.loft([[-.34,.25,.27,0],[-.16,.32,.34,0],[.08,.34,.36,-.02],[.16,.18,.2,-.02]],coat,9)
		g.solid(Vector3(0,-.33,0),Vector3(.32,.09,.34),"6f5724",.9)
		g.rod(Vector3(0,-.32,0),Vector3(-.02,-.62,.13),.125,skin,1.05,9)
		for j in 15:
			var a=j*1.15
			g.solid(Vector3(.15*cos(a),-.36-.022*j,.02+.009*j+.15*sin(a)),Vector3(.085,.055,.1),"6d6257" if j%2 else "57493e",.85,Vector3(.3,-a,.4),6)
		g.solid(Vector3(-.03,-.7,.17),Vector3(.24,.23,.22),"6f8883",.9))
	var hook=Breed.add(z,z.arms[1],"mantle40/anchor",STEEL,anchor)
	hook.position=Vector3(-.03,-.74,.2)
	hook.rotation=Vector3(-.35,.25,0)
	z.limbs.append(hook)
	for i in 2:Breed.leg(z,i,"mantle40/","42463f","2c2d29",1.42)

static func leviathan(z):
	var skin="4c716f"
	var pale="b9bd9d"
	for i in 2:z.thighs[i].visible=false
	Breed.put(z,z.torso,"mantle41/torso",SLICK,func(g):
		g.loft([[-.5,.7,.66,-.16],[-.3,.68,.64,-.08],[-.05,.62,.58,.02],[.2,.64,.56,.06],[.45,.74,.56,.03],[.66,.66,.5,-.03],[.84,.44,.42,-.03]],skin,13)
		for j in 8:g.solid(Vector3(0,-.38+j*.135,.23-.0*j+.055*sin(j*.55)),Vector3(.44-.018*absf(j-4),.115,.15),Color(pale).darkened(.06*(j%2)),.9,Vector3(.12,0,0))
		for s in [-1,1]:
			g.solid(Vector3(.33*s,.56,-.02),Vector3(.34,.34,.42),skin,.7)
			for j in 4:g.solid(Vector3((.31-.015*j)*s,.4-.11*j,.17),Vector3(.03,.05,.16),"7d2f36",.8,Vector3(.2,.5*s,0))
			for j in 7:g.solid(Vector3(.27*s,-.3+.14*j,-.17),Vector3(.12,.15,.1),Color("5f8781").darkened(.08*(j%3)),.5,Vector3(-.4,.6*s,0),5)
		# Torn sail.
		for j in 10:
			var y=-.42+j*.13
			var h=.2+.36*sin((j+1.)*.29)
			var root=Vector3(0,y,-.27)
			var tip=root+Vector3(.03*(j%2*2-1),.05,-h)
			g.rod(root,tip,.03,BONE,.16,6)
			if j<9 and j!=5:
				var root2=Vector3(0,y+.13,-.27)
				var tip2=root2+Vector3(.03*((j+1)%2*2-1),.05,-(.2+.36*sin((j+2.)*.29))*(.7 if j%3==1 else .95))
				var hue=Color("35605f").lightened(.1*(j%2))
				g.tri(root,tip,tip2,hue)
				g.tri(root,tip2,root2,hue)
				g.tri(root,tip2,tip,hue)
				g.tri(root,root2,tip2,hue)
		Breed.barnacles(g,Vector3(.36,.66,.1),.13,14,Vector3(.5,.5,.7).normalized())
		Breed.barnacles(g,Vector3(-.26,-.1,.2),.12,12,Vector3(-.8,0,.6).normalized()))
	# A coil of tail carries the body instead of legs.
	z.limbs.append(Breed.add(z,z.pivot,"mantle41/coil",SLICK,func(g):
		var points=[]
		for j in 25:
			var a=.35+j*.36
			var r=.47+.012*j
			points.append(Vector3(r*cos(a),.45-.013*j,r*sin(a)-.12) if j<17 else Vector3(r*cos(a)+(j-16)*.05,.45-.013*j-.012*(j-16),r*sin(a)-.12-(j-16)*.07))
		for j in 24:
			var w=.255*(1.-pow(j/25.,2.4)*.86)
			g.rod(points[j]-Vector3.UP*(.0+.16*float(j)/24.),points[j+1]-Vector3.UP*(.16*float(j+1)/24.),w,Color(skin).darkened(.06*(j%2)),.98,10)
			if j%2==0:g.rod(points[j]+Vector3.UP*w*.7,points[j]+Vector3(cos(.35+j*.36)*.1,w+.13,sin(.35+j*.36)*.1),.045,BONE,.08,5)
		var end=points[24]-Vector3.UP*.16
		for s in [-1,1]:g.solid(end+Vector3(.13*s,.08,-.12),Vector3(.24,.42,.05),"35605f",.2,Vector3(-1.,.4*s,.5*s),6)))
	Breed.put(z,z.head,"mantle41/skull",FLESH,func(g):
		g.loft([[-.03,.5,.46,.03],[.08,.58,.56,.05],[.2,.48,.5,0],[.32,.24,.28,-.1]],skin,11)
		# Upper beak.
		g.solid(Vector3(0,.07,.36),Vector3(.46,.17,.42),"5f8781",.66)
		g.solid(Vector3(0,.02,.55),Vector3(.32,.12,.24),"6d948c",.6)
		g.solid(Vector3(0,-.02,.33),Vector3(.44,.05,.62),"5e2230",.95,Vector3.ZERO,9)
		Breed.fangs(g,Vector3(0,-.03,.3),.215,.35,15,.17,-1.)
		for s in [-1,1]:
			for k in 2:
				g.solid(Vector3((.21-.05*k)*s,.17+.05*k,.23+.1*k),Vector3(.1,.09,.08),"131d1d",.8)
				g.solid(Vector3((.222-.05*k)*s,.185+.05*k,.255+.1*k),Vector3(.055,.05,.045),"b8ffd8",.8)
			for j in 4:g.rod(Vector3(.24*s,.13,-.06),Vector3((.58-.03*j)*s,.4-.19*j,-.24-.03*j),.035,"82a69a",.08,5)
			for j in 3:
				var a=[Vector3(.24*s,.13,-.06),Vector3((.58-.03*j)*s*.92,(.4-.19*j)*.9,-.24-.03*j),Vector3((.55-.03*j)*s*.86,(.21-.19*j)*.9,-.27-.03*j)]
				g.tri(a[0],a[1],a[2],Color("35605f"))
				g.tri(a[0],a[2],a[1],Color("35605f")))
	z.limbs.append(Breed.add(z,z.head,"mantle41/jaw",FLESH,func(g):
		g.loft([[-.16,.3,.44,.2],[-.08,.46,.64,.22],[0,.5,.7,.22]],"5f8781",10)
		g.solid(Vector3(0,.005,.24),Vector3(.4,.05,.6),"7a2c3c",.95,Vector3.ZERO,9)
		g.solid(Vector3(0,.04,.3),Vector3(.15,.07,.42),"a94a55",.6)
		Breed.fangs(g,Vector3(0,0,.24),.2,.33,15,.19)
		for j in 5:tentacle(g,Vector3((j-2)*.08,-.14,.36-.03*absf(j-2)),Vector3((j-2)*.3,-1,.2),.3+.05*(j%2),.028,"82a69a",j*2.1,5)))
	z.limbs[1].position=Vector3(0,-.05,-.02)
	for i in 2:
		var s=i*2-1
		Breed.put(z,z.arms[i],"mantle41/arm%d"%i,FLESH,func(g):
			tentacle(g,Vector3.ZERO,Vector3(.75*s,-.8,.35),1.5,.17,skin,2.3 if s>0 else 5.1,9)
			tentacle(g,Vector3(0,-.12,-.05),Vector3(.95*s,-.35,-.1),1.15,.11,"5f8781",4.4 if s>0 else 1.2,8)
			for j in 3:g.rod(Vector3(.08*s,.06,-.08*j),Vector3(.26*s,.32-.05*j,-.14-.1*j),.05,BONE,.05,6))
	for s in [-1,1]:
		socket(z,41,s,Vector3(.34*s,.36,.2),SLICK,func(g):
			for j in 5:
				var a=j*1.26
				var p=Vector3(.06*s+.085*cos(a),.02+.12*sin(a),.03)
				g.solid(p,Vector3(.17,.18,.17),"86cfae",.6,Vector3(.3*sin(a),0,.3*cos(a)),7)
				g.solid(p+Vector3(.02*s,0,.075),Vector3(.085,.09,.08),"e3ffd6",.6)
			for j in 6:g.rod(Vector3(-.02*s,.0,0),Vector3(.17*s*cos(j),.24*sin(j*1.05),.02),.02,"2f5453",.5,5))

static func ironclad(z):
	var paint="626b4c"
	var skin="935645"
	Breed.put(z,z.torso,"mantle42/torso",FLESH,func(g):
		g.loft([[-.14,.62,.5,0],[.02,.7,.56,0],[.2,.62,.5,0],[.46,.86,.56,0],[.64,.84,.52,-.03],[.78,.5,.4,-.05]],skin,11)
		for s in [-1,1]:
			g.solid(Vector3(.42*s,.6,-.02),Vector3(.38,.4,.46),Color(skin).darkened(.1),.75)
			for j in 4:g.rod(Vector3(.32*s,.12+.05*j,.12),Vector3(.12*s,.02+.05*j,.27),.03,"b36e57",.7,5)
		for j in 5:g.solid(Vector3(-.14+.07*j,.0+.02*(j%2),.26),Vector3(.09,.2,.06),"76301f",.7))
	Breed.add(z,z.torso,"mantle42/hull",STEEL,func(g):
		# Glacis of a carrier bolted over the chest.
		Breed.plate(g,Vector3(0,.48,.32),Vector3(.86,.44,.11),Vector3(-.42,0,0),paint)
		Breed.plate(g,Vector3(0,.17,.36),Vector3(.72,.27,.1),Vector3(.24,0,0),"57603f")
		for s in [-1,1]:
			g.rod(Vector3(.3*s,.42,.36),Vector3(.3*s,.4,.46),.075,IRON,1.,10)
			g.rod(Vector3(.3*s,.4,.46),Vector3(.3*s,.399,.468),.06,"ffe9b0",1.,10)
			# Track links hang over both shoulders.
			for j in 9:
				var a=-1.05+j*.31
				g.solid(Vector3(.45*s,.62+.29*cos(a),.31*sin(a)),Vector3(.32,.05,.115),"34383a" if j%2 else "43484a",.95,Vector3(a,0,0))
				g.solid(Vector3(.45*s,.655+.29*cos(a),.33*sin(a)),Vector3(.2,.045,.045),"6d7370",.8,Vector3(a,0,0))
			g.rod(Vector3(.28*s,.6,0),Vector3(.63*s,.6,0),.19,"3a3f41",1.,12)
			g.rod(Vector3(.63*s,.6,0),Vector3(.645*s,.6,0),.12,"8a8f88",.9,10)
			for j in 6:g.solid(Vector3(.65*s,.6+.08*sin(j*1.05),.08*cos(j*1.05)),Vector3.ONE*.032,"262a2c",.8)
		g.solid(Vector3(0,.4,-.35),Vector3(.62,.62,.22),"505845",.9)
		for j in 6:g.box(Vector3(0,.2+j*.075,-.47),Vector3(.38,.034,.03),DARK,Vector3(.4,0,0))
		g.box(Vector3(-.24,.68,-.475),Vector3(.12,.09,.05),"a0502c")
		for s in [-1,1]:g.solid(Vector3(.24*s,.0,-.38),Vector3(.2,.24,.17),"6d6a48",.92)
		g.rod(Vector3(.33,.66,-.4),Vector3(.38,1.44,-.52),.012,DARK,.5,4))
	Breed.put(z,z.head,"mantle42/turret",STEEL,func(g):
		g.solid(Vector3(0,-.02,0),Vector3(.52,.13,.5),"3a3f41",.95,Vector3.ZERO,12)
		g.loft([[.02,.56,.56,0],[.12,.58,.6,.01],[.25,.44,.44,-.03],[.3,.3,.28,-.05]],paint,9)
		g.box(Vector3(0,.12,.3),Vector3(.32,.07,.04),"101213")
		for s in [-1,1]:g.solid(Vector3(.075*s,.12,.318),Vector3(.075,.035,.018),"ff7a30",.8)
		# The jaw it was welded over still moves.
		g.solid(Vector3(0,-.02,.27),Vector3(.28,.12,.1),"8d4a3a",.8)
		Breed.fangs(g,Vector3(0,.0,.24),.11,.09,8,.07,-1.)
		g.solid(Vector3(-.09,.33,-.05),Vector3(.23,.06,.23),"4c5439",.9,Vector3.ZERO,10)
		g.rod(Vector3(-.2,.33,-.05),Vector3(-.2,.45,-.12),.02,IRON)
		for j in 4:g.solid(Vector3(.29*cos(2.5+j*.4),.14,.29*sin(2.5+j*.4)-.0),Vector3(.09,.16,.05),"57603f",.9,Vector3(0,-(2.5+j*.4)+PI*.5,0))
		for s in [-1,1]:Breed.bolts(g,[Vector3(.25*s,.14,.13),Vector3(.25*s,.14,-.02),Vector3(.17*s,.24,.12)],.024))
	var gun=Breed.add(z,z.torso,"mantle42/cannon",STEEL,func(g):
		g.solid(Vector3(0,0,-.05),Vector3(.25,.24,.42),"4c5439",.9)
		g.rod(Vector3(0,.0,.1),Vector3(0,.0,.42),.095,IRON,.92,11)
		g.rod(Vector3(0,.0,.42),Vector3(0,.0,.98),.064,paint,1.,11)
		g.rod(Vector3(0,.0,.62),Vector3(0,.0,.74),.082,"3a3f41",1.,11)
		g.rod(Vector3(0,.0,.98),Vector3(0,.0,1.14),.095,"2d3134",1.,11)
		g.rod(Vector3(0,.0,1.14),Vector3(0,.0,1.147),.06,"0d0e0f",1.,11)
		for s in [-1,1]:
			g.box(Vector3(.09*s,0,1.06),Vector3(.02,.07,.08),"0d0e0f")
			g.rod(Vector3(.1*s,-.08,-.1),Vector3(.09*s,-.06,.34),.028,"8a8f88",1.,7)
		for j in 4:g.rod(Vector3(-.15-.05*j,-.02-.03*j*j*.4,-.1),Vector3(-.15-.05*j,-.02-.03*j*j*.4,.06),.028,"b48b3b",.8,7))
	gun.position=Vector3(.34,.98,-.02)
	z.limbs.append(gun)
	for s in [-1,1]:
		var at=Vector3(.26*s,.62,-.55)
		socket(z,42,s,at,STEEL,func(g):
			g.solid(Vector3.ZERO,Vector3(.25,.42,.24),"6e3f2a",.92)
			for j in 5:g.box(Vector3(0,-.15+.075*j,-.125),Vector3(.2,.03,.02),"ffb04a" if j%2 else "ff7a30")
			for y in [-.19,.18]:g.solid(Vector3(0,y,0),Vector3(.28,.045,.27),DARK)
			g.rod(Vector3(.03*s,.2,0),Vector3(.07*s,.5,-.05),.07,"5a4a40",.95,9)
			g.rod(Vector3(.07*s,.5,-.05),Vector3(.13*s,.62,-.12),.075,DARK,1.15,9)
			g.rod(Vector3(.03*s,.31,-.01),Vector3(.04*s,.35,-.02),.083,"a0502c",1.,9))
	Breed.put(z,z.arms[0],"mantle42/blade",STEEL,func(g):
		g.loft([[-.34,.24,.26,0],[-.12,.34,.36,0],[.1,.32,.33,-.02]],skin,9)
		g.rod(Vector3(0,-.28,0),Vector3(.02,-.62,.14),.125,IRON,1.,9)
		g.rod(Vector3(-.1,-.2,-.06),Vector3(-.06,-.56,.05),.045,"a9aca3",1.,8)
		# Dozer blade carried like a shield.
		for j in 5:
			var a=(j-2)*.3
			var y=-.7+.19*(j-2)
			g.solid(Vector3(-.05,y,.4-.13*cos(a)*0.-.05*absf(j-2)),Vector3(.78,.2,.075),Color("b0852f").darkened(.07*(j%2)),.98,Vector3(a*.6,0,0),4)
		for j in 6:g.box(Vector3(-.37+.128*j,-1.1,.33),Vector3(.09,.12,.06),"8a8f88",Vector3(.35,0,0))
		for x in [-.3,.2]:g.box(Vector3(x,-.7,.31),Vector3(.06,.74,.09),"5d4a22")
		for j in 4:g.box(Vector3(-.32+.18*j,-.52,.445),Vector3(.075,.2,.012),"2c2b26",Vector3(0,0,.6)))
	Breed.put(z,z.arms[1],"mantle42/claw",STEEL,func(g):
		g.loft([[-.34,.24,.26,0],[-.12,.34,.36,0],[.1,.32,.33,-.02]],skin,9)
		g.rod(Vector3(0,-.28,0),Vector3(-.02,-.66,.15),.12,IRON,1.12,9)
		g.rod(Vector3(.1,-.2,-.06),Vector3(.06,-.6,.05),.045,"a9aca3",1.,8)
		g.solid(Vector3(-.03,-.75,.19),Vector3(.3,.22,.28),paint,.9,Vector3(.35,0,0))
		for j in 3:
			var a=j*TAU/3.+.5
			var root=Vector3(-.03+.12*cos(a),-.86,.23+.12*sin(a))
			var bend=root+Vector3(.12*cos(a),-.17,.05+.1*sin(a))
			g.rod(root,bend,.055,"8a8f88",.9,7)
			g.rod(bend,bend+Vector3(-.13*cos(a),-.2,.08-.1*sin(a)),.055,"5d6362",.08,6))
	for i in 2:
		Breed.leg(z,i,"mantle42/","3e4231","26282a",1.5)
		Breed.add(z,z.calves[i],"mantle42/greave",STEEL,func(g):
			Breed.plate(g,Vector3(0,-.2,.13),Vector3(.3,.32,.07),Vector3(-.05,0,0),paint)
			g.solid(Vector3(0,.0,.13),Vector3(.24,.16,.11),"3a3f41",.8)
			g.solid(Vector3(0,-.47,.08),Vector3(.36,.09,.46),"3a3f41",.9))

static func overseer(z):
	var shell="a5a08f"
	var trim="c8632b"
	var cloth="34393d"
	Breed.put(z,z.torso,"mantle43/torso",CLOTH,func(g):
		g.loft([[-.12,.4,.34,0],[.02,.44,.38,0],[.18,.36,.31,.01],[.36,.5,.38,.01],[.56,.62,.4,-.02],[.7,.46,.34,-.04],[.8,.24,.24,-.03]],cloth,11)
		# Open ribs around the reactor.
		for s in [-1,1]:
			for j in 5:
				g.rod(Vector3(.24*s,.26+.07*j,-.02),Vector3(.19*s,.23+.07*j,.19),.022,BONE,1.,5)
				g.rod(Vector3(.19*s,.23+.07*j,.19),Vector3(.07*s,.21+.07*j,.23),.021,BONE,.5,5)
		for j in 7:
			var a=2.1+j*.68*.62
			var top=Vector3(.26*cos(a+1.2),.02,.2*sin(a+1.2)-.06)
			g.rod(top,top+Vector3(.05*cos(a+1.2),-.62-.06*(j%3),-.05),.036,"2b2f33" if j%2 else "8f3f24",.7,5))
	Breed.add(z,z.torso,"mantle43/armor",STEEL,func(g):
		g.solid(Vector3(0,.37,.16),Vector3(.19,.3,.1),"9ff5ff",.7)
		g.solid(Vector3(0,.37,.19),Vector3(.1,.2,.07),"f2ffff",.6)
		for y in [.2,.54]:g.solid(Vector3(0,y,.17),Vector3(.26,.05,.13),IRON)
		for s in [-1,1]:
			g.solid(Vector3(.36*s,.64,-.01),Vector3(.36,.2,.4),shell,.72,Vector3(0,0,-.3*s))
			g.solid(Vector3(.4*s,.72,-.01),Vector3(.25,.06,.34),trim,.8,Vector3(0,0,-.38*s))
			g.solid(Vector3(.2*s,.6,.17),Vector3(.2,.17,.07),shell,.8,Vector3(-.2,.2*s,.3*s))
			g.solid(Vector3(.2*s,.06,.13),Vector3(.17,.25,.09),shell,.8,Vector3(.1,.35*s,0))
			g.box(Vector3(.2*s,.06,.183),Vector3(.09,.03,.012),trim,Vector3(.1,.35*s,0))
			# Booms to the lift fans.
			g.rod(Vector3(.12*s,.6,-.26),Vector3(.56*s,.86,-.42),.05,IRON,.9,8)
			g.rod(Vector3(.12*s,.42,-.26),Vector3(.5*s,.78,-.44),.028,"8a8f88",1.,7)
			Breed.hose(g,[Vector3(.1*s,.3,-.3),Vector3(.3*s,.36,-.46),Vector3(.52*s,.6,-.5),Vector3(.56*s,.8,-.44)],.024,"8f3f24")
		g.solid(Vector3(0,.44,-.28),Vector3(.34,.52,.18),shell,.84)
		g.box(Vector3(0,.5,-.38),Vector3(.18,.2,.02),DARK)
		for j in 3:g.box(Vector3(0,.44+.06*j,-.393),Vector3(.14,.02,.012),"ff8a45")
		# Quiver of ground rods.
		for j in 4:
			var x=-.15+.1*j
			g.rod(Vector3(x,.2,-.42),Vector3(x*1.7,1.16,-.6),.026,"8a8f88",1.,7)
			g.solid(Vector3(x*1.7,1.18,-.603),Vector3(.085,.1,.085),"b9683a",.8,Vector3(-.18,0,0),8)
			g.solid(Vector3(x*1.7,1.25,-.61),Vector3(.05,.06,.05),"b9f6ff",.5,Vector3.ZERO,7)
		for j in 9:
			var a=j*TAU/9.
			g.solid(Vector3(.23*cos(a),.79,.2*sin(a)-.03),Vector3(.16,.13,.06),shell,.9,Vector3(.4*sin(a),PI*.5-a,-.4*cos(a)),5))
	Breed.put(z,z.head,"mantle43/visor",STEEL,func(g):
		g.loft([[-.18,.17,.2,.06],[-.08,.27,.3,.04],[.06,.32,.36,0],[.19,.27,.31,-.04],[.27,.12,.16,-.07]],shell,10)
		g.solid(Vector3(0,.03,.17),Vector3(.27,.2,.09),DARK,.9)
		for v in [[-.07,.07,.05],[.07,.07,.05],[0,-.0,.036],[-.075,-.02,.022],[.075,-.02,.022]]:
			g.rod(Vector3(v[0],v[1],.2),Vector3(v[0],v[1],.235),v[2],IRON,.95,9)
			g.rod(Vector3(v[0],v[1],.235),Vector3(v[0],v[1],.24),v[2]*.72,"ff9a4a",1.,9)
		g.solid(Vector3(0,-.13,.15),Vector3(.13,.08,.07),"6b3a33",.8)
		Breed.fangs(g,Vector3(0,-.1,.13),.05,.06,6,.05,-1.)
		g.box(Vector3(0,.2,.09),Vector3(.05,.05,.2),trim,Vector3(.35,0,0))
		for j in 5:
			var x=(j-2)*.09
			g.rod(Vector3(x,.2,-.08),Vector3(x*2.3,.52-.05*absf(j-2),-.17),.017,"8a8f88",.6,6)
			g.solid(Vector3(x*2.3,.53-.05*absf(j-2),-.172),Vector3.ONE*.05,"9ff5ff",.6))
	for s in [-1,1]:
		var fan=socket(z,43,s,Vector3(.64*s,.88,-.44),STEEL,func(g):
			# A tilted duct with blades inside.
			for j in 14:
				var a=j*TAU/14.
				var b=(j+1)*TAU/14.
				g.solid(Vector3(.27*cos(a),0,.27*sin(a)),Vector3(.135,.17,.05),shell if j%7 else trim,.96,Vector3(0,PI*.5-a,0),4)
			for j in 5:
				var a=j*TAU/5.
				g.box(Vector3(.12*cos(a),.0,.12*sin(a)),Vector3(.24,.02,.085),"4a5054",Vector3(.45,-a,0))
			g.solid(Vector3(0,.02,0),Vector3(.13,.17,.13),"ff8a45",.6,Vector3.ZERO,9)
			g.solid(Vector3(0,-.09,0),Vector3(.46,.03,.05),IRON)
			g.solid(Vector3(0,-.09,0),Vector3(.05,.03,.46),IRON)
			g.solid(Vector3(.3*s,.06,-.02),Vector3(.16,.07,.3),shell,.4,Vector3(0,0,.35*s),4))
		fan.rotation=Vector3(.25,0,-.28*s)
	for i in 2:
		var s=i*2-1
		Breed.put(z,z.arms[i],"mantle43/arm%d"%i,STEEL,func(g):
			g.loft([[-.36,.13,.14,0],[-.16,.17,.18,0],[.05,.17,.18,-.015]],cloth,8)
			g.solid(Vector3(.05*s,-.18,0),Vector3(.12,.25,.2),shell,.85)
			g.solid(Vector3(0,-.38,0),Vector3(.15,.12,.16),IRON,.85)
			g.rod(Vector3(0,-.38,0),Vector3(-.03*s,-.82,.2),.06,"8a8f88",.85,8)
			g.solid(Vector3(.03*s,-.58,.1),Vector3(.13,.3,.14),shell,.75,Vector3(.42,0,0))
			for j in 4:g.rod(Vector3(-.01*s,-.66-.035*j,.14+.016*j),Vector3(-.01*s,-.675-.035*j,.146+.016*j),.082,"b9683a",1.,9)
			g.solid(Vector3(-.03*s,-.86,.22),Vector3(.13,.12,.13),IRON,.85)
			for j in 3:
				var a=j*TAU/3.+.4
				var root=Vector3(-.03*s+.05*cos(a),-.9,.24+.05*sin(a))
				var bend=root+Vector3(.09*cos(a),-.13,.04+.07*sin(a))
				g.rod(root,bend,.024,"c9c6b4",.9,6)
				g.rod(bend,bend+Vector3(-.05*cos(a),-.22,.07-.03*sin(a)),.024,"c9c6b4",.1,6)
			g.solid(Vector3(-.03*s,-.99,.27),Vector3.ONE*.06,"b9f6ff",.7))
		Breed.leg(z,i,"mantle43/",cloth,"8a8579",1.06)
		Breed.add(z,z.calves[i],"mantle43/greave",STEEL,func(g):
			g.solid(Vector3(0,-.16,.1),Vector3(.19,.34,.08),shell,.8,Vector3(-.08,0,0))
			g.box(Vector3(0,-.1,.145),Vector3(.1,.03,.02),trim)
			g.solid(Vector3(0,.02,.12),Vector3(.18,.13,.1),shell,.6))

# Extra movement on top of alpha.gd pose(). t runs from 0 to 1 through a cast.
static func pose(z,t=0.,cast=""):
	var id=z.get_meta("boss")
	if id>43:return Horror.blow(z,t,cast)
	var a=z.clock*.5+z.breath*.6
	var draw=smoothstep(0.,.55,t)*(1.-smoothstep(.68,.9,t))
	var go=smoothstep(.62,.76,t)*(1.-smoothstep(.94,1.,t))
	match id:
		40:
			z.torso.rotation.x=.2+.03*sin(a)
			z.arms[0].rotation=Vector3(-.5+.08*sin(a),0,-.2)
			z.arms[1].rotation=Vector3(-.3-.06*sin(a),0,.16)
			if cast in ["anchor","tide"]:
				z.torso.rotation.y+=.7*draw-.75*go
				z.torso.rotation.x+=.3*go-.25*draw
				z.arms[1].rotation.x=-.3-2.3*draw-1.35*go
				if cast=="tide":z.arms[0].rotation.x=-.5-1.9*draw-.9*go
			z.limbs[0].visible=cast!="anchor" or t<.65
		41:
			z.torso.rotation.x=.1+.07*sin(a)-.42*draw+.62*go*float(cast=="maw")
			z.torso.rotation.z+=.07*sin(a*.7)
			z.torso.position.y+=.12*draw
			z.head.rotation.x=.04-.35*draw
			z.limbs[0].rotation.y=.09*sin(a*.6)
			z.limbs[1].rotation.x=.24+.1*sin(a*1.3)+.75*maxf(draw,go)
			for i in 2:
				var s=i*2-1
				z.arms[i].rotation=Vector3(-.3+.16*sin(a+i*2.)-.7*draw,.1*sin(a*.8+i),s*(.12+.12*sin(a*1.1+i)+.5*draw))
		42:
			z.torso.rotation.x=.12+.02*sin(a)
			z.arms[0].rotation=Vector3(-.72+.04*sin(a),.38,-.05)
			z.arms[1].rotation=Vector3(-.4+.08*sin(a),0,.2)
			z.limbs[0].position.z=-.02-.24*go
			z.limbs[0].rotation.x=.06-.42*draw*float(cast=="barrage")
			if cast=="flak":z.torso.rotation.x+=.12*draw-.2*go
		43:
			z.torso.rotation.x=.08+.03*sin(a)
			for i in 2:
				var s=i*2-1
				z.arms[i].rotation=Vector3(-.35+.1*sin(a+i*2.)-1.7*maxf(draw,go)*float(cast=="pylon"),0,s*(.14+.3*draw))
				z.sockets[i].rotation=Vector3(.25-.5*draw,z.sockets[i].rotation.y+.5,-.28*s)
			if cast=="skyfall":
				# It leaves the picture and drops out of the sky.
				z.pivot.position.y=6.4*smoothstep(.12,.5,t)*(1.-smoothstep(.72,1.,t))
				for i in 2:
					z.thighs[i].rotation.x-=.5*float(t<1.)
					z.calves[i].rotation.x+=.8*float(t<1.)
