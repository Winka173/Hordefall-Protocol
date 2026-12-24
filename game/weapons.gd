extends RefCounted
const NAMES=["PISTOL","RIFLE","AUTO SHOTGUN","FLAMETHROWER","SHOTGUN",
	"REVOLVER","TWIN SMG","BURST CARBINE","LEVER ACTION","BELT FED LMG","LONGSHOT","DOUBLE BARREL","AIR RIFLE","CYCLONE","SCRAP CANNON",
	"GRENADE LAUNCHER","ROCKET TUBE","NAIL GUN","ARC RIFLE","CRYO GUN","RECALL BOW","SAW LAUNCHER","HARPOON","SONIC CANNON","BROOD GUN","RAIL LANCE","FROST BUCK","CINDER SIX","FORK COIL","PILE DRIVER","CLUSTER MORTAR","LEECH CARBINE","SHARD FAN"]
const CAP=[12,38,20,112,6,6,56,27,9,96,5,2,15,9,4,6,2,44,22,60,7,5,6,14,20,4,7,6,21,8,3,24,12]
const DELAY=[.237,.099,.293,.057,.64,.356,.059,.121,.444,.105,.84,.293,.25,.224,.57,.74,1.14,.112,.235,.084,.419,.562,.68,.392,.26,.795,.672,.38,.291,.48,1.085,.159,.44]
const DAMAGE=[31,17,14,9,24,71,13,18,83,15,173,29,43,37,17,131,201,24,28,12,64,66,97,38,25,146,12,52,31,79,65,22,13]
const RELOAD=[1.02,1.5,1.75,2.04,1.24,1.39,1.81,1.13,1.62,2.85,1.67,1.16,.95,1.38,1.75,1.97,2.1,1.56,1.31,1.82,1.19,1.31,1.56,1.29,1.43,1.96,1.72,1.28,1.75,1.54,2.42,1.59,1.66]
const INFO=["Reliable sidearm","Accurate automatic fire","Rapid pellet fan","Burns a wide path","High stopping power",
	"Punches through armor","Alternating muzzles","Three shots per trigger","Knock back nearby threats","Spins up while firing","Pierces five targets","Two blasts of heavy buckshot","Quiet precision shots","Alternates fire, shock and frost","Scatter scrap in a wide cone",
	"Lob a charge over cover","Detonates on impact","Pins enemies in place","Lightning jumps between targets","Freeze the horde","Bolts hit again on return","Blades ricochet through crowds","Reel enemies towards you","Repel a whole group","Infected kills spread larvae","Pierces armor and up to eight enemies","Freezes targets in a short cone","Incendiary rounds ignite on hit","Arcs to four nearby enemies","Heavy slugs launch targets backwards","Three staggered blasts over cover","Recover 2 HP per direct kill","Wide fan of bleeding shards"]
const TONES=["414446","946244","484b51","ce4625","8c5538","c6b9a3","ed8b36","93a377","825337","c59446","394e40","855337","427468","c58a45","905839","7e853d","aa4e34","e4ac39","45bbda","96e4ee","8e714b","a7a39e","728b8d","b581da","a4ca36","65e5ed","9fcbf4","ef672b","b985ed","efb43d","c97e32","ba4758","c1d169"]

const LENGTH=[.49,1.04,1.04,1.09,1.16,.682,.72,.965,1.19,1.14,1.58,.91,1.1,.91,.98,1.06,1.42,.89,.98,1.11,1.29,1.13,1.29,.973,.89,1.56,1.05,.76,1.12,1.26,1.19,1.01,.92]
const IRON="383e43"
const RIM="868583"
const BLACK="202226"
const BRASS="d3a154"
const WOOD="975634"
const Geo=preload("res://geometry.gd")
static var meshes={}

static func mesh(index):
	if not meshes.has(index):
		var g=Geo.new()
		model(g,index)
		meshes[index]=g.mesh(Geo.Paint.RIFLE)
	return meshes[index]

static func tube(g,start,end,r,tint,x=0.,y=0.,flare=1.):
	g.rod(Vector3(x,y,start),Vector3(x,y,end),r,tint,flare,10)

static func bore(g,end,r=.068,x=0.,y=0.):
	tube(g,end-.103,end+.022,r,IRON,x,y)
	tube(g,end+.022,end+.039,r,RIM,x,y,.97)
	tube(g,end+.039,end+.044,r*.74,"131418",x,y)

static func sight(g,z,size):
	g.box(Vector3(0,.105,z),Vector3(.083,.09,.137),BLACK)
	tube(g,z-size,z+size,.058,IRON,0.,.169)
	tube(g,z+size*.6,z+size+.035,.082,BLACK,0.,.169)
	tube(g,z+size+.035,z+size+.04,.063,"53a6a4",0.,.169)
	g.rod(Vector3(.052,.168,z),Vector3(.092,.168,z),.042,RIM)

static func fins(g,z,step,count,r,tint):
	for i in count:tube(g,z+step*i,z+step*i+step*.53,r,tint)

static func tank(g,x,y,z,r,tint):
	tube(g,z-.21,z+.18,r,tint,x,y)
	for dz in [-.17,.12]:tube(g,z+dz,z+dz+.035,r*1.07,IRON,x,y)
	tube(g,z+.18,z+.239,r,tint,x,y,.48)
	tube(g,z+.239,z+.28,r*.39,BRASS,x,y)

static func drum(g,z,y,r,c):
	g.rod(Vector3(-.135,y,z),Vector3(.135,y,z),r,c,1.,12)
	for s in [-1,1]:
		g.rod(Vector3(s*.135,y,z),Vector3(s*.16,y,z),r*.86,BLACK,1.,12)
		g.rod(Vector3(s*.16,y,z),Vector3(s*.18,y,z),r*.32,BRASS,1.,8)

static func model(g,index):
	var tint=TONES[index]
	var length=LENGTH[index]
	# Local +Z follows the sight line. Leave the grip at the animated wrist.
	var pistol=index in [0,5,27]
	g.box(Vector3(0,-.109,.278),Vector3(.113,.248,.132),BLACK,Vector3(.26,0,0))
	g.box(Vector3(0,-.137,.268),Vector3(.122,.151,.09),WOOD if index in [5,27] else "4c4c46",Vector3(.26,0,0))
	g.box(Vector3(0,-.12,.372),Vector3(.047,.023,.139),IRON)
	g.box(Vector3(0,-.085,.436),Vector3(.047,.084,.021),IRON)
	g.box(Vector3(0,0,.311),Vector3(.145,.161,.29),IRON)
	if not pistol:
		if index in [6,7,12,17,20,22,25]:
			for y in [-.045,.067]:tube(g,-.116,.219,.024,RIM,0.,y)
			g.box(Vector3(0,-.022,-.101),Vector3(.116,.233,.07),BLACK,Vector3(.15,0,0))
		else:
			var butt=WOOD if index in [1,4,8,11,14] else "464747"
			g.solid(Vector3(0,-.021,.061),Vector3(.156,.185,.35),butt,.91,Vector3(-.11,0,0))
			g.box(Vector3(0,-.04,-.108),Vector3(.165,.211,.045),BLACK)
		if index not in [11,20,22,30,32]:tube(g,.37,length,.057,IRON)
		if index in [1,2,4,7,8,9,10,12,17,25]:
			g.box(Vector3(0,.091,.309),Vector3(.093,.052,.343),BLACK)
			for j in 5:g.box(Vector3(0,.123,.17+j*.062),Vector3(.101,.016,.024),RIM)
	for side in [-1,1]:
		g.box(Vector3(.075*side,.012,.32),Vector3(.012,.034,.18),RIM)
		for j in 2:g.box(Vector3(.084*side,.012,.26+j*.117),Vector3(.013,.024,.021),BLACK)
	match index:
		0:
			g.box(Vector3(0,.057,.331),Vector3(.138,.131,.356),"676c6d")
			g.box(Vector3(0,.129,.47),Vector3(.05,.034,.035),"e9d6a1")
			for j in 5:g.box(Vector3(0,.058,.183+.024*j),Vector3(.145,.087,.009),IRON)
			bore(g,length,.047,0.,.046)
		1:
			g.solid(Vector3(0,.0,.642),Vector3(.158,.148,.372),tint)
			g.box(Vector3(0,-.148,.485),Vector3(.107,.279,.156),IRON,Vector3(-.31,0,0))
			g.box(Vector3(0,-.297,.553),Vector3(.119,.09,.165),BLACK,Vector3(-.56,0,0))
			tube(g,.7,.92,.029,RIM,0.,.078)
			g.box(Vector3(0,.075,.942),Vector3(.047,.162,.047),BLACK)
			bore(g,length)
		2:
			drum(g,.459,-.123,.174,"616365")
			tube(g,.46,.885,.106,"575959")
			fins(g,.568,.059,5,.114,BLACK)
			for j in 4:tube(g,.476+j*.089,.546+j*.089,.027,"c2492a",.098,.071)
			bore(g,length,.094)
		3:
			tank(g,-.142,-.073,.502,.109,tint)
			tank(g,.142,-.073,.502,.109,tint)
			fins(g,.71,.048,5,.088,"846343")
			tube(g,.927,length,.072,"3e3331",0.,0.,1.68)
			tube(g,length,length+.04,.093,"151616")
			tube(g,.87,1.06,.022,BRASS,0.,-.121)
			g.rod(Vector3(.12,-.09,.23),Vector3(.083,.02,.764),.022,BLACK)
		4:
			tube(g,.39,1.073,.049,RIM,0.,-.103)
			g.box(Vector3(0,-.074,.683),Vector3(.172,.145,.336),tint)
			for j in 6:g.box(Vector3(0,-.076,.594+j*.036),Vector3(.179,.15,.014),"573622")
			bore(g,length)
		5:
			tube(g,.239,.417,.128,RIM)
			for j in 6:tube(g,.244,.407,.039,"ccc3ae",.107*cos(j*PI/3),.107*sin(j*PI/3))
			g.box(Vector3(0,.073,.526),Vector3(.129,.112,.345),tint)
			bore(g,length,.067,0.,.051)
		6:
			for s in [-1,1]:
				g.box(Vector3(.092*s,.026,.438),Vector3(.12,.171,.415),"47525b")
				g.box(Vector3(.092*s,-.15,.415),Vector3(.084,.285,.107),BLACK,Vector3(-.18,0,0))
				tube(g,.57,.706,.046,IRON,.092*s)
				tube(g,.547,.61,.073,tint,.092*s,.022)
				bore(g,length,.055,.092*s)
		7:
			g.solid(Vector3(0,.025,.492),Vector3(.21,.211,.637),tint)
			g.box(Vector3(0,-.149,.187),Vector3(.107,.264,.168),BLACK)
			g.box(Vector3(0,.166,.456),Vector3(.125,.065,.421),IRON)
			for z in [.264,.646]:g.box(Vector3(0,.112,z),Vector3(.104,.121,.055),BLACK)
			for i in 4:g.box(Vector3(0,.037,.537+i*.058),Vector3(.217,.057,.038),BLACK)
			bore(g,length)
		8:
			tube(g,.42,1.088,.041,IRON,0.,-.09)
			g.solid(Vector3(0,-.064,.618),Vector3(.153,.154,.372),WOOD)
			g.box(Vector3(0,0,.318),Vector3(.16,.153,.234),BRASS)
			for j in 8:
				var a=PI*j/4.
				var b=PI*(j+1)/4.
				g.rod(Vector3(0,-.14+.086*cos(a),.284+.131*sin(a)),Vector3(0,-.14+.086*cos(b),.284+.131*sin(b)),.016,BRASS)
			bore(g,length,.058)
		9:
			g.box(Vector3(0,.011,.453),Vector3(.264,.221,.407),"444741")
			g.box(Vector3(.124,-.178,.412),Vector3(.249,.316,.314),"69674b")
			for i in 8:g.rod(Vector3(.27,-.19+.044*i,.352),Vector3(.27,-.19+.044*i,.501),.025,BRASS,.37)
			fins(g,.682,.051,6,.096,BLACK)
			for s in [-1,1]:g.rod(Vector3(0,0,.86),Vector3(s*.141,-.123,1.051),.019,RIM)
			bore(g,length,.09)
		10:
			sight(g,.45,.273)
			g.solid(Vector3(0,0,.642),Vector3(.201,.175,.694),"53644c")
			g.box(Vector3(0,-.131,.381),Vector3(.138,.206,.175),BLACK)
			tube(g,1.25,length,.087,BLACK)
			for s in [-1,1]:g.rod(Vector3(s*.054,0,.86),Vector3(s*.172,-.292,1.04),.021,IRON)
			bore(g,length,.09)
		11:
			g.solid(Vector3(0,-.074,.56),Vector3(.251,.102,.436),WOOD)
			for s in [-1,1]:
				tube(g,.33,length,.079,"545456",s*.081,.022)
				bore(g,length,.082,s*.081,.022)
			g.box(Vector3(0,0,.295),Vector3(.314,.164,.176),"b59e74")
		12:
			sight(g,.371,.127)
			tube(g,.386,.93,.087,tint,0.,-.116)
			tube(g,.913,.97,.085,RIM,0.,-.116,.57)
			tube(g,.703,length,.069,BLACK)
			bore(g,length,.07)
		13:
			drum(g,.4,-.062,.18,tint)
			for j in 3:
				var x=cos(j*TAU/3)*.098
				var y=sin(j*TAU/3)*.098
				tube(g,.46,.86,.058,IRON,x,y)
				tube(g,.6,.685,.066,["d45234","57b5cd","abc6e3"][j],x,y)
				bore(g,length,.062,x,y)
		14:
			tube(g,.33,.73,.113,"6e4030",0.,0.,1.44)
			tube(g,.73,length,.158,tint,0.,0.,1.58)
			tube(g,.948,length+.023,.253,IRON)
			tube(g,length+.024,length+.035,.213,BLACK)
			for j in 6:g.box(Vector3(.148*cos(j*PI/3),.148*sin(j*PI/3),.637),Vector3(.078,.069,.259),"a57445",Vector3(0,.103,.5*j))
		15:
			drum(g,.482,-.051,.247,"626b4d")
			tube(g,.644,length,.121,IRON)
			fins(g,.692,.065,4,.137,tint)
			g.box(Vector3(0,.238,.493),Vector3(.103,.04,.27),BLACK)
			bore(g,length,.139)
		16:
			tube(g,-.283,1.042,.154,"697051")
			tube(g,-.277,-.066,.21,IRON,0.,0.,.628)
			for z in [.1,.481,.877]:tube(g,z,z+.061,.17,"343735")
			tube(g,.953,1.264,.108,tint,0.,0.,1.66)
			tube(g,1.265,length,.18,"9f8c53",0.,0.,.066)
			g.box(Vector3(0,.201,.51),Vector3(.049,.19,.113),BLACK)
			g.box(Vector3(0,-.222,.665),Vector3(.09,.19,.102),WOOD)
		17:
			g.solid(Vector3(0,.046,.443),Vector3(.272,.295,.454),tint,.92)
			tube(g,.38,.672,.109,BLACK,0.,.138)
			g.box(Vector3(0,-.159,.622),Vector3(.103,.44,.119),IRON,Vector3(-.31,0,0))
			for i in 6:g.box(Vector3(0,-.094-i*.046,.631+i*.014),Vector3(.128,.019,.124),RIM)
			bore(g,length,.044)
		18:
			for s in [-1,1]:
				tube(g,.313,.685,.088,BRASS,s*.113)
				g.rod(Vector3(.104*s,0,.53),Vector3(.205*s,0,.866),.052,IRON)
				g.rod(Vector3(.205*s,0,.866),Vector3(.141*s,0,1.023),.036,tint)
			fins(g,.51,.064,6,.108,tint)
		19:
			tank(g,0,-.134,.552,.119,"6caaae")
			g.solid(Vector3(0,.02,.588),Vector3(.246,.208,.503),"c9d5c8")
			fins(g,.792,.049,6,.14,tint)
			bore(g,length,.132)
		20:
			for s in [-1,1]:
				var elbow=Vector3(s*.315,0,.637)
				var tip=Vector3(s*.587,0,.718)
				g.rod(Vector3(0,0,.91),elbow,.06,tint,.79)
				g.rod(elbow,tip,.047,"61432f",.43)
				g.rod(tip,Vector3(0,0,.094),.012,"ded8be")
				g.solid(tip,Vector3(.107,.065,.119),BRASS)
			tube(g,.05,1.179,.026,RIM)
			tube(g,1.124,length,.08,"c6d2c5",0.,0.,.01)
		21:
			g.solid(Vector3(0,0,.842),Vector3(.659,.041,.671),RIM,1.,Vector3.ZERO,16)
			for j in 12:
				var a=TAU*j/12
				g.solid(Vector3(.324*cos(a),0,.842+.324*sin(a)),Vector3(.09,.061,.084),"bfbfb8",.47,Vector3(0,-a+.42,0),4)
			g.solid(Vector3(0,0,.842),Vector3(.154,.12,.154),BLACK)
			g.box(Vector3(0,.065,.487),Vector3(.381,.151,.39),"b44e2c")
		22:
			drum(g,.511,-.104,.167,"535d5d")
			for i in 7:g.rod(Vector3(-.091+i*.03,-.104,.511),Vector3(-.069+i*.03,-.104,.511),.173,"a39065",1.,12)
			tube(g,.39,1.136,.043,RIM)
			tube(g,1.062,length,.086,tint,0.,0.,.012)
			for s in [-1,1]:g.rod(Vector3(s*.102,0,.994),Vector3(0,0,1.164),.032,"bcc5be")
		23:
			tube(g,.395,.904,.079,"69517b",0.,0.,2.72)
			for j in 5:tube(g,.57+.08*j,.609+.08*j,.146+j*.024,tint)
			tube(g,.912,.954,.258,BLACK)
			tube(g,.954,.97,.178,tint)
			tube(g,.97,length,.121,IRON)
		24:
			for j in 8:
				var p=Vector3(.109*cos(j*2.37),.115*sin(j*2.37),.385+.049*j)
				g.solid(p,Vector3(.18,.196,.232),tint if j%3 else "62792b",.76,Vector3(.37*j,.12,.053),7)
			for j in 5:
				var a=j*TAU/5
				g.rod(Vector3(.163*cos(a),.163*sin(a),.64),Vector3(.054*cos(a),.054*sin(a),.986),.058,"d8cca0",.1)
	if index>=25:
		for side in [-1,1]:
			g.rod(Vector3(side*.102,.054,.4),Vector3(side*.102,.054,length-.14),.047,"373c3f")
			for j in 4:g.box(Vector3(side*.113,.095,.426+.068*j),Vector3(.063,.052,.034),tint)
		match index:
			25:
				for side in [-1,1]:
					g.box(Vector3(.107*side,.024,.981),Vector3(.069,.147,1.14),"526368")
					g.box(Vector3(.107*side,.102,1.053),Vector3(.034,.014,.91),tint)
				g.rod(Vector3(0,.161,.29),Vector3(0,.161,.68),.079,"232628")
			26,28:
				for j in 5:
					g.rod(Vector3(0,0,.67+j*.076),Vector3(0,0,.716+j*.076),.169 if index==26 else .143,tint,.88,10)
				for side in [-1,1]:
					g.rod(Vector3(side*.133,.036,.31),Vector3(side*.133,.036,.685),.083,"4a6772")
					if index==28:g.rod(Vector3(side*.11,0,.79),Vector3(side*.23,0,1.155),.052,tint,.34)
			27:
				g.rod(Vector3(0,0,.245),Vector3(0,0,.52),.159,"713f35",1,10)
				for i in 6:g.rod(Vector3(.124*sin(i*TAU/6),.124*cos(i*TAU/6),.289),Vector3(.124*sin(i*TAU/6),.124*cos(i*TAU/6),.498),.046,tint)
			29:
				for j in 6:g.box(Vector3(0,.041,.51+j*.097),Vector3(.354,.25,.074),tint if j%2==0 else "393735")
				g.rod(Vector3(0,0,1.06),Vector3(0,0,1.3),.161,"413d36",.71)
			30:
				for j in 3:
					var p=Vector3(.156*sin(j*TAU/3),.156*cos(j*TAU/3),0)
					g.rod(p+Vector3(0,0,.43),p+Vector3(0,0,1.14),.142,"716b48",1.,10)
					g.rod(p+Vector3(0,0,1.12),p+Vector3(0,0,1.183),.149,tint)
					g.rod(p+Vector3(0,0,1.18),p+Vector3(0,0,1.19),.126,"262423")
			31:
				for j in 6:g.solid(Vector3(.1*sin(j*2),.092,.35+.071*j),Vector3(.196,.182,.205),tint,.66)
				g.rod(Vector3(.129,0,.63),Vector3(.18,-.227,.37),.054,"702e38")
			32:
				for i in 5:g.rod(Vector3(0,0,.52),Vector3((i-2)*.132,0,.93),.068,tint,.24)
	return length

