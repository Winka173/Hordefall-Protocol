# About 355 x 255 m. See docs/progress/bunker.md.
extends "res://old/area_depot_base.gd"
# Underground Bunker. A town for ten thousand, cut into a mountain and lived in
# for eleven years. All of it is rock: the halls in ROOMS and the roads between
# them are taken out, and what is left becomes the wall, see carve(). In the
# middle the Well, the one shaft with daylight, and the great lift stuck in it.
# South-west Main Street, a small town under a painted sky, west the gardens
# under violet tubes, beyond them the round door that was opened from inside.
# North the station, north-east the war room, east the diesels and the stores,
# south the lake everybody drank from, south-east the dormitories and the
# tunnel somebody was still digging.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_bunker_parts.gd")
const Depot=preload("res://old/area_depot_parts.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const LIFT=Vector2(2,-17)
var START=[2,5]
var LAND=[[-54,119],[-62,123],[-84,119],[-116,113],[-140,103],[-166,101],[-177,86],[-179,50],[-167,32],[-161,22],[-165,-14],[-161,-44],[-131,-57],[-124,-72],[-116,-92],[-112,-116],[-94,-129],[-20,-131],[44,-129],[62,-135],[100,-138],[140,-136],[147,-112],[142,-90],[162,-71],[179,-52],[182,-20],[179,10],[171,28],[177,50],[182,76],[169,103],[134,109],[110,99],[94,99],[80,105],[78,119]]
var DECKS=[[[10,117],[16,117],[16,134],[10,134]]]
var WATER=[[[78,119],[-54,119],[-68,140],[-50,178],[70,180],[92,140]]]
var ROADS=[
	["Main Street",TAR,3.6,[[-240,68],[-166,67],[-138,65],[-104,60],[-70,57],[-34,58],[-4,55],[16,52],[44,58],[74,62],[104,62],[128,66],[150,66]]],
	["The Ring",TAR,3.2,[[2,-2],[-11,-7],[-16,-17],[-11,-27],[2,-32],[15,-27],[20,-17],[15,-7],[2,-2]]],
	["South Tunnel",TAR,3.4,[[2,-2],[1,14],[2,32],[-4,55],[-2,76],[4,96],[8,111]]],
	["North Tunnel",TAR,3.4,[[2,-32],[1,-50],[-4,-68],[-6,-86]]],
	["Station Street",TAR,3.2,[[-88,-84],[-60,-85],[-30,-86],[-6,-86],[20,-88],[42,-91],[66,-90],[84,-86],[100,-85],[112,-88]]],
	["Generator Road",TAR,3.2,[[84,-86],[90,-70],[88,-50],[86,-30],[84,-12],[80,10],[76,30],[74,62]]],
	["East Tunnel",TAR,3.4,[[20,-17],[38,-16],[60,-14],[84,-12],[112,-12],[134,-14],[154,-16],[182,-18],[240,-20]]],
	["Depot Road",TAR,3.,[[154,-16],[156,10],[150,28],[146,46],[146,66]]],
	["Upper Tunnel",PAVE,2.6,[[112,-88],[134,-76],[150,-56],[152,-36],[154,-16]]],
	["West Tunnel",TAR,3.4,[[-16,-17],[-36,-22],[-58,-29],[-86,-24],[-120,-16],[-140,-8]]],
	["Garden Tunnel",PAVE,2.6,[[-120,-16],[-122,6],[-128,26],[-134,44],[-138,65]]],
	["Sick Lane",TAR,3.,[[-58,-29],[-62,-50],[-66,-68],[-70,-84]]],
	["Water Tunnel",PAVE,2.4,[[-120,-16],[-118,-44],[-112,-66],[-100,-80],[-88,-84]]],
	["Lime Lane",PAVE,2.3,[[-104,60],[-88,42],[-62,33.5],[-30,33],[2,32]]],
	["Back Lane",PAVE,2.3,[[-104,60],[-88,78],[-64,85.4],[-30,86],[-1,81]]],
	["Pump Tunnel",PAVE,2.6,[[-138,65],[-133,84],[-112,99],[-80,107],[-44,111],[-14,110],[8,111],[34,110],[56,111],[66,99],[62,85]]],
	["Dorm Lane",PAVE,2.4,[[44,58],[47,74],[62,85],[90,83],[104,62]]]]
const WALKS=[]
# The halls: name, stripe on the wall, colour of the lamps, bare rock, outline.
const ROOMS=[
	["THE WELL","6f7f86","dfeaff",false,[[-26,-17],[-20,-34],[-6,-42],[12,-42],[26,-33],[31,-17],[26,1],[14,10],[-9,10],[-21,1]]],
	["MAIN STREET","5d8aa0","ffd9a0",false,[[-98,58],[-92,36],[-70,27],[-30,26],[6,28],[19,40],[20,66],[10,84],[-22,93],[-64,92],[-90,84]]],
	["THE GARDENS","5d8a4a","ff9ae0",false,[[-150,-40],[-128,-48],[-106,-45],[-98,-28],[-98,2],[-104,18],[-126,24],[-148,16],[-156,-12]]],
	["VAULT GATE","c39a3a","ffcf8a",false,[[-165,46],[-142,35],[-118,37],[-108,50],[-108,78],[-122,93],[-148,95],[-165,82]]],
	["THE STATION","a8412f","ffe6b8",false,[[-98,-114],[-92,-120],[-10,-122],[38,-118],[48,-104],[46,-82],[20,-74],[-30,-72],[-76,-74],[-94,-80]]],
	["COMMAND","3f7a94","8fd4ff",false,[[62,-104],[84,-116],[112,-115],[128,-100],[132,-72],[118,-58],[80,-58],[62,-72]]],
	["THE DIESELS","c37a2f","ffb765",false,[[54,-36],[76,-45],[104,-43],[118,-28],[118,2],[104,17],[74,17],[54,6]]],
	["DORMITORIES","7a6a8a","ffd0b0",false,[[38,46],[58,34],[94,34],[108,48],[110,74],[94,91],[56,92],[40,80]]],
	["THE DIG","7a6248","ffcf8a",true,[[122,48],[146,36],[168,46],[174,72],[162,95],[136,101],[120,86]]],
	["THE LAKE","3f8a8a","9fe4f2",false,[[-52,104],[-20,100],[24,100],[56,101],[74,110],[80,140],[52,162],[-36,162],[-64,138],[-60,116]]],
	["STORES","5f6646","ffe0a0",false,[[135,-54],[156,-62],[171,-48],[173,0],[163,19],[143,19],[134,2]]],
	["INFIRMARY","b9bdb4","cfe9ff",false,[[-88,-50],[-70,-62],[-46,-60],[-34,-46],[-33,-16],[-48,0],[-74,2],[-88,-12]]]]
# Tunnels nobody drives in: half width and line.
const RAILS=[[[-240,-111],[-98,-111],[40,-110],[62,-121],[90,-128],[240,-131]],[[-98,-106],[36,-106],[44,-109]]]
const SPURS=[[4.8,[[-240,-110],[-94,-110]]],[4.8,[[40,-110],[62,-121],[90,-128],[240,-131]]]]
var DISTRICTS=[
	{"name":"SERVICE TUNNELS","tint":"6a6860","pattern":CONCRETE,"at":[-60,-36],"poly":[[-420,-420],[420,-420],[420,420],[-420,420]]},
	{"name":"THE WELL","tint":"85837a","pattern":SLAB,"soft":0.,"at":[2,3],"poly":ROOMS[0][4]},
	{"name":"MAIN STREET","tint":"8a8578","pattern":SLAB,"soft":0.,"at":[-40,58],"poly":ROOMS[1][4]},
	{"name":"THE GARDENS","tint":"66716a","pattern":CONCRETE,"soft":0.,"at":[-122,-12],"poly":ROOMS[2][4]},
	{"name":"VAULT GATE","tint":"787870","pattern":CONCRETE,"soft":0.,"at":[-138,66],"poly":ROOMS[3][4]},
	{"name":"THE STATION","tint":"7a7870","pattern":SLAB,"soft":0.,"at":[-20,-92],"poly":ROOMS[4][4]},
	{"name":"COMMAND","tint":"606b70","pattern":STEEL,"soft":0.,"at":[94,-90],"poly":ROOMS[5][4]},
	{"name":"THE DIESELS","tint":"757062","pattern":CONCRETE,"soft":0.,"at":[86,-12],"poly":ROOMS[6][4]},
	{"name":"DORMITORIES","tint":"87806f","pattern":SLAB,"soft":0.,"at":[74,62],"poly":ROOMS[7][4]},
	{"name":"THE DIG","tint":"6a5a45","pattern":BALLAST,"soft":2.6,"at":[146,68],"poly":[[118,46],[146,32],[172,42],[178,72],[166,99],[136,105],[116,88]]},
	{"name":"THE LAKE","tint":"6f7a78","pattern":CONCRETE,"soft":0.,"at":[8,111],"poly":ROOMS[9][4]}]
const PLOTS=[]
var GROUND=[
	# Lawns of plastic grass between the houses of Main Street.
	{"tint":"6f8a45","pattern":GRASS,"soft":0.,"poly":[[-88,46],[-76,38],[-46,36],[-46,53],[-86,55]]},
	{"tint":"6f8a45","pattern":GRASS,"soft":0.,"poly":[[-44,36],[-8,35.6],[-9,51],[-44,54]]},
	{"tint":"6f8a45","pattern":GRASS,"soft":0.,"poly":[[-88,62],[-56,61],[-56,82],[-84,77]]},
	{"tint":"6f8a45","pattern":GRASS,"soft":0.,"poly":[[-42,62],[-9,60],[-7,79],[-42,82.6]]},
	# The bed of the railway, the wet floor under the racks, oil round the engines.
	{"tint":"4b4742","pattern":BALLAST,"soft":0.,"poly":[[-420,-114.6],[-98,-114.6],[-60,-114],[40,-113.4],[61,-124.4],[90,-131.4],[420,-134.4],[420,-127.4],[91,-124.6],[64,-117.4],[44,-104],[34,-103.4],[-98,-103.4],[-98,-107.4],[-420,-107.4]]},
	{"tint":"4d5a50","pattern":CONCRETE,"poly":[[-146,-38],[-128,-44],[-124,-24],[-150,-14]]},
	{"tint":"4d5a50","pattern":CONCRETE,"poly":[[-144,0],[-128,-6],[-128,18],[-144,12]]},
	{"tint":"54504a","pattern":CONCRETE,"poly":[[92,-36],[112,-34],[114,-20],[92,-20]]},
	{"tint":"54504a","pattern":CONCRETE,"poly":[[60,-36],[78,-38],[78,-21],[60,-21]]},
	{"tint":"8a5a4a","pattern":CONCRETE,"poly":[[80,-112],[108,-111],[108,-94],[80,-94]]}]
var BREACHES=[[-106,-110],[136,-129],[166,86],[-150,86],[-146,-34],[-88,-46],[40,-78],[121,-100],[166,-46],[70,113],[50,86],[-92,40]]
var POSTS=[[-126,82],[76,-65]]
var EVACS=[[20,2],[-116,60],[136,84]]

func _init():prepare()

# ---- the rock --------------------------------------------------------------
const CELL=3.
const WIDE=3.2           # walk on both sides of a road in a tunnel
var origin:=Vector2(-225,-180)
var wide:=152
var deep:=128
var field:PackedFloat32Array
var rough
static var dug={}

# Of every corner of a grid: how far it lies inside open ground, less than
# nought in the rock. Worked out once, the map is always the same.
func ways():
	if dug.is_empty():carve()
	field=dug.field
	rough=dug.rough
	super()

func carve():
	var f=PackedFloat32Array()
	f.resize(wide*deep)
	f.fill(-7.)
	var r=PackedByteArray()
	r.resize(wide*deep)
	# Plain typed loops: this runs over some hundred thousand pairs.
	for row in ROOMS:
		var poly:=PackedVector2Array(row[4].map(v2))
		var bare:bool=row[3]
		var n:=poly.size()
		var box:=within(poly,7.)
		for j in range(box.position.y,box.end.y):
			for i in range(box.position.x,box.end.x):
				var p:=origin+Vector2(i,j)*CELL
				var d:=INF
				for e in n:d=minf(d,Geometry2D.get_closest_point_to_segment(p,poly[e],poly[(e+1)%n]).distance_squared_to(p))
				d=sqrt(d)
				if not Geometry2D.is_point_in_polygon(p,poly):d=-d
				if bare:d+=1.1*sin(p.x*.37+p.y*.21)+.9*sin(p.y*.45-p.x*.19)
				var k:=j*wide+i
				if d>f[k]:
					f[k]=d
					r[k]=int(bare)
	var runs=lines.map(func(l):return [l[1]+WIDE,l[2]])+SPURS.map(func(v):return [v[0],Area.smooth(v[1].map(v2))])
	for v in runs:
		for i in v[1].size()-1:
			var a=v[1][i]
			var c=v[1][i+1]
			var box:=within([a,c],v[0]+7.)
			for y in range(box.position.y,box.end.y):
				for x in range(box.position.x,box.end.x):
					var p:=origin+Vector2(x,y)*CELL
					var d:float=v[0]-Geometry2D.get_closest_point_to_segment(p,a,c).distance_to(p)
					var k:=y*wide+x
					if d>f[k]:
						f[k]=d
						r[k]=0
	dug={"field":f,"rough":r}

# Corners of the grid no further than this from the points.
func within(points,far)->Rect2i:
	var box=Rect2(points[0],Vector2.ZERO)
	for p in points:box=box.expand(p)
	box=box.grow(far)
	var from=((box.position-origin)/CELL).floor().max(Vector2.ZERO)
	var to=((box.end-origin)/CELL).ceil().min(Vector2(wide-1,deep-1))
	return Rect2i(Vector2i(from),Vector2i(to-from)+Vector2i.ONE)

func gap(p):
	var q=(p-origin)/CELL
	var i=int(q.x)
	var j=int(q.y)
	if q.x<0. or q.y<0. or i>=wide-1 or j>=deep-1:return -7.
	var k=j*wide+i
	return lerpf(lerpf(field[k],field[k+1],q.x-i),lerpf(field[k+wide],field[k+wide+1],q.x-i),q.y-j)

func raw(p):
	var q=((p-origin)/CELL).round().clamp(Vector2.ZERO,Vector2(wide-1,deep-1))
	return rough[int(q.y)*wide+int(q.x)]==1

static var outlines=[]
func hall(p)->Array:
	if outlines.is_empty():outlines=ROOMS.map(func(row):return PackedVector2Array(row[4].map(v2)))
	for i in ROOMS.size():
		if Geometry2D.is_point_in_polygon(p,outlines[i]):return ROOMS[i]
	return []
func stripe(p):
	var row=hall(p)
	return row[1] if row else "9a8a55"
func lamp(p):
	var row=hall(p)
	return row[2] if row else "ff9a6a"

func outline_gap(p):return minf(super(p),gap(p)+1.)
func taken(p,r):return gap(p)<r*.62 or super(p,r)
func beyond(_p):return "bare"
func edge(_b):pass

# ---- buildings -------------------------------------------------------------
var CORE=[[-121.4,47.4,0,"GUARD",28,9,1],[65.6,2.6,0,"GENSET",23,20,0],[142.4,-33,0,"STORES",33,40,0]]
var LOT=[-50,71,180]
var SLOTS=[
	{"take":4,"ids":[0,1,0,5,1],"at":[[-80,46.4,0,0],[-66.6,46.8,0,0],[-53.4,46.8,0,0],[-27.4,46.8,0,0],[-14.8,45.6,0,0]]},
	{"take":4,"ids":[3,5,10,8,7],"at":[[-77,68.6,180,0],[-63,68.6,180,0],[-36,69.4,180,0],[-22,69,180,0]]},
	{"take":2,"ids":[3,10,15],"at":[[-48,-77.6,180,2],[-24,-77.6,180,2],[14,-79,180,2],[32,-81,180,2]]},
	{"take":1,"ids":[27,28],"at":[[72,-66.4,90,0],[72,-101,90,0]]},
	{"take":1,"ids":[33,31],"at":[[143.6,6,90,0]]},
	{"take":1,"ids":[17,15],"at":[[132,56,0,0],[158,50,-24,0]]},
	{"take":1,"ids":[24,1],"at":[[92,45.4,0,0],[60,79.6,180,0]]}]
var HALLS=[[60,45.8,0,10.4,4.4,"office",["mess","mess","office"]],[-62,-9.6,0,10.6,4.4,"hospital",["ward","ward","lab"]],[109.6,-71,0,8.6,4.2,"office",["office","office"]]]
var MARK=[-150,82,0]

# What only this place has: kind, place, degrees, then what the piece wants.
var PIECES=[
	["lift",[2,-17],0],["vault",[-152,47.6],24],
	["fan",[-50,27.2],0],["fan",[-109.6,-46],-8],["fan",[97,-43.6],-4],["fan",[-46,-120.4],1],["fan",[88,33.6],0],
	["engine",[69,-32],0,0],["engine",[69,-24.6],0,1],["engine",[102.4,-31],0,1],["engine",[102.4,-23.6],0,0],["engine",[101,1.4],0,0],["engine",[101,8.6],0,2],["board",[66,-39],14,true],["board",[110,-17.6],0,false],
	["platform",[-26,-100],0,1.,120.,5.2],["train",[-58,-111],0,0],["train",[-43.4,-111],0,1],["train",[-28.8,-111],0,0],["train",[14,-106],0,2],["train",[-90,-106],0,1],
	["plan_table",[94,-101.6],0],["screens",[96,-112],0],
	["drawers",[-74,-55.4],14],["borer",[161,76],-6],
	["vat",[-149.4,6],0],["vat",[-150,10.4],0],["vat",[-103,-30],0],["vat",[-103,-34.4],0],["vat",[-147,-8],0],
	["pumphouse",[30,104.6],0],["pumphouse",[-34,104.6],0],
	["tower",[-150,74],0],["tower",[-114,72],0]]

# ---- places of the game ----------------------------------------------------
var CRATES=[[-8,30],[10,30]]
var PLACES=[[-10,-36],[24,-26],[-84,52],[-40,44],[-46,74],[12,44],[-14,76],[-140,-30],[-110,10],[-136,14],[-144,60],[-118,88],[-84,-94],[-60,-94],[8,-94],[36,-96],[72,-84],[118,-90],[78,-108],[60,-18],[110,-34],[92,12],[62,72],[88,72],[88,40],[166,60],[140,92],[132,70],[60,106],[-50,107],[162,-30],[164,8],[-80,-40],[-44,-40],[-56,0]]
var BLOCKS=[[1,-54],[40,-16],[-36,-22],[-128,30],[74,26],[128,-80],[152,24],[-112,99],[-112,-66],[118,65],[28,54]]

var PROPS=[
	# The Well: they waited here with their luggage for a lift that never came.
	["bag",-6,2,0],["bag",-5.5,4.1,30],["bag",12,4,0],["bag",18.3,-3.2,0],["bag",-16,-4,40],["bag",24,-11.3,0],["bags",-18,-28,40],["bags",20,-32,-40],["barrier",10,0,20],["barrier",-10,0,-20],["bench",-22.6,-13.5,90],["bench",26.7,-11.6,-90],["bench",-10,6,0],["planter",-13.9,2.9,0],["planter",14.4,4.9,0],["planter",-20,-24,0],["planter",26,-22,0],["papers",-8.5,7.8,0],["papers",12,-38,0],["bodies",14,-36,0],["bodies",-12,-34,30],["bodies",24,-6,0],["wheelchair",-14,0,40],["trolley",8,7,0],["bin",-4,8.4,0],["genset",16.5,-36.3,0],["cable",10,-37,0],["fleet",-14.2,-32.8,30,1],["crates",24,-28,0],["pallets",-26.6,-24.2,0],["booth",11.4,7.1,180],["flood",-20,-8,60],["flood",26.5,-8.2,250],
	# Main Street.
	["planter",-86,53,0],["planter",-59.9,51.9,0],["planter",-34,53,0],["mailbox",-72.2,48.9,0],["mailbox",-47,53,0],["mailbox",-20,52.4,0],["hydrant",-87.3,66.2,0],["hydrant",-30,62.6,0],["bin",-56,62,0],["bin",-42,53,0],["bench",-40,48,0],["bench",-43,42,90],["bench",-48.2,67,90],["bench",-49,74,90],["swing",-40,40,0],["sandpit",-37,44,0],["trough",-49.6,70,0],["laundry",-78.9,42.4,0],["laundry",-56,38.6,0],["laundry",-22,38,0],["crops",-68,39,0,[3.4,1.8]],["crops",-32,39,0,[3.4,1.8]],["crops",-74,77,0,[3.4,1.8]],["bikes",-90,50,90],["bikes",-28,76,0],["cart",-45.2,63.4,0],["trolley",-12,64,30],["car",-84,62.2,4,"8f3f30"],["car",-26,63.6,-4,"6f7f86"],["fleet",12,60,10,2],["shed",-90.1,69.4,20],["shed",-12,76,0],["papers",-50.3,53.3,0],["papers",-24.4,53.1,0],["bodies",-66.5,61.8,0],["bodies",-12.2,61.2,30],["bodies",-45,46,0],["bed",-72.1,49.4,0],["embers",-47.3,53.2,0],["barrier",-90.5,53.9,80],["barrier",15,47.9,90],["bags",11.4,56.5,90],["picket",-60,40,0],["picket",-73,40,0],["picket",-20.6,40.5,0],["hedge",-84.3,75.3,-20,3.4],["hedge",-58,79,0,3.4],["hedge",-30,79,0,3.4],["flagpole",-49.6,78,0],["dumpster",-16.4,79.1,0],["crates",-66,30,0],["genset",-33.6,29.2,0],["vents",-17.7,38.4,0],["ruin",10,74,20],["bag",-7.6,68.3,0],
	# The gardens.
	["trough",-114.7,-10.9,0],["trough",-116.4,-0.6,0],["valve",-143.4,-3.6,0],["pallets",-116.6,14.5,0],["crates",-113.5,15.6,0],["crates",-131.1,20.1,0],["cart",-123.4,-28.1,0],["trolley",-124.4,-21.1,90],["bodies",-125.5,-4.3,0],["bodies",-114.2,-40.4,0],["hazmat",-134.4,-15.4,0],["genset",-104,10,0],["tank",-129,-45.1,8],["cable",-128.6,11.6,90],["flood",-126,-26,60],["flood",-126.6,4.5,120],["heap",-111.1,-43.4,0,"5b4a36",1.2],["trolley",-116.2,4.7,0],
	# Vault gate: the last stand faces inwards.
	["bags",-146,60,90],["bags",-146,72,90],["bags",-128,58,80],["bags",-128,72,100],["hesco",-124.6,55.8,90,3],["hesco",-118,76,90,3],["trap",-141.2,58.9,0],["trap",-141.5,71.7,0],["barrier",-159.6,62.7,90],["barrier",-122,68,90],["bodies",-149.3,70.4,0],["bodies",-142.9,56.2,30],["bodies",-132.5,70.4,0],["bodies",-125.7,69.1,0],["bodies",-119.5,67.6,0],["shells",-144,76,0],["shells",-122.2,57.9,0],["crates",-115.2,51,0],["crates",-151.9,88.9,0],["genset",-122,88,0],["wire",-163.4,57.4,80,3],["wire",-160,76,100,3],["flood",-150.3,43.5,140],["flood",-121.9,76.9,240],["container",-138,88,0,"5f6248"],["pallets",-111.6,52,0],["scrap",-154.9,44.2,0],["embers",-130.6,77.1,0],["fleet",-107.9,65,8,4],["cone",-154,70.7,0],["cone",-153.1,56.7,0],
	# The station.
	["bench",-70,-98,0],["bench",-54.6,-97.5,0],["bench",-30,-98,0],["bench",-14,-98,0],["bench",11.4,-97.5,0],["bag",-66,-99,0],["bag",-50,-100,20],["bag",-36.6,-98.5,0],["bag",-10,-100,0],["bag",6,-100.3,0],["bag",20,-99,0],["bag",-41,-96,0],["wheelchair",-46.6,-98.5,40],["wheelchair",-20,-100,0],["bodies",-60,-101,0],["bodies",0,-99,0],["bodies",-80,-90,0],["bodies",24.9,-95.9,0],["papers",-22.9,-102.2,0],["papers",-64,-94,0],["papers",11.4,-94.9,0],["trolley",-34,-95,0],["bin",-76,-97,0],["bin",17.1,-97.8,0],["booth",-74,-93,0],["booth",-46,-93,0],["booth",-4,-93,0],["booth",24.8,-93,0],["planter",-60,-92.4,0],["planter",-16,-92.4,0],["planter",12,-92.4,0],["barrier",-52,-91.6,0],["barrier",-38,-91.6,0],["barrier",-29.5,-91.9,0],["trolley",-68,-92,0],["ties",-10,-117,0],["ties",24,-114,0],["spool",0,-117,0],["cable",-72,-116,0],["crates",-84,-116,0],["crates",34,-112,20],["hulk",-6,-106,90],["genset",-63.7,-80.2,0],["tent",-80,-79,0,"8a7a45"],["tent",-36,-77,0,"6f7f62"],["bed",-62,-77,0],["laundry",-73.5,-77.3,0],["embers",-73.3,-79.3,0],["fleet",38,-84,60,3],["dumpster",2,-79,0],["flood",-88,-96,100],["flood",38,-98,250],["vents",28,-117,0],
	# Command.
	["trolley",84,-103,30],["genset",74,-94,0],["cable",86,-98,0],["cable",102,-99,70],["bags",70,-94,60],["bags",70,-85,90],["barrier",74,-82,80],["bodies",88,-97,0],["bodies",101,-104,30],["bodies",82.6,-90.6,0],["papers",92,-96,0],["papers",100,-96,0],["papers",106.1,-91.1,0],["bin",108,-108,0],["dish",116,-104,-60],["dish",120,-96,-60],["trolley",80,-108,0],["crates",70,-78,0],["crates",115.4,-80.4,0],["pallets",94,-62,0],["spool",124,-76,0],["bench",100,-79,0],["bench",116,-78,0],["planter",98,-64,0],["planter",120,-66,0],["flood",83.1,-107.8,60],["flood",112,-98,240],["flagpole",82,-112,0],["flagpole",110,-112,0],["container",83.4,-73.4,90,"5f6248"],["vents",93.7,-59.5,0],["embers",104,-93,0],["shells",67.2,-85.1,0],
	# The diesels.
	["pipes",79.4,-39.5,0],["pipes",100.1,-38,0],["valve",96,-18.6,0],["valve",76,-18.6,0],["tank",55.5,-10.1,0],["tank",106.3,-4,90],["tank",112,3.5,90],["spool",63.6,-18.1,0],["spool",92.5,-6.3,0],["cable",92,-28,90],["cable",78,-28,90],["puddle",69,-28,0,"231f22",1.8],["puddle",102,-27,0,"231f22",2.],["puddle",101,5,0,"231f22",1.6],["puddle",90.4,-7.7,0,"231f22",1.4],["crates",112,-28,0],["crates",92,14,0],["pallets",74,12,0],["tyres",74,15,0],["dumpster",100,14,0],["bodies",92,-34,0],["bodies",76.3,-4.1,0],["bodies",109.8,-6.8,30],["hazmat",94,-24,0],["genset",58,-26,0],["genset",112,-22,0],["fleet",92.8,0.5,4,1],["cone",78.5,-20.3,0],["cone",92,-18,0],["cone",73.3,-1.9,0],["barrier",59.4,-9.9,0],["barrier",116.1,-19,30],["flood",58,-34,40],["flood",114.1,-1.1,240],["vents",60,-4,0],["scrap",104.5,12.3,0],["embers",106,-20,0],["bin",76,4,0],
	# Dormitories.
	["bin",58,54,0],["bin",90.8,55,0],["bench",62,53.4,0],["bench",70.4,52.3,0],["bench",86,53.4,0],["bikes",54.3,47.9,30],["laundry",56.1,66.9,0],["laundry",84,79,0],["laundry",102.7,73.3,80],["laundry",50,68,90],["bag",60,56,0],["bag",71,66.9,0],["bag",90.1,66.9,0],["bag",82.6,55.4,0],["wheelchair",66,56,20],["cart",94,56,0],["trolley",54,52,0],["bodies",64.1,66.9,0],["bodies",79,66.9,0],["bodies",98.6,45.4,0],["bodies",56.3,77.8,30],["papers",69.9,56.9,0],["papers",90.6,75.4,0],["trolley",92.1,40.9,0],["trolley",54.1,38.9,0],["planter",48,52,0],["planter",98,54,0],["sandpit",98.8,81,0],["swing",94,86,0],["crates",50,84.7,0],["pallets",54,87.7,0],["genset",104,50,0],["dumpster",102,54,20],["barrier",39.4,61.9,80],["bed",96,50,30],["bed",57.5,88.8,0],["bed",62.5,80.8,0],["tent",78.4,80.9,0,"8f6a4a"],["embers",69.7,90.6,0],["flood",50.8,54.4,60],["shed",44,50,30],
	# The dig.
	["heap",150,88,0,"5d4d3c",1.8],["heap",142,94,40,"6a5844",1.6],["heap",166,58,0,"5d4d3c",1.6],["heap",128,78,0,"6a5844",1.4],["heap",154,50,0,"5d4d3c",1.3],["boulder",168,64,0],["boulder",156,92,0],["boulder",131.4,91.1,0,.6],["boulder",124,60,0],["boulder",160,52,0,.6],["logs",135.4,60.5,0],["logs",135.4,76.5,0],["ties",142,80,0],["ties",150,82,0],["ties",134.8,89,0],["pipes",154.9,58.5,40],["spool",140,72,0],["cable",148,74,0],["genset",128.6,61.4,0],["genset",154,70,0],["crates",123.3,70.4,0],["pallets",131.9,76.7,0],["fleet",138,48,60,1],["wire",152,44.7,20,3],["barrier",136.7,71.1,80],["cone",150,70,0],["cone",153,64,0],["bodies",156,66,0],["bodies",146,84,0],["scrap",163.1,86.2,0],["tank",133.3,46.4,30],["flood",140.6,57.4,60],["flood",152.1,78.9,100],["shed",160,60,-20],["tyres",124,72,0],["hazmat",150,54,0],
	# The lake.
	["bench",-10,115.6,0],["bench",0,115.6,0],["bench",24,115.6,0],["bench",44,115.6,0],["boat",-20,114.8,8,"5b6b52"],["boat",36,115,-6,"9b4b34"],["boat",51.5,116.8,10,"3f6a78"],["valve",22,103,0],["valve",38,103,0],["valve",-42.6,104.5,0],["pipes",46,104,0],["pipes",-14,103,0],["tank",54.1,103.9,0],["tank",-46.9,105.2,0],["bodies",-6.5,114.8,0],["bodies",15.9,114.9,0],["bodies",48,107,0],["hazmat",12.4,115.3,0],["trolley",8,115.4,0],["bin",25.8,105.7,0],["crates",-24,104,0],["crates",58.6,103.4,0],["pallets",20,106,0],["planter",-26.9,103.8,0],["planter",37.4,106.1,0],["barrier",-45.2,115,80],["genset",-40,107,0],["flood",-4,104,120],["flood",58.8,115,240],["spool",50.7,106.8,0],["puddle",11.4,105.1,0,"3d5558",1.8],["puddle",-19.9,105.9,0,"3d5558",1.5],["bag",4.3,114.9,0],["cart",30,114,0],
	# Stores.
	["crates",164.9,-7.7,0],["crates",166.3,-25.5,0],["crates",141,-46,0],["pallets",145,-49,0],["pallets",163.8,-29.4,0],["pallets",160,-52,0],["shells",146,-24,0],["shells",169.7,-7.5,0],["container",162.5,11.7,90,"5f6248"],["container",146.7,15.3,0,"6b6a4c"],["genset",138,-20,0],["bags",144.5,-19.3,0],["barrier",144.7,-9.3,90],["barrier",147.4,-21.5,90],["bodies",165.8,-32.7,0],["bodies",145,-5.9,0],["fleet",147,12,4,1],["cone",160.6,3.4,0],["flood",138.5,-24.3,60],["hesco",139.8,-8.7,90,3],["tyres",162,2,0],["dumpster",168,-4,0],["papers",148.5,-26.3,0],["spool",168,-40,0],
	# Infirmary.
	["bed",-80,-46,10],["bed",-77,-46.6,8],["bed",-74,-47.2,12],["bed",-51.2,-53.5,0],["bed",-48.2,-53.5,0],["bed",-45.2,-53.5,0],["bed",-56,-44,0],["bed",-47.1,-40.3,0],["bed",-41.6,-45.4,0],["trolley",-72.4,-51.8,0],["trolley",-68.4,-59.4,0],["hazmat",-72,-42,0],["hazmat",-69.2,-39,30],["wheelchair",-54,-38,0],["wheelchair",-76,-34,60],["bodies",-82,-40,0],["bodies",-79,-36,20],["bodies",-46,-36,0],["trolley",-50,-40,0],["trolley",-67.3,-43.8,30],["cryo",-55,-54,0],["cryo",-50.3,-56.8,20],["genset",-84,-32,0],["tank",-42,-40,90],["bench",-76,-18.6,0],["bench",-48,-16.4,0],["bench",-60,-1.6,0],["planter",-74,-2,0],["planter",-50,-2,0],["bin",-44,-14,0],["bag",-44,-10,0],["bag",-78,-12,0],["papers",-64,-34,0],["papers",-50.1,-32.6,0],["flood",-84,-20,100],["flood",-38,-44,220],["fleet",-79,-8.1,20,2],["crates",-40.3,-12.7,0],["tent",-81.7,-49.5,60,"bda880"],
	# What was left in the tunnels.
	["cone",40,-11,0],["cone",49.6,-19.7,0],["bodies",53.1,-19.8,0],["bag",-29.5,-15.3,0],["bodies",-33.6,-26.1,0],["barrier",4.5,-54.3,0],["papers",-6.1,-59.1,0],["bodies",0.8,-65.9,0],["crates",121.4,-7.9,0],["pallets",129.4,-17.5,0],["bag",5.9,20.9,0],["bodies",6.4,24.5,0],["wheelchair",-3.2,21,0],["crates",-98.2,-27.3,0],["bodies",-96.1,-17.1,0],["pallets",92.4,-49.7,0],["bodies",84,-51.3,0],["bag",26.1,48.9,0],["bodies",30,59,0],["trolley",32,51,0],["bed",71.6,29.9,0],["bodies",80.7,26.4,0],["puddle",-127.4,38.3,0,"3d5558",1.4],["bodies",-124.6,38.4,0],["bodies",-81.2,110.9,0],["puddle",-94.1,108.5,0,"3d5558",1.6],["crates",-73.6,103.9,0],["genset",154.5,27.8,0],["bodies",144.8,31,0],["crates",53.8,-95.3,0],["bodies",52,-87.2,0],["bag",-59.3,-59.8,0],["bodies",-70.5,-68.2,0],["bags",109.7,67.6,90],["bodies",111.9,58.4,0]]
var EITHER=[
	[[["fleet",7,16,4,2]],[["barrier",5.9,10.9,0]]],
	[[],[["crates",32.5,-12.3,0],["bodies",32,-11,0]]],
	[[["fleet",-26,-28,70,1]],[["bed",-22.8,-23.3,0],["bed",-17.6,-26.2,20]]],
	[[["scrap",133.5,-9.6,0]],[["pallets",130.1,-9.1,0],["cone",134.1,-10,0]]],
	[[["cart",-82.9,53,0]],[["trolley",-80,51,20],["bag",-78,51,0]]],
	[[],[["container",80,-60,0,"7a4636"]]]]
var STACKS=[]
var OPEN=[[2,5,4.],[20,2,4.],[-116,60,4.],[136,84,4.],[-40,46,2.6],[-49,70,2.6],[-120,-26,2.6],[-138,66,4.],[-40,-94,2.],[94,-92,3.],[86,-14,3.],[74,57,3.],[146,68,4.],[10,107,3.],[154,-14,4.],[-60,-40,3.]]
const FILL=[
	[["crates"],["pallets"],["bag"],["cable"],["spool"],["bodies"],["cone"]],
	[["bag"],["planter"],["bench"],["bag"],["papers"],["barrier"],["wheelchair"]],
	[["hedge",3.4],["planter"],["bench"],["reeds","bush"],["oak"],["bin"],["laundry"],["oak"]],
	[["trough"],["pallets"],["crates"],["trolley"],["bin"],["pipes"]],
	[["crates"],["trap"],["bags"],["barrier"],["shells"],["pallets"],["bodies"]],
	[["bag"],["bench"],["bin"],["papers"],["bag"],["planter"],["bodies"]],
	[["cable"],["crates"],["papers"],["genset"],["bodies"],["planter"]],
	[["pipes"],["spool"],["valve"],["pallets"],["cone"],["puddle","231f22",1.4],["tyres"]],
	[["bed"],["laundry"],["bag"],["bench"],["crates"],["bed"],["bin"]],
	[["heap","5d4d3c",1.4],["boulder",.6],["logs"],["ties"],["boulder"],["cone"],["spool"]],
	[["pipes"],["valve"],["puddle","3d5558",1.5],["crates"],["bench"],["planter"]]]
var FENCES=[]
var DRUMS=[[-20,-30],[22,-34],[-68.9,31.2],[-88.6,73.1],[-104,14],[-134,-42],[-146.5,53.8],[-140,84],[-111,56],[-88,-112],[36,-114],[-55.9,-75.1],[66,-80],[122,-90],[61.1,-37.3],[80,-22],[95,-37],[113.1,-19.1],[96,12],[59.7,7.3],[106,56],[46.3,82.5],[126,56],[146,92],[164,66],[-26,107],[56,107],[138,-50],[166,-30],[166,4],[-86,-16],[-40.1,-51.1],[46,-10],[-20.6,-13.5],[122.8,-18]]
var OAKS=[[-87.1,49.9],[-60,44],[-46,40],[-34,49],[-8,40],[-56,72],[-42,68],[-84,72],[-14,66],[-27.8,81.5]]
var GROVES=[]

const ARMOUR=[[-128.8,52.4,70,"mrap",3],[-120,82,20,"apc",1],[-154,60,96,"army",3],[8,40,20,"van",1],[-91.2,63,80,"hatch",3],[-18,62.6,88,"taxi",3],[-50,64,92,"sedan",1],[-74,52,90,"wagon",3],[44.3,-20,88,"army",1],[112,-4,96,"box",1],[80,38,4,"jeep",1],[160,-38,0,"tank",1],[-45.2,-31.6,100,"van",3],[0,64,10,"moto",1],[7.2,91.3,170,"quad",1],[-142,-14,60,"quad",1]]

func furnish(b):
	Parts.rock(b)
	super(b)

func grounds(b):
	for v in ARMOUR:
		if Kit.Garage.FOOT.has(v[3]):Kit.vehicle(b,v)
	for v in RAILS:P.track(b,v)
	# Blast doors where the tunnels begin.
	for v in [[1,17,"MAIN STREET"],[1,-46,"STATION"],[36,-16,"POWER"],[-32,-21,"INFIRMARY"],[-94,-22,"GARDENS"],[-129,30,"GATE"],[-104,60,""],[88,-54,"COMMAND"],[78,22,"DORMS"],[126,-13,"STORES"],[28,55,"DORMS"],[114,64,"DIG"],[1,96,"LAKE"],[56,-91,"COMMAND"],[-65,-66,"STATION"]]:Parts.door(b,Vector2(v[0],v[1]),0.,v[2])
	# Racks fill the gardens but for the aisles, bunks and shelves stand in rows.
	var n=0
	for j in 17:
		for i in 7:
			var p=Vector2(-148.+i*7.3,-42.+j*3.7)
			if gap(p)<3.8 or b.area.road_gap(p)<1.4 or Kit.hash_(i,j)<.07:continue
			n+=1
			Parts.grow(b,p,0.,n)
	for j in 3:
		for i in 8:
			var p=Vector2(55.+i*5.4,69.4+j*3.6)
			if b.area.road_gap(p)<1.2 or Kit.hash_(i,j+3.)<.1:continue
			Parts.bunks(b,p,0.,i+j)
	for j in 8:
		for i in 2:
			var p=Vector2(161.+i*7.4,-49.+j*5.6)
			if gap(p)<3.6 or b.area.road_gap(p)<1.6 or absf(p.y+17.)<5.:continue
			Parts.shelf(b,p,0.,i*3+j)
	# The town's horizon is painted on boards along the wall.
	for v in [[[-91,38],[-70,28.6]],[[-70,28.4],[-54,28]],[[-46,27.8],[-30,27.4]],[[-29,27.4],[-3,28.6]]]:Parts.sky(b,v2(v[0]),v2(v[1]))
	Fort.jetty(b,Vector2(13,118),Vector2(13,133),5.4)
	# The floors say where to go.
	for r in 3:
		var tint=["a8412f","c39a3a","5d8a4a"][r]
		for i in 40:
			var a=i*TAU/40.
			var from=LIFT+Vector2.from_angle(a)*(19.4+r*.5)
			var to=LIFT+Vector2.from_angle(a+TAU/40.)*(19.4+r*.5)
			if gap(from)>1. and gap(to)>1. and b.area.road_gap(from)>.3 and b.area.road_gap(to)>.3:Kit.paint(b,from,to,.26,tint)
	M.words(b,Vector2(-7,7.4),0.,"LEVEL 25",Kit.YELLOW,1.5)
	M.words(b,Vector2(94,-95),0.,"DEFCON 1",Kit.RED,1.6)
	M.words(b,Vector2(-26,-95.2),0.,"MIND THE GAP",Kit.YELLOW,1.2)
	M.words(b,Vector2(10,108),0.,"DO NOT DRINK",Kit.RED,1.4)
	M.words(b,Vector2(-138,76),0.,"STAY INSIDE",Kit.RED,1.6)
	Kit.frame(b,Vector2(94,-101.6),0.,Vector2(6.4,5.),.2,Kit.YELLOW)
	for v in [[69,-32],[69,-24.6],[102.4,-31],[102.4,-23.6],[101,1.4],[101,8.6]]:Kit.frame(b,Vector2(v[0],v[1]),0.,Vector2(6.,2.5),.16,Kit.YELLOW)
	for v in [[-74,56,.03],[-40,58,0.],[-4,64,PI*.5]]:M.zebra(b,Vector2(v[0],v[1]),PI*.5+v[2],6.)
	M.hatch(b,Vector2(-154,66),PI*.5,Vector2(5.,1.4),Kit.YELLOW)
	M.parking(b,Vector2(158,10),0.,2,.4,3.4,6.)
	M.booth(b,Vector2(-124,65),0.,4.2,.9,"CHECK")
	M.booth(b,Vector2(168,-17.4),0.,4.,.2,"STOP")
	M.jersey(b,[[-112,56],[-108,50]],[])
	Kit.stains(b,Vector2(86,-22),1.)
	Kit.stains(b,Vector2(150,76),2.)
	Kit.marquee(b,Vector2(-49,-47.4),0.,Vector2(5.2,4.6),"c3c6bd",true)
	Kit.pad(b,Vector2(20,2),0.,4.6)
	for v in [[-40,46,"ffd9a0",5.,7.],[-49,70,"ffd9a0",5.,7.],[158,76,"ffb765",3.,6.],[146,62,"ffb765",3.,5.],[13,124,"9fe4f2",2.,6.],[-30,117,"9fe4f2",2.,5.],[50,117,"9fe4f2",2.,5.],[-50,-47,"cfe9ff",3.,5.],[-74,-52,"9fe4f2",2.,5.],[74,48,"ffd0b0",3.,5.],[88,74,"ffd0b0",3.,5.],[66,74,"ffd0b0",3.,5.]]:Own.light(b,"glow",Vector2(v[0],v[1]),0.,v.slice(2))
