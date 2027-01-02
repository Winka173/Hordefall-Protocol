extends "res://old/area_lots.gd"
# Mercy Clinic. A modern hospital campus in the middle of a city. The ring road
# holds the bed tower, four wards, and the drained therapy pool. West of it the
# car park became a triage camp, north-east lie the cold store and laboratories,
# east the landing deck where nobody came to fetch the last stretchers. South of
# the boulevard: the pharmacy street with its queue, and the old chapel garden.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_clinic_parts.gd")
const TURN=0.
var START=[-6,44]
var LAND=[[-168,-28],[-164,-58],[-172,-84],[-162,-112],[-140,-136],[-110,-142],[-90,-156],[-64,-168],[-32,-166],[-20,-148],[0,-142],[18,-152],[42,-168],[80,-170],[112,-160],[138,-144],[146,-118],[158,-100],[154,-70],[136,-52],[134,-28],[152,-10],[158,20],[150,52],[134,76],[106,92],[76,88],[54,72],[34,76],[20,94],[-10,104],[-50,102],[-84,108],[-110,96],[-124,72],[-118,50],[-136,36],[-162,26],[-172,0]]
# The landing deck counts as ground of its own.
const DECK_=[[104,-32],[124,-32],[124,-12],[104,-12]]
var WATER=[]
# The drained therapy pool: a beach in the west, steps out in the east.
const PIT=Rect2(-4,-94,26,16)
const DEPTH=1.25
const PAD=Vector2(114,-22)
# Everything but the old garden is poured concrete and glass.
const MODERN=["EMERGENCY COURT","THE WARDS","TRIAGE CAMP","COLD STORE","LAST FLIGHT","PHARMACY STREET","NURSES' HOMES"]
var ROADS=[
	["Mercy Boulevard",TAR,4.2,[[-212,-6],[-166,-2],[-130,4],[-98,16],[-64,26],[-28,29],[8,28],[42,21],[78,14],[112,12],[146,8],[204,4]]],
	["Ring Road",TAR,3.6,[[-98,16],[-104,-8],[-104,-36],[-98,-64],[-78,-88],[-48,-102],[-14,-106],[24,-104],[58,-94],[82,-72],[92,-44],[90,-14],[78,14]]],
	["Ambulance Loop",TAR,3.2,[[-28,29],[-32,10],[-23,-7],[0,-13],[23,-8],[34,7],[42,21]]],
	["Pharmacy Street",TAR,3.2,[[-98,16],[-104,38],[-96,62],[-68,74],[-34,72],[-6,62],[8,44],[8,28]]],
	["Laboratory Road",TAR,3.2,[[58,-94],[60,-116],[76,-138],[106,-142],[128,-126],[132,-98],[120,-74],[92,-46]]],
	["Car Park Road",TAR,3.,[[-104,-36],[-128,-42],[-148,-62],[-150,-94],[-130,-118],[-98,-126],[-72,-124],[-52,-124]]],
	["North Avenue",TAR,3.4,[[-48,-102],[-52,-124],[-48,-148],[-50,-176],[-52,-232]]],
	["South Avenue",TAR,3.4,[[-34,72],[-36,92],[-40,114],[-42,170]]],
	["Chapel Road",TAR,3.,[[42,21],[46,42],[64,62],[94,68],[124,56],[134,32],[130,10]]],
	["East Gate",TAR,3.2,[[132,-98],[158,-92],[204,-96]]],
	["West Gate",TAR,3.2,[[-148,-62],[-172,-70],[-212,-76]]],
	["Homes Road",TAR,3.,[[-50,-137],[-26,-132],[0,-127],[26,-128],[60,-118]]],
	["Colonnade",PAVE,2.4,[[-103,-30],[-76,-30],[-50,-29],[-34,-24],[-23,-7]]],
	["East Walk",PAVE,2.2,[[23,-8],[36,-24],[60,-30],[91,-30]]],
	["Service Lane",PAVE,2.2,[[-26,-105],[-28,-84],[-30,-64],[-31,-42],[-34,-24]]],
	["Pool Walk",PAVE,2.,[[32,-103],[37,-82],[36,-58],[36,-24]]],
	["Loading Lane",PAVE,2.2,[[-30,-64],[-4,-66],[36,-63]]],
	["Arcade",PAVE,2.2,[[-68,74],[-64,52],[-58,27]]],
	["Garden Walk",SOIL,1.5,[[46,42],[70,38],[94,40],[116,34],[133,28]]],
	["Memorial Path",SOIL,1.4,[[74,38],[79,52],[81,66]]]]
var DISTRICTS=[
	{"name":"EMERGENCY COURT","tint":"868b91","pattern":CONCRETE,"at":[2,8],"poly":[[-260,-260],[260,-260],[260,260],[-260,260]]},
	{"name":"THE WARDS","tint":"828990","pattern":CONCRETE,"at":[-44,-38],"poly":[[-98,14],[-104,-8],[-104,-36],[-98,-64],[-78,-88],[-48,-102],[-14,-106],[24,-104],[58,-94],[82,-72],[92,-44],[90,-14],[78,12],[42,19],[34,6],[24,-16],[-24,-16],[-34,8],[-30,26],[-64,24]]},
	{"name":"TRIAGE CAMP","tint":"6a6a70","pattern":YARD,"at":[-126,-80],"poly":[[-260,0],[-166,0],[-130,2],[-98,14],[-104,-8],[-104,-36],[-98,-64],[-78,-88],[-48,-102],[-52,-124],[-49,-146],[-50,-260],[-260,-260]]},
	{"name":"NURSES' HOMES","tint":"7c7b7b","pattern":SLAB,"at":[0,-118],"poly":[[-48,-102],[-14,-106],[24,-104],[58,-94],[60,-116],[70,-130],[70,-260],[-50,-260],[-49,-146],[-52,-124]]},
	{"name":"COLD STORE","tint":"757f82","pattern":CONCRETE,"at":[98,-88],"poly":[[58,-94],[82,-72],[92,-46],[120,-58],[260,-60],[260,-260],[70,-260],[70,-130],[60,-116]]},
	{"name":"LAST FLIGHT","tint":"75787a","pattern":YARD,"at":[114,-38],"poly":[[92,-46],[120,-58],[260,-60],[260,6],[146,8],[112,12],[78,14],[90,-14]]},
	{"name":"PHARMACY STREET","tint":"7e8187","pattern":SLAB,"at":[-40,50],"poly":[[-260,0],[-166,0],[-130,4],[-98,16],[-64,26],[-28,29],[8,28],[22,26],[26,60],[24,260],[-260,260]]},
	{"name":"CHAPEL GARDEN","tint":"6f7a44","pattern":GRASS,"at":[80,44],"poly":[[22,26],[42,21],[78,14],[112,12],[146,8],[260,6],[260,260],[24,260],[26,60]]}]
var GROUND=[
	# Court: pale fresh slabs round the relay, dark apron under the tower.
	{"tint":"979ea4","pattern":CONCRETE,"poly":[[-24,24],[-27,10],[-19,-3],[0,-9],[19,-4],[29,8],[36,18],[8,23]]},
	{"tint":"74767a","pattern":YARD,"poly":[[-24,-16],[24,-16],[24,-23],[-24,-23]]},
	# Lawns in the ward courts, inside their kerbs.
	{"tint":"6d7843","pattern":GRASS,"soft":0.,"poly":[[-80,-42],[-50,-42],[-50,-34],[-80,-34]]},
	{"tint":"6d7843","pattern":GRASS,"soft":0.,"poly":[[50,-43],[76,-43],[76,-35],[50,-35]]},
	{"tint":"6d7843","pattern":GRASS,"soft":0.,"poly":[[50,-25],[78,-25],[78,-17],[50,-17]]},
	{"tint":"8b8577","pattern":COBBLE,"soft":0.,"poly":[[-76,-69],[-46,-69],[-46,-58],[-76,-58]]},
	# Pool: tiled deck and the basin.
	{"tint":"93a0a2","pattern":SLAB,"soft":0.,"poly":[[-12,-99],[29,-99],[29,-73],[-12,-73]]},
	{"tint":"7fa3a2","pattern":COBBLE,"soft":0.,"poly":[[-4,-94],[22,-94],[22,-78],[-4,-78]]},
	{"tint":"77756e","pattern":YARD,"soft":0.,"poly":[[-26,-62],[33,-60],[33,-56],[16,-56],[-26,-57]]},
	# Camp: the colours of triage, faded into the tar.
	{"tint":"70524c","pattern":YARD,"soft":0.,"poly":[[-143,-90],[-126,-90],[-126,-68],[-143,-68]]},
	{"tint":"797048","pattern":YARD,"soft":0.,"poly":[[-122,-90],[-107,-90],[-107,-68],[-122,-68]]},
	{"tint":"566850","pattern":YARD,"soft":0.,"poly":[[-138,-64],[-112,-64],[-112,-48],[-128,-46]]},
	{"tint":"868a8c","pattern":CONCRETE,"poly":[[-96,-118],[-62,-117],[-58,-106],[-80,-96],[-104,-104]]},
	# Homes: a coloured play court and gravel under the washing lines.
	{"tint":"6d7d78","pattern":CONCRETE,"soft":0.,"poly":[[-10,-122],[10,-121],[10,-109],[-10,-109]]},
	{"tint":"8a7a60","pattern":BALLAST,"soft":.8,"poly":[[18,-122],[52,-114],[50,-104],[20,-110]]},
	{"tint":"6d7843","pattern":GRASS,"soft":.6,"poly":[[-44,-160],[-24,-160],[-14,-142],[-40,-140]]},
	{"tint":"6d7843","pattern":GRASS,"soft":.6,"poly":[[34,-160],[66,-166],[68,-144],[30,-138]]},
	# Cold store: wet dark yard, and the ground the acid ate.
	{"tint":"66696b","pattern":YARD,"soft":0.,"poly":[[72,-116],[112,-122],[120,-108],[116,-92],[86,-86],[74,-96]]},
	{"tint":"6d7140","pattern":BALLAST,"soft":1.8,"poly":[[118,-116],[127,-114],[126,-100],[117,-102]]},
	{"tint":"8c8f8b","pattern":STEEL,"soft":0.,"poly":[[84,-160],[112,-154],[112,-148],[84,-150]]},
	# Landing deck and the gravel strip around it.
	{"tint":"8a7f6c","pattern":BALLAST,"soft":0.,"poly":[[100,-36],[128,-36],[128,-8],[100,-8]]},
	{"tint":"5e6266","pattern":CONCRETE,"soft":0.,"poly":DECK_},
	# Pharmacy street: red paving in the square, tar behind the shops.
	{"tint":"8a6a5c","pattern":COBBLE,"soft":0.,"poly":[[-54,36],[-14,37],[-4,46],[-14,56],[-34,62],[-54,58]]},
	{"tint":"66656a","pattern":YARD,"soft":0.,"poly":[[-94,34],[-72,34],[-72,60],[-88,56],[-95,44]]},
	# Garden: chapel square, beds, gravel and the graves.
	{"tint":"8b8577","pattern":COBBLE,"soft":0.,"poly":[[86,48],[108,46],[110,58],[90,61]]},
	{"tint":"7a6a50","pattern":BALLAST,"soft":.5,"poly":[[54,46],[66,44],[70,54],[60,56]]},
	{"tint":"5f6d3c","pattern":GRASS,"soft":.8,"poly":[[98,18],[126,16],[128,26],[112,30],[96,32]]},
	{"tint":"7c6f55","pattern":BALLAST,"soft":.6,"poly":[[100,72],[126,66],[132,72],[106,86]]}]
var ENTRIES=[[-165,-8],[-167,-66],[-154,-121],[-101,-146],[-54,-160],[-8,-141],[34,-159],[96,-162],[141,-134],[153,-92],[133,-40],[150,2],[154,38],[120,82],[66,78],[14,95],[-37,99],[-96,99],[-119,60],[-150,28]]
var HOLES=[[-124,-14],[-156,-50],[-154,-104],[-116,-134],[-76,-146],[-70,-112],[-28,-146],[20,-140],[62,-152],[122,-150],[144,-106],[140,-78],[104,-62],[70,-80],[44,-90],[-20,-92],[-44,-90],[-88,-72],[-90,-46],[-88,-20],[-42,-52],[-16,-60],[44,-44],[82,-54],[80,-16],[28,-40],[130,-46],[140,-4],[104,2],[146,30],[132,66],[90,82],[58,50],[34,62],[24,46],[4,76],[-20,82],[-60,92],[-98,80],[-112,52],[-114,22],[-140,16],[-84,64],[-48,42],[-20,46],[-60,10],[-14,16],[20,12],[-36,6]]
var POSTS=[[-88,-104],[108,30]]
var EVACS=[[-118,-30],[114,-46],[-24,88]]
var BLOCKS=[[-104,-22],[-138,-52],[92,-32],[128,-114],[-100,30],[52,50],[-66,-94],[10,-128]]
var SHUT=[[-160,-1],[-48,-156],[146,8],[-39,98],[151,-94],[-165,-67]]

# ---- buildings -------------------------------------------------------------
var CORE=[[-44,-9,0,"TRIAGE",11,0,1],[52,-78,-90,"BLOOD BANK",12,0,0],[-79,6.6,-14,"AMBULANCES",16,0,1]]
var LOT=[60,5.6,10]
var SLOTS=[]
var MARK=[-15,16,24]
# Wards one runs through: [x, y, degrees, half length, half depth, rooms, what].
var HALLS=[[-64,-50,0,13.,5.5,3,"ward"],[-61,-77,0,11.,4.8,3,"theatre"],[-68,-10,0,9.,4.6,2,"ward"],[62,-51,0,12.,5.4,3,"kids"],[62,-10,0,11.,4.4,3,"ward"],[96,-154,0,12.,4.6,3,"morgue"]]

func _init():
	draft()
	for v in HALLS:taken.append([Vector2(v[0],v[1]),v[3]+3.])
	for v in [[0,-38,24.],[9,-86,22.],[0,0,20.],[114,-22,18.],[-126,-78,26.],[96,-106,20.],[98,52,13.],[0,-115,13.],[-34,48,17.],[122,-108,8.],[118.6,-88,8.]]:taken.append([Vector2(v[0],v[1]),v[2]])
	for v in POSTS+EVACS:taken.append([Vector2(v[0],v[1]),8.])
	for v in CORE:taken.append([Vector2(v[0],v[1]),8.])
	taken.append([Vector2(LOT[0],LOT[1]),8.])
	taken.append([Vector2(START[0],START[1]),9.])
	SLOTS=[
		{"take":6,"ids":[10,3,6,4,9,5,10],"at":row("Pharmacy Street",58.,13.4,-1,176.).slice(0,4)+row("Pharmacy Street",30.,14.,1,100.).slice(0,2)},
		{"take":3,"ids":[8,1,6],"at":row("Mercy Boulevard",52.,15.,-1,110.).slice(0,1)+row("Pharmacy Street",12.,14.,-1,56.).slice(0,1)+row("South Avenue",8.,13.,1).slice(0,1)+row("South Avenue",8.,13.,-1).slice(0,1)},
		{"take":4,"ids":[1,0,1,8],"at":row("Homes Road",12.,15.,-1).slice(0,3)+row("Homes Road",60.,15.,1).slice(0,1)},
		{"take":4,"ids":[34,13,14,20,33],"at":row("Laboratory Road",42.,15.,1,120.).slice(0,1)+row("Laboratory Road",96.,16.,-1).slice(0,2)+row("Laboratory Road",120.,14.,1).slice(0,2)},
		{"take":4,"ids":[28,11,30,15],"at":row("Car Park Road",16.,16.,-1,70.).slice(0,1)+row("Car Park Road",92.,18.,-1).slice(0,2)+row("Car Park Road",130.,14.,1).slice(0,1)},
		{"take":2,"ids":[32,11],"at":row("Ring Road",272.,18.,1,330.).slice(0,1)+row("Mercy Boulevard",300.,16.,1).slice(0,1)},
		{"take":2,"ids":[12,13],"at":row("Ring Road",26.,16.,-1,90.).slice(0,1)+row("Ring Road",250.,16.,-1,320.).slice(0,1)},
		{"take":3,"ids":[0,7,0],"at":row("Chapel Road",46.,16.,-1).slice(0,2)+row("Chapel Road",126.,16.,-1).slice(0,1)}]
	# Pavements run beside every road, under all that is painted later.
	for l in lines:
		if l[3]==TAR:GROUND.push_front({"tint":"8b8f93","pattern":SLAB,"soft":0.,"poly":strip(l[2],l[1]+2.)})

func shapes():return [LAND,DECK_]

func height(p):
	if not PIT.has_point(p):return 0.
	# A beach from the west; the way out in the east is a ramp of its own.
	var down=smoothstep(PIT.position.x,PIT.position.x+11.,p.x)
	if absf(p.y+86.)<2.1:down=minf(down,smoothstep(PIT.end.x,PIT.end.x-6.,p.x))
	return -DEPTH*down

# ---- places of the game ----------------------------------------------------
var CRATES=[[-14,31],[24,22]]
var SITES=[[-120,2],[-104,-20],[-146,-80],[-116,-122],[-70,-94],[-46,-134],[10,-124],[60,-110],[92,-140],[126,-86],[88,-60],[92,-18],[118,12],[134,40],[96,68],[50,46],[2,52],[-50,76],[-100,56],[-80,22],[-30,-8],[26,-104]]
var PLACES=[[9,-86],[-64,-49],[62,-51],[96,-153],[-134,-86],[-112,-76],[118,-126],[98,-101],[114,-22],[98,54],[62,50],[-82,46],[-30,48],[-52,-64],[-2,-115],[46,-152],[-66,-140],[142,18],[-142,8],[24,-70],[-94,88],[120,76]]
var STACKS=[]
var OPEN=[[0,0,12.],[-34,48,9.],[9,-86,9.],[-126,-78,8.],[114,-22,10.],[96,-104,9.],[98,53,8.],[-2,-115,8.],[-64,-38,5.],[62,-39,5.],[-6,44,7.]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Court.
	["wheelchair",-9,-17,40],["wheelchair",11,-18,200],["bag",-7,5,30],["bag",8,-7,80],["papers",5,6,0],["papers",-10,-6,20],
	# Wards: benches face the lawns, things carried out in a hurry stand by doors.
	["bench",-72,-32.4,0],["bench",-58,-32.4,0],["wheelchair",-80,-40,60],["bed",-47,-46,80],["bed",-49,-60,20],["planter",-46,-36,0],["dumpster",-84,-56,90],["genset",-44,-72,90],["tank",-40,-82,0],
	["bench",56,-33,180],["bench",70,-33,180],["bikes",82,-38,90],["sandpit",70,-39,0],["bed",48,-15,75],["wheelchair",47,-6,20],["planter",79,-6,90],["dumpster",80,-48,90],
	["bench",-9,-76,0],["bench",27,-90,-90],["wheelchair",27,-80,40],
	# Loading yard.
	["dumpster",-20,-59,0],["dumpster",-16,-59,0],["pallets",-10,-58.6,0],["crates",20,-58.4,0],["trolley",27,-58.6,0],
	# Camp.
	["genset",-104,-94,0],["tank",-100,-98,0],["flood",-143,-66,140],["flood",-106,-92,-40],["flood",-124,-65,0],["crates",-104.6,-84,90],["crates",-104.6,-79,90],["bodies",-146,-78,90],
	["car",-92,-112,80,"8b5344"],["car",-76,-112,84,"6b7a80"],["bikes",-66,-108,0],
	# Homes.
	["court",0,-115.4,0],["laundry",26,-113,14],["laundry",34,-111,14],["laundry",42,-109,14],["sandpit",-24,-114,0],["bench",-14,-111,90],["bench",13,-118,-90],["car",-34,-124,8,"a19a88"],["car",44,-116,20,"8d8a7c"],["dumpster",56,-124,20],["bikes",16,-107,0],
	# Cold store.
	["hazmat",112,-100,40],["hazmat",121,-120,10],["pipes",90,-90,20],["valve",114,-116,0],["vents",84,-132,0],["genset",80,-90,0],["tank",124,-94,90],["cryo",104,-122,0],["cryo",108,-120,30],["coils",90,-124,10],
	# Landing deck.
	["tank",134,-20,0],["flood",101,-37,30],["flood",127,-37,-30],["flood",101,-7,150],["crates",131,-14,90],["car",104,4,84,"6b7a80"],
	# Pharmacy street.
	["booth",-20,41,200],["planter",-50,40,0],["planter",-50,54,0],["bench",-46,40,0],["bench",-46,55,180],["cart",-28,57,30],["bikes",-14,54,40],["mailbox",-56,34,0],["tyres",-90,38,0],["dumpster",-74,58,0],["pallets",-90,52,0],["car",-80,40,90,"8b5344"],
	["car",-20,30,95,"6b7a80"],["car",-78,24,110,"a19a88"],["bin",0,54,0],["bin",-58,44,0],["cart",-88,66,200],
	# Garden.
	["bench",84,46,60],["bench",110,49,-60],["bench",76,32,180],["graves",106,76,20],["graves",112,74,20],["graves",118,71,20],["graves",124,70,20],["graves",110,81,20],["graves",117,78,20],["graves",124,76,20],["crops",58,48,15,[3.4,1.6]],["crops",63,51,15,[3.4,1.6]],["trough",68,46,0],["shed",56,58,40],["logs",140,60,60],["cart",54,44,30]]
var EITHER=[
	[[["hesco",-20,34,8,3],["bags",-26,24,60]],[["car",-22,33,70,"8b5344"],["cone",-18,33,0]]],
	[[["bed",30,-30,20],["bed",33,-27,60]],[["hesco",30,-30,40,3]]],
	[[["truck",-118,-98,86]],[["container",-118,-98,86,"6a7f7a"],["crates",-110,-98,0]]],
	[[["hulk",-100,-114,60]],[["fleet",-98,-114,70,2]]],
	[[["fleet",84,-110,100,4]],[["scrap",84,-110,0],["cone",80,-108,0]]],
	[[["fleet",-6,71,20,4],["cone",-2,72,0]],[["hulk",-6,71,20]]],
	[[["car",118,2,100,"8b5344"]],[["bodies",118,2,0],["bag",121,3,0]]]]
# Loose things stay few on the paving. What tells a story is placed above.
const FILL=[
	[["papers"],["cone"],["papers"],["bin"],["bag"]],
	[["planter"],["reeds","bush"],["papers"],["bench"],["bin"],["oak"],["wheelchair"],["bag"]],
	[["cone"],["papers"],["bed"],["crates"],["bag"],["barrier"],["cart"],["tyres"]],
	[["bin"],["planter"],["oak"],["reeds","bush"],["bikes"],["papers"],["bag"],["oak"]],
	[["pallets"],["spool"],["cone"],["scrap"],["pipes"],["crates"],["papers"]],
	[["cone"],["papers"],["bag"],["crates"],["bed"],["bin"]],
	[["bin"],["planter"],["papers"],["cart"],["bag"],["bikes"],["oak"],["bench"]],
	[["oak"],["hedge",4.4],["reeds","bush"],["oak"],["bench"],["reeds","bush"],["oak"],["hedge",4.4]]]
var FENCES=[]
var DRUMS=[[-86,-48],[-104,-91],[-103,-92],[-22,-58],[76,-104],[77,-105],[110,-94],[86,-132],[131,-24],[131,-25.2],[-90,42],[-91,43],[-82,14],[62,-126],[28,18],[-58,-118]]
var OAKS=[[-78,-38],[-66,-37],[-53,-39],[53,-40],[74,-38],[54,-21],[64,-20],[75,-22],[-38,-152],[-26,-150],[40,-152],[56,-156],[62,-146],[56,36],[66,30],[80,28],[92,24],[122,22],[136,18],[142,44],[128,62],[116,62],[72,56],[84,74],[94,80],[112,88],[60,64],[48,56],[30,58],[34,40],[-112,72],[-104,86]]
var LAMPS=[[-120,8],[-104,2],[-80,28],[-44,22],[-20,36],[14,34],[50,12],[74,20],[120,18],[-34,4],[-26,-12],[28,-14],[38,12],[-110,-30],[-92,-60],[-66,-90],[-28,-98],[10,-99],[44,-92],[72,-86],[84,-50],[84,-20],[-134,-50],[-142,-74],[-140,-102],[-108,-116],[-58,-134],[-20,-138],[24,-134],[54,-104],[70,-122],[100,-134],[122,-112],[124,-88],[-108,44],[-88,58],[-56,66],[-28,64],[2,46],[-44,86],[48,34],[60,54],[90,60],[118,52],[126,30]]

# Filler stands in groups with calm ground between them; paving stays barer than
# the garden. The story pieces are placed by hand.
func calm(p):
	var cell=(p/11.).floor()
	var share=.35 if garden(p) else .72
	return absf(sin(cell.x*12.99+cell.y*78.23)*437.58)-floorf(absf(sin(cell.x*12.99+cell.y*78.23)*437.58))<share
func garden(p):return p.x>24. and p.y>18.

func beyond(_p):return "homes"
func furnish(b):Parts.furnish(b,self)
# Hoardings, blast walls and the fronts of the next blocks.
func edge(b):Parts.edge(b)
