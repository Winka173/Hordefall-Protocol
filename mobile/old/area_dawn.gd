extends RefCounted
# Dawn Field. Two runways cross beside the landing point and reach out of the
# field like arms, so the outline is a star. Hangars and the tower look down on
# the apron, the garrison lives north-east, fuel burns in the loop of the south
# taxiway, one transport lies broken in the south-west and the old stands with
# their earth banks fill the west.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://old/area.gd")
const Parts=preload("res://old/area_dawn_parts.gd")
const Camp=preload("res://old/area_dawn_camp.gd")
const Garage=preload("res://old/garage.gd")
const Kit=preload("res://old/area_modern.gd")
# Concrete, panels and glass on every plot.
var MODERN=true
var START=[-57,82]
var LAND=[[-166,-20],[-169,-52],[-158,-76],[-138,-85],[-116,-79],[-104,-92],[-94,-106],[-80,-128],[-62,-141],[-34,-147],[-6,-143],[24,-148],[56,-143],[72,-149],[90,-155],[110,-153],[126,-147],[130,-128],[122,-112],[124,-98],[140,-89],[153,-68],[151,-40],[140,-26],[147,-12],[138,8],[123,16],[123,34],[132,42],[138,62],[133,77],[139,100],[131,128],[108,144],[64,147],[32,141],[20,124],[12,113],[-2,121],[-24,128],[-44,124],[-64,132],[-92,128],[-118,112],[-134,92],[-138,70],[-142,52],[-156,42],[-167,20]]
const PAD=[[-4,-3],[4,-3],[4,3],[-4,3]]
var WATER=[]
const TURN=0.
# The furrow the transport cut before it broke.
const FURROW=[[-108,86],[-92,75],[-80,66]]
var ROADS=[
	["Runway 08",TAR,8.5,[[-125,47.9],[-90,38.8],[-60,30.9],[-30,23.1],[0,15.3],[30,7.5],[60,-.3],[90,-8.2],[119,-15.7]]],
	["Runway 14",TAR,6.5,[[-93,-73],[-68.2,-40],[-45.6,-10],[-23,20],[-.5,50],[22,80],[34.7,97]]],
	["Main Gate Road",TAR,4.,[[106,-188],[98,-162],[88,-138],[80,-118],[75,-100],[70,-82],[66,-66],[60,-46],[57,-32],[58,-20]]],
	["South Taxiway",TAR,3.6,[[74,-4],[82,12],[76,32],[58,48],[34,55],[4.8,57]]],
	["Hangar Road",TAR,3.4,[[66,-66],[40,-64],[10,-61],[-20,-62],[-46,-64],[-62,-58],[-75.7,-50]]],
	["Crash Road",TAR,3.6,[[-80,178],[-73,150],[-67,122],[-62,102],[-56,82],[-45,60],[-37,40],[-32,23.6]]],
	["North Taxiway",PAVE,4.,[[-62,-31.8],[-46,-22],[-26,-13],[0,-10],[30,-13],[56,-20],[72,-20],[84,-6.6]]],
	["Garrison Loop",TAR,3.,[[66,-66],[82,-74],[100,-70],[110,-54],[106,-34],[92,-25],[72,-20]]],
	["West Gate Road",TAR,3.6,[[-200,-17],[-172,-14],[-150,-12],[-134,-10],[-118,-7],[-98,-4],[-74,-5],[-43.4,-7]]],
	["Depot Road",TAR,3.4,[[172,72],[152,64],[136,58],[118,54],[98,46],[76,32]]],
	["Patrol North",SOIL,2.,[[-88,-66],[-103,-52],[-111,-30],[-113,-6.4]]],
	["Patrol West",SOIL,2.,[[-113,-6.4],[-114,12],[-112,30],[-110,44]]],
	["Patrol South",SOIL,2.,[[-110,44],[-110,62],[-102,82],[-86,94],[-60,95]]],
	["Notch Path",SOIL,1.7,[[-52,74],[-34,76],[-16,72],[2,66],[9,62.7]]],
	["Patrol East",SOIL,2.,[[93,-9],[106,4],[108,24],[110,40],[108,50]]],
	["Dump Track",SOIL,2.,[[24.3,83],[42,82],[64,83],[84,76],[94,62],[98,46]]],
	# Thin lines inside the runways keep the street's lane paint off them.
	["Centre 08",TAR,.2,[[-125,47.9],[-60,30.9],[0,15.3],[60,-.3],[119,-15.7]]],
	["Centre 14",TAR,.2,[[-93,-73],[-45.6,-10],[-.5,50],[34.7,97]]],
	["Terminal Road",TAR,3.6,[[85,-126],[60,-121],[30,-122],[0,-123],[-30,-122],[-58,-116],[-78,-98],[-90,-80]]],
	["Battery North",PAVE,2.6,[[-126,-9],[-131,-28],[-138,-48],[-130,-65],[-112,-69],[-95,-71]]],
	["Battery South",PAVE,2.6,[[-140,-11],[-149,8],[-146,30],[-131,46]]],
	["Track Lane",PAVE,2.4,[[33.4,98],[31,114],[38,130],[60,134],[92,133],[114,126],[121,108],[122,84],[119,56]]],
	["Burial Path",SOIL,2.,[[-57,98],[-36,102],[-10,102],[10,97],[25,88]]]]
var DISTRICTS=[
	{"name":"LANDING ZONE","tint":"8a7f4c","pattern":GRASS,"at":[0,-4],"poly":[[-200,-200],[200,-200],[200,200],[-200,200]]},
	{"name":"HANGAR ROW","tint":"8d8c86","pattern":YARD,"at":[4,-22],"poly":[[-50,-24],[-30,-17],[0,-14],[30,-17],[53,-23],[56,-44],[62,-66],[58,-88],[-56,-88],[-64,-74],[-54,-44]],"soft":0.},
	{"name":"GARRISON","tint":"85806f","pattern":CONCRETE,"at":[88,-44],"soft":0.,"poly":[[62,-20],[61,-44],[66,-62],[62,-72],[60,-88],[66,-92],[76,-118],[88,-150],[92,-160],[134,-160],[136,-126],[128,-112],[146,-94],[160,-66],[158,-38],[140,-26],[112,-28],[92,-22],[76,-17]]},
	{"name":"FUEL FARM","tint":"7e7870","pattern":CONCRETE,"at":[49,31],"poly":[[12,56],[14,24],[40,16],[72,6],[78,13],[75,31],[57,47],[34,54]],"soft":0.},
	{"name":"LAST TRANSPORT","tint":"7d7446","pattern":GRASS,"at":[-72,53],"poly":[[-160,60],[-125,57],[-60,41],[-32,34],[-16,42],[2,64],[12,78],[20,104],[14,118],[-4,160],[-160,160]]},
	{"name":"MISSILE STANDS","tint":"85804c","pattern":GRASS,"at":[-80,-6],"poly":[[-160,56],[-126,38],[-60,21],[-34,14],[-50,-8],[-74,-38],[-98,-72],[-100,-150],[-160,-150]]},
	{"name":"TRIAGE TRACK","tint":"7f7a70","pattern":SLAB,"soft":0.,"at":[74,112],"poly":[[24,64],[36,58],[60,51],[78,37],[98,49],[126,55],[150,62],[156,100],[140,160],[24,160],[18,126],[26,104],[40,94],[26,84]]},
	{"name":"TERMINAL","tint":"86837a","pattern":CONCRETE,"soft":0.,"at":[0,-93],"poly":[[-58,-88],[58,-88],[66,-92],[76,-118],[88,-150],[92,-162],[-60,-160],[-90,-128],[-102,-106],[-92,-84],[-80,-88]]}]
var GROUND=[
	# Aprons: old slabs around the landing point, newer ones before the hangars.
	{"tint":"918b7e","pattern":CONCRETE,"poly":[[-36,-14],[-26,-9],[0,-7],[30,-9],[56,-17],[66,-15],[64,2],[36,12],[-12,26],[-24,10]]},
	{"tint":"827d72","pattern":CONCRETE,"poly":[[-40,-24],[-26,-17],[0,-14],[30,-17],[44,-20],[44,-43],[-38,-43]]},
	{"tint":"7c7b78","pattern":YARD,"poly":[[-40,-44],[42,-44],[44,-57],[-40,-57]]},
	# Parade ground and gravel lots.
	{"tint":"8f897c","pattern":SLAB,"poly":[[79,-56],[96,-56],[98,-34],[80,-34]]},
	{"tint":"66703f","pattern":GRASS,"soft":0.,"poly":[[124,-74],[134,-74],[134,-50],[124,-50]]},
	# Burnt ground along the slide.
	{"tint":"6b5744","pattern":BALLAST,"soft":2.4,"poly":[[-112,92],[-100,72],[-84,58],[-62,46],[-54,52],[-60,64],[-78,78],[-98,92]]},
	{"tint":"54473f","pattern":BALLAST,"soft":1.8,"poly":[[-86,68],[-78,56],[-66,52],[-62,58],[-70,66],[-80,73]]},
	{"tint":"8a7a58","pattern":BALLAST,"soft":2.,"poly":[[-38,56],[-24,52],[-8,66],[-6,78],[-22,80],[-36,74]]},
	# Stands and the lots around the west gate.
	{"tint":"857a62","pattern":BALLAST,"soft":2.,"poly":[[-110,-10],[-60,-11],[-56,-2],[-60,2],[-110,1]]},
	{"tint":"807c72","pattern":CONCRETE,"poly":[[-104,-31],[-71,-33],[-71,-11],[-104,-9]]},
	{"tint":"807c72","pattern":CONCRETE,"poly":[[-92,2],[-80,2],[-80,21],[-92,21]]},
	{"tint":"86694d","pattern":BALLAST,"soft":2.,"poly":[[-74,2],[-52,0],[-46,10],[-54,18],[-72,18]]},
	{"tint":"766a5c","pattern":BALLAST,"soft":1.6,"poly":[[34,34],[48,32],[56,40],[46,48],[32,47]]},
	{"tint":"7b7466","pattern":SLAB,"poly":[[50,60],[74,60],[74,76],[50,76]]},
	# Container yard on steel plates, then the sports ground.
	{"tint":"857f70","pattern":CONCRETE,"poly":[[74,56],[98,53],[117,58],[113,72],[98,78],[84,82],[74,76]]},
	{"tint":"8a4c3a","pattern":CONCRETE,"poly":Camp.ring(OVAL,20.,15.)},
	{"tint":"5d713c","pattern":GRASS,"soft":0.,"poly":Camp.ring(OVAL,20.,9.)},
	# Terminal: polished floor, tar car park, bus strip, two lawns by the road.
	{"tint":"aaa292","pattern":SLAB,"poly":[[-26,-111.5],[26,-111.5],[26,-96.5],[-26,-96.5]]},
	{"tint":"6e6d73","pattern":YARD,"soft":0.,"poly":[[31,-117],[70,-116],[63,-92],[31,-92]]},
	{"tint":"77767a","pattern":YARD,"soft":0.,"poly":[[-28,-94],[28,-94],[28,-86],[-28,-86]]},
	{"tint":"62703f","pattern":GRASS,"soft":0.,"poly":[[-24,-143],[-3,-141],[-3,-129],[-22,-129]]},
	{"tint":"62703f","pattern":GRASS,"soft":0.,"poly":[[22,-145],[37,-144],[37,-129],[24,-129]]},
	{"tint":"62703f","pattern":GRASS,"soft":0.,"poly":[[44,138.4],[98,137.6],[104,141],[64,145],[46,142]]},
	{"tint":"62703f","pattern":GRASS,"soft":0.,"poly":[[99,-95],[109,-95],[109,-88],[99,-88]]},
	{"tint":"4a6a66","pattern":CONCRETE,"poly":[[125,103],[135,103],[133,121],[125,121]]},
	# Battery: gravel to keep the weeds down, one slab under every launcher.
	{"tint":"857e6c","pattern":BALLAST,"soft":0.,"poly":[[-117,-14],[-116,-62],[-124,-86],[-164,-86],[-180,-50],[-180,30],[-156,50],[-140,42],[-122,32],[-118,18]]},
	{"tint":"7f6549","pattern":BALLAST,"soft":0.,"poly":[[-44,106],[4,106],[2,119],[-24,124],[-44,121]]}]
var ENTRIES=[[94,-152],[-164.5,-14],[-71.6,128],[135,57],[-138.5,62],[-100,-90],[-71.5,-132],[2,-142],[58,-139],[122,-106],[146,-78],[140,-18],[120,24],[136.6,96],[84,143],[25,126],[-34,121],[-108,113],[-164,-60],[-165,18],[120,132],[-120,-76]]
var HOLES=[[-74,-114],[-46,-130],[4,-133],[30,-134],[70,-132],[46,-104],[-44,-101],[-8,-91],[10,-106],[94,-130],[122,-120],[112,-104],[133,-88],[147,-46],[130,-38],[-162,-30],[-140,-74],[-124,-30],[-160,4],[-140,22],[-128,38],[-104,116],[-74,112],[-30,118],[-14,96],[48,136],[76,140],[112,134],[129,112],[128,72],[74,112],[50,112],[-44,-52],[-6,-50],[18,-50],[50,-70],[72,-80],[104,-84],[120,-66],[84,-36],[70,-30],[106,-14],[112,12],[104,34],[88,24],[66,14],[20,32],[27,50],[53,45],[32,72],[70,78],[90,60],[16,92],[0,74],[-26,46],[-44,84],[-84,88],[-104,68],[-58,52],[-96,54],[-122,42],[-72,16],[-104,14],[-88,-12],[-104,-40],[-84,-46],[-56,-14],[-40,-40],[-20,34],[40,-28]]
var POSTS=[[-99,-46],[112,47]]
var EVACS=[[-62,9],[88,-45],[-20,66]]

const OVAL=Vector2(74,112)
# Launchers: [x, y, degrees, state].
const LAUNCHERS=[[-153,-42,24,0],[-148,-64,-14,1],[-124,-46,8,2],[-157,22,30,0],[-131,24,-10,1]]
const SOFT=[GRASS,BALLAST]
# Every house that would stand on grass gets a slab and a path to its road.
# The grand plan adds its land and districts here, see area_dawn_grand.gd.
func grow():pass
func _init():
	grow()
	# No floor runs on past the fence.
	var land=PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1])))
	for d in DISTRICTS.slice(1)+GROUND:
		var best=[]
		for piece in Geometry2D.intersect_polygons(PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1]))),land):
			if piece.size()>best.size() or best.is_empty():best=Array(piece)
		d.poly=best.map(func(q):return [q.x,q.y])
	for v in LAUNCHERS:
		var pad=[]
		for k in 8:pad.append([v[0]+cos((k+.5)*PI/4.)*6.6,v[1]+sin((k+.5)*PI/4.)*6.6])
		GROUND.append({"tint":"918c80","pattern":CONCRETE,"poly":pad})
	var floors=Camp.Floors.new(DISTRICTS+GROUND)
	var lines=ROADS.map(func(r):return [r[2],Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1])))])
	var spots=[LOT]+CORE
	for g in SLOTS:spots+=g.at
	for v in spots:
		var p=Vector2(v[0],v[1])
		if not floors.soft(p):continue
		var yaw=deg_to_rad(v[2])
		var far=6.4
		var near=[]
		for l in lines:
			for i in l[1].size()-1:
				if absf(l[1][i].x-p.x)<26. and absf(l[1][i].y-p.y)<26.:near.append([l[1][i],l[1][i+1],l[0]])
		for k in 26:
			var q=p+Vector2(0,6.4+k*.5).rotated(-yaw)
			if near.any(func(l):return Geometry2D.get_closest_point_to_segment(q,l[0],l[1]).distance_to(q)<l[2]):
				far=6.9+k*.5
				break
		var poly=[[-5,-4.2],[5,-4.2],[5,6.2],[1.7,6.2],[1.7,far],[-1.7,far],[-1.7,6.2],[-5,6.2]]
		GROUND.append({"tint":"8a8578","pattern":CONCRETE,"poly":poly.map(func(c):
			var q=p+Vector2(c[0],c[1]).rotated(-yaw)
			return [q.x,q.y])})

# Runs once the ground is painted. The tar goes on past the fence, but vehicles
# need roads that begin at the outline, so the net keeps only that part.
func turn():
	var land=PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1])))
	for r in ROADS:
		var line=Array(Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1]))))
		for i in 2:
			while line.size()>4 and not Geometry2D.is_point_in_polygon(line[2],land):line.pop_front()
			line.reverse()
		r[3]=line.map(func(p):return [p.x,p.y])
func shapes():return [LAND,PAD]

func height(p):
	var far=INF
	for i in FURROW.size()-1:
		var a=Vector2(FURROW[i][0],FURROW[i][1])
		var c=Vector2(FURROW[i+1][0],FURROW[i+1][1])
		far=minf(far,p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,c)))
	return -.7*(1.-smoothstep(1.2,3.6,far)) if far<3.6 else 0.

# ---- buildings -------------------------------------------------------------
var CORE=[[88,-60.4,0,"HQ",26,9,1],[2,-71.8,0,"WORKSHOP",31,40,0],[62,68.4,0,"AIR CARGO",33,40,1]]
var LOT=[-28.6,51,-90]
var SLOTS=[
	{"take":2,"ids":[5,3,10],"at":[[-13,-136,0,0],[10,-137,0,0],[47,-135,0,0]]},
	{"take":2,"ids":[2,35],"at":[[-134.5,1.6,180,0],[-142,-23.4,0,0]]},
	{"take":2,"ids":[14,34],"at":[[130,92,-90,0],[46,90,0,0]]},
	{"take":4,"ids":[15,16,32,17,36],"at":[[36,-74.6,-4,0],[20,-72.6,-3,0],[-16,-72.4,0,0],[-34,-74,4,0],[26.6,-52,180,0]]},
	{"take":2,"ids":[13,30],"at":[[73.4,-53,90,0],[72.4,-40,90,0],[100.4,-46,-90,0]]},
	{"take":4,"ids":[25,29,12,6],"at":[[81.8,-85,14,0],[95,-83,0,0],[113.4,-78,-45,0],[119.6,-60,-90,0],[118.2,-45,-98,0]]},
	{"take":1,"ids":[28],"at":[[49,-55,90,0],[52,-74.4,0,0]]},
	{"take":2,"ids":[19,23],"at":[[20,45.6,4,0],[63.4,33,42,2],[92,30,-60,0]]},
	{"take":1,"ids":[21],"at":[[39.6,67.6,180,0],[84.8,61.4,-50,0]]},
	{"take":1,"ids":[11],"at":[[-29,62.4,-66,0],[-34,83.2,180,0]]},
	{"take":2,"ids":[27,18],"at":[[-103,8.6,180,0],[-71.6,7.4,180,0],[-101.6,26,196,0]]}]
# The small transport that scenery.gd parks at (-17,2) belongs to these stairs.
var MARK=[-25.3,-2.2,44]
# Hangars: [x, y, degrees, half width, half depth, number, what stands inside].
const HANGARS=[[-23.6,-34,6,9.6,7.4,1,"plane"],[1.6,-31.6,0,9.6,7.4,2,"ward"],[26.8,-34,-6,9.6,7.4,3,"stores"]]
# The map page draws every large hall it finds under this name.
var HALLS=HANGARS+[[0,-104,0,26,7.5],[-41,-135,0,10,4.6]]
# Stands with earth banks: [x, y, degrees, half width, half depth, aircraft].
const STANDS=[[-95.4,-22.4,0,7.,6.2,1],[-78.4,-25,0,6.,6.2,0],[-86,15.6,180,7.,6.4,2]]
# The last transport at the end of the runway: [x, y, degrees].
var LAST=[107.6,-12.7,284.6]
const TANKS=[[28,28,0],[41,24.6,1],[56,20.4,2],[45,39.6,3]]

# ---- places of the game ----------------------------------------------------
var CRATES=[[-24,-20],[30,-20]]
var SITES=[[-20,-118],[24,-118],[-52,-112],[66,-114],[-134,-34],[-144,14],[-126,-66],[118,90],[60,130],[100,130],[-26,106],[4,95],[-12,-22],[44,-20],[-30,-58],[14,-57],[57,-52],[80,-68],[102,-58],[84,2],[70,40],[24,60],[86,44],[-52,64],[-40,32],[-90,1],[-66,-1],[-96,-60],[50,80],[104,20],[-78,46],[62,10]]
var PLACES=[[-56,-104],[20,-91],[54,-98],[112,-131],[129,-92],[134,-44],[-160,-54],[-112,-62],[-160,12],[-128,38],[-114,92],[-84,118],[-4,114],[48,126],[98,133],[126,120],[107,-18],[-104,78],[-112,-40],[104,-90],[34,40],[112,30],[78,84],[34,94],[-124,54],[-88,-64],[-42,-72],[-70,14],[70,20]]
var BLOCKS=[[-40,-119],[-135,-40],[-148,14],[121,96],[76,134],[50,-65],[104,-64],[80,20],[-37,39.6],[-90,-4.4]]
var SHUT=[[92,-146],[-160,-13],[-68.6,125],[131.6,56.6]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Outer plots: masts, trees in the lawns, signs of the last days.
	["mast",30,-93,0,9.],["mast",68,-113,0,9.],["mast",48,95,0,9.],["mast",106,93,0,9.],["mast",-145,-17,0,8.],["flood",-120,-60,40],["flood",-136,38,200],["flood",120,-108,220],["flagpole",0,-131,0],["planter",-8,-127.4,0],["planter",18,-127.6,0],["oak",-16,-138,0],["oak",30,-139,0],["oak",128,-70,0],["oak",129,-54,0],["dumpster",121,-140,90],["dish",-128,-20,30],["genset",-146,-42,0],["cable",-146,-50,20],["flood",64,123,180],["tent",109,133,10,"7f8a62"],["booth",95,-133,0],["booth",-121.6,-15.6,90],["bikes",-29,-116,0],["bin",28,-114,0],["bodies",128,106,0],["bodies",131.6,106,0],["bodies",128,111,0],["bodies",131.6,111,0],["bodies",128,116,0],["hazmat",131.4,117,0],
	# On the runways: wrecks at the sides, the middle stays open.
	["hulk",24,3.6,28],["bags",-46,33.4,14],["hesco",-52,21.6,14,4],["cone",-12,12,0],["cone",-9,11.4,0],["barrier",48,9,-10],["fleet",70,1.8,-24,1],["bodies",12,19,0],["trap",-70,38.6,10],["hulk",-12,43,52],["barrier",-36,-3,52],["barrier",-34.6,-.8,52],["scrap",13,58,60],["bags",20.6,88,-40],["hulk",-77,-60,40],
	# Hangar row and the yard behind it.
	["cart",-10.6,-20.4,0],["pallets",-11,-37,0],["crates",14.4,-37,10],["genset",14.4,-33,90],["spool",-11.2,-31,0],["tyres",38.6,-25,0],["bodies",13,-21,0],["dumpster",-34,-48,0],["pipes",-20,-49.6,0],["container",-4,-50,4,"5b6f74"],["container",12,-48.4,-3,"6a5a45"],["scrap",36,-49,20],["coils",20,-47,0],["fleet",-24,-57,92,3],["tank",42,-51,90],["pallets",4,-46.6,0],["truck",-44,-46,70],["container",-46,-74,64,"3f6a78"],["crates",11,-76,0],["tyres",-7,-77,0],["scrap",-25,-79,10],["cable",28,-79,0],["crates",45,-74,0],
	# Garrison: parade ground, tents, a bath in the open.
	["flagpole",96,-52,0],["bags",80.6,-50,90],["bench",81,-37,90],["bodies",92,-37,0],["cone",84,-52,0],["mast",103,-37.6,0,7.6],["tent",104,-88.4,-20,"7f8a62"],["tent",86,-90,10,"7f8a62"],["tent",70,-91,90,"bda880"],["laundry",124,-72,60],["laundry",124,-52,90],["hesco",62,-86,80,4],["trap",112,-68,30],["fleet",68,-75,-60,4],["car",104,-76.6,60,"6b7052"],["genset",109,-88,0],["crates",101.6,-37,0],["dumpster",72,-61.6,90],["court",124,-62,90],["bikes",82,-88,0],["bin",80,-66,0],["trough",70.6,-33,90],["bags",120,-38,-30],["hesco",86,-30,-24,4],
	# Fuel farm.
	["fleet",18,32,82,1],["genset",32,44,0],["hazmat",66,25,0],["puddle",35,34,0,"231f22",1.7],["puddle",51,34,40,"231f22",1.5],["puddle",22,38,0,"231f22",1.3],["bodies",56,33,0],["pallets",16,52,0],["scrap",52.4,40,30],["barrier",70,14,80],["trap",30,37,0],["fleet",90,10,8,1],["fleet",88,20,14,1],["tyres",68,31,0],["coils",14,47,0],
	# Last transport and the first aid point beside it.
	["fleet",-50,45,-70,0],["fleet",-60,72,62,2],["tent",-28,73.6,10,"c3ae86"],["bed",-22.6,74.6,0],["bed",-20.6,76.4,20],["bodies",-33,69.6,0],["graves",-12,77.4,0],["cone",-49.6,58,0],["cone",-48.4,55,0],["barrier",-52.6,63,60],["flood",-62,46,200],["boulder",-98,60,0],["logs",-90,52,40],["crates",-24,41,0],["genset",-38,68,20],["hulk",-101,50,10],["bags",-66,84,30],["oak",-76,99,0],["bench",-26,79,0],
	# Old stands.
	["wire",-107,-24,86],["shells",-72,20,0],["shells",-84,-12.6,0],["crates",-66,-28,0],["pallets",-99.6,-13,0],["tank",-66.6,-14.4,0],["fleet",-54,2,90,1],["trap",-46,-20,50],["berm",-54,-46,38],["berm",-70,-14,0],["bodies",-90,3.6,0],["car",-98,-1,96,"626b58"],["cable",-112,-14,0],["tyres",-74,4,0],["hulk",-101,-62,70],["vents",-46,7,0],["hatch",-106,-32,0],
	# Supply dump: drops, containers, a crane truck.
	["truck",46,72,86],["crates",50,63.4,0],["crates",74,63.6,8],["pallets",76.6,68,0],["pallets",77,72,20],["spool",44,64,0],["fleet",84,56.6,-40,3],["tent",92,71,-40,"7f8a62"],["booth",112,49.6,10],["bags",114,60,-10],["scrap",32,76,0],["shells",56,88,0],["shells",66,89,0],["container",36,88,30,"4f6a50"],["mast",106,56.6,0,7.],["coils",72,87,0]]
# The queue that waited for the last flight. Set before the middle is kept free.
const QUEUE=[
	["bags",-9.8,-4.6,64],["crates",10.4,3.4,20],["bag",7.6,-5.8,30],["bag",-7.4,4.8,110],["hesco",14,-5.4,8,3],["barrier",21.4,2.4,-14],["bodies",-10.4,5,0],["cone",6.6,4.6,0],["cone",-6.6,-5.2,0],
	["fleet",-41,-7.6,40,4],["fleet",49,-9.6,-8,2],["tent",37.4,-4.8,-10,"c3ae86"],["bed",32.4,-6.6,20],["bed",32.8,-3.6,-10],["genset",42.6,-5.4,0],["papers",22,-4.6,0],["bench",25,-6.4,0],["bench",28.4,-6.8,-8]]
var EITHER=[
	[[["hesco",12,-21,8,3],["bags",-34,-22,30]],[["container",-35,-22.6,24,"5b6f74"],["cart",11,-21,30]]],
	[[["fleet",30,-22,84,0]],[["cart",31,-22.4,20],["pallets",35,-22,0]]],
	[[["tent",91,-39,0,"4f7a78"],["bed",87,-37.6,0]],[["fleet",91,-39.6,86,4]]],
	[[["fleet",-44,53,60,0]],[["hulk",-43,52,60],["bodies",-40.4,55,0]]],
	[[["container",70,53,-36,"6a5a45"],["crates",66,57,0]],[["scrap",70,53,0],["tank",65,57,-30]]],
	[[["wire",-92,-37,0],["crates",-84,-37,0]],[["berm",-90,-38,6]]],
	[[["hazmat",60,10,0]],[["genset",60,10,0],["cone",57,11,0]]]]
var STACKS=[[42,72.6,1,2,4],[84,69,2,2,-38],[106,59,1,2,20]]
var OPEN=[[0,-1,8.5],[88,-45,7.],[-62,9,6.5],[-20,66,6.],[40,32,3.],[-57,82,5.],[76,60,5.]]
# What fills the ground between, by district. Grass stays low and open here.
# Most of it is nothing at all, so the scenes stand on calm ground.
const CALM=["reeds","calm"]
var FILL=[
	[CALM,CALM,CALM,["reeds","low"],["reeds","low"],["cone"]],
	[CALM,CALM,CALM,CALM,["crates"],["pallets"],["tyres"],["scrap"]],
	[CALM,CALM,CALM,CALM,["crates"],["bench"],["trap"],["bin"]],
	[CALM,CALM,CALM,["tank"],["pipes"],["barrier"],["coils"]],
	[CALM,CALM,["reeds","low"],["reeds","low"],["boulder"],["scrap"]],
	[CALM,CALM,CALM,["reeds","low"],["reeds","low"],["shells"]],
	[CALM,CALM,CALM,CALM,CALM,["crates"],["bag"],["pallets"]],
	[CALM,CALM,CALM,CALM,CALM,["bag"],["papers"],["cone"]]]
# ---- plots -----------------------------------------------------------------
# Every plot ends at something: [kind, line, gaps].
var BOUNDS=[
	["palisade",[[-86,-90],[-62,-88.4],[-27,-88.4]],[[-46,-88.4],[-72,-89]]],
	["palisade",[[27,-88.4],[56,-88.4],[66,-91]],[[42,-88.4]]],
	["rail",[[31,-116.6],[31,-93]],[[31,-104]]],["rail",[[31,-117],[68,-116]],[[50,-116.5],[60,-116]]],
	["palisade",[[99,-156],[96.6,-144],[89.6,-124],[84.6,-106],[78,-88.6]],[[93,-133],[87,-115],[79,-91]]],
	["mesh",[[97,-126],[119,-126],[119,-110],[97,-110],[97,-126]],[[108,-126],[101,-110],[119,-118]]],
	["palisade",[[-115.4,-62],[-115.8,-38],[-116.8,-14]],[[-115.6,-50],[-116.4,-24]]],
	["palisade",[[-118.6,1],[-118.6,32]],[[-118.6,16]]],
	["jersey",[[121,-74],[121,-52]],[[121,-66]]],
	["mesh",[[36,85.6],[60,87.4],[90,86.4]],[[41,86],[74,87],[88,86.4]]],
	["tape",[[-47,104.6],[2,104.6],[3,119]],[[-30,104.6],[-8,104.6]]],
	["tape",[[-92,86],[-74,90],[-58,82],[-54,68]],[[-66,86]]],
	["jersey",[[-40,58],[-40,72]],[[-40,66]]]]
var PARTY=[
	["search",48,-124.8,0],["queue",40,-111,90],["queue",-19,-115,4],["queue",9,-115.4,-6],["search",-50,-106,0],["rest",-34,-94,0],["kit",-70,-104,60],["rest",30,-132,0],
	["wash",108,-104,0],["triage",107,-119,0],["triage",113,-114.6,180],["search",96,-96,20],["rest",129,-62,90],["stand",142,-34,20],["kit",133,-46,90],
	["stand",-139,-34,-60],["kit",-157,-52,40],["repair",-126,-56,0],["repair",-141,31,20],["stand",-160,-24,90],["kit",-150,33,0],
	["triage",68,108,0],["triage",82,116,180],["wash",53,96,0],["kit",101,96,30],["queue",34,122,60],["rest",84,132,0],["kit",126,72,90],
	["kit",-100,106,-30],["wash",-46,112,90],["repair",-86,66,100],["search",-122,50,60]]
var FENCES=[
	["wire",4.9,[[13,54],[14,25]],[[10,5]]],["wire",4.9,[[72,8],[78,13.6]],[]],["wire",4.9,[[46,60],[36,64],[30,70]],[[8,4]]],
	["hesco",4.4,[[64,-28],[66,-36]],[]],["wire",4.9,[[100,-31],[112,-37]],[[5,4]]],["hesco",4.4,[[-46,12],[-42,17]],[]],
	["wire",4.9,[[-60,-72],[-44,-79]],[]],["wire",4.9,[[72,-88],[92,-90]],[[7,5]]]]
var OAKS=[[-116,24],[-110,-20],[-86,-56],[-108,56],[-92,100],[-70,90],[-42,92],[-16,56],[126,-74],[122,-84],[114,34],[116,8],[-40,80],[106,68],[-128,58]]
# Red fuel drums, away from doors and from the landing point.
var DRUMS=[[34.6,20.6],[35.6,21.4],[48.8,18],[49.6,18.8],[37,40.4],[38,41.2],[62.6,26],[24,36.4],[25,37.2],[66,12],[86,25],[87,25.6],[-56,-1],[-79,-12.8],[-14,-46],[33,-56],[-46,50],[-68,44],[52,86],[93,56],[106,-42],[17,-20]]
var LAMPS=[[80,-120],[56,-116],[24,-126],[-6,-118],[-36,-126],[-62,-108],[-122,-24],[-132,-54],[-150,16],[-136,-14],[36,122],[70,130],[104,134],[126,96],[118,72],[98,-138],[128,-100],[134,-56],[-20,98],[-6,-66],[-30,-66],[26,-67],[48,-60],[62,-54],[54,-30],[72,-88],[90,-68],[106,-60],[100,-32],[80,-28],[84,16],[70,44],[44,58],[20,62],[92,50],[110,58],[-46,68],[-60,90],[-34,38],[-96,-9],[-72,-10],[-54,-9]]

# What still burns at night: [x, y, height, size, colour].
var GLOWS=[[-70,57,.3,2.6,"ff6a1e"],[-77,63,.3,2.,"ff7a2a"],[-60,49,.3,1.7,"ff5a1a"],[-88,70,.3,1.5,"ff5a1a"],[-66,64,.3,1.2,"ff8a3a"],[45,39.6,.4,2.2,"ff6a1e"],[47,45,.3,1.2,"ff7a2a"],[46,-35,8.4,1.6,"ffb04a"],[1.6,-29,.2,3.,"8a6a3c"],[26.8,-31,.2,2.4,"6a5636"],[-31,-34,.2,2.,"5f7286"],[108,-16,.2,2.2,"8a6a3c"]]
func furnish(b):
	Camp.calm(b)
	var floors=DISTRICTS+GROUND
	Camp.curbs(b,floors.filter(func(d):return not d.pattern in SOFT),floors)
	# The shader paints a straight airfield for the older layouts.
	b.arena.ground_material.set_shader_parameter("runway",false)
	for v in QUEUE:b.prop(v)
	Parts.landing(b,Vector2.ZERO,deg_to_rad(4.))
	for v in HANGARS:Parts.hangar(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[5],v[6])
	Parts.tower(b,Vector2(46,-37),deg_to_rad(-8.))
	Parts.crash(b,Vector2(-73,60),deg_to_rad(122.))
	Parts.transport(b,Vector2(LAST[0],LAST[1]),deg_to_rad(LAST[2]))
	Camp.terminal(b,Vector2(0,-104),0.,Vector2(26,7.5))
	for x in [-16.25,16.25]:Camp.tunnel(b,Vector2(x,-92.4),0.,7.6)
	Camp.lanes(b,Vector2(-46,-103),0.,4)
	for v in [[41,-112.4,0,6],[41,-97,180,6],[59,-104,-90,5]]:Camp.bays(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3])
	for v in [[0,-116.4,0,22,1.6],[104,-99,0,6,2.2],[-46,-96.6,0,6,1.4],[60,92,0,3,1.6]]:Camp.hatch(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],v[4])
	for v in [[50,-104.6,90],[36,-104.6,90],[0,-90,90],[104,-56,0],[127,-44,0],[110,-73,40]]:Camp.arrow(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	for v in [[0,-113.6,0,46],[50,-91.4,0,30],[108,-134.4,0,18],[74,94.8,0,44],[136.4,-62,90,18]]:Camp.drain(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3])
	for v in [[-30,-109],[20,-128],[90,-100],[126,-60],[110,122],[52,70],[104,-34],[-60,-96]]:Camp.manhole(b,Vector2(v[0],v[1]))
	for v in LAUNCHERS:Camp.launcher(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3])
	Camp.block(b,Vector2(108,-141.6),0.,Vector2(9.6,3.8),0)
	Camp.block(b,Vector2(142.6,-62),deg_to_rad(-90),Vector2(9.6,3.8),3)
	Kit.block(b,Vector2(-41,-135),0.,Vector2(10,4.6),3,"office",Camp.office)
	Kit.pylon(b,Vector2(74.6,-128.6),deg_to_rad(10.),"DAWN FIELD","office")
	Camp.bays(b,Vector2(128,-37),0.,5,3.4,7.)
	Camp.decon(b,Vector2(101,-104),0.)
	Camp.track(b,OVAL,20.,9.,15.)
	for x in [-12.,0.,12.]:Camp.bleacher(b,Vector2(72+x,91.6),0.,9.6)
	Camp.score(b,Vector2(96,92),deg_to_rad(-12.))
	Camp.ward(b,Vector2(58,112),deg_to_rad(90.),Vector2(3.6,5.4))
	Camp.ward(b,Vector2(92,112),deg_to_rad(-90.),Vector2(3.6,5.4))
	for x in 11:
		for y in [100.,124.]:
			if (x*3+int(y))%7:Camp.set_(b,[[["bed"],Vector2(54+x*4,y+(x%2)*.8),deg_to_rad(b.rng.randf_range(-6,6))]])
	Camp.field(b,Vector2(-21,113),0.,14,3)
	for v in [[-104,100,20],[-122,84,-40],[-82,114,70],[-128,66,10]]:Camp.drop(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	for v in STANDS:
		Parts.revetment(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[2]==0)
		if v[5]:Parts.plane(b,Vector2(v[0],v[1]+(.8 if v[2]==0 else -.8)),deg_to_rad(v[2]+(4. if v[5]==1 else -7.)),true)
	for v in TANKS:Parts.tank(b,Vector2(v[0],v[1]),v[2]==3,v[2])
	for v in [[[33,31.4],[41,29.6]],[[46.4,28],[52,26]],[[60,24.8],[63.4,28.6]],[[24,40.6],[25,33]]]:Parts.pipe(b,Vector2(v[0][0],v[0][1]),Vector2(v[1][0],v[1][1]))
	Parts.radar(b,Vector2(-104,-47),.5)
	Parts.windsock(b,Vector2(40,14.6))
	Parts.windsock(b,Vector2(-61,43.6))
	Parts.nest(b,Vector2(19,-1.6),deg_to_rad(20.))
	Parts.nest(b,Vector2(-31,10.6),deg_to_rad(-60.))
	Parts.nest(b,Vector2(68.6,-93),deg_to_rad(200.))
	Parts.nest(b,Vector2(-112,1.6),deg_to_rad(270.))
	# Machines that held the field, in fixed places.
	for v in [["tank",-50,14,62,2],["apc",35.6,-1.4,96,1],["army",61,-8,-24,1],["mrap",79,-56,150,1],["army",84,-31.6,70,1],["jeep",12.6,-19.6,70,1],["tank",22,40,200,3],["army",88,74.6,48,1],["apc",-94,-11.4,88,3],["jeep",-54,-54,40,2],["bus",0,-90.4,90,1],["bus",-10,-116.6,90,2],["minibus",14,-116.4,90,1],["suv",35,-112.4,0,1],["sedan",44,-112.2,180,3],["van",47,-97,0,1],["taxi",38,-97.2,180,1],["wagon",59.4,-101,90,2],["army",-130,-56,8,1],["army",-148,-19,96,1],["mrap",129,-68,-90,1],["ram",124,64,20,1],["army",124.6,-37,0,1],["army",131.4,-37,180,2],["apc",92,-128,60,1]]:Parts.machine(b,v[0],Vector2(v[1],v[2]),deg_to_rad(v[3]),v[4])
	var r=b.area.roads
	Parts.runway(b,r[0],["08","26"])
	Parts.runway(b,r[1],["14","32"],true)
	Parts.guide(b,r[6])
	Parts.guide(b,r[3])
	Parts.lamps(b,[[r[0],"ffe9b8",8.,4.,.5,.78,"6dff96","ff4a3a"],[r[1],"ff8a5c",11.,6.,.5,.35],[r[6],"6fa0ff",7.,4.,.4,.75],[r[3],"6fa0ff",9.,5.,.4,.5]],GLOWS)
	Parts.approach(b,r[0],true)
	Parts.approach(b,r[0],false)
	for v in DRUMS:Parts.drum(b,Vector2(v[0],v[1]))
	for v in SHUT:Parts.gate(b,Vector2(v[0],v[1]))
	Parts.weeds(b)
	for v in BOUNDS:Camp.bound(b,v[0],v[1],v[2])
	for v in PARTY:Camp.scene(b,v)
	# The ground around the call point stays free for the last fight.
	b.keep(Vector2(4,-2),Vector2(24,5.4),deg_to_rad(6.))

func edge(b):Parts.edge(b)
# No kerb stones on an airfield.
var SHOULDER=true
