extends RefCounted
# Lots occupy disjoint strips in road coordinates. The central sector keeps
# its hand-authored encounters, aircraft clearances and destruction IDs.
const VERSION=6
const SIGNS=["HOME","FLATS","GARAGE","MART","MARKET","DINER","OFFICE","SCHOOL","HOTEL","POLICE","RX","MEDIC","SURGERY","ISOLATE","MORGUE","REPAIRS","STORES","WORKS","GRID","FUEL","CHEM","SCRAP","WATER","GENSET","BUNKS","ARMORY","HQ","RADIO","GUARD","VAULT","MASH","MOTOR","FLIGHT","SUPPLY","BIO LAB","SCIENCE","TEST BAY","SEAL","CORE","R & D"]
const DECKS=[
	[0,1,2,3,4,5,7,9],[1,6,10,11,13,14,28,30],[10,11,12,13,14,22,23,30],
	[3,4,5,6,8,9,10,16],[0,5,6,7,11,23,34,35],[9,13,24,25,26,27,28,29],
	[2,15,16,17,18,19,21,31],[2,3,5,8,15,19,22,27],[6,15,16,19,20,23,28,33],
	[2,6,15,16,21,22,23,31],[2,3,5,9,15,19,27,28],[6,15,18,20,21,22,23,27],
	[0,2,3,5,10,15,22,27],[0,2,4,15,16,19,22,23],[10,13,20,22,30,34,35,37],
	[2,15,16,17,18,19,21,23],[0,8,18,23,24,27,29,33],[0,2,9,11,19,22,28,30],
	[6,18,23,24,26,27,28,33],[24,25,26,27,28,29,30,31],[13,26,29,33,34,35,36,37],
	[11,13,14,20,34,35,36,37],[18,20,22,23,29,35,37,38],[15,16,17,18,23,31,36,39],
	[15,16,19,24,25,28,31,33],[18,23,24,25,26,29,30,33],[9,11,12,13,14,28,30,37],
	[18,23,25,26,27,29,33,39],[13,14,20,22,34,36,37,38],[19,23,24,25,26,27,28,29,30,31,32,33],
	[2,3,5,8,15,19,21,27],[3,5,13,16,20,22,28,31],[0,1,5,7,10,16,20,30]]
const LOOT=["gear","supplies","part","salvage","cache"]
const PALETTE=["98503c","966838","78755b","607974","625556","80714e","4b635f","93523f"]
static func category(id):
	if id in [10,11,12,13,14,30]:return 1
	if id in [2,15,17,18,19,20,21,22,23,31,32]:return 2
	if id>=34:return 3
	if id>=24 or id==9:return 4
	return 0

static func populate(arena):
	var d=arena.get_meta("district")
	if arena.area:return arena.area.furnish()
	var rng=RandomNumberGenerator.new()
	rng.seed=arena.layout_seed*431+mini(4,arena.layout_version)
	var deck=DECKS[arena.region].duplicate()
	for slot in deck.size():
		var id=deck.pop_at(rng.randi_range(0,deck.size()-1))
		var side=1 if slot%2 else -1
		var x=(23.2+12.*(slot/4)+rng.randf_range(-.8,.8))*(1 if slot%4>=2 else -1)
		var y=side*rng.randf_range(11.9,13.6)
		var yaw=-d.FORWARD.angle()+(PI if side>0 else 0.)
		var width=1.23 if id in [4,12,16,17,31,32] else rng.randf_range(.85,1.09)
		var size=Vector3(width,rng.randf_range(.93,1.14),rng.randf_range(.83,1.06))
		if arena.layout_version>=3:
			x=(23.1+12.*(slot/4)+rng.randf_range(-.25,.25))*signf(x)
			var hall=id in [4,12,16,17,31,32,36]
			var kiosk=id in [3,10,15,23,27,28,37]
			size=Vector3(1.33 if hall else (.69 if kiosk else width),1.25 if hall else (.89 if kiosk else size.y),1.17 if hall else (.76 if kiosk else size.z))
			y=side*(13.5 if hall else rng.randf_range(11.95,13.1))
		d.structure(arena,d.street(x,y),4,SIGNS[id],PALETTE[(id+arena.region)%8],yaw,size,id)
		var b=d.buildings.back()[4]
		b["address"]=id
		b["loot"]=LOOT[category(id)]
		b["weapon"]=rng.randi_range(2,preload("res://old/weapons.gd").NAMES.size()-1)
		# Broken stepping stones lead to the same local +Z door as the sign.
		for j in 4:
			var loc=d.street(x,y-side*(3.6*size.z+.69*j))
			arena.stock.at(Vector3(loc.x,.018,loc.y),yaw+rng.randf_range(-.08,.08))
			arena.stock.box(Vector3.ZERO,Vector3(1.67,.047,.61),"9d886a" if j%2 else "ae9874")
	for side in [-1,1]:
		# Layout 6 leaves the crown of the road open for supply vehicles.
		arena.car(d.street(28.9*side,(2.82 if arena.layout_version>=6 else 2.4)*side),.83,PALETTE[rng.randi_range(0,7)],true)
		arena.drum(d.street((24.7 if arena.layout_version>=3 else 29.)*side,-5.9*side))
		arena.lamp(d.street(18.2*side,5.4*side))
		arena.bags(d.street(38.2*side,-2.4*side),-d.FORWARD.angle())

static func interiors(g,wall,roof,id):
	var kind=category(id)
	for s in [-1,1]:
		var x=2.75*s
		# All fittings share the destructible interior mesh and counter bounds.
		match kind:
			0:
				for k in 3:
					var h=1.48+k*.45
					g.box(Vector3(x,h,-1.22),Vector3(.99,.065,1.94),"624633")
					for j in 5:
						if (j+id+k)%4==0:continue
						g.box(Vector3(x,h+.19,-1.94+j*.35),Vector3(.45,.31,.29),PALETTE[(j+k+id)%8])
			1:
				g.rod(Vector3(x,.94,-1.94),Vector3(x,2.26,-1.94),.037,"888e85")
				g.box(Vector3(x,2.23,-1.78),Vector3(.06,.067,.39),"adb6ae")
				g.box(Vector3(x,1.97,-1.64),Vector3(.16,.42,.29),"b1c0a6")
				g.box(Vector3(x,1.86,-1.64),Vector3(.17,.18,.30),"87372e")
				wall.box(Vector3(x,2.02,-2.52),Vector3(.85,.28,.07),"b63224")
				wall.box(Vector3(x,2.02,-2.52),Vector3(.28,.85,.09),"b63224")
			2,3:
				for j in 2:
					var p=Vector3(x,1.79,-1.76+j*.95)
					g.solid(p,Vector3(.64,1.32,.64),"66978b" if kind==3 else "7a5340",.9,Vector3.ZERO,9)
					for h in [-.59,-.39,.43,.62]:
						g.solid(p+Vector3.UP*h,Vector3(.69,.09,.69),"343a3c",1.,Vector3.ZERO,9)
					g.box(p+Vector3(-s*.31,0,0),Vector3(.06,.72,.087),"b6dd61" if kind==3 else "d69938")
					g.rod(p+Vector3.UP*.6,p+Vector3(.27*s,.84,0),.09,"3a3d3f")
				roof.solid(Vector3(x,3.66,-.86),Vector3(.44,1.56,.44),"564c44",.89)
				roof.solid(Vector3(x,4.46,-.86),Vector3(.62,.13,.62),"353336")
			4:
				for k in 3:
					var p=Vector3(x,1.45+k*.372,-1.18)
					g.box(p,Vector3(.91,.34,1.52),"585b40")
					for j in [-1,1]:g.box(p+Vector3(0,0,.58*j),Vector3(.93,.36,.092),"343735")
					g.box(p+Vector3(-s*.46,0,0),Vector3(.025,.123,.32),"bcac72")
