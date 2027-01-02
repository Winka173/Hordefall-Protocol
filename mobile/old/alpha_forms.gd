extends RefCounted
# Bodies of Alphas 0 to 39 on the shared skeleton: own chest, arms, legs and
# head, then one mesh with whatever makes each of them the only one of its
# kind. Size, reach and hit width stay as they were. Alphas 40-43: titan_rig.gd.
const Geo=preload("res://old/geometry.gd")
const G=preload("res://old/growths.gd")
const Breed=preload("res://old/breed_rig.gd")
const PALE=Geo.Paint.HOST+100
const DEEP=Geo.Paint.MUTATION+300
const TRIM=Geo.Paint.HOST+500
const BONE=G.BONE
const IRON=G.IRON
const DARK=G.DARK
# skin, legs, chest width, belly, left arm, right arm, legs, head size, head
# shape, claws, 1 for a dark body, size of the whole upper body
const BODY=[
	["8f8272","4a4438",1.1,.3,1.75,1.9,1.35,.74,"jaw",0.,0,1.22],
	["7f8a90","39424b",.98,.1,1.35,1.35,1.25,.86,"helm",0.,0,1.16],
	["c09a86","5b3a34",1.02,.95,1.35,1.6,1.25,.9,"sack",0.,0,1.18],
	["97a0a0","5c6468",1.06,.2,1.6,1.6,1.45,.7,"jaw",0.,0,1.2],
	["a89a84","6a5f4d",1.,.0,1.3,1.3,1.15,1.,"skull",.05,0,1.2],
	["9b8462","4d4a42",1.08,.4,1.6,1.6,1.35,.74,"jaw",0.,0,1.18],
	["79805f","3f4434",1.12,.25,1.6,1.6,1.4,.76,"helm",0.,0,1.2],
	["8e8794","26242c",.94,.1,1.35,1.55,1.15,1.,"hood",0.,0,1.18],
	["a8705a","4a3a30",1.02,.7,1.4,1.4,1.3,.82,"helm",0.,0,1.16],
	["7f93b0","333d50",.94,.0,1.25,1.25,1.1,.86,"jaw",.04,0,1.2],
	["8c9a6c","3e4230",.86,.3,1.05,1.05,1.,1.05,"beak",.05,0,1.18],
	["a3c4d6","48667c",.98,.1,1.3,1.3,1.2,.9,"skull",.06,0,1.2],
	["a3ad5c","4d5230",1.02,.6,1.3,1.3,1.25,.86,"jaw",0.,0,1.16],
	["4a3530","2d2322",1.06,.1,1.55,1.55,1.3,1.,"beast",.08,1,1.2],
	["6d7f99","333c4c",1.1,.2,1.65,1.65,1.4,.7,"helm",0.,0,1.2],
	["c58a6e","5c4038",1.04,.9,1.25,1.25,1.25,.74,"jaw",0.,0,1.16],
	["b08e92","5e444e",.84,.2,.95,.95,1.,.95,"mask",.08,0,1.14],
	["d0a4aa","6a4a54",.82,.1,1.,1.,.95,.95,"mask",.08,0,1.2],
	["9a6068","50363c",1.12,1.1,1.45,1.45,1.35,.66,"jaw",0.,0,1.18],
	["b99a8c","64504a",.96,.3,1.2,1.2,1.15,.9,"sack",0.,0,1.18],
	["b0606a","4e2028",.82,.1,1.05,1.05,1.,.96,"mask",.09,0,1.2],
	["98946c","5a5338",1.06,.6,1.45,1.45,1.4,.7,"jaw",0.,0,1.18],
	["2f2c3c","24222e",1.,.1,1.4,1.4,1.2,.9,"eyes",.08,1,1.18],
	["a88a70","54443a",1.04,.5,1.35,1.35,1.25,.86,"jaw",0.,0,1.16],
	["9a7a58","5c4630",.9,.0,1.25,1.25,1.15,1.06,"beast",.14,0,1.14],
	["8a6a5c","50403a",1.06,.4,1.4,1.4,1.2,.86,"star",.1,0,1.14],
	["a85a50","54302e",.86,.0,1.1,1.1,1.1,.94,"skull",.0,0,1.16],
	["302c3e","22202c",.86,.0,1.2,1.2,1.05,.98,"bat",.16,1,1.16],
	["a8cccc","6c8f96",.84,.0,1.05,1.05,1.,.98,"mask",.1,0,1.16],
	["8a6248","4a382e",1.08,.1,1.55,1.55,1.3,1.,"bull",0.,0,1.16],
	["b8806c","5a4038",.94,.3,1.15,1.15,1.15,1.,"horn",0.,0,1.18],
	["a88a5c","56472f",1.,.3,1.25,1.25,1.2,.88,"eyes",.05,0,1.16],
	["94604c","3c3432",1.12,.2,1.65,1.65,1.4,.84,"helm",0.,0,1.18],
	["94866c","4c4638",1.06,.4,1.45,1.6,1.3,.84,"helm",0.,0,1.16],
	["9aa3ae","46526a",1.06,.1,1.45,1.45,1.3,.9,"helm",0.,0,1.2],
	["7f9094","3a464a",.9,.2,1.15,1.15,1.1,1.05,"screen",0.,0,1.18],
	["a07a60","50443c",1.04,.2,1.15,1.9,1.25,.96,"beast",.08,0,1.18],
	["ccc4ae","8f9c94",.92,.1,1.1,1.3,1.05,1.05,"brain",.05,0,1.2],
	["8a7088","4a3a4c",1.,.2,1.3,1.3,1.2,.9,"eyes",.06,0,1.22],
	["6a4038","30262a",1.12,.1,1.75,1.75,1.4,.98,"skull",.1,1,1.2]]

static func dress(z,id):
	for n in z.torso.get_children()+z.head.get_children():
		if str(n.get_meta("salvage",["",""])[1]).begins_with("7boss"):n.visible=false
	var o=BODY[id]
	var key="mantle%d/"%id
	var paint=DEEP if o[10] else PALE
	z.torso.scale=Vector3.ONE*o[11]
	z.head.scale=Vector3.ONE*o[7]*1.08
	Breed.put(z,z.torso,key+"torso",paint,func(g):chest(g,o,id))
	Breed.put(z,z.head,key+"head",paint,func(g):face(g,o))
	for i in 2:
		var s=i*2-1
		var w=o[4+i]*.94
		z.arms[i].position.x=s*(.27*o[2]+.075*w)
		Breed.put(z,z.arms[i],key+"arm%d"%i,paint,func(g):
			var sleeve=Color(o[0]).darkened(.1) if not id in SLEEVE else Color(o[1])
			Breed.arm(g,s,sleeve,o[0],w,o[9])
			brawn(g,s,o,w,id))
		Breed.leg(z,i,key,o[1],"2c2826",o[6])
	# The old key: debris in saves made before these bodies still finds a mesh.
	Breed.add(z,z.torso,"mantle%d"%id,TRIM,func(g):sign_of(g,id))
	if id in HELD:Breed.add(z,z.arms[1],key+"held",TRIM,func(g):held(g,id))

const SLEEVE=[1,6,7,10,14,34]
const HELD=[2,5,7,29,32,33]

# Muscle, belly, spine and old wounds over one lofted barrel.
static func chest(g,o,id):
	var w=o[2]
	var fat=o[3]
	var skin=Color(o[0])
	g.loft([[-.2,.56*w,.46,0.],[-.06,(.56+.2*fat)*w,.46+.26*fat,.1*fat],[.12,(.54+.36*fat)*w,.42+.4*fat,.13*fat],[.3,(.68+.2*fat)*w,.48+.24*fat,.06*fat],[.47,.88*w,.58,.0],[.6,.94*w,.56,-.05],[.72,.7*w,.46,-.09],[.82,.36*w,.32,-.05]],skin,12)
	for s in [-1,1]:
		g.solid(Vector3(.2*s*w,.48,.2),Vector3(.38*w,.28,.24),skin.lightened(.05),.72,Vector3(-.24,0,.12*s),7)
		g.solid(Vector3(.24*s*w,.66,-.16),Vector3(.42*w,.3,.44),skin.darkened(.05),.6,Vector3(-.2,0,-.28*s),7)
		g.solid(Vector3(.26*s*w,.3,-.2),Vector3(.3*w,.4,.18),skin.darkened(.1),.8,Vector3(0,0,.16*s),6)
		if fat<.5:
			for j in 3:g.solid(Vector3(.09*s*w,.28-.11*j,.23-.015*j),Vector3(.16*w,.095,.07),skin.lightened(.04),.8,Vector3.ZERO,6)
	for j in 6:g.solid(Vector3(0,.04+.13*j,-.25-.07*sin(j*.6)),Vector3(.12,.1,.13),skin.lightened(.14),.5,Vector3(-.4,0,0),6)
	# A wound that never closed, and the belt.
	for j in 5:g.box(Vector3((-.16+.07*j)*w,.4-.035*j,.29+.1*fat*float(j>2)),Vector3(.02,.1,.03),"3a1a1c",Vector3(0,0,.6))
	g.solid(Vector3(0,-.09,.05*fat),Vector3((.64+.14*fat)*w,.12,.52+.2*fat),"3b2f27",.98)
	for j in 7:
		var a=j*TAU/7.+.3
		g.solid(Vector3(.31*w*cos(a),-.25,.24*sin(a)+.04*fat),Vector3(.24,.3,.05),Color(o[1]).darkened(.06*(j%3)),.75,Vector3(.12*sin(a),PI*.5-a,-.12*cos(a)),4)

static func brawn(g,s,o,w,id):
	var skin=Color(o[0])
	g.solid(Vector3(.02*s,.05,-.01),Vector3(.3*w,.3,.32*w),Color(o[1]).lightened(.08) if id in SLEEVE else skin.lightened(.06),.62,Vector3(0,0,-.3*s),8)
	g.solid(Vector3(-.02*s,-.46,.06),Vector3(.2*w,.3,.21*w),skin,.74,Vector3(-.28,0,0),8)
	for j in 2:g.solid(Vector3(-.01*s,-.56+.13*j,.1),Vector3(.2*w,.05,.2*w),"3b2f27",1.,Vector3(-.28,0,0),8)
	# Knuckles: the hands are what the player has to watch.
	for j in 3:g.solid(Vector3(-.05*s+.05*j*w-.03,-.8,.27),Vector3(.075*w,.09,.1*w),skin.darkened(.22),.7,Vector3.ZERO,6)

static func stare(g,y,z,gap=.085,r=.06,col="ffb03a"):
	for s in [-1,1]:
		g.solid(Vector3(gap*s,y,z-.02),Vector3(r*2.1,r*1.5,.05),"1b1416",.9,Vector3(0,.2*s,.25*s),6)
		g.solid(Vector3(gap*s,y,z+.012),Vector3(r*1.3,r*.72,.03),G.lit(col,1.),.8,Vector3(0,.2*s,.25*s),6)

static func face(g,o):
	var skin=Color(o[0])
	var hot="ffb03a"
	match o[8]:
		"jaw","star":
			g.loft([[-.2,.3,.3,.14],[-.1,.44,.42,.1],[.02,.4,.4,.03],[.14,.36,.38,-.02],[.25,.2,.24,-.05]],skin,10)
			g.solid(Vector3(0,.1,.17),Vector3(.38,.09,.13),skin.darkened(.14),.8,Vector3(.2,0,0),7)
			if o[8]=="star":
				for j in 9:G.rope(g,[Vector3(0,-.02,.28),Vector3(.13*cos(j*.7),-.02+.13*sin(j*.7),.42),Vector3(.24*cos(j*.7),-.02+.24*sin(j*.7),.4)],.05,"d88a86",.4,5)
			else:
				g.box(Vector3(0,-.09,.3),Vector3(.3,.07,.05),"2c1214")
				for s in [-1,1]:
					G.horn(g,Vector3(.14*s,-.13,.28),Vector3(.2*s,1,.4),Vector3(-.1*s,1,0),.2,.04,BONE,2)
					for j in 2:g.rod(Vector3((.03+.05*j)*s,-.12,.32),Vector3((.03+.05*j)*s,-.05,.33),.02,BONE,.2,4)
			stare(g,.05,.24)
		"helm":
			g.loft([[-.16,.36,.36,.05],[0,.42,.44,.02],[.16,.4,.43,0],[.28,.24,.28,-.02]],"5c6364",10)
			g.solid(Vector3(0,-.06,.2),Vector3(.32,.24,.14),IRON,.8,Vector3(-.1,0,0),6)
			g.box(Vector3(0,.07,.225),Vector3(.33,.07,.05),"111416")
			g.box(Vector3(0,.07,.25),Vector3(.26,.032,.02),G.lit("ff5a30",1.))
			for j in 3:g.box(Vector3(0,-.02-.055*j,.28),Vector3(.2,.02,.02),DARK)
			for s in [-1,1]:g.rod(Vector3(.2*s,.05,.02),Vector3(.25*s,.05,.02),.09,"8a8c80",.8,8)
		"sack":
			g.loft([[-.22,.36,.36,.03],[-.05,.42,.42,.03],[.12,.4,.41,0],[.27,.24,.28,-.04],[.36,.16,.16,-.08]],"a5906a",9)
			g.solid(Vector3(0,-.2,.02),Vector3(.37,.06,.37),"4a3a28",1.,Vector3.ZERO,9)
			for s in [-1,1]:g.solid(Vector3(.09*s,.05,.22),Vector3(.1,.1,.04),"17110f",.8,Vector3.ZERO,6)
			g.solid(Vector3(-.09,.05,.245),Vector3(.05,.05,.02),G.lit(hot,1.),.8)
			for j in 5:g.box(Vector3(-.1+.05*j,-.08,.235),Vector3(.018,.07,.02),"2a1e18",Vector3(0,0,.2*(j%2)))
			g.solid(Vector3(.08,-.1,.2),Vector3(.16,.2,.04),"7a2a22",.6,Vector3.ZERO,6)
		"hood":G.cowl(g,"211f28",1.3)
		"skull":
			g.loft([[-.2,.2,.24,.12],[-.1,.28,.3,.1],[0.,.36,.36,.03],[.14,.4,.44,-.02],[.27,.24,.28,-.05]],"d9caa4",9)
			stare(g,.03,.23,.09,.075)
			g.solid(Vector3(0,-.05,.26),Vector3(.06,.09,.04),DARK,.4,Vector3.ZERO,5)
			for j in 6:g.box(Vector3(-.1+.04*j,-.14,.27),Vector3(.027,.08,.03),"efe4c4")
		"beast","bull":
			g.loft([[-.14,.32,.36,.06],[0,.42,.46,.04],[.14,.38,.42,-.02],[.26,.2,.26,-.06]],skin,9)
			g.solid(Vector3(0,-.07,.34),Vector3(.28,.2,.42),skin.lightened(.08),.74,Vector3(PI*.5-.25,0,0),8)
			g.solid(Vector3(0,-.17,.32),Vector3(.24,.08,.36),"4a1c1e",.9,Vector3(.16,0,0),6)
			for s in [-1,1]:
				for j in 4:g.rod(Vector3(.09*s,-.11,.26+.07*j),Vector3(.1*s,-.21,.27+.07*j),.02,BONE,.1,4)
				if o[8]=="beast":g.solid(Vector3(.19*s,.24,-.06),Vector3(.13,.26,.09),skin.darkened(.2),.1,Vector3(-.2,0,-.35*s),5)
				else:G.horn(g,Vector3(.17*s,.16,0),Vector3(s,.1,-.1),Vector3(0,.5,1),.95,.13,BONE,6)
			stare(g,.08,.25,.12)
		"beak":
			g.loft([[-.18,.3,.32,.02],[0,.38,.4,.02],[.16,.36,.4,-.02],[.27,.2,.24,-.05]],"3c3f34",9)
			g.rod(Vector3(0,.0,.14),Vector3(0,-.16,.66),.15,"c9b98c",.12,8)
			for s in [-1,1]:g.rod(Vector3(.12*s,.07,.18),Vector3(.13*s,.075,.27),.08,G.lit("c8f04a",.95),.9,9)
			g.solid(Vector3(0,.2,0),Vector3(.86,.05,.86),"24261f",.95,Vector3(.08,0,0),10)
			g.solid(Vector3(0,.34,-.02),Vector3(.42,.28,.42),"24261f",.78,Vector3(.08,0,0),9)
		"mask":
			g.loft([[-.2,.16,.2,.1],[-.08,.29,.3,.06],[.06,.36,.38,0],[.2,.3,.36,-.05],[.32,.14,.2,-.12]],skin.lightened(.1),10)
			stare(g,.03,.22,.08,.06)
			for j in 9:G.rope(g,[Vector3(.17*sin(j*.7-2.8),.14,-.06),Vector3(.26*sin(j*.7-2.8),-.06,-.2),Vector3(.24*sin(j*.7-2.8),-.4,-.24-.02*(j%2))],.05,Color(o[1]),.3,5)
			g.box(Vector3(0,-.11,.22),Vector3(.13,.03,.03),"4a1016")
		"eyes":
			g.loft([[-.18,.28,.28,.08],[-.04,.42,.42,.05],[.12,.42,.44,0],[.26,.24,.28,-.05]],skin,10)
			for p in [Vector3(0,.13,.22),Vector3(-.12,.05,.22),Vector3(.13,.03,.23),Vector3(-.06,-.05,.26),Vector3(.09,-.09,.25),Vector3(.02,.22,.12)]:g.solid(p,Vector3(.09,.08,.05),G.lit("6ff0e4" if o[10] else hot,1.),.7,Vector3.ZERO,7)
			for s in [-1,1]:G.horn(g,Vector3(.1*s,-.14,.24),Vector3(.5*s,-.6,.6),Vector3(-.6*s,-.5,.4),.22,.04,BONE,3)
		"bat":
			g.loft([[-.16,.28,.3,.07],[0,.38,.4,.03],[.13,.36,.38,-.02],[.24,.18,.24,-.05]],skin,9)
			for s in [-1,1]:g.solid(Vector3(.2*s,.36,-.04),Vector3(.2,.56,.08),"5a4a72",.05,Vector3(-.1,.3*s,-.36*s),5)
			stare(g,.05,.23,.09,.07,"c48aff")
			for s in [-1,1]:g.rod(Vector3(.06*s,-.1,.24),Vector3(.06*s,-.25,.26),.024,BONE,.05,4)
		"horn":
			g.loft([[-.2,.3,.32,.0],[0,.4,.42,0],[.16,.36,.4,-.03],[.26,.2,.24,-.05]],skin,10)
			G.maw(g,Vector3(0,.04,.34),Vector3(.58,.66,.36),Vector3(0,.35,1),"c4463c",14)
		"screen":
			g.box(Vector3(0,.04,0),Vector3(.56,.46,.44),"51585a")
			g.box(Vector3(0,.05,.225),Vector3(.46,.34,.03),"10191a")
			for j in 5:g.box(Vector3(.03*sin(j*2.3),.17-.06*j,.245),Vector3(.34-.05*(j%3),.025,.02),G.lit("8ff0b0",1.))
			for s in [-1,1]:g.rod(Vector3(.06*s,.26,0),Vector3(.32*s,.72,-.06),.017,"a9aca0",1.,4)
			for j in 4:G.rope(g,[Vector3(-.18+.12*j,-.16,.05),Vector3(-.2+.13*j,-.32,.2),Vector3(-.16+.1*j,-.42,.1)],.03,DARK,.8,4)
		"brain":
			g.loft([[-.2,.24,.26,.06],[-.05,.34,.36,.03],[.08,.37,.4,0],[.14,.34,.37,0]],skin,10)
			for j in 9:g.solid(Vector3(.13*cos(j*2.4),.21+.03*sin(j*1.7),.13*sin(j*2.4)-.01),Vector3(.19,.16,.2),G.lit("d8708a",.35),.6,Vector3(0,j,0),6)
			for j in 8:g.rod(Vector3(.19*cos(j*.785),.13,.2*sin(j*.785)),Vector3(.23*cos(j*.785),.2,.24*sin(j*.785)),.018,"c9ccc4",.8,4)
			stare(g,.02,.21,.08,.06,"ff4a4a")
			g.box(Vector3(0,-.11,.2),Vector3(.24,.1,.06),"7d9a94")

static func plates(g,col,trim,size=.5):
	for s in [-1,1]:G.pauldron(g,s,size,col,trim,.68,.42)

static func sign_of(g,id):
	var up=Vector3.UP
	match id:
		0:
			G.boulder(g,Vector3(-.2,.78,-.3),Vector3(.66,.5,.52),"9a948a",4)
			G.boulder(g,Vector3(.28,.7,-.34),Vector3(.56,.46,.46),"857f76",3)
			for j in 6:g.rod(Vector3(-.42+.16*j,.8,-.34),Vector3(-.56+.22*j,1.3+.12*(j%3),-.42),.026,G.RUST,1.,5)
			g.rod(Vector3(.14,.7,-.42),Vector3(.3,1.62,-.5),.035,"8d8f88",1.,6)
			g.solid(Vector3(.31,1.62,-.46),Vector3(.5,.05,.5),"b8402c",1.,Vector3(PI*.5,0,.2),8)
			g.box(Vector3(.31,1.62,-.42),Vector3(.34,.09,.03),"e9e2cb",Vector3(0,0,.2))
		1:
			plates(g,"5c6a74","c9a24a",.46)
			g.solid(Vector3(0,.42,.12),Vector3(.8,.6,.52),"4d5a64",.84,Vector3.ZERO,8)
			for j in 5:g.rod(Vector3(-.36+.18*j,.3,-.46),Vector3(-.36+.18*j,1.36+.08*(j%2),-.46),.032,"8b9296",1.,6)
			for y in [.5,.84,1.18]:g.box(Vector3(0,y,-.46),Vector3(.84,.055,.05),"6b7276")
			g.solid(Vector3(0,1.52,-.46),Vector3(.24,.22,.24),G.lit("ff4a34",1.),.7,Vector3.ZERO,8)
		2:
			g.solid(Vector3(0,.12,.46),Vector3(.7,.74,.05),"cbb79a",.82,Vector3(-.1,0,0),5)
			for p in [Vector3(-.1,.24,.5),Vector3(.14,.05,.52),Vector3(.0,-.12,.52)]:g.solid(p,Vector3(.24,.2,.03),"7d1f1e",.6,Vector3(-.1,0,p.x*4.),6)
			g.rod(Vector3(-.62,.98,-.36),Vector3(.62,1.02,-.36),.04,IRON,1.,6)
			for j in 4:
				var x=-.5+.33*j
				G.rope(g,[Vector3(x,1.,-.36),Vector3(x,.8,-.4),Vector3(x+.05,.68,-.5)],.03,"a9aa9e",.6)
				g.solid(Vector3(x,.52,-.5),Vector3(.24,.44,.2),G.tone("a83c38",j),.6,Vector3(0,j*.7,.1),7)
				g.solid(Vector3(x,.3,-.5),Vector3(.12,.14,.1),BONE,.7,Vector3.ZERO,6)
		3:
			for s in [-1,1]:
				for j in 3:g.solid(Vector3((.42+.05*j)*s,.86-.2*j,-.1),Vector3(.5-.06*j,.24,.62-.08*j),G.tone("7c8688",j),.74,Vector3(0,0,-.35*s),6)
				g.solid(Vector3(.2*s,.5,.34),Vector3(.2,.24,.1),G.lit("5fd8f0",1.),.7,Vector3.ZERO,6)
				G.horn(g,Vector3(.4*s,.92,-.16),Vector3(.4*s,1,-.2),Vector3(.1*s,1,0),.7,.15,"8f989a",3)
			g.solid(Vector3(0,.2,.32),Vector3(.24,.24,.1),G.lit("5fd8f0",1.),.7,Vector3.ZERO,6)
			g.solid(Vector3(0,.6,-.42),Vector3(.34,.5,.16),G.lit("5fd8f0",.9),.6,Vector3.ZERO,6)
		4:
			G.ribs(g,Vector3(0,.02,-.1),5,.54,.14)
			for s in [-1,1]:
				for j in 3:G.horn(g,Vector3(.3*s,.8-.12*j,-.24),Vector3(.8*s,1,-.3),Vector3(-.5*s,1,.6),1.05-.2*j,.12,G.tone(BONE,j,.05),6)
				g.solid(Vector3(.46*s,.74,0),Vector3(.44,.34,.5),"e2d5b0",.62,Vector3(0,0,-.3*s),7)
		5:
			plates(g,"b98a34","4a4642",.5)
			for j in 8:
				var a=j*TAU/8.
				g.rod(Vector3(.26*sin(a),.92,.22*cos(a)),Vector3(.36*sin(a),1.42+.1*(j%2),.32*cos(a)),.045,"c79a3a",.3,5)
			g.solid(Vector3(0,.95,0),Vector3(.6,.12,.56),"c79a3a",1.1,Vector3.ZERO,9)
			g.box(Vector3(0,.5,-.4),Vector3(.66,.56,.3),"5d625e")
			for s in [-1,1]:g.rod(Vector3(.24*s,.4,-.5),Vector3(.24*s,1.1,-.56),.075,"a9aa9e",1.,8)
		6:
			plates(g,"66704c","c9a24a",.56)
			g.solid(Vector3(0,.4,.18),Vector3(.94,.7,.56),"5c6546",.78,Vector3(.1,0,0),6)
			for j in 5:g.box(Vector3(-.32+.16*j,.36,.49),Vector3(.07,.62,.06),"d9a93a" if j%2 else DARK,Vector3(.1,0,.4))
			for s in [-1,1]:
				g.rod(Vector3(.24*s,.6,-.44),Vector3(.3*s,1.5,-.56),.1,DARK,1.15,9)
				g.rod(Vector3(.3*s,1.5,-.56),Vector3(.3*s,1.52,-.56),.09,G.lit(G.FLAME,1.),1.,9)
			G.rope(g,[Vector3(-.4,.7,.3),Vector3(0,.42,.52),Vector3(.4,.7,.3)],.05,"a9aa9e",1.)
		7:
			g.solid(Vector3(0,.74,-.06),Vector3(1.,.36,.7),"24222a",.6,Vector3.ZERO,9)
			G.cape(g,"1f1d26",1.05,.7,.2)
			for s in [-1,1]:
				G.rope(g,[Vector3(.4*s,.8,.1),Vector3(.16*s,.4,.36),Vector3(-.2*s,.1,.36)],.045,"8b8d86",1.)
				for j in 3:G.horn(g,Vector3(.44*s,.78,-.2+.18*j),Vector3(.8*s,1,0),Vector3(.2*s,1,0),.34,.05,"8b8d86",2)
		8:
			for s in [-1,1]:G.drum(g,Vector3(.27*s,.62,-.46),1.05,.25,"b8402c",Vector3(.1,0,0),"f0c23c")
			G.rope(g,[Vector3(.27,1.2,-.5),Vector3(.7,1.2,-.3),Vector3(.78,.7,.1),Vector3(.6,.2,.4)],.06,DARK,1.)
			G.flames(g,Vector3(0,1.16,-.42),5,.66,.14)
			plates(g,"6a4030","f0c23c",.36)
		9:
			G.coil(g,Vector3(0,.66,-.4),1.05,.16)
			for s in [-1,1]:
				G.coil(g,Vector3(.42*s,.74,-.2),.66,.13)
				G.arc(g,Vector3(.42*s,1.4,-.2),Vector3(0,1.71,-.4),G.SPARK,.05)
				G.arc(g,Vector3(.42*s,1.4,-.2),Vector3(.86*s,.8,.0),G.SPARK,.04)
				G.rope(g,[Vector3(.3*s,.5,-.4),Vector3(.7*s,.3,-.4),Vector3(.66*s,-.1,.1)],.05,DARK,1.)
		10:
			G.cape(g,"4a5236",1.15,.66,.24)
			G.cluster(g,Vector3(0,.72,-.36),Vector3(.38,.26,.2),7,.2,"9ab03a",.45)
			for s in [-1,1]:
				g.rod(Vector3(.34*s,.7,-.2),Vector3(.72*s,1.36,-.3),.035,"4a3a2a",1.,5)
				G.rope(g,[Vector3(.72*s,1.36,-.3),Vector3(.86*s,1.24,-.2),Vector3(.86*s,1.06,-.16)],.018,IRON,1.)
				G.jar(g,Vector3(.86*s,.9,-.16),.32,.12,"d0f04a",1.)
		11:
			for s in [-1,1]:
				G.crystals(g,Vector3(.4*s,.72,-.12),Vector3(.7*s,1,-.3),6,.98,.16)
				g.solid(Vector3(.42*s,.7,.02),Vector3(.46,.26,.52),"d5edf6",.62,Vector3(0,0,-.3*s),7)
			for j in 7:
				var a=(j-3)*.45
				g.rod(Vector3(.2*sin(a),1.14,.12*cos(a)),Vector3(.4*sin(a),1.62-.07*absf(j-3),.1*cos(a)-.05),.07,G.lit(G.FROST,.7),.06,5)
			G.cape(g,"9fcbe0",1.1,.68,.2)
		12:
			for j in 3:G.jar(g,Vector3(-.34+.34*j,1.0+.12*float(j==1),-.38),.5,.16,G.ACID,.95)
			G.cluster(g,Vector3(0,.56,-.42),Vector3(.44,.24,.16),7,.18,"9fb82c",.6)
			for j in 9:G.rope(g,[Vector3(-.52+.13*j,.7,.2-.03*absf(j-4)),Vector3(-.54+.135*j,.34,.36-.02*absf(j-4)),Vector3(-.54+.135*j,.02-.12*(j%3),.36)],.065,G.lit("bfe23a",.75),.35,5)
		13:
			for s in [-1,1]:
				G.horn(g,Vector3(.16*s,1.1,.0),Vector3(s,.7,-.2),Vector3(.1*s,1,.6),1.,.13,"2a2020",6)
				G.flames(g,Vector3(.42*s,.78,-.14),4,.66,.12)
			G.flames(g,Vector3(0,.72,-.36),6,.95,.18)
			for j in 9:g.solid(Vector3(.32*sin(j*2.3),.05+.08*j,.27+.03*cos(j)),Vector3(.26,.05,.1),G.lit(G.FLAME,1.),.6,Vector3(0,0,.8*sin(j*1.9)),5)
		14:
			g.box(Vector3(0,.66,-.5),Vector3(.94,.86,.46),"4f5f58")
			for j in 6:g.box(Vector3(-.4+.16*j,.66,-.75),Vector3(.05,.76,.08),"3c4944")
			for x in [-.32,0,.32]:
				for j in 4:g.solid(Vector3(x,1.16+.12*j,-.5),Vector3(.24-.03*j,.06,.24-.03*j),"d8d2c0" if j%2 else "a0522f",.9,Vector3.ZERO,9)
				g.solid(Vector3(x,1.68,-.5),Vector3.ONE*.17,G.lit(G.SPARK,1.),.7,Vector3.ZERO,8)
			for s in [-1,1]:
				G.arc(g,Vector3(.32*s,1.7,-.5),Vector3(0,1.7,-.5),G.SPARK,.05)
				G.rope(g,[Vector3(.4*s,.8,-.5),Vector3(.86*s,.9,-.3),Vector3(.76*s,.2,.1)],.07,DARK,1.)
			plates(g,"46566a","c98a4c",.44)
		15:
			for j in 6:
				var a=PI+(j-2.5)*.5
				var p=Vector3(sin(a)*.6,.62+.14*(j%2),cos(a)*.52)
				g.solid(p,Vector3.ONE*.44,"3a383c",.72,Vector3.ZERO,10)
				g.rod(p+Vector3(0,.22,0),p+Vector3(.03,.36,0),.04,"c9b88f",.8,5)
				g.solid(p+Vector3(.03,.42,0),Vector3.ONE*.13,G.lit(G.FLAME,1.),.2,Vector3.ZERO,6)
			for x in [-.2,0.,.2]:g.rod(Vector3(x,.0,.5),Vector3(x,.44,.5),.09,"c2382a",1.,8)
			g.box(Vector3(0,.22,.58),Vector3(.62,.09,.05),DARK)
			g.box(Vector3(0,.22,.62),Vector3(.16,.07,.03),G.lit("ff3a2c",1.))
		16:
			g.solid(Vector3(0,.16,-.86),Vector3(1.3,1.1,1.5),"8a5f68",.62,Vector3(-1.25,0,0),10)
			for j in 13:
				var a=j*2.4
				var d=sqrt(j/13.)
				G.sac(g,Vector3(.54*d*cos(a),.62-.18*d,-.86+.6*d*sin(a)),.16,"f0a040",.7,0)
			for s in [-1,1]:for j in 3:G.rope(g,[Vector3(.24*s,.3,-.3-.24*j),Vector3((.9+.05*j)*s,.62,-.3-.4*j),Vector3((1.05+.05*j)*s,-.66,-.2-.5*j)],.1,"5e3e48",.25,6)
		17:
			for j in 9:
				var a=PI+(j-4)*.42
				var o=Vector3(sin(a),0,cos(a))
				var p=Vector3(0,.5+.08*(j%3),0)+o*.26
				G.rope(g,[p,p+o*.3+up*.44,p+o*.72+up*(.66+.1*(j%2)),p+o*1.02+up*.36,p+o*1.05+up*.02],.13,"d08a98" if j%2 else "b06478",.3,7)
			for j in 5:g.rod(Vector3(-.2+.1*j,1.1,-.02),Vector3(-.34+.17*j,1.46+.06*(j%2),-.1),.04,"e8c0b8",.1,5)
		18:
			G.maw(g,Vector3(0,.18,.58),Vector3(.98,.86,.46),Vector3(0,.4,1),"b03a46",17)
			G.rope(g,[Vector3(0,.1,.46),Vector3(.16,.02,.9),Vector3(-.1,-.2,1.2),Vector3(.1,-.36,1.34)],.14,"d8687a",.4,7)
			G.cluster(g,Vector3(0,.66,-.34),Vector3(.44,.28,.2),6,.2,"8f4450",.1)
			for s in [-1,1]:g.solid(Vector3(.46*s,.7,0),Vector3(.44,.34,.52),"8a4c56",.64,Vector3(0,0,-.3*s),8)
		19:
			for i in 4:
				var s=(i%2)*2-1
				var j=i/2
				var p=Vector3(.3*s,.72-.26*j,-.24)
				var h=p+Vector3(.86*s,.36-.3*j,.34)
				G.rope(g,[p,p+Vector3(.52*s,.5-.2*j,-.1),h],.13,["c9a494","a97f74"][j],.62,8)
				for k in 4:g.rod(h,h+Vector3((.02+.05*k)*s,-.05+.04*k,.2),.028,"d8b8a8",.4,4)
			for j in 7:g.solid(Vector3(.28*sin(j*2.4),.62+.24*cos(j*2.4),-.36),Vector3(.34,.3,.2),["c9a494","9c6a64","d8bca8"][j%3],.7,Vector3(0,0,j),6)
			for j in 6:g.box(Vector3(-.25+.1*j,.62,-.47),Vector3(.02,.2,.03),"2f2220",Vector3(0,0,.4))
			for x in [-.16,.0,.16]:G.horn(g,Vector3(x,.92,-.3),Vector3(x*2.,1,-.4),Vector3(x,1,0),.5,.05,"c9ccc4",2)
		20:
			for s in [-1,1]:
				for j in 5:G.rope(g,[Vector3(.12*s,.66,-.26),Vector3((.5+.1*j)*s,1.32-.18*j,-.42),Vector3((1.05-.02*j)*s,1.1-.32*j,-.5),Vector3((1.12-.1*j)*s,.6-.32*j,-.42)],.085,"c2222e" if j%2 else "8d141f",.2,5)
			for j in 9:
				var a=j*TAU/9.
				g.solid(Vector3(.44*sin(a),-.42,.4*cos(a)),Vector3(.34,.76,.06),G.tone("7a1822",j),1.24,Vector3(-.2*cos(a),a,.2*sin(a)),4)
			G.sac(g,Vector3(0,.46,.3),.13,"ff3a40",1.,3)
		21:
			G.cap(g,Vector3(0,.78,-.2),.86,"b8683a",Vector3(0,.1,.0))
			for v in [[-.62,.5,-.16,.34],[.62,.56,-.14,.38],[-.3,.3,-.42,.26],[.34,.26,-.42,.3],[0.,.1,-.42,.22]]:G.cap(g,Vector3(v[0],v[1],v[2]),v[3],"d99a58" if v[0]>0. else "c07a44")
			for j in 9:G.rope(g,[Vector3(-.4+.1*j,.7,-.28),Vector3(-.44+.11*j,.3,-.38),Vector3(-.42+.105*j,.02,-.34)],.03,"8d9a5c",.5,4)
		22:
			for j in 11:
				var a=j*TAU/11.
				var o=Vector3(sin(a),0,cos(a))
				if cos(a)>.55:continue
				var p=Vector3(0,.5,-.08)+o*.3
				G.rope(g,[p,p+o*.34+up*.5,p+o*.72+up*(.62+.14*(j%2)),p+o*1.+up*.26,p+o*.94+up*-.1],.125,"25222f" if j%2 else "3b3550",.18,7)
			for j in 6:G.eye(g,Vector3(-.36+.145*j,.74+.09*(j%2),-.26+.03*j),.095,"4ff0e4",Vector3(0,.9,.2-.2*(j%3)))
			G.sac(g,Vector3(0,.4,.28),.14,"3fd8d0",1.,4)
		23:
			for j in 6:
				var a=PI+(j-2.5)*.48
				var p=Vector3(sin(a)*.44,.56+.24*(j%2),cos(a)*.36)
				g.solid(p,Vector3(.3,.3,.32),G.tone("c4a48c",j),.78,Vector3(-.3,a,0),8)
				for e in [-1,1]:g.solid(p+Vector3(cos(a)*.07*e,.04,-sin(a)*.07*e)+Vector3(sin(a),.1,cos(a))*.13,Vector3(.06,.06,.06),G.lit("ffd25a",1.),.8)
				for e in [-1,1]:G.rope(g,[p,p+Vector3(.2*e,.12,0),p+Vector3(.26*e,-.14,.12)],.05,"b0907a",.6,5)
			for j in 9:
				var a=j*TAU/9.
				G.horn(g,Vector3(.24*sin(a),1.12,.2*cos(a)),Vector3(sin(a)*.6,1,cos(a)*.5),Vector3(0,1,0),.42+.08*(j%2),.055,BONE,2)
		24:
			G.fan(g,Vector3(0,.76,-.12),Vector3(0,1,-.45),Vector3.RIGHT,15,1.6,.92,.055,"7c4a26","f2d490")
			G.fan(g,Vector3(0,.6,-.24),Vector3(0,.6,-1),Vector3.RIGHT,11,1.3,.74,.05,"94602f","f2d490")
			G.rope(g,[Vector3(0,-.1,-.2),Vector3(.1,-.16,-.7),Vector3(-.14,-.02,-1.2),Vector3(.16,.2,-1.6),Vector3(0,.5,-1.86)],.15,"8a643c",.2,7)
			for j in 5:G.horn(g,Vector3(.02*sin(j*2.),-.06+.07*j,-.62-.26*j),Vector3(0,1,-.4),Vector3(0,.8,-1),.26,.045,"f2d490",2)
		25:
			for j in 7:g.solid(Vector3(0,.0+.17*j,-.28-.13*sin(j*.55)),Vector3(1.16-.09*absf(j-3),.27,.6),G.tone("7c5a48",j),.74,Vector3(-.44,0,0),9)
			for s in [-1,1]:for j in 3:G.horn(g,Vector3(.4*s,.8-.18*j,-.3),Vector3(.8*s,.6,-.5),Vector3(.6*s,.3,-1),.4,.08,BONE,3)
		26:
			for s in [-1,1]:
				G.rope(g,[Vector3(.34*s,.76,-.16),Vector3(.86*s,1.3,-.1),Vector3(1.06*s,1.24,.4)],.13,"9a4840",.7,7)
				G.rope(g,[Vector3(1.06*s,1.3,.36),Vector3(1.12*s,.94,.86),Vector3(.86*s,.4,1.16),Vector3(.56*s,-.1,1.2)],.14,"eaddb8",.05,4)
			for j in 6:g.solid(Vector3(0,.1+.14*j,-.34),Vector3(.5,.07,.1),G.tone("d0584c",j),.7,Vector3(0,0,.1),6)
		27:
			for s in [-1,1]:
				var root=Vector3(.2*s,.7,-.26)
				for j in 4:
					var tip=Vector3((1.36-.24*j)*s,1.12-.42*j,-.62)
					G.rope(g,[root,Vector3(.62*s,1.32-.16*j,-.42),tip],.055,"4a4260",.3,5)
				for j in 3:
					for f in [1,-1]:
						var a=Vector3((1.36-.24*j)*s,1.12-.42*j,-.62)
						var b=Vector3((1.12-.24*j)*s,.7-.42*j,-.62)
						var m=Vector3(.62*s,1.32-.16*j,-.42)
						if f>0:
							g.tri(root,m,a,Color("352f4a"))
							g.tri(root,a,b,Color("2b263c"))
						else:
							g.tri(root,a,m,Color("352f4a"))
							g.tri(root,b,a,Color("2b263c"))
			g.solid(Vector3(0,.72,-.1),Vector3(.96,.34,.66),"2a2638",.6,Vector3.ZERO,9)
		28:
			for j in 13:
				var a=j*2.4
				var p=Vector3(.66*cos(a),.5+.44*sin(a*1.3),-.24+.4*sin(a))
				g.solid(p,Vector3(.22,.74,.05),G.lit("8ff0ea",.8),.08,Vector3(.3*sin(a),a,.5*cos(a)),4)
			for j in 7:g.solid(Vector3(-.42+.14*j,-.3,-.12-.1*(j%2)),Vector3(.2,.9,.05),G.lit("a0dcdc",.35),.5,Vector3(PI+.2,0,.1*(j-3)),4)
		29:
			g.solid(Vector3(0,.74,-.12),Vector3(1.24,.54,.76),"6a4632",.6,Vector3(.1,0,0),9)
			G.fan(g,Vector3(0,.86,-.24),Vector3(0,1,-.6),Vector3.RIGHT,9,1.1,.44,.075,"3f2a20")
			for s in [-1,1]:G.rope(g,[Vector3(.5*s,.8,.1),Vector3(.3*s,.34,.42),Vector3(-.1*s,.16,.42)],.055,"8b8d86",1.)
			for s in [-1,1]:g.solid(Vector3(.52*s,.8,0),Vector3(.36,.2,.5),IRON,.7,Vector3(0,0,-.3*s),7)
		30:
			g.rod(Vector3(0,.4,-.42),Vector3(0,1.76,-.5),.06,"5d625e",1.,6)
			for v in [[-.5,1.66,1.],[.5,1.66,1.],[-.44,1.22,.8],[.44,1.22,.8]]:
				var q=Vector3(v[0]*.3,v[1],-.46)
				g.rod(q,Vector3(v[0]*1.5,v[1]+.06,-.1),.07,"d98a2e",3.6*v[2],10)
				g.rod(Vector3(v[0]*1.5,v[1]+.06,-.1),Vector3(v[0]*1.51,v[1]+.06,-.095),.2*v[2],"2a1c14",1.,10)
			for j in 5:g.solid(Vector3(0,.5+.09*j,.26+.02*j),Vector3(.5+.03*j,.075,.3),"c4606a",.94,Vector3(.4,0,0),9)
		31:
			for j in 7:g.solid(Vector3(.05*sin(j*2.),.4+.24*j,-.4),Vector3(.9-.11*j,.32,.72-.08*j),G.tone("b07f4a",j),.8,Vector3(.05,j*.5,.05),8)
			for j in 12:
				var a=j*2.4
				g.solid(Vector3((.42-.028*j)*cos(a),.44+.13*j,-.4+(.34-.022*j)*sin(a)),Vector3.ONE*.15,G.lit("ffc04a",1.),.7,Vector3.ZERO,6)
			for s in [-1,1]:G.pole(g,Vector3(.52*s,.5,-.3),1.2,"8f6a2c",BONE,Vector3(.16*s,0,0),.5)
		32:
			plates(g,"6d3a32","d0a850",.58)
			for s in [-1,1]:
				G.pole(g,Vector3(.4*s,.4,-.46),1.7,"b02c26",BONE,Vector3(.14*s,0,-.1),.66)
				g.rod(Vector3(.62*s,.24,-.16),Vector3(.78*s,.24,-.16),.32,"7a4a32",1.,11)
				g.rod(Vector3(.78*s,.24,-.16),Vector3(.79*s,.24,-.16),.29,"dccdaa",1.,11)
			for j in 4:g.solid(Vector3(-.24+.16*j,.0,.4),Vector3(.15,.17,.15),BONE,.8,Vector3.ZERO,7)
			g.solid(Vector3(0,.42,.14),Vector3(.86,.56,.52),"5a332c",.82,Vector3.ZERO,8)
		33:
			g.rod(Vector3(.4,.92,-1.),Vector3(.4,1.,.9),.2,"4a4f50",.84,11)
			g.rod(Vector3(.4,1.,.86),Vector3(.4,1.,.98),.22,IRON,1.,11)
			g.rod(Vector3(.4,1.,.98),Vector3(.4,1.,.99),.13,"0f0f10",1.,10)
			for z in [-.7,-.2,.3]:g.rod(Vector3(.4,.93+.02*z,z),Vector3(.4,.935+.02*z,z+.09),.235,"c9a24a",1.,11)
			for j in 5:g.solid(Vector3(-.62+.13*j,.78+.05*(j%2),-.42),Vector3(.14,1.06,.1),G.tone("7f5e3e",j),.7,Vector3(-.12,0,.16-.06*j),5)
			g.box(Vector3(-.36,.8,-.5),Vector3(.7,.1,.05),IRON,Vector3(0,0,.05))
			plates(g,"6f6a50","c9a24a",.4)
		34:
			plates(g,"c0a04c","f4e2a4",.56)
			G.cape(g,"39588c",1.15,.72,.1)
			for j in 7:
				var a=PI*.5+(j-3)*.46
				g.solid(Vector3(cos(a)*.98,.84+.76*sin(a),-.4),Vector3(.36,.56,.06),G.lit("74c4f4",.75),.76,Vector3(0,0,a-PI*.5),6)
			g.solid(Vector3(0,.44,.14),Vector3(.84,.56,.52),"b08f40",.8,Vector3.ZERO,8)
			g.solid(Vector3(0,.48,.42),Vector3(.24,.28,.07),G.lit("74c4f4",1.),.6,Vector3.ZERO,6)
		35:
			for s in [-1,1]:G.dish(g,Vector3(.52*s,1.12,-.3),.52,Vector3(.5*s,.8,.5),"b4b9b0","ff4a30")
			for j in 2:g.rod(Vector3(-.09+.18*j,.4,-.46),Vector3(0,2.1,-.5),.03,IRON,1.,4)
			for j in 5:g.rod(Vector3(-.26+.04*j,1.0+.2*j,-.49),Vector3(.26-.04*j,1.0+.2*j,-.49),.02,"b4b9b0",1.,4)
			g.solid(Vector3(0,2.14,-.5),Vector3.ONE*.2,G.lit("ff4a30",1.),.7,Vector3.ZERO,8)
			g.box(Vector3(0,.5,-.46),Vector3(.66,.6,.26),"4d5659")
			for j in 6:G.rope(g,[Vector3(-.3+.12*j,.3,-.5),Vector3(-.46+.18*j,-.1,-.6),Vector3(-.5+.2*j,-.5,-.4)],.04,["c23a2a","2f3a5c","d9b03a"][j%3],.8,4)
		36:
			for s in [-1,1]:
				var p=Vector3(.52*s,.98,.06)
				G.rope(g,[Vector3(.26*s,.7,-.06),p-Vector3(.04*s,.12,0),p],.17,"8a664e",.9,8)
				g.solid(p+Vector3(.04*s,.1,.1),Vector3(.34,.34,.4),"b08a6a" if s<0 else "7f8f5c",.76,Vector3(.5,.4*s,0),8)
				if s<0:for e in [-1,1]:G.horn(g,p+Vector3(.1*e-.04,.26,0),Vector3(e,.7,-.3),Vector3(.2*e,-.4,-1),.6,.075,BONE,5)
				else:G.maw(g,p+Vector3(.1,.14,.3),Vector3(.34,.36,.2),Vector3(.3,.4,1),"98b03a",9)
				g.solid(p+Vector3(.02*s,.2,.3),Vector3(.14,.05,.04),G.lit("ffd25a",1.),.8)
			G.rope(g,[Vector3(0,.1,-.3),Vector3(.1,.1,-.9),Vector3(.1,.7,-1.36),Vector3(.05,1.46,-1.2),Vector3(0,1.86,-.7)],.2,"5a3e34",.5,8)
			G.horn(g,Vector3(0,1.86,-.7),Vector3(0,.5,1),Vector3(0,-1,.7),.62,.12,"d8e04a",4)
		37:
			g.solid(Vector3(0,.2,.2),Vector3(.74,.86,.34),"a9c4bc",1.1,Vector3(.05,0,0),6)
			for y in [.12,.4]:g.box(Vector3(0,y,.39),Vector3(.78,.06,.03),"6a4a34")
			for s in [-1,1]:
				g.rod(Vector3(.4*s,.3,-.4),Vector3(.5*s,1.86,-.46),.028,"c9ccc4",1.,5)
				for j in 2:
					g.rod(Vector3(.5*s,1.8,-.46),Vector3((.36+.3*j)*s,1.82,-.46),.018,"c9ccc4",1.,4)
					g.solid(Vector3((.36+.3*j)*s,1.6,-.46),Vector3(.22,.36,.1),G.lit(["e0303c","8fe04a","4fc8f0","f0b03a"][j+int(s>0)*2],.9),.8,Vector3.ZERO,6)
					G.rope(g,[Vector3((.36+.3*j)*s,1.42,-.46),Vector3((.62+.1*j)*s,1.,-.2),Vector3(.24*s,.66,-.1)],.026,["e0303c","8fe04a","4fc8f0","f0b03a"][j+int(s>0)*2],1.,4)
			G.cluster(g,Vector3(.44,.66,-.1),Vector3(.2,.2,.2),5,.17,"b05a70",.4)
			G.eye(g,Vector3(.52,.86,.1),.1,"ff4a4a",Vector3(.3,.6,1))
		38:
			for j in 10:
				var a=j*TAU/10.+.2
				var o=Vector3(sin(a),0,cos(a))
				if o.z>.7:continue
				G.rope(g,[Vector3(0,.3,-.1)+o*.3,Vector3(0,.66,-.1)+o*.8,Vector3(0,.0,0)+o*1.3,Vector3(0,-.84,0)+o*1.56],.14,"5a4258" if j%2 else "7a5a70",.25,7)
			for j in 9:
				var a=(j-4)*.38
				G.horn(g,Vector3(.3*sin(a),.94,-.3),Vector3(sin(a)*1.4,1.2,-.3),Vector3(sin(a)*.3,1,0),.9-.07*absf(j-4),.06,"c9a8c0",3)
			G.sac(g,Vector3(0,.42,.3),.2,"c46af0",1.,5)
			for s in [-1,1]:G.sac(g,Vector3(.44*s,.78,-.1),.2,"c46af0",.8,3)
		39:
			for s in [-1,1]:
				G.horn(g,Vector3(.18*s,1.12,.0),Vector3(s,.8,-.3),Vector3(.1*s,1,.5),1.2,.15,"f0c04a",6)
				for j in 4:G.horn(g,Vector3((.22+.12*j)*s,.84-.08*j,-.36),Vector3(.7*s,1,-.7),Vector3(.3*s,1,-.2),.8-.1*j,.1,BONE,4)
				g.solid(Vector3(.5*s,.76,0),Vector3(.52,.4,.6),"3a2628",.62,Vector3(0,0,-.3*s),8)
			G.flames(g,Vector3(-.3,.84,-.36),4,.7,.1)
			G.crystals(g,Vector3(.34,.8,-.36),Vector3(.3,1,-.3),4,.7,.11)
			G.coil(g,Vector3(0,.8,-.44),.7,.12)
			for j in 9:g.solid(Vector3(.34*sin(j*2.3),.04+.08*j,.28+.03*cos(j)),Vector3(.28,.05,.1),G.lit("ff3a5a",1.),.6,Vector3(0,0,.8*sin(j*1.9)),5)

# Things carried in the right hand. The grip is at the wrist.
static func held(g,id):
	var h=Vector3(-.04,-.78,.24)
	match id:
		2:
			g.rod(h-Vector3(0,0,.2),h+Vector3(0,0,.42),.055,"5a3a26",1.,7)
			g.box(h+Vector3(0,-.12,.86),Vector3(.05,.56,.86),"b9bcb4")
			g.box(h+Vector3(0,-.4,.86),Vector3(.03,.08,.88),"e6e8e0")
			g.solid(h+Vector3(0,-.28,1.02),Vector3(.06,.26,.4),"7d1f1e",.7,Vector3.ZERO,5)
			g.rod(h+Vector3(-.04,.06,1.16),h+Vector3(.04,.06,1.16),.06,DARK,1.,8)
		5:
			g.box(h+Vector3(0,-.14,.06),Vector3(.62,.5,.56),"c79a3a")
			g.box(h+Vector3(0,-.43,.06),Vector3(.7,.12,.64),IRON)
			for s in [-1,1]:g.rod(h+Vector3(.2*s,.1,0),h+Vector3(.16*s,.42,-.1),.06,"a9aa9e",1.,7)
			for j in 4:g.box(h+Vector3(-.24+.16*j,-.14,.35),Vector3(.07,.44,.02),DARK,Vector3(0,0,.5))
		7:
			g.rod(h-Vector3(0,-.1,.7),h+Vector3(0,-.1,1.),.05,"4a3526",1.,7)
			for s in [-1,1]:
				g.solid(h+Vector3(0,-.1+.34*s,.92),Vector3(.06,.46,.46),"9aa0a0",1.9,Vector3(0 if s>0 else PI,0,0),4)
				g.box(h+Vector3(0,-.1+.58*s,.92),Vector3(.03,.05,.86),"e6e8e0")
			g.solid(h+Vector3(0,.3,1.02),Vector3(.07,.3,.3),"7d1f1e",.7,Vector3.ZERO,5)
		29:
			G.rope(g,[h,h+Vector3(.06,-.1,.3),h+Vector3(.0,-.06,.62)],.05,"8b8d86",1.)
			g.solid(h+Vector3(0,-.04,.86),Vector3.ONE*.56,IRON,.72,Vector3.ZERO,9)
			for j in 9:
				var d=Vector3(cos(j*2.4),sin(j*1.7),sin(j*2.4)).normalized()
				g.rod(h+Vector3(0,-.04,.86)+d*.2,h+Vector3(0,-.04,.86)+d*.46,.06,"a9aa9e",.05,5)
		32:
			g.rod(h-Vector3(0,0,.5),h+Vector3(0,0,1.),.055,"4a3526",1.,7)
			g.box(h+Vector3(0,0,1.04),Vector3(.44,.86,.46),"5d625e")
			for s in [-1,1]:g.box(h+Vector3(0,.44*s,1.04),Vector3(.52,.1,.54),"c9a24a")
		33:
			g.box(h+Vector3(.1,.1,.1),Vector3(.12,1.3,.92),"7f5e3e")
			for y in [-.4,.1,.6]:g.box(h+Vector3(.17,y,.1),Vector3(.05,.09,.96),IRON)
			for j in 4:g.rod(h+Vector3(.16,-.4+.3*j,.1),h+Vector3(.42,-.4+.3*j,.1),.05,"a9aa9e",.05,5)
