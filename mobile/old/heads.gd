extends RefCounted
# Faces, hair, hats and masks. Model space: +Z is the face, crown near y .25.
const T=preload("res://old/tailor.gd")
const A=preload("res://old/attire.gd")
const Flesh=preload("res://old/flesh.gd")
const Old=preload("res://old/art/headgear.gd")
const DARK="252831"

static func face(g,tone,brow="392b25",beard=""):
	g.loft([[-.172,.12,.15,.082],[-.135,.2,.21,.066],[-.06,.258,.282,.03],[.02,.288,.312,.006],[.11,.306,.324,0],[.181,.276,.29,-.02],[.226,.15,.18,-.027]],tone,12)
	g.solid(Vector3(0,-.15,.1),Vector3(.12,.05,.13),T.shade(tone,.06),1.3,Vector3.ZERO,8)
	for s in [-1,1]:
		g.solid(Vector3(.083*s,-.04,.116),Vector3(.1,.09,.1),T.shade(tone,.05),1.1,Vector3(0,0,.25*s),6)
		g.solid(Vector3(.155*s,.02,-.005),Vector3(.045,.1,.07),T.shade(tone,.08),.9)
		g.solid(Vector3(.067*s,.03,.152),Vector3(.09,.052,.04),"2c1f1b",.9,Vector3(0,.3*s,0),7)
		g.solid(Vector3(.067*s,.028,.17),Vector3(.054,.026,.016),"e9e2d2",.9,Vector3(0,.3*s,0),6)
		g.solid(Vector3(.063*s,.028,.179),Vector3(.022,.025,.01),"241c1a",1.,Vector3.ZERO,6)
		g.box(Vector3(.07*s,.068,.164),Vector3(.092,.02,.03),brow,Vector3(0,.3*s,-.12*s))
	g.solid(Vector3(0,-.012,.178),Vector3(.056,.085,.07),T.shade(tone,-.05),.42)
	g.box(Vector3(0,-.086,.163),Vector3(.09,.014,.02),T.shade(tone,.42))
	if beard:
		g.loft([[-.19,.12,.15,.09],[-.14,.23,.23,.066],[-.085,.262,.262,.044],[-.05,.268,.25,.026]],beard,10)
		g.box(Vector3(0,-.084,.183),Vector3(.09,.016,.02),T.shade(tone,.35))

static func hair(g,c,style):
	g.loft([[.075,.31,.27,-.045],[.14,.345,.35,-.022],[.21,.29,.3,-.025],[.255,.15,.17,-.03]],c,10)
	for j in 12:
		var a=j*2.4
		g.solid(Vector3(.12*cos(a),.17+.035*cos(j*3.1),-.02+.12*sin(a)),Vector3(.085,.11,.11),T.shade(c,-.05*(j%3)),.5,Vector3(.3*sin(a),-.4,-.3*cos(a)),5)
	match style:
		"ponytail":
			g.solid(Vector3(0,.06,-.15),Vector3(.29,.26,.12),c,.9)
			var from=g.mark()
			g.cord([Vector3(0,.16,-.19),Vector3(0,.12,-.32),Vector3(0,-.06,-.37),Vector3(.01,-.24,-.34)],.062,c,.35,6)
			g.flex(from,func(v):return clampf((.12-v.y)*2.,0.,1.))
			g.solid(Vector3(0,.15,-.2),Vector3(.1,.05,.05),"b8433c")
		"bun":
			g.solid(Vector3(0,.05,-.14),Vector3(.3,.24,.14),c,.9)
			g.ball(Vector3(0,.25,-.13),Vector3(.17,.15,.17),T.shade(c,-.08))
		"short":g.solid(Vector3(0,.03,-.13),Vector3(.29,.19,.12),T.shade(c,.1),1.05)

static func cap(g,c,k,back=false):
	var z=-1. if back else 1.
	g.loft([[.075,.352,.366,-.01],[.15,.36,.372,-.014],[.225,.29,.31,-.02],[.262,.13,.15,-.02]],c,10)
	g.solid(Vector3(0,.092,.235*z),Vector3(.29,.026,.2),T.shade(c,.14),.9,Vector3(.16*z,0,0))
	g.box(Vector3(0,.165,.178*z),Vector3(.12,.075,.03),k,Vector3(-.2*z,0,0))
	g.solid(Vector3(0,.272,-.02),Vector3(.04,.025,.04),k)

static func hood(g,c,deep=1.,peak=0.):
	g.loft([[-.17,.36,.32,-.075],[-.06,.41,.4,-.075],[.08,.43,.44,-.05],[.2,.395,.42,-.045],[.29,.27,.31,-.065-.04*peak],[.33+.05*peak,.1,.13,-.09-.09*peak]],c,10)
	# Lip of the opening, so the face sits in shade.
	for s in [-1,1]:g.solid(Vector3(.175*s,.02,.115),Vector3(.075,.33,.17*deep),T.shade(c,-.08),.9,Vector3(0,.2*s,-.1*s),6)
	g.solid(Vector3(0,.205,.125),Vector3(.33,.08,.18*deep),T.shade(c,-.08),.8,Vector3(.24,0,0),6)

static func draw(g,o,rank):
	var tone=A.skin(o)
	var c=A.cloth(o.c,rank)
	var k=o.k
	var mane=A.HAIRS[o.get("hair",0)]
	var style=o.head
	# A grown body brings its own face.
	if style not in ["great","hazmat","skull","mutant"] and not Flesh.on:face(g,tone,mane,mane if style in ["horns","mohawk","boonie","bandana","straw","fire"] else "")
	match style:
		"goggles":
			Old.shell(g,T.shade(c,-.05) if rank<2 else c)
			g.box(Vector3(0,.33,-.02),Vector3(.09,.03,.3),k)
			for s in [-1,1]:
				g.rod(Vector3(.098*s,.205,.2),Vector3(.098*s,.21,.275),.094,DARK,.97,8)
				g.rod(Vector3(.098*s,.21,.275),Vector3(.098*s,.21,.284),.07,"7fa3ab",.9,8)
				g.box(Vector3(.17*s,-.03,.03),Vector3(.02,.18,.035),"3a332c",Vector3(.25,0,0))
		"pilot":
			g.loft([[.05,.35,.36,-.012],[.14,.375,.385,-.014],[.23,.29,.32,-.022],[.275,.13,.15,-.03]],"4d3524",10)
			for s in [-1,1]:
				g.solid(Vector3(.18*s,.01,-.03),Vector3(.075,.22,.15),"4d3524",.9)
				g.rod(Vector3(.19*s,.03,-.02),Vector3(.235*s,.03,-.02),.07,"8a867a",.9,8)
			g.box(Vector3(0,.15,.172),Vector3(.3,.05,.05),k)
			Old.goggles(g,"8ec0c8",.17)
			g.cord([Vector3(.21,.0,.0),Vector3(.2,-.09,.13),Vector3(.09,-.09,.24)],.011,DARK)
		"hardhat":
			hair(g,mane,"short")
			g.loft([[.1,.43,.46,0],[.2,.42,.45,-.005],[.29,.33,.37,-.01],[.335,.18,.22,-.015]],k if rank<2 else c,10)
			g.solid(Vector3(0,.108,.035),Vector3(.55,.035,.62),k if rank<2 else c,.94,Vector3.ZERO,10)
			g.box(Vector3(0,.325,-.01),Vector3(.075,.05,.4),T.shade(k,.24))
			for s in [-1,1]:g.box(Vector3(.13*s,.28,-.01),Vector3(.045,.05,.34),T.shade(k,.24),Vector3(0,0,-.4*s))
			g.box(Vector3(0,.2,.235),Vector3(.13,.1,.06),DARK)
			g.box(Vector3(0,.2,.27),Vector3(.09,.07,.02),T.glow("fff0b0",.9))
			for s in [-1,1]:g.rod(Vector3(.16*s,.02,0),Vector3(.23*s,.02,0),.075,"b03b2a",1.,8)
		"visor":
			hair(g,mane,"short")
			hood(g,T.shade(c,.1),.7)
			g.box(Vector3(0,.045,.2),Vector3(.4,.17,.13),DARK)
			g.box(Vector3(0,.055,.272),Vector3(.35,.1,.02),T.glow(k,.85))
			for s in [-1,1]:
				g.rod(Vector3(.19*s,.03,-.01),Vector3(.27*s,.03,-.01),.1,DARK,1.,8)
				g.rod(Vector3(.27*s,.03,-.01),Vector3(.285*s,.03,-.01),.07,T.glow(k,.7),1.,8)
			var from=g.mark()
			for s in [-1,1]:g.rod(Vector3(.25*s,.1,-.04),Vector3(.33*s,.52,-.13),.014,PALE,.5)
			g.flex(from,func(v):return (v.y-.2)*1.2)
		"peaked":
			hair(g,mane,"short")
			g.loft([[.09,.34,.36,-.005],[.16,.36,.38,-.005]],"8e2f26",10)
			g.solid(Vector3(0,.235,-.02),Vector3(.38,.15,.4),c,1.36,Vector3(-.17,0,0),10)
			g.solid(Vector3(0,.318,-.035),Vector3(.58,.035,.58),T.shade(c,-.08),.9,Vector3(-.17,0,0),10)
			g.solid(Vector3(0,.095,.2),Vector3(.31,.03,.2),"17181b",.9,Vector3(.3,0,0))
			g.box(Vector3(0,.232,.21),Vector3(.11,.1,.03),k,Vector3(-.2,0,.785))
			g.rod(Vector3(-.16,.135,.16),Vector3(.16,.135,.16),.016,k)
			for s in [-1,1]:g.solid(Vector3(.05*s,-.062,.186),Vector3(.085,.03,.03),mane,.7,Vector3(0,0,-.25*s),5)
		"great":
			g.loft([[-.21,.36,.38,.0],[-.08,.4,.43,.0],[.1,.42,.45,-.005],[.22,.37,.4,-.015],[.3,.24,.27,-.025]],c,10)
			g.box(Vector3(0,.05,.215),Vector3(.35,.075,.05),"14161a")
			g.box(Vector3(0,.052,.236),Vector3(.29,.03,.02),T.glow(k,.9))
			g.solid(Vector3(0,-.09,.205),Vector3(.3,.17,.09),T.shade(c,.2),.9)
			for j in 4:g.box(Vector3(-.09+.06*j,-.09,.255),Vector3(.025,.11,.02),DARK)
			g.box(Vector3(0,.27,.0),Vector3(.07,.12,.42),T.shade(c,-.15),Vector3(-.06,0,0))
			for s in [-1,1]:
				g.solid(Vector3(.21*s,.03,-.02),Vector3(.09,.2,.2),STEEL,.85)
				g.solid(Vector3(.125*s,.16,.2),Vector3(.13,.05,.08),T.shade(c,-.1),.9,Vector3(.2,0,.16*s))
		"mutant":
			g.loft([[-.2,.2,.23,.1],[-.14,.3,.29,.075],[-.05,.31,.32,.03],[.05,.32,.34,.0],[.15,.34,.35,-.03],[.24,.24,.27,-.05],[.28,.12,.14,-.06]],tone,11)
			for s in [-1,1]:
				g.solid(Vector3(.075*s,.05,.155),Vector3(.13,.06,.07),T.shade(tone,.22),.8,Vector3(.2,0,-.25*s),6)
				g.box(Vector3(.075*s,.022,.176),Vector3(.066,.03,.02),T.glow(k,1.),Vector3(0,0,.18*s))
				g.cord([Vector3(.13*s,.18,.03),Vector3(.24*s,.26,.02),Vector3(.27*s,.4,.09)],.05,BONE,.1,6)
				g.spike(Vector3(.09*s,-.14,.2),Vector3(.11*s,-.02,.25),.025,BONE)
				g.solid(Vector3(.17*s,.03,-.03),Vector3(.05,.13,.1),T.shade(tone,.12),.4,Vector3(0,0,-.5*s),5)
			for j in 5:g.box(Vector3(-.075+.037*j,-.13,.232),Vector3(.022,.045,.02),BONE)
			g.solid(Vector3(0,-.115,.19),Vector3(.2,.03,.05),"3a1714")
			for j in 4:g.ball(Vector3(-.1+.06*j,.24-.03*(j%2),-.1),Vector3.ONE*(.075+.02*(j%2)),T.glow(k,.45),6)
		"ghillie":
			hair(g,mane,"short")
			hood(g,c,1.25)
			for j in 22:
				var a=j*2.4
				var h=.31-.36*fmod(j*.618,1.)
				var r=.235*sqrt(maxf(.15,1.-pow((h-.05)/.33,2.)))
				if cos(a)>.55 and h<.16:continue
				g.solid(Vector3(sin(a)*r,h,cos(a)*r-.05),Vector3(.09,.2,.07),["606434","8c8640","39462d","6f5d33"][j%4],.15,Vector3(cos(a)*1.15,0,-sin(a)*1.15+.2),5)
			g.solid(Vector3(0,-.085,.13),Vector3(.25,.13,.16),T.shade(c,.35),.9)
			g.rod(Vector3(-.068,.034,.17),Vector3(-.068,.034,.27),.05,DARK,1.1,8)
			g.rod(Vector3(-.068,.034,.27),Vector3(-.068,.034,.278),.04,T.glow("d59842",.6),1.,8)
		"blast":
			g.loft([[-.08,.42,.42,-.02],[.06,.46,.47,-.015],[.2,.44,.45,-.02],[.3,.33,.35,-.03],[.35,.18,.2,-.04]],c,10)
			g.solid(Vector3(0,.03,.2),Vector3(.36,.24,.09),DARK,1.02,Vector3(-.1,0,0))
			g.solid(Vector3(0,.035,.23),Vector3(.3,.17,.07),"8fb5b2" if rank<3 else k,1.02,Vector3(-.1,0,0))
			g.box(Vector3(-.07,.07,.268),Vector3(.1,.02,.01),"e6eee2",Vector3(-.1,0,.3))
			for j in 3:g.box(Vector3(-.12+.12*j,.3,.04),Vector3(.055,.05,.3),k if j%2 else DARK)
			for s in [-1,1]:g.rod(Vector3(.215*s,.03,.02),Vector3(.26*s,.03,.02),.075,STEEL,1.,8)
		"medic":
			hair(g,mane,"short")
			Old.shell(g,"e2decd" if rank<2 else c)
			g.cross(Vector3(0,.23,.235),.13,"c23327",Vector3(-.35,0,0))
			g.cross(Vector3(0,.352,-.03),.2,"c23327",Vector3(PI*.5,0,0))
			for s in [-1,1]:g.cross(Vector3(.247*s,.2,-.01),.11,"c23327",Vector3(0,PI*.5,0))
			g.solid(Vector3(0,-.09,.155),Vector3(.24,.12,.13),"a9c9c4",.94)
			for s in [-1,1]:g.box(Vector3(.14*s,-.05,.06),Vector3(.01,.02,.2),"d9e5dd",Vector3(.15,0,0))
		"horns":
			for j in 6:g.solid(Vector3(0,.23+.05*sin(j*.7+.6),.14-.07*j),Vector3(.075,.2,.12),"7e2f1f" if j%2 else "5a2017",.35,Vector3(-.4-.14*j,0,0),5)
			g.solid(Vector3(0,.115,0),Vector3(.33,.06,.35),"57432e")
			for s in [-1,1]:
				g.rod(Vector3(.15*s,.13,.02),Vector3(.21*s,.15,.02),.065,STEEL,.9,7)
				g.cord([Vector3(.19*s,.15,.02),Vector3(.37*s,.19,.04),Vector3(.49*s,.37,.08),Vector3(.43*s,.56,.15)],.075,BONE,.1,6)
				g.box(Vector3(.09*s,-.01,.165),Vector3(.03,.13,.02),"b5321f",Vector3(0,.35*s,.14*s))
		"skull":
			hood(g,c,1.35,1.)
			g.loft([[-.15,.15,.12,.12],[-.08,.2,.16,.1],[0,.26,.2,.08],[.1,.28,.22,.07],[.18,.2,.16,.06]],BONE,10)
			for s in [-1,1]:
				g.solid(Vector3(.064*s,.03,.172),Vector3(.085,.085,.05),"1b1519",.9,Vector3.ZERO,7)
				g.box(Vector3(.064*s,.028,.2),Vector3(.035,.03,.012),T.glow(k,1.))
			g.solid(Vector3(0,-.03,.178),Vector3(.04,.05,.03),"1b1519",.3,Vector3.ZERO,5)
			for j in 5:g.box(Vector3(-.052+.026*j,-.105,.183),Vector3(.018,.055,.02),"efe2c0")
			g.box(Vector3(0,-.105,.176),Vector3(.13,.012,.03),"2a1f22")
		"hazmat":
			g.loft([[-.24,.4,.38,-.01],[-.1,.45,.45,-.005],[.08,.47,.49,-.01],[.22,.4,.43,-.02],[.31,.22,.25,-.03]],c,10)
			g.solid(Vector3(0,.055,.215),Vector3(.33,.23,.07),DARK,.96,Vector3(-.12,0,0))
			g.solid(Vector3(0,.06,.24),Vector3(.275,.17,.06),"b9d8bb",.96,Vector3(-.12,0,0))
			g.box(Vector3(-.06,.09,.273),Vector3(.09,.025,.01),"f2f7e6",Vector3(-.12,0,.3))
			g.solid(Vector3(0,-.11,.225),Vector3(.15,.12,.1),DARK,.9)
			for s in [-1,1]:
				g.rod(Vector3(.07*s,-.12,.24),Vector3(.18*s,-.16,.3),.068,"6d7252",1.05,8)
				g.rod(Vector3(.18*s,-.16,.3),Vector3(.19*s,-.163,.306),.05,k,1.,8)
			g.box(Vector3(0,.23,.02),Vector3(.05,.17,.44),T.shade(c,.35),Vector3(-.05,0,0))
		"ninja":
			hood(g,c,.85,.35)
			g.solid(Vector3(0,-.075,.12),Vector3(.28,.17,.2),T.shade(c,.34),.95)
			g.box(Vector3(0,.035,.178),Vector3(.24,.035,.03),T.glow(k,.85))
			g.solid(Vector3(0,.235,.14),Vector3(.09,.15,.05),PALE,.2,Vector3(-.5,0,0),5)
		"tech":
			hair(g,"2b3440","short")
			g.solid(Vector3(0,.2,-.03),Vector3(.12,.16,.36),"4f5d68",.8)
			for j in 4:g.box(Vector3(0,.29,.09-.08*j),Vector3(.15,.03,.03),T.glow(k,.9))
			Old.goggles(g,k,.035)
			g.box(Vector3(0,.04,.262),Vector3(.3,.03,.012),T.glow(k,.9))
			for s in [-1,1]:
				g.rod(Vector3(.155*s,.02,0),Vector3(.25*s,.02,0),.1,DARK,1.,8)
				g.rod(Vector3(.25*s,.02,0),Vector3(.262*s,.02,0),.07,T.glow(k,.9),1.,8)
				g.solid(Vector3(.225*s,.2,-.05),Vector3(.045,.26,.1),PALE,.35,Vector3(-.3,0,-.16*s),5)
			g.cord([Vector3(.1,.02,-.16),Vector3(.13,-.1,-.2),Vector3(.1,-.22,-.16)],.022,T.glow(k,.4))
		"boonie":
			g.loft([[.09,.35,.37,-.01],[.18,.35,.37,-.014],[.25,.28,.3,-.02]],c,10)
			g.solid(Vector3(0,.1,.005),Vector3(.62,.035,.64),T.shade(c,.1),.93,Vector3(.05,0,-.04),11)
			g.solid(Vector3(0,.145,0),Vector3(.365,.045,.385),k,1.,Vector3.ZERO,10)
			g.solid(Vector3(0,-.1,.13),Vector3(.27,.15,.19),"7c3b2d",.92)
			for s in [-1,1]:
				g.rod(Vector3(.067*s,.185,.18),Vector3(.067*s,.19,.215),.052,DARK,1.,8)
				g.rod(Vector3(.067*s,.19,.215),Vector3(.067*s,.19,.22),.04,"a8894b",1.,8)
		"stetson":
			# The brim is the class: from above it hides the shoulders.
			g.solid(Vector3(0,.105,.0),Vector3(1.02,.034,.96),T.shade(c,.12),.97,Vector3(.06,0,-.05),14)
			for s in [-1,1]:g.solid(Vector3(.465*s,.145-.025*s,0),Vector3(.14,.06,.62),T.shade(c,.05),.7,Vector3(0,0,.5*s),6)
			g.loft([[.11,.38,.42,-.005],[.22,.36,.4,-.01],[.36,.3,.35,-.02],[.39,.2,.28,-.02]],c,10)
			g.box(Vector3(0,.39,-.02),Vector3(.05,.03,.26),T.shade(c,.4))
			g.solid(Vector3(0,.145,-.005),Vector3(.372,.05,.412),k,1.,Vector3.ZERO,10)
			g.box(Vector3(.17,.2,.1),Vector3(.015,.13,.09),"f0e8d2",Vector3(.2,.35,-.2))
			for s in [-1,1]:g.solid(Vector3(.045*s,-.062,.186),Vector3(.09,.026,.03),mane,.5,Vector3(0,0,.3*s),5)
		"steel":
			hair(g,mane,"short")
			g.loft([[.06,.42,.45,-.01],[.17,.41,.45,-.01],[.27,.31,.35,-.02],[.32,.16,.2,-.03]],T.shade(c,-.04),10)
			g.solid(Vector3(0,.075,.02),Vector3(.45,.03,.5),T.shade(c,.2),.95,Vector3.ZERO,10)
			for j in 8:g.box(Vector3(.17*sin(j*2.4),.2+.05*cos(j*2.),.18*cos(j*2.4)),Vector3(.1,.04,.05),"6c7346" if j%2 else "46482f",Vector3(0,j*2.4,.2))
			for s in [-1,1]:g.box(Vector3(.155*s,-.04,.05),Vector3(.018,.2,.03),"3a332c",Vector3(.3,0,0))
		"beret":
			hair(g,mane,"short")
			g.solid(Vector3(0,.12,0),Vector3(.35,.05,.37),DARK)
			g.solid(Vector3(-.05,.19,-.01),Vector3(.45,.1,.44),k,.7,Vector3(0,0,.22),10)
			g.box(Vector3(.09,.18,.165),Vector3(.07,.08,.03),"d8b85c")
		"bandana":
			g.loft([[.07,.335,.35,-.005],[.16,.34,.355,-.01],[.23,.24,.27,-.02]],k,10)
			for s in [-1,1]:g.cloth([[Vector3(.02*s,.12,-.18),Vector3(.02*s+.05,.12,-.18)],[Vector3(.06*s,.05,-.28),Vector3(.06*s+.06,.06,-.28)],[Vector3(.1*s,-.05,-.34),Vector3(.1*s+.05,-.04,-.34)]],k,1.)
		"mask","scrubs":
			hair(g,mane,"short")
			if style=="mask":
				Old.shell(g,c)
				Old.mask(g,"3a3c38")
				Old.goggles(g,"d08a3a",.03)
			else:
				g.loft([[.08,.335,.35,-.01],[.17,.35,.37,-.02],[.26,.22,.25,-.03]],"6fa7a0",10)
				g.solid(Vector3(0,-.09,.15),Vector3(.24,.13,.14),"b9d5cf",.94)
				g.cross(Vector3(0,.17,.178),.09,"c23327",Vector3(-.2,0,0))
		"riot":
			hair(g,mane,"short")
			Old.shell(g,c)
			g.solid(Vector3(0,.0,.245),Vector3(.38,.3,.03),"7fa0a6",.92,Vector3(-.08,0,0))
			g.box(Vector3(0,.16,.24),Vector3(.42,.05,.05),DARK)
			g.box(Vector3(-.08,.05,.265),Vector3(.13,.02,.01),"e6eee2",Vector3(-.08,0,.3))
		"headset","nods":
			hair(g,mane,"short")
			if style=="nods":
				g.loft([[.03,.4,.42,-.02],[.16,.4,.42,-.015],[.26,.3,.33,-.02],[.3,.15,.18,-.03]],c,10)
				g.box(Vector3(0,.19,.21),Vector3(.09,.1,.06),DARK)
				for x in [-.12,-.045,.045,.12]:
					g.rod(Vector3(x,.045,.18),Vector3(x*1.15,.045,.3),.036,DARK,1.1,7)
					g.rod(Vector3(x*1.15,.045,.3),Vector3(x*1.15,.045,.307),.03,T.glow(k,1.),1.,7)
			for s in [-1,1]:g.rod(Vector3(.15*s,.01,-.01),Vector3(.23*s,.01,-.01),.09,DARK if style=="nods" else "4a4f3a",1.,8)
			if style=="headset":g.cord([Vector3(-.2,.05,-.01),Vector3(-.15,.24,-.01),Vector3(0,.29,-.01),Vector3(.15,.24,-.01),Vector3(.2,.05,-.01)],.03,DARK)
			g.cord([Vector3(.2,-.03,.02),Vector3(.18,-.1,.13),Vector3(.07,-.09,.22)],.012,DARK)
		"cap":
			hair(g,mane,"short")
			cap(g,c,k)
		"ponytail","bun":hair(g,mane,style)
		"straw":
			g.loft([[.1,.35,.37,0],[.2,.33,.35,-.01],[.27,.22,.25,-.01]],"cda85c",10)
			g.solid(Vector3(0,.105,0),Vector3(.68,.03,.7),"b8924a",.95,Vector3(.04,0,.03),12)
			g.solid(Vector3(0,.15,0),Vector3(.36,.04,.38),"8b3a2c",1.,Vector3.ZERO,10)
		"welder":
			hair(g,mane,"short")
			g.loft([[.12,.33,.35,-.012],[.21,.27,.3,-.02],[.26,.13,.15,-.03]],"4a4136",9)
			g.loft([[-.22,.24,.16,.15],[-.1,.36,.24,.13],[.08,.39,.25,.12],[.2,.31,.2,.09]],T.shade(c,.3),8)
			g.box(Vector3(0,.055,.262),Vector3(.25,.115,.03),"15181a",Vector3(-.1,0,0))
			g.box(Vector3(0,.055,.279),Vector3(.2,.075,.012),T.glow("5fc46a",.75),Vector3(-.1,0,0))
			for s in [-1,1]:
				g.rod(Vector3(.17*s,.11,-.02),Vector3(.235*s,.11,-.02),.055,"8a867a",1.,8)
				g.box(Vector3(.12*s,-.1,.245),Vector3(.05,.02,.02),"8a867a",Vector3(0,0,.4*s))
			g.box(Vector3(.06,.17,.215),Vector3(.12,.03,.02),k,Vector3(-.3,0,.2))
		"beanie":
			g.loft([[.04,.35,.36,-.01],[.12,.36,.37,-.012],[.22,.29,.31,-.025],[.29,.12,.14,-.04]],k,10)
			g.solid(Vector3(0,.085,-.008),Vector3(.375,.075,.385),T.shade(k,.2),.98,Vector3.ZERO,10)
		"bike":
			hair(g,mane,"short")
			g.loft([[.1,.34,.42,-.02],[.19,.33,.43,-.035],[.27,.24,.34,-.06],[.31,.1,.2,-.08]],k,8)
			for x in [-.09,0,.09]:g.box(Vector3(x,.285-absf(x)*.25,-.05),Vector3(.035,.05,.36),DARK,Vector3(.1,0,0))
			for s in [-1,1]:g.box(Vector3(.155*s,-.04,.04),Vector3(.016,.22,.03),"2a2a2c",Vector3(.3,0,0))
		"glasses":
			hair(g,mane,"short")
			for s in [-1,1]:
				g.solid(Vector3(.068*s,.03,.198),Vector3(.1,.09,.02),DARK,1.,Vector3.ZERO,8)
				g.solid(Vector3(.068*s,.03,.206),Vector3(.075,.066,.016),"cfe6e2",1.,Vector3.ZERO,8)
				g.box(Vector3(.145*s,.035,.1),Vector3(.012,.018,.2),DARK)
		"fire":
			g.loft([[.09,.38,.42,0],[.2,.36,.4,-.005],[.3,.25,.29,-.01]],"a3281f",10)
			g.solid(Vector3(0,.1,-.045),Vector3(.52,.035,.74),"8b2018",.94,Vector3(-.12,0,0),10)
			for a in 4:g.box(Vector3(0,.26,-.005),Vector3(.045,.09,.4),"b8372b",Vector3(0,a*PI*.25,0))
			g.solid(Vector3(0,.22,.2),Vector3(.15,.19,.04),"e2bb52",.5,Vector3(-.2,0,0),6)
		"hood":
			hair(g,mane,"short")
			hood(g,c,1.,.7)
		"mohawk":
			for j in 7:g.solid(Vector3(0,.25+.045*sin(j*.55+.5),.14-.055*j),Vector3(.05,.22,.1),"c0392b" if j%2 else "8f261d",.3,Vector3(-.3-.16*j,0,0),5)
			g.box(Vector3(.09,-.02,.165),Vector3(.02,.13,.02),"7a2a22",Vector3(0,.35,.3))
		"bald":
			g.loft([[-.04,.3,.2,-.06],[.06,.315,.24,-.06]],"77716a",10)
			for s in [-1,1]:g.solid(Vector3(.045*s,-.062,.186),Vector3(.09,.03,.03),"77716a",.6,Vector3(0,0,-.2*s),5)
	if rank==1 and style not in ["bald","mutant"]:
		for s in [-1,1]:g.box(Vector3(.06*s,.345,-.03),Vector3(.035,.03,.26),"efe3bd")
	if rank>=2:
		# A crest from front to back tells a veteran at any camera angle.
		var metal="8a8f90" if rank==2 else "dba93f"
		for j in 4+rank:g.solid(Vector3(0,.35+.03*sin(j*.8),.13-.065*j),Vector3(.045,.1+.04*float(rank==3),.075),metal,.4,Vector3(-.25-.08*j,0,0),5)
		for s in [-1,1]:g.solid(Vector3(.225*s,.12,-.02),Vector3(.045,.12,.16),metal,.8)
const PALE="777c7b"
const STEEL="5d6265"
const BONE="d9c49a"
