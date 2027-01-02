extends RefCounted
# Everything that gives a layout 6 region its own street beyond the centre:
# paving, kerbs, paths, wall finishes, wrecks and blocks at both ends, and the
# strip along the bypass. One row per region, in map order.
#
# road  [tint, amount, lane paint 0..1, yellow paint 0..1]
# kerb  stone, none, timber, rubble or hazard
# path  wood, slab, steel or gravel, laid from the kerb to each door
# walls wall finishes from facades.SKINS, picked per building
# cars  two wrecks, block two obstacles, drawn at the ends of the street
# verge small things on the four outer corners of the street
# rear  things behind the houses beside the bypass, with collision
# far   low things past the bypass, outside the map
# poles line of utility poles past the bypass: 0 none, 1 wired, 2 broken
const Props=preload("res://old/street_props.gd")
const Road=preload("res://old/district.gd")
const LOOK=[
	{"road":["4b4a4d",.35,1.,0.],"kerb":"stone","path":"slab","walls":[0,1,5,3],"cars":[["car","7f9094"],["car","a0713c",true]],"block":[["fence"],["dumpster"]],"verge":[["mailbox"],["bin"],["picket"],["hydrant"]],"rear":[["laundry"],["shed"],["oak"],["hedge",4.],["picket"],["sandpit"]],"far":[["hedge",5.],["oak"],["picket"],["shed"]],"poles":1},
	{"road":["57534f",.5,1.,1.],"kerb":"stone","path":"slab","walls":[6,8,5,9],"cars":[["car","d0a03a"],["car","6a7178"]],"block":[["barrier"],["dumpster"]],"verge":[["bin"],["planter"],["bench"],["bin"]],"rear":[["dumpster"],["pallets"],["planter"],["bikes"],["container","5b6d70"],["wire",3]],"far":[["hedge",5.],["dumpster"],["planter"],["wire",4]],"poles":1},
	{"road":["58585b",.45,1.,0.],"kerb":"stone","path":"slab","walls":[8,7,11],"cars":[["fleet",2],["car","9a9c98"]],"block":[["barrier"],["bed"]],"verge":[["bed"],["wheelchair"],["planter"],["bin"]],"rear":[["genset"],["bed"],["dumpster"],["hedge",4.],["tent","b8a888"],["planter"]],"far":[["hedge",5.],["pine",3.2],["wire",4],["planter"]],"poles":0},
	{"road":["55524e",.5,1.,1.],"kerb":"stone","path":"slab","walls":[6,5,8,9],"cars":[["car","4f6d6a"],["car","b07a35",true]],"block":[["cart"],["barrier"]],"verge":[["cart"],["planter"],["cart"],["bin"]],"rear":[["dumpster"],["pallets"],["cart"],["container","7d4f86"],["planter"],["dumpster"]],"far":[["hedge",5.],["planter"],["oak"],["cart"]],"poles":0},
	{"road":["504d4e",.35,1.,1.],"kerb":"stone","path":"slab","walls":[2,5,8,2],"cars":[["car","c89a34",true],["car","5c7a86"]],"block":[["fence"],["bikes"]],"verge":[["bench"],["bin"],["bag"],["hydrant"]],"rear":[["bikes"],["shed"],["oak"],["hedge",4.],["bench"],["wire",3]],"far":[["oak"],["hedge",5.],["wire",4],["bench"]],"poles":1},
	{"road":["5a5957",.5,.8,0.],"kerb":"hazard","path":"steel","walls":[8,8,10],"cars":[["fleet",4],["car","4c5a66",true]],"block":[["barrier"],["trap"]],"verge":[["barrier"],["flood"],["kennel"],["barrier"]],"rear":[["wire",3],["kennel"],["barrier"],["wire",3],["container","4f5a62"],["trap"]],"far":[["wire",5],["wire",5],["barrier"],["flood"]],"poles":0},
	{"road":["4e463f",.6,.45,0.],"kerb":"rubble","path":"steel","walls":[9,10,4],"cars":[["fleet",3],["car","6b5a48"]],"block":[["scrap"],["tyres"]],"verge":[["tyres"],["spool"],["tyres"],["scrap"]],"rear":[["scrap"],["container","8c4a33"],["tyres"],["spool"],["hulk"],["scrap"]],"far":[["scrap"],["hulk"],["wire",4],["tyres"]],"poles":2},
	{"road":["4a4746",.5,.7,1.],"kerb":"stone","path":"slab","walls":[11,8,9],"cars":[["fleet",1],["car","a34b33",true]],"block":[["barrier"],["tyres"]],"verge":[["bin"],["tyres"],["cone"],["bin"]],"rear":[["tank"],["dumpster"],["pallets"],["tyres"],["hulk"],["hedge",4.]],"far":[["wire",4],["hedge",5.],["hulk"],["pallets"]],"poles":1},
	{"road":["58595c",.55,.6,1.],"kerb":"hazard","path":"steel","walls":[9,11,9],"cars":[["car","3f6a78"],["fleet",3]],"block":[["pallets"],["spool"]],"verge":[["bollard"],["spool"],["bollard"],["pallets"]],"rear":[["boat","9b4b34"],["container","3f6a78"],["pallets"],["spool"],["container","b1833c"],["boat","4d6a62"]],"far":[["boat","7c6a47"],["container","7c4a3a"],["spool"],["pallets"]],"poles":0},
	{"road":["514b47",.5,.8,0.],"kerb":"stone","path":"gravel","walls":[4,2,9],"cars":[["car","6d7b52"],["fleet",3]],"block":[["ties"],["trolley"]],"verge":[["ties"],["trolley"],["spool"],["bench"]],"rear":[["ties"],["container","6a5a45"],["spool"],["shed"],["ties"],["trolley"]],"far":[["ties"],["container","4c6d70"],["wire",4],["shed"]],"poles":1},
	{"road":["56555a",.4,1.,1.],"kerb":"hazard","path":"slab","walls":[11,8,1],"cars":[["car","74503e"],["car","8d8b74",true]],"block":[["barrier"],["cone"]],"verge":[["barrier"],["cone"],["bag"],["cone"]],"rear":[["wire",4],["barrier"],["hulk"],["hedge",4.],["wire",4],["dumpster"]],"far":[["wire",5],["hedge",5.],["hulk"],["barrier"]],"poles":1},
	{"road":["6c716f",.6,.7,0.],"kerb":"hazard","path":"steel","walls":[8,11,9],"cars":[["fleet",0],["car","5a6f74",true]],"block":[["barrier"],["valve"]],"verge":[["valve"],["bags"],["puddle","3f5a5e"],["valve"]],"rear":[["pipes"],["genset"],["valve"],["tank"],["puddle","3f5a5e",1.6],["pipes"]],"far":[["pine",3.4],["pipes"],["wire",4],["boulder",.8]],"poles":1},
	{"road":["4a4640",.45,.75,1.],"kerb":"timber","path":"wood","walls":[2,0,4],"cars":[["fleet",0],["car","5f6a45",true]],"block":[["logs"],["fence"]],"verge":[["stump"],["logs"],["stump"],["pine",3.4]],"rear":[["logs"],["pine",4.4],["shed"],["stump"],["pine",3.6],["boulder",.8]],"far":[["pine",3.8],["stump"],["boulder",.9],["logs"]],"poles":1},
	{"road":["8c6f49",.9,0.,0.],"kerb":"none","path":"wood","walls":[2,0,1],"cars":[["tractor"],["car","7c6a47"]],"block":[["bales"],["trough"]],"verge":[["bales"],["wire",2],["trough"],["pallets"]],"rear":[["bales"],["crops",[2.8,1.1]],["trough"],["wire",3],["shed"],["crops",[2.8,1.1]]],"far":[["crops",[3.4,1.5]],["bales"],["wire",4],["crops",[3.4,1.5]]],"poles":1},
	{"road":["57523c",.8,.25,0.],"kerb":"timber","path":"wood","walls":[4,3,0],"cars":[["car","5f6a45"],["car","6d5a42",true]],"block":[["logs"],["boat","5b6b52"]],"verge":[["reeds",[1.2,1.]],["boards"],["reeds",[1.2,1.]],["stump"]],"rear":[["boat","6b5a3c"],["reeds",[2.2,1.2]],["snag"],["puddle","4a5637",1.9],["logs"],["reeds",[2.2,1.2]]],"far":[["reeds",[2.6,1.4]],["snag"],["puddle","4f5f3a",2.2],["reeds",[2.6,1.4]]],"poles":2},
	{"road":["a08f70",.88,0.,0.],"kerb":"rubble","path":"gravel","walls":[9,4,0],"cars":[["fleet",3],["car","9a8a60",true]],"block":[["boulder",.75],["heap","8f8064",1.]],"verge":[["boulder",.6],["heap","9b8d72",1.1],["boulder",.5],["spool"]],"rear":[["heap","8f8064",1.35],["boulder",.95],["barrier"],["heap","7d7363",1.3],["pallets"],["boulder",.8]],"far":[["heap","9b8d72",2.],["boulder",1.4],["heap","7d7363",1.7],["boulder",1.]],"poles":1},
	{"road":["6f757a",.3,.5,0.],"kerb":"stone","path":"wood","walls":[2,1,11],"cars":[["car","6f7f86"],["car","8a5548",true]],"block":[["crates"],["drift",1.3]],"verge":[["flag"],["crates"],["flag"],["drift",.9]],"rear":[["snowmobile"],["drift",1.5],["pine",4.],["crates"],["shed"],["drift",1.4]],"far":[["drift",2.2],["pine",3.6],["drift",1.8],["flag"]],"poles":1},
	{"road":["3a3537",.55,.4,0.],"kerb":"rubble","path":"wood","walls":[4,4,8],"cars":[["hulk"],["fleet",0]],"block":[["hulk"],["logs"]],"verge":[["embers"],["snag",true],["embers"],["logs"]],"rear":[["ruin"],["snag",true],["embers"],["hulk"],["snag",true],["logs"]],"far":[["snag",true],["embers"],["ruin"],["snag",true]],"poles":2},
	{"road":["565553",.45,.8,0.],"kerb":"stone","path":"gravel","walls":[10,8,9],"cars":[["fleet",4],["car","59603f",true]],"block":[["spool"],["barrier"]],"verge":[["spool"],["cable"],["genset"],["cable"]],"rear":[["genset"],["mast",null],["spool"],["cable"],["dish"],["wire",3]],"far":[["mast",6.4],["wire",5],["pine",3.4],["dish"]],"poles":1},
	{"road":["6d5b41",.82,.2,0.],"kerb":"rubble","path":"wood","walls":[10,4,3],"cars":[["fleet",4],["car","59603f",true]],"block":[["bags"],["trap"]],"verge":[["trap"],["crates"],["hesco",2],["trap"]],"rear":[["hesco",4],["trench"],["tent","8f7a52"],["trap"],["crates"],["trench"]],"far":[["trench"],["trap"],["wire",5],["trap"]],"poles":2},
	{"road":["4c5156",.65,.8,1.],"kerb":"hazard","path":"steel","walls":[11,8,11],"cars":[["fleet",4],["car","2f3438",true]],"block":[["barrier"],["container","2f3438"]],"verge":[["hazmat"],["barrier"],["flood"],["barrier"]],"rear":[["container","2f3438"],["cryo"],["hazmat"],["wire",3],["genset"],["barrier"]],"far":[["wire",5],["container","2f3438"],["wire",5],["flood"]],"poles":0},
	{"road":["5d625e",.55,1.,1.],"kerb":"hazard","path":"slab","walls":[7,11,7],"cars":[["fleet",2],["car","6f8a80",true]],"block":[["fence"],["hazmat"]],"verge":[["cone"],["hazmat"],["bed"],["cone"]],"rear":[["tent","c3ae86"],["hazmat"],["cryo"],["wire",3],["dumpster"],["bed"]],"far":[["hedge",5.],["wire",5],["hazmat"],["pine",3.2]],"poles":0},
	{"road":["5f6663",.55,.8,1.],"kerb":"hazard","path":"steel","walls":[8,9,11],"cars":[["fleet",0],["car","74705e",true]],"block":[["barrier"],["coils"]],"verge":[["barrier"],["cone"],["hazmat"],["barrier"]],"rear":[["coils"],["pipes"],["coils"],["wire",3],["genset"],["barrier"]],"far":[["coils"],["wire",5],["pipes"],["wire",5]],"poles":1},
	{"road":["56595a",.55,.9,1.],"kerb":"hazard","path":"steel","walls":[9,11,8],"cars":[["fleet",3],["car","4c6468",true]],"block":[["crates"],["container","9a8f74"]],"verge":[["pallets"],["bollard"],["crates"],["bollard"]],"rear":[["pallets"],["pads"],["container","4c6468"],["crates"],["spool"],["pads"]],"far":[["container","9a8f74"],["wire",5],["pallets"],["crates"]],"poles":0},
	{"road":["55524a",.5,.8,0.],"kerb":"hazard","path":"slab","walls":[10,10,8],"cars":[["fleet",4],["car","626246",true]],"block":[["bags"],["crates"]],"verge":[["crates"],["shells"],["hesco",2],["crates"]],"rear":[["shells"],["berm"],["crates"],["hesco",4],["shells"],["crates"]],"far":[["berm"],["wire",5],["hesco",5],["wire",5]],"poles":0},
	{"road":["615f58",.5,.6,0.],"kerb":"stone","path":"slab","walls":[8,10,8],"cars":[["fleet",4],["car","5d6a5e",true]],"block":[["trap"],["bags"]],"verge":[["trap"],["bags"],["vents"],["trap"]],"rear":[["vents"],["berm"],["hatch"],["hesco",4],["vents"],["trap"]],"far":[["berm"],["trap"],["vents"],["wire",5]],"poles":0},
	{"road":["57544f",.5,.8,1.],"kerb":"hazard","path":"slab","walls":[7,8,5],"cars":[["fleet",2],["car","7e6a4b",true]],"block":[["fence"],["barrier"]],"verge":[["barrier"],["bodies"],["cone"],["bag"]],"rear":[["graves"],["tent","c3ae86"],["wire",3],["bodies"],["barrier"],["graves"]],"far":[["graves"],["wire",5],["graves"],["wire",5]],"poles":1},
	{"road":["5d5a52",.55,.7,1.],"kerb":"hazard","path":"steel","walls":[10,8,9],"cars":[["fleet",1],["car","56604a",true]],"block":[["bags"],["trap"]],"verge":[["spool"],["trap"],["cable"],["crates"]],"rear":[["genset"],["tank"],["crates"],["hesco",4],["cable"],["container","56604a"]],"far":[["wire",5],["berm"],["wire",5],["tank"]],"poles":0},
	{"road":["4a3436",.72,.35,0.],"kerb":"rubble","path":"wood","walls":[4,6,4],"cars":[["hulk"],["car","5b4a40",true]],"block":[["pods"],["ribs"]],"verge":[["cocoon"],["roots"],["pods"],["cocoon"]],"rear":[["pods"],["cocoon"],["ribs"],["boat","5b4a40"],["roots"],["pods"]],"far":[["ribs"],["pods"],["roots"],["cocoon"]],"poles":2},
	{"road":["4b4b52",.3,1.,0.],"kerb":"stone","path":"slab","walls":[11,8,10],"cars":[["fleet",1],["car","626b58",true]],"block":[["bags"],["crates"]],"verge":[["crates"],["cone"],["flood"],["pallets"]],"rear":[["tank"],["crates"],["wire",4],["pallets"],["genset"],["wire",4]],"far":[["wire",5],["wire",5],["wire",5],["pine",3.4]],"poles":0}]

# Half width and half depth kept free around each prop on the rear strip.
const ROOM={"container":[3.2,1.35],"tent":[2.4,1.7],"hedge":[2.4,.7],"wire":[2.6,.4],"pipes":[4.3,1.1],"tank":[2.4,1.1],"berm":[4.3,1.3],"trench":[3.,1.2],"crops":[2.9,1.2],"boat":[2.4,1.1],"ruin":[2.8,2.],"hulk":[2.6,1.2],"scrap":[1.6,1.2],"ties":[1.4,.7],"logs":[1.6,.8],"shed":[1.4,1.2],"laundry":[1.8,.6],"hesco":[2.3,.7],"graves":[2.4,1.],"pads":[1.6,1.5],"heap":[1.8,1.5]}

static func clear(arena,p,room,yaw):
	for w in arena.walls:
		if p.distance_squared_to(w[0])>90.:continue
		var q=(p-w[0]).rotated(w[1]).abs()-w[2]
		var reach=room[0] if absf(cos(w[1]-yaw))>.7 else maxf(room[0],room[1])
		if q.x<reach+.9 and q.y<room[1]+.9:return false
	for b in arena.barrels:
		var q=(b[0]-p).rotated(yaw).abs()
		if q.x<room[0]+1. and q.y<room[1]+1.:return false
	return true

# A soft kerb block or wreck at both ends of the main street.
static func ends(arena,hard,d,look):
	for i in 2:
		var side=i*2-1
		var car=look.cars[i]
		var road=-Road.FORWARD.angle()
		Props.place(arena,hard,car[0],d.street(28.9*side,2.82*side),road+(.05 if i else -.04),car.slice(1))
		arena.drum(d.street(24.7*side,-5.9*side))
		arena.lamp(d.street(18.2*side,5.4*side))
		var block=look.block[i]
		var across={"container":3.05,"bales":2.6,"hulk":2.85,"boat":2.75,"pods":2.7,"scrap":2.9,"heap":3.,"boulder":2.7,"ribs":3.}.get(block[0],2.4)
		Props.place(arena,hard,block[0],d.street(38.2*side,-across*side),road,block.slice(1))

static func space(kind):return ROOM.get(kind,Props.Far.ROOM.get(kind,[1.1,1.]))

static func finish(arena,hard,rng):
	var d=arena.get_meta("district")
	var look=preload("res://old/sector_wild.gd").look(arena.region,LOOK)
	var road=-Road.FORWARD.angle()
	var end=arena.half_length-3.
	for i in 4:
		var spot=look.verge[i]
		var p=d.street((end+rng.randf_range(-.6,.6))*(1 if i%2 else -1),(6.9 if i/2 else -6.9)+rng.randf_range(-.2,.2))
		var yaw=road+(PI if i/2 else 0.)+rng.randf_range(-.12,.12)
		if clear(arena,p,ROOM.get(spot[0],Props.Far.ROOM.get(spot[0],[1.,.8])),yaw):Props.place(arena,hard,spot[0],p,yaw,spot.slice(1))
	var side=arena.detour.side
	var x=-end-1.
	var turn=rng.randi_range(0,5)
	while x<end:
		var row=look.rear[turn%6]
		var room=space(row[0])
		x+=room[0]
		var p=d.street(x,side*(19.35+rng.randf_range(-.35,.35)))
		var free=clear(arena,p,room,road)
		for node in arena.detour.nodes:
			if absf((node-p).dot(Road.FORWARD.normalized()))<room[0]+2.6:free=false
		if free:
			Props.place(arena,hard,row[0],p,road+(PI if side>0 else 0.)+rng.randf_range(-.07,.07),row.slice(1))
			turn+=1
			x+=room[0]+rng.randf_range(1.8,3.4)
		else:x+=1.2-room[0]
	# Past the bypass nothing can be reached, so these need no collision.
	var walls=arena.walls.size()
	var i=0
	x=-end-4.
	while x<end+4.:
		var row=look.far[i%4]
		var room=space(row[0])
		x+=room[0]
		var p=d.street(x,side*(29.2+rng.randf_range(0.,1.6)))
		Props.place(arena,hard,row[0],p,road+rng.randf_range(-.16,.16),row.slice(1))
		x+=room[0]+rng.randf_range(1.6,4.6)
		i+=1
	arena.walls.resize(walls)
	if look.poles:poles(arena,hard,d,side,end,look.poles==2)

static func poles(arena,hard,d,side,end,broken):
	var last=[]
	for i in 9:
		var p=d.street(lerpf(-end-6.,end+6.,i/8.),side*27.75)
		hard.at(Vector3(p.x,0,p.y),-Road.FORWARD.angle())
		var fallen=broken and i%3==1
		var lean=Vector3(.05*sin(i*2.),0,.06*cos(i*3.)) if not fallen else Vector3(.2,0,.62)
		var old=hard.frame
		hard.frame=old*Transform3D(Basis.from_euler(lean),Vector3.ZERO)
		var h=6.4 if not fallen else 4.
		hard.rod(Vector3(0,-.2,0),Vector3(0,h,0),.13,"5d4836",.72,7)
		hard.box(Vector3(0,.5,0),Vector3(.3,.5,.3),"6b5540")
		var tips=[]
		for k in 2:
			hard.box(Vector3(0,h-.35-.7*k,0),Vector3(.1,.12,1.7-.4*k),"6b5540")
			for s in [-1,1]:
				hard.solid(Vector3(0,h-.22-.7*k,s*(.72-.2*k)),Vector3(.13,.2,.13),"8fa39c",.6,Vector3.ZERO,6)
				if k==0:tips.append(hard.frame*Vector3(0,h-.14,s*.72))
		if i%4==2 and not fallen:
			hard.solid(Vector3(.26,h-1.5,0),Vector3(.44,.8,.44),"6f7672",.94)
			hard.rod(Vector3(.26,h-1.1,0),Vector3(.1,h-.4,.5),.025,"2b2a2c")
		hard.frame=Transform3D.IDENTITY
		if last and not fallen and not (broken and i%3==2):
			for k in 2:
				var mid=(last[k]+tips[k])*.5-Vector3(0,.55,0)
				hard.rod(last[k],mid,.022,"232226",1.,3)
				hard.rod(mid,tips[k],.022,"232226",1.,3)
		last=tips
	hard.at()

# Kerb stones in the manner of the region. Kept off the detour junctions.
static func kerb(arena,g,kind,j,side):
	if kind=="none":return
	var p=Road.street(j,side*5.13)
	g.at(Vector3(p.x,0,p.y),-Road.FORWARD.angle())
	match kind:
		"timber":
			if j%3==0:g.rod(Vector3(-1.4,.07,0),Vector3(1.35,.07,0),.1,"6b5038" if j%2 else "7a5c40",.92,6)
			if j%6==0:g.box(Vector3(-1.44,.12,.1),Vector3(.12,.3,.12),"5d4632")
		"rubble":
			if (j*7+side*3)%5<3:g.solid(Vector3(.2*sin(j*3.),.03,.1*cos(j*5.)),Vector3(.45+.25*sin(j*2.),.16,.3),"776d60" if j%2 else "5f584f",.7,Vector3(.1*sin(j),j*1.7,.08),6)
		"hazard":
			g.box(Vector3(0,.044,0),Vector3(.966,.115,.194),"9a9486" if j%4 else "77726a")
			if j%2==0:g.box(Vector3(0,.108,0),Vector3(.92,.022,.186),"c89a34")
		_:
			g.box(Vector3(0,.044,0),Vector3(.966,.115,.194),"aaa494" if j%4 else "7d786e")
