extends RefCounted
# Everything found, bought or grown during a run, drawn where it is worn.
const T=preload("res://old/tailor.gd")
const A=preload("res://old/attire.gd")
const DARK="272b30"
const STEEL="6b7072"
const PALE="8f9594"
const BRASS="d8a444"
const BONE="d9c49a"
const ION="5fdcf2"
const MEDIC="6fe39a"

# --- Five upgraded slots, tier 1 to 4, then two Apex forms (rise 1 and 2). ---
static func pauldron(g,s,size,c,rim,at=.34,high=.61,lean=-.26):
	var p=Vector3(at*s,high,0)
	g.solid(p,size,c,.74,Vector3(0,0,lean*s))
	g.solid(p-Vector3(-.02*s,size.y*.42,0),Vector3(size.x*1.04,.05,size.z*1.06),rim,.96,Vector3(0,0,lean*s))
	for z in [-1,1]:g.solid(p+Vector3(.05*s,size.y*.32,size.z*.3*z),Vector3(.035,.05,.035),PALE,1.,Vector3.ZERO,6)

# Heavy armour wears the colour of its class, so that sixteen people in the best
# plates still tell apart from far away.
static func mark(o):
	var c=Color(o.c)
	c.s=clampf(c.s*1.15,.0 if c.s<.12 else .5,.85)
	c.v=maxf(c.v,.74)
	return c.to_html(false)

static func vest(g,o,tier,rise):
	var c=o.c
	var own=mark(o)
	if tier==1:return
	# Tier 2: a steel carrier over the chest. Tier 3 adds shoulders and lames,
	# tier 4 bolts on reactive bricks, Apex turns them into a fortress.
	g.solid(Vector3(0,.465,.236),Vector3(.42,.31,.09),STEEL,.88,Vector3(-.1,0,0))
	g.solid(Vector3(0,.475,.285),Vector3(.3,.2,.04),PALE,.86,Vector3(-.1,0,0))
	g.box(Vector3(0,.59,.262),Vector3(.24,.04,.05),c,Vector3(-.1,0,0))
	for s in [-1,1]:
		g.box(Vector3(.18*s,.63,.02),Vector3(.1,.06,.36),DARK)
		g.solid(Vector3(.268*s,.4,.03),Vector3(.07,.24,.28),STEEL,.94)
	if tier==2:
		for s in [-1,1]:g.solid(Vector3(.31*s,.605,0),Vector3(.24,.12,.32),STEEL,.76,Vector3(0,0,-.3*s))
	if tier>=3:
		for j in 3:g.solid(Vector3(0,.29-.085*j,.21+.012*j),Vector3(.4+.02*j,.095,.1),STEEL if j%2 else "565b5d",.92,Vector3(.12,0,0))
		g.loft([[.6,.44,.42,.01],[.73,.4,.4,.0],[.76,.38,.38,0]],"565b5d",8)
		if tier==3:
			for s in [-1,1]:pauldron(g,s,Vector3(.3,.17,.4),STEEL,c)
	if tier==4:
		for s in [-1,1]:
			pauldron(g,s,Vector3(.38,.2,.48) if rise==0 else Vector3(.45,.25,.55),Color("4a4e52").lerp(Color(own),.3),own if rise==0 else "b9bdb4",.37 if rise==0 else .4,.63)
			for j in 2:
				g.box(Vector3((.31+.13*j)*s,.745-.045*j,0),Vector3(.11,.07,.34),own,Vector3(0,0,-.3*s))
				g.box(Vector3((.31+.13*j)*s,.785-.045*j,0),Vector3(.112,.02,.07),DARK,Vector3(0,0,-.3*s))
		for x in [-.115,.115]:
			for y in [.42,.53]:
				g.box(Vector3(x,y,.32),Vector3(.18,.09,.08),own,Vector3(-.16,0,0))
				g.box(Vector3(x,y,.362),Vector3(.05,.092,.02),DARK,Vector3(-.16,0,.4))
	if rise>=1:
		g.loft([[.62,.5,.48,-.01],[.82,.5,.48,-.03],[.86,.46,.44,-.03]],"4a4e52",8)
		g.solid(Vector3(0,.8,.22),Vector3(.3,.12,.05),DARK,.9)
		for s in [-1,1]:g.solid(Vector3(.52*s,.79,-.02),Vector3(.07,.34,.4),"b9bdb4",.6,Vector3(0,0,-.2*s))
	if rise>=2:
		for s in [-1,1]:
			for j in 3:
				g.box(Vector3((.33+.07*j)*s,.79+.02*j,.2),Vector3(.045,.05,.07),T.glow("ffae3c",1.),Vector3(0,0,-.3*s))
				g.solid(Vector3((.4+.06*j)*s,1.0-.06*j,-.15),Vector3(.05,.3,.12),T.glow("ff9b2e",.7),.15,Vector3(-.35,0,-.35*s),5)
			g.box(Vector3(.2*s,.47,.33),Vector3(.02,.22,.02),T.glow("ffae3c",1.),Vector3(-.16,0,0))

static func leg_plate(g,o,s,tier,rise):
	if tier<3:return
	g.solid(Vector3(.05*s,-.16,.05),Vector3(.2,.25,.2),STEEL,1.05,Vector3(.05,0,0))
	if tier==4:g.box(Vector3(.06*s,-.15,.16),Vector3(.13,.14,.05),mark(o))
	if rise>=2:g.box(Vector3(.06*s,-.15,.19),Vector3(.03,.15,.02),T.glow("ffae3c",1.))

static func boots(g,s,tier,rise):
	if tier==1:return
	# Two brighter buckles, a steel shin, then sprung soles that light the ground.
	g.loft([[-.49,.21,.36,.068],[-.42,.215,.35,.068],[-.36,.18,.24,.03],[-.2,.19,.215,-.006],[-.09,.205,.225,-.01]],"33302d",9)
	for j in 2:
		g.solid(Vector3(0,-.15-.11*j,-.006),Vector3(.212,.04,.235),"b09a6b")
		g.box(Vector3(.105*s,-.15-.11*j,0),Vector3(.03,.055,.05),BRASS)
	g.solid(Vector3(0,-.44,.2),Vector3(.2,.09,.12),"8a7a5c" if tier==2 else STEEL,.76)
	if tier>=3:
		g.solid(Vector3(0,-.2,.085),Vector3(.2,.3,.1),STEEL,.9)
		g.solid(Vector3(0,-.025,.105),Vector3(.21,.15,.12),PALE,.66,Vector3(.12,0,0),6)
		g.box(Vector3(0,-.2,.14),Vector3(.035,.28,.02),PALE)
		g.solid(Vector3(0,-.3,-.115),Vector3(.13,.26,.07),STEEL,.85)
	if tier==4:
		g.solid(Vector3(0,-.486,.06),Vector3(.225,.03,.38),T.glow(ION,.95))
		for x in [-1,1]:
			g.rod(Vector3(.1*x,-.2,-.11),Vector3(.1*x,-.4,-.15),.042,"3a4248",1.1,7)
			g.rod(Vector3(.1*x,-.4,-.15),Vector3(.1*x,-.43,-.156),.036,T.glow(ION,1.),1.,7)
		g.box(Vector3(0,-.2,.155),Vector3(.02,.24,.012),T.glow(ION,.9))
	if rise>=1:
		for x in [-1,1]:g.solid(Vector3(.14*x,-.15,-.12),Vector3(.03,.34,.17),"93a9b5",.35,Vector3(-.5,0,-.18*x),5)
	if rise>=2:
		for x in [-1,1]:
			var from=g.mark()
			g.cloth([[Vector3(.13*x,-.05,-.1),Vector3(.13*x,-.34,-.1)],[Vector3(.16*x,-.02,-.26),Vector3(.16*x,-.3,-.24)],[Vector3(.2*x,.06,-.46),Vector3(.2*x,.04,-.46)]],T.glow(ION,.9),0.)
			for i in range(from,g.mark()):g.colors[i].a=.06

static func glove(g,s,tier,rise):
	if tier==1:return
	# Steel knuckles, a full gauntlet, then a live coil around the forearm.
	g.solid(Vector3(0,-.4,-.034),Vector3(.128,.055,.05),STEEL,.9)
	for j in 4:g.solid(Vector3(.031*j-.047,-.4,-.066),Vector3(.026,.04,.035),PALE,.6,Vector3(-PI*.5,0,0),5)
	g.solid(Vector3(0,-.265,0),Vector3(.135,.07,.128),"b09a6b" if tier==2 else STEEL)
	if tier==2:
		g.loft([[-.27,.125,.12,0],[-.15,.165,.165,.0],[-.11,.18,.18,0]],"5a4632",8)
		for j in 2:g.solid(Vector3(0,-.13-.08*j,0),Vector3(.19-.03*j,.032,.19-.03*j),"b09a6b")
	if tier>=3:
		g.loft([[-.29,.135,.13,0],[-.17,.165,.165,.0],[-.04,.195,.195,0],[.02,.21,.21,0]],"565b5d",8)
		g.solid(Vector3(.0,-.14,-.09),Vector3(.12,.25,.05),PALE,1.2)
		g.spike(Vector3(.0,.0,-.1),Vector3(.03*s,.13,-.19),.05,STEEL,6)
	if tier==4:
		for j in 3:g.solid(Vector3(0,-.075-.075*j,0),Vector3(.23-.022*j,.028,.23-.022*j),T.glow("6fb8ff",.95),1.,Vector3.ZERO,9)
		g.box(Vector3(0,-.365,-.045),Vector3(.09,.03,.03),T.glow("bfe2ff",1.))
	if rise>=1:
		for j in 2:g.cord([Vector3(.1*s,.0-.1*j,-.06),Vector3(.21*s,-.06-.1*j,-.1),Vector3(.24*s,-.2-.1*j,-.08)],.026,"b98343",.3)
		for j in 2:g.ball(Vector3(.24*s,-.21-.1*j,-.08),Vector3.ONE*.06,T.glow("bfe2ff",1.),6)
	if rise>=2:
		for j in 3:g.solid(Vector3(.12*s,.02-.09*j,-.12),Vector3(.03,.28,.1),T.glow("7fc4ff",.85),.05,Vector3(-.7,0,-.55*s),5)

# Relay: a headset that grows into a medical command helmet.
static func relay_head(g,o,tier,rise):
	if tier==1:return
	var wide=.262 if o.head in ["hazmat","blast","hood","ghillie","skull","great","ninja","visor"] else .232
	for s in [-1,1]:
		g.rod(Vector3((wide-.05)*s,.03,-.02),Vector3((wide+.03)*s,.03,-.02),.095,DARK,1.,8)
		g.rod(Vector3((wide+.03)*s,.03,-.02),Vector3((wide+.045)*s,.03,-.02),.065,T.glow("9be27d",.75),1.,8)
	g.cord([Vector3(wide,-.03,.02),Vector3(wide-.03,-.12,.17),Vector3(.07,-.1,.28)],.016,DARK)
	g.ball(Vector3(.065,-.1,.285),Vector3(.05,.045,.045),DARK,6)
	if tier>=3:
		for s in [-1,1]:
			g.solid(Vector3(wide*s,.17,-.02),Vector3(.07,.14,.34),STEEL,.8)
			g.box(Vector3((wide+.03)*s,.17,.02),Vector3(.025,.05,.24),DARK)
			var from=g.mark()
			g.rod(Vector3((wide+.01)*s,.2,-.12),Vector3((wide+.09)*s,.66 if tier==3 else .8,-.25),.016,DARK,.5)
			g.ball(Vector3((wide+.09)*s,.66 if tier==3 else .8,-.25),Vector3.ONE*.05,RED if tier==3 else MEDIC,6)
			g.flex(from,func(v):return (v.y-.3)*1.1)
		g.solid(Vector3(0,.15,-.23),Vector3(.24,.2,.1),STEEL,.9)
		g.box(Vector3(0,.16,-.285),Vector3(.14,.05,.02),T.glow("9be27d",.8))
	if tier==4:
		var top=.4 if o.head in ["horns","mohawk","tech"] else .37
		g.ball(Vector3(0,top-.045,-.03),Vector3(.19,.06,.21),"efeadb",8)
		g.cross(Vector3(0,top+.012,-.03),.13,"cc2f24",Vector3(PI*.5,0,0))
		g.box(Vector3(0,.17,.262),Vector3(.3,.05,.03),T.glow(MEDIC,1.))
	if rise>=1:
		for s in [-1,1]:g.solid(Vector3((wide+.06)*s,.3,-.1),Vector3(.045,.4,.2),"efeadb",.25,Vector3(-.4,0,-.3*s),5)
	if rise>=2:
		for s in [-1,1]:
			for j in 3:g.solid(Vector3((wide+.1+.045*j)*s,.36-.08*j,-.2),Vector3(.035,.36-.05*j,.09),T.glow(MEDIC,.95),.1,Vector3(-.55,0,(-.35-.28*j)*s),5)
const RED="b93629"

static func relay_pack(g,tier,rise):
	if tier==1:return
	# Shoulder set on the left back with a whip aerial that grows by tier.
	var p=Vector3(.3,.56,-.2)
	g.box(p,Vector3(.15,.24+.02*tier,.16),"4c5640")
	for j in tier:g.box(p+Vector3(0,.07-.05*j,-.085),Vector3(.09,.026,.016),T.glow("9be27d",.8))
	var from=g.mark()
	var tip=p+Vector3(.1,.38+.15*tier,-.12)
	g.rod(p+Vector3(.03,.1,-.02),tip,.017,DARK,.45)
	if tier>=3:g.solid(tip-Vector3(.02,.16,-.02),Vector3(.1,.03,.1),STEEL,.6)
	g.flex(from,func(v):return (v.y-p.y-.12)*1.3)
	if tier==4:
		g.box(p+Vector3(.085,.02,0),Vector3(.02,.2,.15),"efeadb")
		g.cross(p+Vector3(.1,.02,0),.13,"cc2f24",Vector3(0,PI*.5,0))

# Summon: powered frame on the pack.
static func summon(g,tier,rise):
	if tier==1:return
	for s in [-1,1]:
		var x=.31*s
		g.rod(Vector3(x,.12,-.31),Vector3(x,.5,-.31),.075,"3b4147",1.,8)
		for j in 2:g.rod(Vector3(x,.2+.14*j,-.31),Vector3(x,.26+.14*j,-.31),.082,BRASS if tier<4 else T.glow(ION,.9),1.,8)
		g.rod(Vector3(x,.5,-.31),Vector3(x,.54,-.31),.05,STEEL,1.,8)
	if tier>=3:
		g.box(Vector3(0,.74,-.37),Vector3(.66,.05,.16),STEEL)
		for s in [-1,1]:
			g.rod(Vector3(.3*s,.5,-.34),Vector3(.3*s,.76,-.37),.03,DARK)
			if tier==3:
				g.solid(Vector3(.24*s,.81,-.37),Vector3(.17,.1,.17),"cfa14a",.7)
				for k in 2:g.box(Vector3(.24*s,.88,-.37),Vector3(.33,.016,.04),DARK,Vector3(0,.6+k*PI*.5,0))
	if tier==4:
		for s in [-1,1]:
			var b=Vector3(.3*s,.77,-.37)
			var t=Vector3(.37*s,1.2,-.4)
			g.rod(b,t,.034,"8d6a3a",.7)
			for j in 4:g.solid(b.lerp(t,.12+.24*j),Vector3(.19-.024*j,.036,.19-.024*j),"b98343",1.,Vector3(0,0,-.15*s),9)
			g.ball(t,Vector3(.14,.14,.14),T.glow(ION,1.))
		g.cord([Vector3(-.36,1.19,-.4),Vector3(-.17,1.28,-.42),Vector3(0,1.17,-.4),Vector3(.18,1.29,-.42),Vector3(.36,1.19,-.4)],.012,T.glow("c9f6ff",1.))
	if rise>=1:
		for s in [-1,1]:g.solid(Vector3(.46*s,.62,-.34),Vector3(.05,.44,.14),"93a9b5",.5,Vector3(0,0,-.3*s),5)
	if rise>=2:
		for s in [-1,1]:g.solid(Vector3(.52*s,.66,-.34),Vector3(.025,.4,.08),T.glow(ION,1.),.4,Vector3(0,0,-.3*s),5)

# A drone that circles an Apex Carrier.
static func minion(g):
	g.solid(Vector3.ZERO,Vector3(.15,.09,.17),"d8d4c2",.7)
	g.box(Vector3(0,0,.085),Vector3(.09,.035,.02),T.glow(ION,1.))
	for s in [-1,1]:
		g.rod(Vector3(.05*s,.02,0),Vector3(.15*s,.05,0),.016,DARK)
		g.solid(Vector3(.15*s,.065,0),Vector3(.17,.014,.17),T.glow(ION,.4),1.,Vector3.ZERO,9)

# --- Medal and spare armor ---------------------------------------------------
static func badge(g,o,rank,medal):
	if medal:
		g.cross(Vector3(.13,.55,.262),.11,"f3df96",Vector3(-.1,0,0),.03)
		g.box(Vector3(.13,.62,.25),Vector3(.05,.05,.03),"a5372c")
	if rank<1:return
	for i in rank:
		for s in [-1,1]:g.box(Vector3(-.13+.026*s,.56-.04*i,.258),Vector3(.06,.018,.02),"e7b84c",Vector3(-.1,0,.6*s))

static func plates(g,n):
	# One pale ceramic tile hangs from the belt for every hit armor will stop.
	for i in n:
		var a=[-.62,.62,-1.45,1.45][i]
		var p=Vector3(sin(a)*.3,.02,cos(a)*.245)
		g.solid(p,Vector3(.19,.2,.055),"d6d3c4",.84,Vector3(-.12,a,0),6)
		g.box(p+Vector3(sin(a)*.03,.02,cos(a)*.03),Vector3(.1,.03,.02),"5f86a0",Vector3(-.12,a,0))

static func waist(a,y=.09,r=1.):return Vector3(sin(a)*.275*r,y,cos(a)*.225*r)

static func sling(g,side,tips,rows):
	# Rounds across the chest. Every ammunition type shows its own tip.
	for row in rows:
		var up=Vector3(.23*side,.61-.055*row,.08)
		var down=Vector3(-.23*side,.21-.055*row,.17)
		for z in [1,-1]:
			var flip=Vector3(1,1,z)
			for j in 9:
				var t=(j+.5)/9.
				var p=up.lerp(down,t)*flip+Vector3(0,0,z*(.135*sin(PI*t)+.035))
				g.box(p,Vector3(.06,.06,.035),"4a3524",Vector3(0,0,.7*side))
				if z<0:continue
				var d=Vector3(.35*side,.94,0)
				g.rod(p+Vector3(0,0,.03)-d*.045,p+Vector3(0,0,.03)+d*.03,.017,BRASS,1.,6)
				g.rod(p+Vector3(0,0,.03)+d*.03,p+Vector3(0,0,.03)+d*.07,.016,tips[j%tips.size()],.2,6)

const TIPS={0:"b8702f",8:"c22d20",9:"ffb14d",19:"62d84e"}
# Passive items by body part. `n` is the shown stack, 1 to 3.
const ON_HEAD=[2,24]
const ON_RIGHT=[18]
const ON_LEFT=[7]
const ON_THIGH=[6,22]
const ON_CALF=[6,13,29]

static func item(g,id,n,s=1):
	var k=.86+.14*n
	match id:
		1:
			for j in n+1:
				var p=waist(1.05+.3*j,.13,1.06)
				g.box(p,Vector3(.07,.2,.09),"3a4046",Vector3(0,1.05+.3*j,0))
				g.box(p+Vector3(0,.11,0),Vector3(.045,.04,.075),"d23c2c",Vector3(0,1.05+.3*j,0))
		3:
			for j in n+1:
				var p=Vector3(.2-.045*j,.53-.03*j,.245+.01*j)
				g.rod(p-Vector3(0,.075,0),p+Vector3(0,.06,0),.026*k,T.glow("63d98a",.45),1.,7)
				g.rod(p+Vector3(0,.06,0),p+Vector3(0,.1,0),.018,"efeadb",1.,6)
		4:
			g.loft([[.575,.5,.44,.01],[.68,.43,.42,0],[.72+.022*n,.42,.41,-.01]],"3c4043",9)
			for j in n+1:g.box(Vector3(-.12+.08*j,.685,.215),Vector3(.05,.06,.02),"8b8f86")
			if n>=2:g.solid(Vector3(0,.0,.2),Vector3(.24,.24,.05),"3c4043",1.2,Vector3(.08,0,0),6)
			if n>=3:
				for x in [-1,1]:g.solid(Vector3(.33*x,.5,0),Vector3(.1,.22,.3),"3c4043",.8,Vector3(0,0,-.12*x))
		5:
			for j in n:
				var a=[2.05,-2.05,PI][j]
				var p=waist(a,.15,1.2)
				g.rod(p-Vector3(0,.09,0),p+Vector3(0,.09,0),.055,DARK,1.,8)
				g.rod(p-Vector3(0,.045,0),p+Vector3(0,.045,0),.06,T.glow(ION,.95),1.,8)
		10:
			var p=waist(2.2,.12,1.15)
			g.rod(p-Vector3(0,.1*k,0),p+Vector3(0,.08*k,0),.07*k,T.glow("4aa8e8",.35),1.,8)
			g.rod(p+Vector3(0,.08*k,0),p+Vector3(0,.14*k,0),.04,"dfe8ea",1.,7)
			g.rod(p-Vector3(0,.015,0),p+Vector3(0,.015,0),.075*k,"dfe8ea",1.,8)
		11:
			for j in n:
				var p=Vector3(-.2+.055*j,.5,.25)
				g.rod(p-Vector3(0,.07,0),p+Vector3(0,.04,0),.025,T.glow("8fe33c",.75),1.,7)
				g.rod(p+Vector3(0,.04,0),p+Vector3(0,.075,0),.017,"3b2e22",1.,6)
		12:
			g.solid(Vector3(0,.42,.29),Vector3(.3+.03*n,.3+.03*n,.06),"cfcab5",.8,Vector3(-.08,0,0),6)
			g.box(Vector3(0,.42,.325),Vector3(.2,.035,.015),"a43b28",Vector3(-.08,0,0))
			for j in n:g.box(Vector3(-.08+.08*j,.35,.326),Vector3(.03,.05,.012),"5f5a4e",Vector3(-.08,0,.3))
		14:
			var p=waist(-1.25,.08,1.1)
			g.solid(p,Vector3(.14,.15,.14)*k,"5a3b26",.85)
			for j in 3+n:g.spike(p+Vector3(.045*sin(j*2.4),.06,.045*cos(j*2.4)),p+Vector3(.09*sin(j*2.4),.2+.02*(j%2),.09*cos(j*2.4)),.02,"b9c0bf")
		15:
			var p=Vector3(-.08,.06,.25)
			for x in [-1,1]:
				g.rod(p+Vector3(.055*x,.05,0)*k,p+Vector3(.055*x,-.05,.01)*k,.028*k,"c23327",1.,6)
				g.rod(p+Vector3(.055*x,-.05,.01)*k,p+Vector3(.055*x,-.085,.01)*k,.028*k,"d5d9d6",1.,6)
			g.rod(p+Vector3(-.075,.06,0)*k,p+Vector3(.075,.06,0)*k,.028*k,"c23327",1.,6)
			for j in 2+n:g.box(p+Vector3(.06*sin(j*2.),-.12,.02),Vector3(.04,.03,.02),"7d8180",Vector3(j,j,0))
		16:
			var p=waist(-2.1,.16,1.15)
			g.rod(p-Vector3(0,.12,0),p+Vector3(0,.12,0),.05*k,"cf7a2b",1.,8)
			g.cord([p+Vector3(0,.12,0),p+Vector3(-.06,.24,.05),p+Vector3(-.03,.3,.14)],.02,"b98343")
			g.solid(p+Vector3(-.03,.34,.17),Vector3(.045,.1*k,.045),T.glow("6fb8ff",1.),.05,Vector3(.6,0,0),6)
		17:
			var p=Vector3(-.3,.55,-.2)
			g.box(p,Vector3(.15,.17,.15),"b09b52")
			g.box(p+Vector3(0,.02,-.08),Vector3(.09,.05,.01),T.glow("ff7a4a",.9))
			for j in n:
				var from=g.mark()
				var tip=p+Vector3(-.09-.07*j,.42+.09*(j%2),-.06)
				g.rod(p+Vector3(-.03*j,.08,0),tip,.014,"3a3a38",.6)
				g.ball(tip,Vector3.ONE*.05,T.glow("ff7a4a",.8),6)
				g.flex(from,func(v):return (v.y-p.y-.1)*1.4)
				for q in range(from,g.mark()):
					if g.colors[q].r>.9:g.colors[q].a=.08
		20:
			var p=waist(1.75,.06,1.24)
			var old=g.frame
			g.frame=old*Transform3D(Basis(Vector3.BACK,PI*.5),p)
			g.solid(Vector3.ZERO,Vector3(.22,.1,.22)*k,"33383c",1.,Vector3.ZERO,11)
			g.solid(Vector3(0,-.055*k,0),Vector3(.14,.02,.14)*k,BRASS,1.,Vector3.ZERO,9)
			g.frame=old
		21:
			var p=Vector3(.28,.72,-.14)
			g.rod(p-Vector3(0,.12,.04),p+Vector3(.02,.2,-.05),.014,PALE)
			g.solid(p+Vector3(.02,.09,-.02),Vector3(.13,.2,.06)*k,T.glow("c21f1a",.3),.85)
			g.box(p+Vector3(.02,.1,.015),Vector3(.07,.06,.01),"efeadb")
			g.cord([p+Vector3(.02,-.02,0),p+Vector3(.08,-.1,.1),p+Vector3(.02,-.25,.2)],.012,"a01712")
		23:
			for j in 8+5*n:
				var a=lerpf(1.1,TAU-1.1,fmod(j*.381,1.))
				var p=Vector3(sin(a)*.34,.61-.05*(j%3),cos(a)*.24)
				var from=g.mark()
				g.solid(p,Vector3(.09,.24,.055),["6c7140","8c8640","4a5a34","7a6a42"][j%4],.2,Vector3(cos(a)*.7,a,PI-.35*sin(a)),4)
				g.flex(from,func(v):return (.62-v.y)*2.2)
		25:
			g.cord([Vector3(-.09,.66,.12),Vector3(-.04,.55,.255),Vector3(0,.49,.275)],.01,"c9ccc6")
			g.cord([Vector3(.09,.66,.12),Vector3(.04,.55,.255),Vector3(0,.49,.275)],.01,"c9ccc6")
			for j in n:g.solid(Vector3(-.02+.03*j,.45-.012*j,.285+.006*j),Vector3(.05,.09,.014),"dfe3dc" if j%2==0 else "b8bdb8",1.,Vector3(0,0,.2-.25*j),8)
		26:
			for j in mini(3,n+1):
				var p=waist(.42+.33*j,.03-.02*j,1.12)
				g.box(p,Vector3.ONE*.085,"efe6d0" if j!=1 else "b32c22",Vector3(.4,j,.5))
				g.box(p+Vector3(0,.01,.045),Vector3(.022,.022,.02),DARK if j!=1 else "efe6d0",Vector3(.4,0,.5))
		27:
			for j in n+1:
				var p=Vector3(-.27+.05*sin(j*2.),.28+.13*j,-.34)
				g.ball(p,Vector3(.2,.18,.18)*(1.-.12*j)*k,"8a7a3c" if j%2 else "6f7a36",7)
				for q in 3:g.ball(p+Vector3(-.07+.02*q,.05*(q-1),-.06),Vector3.ONE*.055,T.glow("d8e85a",.8),6)
		28:
			for y in n+1:
				for j in 11:
					var a=j*TAU/11.+y*.3
					var b=(j+1)*TAU/11.+y*.3
					var h=.27+.115*y
					var r=1.06+.16*minf(1.,y)
					var p=waist(a,h,r)
					g.rod(p,waist(b,h+.02*sin(j),r),.009,"a9afae",1.,4)
					g.spike(p,p+Vector3(sin(a)*.075,.03*(-1. if j%2 else 1.),cos(a)*.075),.014,"dfe3dc",4)
		# Head
		2:
			g.box(Vector3(-.13,.2,.21),Vector3(.09,.05,.1),DARK)
			for j in mini(n,2)+int(n>=3)*2:
				var x=[-.075,.075,-.16,.16][j]
				g.rod(Vector3(x,.045,.2),Vector3(x*1.1,.045,.36),.046,"30363a",1.15,8)
				g.rod(Vector3(x*1.1,.045,.36),Vector3(x*1.1,.045,.37),.042,T.glow("ff9d3a" if n<3 else "68e07a",.95),1.,8)
		24:
			g.solid(Vector3(0,-.1,.19),Vector3(.22,.15,.14),"3a3c38",.86)
			for x in ([1] if n==1 else [-1,1]):
				g.rod(Vector3(.09*x,-.12,.22),Vector3(.2*x,-.15,.31),.07*k,"8d9088",1.,9)
				g.rod(Vector3(.2*x,-.15,.31),Vector3(.21*x,-.153,.318),.052*k,"3a3c38",1.,9)
		# Forearms
		18:
			for j in 5+n:g.solid(Vector3(.075,-.09-.025*j,-.03),Vector3(.075,.012,.075)*k,"d9dcd6" if j%2 else "e0852c",1.,Vector3(.3,0,0),8)
			g.rod(Vector3(.075,-.06,-.03),Vector3(.075,-.28,-.03),.014,DARK)
		7:
			g.solid(Vector3(0,-.15,0),Vector3(.165,.16*k,.165),DARK,.95)
			for x in [0.,PI*.5,PI]:
				var b=Basis(Vector3.UP,x)
				g.box(b*Vector3(0,0,.085)+Vector3(0,-.15,0),Vector3(.11,.11*k,.02),T.glow("7ef08a",.85),Vector3(0,x,0))
		# Legs. Light frame spans both segments, sizes are in the bone's own space.
		106:
			for x in [-1,1]:g.rod(Vector3(.115*x,.0,-.01),Vector3(.1*x,-.44,.01),.02*k,"cdd2cd",1.,6)
			g.solid(Vector3(0,-.14,0),Vector3(.245,.035,.26),"cdd2cd")
			g.rod(Vector3(.13*s,-.44,.01),Vector3(.09*s,-.44,.01),.05,"e4b03c",1.,8)
		6:
			for x in [-1,1]:g.rod(Vector3(.1*x,.0,.0),Vector3(.105*x,-.42,.0),.019*k,"cdd2cd",1.,6)
			for x in [-1,1]:g.rod(Vector3(.09*x,.0,.0),Vector3(.13*x,.0,.0),.05,"e4b03c",1.,8)
			if n>=2:g.solid(Vector3(0,-.24,0),Vector3(.21,.035,.225),"cdd2cd")
			if n>=3:g.solid(Vector3(0,-.36,-.17),Vector3(.05,.28,.03),"e4b03c",.9,Vector3(.35,0,0))
		22:
			g.solid(Vector3(.125*s,-.2,.03),Vector3(.04,.27,.075),"3b2e22",1.1)
			g.rod(Vector3(.125*s,-.06,.03),Vector3(.13*s,.03,.03),.02,"6a4526")
			g.box(Vector3(.125*s,-.065,.03),Vector3(.05,.02,.11),"c9ccc6")
			if n>=2:g.solid(Vector3(.125*s,-.37,.03),Vector3(.02,.12,.05),"dfe3dc",3.,Vector3.ZERO,4)
		13:
			for j in 3+n:g.solid(Vector3(0,-.45-.012*j,-.08),Vector3(.2,.008,.2),"e4b03c" if j%2 else "cdd2cd",1.,Vector3(.12*(1. if j%2 else -1.),0,0),8)
			for x in [-1,1]:g.solid(Vector3(.1*x,-.44,.06),Vector3(.03,.05,.26),"e4b03c")
		29:
			for j in 3+n:g.solid(Vector3(0,-.12-.045*j,-.008),Vector3(.205,.025,.215),"c77b3a" if j%2 else "e09a52",1.,Vector3(0,0,.06),10)
			g.box(Vector3(0,-.2,.11),Vector3(.05,.06,.03),T.glow("ffd873",.9))

# Corrupted items: black iron, violet and dried red. One of each at most.
const PACT_BONE=["right","calf","torso","torso","head","torso","torso","torso"]
static func pact(g,id):
	var bad=T.glow("a83cff",.9)
	var iron="2a2230"
	match id:
		0:
			g.solid(Vector3(0,-.34,-.045),Vector3(.14,.13,.05),iron,.9)
			for j in 4:g.cord([Vector3(-.04+.03*j,-.34,-.075),Vector3(-.06+.04*j,-.2,-.09),Vector3(-.05+.035*j,-.05,-.08)],.013,T.glow("d41b2a",.8),.5)
			for j in 3:g.spike(Vector3(-.045+.045*j,-.38,-.06),Vector3(-.06+.06*j,-.42,-.16),.018,"8c1420")
		1:
			for x in [-1,1]:
				g.cord([Vector3(.09*x,.0,.05),Vector3(.12*x,-.2,.06),Vector3(.08*x,-.4,.04)],.026,"cbbfa8")
				for j in 3:g.solid(Vector3(.115*x,-.1-.09*j,.075),Vector3(.02,.035,.02),iron)
			for y in [-.03,-.3]:g.box(Vector3(0,y,.11),Vector3(.2,.03,.03),"cbbfa8")
		2:
			for x in [-1,1]:g.ball(Vector3(.065+.05*x,.5,.275),Vector3(.13,.13,.1),iron,7)
			g.solid(Vector3(.065,.42,.275),Vector3(.2,.13,.09),iron,.1,Vector3(PI,0,0),7)
			for j in 4:g.cord([Vector3(.065,.48,.32),Vector3(.065+.08*cos(j*1.6),.48+.08*sin(j*1.6),.31),Vector3(.065+.17*cos(j*1.6+.3),.48+.16*sin(j*1.6+.3),.25)],.014,bad,.4)
		3:
			for q in [-1,1]:
				g.solid(Vector3(.36,.66+.05*q,.02),Vector3(.3,.06,.4),"4d3a44",.85,Vector3(0,0,-.3+.22*q))
				for j in 6:g.spike(Vector3(.47,.63+.05*q,-.14+.064*j),Vector3(.51,.63,-.14+.064*j),.024,"cfc6cc",4)
		4:
			for j in 3:g.box(Vector3(-.05+.05*j,.15,.19-.012*absf(j-1)),Vector3(.022,.17,.03),T.glow("ff2a3c",1.),Vector3(-.25,0,-.3))
		5:
			g.solid(Vector3(0,.31,.27),Vector3(.4,.24,.07),"463850",.86,Vector3(-.05,0,.08),7)
			for j in 5:g.ball(Vector3(.14*sin(j*2.2),.31+.07*cos(j*2.2),.31),Vector3.ONE*(.05+.015*(j%2)),bad if j%2 else Color("6b2030"),6)
			g.box(Vector3(.06,.34,.31),Vector3(.02,.19,.02),iron,Vector3(0,0,.5))
		6:
			for x in [-1,1]:g.ball(Vector3(.15*x,.68,.1),Vector3(.15,.14,.14),T.glow("ff4a3a",.7),7)
			g.cord([Vector3(-.15,.64,.15),Vector3(0,.58,.24),Vector3(.15,.64,.15)],.02,"8c1420")
		7:
			g.cord([Vector3(-.2,.5,-.36),Vector3(-.34,.72,-.38),Vector3(-.32,.98,-.3),Vector3(-.16,1.1,-.2)],.045,"6d5360",2.4,7)
			g.solid(Vector3(-.13,1.11,-.17),Vector3(.19,.03,.19),bad,1.,Vector3(1.1,.4,0),9)
			for j in 6:g.box(Vector3(-.2+.14*sin(j*2.4),1.22+.07*cos(j*3.),-.2+.14*cos(j*2.4)),Vector3(.035,.02,.035),iron,Vector3(j,j,0))

# --- Grown body parts (main.gd PARTS) ----------------------------------------
const PART_BONE={2:"left",5:"head",7:"thigh",8:"right",14:"left",17:"thigh",19:"head"}
static func organ(g,id,rank,mutant):
	var k=(.88+.12*rank)*(1.16 if mutant else 1.)
	match id:
		0:
			var tone="8d7f86"
			var root=Vector3(-.2,.62,-.2)
			var elbow=Vector3(-.52,.92,-.14)*Vector3(k,1,1)
			var tip=Vector3(-.5,1.12,.2)*Vector3(k,1,1)
			g.limb(root,elbow,[[0,.16,.16],[.4,.15,.15],[1,.1,.1]],tone,7)
			g.limb(elbow,tip,[[0,.12,.12],[.3,.12,.12],[1,.075,.075]],T.shade(tone,-.1),7)
			g.ball(tip,Vector3.ONE*.13,tone,7)
			for j in 4:g.spike(tip+Vector3(-.045+.03*j,.0,.03),tip+Vector3(-.08+.055*j,-.02,.19),.02,"4a3a44")
		1:
			var p=Vector3(.31,.68,.02)
			g.limb(p-Vector3(.05,.08,.1),p+Vector3(.03,.12,.17)*k,[[0,.09,.09],[.5,.15*k,.15*k],[1,.29*k,.27*k]],"a13d33",9)
			g.solid(p+Vector3(.035,.135,.19)*k,Vector3(.23,.02,.21)*k,"3a0f10",1.,Vector3(.95,0,0),9)
			for j in 7:
				var a=j*TAU/7.
				var q=p+Vector3(.035,.135,.19)*k+Vector3(.1*cos(a),.055*sin(a),-.07*sin(a))*k
				g.spike(q,q+Vector3(-.03*cos(a),.03,.05),.017,BONE,4)
		2:
			for j in 3:
				g.solid(Vector3(.05,-.02-.1*j,-.04),Vector3(.23-.03*j,.07,.23)*k,BONE,.7,Vector3(0,0,-.35))
				g.spike(Vector3(.1,.0-.1*j,-.06),Vector3(.24*k,.1-.1*j,-.12),.04*k,"efe2bf")
		3:
			for j in 3:
				var p=Vector3(.13-.13*j,.2-.03*(j%2),-.29-.05*(j%2))
				g.ball(p,Vector3(.19,.2,.17)*k*(1.1 if j==1 else .9),T.glow("9fd845",.55),8)
				g.cord([p+Vector3(0,.09,0),p+Vector3(0,.2,.08)],.022,"5c7a2a")
		4:
			g.solid(Vector3(0,.3,-.4),Vector3(.3,.24,.14)*k,"dcd8c6")
			g.cross(Vector3(0,.3,-.475),.18*k,RED)
		5:
			var p=Vector3(-.17,.24,.08)
			# A dull bloodshot ball under a heavy lid. White cloth-bright skin glared by day.
			g.ball(p,Vector3.ONE*.21*k,"8d6a58",9)
			g.solid(p+Vector3(0,.066,-.02)*k,Vector3(.245,.13,.24)*k,"6b3833",.55,Vector3(.3,0,.1),8)
			g.solid(p+Vector3(-.018,.012,.094)*k,Vector3(.135,.03,.12)*k,T.glow("e8902c",.7),.9,Vector3(PI*.47,0,.1),9)
			g.solid(p+Vector3(-.02,.013,.111)*k,Vector3(.04,.02,.1)*k,"0d0c0c",.9,Vector3(PI*.47,0,.1),6)
			for j in 4:g.cord([p-Vector3(0,.07,.05),p+Vector3(.09*sin(j*1.6),-.12,.07*cos(j*1.6))],.024,"8a3440",.5)
		6:
			var p=Vector3(.08,.44,.26)
			g.ball(p,Vector3(.2,.23,.15)*k,T.glow("e0281f",.75),9)
			g.cord([p+Vector3(0,.09,0),p+Vector3(.06,.17,-.03),p+Vector3(.12,.16,-.1)],.03,"8c1f1c")
			for j in 4:g.cord([p,p+Vector3(.15*cos(j*1.7+.5),.13*sin(j*1.7+.5),-.02)],.018,"b3352a",.4)
		7:
			for j in 4:
				var a=j*PI*.5+.6
				g.cord([Vector3(.11*cos(a),.0,.12*sin(a)),Vector3(.125*cos(a+.5),-.2,.13*sin(a+.5)),Vector3(.085*cos(a+1.),-.44,.09*sin(a+1.))],.024*k,"e4c79a" if j%2 else "b3554a")
		8:
			for j in 3:g.cord([Vector3(-.035+.035*j,-.36,-.05),Vector3(-.045+.045*j,-.46,-.075),Vector3(-.05+.05*j,-.58-.04*rank,-.02)],.026*k,"efe2bf",.08,6)
			g.solid(Vector3(0,-.31,-.03),Vector3(.15,.08,.12),"7a2a22")
		9:
			for s in [-1,1]:
				g.solid(Vector3(.2*s,.6,-.36),Vector3(.24,.34,.2)*k,"d08a96",.55,Vector3(0,0,-.16*s),8)
				for j in 3:g.solid(Vector3(.2*s,.5+.09*j,-.365),Vector3(.25-.03*j,.022,.21)*k,"a85866",1.,Vector3(0,0,-.16*s),8)
			g.cord([Vector3(-.16,.76,-.34),Vector3(0,.85,-.28),Vector3(.16,.76,-.34)],.035,"e2b0b4")
		10:
			for j in 7:
				var y=.15+.115*j
				var z=-.44-.02*sin(j*.6)
				g.solid(Vector3(0,y,z),Vector3(.17,.085,.13)*k,BONE,.72,Vector3.ZERO,7)
				for s in [-1,1]:g.spike(Vector3(.05*s,y,z),Vector3(.2*s*k,y+.07,z-.02),.03,"efe2bf")
				g.spike(Vector3(0,y+.02,z),Vector3(0,y+.14,z-.05),.035,"efe2bf")
		11:
			for j in 6:
				var a=PI+(-1.1+.44*j)
				var from=g.mark()
				g.cord([Vector3(.1*sin(a),.68,.09*cos(a)),Vector3(.25*sin(a),.8,-.12+.2*cos(a)),Vector3((.36+.03*(j%2))*sin(a),.64,-.16+.3*cos(a)),Vector3(.42*sin(a),.36-.06*(j%3),-.14+.34*cos(a))],.024*k,T.glow("6be3dd",.65),.3)
		12:
			for j in 4:
				g.solid(Vector3(-.27-.045*j,.68-.1*j,-.01),Vector3(.3-.02*j,.085,.42-.04*j)*k,"8a5f35" if j%2 else "6d4726",.74,Vector3(0,0,.35+.12*j),7)
				g.box(Vector3(-.3-.045*j,.72-.1*j,-.01),Vector3(.05,.03,.38-.04*j),"c08a4a",Vector3(0,0,.35+.12*j))
		13:
			var p=Vector3(0,.24,.23)
			g.ball(p,Vector3(.2,.18,.14)*k,T.glow("d8c93a",.65),8)
			for j in 6:
				var s=1. if j%2 else -1.
				var y=.05*(j/2-1)
				g.cord([p+Vector3(.08*s,y,0),p+Vector3(.2*s,y+.07,.06),p+Vector3(.26*s,y-.04,-.03)],.02*k,"5d4a2a",.5)
		14:
			g.ball(Vector3(.06,-.12,-.02),Vector3(.24,.26,.24)*k,T.glow("ff7324",.7),8)
			for j in 3:g.rod(Vector3(.12,-.05-.08*j,-.05),Vector3(.23*k,.02-.08*j,-.1),.034,"4b3028",.8,7)
			for j in 3:g.solid(Vector3(.24*k,.03-.08*j,-.105),Vector3(.035,.02,.035),T.glow("ffd070",1.))
		15:
			var p=Vector3(-.28,.13,-.06)
			g.ball(p,Vector3(.28,.3,.27)*k,T.glow("d4301f",.4),9)
			for j in 5:g.cord([p+Vector3(0,.14*k,0),p+Vector3(.12*cos(j*1.3),.03,.12*sin(j*1.3))*k*1.1,p+Vector3(.05*cos(j*1.3),-.14*k,.05*sin(j*1.3))],.016,"5c1512")
		16:
			for j in 7:
				var a=j*2.4
				var p=Vector3(.29+.07*cos(a),.62,.09*sin(a))
				g.rod(p,p+Vector3(.12*cos(a)+.04,.24-.03*(j%3),.13*sin(a))*k,.05,T.glow("9fe4ff",.35),.08,5)
			g.solid(Vector3(.29,.62,0),Vector3(.24,.08,.28),"cfeffb",.8,Vector3(0,0,-.3))
		17:
			g.solid(Vector3(0,-.2,0),Vector3(.24,.24,.26)*k,"6f9a55",.92)
			for j in 9:g.ball(Vector3(.12*sin(j*2.4),-.11-.02*j,.13*cos(j*2.4)),Vector3.ONE*(.07+.02*(j%3))*k,"a5cf7c" if j%2 else "5a8446",6)
		18:
			for s in [-1,1]:
				g.ball(Vector3(.14*s,.69,.07),Vector3(.18,.2,.17)*k,T.glow("ff8a34",.6),8)
				g.cord([Vector3(.14*s,.62,.12),Vector3(.18*s,.5,.21),Vector3(.1*s,.36,.22)],.018,"b8562a",.4)
		19:
			g.ball(Vector3(0,.3,-.03),Vector3(.36,.24,.38)*k,"b0668f",10)
			for j in 9:
				var a=j*2.4
				g.ball(Vector3(.11*cos(a),.33+.04*sin(j*1.7),-.03+.12*sin(a))*Vector3(k,1,k),Vector3(.12,.11,.15)*k,"cf86ae" if j%2 else "9a5179",6)
			g.box(Vector3(0,.4*k,-.03),Vector3(.02,.06,.32)*k,"5f2a4a")
			for s in [-1,1]:g.solid(Vector3(.12*s,.3,.13),Vector3(.03,.03,.03),T.glow("ff7be0",1.))

# --- Story field kits (main.gd KIT) ------------------------------------------
const KIT_BONE=["calf","torso","right","torso","head","head","torso","torso","left","left"]
static func kit(g,id):
	match id:
		0:
			for x in [-1,1]:g.box(Vector3(.09*x,-.46,.06),Vector3(.035,.05,.3),"b4452f")
			g.solid(Vector3(0,-.425,.06),Vector3(.21,.035,.16),"b4452f")
			for j in 6:g.spike(Vector3(-.085+.17*(j%2),-.45,-.07+.13*(j/2)),Vector3(-.13+.26*(j%2),-.52,-.06+.14*(j/2)),.025,"cdd2cd")
		1:
			g.solid(Vector3(0,.45,.255),Vector3(.44,.38,.1),"d6d3c4",.82,Vector3(-.1,0,0),6)
			for j in 3:g.solid(Vector3(0,.24-.07*j,.23),Vector3(.38,.075,.09),"bdbaab",.92)
			g.box(Vector3(0,.5,.312),Vector3(.2,.05,.02),"5f86a0",Vector3(-.1,0,0))
			for s in [-1,1]:g.solid(Vector3(.31*s,.61,0),Vector3(.25,.12,.32),"d6d3c4",.74,Vector3(0,0,-.3*s))
		2:
			g.solid(Vector3(0,-.37,.0),Vector3(.23,.2,.15),"a5662f",.86)
			for j in 4:g.rod(Vector3(-.075+.05*j,-.44,.0),Vector3(-.1+.066*j,-.57,.045),.038,"c07d3e",.75,6)
			g.rod(Vector3(-.09,-.31,.03),Vector3(-.17,-.42,.09),.042,"c07d3e",.8,6)
			g.solid(Vector3(0,-.27,0),Vector3(.18,.07,.17),"5a3317")
		3:
			for z in [1,-1]:g.limb(Vector3(-.24,.64,.05*z),Vector3(.22,.16,.2*z),[[0,.11,.05],[1,.11,.05]],"cfa14a",4)
			g.box(Vector3(0,.4,.245),Vector3(.13,.12,.04),PALE,Vector3(0,0,.75))
			g.rod(Vector3(.24,.1,-.27),Vector3(-.2,.86,-.33),.045,"3a3a38")
		4:
			g.solid(Vector3(0,-.035,.185),Vector3(.33,.31,.2),"30332f",.8)
			for s in [-1,1]:
				g.rod(Vector3(.075*s,.03,.25),Vector3(.08*s,.03,.295),.08,"9ccfc0",1.,9)
				g.rod(Vector3(.09*s,-.11,.25),Vector3(.23*s,-.16,.33),.085,"a1894e",1.,9)
				g.rod(Vector3(.23*s,-.16,.33),Vector3(.24*s,-.164,.337),.06,"30332f",1.,9)
		5:
			g.solid(Vector3(0,.15,0),Vector3(.42,.09,.44),"30332f")
			g.rod(Vector3(0,.17,.19),Vector3(0,.17,.31),.095,"ae9b75",1.1,9)
			g.rod(Vector3(0,.17,.31),Vector3(0,.17,.325),.085,T.glow("fff0b0",1.),1.,9)
			g.box(Vector3(0,.17,-.25),Vector3(.2,.12,.08),"c25a2c")
		6:
			g.loft([[.17,.52,.43,0],[.45,.6,.48,.01],[.57,.62,.47,0],[.645,.48,.37,-.01]],"ee6a1f",10)
			for y in [.27,.46]:g.solid(Vector3(0,y,.005),Vector3(.625 if y>.4 else .59,.055,.51 if y>.4 else .48),"eaf0a8")
			for s in [-1,1]:g.box(Vector3(.15*s,.52,.2),Vector3(.06,.32,.09),"eaf0a8",Vector3(-.1,0,0))
		7:
			g.solid(Vector3(0,.42,-.36),Vector3(.5,.46,.2),"efeadb",.94)
			g.cross(Vector3(0,.42,-.468),.3,RED)
			g.solid(Vector3(0,.68,-.35),Vector3(.44,.07,.2),"efeadb",.92)
			g.cross(Vector3(0,.72,-.35),.16,RED,Vector3(PI*.5,0,0))
		8:
			g.solid(Vector3(0,-.24,0),Vector3(.13,.075,.125),"5a3317")
			g.solid(Vector3(0,-.24,-.075),Vector3(.15,.045,.15),"e3c173",1.,Vector3(PI*.5,0,0),11)
			g.solid(Vector3(0,-.24,-.1),Vector3(.115,.012,.115),"f4efdc",1.,Vector3(PI*.5,0,0),11)
			g.box(Vector3(0,-.225,-.11),Vector3(.012,.05,.008),"b1271d")
			g.rod(Vector3(0,-.15,-.075),Vector3(0,-.12,-.075),.02,"e3c173")
		9:
			for i in 6:g.solid(Vector3(0,.0-.05*i,0),Vector3(.215-.016*i,.034,.215-.016*i),T.glow("55bbda",.8) if i%2 else Color(STEEL),1.,Vector3.ZERO,9)
			g.box(Vector3(0,-.14,-.12),Vector3(.09,.2,.06),"e4b03c")

# --- Belt: thrown tool, support beacon, relic of the sector ------------------
static func tool(g,id,n):
	for i in mini(n,3):
		var a=-.55-.36*i
		var p=waist(a,.07,1.12)
		match id:
			0:
				g.ball(p,Vector3(.1,.12,.1),"5a6a34",7)
				g.box(p+Vector3(0,.075,0),Vector3(.03,.04,.06),PALE)
			1:
				g.rod(p-Vector3(0,.08,0),p+Vector3(0,.05,0),.043,"7d4a22",1.,7)
				g.rod(p+Vector3(0,.05,0),p+Vector3(0,.12,0),.022,"7d4a22",1.,6)
				g.box(p+Vector3(0,.13,0),Vector3(.05,.06,.03),"e6dcc0",Vector3(0,0,.3))
			2:g.solid(p,Vector3(.15,.11,.06),"5f6a3a",.9,Vector3(0,a,0),6)
			3:
				g.rod(p-Vector3(0,.09,0),p+Vector3(0,.1,0),.026,"c3352a",1.,6)
				g.rod(p+Vector3(0,.1,0),p+Vector3(0,.13,0),.026,"efe6d0",.7,6)
			4:
				g.box(p,Vector3(.12,.1,.07),"c9b15a",Vector3(0,a,0))
				g.solid(p+Vector3(sin(a)*.04,0,cos(a)*.04),Vector3(.07,.02,.07),DARK,1.,Vector3(PI*.5,a,0),8)
			5:
				if i:continue
				g.rod(p-Vector3(0,.18,0),p+Vector3(0,.1,0),.065,"c22f22",1.,9)
				g.rod(p+Vector3(0,.1,0),p+Vector3(0,.16,0),.03,DARK,1.,6)
			6:g.box(Vector3(-.05,.2+.075*i,-.49),Vector3(.62-.05*i,.06,.035),"b17647",Vector3(0,0,.12-.1*i))
			7:
				if i:continue
				g.box(p,Vector3(.13,.13,.13),"715738",Vector3(0,a,0))
				g.rod(p,p+Vector3(-.02,-.02,.22),.026,DARK)
			8:
				if i:continue
				g.rod(p+Vector3(0,-.3,0),p+Vector3(0,.12,0),.024,"8a5a30")
				g.box(p+Vector3(0,.14,0),Vector3(.08,.1,.2),"5d6265")
			9:
				if i:continue
				g.box(p+Vector3(-.02,.02,0),Vector3(.12,.17,.2),"d8792a")
				g.solid(p+Vector3(-.02,-.2,.02),Vector3(.03,.36,.11),"b9c0bf",1.,Vector3.ZERO,6)

const FLARE=["ff6a3c","e8c04a","ff9d3a","c9d88a","8fb56a","efeadb","d8a444","68c8ff","7fa0c8","c8ccc8","ffe45a","ff4fa0"]
static func beacon(g,kind,n):
	# Smoke markers on the left strap. Their colour names the support on call.
	for i in mini(n,3):
		var p=Vector3(.235-.012*i,.6-.075*i,.12+.055*i)
		g.rod(p-Vector3(.045,0,.01),p+Vector3(.045,0,.01),.03,"4c5236",1.,7)
		g.rod(p+Vector3(.045,0,.01),p+Vector3(.07,0,.015),.03,T.glow(FLARE[kind%FLARE.size()],.8),1.,7)

static func relic(g,id):
	# The curio opened in this sector dangles from the belt until the next one.
	var p=Vector3(.16,-.02,.23)
	g.cord([p+Vector3(0,.14,-.02),p+Vector3(0,.07,0)],.01,"c9ccc6")
	match id:
		0:
			g.solid(p+Vector3(0,.04,0),Vector3(.09,.02,.09),BRASS,1.,Vector3(PI*.5,0,0),9)
			g.box(p-Vector3(0,.04,0),Vector3(.025,.14,.02),BRASS)
			for j in 2:g.box(p-Vector3(-.025,.06+.04*j,0),Vector3(.04,.018,.02),BRASS)
		1:
			g.box(p,Vector3(.17,.11,.03),"2f3338")
			g.box(p+Vector3(0,.01,.017),Vector3(.13,.055,.01),"e8a13c")
			for s in [-1,1]:g.solid(p+Vector3(.035*s,.005,.024),Vector3(.03,.01,.03),"efeadb",1.,Vector3(PI*.5,0,0),8)
		2:
			g.box(p,Vector3(.13,.16,.03),"d8c48c",Vector3(0,.2,.1))
			g.box(p+Vector3(0,.02,.018),Vector3(.09,.012,.01),"b8392b",Vector3(0,.2,.7))
		3:
			g.solid(p,Vector3(.13,.17,.05),"b0211c",.85)
			g.box(p+Vector3(0,.02,.028),Vector3(.07,.06,.01),"efeadb")
		4:g.solid(p,Vector3(.12,.02,.12),"e4c04a",1.,Vector3(PI*.5,0,0),11)
		5:
			g.box(p,Vector3(.17,.13,.09),"4a5a52")
			g.box(p+Vector3(0,-.01,.048),Vector3(.04,.05,.01),BRASS)
		6:
			g.box(p,Vector3(.11,.15,.015),"efeadb")
			g.box(p+Vector3(0,.05,.01),Vector3(.11,.03,.01),"3b7fb0")
			g.box(p+Vector3(-.02,-.01,.01),Vector3(.045,.055,.01),"8d5a3a")
		7:
			g.box(p,Vector3(.18,.13,.1),"efeadb")
			g.rod(p+Vector3(0,0,.05),p+Vector3(0,0,.1),.045,DARK,1.,9)
			g.box(p+Vector3(0,-.05,.052),Vector3(.13,.015,.01),"d2542c")
		8:
			g.box(p,Vector3(.13,.17,.07),"6e5638")
			g.box(p+Vector3(0,.03,.037),Vector3(.09,.05,.01),T.glow("ffcf6a",.8))
			g.rod(p+Vector3(.05,.08,0),p+Vector3(.08,.3,-.02),.009,PALE)
		9:
			g.box(p,Vector3(.1,.17,.012),"e2b0a0",Vector3(0,0,.12))
			for j in 3:g.box(p+Vector3(0,.05-.05*j,.009),Vector3(.07,.012,.006),DARK,Vector3(0,0,.12))

static func serum(g):
	for s in [-1,1]:
		g.rod(Vector3(.1*s,.66,-.12),Vector3(.13*s,.78,-.2),.03,T.glow("b04cff",.6),1.,7)
		g.cord([Vector3(.08*s,.62,.08),Vector3(.13*s,.5,.2),Vector3(.06*s,.36,.2)],.013,T.glow("b04cff",.7),.4)

# --- Wounds. 1 torn, 2 badly hurt. Dressings stay after the bleeding stops. ---
static func wound(g,bone,hurt,dress,tone):
	var raw="7a1712"
	match bone:
		"torso":
			for j in hurt*2:
				var p=Vector3([-.12,.15,.04,-.19][j],[.5,.36,.25,.32][j],[.235,.225,.205,.19][j])
				g.solid(p,Vector3(.15,.09,.02),tone,.4,Vector3(-.06,0,.6-j*.9),5)
				g.box(p+Vector3(0,0,.012),Vector3(.13,.022,.014),raw,Vector3(-.06,0,.6-j*.9))
			if dress:
				for z in [1,-1]:g.limb(Vector3(-.24,.56,.1*z),Vector3(.24,.24,.16*z),[[0,.09,.07],[.5,.09,.14],[1,.09,.07]],"dcd3b8",5)
				g.box(Vector3(0,.4,.25),Vector3(.1,.08,.02),"9a2a20")
		"left":
			if dress or hurt>1:
				for j in 4:g.solid(Vector3(0,-.13-.045*j,0),Vector3(.2-.008*j,.04,.21-.008*j),"e2d9bf" if j%2 else "c9bd9c",1.,Vector3(0,0,.12))
				g.box(Vector3(.04,-.2,.1),Vector3(.07,.08,.02),"9a2a20")
			elif hurt:g.solid(Vector3(.05,-.17,.075),Vector3(.09,.13,.05),raw,.5)
		"thigh":
			if hurt or dress:
				for j in 3:g.solid(Vector3(0,-.17-.05*j,-.004),Vector3(.235-.012*j,.044,.25-.012*j),"e2d9bf" if j%2==0 else "c9bd9c",1.,Vector3(.08,0,.1))
				g.box(Vector3(.02,-.22,.125),Vector3(.08,.08,.02),"9a2a20")
		"head":
			if hurt>1 or dress>1:
				for j in 2:g.solid(Vector3(0,.115+.045*j,-.002),Vector3(.35,.05,.365),"e2d9bf" if j else "cfc4a5",1.,Vector3(.05,0,.12*(1 if j else -1)),10)
				g.box(Vector3(.1,.12,.17),Vector3(.08,.06,.03),"9a2a20",Vector3(0,.4,0))
