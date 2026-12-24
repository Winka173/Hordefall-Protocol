extends RefCounted
# Reactor Zero. The containment stands open in the middle, two cooling towers
# watch from the north and a third has come down. A cooling basin cuts in from the
# south and runs as a canal between the reactor and the turbine hall. East of it
# hums the switchyard, north-east lies the cask siding, and in the south-west the
# workers' town with its panel blocks.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://area.gd")
const Parts=preload("res://area_reactor_parts.gd")
const Pine=preload("res://area_pine_parts.gd")
const P=preload("res://area_parts.gd")
const TURN=0.
const PIT=Rect2(-101,-71,18,18)      # basin of the fallen tower
const CORE_AT=Vector2(-6,-21)
var START=[-62,57]
const BAY=[[48,100],[46,82],[40,64],[46,48],[44,32],[35,21],[27.4,17],[26.6,2],[27,-13],[20.6,-13],[20,2],[19.6,17],[13,22],[9,32],[14,48],[8,64],[13,82],[4,98]]
var LAND=[[-14,108],[-34,101],[-52,111],[-74,104],[-94,109],[-110,96],[-116,76],[-120,56],[-114,36],[-122,16],[-112,-4],[-119,-24],[-109,-44],[-114,-64],[-109,-84],[-95,-96],[-80,-90],[-74,-79],[-60,-73],[-46,-77],[-41,-90],[-33,-88],[-26,-80],[-15,-77],[-4,-82],[1,-96],[16,-108],[36,-101],[54,-108],[76,-104],[94,-109],[111,-93],[106,-73],[119,-53],[112,-30],[123,-12],[115,6],[109,20],[117,36],[123,53],[114,69],[120,87],[101,103],[82,98],[66,107]]+BAY
var BRIDGES=[[[17.6,-1.8],[29.6,-2.8],[29.6,9.],[17.6,10.]],[[9.6,49.4],[47.4,49.4],[47.4,52.6],[9.6,52.6]]]
var WATER=[BAY+[[8,122],[-4,150],[2,190],[66,190],[50,150],[56,122]]]
# The two that still stand: x, y, radius, height.
const TOWERS=[[-59,-91,15.,24.],[-15,-97,16.4,27.]]
var ROADS=[
	["Plant Road",TAR,4.2,[[-162,30],[-138,26],[-114,22],[-88,24],[-64,20],[-42,12],[-20,8],[0,6],[23.6,3.8],[44,3],[66,6],[90,3],[112,-2],[136,-4],[162,-6]]],
	["Town Road",TAR,3.4,[[-64,20],[-60,38],[-52,56],[-36,70],[-16,78],[-8,92],[-10,108],[-6,130],[-4,162]]],
	["Tower Road",TAR,3.2,[[-88,24],[-93,4],[-89,-18],[-76,-32],[-58,-42],[-40,-58],[-16,-64],[10,-69],[33,-76],[40,-98],[44,-126],[46,-162]]],
	["Turbine Road",TAR,3.2,[[10,-69],[36,-59],[62,-52],[84,-42],[94,-22],[90,3]]],
	["Grid Road",TAR,3.4,[[66,6],[70,24],[66,42],[72,60],[86,74],[92,98],[96,126],[100,162]]],
	["East Gate",TAR,3.,[[84,-42],[104,-44],[128,-52],[162,-60]]],
	["Atom Row",TAR,2.9,[[-88,24],[-97,44],[-93,66],[-76,82],[-54,83],[-36,70]]],
	["Reactor Ring",PAVE,2.6,[[-20,8],[-25,-6],[-25,-26],[-15,-39],[2,-40],[11.6,-30],[13.4,-14],[9,-1],[0,6]]],
	["Quay Walk",PAVE,2.2,[[0,6],[2,24],[4,40],[2,58],[-4,70],[-16,78]]],
	["Outfall Walk",PAVE,1.6,[[3,51],[28,51],[54,50],[66,42]]],
	["Turbine Walk",PAVE,2.2,[[44,3],[37,-12],[36,-34],[36,-59]]],
	["Vent Track",SOIL,1.7,[[-25,-26],[-42,-30],[-58,-42]]],
	["Siding Track",SOIL,1.8,[[84,-42],[92,-60],[84,-76],[60,-80],[33,-76]]]]
var DISTRICTS=[
	{"name":"REACTOR COURT","tint":"7d7c73","pattern":CONCRETE,"at":[-32,-2],"poly":[[-160,-150],[160,-150],[160,150],[-160,150]]},
	{"name":"COOLING TOWERS","tint":"767a5c","pattern":GRASS,"at":[-52,-56],"poly":[[-160,14],[-91,14],[-93,4],[-88,-10],[-60,-14],[-44,-30],[-34,-46],[-14,-52],[8,-60],[22,-70],[34,-78],[41,-98],[44,-150],[-160,-150]]},
	{"name":"ATOM TOWN","tint":"7f824f","pattern":GRASS,"at":[-68,64],"poly":[[-160,29],[-114,25],[-88,28],[-64,24],[-42,17],[-20,30],[-8,44],[-2,60],[-8,72],[4,98],[0,150],[-160,150]]},
	{"name":"TURBINE HALL","tint":"77756b","pattern":SLAB,"at":[60,-25],"poly":[[28,-14],[34,-60],[62,-54],[86,-44],[96,-22],[92,0],[66,2],[44,-1],[28,0]]},
	{"name":"SWITCHYARD","tint":"74705f","pattern":YARD,"at":[92,32],"poly":[[70,8],[92,6],[112,2],[160,0],[160,68],[76,68],[72,60],[68,42],[73,24]]},
	{"name":"CASK SIDING","tint":"6d6357","pattern":BALLAST,"at":[78,-72],"poly":[[41,-98],[36,-78],[50,-64],[74,-52],[90,-44],[106,-48],[160,-60],[160,-150],[44,-150]]},
	{"name":"PUMP QUAY","tint":"7a7a72","pattern":CONCRETE,"at":[62,72],"poly":[[34,20],[68,12],[70,24],[64,42],[72,62],[86,76],[92,98],[96,150],[40,150],[40,30]]}]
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
	{"tint":"85806f","pattern":SLAB,"poly":[[-90,55],[-66,55],[-64,60],[-68,68],[-86,66]]},
	{"tint":"7a6547","pattern":BALLAST,"poly":[[-70,56],[-58,58],[-58,68],[-68,68]]},
	{"tint":"6f583f","pattern":BALLAST,"poly":[[-34,52],[-18,50],[-14,60],[-30,64]]},
	{"tint":"6f583f","pattern":BALLAST,"poly":[[-112,86],[-98,84],[-92,98],[-106,98]]},
	# Quay and waste yard.
	{"tint":"66665f","pattern":CONCRETE,"poly":[[50,54],[64,56],[70,70],[82,82],[82,96],[52,98],[50,82],[46,68]]},
	{"tint":"6a5d48","pattern":BALLAST,"soft":2.4,"poly":[[96,74],[112,72],[116,86],[102,98],[95,90]]},
	{"tint":"8a7f64","pattern":BALLAST,"poly":[[30,-54],[36,-50],[33,-16],[28.6,-16]]}]
var ENTRIES=[[-117,22.6],[-10,104],[39.6,-98],[113,-3],[93,99],[117,-49.6],[-110,-60],[-114,84],[119,50],[-108,0],[100,-101],[-38,-85]]
var HOLES=[[-70,40],[-100,60],[-40,28],[-20,46],[-56,-24],[-92,-62],[-70,-62],[-30,-66],[-10,-52],[24,-44],[44,-46],[46,14],[84,14],[100,26],[84,56],[60,34],[56,66],[76,90],[108,82],[100,-66],[68,-94],[104,-30],[52,-10],[-34,16],[-6,34],[-84,98],[10,-90]]
var POSTS=[[-99,92],[99,-98]]
var EVACS=[[-68,-58],[60,90],[106,-86]]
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
	if not PIT.has_point(p):return 0.
	return -.42*(1.-smoothstep(.45,1.,p.distance_to(PIT.get_center())/9.))

# ---- buildings -------------------------------------------------------------
var CORE=[[-34.8,-13,90,"CONTROL",38,38,1],[-13,24.6,180,"PUMPS",22,22,0],[62,-8.4,0,"SWITCHGEAR",18,31,0]]
var LOT=[-52,0,0]
var SLOTS=[
	{"take":8,"yard":true,"ids":[0,1,7,3,10,0,5,28],"at":[[-107,56,88,0],[-104.4,77,62,0],[-83,93,172,0],[-66,94.6,180,0],[-49,94.4,186,0],[-80.4,65.4,-84,0],[-69.6,73.6,2,0],[-54.6,73,0,0],[-15,66.6,4,0],[-28,87.4,158,0]]},
	{"take":2,"ids":[23,15,18],"at":[[-32.6,-36.4,60,0],[21.6,-54,186,0],[-71,6.4,2,0]]},
	{"take":2,"ids":[18,23,27],"at":[[103,-15,0,0],[109,59,-90,0]]},
	{"take":2,"ids":[20,21,16],"at":[[102,82,-100,0],[71.6,86,96,0]]},
	{"take":2,"ids":[16,33,15],"at":[[79,-59,-16,0],[59,-65.6,-14,0]]}]
var HALLS=[[60,-25,0,17.,7.4],[56,72,4,6.6,5.],[96,-80,-20,8.,4.6]]
var MARK=[-6,-21,0]

# ---- places of the game ----------------------------------------------------
var CRATES=[[-52,48],[-74,28]]
var SITES=[[-104,24],[-60,28],[-20,74],[-90,-8],[-50,-50],[4,-68],[48,-56],[92,-34],[78,4],[70,34],[84,72],[8,8],[-94,56],[-66,84],[90,90],[-32,10],[50,2],[110,-46]]
var PLACES=[[-92,-60],[2,-90],[40,-86],[112,78],[88,40],[60,-25],[-6,48],[-100,86],[50,60],[-60,-32],[-40,40],[110,-68],[70,-36]]
var BLOCKS=[[-56,48],[-46,-53],[50,-55],[67,46],[-96,54],[-16,-38]]
var SHUT=[[-116,22.4],[-9,104],[40,-97],[114,-2.4],[92.4,99],[114,-46.8]]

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
	["tank",52,44,90],["tank",48.6,40,90],["pipes",54,24,-10],["valve",50,30,0],["valve",54,32,0],["cryo",60,16,0],["boat",50,90,70,"5b6b52"],["crates",64,62,0],["hazmat",76,78,0],["hazmat",79,80.6,40],["hazmat",98,74,0],["hazmat",112,90,20],["hazmat",106,94,0],["container",108,74,20,"b1833c"],["container",102,96,80,"b1833c"],["heap",112,64,0,"5b5044",1.6],["fence",96,80,80],["genset",72,70,0],["car",60,100,30,"8a8a80"],["trap",54,16,0],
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
var OPEN=[[0,0,5.],[-62,57,6.],[-50,-58,6.],[92,32,5.],[60,-25,3.],[78,-72,5.],[62,58,5.],[-6,40,4.]]
const FILL=[
	[["crates"],["valve"],["spool"],["pallets"],["hazmat"],["barrier"],["coils"],["cone"],["bags"],["scrap"]],
	[["reeds","bush"],["snag"],["reeds",[1.6,.8]],["boulder"],["pine",3.4],["reeds","bush"],["stump"],["scrap"],["reeds","bush"],["pine",4.4],["spool"]],
	[["oak"],["hedge",4.4],["bench"],["reeds","bush"],["oak"],["planter"],["laundry"],["pine",4.4],["bag"],["bikes"],["reeds","bush"]],
	[["coils"],["spool"],["pallets"],["crates"],["tank"],["barrier"],["scrap"],["valve"]],
	[["spool"],["reeds","bush"],["coils"],["cone"],["reeds",[1.6,.8]],["barrier"],["crates"]],
	[["ties"],["hazmat"],["crates"],["heap","4b443c",1.4],["pallets"],["container","6a5a45"],["reeds","bush"],["scrap"],["spool"]],
	[["hazmat"],["crates"],["pipes"],["tank"],["pallets"],["container","b1833c"],["valve"],["bags"],["scrap"]]]
var FENCES=[
	["wire",4.9,[[75,12],[96,10],[110,9]],[[9,5]]],["wire",4.9,[[76,64],[96,66]],[[7,5]]],["wire",4.9,[[70.6,44],[74.6,56]],[]],
	["wire",4.9,[[-40,20],[-30,34],[-14,42]],[[14,5]]],["wire",4.9,[[-44,-34],[-34,-48]],[]],["wire",4.9,[[40,-70],[54,-71]],[[4,5]]],["wire",4.9,[[96,70],[96,86]],[[6,5]]],
	["picket",2.9,[[-68,68],[-58,69]],[[4,3]]],["hedge",4.4,[[-92,51],[-89,60]],[]],["hedge",4.4,[[-52,66],[-46,72]],[]],["picket",2.9,[[-34,66],[-22,68]],[[5,3]]],["picket",2.9,[[-111,81],[-102,82]],[]]]
var DRUMS=[[14.4,-37],[15.4,-37.6],[-21.6,-7],[-36,-20],[-62,-50],[8,-54],[46,-34],[75,-39],[86,-14],[79.4,27],[106,41],[90,49],[106,55],[74,-77],[63,-73],[104,-55],[53,38],[66,66],[74,94],[107,70],[-42,34],[-98,38],[-80,-20],[34,-66]]
var OAKS=[[-104,40],[-112,46],[-88,76],[-62,68],[-48,78],[-74,98],[-58,100],[-40,90],[-22,96],[-24,64],[-12,54],[-46,30],[-82,36],[-110,28],[-100,100],[-32,34],[-70,46],[-56,96]]
var LAMPS=[[-104,28],[-78,28],[-52,20],[-30,14],[-6,11],[12,9],[36,8],[56,9],[80,8],[104,4],[-65,36],[-48,52],[-28,68],[-14,88],[-98,56],[-84,72],[-64,86],[-29,-16],[-20,-36],[6,-42],[16,-20],[-96,-2],[-84,-28],[-50,-46],[-26,-58],[24,-68],[40,-46],[56,-49],[90,-32],[74,30],[70,52],[88,84],[62,-77],[4,30],[6,44]]
# Tracks of the cask siding, then what stands on them: line, metres, kind.
var TRACKS=[[[48,-88],[66,-90],[88,-85],[108,-73],[122,-63]],[[56,-96.6],[74,-98],[94,-94],[112,-84]]]
const WAGONS=[[0,16,3],[0,27,4],[0,52,1],[1,12,3],[1,24,0]]

func village(p):return p.x<0. and p.y>24.
func beyond(_p):return "pines"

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
	for v in HALLS.slice(1):P.hall(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]))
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
var SHOULDER=true
