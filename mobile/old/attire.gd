extends RefCounted
# Base clothing of every person: sixteen classes, eleven story pilots, military
# allies and civilians. Each entry picks cuts from the drawers below. Gear that
# is found or upgraded sits on top (trappings.gd).
const T=preload("res://old/tailor.gd")
const DARK="272b30"
const STEEL="5d6265"
const PALE="777c7b"
const BONE="d9c49a"
const RED="b93629"
const TONES=["bd875c","8d5a3a","d3a077","6b432c","a87650"]
const HAIRS=["392b25","1f1b1a","6e4a2b","8d8a83","a5793f"]
# c main cloth, p trousers, g leather and webbing, k accent.
const JOBS=[
	{"c":"a94329","p":"5a5136","g":"4d3a27","k":"d8a94a","top":"tactical","arm":"rolled","leg":"cargo","head":"goggles","pack":"breach","pad":"pad"},
	{"c":"d08c22","p":"4a5358","g":"3b3a37","k":"f2b841","top":"apron","arm":"hydraulic","leg":"cargo","head":"hardhat","pack":"crane","pad":"","boot":"heavy"},
	{"c":"3f8586","p":"33424a","g":"2b3438","k":"53d6de","top":"hoodie","arm":"long","leg":"tight","head":"visor","pack":"rotors","pad":""},
	{"c":"85764a","p":"55503a","g":"5b4022","k":"e4b84e","top":"coat","arm":"long","leg":"cargo","head":"peaked","pack":"banner","pad":"mantle","tail":"greatcoat","boot":"tall"},
	{"c":"69747b","p":"3a4044","g":"2e3133","k":"d98a35","top":"plate","arm":"plate","leg":"plate","head":"great","pack":"furnace","pad":"massive","tail":"tassets","boot":"heavy"},
	{"c":"829351","p":"4c4638","g":"5a3a2c","k":"c0dc57","top":"bare","arm":"mutant","leg":"torn","head":"mutant","pack":"spines","pad":"growth","skin":"8f9a5c","boot":"claw"},
	{"c":"4a5a3e","p":"454a34","g":"3f3826","k":"8c8640","top":"jacket","arm":"long","leg":"cargo","head":"ghillie","pack":"barrel","pad":"","tail":"shroud"},
	{"c":"7a4630","p":"4f3a30","g":"2e2824","k":"ff9a34","top":"quilt","arm":"quilt","leg":"quilt","head":"blast","pack":"bombs","pad":"","tail":"shellbelt","boot":"heavy"},
	{"c":"cfd3bf","p":"5f7474","g":"8a4136","k":"d23b2a","top":"jacket","arm":"band","leg":"cargo","head":"medic","pack":"cross","pad":"","tail":"smock"},
	{"c":"8f4a30","p":"4d3a2c","g":"35281f","k":"ded2b0","top":"bare","arm":"wrap","leg":"torn","head":"horns","pack":"greataxes","pad":"fur","tail":"kilt","boot":"fur"},
	{"c":"6d5a86","p":"2f2a38","g":"3a2f35","k":"b887e1","top":"robe","arm":"robe","leg":"tight","head":"skull","pack":"lyre","pad":"","tail":"bell","boot":"wrap"},
	{"c":"a9b13c","p":"8b9437","g":"31382b","k":"8be04b","top":"hazmat","arm":"puffy","leg":"wader","head":"hazmat","pack":"flask","pad":"","boot":"heavy"},
	{"c":"2f4660","p":"1f2a36","g":"1f262d","k":"8fd9ec","top":"suit","arm":"tight","leg":"tight","head":"ninja","pack":"blades","pad":"","tail":"streamer","boot":"wrap"},
	{"c":"3b5f9c","p":"2c3b48","g":"20272e","k":"63d0ff","top":"jacket","arm":"cable","leg":"cargo","head":"tech","pack":"tesla","pad":"pad"},
	{"c":"b3a88c","p":"56616b","g":"4b3521","k":"5fa8a0","top":"patched","arm":"wrap","leg":"patched","head":"boonie","pack":"hoard","pad":""},
	{"c":"23704f","p":"2e2b30","g":"4a2f20","k":"f0c648","top":"coat","arm":"long","leg":"tight","head":"stetson","pack":"satchel","pad":"","tail":"swallow","boot":"western"}]
# PILOT, MECHANIC, MEDIC, FIREFIGHTER, HUNTER, DRIVER, COURIER, SCIENTIST, BRAWLER, HANDLER, CARRIER
const PILOTS=[
	{"c":"6e653d","p":"5c5132","g":"6b4a2a","k":"c13d24","top":"tactical","arm":"rolled","leg":"cargo","head":"pilot","pack":"ruck","pad":"","tail":"scarf","k2":"b43523"},
	{"c":"3d5e78","p":"3d5e78","g":"3b3a37","k":"f2b841","top":"apron","arm":"rolled","leg":"cargo","head":"cap","pack":"tools","pad":"","boot":"heavy"},
	{"c":"c8cdb9","p":"56706e","g":"8a4136","k":"d23b2a","top":"jacket","arm":"band","leg":"cargo","head":"scrubs","pack":"medbag","pad":""},
	{"c":"b89a3c","p":"b08f36","g":"2f2d2b","k":"e6e2b4","top":"quilt","arm":"quilt","leg":"wader","head":"fire","pack":"airtank","pad":"","boot":"heavy"},
	{"c":"5e6b3c","p":"5b4a35","g":"4b3521","k":"c98b3c","top":"jacket","arm":"long","leg":"cargo","head":"hood","pack":"quiver","pad":"","tail":"cape"},
	{"c":"8a3a2c","p":"333c4a","g":"2a2624","k":"e8dfc4","top":"tactical","arm":"long","leg":"jeans","head":"cap","pack":"small","pad":""},
	{"c":"d08a30","p":"2f3b46","g":"2b2e31","k":"f3ead0","top":"suit","arm":"tight","leg":"tight","head":"bike","pack":"messenger","pad":"","boot":"sneaker"},
	{"c":"d5d4c8","p":"4b4f58","g":"3d3b3a","k":"6fc0c9","top":"coat","arm":"long","leg":"jeans","head":"glasses","pack":"small","pad":"","tail":"coat"},
	{"c":"a83a2c","p":"3a3d44","g":"3a2a20","k":"e5d6a6","top":"bare","arm":"wrap","leg":"jeans","head":"mohawk","pack":"","pad":"spike","w":1.08},
	{"c":"6a7440","p":"6b5b3e","g":"5a3b22","k":"d9b25c","top":"patched","arm":"rolled","leg":"cargo","head":"boonie","pack":"leash","pad":"pad"},
	{"c":"5c6348","p":"4a4a3e","g":"3d3022","k":"b98a4a","top":"tactical","arm":"rolled","leg":"cargo","head":"beanie","pack":"heap","pad":"pad","w":1.08,"boot":"heavy"}]
# Same order as squad.gd SOLDIERS.
const ALLIES=[
	{"c":"5c6041","p":"4c5038","g":"3c3529","k":"b9ab7c","top":"tactical","arm":"long","leg":"cargo","head":"steel","pack":"ruck","pad":""},
	{"c":"4c5254","p":"3b4146","g":"272b30","k":"b0493a","top":"tactical","arm":"rolled","leg":"tight","head":"beret","pack":"small","pad":"pad"},
	{"c":"5a5b45","p":"45472f","g":"2e2d28","k":"d39b3c","top":"plate","arm":"long","leg":"plate","head":"steel","pack":"ammo","pad":"massive","w":1.1,"boot":"heavy"},
	{"c":"6b5136","p":"4c4636","g":"33271c","k":"b5472e","top":"tactical","arm":"rolled","leg":"cargo","head":"bandana","pack":"small","pad":"pad"},
	{"c":"616b45","p":"545a3b","g":"3f3826","k":"8c8640","top":"jacket","arm":"long","leg":"cargo","head":"ghillie","pack":"case","pad":"","tail":"ghillie"},
	{"c":"5b5f43","p":"4d4c38","g":"33302a","k":"d18f35","top":"tactical","arm":"long","leg":"cargo","head":"goggles","pack":"ammo","pad":""},
	{"c":"80502f","p":"54452f","g":"33302a","k":"efb23c","top":"quilt","arm":"quilt","leg":"cargo","head":"blast","pack":"shells","pad":"quilt","w":1.08,"boot":"heavy"},
	{"c":"6a4a38","p":"3f3833","g":"2a2624","k":"e0702c","top":"hazmat","arm":"puffy","leg":"wader","head":"mask","pack":"tanks","pad":"","boot":"heavy"},
	{"c":"3f5057","p":"343e45","g":"262a2e","k":"aeb8ac","top":"plate","arm":"plate","leg":"plate","head":"riot","pack":"small","pad":"pad","w":1.08},
	{"c":"cdbda0","p":"5b6552","g":"7d4034","k":"d23b2a","top":"tactical","arm":"band","leg":"cargo","head":"medic","pack":"medbag","pad":""},
	{"c":"8a6b34","p":"4a4a3e","g":"3a332a","k":"f2b841","top":"apron","arm":"rolled","leg":"cargo","head":"hardhat","pack":"tools","pad":""},
	{"c":"585d45","p":"4b4f3b","g":"37322a","k":"c4574a","top":"jacket","arm":"long","leg":"cargo","head":"headset","pack":"radio","pad":""},
	{"c":"4b5f66","p":"3b464c","g":"2a3034","k":"53d6de","top":"hoodie","arm":"long","leg":"tight","head":"visor","pack":"drone","pad":""},
	{"c":"6d6845","p":"4a4a3e","g":"37322a","k":"e2a33f","top":"tactical","arm":"rolled","leg":"cargo","head":"welder","pack":"tools","pad":"pad"},
	{"c":"606b4b","p":"555a40","g":"3c3529","k":"a9b68a","top":"suit","arm":"tight","leg":"tight","head":"boonie","pack":"small","pad":"","tail":"scarf"},
	{"c":"5d5b3a","p":"4d4b33","g":"4b3521","k":"e4b84e","top":"coat","arm":"long","leg":"cargo","head":"peaked","pack":"radio","pad":"epaulette","tail":"coat"},
	{"c":"2f383f","p":"262d33","g":"1b2024","k":"6fd06f","top":"suit","arm":"tight","leg":"tight","head":"nods","pack":"small","pad":"pad"},
	{"c":"5f6467","p":"3f4446","g":"2c3033","k":"ffb64a","top":"plate","arm":"plate","leg":"plate","head":"great","pack":"reactor","pad":"massive","w":1.2,"boot":"heavy"}]
const CIVIL=[
	{"c":"3f5a78","p":"3a4350","g":"4a3a2c","k":"cfc7b0","top":"flannel","arm":"rolled","leg":"jeans","head":"cap","pack":"small","pad":"","tone":0},
	{"c":"a34a55","p":"37404e","g":"4a3a2c","k":"e2d6bd","top":"hoodie","arm":"long","leg":"jeans","head":"ponytail","pack":"small","pad":"","tone":2,"hair":2,"boot":"sneaker","w":.93},
	{"c":"c9a23b","p":"5d5a4c","g":"39342e","k":"f0f0dc","top":"apron","arm":"rolled","leg":"jeans","head":"hardhat","pack":"","pad":"","tone":1},
	{"c":"5f8f86","p":"5f8f86","g":"7d6a55","k":"e9e6d8","top":"jacket","arm":"bare","leg":"tight","head":"bun","pack":"","pad":"","tone":3,"hair":1,"boot":"sneaker","w":.93},
	{"c":"8a6a45","p":"4e4738","g":"4b3521","k":"d9bd83","top":"flannel","arm":"rolled","leg":"patched","head":"straw","pack":"","pad":"","tone":4},
	{"c":"6b4d5d","p":"34323a","g":"41342c","k":"c9b9c4","top":"coat","arm":"long","leg":"tight","head":"bun","pack":"satchel","pad":"","tail":"coat","tone":2,"hair":3},
	{"c":"b5642f","p":"3a4656","g":"353330","k":"e8dcc0","top":"hoodie","arm":"long","leg":"jeans","head":"bike","pack":"messenger","pad":"","tone":1,"boot":"sneaker","w":.93},
	{"c":"dbd6c6","p":"33363e","g":"3d2d28","k":"8e2f2b","top":"shirt","arm":"rolled","leg":"tight","head":"bald","pack":"","pad":"","tone":4,"w":1.09}]

static func look(id):
	return {"j":JOBS,"p":PILOTS,"a":ALLIES,"c":CIVIL}[id[0]][id.substr(1).to_int()]

static func skin(o):return o.get("skin",TONES[o.get("tone",0)])

# Darker cloth for higher ranks, as the four uniforms have always had.
static func cloth(c,rank):
	var worn=Color(c)
	worn.s*=.8
	return worn.darkened([.06,.1,.36,.6][rank])

# --- Torso -------------------------------------------------------------------
static func trunk(g,c,p,flat=0.):
	g.solid(Vector3(0,.065,0),Vector3(.45,.27,.318),p,.93)
	g.loft([[.13,.44,.335,0],[.219,.442,.336,-.005],[.306,.42,.315,-.008],[.45,.525,.392,.012-flat],[.545,.576,.39,.008],[.6,.55,.35,-.004],[.65,.4,.29,-.016],[.69,.23,.23,-.018]],c,10)

static func belt(g,c,buckle="ab9261"):
	g.solid(Vector3(0,.143,0),Vector3(.475,.08,.36),c)
	g.box(Vector3(0,.145,.186),Vector3(.09,.066,.03),buckle)
	for s in [-1,1]:g.box(Vector3(.2*s,.1,.12),Vector3(.1,.13,.1),T.shade(c,-.09))

static func torso(g,o,rank):
	var c=cloth(o.c,rank)
	var tone=skin(o)
	var lead=o.g
	g.solid(Vector3(0,.7,.004),Vector3(.175,.17,.18),tone,1.06)
	match o.top:
		"bare":
			g.solid(Vector3(0,.065,0),Vector3(.45,.27,.318),o.p,.93)
			g.loft([[.13,.42,.31,0],[.25,.4,.29,-.004],[.36,.46,.33,.0],[.47,.56,.4,.012],[.55,.59,.39,.006],[.62,.5,.32,-.01],[.69,.25,.22,-.02]],tone,10)
			for s in [-1,1]:
				g.solid(Vector3(.118*s,.488,.176),Vector3(.21,.14,.09),T.shade(tone,-.05),.8,Vector3(-.2,0,.1*s),6)
				for j in 3:g.solid(Vector3(.058*s,.39-.07*j,.147),Vector3(.1,.058,.05),T.shade(tone,.07),.8,Vector3.ZERO,6)
				g.solid(Vector3(.12*s,.44,-.155),Vector3(.2,.3,.07),T.shade(tone,.1),.8,Vector3(0,0,.12*s),6)
			for z in [.17,-.17]:g.limb(Vector3(.22,.6,.6*z),Vector3(-.2,.2,z),[[0,.075,.05],[1,.075,.05]],lead,4)
			belt(g,lead,o.k)
		"robe":
			trunk(g,c,o.p)
			g.loft([[.44,.62,.47,0],[.56,.66,.47,-.01],[.64,.5,.38,-.02],[.73,.34,.33,-.03]],T.shade(c,.22),10)
			g.box(Vector3(0,.35,.185),Vector3(.13,.44,.03),T.shade(c,.36),Vector3(.05,0,0))
			g.solid(Vector3(0,.16,0),Vector3(.47,.055,.36),"bfa572",.95)
			g.cord([Vector3(.09,.15,.2),Vector3(.11,.0,.23),Vector3(.1,-.16,.25)],.02,"bfa572")
			g.box(Vector3(0,.5,.21),Vector3(.09,.09,.03),o.k,Vector3(0,0,.785))
		"suit":
			trunk(g,c,o.p,.02)
			for s in [-1,1]:
				g.solid(Vector3(.12*s,.48,.176),Vector3(.2,.15,.06),T.shade(c,.3),.8,Vector3(-.1,0,.13*s),6)
				g.limb(Vector3(.21*s,.6,.05),Vector3(.09*s,.2,.17),[[0,.035,.035],[1,.035,.035]],o.k,4)
			g.box(Vector3(0,.32,.166),Vector3(.18,.2,.03),T.shade(c,.36))
			g.loft([[.6,.3,.3,0],[.73,.235,.255,0]],T.shade(c,.3),8)
			belt(g,lead,PALE)
		"plate":
			trunk(g,T.shade(c,.42),o.p)
			g.loft([[.2,.5,.4,.02],[.42,.6,.47,.03],[.55,.64,.46,.01],[.64,.48,.38,-.01]],c,8)
			g.box(Vector3(0,.49,.262),Vector3(.32,.19,.05),T.shade(c,-.1),Vector3(-.09,0,0))
			for j in 3:g.solid(Vector3(0,.33-.075*j,.196-.008*j),Vector3(.42-.03*j,.07,.09),T.shade(c,.12+.08*j),.94)
			for x in [-.13,.13]:
				for y in [.42,.56]:g.solid(Vector3(x,y,.285),Vector3(.03,.03,.03),PALE,1,Vector3(PI*.5,0,0),6)
			g.loft([[.6,.42,.4,0],[.74,.36,.36,0]],T.shade(c,.25),8)
			belt(g,lead,o.k)
		"quilt":
			trunk(g,T.shade(c,.3),o.p)
			for j in 4:g.solid(Vector3(0,.225+j*.095,.008),Vector3(.5+.035*mini(j,2),.09,.42+.02*mini(j,2)),T.shade(c,.07*(j%2)),.97)
			g.box(Vector3(0,.38,.232),Vector3(.05,.42,.03),DARK)
			for s in [-1,1]:g.box(Vector3(.16*s,.3,.232),Vector3(.12,.05,.03),o.k)
			g.loft([[.57,.5,.42,0],[.7,.44,.42,-.03],[.79,.41,.41,-.05]],T.shade(c,.14),8)
			belt(g,lead,o.k)
		"hazmat":
			trunk(g,c,o.p)
			g.loft([[.16,.5,.4,0],[.3,.52,.41,0],[.46,.58,.45,.01],[.58,.56,.42,0],[.68,.36,.34,-.01]],c,10)
			g.box(Vector3(0,.4,.226),Vector3(.045,.46,.03),DARK)
			for y in [.29,.52]:g.solid(Vector3(0,y,.004),Vector3(.565,.03,.45),T.shade(c,.42))
			g.box(Vector3(-.13,.47,.234),Vector3(.12,.1,.02),"efe6c6")
			g.cross(Vector3(-.13,.47,.247),.07,DARK,Vector3(0,0,.785))
			belt(g,lead,o.k)
		_:
			trunk(g,c,o.p)
			var dark=T.shade(c,.24)
			if o.top in ["shirt","flannel"]:
				var plaid=o.top=="flannel"
				g.box(Vector3(0,.4,.19),Vector3(.11 if plaid else .035,.46,.05),"d9d2bd" if plaid else T.shade(c,.12),Vector3(-.03,0,0))
				if plaid:
					for j in 3:g.solid(Vector3(0,.27+j*.125,.004),Vector3(.475+.04*j,.028,.36+.022*j),T.shade(c,.32))
					for s in [-1,1]:g.box(Vector3(.15*s,.4,.195),Vector3(.028,.42,.03),T.shade(c,.32))
			else:
				g.loft([[.1,.5,.385,0],[.17,.48,.37,0]],dark,10)
				g.box(Vector3(.01,.39,.193),Vector3(.035,.46,.045),dark,Vector3(-.05,0,0))
				for s in [-1,1]:
					g.box(Vector3(.135*s,.47,.206),Vector3(.13,.12,.04),dark,Vector3(-.08,0,0))
					g.box(Vector3(.135*s,.52,.222),Vector3(.14,.045,.03),T.shade(c,-.08),Vector3(-.08,0,0))
			for s in [-1,1]:g.solid(Vector3(.085*s,.655,.1),Vector3(.13,.12,.05),T.shade(c,.12),.8,Vector3(.4,0,-.55*s),6)
			match o.top:
				"coat":
					for s in [-1,1]:
						g.solid(Vector3(.1*s,.53,.2),Vector3(.13,.26,.04),T.shade(c,.3),.55,Vector3(-.1,0,-.24*s),6)
						for j in 3:g.solid(Vector3(.055*s,.41-.09*j,.205),Vector3(.026,.026,.02),o.k,1,Vector3(PI*.5,0,0),6)
					g.loft([[.61,.4,.34,-.01],[.74,.35,.33,-.03]],T.shade(c,.12),8)
				"hoodie":
					g.solid(Vector3(0,.63,-.14),Vector3(.4,.2,.2),T.shade(c,.16),.76,Vector3(-.5,0,0))
					for s in [-1,1]:g.rod(Vector3(.05*s,.61,.16),Vector3(.06*s,.43,.215),.011,o.k)
					g.box(Vector3(0,.25,.185),Vector3(.3,.14,.04),dark)
				"apron":
					g.box(Vector3(0,.38,.215),Vector3(.33,.4,.035),lead,Vector3(-.03,0,0))
					g.box(Vector3(0,.4,.24),Vector3(.2,.13,.03),T.shade(lead,-.12))
					g.rod(Vector3(-.05,.39,.255),Vector3(-.06,.5,.262),.014,"a43b28")
					g.rod(Vector3(.04,.39,.255),Vector3(.04,.52,.262),.012,PALE)
					for y in [.29,.44]:g.solid(Vector3(0,y,0),Vector3(.555 if y>.4 else .48,.045,.42 if y>.4 else .36),"efe9b0")
					g.drape(.14,-.3,Vector2(.24,.2),Vector2(.27,.25),-.95,.95,T.shade(lead,-.05),.7,null,5,.02)
				"tactical":
					g.loft([[.235,.475,.37,.004],[.44,.565,.43,.016],[.545,.56,.42,.008]],T.shade(lead,-.03),10)
					for s in [-1,1]:
						g.box(Vector3(.17*s,.6,0),Vector3(.09,.075,.38),lead)
						g.box(Vector3(.205*s,.32,.14),Vector3(.1,.14,.16),T.shade(lead,-.12))
					for j in 3:
						g.box(Vector3(-.13+.13*j,.325,.222),Vector3(.105,.155,.075),T.shade(lead,-.14))
						g.box(Vector3(-.13+.13*j,.4,.228),Vector3(.112,.05,.085),T.shade(lead,-.24))
					g.box(Vector3(-.12,.51,.222),Vector3(.16,.07,.03),o.k)
				"patched":
					for j in 6:g.box(Vector3(.19*sin(j*2.3),.25+j*.058,.2 if j%2 else -.19),Vector3(.12,.1,.025),[o.k,"5c6b58","84402f"][j%3],Vector3(0,0,j*.7))
					g.limb(Vector3(-.2,.61,.1),Vector3(.2,.2,.18),[[0,.08,.05],[1,.08,.05]],lead,4)
			belt(g,lead)

static func tail(g,o,rank):
	var c=cloth(o.c,rank)
	var trim=o.k if rank==3 else T.shade(c,.3)
	match o.get("tail",""):
		"coat":
			for s in [-1,1]:g.drape(.16,-.42,Vector2(.245,.19),Vector2(.37,.33),s*.62,s*3.1,c,.75,trim,6)
		"duster":
			for s in [-1,1]:g.drape(.16,-.62,Vector2(.245,.19),Vector2(.42,.42),s*.8,s*3.08,c,.95,trim,6,.05)
		"robe":g.drape(.17,-.68,Vector2(.25,.2),Vector2(.4,.4),.35,TAU-.35,c,.5,trim,13,.09)
		"kilt":
			g.drape(.16,-.2,Vector2(.25,.2),Vector2(.34,.29),.3,TAU-.3,T.shade(o.g,-.05),.6,null,11,.12)
			g.drape(.15,-.3,Vector2(.255,.21),Vector2(.3,.27),-.4,.4,c,.7,null,3,.07)
		"cape","ghillie":
			g.drape(.66,-.24,Vector2(.3,.24),Vector2(.47,.5),1.35,TAU-1.35,c,.85,trim,9,.16)
			if o.tail=="ghillie":rags(g,26)
		"greatcoat":
			# Falls from the shoulders to the boots, a short cape over it.
			for s in [-1,1]:g.drape(.17,-.7,Vector2(.25,.2),Vector2(.47,.44),s*.5,s*3.12,c,.6,trim,7,.03)
			g.drape(.7,.2,Vector2(.27,.22),Vector2(.46,.4),.95,TAU-.95,T.shade(c,.1),.45,T.shade(o.k,.4),11)
			g.drape(.16,-.66,Vector2(.225,.17),Vector2(.4,.36),.9,TAU-.9,"8e2f26",.5,null,9)
		"smock":
			for s in [-1,1]:g.drape(.17,-.36,Vector2(.25,.19),Vector2(.36,.33),s*.3,s*3.1,c,.55,o.k,7)
		"tassets":
			# Plates that hang from the belt all round.
			for j in 7:
				var a=j*TAU/7.
				var p=Vector3(sin(a)*.27,-.02,cos(a)*.215)
				g.solid(p,Vector3(.23,.3,.06),T.shade(c,.08*(j%2)),.78,Vector3(-.2,a,0),6)
				g.box(p+Vector3(sin(a)*.045,-.09,cos(a)*.045),Vector3(.15,.03,.02),o.k,Vector3(-.2,a,0))
		"shroud":
			g.drape(.68,-.56,Vector2(.31,.25),Vector2(.5,.52),1.25,TAU-1.25,c,.8,trim,11,.22)
			rags(g,30,-.5)
		"shellbelt":
			# Shells as thick as a wrist all the way round the belly.
			for j in 9:
				var a=-2.05+j*.5125
				var p=Vector3(sin(a)*.262,.1,cos(a)*.205)
				g.rod(p-Vector3(0,.12,0),p+Vector3(0,.06,0),.036,"5d6a3a" if j%2 else "6b5a34",1.,7)
				g.rod(p+Vector3(0,.06,0),p+Vector3(0,.17,0),.036,o.k if j%2 else RED,.25,7)
			g.solid(Vector3(0,.06,0),Vector3(.5,.045,.39),DARK)
		"bell":
			# Hides the legs to the ankle: a bell of cloth that seems to float.
			g.drape(.18,-.79,Vector2(.27,.23),Vector2(.6,.62),.22,TAU-.22,c,.42,trim,15,.12)
			g.drape(.64,.12,Vector2(.28,.24),Vector2(.42,.4),1.1,TAU-1.1,T.shade(c,.2),.5,trim,9,.12)
		"swallow":
			# Two long tails, wide apart, and a collar turned up behind the ears.
			for s in [-1,1]:
				g.drape(.17,-.8,Vector2(.255,.2),Vector2(.6,.56),s*.95,s*2.85,c,.95,trim,6,.05)
				g.drape(.16,-.74,Vector2(.24,.18),Vector2(.55,.5),s*1.05,s*2.75,T.shade(o.k,.35),.9,null,5)
				g.solid(Vector3(.17*s,.73,-.09),Vector3(.09,.26,.24),T.shade(c,-.05),1.2,Vector3(0,.3*s,-.24*s),6)
		"streamer":
			# The scarf is longer than its wearer and never hangs still.
			g.solid(Vector3(0,.695,.012),Vector3(.4,.14,.4),o.k,.84)
			g.solid(Vector3(0,.64,.05),Vector3(.36,.1,.36),T.shade(o.k,.2),1.1)
			for s in [-1,1]:
				var rows=[]
				for r in 7:
					var t=r/6.
					# Out to the left and back, falling, so it never stands up behind the head.
					var p=Vector3(.06,.7,-.18).lerp(Vector3(1.05,.16,-1.) if s>0 else Vector3(.1,-.2,-.62),t)+Vector3(0,.09*sin(PI*t)+.05*sin(r*1.7+s),0)
					var half=(.08+(.13 if s>0 else .06)*t)*(1.-.5*float(r==6))
					var across=Vector3(.62,.3,.72) if s>0 else Vector3(1,.1,0)
					rows.append([p-across*half,p+across*half])
				g.cloth(rows,T.shade(o.k,.16 if s>0 else .28),.9,T.shade(o.k,.45))
		"scarf":
			var k=o.get("k2",o.k)
			g.solid(Vector3(0,.695,.012),Vector3(.33,.12,.34),k,.86)
			g.solid(Vector3(0,.65,.05),Vector3(.3,.1,.3),T.shade(k,.2),1.1)
			for s in [-1,1]:
				var x=.05+.075*s
				var rows=[]
				for r in 5:rows.append([Vector3(x-.05,.69-.06*r,-.17-.085*r),Vector3(x+.055,.7-.07*r,-.17-.08*r)])
				g.cloth(rows,k if s>0 else T.shade(k,.16),1.)

# Leaf strips sewn on a cape or on the shoulders.
static func rags(g,n,low=-.16):
	for i in n:
		var a=lerpf(1.4,TAU-1.4,fmod(i*.381,1.))
		var t=fmod(i*.618,1.)
		var p=Vector3(sin(a)*lerpf(.32,.47,t),lerpf(.6,low,t),cos(a)*lerpf(.26,.49,t))
		var from=g.mark()
		g.solid(p,Vector3(.075,.2,.05),["606434","8c8640","39462d","6f5d33"][i%4],.15,Vector3(cos(a)*.6,a,PI-.3*sin(i)),4)
		g.flex(from,func(_v):return .2+.7*t)

# --- Shoulders ---------------------------------------------------------------
static func pads(g,o,rank):
	var c=cloth(o.c,rank)
	for s in [-1,1]:
		match o.pad:
			"pad":
				g.solid(Vector3(.305*s,.592,0),Vector3(.25,.12,.32),T.shade(o.g,-.06),.72,Vector3(0,0,-.32*s))
				g.solid(Vector3(.32*s,.632,0),Vector3(.2,.05,.25),c,.8,Vector3(0,0,-.32*s))
			"epaulette":
				g.box(Vector3(.27*s,.635,0),Vector3(.24,.045,.17),o.k,Vector3(0,0,-.2*s))
				for j in 6:g.rod(Vector3(.375*s,.6,-.09+j*.036),Vector3(.4*s,.52,-.1+j*.04),.017,o.k)
			"mantle":
				g.solid(Vector3(.28*s,.625,0),Vector3(.3,.11,.36),T.shade(c,-.05),.7,Vector3(0,0,-.26*s))
				g.box(Vector3(.29*s,.68,0),Vector3(.2,.03,.14),T.shade(o.k,.15),Vector3(0,0,-.26*s))
				for j in 5:g.rod(Vector3(.39*s,.62,-.08+j*.04),Vector3(.42*s,.54,-.09+j*.045),.017,T.shade(o.k,.15))
			"massive":
				g.solid(Vector3(.37*s,.6,0),Vector3(.36,.22,.5),c,.72,Vector3(0,0,-.24*s))
				g.solid(Vector3(.4*s,.685,0),Vector3(.24,.07,.4),T.shade(c,-.13),.8,Vector3(0,0,-.24*s))
				g.solid(Vector3(.42*s,.49,0),Vector3(.3,.1,.45),T.shade(c,.3),.95,Vector3(0,0,-.12*s))
				for j in [-1,1]:g.solid(Vector3(.45*s,.62,.2*j),Vector3(.04,.05,.04),PALE,1,Vector3.ZERO,6)
			"quilt":
				for j in 3:g.solid(Vector3((.29+.035*j)*s,.63-.085*j,0),Vector3(.25,.11,.36),T.shade(c,.08*j),.85,Vector3(0,0,-.35*s))
			"fur":
				for j in 13:
					var a=j*TAU/13.
					var p=Vector3((.26+.11*cos(a))*s,.61+.02*sin(j*3.),.23*sin(a))
					g.solid(p,Vector3(.16,.21,.16),["6b5138","4d3825","8a6c49"][j%3],.25,Vector3(.7*sin(a),0,(-1.2-.3*cos(a))*s),5)
				g.solid(Vector3(.27*s,.63,0),Vector3(.3,.1,.4),"5c4530",.8,Vector3(0,0,-.25*s))
			"bone":
				g.solid(Vector3(.31*s,.61,.0),Vector3(.22,.17,.26),BONE,.7,Vector3(0,0,-.3*s))
				for j in [-1,1]:g.solid(Vector3((.33+.05*j)*s,.62,.125),Vector3(.05,.06,.03),"2a2226",.8,Vector3.ZERO,6)
				for j in 3:g.spike(Vector3((.3+.05*j)*s,.66,-.09+.06*j),Vector3((.37+.09*j)*s,.86-.03*j,-.16+.05*j),.034,BONE)
			"spike":
				if s<0:continue
				g.solid(Vector3(.31*s,.6,0),Vector3(.25,.14,.31),o.g,.74,Vector3(0,0,-.3*s))
				for j in 4:g.spike(Vector3(.33*s,.64,-.1+.07*j),Vector3(.43*s,.79,-.12+.08*j),.028,PALE)
			"growth":
				if s<0:
					g.ball(Vector3(.37*s,.62,-.02),Vector3(.52,.5,.56),T.shade(skin(o),-.06))
					g.ball(Vector3(.2*s,.68,-.2),Vector3(.42,.36,.36),T.shade(skin(o),.06))
					for j in 5:g.spike(Vector3((.36+.06*sin(j*2.))*s,.78,-.18+.08*j),Vector3((.52+.1*sin(j*2.))*s,1.12-.05*absf(j-2),-.3+.1*j),.055,BONE)
					for j in 4:g.ball(Vector3((.44-.02*j)*s,.5+.06*j,.17-.02*j),Vector3.ONE*(.1-.012*j),T.glow(o.k,.55),6)
				else:g.solid(Vector3(.3*s,.585,0),Vector3(.2,.15,.25),T.shade(skin(o),.08),.7,Vector3(0,0,-.3*s))
	if rank==0:return
	# Rank paint and metal sit on the shoulder line where the camera sees them.
	var wide=.4 if o.pad in ["massive","growth","fur"] else .315
	var high=.72 if o.pad in ["massive","fur"] else .655
	for s in [-1,1]:
		if rank==1:
			for j in 2:g.box(Vector3(wide*s,high,-.06+.12*j),Vector3(.21,.03,.05),"efe3bd",Vector3(0,0,-.28*s))
		else:
			g.solid(Vector3(wide*s,high,0),Vector3(.25,.06,.3),"7a7f80" if rank==2 else "d5a53c",.8,Vector3(0,0,-.28*s))
			g.solid(Vector3(wide*s,high+.03,0),Vector3(.18,.045,.22),c,.8,Vector3(0,0,-.28*s))
			for j in rank:g.box(Vector3(wide*s,high+.06,-.055*(rank-1)+.11*j),Vector3(.13,.02,.035),"f2dfa0",Vector3(0,0,-.28*s))
	if rank==3:g.drape(.665,.24,Vector2(.31,.24),Vector2(.46,.36),1.2,TAU-1.2,c,.6,"d5a53c",9)

# --- Packs -------------------------------------------------------------------
# Nothing below the shoulders may pass z -.52: the spare gun hangs there.
static func pack(g,o,rank):
	var c=cloth(o.c,rank)
	var l=o.g
	var k=o.k
	match o.pack:
		"ruck":
			g.solid(Vector3(0,.4,-.32),Vector3(.44,.48,.26),T.shade(l,-.2),.93)
			g.solid(Vector3(0,.6,-.32),Vector3(.47,.12,.3),T.shade(l,-.32),.9)
			g.box(Vector3(0,.32,-.455),Vector3(.3,.2,.05),T.shade(l,-.27))
			for s in [-1,1]:
				g.box(Vector3(.255*s,.36,-.32),Vector3(.1,.26,.2),T.shade(l,-.1))
				g.box(Vector3(.12*s,.42,-.47),Vector3(.04,.42,.03),DARK)
			g.rod(Vector3(-.27,.705,-.3),Vector3(.27,.705,-.3),.085,c)
			for s in [-1,1]:g.rod(Vector3(.17*s,.705,-.3),Vector3(.13*s,.705,-.3),.092,DARK)
		"small":
			g.solid(Vector3(0,.42,-.29),Vector3(.34,.38,.2),T.shade(c,.2),.86)
			g.box(Vector3(0,.36,-.395),Vector3(.23,.16,.05),k)
		"tools":
			g.box(Vector3(0,.42,-.33),Vector3(.52,.44,.27),k)
			g.box(Vector3(0,.42,-.47),Vector3(.45,.08,.03),DARK)
			for s in [-1,1]:
				g.box(Vector3(.23*s,.42,-.33),Vector3(.05,.47,.3),DARK)
				g.rod(Vector3(.14*s,.6,-.3),Vector3(.23*s,1.13,-.36),.03,STEEL)
				g.solid(Vector3(.23*s,1.13,-.36),Vector3(.08,.05,.08),DARK)
			g.rod(Vector3(0,.6,-.3),Vector3(0,1.02,-.42),.03,STEEL)
			g.box(Vector3(0,.72,-.3),Vector3(.24,.17,.2),"6e5a35")
			g.rod(Vector3(0,.74,-.24),Vector3(0,.8,.0),.034,DARK)
			g.rod(Vector3(.33,.1,-.2),Vector3(.33,.5,-.24),.028,"9b3426")
			g.solid(Vector3(.33,.54,-.245),Vector3(.09,.11,.05),PALE,.8)
		"drone":
			g.solid(Vector3(0,.38,-.3),Vector3(.38,.42,.22),T.shade(l,-.14),.9)
			g.box(Vector3(0,.4,-.42),Vector3(.24,.16,.03),T.glow(k,.6))
			g.box(Vector3(0,.63,-.3),Vector3(.44,.05,.27),STEEL)
			g.solid(Vector3(0,.75,-.31),Vector3(.24,.13,.26),"d8d4c2",.7)
			g.box(Vector3(0,.74,-.17),Vector3(.12,.05,.03),T.glow(k,.9))
			for x in [-1,1]:
				for z in [-1,1]:
					var tip=Vector3(.33*x,.84,-.3+.17*z)
					g.rod(Vector3(.08*x,.76,-.31+.06*z),tip,.028,DARK)
					g.solid(tip+Vector3(0,.03,0),Vector3(.29,.022,.29),T.shade(c,-.15),1,Vector3.ZERO,10)
					g.solid(tip+Vector3(0,.045,0),Vector3(.08,.03,.08),DARK)
		"radio":
			g.box(Vector3(0,.42,-.31),Vector3(.4,.44,.23),"4c5236")
			g.box(Vector3(0,.52,-.43),Vector3(.32,.15,.02),"24281f")
			for j in 3:g.box(Vector3(-.1+.1*j,.54,-.445),Vector3(.05,.04,.015),T.glow(k,.7))
			g.rod(Vector3(-.12,.66,-.27),Vector3(.1,.69,-.25),.032,DARK)
			var from=g.mark()
			g.rod(Vector3(-.17,.6,-.35),Vector3(-.2,1.56,-.42),.016,DARK,.5)
			g.cloth([[Vector3(-.2,1.2,-.4),Vector3(-.2,1.52,-.42)],[Vector3(-.3,1.23,-.5),Vector3(-.3,1.5,-.52)],[Vector3(-.4,1.26,-.6),Vector3(-.41,1.47,-.63)],[Vector3(-.52,1.36,-.7),Vector3(-.52,1.37,-.7)]],RED if o.head=="peaked" else T.shade(c,-.2),1.)
			g.flex(from,func(v):return (v.y-.8)*.4+maxf(0.,-.2-v.x)*2.)
		"ammo":
			g.box(Vector3(0,.4,-.31),Vector3(.46,.36,.23),T.shade(l,-.1))
			for s in [-1,1]:g.box(Vector3(.14*s,.66,-.3),Vector3(.2,.17,.2),"5b6138")
			g.box(Vector3(0,.4,-.435),Vector3(.3,.1,.02),k)
			for j in 7:g.rod(Vector3(-.3+.018*j,.5-.05*j,-.2+.03*j),Vector3(-.36+.018*j,.5-.05*j,-.17+.03*j),.017,"d8a444")
		"reactor":
			g.solid(Vector3(0,.45,-.28),Vector3(.58,.56,.18),c,.84)
			g.rod(Vector3(-.26,.71,-.31),Vector3(.26,.71,-.31),.115,T.shade(c,.3),1.,9)
			for s in [-1,1]:
				g.rod(Vector3(.26*s,.71,-.31),Vector3(.3*s,.71,-.31),.09,DARK,1.,9)
				g.rod(Vector3(.2*s,.3,-.38),Vector3(.2*s,.6,-.38),.055,STEEL)
			for j in 4:g.box(Vector3(0,.3+.075*j,-.4),Vector3(.24,.035,.04),T.glow(k,.85))
		"spines":
			var tone=skin(o)
			g.ball(Vector3(-.12,.54,-.2),Vector3(.44,.32,.28),T.shade(tone,.1))
			for j in 7:
				var y=.12+.092*j
				g.solid(Vector3(0,y,-.2-.05*sin(j*.55)),Vector3(.12,.08,.1),T.shade(tone,.24),.8,Vector3.ZERO,6)
				g.spike(Vector3(0,y,-.22),Vector3(.05*sin(j*2.),y+.3+.04*j,-.42-.2*sin(j*.5)),.052,BONE)
			for j in 5:g.ball(Vector3(-.17+.08*j,.3+.05*(j%3),-.2),Vector3.ONE*(.1+.02*(j%2)),T.glow(k,.5),6)
		"case":
			var low=Vector3(.26,.02,-.27)
			var high=Vector3(-.2,1.2,-.38)
			g.limb(low,high,[[0,.13,.12],[.12,.19,.13],[.55,.17,.12],[.7,.1,.1],[1,.085,.09]],l,6)
			for t in [.25,.5,.78]:
				var p=low.lerp(high,t)
				var w=.2-.07*float(t>.7)
				g.limb(p,p+Vector3(-.018,.047,-.004),[[0,w,.15],[1,w,.15]],T.shade(k,.1),6)
			g.rod(Vector3(-.24,.2,-.27),Vector3(.22,.2,-.27),.08,c)
		"shells":
			g.box(Vector3(0,.38,-.32),Vector3(.52,.38,.22),l)
			for j in 4:
				var x=-.195+.13*j
				var h=.98+.07*(j%2)
				g.rod(Vector3(x,.22,-.34),Vector3(x,h,-.35),.058,"5d6a3a" if j%2 else "6b5a34",1.,8)
				g.rod(Vector3(x,h,-.35),Vector3(x,h+.15,-.35),.058,RED if j%2 else k,.2,8)
				g.rod(Vector3(x,.72,-.345),Vector3(x,.76,-.345),.064,k,1.,8)
			g.box(Vector3(0,.55,-.41),Vector3(.55,.06,.03),DARK)
		"medbag":
			g.solid(Vector3(0,.44,-.32),Vector3(.52,.5,.27),"dcd8c6",.95)
			g.solid(Vector3(0,.7,-.3),Vector3(.5,.05,.28),"efebdb",.93)
			g.cross(Vector3(0,.44,-.462),.28,RED)
			g.cross(Vector3(0,.73,-.3),.23,RED,Vector3(PI*.5,0,0))
			for s in [-1,1]:g.box(Vector3(.265*s,.44,-.32),Vector3(.03,.42,.29),"a8372b")
		"axes":
			for s in [-1,1]:
				var a=Vector3(.27*s,.0,-.25)
				var b=Vector3(-.29*s,1.06,-.32-.03*s)
				g.rod(a,b,.026,"6a4526")
				g.rod(a,a.lerp(b,.12),.034,"2f2620")
				var old=g.frame
				g.frame=old*Transform3D(Basis(Vector3.BACK,.5*s),b.lerp(a,.1))
				g.solid(Vector3(-.14*s,0,0),Vector3(.2,.24,.045),"8b9193",1.,Vector3.ZERO,6)
				g.solid(Vector3(-.235*s,0,0),Vector3(.04,.31,.025),"c5cac6",1.,Vector3.ZERO,4)
				g.solid(Vector3.ZERO,Vector3(.09,.12,.07),DARK)
				g.frame=old
		"bones":
			g.box(Vector3(0,.42,-.25),Vector3(.09,.44,.07),T.shade(BONE,.16))
			for s in [-1,1]:
				for j in 4:g.cord([Vector3(.02*s,.25+.1*j,-.23),Vector3(.2*s,.29+.1*j,-.33),Vector3((.32-.02*j)*s,.24+.1*j,-.22)],.026,BONE,.5)
				g.cord([Vector3(.13*s,.5,-.27),Vector3(.24*s,.88,-.4),Vector3(.2*s,1.2,-.38)],.03,BONE,.45)
				g.ball(Vector3(.2*s,1.25,-.37),Vector3(.13,.14,.14),BONE)
				g.box(Vector3(.2*s,1.25,-.3),Vector3(.08,.03,.02),T.glow(k,1.))
				g.solid(Vector3(.2*s,1.37,-.37),Vector3(.08,.15,.08),T.glow(k,.95),.1,Vector3.ZERO,6)
		"tanks":
			for s in [-1,1]:
				var tint=k if s<0 or o.head=="mask" else "e08a2e"
				g.rod(Vector3(.14*s,.1,-.34),Vector3(.14*s,.22,-.34),.125,DARK,1.,9)
				g.rod(Vector3(.14*s,.22,-.34),Vector3(.14*s,.68,-.34),.112,T.glow(tint,.55),1.,9)
				g.rod(Vector3(.14*s,.68,-.34),Vector3(.14*s,.8,-.34),.125,STEEL,.7,9)
				g.rod(Vector3(.14*s,.43,-.34),Vector3(.14*s,.47,-.34),.12,DARK,1.,9)
				g.cord([Vector3(.14*s,.82,-.34),Vector3(.26*s,.88,-.22),Vector3(.32*s,.7,.02),Vector3(.24*s,.5,.19)],.024,"26241f")
			g.rod(Vector3(-.14,.8,-.34),Vector3(.14,.8,-.34),.03,"b0863c")
		"airtank":
			g.box(Vector3(0,.42,-.24),Vector3(.3,.5,.06),DARK)
			g.rod(Vector3(0,.12,-.36),Vector3(0,.7,-.36),.13,k,1.,10)
			g.rod(Vector3(0,.7,-.36),Vector3(0,.8,-.36),.13,k,.4,10)
			g.rod(Vector3(0,.3,-.36),Vector3(0,.36,-.36),.137,RED,1.,10)
			g.cord([Vector3(0,.8,-.36),Vector3(.2,.8,-.25),Vector3(.27,.62,.05),Vector3(.14,.55,.2)],.022,DARK)
			g.rod(Vector3(-.27,.1,-.2),Vector3(-.27,.72,-.28),.024,"8a4a2c")
			g.solid(Vector3(-.27,.74,-.24),Vector3(.05,.1,.24),RED,.8)
		"blades":
			# A long blade and a short one across the small of the back, hilt to the hand.
			for s in [-1,1]:
				var a=Vector3(.58*s,.0,-.24-.05*s)
				var b=Vector3(-.3*s,.2,-.24-.05*s)
				if s<0:
					a=Vector3(-.4,.12,-.19)
					b=Vector3(.2,.02,-.19)
				var d=(b-a).normalized()
				g.limb(a,b,[[0,.04,.06],[1,.045,.065]],"161b22",4)
				g.limb(b,b+d*.05,[[0,.1,.1],[1,.1,.1]],k,6)
				g.limb(b+d*.05,b+d*.3,[[0,.04,.05],[1,.045,.055]],"5a2830",5)
			g.solid(Vector3(0,.4,-.2),Vector3(.24,.24,.08),l,.9)
		"coils":
			g.box(Vector3(0,.38,-.32),Vector3(.44,.42,.23),T.shade(l,-.12))
			for j in 3:g.box(Vector3(0,.27+.1*j,-.44),Vector3(.3,.045,.03),T.glow(k,.75))
			for s in [-1,1]:
				g.rod(Vector3(.15*s,.55,-.33),Vector3(.21*s,1.12,-.36),.03,"8d6a3a")
				for j in 4:
					var p=Vector3(.158*s,.64,-.332).lerp(Vector3(.2*s,1.02,-.352),j/3.)
					g.solid(p,Vector3(.2-.022*j,.038,.2-.022*j),"b98343",1.,Vector3(0,0,-.1*s),10)
				g.ball(Vector3(.212*s,1.16,-.362),Vector3(.13,.13,.13),T.glow(k,1.),8)
		"heap":
			g.solid(Vector3(0,.44,-.31),Vector3(.56,.62,.28),l,.95)
			g.solid(Vector3(0,.79,-.29),Vector3(.52,.2,.28),T.shade(c,.1),.7)
			g.rod(Vector3(-.36,.95,-.27),Vector3(.36,.95,-.27),.105,"7a8a86")
			for s in [-1,1]:
				g.rod(Vector3(.22*s,.95,-.27),Vector3(.17*s,.95,-.27),.112,DARK)
				g.box(Vector3(.32*s,.4,-.3),Vector3(.13,.3,.2),k if s>0 else "5c6b58")
			g.solid(Vector3(.31,.68,-.36),Vector3(.25,.03,.25),"3a3a3b",1.,Vector3(0,0,1.35),10)
			g.rod(Vector3(-.34,.66,-.33),Vector3(-.36,.55,-.34),.012,DARK)
			g.solid(Vector3(-.36,.47,-.34),Vector3(.1,.13,.1),T.glow("ffbe55",.9),.8,Vector3.ZERO,6)
			g.solid(Vector3(-.36,.55,-.34),Vector3(.12,.03,.12),DARK,.6,Vector3.ZERO,6)
			g.box(Vector3(0,.42,-.465),Vector3(.32,.2,.03),"b9b29a",Vector3(0,0,.13))
			g.box(Vector3(0,.42,-.483),Vector3(.2,.05,.012),"a43b28",Vector3(0,0,.13))
			g.rod(Vector3(.16,.7,-.3),Vector3(.26,1.32,-.36),.016,PALE)
			g.rod(Vector3(.26,1.32,-.36),Vector3(.12,1.4,-.38),.014,PALE)
		# --- One big thing for each class, made to be known from above ---------
		"breach":
			# A breaching shield slung over a flat pack: a slab taller than the back.
			g.solid(Vector3(0,.4,-.3),Vector3(.44,.5,.2),T.shade(l,-.2),.93)
			for s in [-1,1]:g.box(Vector3(.27*s,.3,-.28),Vector3(.13,.3,.2),T.shade(l,-.1))
			var old=g.frame
			g.frame=old*Transform3D(Basis.from_euler(Vector3(.06,0,.3)),Vector3(.07,.6,-.46))
			g.solid(Vector3.ZERO,Vector3(.8,1.26,.07),c,.97)
			g.box(Vector3(0,.0,-.045),Vector3(.64,1.06,.03),T.shade(c,.16))
			for s in [-1,1]:
				g.box(Vector3(.38*s,0,-.02),Vector3(.05,1.2,.09),STEEL)
				for y in [-.5,-.17,.17,.5]:g.solid(Vector3(.38*s,y,-.07),Vector3(.035,.035,.03),PALE,1.,Vector3.ZERO,6)
			for y in [-1,1]:g.box(Vector3(0,.6*y,-.02),Vector3(.78,.05,.09),STEEL)
			g.box(Vector3(0,.36,-.03),Vector3(.42,.14,.1),"14181b")
			g.box(Vector3(0,.36,.04),Vector3(.38,.1,.02),"8fb5b2")
			for j in 3:g.box(Vector3(-.16+.16*j,-.12,-.063),Vector3(.09,.34,.012),"e2d2ac",Vector3(0,0,.5))
			for j in 4:g.box(Vector3(.23*sin(j*2.4),-.38+.13*j,-.066),Vector3(.13,.018,.01),"2b2523",Vector3(0,0,j*1.3))
			g.frame=old
		"crane":
			# Hydraulic arm over the left shoulder: two booms, a piston and a claw.
			var skin_=k
			g.box(Vector3(0,.4,-.3),Vector3(.5,.5,.2),DARK)
			g.box(Vector3(-.09,.4,-.43),Vector3(.28,.36,.14),T.shade(l,-.2))
			for j in 3:g.box(Vector3(-.09,.3+.1*j,-.51),Vector3(.22,.04,.02),k)
			g.rod(Vector3(-.2,.62,-.36),Vector3(-.21,.94,-.38),.036,STEEL)
			g.rod(Vector3(-.21,.94,-.38),Vector3(-.21,.98,-.38),.05,DARK)
			var base=Vector3(.24,.68,-.34)
			var elbow=Vector3(.5,1.34,-.44)
			var wrist=Vector3(.82,1.2,.12)
			g.rod(base-Vector3(0,.2,0),base+Vector3(0,.05,0),.13,STEEL,.9,9)
			g.rod(base+Vector3(-.13,.06,0),base+Vector3(.13,.06,0),.11,DARK,1.,9)
			g.limb(base,elbow,[[0,.2,.2],[.2,.23,.22],[.8,.18,.18],[1,.15,.16]],skin_,6)
			g.limb(elbow,wrist,[[0,.18,.18],[.3,.2,.19],[1,.13,.13]],skin_,6)
			for t in [.42,.62]:
				var p=base.lerp(elbow,t)
				g.limb(p,base.lerp(elbow,t+.09),[[0,.235,.225],[1,.23,.22]],DARK,6)
			g.rod(elbow+Vector3(-.13,0,.05),elbow+Vector3(.13,0,-.05),.12,DARK,1.,9)
			g.rod(elbow+Vector3(-.15,0,.06),elbow+Vector3(.15,0,-.06),.05,PALE,1.,7)
			# The piston lies outside of the booms.
			g.rod(base+Vector3(.17,.12,-.05),base.lerp(elbow,.62)+Vector3(.14,.02,-.07),.04,STEEL)
			g.rod(base.lerp(elbow,.6)+Vector3(.14,.02,-.07),elbow+Vector3(.12,-.02,.1),.022,"c9cfcc")
			g.rod(wrist-Vector3(.03,.02,.05),wrist+Vector3(.03,.0,.05),.1,DARK,1.,9)
			var out=(wrist-elbow).normalized()
			var flat=out.cross(Vector3.UP).normalized()
			for s in [-1,1]:
				var a=wrist+out*.08+flat*.07*s
				var b=a+out*.13+flat*.15*s
				var d=b+out*.2-flat*.05*s
				g.limb(a,b,[[0,.09,.12],[1,.08,.12]],STEEL,5)
				g.limb(b,d,[[0,.09,.12],[1,.04,.07]],STEEL,5)
				g.spike(d,d+out*.09-flat*.1*s,.035,PALE)
			var thumb=wrist+out*.06-Vector3(0,.1,0)
			g.limb(thumb,thumb+out*.22-Vector3(0,.06,0),[[0,.09,.09],[1,.05,.06]],STEEL,5)
			g.cord([Vector3(.1,.6,-.42),Vector3(.18,1.06,-.56),elbow+Vector3(-.06,.12,-.1),elbow.lerp(wrist,.5)+Vector3(-.06,.14,0),wrist+Vector3(0,.08,0)],.026,"17191b")
		"rotors":
			# The machine rides on its docking frame, four rotors wide open.
			g.solid(Vector3(0,.38,-.28),Vector3(.36,.46,.2),T.shade(l,-.14),.88)
			g.box(Vector3(0,.4,-.39),Vector3(.22,.2,.03),T.glow(k,.6))
			for s in [-1,1]:g.rod(Vector3(.12*s,.56,-.32),Vector3(.09*s,.9,-.42),.03,STEEL)
			var old=g.frame
			g.frame=old*Transform3D(Basis(Vector3.RIGHT,-.34),Vector3(0,1.,-.46))
			g.solid(Vector3.ZERO,Vector3(.32,.17,.44),"d8d4c2",.72)
			g.box(Vector3(0,.0,.225),Vector3(.18,.08,.04),DARK)
			g.box(Vector3(0,.0,.25),Vector3(.12,.05,.02),T.glow(k,.95))
			g.box(Vector3(0,.1,-.02),Vector3(.1,.04,.3),c)
			for x in [-1,1]:
				for z in [-1,1]:
					var tip=Vector3(.44*x,.07,.28*z)
					g.limb(Vector3(.1*x,.02,.1*z),tip,[[0,.08,.06],[1,.05,.045]],DARK,5)
					g.rod(tip-Vector3(0,.05,0),tip+Vector3(0,.05,0),.05,STEEL,.8,7)
					# A thin guard ring and two blades instead of a solid plate.
					for j in 10:
						var a=j*TAU/10.
						var b=(j+1)*TAU/10.
						g.rod(tip+Vector3(cos(a)*.24,.03,sin(a)*.24),tip+Vector3(cos(b)*.24,.03,sin(b)*.24),.018,k,1.,4)
					g.box(tip+Vector3(0,.055,0),Vector3(.44,.014,.06),"dfe7e4",Vector3(.12,.6*x+z,0))
					g.box(tip+Vector3(0,.055,0),Vector3(.44,.014,.06),"dfe7e4",Vector3(-.12,.6*x+z+PI*.5,0))
			g.frame=old
			var from=g.mark()
			g.rod(Vector3(-.17,.5,-.33),Vector3(-.21,1.72,-.4),.02,DARK,.55)
			for j in 3:g.rod(Vector3(-.3+.02*j,1.4+.11*j,-.4),Vector3(-.1-.02*j,1.4+.11*j,-.4),.012,PALE,1.,4)
			g.flex(from,func(v):return (v.y-1.)*.35)
		"banner":
			g.box(Vector3(.05,.42,-.31),Vector3(.38,.44,.23),"4c5236")
			g.box(Vector3(.05,.52,-.43),Vector3(.3,.15,.02),"24281f")
			for j in 3:g.box(Vector3(-.05+.1*j,.54,-.445),Vector3(.05,.04,.015),T.glow(k,.7))
			g.rod(Vector3(.05,.66,-.27),Vector3(.24,.69,-.25),.032,DARK)
			# Company colours hang from a bar over the head, torn at the lower edge.
			g.rod(Vector3(-.12,.04,-.38),Vector3(-.12,1.94,-.44),.028,"5a4630",.85)
			g.solid(Vector3(-.12,2.,-.44),Vector3(.08,.16,.08),k,.1,Vector3.ZERO,5)
			for y in [.3,.62]:g.box(Vector3(-.12,y,-.39),Vector3(.08,.06,.08),DARK)
			var old=g.frame
			# Turned against the stance, so that it faces the way the gun points.
			g.frame=old*Transform3D(Basis(Vector3.UP,.35),Vector3(-.12,1.84,-.46))
			g.rod(Vector3(-.4,0,0),Vector3(.4,0,0),.022,"5a4630")
			var from=g.mark()
			for part in [[0.,.12,"5a5a34"],[.12,.7,"96442a"],[.7,.8,"d8c8a0"],[.8,1.,"5a5a34"]]:
				var rows=[]
				for r in 3:
					var t=lerpf(part[0],part[1],r/2.)
					var line=[]
					for i in 7:line.append(Vector3(-.36+.12*i,-.76*t-(.16*absf(sin(i*2.6)) if t==1. else 0.),.03*sin(i*1.7+t*3.)))
					rows.append(line)
				g.cloth(rows,part[2],0.)
			g.flex(from,func(v):return (1.84-v.y)*.7)
			for z in [-.04,.04]:
				for j in 2:
					for s in [-1,1]:g.box(Vector3(.085*s,-.22-.13*j,z),Vector3(.2,.055,.012),"d8c8a0",Vector3(0,0,.6*s))
			g.frame=old
		"furnace":
			g.solid(Vector3(0,.47,-.42),Vector3(.86,.66,.3),c,.82)
			g.solid(Vector3(0,.42,-.58),Vector3(.5,.4,.1),T.shade(c,.3),.9)
			for j in 4:g.box(Vector3(0,.28+.085*j,-.635),Vector3(.36,.04,.04),T.glow(k,.85))
			g.rod(Vector3(-.4,.82,-.42),Vector3(.4,.82,-.42),.14,T.shade(c,.3),1.,9)
			for s in [-1,1]:
				g.rod(Vector3(.4*s,.82,-.42),Vector3(.45*s,.82,-.42),.1,DARK,1.,9)
				g.rod(Vector3(.3*s,.8,-.5),Vector3(.33*s,1.2,-.56),.085,"3a3b3c",.92,8)
				g.rod(Vector3(.33*s,1.2,-.56),Vector3(.33*s,1.24,-.57),.1,DARK,1.,8)
				g.rod(Vector3(.33*s,1.235,-.57),Vector3(.33*s,1.25,-.57),.065,T.glow("ff7a2a",.8),1.,8)
				for j in 2:g.solid(Vector3(.37*s,.26+.4*j,-.58),Vector3(.05,.05,.05),PALE,.8,Vector3.ZERO,6)
		"barrel":
			# A rifle as long as its owner, wrapped up, from the calf to over the head.
			var low=Vector3(.42,-.42,-.42)
			var high=Vector3(-.4,1.62,-.5)
			g.limb(low,high,[[0,.1,.1],[.04,.17,.14],[.2,.23,.15],[.42,.22,.17],[.56,.13,.12],[.9,.1,.1],[.905,.15,.15],[1,.14,.14]],T.shade(l,.05),7)
			for t in [.12,.3,.5,.66,.8]:
				var p=low.lerp(high,t)
				var w=.25-.1*float(t>.55)
				g.limb(p,low.lerp(high,t+.035),[[0,w,.19],[1,w,.19]],T.shade(k,.1),6)
			var eye=low.lerp(high,.44)+Vector3(0,0,-.13)
			g.rod(eye,eye+(high-low).normalized()*.34,.05,DARK,1.1,8)
			for j in 5:
				var p=low.lerp(high,.55+.09*j)
				var from=g.mark()
				g.cloth([[p+Vector3(-.05,0,-.05),p+Vector3(.05,.03,-.05)],[p+Vector3(-.09,-.16,-.1),p+Vector3(.03,-.13,-.1)],[p+Vector3(-.1,-.3-.05*(j%2),-.12),p+Vector3(-.05,-.3,-.12)]],["606434","8c8640","39462d"][j%3],.8)
				g.flex(from,func(v):return clampf((p.y-v.y)*2.,0.,.8))
			g.rod(Vector3(-.2,.2,-.29),Vector3(.18,.2,-.29),.08,c)
		"bombs":
			# Four shells fan out beside the head like the fingers of a hand.
			g.solid(Vector3(0,.4,-.44),Vector3(.62,.44,.3),l,.92)
			g.box(Vector3(0,.4,-.6),Vector3(.4,.12,.03),k)
			for j in 3:
				g.box(Vector3(-.12+.12*j,.4,-.618),Vector3(.045,.12,.01),DARK,Vector3(0,0,.5))
			for i in 4:
				var s=[-1.,-.36,.36,1.][i]
				var way=Vector3(.95*s,1.,-.06).normalized()
				var a=Vector3(.24*s,.4,-.46)
				var long=.76 if absf(s)==1. else .84
				g.rod(a,a+way*long,.1,"5d6a3a" if i%2 else "6b5a34",1.,9)
				g.rod(a+way*(long-.12),a+way*(long-.05),.108,DARK,1.,9)
				g.rod(a+way*long,a+way*(long+.27),.1,k if i%2 else RED,.12,9)
				g.rod(a+way*.24,a+way*.31,.11,k,1.,9)
		"cross":
			# The bag itself is the cross: arms wider than the shoulders.
			var old=g.frame
			g.frame=old*Transform3D(Basis(Vector3.RIGHT,.2),Vector3(0,.68,-.38))
			g.solid(Vector3(0,.02,0),Vector3(.36,1.12,.24),"e4e0cf",.96)
			g.solid(Vector3(0,.12,0),Vector3(1.2,.36,.24),"e4e0cf",.98)
			g.box(Vector3(0,.12,-.125),Vector3(.84,.15,.02),RED)
			g.box(Vector3(0,.08,-.127),Vector3(.15,.72,.02),RED)
			for s in [-1,1]:
				g.box(Vector3(.5*s,.12,0),Vector3(.05,.375,.25),"8f9c98")
				g.box(Vector3(.3*s,.305,0),Vector3(.12,.02,.08),"8a4136")
			g.box(Vector3(0,.585,0),Vector3(.2,.03,.13),RED)
			g.box(Vector3(0,.12,.125),Vector3(.9,.06,.02),l)
			g.frame=old
			for s in [-1,1]:
				g.solid(Vector3(.33*s,.03,-.06),Vector3(.15,.25,.26),"d6d2c0",.92)
				g.cross(Vector3(.41*s,.04,-.06),.13,RED,Vector3(0,PI*.5,0))
		"greataxes":
			for s in [-1,1]:
				var a=Vector3(.36*s,-.16,-.3)
				var b=Vector3(-.5*s,1.2,-.37-.04*s)
				g.rod(a,b,.032,"6a4526")
				g.rod(a,a.lerp(b,.14),.042,"2f2620")
				var old=g.frame
				g.frame=old*Transform3D(Basis(Vector3.BACK,.55*s),b.lerp(a,.1))
				for x in [-1,1]:
					g.solid(Vector3(.14*x,0,0),Vector3(.2,.26,.05),"7c8284",1.,Vector3.ZERO,6)
					g.solid(Vector3(.25*x,0,0),Vector3(.09,.44,.035),"8b9193",1.,Vector3.ZERO,6)
					g.solid(Vector3(.3*x,0,0),Vector3(.035,.48,.018),"d0d5d0",1.,Vector3.ZERO,4)
				g.solid(Vector3.ZERO,Vector3(.12,.17,.09),DARK)
				g.solid(Vector3(.2*s,.05,-.03),Vector3(.1,.12,.012),"6a1d16",.6,Vector3.ZERO,5)
				g.frame=old
		"lyre":
			# Two great ribs rise from the spine and close over the head.
			g.box(Vector3(0,.42,-.22),Vector3(.1,.5,.09),T.shade(BONE,.16))
			for s in [-1,1]:
				for j in 4:g.cord([Vector3(.02*s,.22+.11*j,-.2),Vector3(.2*s,.27+.11*j,-.3),Vector3((.3-.02*j)*s,.22+.11*j,-.18)],.03,BONE,.5)
				g.cord([Vector3(.05*s,.56,-.27),Vector3(.36*s,.74,-.42),Vector3(.58*s,1.06,-.44),Vector3(.58*s,1.4,-.38),Vector3(.4*s,1.68,-.3),Vector3(.18*s,1.78,-.24)],.066,BONE,.22,6)
				for j in 3:g.spike(Vector3([.4,.58,.56][j]*s,[.78,1.1,1.46][j],-.42),Vector3([.6,.8,.74][j]*s,[.74,1.16,1.62][j],-.46),.036,BONE)
			g.ball(Vector3(0,1.42,-.34),Vector3(.2,.22,.2),BONE)
			for s in [-1,1]:g.ball(Vector3(.05*s,1.43,-.25),Vector3(.06,.06,.04),T.glow(k,1.),6)
			g.solid(Vector3(0,1.62,-.34),Vector3(.17,.24,.17),T.glow(k,.9),.1,Vector3.ZERO,7)
			g.cord([Vector3(0,.66,-.26),Vector3(0,1.,-.42),Vector3(0,1.34,-.36)],.03,T.shade(BONE,.25),.7)
		"flask":
			# A round flask in an iron cage, its pipes running round to the chest.
			var p=Vector3(0,.5,-.54)
			g.rod(p-Vector3(0,.42,0),p-Vector3(0,.26,0),.27,DARK,.9,10)
			g.loft([[.16,.4,.4,p.z],[.26,.66,.66,p.z],[.42,.78,.78,p.z],[.58,.76,.76,p.z],[.74,.6,.6,p.z],[.86,.3,.3,p.z]],T.glow(k,.5),12)
			g.solid(p+Vector3(0,.02,0),Vector3(.82,.05,.82),STEEL,1.,Vector3.ZERO,12)
			for j in 4:
				var a=PI*.25+j*PI*.5
				var way=Vector3(cos(a),0,sin(a))
				g.cord([p+way*.27-Vector3(0,.3,0),p+way*.405,p+way*.28+Vector3(0,.3,0),p+way*.1+Vector3(0,.4,0)],.024,STEEL)
			g.rod(p+Vector3(0,.36,0),p+Vector3(0,.7,0),.12,"b98343",.8,9)
			g.rod(p+Vector3(0,.7,0),p+Vector3(0,.76,0),.15,"8d6a3a",1.,9)
			g.box(p+Vector3(0,.15,-.39),Vector3(.2,.14,.02),"efe6c6",Vector3(.25,0,0))
			for s in [-1,1]:
				g.cord([p+Vector3(.06*s,.62,0),p+Vector3(.3*s,.7,.05),Vector3(.52*s,1.0,-.3),Vector3(.56*s,.66,-.04),Vector3(.44*s,.38,.12),Vector3(.22*s,.3,.26)],.042,"b98343",.85,6)
				g.rod(Vector3(.5*s,.94,-.24),Vector3(.55*s,.88,-.2),.06,DARK)
			for j in 5:g.ball(p+Vector3(.2*sin(j*2.4),-.02+.07*j,-.3-.06*cos(j*1.7)),Vector3.ONE*(.05+.02*(j%3)),T.glow("d8ff8a",.9),6)
		"tesla":
			g.box(Vector3(0,.4,-.32),Vector3(.5,.46,.24),T.shade(l,-.12))
			for j in 3:g.box(Vector3(0,.28+.11*j,-.445),Vector3(.32,.05,.03),T.glow(k,.75))
			g.box(Vector3(0,.66,-.33),Vector3(.86,.08,.15),STEEL)
			for s in [-1,1]:
				var a=Vector3(.38*s,.6,-.34)
				var b=Vector3(.46*s,1.5,-.4)
				g.rod(a-Vector3(0,.14,0),a+Vector3(0,.1,0),.12,DARK,.85,8)
				g.rod(a,b,.05,"8d6a3a",.7)
				for j in 5:
					var t=.2+.155*j
					g.solid(a.lerp(b,t),Vector3(.34-.036*j,.055,.34-.036*j),"b98343",.92,Vector3(0,0,-.09*s),10)
				g.solid(b-Vector3(0,.04,0),Vector3(.3,.07,.3),STEEL,.8,Vector3.ZERO,10)
				g.ball(b+Vector3(0,.07,0),Vector3(.22,.22,.22),T.glow(k,1.),8)
				g.cord([Vector3(.14*s,.5,-.44),Vector3(.3*s,.42,-.5),Vector3(.38*s,.56,-.4)],.026,T.glow(k,.4))
			g.cord([Vector3(-.46,1.57,-.4),Vector3(-.27,1.7,-.42),Vector3(-.1,1.56,-.4),Vector3(.09,1.72,-.42),Vector3(.28,1.58,-.4),Vector3(.46,1.57,-.4)],.018,T.glow("d8f4ff",1.))
		"hoard":
			# Everything worth carrying, and a tyre. Twice as wide as the one below.
			g.solid(Vector3(0,.5,-.5),Vector3(.94,.92,.52),l,.86)
			g.solid(Vector3(.04,1.02,-.48),Vector3(.84,.3,.5),T.shade(c,.12),.62)
			g.box(Vector3(0,.12,-.5),Vector3(1.02,.06,.56),"6d5334")
			g.rod(Vector3(-.72,1.24,-.46),Vector3(.62,1.3,-.46),.14,k,1.,9)
			for x in [-.4,.3]:g.rod(Vector3(x-.03,1.255,-.46),Vector3(x+.03,1.26,-.46),.15,DARK,1.,9)
			for s in [-1,1]:g.box(Vector3(.26*s,.56,-.765),Vector3(.06,.86,.03),DARK)
			# Tyre on the left, pots on the right.
			var hub=Vector3(.62,.5,-.52)
			for j in 10:
				var a=j*TAU/10.
				var b=(j+1)*TAU/10.
				g.rod(hub+Vector3(0,cos(a),sin(a))*.24,hub+Vector3(0,cos(b),sin(b))*.24,.1,"242526",1.,6)
			g.rod(hub-Vector3(.05,0,0),hub+Vector3(.05,0,0),.14,PALE,1.,8)
			g.solid(Vector3(-.56,.74,-.56),Vector3(.34,.09,.34),"3a3a3b",1.1,Vector3(0,0,1.45),10)
			g.rod(Vector3(-.57,.9,-.56),Vector3(-.64,1.16,-.56),.022,"3a3a3b")
			g.solid(Vector3(-.6,.32,-.5),Vector3(.24,.24,.24),"8f8a7a",.92,Vector3(0,0,.2),9)
			g.rod(Vector3(-.5,.62,-.3),Vector3(-.52,.48,-.28),.012,DARK)
			g.solid(Vector3(-.52,.38,-.28),Vector3(.13,.17,.13),T.glow("ffbe55",.9),.8,Vector3.ZERO,6)
			g.solid(Vector3(-.52,.48,-.28),Vector3(.15,.035,.15),DARK,.6,Vector3.ZERO,6)
			g.box(Vector3(.05,.56,-.775),Vector3(.44,.32,.03),"b9b29a",Vector3(0,0,.13))
			g.box(Vector3(.05,.56,-.795),Vector3(.3,.07,.012),"a43b28",Vector3(0,0,.13))
			g.limb(Vector3(.3,1.05,-.6),Vector3(.5,1.72,-.62),[[0,.06,.06],[1,.05,.05]],"7a5a38",5)
			g.limb(Vector3(.1,1.1,-.6),Vector3(.02,1.66,-.66),[[0,.05,.05],[1,.04,.04]],"7a5a38",5)
			g.box(Vector3(.26,1.64,-.64),Vector3(.56,.07,.06),"8a6a44",Vector3(0,0,.1))
		"satchel","messenger":
			g.limb(Vector3(-.2,.63,.05),Vector3(.2,.17,.19),[[0,.07,.05],[1,.07,.05]],l,4)
			g.limb(Vector3(-.2,.63,-.08),Vector3(.24,.2,-.2),[[0,.07,.05],[1,.07,.05]],l,4)
			if o.pack=="messenger":
				g.box(Vector3(.05,.36,-.29),Vector3(.5,.36,.19),k,Vector3(0,0,.2))
				g.box(Vector3(.06,.43,-.4),Vector3(.52,.2,.03),c,Vector3(0,0,.2))
			else:
				g.box(Vector3(.33,.06,-.07),Vector3(.12,.24,.27),T.shade(l,-.1))
				g.box(Vector3(.4,.12,-.07),Vector3(.03,.13,.28),l)
		"quiver":
			g.limb(Vector3(.17,.1,-.27),Vector3(-.15,.74,-.32),[[0,.15,.13],[1,.19,.16]],l,7)
			for j in 5:
				var p=Vector3(-.15+.03*sin(j*2.),.74,-.32+.03*cos(j*2.))
				g.rod(p,p+Vector3(-.1,.22,-.01),.011,"b99058")
				g.box(p+Vector3(-.11,.24,-.01),Vector3(.05,.09,.012),[RED,"e2dbc4"][j%2],Vector3(0,0,.42))
			g.rod(Vector3(-.2,.2,-.25),Vector3(.2,.2,-.25),.07,c)
		"leash":
			g.solid(Vector3(0,.4,-.29),Vector3(.36,.34,.2),l,.88)
			for j in 9:
				var a=j*TAU/9.
				g.rod(Vector3(.13*cos(a),.42+.13*sin(a),-.41),Vector3(.13*cos(a+.7),.42+.13*sin(a+.7),-.41),.02,k)

# --- Limbs. Upper arm -Y .34, forearm -Y .36, thigh .443, shin .504. ---------
# s=-1 is the right arm (trigger), s=1 the left one.
static func upper(g,o,s,rank):
	var c=cloth(o.c,rank)
	var tone=skin(o)
	var arm=o.arm
	if arm=="hydraulic":
		if s>0:
			machine_upper(g,o,s)
			return
		arm="rolled"
	var base=tone if arm in ["bare","wrap","mutant"] else c
	var w={"tight":.88,"puffy":1.14,"quilt":1.16,"plate":1.05,"robe":1.12,"mutant":1.1 if s>0 else 1.42}.get(arm,1.)
	# Deltoid, triceps behind, biceps ahead, then a narrow joint above the elbow.
	g.loft([[-.352,.118*w,.13*w,0],[-.3,.122*w,.134*w,.002],[-.2,.152*w,.168*w,.008],[-.12,.158*w,.176*w,.004],[-.03,.192*w,.208*w,0],[.045,.168*w,.178*w,-.004],[.085,.09*w,.1*w,-.008]],base,9)
	g.ball(Vector3(0,-.345,-.008),Vector3(.13,.12,.14)*w,T.shade(base,.12),7)
	match arm:
		"rolled":g.solid(Vector3(0,-.3,0),Vector3(.172,.075,.184),T.shade(c,-.12),.95)
		"quilt":
			for j in 3:g.solid(Vector3(0,-.05-.1*j,0),Vector3(.215,.085,.225),T.shade(c,.09*j),.95)
		"plate":
			g.solid(Vector3(.02*s,-.18,0),Vector3(.19,.2,.2),T.shade(c,-.05),.95)
			g.solid(Vector3(0,-.33,-.03),Vector3(.17,.11,.17),STEEL,.8)
		"puffy":g.solid(Vector3(0,-.3,0),Vector3(.2,.05,.21),T.shade(c,.25))
		"band":
			g.solid(Vector3(0,-.16,.004),Vector3(.178,.11,.196),"efeadb")
			for a in [0.,PI*.5*s]:
				var old=g.frame
				g.frame=old*Transform3D(Basis(Vector3.UP,a),Vector3(0,-.16,0))
				g.cross(Vector3(0,0,.1),.075,RED)
				g.frame=old
		"wrap":
			for j in 3:g.solid(Vector3(0,-.2-.045*j,0),Vector3(.164,.036,.18),"c9b78f" if j%2==0 else "a8946b",1.,Vector3(0,0,.1*s))
		"cable":
			g.cord([Vector3(.06*s,.05,-.08),Vector3(.115*s,-.12,-.02),Vector3(.085*s,-.33,.05)],.02,T.glow(o.k,.6))
			g.cord([Vector3(.03*s,.05,-.1),Vector3(.07*s,-.14,-.1),Vector3(.05*s,-.34,-.07)],.022,DARK)
		"robe":g.solid(Vector3(0,-.3,0),Vector3(.2,.1,.21),T.shade(c,.1),.84)
		"mutant":
			if s<0:
				for j in 3:g.spike(Vector3(.08*s,-.08-.09*j,-.05),Vector3(.2*s,-.02-.09*j,-.12),.035,BONE)
				g.cord([Vector3(.08*s,.0,.09),Vector3(.1*s,-.15,.1),Vector3(.06*s,-.33,.1)],.018,T.glow(o.k,.5))
		"tight":g.solid(Vector3(0,-.33,-.05),Vector3(.12,.1,.08),DARK,.8)
		"long":g.solid(Vector3(0,-.335,-.05),Vector3(.13,.13,.09),T.shade(c,.3),.8)

static func fore(g,o,s,rank):
	var c=cloth(o.c,rank)
	var tone=skin(o)
	var arm=o.arm
	if arm=="hydraulic":
		if s>0:
			machine_fore(g,o,s)
			return
		arm="rolled"
	var base=tone if arm in ["rolled","bare","wrap","mutant"] else c
	var w={"tight":.88,"puffy":1.16,"quilt":1.14,"plate":1.08,"mutant":1. if s>0 else 1.4}.get(arm,1.)
	g.loft([[-.285,.076*w,.07*w,0],[-.22,.088*w,.084*w,0],[-.13,.124*w,.122*w,.004],[-.05,.138*w,.14*w,.004],[.02,.118*w,.126*w,0]],base,9)
	match arm:
		"wrap":
			for j in 5:g.solid(Vector3(0,-.07-.045*j,0),Vector3(.145-.012*j,.036,.146-.013*j),"c9b78f" if j%2==0 else "a8946b",1.,Vector3(0,0,.09*s))
		"plate":g.solid(Vector3(0,-.15,0),Vector3(.13,.2,.13),STEEL,1.2)
		"quilt":
			for j in 2:g.solid(Vector3(0,-.07-.1*j,0),Vector3(.18-.02*j,.085,.18-.02*j),T.shade(c,.09*j),.95)
		"robe":g.solid(Vector3(0,-.15,0),Vector3(.27,.24,.25),T.shade(c,.06),.55)
		"puffy":g.solid(Vector3(0,-.245,0),Vector3(.14,.05,.135),DARK)
		"cable":g.cord([Vector3(.07*s,.0,.04),Vector3(.085*s,-.14,.03),Vector3(.05*s,-.29,.02)],.017,T.glow(o.k,.6))
		"long","band":g.solid(Vector3(0,-.255,0),Vector3(.11,.05,.105),T.shade(c,.22))
		"tight":g.solid(Vector3(0,-.16,-.03),Vector3(.11,.18,.08),DARK,1.1)
	var naked=arm in ["bare","mutant"]
	var glove=tone if naked else T.shade(o.g,-.12)
	hand(g,s,glove,1.75 if arm=="mutant" and s<0 else 1.08,arm=="mutant")
	if not naked:g.solid(Vector3(0,-.285,0),Vector3(.108,.055,.1),T.shade(glove,.12))

# The left arm of the engineer is a machine: a drum at the shoulder, a strut
# with its piston, a forearm as thick as a thigh and three steel jaws.
static func machine_upper(g,o,s):
	g.rod(Vector3(-.09*s,.0,0),Vector3(.13*s,.0,0),.15,o.k,.95,10)
	g.rod(Vector3(.13*s,.0,0),Vector3(.155*s,.0,0),.09,DARK,1.,8)
	g.solid(Vector3(.02*s,-.17,0),Vector3(.15,.28,.16),STEEL,1.1)
	g.box(Vector3(.1*s,-.16,0),Vector3(.03,.22,.1),o.k)
	g.rod(Vector3(.0,-.02,-.13),Vector3(0,-.2,-.13),.036,DARK)
	g.rod(Vector3(0,-.2,-.13),Vector3(0,-.34,-.1),.022,"c9cfcc")
	g.rod(Vector3(-.11,-.34,0),Vector3(.11,-.34,0),.09,DARK,1.,8)

static func machine_fore(g,o,s):
	g.loft([[-.27,.24,.23,.0],[-.2,.28,.27,.0],[-.06,.25,.25,0],[.02,.17,.18,0]],o.k,8)
	for j in 2:g.solid(Vector3(0,-.11-.1*j,0),Vector3(.29,.035,.28),DARK)
	g.rod(Vector3(.15*s,-.02,-.05),Vector3(.15*s,-.16,-.05),.034,DARK)
	g.rod(Vector3(.15*s,-.16,-.05),Vector3(.12*s,-.31,-.02),.02,"c9cfcc")
	g.box(Vector3(.0,-.14,-.14),Vector3(.13,.16,.02),"8a4a20")
	g.rod(Vector3(0,-.27,0),Vector3(0,-.33,0),.1,STEEL,.85,8)
	for x in [-1,1]:
		g.limb(Vector3(.05*x,-.32,-.01),Vector3(.095*x,-.41,.0),[[0,.06,.085],[1,.055,.08]],STEEL,5)
		g.limb(Vector3(.095*x,-.41,.0),Vector3(.05*x,-.485,.06),[[0,.055,.08],[1,.03,.05]],PALE,5)
	g.limb(Vector3(0,-.33,-.05),Vector3(0,-.44,-.045),[[0,.07,.06],[1,.05,.05]],STEEL,5)

# Palm towards +Z, thumb on the inner side, fingers curled around a grip.
static func hand(g,s,c,k=1.,claw=false):
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_scale(Vector3.ONE*k),Vector3(0,-.352*(1.-k),0))
	g.solid(Vector3(0,-.352,-.004),Vector3(.112,.12,.056),c,.88)
	g.solid(Vector3(0,-.39,-.024),Vector3(.104,.036,.036),T.shade(c,-.14))
	for i in 4:
		var x=.028*i-.042
		var drop=[-.006,.0,-.002,-.012][i if s>0 else 3-i]
		var a=Vector3(x,-.4-drop,-.008)
		var b=Vector3(x*.98,-.452-drop,.012)
		var d=Vector3(x*.94,-.448-drop,.054)
		var e=Vector3(x*.9,-.41,.07)
		g.rod(a,b,.0155,c,.95,5)
		g.rod(b,d,.0148,T.shade(c,.08),.95,5)
		if claw:g.spike(d,e+Vector3(0,-.03,.05),.015,BONE)
		else:g.rod(d,e,.0138,T.shade(c,.14),.8,5)
	g.rod(Vector3(-.052*s,-.318,.012),Vector3(-.078*s,-.366,.036),.021,c,.85,5)
	g.rod(Vector3(-.078*s,-.366,.036),Vector3(-.058*s,-.402,.058),.0175,T.shade(c,.1),.8,5)
	g.frame=old

static func thigh(g,o,s,rank):
	var c=Color(o.p).darkened([0.,.0,.12,.3][rank])
	var leg=o.leg
	var w={"tight":.88,"quilt":1.12,"plate":1.04,"wader":1.1}.get(leg,1.)
	g.loft([[-.475,.142*w,.152*w,.012],[-.41,.158*w,.174*w,.016],[-.33,.166*w,.186*w,.002],[-.2,.2*w,.216*w,-.006],[-.1,.215*w,.236*w,-.012],[.032,.208*w,.222*w,-.02]],c,9)
	if leg in ["cargo","patched","quilt"]:
		g.box(Vector3(.112*s*w,-.23,-.005),Vector3(.055,.15,.15),T.shade(c,.14))
		g.box(Vector3(.12*s*w,-.165,-.005),Vector3(.056,.045,.16),T.shade(c,-.08))
	match leg:
		"cargo":g.solid(Vector3(0,-.4,.07),Vector3(.15,.14,.09),T.shade(o.g,-.18),.86)
		"patched":
			g.box(Vector3(-.03*s,-.3,.1),Vector3(.12,.13,.02),o.k,Vector3(.1,0,.2))
			g.box(Vector3(.03*s,-.14,.105),Vector3(.1,.1,.02),"84402f",Vector3(0,0,-.3))
		"quilt":
			for j in 3:g.solid(Vector3(0,-.11-.11*j,0),Vector3(.25-.02*j,.09,.27-.02*j),T.shade(o.c,.12+.07*j),.95)
		"plate":
			g.solid(Vector3(.02*s,-.18,.02),Vector3(.235,.27,.25),T.shade(o.c,.1+.1*rank),1.04)
			g.solid(Vector3(0,-.43,.075),Vector3(.17,.15,.12),STEEL,.75)
		"torn":
			g.solid(Vector3(0,-.42,.012),Vector3(.15,.1,.165),skin(o),1.02)
			for j in 7:
				var a=j*TAU/7.
				g.solid(Vector3(.075*sin(a),-.4,.012+.085*cos(a)),Vector3(.075,.13,.05),c,.2,Vector3(PI,-a,0),4)
		"tight":
			g.solid(Vector3(.09*s,-.19,.0),Vector3(.05,.17,.12),o.g)
			g.solid(Vector3(0,-.17,0),Vector3(.2,.035,.222),o.g)
		"wader":g.solid(Vector3(0,-.4,.01),Vector3(.186,.05,.2),T.shade(c,.3))
		"jeans":g.box(Vector3(.1*s,-.2,0),Vector3(.012,.36,.03),T.shade(c,-.18))

static func shin(g,o,s,rank):
	var c=Color(o.p).darkened([0.,.0,.12,.3][rank])
	var boot=o.get("boot","combat")
	var b=T.shade(o.g,.18)
	var w=.9 if o.leg=="tight" else 1.
	if boot=="claw":
		var tone=skin(o)
		g.loft([[-.5,.2,.3,.07],[-.46,.17,.25,.05],[-.4,.11,.13,-.01],[-.35,.09,.1,-.03],[-.2,.13,.15,-.03],[-.09,.15,.165,-.02],[0,.13,.15,0]],tone,8)
		for j in 3:g.spike(Vector3(-.06+.06*j,-.475,.19),Vector3(-.075+.075*j,-.495,.31),.026,BONE)
		for j in 3:g.solid(Vector3(0,-.12-.05*j,0),Vector3(.165-.01*j,.04,.18-.01*j),"a8946b" if j%2 else "8b7750",1.,Vector3(0,0,.1))
		return
	g.loft([[-.36,.112*w,.12*w,-.004],[-.25,.124*w,.142*w,-.014],[-.12,.16*w,.178*w,-.02],[-.05,.15*w,.166*w,-.012],[0.02,.142*w,.16*w,0]],skin(o) if o.leg=="torn" else c,9)
	var sole="1f1c19"
	match boot:
		"sneaker":
			g.loft([[-.48,.165,.31,.06],[-.43,.165,.3,.058],[-.385,.13,.16,.0],[-.35,.115,.125,-.01]],o.k,8)
			g.solid(Vector3(0,-.486,.06),Vector3(.18,.036,.33),"e6e0cf")
			g.box(Vector3(0,-.42,.09),Vector3(.09,.05,.12),T.shade(o.k,.4))
			g.solid(Vector3(0,-.33,-.004),Vector3(.12,.05,.13),"dcd6c4")
		"western":
			g.loft([[-.47,.15,.31,.07],[-.42,.15,.27,.05],[-.36,.13,.15,0],[-.2,.17,.18,-.008],[-.13,.19,.2,-.01]],"6a3f24",8)
			g.solid(Vector3(0,-.425,.2),Vector3(.1,.07,.09),"8a6a3c",.6)
			g.box(Vector3(0,-.48,-.05),Vector3(.12,.05,.09),sole)
			g.solid(Vector3(0,-.43,-.11),Vector3(.05,.05,.08),"c9b469",.4)
		"tall":
			g.loft([[-.485,.17,.32,.066],[-.43,.17,.31,.062],[-.37,.14,.17,.01],[-.2,.17,.19,-.01],[-.06,.185,.205,-.012]],"2c2320",9)
			g.solid(Vector3(0,-.075,-.01),Vector3(.196,.035,.215),"5b4022")
		"fur":
			g.loft([[-.485,.19,.33,.066],[-.42,.19,.31,.06],[-.36,.15,.17,.01]],b,8)
			for j in 9:
				var a=j*TAU/9.
				g.solid(Vector3(.08*sin(a),-.24+.02*(j%2),-.012+.09*cos(a)),Vector3(.085,.2,.07),["6b5138","4d3825","8a6c49"][j%3],.45,Vector3(PI+.15*cos(a),0,-.15*sin(a)),5)
			g.solid(Vector3(0,-.28,-.01),Vector3(.18,.03,.2),o.g)
		"wrap":
			g.loft([[-.485,.155,.3,.06],[-.43,.15,.28,.055],[-.37,.12,.14,0]],b,8)
			for j in 5:g.solid(Vector3(0,-.36+.052*j,-.008),Vector3(.135+.009*j,.036,.15+.009*j),T.shade(o.g,-.2 if j%2 else -.08),1.,Vector3(0,0,.1*s))
		_:
			var heavy=boot=="heavy"
			var k=1.13 if heavy else 1.
			g.loft([[-.485,.18*k,.325*k,.066],[-.431,.182*k,.32*k,.065],[-.395,.165*k,.25*k,.044],[-.34,.145*k,.165*k,.004],[-.22,.158*k,.175*k,-.01]],b,9)
			g.solid(Vector3(0,-.438,.158*k),Vector3(.165*k,.075,.14),STEEL if heavy else T.shade(b,-.1),.76)
			for j in 3:g.box(Vector3(0,-.27-j*.05,.092+j*.012),Vector3(.1,.016,.026),"8a7a5c")
			g.solid(Vector3(0,-.232,-.01),Vector3(.172*k,.04,.19*k),T.shade(b,-.14))
			g.solid(Vector3(0,-.486,.064),Vector3(.19*k,.036,.338*k),sole)
