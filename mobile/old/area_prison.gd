extends "res://old/area_lots.gd"
# Lockdown. A prison laid out as a fan: four cell blocks spread from one round
# hall under the watch tower, inside a nine-sided wall with a second fence of
# razor wire. A lorry lock in the south, a breach in the east. Outside: the
# warden's garden and the numbered graves, the visiting hall, the workshops, and
# the prison farm that everybody ran across.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_prison_parts.gd")
const TURN=0.
const PAD=[[-2,-2],[2,-2],[2,2],[-2,2]]
const PIT=Rect2(-78,96,18,4)      # the open grave
var SHOULDER=false
var START=[-6,56]
# Everything but the warden's own hill is state concrete.
const MODERN=["BREACH FIELD","SALLY PORT","VISITING HALL","THE YARD","THE FAN","INFIRMARY","WORKSHOPS"]
var LAND=[[-160,-60],[-148,-92],[-128,-112],[-118,-134],[-90,-146],[-58,-140],[-30,-148],[4,-146],[36,-138],[62,-146],[94,-144],[128,-136],[150,-118],[156,-92],[146,-70],[150,-48],[166,-30],[170,0],[160,26],[166,48],[150,68],[124,76],[118,96],[96,112],[64,108],[44,118],[18,132],[-10,136],[-30,126],[-46,118],[-72,120],[-100,122],[-128,108],[-142,84],[-134,56],[-146,34],[-164,14],[-168,-16]]
var WATER=[]
# The wall, clockwise from the south-west corner. The inner fence follows it.
const WALL=[[-92,30],[-112,-10],[-104,-66],[-70,-104],[-14,-117],[42,-106],[76,-68],[82,-14],[60,30]]
const HUB=Vector2(-16,-60)
# Cell blocks: direction in degrees, from and to in metres from the hub, letter,
# and the cells whose outer wall is gone.
const WINGS=[[186,12,42,"A",[2,7]],[228,12,36,"B",[3,6]],[312,12,36,"C",[1,5]],[354,12,42,"D",[3,8]]]
var ROADS=[
	["County Road",TAR,4.2,[[-214,58],[-150,56],[-118,62],[-84,66],[-46,64],[-6,62],[34,60],[70,64],[104,60],[136,52],[170,50],[214,54]]],
	["Gate Road",TAR,3.6,[[-6,62],[-6,46],[-7,30],[-16,16],[-38,3],[-60,-12],[-76,-34],[-79,-60],[-68,-82],[-50,-96],[-20,-102],[10,-98],[30,-88],[45,-80],[59,-87],[74,-96],[88,-92]]],
	["Patrol Road",TAR,3.2,[[-84,66],[-106,44],[-126,18],[-130,-14],[-124,-48],[-116,-76],[-96,-102],[-76,-120],[-44,-127],[-14,-131],[18,-128],[48,-118],[72,-104],[88,-88],[92,-62],[96,-34],[97,-8],[88,18],[76,40],[70,64]]],
	["South Road",TAR,3.6,[[-6,62],[-6,82],[-4,102],[-8,120],[-10,150],[-10,196]]],
	["Works Road",TAR,3.2,[[88,-92],[106,-102],[124,-104],[137,-92],[136,-72],[118,-60],[93,-58]]],
	["Farm Road",TAR,3.,[[96,-34],[120,-32],[141,-18],[149,6],[146,30],[136,52]]],
	["Warden's Drive",TAR,3.,[[-124,-48],[-140,-46],[-153,-28],[-152,0],[-141,20],[-126,18]]],
	["Visitors' Road",TAR,3.,[[34,60],[38,80],[52,95],[78,97],[98,84],[104,60]]],
	["Graves Road",TAR,3.,[[-46,64],[-42,86],[-54,105],[-82,108],[-110,97],[-118,62]]],
	["North Gate",TAR,3.2,[[124,-104],[134,-122],[146,-150],[156,-200]]],
	["West Road",TAR,3.2,[[-116,-76],[-136,-92],[-162,-104],[-214,-122]]],
	["Count Walk",PAVE,2.2,[[-16,16],[-23,-2],[-23,-22],[-17,-44]]],
	["East Walk",PAVE,2.2,[[-17,-44],[6,-42],[26,-40],[39,-28],[43,-10],[37,9],[22,19],[6,20],[-9,21]]],
	["Kitchen Lane",PAVE,2.2,[[-17,-101],[-16,-86],[-16,-74]]],
	["Warden's Gate",PAVE,2.4,[[-79,-52],[-94,-46],[-108,-42],[-126,-42]]],
	["Breach Track",SOIL,2.2,[[43,-10],[60,-12],[82,-14],[97,-8]]],
	["Runaway Track",SOIL,2.,[[97,-8],[114,-4],[130,4],[149,6]]],
	["Garden Walk",PAVE,1.5,[[-141,20],[-141,10],[-141,-4]]],
	["Graves Walk",PAVE,1.6,[[-82,66],[-80,84],[-82,107]]]]
var DISTRICTS=[
	{"name":"BREACH FIELD","tint":"77753f","pattern":GRASS,"at":[118,14],"poly":[[-260,-260],[260,-260],[260,260],[-260,260]]},
	{"name":"WARDEN'S HILL","tint":"66773d","pattern":GRASS,"at":[-141,8],"poly":[[-260,-260],[-100,-260],[-96,-102],[-117,-74],[-126,-46],[-131,-12],[-127,20],[-106,46],[-86,66],[-46,66],[-38,84],[-46,118],[-46,260],[-260,260]]},
	{"name":"SALLY PORT","tint":"82878b","pattern":CONCRETE,"at":[-24,50],"poly":[[-94,30],[62,30],[74,42],[66,58],[34,60],[34,84],[22,150],[-46,150],[-40,84],[-46,64],[-86,64],[-104,44]]},
	{"name":"VISITING HALL","tint":"6b6a70","pattern":YARD,"at":[70,90],"poly":[[34,60],[70,64],[104,60],[122,60],[122,150],[22,150],[34,84]]},
	{"name":"THE YARD","tint":"7b7469","pattern":YARD,"at":[0,10],"poly":[]},
	{"name":"THE FAN","tint":"868a8c","pattern":CONCRETE,"at":[-16,-52],"poly":[]},
	{"name":"INFIRMARY","tint":"8d9595","pattern":SLAB,"at":[54,-18],"poly":[]},
	{"name":"WORKSHOPS","tint":"6e6f6e","pattern":CONCRETE,"at":[118,-94],"poly":[[70,-108],[88,-91],[93,-58],[118,-58],[140,-64],[260,-60],[260,-260],[64,-260]]}]
var GROUND=[
	# Lawn and clay in the yard, under the count and the ball court.
	{"tint":"8a7a58","pattern":BALLAST,"soft":.8,"poly":[[-12,-36],[16,-36],[16,-20],[-12,-20]]},
	{"tint":"5f7a72","pattern":CONCRETE,"soft":0.,"poly":[[22,-26],[36,-26],[36,-14],[22,-14]]},
	{"tint":"8f8b80","pattern":CONCRETE,"soft":0.,"poly":[[-13,-11],[13,-11],[15,0],[13,11],[-13,11],[-15,0]]},
	# Lock and forecourt.
	{"tint":"5f6063","pattern":YARD,"soft":0.,"poly":[[-18,23],[4,23],[4,53],[-18,53]]},
	{"tint":"6a6b6c","pattern":YARD,"soft":0.,"poly":[[-54,38],[-24,38],[-24,56],[-54,56]]},
	# Infirmary court: the ball court under the tents.
	{"tint":"5b6f86","pattern":CONCRETE,"soft":0.,"poly":[[48,-28],[70,-28],[70,-16],[48,-16]]},
	# Garden: gravel between the hedges, mown stripes around it.
	{"tint":"a0947a","pattern":BALLAST,"soft":0.,"poly":[[-148.6,-9],[-133.6,-9],[-133.6,13],[-148.6,13]]},
	{"tint":"5c7038","pattern":GRASS,"soft":0.,"poly":[[-157,-66],[-128,-62],[-128,-52],[-154,-52]]},
	# The numbered graves: clay.
	{"tint":"93805f","pattern":BALLAST,"soft":1.6,"poly":[[-108,71],[-54,71],[-50,86],[-58,100],[-82,103],[-104,93]]},
	# The farm: turned earth, and a gravel yard by the barn.
	{"tint":"6a5139","pattern":BALLAST,"soft":.6,"poly":[[103,14],[140,14],[138,42],[118,48],[103,44]]},
	{"tint":"6a5139","pattern":BALLAST,"soft":.6,"poly":[[104,-26],[128,-26],[136,-12],[122,-8],[104,-13]]},
	{"tint":"857a63","pattern":BALLAST,"soft":1.2,"poly":[[100,-52],[142,-50],[144,-39],[100,-38]]},
	# Works: steel floor by the hall, sawdust in the timber yard.
	{"tint":"8f7d58","pattern":BALLAST,"soft":1.4,"poly":[[96,-130],[124,-128],[122,-111],[98,-110]]},
	{"tint":"5c6062","pattern":YARD,"soft":0.,"poly":[[98,-73],[131,-73],[131,-65],[116,-64],[98,-65]]},
	# Visitors' car park and the lawn where the children waited.
	{"tint":"59595f","pattern":YARD,"soft":0.,"poly":[[7,70],[31,70],[33,104],[7,106]]},
	{"tint":"66773d","pattern":GRASS,"soft":0.,"poly":[[86,68],[98,68],[96,80],[86,84]]}]
var ENTRIES=[[-134,58],[162,50],[-10,132],[136,-126],[-142,-95],[-150,-84],[-110,-137],[-40,-142],[50,-140],[106,-139],[152,-86],[164,-26],[164,16],[120,84],[60,106],[-46,115],[-114,113],[-162,8]]
var HOLES=[[-50,-68],[-36,-80],[4,-82],[22,-64],[-92,-20],[-88,8],[-72,20],[-98,-56],[-30,-94],[62,-70],[68,-46],[70,-2],[54,18],[34,26],[-34,24],[-54,44],[30,50],[56,46],[88,42],[110,30],[130,24],[116,-20],[136,-30],[112,-44],[104,-80],[128,-82],[128,-116],[96,-120],[70,-126],[10,-138],[-70,-132],[-104,-112],[-140,-70],[-160,-20],[-146,26],[-122,36],[-98,56],[-64,94],[-104,84],[-26,92],[12,96],[24,112],[50,80],[92,92],[110,70],[-60,-34],[14,-30],[-34,-20]]
var POSTS=[[20,-137],[88,104]]
var EVACS=[[122,30],[-92,-126],[-22,116]]
var BLOCKS=[[-78,-48],[48,-118],[136,-72],[149,6],[-152,0],[78,97],[-110,97],[97,-8],[-128,0]]
var SHUT=[[-128,60],[160,50],[-9,131],[135,-124],[-142,-95]]

# ---- buildings -------------------------------------------------------------
var CORE=[[-40,-42,0,"BLOCK OFFICE",24,0,0],[-141,-17,0,"WARDEN",9,0,1],[21,41,0,"INTAKE",25,0,0]]
var LOT=[-62,-36,90]
var SLOTS=[
	{"take":3,"ids":[28,25,24,9],"at":[[-89,-28,90,0],[-86,-9,90,0],[-69,9,90,0],[56,-62,0,0]]},
	{"take":2,"ids":[28,26],"at":[[-68,46,0,0],[46,45,0,0]]},
	{"take":1,"ids":[10,11],"at":[[53.6,4,-90,0]]},
	{"take":3,"ids":[3,8,6,5],"at":[[-19,82,90,0],[-19,99,90,0],[7,112,-90,0]]},
	{"take":1,"ids":[27,3],"at":[[112,75,-90,0]]},
	{"take":3,"yard":true,"ids":[0,1,0],"at":[[-147,-59,0,0],[-131,-70,90,0],[-124,38,128,0]]},
	{"take":2,"ids":[22,17],"at":[[113,-46,0,0],[156,-22,-90,0]]},
	{"take":2,"ids":[17,15,31],"at":[[106,-119,0,0],[143,-109,-90,0]]}]
# Halls one runs through: [x, y, degrees, half length, half depth].
var HALLS=[[115,-82,0,13.,7.5],[70,79,0,13.,5.],[60,-35,0,9.,5.]]
var MARK=[10,30,0]

func _init():
	draft()
	var trace=PackedVector2Array(WALL.map(func(q):return Vector2(q[0],q[1])))
	DISTRICTS[4].poly=cut(trace,[[-140,-49],[47,-49],[47,40],[-140,40]])
	DISTRICTS[5].poly=cut(trace,[[-140,-140],[100,-140],[100,-58],[47,-49],[-140,-49]])
	DISTRICTS[6].poly=cut(trace,[[47,-49],[100,-58],[100,40],[47,40]])
	# Raked gravel between wall and wire, where every step shows.
	var outer=loop(trace)
	var inner=loop(Geometry2D.offset_polygon(trace,-7.,Geometry2D.JOIN_MITER)[0])
	inner.reverse()
	GROUND.push_front({"tint":"a59a82","pattern":BALLAST,"soft":0.,"poly":outer+inner})
	# The wings stand on their own dark slabs.
	for w in WINGS:
		var out=Vector2.from_angle(deg_to_rad(w[0]))
		var side=out.orthogonal()*5.6
		GROUND.append({"tint":"74777a","pattern":CONCRETE,"soft":0.,"poly":[HUB+out*w[1]-side,HUB+out*(w[2]+1.6)-side,HUB+out*(w[2]+1.6)+side,HUB+out*w[1]+side].map(func(q):return [q.x,q.y])})
		var mid=HUB+out*(w[1]+w[2])*.5
		HALLS.append([mid.x,mid.y,-w[0],(w[2]-w[1])*.5,4.2])
	for l in lines:
		if l[0] in ["County Road","South Road","Visitors' Road"]:GROUND.push_front({"tint":"8b8d90","pattern":SLAB,"soft":0.,"poly":strip(l[2],l[1]+1.9)})

static func cut(trace,box):return Array(Geometry2D.intersect_polygons(trace,PackedVector2Array(box.map(func(q):return Vector2(q[0],q[1]))))[0]).map(func(q):return [q.x,q.y])
static func loop(line):
	var out=Array(line).map(func(q):return [q.x,q.y])
	out.append(out[0])
	return out

func shapes():return [LAND,PAD]
func height(p):
	# One long grave was still open.
	if not PIT.has_point(p):return 0.
	return -.9*smoothstep(0.,1.6,minf(minf(p.x-PIT.position.x,PIT.end.x-p.x),minf(p.y-PIT.position.y,PIT.end.y-p.y)))

# ---- places of the game ----------------------------------------------------
var CRATES=[[-26,58],[14,56]]
var SITES=[[-52,60],[26,56],[58,58],[-60,-20],[-70,-70],[-40,-103],[24,-98],[-118,-60],[-122,30],[-60,-128],[4,-134],[60,-116],[96,-68],[100,-24],[88,30],[112,-108],[142,-88],[126,-28],[146,-14],[142,38],[-148,-40],[-148,14],[48,98],[94,90],[-48,96],[-98,106],[-12,92],[0,112],[120,54]]
var PLACES=[[-52,-64],[-37,-84],[5,-84],[24,-62],[60,-36],[-12,-90],[115,-84],[108,-122],[70,79],[92,74],[-138,9],[-150,-60],[-66,80],[-98,86],[128,36],[112,-20],[-94,-50],[60,-46],[30,2],[-38,-136],[-34,46],[28,96],[143,-48],[-62,24]]
var STACKS=[]
var OPEN=[[0,0,9.],[-6,56,5.],[2,-28,8.],[58,-10,4.],[118,14,6.],[-30,-22,5.],[116,-94,5.],[70,90,5.],[-24,48,4.],[-141,16,3.]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Yard: concrete chess tables around the call point, weights, the last count.
	["barrier",-7.6,4.6,64],["barrier",7.4,5.,-60],["barrier",6.6,-6.4,40],["barrier",-6.8,-6.,-44],["barrier",0,8.6,4],
	["court",29,-20,0],["flood",17,-37,0],["flood",-13,-37,0],["bench",20,-30,90],["bench",20,-10,90],["bin",18,-24,0],["bags",-31,-8,90],["bag",12,-18,0],["dumpster",-44,-34,0],["crates",-34,-34,10],["wheelchair",-30,-40,30],
	["hesco",-32,14,-30,3],["bags",35,18,30],["barrier",-46,-20,34],["fleet",-52,2,36,4],
	# Fan courts: mattresses burned by the doors, the kitchen in the north.
	["tank",-25,-88,20],["dumpster",-9,-91,0],["dumpster",-5.6,-91,0],["trolley",-22,-83,80],["chimney",-7,-83,0],["genset",-26,-80,40],["embers",-44,-76,0],["embers",10,-72,0],["bed",-46,-75,20],["bed",-42,-77,70],["bed",12,-74,100],["bodies",-62,-52,10],["bed",-34,-51,0],["laundry",30,-76,40],["flood",36,-74,200],["flood",-62,-80,60],["trap",-66,-58,0],["trap",34,-58,20],
	# Armoury side.
	["hesco",-78,-10,80,3],["crates",-94,-18,0],["shells",-92,-15,20],["genset",-82,20,0],["container",-94,-40,86,"4f5a62"],["truck",-60,18,60],["bags",-52,14,40],["pallets",-78,14,0],["mast",-96,2,0,8.],
	# Lock and forecourt: hand bags of the last arrivals.
	["bag",-14,48,0],["bag",-1,46,40],["bodies",.8,45,20],["cone",-10.8,54,0],["cone",-1.2,54,0],["flood",-20,34,-30],["bag",-28,51,0],["bag",-31,55,20],["barrier",32,52,20],["bench",30,46,0],["planter",10,54,0],["planter",14,54,0],["bin",28,54,0],["sign",40,55,0,"STATE PRISON"],["car",56,52,86,"6b7a80"],["car",34,38,-80,"8d8a7c"],["fleet",-62,55,88,4],["bikes",38,52,0],
	# South Road: bail office, motel, the bench of those who got out.
	["bench",6,88,-90],["booth",6,92,-90],["bag",7,90,0],["billboard",12,122,180,"BAIL BONDS"],["car",-26,90,90,"8b5344"],["dumpster",-29,82,90],["car",-14,110,4,"a19a88"],["mailbox",-11,90,0],["pallets",-30,99,0],
	# Visiting hall: toys and a table of forms in the forecourt.
	["bench",58,70,0],["bench",82,70,0],["sandpit",91,74,0],["planter",64,86,0],["planter",76,86,0],["bin",54,88,0],["cart",48,76,60],["dumpster",86,88,90],["bikes",55,68,0],["bag",66,88,0],["bag",74,89,20],["wheelchair",62,90,60],["billboard",108,90,-150,"NO CONTACT"],
	# Infirmary: what did not fit under the tents.
	["bed",50,-17,80],["bed",68.4,-17.4,96],["cryo",72,-38,90],["genset",48.6,-42,0],["bodies",68,-2,90],["bodies",65,-2,90],["bags",66,-24.6,70],["tank",56,-54,0],["hazmat",46,18,0],["flood",48.4,-14,60],["wheelchair",56,-8,50],
	# Breach and field.
	["scrap",90,-24,20],["hulk",106,-10,30],["bodies",88,-1,0],["bag",104,2,0],["bag",124,6,0],["trough",124,-42,0],["tractor",130,-43,80],["bales",138,-44,0],["bales",140,-47,30],["windpump",146,-36,0],["crops",109,18,0,[4.4,1.8]],["crops",109,23,0,[4.4,1.8]],["crops",134,18,0,[4.4,1.8]],["crops",134,40,0,[4.4,1.8]],["crops",112,40,0,[4.4,1.8]],["cart",128,46,30],["shed",106,50,180],["logs",152,20,70],["hulk",92,40,60],["trap",102,-26,0],
	# Workshops: planks, drums of paint, a lorry that never left the bay.
	["pallets",100,-68,0],["pallets",127,-69.6,0],["crates",124,-67,20],["truck",114,-68,90],["spool",132,-80,0],["logs",98,-126,0],["logs",98,-122.6,0],["logs",121,-125,10],["pallets",116,-126,0],["pallets",119,-114,20],["container",126,-128,-24,"6a5a45"],["container",152,-104,80,"4f5a62"],["genset",100,-94,0],["dumpster",130,-92,90],["scrap",84,-110,30],["flood",131,-72,220],["sign",96,-106,30,"SHOP 3"],
	# Warden's hill.
	["bench",-141,-7,0],["bench",-138.6,11,180],["planter",-144.6,-10.4,0],["planter",-137.4,-10.4,0],["car",-133,-26,6,"2f3438"],["laundry",-150,-66,0],["bikes",-141,-58,0],["shed",-158,-52,40],["mailbox",-132,-44,0],["trough",-134,28,0],["cart",-139,30,40],["windpump",-160,-6,0],
	# Graves: the tools of the last party.
	["logs",-90,99,0],["crates",-62,98,0],["flood",-100,97,140],["shed",-60,76,0],["bench",-74,72,0],["heap",-74,103.4,0,"776347",1.2],["heap",-66,101.6,0,"776347",1.],["cart",-88,95,20],
	# North strip.
	["kennel",-60,-112,0],["bags",-6,-137,0],["scrap",44,-130,0],["hulk",76,-126,40],["container",60,-134,14,"4f5a62"]]
var EITHER=[
	[[["fleet",-66,-36,8,4]],[["hulk",-66,-46,20],["scrap",-66,-41,0]]],
	[[["hesco",28,-52,0,4]],[["bed",26,-50,10],["bed",30,-51,60]]],
	[[["car",88,54,40,"8b5344"]],[["bodies",86,54,0],["bag",89,52,0]]],
	[[["truck",16,-122,86]],[["container",16,-120,80,"6a5a45"],["crates",22,-121,0]]],
	[[["hazmat",62,14,0],["hazmat",65,10,40]],[["bed",62,14,10],["cryo",64,8,0]]],
	[[["tent",-104,-116,40,"7f8a62"],["bags",-100,-120,40]],[["hulk",-104,-116,40]]]]
# What tells a story stands above; loose things stay few on concrete.
const FILL=[
	[["reeds","bush"],["stump"],["reeds",[1.6,.8]],["crops",[3.4,1.8]],["bag"],["reeds","bush"],["boulder"],["oak"]],
	[["oak"],["reeds","bush"],["hedge",4.4],["pine",4.4],["oak"],["bench"],["reeds","bush"],["pine",3.4]],
	[["cone"],["barrier"],["bag"],["papers"],["bin"],["trap"],["planter"]],
	[["papers"],["planter"],["bin"],["cone"],["bag"],["bench"],["cart"]],
	[["papers"],["bag"],["bench"],["trap"],["bed"],["barrier"]],
	[["bed"],["papers"],["bodies"],["laundry"],["bag"],["trap"],["crates"]],
	[["bed"],["wheelchair"],["papers"],["hazmat"],["bodies"],["bin"]],
	[["pallets"],["spool"],["crates"],["scrap"],["tyres"],["genset"],["cone"],["pipes"]]]
var FENCES=[
	["hedge",4.4,[[-159,-50],[-160,-30]],[[8,4]]],["hedge",4.4,[[-130,28],[-140,36]],[]],["drystone",3.,[[-110,70],[-58,70]],[[27,6]]],["drystone",3.,[[-51,74],[-49,88],[-58,99]],[[12,5]]],["drystone",3.,[[-111,74],[-108,92]],[[8,4]]],
	["wire",4.9,[[102,12],[102,46]],[[16,5]]],["wire",4.9,[[104,-28],[128,-28]],[[12,5]]]]
var DRUMS=[[-34,-88],[-28,-90],[-76,18],[-75,16.8],[-88,-38],[33,-31],[34,-29.8],[-14,34],[1.6,49],[100,-90],[101.2,-91],[126,-74],[127,-73],[94,-116],[133,-46],[134.2,-45],[92,-20],[22,-84],[-103,-88],[72,-30],[72,-28.8],[46,70],[-36,84]]
var OAKS=[[-157,-38],[-160,-46],[-148,-78],[-136,-80],[-156,10],[-150,24],[-134,66],[-128,82],[-122,96],[-108,114],[-90,116],[-62,112],[-120,52],[-36,120],[34,112],[104,100],[110,96],[94,72],[90,80],[132,62],[150,56],[154,34],[160,-8],[148,-42]]
var LAMPS=[[-104,60],[-70,70],[-34,68],[10,66],[44,58],[84,66],[118,62],[148,46],[-12,42],[-24,8],[-52,-2],[-72,-22],[-84,-66],[-56,-86],[-10,-106],[34,-92],[48,-74],[-118,28],[-134,-26],[-110,-84],[-84,-108],[-30,-133],[30,-120],[80,-92],[98,-46],[92,0],[82,26],[110,-108],[140,-96],[128,-64],[108,-28],[146,-8],[142,24],[-146,-42],[-157,-14],[-134,24],[42,86],[64,100],[92,94],[-38,76],[-64,110],[-100,100],[-10,76],[0,96],[-4,116],[44,-22],[30,18]]

# Filler stands in groups with calm ground between them.
func calm(p):
	var cell=(p/11.).floor()
	return fposmod(sin(cell.x*12.99+cell.y*78.23)*437.58,1.)<(.42 if p.x>100. or p.x<-112. else .74)
func beyond(_p):return "pines"
func furnish(b):Parts.furnish(b,self)
func edge(b):Parts.edge(b)
