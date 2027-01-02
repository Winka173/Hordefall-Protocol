extends RefCounted
# Counter coordinates are local to the house. Fittings become part of the
# cuttable floor mesh, not separate nodes left floating above a breach.
const STEEL="4a5050"
const RUST="995139"
const PAPER="d9cba7"
const BLACK="302e2a"
const LIGHT="acb29f"
const OLIVE="6a7248"
const SEAL="437b76"
const GOLD="cc933f"
const RED="ac3828"
const KITS=[
	["cot","stove"],["luggage","cot"],["tyres","engine"],["shelf","till"],["till","shelf"],
	["stove","shelf"],["desk","files"],["books","desk"],["luggage","till"],["files","rifles"],
	["drugs","till"],["bed","drugs"],["bed","monitor"],["isolation","bed"],["drawers","isolation"],
	["vice","tyres"],["freight","shelf"],["press","engine"],["breaker","coil"],["fuel","tyres"],
	["tank","vials"],["press","tyres"],["pump","tank"],["engine","breaker"],["cot","rifles"],
	["rifles","ammo"],["map","radio"],["radio","breaker"],["optic","ammo"],["ammo","cot"],
	["bed","ammo"],["engine","freight"],["rotor","radio"],["freight","ammo"],["vials","isolation"],
	["desk","vials"],["coil","monitor"],["isolation","tank"],["coil","pump"],["vice","rotor"]]

static func dress(g,id):
	if id>40:return load("res://old/far_town.gd").dress(g,id)
	var original=g.frame
	var medical=id in [10,11,12,13,14,30] or id>=34
	var floor_color=SEAL if medical else (OLIVE if id>=24 or id==9 else RUST)
	if medical or id in [3,4,5]:
		for i in 8:
			for j in 5:
				var worn=(i*7+j*11+id)%13
				g.box(Vector3((i-3.5)*.855,.076,(j-2)*1.04),Vector3(.843,.021,1.026),["818d7c","acae97","a5a591"][mini(worn,2)] if medical else ["804b32","ab8763"][(i+j)%2])
	else:
		g.box(Vector3(.02,.082,.18),Vector3(3.6,.026,3.54),"65594d" if id<10 else "706d5e",Vector3(0,.032,0))
		for s in [-1,1]:
			g.box(Vector3(1.63*s,.102,.136),Vector3(.056,.01,3.14),GOLD if id>=15 else PAPER)
	for s in [-1,1]:
		# Local +Z faces the aisle and local +X follows the cabinet.
		g.frame=original*Transform3D(Basis(Vector3.UP,-s*PI*.5),Vector3(2.77*s,0,-1.26))
		fit(g,KITS[id][int(s>0)],id)
		g.frame=original
		# Torn seal, folded tarp or scattered paperwork by the front windows.
		for i in 3:
			var p=Vector3(s*(1.74+.29*i),.104,1.25+.38*cos(id*3.+i*1.7))
			g.box(p,Vector3(.26,.016,.34),PAPER if i else floor_color,Vector3(0,.62*sin(id+i),0))
			g.box(p+Vector3.UP*.013,Vector3(.13,.009,.02),BLACK,Vector3(0,.62*sin(id+i),0))
		if id>=15:
			for j in 6:
				if j==(id+s)%6:continue
				g.box(Vector3(s*(1.48+j*.24),.099,-.04),Vector3(.109,.014,.31),GOLD,Vector3(0,.49,0))
	# Debris at ankle height does not block movement or require a new wall.
	for i in 7:
		var p=Vector3(sin(id+i*4.)*1.66,.111,cos(i*.51+id)*1.56)
		g.box(p,Vector3(.116,.022,.047),STEEL if i%2 else floor_color,Vector3(0,i*1.1,0))

static func bench(g,tint):
	g.box(Vector3(0,.504,0),Vector3(1.78,.812,.84),tint)
	g.box(Vector3(0,.938,0),Vector3(1.88,.084,.929),LIGHT)
	for s in [-1,1]:
		g.box(Vector3(.845*s,.558,.429),Vector3(.083,.74,.067),BLACK)
		for j in 2:
			g.box(Vector3(.39*s,.383+.313*j,.43),Vector3(.741,.28,.04),STEEL)
			g.box(Vector3(.39*s,.423+.313*j,.466),Vector3(.24,.04,.04),LIGHT)

static func crate(g,p,tint):
	g.box(p,Vector3(.774,.55,.793),tint)
	g.box(p+Vector3.UP*.28,Vector3(.804,.066,.82),BLACK)
	for s in [-1,1]:g.box(p+Vector3(.24*s,.015,0),Vector3(.055,.618,.842),LIGHT)
	g.box(p+Vector3(0,.09,.402),Vector3(.21,.147,.018),PAPER)

static func screen(g,p):
	g.box(p-Vector3.UP*.18,Vector3(.19,.44,.151),BLACK)
	g.box(p,Vector3(.723,.508,.146),STEEL,Vector3(-.16,0,0))
	g.box(p+Vector3(0,.016,.078),Vector3(.6,.393,.038),"233936",Vector3(-.16,0,0))
	for i in 4:g.box(p+Vector3(-.07,.132-.069*i,.084+.012*i),Vector3(.35+.11*cos(2*i),.021,.014),"89ca87")
	g.box(p+Vector3(0,-.369,.394),Vector3(.598,.058,.245),BLACK)
	for i in 3:g.box(p+Vector3(0,-.335,.31+.068*i),Vector3(.491,.018,.025),LIGHT)

static func fit(g,kit,id):
	match kit:
		"bed","cot","isolation":
			var t=SEAL if kit=="bed" else (OLIVE if kit=="cot" else GOLD)
			for s in [-1,1]:
				for z in [-1,1]:
					var v=Vector3(.817*s,0,.355*z)
					g.rod(v,v+Vector3.UP*.84,.036,STEEL)
					g.solid(v+Vector3.UP*.156,Vector3(.183,.186,.077),BLACK,1.,Vector3(1.57,0,0))
				g.rod(Vector3(.817*s,.835,-.35),Vector3(.817*s,.835,.35),.038,LIGHT)
			g.box(Vector3(0,.474,0),Vector3(1.824,.123,.853),STEEL)
			g.solid(Vector3(0,.60,0),Vector3(1.781,.172,.832),PAPER,.94)
			g.solid(Vector3(-.56,.749,0),Vector3(.451,.17,.686),LIGHT,.78,Vector3(0,.08,.15))
			g.box(Vector3(.329,.72,0),Vector3(.913,.123,.885),t,Vector3(0,.049,0))
			for j in 3:g.box(Vector3(.01+.143*j,.791,0),Vector3(.045,.031,.778),BLACK,Vector3(0,.09,0))
			if kit=="cot":
				g.box(Vector3(.17,1.542,0),Vector3(1.48,.106,.8),OLIVE)
				for s in [-1,1]:g.rod(Vector3(.687*s,.48,-.37),Vector3(.687*s,1.61,-.37),.049,STEEL)
			else:
				g.rod(Vector3(-.704,.44,-.367),Vector3(-.704,2.12,-.367),.026,LIGHT)
				g.rod(Vector3(-.704,2.1,-.367),Vector3(-.404,2.1,-.367),.024,STEEL)
				g.solid(Vector3(-.421,1.85,-.36),Vector3(.214,.425,.117),PAPER,.72)
				g.box(Vector3(-.419,1.77,-.303),Vector3(.167,.15,.026),RED)
				g.rod(Vector3(-.42,1.64,-.36),Vector3(-.21,.75,-.24),.013,RED)
				if kit=="isolation":
					for i in 5:g.box(Vector3(-.45+.23*i,.99,0),Vector3(.204,.238,.731),BLACK if i!=2 else GOLD,Vector3(0,0,.15*sin(i*2)))
		"shelf","drugs","books":
			g.box(Vector3(0,1.11,-.38),Vector3(1.74,2.01,.108),STEEL)
			for j in 4:
				var y=.337+j*.488
				g.box(Vector3(0,y,0),Vector3(1.82,.072,.81),"714c35" if kit=="books" else LIGHT)
				for i in 6:
					if (i+j*3+id)%5==0:continue
					var p=Vector3(-.706+i*.282,y+.204,.071)
					if kit=="drugs":
						g.solid(p,Vector3(.165,.299,.165),PAPER if i%3 else "905331",.85,Vector3.ZERO,6)
						g.solid(p+Vector3.UP*.16,Vector3(.143,.083,.143),RED if i%2 else SEAL)
					else:
						g.box(p,Vector3(.185,.346,.386),[RUST,SEAL,PAPER,GOLD,OLIVE][(j*3+i+id)%5],Vector3(0,.083,.067))
						g.box(p+Vector3(0,.075,.191),Vector3(.154,.063,.032),LIGHT)
		"files","drawers","freight","ammo","luggage":
			for s in [-1,1]:
				if kit in ["files","drawers"]:
					for j in 4:
						var p=Vector3(s*.437,.332+j*.429,.085 if j==2 and s==1 else 0.)
						g.box(p,Vector3(.823,.409,.802),LIGHT if kit=="drawers" else STEEL)
						g.box(p+Vector3(0,0,.41),Vector3(.781,.372,.035),SEAL if kit=="drawers" else OLIVE)
						g.box(p+Vector3(0,.09,.455),Vector3(.283,.045,.081),BLACK)
				elif kit=="luggage":
					for j in range(2 if s==1 else 3):
						var p=Vector3(s*.466,j*.333+.238,0.)
						g.solid(p,Vector3(.726,.31,.684),[RUST,STEEL,GOLD][j],.962,Vector3(0,.08*s*j,0))
						g.box(p+Vector3(0,0,.33),Vector3(.288,.091,.071),BLACK)
						g.box(p+Vector3(.091,.007,.378),Vector3(.067,.179,.017),PAPER,Vector3(0,0,-.34))
				else:
					for i in range(2 if s==1 else 3):crate(g,Vector3(.451*s,.386+i*.608,0),OLIVE if kit=="ammo" else "937048")
		"engine","tyres","rotor","vice","press":
			if kit=="tyres":
				for s in [-1,1]:
					for j in range(3 if s==1 else 5):
						var p=Vector3(s*.458,.25+.303*j,0)
						g.solid(p,Vector3(.827,.284,.831),BLACK,.965,Vector3.ZERO,12)
						g.solid(p+Vector3.UP*.147,Vector3(.49,.029,.49),"16191b")
						for k in 4:g.box(p,Vector3(.843,.216,.091),STEEL,Vector3(0,k*PI*.25,0))
				return
			bench(g,RUST)
			if kit=="press":
				for side in [-1,1]:g.box(Vector3(.64*side,1.57,0),Vector3(.137,1.28,.59),RUST)
				g.box(Vector3(0,2.22,0),Vector3(1.58,.186,.643),GOLD)
				g.rod(Vector3(0,2.16,0),Vector3(0,1.56,0),.163,STEEL)
				g.box(Vector3(0,1.49,0),Vector3(.896,.144,.571),BLACK)
			elif kit=="rotor":
				g.solid(Vector3(0,1.154,0),Vector3(.431,.344,.431),STEEL)
				for s in [-1,1]:
					g.box(Vector3(s*.468,1.319,0),Vector3(.791,.064,.188),BLACK,Vector3(.15,.28,0))
					g.box(Vector3(s*.787,1.333,-s*.231),Vector3(.112,.076,.192),GOLD,Vector3(.15,.28,0))
					g.rod(Vector3(.11*s,1.19,0),Vector3(.348*s,1.31,-.1*s),.031,LIGHT)
			elif kit=="vice":
				g.box(Vector3(-.4,1.16,0),Vector3(.79,.336,.37),SEAL)
				for i in 2:g.box(Vector3(-.61+i*.374,1.36,0),Vector3(.143,.22,.492),STEEL)
				g.rod(Vector3(-.392,1.14,0),Vector3(.22,1.14,0),.054,LIGHT)
				g.rod(Vector3(.217,.99,.08),Vector3(.217,1.411,-.081),.03,STEEL)
				for i in 3:g.rod(Vector3(.36+i*.137,1.,-.25),Vector3(.408+i*.137,1.,.229),.032,STEEL)
			else:
				g.box(Vector3(0,1.218,0),Vector3(1.2,.49,.526),STEEL)
				for i in 5:
					g.box(Vector3(i*.213-.42,1.52,0),Vector3(.131,.158,.57),LIGHT)
					g.rod(Vector3(i*.22-.44,1.47,.17),Vector3(i*.22-.44,1.162,.376),.045,RUST)
				g.rod(Vector3(-.61,1.21,0),Vector3(-.77,1.21,0),.196,BLACK)
				g.rod(Vector3(.69,1.36,-.19),Vector3(.69,1.87,-.19),.059,BLACK)
		_:special(g,kit,id)

static func special(g,kit,id):
	if kit=="rifles":
		g.box(Vector3(0,1.,-.33),Vector3(1.78,1.87,.142),OLIVE)
		for j in 2:g.box(Vector3(0,.34+j*.72,-.045),Vector3(1.817,.081,.54),STEEL)
		for i in 5:
			if i==(id%5):continue
			var p=Vector3(-.64+i*.325,.72,.05)
			g.box(p,Vector3(.165,.848,.214),BLACK,Vector3(.173,0,0))
			g.box(p-Vector3.UP*.234,Vector3(.189,.368,.216),"865d3f",Vector3(.173,0,0))
			g.rod(p+Vector3(0,.327,.056),p+Vector3(0,1.051,.169),.046,STEEL)
			g.box(p+Vector3(0,.258,.205),Vector3(.118,.125,.224),BLACK)
		return
	if kit in ["tank","fuel","pump","coil","breaker"]:
		var color=GOLD if kit=="coil" else (RED if kit=="fuel" else SEAL)
		for s in [-1,1]:
			var p=Vector3(.433*s,1.,0)
			if kit=="breaker":
				g.box(p,Vector3(.797,1.88,.721),STEEL)
				g.box(p+Vector3(0,.164,.374),Vector3(.665,1.245,.058),LIGHT)
				for i in 4:
					g.box(p+Vector3(0,.55-i*.241,.419),Vector3(.453,.115,.085),BLACK)
					g.box(p+Vector3(.156,.55-i*.241,.46),Vector3(.114,.074,.027),GOLD if i==0 else RED)
				g.rod(p+Vector3(0,.79,0),p+Vector3(0,1.1,0),.098,BLACK)
			elif kit=="pump":
				g.box(p-Vector3.UP*.566,Vector3(.79,.752,.717),STEEL)
				g.rod(p,p+Vector3.UP*.89,.237,"568796")
				g.rod(p+Vector3.UP*.61,p+Vector3(0,.61,.37),.178,BLACK)
				g.rod(p+Vector3(0,.61,.368),p+Vector3(0,.61,.396),.149,PAPER)
				g.rod(p+Vector3(0,.61,.401),p+Vector3(.082,.68,.401),.018,RED)
			else:
				g.solid(p,Vector3(.731,1.8,.738),color,.91,Vector3.ZERO,10)
				var rings=8 if kit=="coil" else 3
				for i in rings:
					g.solid(p+Vector3.UP*(1.48*i/(rings-1)-.742),Vector3(.771,.084,.771),RUST if kit=="coil" else STEEL)
				g.rod(p+Vector3.UP*.87,p+Vector3(.12*s,1.08,0),.077,BLACK)
				if kit!="coil":g.box(p+Vector3(0,.277,.35),Vector3(.23,.23,.049),PAPER,Vector3(0,0,.79))
		g.rod(Vector3(-.53,2.07,0),Vector3(.53,2.07,0),.054,STEEL)
		return
	bench(g,OLIVE if id>=24 else SEAL)
	match kit:
		"stove":
			for i in 4:
				var p=Vector3(-.57+.37*i,1.,0)
				g.solid(p,Vector3(.329,.063,.323),BLACK)
				if i%2:g.solid(p+Vector3.UP*.135,Vector3(.31,.256,.31),RUST,.93)
			g.box(Vector3(0,1.96,-.056),Vector3(1.55,.216,.794),STEEL)
			g.box(Vector3(0,1.452,-.385),Vector3(1.544,1.018,.074),LIGHT)
		"map":
			g.box(Vector3(0,1.,0),Vector3(1.314,.024,.692),PAPER,Vector3(0,.14,0))
			for i in 6:
				g.box(Vector3(-.42+.189*i,1.017,.132*sin(i)),Vector3(.031,.014,.29),RED,Vector3(0,.67*sin(i),0))
				g.solid(Vector3(-.42+.189*i,1.061,.132*sin(i)),Vector3(.063,.087,.061),GOLD if i%2 else OLIVE)
		"vials":
			for j in 2:
				var q=Vector3(0,1.09,-.22+.44*j)
				g.box(q,Vector3(1.446,.142,.267),STEEL)
				for i in 5:
					var p=q+Vector3(-.524+i*.267,.267,0)
					g.solid(p,Vector3(.158,.418,.164),SEAL if (i+j)%3 else "99af4c",.83,Vector3.ZERO,6)
					g.solid(p+Vector3.UP*.207,Vector3(.13,.092,.134),PAPER)
		"optic":
			for s in [-1,1]:g.rod(Vector3(s*.376,.98,0),Vector3(0,1.621,0),.052,STEEL)
			g.rod(Vector3(-.69,1.571,-.05),Vector3(.6,1.76,.133),.108,BLACK,1.65)
			g.rod(Vector3(.6,1.76,.133),Vector3(.65,1.766,.141),.127,SEAL)
		"desk","monitor","radio","till":
			screen(g,Vector3(-.33,1.374,-.143))
			if kit=="radio":
				g.box(Vector3(.448,1.24,.047),Vector3(.574,.52,.69),OLIVE)
				for i in 4:g.box(Vector3(.39,1.12+.069*i,.395),Vector3(.273,.027,.037),BLACK)
				g.rod(Vector3(.612,1.39,-.13),Vector3(.728,2.19,-.063),.023,STEEL)
			elif kit=="monitor":screen(g,Vector3(.46,1.374,-.143))
			elif kit=="till":
				g.box(Vector3(.388,1.072,0),Vector3(.599,.19,.573),BLACK)
				for i in 3:g.box(Vector3(.209+.161*i,1.19,.021),Vector3(.129,.047,.295),PAPER,Vector3(0,.1*i,0))
			else:
				for i in 3:g.box(Vector3(.42,1.+i*.057,0),Vector3(.455,.054,.618),PAPER if i%2 else GOLD,Vector3(0,.079*i,0))
		_:push_error("Unknown room fixture "+kit)
