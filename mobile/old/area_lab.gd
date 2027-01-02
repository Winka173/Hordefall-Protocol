# About 315 x 275 m. See docs/progress/lab.md.
extends "res://old/area_depot_base.gd"
# The Biohazard Lab, a white campus gone sour. In the middle a round hall with a
# vessel that burst from inside, and glazed corridors run from it to five wings
# like a star. North the furnace that burnt what could not be kept, north-west
# the glass houses, west the animal house, south-west the staff's homes, north-
# east the water works, east the cold store, south-east the domes of the
# quarantine and south the plaza where everything that left was washed.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_lab_parts.gd")
const Works=preload("res://old/area_drone_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const HUB=Vector2(0,-16)
var START=[12,119]
var LAND=[[24,140],[-6,136],[-34,126],[-62,130],[-96,127],[-126,112],[-138,86],[-127,62],[-144,44],[-150,12],[-144,-8],[-159,-28],[-152,-62],[-146,-92],[-124,-112],[-92,-122],[-62,-113],[-40,-127],[-12,-137],[20,-135],[44,-118],[70,-114],[92,-124],[124,-118],[147,-100],[153,-70],[145,-46],[158,-28],[150,0],[152,34],[140,60],[146,92],[128,118],[98,130],[62,125],[44,134]]
var DECKS=[]
var WATER=[]
var ROADS=[
	["Science Avenue",TAR,4.2,[[30,210],[24,160],[14,128],[6,98],[2,70],[0,46]]],
	["Star Ring",TAR,3.2,[[0,46],[34,40],[56,14],[60,-18],[48,-52],[18,-73],[-18,-74],[-48,-54],[-61,-20],[-56,14],[-34,40],[0,46]]],
	["West Road",TAR,3.4,[[-61,-20],[-88,-24],[-118,-20],[-150,-28],[-215,-30]]],
	["East Road",TAR,3.4,[[60,-18],[88,-26],[120,-22],[150,-30],[215,-36]]],
	["Smoke Road",TAR,3.,[[18,-73],[27,-96],[10,-119],[-22,-117],[-36,-97],[-18,-74]]],
	["North Road",TAR,3.,[[10,-119],[16,-150],[20,-200]]],
	["Garden Road",TAR,3.,[[-48,-54],[-72,-66],[-88,-92],[-118,-95],[-137,-67],[-131,-41],[-118,-20]]],
	["Kennel Road",TAR,3.,[[-118,-20],[-133,6],[-126,36],[-98,47],[-72,36],[-56,14]]],
	["Crew Road",TAR,3.,[[-98,47],[-119,72],[-108,100],[-74,112],[-40,107],[-14,99],[6,98]]],
	["Water Road",TAR,3.,[[48,-52],[72,-72],[96,-104],[128,-97],[137,-66],[120,-22]]],
	["Cold Road",TAR,3.,[[120,-22],[135,8],[124,38],[92,48],[64,37],[56,14]]],
	["Tent Road",TAR,3.,[[92,48],[123,64],[127,92],[98,112],[58,112],[30,104],[6,98]]],
	["Cloister",PAVE,1.7,[[0,46],[-14,36],[-19,10],[-20,-16],[-13,-34],[0,-39],[13,-34],[20,-16],[19,10],[14,36],[0,46]]],
	["Glass Path",SOIL,1.4,[[-72,-66],[-88,-54],[-110,-54],[-131,-41]]],
	["Den Path",SOIL,1.4,[[-133,6],[-114,6],[-98,10],[-80,26],[-72,36]]],
	["Basin Path",PAVE,1.6,[[72,-72],[88,-72],[108,-71],[137,-66]]]]
const WALKS=["Crew Road"]
var DISTRICTS=[
	{"name":"VERGE","tint":"6f7a4c","pattern":GRASS,"at":[30,124],"poly":[[-190,-170],[190,-170],[190,170],[-190,170]]},
	{"name":"THE STAR","tint":"8f928b","pattern":SLAB,"soft":0.,"at":[0,-2],"poly":[[0,43],[32,37],[53,13],[57,-18],[46,-50],[17,-70],[-17,-71],[-46,-52],[-58,-20],[-53,13],[-32,37]]},
	{"name":"FURNACE HILL","tint":"6b665c","pattern":BALLAST,"soft":2.6,"at":[-6,-100],"poly":[[-18,-77],[18,-76],[30,-96],[13,-122],[4,-142],[-26,-122],[-40,-97]]},
	{"name":"GLASS HOUSES","tint":"6c7046","pattern":GRASS,"at":[-96,-60],"poly":[[-48,-57],[-72,-69],[-89,-95],[-120,-98],[-140,-68],[-134,-40],[-118,-23],[-88,-27],[-64,-23]]},
	{"name":"ANIMAL HOUSE","tint":"7d7a6f","pattern":CONCRETE,"soft":0.,"at":[-96,14],"poly":[[-58,-17],[-88,-21],[-116,-17],[-130,6],[-123,34],[-98,44],[-74,34],[-59,13]]},
	{"name":"STAFF HOMES","tint":"74784d","pattern":GRASS,"at":[-66,78],"poly":[[0,49],[-36,43],[-58,17],[-70,38],[-98,50],[-116,72],[-106,98],[-74,109],[-40,104],[-14,96],[3,95],[-1,70]]},
	{"name":"WATER WORKS","tint":"7b7f7a","pattern":CONCRETE,"soft":0.,"at":[102,-62],"poly":[[51,-53],[73,-69],[97,-101],[126,-94],[134,-66],[118,-25],[88,-29],[63,-21]]},
	{"name":"COLD STORE","tint":"7f8584","pattern":YARD,"soft":0.,"at":[92,16],"poly":[[63,-15],[88,-22],[118,-19],[132,8],[122,35],[92,45],[66,35],[59,14]]},
	{"name":"QUARANTINE","tint":"85826c","pattern":BALLAST,"soft":2.4,"at":[90,80],"poly":[[36,43],[62,40],[90,50],[120,66],[124,91],[98,109],[58,109],[32,101],[9,95],[5,70],[3,49]]},
	{"name":"WASH PLAZA","tint":"8c8f88","pattern":SLAB,"soft":0.,"at":[14,84],"poly":[[-24,70],[-14,56],[24,56],[28,70],[26,99],[-16,95],[-24,88]]}]
const PLOTS=[
	["a2a59c",CONCRETE,[[-15,-28],[-9,-34],[9,-34],[15,-28],[15,-4],[9,2],[-9,2],[-15,-4]],1],
	["8b8d86",CONCRETE,[[66,-1],[92,-1],[92,19],[66,19]]],
	["6d6a62",CONCRETE,[[-24,-106],[-4,-106],[-4,-90],[-24,-90]]]]
var GROUND=[
	{"tint":"5c5750","pattern":BALLAST,"soft":2.,"poly":[[0,-104],[14,-102],[18,-92],[10,-84],[-2,-88]]},
	{"tint":"565036","pattern":BALLAST,"soft":2.4,"poly":[[112,-90],[124,-86],[126,-72],[112,-70]]},
	{"tint":"5c6038","pattern":BALLAST,"soft":2.6,"poly":[[-122,-84],[-96,-88],[-92,-74],[-116,-72]]},
	{"tint":"7a6a52","pattern":BALLAST,"soft":2.,"poly":[[-122,10],[-104,10],[-104,28],[-120,28]]}]
var BREACHES=[[-150,-50],[-104,-116],[-50,-116],[34,-120],[110,-118],[148,-84],[150,20],[142,84],[80,124],[-20,130],[-112,116],[-134,54],[-146,24]]
var POSTS=[[-140,-20],[34,-108]]
var EVACS=[[-88,34],[136,-46],[44,96]]

func _init():prepare()
func shapes():return [LAND]

# ---- buildings -------------------------------------------------------------
var CORE=[[-18,76,0,"RECEPTION",35,34,1],[66,92,0,"ISOLATE",13,14,0],[106,7,0,"CHEM",20,16,0]]
var LOT=[-76,0,0]
var SLOTS=[
	{"take":6,"wide":true,"ids":[1,1,0,5,8,7,1],"at":[[-96,68,60,0],[-78,60.4,0,0],[-60,58.6,0,1],[-42,64,0,0],[-88,90,0,0],[-68,92.6,0,0],[-48,87.6,0,0]]},
	{"take":3,"ids":[11,12,30,37],"at":[[26,68,-12,0],[42,60,0,0],[48,82,0,0],[64,64.6,0,0]]},
	{"take":2,"ids":[22,23,18],"at":[[76,-44,0,0],[108,-43.4,0,0],[92,-42.6,0,0]]},
	{"take":1,"ids":[20,21],"at":[[5.4,-109,180,0],[-53,-98,60,0]]},
	{"take":2,"ids":[34,35,10],"at":[[-64,-88,60,0],[-104,-108.6,0,0],[-50,-84,30,0]]},
	{"take":2,"ids":[36,16,33],"wide":true,"at":[[146,-12,-90,0],[142.4,22,-90,0],[78.6,28,0,0]]}]
# The wings of the star, without a last field the plan furnishes them itself.
var HALLS=[[-36,-17,0,10.2,5.],[36,-17,0,10.2,5.],[-25,-47,0,9.4,4.8],[25,-47,0,9.4,4.8],[0,20,0,9.4,4.8],
	[-101,-5,0,10.4,4.8],[79,8,0,10.4,5.4]]
var MARK=[-30,95,6]

# What only this place has: kind, place, degrees, then what the piece wants.
var PIECES=[
	["hub",[0,-16],0,1.,[0.,180.,90.,-52.,-128.]],
	["glasshouse",[-78,-44],0,1.,0],["glasshouse",[-101,-41],0,1.,1],["glasshouse",[-90,-66.6],0,1.,2],["glasshouse",[-113,-66],0,1.,3],["glasshouse",[-106,-82],0,1.,1],
	["den",[-112,18],0],["kennels",[-83.4,10.4],0,1.,0],["kennels",[-100,31],0,1.,1],
	["furnace",[-14,-97],0],["stack",[-22,-101],0,1.,15.],
	["basin",[86,-60],0],["basin",[104,-58],0],["basin",[98,-85],0],["basin",[116,-80],0,1.,true],
	["dewars",[116,14],0],["dewars",[98,25],0],["reefer",[70,24],90],["reefer",[86,35],80,1.,true],["reefer",[96.6,36],94],
	["dome",[86,64],0],["dome",[100,72],0],["dome",[112,82],0],["burst",[84,80],0],["burst",[98,92],0],
	["barrack",[-24,122.6],0,"HOSTEL",2],
	["post",[26,122],0],["post",[-146,-18],0],["post",[146,-18],0],["post",[4,-128],0]]

# ---- places of the game ----------------------------------------------------
var CRATES=[[6,76],[-30,28]]
var PLACES=[[0,-6],[-38,-16],[36,-16],[-26,-46],[26,-46],[0,22],[-90,-44],[-104,-66],[-112,20],[-100,2],[-14,-88],[8,-94],[96,-72],[112,-66],[80,12],[108,24],[84,84],[106,88],[-58,72],[-84,102],[124,-6]]
var BLOCKS=[[-58,-4],[40,-60],[-128,-52],[-110,42],[30,-86],[70,40],[126,78],[-114,86],[58,0],[-30,44]]

var PROPS=[
	# South gate: the queue that was never let through.
	["hesco",2,130,-10,4],["hesco",24,128,12,3],["bags",6,121,90],["fleet",20,114,70,3],["bodies",17.5,111,0],["bodies",3.4,109,60],["flood",2,124,30],["cone",19,122,0],["suitcase",4,115,0],["suitcase",18.6,120.5,30],["bag",5,118,20],["papers",15,106,0],["tent",28,116,10,"c3ae86"],["genset",32,120,0],
	# The star: beds rolled out, desks against doors.
	["planter",-8,32,0],["planter",8,32,0],["planter",-24,8,0],["planter",24,8,0],["planter",-44,4,0],["planter",44,4,0],["bench",-26,24,0],["bench",26,24,0],["fleet",-40,22,30,0],["fleet",40,20,-40,1],["bodies",-10,10,0],["bodies",23,2,40],["bodies",-30,-32,0],["bodies",12,-46,70],["papers",-14,12,0],["papers",10,12,50],["papers",30,-30,0],["bags",-6,36,0],["bags",6,36,0],["hazmat",-34,2,0],["hazmat",30,2,0],["hazmat",4,-54,0],["genset",-46,-30,0],["genset",46,-30,0],["genset",-12,-60,0],["flood",-46,10,40],["flood",46,10,320],["flood",-6,-60,0],["flood",24,30,220],["crates",-50,-8,0],["crates",50,-6,0],["tent",-44,-38,0,"cfd2c9"],["cryo",46,-40,0],["cryo",-42,-66.5,0],["dumpster",30,-62,0],["bikes",-28,12,0],["bed",-8,-48,30],["bed",14,-54,110],["bed",22,-30,20],["cone",23,16,0],["cone",-22,28,0],["spool",40,-34,0],["barrier",-37,33,20],["barrier",39,29,-30],
	# Furnace hill: bins in rows, an ash heap, a lorry that never unloaded.
	["fleet",0,-90,86,4],["heap",10,-96,0,"6b6660",1.6],["heap",14,-90,0,"5b5852",1.2],["heap",4,-100,0,"6b6660",1.2],["hazmat",-26,-92,0],["hazmat",-28,-96,0],["hazmat",-8,-86,0],["drums",-20,-86,0],["bodies",-2,-86,0],["bodies",4,-86,50],["bodies",-10,-82,20],["embers",8,-90,0],["embers",-6,-104,0],["pallets",-28,-104,0],["genset",-6,-108,0],["flood",-23,-88,60],["flood",17,-105,300],["container",-12,-112,4,"b1833c"],["trap",16,-84,0],["dumpster",20,-92,90],
	# Glass houses: beds outside, a tractor's trailer, sprayers.
	["crops",-64.5,-48,0,[3.4,1.8]],["crops",-124,-52,20,[3.4,1.8]],["crates",-88,-34,0],["crates",-89.6,-49,0],["tank",-64,-36,0],["hazmat",-112,-34,0],["bags",-78,-56,0],["pallets",-101.5,-58.6,0],["genset",-126,-58,0],["pallets",-60,-52,0],["bodies",-90,-36,0],["flood",-90,-32,0],["flood",-122,-74,60],["fleet",-112,-29,96,1],["trap",-100,-74,0],["puddle",-96,-57.6,0,"7f8a3a",1.5],["puddle",-118,-57.4,0,"7f8a3a",1.2],["spool",-92,-80,0],
	# Animal house.
	["crates",-84,-10,0],["crates",-86,4,0],["fleet",-118,-4,8,0],["bodies",-92,8,0],["bodies",-103,13.5,40],["trap",-100,22,0],["bags",-90,25,0],["trolley",-114.5,1,0],["dumpster",-124,2,90],["hazmat",-122,14,0],["genset",-84,-16,0],["flood",-94,39,180],["flood",-116,2,60],["flood",-76,16,280],["pallets",-116,32,0],["barrier",-70,18,80],["papers",-90,2,0],["embers",-104,38,0],["scrap",-116,36,0],["wire",-68,-12,90],
	# Staff homes: a playground, a chalk hopscotch, vans being packed.
	["swing",-78,76,0],["sandpit",-72,78,0],["bench",-84,78,0],["hoop",-56,74,0],["table",-64,75,0],["laundry",-90,78,20],["laundry",-50,76,0],["car",-36,78,20,"8f3f30"],["car",-104,80,70,"6f7f86"],["car",-58,100,96,"b8a27a"],["fleet",-34,86,90,1],["bikes",-46,72,0],["mailbox",-70,66,0],["mailbox",-53,67,0],["bin",-34,68,0],["bin",-76,98,0],["bodies",-66,84,0],["bed",-60,81,30],["bag",-57.5,79.5,0],["tent",-98,88,20,"4d7486"],["crops",-84,52,40,[3.4,1.8]],["graves",-70,122,0],["graves",-62,122,0],["graves",-54,121,10],["planter",-28,62,0],["planter",-22,62,0],["suitcase",-44,96,0],["flood",-74,70,0],["bags",-80,46,20],
	# Water works.
	["pipes",92,-50,0],["pipes",119.5,-43,90],["valve",95,-60,0],["valve",107,-67,0],["valve",88,-78,0],["genset",70,-52,0],["genset",120,-50,0],["fleet",84,-34,6,1],["crates",100,-34,0],["pallets",116,-36,0],["hazmat",108,-88,0],["hazmat",127,-64,0],["puddle",120,-72.6,0,"7f8a3a",1.8],["puddle",108.6,-75,0,"7f8a3a",1.3],["bodies",107,-75.6,0],["bodies",76,-60,0],["tank",82,-79,0],["bags",124,-60,40],["flood",98.6,-49,0],["flood",126,-82,280],["flood",87,-86,30],["trap",91,-77.5,0],["dumpster",66,-46,0],["spool",70,-60,0],["cooler",116,-54,0],
	# Cold store: bodies wait in rows before the doors.
	["bodies",72,17,0],["bodies",76,17.6,90],["bodies",84,17,20],["genset",96,-10,0],["genset",100,-10,0],["genset",104,-10,0],["fleet",68,-6,94,0],["fleet",112,-8,80,4],["cryo",94,12,0],["cryo",94,2,0],["hazmat",120,22,0],["hazmat",112,28,0],["cable",102,-3,0],["crates",120,-2,0],["crates",106,20,0],["pallets",124,14,0],["container",122,6,0,"c3c8c3"],["bags",64,22,90],["flood",66.6,-13,40],["flood",124,20,240],["cone",80,22,0],["cone",90,24,0],["dumpster",124,-4,90],["barrier",100,38,10],["trap",102,29,0],
	# Quarantine: tents between the domes, a triage yard.
	["tent",70,76,0,"cfd2c9"],["tent",74,102,0,"cfd2c9"],["tent",86,102,0,"cfd2c9"],["tent",38,76,90,"cfd2c9"],["bed",76,72,20],["bed",74,88,100],["bed",92,82,40],["bodies",92,76,0],["bodies",76,84,30],["bodies",104,82,0],["bodies",58,76,0],["bags",56,100,0],["bags",116,70,60],["wheelchair",94,66,30],["trolley",80,72,20],["genset",106,64,0],["genset",90,88,0],["hazmat",78,90,0],["hazmat",108,92,0],["flood",74,62,30],["flood",116,92,260],["flood",52,92,60],["fleet",108,97,60,0],["crates",56,70,0],["crates",110,72,0],["dish",96,60,0],["papers",60,82,0],["barrier",48,70,20],["graves",113,113,0],["graves",120,109,20],["trap",34,86,0],["wire",44,72,90],["wire",128,60,60],
	# Wash plaza.
	["barrier",-8,90,20],["barrier",14,90,-20],["hazmat",-6,70,0],["hazmat",12,72,0],["tank",16,80,0],["genset",16,86,0],["trolley",-8,84,0],["bags",-8,64,0],["bags",12,62,0],["flagpole",-12,60,0],["flagpole",-15.4,60,0],["bollard",-10,56,0],["bollard",10,55,0],["bench",-12,66,0],["bodies",-6,78,0],["dumpster",20,60,0],["flood",-12,88,60],["flood",22,95,300],["car",22.5,86,90,"8a8a80"],["bag",14,76,0],
	# West, east and north gates.
	["hesco",-142,-36,6,4],["bags",-136,-16,0],["barrier",-147,-21.5,80],["flood",-137,-37,60],["trap",-132,-30,0],["fleet",-132,-18,96,3],["genset",-138,-12,0],["hesco",144,-36,-6,4],["bags",140,-20,0],["barrier",150,-26,80],["flood",137,-16,200],["fleet",132,-32,100,0],["genset",148,-38,0],["hesco",19,-127,0,3],["barrier",20,-132,0],["bags",-2,-127,0],["flood",23,-123,0],["trap",15,-111,0]]
var EITHER=[
	[[["container",-38,-34,8,"b4bab5"]],[["crates",-38,-35,0],["pallets",-36,-33,0]]],
	[[["tent",40,-4,0,"cfd2c9"]],[["fleet",42,-4,80,0]]],
	[[["scrap",-120,34,0]],[["tyres",-118,34,0],["crates",-122,32,0]]],
	[[["tent",60,100,90,"cfd2c9"]],[["crates",60,100,0],["bed",62,98,20]]],
	[[["hulk",-86,108,70]],[["barrier",-86,108,0],["cone",-84,110,0]]]]
var STACKS=[[142,4,1,2,90]]
var OPEN=[[-112,26,3.],[0,0,4.],[12,119,5.],[-88,34,5.],[136,-46,5.],[44,96,5.],[-46,-4,4.],[46,-2,4.],[0,-62,3.],[88,-74,3.],[98,-20,3.],[96,82,3.],[-70,82,3.],[0,-84,4.],[-96,-54,3.]]
const FILL=[
	[["oak"],["hedge",4.4],["reeds","bush"],["bench"],["oak"],["planter"],["reeds","bush"],["pine",3.4],["reeds",[1.6,.8]]],
	[["planter"],["cone"],["hazmat"],["bench"],["planter"],["papers"],["barrier"]],
	[["reeds",[1.6,.8]],["hazmat"],["pallets"],["snag",1],["reeds","bush"],["scrap"]],
	[["reeds","bush"],["crops",[2.6,1.6]],["reeds",[1.6,.8]],["oak"],["crates"],["reeds","bush"],["planter"]],
	[["crates"],["cone"],["pallets"],["barrier"],["reeds",[1.6,.8]],["planter"]],
	[["oak"],["hedge",4.4],["reeds","bush"],["bench"],["planter"],["bag"],["bin"],["pine",3.4]],
	[["pipes"],["cone"],["spool"],["reeds",[1.6,.8]],["valve"],["crates"]],
	[["cryo"],["cone"],["crates"],["hazmat"],["pallets"],["barrier"]],
	[["reeds",[1.6,.8]],["crates"],["wheelchair"],["bed"],["reeds","bush"],["bags"],["hazmat"]],
	[["planter"],["cone"],["bench"],["bollard"],["planter"],["papers"]]]
var FENCES=[["hedge",4.4,[[-34,50],[-22,54]],[]],["hedge",4.4,[[28,52],[44,48]],[[6,4]]],["wire",4.9,[[70,56],[112,58]],[[9,5],[27,5]]],["picket",2.9,[[-108,60],[-100,54]],[]]]
var DRUMS=[[-48,-10],[48,-12],[-20,-30],[22,-34],[-32,8],[8,-100],[-30,-95],[-18,-108],[20,-88],[-76,-34],[-114,-46],[-96,-74],[-118,1],[-94,-14],[-108,30],[-74,10],[84.4,-49],[103,-75],[124,-64],[92,-92],[64,3],[98,-14],[122,10],[102,16],[70,30],[72,70],[92,100],[104,102],[116,64],[-100,96],[-38,96],[18,66]]
var OAKS=[[-90,54],[-50,50],[-85,71],[-80,84],[-32,72],[-58.5,94],[-124,92],[20,52],[52,54],[-32,57],[-16,108],[44,120],[-90,120],[-30,-30.6],[48,-34],[-66,48]]
var GROVES=[
	[[[-132,72],[-126,66],[-122,96],[-104,110],[-120,108],[-134,88]],5.,["oak","bush",4.4,3.4]],
	[[[-98,114],[-46,114],[-40,122],[-64,127],[-96,124]],5.2,["oak","bush","oak",3.4]],
	[[[40,118],[96,117],[122,108],[126,116],[98,127],[60,122],[42,130]],5.2,["oak","bush",4.4]],
	[[[-60,-70],[-34,-84],[-44,-104],[-60,-110],[-80,-100]],5.4,["oak","bush","snag",4.4]],
	[[[34,-74],[60,-70],[88,-104],[70,-110],[40,-114]],5.2,["oak",4.4,"bush","oak",3.4]],
	[[[-150,-60],[-142,-66],[-124,-104],[-140,-94]],5.,["snag","bush",3.4]],
	[[[-146,16],[-138,14],[-130,42],[-142,42]],4.8,["oak","bush"]],
	[[[136,-60],[144,-66],[146,-92],[134,-100],[142,-78]],5.,[4.4,"bush",3.4]],
	[[[130,54],[138,58],[142,88],[132,84]],5.,["oak","bush",3.4]]]

func beyond(p):return "mixed" if p.y>-60. else "pines"
func rim(p):return "slab" if p.y<30. else "hedge"
func paving(name):
	if name=="STAFF HOMES":return ["8b887d","rail"]
	if name in ["VERGE","GLASS HOUSES"]:return ["84837a",""]
	return null

const ARMOUR=[[52,-26,8,"apc",3],[-52,-34,20,"army",1],[-99,-30.6,86,"mrap",3],[28,12,60,"army",3],[10,-80,60,"box",3],[-22,-111,30,"army",3],[78,-14,96,"tank",3],[128,-86,20,"box",1],[94,-6,96,"box",0],[110,33,96,"semi",1],[54,52,96,"army",0],[66,106.6,96,"bus",3],[33,93,8,"bus",1],[-19,92.5,96,"army",1],[-116,56,40,"bus",3],[8,58,10,"mrap",3],[-126,-74,10,"box",3]]
# Creepers come up where the drains run.
const CREEP=[[[-12,2],[-22,18]],[[12,-2],[26,8]],[[-8,-30],[-14,-52]],[[10,-28],[34,-38]],[[-70,-52],[-58,-40]],[[-96,-58],[-108,-54]],[[-120,-60],[-130,-54]],[[84,74],[76,64]],[[102,86],[110,78]]]

func grounds(b):
	for v in ARMOUR:Kit.vehicle(b,v)
	# Glazed corridors, broken where the cloister crosses them.
	for v in [[[-11,-16],[-26,-15]],[[11,-16],[26,-19]],[[0,-5],[0,15]],[[6.8,-24.7],[20,-42]],[[-6.8,-24.7],[-20,-42]]]:Parts.corridor(b,v2(v[0]),v2(v[1]))
	var fits=[["lab","jars"],["jars","lab"],["morgue","office"],["ward","jars"],["office","mess"],["store","lab"]]
	for i in 6:
		var v=HALLS[i]
		M.block(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),3 if i<2 else 2,"lab" if i<5 else "flats",Parts.fit(fits[i]))
		for x in [.1,-.66]:Own.light(b,"glow",Own.off(Vector2(v[0],v[1]),deg_to_rad(v[2]),x*v[3],0.),0.,["cfe2ff",2.6,3.6])
	var cold=HALLS[6]
	Own.steel_hall(b,Vector2(cold[0],cold[1]),0.,Vector2(cold[3],cold[4]),["b4bab5","a3aaa6","6f7a78","8f9a98","9aa4a2"],cold_fit)
	Own.light(b,"glow",Vector2(76,8),0.,["bfe6ff",2.4,6.])
	for v in CREEP:Parts.creep(b,v2(v[0]),v2(v[1]),.13,int(absf(v[0][0])))
	for v in [[-24,30,"cfe2ff",2.6,5.],[30,-32,"cfe2ff",2.4,5.],[-4,-92,"ff8a3a",1.2,5.4],[-100,-54,"b6e05a",1.2,4.4],[96,-72,"cfe2ff",2.,4.4],[-60,78,"ffcf86",2.4,4.],[92,84,"cfe2ff",2.2,4.6],[4,80,"b6e0ff",2.4,5.]]:Own.light(b,"glow",Vector2(v[0],v[1]),0.,v.slice(2))
	# Gate and wash plaza.
	M.booth(b,Vector2(8,132),0.,4.4,.9,"GATE 1")
	M.pylon(b,Vector2(-4,108),0.,"BIO LABS","lab",5.6)
	Parts.wash(b,Vector2(3.6,80),.14)
	M.tunnel(b,Vector2(20,74),0.,8.,4.)
	M.words(b,Vector2(3,65),0.,"WASH DOWN",Kit.YELLOW,1.5)
	M.zebra(b,Vector2(4.6,91),.14,4.2)
	M.parking(b,Vector2(22,84),PI*.5,4,.3)
	M.tactile(b,Vector2(-18,66),Vector2(-6,58))
	# Star.
	for v in [[-46,14,0.],[46,14,0.]]:M.parking(b,Vector2(v[0],v[1]),v[2],3,.2)
	for v in [[0,34],[-36,-6],[36,-6]]:M.hatch(b,Vector2(v[0],v[1]),0.,Vector2(3.4,1.2),Kit.YELLOW)
	M.words(b,Vector2(0,30.6),0.,"LEVEL 4",Kit.YELLOW,1.5)
	M.drain(b,Vector2(-14,4),Vector2(-7,6))
	M.drain(b,Vector2(7,6),Vector2(14,4))
	for v in [[-30,40.5],[52,-40]]:M.zebra(b,Vector2(v[0],v[1]),1.57,4.)
	# Fences between the quarters, open in more than one place.
	M.palisade(b,[[-59,-17],[-88,-20],[-116,-16]],[[14,6],[44,6]])
	M.chain(b,[[-130,8],[-123,34],[-98,44]],[[14,5],[40,6]])
	M.palisade(b,[[63,-21],[88,-29],[117,-25]],[[12,6],[36,7]])
	M.chain(b,[[66,35],[92,45],[122,35]],[[10,6],[38,7],[52,5]])
	M.brick(b,[[4,50],[36,44],[60,41]],[[9,5],[30,6],[48,5]],true,"8b8a82")
	M.jersey(b,[[-18,-78],[0,-79],[16,-77]],[[8,5],[22,5]])
	Dawn.pipe(b,Vector2(70,-66),Vector2(82,-90))
	# Yards.
	M.drain(b,Vector2(68,20),Vector2(90,20))
	M.hatch(b,Vector2(79,16.6),0.,Vector2(4,1.),Kit.YELLOW)
	M.tape(b,[[66,20],[74,22],[84,21]])
	M.tape(b,[[74,74],[80,73],[90,74]])
	M.words(b,Vector2(-112,26),0.,"DO NOT FEED",Kit.WHITE,1.1)
	for v in [[10,-84],[82,0],[110,-4],[-8,-86]]:Kit.stains(b,Vector2(v[0],v[1]),v[0])
	M.parking(b,Vector2(-46,99.6),0.,4,.2)

# Racks of the dead on one side, jars on the other.
func cold_fit(b,p,yaw,half):
	Parts.Clinic.morgue(b,0,Own.off(p,yaw,-half.x*.5,-.6),yaw,Vector2(half.x*.46,half.y*.7))
	for i in 4:
		var q=Own.off(p,yaw,1.6+i*2.3,-half.y+1.3)
		if i==1:continue
		Own.lay(b,"jar %d"%(i%3),func(g):Parts.jar(g,i%3),q,yaw)
		b.wall(q,yaw,Vector2(.55,.55))
