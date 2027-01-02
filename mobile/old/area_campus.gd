extends "res://old/area_lots.gd"
# Silent Campus. Four roads come in from four sides and each passes the lawn on
# one flank and ends against the next, so the plan turns like a pinwheel. In the
# middle graduation day never ended: chairs still face the stage under the clock
# tower. West stands the library behind walls of its own books, east a lecture
# theatre without a roof. Each arm of the wheel carries a loop: dormitories in
# the north-west, the botany house that outgrew its glass in the north-east, the
# playing field that became a graveyard in the south-west and the sit-in around
# the fallen founder in the south-east. South of the avenue lies the union with
# its bicycles.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_campus_parts.gd")
const TURN=0.
var START=[-30,37.6]
var LAND=[[-168,28],[-150,12],[-131,2],[-127,-18],[-146,-32],[-163,-58],[-161,-96],[-141,-122],[-110,-135],[-78,-131],[-60,-113],[-44,-101],[-14,-102],[20,-100],[44,-105],[60,-124],[86,-143],[122,-147],[154,-132],[167,-104],[163,-64],[146,-40],[134,-18],[140,4],[157,20],[170,44],[166,84],[147,109],[116,119],[80,112],[56,99],[26,94],[-2,96],[-24,110],[-48,127],[-86,137],[-126,131],[-157,110],[-169,76]]
const DECK_=[[-5,-4],[5,-4],[5,4],[-5,4]]
var WATER=[]
# The sunken lecture theatre: seats go down from the south to the desk.
const PIT=Rect2(54,-46,34,22)
const DEPTH=1.25
const FIELD=Vector2(-97,86)
var MODERN={"THE QUAD":"","THE LIBRARY":"school","LECTURE COURT":"","DORM COURT":"flats","BOTANY LABS":"lab","COLLEGE FIELD":"school","UNION ROW":"","THE SIT-IN":"office"}
var ROADS=[
	["College Avenue",TAR,4.2,[[-214,50],[-168,49],[-120,48],[-70,47],[-20,47],[30,48],[72,50],[108,50]]],
	["Science Drive",TAR,3.6,[[112,170],[111,120],[107,84],[108,50],[108,10],[106,-30],[104,-62],[102,-84]]],
	["Founders Way",TAR,3.6,[[214,-92],[166,-88],[134,-84],[102,-84],[60,-80],[10,-79],[-40,-80],[-84,-82]]],
	["Residence Road",TAR,3.6,[[-92,-190],[-90,-134],[-86,-108],[-84,-82],[-88,-44],[-90,0],[-90,30],[-90,47]]],
	["Hall Crescent",TAR,3.2,[[-86,-108],[-112,-117],[-138,-103],[-144,-72],[-128,-46],[-88,-44]]],
	["Greenhouse Road",TAR,3.2,[[62,-80],[66,-104],[84,-128],[114,-131],[138,-114],[134,-84]]],
	["Stadium Way",TAR,3.2,[[-148,49],[-157,82],[-141,114],[-100,123],[-56,113],[-38,84],[-42,47]]],
	["Chancellors Drive",TAR,3.,[[108,22],[132,30],[150,54],[146,84],[126,100],[107,84]]],
	["South Gate",TAR,3.1,[[-100,123],[-104,140],[-108,200]]],
	["Union Street",PAVE,3.,[[10,47],[6,62],[18,78],[44,84],[78,80],[107,84]]],
	["Quad North",PAVE,2.,[[-38,-24],[38,-24]]],
	["Quad South",PAVE,2.,[[-38,32],[38,32]]],
	["Quad West",PAVE,2.,[[-38,-24],[-38,32]]],
	["Quad East",PAVE,2.,[[38,-24],[38,32]]],
	["First Diagonal",PAVE,1.7,[[-38,-24],[0,0],[38,32]]],
	["Second Diagonal",PAVE,1.7,[[38,-24],[0,0],[-38,32]]],
	["Gate Walk",PAVE,2.,[[0,32],[0,45]]],
	["Library Walk",PAVE,2.,[[-38,-2],[-64,-3],[-89,-2]]],
	["Lecture Walk",PAVE,2.,[[38,-4],[72,-5],[107,-4]]],
	["Deans Walk",PAVE,1.8,[[-22,-24],[-27,-50],[-24,-78]]],
	["Bursars Walk",PAVE,1.8,[[23,-24],[28,-50],[26,-78]]],
	["Hall Path",PAVE,1.7,[[-86,-68],[-112,-72],[-141,-76]]],
	["Botany Path",PAVE,1.7,[[66,-98],[92,-95],[118,-95],[137,-100]]],
	["Camp Path",SOIL,1.5,[[108,64],[117,54],[129,49],[141,54],[149,62]]]]
var DISTRICTS=[
	{"name":"THE QUAD","tint":"83868a","pattern":SLAB,"at":[0,14],"poly":[[-260,-260],[260,-260],[260,260],[-260,260]]},
	{"name":"THE LIBRARY","tint":"84695c","pattern":COBBLE,"at":[-60,-5],"poly":[[-90,46],[-90,0],[-88,-44],[-84,-81],[-41,-79],[-41,46]]},
	{"name":"LECTURE COURT","tint":"868b91","pattern":CONCRETE,"at":[74,-12],"poly":[[41,48],[41,-79],[102,-83],[106,-30],[108,10],[108,49]]},
	{"name":"DORM COURT","tint":"77746f","pattern":CONCRETE,"at":[-114,-74],"poly":[[-90,-20],[-88,-44],[-84,-82],[-86,-108],[-92,-260],[-260,-260],[-260,-14]]},
	{"name":"BOTANY LABS","tint":"6a6d72","pattern":YARD,"at":[104,-94],"poly":[[61,-80],[102,-84],[104,-62],[106,-30],[108,-14],[260,-14],[260,-260],[60,-260],[62,-104]]},
	{"name":"COLLEGE FIELD","tint":"6b7744","pattern":GRASS,"at":[-97,97],"poly":[[-90,16],[-260,16],[-260,260],[-34,260],[-35,50],[-90,50]]},
	{"name":"UNION ROW","tint":"8f857a","pattern":SLAB,"at":[28,58],"poly":[[-35,50],[107,50],[107,84],[108,260],[-34,260]]},
	{"name":"THE SIT-IN","tint":"74726c","pattern":COBBLE,"at":[129,48],"poly":[[108,-14],[108,50],[107,84],[108,260],[260,260],[260,-14]]}]
var GROUND=[
	# The lawn inside its walks, the round place in the middle, the tower's apron.
	{"tint":"6d7843","pattern":GRASS,"soft":0.,"poly":[[-35.8,-21.8],[35.8,-21.8],[35.8,29.8],[-35.8,29.8]]},
	{"tint":"9a9387","pattern":SLAB,"soft":0.,"poly":[[-20,-37],[20,-37],[20,-26],[-20,-26]]},
	{"tint":"8f7b68","pattern":COBBLE,"soft":0.,"poly":ring(Vector2.ZERO,0.,10.4)},
	{"tint":"67747a","pattern":CONCRETE,"poly":[[-40,-100],[-16,-100],[-14,-88],[-38,-86]]},
	# Library: pale slabs before the doors, soot where the books burned.
	{"tint":"9b9282","pattern":SLAB,"soft":0.,"poly":[[-80,-14.6],[-48,-14.6],[-48,-5],[-80,-5]]},
	{"tint":"453c36","pattern":BALLAST,"soft":1.6,"poly":ring(Vector2(-81,8),0.,4.4)},
	{"tint":"6d7843","pattern":GRASS,"soft":0.,"poly":[[-86,26],[-46,26],[-46,37],[-86,37]]},
	# Theatre: worn boards between the seats, a stone rim around them.
	{"tint":"8b8984","pattern":SLAB,"soft":0.,"poly":[[50,-50],[92,-50],[92,-20],[50,-20]]},
	{"tint":"7a6750","pattern":PLANK,"soft":0.,"poly":[[54,-46],[88,-46],[88,-24],[54,-24]]},
	{"tint":"6d7843","pattern":GRASS,"soft":0.,"poly":[[46,-1],[56,-1],[56,24],[46,24]]},
	# Dormitories: a paved court with painted games.
	{"tint":"8b7a69","pattern":COBBLE,"soft":0.,"poly":[[-133,-88],[-95,-88],[-93,-64],[-112,-64],[-133,-66]]},
	{"tint":"5f7480","pattern":CONCRETE,"soft":0.,"poly":[[-107,-64],[-94,-64],[-94,-50],[-99,-50],[-99,-54],[-107,-54]]},
	# Botany: potting soil in the glass house, poured slabs before it, staff cars.
	{"tint":"8a8f8c","pattern":CONCRETE,"soft":0.,"poly":[[80,-114],[128,-114],[130,-91],[78,-91]]},
	{"tint":"5b4d39","pattern":BALLAST,"soft":.5,"poly":[[90,-112],[120,-112],[120,-100],[90,-100]]},
	{"tint":"66803f","pattern":GRASS,"soft":2.2,"poly":[[98,-101],[114,-101],[119,-93],[109,-88],[95,-92]]},
	{"tint":"5b5d63","pattern":YARD,"soft":0.,"poly":[[111,-78],[150,-78],[152,-62],[137,-42],[112,-42]]},
	# The field: red track, mown stripes, the dug end.
	{"tint":"874d3d","pattern":CONCRETE,"soft":0.,"poly":ring(FIELD,20.,22.)},
	{"tint":"5f7040","pattern":GRASS,"soft":0.,"poly":ring(FIELD,20.,16.6)},
	{"tint":"6f7f49","pattern":GRASS,"soft":0.,"poly":[[-117,69.6],[-109,69.6],[-109,102.4],[-117,102.4]]},
	{"tint":"6f7f49","pattern":GRASS,"soft":0.,"poly":[[-101,69.6],[-93,69.6],[-93,102.4],[-101,102.4]]},
	{"tint":"6f7f49","pattern":GRASS,"soft":0.,"poly":[[-85,69.6],[-77,69.6],[-77,102.4],[-85,102.4]]},
	{"tint":"6a5139","pattern":BALLAST,"soft":1.3,"poly":[[-129,73],[-98,73],[-98,99],[-128,99]]},
	{"tint":"85837d","pattern":CONCRETE,"soft":0.,"poly":[[-143,54],[-52,54],[-52,63],[-143,63]]},
	# Union: racks on tar, a terrace in red.
	{"tint":"5e6066","pattern":YARD,"soft":0.,"poly":[[15,55],[38,55],[38,74],[24,74],[15,66]]},
	{"tint":"8a5f4f","pattern":COBBLE,"soft":0.,"poly":[[70,55],[100,55],[100,75],[70,75]]},
	{"tint":"6d7843","pattern":GRASS,"soft":.6,"poly":[[24,87],[52,90],[76,86],[94,90],[92,108],[60,96],[28,92]]},
	# Sit-in: the founder's circle and the trodden ring around it.
	{"tint":"77693f","pattern":GRASS,"soft":1.4,"poly":ring(Vector2(129,66),4.,15.)},
	{"tint":"999286","pattern":SLAB,"soft":0.,"poly":ring(Vector2(129,66),0.,7.4)},
	{"tint":"6d7843","pattern":GRASS,"soft":.8,"poly":[[113,-10],[130,-10],[135,4],[128,20],[113,16]]}]
var ENTRIES=[[-164,53],[-142,16],[-150,-40],[-157,-86],[-134,-120],[-92,-128],[-52,-103],[-2,-97],[38,-101],[72,-129],[122,-142],[157,-118],[159,-84],[142,-42],[131,-8],[151,22],[164,56],[150,100],[112,114],[62,96],[8,91],[-34,113],[-104,131],[-152,106],[-163,72]]
var HOLES=[[-46,-68],[-30,-40],[32,-42],[46,-66],[-10,-92],[60,-92],[88,-122],[126,-124],[146,-104],[150,-72],[128,-52],[118,-24],[124,8],[142,34],[160,60],[140,92],[118,104],[96,96],[70,90],[36,92],[0,84],[-20,58],[-26,96],[-50,66],[-60,120],[-120,126],[-148,96],[-140,64],[-104,38],[-140,30],[-106,-6],[-108,-32],[-150,-60],[-152,-92],[-124,-108],[-98,-104],[-96,-84],[-80,-66],[-46,-38],[-80,22],[-52,38],[-24,26],[24,24],[-20,-14],[22,-16],[48,2],[94,8],[96,-52],[50,-54],[96,34],[84,58],[46,58],[98,-20]]
var POSTS=[[-117,6],[158,68]]
var EVACS=[[-76,91],[124,-58],[86,70]]
var BLOCKS=[[-144,-72],[138,-114],[-157,82],[150,56],[106,-40],[-89,-24],[66,-104]]
var SHUT=[[-160,49],[158,-87],[-90,-124],[111,110],[-103,132]]

# ---- buildings -------------------------------------------------------------
var CORE=[[-60,-54,0,"CLASS A",7,0,1],[95.6,-30,90,"LABS",35,0,0],[-122,33.4,0,"GYM",36,0,1]]
var LOT=[64,35.6,0]
var SLOTS=[]
var MARK=[21,37.2,3]
# Halls one runs through: [x, y, degrees, half length, half depth, rooms, what].
var HALLS=[[-64,-22,0,14.,6.2,3,"stacks"],[-63,17,0,12.,5.,3,"reading"],[75,14,0,13.,5.4,3,"class"],[54,66.4,0,14.,5.4,3,"canteen"],[105,-106,0,15.,6.,1,"glass"]]

# A stadium shape: straights this long to both sides, ends of this radius.
static func ring(c,long,r,n=9):
	var out=[]
	for s in [1.,-1.]:
		for k in n+1:
			var a=-PI*.5+PI*k/n+(0. if s>0. else PI)
			out.append([snappedf(c.x+s*long+cos(a)*r,.01),snappedf(c.y+sin(a)*r,.01)])
	return out

func _init():
	draft()
	for v in HALLS:taken.append([Vector2(v[0],v[1]),v[3]+3.])
	for v in [[0,0,34.],[0,-50,20.],[71,-35,20.],[-118,-94,14.],[-114,-76,14.],[105,-94,12.],[128,-60,14.],[129,66,20.],[27,64,12.],[86,66,13.],[-97,86,26.],[-120,86,24.],[-74,86,24.],[-81,8,8.]]:taken.append([Vector2(v[0],v[1]),v[2]])
	for v in POSTS+EVACS:taken.append([Vector2(v[0],v[1]),8.])
	for v in CORE:taken.append([Vector2(v[0],v[1]),8.])
	taken.append([Vector2(LOT[0],LOT[1]),8.])
	SLOTS=[
		# North of the founders' road, facing the camera: offices and staff flats.
		{"take":3,"ids":[6,7,0,23],"at":row("Founders Way",140.,15.,-1,262.).slice(0,4)},
		{"take":1,"ids":[35,34],"at":[[50,-63,0,0]]},
		{"take":2,"ids":[0,1,0],"at":[[-104,-57,0,0],[-121,-59,6,0]]},
		{"take":1,"ids":[1,0],"at":[[-99.4,-96,90,0]]},
		{"take":2,"ids":[34,35,20],"at":row("Greenhouse Road",30.,15.,-1,48.).slice(0,1)+[[86,-113,0,0]]},
		{"take":2,"wide":true,"ids":[5,3,4],"at":[[-13,63,90,0],[-13,79,90,0]]},
		{"take":1,"ids":[5,23],"at":[[86,95,180,0]]},
		{"take":2,"ids":[6,11,0],"at":row("Science Drive",146.,16.,-1,196.).slice(0,2)},
		{"take":1,"ids":[11,6],"at":[[92,33,0,0]]},
		{"take":1,"ids":[7,23],"at":row("Residence Road",196.,15.,1,226.).slice(0,1)}]
	# Pavements run beside every road, under all that is painted later.
	for l in lines:
		if l[3]==TAR:GROUND.push_front({"tint":"8f9092","pattern":SLAB,"soft":0.,"poly":strip(l[2],l[1]+2.)})

func shapes():return [LAND,DECK_]

func height(p):
	if not PIT.has_point(p):return 0.
	var down=smoothstep(PIT.end.y,PIT.end.y-14.,p.y)
	# The way out beside the desk.
	if absf(p.y+43.)<1.9:down=minf(down,smoothstep(PIT.end.x,PIT.end.x-7.,p.x))
	return -DEPTH*down

# ---- places of the game ----------------------------------------------------
var CRATES=[[-14,40],[30,43]]
var SITES=[[-150,42],[-104,42],[-70,53],[-62,41],[14,42],[52,43],[88,44],[114,34],[114,60],[102,20],[113,-8],[100,-48],[112,-36],[84,-88],[52,-74],[-8,-73],[-60,-86],[-79,-60],[-95,-34],[-83,-30],[-96,14],[-134,-60],[-126,-104],[60,-110],[96,-124],[130,-98],[-150,96],[-122,112],[-70,112],[-34,66],[142,48],[136,86],[116,86]]
var PLACES=[[-64,-23],[-63,17],[75,14],[54,66],[105,-104],[71,-42],[-116,-83],[-126,-70],[-88,98],[-110,56],[118,72],[140,64],[31,69],[144,-68],[-44,-60],[42,-46],[-140,22],[154,34],[8,-95],[-60,30],[120,12],[-6,-28]]
var STACKS=[]
var OPEN=[[0,0,10.],[74,-12,7.],[-114,-76,7.],[104,-92,6.],[-78,88,8.],[28,58,4.],[86,68,7.],[129,49,5.],[126,-58,8.],[-60,-5,5.],[-30,38,6.],[-22,8,6.],[22,10,6.]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Quad: benches along the walks, bags left on the grass.
	["bench",-34,-12,90],["bench",-34,14,90],["bench",34,-14,-90],["bench",34,16,-90],["bench",-16,35.4,0],["bin",-34,22,0],["bin",34,-5,0],["bag",-24,20,40],["bag",18,22,90],["bag",-9,24,10],["papers",-20,24,0],["papers",12,18,0],["papers",24,2,0],["wheelchair",9,-9,160],["planter",-13,-35,0],["planter",13,-35,0],
	# Library: returns in trolleys, a desk under the awning.
	["trolley",-52,-11,70],["trolley",-76,-10,20],["trolley",-47,14,0],["cart",-70,-10.6,120],["papers",-58,-8,0],["papers",-72,6,0],["papers",-52,5,0],["bench",-66,31,0],["bench",-52,31,0],["planter",-46,-30,0],["bin",-47,-12,0],["bodies",-79,14,0],
	# Lecture court.
	["bench",52,2,90],["bench",52,14,90],["bench",62,-14,0],["bench",82,-14,0],["papers",70,-16,0],["papers",80,-10,0],["bin",92,-12,0],["planter",58,-14,0],["planter",90,-16,0],["dumpster",94,15,90],["genset",92,-48,0],["bag",66,-20,0],["bag",78,-20,60],
	# Dormitories: what flew out of the windows.
	["laundry",-124,-74,4],["laundry",-101,-72,90],["bench",-108,-67,0],["bench",-122,-68,0],["cart",-104,-80,40],["bodies",-126,-82,0],["bed",-112,-79.6,30],["bed",-106,-85,100],["tyres",-130,-68,0],["dumpster",-133,-62,60],["bikes",-96,-77,90],["embers",-116,-69,0],["court",-100.6,-59,0],
	# Botany.
	["hazmat",88,-97,20],["hazmat",122,-98,-30],["tank",124,-105,90],["cryo",82,-101,0],["cryo",84.6,-103,0],["coils",86,-119,0],["genset",98,-119,0],["vents",110,-120,0],["valve",124,-111,0],["pallets",94,-96.6,20],["crates",116,-91.6,0],["heap",100,-120,0,"5b4d39",1.4],
	# Field.
	["tractor",-122,76,20],["heap",-127,86,0,"6a5139",1.7],["heap",-126,93,0,"6a5139",1.4],["cart",-108,66,0],["flood",-119,63.6,20],["flood",-75,63.6,-20],["bench",-88,65,180],["bench",-106,65,180],["bodies",-104,75.6,0],["shed",-61,70,-40],["bin",-97,64.6,0],
	# Union.
	["planter",42,59,0],["planter",66,59,0],["bin",40,74.6,0],["dumpster",36,79,0],["bikes",20,75,30],["booth",98,59,-60],["cart",72,58,0],["mailbox",12,57,0],["papers",80,60,0],["papers",48,58,0],["trolley",70,62,80],
	# Sit-in.
	["genset",145,70,90],["trolley",120,58,20],["embers",122,71,0],["embers",137,73,0],["bags",114,45,-60],["hesco",146,46,60,3],["bodies",132,79,0],["bin",141,78,0],["papers",126,56,0],["papers",136,58,0],
	["car",118,40,40,"6b7a80"],["car",139,-52,80,"8b5344"]]
var EITHER=[
	[[["fleet",-52,44,92,2]],[["hulk",-52,44,90],["cone",-48,44,0]]],
	[[["truck",-104,-38,84]],[["container",-104,-38,84,"6a7f7a"],["crates",-98,-37,0]]],
	[[["fleet",98,40,20,0]],[["car",98,40,20,"8d8a7c"],["bag",96,38,0]]],
	[[["hulk",44,-88,10]],[["fleet",44,-88,8,4]]],
	[[["hesco",112,-20,90,3]],[["fleet",113,-22,90,3]]]]
const FILL=[
	[["papers"],["bag"],["bin"],["bench"],["oak"],["papers"]],
	[["papers"],["bench"],["planter"],["oak"],["bikes"],["papers"]],
	[["papers"],["planter"],["bin"],["bench"],["bikes"],["cone"],["oak"]],
	[["bag"],["papers"],["oak"],["bin"],["bikes"],["reeds","bush"],["bed"]],
	[["reeds","bush"],["cone"],["pallets"],["spool"],["reeds","bush"],["crates"],["papers"]],
	[["oak"],["reeds","bush"],["bag"],["bench"],["oak"],["cone"]],
	[["planter"],["bin"],["papers"],["bikes"],["bag"],["bench"],["oak"]],
	[["bag"],["papers"],["oak"],["bench"],["reeds","bush"],["cone"],["bags"]]]
var FENCES=[]
var DRUMS=[[-45,-32],[-83,-14],[92,-55],[48,-32],[-130,-84],[-98,-68],[126,-107],[118,-117],[81,-108],[-130,80],[-66,66],[36,58],[100,72],[143,78],[116,76],[134,-70],[114,-48],[-42,42],[70,30],[8,-88]]
# Trees in two avenues along the quad, and in rows where the lawns are.
var OAKS=[[-42,-14],[-42,10],[-42,26],[43,-16],[43,10],[43,26],[-30,-29],[30,-29],[-80,31],[-72,34],[-58,33],[-50,34],[50,6],[50,20],[-30,-92],[-20,-94],[-146,24],[-156,34],[-112,22],[-128,16],[-104,8],[-150,-52],[-154,-76],[-150,-104],[-126,-124],[-96,-120],[-62,-100],[74,-134],[100,-138],[130,-138],[152,-124],[158,-104],[148,-92],[118,2],[124,-4],[128,8],[142,16],[158,40],[162,72],[156,90],[138,104],[120,110],[98,104],[84,106],[66,92],[44,90],[24,86],[-6,90],[-30,102],[-46,118],[-70,126],[-122,122],[-144,108],[-162,90],[-162,64]]
var LAMPS=[[-146,44],[-120,43],[-96,42],[-72,42],[-48,42],[-10,42],[14,43],[40,43],[66,45],[92,45],[113,66],[112,38],[113,12],[111,-14],[100,-40],[99,-66],[84,-76],[58,-75],[34,-74],[4,-74],[-32,-75],[-60,-76],[-80,-70],[-83,-44],[-85,-18],[-85,14],[-92,-96],[-116,-111],[-138,-86],[-134,-56],[-108,-50],[70,-98],[84,-122],[108,-126],[132,-110],[130,-90],[-150,66],[-148,92],[-126,114],[-92,118],[-62,108],[-46,90],[-46,66],[124,24],[142,42],[144,70],[128,94],[4,66],[20,82],[48,79],[76,76],[-32,-20],[32,-20],[-33,28],[33,28]]

# Yards stay yards: the filler keeps out of these, [x, y, half width, half depth].
const QUIET=[[0,3,33,24],[71,-35,20,13],[-114,-75,15,9],[105,-93,18,5],[86,67,12,8],[27,64,10,9],[129,60,13,15],[126,-59,14,13],[-61,-6,17,5],[0,-31,16,6]]

# Groups with calm ground between them; paving stays barer than the green.
func calm(p):
	if ring_gap(p)<6. or QUIET.any(func(v):return absf(p.x-v[0])<v[2] and absf(p.y-v[1])<v[3]):return true
	var cell=(p/11.).floor()
	var v=absf(sin(cell.x*12.99+cell.y*78.23)*437.58)
	return v-floorf(v)<(.45 if absf(p.x)>112. or p.y>88. else .72)

# Metres outside the running track, negative on it.
static func ring_gap(p):
	var q=(p-FIELD).abs()
	return Vector2(maxf(0.,q.x-20.),q.y).length()-22.

func beyond(_p):return "town"
func furnish(b):Parts.furnish(b,self)
func edge(b):Parts.edge(b)
