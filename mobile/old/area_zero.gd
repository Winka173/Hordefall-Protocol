extends "res://old/area_lots.gd"
# Ground Zero. Downtown on a grid, cut by one diagonal. In the middle Clock
# Square, where four painted lanes of luggage still wait for three buses. South
# of it the avenue stands full of cars from end to end. West the street has
# caved in over the metro, east the Zenith tower lies on its side and one runs
# through its storeys. North: the exchange under a drift of paper and the glass
# offices. South: the neon lane and the building site with its broken crane.
# The drawing lies square, the city does not, see turn(). Rows hold the metres
# and degrees of the drawing: x to the right, y towards the camera.
const Parts=preload("res://old/area_zero_parts.gd")
const City=preload("res://old/area_city.gd")
const TURN=.19
const MODERN=true
var START=[3,47]
var LAND=[[-134,-112],[-104,-112],[-104,-140],[-36,-140],[-36,-126],[34,-126],[34,-150],[104,-150],[104,-132],[150,-132],[150,-92],[166,-92],[166,-8],[152,-8],[152,44],[166,44],[166,100],[140,100],[140,132],[58,132],[58,118],[-20,118],[-20,134],[-92,134],[-92,112],[-134,112],[-134,52],[-150,52],[-150,-40],[-134,-40]]
# The tower where it fell. It has a shade of its own on the map page.
var TOWER=[[58,-36.4],[120,-36.4],[120,-23.6],[58,-23.6]]
var WATER=[]
# The metro hall under the street that is gone, and its three ways down.
const PIT=Rect2(-104,-30,48,17)
const DEPTH=1.6
const WAYS=[[1,-24.,-18.,7.],[3,-21.,-15.,7.],[0,-84.,-79.,6.]]
var ROADS=[
	["Meridian Avenue",TAR,8.,[[-214,26],[-150,26],[-96,26],[-40,26],[20,26],[80,26],[140,26],[214,26]]],
	["Broadway",TAR,3.8,[[-206,-202],[-166,-162],[-124,-118],[-100,-95],[-70,-63],[-40,-32],[-24,-14],[-18,6],[-18,20]]],
	["Ninth Street",TAR,3.6,[[46,-222],[46,-150],[46,-120],[46,-92],[46,-60],[46,-20],[46,20]]],
	["Exchange Street",TAR,3.6,[[-97,-92],[-60,-92],[-20,-92],[12,-92],[46,-92]]],
	["Bourse Street",TAR,3.6,[[46,-92],[74,-92],[102,-92],[128,-92]]],
	["Harbour Street",TAR,3.6,[[128,-92],[128,-60],[128,-30],[128,0],[128,20]]],
	["First Street",TAR,3.6,[[-112,-107],[-116,-84],[-116,-50],[-116,-20],[-116,20]]],
	["Quay Street",TAR,3.6,[[-116,32],[-116,60],[-116,92]]],
	["Canal Street",TAR,3.4,[[-116,92],[-60,92],[0,92],[46,92]]],
	["Lower Ninth",TAR,3.6,[[46,32],[46,60],[46,92]]],
	["Site Road",TAR,3.4,[[46,92],[70,92],[100,92],[128,92]]],
	["Dock Street",TAR,3.6,[[128,32],[128,60],[128,92]]],
	["Broadway South",TAR,3.4,[[24,30],[34,38],[46,50]]],
	["Crane Road",TAR,3.2,[[46,50],[58,61],[74,76],[90,92]]],
	["Bank Street",TAR,3.4,[[-20,-92],[-20,-112],[-20,-140],[-20,-214]]],
	["Ferry Street",TAR,3.4,[[10,92],[10,106],[10,130],[10,204]]],
	["Pier Street",TAR,3.4,[[128,92],[128,110],[128,140],[128,214]]],
	["Neon Lane",PAVE,3.,[[-116,60],[-80,60],[-40,60],[0,60],[46,62]]],
	["Arcade Passage",PAVE,2.4,[[-56,30],[-56,60],[-56,92]]],
	["Theatre Walk",PAVE,2.4,[[-40,-32],[-22,-38],[10,-38],[46,-38]]],
	["Zenith Walk",PAVE,2.4,[[46,-54],[70,-54],[100,-55],[128,-56]]],
	["Glass Walk",PAVE,2.4,[[46,-124],[62,-123],[76,-119],[80,-108],[98,-102],[116,-101],[128,-92]]],
	["Site Track",SOIL,2.3,[[90,92],[92,78],[86,62],[84,46],[84,32]]]]
var DISTRICTS=[
	{"name":"CLOCK SQUARE","tint":"878078","pattern":COBBLE,"soft":0.,"at":[8,-6],"poly":[[-290,-290],[290,-290],[290,290],[-290,290]]},
	{"name":"GRIDLOCK","tint":"66656c","pattern":SLAB,"soft":0.,"at":[-70,26],"poly":[[-290,12],[290,12],[290,40],[-290,40]]},
	{"name":"BROKEN METRO","tint":"7d868a","pattern":SLAB,"soft":0.,"at":[-80,-9],"poly":[[-290,-66],[-74,-66],[-40,-32],[-24,-14],[-18,6],[-18,12],[-290,12]]},
	{"name":"PAPER STREET","tint":"8a8272","pattern":SLAB,"soft":0.,"at":[-40,-99],"poly":[[-290,-290],[46,-290],[46,-64],[-72,-64],[-74,-66],[-290,-66]]},
	{"name":"GLASS PLAZA","tint":"73828a","pattern":CONCRETE,"soft":0.,"at":[100,-99],"poly":[[46,-290],[290,-290],[290,-84],[46,-84]]},
	{"name":"FALLEN TOWER","tint":"817a70","pattern":CONCRETE,"soft":0.,"at":[88,-17],"poly":[[46,-84],[290,-84],[290,12],[46,12]]},
	{"name":"NEON LANE","tint":"655a60","pattern":SLAB,"soft":0.,"at":[-30,60],"poly":[[-290,40],[36,40],[46,50],[46,92],[34,290],[-290,290]]},
	{"name":"CRANE YARD","tint":"7a6549","pattern":BALLAST,"soft":0.,"at":[90,84],"poly":[[36,40],[290,40],[290,290],[34,290],[46,92],[46,50]]}]
var GROUND=[
	# Square: a pale inlaid ring for the clock, the four lanes in faded colours.
	{"tint":"9a948a","pattern":SLAB,"soft":0.,"poly":[[-11,-11],[11,-11],[11,11],[-11,11]]},
	{"tint":"6f7f85","pattern":SLAB,"soft":0.,"poly":[[14.6,-25],[19.4,-25],[19.4,14],[14.6,14]]},
	{"tint":"857a56","pattern":SLAB,"soft":0.,"poly":[[20.6,-25],[25.4,-25],[25.4,14],[20.6,14]]},
	{"tint":"7d6058","pattern":SLAB,"soft":0.,"poly":[[26.6,-25],[31.4,-25],[31.4,14],[26.6,14]]},
	{"tint":"66705c","pattern":SLAB,"soft":0.,"poly":[[32.6,-25],[37.2,-25],[37.2,14],[32.6,14]]},
	# Metro: the hall floor in small tiles, the track bed, raw earth at the lip.
	{"tint":"6d6354","pattern":BALLAST,"soft":1.2,"poly":[[-108,-33],[-53,-33],[-53,-10],[-108,-10]]},
	{"tint":"8f9690","pattern":COBBLE,"soft":0.,"poly":[[-104,-30],[-56,-30],[-56,-13],[-104,-13]]},
	{"tint":"57534f","pattern":BALLAST,"soft":0.,"poly":[[-104,-30],[-56,-30],[-56,-25.6],[-104,-25.6]]},
	{"tint":"68676c","pattern":YARD,"soft":0.,"poly":[[-108,-62],[-82,-62],[-60,-44],[-60,-38],[-108,-38]]},
	# Exchange: pale steps before the columns, tar behind the bank.
	{"tint":"9d9789","pattern":SLAB,"soft":0.,"poly":[[-90,-113],[-42,-113],[-42,-98],[-90,-98]]},
	{"tint":"66656a","pattern":YARD,"soft":0.,"poly":[[14,-124],[32,-124],[32,-98],[14,-98]]},
	{"tint":"66705c","pattern":GRASS,"soft":0.,"poly":[[-34,-66],[-14,-66],[-14,-56],[-26,-50],[-38,-58]]},
	# Glass plaza: the drained mirror pool.
	{"tint":"566269","pattern":COBBLE,"soft":0.,"poly":[[83,-121],[101,-121],[101,-109],[83,-109]]},
	{"tint":"6a6a70","pattern":YARD,"soft":0.,"poly":[[134,-128],[148,-128],[148,-100],[134,-100]]},
	# Tower: the facade it lies on, dust that rolled out on both sides.
	{"tint":"96897a","pattern":CONCRETE,"soft":2.2,"poly":[[52,-46],[84,-42],[122,-46],[156,-52],[162,-24],[154,-12],[120,-14],[84,-12],[54,-16]]},
	{"tint":"4d5e66","pattern":STEEL,"soft":0.,"poly":[[58,-36.4],[120,-36.4],[120,-23.6],[58,-23.6]]},
	{"tint":"63636a","pattern":YARD,"soft":0.,"poly":[[92,-9],[122,-9],[122,14],[92,14]]},
	# Neon lane: dark red paving down the middle, the market under its roofs.
	{"tint":"7a5550","pattern":COBBLE,"soft":0.,"poly":[[-111,55],[41,55],[41,66],[-111,66]]},
	{"tint":"807a70","pattern":COBBLE,"soft":0.,"poly":[[-66,98],[-24,98],[-24,128],[-66,128]]},
	{"tint":"66656a","pattern":YARD,"soft":0.,"poly":[[20,98],[54,98],[54,116],[20,116]]},
	# Site: poured slab under the frame, planks over the mud, a paved compound.
	{"tint":"82837f","pattern":CONCRETE,"soft":0.,"poly":[[93,40],[122,40],[122,68],[93,68]]},
	{"tint":"7b684c","pattern":PLANK,"soft":0.,"poly":[[70,46],[80,46],[80,56],[70,56]]},
	{"tint":"74736f","pattern":CONCRETE,"soft":0.,"poly":[[60,99],[120,99],[120,128],[60,128]]},
	{"tint":"6a4f3a","pattern":BALLAST,"soft":1.4,"poly":[[60,38],[78,38],[80,58],[68,62],[58,54]]}]
var ENTRIES=[[-147,14],[-147,38],[-131,-70],[-101,-126],[-70,-137],[2,-123],[70,-147],[101,-140],[147,-118],[163,-70],[163,-20],[149,8],[149,38],[163,74],[137,118],[92,129],[32,115],[-44,131],[-89,122],[-131,84]]
var HOLES=[[-126,-20],[-128,8],[-104,-50],[-70,-46],[-108,-8],[-66,0],[-34,-64],[-10,-60],[-44,-80],[-88,-104],[-30,-104],[24,-104],[-52,-54],[40,-70],[58,-140],[112,-126],[140,-104],[118,-98],[136,-70],[104,-66],[70,-44],[76,-8],[112,4],[140,-2],[60,8],[60,46],[76,66],[114,76],[140,60],[134,90],[72,104],[100,122],[24,110],[34,76],[4,78],[-32,80],[-70,80],[-100,80],[-108,48],[-66,40],[-14,40],[-38,104],[-78,122],[-122,60]]
var POSTS=[[-90,-56],[112,82]]
var EVACS=[[-66,-103],[142,-60],[-4,106]]
var BLOCKS=[[-116,-40],[46,-60],[128,-14],[-60,92],[74,-92],[-116,76],[74,76]]
var SHUT=[[-146,26],[46,-144],[-20,-122],[148,26],[10,114],[128,128],[-118,-112]]

# ---- buildings -------------------------------------------------------------
var CORE=[[0,-107.4,0,"BANK",9,0,1],[-26,47.4,0,"SHOPS",4,0,1],[-42,3.4,0,"METRO",8,0,0]]
var LOT=[-78,48,0]
var SLOTS=[]
var MARK=[-5.6,13.4,0]
# Office floors one runs through: [x, y, degrees, half length, half depth, rooms].
var HALLS=[[66,-107,0,10.,5.2,3],[115,-117,0,11.,5.4,3],[70,-139,0,12.,5.2,3]]
# What fills a circle and leaves no room for houses: [x, y, radius].
const FULL=[[0,0,15.],[14,-52,17.],[30,-52,14.],[-2,-52,12.],[26,-12,16.],[-92,-21,14.],[-68,-21,14.],[-76,-122,16.],[-56,-122,16.],[96,-134,16.],[92,-115,12.],[68,-30,11.],[84,-30,11.],[100,-30,11.],[114,-30,11.],[147,-31,14.],[108,55,19.],[74,50,13.],[-44,112,15.],[-58,112,15.],[90,113,18.],[106,112,14.],[36,107,12.],[142,-114,9.]]

func _init():
	draft()
	for v in HALLS:taken.append([Vector2(v[0],v[1]),v[3]+3.])
	for v in FULL:taken.append([Vector2(v[0],v[1]),v[2]])
	for v in POSTS+EVACS:taken.append([Vector2(v[0],v[1]),8.])
	for v in CORE+[LOT]:taken.append([Vector2(v[0],v[1]),8.])
	taken.append([Vector2(START[0],START[1]),9.])
	SLOTS=[
		{"take":4,"wide":true,"ids":[3,5,10,36,4],"at":row("Neon Lane",10.,14.,1,150.).slice(0,5)},
		{"take":7,"ids":[8,3,5,1,10,6,3,8],"at":row("Neon Lane",8.,14.4,-1,154.).slice(0,8)},
		{"take":2,"ids":[1,0,8],"at":row("Canal Street",6.,15.,-1,50.).slice(0,3)},
		{"take":2,"ids":[9,28,10],"at":row("First Street",66.,14.,-1).slice(0,3)},
		{"take":3,"ids":[6,8,1,5],"at":row("Broadway",204.,15.,1,250.).slice(0,3)+row("Broadway",176.,15.,-1,206.).slice(0,1)},
		{"take":4,"ids":[6,26,9,10,35],"at":row("Exchange Street",36.,15.,-1).slice(0,5)},
		{"take":1,"ids":[6,27],"at":row("Exchange Street",112.,8.,1).slice(0,2)},
		{"take":4,"ids":[35,6,10,26],"at":row("Bourse Street",10.,15.,-1).slice(0,5)},
		{"take":1,"ids":[34,28],"at":row("Harbour Street",10.,14.,1,34.).slice(0,2)},
		{"take":4,"ids":[3,36,5,6],"at":row("Meridian Avenue",274.,15.,1,350.).slice(0,5)},
		{"take":2,"ids":[15,33,16],"at":row("Dock Street",10.,15.,1).slice(0,3)},
		{"take":1,"ids":[1,8],"at":row("Lower Ninth",30.,14.,-1).slice(0,2)},
		{"take":1,"ids":[2,21],"at":row("Site Road",8.,14.,-1).slice(0,2)}]
	# Pavements run beside every street, under all that is painted later.
	for l in lines:
		if l[3]==TAR:GROUND.push_front({"tint":"8d8b87","pattern":SLAB,"soft":0.,"poly":strip(l[2],l[1]+3.)})

func shapes():return [LAND,TOWER]
func height(p):return City.down(PIT,p,DEPTH,WAYS)

# Runs once the ground is painted: the drawing is turned to its place.
func turn():
	super.turn()
	var spin=func(v,i=0):
		var p=Vector2(v[i],v[i+1]).rotated(TURN)
		v[i]=p.x
		v[i+1]=p.y
	var tilt=func(v,i):v[i]-=rad_to_deg(TURN)
	var slots=[]
	for r in SLOTS:slots.append_array(r.at)
	for v in [START,LOT,MARK]:spin.call(v)
	for list in [LAND,TOWER,ENTRIES,HOLES,POSTS,EVACS,CRATES,SITES,PLACES,BLOCKS,SHUT,OAKS,LAMPS,OPEN,CORE,HALLS,slots]+ROADS.map(func(r):return r[3])+DISTRICTS.map(func(r):return r.poly):
		for v in list:spin.call(v)
	for v in DISTRICTS:spin.call(v.at)
	for v in [LOT,MARK]+CORE+HALLS+slots:tilt.call(v,2)
	for v in PROPS+EITHER.reduce(func(a,r):return a+r[0]+r[1],[]):
		spin.call(v,1)
		tilt.call(v,3)
	outline=null

# ---- places of the game ----------------------------------------------------
var CRATES=[[-12,30],[30,40]]
var SITES=[[-130,26],[-60,37],[-30,-28],[-116,-60],[-84,-84],[-60,-98],[22,-88],[46,-70],[70,-88],[104,-98],[128,-74],[128,4],[100,18],[128,46],[116,96],[58,86],[24,88],[-20,96],[-84,88],[-116,48],[-38,56],[46,-4],[62,70]]
var PLACES=[[-70,-20],[-100,-26],[-66,-108],[24,-116],[66,-105],[115,-115],[92,-115],[69,-137],[76,-29.6],[111,-29.6],[146,-46],[60,2],[-104,-56],[-24,-58],[104,60],[70,50],[90,116],[112,122],[-45,110],[-80,124],[42,108],[-104,70],[24,72],[142,-120],[-142,-14]]
var STACKS=[]
var OPEN=[[0,0,12.],[-26,-20,6.],[92,-115,8.],[-66,-104,9.],[106,4,9.],[-45,112,8.],[104,110,8.],[-20,60,5.],[72,50,7.],[-90,-50,8.]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# Square: the last crew left its things round the relay.
	["bags",-9,-7,40],["hesco",7.6,8.4,-30,3],["barrier",-9,5,80],["genset",8.6,-9.4,20],["papers",4,6,0],["bench",-8,-24,0],["bench",2,-25,0],["bin",5,-25,0],["booth",-8,-30,10],
	["trolley",23,17,20],["bag",16,8,30],["bag",29,-6,80],["wheelchair",35,-18,60],
	# Metro.
	["bikes",-52,-34,40],["bikes",-48,-8,0],["booth",-60,6,0],["bench",-74,-8,0],["bench",-90,-8,0],["cone",-106,-34,0],["cone",-54,-10,0],["planter",-76,8,0],["planter",-92,8,0],["dumpster",-104,-44,90],["car",-98,-42,8,"6b7a80"],["car",-88,-41,-6,"8b5344"],["genset",-78,-40,0],["flood",-108,-34,40],["flood",-52,-34,-40],
	# Paper street.
	["bench",-88,-98,0],["bench",-46,-98,0],["planter",-92,-110,0],["planter",-40,-110,0],["cart",-36,-98,40],["bags",-28,-100,90],["dumpster",27,-122,0],["car",20,-108,90,"4f5b66"],["car",26,-108,92,"a19a88"],["bin",10,-98,0],["bag",-4,-100,30],
	# Glass plaza.
	["bench",80,-126,60],["bench",108,-106,-20],["planter",56,-98,0],["planter",80,-98,0],["planter",122,-104,0],["bikes",88,-100,0],["car",139,-122,0,"8d8a7c"],["car",139,-110,0,"6b7a80"],["dumpster",146,-126,0],["cart",130,-108,30],["genset",60,-128,0],
	# Fallen tower.
	["fleet",106,-3,80,0],["fleet",98,8,10,2],["bed",112,0,20],["bed",114,3,70],["flood",92,-7,-30],["flood",122,-7,30],["hesco",88,4,90,3],["crates",120,10,0],["car",62,-46,14,"8b5344"],["cone",123,-44,0],["cone",123,-20,0],["barrier",134,-46,20],
	# Neon lane.
	["bin",-100,54,0],["bin",-46,66,0],["bin",18,54,0],["mailbox",-64,66,0],["cart",-90,64,30],["dumpster",-66,72,0],["dumpster",14,44,0],["bikes",-4,66,0],["bikes",-96,55,0],["pallets",-70,100,0],["crates",-20,100,0],["genset",-18,112,90],
	["car",26,102,0,"8d8a7c"],["car",38,112,0,"5d6b56"],["bench",30,68,0],
	# Site: things stacked where the crane could reach them.
	["pipes",66,104,0],["pipes",66,108,3],["spool",82,102,20],["spool",85,104,60],["pallets",64,122,0],["pallets",68,122,8],["crates",112,102,0],["genset",116,108,90],["container",98,125,0,"3f6a78"],["container",106,125,2,"b1833c"],["container",82,125,0,"7a4636"],["cone",80,40,0],["cone",88,40,0],["heap",62,44,0,"6d543c",1.8],["heap",66,57,0,"6d543c",1.5],["boards",78,50,30],["bin",118,74,0],["scrap",100,76,10],["logs",136,80,90],["tank",136,70,90],
	# Edges.
	["fleet",-140,10,0,4],["bags",-134,42,90],["tent",-142,-2,0,"7f8a62"],["crates",-138,-8,0],["hesco",-128,-26,90,4],["car",140,-76,90,"6b7a80"],["bodies",144,-66,0],["wheelchair",134,-72,30],["bench",148,-80,-90]]
var EITHER=[
	[[["fleet",-22,-24,46,4],["cone",-26,-21,0]],[["bags",-10,-20,30],["bodies",-12,-26,0]]],
	[[["hulk",-90,-52,20]],[["tent",-90,-54,0,"c3ae86"],["bed",-84,-52,30]]],
	[[["truck",20,-114,90]],[["crates",20,-116,0],["pallets",24,-114,10]]],
	[[["scrap",136,-90,0]],[["fleet",140,-88,80,4]]],
	[[["tyres",70,8,0],["cone",74,10,0]],[["bags",72,6,20]]],
	[[["hulk",30,106,80]],[["car",30,107,88,"8b5344"],["cart",34,103,20]]],
	[[["hesco",-108,66,90,3]],[["bags",-106,66,90],["barrier",-102,68,0]]]]
# Loose things stay few on the paving. What tells a story is placed by hand.
const FILL=[
	[["papers"],["bag"],["planter"],["bench"],["papers"],["bin"]],
	[["papers"],["bin"],["bag"],["barrier"],["cone"]],
	[["planter"],["bench"],["papers"],["bikes"],["cone"],["bin"],["dumpster"]],
	[["papers"],["papers"],["planter"],["bench"],["bag"],["bin"]],
	[["planter"],["bench"],["papers"],["planter"],["bikes"]],
	[["scrap"],["papers"],["cone"],["bag"],["barrier"],["bodies"]],
	[["bin"],["cart"],["crates"],["planter"],["bikes"],["papers"],["dumpster"]],
	[["pallets"],["pipes"],["spool"],["scrap"],["cone"],["heap","6d543c",1.4],["crates"],["boards"]]]
var FENCES=[]
var DRUMS=[[-48,20],[-88,14],[66,15],[112,14],[-108,-42],[118,8],[84,-6],[24,-120],[62,118],[64,119],[118,104],[96,72],[-22,122],[-60,122],[142,72],[134,-124],[-52,-46],[-124,-6]]
var OAKS=[[-30,-61],[-20,-60],[-26,-55]]
var LAMPS=[[-136,16],[-100,16],[-72,16],[-30,16],[6,17],[38,16],[74,16],[104,16],[140,16],[-124,36],[-84,36],[-40,36],[14,36],[62,36],[100,36],[142,36],[-84,-72],[-52,-52],[-30,-14],[-112,-30],[-112,-70],[-74,-96],[-40,-88],[4,-96],[34,-88],[50,-104],[50,-70],[42,-34],[50,-12],[66,-88],[96,-96],[122,-86],[132,-50],[124,-12],[132,6],[-112,50],[-112,76],[-86,88],[-46,96],[-6,88],[24,96],[42,74],[60,66],[80,86],[98,96],[118,88],[132,56],[124,40],[-24,-104],[14,104],[132,108],[-36,64],[6,57],[-76,63]]

func calm(p):
	var u=absf(sin(floorf(p.x/11.)*12.99+floorf(p.y/11.)*78.23)*437.58)
	return u-floorf(u)<.66

func beyond(_p):return "town"
func furnish(b):Parts.furnish(b,self)
func edge(b):City.edge(b,["hoarding","chain","jersey","palisade","jersey","chain"],2)
