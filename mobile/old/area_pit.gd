extends "res://old/area_lots.gd"
# Stone Pit. The quarry has eaten its way in two steps down to blue water. The
# way in runs along its southern lip: crusher plant, assay office and the yard
# where masons left a saint half freed from the rock. West lie the miners' lane
# and, at the end of an arm, the tunnel; east the spoil heaps; north the face
# that was wired and never fired.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_pit_parts.gd")
const TURN=0.
var START=[8,15]
var LAND=[[-162,30],[-150,16],[-154,-6],[-142,-24],[-148,-48],[-140,-70],[-146,-96],[-136,-122],[-112,-132],[-92,-122],[-86,-98],[-92,-76],[-80,-58],[-60,-56],[-44,-70],[-34,-96],[-10,-120],[22,-136],[58,-140],[92,-132],[122,-114],[138,-96],
	[146,-82],[128,-84],[108,-90],[88,-84],[78,-68],[84,-52],[102,-44],[122,-46],[140,-54],[152,-50],
	[160,-30],[154,-8],[164,14],[158,36],[164,54],[164,65],[150,80],[156,100],[138,118],[112,114],[92,128],[64,120],[44,130],[28,136],[16,136],[2,124],[-22,132],[-46,120],[-70,128],[-92,114],[-118,118],[-134,100],[-130,78],[-148,62],[-162,42]]
var WATER=[[[146,-82],[128,-84],[108,-90],[88,-84],[78,-68],[84,-52],[102,-44],[122,-46],[140,-54],[152,-50],[230,-50],[230,-82]]]
const JETTY=[[75,-66],[75,-61],[93,-61],[93,-66]]
const SEA=-3.
# Two steps down. [middle, radii, angles of the ramps]
const STEP=1.2
const RINGS=[[Vector2(78,-62),Vector2(76,60),[180.,90.,-120.,35.,-75.]],[Vector2(92,-64),Vector2(52,36),[150.,-100.,70.]]]
const RAMP=9.
const HALF=4.4
const PIT=Rect2(6,-118,140,112)
var SHOULDER=true
var ROADS=[
	["Quarry Road",SOIL,4.,[[-200,36],[-162,36],[-138,34],[-112,26],[-86,20],[-60,21],[-34,18],[-10,15],[14,15],[40,15],[66,13],[92,14],[118,24],[142,44],[164,59],[200,64]]],
	["South Road",SOIL,3.2,[[22,200],[22,136],[24,112],[16,88],[4,66],[-8,46],[-22,28],[-34,18]]],
	["Miners' Lane",SOIL,3.,[[-112,26],[-110,46],[-100,64],[-82,78],[-58,84],[-34,82],[-12,76],[4,66]]],
	["Tunnel Road",SOIL,2.9,[[-60,21],[-66,2],[-72,-18],[-84,-36],[-104,-52],[-118,-72],[-118,-94],[-114,-110]]],
	["Spoil Road",SOIL,3.,[[92,14],[96,36],[90,58],[70,76],[46,85],[16,88]]],
	["Dump Track",SOIL,2.8,[[90,58],[108,72],[128,80],[142,64],[142,44]]],
	["Rim Track",SOIL,2.6,[[-72,-18],[-50,-32],[-30,-46],[-20,-66],[-4,-90],[16,-108],[32,-121],[44,-122]]],
	["Bench Haul",SOIL,2.4,[[-10,15],[-19,0],[-20,-22],[-14,-44],[-6,-60],[4,-62],[15,-61],[24,-46],[38,-28],[58,-18],[78,-13],[98,-16],[114,-24]]],
	["North Bench",SOIL,2.4,[[44,-122],[52,-107],[38,-98],[24,-82],[15,-61]]],
	["Face Bench",SOIL,2.4,[[52,-107],[70,-111],[88,-110],[104,-107],[118,-101],[130,-92]]],
	["Powder Ledge",SOIL,1.8,[[44,-122],[58,-130],[76,-130],[90,-127],[95,-121],[91,-111],[88,-110]]],
	["Pit Road",SOIL,2.4,[[78,14],[78,2],[78,-13]]],
	["East Ramp",SOIL,2.4,[[118,24],[130,6],[137,-20],[127,-28],[114,-24]]],
	["Floor Track",SOIL,2.2,[[88,-110],[86,-100],[83,-91],[72,-84],[66,-68],[68,-53],[82,-41],[101,-38],[105,-29],[106,-18]]],
	["Digger Ramp",SOIL,2.2,[[38,-28],[47,-38],[60,-46],[68,-53]]]]
var DISTRICTS=[
	{"name":"THE BENCHES","tint":"7a7268","pattern":BALLAST,"at":[26,-62],"poly":[[-210,-200],[210,-200],[210,200],[-210,200]]},
	{"name":"CRUSHER PLANT","tint":"6f685f","pattern":BALLAST,"at":[-42,-2],"poly":[[-68,-30],[-24,-40],[-8,-14],[-8,46],[-64,46],[-70,14]]},
	{"name":"BLUE HOLE","tint":"73787a","pattern":BALLAST,"at":[64,-62],"poly":[[44,-84],[60,-98],[100,-101],[210,-94],[210,-42],[130,-40],[106,-28],[66,-32],[46,-48]]},
	{"name":"BLASTING FACE","tint":"857d71","pattern":BALLAST,"at":[78,-118],"poly":[[-30,-200],[210,-200],[210,-94],[118,-100],[86,-106],[50,-100],[20,-92],[-40,-92]]},
	{"name":"TUNNEL MOUTH","tint":"5b5752","pattern":BALLAST,"at":[-114,-98],"poly":[[-210,-200],[-60,-200],[-78,-52],[-98,-40],[-210,-42]]},
	{"name":"MINERS' ROW","tint":"6d6e46","pattern":GRASS,"at":[-74,66],"poly":[[-210,38],[-140,40],[-98,34],[-66,34],[-24,50],[-4,72],[4,96],[2,200],[-210,200]]},
	{"name":"SAINT'S YARD","tint":"8a8273","pattern":BALLAST,"at":[42,44],"poly":[[14,36],[86,34],[84,58],[66,72],[44,80],[18,82],[6,62]]},
	{"name":"SPOIL HEAPS","tint":"6b5742","pattern":BALLAST,"at":[118,52],"poly":[[94,24],[118,30],[150,-10],[210,-10],[210,200],[4,200],[8,94],[46,90],[74,80],[98,58]]}]
var GROUND=[
	# The one poured floor: the pad under the crusher.
	{"tint":"85807a","pattern":CONCRETE,"poly":[[-56,-24],[-26,-26],[-22,-2],[-30,6],[-56,6]]},
	{"tint":"8d8575","pattern":BALLAST,"soft":1.,"poly":[[-24,-30],[-14,-26],[-12,-14],[-20,-8],[-28,-16]]},
	# Relay court: fitted slabs of the quarry's own stone.
	{"tint":"8a8478","pattern":SLAB,"soft":.8,"poly":[[-10,-9],[0,-12],[10,-9],[13,1],[9,10],[-8,10],[-13,1]]},
	# Trodden oil and earth round the machines, grass where nobody drives.
	{"tint":"574a3c","pattern":BALLAST,"soft":1.4,"poly":[[-124,-8],[-98,-10],[-92,10],[-102,20],[-126,18]]},
	{"tint":"74734a","pattern":GRASS,"soft":3.,"poly":[[-152,18],[-150,-20],[-134,-26],[-130,8],[-138,26]]},
	{"tint":"74734a","pattern":GRASS,"soft":3.,"poly":[[-56,-52],[-40,-68],[-32,-60],[-44,-44]]},
	{"tint":"74734a","pattern":GRASS,"soft":3.,"poly":[[14,-34],[2,-24],[24,-6],[52,-2],[38,-14],[24,-24]]},
	# Walled gardens behind the lane.
	{"tint":"4f4a2c","pattern":BALLAST,"soft":.5,"poly":[[-104,88],[-84,96],[-88,108],[-108,102]]},
	{"tint":"5b5a34","pattern":BALLAST,"soft":.5,"poly":[[-58,98],[-38,98],[-38,112],[-56,110]]},
	{"tint":"7d6a50","pattern":BALLAST,"soft":1.,"poly":[[-94,58],[-74,60],[-58,68],[-60,76],[-80,70]]},
	# White dust where the masons work, cobbles on their loading place.
	{"tint":"999284","pattern":BALLAST,"soft":1.6,"poly":[[44,46],[64,44],[68,58],[56,64],[44,60]]},
	{"tint":"807868","pattern":COBBLE,"soft":.4,"poly":[[22,42],[36,40],[40,48],[34,64],[24,64]]},
	# Red spoil against brown.
	{"tint":"7a4f3a","pattern":BALLAST,"soft":2.6,"poly":[[106,84],[124,88],[140,86],[140,106],[116,108],[104,98]]},
	{"tint":"4d463f","pattern":BALLAST,"soft":2.6,"poly":[[122,34],[134,40],[136,54],[120,60],[108,50]]},
	# Rubble of old shots under the face, wet sand at the water.
	{"tint":"96907f","pattern":BALLAST,"soft":2.,"poly":[[60,-126],[92,-122],[108,-112],[88,-114],[64,-116]]},
	{"tint":"545b59","pattern":BALLAST,"soft":1.4,"poly":[[70,-84],[84,-88],[78,-70],[80,-52],[96,-44],[74,-46],[66,-66]]}]
var ENTRIES=[[-157,36],[22,131],[159,56],[-114,-121],[-142,-104],[-91,-112],[-48,-62],[2,-122],[60,-134],[112,-114],[134,-96],[152,-44],[156,4],[152,92],[104,114],[60,116],[-28,126],[-82,114],[-126,107],[-138,66],[-142,-34]]
var HOLES=[[-46,-20],[-30,-6],[-60,40],[-20,40],[-96,-4],[-122,8],[-134,-14],[-90,-52],[-108,-66],[-128,-88],[-106,-104],[-40,-48],[-26,-80],[8,-100],[20,-70],[34,-48],[28,-90],[60,-28],[92,-22],[122,-34],[60,-96],[100,-112],[76,-46],[70,-76],[96,-36],[62,50],[32,70],[74,64],[108,40],[126,56],[118,92],[140,92],[84,98],[56,104],[6,104],[-26,96],[-50,104],[-74,98],[-112,84],[-90,58],[-54,66],[24,-20]]
var POSTS=[[-132,-6],[146,8]]
var EVACS=[[-116,96],[-24,112],[128,102]]
var BLOCKS=[[-100,23],[-70,82],[94,46],[-78,-28],[-2,56],[118,76]]
var SHUT=[[-153,36],[22.4,126],[156,54]]

# ---- lots ------------------------------------------------------------------
var CORE=[[-40,33.6,184,"CRUSHER",17,3,1],[26,30,180,"ASSAY",6,0,0],[66,28.4,180,"BLASTING",19,1,0]]
var LOT=[46,30,180]
var SLOTS=[]
var MARK=[103,2.4,200]
var COTTAGES=[]
var HALLS=[[-110,4,0,8.,4.6,"works"]]
var CONES=[[-54,-16,3.4,"857d71"],[-20,-20,4.,"8f8778"],[-26,2,2.6,"746c62"]]
# Tips of the spoil heaps: x, y, radius, tint.
const TIPS=[[122,40,5.6,"5a524a"],[130,52,4.2,"665a4e"],[112,58,3.6,"5a524a"],[114,94,5.6,"7d5440"],[134,92,4.4,"86604a"],[104,104,4.2,"74503e"],[74,96,5.,"6b5a48"],[60,106,4.,"75644f"],[150,28,4.6,"5f554b"],[88,112,4.6,"6b5a48"],[40,104,4.2,"6b5a48"]]

func _init():
	draft()
	for v in HALLS:taken.append([Vector2(v[0],v[1]),maxf(v[3],v[4])+3.])
	for v in CORE+[LOT]:taken.append([Vector2(v[0],v[1]),7.4])
	for v in POSTS+EVACS:taken.append([Vector2(v[0],v[1]),7.])
	for v in TIPS+CONES:taken.append([Vector2(v[0],v[1]),v[2]+1.])
	for v in [[0,0,18.],[-40,-10,14.],[54,53,12.],[34,58,8.],[MARK[0],MARK[1],8.],[-114,-116,12.]]:taken.append([Vector2(v[0],v[1]),v[2]])
	var lane_=row("Miners' Lane",16.,14.,1,150.)
	COTTAGES=row("Miners' Lane",22.,13.,-1,140.)
	SLOTS=[
		{"take":4,"ids":[0,2,15,16,0],"at":lane_.slice(0,6)},
		{"take":2,"ids":[18,2,21],"at":row("Quarry Road",44.,16.,1,86.).slice(0,1)+row("Quarry Road",52.,17.,-1,96.).slice(0,2)},
		{"take":1,"ids":[23,18],"at":row("Tunnel Road",62.,16.,1,120.).slice(0,1)+row("Tunnel Road",30.,16.,-1,120.).slice(0,2)},
		{"take":2,"ids":[0,21,3],"at":row("South Road",66.,15.,1,130.).slice(0,2)+row("South Road",66.,15.,-1,130.).slice(0,2)},
		{"take":1,"ids":[19,2],"at":row("Spoil Road",16.,15.,1,110.).slice(0,2)},
		{"take":1,"ids":[17,15],"at":row("Dump Track",10.,15.,-1,80.).slice(0,1)+row("Dump Track",10.,15.,1,80.).slice(0,1)},
		{"take":1,"ids":[18,21],"at":row("Rim Track",50.,15.,-1,120.).slice(0,1)+row("Rim Track",50.,15.,1,120.).slice(0,1)}]

func shapes():return [LAND,JETTY]
func barred(p):return dug(0,p)>-3.

# Metres inside the lip of a step, measured on the ray from its middle. The lip
# wanders, as it does where rock was taken by hand.
func lip(i,a):
	var v=Vector2.from_angle(a)/RINGS[i][1]
	var k=v.angle()
	return (1.+.045*sin(k*3.+i)+.022*sin(k*7.+1.))/v.length()
func dug(i,p):
	var v=p-RINGS[i][0]
	return lip(i,v.angle())-v.length()
func ramp(i,p):
	var v=p-RINGS[i][0]
	for a in RINGS[i][2]:
		var d=Vector2.from_angle(deg_to_rad(a))
		if v.dot(d)>0. and absf(v.cross(d))<HALF:return true
	return false
func height(p):
	if p.x<-4. or p.y>8. or p.x>172.:return 0.
	var out=0.
	for i in 2:
		var m=dug(i,p)
		if m<=0.:break
		out-=STEP*clampf(m/(RAMP if m<RAMP and ramp(i,p) else 1.),0.,1.)
	return out

# ---- places of the game ----------------------------------------------------
var CRATES=[[-76,20],[56,14]]
var SITES=[[-126,32],[-90,30],[20,24],[60,6],[104,28],[130,30],[-64,-6],[-96,-40],[-122,-82],[-106,58],[-74,74],[-24,86],[2,54],[26,100],[92,48],[60,86],[118,82],[146,56],[-38,-34],[-6,-96],[-16,34],[30,6]]
var PLACES=[[-44,-30],[-126,-104],[-104,-104],[-66,70],[-46,92],[54,64],[72,48],[126,70],[86,90],[10,-112],[-140,4],[-94,-14],[-118,110],[142,-14],[50,-131],[6,40]]
var STACKS=[]
var OPEN=[[8,15,6.],[-114,-112,5.],[54,44,3.],[-24,112,6.],[-116,96,6.],[128,102,6.],[-44,8,3.]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Relay court: cut blocks and what the last shift left.
	["bags",-9,-10,30],["bags",10,-8,-35],["crates",12,5,0],["genset",-11,6,90],["bench",6,-12,0],["bodies",-6,9,20],["bag",3,9.6,0],
	# Crusher plant.
	["belt",-58,-2,90],["genset",-52,3,0],["pipes",-46,-29,0],["spool",-28,-28,0],["scrap",-60,-12,40],["tyres",-28,8.6,0],["tyres",-29.6,9.4,0],["cone",-36,8,0],["cone",-46,8.4,0],["pallets",-60,6,0],["bodies",-33,2.6,40],["container",-60,34,90,"6a5a45"],["bin",-30,30,0],["car",-52,31,10,"7c6a47"],["flood",-24,8,200],["hulk",-13,28,70],
	# Machine yard.
	["fleet",-92,2,95,3],["truck",-122,18.6,10],["coils",-98,-8,0],["tank",-124,-2,90],["scrap",-120,-10,30],["tyres",-99,12,0],["tyres",-99.8,13.4,0],["tyres",-98,13.6,0],["spool",-96,-12,0],["pipes",-112,-12,0],["cable",-104,14,0],
	# Tunnel mouth.
	["ties",-104,-90,20],["ties",-103,-87.6,24],["crates",-128,-98,0],["bags",-124,-101,0],["bags",-108,-101,0],["barrier",-123,-104,10],["flood",-106,-96,200],["genset",-130,-92,0],["bodies",-111,-95,20],["bodies",-124,-90,80],["bed",-130,-108,20],["bed",-127,-111,-20],["spool",-100,-112,0],["heap",-98,-86,0,"57524c",1.6],["cart",-132,-80,30],["snag",-138,-60,0],["tent",-102,-68,40,"6b7052"],["embers",-106,-71,0],
	# Miners' lane.
	["laundry",-88,63,-30],["laundry",-66,72,-10],["laundry",-40,72,6],["heap",-97,52,0,"2d2b2a",1.2],["heap",-70,68,0,"2d2b2a",1.2],["heap",-30,72.6,0,"2d2b2a",1.2],["handcart",-80,68,20],["bikes",-52,75,0],["bench",-92,76.4,140],["bench",-44,90,180],["kennel",-60,94,0],["bodies",-78,86,30],["bag",-62,79,0],["crops",-96,98,14,[3.4,1.8]],["crops",-48,103,2,[3.4,1.8]],["crops",-48,108,2,[3.4,1.8]],["shrine",-20,69,200],["car",-26,88,-6,"5f6a45"],["bin",-104,70,0],["trough",-36,94,0],
	# Saint's yard.
	["crates",26,46,0],["handcart",36,44,30],["pallets",24,58,0],["bench",68,58,200],["bags",45,62,40],["bodies",50,60,80],["genset",28,68,0],["logs",72,42,0],["spool",40,68,0],["cone",44,46,0],["shrine",60,60,180],
	# Spoil heaps.
	["belt",108,88,20],["belt",142,34,60],["hulk",98,70,40],["truck",120,72.6,40],["scrap",84,84,0],["scrap",138,100,30],["car",106,48,60,"8c4a33"],["boulder",96,92,0,1.1],["boulder",130,24,0,1.2],["boulder",66,112,0,1.],["tent",50,96,10,"857450"],["embers",45.6,98,0],["bodies",102,80,0],["tyres",128,66,0],["tyres",129.4,67,0],["snag",150,96,0],["snag",30,120,0],["billboard",36,122,10,"QUARRY"],
	# Rim and benches: things that rolled, slid or were dropped.
	["crates",40,-20,0],["pipes",62,-8.6,0],["spool",70,-24,0],["cone",74,-6,0],["cone",82,-6,0],["cone",74,-14,0],["cone",82,-14,0],["scrap",30,-60,0],["ties",18,-46,0],["boulder",36,-38,0,1.2],["boulder",27,-68,0,1.],["boulder",44,-90,0,1.3],["boulder",122,-33,0,1.1],["boulder",134,-36,0,1.2],["bodies",50,-26,0],["bodies",36,-84,0],["genset",90,-24,0],["hazmat",108,-101,0],
	# Floor.
	["pipes",72,-58,80],["genset",70,-62,0],["spool",74,-78,0],["crates",62,-60,0],["bodies",80,-46,0],["cable",74,-73,0],["boulder",60,-54,0,1.],["boulder",92,-94,0,1.],["scrap",92,-34,0],
	# Face: the shot that was never fired.
	["crates",62,-126,0],["crates",64.6,-126.4,20],["spool",73,-133.4,0],["spool",30,-127,0],["bags",40,-128.6,10],["bags",74,-126.4,-10],["barrier",47,-126,60],["barrier",38,-114,-40],["cone",60,-113,0],["cone",80,-114,0],["bodies",70,-127,0],["boulder",100,-122.4,0,1.],["boulder",106,-118,0,1.1],["boulder",22,-128,0,1.2],["tent",10,-122,10,"6b7052"],["bed",4,-116,30],["flood",46,-128,180],
	# West gate and rim.
	["barrier",-146,31,10],["car",-140,38,-20,"6b7052"],["billboard",-128,42,14,"STONE CO"],["snag",-44,-58,0],["snag",-30,-88,0],["stump",-52,-48,0],["logs",-60,-40,20],["bags",-33,-49,30]]
var EITHER=[
	[[["hulk",44,8,8],["bodies",40,9,0]],[["logs",44,6,0],["bags",52,7,0]]],
	[[["truck",-84,30,96]],[["car",-84,30,100,"8c4a33"],["bag",-80,31,0]]],
	[[["tent",-54,-46,10,"7f8a62"],["bed",-58,-48,0]],[["scrap",-54,-46,30]]],
	[[["cart",-6,40,60]],[["pallets",-6,40,0]]]]
const FILL=[
	[["boulder"],["reeds","low"],["heap"],["scrap"],["reeds","low"],["boulder",.7],["boards"]],
	[["pallets"],["scrap"],["spool"],["heap","857d71",1.1],["crates"],["pipes"]],
	[["boulder",.8],["heap","7d7a72",1.],["boulder",1.1],["scrap"]],
	[["boulder"],["heap","8f8778",1.2],["boulder",1.3],["spool"],["boulder",.7]],
	[["ties"],["boulder"],["heap","57524c",1.2],["crates"],["snag"],["scrap"]],
	[["reeds","low"],["logs"],["reeds",[1.2,1.]],["bin"],["drystone"],["stump"],["reeds","low"]],
	[["pallets"],["heap","999284",.9],["crates"],["boards"]],
	[["heap","6b5a48",1.4],["boulder"],["scrap"],["heap","7d5440",1.2],["snag"],["reeds","low"]]]
var FENCES=[]
var OAKS=[]
# The hazard of the place: fuel by the plant, and powder under the face.
var DRUMS=[[-50,10],[-24,-32],[-58,-22],[-63,28],[-88,-8],[-100,-14],[-122,23],[58,-134.4],[67,-134],[68,-134.8],[79,-133],[83,-125.4],[36,-126],[27,-124],[74,30.4],[79,26],[112,34],[100,60],[141,75],[-100,-60],[-122,-94],[-104,-98],[-92,42],[-18,92],[38,48],[14,100],[-44,-40]]
var LAMPS=[[-136,40],[-104,30],[-70,16],[-20,22],[26,8],[52,20],[84,8],[108,26],[132,42],[-62,-8],[-78,-22],[-100,-44],[-124,-76],[-124,-98],[-116,42],[-104,64],[-84,84],[-60,78],[-36,88],[-14,72],[-8,40],[8,80],[30,98],[90,40],[82,72],[56,88],[34,84],[104,64],[134,78],[-44,-42],[-14,-66],[2,-100],[38,-118],[18,120]]

func beyond(_p):return "rocks"
func furnish(b):Parts.furnish(b,self)
func edge(b):Parts.edge(b)
func shoreline(b):Parts.shoreline(b)
