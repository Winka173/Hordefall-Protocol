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

static func model(g,index):
	var tint=TONES[index]
	var length=[.44,.92,.95,1.03,1.16,.682,.63,.965,1.19,1.14,1.58,.91,1.1,.86,.93,1.06,1.42,.89,.98,1.11,.97,1.13,1.02,.973,.89,1.56,1.05,.76,1.12,1.26,1.19,1.01,.92][index]
	g.rod(Vector3(0,0,.353),Vector3(0,0,length),.061 if index!=16 else .154,"363538")
	g.rod(Vector3(0,0,length-.106),Vector3(0,0,length+.041),.081,"242426")
	if index in [5,13]:
		g.rod(Vector3(0,0,.282),Vector3(0,0,.453),.136,tint,1,10)
	if index in [6,11]:
		for s in [-1,1]:
			g.rod(Vector3(.089*s,0,.245),Vector3(.089*s,0,length),.071,"29292e")
			g.box(Vector3(.089*s,.025,.372),Vector3(.13,.112,.307),tint)
	if index in [7,10,12]:
		g.rod(Vector3(0,.156,.236),Vector3(0,.156,.635),.074,tint)
		g.rod(Vector3(0,.156,.624),Vector3(0,.156,.69),.083,"152838")
	if index in [9,14,15,16,21]:
		g.rod(Vector3(0,0,.38),Vector3(0,0,length),.137,tint,1.18,10)
		g.rod(Vector3(-.153,-.089,.365),Vector3(.153,-.089,.365),.182,"42433c",1,10)
	if index in [18,19,23,24]:
		for j in 6:g.rod(Vector3(0,0,.54+j*.067),Vector3(0,0,.573+j*.067),.121,tint,1.1)
	if index in [20,22]:
		for side in [-1,1]:
			var tip=Vector3(side*.51,0,.596)
			g.rod(Vector3(0,0,.91),tip,.051,tint,.58)
			g.rod(tip,Vector3(0,0,.12),.012,"d5cfa1")
		g.rod(Vector3(0,0,.937),Vector3(0,0,1.29),.069,"b8b8a7",.03)
	if index==21:g.solid(Vector3(0,0,1.11),Vector3(.57,.046,.57),"cdcbbe",1,Vector3.ZERO,15)
	if index==17:g.box(Vector3(0,-.145,.632),Vector3(.105,.396,.096),tint)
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

