extends RefCounted
const Geo=preload("res://old/geometry.gd")
const MATERIALS=["Glass","Wood","Drywall","Brick","Concrete","Reinforced Concrete","Steel","Armored Steel","Sandbag","Chain Fence","Organic Tissue","Experimental Alloy"]
const NAMES=["Fuel Barrel","Gas Cylinder","Fuel Truck","Ammunition Crate","Military Mine","Volatile Container","Generator","Transformer","Power Cable","Electric Fence","Battery Rack","Power Terminal","Water Tank","Fire Hydrant","Water Pipe","Drainage Channel","Floodgate","Sprinkler","Acid Tank","Toxic Barrel","Chemical Pipe","Cryogenic Tank","Bio Container","Mutation Chamber","Sandbag","Barricade","Concrete Barrier","Metal Fence","Reinforced Gate","Watchtower","Workbench","Repair Station","Medical Station","Supply Crate","Weapon Locker","Radio Terminal","Conveyor","Industrial Magnet","Hydraulic Press","Crane","Industrial Fan","Furnace","Civilian Car","Police Car","Ambulance","Military Truck","APC","Tank","Fuel Tanker","Cargo Train","Forklift","Helicopter Wreck","Zombie Nest","Egg Cluster","Spore Pod","Organic Wall","Parasite Colony","Mutation Cocoon","Hive Node","Biomass Pool"]
const SITES=["Weapon Cache","Armor Cache","Medical Cache","Supply Depot","Workshop","Advanced Workshop","Bio Laboratory","Research Archive","Radio Tower","Military Outpost","Survivor Shelter","Zombie Nest","Alpha Nest","Apex Cocoon","Corrupted Chest","Experimental Cache","Abandoned Convoy","Crashed Helicopter","Emergency Hospital","Power Station","Secret Bunker","Trading Post","Observation Tower","Extraction Point"]
# HP, armour, blast multiplier, ignition and electrical conduction.
const DATA=[
	[20,0,1.6,0,0],[52,1,1.3,1,0],[35,0,1.4,1,0],[118,3,1.,0,0],
	[158,4,0.84,0,0],[240,6,0.61,0,0],[110,3,0.92,0,1],[192,6,0.71,0,1],
	[92,2,0.7,1,0],[64,1,1.4,0,1],[74,0,1.2,1,0],[135,5,0.74,0,1]]
const MAT=[
	6,6,7,1,6,0,6,6,9,9,6,11,6,6,6,4,5,6,0,6,6,11,0,0,
	8,1,4,9,7,1,1,6,2,1,7,6,6,7,7,6,6,3,
	6,6,6,7,7,7,7,7,6,7,10,10,10,10,10,10,10,10]
# Device, power required, possible secondary props, reward family, encounter strength.
const PLANS=[
	[34,0,[3,4,25],0,0],[28,1,[24,26,27],1,0],[32,0,[12,17,44],2,0],
	[33,0,[0,3,45,49],3,0],[30,1,[1,36,50],4,0],[31,1,[37,38,39,40,41],4,1],
	[23,1,[18,20,22],5,1],[11,1,[8,10,21],6,0],[35,1,[7,9,29],7,0],
	[29,0,[24,46,47],7,1],[25,0,[13,15,42],2,0],[52,0,[53,54,55],5,1],
	[58,0,[56,59],5,2],[57,0,[53,55,56],6,2],[22,0,[19,54],5,1],
	[10,1,[5,21,23],0,1],[33,0,[2,43,45,48,49,50],3,1],[51,0,[0,3,5],7,1],
	[32,1,[12,14,17,44],2,0],[7,1,[8,9,10,16],6,0],[28,1,[4,26,47],1,1],
	[30,0,[1,42,43],3,0],[29,1,[25,27,46],6,0],[35,1,[13,14,15,16],7,1]]
const PAINT=["a4442d","c38b34","63848b","899046","91795a","606c56","a5783e","66634f","853b3c"]
static func tint(id):
	return PAINT[id/6 if id<42 else (7 if id<52 else 8)]
static func vehicle(id):return id==2 or id>=42 and id<=51
static func size(id):
	if vehicle(id):return Vector2(1.72,0.74)
	return Vector2(.7,0.44) if id<52 else Vector2(.77,0.65)

static func model(parent,id):
	var g=Geo.new()
	var c=tint(id)
	var iron="393938"
	if vehicle(id):
		wreck(g,id)
	elif id>=52:
		for i in 9:
			var p=Vector3(sin(i*2.4),0,cos(i*2.4))*.54
			var h=.27+(.17 if id==59 else .56)*absf(sin(i*1.6))
			g.solid(p+Vector3.UP*h*.5,Vector3(.52,h,0.41),c,0.57,Vector3(p.z,0,-p.x)*.55,6)
			g.rod(p,p*.6+Vector3.UP*h,0.061,"572e33")
		var height=[1.35,0.79,1.2,1.62,0.96,1.93,1.66,0.23][id-52]
		g.solid(Vector3(0,0.5*height,0),Vector3(1.,height,0.81),"713040",0.47)
		for i in 5:
			var p=Vector3(.27*sin(i*2.4),height*(.33+i*.13),0.28*cos(i*2.4))
			g.solid(p,Vector3(.34,0.4,0.35),"bac453" if i%2 else "c87243",0.61)
	elif id in [0,1,5,12,13,18,19,21,22,23]:
		var h=1.15 if id in [0,13,19] else 1.72
		var w=.52 if id in [1,13] else .84
		g.solid(Vector3(0,h*.5,0),Vector3(w,h,w),c,0.94,Vector3.ZERO,10)
		for y in [.08,0.32,0.72,0.97]:
			g.solid(Vector3(0,h*y,0),Vector3(w+.036,0.066,w+.036),iron)
		g.solid(Vector3(0,h*.52,0),Vector3(w+.04,0.29,w+.04),"d7c498")
		g.box(Vector3(0,h*.52,w*.51),Vector3(.21,0.21,0.043),"5a3f30",Vector3(0,0,0.78))
		g.rod(Vector3.UP*h,Vector3(.42,h+.12,0),0.075,iron)
		g.solid(Vector3(.34,h+.17,0),Vector3(.27,0.061,0.27),"af4b2e")
	elif id in [4,8,14,15,16,17,20]:
		g.box(Vector3(0,0.09,0),Vector3(1.38,0.18,0.8),iron)
		for i in 6:g.box(Vector3(i*.22-.55,0.19,0),Vector3(.11,0.046,0.76),c)
		if id==4:g.solid(Vector3(0,0.24,0),Vector3(.74,0.26,0.74),"81743d",0.69)
		elif id!=15:
			g.rod(Vector3(-.6,0.32,0),Vector3(.6,0.32,0),0.167,c)
			g.rod(Vector3(.41,0.29,0),Vector3(.41,1.13,0),0.112,c)
			g.solid(Vector3(.41,1.14,0),Vector3(.45,0.09,0.45),"b6402b")
	elif id==9 or id>=24 and id<=29:
		for s in [-1,1]:
			g.box(Vector3(s*.612,0.72,0),Vector3(.106,1.44,0.17),iron)
			g.box(Vector3(s*.612,0.12,0),Vector3(.17,0.22,0.83),iron)
		if id==24:
			for i in 4:
				for s in [-1,1]:g.solid(Vector3(.338*s,0.17+.28*i,0),Vector3(.86,0.35,0.77),c,0.88,Vector3(0,0.07*i,0.04*s))
		elif id in [9,27]:
			for i in 7:g.rod(Vector3(-.62,0.29+i*.17,0),Vector3(.62,0.29+i*.17,0),0.028,c)
		elif id==29:
			for s in [-1,1]:
				g.rod(Vector3(.57*s,0,0),Vector3(-.46*s,1.91,0),0.062,c)
				g.box(Vector3(0,1.9+s*.32,0),Vector3(1.57,0.13,1.02),iron)
			g.box(Vector3(0,1.84,0),Vector3(.66,0.38,0.54),"d8b376")
		else:
			for i in 3:g.box(Vector3(0,0.38+.34*i,0),Vector3(1.41,0.308,0.47 if id==26 else .195),c,Vector3(0,0,0.06 if id==25 else 0))
	elif id>=36:
		g.box(Vector3(0,0.23,0),Vector3(1.36,0.45,0.85),iron)
		for s in [-1,1]:g.box(Vector3(.56*s,0.93,0),Vector3(.16,1.49,0.49),c)
		g.box(Vector3(0,1.58,0),Vector3(1.31,0.21,0.62),c)
		var p=Vector3(0,0.98,0.04)
		if id==40:
			for i in 3:g.box(p,Vector3(.97,0.16,0.12),"aaa58c",Vector3(0,0,i*PI/3))
		elif id==36:
			for i in 6:g.rod(Vector3(-.63,0.68,i*.14-.36),Vector3(.63,0.68,i*.14-.36),0.063,"827e72")
		else:
			g.rod(p,p+Vector3.UP*(1.24 if id==39 else .57),0.127,iron)
			g.box(p,Vector3(.74,0.37,0.58),"ba5130" if id==41 else c)
	else:
		var h=1.62 if id in [7,10,34] else (.74 if id in [3,33] else 1.04)
		g.box(Vector3(0,h*.5,0),Vector3(1.34,h,0.79),c)
		for s in [-1,1]:
			g.box(Vector3(.55*s,h*.5,0),Vector3(.113,h+.052,0.84),iron)
			g.box(Vector3(0,h*.5+s*h*.4,0),Vector3(1.37,0.055,0.822),"afa17e")
		if id==32:
			for size3 in [Vector3(.19,0.65,0.044),Vector3(.65,0.19,0.055)]:g.box(Vector3(0,0.51,0.42),size3,"fff1d4")
		elif id in [6,7,10,11,35]:
			for i in 5:g.box(Vector3(-.37,0.29+i*.099,0.414),Vector3(.28,0.058,0.047),iron)
			g.box(Vector3(.21,h*.59,0.421),Vector3(.38,0.31,0.046),iron)
			for i in 3:g.box(Vector3(.09+.12*i,h*.59,0.455),Vector3(.073,0.16,0.043),"efc548")
			g.rod(Vector3(-.47,h,0),Vector3(-.47,h+(1.43 if id==35 else .47),0),0.046,iron)
		else:
			for s in [-1,1]:g.box(Vector3(s*.34,h*.76,0.42),Vector3(.115,0.21,0.08),"bd9949")
	return g.build(parent)

static func wreck(g,id):
	var c="974632" if id in [2,42,48] else ("bbbb9f" if id in [43,44] else "575d46")
	var black="302f30"
	if id==51:
		chopper(g,c,black)
		return
	var tread=id in [46,47,49]
	g.box(Vector3(0,0.56,0),Vector3(3.21,0.56,1.37),c)
	for s in [-1,1]:
		for i in (5 if tread else 2):
			var p=Vector3(2.13*(i/(4. if tread else 1.)-.5),0.37,s*.66)
			g.rod(p,p+Vector3(0,0,s*.19),0.36,black)
			g.rod(p,p+Vector3(0,0,s*.206),0.17,"706656")
		if tread:g.box(Vector3(0,0.61,s*.72),Vector3(3.07,0.24,0.25),black)
		g.box(Vector3(s*1.61,0.64,0),Vector3(.081,0.125,1.31),black)
	var p=Vector3(.81 if id in [2,44,45,48,50] else 0.,1.08,0)
	g.box(p,Vector3(1.33,0.57,1.16),"374448",Vector3(0,0,-.09))
	g.box(p+Vector3.UP*.31,Vector3(1.43,0.13,1.24),c)
	for s in [-1,1]:g.box(p+Vector3(s*.57,0,0),Vector3(.084,0.66,1.18),c,Vector3(0,0,0.19*s))
	if id in [2,48]:g.rod(Vector3(-1.57,1.14,0),Vector3(.094,1.14,0),0.59,c)
	if id in [43,44]:g.box(p+Vector3.UP*.43,Vector3(.23,0.14,1.04),"a82b21")
	if id in [44,45,49]:g.box(Vector3(-.69,1.19,0),Vector3(1.81,0.96,1.33),c)
	if id==47:g.rod(p,Vector3(1.96,1.41,0),0.087,c)
	if id==50:g.box(Vector3(1.53,1.,0),Vector3(.12,2.,1.09),black)
	for side in [-1,1]:
		g.box(Vector3(1.62,0.61,0.46*side),Vector3(.085,0.14,0.26),"e8bd78")
		g.box(Vector3(-1.62,0.61,0.49*side),Vector3(.085,0.14,0.21),"9b3629")
		for j in 3:g.box(Vector3(1.63,0.54+j*.082,0),Vector3(.079,0.032,0.58),"817765")
		g.box(p+Vector3(0,-.065,0.59*side),Vector3(.077,0.63,0.069),c)
		g.box(Vector3(.51,0.73,0.703*side),Vector3(.22,0.067,0.05),"b09b7d")
		for j in 6:g.box(Vector3(.57*sin(j*5.),0.31+.054*j,0.703*side),Vector3(.15,0.037,0.02),"724330",Vector3(0,0,j*.18))
		if id==44:
			for v in [Vector3(.53,0.18,0.044),Vector3(.18,0.53,0.041)]:g.box(Vector3(-.77,1.24,0.68*side),v,"ae3528")
		if id in [2,48]:
			for x in [-1.36,-.29]:g.rod(Vector3(x,1.14,0),Vector3(x+.056,1.14,0),0.62,black)
	for j in 7:g.box(p+Vector3(.17*cos(j*6.),0.384,j*.147-.46),Vector3(.25,0.013,0.049),"865538",Vector3(0,0.46*j,0))

static func chopper(g,c,black):
	# Slumped cockpit cage, torn tail boom, displaced turbine and snapped blades.
	g.solid(Vector3(.68,0.47,0),Vector3(1.8,0.6,1.41),"574936",0.83,Vector3(0,0,-.17))
	g.rod(Vector3(.27,0.55,0),Vector3(-1.48,0.8,0.12),0.33,c,0.31)
	g.box(Vector3(-1.47,1.04,0.08),Vector3(.37,0.92,0.114),c,Vector3(.28,0,0.32))
	g.box(Vector3(-1.43,0.89,0.21),Vector3(1.03,0.08,0.08),black,Vector3(0,0,-.58))
	for side in [-1,1]:
		var rail=Vector3(.24,0.21,0.57*side)
		g.rod(rail-Vector3(.46,0.11,0),rail+Vector3(1.04,-.14,0),0.054,black)
		g.rod(rail,rail+Vector3(.13,1.15,-side*.16),0.063,black)
		g.rod(rail+Vector3(.1,1.12,-side*.16),rail+Vector3(.91,0.93,-side*.17),0.054,"956e44")
		g.rod(rail+Vector3(.91,0.93,-side*.17),rail+Vector3(1.33,0.27,-side*.26),0.052,black)
		g.rod(Vector3(.23,1.29,0.24*side),Vector3(-.39,1.05,0.26*side),0.225,"635849",0.71)
		g.rod(Vector3(-.4,1.05,0.26*side),Vector3(-.45,1.05,0.26*side),0.123,black)
		g.box(Vector3(.44,0.79,0.58*side),Vector3(.51,0.26,0.055),"815331",Vector3(.3,0,-.18))
	g.rod(Vector3(.39,1.19,0),Vector3(.36,1.72,0),0.086,black)
	g.box(Vector3(-.42,1.44,0.28),Vector3(2.13,0.061,0.16),black,Vector3(0,0.31,0.32))
	g.box(Vector3(.84,1.63,-.19),Vector3(.95,0.065,0.16),black,Vector3(0,0.31,-.26))
	g.box(Vector3(.4,1.66,0.29),Vector3(.19,0.083,1.13),black,Vector3(.15,0.29,0))
