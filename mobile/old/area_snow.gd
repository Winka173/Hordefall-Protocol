extends "res://old/area_lots.gd"
# White Silence. A frozen lake in a mountain valley, crossed on foot. A herd
# froze in mid-crossing, three trucks went through the ice, a paddle steamer
# never reached its pier. Around the shore: a timber village with a midwinter
# tree, a cable car that spans the lake, a church an avalanche swallowed, warm
# springs where no snow lies, a boat yard, black woods, and behind one fence the
# only modern plot, a drilling station on its own concrete.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_snow_parts.gd")
const TURN=0.
# A stone terrace north of the shore road, sheer and iced towards the lake, and
# the hill behind the church where the valley used to go sledging.
var relief=preload("res://old/area_relief.gd").new([
	{"high":2.,"run":6.,"look":"snow","runs":{0:1.,1:1.,2:1.},"poly":[[-78,-72],[-66,-73.5],[-52,-80.5],[-38,-85],[-36,-92],[-44,-100],[-60,-97],[-76,-86]]},
	{"high":2.2,"run":9.,"look":"snow","soft":true,"runs":{5:12.,6:12.,7:12.},"poly":[[58,-84],[59,-98],[68,-104],[80,-101],[89,-93],[91,-82],[80,-78],[66,-79]]}],
	[[[-57.2,-73.6],[-60,-80.2],1.8,"snow"]])
var START=[-4,50]
var LAND=[[-166,44],[-158,20],[-170,-8],[-166,-40],[-158,-66],[-132,-78],[-104,-84],[-78,-92],[-60,-112],[-44,-136],[-24,-146],[4,-148],[34,-150],[62,-136],[78,-112],[92,-98],[118,-100],[148,-96],[168,-76],[172,-48],[164,-20],[148,0],[130,14],[136,34],[158,38],[162,60],[140,74],[132,100],[110,122],[76,130],[44,124],[22,110],[6,104],[-12,116],[-24,130],[-52,134],[-84,126],[-108,108],[-112,86],[-134,78],[-160,74]]
const LAKE=[[-62,-14],[-52,-38],[-22,-52],[14,-49],[44,-55],[66,-33],[71,-4],[60,20],[42,40],[10,37],[-16,44],[-42,37],[-60,16]]
# The hole the trucks made, with an edge of broken floes.
const HOLE=[[-42,8],[-36,4],[-28,5],[-23,10],[-25,17],[-33,20],[-41,16]]
# Pools of the springs: middle and half size.
const POOLS=[[58,78,6.,4.2],[73,87,5.4,3.6],[51,92,4.4,3.],[88,78,4.6,3.2],[66,68,3.4,2.4]]
var WATER=[HOLE]
# Cable from the valley station to the drilling yard, with its two towers.
const CABLE=[[-118,-34],[-74,-38],[72,-52],[97,-55]]
# The plot of the station: the only poured ground on the map.
const YARD_=[[100,-68],[136,-66],[142,-46],[134,-22],[108,-18],[101,-34]]
const MODERN={"DEEP CORE STATION":"lab"}
var ROADS=[
	["Lake Road",TAR,4.,[[-214,62],[-160,58],[-120,64],[-84,58],[-50,60],[-14,63],[22,57],[56,58],[90,48],[124,52],[160,47],[210,50]]],
	["Shore Road",SOIL,3.,[[-120,64],[-112,38],[-97,10],[-92,-18],[-82,-46],[-56,-70],[-20,-78],[18,-74],[54,-80],[86,-62],[93,-32],[90,-2],[95,26],[90,48]]],
	["Church Road",SOIL,3.,[[-20,-78],[-28,-102],[-10,-126],[24,-130],[50,-112],[54,-80]]],
	["Station Road",SOIL,3.,[[86,-62],[110,-82],[140,-78],[154,-50],[142,-14],[114,-6],[90,-2]]],
	["Cable Road",SOIL,3.,[[-82,-46],[-108,-62],[-138,-56],[-148,-28],[-130,-4],[-97,10]]],
	["Village Lane",SOIL,3.,[[-84,58],[-92,84],[-72,106],[-38,110],[-12,92],[-14,63]]],
	["Springs Road",SOIL,3.,[[22,57],[26,84],[48,106],[86,110],[112,90],[116,51]]],
	["Mountain Road",SOIL,3.,[[-10,-126],[-14,-150],[-8,-212]]],
	["Pass Road",SOIL,3.,[[-148,-28],[-174,-32],[-212,-28]]],
	["East Road",SOIL,3.,[[154,-50],[178,-54],[212,-48]]],
	["South Road",SOIL,3.,[[-38,110],[-40,134],[-36,190]]],
	["Pier Path",SOIL,1.5,[[-94,2],[-78,4],[-64,2]]],
	["Boat Path",SOIL,1.5,[[-87,-34],[-72,-24],[-60,-16]]],
	["Bath Path",SOIL,1.5,[[24,72],[42,74],[60,86],[80,92],[104,80]]],
	["Green Path",SOIL,1.5,[[-52,60],[-49,78],[-44,94],[-40,109]]],
	["Hunters' Path",SOIL,1.5,[[92,18],[112,14],[126,20],[122,36],[118,50]]]]
var DISTRICTS=[
	{"name":"BLACK EDGE","tint":"b9c6cc","pattern":GRASS,"at":[112,24],"poly":[[-260,-260],[260,-260],[260,260],[-260,260]]},
	{"name":"TIMBER VILLAGE","tint":"d0d0cb","pattern":GRASS,"at":[-49,84],"poly":[[-260,46],[-120,54],[-84,48],[-46,48],[-14,53],[5,60],[5,260],[-260,260]]},
	{"name":"CABLE STATION","tint":"b7c4ce","pattern":GRASS,"at":[-120,-26],"poly":[[-260,46],[-120,54],[-104,20],[-97,-18],[-86,-48],[-90,-92],[-260,-150]]},
	{"name":"BURIED CHURCH","tint":"d6dee2","pattern":GRASS,"at":[10,-88],"poly":[[-86,-48],[-56,-68],[-20,-75],[18,-71],[54,-77],[80,-70],[86,-110],[86,-260],[-90,-260],[-90,-92]]},
	{"name":"DEEP CORE STATION","tint":"b1bec6","pattern":GRASS,"at":[120,-44],"poly":[[80,-70],[90,-44],[92,-5],[114,-2],[146,-4],[260,0],[260,-260],[86,-260],[86,-110]]},
	{"name":"WARM SPRINGS","tint":"8f8a5c","pattern":GRASS,"at":[66,78],"poly":[[5,62],[22,54],[56,55],[90,45],[124,48],[260,44],[260,260],[5,260]]},
	{"name":"BOAT YARD","tint":"c0c4c4","pattern":GRASS,"at":[-76,-4],"poly":[[-120,54],[-104,20],[-97,-18],[-86,-48],[-56,-68],[-46,-40],[-60,-14],[-60,16],[-42,38],[-46,48],[-84,48]]},
	{"name":"THE ICE","tint":"3f6672","pattern":YARD,"at":[8,14],"poly":LAKE}]
var GROUND=[
	# Trodden shore, then the floes and the snow the wind packed on the ice.
	{"tint":"c6d1d6","pattern":GRASS,"soft":2.2,"poly":[[-20,-46],[4,-44],[16,-36],[2,-32],[-16,-38]]},
	{"tint":"c6d1d6","pattern":GRASS,"soft":2.2,"poly":[[24,2],[44,-2],[62,4],[50,12],[32,10]]},
	{"tint":"c6d1d6","pattern":GRASS,"soft":2.2,"poly":[[-20,26],[-4,24],[14,30],[2,36],[-14,38]]},
	{"tint":"c6d1d6","pattern":GRASS,"soft":2.2,"poly":[[-56,-8],[-44,-14],[-36,-6],[-46,-1]]},
	{"tint":"8f8d88","pattern":BALLAST,"soft":1.,"poly":[[-70,-30],[-62,-16],[-61,16],[-46,38],[-56,42],[-70,20],[-74,-10]]},
	# Boat yard: planked slip and a yard of shingle.
	{"tint":"7a6650","pattern":PLANK,"soft":0.,"poly":[[-86,-14],[-68,-15],[-67,-6],[-85,-5]]},
	{"tint":"86837d","pattern":BALLAST,"soft":1.2,"poly":[[-92,8],[-74,8],[-66,24],[-74,40],[-96,36]]},
	# Village: setts under the tree, trodden lanes, gardens under snow.
	{"tint":"8a8378","pattern":COBBLE,"soft":0.,"poly":[[-60,76],[-52,70],[-40,71],[-34,79],[-36,91],[-46,97],[-57,93]]},
	{"tint":"8a7255","pattern":BALLAST,"soft":1.4,"poly":[[-72,64],[-24,68],[-22,96],[-42,104],[-70,100],[-82,82]]},
	{"tint":"76614a","pattern":BALLAST,"soft":1.,"poly":[[-106,86],[-98,82],[-94,98],[-100,104]]},
	# Cable station: plank platform and dark gravel under the wheel house.
	{"tint":"8b8986","pattern":BALLAST,"soft":1.2,"poly":[[-140,-44],[-104,-48],[-100,-22],[-108,-8],[-130,-14],[-140,-28]]},
	{"tint":"7a6650","pattern":PLANK,"soft":0.,"poly":[[-117,-40],[-104,-40],[-104,-28],[-117,-28]]},
	# Church: rubble and earth the avalanche brought down.
	{"tint":"6f5a44","pattern":BALLAST,"soft":2.6,"poly":[[-6,-146],[12,-146],[16,-128],[4,-112],[-8,-120]]},
	{"tint":"c9d4da","pattern":GRASS,"soft":2.,"poly":[[-12,-118],[34,-118],[40,-90],[-8,-86]]},
	# Station: poured slabs, steel pads, one oily corner.
	{"tint":"878f94","pattern":CONCRETE,"soft":0.,"poly":YARD_},
	{"tint":"7f888c","pattern":STEEL,"soft":0.,"poly":[[103,-62],[114,-63],[114,-52],[103,-51]]},
	{"tint":"5c6266","pattern":YARD,"soft":0.,"poly":[[122,-34],[134,-36],[132,-24],[122,-23]]},
	# Springs: bare warm earth, mud by the pools, moss at the rim of the snow.
	{"tint":"8f8e52","pattern":GRASS,"soft":2.6,"poly":[[34,64],[60,58],[96,58],[110,72],[102,94],[80,104],[50,102],[34,88]]},
	{"tint":"94744f","pattern":BALLAST,"soft":2.2,"poly":[[42,70],[62,62],[90,66],[100,80],[84,96],[54,99],[42,86]]},
	{"tint":"4a4038","pattern":BALLAST,"soft":1.2,"poly":[[62,74],[70,72],[80,82],[66,82]]},
	{"tint":"7a6650","pattern":PLANK,"soft":0.,"poly":[[79,86],[94,86],[94,94],[79,94]]},
	# Needles under the black woods.
	{"tint":"62553a","pattern":BALLAST,"soft":2.6,"poly":[[100,6],[126,14],[130,30],[122,44],[104,42],[100,24]]},
	{"tint":"62553a","pattern":BALLAST,"soft":2.6,"poly":[[-156,-10],[-138,-2],[-130,12],[-146,34],[-158,18]]},
	{"tint":"62553a","pattern":BALLAST,"soft":2.6,"poly":[[-84,-84],[-62,-92],[-46,-112],[-40,-96],[-58,-80]]},
	# Wind-packed crown of the terrace, the two lanes worn by the sledges.
	{"tint":"e2eaee","pattern":GRASS,"soft":1.4,"poly":[[-76,-73],[-65,-75],[-51,-82],[-40,-86],[-39,-90],[-50,-91],[-62,-87],[-73,-80]]},
	{"tint":"e6edf0","pattern":GRASS,"soft":2.4,"poly":[[62,-86],[64,-97],[72,-99],[82,-96],[86,-88],[78,-80],[68,-80]]},
	{"tint":"a9bac4","pattern":GRASS,"soft":.5,"poly":[[71.4,-93],[73.2,-93],[71.6,-86],[70.8,-77.6],[68.6,-77.6],[69.6,-86]]},
	{"tint":"a9bac4","pattern":GRASS,"soft":.5,"poly":[[77.4,-93],[79.2,-93],[80.6,-86],[80.4,-77],[78.2,-77],[78.6,-86]]}]
var ENTRIES=[[-158,64],[-161,-14],[-160,-56],[-108,-78],[-58,-106],[-13,-142],[40,-143],[74,-110],[112,-95],[160,-76],[165,-34],[144,4],[153,52],[134,90],[94,122],[34,114],[-14,113],[-42,129],[-100,106],[-126,74]]
var HOLES=[[-146,8],[-150,44],[-122,30],[-124,-66],[-72,-80],[-44,-118],[30,-140],[62,-120],[76,-90],[126,-90],[160,-58],[150,-24],[80,-24],[78,12],[104,36],[142,40],[128,80],[100,110],[60,118],[36,96],[34,66],[-4,82],[-24,118],[-70,118],[-100,72],[-76,34],[-56,-56],[-30,-62],[36,-66],[0,-108],[-96,-68],[-78,-24],[50,48],[-30,52],[-136,50]]
var POSTS=[[-150,38],[142,62]]
var EVACS=[[-152,-50],[150,-6],[72,120]]
var BLOCKS=[[-108,30],[-150,-24],[-40,-75],[40,-120],[146,-68],[92,30],[30,92],[-80,100]]
var SHUT=[[-152,59],[-162,-30],[-12,-141],[163,-51],[153,48],[-39,125]]

# ---- buildings -------------------------------------------------------------
var CORE=[[-67,83,86,"SHELTER",24,0,0],[-107,-12,82,"BOILER",18,0,0],[127,-55,-4,"SONDE",27,0,1]]
var LOT=[-31,96,-150]
var SLOTS=[]
var MARK=[17,14,-34]
# Open sheds one walks through: [x, y, degrees, half length, half depth, what].
var HALLS=[[-79,24,80,7.4,4.4,"lumber"],[-124,-46,8,8.6,4.6,"hall"],[-20,82,-86,7.4,4.6,"barn"]]

func _init():
	draft()
	GROUND+=relief.paths("a8a295")
	for v in HALLS:taken.append([Vector2(v[0],v[1]),v[3]+2.5])
	for v in POOLS:taken.append([Vector2(v[0],v[1]),v[2]+3.])
	for v in CABLE:taken.append([Vector2(v[0],v[1]),6.])
	for v in [[-47,84,13.],[10,-100,14.],[26,-104,14.],[118,-44,24.],[86,90,9.],[-76,-10,11.],[114,26,12.],[2,-134,10.],[-4,50,9.]]:taken.append([Vector2(v[0],v[1]),v[2]])
	for v in POSTS+EVACS:taken.append([Vector2(v[0],v[1]),8.])
	for v in CORE:taken.append([Vector2(v[0],v[1]),7.])
	taken.append([Vector2(LOT[0],LOT[1]),7.])
	SLOTS=[
		{"take":6,"yard":true,"ids":[0,1,8,10,0,3,0],"at":row("Village Lane",10.,14.,-1,118.).slice(0,4)+row("Village Lane",16.,14.,1,118.).slice(0,4)},
		{"take":3,"yard":true,"ids":[0,5,8,0],"at":row("Lake Road",66.,16.,1,160.).slice(0,1)+row("Lake Road",120.,16.,-1,190.).slice(0,1)+row("Lake Road",236.,16.,-1,330.).slice(0,2)},
		{"take":3,"ids":[8,5,15,0],"at":row("Cable Road",12.,15.,1,110.).slice(0,2)+row("Cable Road",60.,15.,-1,140.).slice(0,2)},
		{"take":3,"ids":[0,7,0,8],"at":row("Church Road",8.,15.,1,150.).slice(0,2)+row("Church Road",70.,15.,-1,150.).slice(0,2)},
		{"take":2,"ids":[34,35,23],"at":[[109,-27,8,0],[127,-29,-6,0]]},
		{"take":4,"ids":[8,5,11,0],"at":row("Springs Road",14.,16.,-1,120.).slice(0,2)+row("Springs Road",60.,16.,1,150.).slice(0,2)},
		{"take":2,"ids":[15,16,2],"at":row("Shore Road",24.,14.,1,90.).slice(0,2)},
		{"take":3,"ids":[0,28,22],"at":row("Shore Road",330.,15.,-1,400.).slice(0,1)+row("Lake Road",356.,16.,1).slice(0,1)+row("Shore Road",30.,15.,-1,80.).slice(0,1)}]
	for v in POOLS:WATER=WATER+[oval(v)]

static func oval(v):
	var out=[]
	for k in 14:
		var a=k*TAU/14.
		var r=1.+.09*sin(k*2.3+v[0])
		out.append([v[0]+cos(a)*v[2]*r,v[1]+sin(a)*v[3]*r])
	return out

# Decks must be named; the ferry's is a patch of ice like the rest.
func shapes():return [LAND,[[30,-26],[50,-22],[50,-16],[30,-20]]]
func height(p):return relief.height(p)
func fits(v):return super(v) and relief.level(Vector2(v[0],v[1]),7.)

# ---- places of the game ----------------------------------------------------
var CRATES=[[-18,60],[20,60]]
var SITES=[[-136,60],[-102,20],[-94,-10],[-120,-60],[-146,-40],[-70,-60],[-6,-77],[36,-77],[-26,-98],[8,-129],[46,-112],[98,-72],[148,-70],[146,-24],[92,10],[60,58],[104,50],[34,96],[70,108],[-88,76],[-52,108],[-14,80]]
var PLACES=[[-18,-18],[40,-14],[-50,2],[24,32],[4,-34],[-78,-8],[-124,-46],[-110,-36],[24,-98],[0,-140],[112,-56],[128,-40],[84,90],[46,76],[-48,90],[-20,82],[114,22],[-144,12],[-62,-88],[140,34],[-100,96],[75,-94.6],[-70,-79.4]]
var STACKS=[]
var OPEN=[[0,0,12.],[-47,84,10.],[24,-103,9.],[116,-42,9.],[-110,-34,6.],[64,82,8.],[-76,-8,7.],[-4,50,7.],[112,24,5.]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Boat yard.
	["boat",-88,16,70,"6f7d84"],["boat",-84,34,20,"8a5a44"],["spool",-70,30,0],["logs",-88,40,20],["crates",-66,-22,10],["cart",-72,-28,40],
	# Village.
	["trough",-60,99,10],["bench",-55,72,0],["bench",-38,95,200],["cart",-30,74,60],["logs",-74,92,70],["logs",-84,68,-10],["graves",-100,92,10],["shed",-76,70,180],["bales",-10,74,10],["bales",-10,77,40],["mailbox",-46,64.6,0],
	# Cable station.
	["snowmobile",-130,-34,30],["snowmobile",-128,-31,48],["crates",-101,-26,0],["genset",-122,-8,90],["spool",-134,-24,0],["tank",-100,-4,80],["bench",-108,-45,180],
	# Church.
	["snowmobile",34,-88,200],["snowmobile",37,-90,160],["tent",40,-100,250],["flood",14,-90,150],["flood",36,-112,-140],["crates",41,-94,20],
	# The hill: a start under two flags, sledges left where the last run ended.
	["flag",70.4,-95,0],["flag",80,-95,0],["snowmobile",83.6,-91,150],["logs",64,-92.6,70],["bench",75,-97,180],["drift",66,-84,30,2.2],["drift",84.6,-85,-20,1.8],["drift",74.8,-85,0,1.6],["crates",71,-97.4,0],["bodies",80,-82,20],["bag",72,-79.6,0],["flag",67.4,-80,0],["flag",82,-79.6,0],
	# The terrace: somebody held it, looking down on the road.
	["barrier",-63,-76.8,14],["barrier",-52.6,-82.8,26],["tent",-66,-80.6,-10],["embers",-61.8,-83,0],["crates",-49,-84.8,20],["logs",-70.4,-75.8,0],["bodies",-55,-84,0],["boulder",-44,-88,0,1.1],["bag",-68,-78,0],["snag",-74,-78,0,4.],
	# Station.
	["genset",104,-44,90],["tank",138.6,-51,75],["cryo",134,-61,0],["cryo",112,-27,20],["pipes",117,-60,0],["dish",134,-34.6,30],["mast",104,-22,0,8.4],["flood",118,-22,170],["snowmobile",119,-30,80],["container",122,-61.6,3,"b4632f"],
	# Springs.
	["bench",45,70,0],["bench",92,71,200],["planter",78,97,0],["logs",95,97,20],["boulder",60,87,0,1.1],["boulder",82,72,0,1.3],["boulder",45,83,0,1.2],["tent",38,78,60],["tent",100,70,-60],
	# Woods and roads.
	["logs",106,34,30],["stump",108,12,0],["stump",120,40,0],["snag",128,24,0,4.4],["trap",108,20,0],["trap",119,30,0],["car",-134,66,78,"6f7f86"],["car",44,50,95,"8a5a44"],["tractor",136,44,60],["car",-30,-84,100,"7b7a72"]]
var EITHER=[
	[[["truck",-100,70,84]],[["car",-104,56,70,"6f7f86"],["bag",-101,57,0]]],
	[[["hulk",70,50,80]],[["fleet",70,50,96,2]]],
	[[["snowmobile",10,-24,60],["bag",12,-23,0]],[["bodies",10,-24,30]]],
	[[["tent",60,-66,20]],[["bales",60,-66,0],["cart",63,-65,30]]],
	[[["car",100,-90,10,"6f7f86"]],[["logs",100,-90,0]]]]
const FILL=[
	[["snag",4.],["drift",2.2],["boulder"],["stump"],["reeds","bush"],["logs"],["drift",1.6]],
	[["drift",1.7],["reeds","bush"],["logs"],["oak"],["bench"],["bales"],["drift",2.2]],
	[["drift",2.2],["crates"],["boulder"],["spool"],["drift",1.6],["flag"]],
	[["drift",2.8],["drift",2.],["boulder"],["snag",3.6],["flag"],["drift",2.4]],
	[["drift",2.2],["flag"],["crates"],["drift",1.6],["boulder"]],
	[["reeds","bush"],["boulder"],["oak"],["reeds","bush"],["boulder"],["logs"]],
	[["drift",1.6],["spool"],["logs"],["pallets"],["crates"],["reeds","bush"]],
	[["drift",1.8],["drift",1.3],["flag"],["drift",2.2]]]
var FENCES=[
	["picket",2.9,[[-76,66],[-60,68]],[[7,4]]],["picket",2.9,[[-34,69],[-22,70]],[[5,4]]],["picket",2.9,[[-106,82],[-94,106]],[[12,5]]]]
var DRUMS=[[-98,-22],[-97,-23],[-130,-40],[-82,-20],[-72,30],[102,-48],[102,-46.6],[136,-54],[122,-19],[-64,96],[-24,72],[44,64],[98,88],[32,-94],[62,60],[-28,24],[-22,20]]
var OAKS=[[-62,70],[-30,88],[-58,102],[-82,94],[-26,102],[-8,98],[-96,50],[-70,46],[38,60],[104,60],[112,68],[36,102],[96,104],[24,46],[44,46],[-56,48],[-34,48],[80,30],[78,-10],[80,24]]
var LAMPS=[[-140,58],[-104,64],[-66,57],[-34,60],[4,62],[40,57],[74,52],[106,50],[-88,84],[-60,108],[-24,102],[-112,-60],[-142,-46],[-114,2],[112,-80],[150,-60],[120,-8],[30,78],[70,108],[108,88]]

# Drifts lie in the lee of something and leave wide white ground between them.
func calm(p):
	if relief.sloped(p):return true
	var cell=(p/12.).floor()
	var v=absf(sin(cell.x*12.99+cell.y*78.23)*437.58)
	return v-floorf(v)<(.84 if Geometry2D.is_point_in_polygon(p,PackedVector2Array(LAKE.map(func(q):return Vector2(q[0],q[1])))) else .62)

func beyond(_p):return "snow"
func furnish(b):Parts.furnish(b,self)
# Snow banks, boulders and black forest close the valley.
func edge(b):Parts.edge(b)
