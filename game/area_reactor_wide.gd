# DRAFT, never run: the wide layout (about 345 x 275 m). Not in PLANS. See docs/progress/reactor.md.
extends RefCounted
# Reactor Zero. The containment stands open in the middle, two cooling towers
# watch from the north and a third has come down. A cooling basin cuts in from the
# south and runs as a canal between the reactor and the turbine hall. East of it
# hums the switchyard, north-east lie the cask siding and the ranks of the dry
# store, behind the yard the graveyard of the machines that cleaned up. In the
# south-west the workers' town with its panel blocks and the drained pool full of
# cots, in the west the plaza where the buses never left.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://area.gd")
const Parts=preload("res://area_reactor_parts.gd")
const Pine=preload("res://area_pine_parts.gd")
const P=preload("res://area_parts.gd")
const M=preload("res://area_modern.gd")
const Kit=preload("res://area_fort_kit.gd")
const Lots=preload("res://area_lots.gd")
var MODERN=true
const TURN=0.
const PIT=Rect2(-101,-71,18,18)      # basin of the fallen tower
const CORE_AT=Vector2(-6,-21)
var START=[-62,57]
const BAY=[[62,139],[53,120],[48,100],[46,82],[40,64],[46,48],[44,32],[35,21],[27.4,17],[26.6,2],[27,-13],[20.6,-13],[20,2],[19.6,17],[13,22],[9,32],[14,48],[8,64],[13,82],[4,98],[2,118],[-6,137]]
const POOL=Rect2(-70,101,24,13)      # the drained swimming pool
var LAND=[[-24,141],[-46,134],[-68,142],[-92,136],[-112,141],[-128,126],[-134,106],[-150,98],[-166,84],[-160,64],[-172,46],[-165,24],[-173,2],[-162,-20],[-167,-42],[-151,-60],[-131,-63],[-118,-78],[-109,-88],[-95,-96],[-80,-90],[-74,-79],[-60,-73],[-46,-77],[-41,-90],[-33,-88],[-26,-80],[-15,-77],[-4,-82],[1,-96],[16,-108],[22,-126],[44,-133],[66,-126],[88,-137],[112,-130],[124,-112],[142,-101],[160,-86],[165,-64],[174,-42],[164,-20],[173,2],[167,24],[174,46],[161,66],[165,88],[148,104],[126,103],[116,119],[96,130],[79,141]]+BAY
var BRIDGES=[[[17.6,-1.8],[29.6,-2.8],[29.6,9.],[17.6,10.]],[[9.6,49.4],[47.4,49.4],[47.4,52.6],[9.6,52.6]]]
var WATER=[BAY+[[-16,170],[-4,240],[96,240],[80,170]]]
# The two that still stand: x, y, radius, height.
const TOWERS=[[-59,-91,15.,24.],[-15,-97,16.4,27.]]
var ROADS=[
	["Plant Road",TAR,4.2,[[-215,36],[-164,30],[-138,26],[-114,22],[-88,24],[-64,20],[-42,12],[-20,8],[0,6],[23.6,3.8],[44,3],[66,6],[90,3],[112,-2],[136,-4],[162,-6],[215,-10]]],
	["Town Road",TAR,3.4,[[-64,20],[-60,38],[-52,56],[-36,70],[-16,78],[-16,96],[-24,114],[-30,136],[-32,168],[-34,212]]],
	["Tower Road",TAR,3.2,[[-88,24],[-93,4],[-89,-18],[-76,-32],[-58,-42],[-40,-58],[-16,-64],[10,-69],[33,-76],[40,-98],[45,-126],[46,-162],[48,-210]]],
	["Turbine Road",TAR,3.2,[[10,-69],[36,-59],[62,-52],[84,-42],[94,-22],[90,3]]],
	["Grid Road",TAR,3.4,[[66,6],[70,24],[66,42],[72,60],[86,74],[92,98],[96,126],[100,162],[104,212]]],
	["East Gate",TAR,3.,[[84,-42],[104,-44],[128,-52],[162,-60],[214,-72]]],
	["Plaza Road",TAR,3.2,[[-138,26],[-150,8],[-144,-16],[-124,-31],[-104,-30],[-89,-18]]],
	["Clinic Road",TAR,3.,[[-138,26],[-145,48],[-134,68],[-114,74],[-95,56]]],
	["Pool Road",TAR,3.,[[-76,82],[-86,102],[-78,121],[-54,124],[-24,114]]],
	["Scrap Road",TAR,3.,[[112,-2],[122,14],[124,36],[118,56],[104,68],[84,72]]],
	["Convoy Loop",TAR,3.,[[136,-4],[158,8],[163,34],[154,56],[136,62],[118,56]]],
	["Wash Road",PAVE,2.6,[[136,62],[136,80],[122,92],[92,98]]],
	["Store Road",PAVE,2.6,[[84,-76],[82,-88],[82,-103],[68,-108],[44,-108]]],
	["Store Loop",PAVE,2.6,[[82,-103],[96,-105],[112,-103],[128,-92],[134,-72],[128,-52]]],
	["Atom Row",TAR,2.9,[[-88,24],[-97,44],[-93,66],[-76,82],[-54,83],[-36,70]]],
	["Reactor Ring",PAVE,2.6,[[-20,8],[-25,-6],[-25,-26],[-15,-39],[2,-40],[11.6,-30],[13.4,-14],[9,-1],[0,6]]],
	["Quay Walk",PAVE,2.2,[[0,6],[2,24],[4,40],[2,58],[-4,70],[-16,78]]],
	["Outfall Walk",PAVE,1.6,[[3,51],[28,51],[54,50],[66,42]]],
	["Turbine Walk",PAVE,2.2,[[44,3],[37,-12],[36,-34],[36,-59]]],
	["Vent Track",SOIL,1.7,[[-25,-26],[-42,-30],[-58,-42]]],
	["Siding Track",SOIL,1.8,[[84,-42],[92,-60],[84,-76],[60,-80],[33,-76]]]]
var DISTRICTS=[
	{"name":"REACTOR COURT","tint":"7b7a72","pattern":CONCRETE,"at":[-32,-2],"poly":[[-190,-170],[190,-170],[190,170],[-190,170]]},
	{"name":"COOLING TOWERS","tint":"737854","pattern":GRASS,"at":[-52,-56],"poly":[[-190,14],[-91,14],[-93,4],[-88,-10],[-60,-14],[-44,-30],[-34,-46],[-14,-52],[8,-60],[22,-70],[34,-78],[41,-98],[44,-170],[-190,-170]]},
	{"name":"ATOM TOWN","tint":"7b7f4c","pattern":GRASS,"at":[-68,64],"poly":[[-190,29],[-114,25],[-88,28],[-64,24],[-42,17],[-20,30],[-8,44],[-2,60],[-8,72],[4,98],[0,170],[-190,170]]},
	{"name":"SWITCHYARD","tint":"74705f","pattern":YARD,"soft":0.,"at":[92,32],"poly":[[70,8],[92,6],[112,2],[118,14],[120,36],[114,56],[102,66],[84,68],[72,60],[68,42],[73,24]]},
	{"name":"CASK SIDING","tint":"6d6357","pattern":BALLAST,"at":[78,-72],"poly":[[41,-98],[36,-78],[50,-64],[74,-52],[90,-44],[106,-48],[190,-66],[190,-170],[44,-170]]},
	{"name":"PUMP QUAY","tint":"76766e","pattern":CONCRETE,"soft":0.,"at":[62,72],"poly":[[34,20],[68,12],[70,24],[64,42],[72,62],[86,76],[92,98],[96,170],[40,170],[40,30]]},
	{"name":"EVACUATION PLAZA","tint":"767a50","pattern":GRASS,"at":[-128,12],"poly":[[-190,-170],[-118,-170],[-112,-60],[-102,-28],[-98,4],[-100,22],[-104,44],[-108,70],[-128,84],[-190,120]]},
	{"name":"MACHINE GRAVEYARD","tint":"73705f","pattern":YARD,"soft":0.,"at":[142,30],"poly":[[114,0],[190,-14],[190,120],[118,130],[94,100],[86,76],[104,68],[118,56],[124,36],[122,14]]}]
# Poured and paved plots, each inside its own kerb.
const PLOTS=[
	["82817a",SLAB,[[42,-34.6],[78,-34.6],[78,-13],[72,-3],[52,-3],[42,-13]]],
	["6f706a",CONCRETE,[[-139,-12],[-123,-26],[-106,-25],[-98,-14],[-98,2],[-94,18],[-134,20],[-144,8]]],
	["6c6d68",CONCRETE,[[-168,-6],[-153.4,-8],[-153.4,9],[-145,23],[-163,25]]],
	["8d8b82",SLAB,[[-157,-52],[-114,-54],[-109,-38],[-126,-36],[-149,-19],[-159,-34]]],
	["8b8a80",SLAB,[[-140,34],[-113,31],[-112,48],[-115,64],[-131,64],[-140.6,48]]],
	["8f9088",SLAB,[[-79,99.2],[-39,99.2],[-33,108],[-54,119.6],[-74,117]]],
	["7d7b72",CONCRETE,[[-90,57],[-64,57],[-62,71],[-88,72]]],
	["6e6d67",CONCRETE,[[129,9],[151,12],[158,34],[150,50],[136,56],[126,48]]],
	["7a7a73",CONCRETE,[[130,68],[131,78],[119,87],[98,92],[92,82],[106,74],[121,64]]],
	["83827a",CONCRETE,[[50,-127],[66,-122],[88,-130],[108,-126],[112,-110],[70,-111.6],[50,-111.6]]],
	["6a6b66",CONCRETE,[[50,54],[64,56],[70,70],[82,82],[82,104],[56,106],[50,82],[46,68]]]]
var GROUND=[
	{"tint":"85837a","pattern":SLAB,"poly":[[-18,-34],[-6,-38],[6,-34],[10,-22],[7,-8],[-5,-4],[-17,-8],[-22,-20]]},
	{"tint":"62645a","pattern":CONCRETE,"poly":[[-103,-62],[-99,-70],[-92,-73],[-85,-70],[-81,-62],[-85,-54],[-92,-51],[-99,-54]]},
	{"tint":"6d6046","pattern":BALLAST,"soft":3.,"poly":[[-80,-60],[-60,-68],[-44,-70],[-34,-66],[-46,-54],[-66,-46]]},
	{"tint":"6d6046","pattern":BALLAST,"soft":3.,"poly":[[-28,-74],[-8,-76],[4,-84],[14,-98],[26,-94],[20,-78],[0,-72]]},
	{"tint":"676a46","pattern":GRASS,"soft":2.6,"poly":[[-56,-10],[-46,-22],[-34,-24],[-32,-12],[-40,2],[-54,2]]},
	# Oil and dead weeds between the bases.
	{"tint":"5f5c50","pattern":BALLAST,"soft":2.,"poly":[[76,24],[88,22],[92,34],[84,42],[76,38]]},
	{"tint":"5f5c50","pattern":BALLAST,"soft":2.,"poly":[[96,40],[110,38],[114,52],[102,58],[94,50]]},
	# Town: courts, sand, allotments.
	{"tint":"7a6547","pattern":BALLAST,"poly":[[-70,56],[-58,58],[-58,68],[-68,68]]},
	{"tint":"6f583f","pattern":BALLAST,"poly":[[-34,52],[-18,50],[-14,60],[-30,64]]},
	{"tint":"6f583f","pattern":BALLAST,"poly":[[-112,86],[-98,84],[-92,98],[-106,98]]},
	# Quay and waste yard.
	{"tint":"8a7f64","pattern":BALLAST,"poly":[[30,-54],[36,-50],[33,-16],[28.6,-16]]}]
var ENTRIES=[[-165,29.6],[-29.6,136],[45,-129],[170,-6.6],[96.6,128],[166,-61],[-156,-54],[-128,120],[170,54],[-168,6],[116,-124],[-38,-85],[160,92]]
var HOLES=[[-154,16],[-150,-44],[-120,-6],[-126,56],[-150,74],[-100,112],[-58,128],[-40,106],[144,30],[158,62],[146,92],[110,108],[80,-120],[120,-84],[150,-76],[150,-30],[-70,40],[-100,60],[-40,28],[-20,46],[-56,-24],[-92,-62],[-70,-62],[-30,-66],[-10,-52],[24,-44],[44,-46],[46,14],[84,14],[100,26],[84,56],[60,34],[56,66],[76,90],[106,93],[100,-66],[68,-94],[104,-30],[52,-10],[-34,16],[-6,34],[-84,98],[10,-90]]
var POSTS=[[-118,118],[146,-66]]
var EVACS=[[-68,-58],[70,118],[146,-34],[-153,-32]]
var live=[]          # transformers, filled by the parts

# Runs once the ground is painted. The tar goes on outside, but vehicles need
# roads that begin at the outline, so the net keeps only that part.
func turn():
	var land=PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1])))
	for r in ROADS:
		var line=Array(Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1]))))
		for i in 2:
			while line.size()>4 and not Geometry2D.is_point_in_polygon(line[2],land):line.pop_front()
			line.reverse()
		r[3]=line.map(func(p):return [p.x,p.y])
func shapes():return [LAND]+BRIDGES

func height(p):
	if POOL.has_point(p):
		var e=minf(minf(p.x-POOL.position.x,POOL.end.x-p.x),minf(p.y-POOL.position.y,POOL.end.y-p.y))
		return -.8*smoothstep(0.,2.6,e)
	if not PIT.has_point(p):return 0.
	return -.42*(1.-smoothstep(.45,1.,p.distance_to(PIT.get_center())/9.))

func _init():
	# Poured ground ends at the outline, beyond it lies the open country.
	var land=Geometry2D.offset_polygon(PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1]))),1.2)[0]
	for i in [3,4,5,7]:
		var most=[]
		var size=0.
		for part in Geometry2D.intersect_polygons(land,PackedVector2Array(DISTRICTS[i].poly.map(func(q):return Vector2(q[0],q[1])))):
			var area=0.
			for k in part.size():area+=part[k].cross(part[(k+1)%part.size()])
			if absf(area)>size:
				size=absf(area)
				most=Array(part).map(func(q):return [q.x,q.y])
		DISTRICTS[i].poly=most
	for v in PLOTS:GROUND.append({"tint":v[0],"pattern":v[1],"poly":v[2]})
	# Paved walks along the streets of the town and the plaza.
	for r in ROADS:
		if r[0] in ["Atom Row","Town Road","Clinic Road","Pool Road","Plaza Road"]:GROUND.push_front({"tint":"8a887d","pattern":SLAB,"poly":Lots.strip(Area.smooth(Kit.pts(r[3])),r[2]+2.4)})

# ---- buildings -------------------------------------------------------------
var CORE=[[-34.8,-13,90,"CONTROL",38,38,1],[-13,24.6,180,"PUMPS",22,22,0],[62,-8.4,0,"SWITCHGEAR",18,31,0]]
var LOT=[-52,0,0]
var SLOTS=[
	{"take":8,"yard":true,"ids":[0,1,7,3,10,0,5,28],"at":[[-107,56,88,0],[-104.4,77,62,0],[-66,94.6,180,0],[-49,94.4,186,0],[-80.4,65.4,-84,0],[-69.6,73.6,2,0],[-54.6,73,0,0],[-15,66.6,4,0],[-28,87.4,158,0]]},
	{"take":2,"ids":[23,15,18],"at":[[-32.6,-36.4,60,0],[21.6,-54,186,0],[-71,6.4,2,0]]},
	{"take":1,"ids":[18,23],"at":[[103,-15,0,0]]},
	{"take":1,"ids":[20,21,16],"at":[[71.6,86,96,0]]},
	{"take":2,"ids":[16,33,15],"at":[[79,-59,-16,0],[59,-65.6,-14,0]]},
	{"take":3,"yard":true,"ids":[1,0,3,6,10],"at":[[-104,104,60,0],[-92,121,120,0],[-40,130,184,0],[-100,88,-60,0]]},
	{"take":2,"ids":[6,28,10],"at":[[-122,38.6,180,0],[-148,76,150,0]]},
	{"take":3,"ids":[31,16,17,2],"at":[[150,72,-90,0],[112,104,20,0],[152,-20,0,0]]},
	{"take":1,"ids":[34,36],"at":[[148,-78,-60,0]]}]
var HALLS=[[60,-25,0,17.,7.4],[96,-80,-20,8.,4.6],[56,72,4,6.6,5.,"plant",["store","",""]],
	[-134,-45,0,14.,5.6,"office",["office","office","mess","office"]],[-124,51,0,9.,5.4,"hospital",["ward","lab","ward"]],[112,80,-24,8.6,5.,"plant",["store","","store"]]]
var MARK=[-6,-21,0]

# ---- places of the game ----------------------------------------------------
var CRATES=[[-52,48],[-74,28]]
var SITES=[[-128,20],[-146,40],[-150,-6],[-70,120],[126,24],[160,30],[132,74],[100,-104],[130,-66],[-112,-30],[-104,24],[-60,28],[-20,74],[-90,-8],[-50,-50],[4,-68],[48,-56],[92,-34],[78,4],[70,34],[84,72],[8,8],[-94,56],[-66,84],[90,90],[-32,10],[50,2],[110,-46]]
var PLACES=[[-128,-8],[-43.4,109.6],[143,34.6],[80,-117],[-150,-46],[-124,58],[140,-66],[110,112],[-140,84],[-92,-60],[2,-90],[40,-86],[112,78],[88,40],[60,-25],[-6,48],[-100,86],[50,60],[-60,-32],[-40,40],[110,-68],[70,-36]]
var BLOCKS=[[-146,-10],[-144,46],[-66,123],[124,30],[159,14],[112,-103],[-56,48],[-46,-53],[50,-55],[67,46],[-96,54],[-16,-38]]
var SHUT=[[-164,30],[-30,135],[45,-127],[168,-6.4],[96.4,127],[163,-60]]

# Transformers: x, y, degrees. The first six stand in the yard, always beside a pool.
const UNITS=[[82,19,0],[101,21,0],[81,33,0],[103,35,0],[83,49,0],[101,49,0],[33,12,-90],[-18.6,-45,0],[-27,26,0],[43,-51,0]]
const POOLS=[[84.6,22.6],[89,20.6],[98,25],[84,36.6],[88.6,38],[99.6,38],[86,52.6],[97.6,51.6],[93,53.4],[35.4,8.6],[38.6,11.6],[-15,-46.6],[-23.6,28],[46,-48.6],[-92,-59.6],[-88.6,-57],[-.6,-10]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Reactor court: fire engines that came first, lead, hoses, decontamination.
	["fleet",-14,10.6,84,0],["fleet",6,-6.6,20,0],["fleet",-29,-27,96,2],["hazmat",8,-24,0],["hazmat",-20.6,-31,0],["hesco",-3,3,0,3],["bags",14,-22,80],["cooler",-44,-14,0],["cooler",-44,-21,0],["cryo",-20,-3,0],["cryo",16.4,-34,0],["pipes",-36,-46,-30],["pipes",4,-50,10],["genset",-29,-3.6,90],["flood",9.6,-37,200],["flood",-21,-37,140],["tent",7,16,0,"c3ae86"],["bed",11,14,0],["bodies",13,17,0],["fence",-28,-19,90],["cone",4,-9,0],["cone",-1,-7.6,0],["barrier",-12,3,10],["mast",16,-46,0,9.],["crates",-38,-6,0],["valve",16.8,-26,0],["valve",17,-6,0],["sign",-24,13.6,0,"KEEP OUT"],
	# Tower meadow: pipes laid for a fourth tower, a survey camp.
	["pipes",-70,-24,30],["pipes",-60,-30,28],["pipes",-24,-54,8],["spool",-66,-52,0],["spool",-64,-54.4,30],["valve",-52,-66,0],["valve",-20,-70,0],["tent",-80,-44,20,"7f8a62"],["genset",-77,-48,0],["hazmat",-84,-48,0],["dish",-100,-30,30],["car",-98,-16,80,"b8a27a"],["fleet",-104,-46,10,4],["heap",-104,-78,0,"776d60",1.8],["heap",-84,-84,0,"776d60",1.6],["scrap",-78,-74,0],["container",-8,-73,6,"6b6a4c"],["crates",14,-78,0],["coils",22,-84,0],["truck",10,-94,60],["bodies",-88,-38,40],["flood",-74,-70,40],["snag",-52,-28,0,1],["snag",-46,-40,0,1],["snag",-104,-8,0,1],
	# Turbine hall apron.
	["coils",46,-13,0],["spool",50,-14,0],["crates",74,-13,0],["pallets",78,-15,10],["cooler",84,-30,0],["cooler",84,-22.6,0],["truck",48,-43,-14],["pipes",66,-43,-16],["tank",82,-9,6],["dumpster",44,-38,90],["bin",70,-3,0],["car",41,-24,92,"5b6f74"],
	# Switchyard: spares, a burnt repair truck, warning boards.
	["fleet",76,53,80,3],["spool",112,30,0],["spool",109.6,31.6,40],["coils",113,44,90],["cable",92,26,0],["cable",90,46,40],["genset",108,24,0],["hulk",92.4,62,10],["scrap",78,60,0],["fence",76,16,90],["cone",79,24,0],["cone",105,30,0],["cone",80,53,0],["bodies",91,57,30],["crates",112,12,0],["hazmat",86,63,0],
	# Cask siding.
	["ties",58,-101,0],["ties",61,-102,10],["ties",100,-90,60],["hazmat",80,-80,0],["crates",70,-74,0],["pallets",66,-76,0],["container",86,-70,60,"5b6f74"],["container",108,-60,80,"7a4636"],["fleet",50,-73,-14,4],["flood",60,-86.6,180],["barrier",96,-47,80],["booth",98,-51,180],["genset",50,-82,0],["bodies",74,-81,0],["buffer",45,-88,176],["scrap",104,-98,0],
	# Pump quay and the waste yard behind it.
	["tank",52,44,90],["tank",48.6,40,90],["pipes",54,24,-10],["valve",50,30,0],["valve",54,32,0],["cryo",60,16,0],["boat",50,90,70,"5b6b52"],["crates",64,62,0],["hazmat",76,78,0],["hazmat",79,80.6,40],["hazmat",98,74,0],["hazmat",112,90,20],["hazmat",106,94,0],["genset",72,70,0],["car",60,100,30,"8a8a80"],["trap",54,16,0],
	# Plaza: cases in rows where the buses were to stop.
	["bag",-157,1.7,0],["bag",-159.6,1.8,20],["bag",-157,7.1,0],["bag",-160,7,40],["bag",-150.6,16,0],["bag",-149,18,30],["bodies",-153,20,0],["bench",-119,21.6,180],["bench",-125,21.6,180],["wheelchair",-153,12,60],["cone",-146,20,0],["cone",-148,22,0],["flood",-164,-6,60],["genset",-150,-48,0],["planter",-141,-35,0],["planter",-127,-35.6,0],["booth",-106,18,0],["bin",-112,-36,0],["bed",-118,60,0],["bed",-120.6,60.4,8],["cryo",-134,56,0],["bench",-136,40,90],["mailbox",-104,46,0],
	# The pool: cots in the deep end, lifeguard chair, lockers.
	["bench",-75,103,90],["bench",-75,108,90],["bags",-41,106,90],["flood",-73,99.4,60],["flood",-42,113,220],["cryo",-52,117,0],["genset",-46,116.6,0],["crates",-66,117,0],["tent",-70,132,0,"c3ae86"],
	# Graveyard: what the liquidators left standing.
	["scrap",141,38,0],["scrap",133,20,40],["tyres",147,46,0],["hazmat",128,44,0],["hazmat",129,46,30],["flood",152,14,220],["crates",136,52,0],["container",118,96,60,"b1833c"],["container",106,90,-24,"b1833c"],["tank",126,82,-30],["pipes",128,72,60],["hazmat",120,72,0],["hazmat",122,70,0],
	# Dry store.
	["crates",106,-116,0],["flood",50,-114,60],["flood",110,-112,240],["genset",56,-110,0],["cone",74,-114,0],["cone",80,-113.6,0],["ties",66,-103,0],["container",124,-72,70,"5b6f74"],["container",120,-66,70,"7a4636"],["spool",140,-60,0],["pallets",112,-94,0],["hazmat",116,-92,0],["heap",150,-84,0,"5b5044",1.6],
	# Atom Town: washing on the line, a stopped bus, sandbagged entrances.
	["swing",-84,62,0],["sandpit",-64,63,10],["bench",-69,60,90],["bench",-58,65.6,180],["bikes",-73,56.6,0],["planter",-86,58,0],["planter",-70,54.6,0],["laundry",-90,60,80],["laundry",-46,46,20],["laundry",-60,89,0],["laundry",-98,68.6,60],["crops",-30,56,0,[3.4,1.8]],["crops",-24,57.6,8,[4.4,1.8]],["crops",-26,53.4,8,[3.4,1.8]],["crops",-104,90,20,[4.4,1.8]],["shed",-20,54,0],["shed",-107,86,30],["car",-70,32,95,"8f3f30"],["car",-76,75,130,"5b6f74"],["car",-44,71,140,"b8a27a"],["car",-88,42,100,"6b7052"],["fleet",-48,60,50,2],["truck",-100,31.4,8],["bin",-73,43,0],["bin",-34,43,0],["mailbox",-72,55,0],["kennel",-111,66,90],["bag",-60,50,0],["bag",-64,51,30],["bodies",-90,34,0],["dumpster",-86,47,90],["tent",-24,34,10,"a5603f"],["hesco",-54,33,80,3],["graves",-40,96,0],["trough",-44,100,0],["bikes",-18,60,90],["booth",-46,88,180]]
var EITHER=[
	[[["hesco",-8,14,0,4],["bags",-2,13,0]],[["car",-6,14,80,"5b6f74"],["bag",-3,13,0]]],
	[[["container",-60,-10,30,"5b6f74"]],[["scrap",-60,-10,0],["spool",-57,-12,0]]],
	[[["fleet",50,8.6,84,1]],[["hulk",50,9,80],["cone",53,9.6,0]]],
	[[["crates",20,-72,0],["bags",24,-70,20]],[["tent",22,-71,10,"7f8a62"]]],
	[[["container",60,46,80,"8c4a33"]],[["pallets",60,46,0],["crates",60,49,0]]],
	[[["laundry",-80,60,0]],[["bed",-79,60,20],["bodies",-76,61,0]]]]
var STACKS=[[112,20,1,1,80]]
var OPEN=[[-120,-9.6,4.],[-58,107,4.],[142,30,3.],[-134,-34,4.],[82,-109,4.],[146,-34,5.],[-150,60,5.],[0,0,5.],[-62,57,6.],[-50,-58,6.],[92,32,5.],[60,-25,3.],[78,-72,5.],[62,58,5.],[-6,40,4.]]
const FILL=[
	[["crates"],["valve"],["spool"],["pallets"],["hazmat"],["barrier"],["coils"],["cone"],["bags"],["scrap"]],
	[["reeds","bush"],["snag"],["reeds",[1.6,.8]],["boulder"],["pine",3.4],["reeds","bush"],["stump"],["scrap"],["reeds","bush"],["pine",4.4],["spool"]],
	[["oak"],["hedge",4.4],["bench"],["reeds","bush"],["oak"],["planter"],["laundry"],["pine",4.4],["bag"],["bikes"],["reeds","bush"]],
	[["spool"],["reeds","bush"],["coils"],["cone"],["reeds",[1.6,.8]],["barrier"],["crates"]],
	[["ties"],["hazmat"],["crates"],["heap","4b443c",1.4],["pallets"],["container","6a5a45"],["reeds","bush"],["scrap"],["spool"]],
	[["hazmat"],["crates"],["pipes"],["tank"],["pallets"],["container","b1833c"],["valve"],["bags"],["scrap"]],
	[["reeds","bush"],["hedge",4.4],["bag"],["bench"],["planter"],["reeds",[1.6,.8]],["oak"],["cone"]],
	[["scrap"],["tyres"],["cone"],["barrier"],["reeds","bush"],["hazmat"]]]
var FENCES=[
	
	["wire",4.9,[[-40,20],[-30,34],[-14,42]],[[14,5]]],["wire",4.9,[[-44,-34],[-34,-48]],[]],["wire",4.9,[[40,-70],[54,-71]],[[4,5]]],
	["picket",2.9,[[-68,68],[-58,69]],[[4,3]]],["hedge",4.4,[[-92,51],[-89,60]],[]],["hedge",4.4,[[-52,66],[-46,72]],[]],["picket",2.9,[[-34,66],[-22,68]],[[5,3]]],["picket",2.9,[[-111,81],[-102,82]],[]]]
var DRUMS=[[132,49],[133,49.8],[110,-120],[-104,-20],[-160,20],[14.4,-37],[15.4,-37.6],[-21.6,-7],[-36,-20],[-62,-50],[8,-54],[46,-34],[75,-39],[86,-14],[79.4,27],[106,41],[90,49],[106,55],[74,-77],[63,-73],[104,-55],[53,38],[66,66],[74,94],[107,70],[-42,34],[-98,38],[-80,-20],[34,-66]]
var OAKS=[[-146,-28],[-156,40],[-152,82],[-120,92],[-128,104],[-98,130],[-70,132],[-88,90],[-104,-44],[-150,66],[-108,16],[-104,40],[-112,46],[-88,76],[-62,68],[-48,78],[-74,98],[-58,100],[-40,90],[-22,96],[-24,64],[-12,54],[-46,30],[-82,36],[-110,28],[-100,100],[-32,34],[-70,46],[-56,96]]
var LAMPS=[[-150,28],[-126,24],[-151,-2],[-138,-22],[-112,-32],[-142,58],[-122,72],[-84,96],[-80,116],[-54,121],[-34,118],[-20,100],[128,6],[126,46],[158,24],[156,50],[136,72],[114,94],[94,108],[86,-96],[60,-106],[108,-103],[130,-80],[128,-6],[150,-10],[-104,28],[-78,28],[-52,20],[-30,14],[-6,11],[12,9],[36,8],[56,9],[80,8],[104,4],[-65,36],[-48,52],[-28,68],[-14,88],[-98,56],[-84,72],[-64,86],[-29,-16],[-20,-36],[6,-42],[16,-20],[-96,-2],[-84,-28],[-50,-46],[-26,-58],[24,-68],[40,-46],[56,-49],[90,-32],[74,30],[70,52],[88,84],[62,-77],[4,30],[6,44]]
# Tracks of the cask siding, then what stands on them: line, metres, kind.
var TRACKS=[[[48,-88],[66,-90],[88,-85],[108,-73],[122,-63]],[[56,-96.6],[74,-98],[94,-94],[112,-84]]]
const WAGONS=[[0,14,3],[0,25,4],[0,52,1],[1,12,3],[1,38,0]]

func village(p):return p.x<0. and p.x>-136. and p.y>24.
func beyond(_p):return "pines"

# Rows on the graveyard of machines, then the buses of the plaza.
const RELICS=[[132,15,0,"army",3],[136.4,15.6,0,"army",1],[140.8,16.2,0,"box",3],[145.4,17,0,"army",3],[149.6,18,0,"garbage",3],[131,27.4,0,"apc",3],[135.4,27.6,0,"apc",1],[149,28.6,0,"mixer",3],[153.4,29,0,"army",1],[131.4,38.6,0,"bus",3],[136,40,0,"box",1],[148,40.4,0,"apc",3],[152.4,39.6,0,"army",3],
	[-159.6,-1,90,"bus",1],[-159.6,4.4,90,"bus",3],[-159.6,9.8,88,"bus",1],[-159.2,15.2,90,"bus",0]]
const CASKS=[[56,-121],[61,-120.4],[66,-119.4],[71,-120],[76,-121],[81,-122.4],[86,-123.6],[91,-123.4],[96,-122.4],[58,-115.4],[63,-115],[91,-117.6],[96,-117],[101,-116.6]]
const RING=[[75,12],[108,8.6],[113,30],[108,56],[98,63],[76,64],[71.6,44],[76.6,26]]
func grounds(b):
	for v in PLOTS:Kit.rim(b,v[2])
	# Plaza: main gate, car park, the stands of the buses, offices, clinic.
	M.palisade(b,[[-164.4,22],[-168.6,2],[-161.4,-17],[-160.4,-36],[-156,-54],[-114,-55]],[[12,5],[34,5],[52,6],[84,6]])
	M.booth(b,Vector2(-155.6,22.6),0.,4.,.9,"MAIN GATE")
	M.jersey(b,[[-158,35.6],[-148,34]])
	M.parking(b,Vector2(-120,11),0.,8,.6)
	M.parking(b,Vector2(-120,-2),PI,8,.5)
	M.parking(b,Vector2(-118,-17.6),0.,6,.6)
	for v in [[-133,4.6,PI*.5],[-106,4.6,PI*.5],[-134,-6,0.]]:M.arrow(b,Vector2(v[0],v[1]),v[2])
	M.island(b,Vector2(-120,4.5),0.,Vector2(3.4,.7),1)
	M.tactile(b,Vector2(-154,-3),Vector2(-154,8))
	for k in 5:Kit.paint(b,Vector2(-165,-3.7+k*5.4),Vector2(-154.8,-3.7+k*5.4),.16,Kit.YELLOW)
	M.zebra(b,Vector2(-134,-23.6),2.21,5.6,3.)
	M.pylon(b,Vector2(-116,-41),0.,"REACTOR ZERO","office")
	M.brick(b,[[-140.6,48],[-140,34],[-113,31],[-112,48]],[[32,6],[50,5]])
	M.hatch(b,Vector2(-124,60),0.,Vector2(4.,1.3),"a33a2d")
	M.pylon(b,Vector2(-112,59),0.,"CLINIC","hospital",4.6)
	# Town: the pool and the court between the blocks.
	Parts.pool(b,POOL)
	M.brick(b,[[-39,99.2],[-79,99.2],[-74,117],[-54,119.6],[-33,108]],[[18,6],[52,5],[72,5],[90,5]])
	Kit.paint(b,Vector2(-88,58.4),Vector2(-66,58.4),.14)
	M.parking(b,Vector2(-77,67.6),PI,6,.5)
	# Reactor court.
	for a in 9:
		var q=CORE_AT+Vector2.from_angle(a*.7+.25)*16.4
		if b.area.road_gap(q)>1.:M.jersey(b,[q-Vector2.from_angle(a*.7+.25+PI*.5)*3.,q+Vector2.from_angle(a*.7+.25+PI*.5)*3.])
	M.tunnel(b,Vector2(-43,-2),PI*.5,9.,4.)
	for x in [119,126,133]:M.tunnel(b,Vector2(x,-25),0.,10.,4.2)
	M.hatch(b,Vector2(126,-17.6),0.,Vector2(9.,1.),Kit.YELLOW)
	M.words(b,Vector2(126,-32.6),0.,"DECON",Kit.YELLOW)
	M.drain(b,Vector2(-16,-3.4),Vector2(8,-3.4))
	M.hatch(b,Vector2(-14,1.6),0.,Vector2(4.,.8),Kit.YELLOW)
	for v in [[-30,2],[36,16],[-44,8],[34,-20]]:M.manhole(b,Vector2(v[0],v[1]))
	# Turbine hall, switchyard, quay.
	M.hatch(b,Vector2(60,-14.6),0.,Vector2(9.,.9),Kit.YELLOW)
	M.chain(b,RING+[RING[0]],[[17,6],[60,6],[98,6],[132,6]])
	for v in [[92,10.2,.1],[72.6,49,-1.4]]:M.slide(b,Vector2(v[0],v[1]),v[2],5.)
	for v in [[92,26.6],[92,56]]:M.words(b,Vector2(v[0],v[1]),0.,"HIGH VOLTAGE",Kit.YELLOW,1.)
	M.bollards(b,Vector2(47.6,54),Vector2(43,64))
	M.palisade(b,[[50,54],[64,56],[70,70],[82,82],[82,104]],[[6,5],[24,6],[52,6]])
	M.hatch(b,Vector2(60,84),0.,Vector2(4,2.4),Kit.YELLOW)
	M.parking(b,Vector2(68,98),0.,4,.4,3.4,6.4)
	# Dry store: the ranks, one of them split open.
	for i in CASKS.size():Parts.dry(b,Vector2(CASKS[i][0],CASKS[i][1]),i==4)
	for k in 3:Kit.paint(b,Vector2(54,-112.8-k*4.4),Vector2(104,-112.8-k*4.4),.14,Kit.YELLOW)
	M.chain(b,[[50,-111.6],[50,-127],[66,-122],[88,-130],[108,-126],[112,-110]],[[8,4],[36,6],[70,5]])
	# Graveyard.
	for v in RELICS:Kit.vehicle(b,v,"b88a3a" if v[0]>0 else "c9c3ae")
	Kit.heli(b,Vector2(142,28),.5,true)
	M.chain(b,[[129,9],[151,12],[158,34],[150,50],[136,56],[126,48],[129,9]],[[12,6],[36,6],[60,6],[84,5]],true,.3)
	M.tunnel(b,Vector2(127,66),-.5,8.,4.6)
	M.words(b,Vector2(142,21.6),0.,"DO NOT TOUCH",Kit.YELLOW,1.2)
	for v in [[122,62],[126,76],[108,86]]:Kit.stains(b,Vector2(v[0],v[1]),v[0])
	Kit.plots(b,func(p):
		var name=b.area.district(p).name
		if name=="ATOM TOWN":return ["8b8a80",["rail","pale","rail"][int(absf(p.x))%3]]
		if name in ["COOLING TOWERS","CASK SIDING","EVACUATION PLAZA","MACHINE GRAVEYARD"]:return ["82827b",""]
		return null)

func furnish(b):
	live=[]
	Pine.plant(b)
	Parts.containment(b,CORE_AT,11.6,[PI*.42,PI*.98,-PI*.36,.06])
	b.keep(CORE_AT,Vector2(11.,11.))
	for v in TOWERS:Parts.cooler(b,Vector2(v[0],v[1]),v[2],v[3],v[0],1. if v[0]<-40 else 0.)
	Parts.stump(b,Vector2(-92,-62),11.4,[.5,PI*.62,-PI*.12,PI*1.16])
	b.keep(Vector2(-92,-62),Vector2(8.6,8.6))
	Parts.turbines(b,Vector2(60,-25),0.,Vector2(17,7.4))
	Parts.deck(b,Vector2(18.2,4.2),Vector2(29.,3.6),10.8)
	Parts.catwalk(b,Vector2(10,51),Vector2(47,51),3.)
	Parts.sluice(b,Vector2(23.8,-13.6),6.8)
	Parts.rack(b,Vector2(5,-29),Vector2(43,-29))
	Parts.rack(b,Vector2(-9,-34),Vector2(-15,-74))
	for v in UNITS:Parts.transformer(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	for v in [[92,17],[92,31],[92,45]]:
		var next=null if v[1]==45 else Vector2(v[0],v[1]+14)
		Parts.portal(b,Vector2(v[0],v[1]),0.,12.,next)
	for v in [[92,23,0,4],[92,38,0,5],[108,40,90,3],[78.6,41,90,2]]:Parts.bars(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3])
	Parts.fallen(b,Vector2(58,22),.42,14.)
	Parts.flats(b,Vector2(-78,49),0.,15.6)
	Parts.flats(b,Vector2(-38,37.6),.12,13.)
	for v in TRACKS:P.track(b,v)
	P.platform(b,Vector2(70,-83.4),17.5)
	var lines=TRACKS.map(func(v):return Area.Lane.new(Area.smooth(v.map(func(q):return Vector2(q[0],q[1])))))
	for w in WAGONS:
		if w[2]>2:Parts.cask(b,lines[w[0]].at(w[1]),lines[w[0]].yaw(w[1]),w[2]==4)
		else:P.wagon(b,lines[w[0]].at(w[1]),lines[w[0]].yaw(w[1]),w[2])
	for v in HALLS.slice(1):
		if v.size()>5:M.block(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[6].size(),v[5],Kit.fitter(v[6]))
		else:P.hall(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	grounds(b)
	for v in SHUT:Parts.gate(b,Vector2(v[0],v[1]))
	for v in DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in [[24,38],[33,72],[26,94]]:P.adrift(b,Vector2(v[0],v[1]),int(v[0]))
	Pine.markers(b)
	for v in POOLS:b.keep(Vector2(v[0],v[1]),Vector2(1.2,1.2))
	var yard=preload("res://area_reactor_yard.gd").new()
	yard.arena=b.arena
	yard.units=live
	yard.pools=POOLS.map(func(v):return Vector2(v[0],v[1]))
	b.arena.add_child(yard)

func edge(b):Parts.edge(b)
