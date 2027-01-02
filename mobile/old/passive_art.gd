extends RefCounted
# One small model per passive item, drawn once for the painted icon sheet
# (qa/item_sheet.gd) and light enough to hang on a character. Ids follow
# Passives.LOOT, corrupted items follow at PACT+id. Centred, about one unit tall.
const Geo=preload("res://old/geometry.gd")
const PACT=30
const TOTAL=38
const STEEL="8b949a"
const DARK="2b2e33"
const BRASS="d0a045"
const COPPER="bd6f3a"
const CLOTH="6f7347"
const STRAP="4a3a2a"
const BONE="d9cba6"
const RED="b5352a"
const VIOLET="6d3a86"
const GORE="7d2130"

static func paint(id):
	if id in [3,14,21,23]:return Geo.Paint.UNIFORM
	if id in [27,PACT+1,PACT+2,PACT+6,PACT+7]:return Geo.Paint.MUTATION
	return Geo.Paint.MACHINE

static func round_(m,p,k,tip,shell=BRASS):
	# A cartridge standing on its rim.
	m.rod(p,p+Vector3(0,.05*k,0),.115*k,shell,1.,10)
	m.rod(p+Vector3(0,.05*k,0),p+Vector3(0,.09*k,0),.088*k,shell,1.,10)
	m.rod(p+Vector3(0,.09*k,0),p+Vector3(0,.56*k,0),.112*k,shell,.97,10)
	m.rod(p+Vector3(0,.56*k,0),p+Vector3(0,.64*k,0),.106*k,shell,.72,10)
	m.loft([[p.y+.63*k,.15*k,.15*k,p.z,p.x],[p.y+.78*k,.15*k,.15*k,p.z,p.x],[p.y+.92*k,.095*k,.095*k,p.z,p.x],[p.y+.99*k,.02*k,.02*k,p.z,p.x]],tip,10)

static func coil(m,a,b,r,turns,tint,w=.035):
	var axis=(b-a).normalized()
	var u=axis.cross(Vector3.RIGHT if absf(axis.x)<.8 else Vector3.UP).normalized()
	var v=axis.cross(u)
	var last=a+u*r
	for i in range(1,turns*8+1):
		var t=TAU*i/8.
		var p=a.lerp(b,i/float(turns*8))+(u*cos(t)+v*sin(t))*r
		m.rod(last,p,w,tint,1.,5)
		last=p

static func ringed(m,p,r,w,tint,n=14,axis=Basis()):
	for i in n:
		var a=axis*Vector3(cos(TAU*i/n),sin(TAU*i/n),0)*r
		var b=axis*Vector3(cos(TAU*(i+1)/n),sin(TAU*(i+1)/n),0)*r
		m.rod(p+a,p+b,w,tint,1.,6)

static func plate(m,tint,edge):
	m.solid(Vector3.ZERO,Vector3(.78,.16,.98),edge,1.,Vector3(PI*.5,0,0))
	m.solid(Vector3(0,.01,.07),Vector3(.68,.1,.88),tint,.9,Vector3(PI*.5,0,0))

static func draw(m,id):
	match id:
		0:
			for i in 3:round_(m,Vector3(-.31+.31*i,-.5+.05*(i%2),.09*(i%2)),1.02,"b06a42")
			m.box(Vector3(0,-.27,.1),Vector3(.93,.11,.09),DARK)
		1:
			m.solid(Vector3(0,-.06,0),Vector3(.36,.86,.24),"4c5357",.98,Vector3(0,0,-.16))
			for i in 3:m.box(Vector3(-.04+.02*i,-.22+.18*i,.125),Vector3(.3,.045,.03),STEEL,Vector3(0,0,-.16))
			m.solid(Vector3(-.075,-.5,0),Vector3(.45,.1,.31),RED,1.,Vector3(0,0,-.16))
			for i in 2:m.rod(Vector3(-.05+.03*i,.38+.075*i,0),Vector3(.26+.03*i,.43+.075*i,0),.05,BRASS,.55,8)
		2:
			m.rod(Vector3(-.5,0,0),Vector3(.36,.0,0),.13,DARK,1.,12)
			m.rod(Vector3(.3,0,0),Vector3(.54,0,0),.2,"3a4046",1.06,14)
			m.rod(Vector3(-.56,0,0),Vector3(-.34,0,0),.17,"3a4046",.94,14)
			m.rod(Vector3(.541,0,0),Vector3(.555,0,0),.165,"66b8d6",1.,14)
			m.rod(Vector3(-.02,.1,0),Vector3(-.02,.26,0),.09,STEEL,1.,10)
			m.rod(Vector3(-.02,0,.1),Vector3(-.02,0,.25),.08,STEEL,1.,10)
			for x in [-.2,.17]:
				m.box(Vector3(x,-.18,0),Vector3(.09,.2,.2),STEEL)
			m.box(Vector3(-.01,-.3,0),Vector3(.66,.07,.17),DARK)
		3:
			m.solid(Vector3(0,-.06,0),Vector3(.62,.72,.3),"e6e0cd",.96)
			m.solid(Vector3(0,.34,0),Vector3(.3,.13,.22),"cfc7ae",.9)
			m.rod(Vector3(0,.38,0),Vector3(0,.55,0),.1,"4b8f98",.82,10)
			for i in 2:m.box(Vector3(0,-.05,.16),Vector3(.13,.4,.04),RED,Vector3(0,0,i*PI*.5))
			m.box(Vector3(0,-.4,.02),Vector3(.64,.08,.32),"4b8f98")
		4:
			m.loft([[-.5,.5,.24,0],[-.3,.74,.3,.02],[.05,.8,.33,.03],[.24,.66,.3,.01],[.36,.6,.26,-.02]],"505848",10)
			for s in [-1,1]:
				m.solid(Vector3(.26*s,.42,-.02),Vector3(.17,.26,.25),"3b4236",.9)
				m.box(Vector3(.2*s,-.2,.17),Vector3(.24,.24,.09),"6a7156")
				m.box(Vector3(.2*s,-.1,.215),Vector3(.25,.07,.03),STRAP)
			m.solid(Vector3(0,.12,.18),Vector3(.52,.26,.1),"3b4236",.92)
			for i in 3:m.box(Vector3(0,.05+.07*i,.235),Vector3(.44,.026,.02),"767d60")
		5:
			m.rod(Vector3(0,-.38,0),Vector3(0,.27,0),.27,"33506e",1.,14)
			for y in [-.4,-.06,.27]:m.rod(Vector3(0,y-.03,0),Vector3(0,y+.03,0),.29,STEEL,1.,14)
			for s in [-1,1]:
				m.rod(Vector3(.12*s,.28,0),Vector3(.12*s,.52,0),.05,BRASS,1.,8)
				m.rod(Vector3(.12*s,.42,0),Vector3(.12*s,.48,0),.09,COPPER,1.,8)
			m.solid(Vector3(.02,.0,.27),Vector3(.16,.2,.04),"f3d55c",.2,Vector3(0,0,.25),4)
			m.solid(Vector3(-.03,-.17,.27),Vector3(.16,.2,.04),"f3d55c",.2,Vector3(0,0,PI+.25),4)
		6:
			for s in [-1,1]:
				m.rod(Vector3(.3*s,-.5,0),Vector3(.22*s,.4,0),.055,STEEL,1.,8)
				m.rod(Vector3(.22*s,.4,0),Vector3(.0,.52,0),.05,STEEL,1.,8)
				m.solid(Vector3(.29*s,-.06,.02),Vector3(.16,.18,.17),"c56a2e",.9)
			for y in [-.4,-.06,.24]:m.rod(Vector3(-.29+.03*y,y,0),Vector3(.29-.03*y,y,0),.038,"5b6266",1.,7)
			m.solid(Vector3(0,.22,.05),Vector3(.32,.28,.07),CLOTH,.9)
			m.box(Vector3(0,-.23,.05),Vector3(.44,.12,.05),STRAP)
		7:
			m.solid(Vector3(0,0,0),Vector3(.72,.12,.72),"2f6b4b",1.,Vector3(1.1,0,0),4)
			for i in 5:
				for s in [-1,1]:m.rod(Vector3(-.26+.13*i,.05-.17*s,.09*s+.02),Vector3(-.26+.13*i,.05-.21*s*1.9,.17*s),.022,BRASS,1.,5)
			for i in 5:
				for s in [-1,1]:m.rod(Vector3(.3*s,-.2+.1*i,-.1+.05*i),Vector3(.46*s,-.23+.1*i,-.12+.05*i),.022,BRASS,1.,5)
			m.solid(Vector3(0,.04,.08),Vector3(.36,.1,.36),DARK,.94,Vector3(1.1,0,0))
			m.box(Vector3(0,.09,.13),Vector3(.17,.03,.05),"7dea9c",Vector3(1.1,0,0))
			m.box(Vector3(0,.07,.14),Vector3(.05,.03,.17),"7dea9c",Vector3(1.1,0,0))
		8:
			for i in 2:round_(m,Vector3(-.2+.4*i,-.52,0),1.08,"a32c25")
			for i in 2:
				for j in 3:
					for k in 5:
						var a=TAU*(k+.5*j)/5.
						var p=Vector3(-.2+.4*i,.2+.1*j,0)
						var r=.08-.014*j
						m.rod(p+Vector3(cos(a),0,sin(a))*r,p+Vector3(cos(a)*(r+.085),-.07,sin(a)*(r+.085)),.026,"d8d2c4",.1,4)
		9:
			for i in 3:round_(m,Vector3(-.3+.3*i,-.52,.1*(i%2)),.98,"f7ecc9","7d5a37")
			for i in 3:
				m.solid(Vector3(-.3+.3*i,.41,.1*(i%2)),Vector3(.17,.24,.17),"ff8b2b",.1,Vector3(.1,i,.12*(i-1)),6)
				m.solid(Vector3(-.28+.3*i,.4,.12+.1*(i%2)),Vector3(.09,.16,.09),"ffe27a",.1,Vector3(0,i,0),5)
		10:
			m.rod(Vector3(0,-.48,0),Vector3(0,.2,0),.26,"3f7fa3",1.,14)
			m.rod(Vector3(0,.2,0),Vector3(0,.33,0),.26,"4b93b8",.5,14)
			m.rod(Vector3(0,.33,0),Vector3(0,.5,0),.11,STEEL,1.,10)
			m.rod(Vector3(-.17,.44,0),Vector3(.17,.44,0),.045,RED,1.,7)
			for y in [-.42,-.1,.14]:m.rod(Vector3(0,y,0),Vector3(0,y+.045,0),.277,"d7eef4",1.,14)
			for i in 9:m.solid(Vector3(cos(i*.7)*.25,-.12+.05*(i%3),sin(i*.7)*.25),Vector3(.13,.3+.08*(i%2),.1),"dff5fb",.1,Vector3(PI,i,0),5)
		11:
			m.rod(Vector3(0,-.46,0),Vector3(0,.18,0),.2,"6f9c32",1.,12)
			m.rod(Vector3(0,-.5,0),Vector3(0,-.44,0),.24,STEEL,1.,12)
			m.rod(Vector3(0,.18,0),Vector3(0,.27,0),.24,STEEL,1.,12)
			m.rod(Vector3(0,.27,0),Vector3(0,.5,0),.13,"3a3f33",.8,10)
			for i in 3:m.solid(Vector3(cos(i*2.1)*.13,-.2+.16*i,.15),Vector3(.09,.09,.09),"d4f268",.7)
			for s in [-1,1]:
				m.rod(Vector3(.23*s,-.47,0),Vector3(.23*s,.22,0),.025,STEEL,1.,6)
				m.rod(Vector3(.05*s,.5,.0),Vector3(.13*s,.32,.17),.03,BONE,.1,6)
		12:
			plate(m,"6d7780","3b4147")
			m.solid(Vector3(0,.05,.13),Vector3(.42,.08,.5),"87919a",.86,Vector3(PI*.5,0,0))
			for s in [-1,1]:
				for y in [-.36,.36]:m.rod(Vector3(.27*s,y,.06),Vector3(.27*s,y,.16),.05,STEEL,1.,8)
			m.rod(Vector3(-.2,.23,.17),Vector3(.02,.02,.19),.018,DARK,1.,4)
			m.rod(Vector3(.02,.02,.19),Vector3(.09,-.13,.19),.018,DARK,1.,4)
			m.solid(Vector3(.12,.12,.18),Vector3(.12,.05,.12),DARK,.7,Vector3(PI*.5,0,0),6)
		13:
			for s in [-1,1]:
				var x=.27*s
				coil(m,Vector3(x,-.42,0),Vector3(x,.12,0),.15,3,STEEL,.036)
				m.solid(Vector3(x,.2,.05),Vector3(.32,.13,.66),"3a2f27",.95)
				m.solid(Vector3(x,.27,.05),Vector3(.27,.06,.58),"7b5a3a",.95)
				m.solid(Vector3(x,-.48,.03),Vector3(.32,.09,.6),DARK,.97)
				m.box(Vector3(x,.32,.1),Vector3(.33,.05,.13),RED)
		14:
			m.solid(Vector3(0,-.13,0),Vector3(.72,.6,.4),"6d6a42",.9)
			m.solid(Vector3(0,.2,.03),Vector3(.7,.2,.43),"565433",.86)
			m.box(Vector3(0,.03,.215),Vector3(.13,.32,.03),STRAP)
			for i in 6:
				var a=-.9+.36*i
				m.solid(Vector3(sin(a)*.3,.36+.05*(i%2),.02*i-.05),Vector3(.11,.34,.05),STEEL if i%2 else "a9b0b0",.12,Vector3(.1*i,.3*i,-a*.8),4)
			m.box(Vector3(.26,-.2,.2),Vector3(.13,.18,.05),"8b8757")
		15:
			for s in [-1,1]:
				m.box(Vector3(.26*s,-.2,0),Vector3(.2,.42,.24),RED)
				m.box(Vector3(.26*s,-.43,0),Vector3(.21,.14,.25),"d4d8d6")
			for i in 8:
				var a=PI*i/8.
				var b=PI*(i+1)/8.
				m.rod(Vector3(cos(a)*.26,sin(a)*.3-.01,0),Vector3(cos(b)*.26,sin(b)*.3-.01,0),.125,RED,1.,8)
			m.solid(Vector3(-.05,-.42,.1),Vector3(.16,.06,.16),STEEL,1.,Vector3(.6,.3,.2),6)
			m.rod(Vector3(-.12,-.52,.05),Vector3(.13,-.36,.08),.03,"a7683b",1.,6)
			m.box(Vector3(.07,-.55,.06),Vector3(.12,.05,.1),STEEL,Vector3(.2,.7,.3))
		16:
			m.rod(Vector3(-.22,-.5,0),Vector3(-.22,.12,0),.17,"b7502c",1.,12)
			m.rod(Vector3(-.22,.12,0),Vector3(-.22,.22,0),.17,"b7502c",.45,12)
			m.rod(Vector3(-.22,.2,0),Vector3(-.22,.33,0),.07,BRASS,1.,8)
			m.rod(Vector3(-.2,.31,0),Vector3(.12,.42,0),.035,DARK,1.,6)
			m.rod(Vector3(.12,.42,0),Vector3(.36,.2,0),.045,STEEL,.8,8)
			m.rod(Vector3(.36,.2,0),Vector3(.4,.05,0),.06,BRASS,.5,8)
			m.solid(Vector3(.42,-.12,0),Vector3(.13,.32,.13),"67c9ff",.0,Vector3(0,0,PI-.1),7)
			m.solid(Vector3(.41,-.04,.03),Vector3(.07,.16,.07),"fff4c2",.0,Vector3(0,0,PI-.1),6)
			m.box(Vector3(.12,-.42,.0),Vector3(.52,.1,.3),"596066")
			m.box(Vector3(.36,-.36,.02),Vector3(.1,.03,.2),"ffb243")
		17:
			m.solid(Vector3(0,-.24,0),Vector3(.66,.44,.3),"4e5a43",.95)
			m.box(Vector3(-.13,-.22,.16),Vector3(.26,.26,.03),DARK)
			for i in 3:m.box(Vector3(-.13,-.3+.08*i,.18),Vector3(.21,.025,.02),STEEL)
			for i in 2:m.rod(Vector3(.17,-.14-.17*i,.13),Vector3(.17,-.14-.17*i,.21),.055,BRASS,.9,8)
			m.rod(Vector3(-.2,-.02,0),Vector3(-.26,.55,0),.026,STEEL,.6,6)
			m.rod(Vector3(.2,-.02,0),Vector3(.12,.3,0),.03,STEEL,.9,6)
			for i in 6:
				var a=-.7+.28*i
				var b=a+.28
				for r in [.2,.33]:m.rod(Vector3(.12+sin(a)*r,.2+cos(a)*r,0),Vector3(.12+sin(b)*r,.2+cos(b)*r,0),.02,"8be0a0",1.,5)
		18:
			coil(m,Vector3(-.42,.2,0),Vector3(.16,.2,0),.14,5,STEEL,.03)
			m.rod(Vector3(-.5,.2,0),Vector3(.24,.2,0),.045,BRASS,1.,8)
			m.solid(Vector3(.3,.2,0),Vector3(.12,.4,.34),DARK,1.)
			ringed(m,Vector3(-.05,-.22,0),.27,.035,"4c5357")
			m.rod(Vector3(.0,.0,0),Vector3(-.09,-.22,0),.055,"c79a4b",.9,8)
			m.rod(Vector3(-.09,-.22,0),Vector3(-.02,-.37,0),.05,"c79a4b",.6,8)
		19:
			for i in 3:
				var p=Vector3(-.36+.28*i,-.52+.09*i,.05*i)
				round_(m,p,.94,"4fae5a","b58a3f")
				m.rod(p+Vector3(0,.86,0),p+Vector3(.03,1.05+.02*i,-.12),.035,"b7ff8a",.1,6)
			m.box(Vector3(-.06,-.23,.12),Vector3(.86,.1,.06),STRAP,Vector3(0,0,.3))
		20:
			var axis=Basis(Vector3.RIGHT,0)
			m.rod(Vector3(0,-.1,-.14),Vector3(0,-.1,.14),.41,"40474c",1.,18)
			m.rod(Vector3(0,-.1,.14),Vector3(0,-.1,.18),.34,"586067",.95,18)
			m.rod(Vector3(0,-.1,.18),Vector3(0,-.1,.23),.1,BRASS,.9,10)
			ringed(m,Vector3(0,-.1,.18),.26,.02,DARK,16,axis)
			for i in 8:m.rod(Vector3(cos(TAU*i/8.)*.26,-.1+sin(TAU*i/8.)*.26,.17),Vector3(cos(TAU*i/8.)*.26,-.1+sin(TAU*i/8.)*.26,.2),.045,BRASS,1.,7)
			m.box(Vector3(.0,.36,0),Vector3(.24,.24,.24),DARK)
			for i in 2:m.rod(Vector3(-.12,.46+.06*i,.0),Vector3(.18,.46+.06*i,0),.035,BRASS,.5,7)
		21:
			m.solid(Vector3(0,.04,0),Vector3(.62,.7,.2),"8f2028",.94)
			m.solid(Vector3(0,.08,.03),Vector3(.52,.5,.2),"c13a36",.94)
			m.box(Vector3(0,.12,.14),Vector3(.32,.22,.02),"ead9c4")
			for i in 2:m.box(Vector3(0,.12,.155),Vector3(.05,.15,.015),RED,Vector3(0,0,i*PI*.5))
			m.box(Vector3(0,.43,0),Vector3(.3,.1,.09),"cfc7ae")
			for s in [-1,1]:m.rod(Vector3(.12*s,-.3,0),Vector3(.14*s,-.42,0),.045,"cfc7ae",1.,7)
			m.rod(Vector3(.14,-.42,0),Vector3(.32,-.55,.05),.025,"a92c30",1.,6)
			m.rod(Vector3(.32,-.55,.05),Vector3(.46,-.3,.05),.025,"a92c30",1.,6)
		22:
			m.solid(Vector3(.14,.16,0),Vector3(.15,.9,.05),"b8c0c2",.12,Vector3(0,0,-.62),4)
			m.solid(Vector3(.12,.14,.03),Vector3(.035,.66,.03),"dfe5e4",.4,Vector3(0,0,-.62),4)
			m.rod(Vector3(-.12,-.22,0),Vector3(-.37,-.55,0),.085,"5e4127",1.05,9)
			m.box(Vector3(-.12,-.2,0),Vector3(.4,.07,.13),STEEL,Vector3(0,0,-.62))
			m.rod(Vector3(-.36,-.53,0),Vector3(-.41,-.6,0),.1,BRASS,.8,9)
			ringed(m,Vector3(.03,-.33,0),.08,.025,STEEL,10)
			for i in 3:m.solid(Vector3(.2+.09*i,.2+.13*i,.045),Vector3(.09,.05,.05),RED,.5,Vector3(0,0,i))
		23:
			m.loft([[-.5,.86,.5,0],[-.2,.8,.46,0],[.14,.66,.42,0],[.34,.42,.36,-.02],[.5,.2,.24,-.05]],"5b6138",10)
			m.solid(Vector3(0,.2,.16),Vector3(.24,.24,.14),"1f221c",.8)
			for i in 44:
				var a=i*2.4
				var y=-.36+.018*i
				var r=.45-.0068*i
				var x=cos(a)
				var d=sin(a)
				m.solid(Vector3(x*(r+.02),y,d*(r*.6+.03)),Vector3(.13,.26,.05),["848a4c","a89e5b","434a2b","75603a"][i%4],1.3,Vector3(-.3*d,PI*.5-a,.32*x),4)
		24:
			m.rod(Vector3(0,0,-.17),Vector3(0,0,.14),.38,"4c5148",1.,16)
			m.rod(Vector3(0,0,.14),Vector3(0,0,.2),.38,"6d7462",.9,16)
			for i in 3:ringed(m,Vector3(0,0,.2),.1+.09*i,.02,DARK,14)
			m.rod(Vector3(0,0,-.17),Vector3(0,0,-.32),.17,STEEL,1.,12)
			for i in 4:m.rod(Vector3(cos(i*1.57)*.2,sin(i*1.57)*.2,.2),Vector3(cos(i*1.57)*.31,sin(i*1.57)*.31,.21),.024,"b7c469",1.,5)
			m.rod(Vector3(0,0,.19),Vector3(0,0,.23),.07,"b7c469",1.,8)
			m.box(Vector3(0,.4,0),Vector3(.24,.08,.25),"c2a13c")
		25:
			ringed(m,Vector3(0,.26,-.02),.27,.018,"6a7072",16)
			for i in 16:
				var a=TAU*i/16.
				m.solid(Vector3(cos(a)*.27,.26+sin(a)*.27,-.02),Vector3(.07,.07,.07),"c3c9c8",.8)
			for s in [-1,1]:
				m.solid(Vector3(.14*s,-.24,.03*s),Vector3(.3,.07,.52),"aeb5b6" if s>0 else "8b949a",.96,Vector3(PI*.5,0,.2*s))
				for i in 3:m.box(Vector3(.12*s,-.17-.08*i,.08+.03*s),Vector3(.18-.03*i,.022,.02),DARK,Vector3(0,0,.2*s))
				m.rod(Vector3(.05*s,.03,.03*s),Vector3(.02*s,.1,0),.025,STEEL,1.,6)
			m.solid(Vector3(.2,-.42,.11),Vector3(.1,.05,.1),RED,.8,Vector3(PI*.5,0,0))
		26:
			for i in 2:
				var c=Vector3(-.2+.44*i,-.22+.34*i,.06-.12*i)
				var tilt=Basis.from_euler(Vector3(.45,.55+.5*i,.2-.45*i))
				var old=m.frame
				m.frame=old*Transform3D(tilt,c)
				m.solid(Vector3.ZERO,Vector3(.46,.46,.46),BONE if i==0 else "a8342c",1.)
				var ink=DARK if i==0 else "f1e3c3"
				for dot in ([[-1,-1],[1,1],[0,0],[-1,1],[1,-1]] if i==0 else [[-1,-1],[1,1]]):
					m.rod(Vector3(.12*dot[0],.12*dot[1],.22),Vector3(.12*dot[0],.12*dot[1],.245),.045,ink,1.,8)
				for dot in [[-1,-1],[1,1],[-1,1],[1,-1]]:m.rod(Vector3(.12*dot[0],.22,.12*dot[1]),Vector3(.12*dot[0],.245,.12*dot[1]),.045,ink,1.,8)
				m.rod(Vector3(.22,0,0),Vector3(.245,0,0),.05,ink,1.,8)
				m.frame=old
		27:
			m.solid(Vector3(0,-.1,0),Vector3(.68,.66,.6),"7d6a3c",.7,Vector3.ZERO,9)
			m.solid(Vector3(0,.27,0),Vector3(.5,.18,.44),"93803f",.6,Vector3.ZERO,9)
			for i in 9:
				var a=i*2.4
				var p=Vector3(cos(a)*.27,-.2+.055*i,sin(a)*.25)
				m.solid(p,Vector3(.19,.19,.19),"b7c84f" if i%2 else "8a5a78",.6,Vector3(a,a,0),7)
			for i in 5:m.solid(Vector3(-.3+.15*i,.46+.06*(i%2),.04*i-.08),Vector3(.07,.07,.07),"dcec85",.7)
			for i in 4:m.rod(Vector3(cos(i*1.6)*.25,-.38,sin(i*1.6)*.22),Vector3(cos(i*1.6)*.42,-.55,sin(i*1.6)*.3),.05,"5c4a2c",.3,5)
		28:
			m.loft([[-.5,.5,.24,0],[-.25,.72,.3,.02],[.08,.78,.32,.03],[.32,.6,.26,0]],"4a4138",10)
			for s in [-1,1]:m.solid(Vector3(.24*s,.41,-.02),Vector3(.16,.24,.22),"393028",.9)
			for j in 4:
				var y=-.36+.19*j
				var last=Vector3(-.4,y,.12)
				for i in 8:
					var p=Vector3(-.4+.1*(i+1),y+.05*(1 if i%2 else -1),.21-.8*pow(-.35+.1*i,2))
					m.rod(last,p,.018,"a4a39b",1.,4)
					if i%2==0:
						for s in [-1,1]:m.rod(p,p+Vector3(.06*s,.08,.09),.017,"d9dad3",.1,4)
					last=p
		29:
			m.rod(Vector3(0,-.42,0),Vector3(0,.42,0),.13,"3b3230",1.,10)
			coil(m,Vector3(0,-.34,0),Vector3(0,.34,0),.2,6,COPPER,.05)
			for y in [-.45,.45]:m.rod(Vector3(0,y-.05,0),Vector3(0,y+.05,0),.29,STEEL,1.,12)
			for s in [-1,1]:
				var p=Vector3(.28*s,.36*s,.1)
				for i in 3:
					var q=p+Vector3(.09*s*(1 if i%2 else 2),-.15*s,0)
					m.rod(p,q,.025,"86d9ff",.8,5)
					p=q
		PACT:
			m.solid(Vector3(-.03,.3,0),Vector3(.78,.24,.24),"3a2a33",.96)
			ringed(m,Vector3(-.05,-.1,0),.29,.05,"4b2f3a")
			m.rod(Vector3(.0,.2,0),Vector3(-.06,-.06,0),.085,GORE,.9,8)
			m.rod(Vector3(-.06,-.06,0),Vector3(.05,-.29,0),.08,"c13a36",.4,8)
			for i in 4:m.rod(Vector3(-.3+.2*i,.2,.1),Vector3(-.27+.2*i,.02-.1*(i%2),.12),.035,"c13a36",.3,6)
			for i in 3:m.solid(Vector3(-.02+.1*i,-.46+.08*i,.06),Vector3(.09,.14,.09),"d8443b",.2)
			for s in [-1,1]:m.rod(Vector3(.36*s,.33,.05),Vector3(.5*s,.52,.05),.05,VIOLET,.2,6)
		PACT+1:
			for s in [-1,1]:
				var a=Vector3(-.36*s,-.42,.05*s)
				var b=Vector3(.34*s,.4,-.05*s)
				m.rod(a,b,.09,BONE,1.,9)
				for q in [a,b]:
					m.solid(q+Vector3(.07,.03,0),Vector3(.2,.18,.18),BONE,.8)
					m.solid(q-Vector3(.07,.03,0),Vector3(.2,.18,.18),"c9b98f",.8)
			m.solid(Vector3(-.02,.0,.11),Vector3(.12,.3,.05),"241526",.8,Vector3(0,0,-.7),6)
			m.solid(Vector3(.2,-.24,.11),Vector3(.09,.15,.05),"241526",.8,Vector3(0,0,.7),6)
			for i in 5:m.rod(Vector3(-.1+.05*i,.05*(i%2),.14),Vector3(-.26+.13*i,.26-.1*(i%3),.2),.025,VIOLET,.2,5)
		PACT+2:
			m.solid(Vector3(-.1,.06,0),Vector3(.46,.6,.4),"2c1f2b",.8,Vector3(0,0,.25),9)
			m.solid(Vector3(.15,.08,.0),Vector3(.42,.52,.38),"3b2535",.8,Vector3(0,0,-.3),9)
			m.solid(Vector3(.02,-.27,0),Vector3(.44,.36,.36),"2c1f2b",.2,Vector3(PI,0,0),9)
			m.rod(Vector3(-.05,.28,0),Vector3(-.2,.55,0),.09,GORE,.9,8)
			m.rod(Vector3(.09,.28,0),Vector3(.12,.56,-.04),.1,"4b2c3f",.9,8)
			m.rod(Vector3(.22,.24,0),Vector3(.42,.42,0),.07,GORE,.8,8)
			for i in 6:
				var a=-1.2+.48*i
				m.rod(Vector3(sin(a)*.05,.12,.2),Vector3(sin(a)*.27,.02-.24*absf(cos(a)),.16),.024,"b0418f",.3,5)
		PACT+3:
			m.solid(Vector3(0,.18,0),Vector3(.74,.34,.36),"4a4048",.86)
			m.solid(Vector3(0,-.26,0),Vector3(.66,.24,.34),"3b333b",1.1)
			for s in [-1,1]:
				m.rod(Vector3(.36*s,.2,0),Vector3(.38*s,-.26,0),.06,GORE,1.,7)
				m.solid(Vector3(.17*s,.26,.18),Vector3(.13,.09,.05),"ff6f3c",.7,Vector3(0,0,-.3*s))
			for i in 7:
				m.solid(Vector3(-.28+.093*i,-.02,.13),Vector3(.085,.18,.08),STEEL,.05,Vector3(PI,0,0),4)
				if i<6:m.solid(Vector3(-.235+.093*i,-.12,.15),Vector3(.085,.18,.08),"c5cac8",.05,Vector3.ZERO,4)
			m.rod(Vector3(0,.35,0),Vector3(0,.55,0),.09,DARK,1.2,9)
		PACT+4:
			m.solid(Vector3(0,.08,0),Vector3(.52,.5,.46),BONE,.85,Vector3.ZERO,9)
			m.solid(Vector3(0,-.2,.05),Vector3(.32,.18,.32),"c9b98f",.9)
			for s in [-1,1]:
				m.solid(Vector3(.12*s,.03,.21),Vector3(.15,.14,.08),"241526",.8)
				for r in [[.17,.3,.42,.38],[.42,.38,.5,.58],[.34,.35,.26,.58]]:m.rod(Vector3(r[0]*s,r[1],0),Vector3(r[2]*s,r[3],0),.045,"8d7350",.6,6)
			for i in 4:m.box(Vector3(-.09+.06*i,-.27,.21),Vector3(.045,.09,.03),"efe5c6")
			for i in 3:m.rod(Vector3(-.12+.12*i,.31,.2),Vector3(-.2+.12*i,.14,.245),.024,RED,.6,5)
			m.box(Vector3(0,-.44,0),Vector3(.7,.08,.12),STRAP)
		PACT+5:
			plate(m,"5b4a45","33262d")
			for i in 7:m.solid(Vector3(-.24+.13*(i%4),-.3+.2*(i/2),.13),Vector3(.2,.07,.18),"71813b" if i%2 else VIOLET,.7,Vector3(PI*.5,0,i),7)
			m.solid(Vector3(.12,.16,.13),Vector3(.24,.05,.3),"1c1420",.8,Vector3(PI*.5,0,.3),6)
			for i in 4:m.rod(Vector3(-.27+.18*i,-.44,.05),Vector3(-.27+.18*i,-.56-.04*(i%2),.07),.035,"9fb044",.3,5)
		PACT+6:
			m.solid(Vector3(0,-.02,0),Vector3(.6,.7,.5),"b0402f",.6,Vector3(.1,0,.2),9)
			m.solid(Vector3(.06,.17,.08),Vector3(.38,.34,.36),"f07b32",.6,Vector3.ZERO,8)
			for i in 6:
				var a=i*1.05
				m.solid(Vector3(cos(a)*.25,-.18+.1*(i%3),sin(a)*.2+.04),Vector3(.18,.18,.16),"d85a35",.6,Vector3(a,0,a),7)
			for i in 3:m.solid(Vector3(-.16+.17*i,.46+.05*(i%2),0),Vector3(.12,.26,.1),"ffc55a",.05,Vector3(0,i,.2-.2*i),6)
			for s in [-1,1]:m.rod(Vector3(.16*s,-.3,0),Vector3(.32*s,-.55,0),.06,GORE,.4,6)
		PACT+7:
			m.loft([[-.46,.24,.24,.1],[-.24,.3,.3,.06],[.04,.42,.42,0],[.3,.62,.62,-.02],[.42,.66,.66,-.03]],"54385c",12)
			m.rod(Vector3(0,.4,-.03),Vector3(0,.43,-.03),.27,"1d1220",1.,12)
			m.rod(Vector3(0,-.44,.1),Vector3(0,-.58,.14),.07,BONE,.8,8)
			for y in [-.24,.04,.27]:m.rod(Vector3(0,y,.03),Vector3(0,y+.04,.03),.17+.28*maxf(0.,y+.2),BONE,1.,12)
			for i in 5:
				var a=-1.2+.6*i
				m.rod(Vector3(sin(a)*.2,.44,cos(a)*.1),Vector3(sin(a)*.42,.62,cos(a)*.1),.03,"b7c84f",.2,5)
