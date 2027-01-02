extends "res://old/area_fill_lots.gd"
# Red Mesa. A desert crossing on Route 30: an adobe square around the first well,
# a mud-brick motel court, a drive-in with an aeroplane through its screen, a yard
# of dead neon letters, a mission without a roof, the black field of pumpjacks
# with its tar seeps, trailers drawn into a circle, and rows of aeroplanes on the
# far side of a canyon one crosses on ropes. North of the square a table of rock
# stands in two steps, and west of the ropes one walks down into the dry bed.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_mesa_parts.gd")
const PIT=Rect2(-2,-2,4,4)
var START=[-20,12]
# The rims of the canyon that cuts in from the east, north side then south side.
const NORTH=[[174,19.6],[150,25],[134,19],[112,28],[88,34],[68,44],[52,58],[46,70]]
const SOUTH=[[54,78],[64,70],[76,62],[92,54],[114,48],[136,38],[158,44],[176,42]]
const BRIDGE=[[115,24],[119.4,22],[120,51],[115.4,52]]
const DEEP=4.2
# The table: 3.2 m in two steps, sheer to the south, a slope to the north, one
# way up the front. The bed: rock on its north side, loose stone on the south
# side, open at its western end, with a way down from either rim.
const BED=3.
var relief=preload("res://old/area_relief.gd").new([
	{"high":1.6,"run":4.7,"look":"mesa","runs":{5:1.,6:1.,7:1.,8:1.,9:1.,10:1.},"poly":[[20,-63],[25,-70],[36,-72],[52,-72.4],[62,-79],[82,-75],[91,-64],[88,-54.6],[74,-49],[58,-47],[43,-48.4]]},
	{"high":1.6,"run":4.7,"look":"mesa","runs":{4:1.,5:1.,6:1.,7:1.},"poly":[[30,-64.4],[37,-67.2],[53,-67.6],[63,-74],[81,-70],[84,-62.4],[72,-56.6],[56,-54.4],[41,-56]]},
	{"high":-BED,"run":1.,"look":"mesa","runs":{4:9.,5:4.,6:4.,7:4.,8:4.,9:0.},"poly":[[112.6,27.8],[88,34],[68,44],[52,58],[46,70],[54,78],[64,70],[76,62],[92,54],[112.8,48.5]]}],
	[[[49,-46.6],[50.4,-57.4],1.9,"mesa"],[[102.8,28.4],[100.8,38.4],1.7,"mesa"],[[83.2,60.6],[78.6,51.6],1.7,"mesa"]])
var SHOULDER=true
var DISTRICTS=[
	{"name":"THE DESERT","tint":"8f6e4e","pattern":BALLAST,"at":[-40,-116],"poly":[[-270,-250],[270,-250],[270,250],[-270,250]]},
	{"name":"MESA SQUARE","tint":"93775c","pattern":SLAB,"at":[4,-8],"poly":[[-50,26],[-54,-12],[-36,-31],[-8,-39],[24,-35],[44,-23],[52,-4],[22,13],[-14,23],[-44,31]]},
	{"name":"SIESTA COURT","tint":"8c7257","pattern":CONCRETE,"at":[-92,12],"poly":[[-130,44],[-128,-26],[-108,-34],[-84,-24],[-62,-14],[-66,10],[-58,32],[-92,41]]},
	{"name":"STARLIGHT DRIVE-IN","tint":"84765a","pattern":BALLAST,"at":[-140,-88],"poly":[[-190,-54],[-138,-49],[-116,-42],[-104,-72],[-84,-98],[-96,-150],[-190,-150]]},
	{"name":"LETTER YARD","tint":"77716a","pattern":CONCRETE,"at":[-73,-62],"poly":[[-100,-68],[-88,-88],[-54,-90],[-46,-76],[-48,-44],[-62,-30],[-92,-38]]},
	{"name":"THE MISSION","tint":"9a8263","pattern":COBBLE,"at":[46,-101],"poly":[[18,-90],[20,-150],[90,-150],[88,-92],[62,-92],[32,-86]]},
	{"name":"BLACK FIELD","tint":"5e544b","pattern":BALLAST,"at":[118,-22],"poly":[[84,-4],[88,-18],[110,-47],[128,-47],[142,-60],[190,-60],[190,10],[150,2],[122,9],[96,2]]},
	{"name":"SILVER CIRCLE","tint":"9b8a66","pattern":BALLAST,"at":[-52,70],"poly":[[-90,48],[-54,42],[-16,34],[-12,54],[-24,80],[-42,95],[-70,91],[-86,72]]},
	{"name":"THE GAP","tint":"9a5f42","pattern":BALLAST,"at":[84,24],"poly":[[34,62],[54,40],[84,24],[110,12],[134,8],[190,14],[190,54],[150,56],[118,60],[84,72],[58,88],[40,84]]},
	{"name":"THE BONEYARD","tint":"827c70","pattern":CONCRETE,"at":[110,104],"poly":[[58,84],[80,72],[118,60],[150,56],[190,54],[190,150],[40,150],[52,116]]}]
# Only the pump station is poured concrete behind mesh.
var MODERN=[]
var GROUND=[
	# Tiled ring around the first well, trodden earth in front of the houses.
	{"tint":"8a5b45","pattern":COBBLE,"poly":[[8,-20],[34,-20],[40,-8],[32,3],[14,5],[4,-4]]},
	{"tint":"a08463","pattern":BALLAST,"soft":1.6,"poly":[[-48,20],[-46,-6],[-34,-24],[-20,-14],[-18,14],[-30,26]]},
	# Pump station.
	{"tint":"8b877c","pattern":CONCRETE,"poly":[[-6,38],[24,24],[42,20],[40,34],[26,50],[6,60],[-2,52]]},
	{"tint":"5f5b5a","pattern":YARD,"soft":.4,"poly":[[6,38],[24,30],[32,34],[22,47],[8,50]]},
	# Motel court: tiles by the pool, gravel for the cars.
	{"tint":"927566","pattern":SLAB,"poly":[[-102,-3],[-82,-3],[-82,13],[-102,13]]},
	{"tint":"9b8667","pattern":BALLAST,"soft":1.4,"poly":[[-106,18],[-84,16],[-78,30],[-92,37],[-108,40]]},
	# Raked field of the drive-in and the scorched lane of the aeroplane.
	{"tint":"97835f","pattern":BALLAST,"soft":2.2,"poly":[[-168,-96],[-150,-100],[-128,-100],[-112,-92],[-108,-72],[-120,-56],[-146,-54],[-166,-68]]},
	{"tint":"4f4740","pattern":BALLAST,"soft":2.6,"poly":[[-150,-116],[-138,-122],[-126,-114],[-128,-96],[-136,-88],[-144,-94]]},
	{"tint":"8a7c62","pattern":GRASS,"soft":2.,"poly":[[24,-104],[30,-118],[38,-118],[36,-96]]},
	# Oil has made the ground black around the wells.
	{"tint":"3b3433","pattern":BALLAST,"soft":3.,"poly":[[106,-36],[122,-42],[134,-34],[136,-20],[124,-8],[110,-10],[102,-20]]},
	{"tint":"4a423e","pattern":BALLAST,"soft":2.6,"poly":[[148,-40],[162,-44],[168,-22],[160,-4],[150,-10]]},
	{"tint":"7b776e","pattern":CONCRETE,"poly":[[136,-52],[154,-56],[160,-46],[142,-41]]},
	# Trodden ring inside the trailers.
	{"tint":"84694a","pattern":BALLAST,"soft":2.,"poly":[[-64,60],[-52,57],[-41,62],[-38,72],[-44,82],[-56,84],[-66,78],[-68,68]]},
	# Hardstands of the aeroplanes, red dust blown over them.
	{"tint":"726e69","pattern":CONCRETE,"poly":[[66,78],[92,68],[124,62],[150,62],[152,78],[112,80],[80,86]]},
	{"tint":"96664a","pattern":BALLAST,"soft":2.6,"poly":[[120,60],[150,58],[170,66],[168,80],[140,74]]},
	{"tint":"75716c","pattern":CONCRETE,"poly":[[76,104],[96,98],[122,96],[124,112],[98,117],[78,112]]},
	# Pale crown of the table, bleached mud on the bed of the river.
	{"tint":"b07a52","pattern":BALLAST,"soft":1.2,"poly":[[24,-62],[37,-66],[54,-67],[64,-73],[80,-69],[87,-62],[84,-56],[72,-51],[58,-49],[42,-50]]},
	{"tint":"b48a62","pattern":BALLAST,"soft":1.4,"poly":[[113,31],[90,37],[71,46],[56,59],[49,72],[56,74],[66,65],[78,57],[92,49],[113,44]]},
	{"tint":"8f6a4c","pattern":BALLAST,"soft":1.6,"poly":[[110,36],[92,41],[76,49],[63,60],[64,62],[78,53],[93,46],[110,42]]}]
var ENTRIES=[[-161,64],[-166,-66],[-146,-114],[-98,-119],[-58,-122],[-20,-143],[36,-106],[86,-105],[150,-139],[145,-88],[165,-32],[165,8],[166,68],[168,98],[136,124],[84,128],[34,111],[-20,140],[-54,142],[-88,122],[-130,100],[-124,-6]]
var HOLES=[[-34,-12],[26,-27],[44,-8],[-22,42],[34,40],[-90,4],[-108,-14],[-72,-4],[-108,22],[-132,-98],[-152,-76],[-118,-70],[-66,-54],[-84,-74],[-50,-96],[-22,-84],[14,-64],[52,-61],[69,53],[96,46],[44,-104],[74,-104],[100,-92],[112,-32],[126,-14],[153,-18],[158,-50],[104,14],[60,36],[-46,60],[-66,78],[-34,74],[-98,86],[-70,112],[-22,108],[8,94],[78,76],[104,74],[142,72],[100,108],[124,106],[56,108],[146,110]]
var POSTS=[[-128,48],[70,-100],[152,100]]
var EVACS=[[-88,-114],[8,106],[138,-71]]
var BLOCKS=[[-60,-2],[-62,-92],[100,-10],[-84,84],[70,94]]
var SHUT=[[-160,75],[-160,-57],[-10,-142],[152,-134],[-40,140]]
var MARK=[21,-8,0]
# Adobe houses around the square: x, y, degrees, wide, deep, high.
var MUD=[[-42,-10,90,7.4,5.,3.2],[-39.6,2.4,90,6.2,4.8,2.9],[2,-31.6,0,6.8,4.8,3.4],[33,-27.4,-20,6.6,4.8,3.1],[46.4,-13,-90,6.6,4.8,3.],[-31,-21,45,5.6,4.6,3.]]
# Rooms of the court: middle, degrees, how many.
var WINGS=[[-92,-14,0,7],[-112,4,90,4],[-73.4,-1,-90,2]]
# Old signs of the highway, spelled in steel: x, y, degrees, letters, tint.
var LETTERS=[[-76,-76,4,"LAST","9a4636"],[-60,-73,-6,"STOP","4f7a78"],[-83,-62,-3,"MOTEL","b08a3a"],[-62,-59,8,"EATS","9a4636"],[-72,-47,-4,"HOTEL","4f7a78"]]
var WELLS=[[118,-32,20],[128,-16,160],[158,-24,80],[106,-15,-60],[153,-7,10]]
var SEEPS=[[113,-22,2.6],[122,-24,2.],[133,-26,3.],[150,-34,2.6],[151,-19,1.8],[96,-12,1.6],[160,-12,2.2],[88,2,1.7]]
# Oil for the fires, on the road and at the seeps (perils.gd).
var PERIL=[[41,9.6],[104,-42],[113,-25.4],[131,-29],[98,3],[148,-37]]
var TANKS=[[142.4,-49.4],[145.2,-50],[149.8,-51.4],[154.4,-52.6]]
var CIRCLE=[-53,70,13.6]
var HULLS=[[80,79,6,9.,0,"a39c8e"],[99,71,16,10.5,1,"8f978f"],[129,68,8,9.,2,"b0a48c"],[146.6,69.6,-12,7.5,3,"8a8f94"],[86,108,-14,9.,1,"b0a48c"],[108,105,10,10.5,2,"a39c8e"]]
# Tails stuck in the ground like headstones: x, y, degrees, words.
var FINS=[[133,99,0,"FLT 118"],[140,98.4,4,"FLT 27"],[147,97.6,-3,"ALL LOST"],[136.6,105,2,"FLT 9"],[143.6,104.4,-4,"HOME"],[150.4,104,3,"FLT 401"],[133.6,111.6,0,"FLT 62"],[141,111,4,"SORRY"]]
var HALLS=[[44,-104,0,9.,4.6],[-140,-116,0,12.,1.]]

func _init():
	LAND=[[-170,64],[-160,40],[-138,26],[-118,12],[-126,-8],[-150,-22],[-168,-40],[-172,-70],[-158,-92],[-150,-120],[-124,-130],[-98,-124],[-84,-134],[-56,-128],[-36,-138],[-20,-150],[4,-148],[14,-128],[34,-112],[58,-118],[84,-110],[104,-124],[128,-140],[150,-146],[164,-128],[152,-104],[146,-82],[158,-60],[172,-34],[166,-6],[172,20],[150,25],[134,19],[112.4,27.8],[112.8,48.4],[136,38],[158,44],[174,42],[170,64],[176,90],[164,112],[142,128],[112,138],[84,134],[58,126],[34,116],[14,120],[-4,134],[-22,146],[-52,148],[-66,132],[-92,126],[-112,110],[-134,104],[-160,98]]
	ROADS=[
		["Route 30",TAR,4.2,[[-206,96],[-168,80],[-130,60],[-92,46],[-54,36],[-14,28],[24,18],[58,2],[88,-22],[112,-52],[130,-86],[146,-122],[166,-170]]],
		["Mission Road",TAR,3.4,[[-54,36],[-62,10],[-58,-16],[-38,-36],[-8,-44],[24,-40],[48,-26],[58,2]]],
		["Screen Road",TAR,3.2,[[-58,-16],[-84,-28],[-112,-38],[-136,-52],[-170,-58],[-206,-62]]],
		["Boneyard Road",TAR,3.2,[[-14,28],[-8,52],[6,74],[30,92],[62,98],[96,92],[130,86],[172,84],[206,84]]],
		["Pump Road",SOIL,3.,[[88,-22],[98,-4],[120,4],[142,-8],[146,-34],[128,-52],[112,-52]]],
		["North Grade",TAR,3.2,[[-8,-44],[-4,-70],[-14,-96],[-10,-122],[-12,-150],[-14,-190]]],
		["Mesa Track",SOIL,2.8,[[-14,-96],[-44,-104],[-78,-98],[-100,-78],[-112,-38]]],
		["Rim Track",SOIL,2.8,[[-4,-70],[28,-82],[62,-88],[94,-80],[120,-70]]],
		["Silver Row",SOIL,2.6,[[-92,46],[-88,72],[-70,94],[-42,98],[-22,84],[-8,52]]],
		["South Road",TAR,3.2,[[-42,98],[-44,120],[-40,146],[-38,190]]],
		["Bridge Path",SOIL,2.,[[120,4],[117,20],[117.6,38],[118,54],[110,74],[96,92]]],
		["Strip Path",SOIL,2.2,[[62,98],[70,116],[96,124],[126,118],[130,86]]],
		["Seep Walk",SOIL,1.6,[[98,-4],[84,14],[66,28],[44,42],[32,58],[24,74],[30,92]]]]
	var pads=[[0,0,13.],[START[0],START[1],8.],[MARK[0],MARK[1],7.],[18,41,15.],[-92,6,26.],[-140,-100,34.],[-72,-62,20.],[44,-104,14.],[118,-22,24.],[154,-28,18.],[-53,70,20.],[118,66,14.],[92,74,22.],[136,70,18.],[100,106,22.],[142,104,16.],[-16,-24,9.],[14,-26,9.],[-84,36,3.]]
	for v in POSTS+EVACS:pads.append([v[0],v[1],7.])
	for v in MUD:pads.append([v[0],v[1],4.])
	for v in LETTERS:pads.append([v[0],v[1],6.])
	extra=[[5.,[Vector2(46,70),Vector2(52,58),Vector2(68,44),Vector2(88,34),Vector2(112,28),Vector2(150,25)]],[5.,[Vector2(54,78),Vector2(76,62),Vector2(114,48),Vector2(174,42)]]]
	GROUND+=relief.paths("c4946a")
	ready_lots(pads)
	CORE=[[-74,23,0,"MOTEL",41,9,0],[-15,-25,0,"CANTINA",42,3,1],[16.6,-28.4,0,"TRADER",43,9,0]]
	taken.append([Vector2(-74,23),8.6])
	LOT=[-37,17,0]
	taken.append([Vector2(-37,17),8.])
	SLOTS=[
		{"take":3,"ids":[2,3,8],"at":row("Route 30",60.,17.,1,150.)+row("Route 30",60.,17.,-1,120.)},
		{"take":2,"ids":[5,15],"at":row("Route 30",196.,16.,1,250.)+row("Route 30",190.,16.,-1,236.)},
		{"take":2,"ids":[19,21],"at":row("Route 30",300.,16.,-1,352.)+row("Route 30",310.,16.,1,352.)},
		{"take":3,"ids":[2,8,27],"at":row("Mission Road",66.,15.,-1,150.)+row("Mission Road",12.,15.,1,40.)},
		{"take":2,"ids":[8,21],"at":row("Screen Road",16.,16.,-1,70.)+row("Screen Road",14.,16.,1,70.)},
		{"take":3,"ids":[3,5,27],"at":row("Boneyard Road",30.,16.,1,86.)+row("Boneyard Road",26.,16.,-1,76.)},
		{"take":2,"ids":[15,19],"at":row("North Grade",20.,16.,1,86.)+row("North Grade",30.,16.,-1,90.)},
		{"take":2,"ids":[2,21],"at":row("Rim Track",16.,16.,1,110.)+row("Rim Track",16.,16.,-1,110.)},
		{"take":2,"ids":[8,2],"at":row("Silver Row",30.,15.,1,120.)},
		{"take":2,"ids":[3,27],"at":row("South Road",12.,15.,-1,44.)+row("South Road",12.,15.,1,44.)}]
	var near=Geometry2D.offset_polygon(land(),3.5)[0]
	var home=DISTRICTS[0].duplicate()
	home.poly=Array(near).map(func(q):return [q.x,q.y])
	for d in DISTRICTS.slice(1):
		var cut=Geometry2D.intersect_polygons(near,PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1]))))
		cut.sort_custom(func(a,c):return a.size()>c.size())
		d.poly=Array(cut[0]).map(func(q):return [q.x,q.y])
	DISTRICTS[0].tint="875a3f"
	DISTRICTS.insert(1,home)
	FILL.push_front(FILL[0])
	for l in lines:
		if l[1]>=3.1:GROUND.push_front({"tint":"9c7c5a","pattern":BALLAST,"soft":.8,"poly":strip(l[2],l[1]+1.5)})
	mouth=gulf()

func shapes():return [LAND,BRIDGE]

func height(p):return relief.height(p)
func fits(v):return super(v) and relief.level(Vector2(v[0],v[1]),7.)

# East of the bridge the floor of the canyon is only looked at.
var chasm
func ravine():
	if chasm==null:chasm=PackedVector2Array((NORTH.duplicate()+SOUTH).map(func(q):return Vector2(q[0],q[1])))
	return chasm
func gulf():return PackedVector2Array([Vector2(240,20)])+ravine()+PackedVector2Array([Vector2(240,44)])
var mouth
func depth(p):
	if p.x<112.6 or p.y<16. or p.y>82. or not Geometry2D.is_point_in_polygon(p,mouth):return relief.height(p)
	var far=INF
	for i in range(1,mouth.size()-2):far=minf(far,Geometry2D.get_closest_point_to_segment(p,mouth[i],mouth[i+1]).distance_to(p))
	return -DEEP*smoothstep(.2,3.4,far)-.3*sin(p.x*.31+p.y*.2)*smoothstep(3.,5.,far)

# ---- places of the game ----------------------------------------------------
var CRATES=[[-14,20],[50,-10]]
var SITES=[[-30,40],[44,0],[-64,0],[-50,-30],[20,-48],[-100,-28],[-126,-52],[-96,56],[-126,66],[2,64],[44,100],[84,102],[114,84],[150,90],[108,8],[132,8],[146,-50],[120,-60],[134,-100],[4,-84],[-20,-116],[-60,-108],[44,-78],[88,-88],[-90,64],[-54,104],[-38,116],[80,-6]]
var PLACES=[[-26,-4],[34,2],[30,47],[-92,-8],[-104,30],[-140,-100],[-158,-84],[-112,-114],[-84,-68],[-56,-66],[-36,-122],[36,-104],[60,-108],[128,-96],[124,-34],[162,-36],[160,2],[104,18],[56,48],[-52,66],[-84,104],[-30,130],[60,112],[90,76],[142,68],[116,108],[152,116],[166,54],[-146,46],[70,-65],[34,-57.6],[64,57],[106,44]]
var STACKS=[]
var OPEN=[[0,0,9.5],[-20,12,5.],[-88,-114,5.],[8,106,5.],[138,-71,5.],[-53,70,5.],[-92,23,6.],[110,-22,3.]]
var PROPS=[
	# Square: a fiesta that ended between two songs.
	["fountain",-4.6,-15,0],["bench",-11,-13,40],["bench",9.6,-13.4,-30],["cart",12,2,-30],["cart",-12.6,-3,70],["jerky",-28,-9,30],["planter",7,-22,0],["planter",-24,-16,0],["agave",31,-18,0],["agave",12,8,0],["bodies",5.6,11,0],["bodies",-8,8,30],["papers",-3,9,0],["papers",26,1,0],["bag",-9,4,0],["bags",9,6,30],["bags",-11,-7,-60],["crates",35,-13,0],["tumble",-32,8,0],["saguaro",-46,12,0,3.8],["bin",0,-26,0],["trough",38,-19,0],["shrine",-26,-28,30],["bikes",27,-23,-20],["car",-28,22,12,"a08a5c"],["car",-45,23,170,"4f6b72"],
	# Pump station.
	["genset",33,42,0],["bin",8,54,0],["cooler",22,54,170],["tyres",36,36,0],["tyres",37.4,34.6,0],["cone",10,37,0],["cone",13,35.4,0],["car",14,47.6,50,"7a4438"],["pallets",28,48,0],["papers",20,38,0],["bodies",24,36.6,0],["billboard",42,30,-8,"NO GAS"],
	# Siesta court.
	["saguaro",-103,16,0,4.2],["saguaro",-80.6,15,0,3.4],["agave",-84.6,-7,0],["agave",-99.4,-7,0],["car",-100,27,8,"8f5a3c"],["car",-94.6,28,2,"6f7f7c"],["hulk",-86,27,85],["cart",-81,8,30],["bodies",-88,14.6,0],["bed",-85,2,30],["bed",-99,9,-40],["laundry",-104,-4,80],["bench",-96,14.6,180],["bag",-79,28,0],["neon",-84,37,0,"MOTEL"],["planter",-68,30,0],["tumble",-108,30,0],["papers",-90,20,0],["bin",-80,19,0],["dumpster",-119,8,90],
	# Drive-in.
	["papers",-134,-76,0],["papers",-150,-80,0],["bodies",-126,-90,0],["bodies",-146,-88,20],["scrap",-131,-103,0],["scrap",-146,-104,60],["scrap",-126,-106,20],["crates",-157,-64,0],["bin",-133,-57,0],["bench",-146,-62,180],["tent",-154,-92,30,"a5603f"],["embers",-150,-89,0],["cart",-128,-62,30],["saguaro",-164,-78,0,3.6],["genset",-122,-112,0],["bikes",-150,-62,0],["tumble",-116,-84,0],["hulk",-138,-94,70],
	# Letter yard.
	["spool",-88,-52,0],["pallets",-86,-46,0],["crates",-54,-82,0],["coils",-92,-70,0],["genset",-52,-52,0],["scrap",-68,-68,0],["scrap",-80,-54,0],["neon",-91,-60,20,"BAR"],["neon",-54,-66,-20,"OPEN"],["neon",-68,-84,0,"BINGO"],["tyres",-84,-82,0],["bodies",-72,-56,0],["container",-86,-79,30,"7a4636"],["cart",-58,-47,0],["bag",-66,-52,0],
	# Mission.
	["shrine",28,-96,10],["shrine",60,-97,-10],["urns",36,-94,0],["cypress",27,-112,0],["graves",68,-104,0],["graves",74,-104,0],["graves",68,-109,0],["graves",74.6,-109.4,0],["bench",52,-95,0],["handcart",58,-103,30],["agave",80,-100,0],["bodies",48,-97,0],["embers",30,-106,0],["tent",24,-101,30,"c3ae86"],["saguaro",82,-96,0,4.],["trough",20,-94,0],
	# Black field.
	["pipes",134,-24,-15],["valve",134,-42,0],["genset",160,-48,0],["spool",116,-6,0],["coils",138,-14,0],["scrap",126,-40,0],["scrap",164,-30,40],["hulk",108,-28,30],["hazmat",142,-44,0],["hazmat",118,-46,0],["bodies",140,-28,0],["skull",124,-29,0],["skull",153,-26,0],["container",158,-54,10,"6a5a45"],["cone",100,-14,0],["cone",146,-46,0],["puddle",109,-36,0,"231f22",1.8],["puddle",126,-10,0,"231f22",1.5],["puddle",158,-16,30,"231f22",2.],["tank",162,-38,80],["truck",150,-44,10],
	# Silver circle.
	["embers",-53,70,0],["logs",-56.4,68,40],["logs",-49.4,72,-50],["bench",-52,74.6,180],["laundry",-60,75,60],["crates",-46,65,0],["jerky",-61,65,-30],["stocktank",-45,76,0],["bags",-53,60.4,0],["bags",-39.6,70,90],["bodies",-36,64,0],["bodies",-54,50,0],["kennel",-58,79,30],["cart",-48,79,0],["tyres",-70,84,0],["saguaro",-78,58,0,4.4],["agave",-30,60,0],["genset",-64,71,80],["trap",-52,53,0],["trap",-33,72,0],
	# The Gap.
	["bench",96,21,180],["bin",92,24,0],["skull",76,34,0],["hoodoo",60,44,0,1.],["hoodoo",140,12,0,.9],["agave",70,36,0],["agave",128,12,0],["saguaro",154,14,0,4.2],["cone",100,24,0],["bag",104,16,0],["bodies",112,18,0],["tent",80,28,10,"7f8a62"],["embers",84,29,0],["hoodoo",144,50,0,1.1],["skull",132,46,0],["agave",100,58,0],["barrier",121,20,0],["barrier",112.4,54.6,0],["billboard",92,12,20,"SCENIC GAP"],
	# Down in the bed: who came for water stayed for the shade.
	["boulder",72,58,0,1.1],["boulder",91,42,30,1.2],["boulder",107,37,0,.9],["skull",62,64,0],["agave",96,49,0],["agave",70,49,0],["tumble",87,46,0],["tent",98.4,42.4,-20,"a5603f"],["embers",95,42.6,0],["crates",107.4,45.4,0],["bodies",91,46.6,30],["bag",96.6,40,0],["reeds",82,48,0,"low"],["reeds",66,60,0,"low"],["reeds",104,40,0,"low"],["scrap",74.6,51,40],["logs",60,68,-40],["papers",93.4,44,0],
	# On the table: a lookout that watched the road and saw them too late.
	["tent",74,-65,14,"7f8a62"],["embers",69.6,-62.4,0],["crates",64,-65.6,0],["crates",77,-60.6,30],["bench",66,-59,180],["bag",72,-61,0],["bodies",60,-62.6,40],["hoodoo",80.6,-64.6,0,.9],["agave",56,-58.4,0],["agave",44,-61.6,0],["saguaro",47,-59.6,0,3.8],["skull",42,-59,0],["barrier",61,-57.4,0],["barrier",70.6,-59.6,-14],["boulder",30,-59,0,1.],["boulder",36.6,-52,0,.8],["agave",57,-50.6,0],["agave",79,-54,0],["saguaro",84.6,-57,0,3.4],["boulder",68,-52.4,0,.9],["reeds",40,-52.6,0,"low"],["reeds",63,-51.4,0,"low"],
	# Boneyard.
	["bed",98,80,20],["crates",90,84,0],["crates",120,80,0],["scrap",106,68,0],["scrap",74,86,30],["scrap",124,102,0],["scrap",92,113,60],["coils",104,113,0],["cart",116,97,0],["bag",130,78,0],["bag",132,79,40],["bodies",112,92.6,0],["bodies",94,103,0],["tumble",76,100,0],["tumble",156,74,0],["pipes",72,108,0],["spool",116,114,0],["genset",70,84,0],["saguaro",160,72,0,4.],["saguaro",60,112,0,3.6],["tent",150,80,10,"c3ae86"],["agave",166,100,0],
	# Desert: few things, each with a reason.
	["hoodoo",-44,-118,0,1.2],["hoodoo",-56,-114,0,.9],["hoodoo",-28,-128,0,1.3],["bench",-48,-111,170],["skull",-74,-112,0],["saguaro",-104,-110,0,4.4],["saguaro",-20,-60,0,4.2],["saguaro",12,-56,0,3.6],["saguaro",-34,-52,0,4.6],["saguaro",16,-72,0,4.],["saguaro",100,-108,0,4.4],["saguaro",70,-30,0,3.8],["saguaro",-110,66,0,4.4],["saguaro",-140,80,0,4.],["saguaro",-104,96,0,3.6],["saguaro",-10,126,0,4.2],["saguaro",20,104,0,3.6],["skull",30,-62,0],["skull",-126,86,0],["hoodoo",-128,38,0,1.1],["hoodoo",-86,112,0,1.2],["hoodoo",146,-92,0,1.1],["tumble",64,-43,0],["tumble",-28,-76,0],["tumble",-16,92,0],["windpump",96,-44,0],["stocktank",92,-40,0],["skull",92,-46,0],["billboard",-110,76,14,"RED MESA"],["billboard",70,14,-20,"DATES 5 MI"],["car",140,-104,64,"5b7378"],["hulk",128,-74,60],["barrier",150,-126,60],["barrier",145,-128,60],["bags",138,-122,60],["tent",130,-112,20,"7f8a62"],["bodies",136,-116,0],["jerky",-30,118,0],["stocktank",-24,112,0]]
var EITHER=[
	[[["fleet",-14,34,8,1]],[["hulk",-12,34,10],["bodies",-8,35,0]]],
	[[["truck",-98,34,96]],[["car",-98,34,20,"a08a5c"],["bag",-95,33,0]]],
	[[["container",128,96,80,"5b6f74"]],[["scrap",128,96,0],["crates",130,98,0]]],
	[[["tent",102,-104,20,"c3ae86"],["embers",98,-101,0]],[["hoodoo",102,-104,0,1.]]],
	[[["hulk",-120,70,20]],[["tent",-120,71,30,"9a4a3a"],["bed",-116,73,0]]]]
var FILL=[
	[["agave"],["reeds","low"],["boulder"],["skull"],["reeds","low"],["saguaro",3.4],["reeds","low"],["tumble"],["hoodoo",.7],["reeds","low"]],
	[["planter"],["agave"],["papers"],["crates"],["bench"],["tumble"]],
	[["agave"],["planter"],["tumble"],["bag"],["papers"],["bin"]],
	[["reeds","low"],["cone"],["papers"],["tumble"],["reeds","low"],["bag"]],
	[["scrap"],["coils"],["spool"],["pallets"],["crates"],["reeds","low"]],
	[["agave"],["reeds","low"],["urns"],["boulder"],["reeds","low"]],
	[["coils"],["spool"],["pipes"],["reeds","low"],["valve"],["scrap"]],
	[["agave"],["reeds","low"],["tumble"],["logs"],["bag"],["tyres"]],
	[["boulder"],["agave"],["reeds","low"],["hoodoo",.7],["skull"],["reeds","low"]],
	[["scrap"],["reeds","low"],["tumble"],["coils"],["crates"],["reeds","low"],["tyres"]]]
var FENCES=[["wire",4.9,[[-120,84],[-104,92],[-96,104]],[[12,6]]],["wire",4.9,[[66,-41.4],[86,-44.6]],[[8,6]]],["wire",4.9,[[-30,-60],[-34,-84]],[[12,6]]]]
var OAKS=[]
var DRUMS=[[30,38.6],[31,39.4],[126,-36],[127,-35],[144,-44.6],[134,-20],[156,-46],[149,-13],[104,-20],[166,-24],[-118,-108],[-90,-54],[64,82],[102,80],[118,100],[88,116],[40,50],[-32,-26],[-120,20],[64,-60],[126,-92],[152,-8],[91.6,48.4],[74.6,-58.4]]
var LAMPS=[[-40,40],[-20,24],[10,28],[38,18],[54,-2],[-62,20],[-56,-22],[-20,-46],[8,-48],[38,-36],[-84,40],[-104,56],[-128,68],[-80,-20],[-104,-30],[-128,-44],[-10,44],[2,60],[20,80],[48,90],[78,90],[110,84],[142,82],[-8,-62],[-14,-88],[-50,110],[84,-26],[108,-54],[126,-88]]

func calm(p):return p.distance_to(Vector2(-140,-80))<20. or p.distance_to(Vector2(-53,70))<12. or absf(p.x-117.5)<4. and p.y>12. and p.y<62. or relief.sloped(p)
func furnish(b):Parts.furnish(b,self)
func edge(b):Parts.edge(b,self)
func beyond(_p):return "mesa"
