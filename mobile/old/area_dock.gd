extends RefCounted
# Dry Dock: a working port on poured concrete, 330 by 270 metres. The sea bites
# into it twice. From west to east one comes through the customs gate, past the
# half ship in the dry dock and the canteen where the dockers held out, to the
# square with the bus lanes. North of it lies the pier with the boarded
# freighter, south the container maze under its gantry crane and the cold store,
# and in the north-east the tank farm with a jetty that runs out into the sea.
#
# How this file is laid out, for other plans that follow it:
#   1 outline and water   2 roads   3 districts and floors   4 ways in and rides
#   5 houses and halls    6 places of the game   7 loose furniture   8 turn()
# It holds places only. What stands on them is drawn in area_dock_parts.gd,
# one function for each district.
const Parts=preload("res://old/area_dock_parts.gd")
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
# The drawing lies square, the place does not: everything is turned by this angle
# once the ground sheets are painted, see turn(). Rows below keep the drawing's
# metres and degrees. x runs along the quays, y inland.
const TURN=.65
# Concrete and glass everywhere, see docs/study/modern-kit.md.
var MODERN=true

# ---- 1 outline and water ---------------------------------------------------
var START=[-108,40]
var LAND=[[-158,-102],[-150,-110],[-116,-110],[-116,-101],[-102,-101],[-102,-110],[-58,-110],[-57,-31],[-18,-29],[-17,-127],[18,-129],[19,-29],[66,-31],[67,-116],[90,-122],[112,-120],[117,-106],[114,-94],[114,-57],[149,-57],[149,-98],[167,-98],[167,-44],[116,-44],[119,-28],[116,-14],[126,-4],[142,0],[151,12],[158,22],[156,42],[136,50],[130,64],[135,84],[141,104],[134,124],[128,146],[104,148],[84,144],[58,148],[30,146],[12,140],[4,146],[-20,146],[-22,128],[-38,118],[-60,124],[-84,119],[-108,115],[-125,101],[-133,81],[-129,64],[-142,58],[-163,55],[-166,20],[-159,6],[-164,-16],[-157,-40],[-164,-66]]
# The deck, two gangways, the crane that fell across to the east quay, and the
# catwalk that closes the ring of the fuel jetty.
var DECK=[[27.6,-99],[44.4,-99],[45,-46],[41,-38],[36,-34],[31,-38],[27,-46]]
var BRIDGES=[[[15,-58],[29,-58],[29,-54.6],[15,-54.6]],[[14,-90],[29.6,-90],[29.6,-86.6],[14,-86.6]],[[43,-76],[68,-73.4],[68,-69.6],[43,-72.2]],[[112.6,-93.6],[150.4,-93.6],[150.4,-90.2],[112.6,-90.2]]]
var WATER=[[[-330,-100],[-158,-102],[-150,-110],[-116,-110],[-116,-101],[-102,-101],[-102,-110],[-58,-110],[-57,-31],[-18,-29],[-17,-127],[18,-129],[19,-29],[66,-31],[67,-116],[90,-122],[112,-120],[117,-106],[114,-94],[114,-57],[149,-57],[149,-98],[167,-98],[167,-44],[116,-44],[119,-28],[116,-14],[126,-4],[142,0],[151,12],[166,14],[330,6],[330,-330],[-330,-330]],
	[[-22,128],[-38,118],[-60,124],[-84,119],[-108,115],[-125,101],[-133,81],[-150,92],[-200,88],[-330,96],[-330,330],[-30,330],[-26,160]]]
const PIT=Rect2(-128,-92,38,62)
const DEPTH=1.1
# Ramps into the dry dock: side (0 south, 1 east, 3 west) and the stretch of it.
const RAMPS=[[0,-111.,-103.],[1,-64.,-59.],[3,-64.,-59.]]

func shapes():return [LAND,DECK]+BRIDGES

func height(p):
	if not PIT.has_point(p):return 0.
	var drop=1.
	if p.x>-111. and p.x<-103.:drop=clampf((PIT.end.y-p.y)/7.,0.,1.)
	if p.y>-64. and p.y<-59.:drop=clampf(minf(PIT.end.x-p.x,p.x-PIT.position.x)/6.,0.,1.)
	return -DEPTH*drop

# ---- 2 roads ---------------------------------------------------------------
# Three widths: tar for trucks, narrow tar, paved lanes for people and forklifts.
var ROADS=[
	["Harbour Road",TAR,4.2,[[-208,38],[-166,36],[-140,34],[-112,34],[-92,29],[-70,23],[-46,12],[-22,6],[0,6],[24,-1],[48,-9],[74,-14],[92,-26],[100,-48],[101,-76],[99,-100],[98,-121]]],
	["Pier Road",TAR,3.4,[[0,6],[-2,-14],[0,-34],[1,-60],[0,-94],[.4,-128]]],
	["South Avenue",TAR,4.2,[[0,6],[-6,26],[-5,50],[1,70],[0,94],[-6,118],[-8,140],[-9,176]]],
	["Yard Ring",TAR,3.6,[[74,-14],[91,4],[104,28],[104,54],[92,75],[62,84],[30,81],[1,70]]],
	["East Gate Road",TAR,3.6,[[104,28],[126,33],[150,31],[196,24]]],
	["Cold Road",TAR,3.2,[[92,75],[103,94],[113,114],[114,134],[118,152],[126,184]]],
	["Canteen Loop",TAR,3.,[[-70,23],[-80,44],[-104,56],[-112,78],[-96,96],[-64,104],[-34,102],[-14,96],[0,94]]],
	["Slipway",TAR,2.8,[[-46,12],[-50,-10],[-60,-26],[-70,-42],[-72,-66],[-72,-109]]],
	["Loading Road",TAR,2.8,[[-6,118],[16,130],[50,134],[84,131],[113,114]]],
	["West Rim",PAVE,2.3,[[-106,33],[-112,12],[-128,0],[-145,-12],[-147,-40],[-146,-76],[-138,-96],[-109,-98.4],[-72,-98]]],
	["Dock Walk",PAVE,2.3,[[-112,12],[-100,-6],[-80,-15],[-62,-15],[-50,-10]]],
	["Berth Apron",PAVE,2.8,[[-50,-10],[-26,-20],[-1,-22],[26,-20],[52,-22],[74,-14]]],
	["Stack Lane",PAVE,2.4,[[24,-1],[30,14],[30,46],[30,81]]],
	["Crane Lane",PAVE,2.4,[[-5,50],[12,46],[30,46],[64,46],[104,46]]],
	["Jetty Road",PAVE,2.4,[[100,-51],[118,-51],[150,-51],[156.6,-55],[158.4,-66],[158,-92]]]]

# ---- 3 districts and floors ------------------------------------------------
# "at" carries the name on the map and must be free ground. A later row lies on
# top of an earlier one.
var DISTRICTS=[
	{"name":"HARBOUR SQUARE","tint":"948d7f","pattern":SLAB,"at":[3,3],"poly":[[-330,-330],[330,-330],[330,330],[-330,330]]},
	{"name":"SHIP BERTHS","tint":"858c8e","pattern":CONCRETE,"at":[3,-62],"poly":[[-60,-150],[-57,-31],[-46,-12],[-26,-20],[-1,-22],[26,-20],[52,-22],[62,-30],[62,-150]]},
	{"name":"DRY DOCK","tint":"877a6d","pattern":CONCRETE,"at":[-107,-48],"poly":[[-330,-150],[-60,-150],[-57,-31],[-50,-11],[-62,-15],[-80,-15],[-100,-6],[-112,10],[-128,0],[-146,-10],[-330,-6]]},
	{"name":"CUSTOMS GATE","tint":"696b71","pattern":YARD,"at":[-104,42],"poly":[[-330,-6],[-146,-10],[-128,0],[-112,10],[-100,-6],[-84,-13],[-78,26],[-84,46],[-106,56],[-128,66],[-330,72]]},
	{"name":"DOCKERS' CANTEEN","tint":"8a7566","pattern":COBBLE,"at":[-62,92],"poly":[[-330,72],[-128,66],[-106,56],[-84,46],[-74,24],[-60,20],[-52,48],[-14,52],[-5,50],[1,70],[0,94],[-6,118],[-10,170],[-60,170],[-330,170]]},
	{"name":"CONTAINER YARD","tint":"8c8a7c","pattern":CONCRETE,"at":[57,29],"poly":[[-5,50],[4,24],[24,-1],[48,-9],[74,-14],[98,0],[330,-10],[330,60],[132,60],[104,66],[92,75],[62,84],[30,81],[1,70]]},
	{"name":"COLD STORE","tint":"92a0a3","pattern":CONCRETE,"at":[54,123],"poly":[[1,70],[30,81],[62,84],[92,75],[104,66],[132,60],[330,60],[330,330],[-10,330],[-6,118],[0,94]]},
	{"name":"FUEL JETTY","tint":"5d5b5a","pattern":YARD,"at":[104,-60],"poly":[[62,-30],[62,-150],[330,-150],[330,-10],[98,0],[74,-14],[52,-22]]}]
# Smaller floors inside the districts, each with a use and a hard edge.
var GROUND=[
	# Square: pale slabs around the relay, dark lanes for the buses.
	{"tint":"a39b8a","pattern":COBBLE,"soft":0.,"poly":[[-18,-14],[16,-15],[22,-4],[22,16],[8,22],[-14,18]]},
	{"tint":"5f6066","pattern":YARD,"soft":0.,"poly":[[-47,18.6],[-18.6,18.6],[-18.6,48],[-47,48]]},
	# Quay edges: the crane beams are steel and old concrete.
	{"tint":"7a756b","pattern":STEEL,"soft":0.,"poly":[[-16.4,-122],[-12.6,-122],[-12.6,-34],[-16.4,-34]]},
	{"tint":"7a756b","pattern":STEEL,"soft":0.,"poly":[[13.8,-122],[17.2,-122],[17.2,-34],[13.8,-34]]},
	{"tint":"9b8f63","pattern":CONCRETE,"soft":0.,"poly":[[28,-29.4],[44,-29.6],[44,-25.2],[28,-25.2]]},
	# Dry dock: the wet floor of the basin, plate decks beside it.
	{"tint":"57534d","pattern":CONCRETE,"soft":0.,"poly":[[-128,-92],[-90,-92],[-90,-30],[-128,-30]]},
	{"tint":"6d5a4c","pattern":STEEL,"soft":0.,"poly":[[-142.6,-54],[-129.6,-54],[-129.6,-26],[-142.6,-26]]},
	{"tint":"74685c","pattern":SLAB,"soft":0.,"poly":[[-89,-100],[-76,-100],[-76,-26],[-89,-26]]},
	{"tint":"6d5a4c","pattern":STEEL,"soft":0.,"poly":[[-162,-84],[-149.6,-84],[-149.6,-62],[-162,-62]]},
	# Customs: fresh concrete under the canopy, an oily pocket for seized cars.
	{"tint":"94968f","pattern":CONCRETE,"soft":0.,"poly":[[-136,9.6],[-116,9.6],[-116,50],[-136,50]]},
	{"tint":"55555a","pattern":CONCRETE,"soft":0.,"poly":[[-160,42],[-139,42],[-139,55],[-160,53]]},
	# Canteen: red court, a kitchen yard, the only soil of the port in its beds.
	{"tint":"7d4a3c","pattern":CONCRETE,"soft":0.,"poly":[[-72,84],[-50,84],[-50,97],[-72,97]]},
	{"tint":"8f8c84","pattern":SLAB,"soft":0.,"poly":[[-78,62],[-42,62],[-42,82],[-78,82]]},
	{"tint":"66713f","pattern":GRASS,"soft":0.,"poly":[[-98,62],[-84,55],[-80,62],[-82,74],[-98,78]]},
	{"tint":"66713f","pattern":GRASS,"soft":0.,"poly":[[-38,58],[-20,58],[-20,68],[-38,68]]},
	# Yard: the court under the gantry, the trailer park by the east gate.
	{"tint":"a29a72","pattern":CONCRETE,"soft":0.,"poly":[[48.4,21.8],[66,21.8],[66,36.6],[48.4,36.6]]},
	{"tint":"66666a","pattern":YARD,"soft":0.,"poly":[[109,5],[144,5],[150,14],[150,22],[109,22]]},
	# Cold store: rails in ballast, a wet dark apron in front of the doors.
	{"tint":"6a645c","pattern":BALLAST,"soft":1.2,"poly":[[6,89.4],[60,90],[92,87],[98,85],[106,83],[131,71],[136,80],[112,91],[98,97],[62,99],[6,98.4]]},
	{"tint":"62696d","pattern":YARD,"soft":0.,"poly":[[28,116.4],[78,116.4],[78,130],[28,130]]},
	{"tint":"b0bcbf","pattern":SLAB,"soft":0.,"poly":[[78,101],[88,101],[88,116],[78,116]]},
	# Fuel: a sealed basin around the tanks, pale planks out to the sea.
	{"tint":"7f7a6d","pattern":CONCRETE,"soft":0.,"poly":[[76.5,-98.5],[95,-98.5],[95,-69.5],[76.5,-69.5]]},
	{"tint":"857c6c","pattern":PLANK,"soft":0.,"poly":[[116,-57],[167,-57],[167,-44],[116,-44]]},
	{"tint":"857c6c","pattern":PLANK,"soft":0.,"poly":[[149,-98],[167,-98],[167,-57],[149,-57]]},
	{"tint":"494644","pattern":CONCRETE,"soft":0.,"poly":[[105,-116],[114,-116],[114,-98],[105,-98]]},
	# What lies on water: ship's deck, gangways, the fallen crane, the catwalk.
	{"tint":"6b4a3e","pattern":STEEL,"poly":[[27.6,-99],[44.4,-99],[45,-46],[41,-38],[36,-34],[31,-38],[27,-46]]},
	{"tint":"7d6a4e","pattern":PLANK,"poly":[[15,-58],[29,-58],[29,-54.6],[15,-54.6]]},
	{"tint":"7d6a4e","pattern":PLANK,"poly":[[14,-90],[29.6,-90],[29.6,-86.6],[14,-86.6]]},
	{"tint":"8f7436","pattern":STEEL,"poly":[[43,-76],[68,-73.4],[68,-69.6],[43,-72.2]]},
	{"tint":"6f7674","pattern":STEEL,"poly":[[112.6,-93.6],[150.4,-93.6],[150.4,-90.2],[112.6,-90.2]]}]

# ---- 4 ways in and rides ---------------------------------------------------
# Where the dead come from: ENTRIES on the rim, HOLES (drains, holds, open
# containers) inside, so that something is always near enough.
var ENTRIES=[[-161,36],[-160,-12],[-160,-64],[-146,-105],[-64,-106],[0,-123],[98,-117],[163,-94],[163,-47],[120,-7],[152,30],[133,58],[137,104],[117,143],[62,143],[-8,142],[-28,119],[-84,113],[-128,82],[-154,50]]
var HOLES=[[-134,22],[-148,28],[-96,20],[-86,38],[-122,48],[-132,-14],[-152,-34],[-141,-70],[-124,-84],[-107,-52],[-94,-40],[-93,-80],[-86,-34],[-66,-66],[-64,-34],[-90,-9],[-40,-20],[-13,-42],[12,-46],[-6,-76],[10,-100],[36,-86],[36,-44],[60,-26],[-30,-14],[20,10],[-32,16],[-16,52],[12,34],[20,58],[42,14],[84,13],[73,34],[36,60],[70,59],[92,60],[60,79],[116,12],[140,26],[118,56],[24,104],[80,122],[98,120],[122,92],[52,95],[20,122],[-14,72],[-36,56],[-50,54],[-88,66],[-104,70],[-78,98],[-44,98],[-116,92],[72,-30],[71,-62],[86,-79],[72,-104],[108,-90],[110,-34],[132,-47],[164,-86],[152,-62]]
var POSTS=[[-64,-102],[97,140]]
var EVACS=[[0,-112],[127,25],[-61,90.5]]
# Barricades the seed may put across a road, and gates it may shut. The road
# net is cut there, so convoys take another way. People can walk around.
var BLOCKS=[[-71,-62],[-4,54],[104,40],[101,-70],[-112,74],[60,134]]
var SHUT=[[-160,36],[-8,138],[116,144],[151,31],[98,-117]]

# ---- 5 houses and halls ----------------------------------------------------
# [x, y, direction of the door in degrees (0 towards the camera, 90 east), size:
# 0 house, 1 hall, 2 kiosk]. The first list never changes, the seed deals the
# other slots.
var CORE=[[-97,15,0,"CUSTOMS",6,2,0],[13,-9,0,"HARBOUR OFFICE",27,1,0],[17,29,90,"CARGO 8",16,3,1]]
var LOT=[-15.7,36,90]
var SLOTS=[
	{"take":2,"ids":[28,9],"at":[[-151,12,20,0],[-72,8.4,0,0]]},
	{"take":3,"ids":[17,31,15],"at":[[-63,-54,-90,1],[-63,-86,-90,1],[-92,-23,0,0]]},
	{"take":6,"ids":[0,1,8,11,5,3],"at":[[-61,38,172,0],[-122,72,96,0],[-119,92,128,0],[-79,112,180,0],[-50,112,180,0],[-14.5,80,90,0]]},
	{"take":2,"ids":[33,26],"at":[[120,43,180,0],[16,61,90,0]]},
	{"take":4,"ids":[14,16,21,34],"at":[[12,108,-90,0],[95,113,80,0],[126,103,-100,0],[126,124,-90,0]]},
	{"take":3,"ids":[19,20,23],"at":[[80,-29,8,0],[82,-106,90,0],[110,-33,-90,0]]}]
# Large buildings, cut open, that one runs through: [x, y, degrees, half length,
# half depth, what it is]. The middle must stay free.
var HALLS=[[-27,-5.6,0,10.5,4.9,"terminal"],[-60,71,0,15.,6.5,"canteen"],[52,108.5,0,22.,7.5,"cold"],[-136,-40,90,11.,4.8,"shed"],[-9.6,-62,90,11.,4.4,"shed"],[80,-49,0,9.,4.6,"shed"]]
var MARK=[9.5,-46,90]

# ---- 6 places of the game --------------------------------------------------
# Crates, field sites and caches. The first two are moved to the kerb of the
# nearest road. The seed takes eight sites and six caches.
var CRATES=[[-30,18],[12,9]]
var SITES=[[-88,20],[-78,-28],[-77,-80],[-62,-34],[-44,-4],[6,-70],[-6,-100],[60,-26],[52,-17],[96,-8],[94,-62],[106,-44],[110,44],[139,26],[14,83],[84,87],[24,36],[-9,88],[98,100],[60,138],[-14,104],[-100,104],[-114,62],[-36,108],[-2,40]]
var PLACES=[[36,-88],[36,-42],[-107,-70],[-122,-38],[-154,-58],[-108,-14],[-146,48],[-60,70],[-92,66],[80,26],[94,36],[8,40],[50,108],[88,120],[24,140],[84,-79],[159,-92],[110,-108],[-30,-6],[140,14]]

# The container yard as one sees it from the crane: ten columns of 6.6 metres
# from COLUMN on, two rows back to back, then an alley. # a container, 2 two
# high, r one with a cooler, o an open one to walk through, . nothing. Between
# two crossings lie three containers at most, and every alley has both ends open.
const COLUMN=37.6
const MAZE=[
	[7.6,"##.#r#.#.."],[10.2,"2#.22#.2.."],
	[17.4,"#.####.##."],[20.,"2.2##2.22."],
	[28.,"##....#.##"],[30.6,"2#....2.#2"],
	[37.8,"rr.#..##.#"],[40.4,"22.2..22.2"],
	[52.6,"#.###.#o.#"],[55.2,"2.22#.2.#2"],
	[62.2,"##.o.##..."],[64.8,"#2.#.22.2."],
	[72.,"#.###.##.."],[74.6,"2.22#.2..."]]
var STACKS=[]     # loose grids of containers, unused here
var TRACKS=[[[9,92.2],[36,92.8],[64,92.6],[98,88.4],[130,75]],[[9,96.4],[36,96.8],[64,96.6],[99,92.6],[133,79]]]
# [track, metres along it, 0 covered, 1 tank, 2 open with coal]
const WAGONS=[[0,16,0],[0,38,1],[0,49,1],[0,76,0],[1,24,0],[1,35,2],[1,61,0],[1,112,2]]

# ---- 7 loose furniture -----------------------------------------------------
# [kind, x, y, degrees, options]. Things stand in groups that tell something.
var PROPS=[
	# Customs: seized cars in their pocket, cases opened on the ground.
	["car",-156,46,84,"6b7052"],["car",-152.6,46,92,"8c4a33"],["hulk",-149,46.4,88],["car",-145.4,46,95,"3f6a78"],["truck",-147,25.8,2],["car",-131.4,42.2,0,"8c7a5c"],["fleet",-139,43,4,3],["bodies",-139,28,0],["genset",-139.6,11,0],["crates",-110.4,52.4,8],["pallets",-116,53,0],["cone",-117,39.6,0],["cone",-117,28.6,0],["bag",-116,26,30],["bag",-114.6,24.4,80],["flood",-139,13.6,150],["hesco",-104,24,96,4],["bin",-90,20.6,0],["car",-91.6,8,-20,"8c7a5c"],
	# Dry dock: plates, gas, scaffold poles.
	["genset",-111.4,-45,0],["crates",-111.6,-55,0],["bench",-103.4,-52,90],["pallets",-103,-70,10],["spool",-111.6,-73,0],["pipes",-122,-52,90],["scrap",-122,-72,20],["heap",-96,-86,0,"6f5a48",1.3],["scrap",-120,-86,60],["crates",-94,-48,0],["tank",-79.4,-74,90],["tank",-79.4,-68,90],["coils",-79,-35,0],["coils",-77.4,-37.6,0],["pipes",-77.6,-90,90],["genset",-66,-73,90],["scrap",-64.6,-70,10],["pallets",-61.6,-36,0],["spool",-60.6,-98,0],["hulk",-155,-24,70],["pallets",-152,-44,20],["crates",-133,-20,0],["coils",-137,-22,0],["tank",-137,-88,60],["crates",-124,-104.6,10],["flood",-131.4,-66,-60],["flood",-86.6,-56,90],["spool",-104,-23,0],["pallets",-110,-24,0],["barrier",-114,-26,90],
	# Berths: cable drums, mooring gear, cargo that never left.
	["coils",-9,-34,0],["spool",-9,-42,40],["spool",-6.8,-44,10],["crates",-9,-80,0],["crates",-8.4,-83,24],["container",9.6,-32.6,90,"3f6a78"],["crates",7,-68,14],["pallets",8,-79,80],["container",9.4,-104,90,"4f6a50"],["scrap",-8,-120,40],["hesco",-6.6,-105,0,3],["hesco",7,-111.6,0,3],["bags",-6.8,-103,0],["coils",8,-86,0],["crates",31,-25,8],["pallets",47.6,-26.6,50],["bodies",24,-16,0],["flood",-7,-30.6,20],["flood",11,-94,200],["boat",-46,-24,20,"9b4b34"],["pots",-38,-25,0],
	# Harbour square: relay cover, the last of the luggage.
	["hesco",-10,-1,72,4],["bags",-12.8,-6,60],["fleet",15,15,20,4],["genset",-9,17,0],["mast",22,-10,0,8.],["planter",-42,-3,0],["planter",-40.4,-7,0],["bench",-33,1.2,0],["bin",-39.8,1.4,0],["bodies",-35,38,0],["bag",-35,44,30],["cone",-19.8,16.6,0],["cone",-24,17,0],["car",-57,8,-30,"6b7052"],["papers",-34,33,0],["papers",-35,42,40],["flood",-49,34,90],["billboard",10,19,20,"PORT"],
	# Canteen: washing, beds of cabbage in the lawn, a fire that is still warm.
	["laundry",-88,72,20],["laundry",-92,76,20],["crops",-91,64,-26,[3.4,1.6]],["crops",-87,61,-26,[3.,1.4]],["shed",-96,72,60],["tank",-40,75,90],["trough",-40,70,90],["tent",-80,88,20,"bda880"],["tent",-84,81,70,"7f8a62"],["tent",-42,90,-20,"c3ae86"],["embers",-75.6,84.6,0],["logs",-73,80,60],["bench",-78,83,120],["bench",-74.4,87.4,-20],["bikes",-46,81,0],["graves",-34,62,0],["graves",-28,62,0],["bench",-24,66,180],["bin",-44,62,0],["dumpster",-79,64,90],["car",-95,45,24,"b1833c"],["car",-25,86,-10,"8c4a33"],["hulk",-24,107,8],["booth",-30,73,0],["planter",-36,79,0],["cart",-46,86,40],["hedge",-29,70,0,8.],["sandpit",-34,84,20],
	# Container yard: the tractor units, straps and the last shift's coffee.
	["truck",40,24,0],["pallets",49,28,0],["crates",65.8,32.4,20],["tyres",65.4,27,0],["bags",66.6,35.6,10],["bodies",46,14,60],["pallets",9,24,0],["crates",11.6,22,0],["bikes",24,56,90],["car",9,58,84,"8c7a5c"],["tyres",90,13.4,0],["spool",37,69,0],["tyres",80,69,0],["crates",87,58.6,0],["truck",113,56,70],["bags",139,41.6,0],["fleet",134,41,4,4],["pallets",116,-2,0],["container",121,54,20,"6a5a45"],
	# Cold store: what the lorries did not take.
	["pallets",34,118.4,0],["crates",41,118.2,10],["genset",82,99.6,0],["spool",22,101,0],["ties",20,88.6,0],["ties",66,88.4,-4],["coils",103,103,60],["bodies",76,126,0],["truck",90,120.6,20],["scrap",122,113,30],["hulk",24,137.6,10],["car",100,133,10,"6b7052"],["car",88,139,8,"8c4a33"],["tank",20,115,90],["cart",64.6,118.6,40],["crates",120,90,30],["bales",36,139,0],["pallets",68,139,0],["container",44,141,2,"5b6f74"],["container",51,141.4,-3,"7a4636"],
	# Tank farm: chemicals and a quarantine line.
	["pipes",73.6,-88,90],["pumps",86.6,-35,8],["hazmat",109,-104,0],["hazmat",108,-110,30],["heap",110,-114,0,"3a3431",1.8],["scrap",108.6,-100,0],["fence",88,-39,24],["cone",92.4,-39,0],["booth",107,-58,90],["container",71,-98,90,"6a5a45"],["crates",74,-111,0],["genset",91,-44,0],["tank",112,-22,86],["car",106,-14,60,"6b7052"],["bodies",104.6,-92,0],["barrier",112,-46.4,0],["crates",138,-46,0],["spool",146,-46,0],["coils",153,-47,0],["hazmat",165,-54,90],["scrap",153,-95,0],["flood",121,-46,180],["flood",156.4,-95.8,90],["pallets",162,-49,0]]
# One group of each pair stands there in a given run.
var EITHER=[
	[[["hesco",-9.6,-13,0,4],["bags",6,-14,0]],[["container",9,12,14,"b1833c"],["scrap",-7,-11,0]]],
	[[["container",61.4,-27.2,0,"4f6a50"],["container",54.2,-27.6,3,"8c4a33"]],[["scrap",58,-27,0],["tank",51,-27.6,0]]],
	[[["hulk",-35,31,86],["cone",-35,26,0]],[["bodies",-36,30,0],["bag",-38,27,0]]],
	[[["tent",-52,60,0,"7f8a62"],["trough",-52,57,0]],[["crops",-50,58,0,[3.4,1.8]],["laundry",-56,57,0]]],
	[[["fleet",74,34.4,0,3]],[["container",52,14,4,"b1833c"]]],
	[[["hazmat",73,-79.6,0],["tent",106,-24,20,"c3ae86"]],[["scrap",73,-80,0],["container",107,-24,86,"6a5a45"]]],
	[[["truck",-88,38,24]],[["hesco",-90,37,-10,4],["bags",-86,40,60]]],
	[[["crates",18,97,0],["tent",92,102,0,"7f8a62"]],[["heap",90,103,0,"4b443c",1.4],["pallets",20,99,0]]]]
# Fighting ground, [x, y, radius]. Nothing is put there, cover stands around it.
var OPEN=[[3,3,9.],[57,29,6.5],[-61,90.5,7.],[0,-112,6.],[104,-60,5.],[158,-74,7.],[54,123,6.],[-104,40,6.],[127,25,4.5],[-107,-48,5.],[-107,-33,4.],[8,-30,3.]]
# What fills the ground between, by district. calm() keeps most of it empty.
const FILL=[
	[["planter"],["bench"],["bin"],["papers"],["bag"],["cone"],["bikes"],["car","6b7052"]],
	[["crates"],["spool"],["coils"],["pallets"],["container","3f6a78"],["scrap"],["bin"]],
	[["scrap"],["coils"],["pipes"],["crates"],["spool"],["genset"],["pallets"]],
	[["cone"],["papers"],["bag"],["barrier"],["crates"],["bin"],["car","8d8a7c"]],
	[["bench"],["planter"],["bin"],["bikes"],["laundry"],["papers"],["trough"],["cart"]],
	[["pallets"],["crates"],["cone"],["tyres"],["barrier"],["papers"],["spool"]],
	[["pallets"],["crates"],["bin"],["spool"],["cone"],["ties"],["cart"]],
	[["pipes"],["cone"],["tank"],["scrap"],["barrier"],["crates"],["valve"]]]
var FENCES=[]     # the port's fences follow its plots, see area_dock_parts.gd
var OAKS=[[-86,68],[-36.6,66.4],[-21,59.4],[-20.6,66.6],[-90,106],[-64,110],[-40,109],[-28,112],[-12,64],[-52,4],[-14,14],[-110,100],[30,141],[72,141]]
# Warm light marks what is worth a walk: forks, doors, gates and ways out.
var LAMPS=[[-148,30],[-112,28],[-96,36],[-80,30],[-60,24],[-52,4],[-34,14],[-9,-2],[9,10],[-12,20],[1,34],[-10,56],[7,76],[-6,92],[4,112],[-14,134],[30,-9],[56,-6],[82,-18],[104,-40],[95,-64],[107,-76],[94,-96],[104,-112],[-6,-32],[6,-54],[-6,-88],[6,-116],[-58,-12],[-64,-30],[-66,-64],[-78,-88],[-104,-10],[-134,2],[-150,-30],[-150,-90],[84,4],[108,18],[98,40],[108,60],[82,86],[44,88],[34,28],[26,66],[74,50],[122,37],[146,26],[100,84],[108,106],[118,130],[88,136],[50,129],[18,124],[-84,40],[-108,62],[-108,90],[-84,106],[-46,98],[-24,94],[128,-48],[154,-48],[155,-70],[162,-90]]

# Most of the open concrete stays empty, the filler stands in groups.
func calm(p):
	var cell=(p/10.5).floor()
	var dice=absf(sin(cell.x*12.99+cell.y*78.23)*437.58)
	return dice-floorf(dice)<.64

# What stands outside the wall: sheds in the west, stacked containers in the
# east, the town in the south.
func beyond(p):
	if p.x<-100.:return "works"
	return "stacks" if p.x>90. else "town"

func furnish(b):Parts.furnish(b,self)

# ---- 8 from the drawing to the world ---------------------------------------
func turn():
	var spin=func(v,i=0):
		var p=Vector2(v[i],v[i+1]).rotated(TURN)
		v[i]=p.x
		v[i+1]=p.y
	var tilt=func(v,i):v[i]-=rad_to_deg(TURN)
	for v in [START,LOT,MARK]:spin.call(v)
	for list in [LAND,DECK,ENTRIES,HOLES,POSTS,EVACS,CRATES,SITES,PLACES,BLOCKS,SHUT,OAKS,LAMPS,OPEN,STACKS,CORE,HALLS]+BRIDGES+WATER+TRACKS+ROADS.map(func(r):return r[3])+FENCES.map(func(r):return r[2])+SLOTS.map(func(r):return r.at)+DISTRICTS.map(func(r):return r.poly):
		for v in list:spin.call(v)
	for v in DISTRICTS:spin.call(v.at)
	for v in [LOT,MARK]+CORE+HALLS+SLOTS.reduce(func(a,r):return a+r.at,[]):tilt.call(v,2)
	for v in STACKS:tilt.call(v,4)
	for v in PROPS+EITHER.reduce(func(a,r):return a+r[0]+r[1],[]):
		spin.call(v,1)
		tilt.call(v,3)
