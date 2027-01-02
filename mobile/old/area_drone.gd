# About 325 x 280 m. See docs/progress/drone.md.
extends "res://old/area_depot_base.gd"
# The Drone Factory on a canal. In the middle the open hall of line one, where
# arms stand over half built scouts. Behind it the paint shop and the duct of the
# wind tunnel, a ring one runs round in. North-west the airfield with its rows of
# machines, west the press shop, south-west the tip where failures were thrown.
# South the head office behind its plaza, south-east the workers' blocks, east
# the netted course for test flights and the quay with its barge.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
const Parts=preload("res://old/area_drone_parts.gd")
const Plant=preload("res://old/area_reactor_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const TIP=Vector2(-94,84)
var START=[8,122]
var LAND=[[8,140],[-8,143],[-42,139],[-66,124],[-104,130],[-139,112],[-147,72],[-163,50],[-160,8],[-150,-10],[-158,-36],[-161,-60],[-151,-92],[-121,-104],[-116,-128],[-73,-137],[-30,-131],[-22,-117],[24,-119],[40,-136],[96,-139],[133,-123],[141,-91],[157,-73],[159,-20],[152,6],[156,48],[146,84],[118,97],[110,127],[58,139],[26,136]]
var DECKS=[]
var WATER=[[[157,-73],[159,-20],[152,6],[156,48],[146,84],[168,102],[196,70],[204,0],[196,-80],[172,-92]]]
var ROADS=[
	["Works Avenue",TAR,4.2,[[24,210],[18,160],[13,130],[4,101],[4,76],[0,50],[-3,22],[-2,-5]]],
	["Line Street",TAR,3.4,[[-215,32],[-160,27],[-128,18],[-98,4],[-66,-4],[-34,-6],[-2,-5],[36,-7],[66,-12],[96,-6],[126,2]]],
	["Back Street",TAR,3.2,[[-66,-4],[-74,-30],[-72,-62],[-38,-76],[0,-78],[38,-75],[64,-59],[73,-34],[66,-12]]],
	["Field Road",TAR,3.,[[-72,-62],[-94,-75],[-124,-70],[-138,-46],[-133,-14],[-128,18]]],
	["Tunnel Road",TAR,3.,[[38,-75],[45,-97],[68,-116],[106,-117],[127,-94],[122,-62],[98,-46],[73,-34]]],
	["North Road",TAR,3.,[[-38,-76],[-40,-100],[-48,-140],[-52,-200]]],
	["Course Road",TAR,3.,[[96,-6],[105,24],[96,52],[66,62],[34,60],[0,50]]],
	["Quay Road",TAR,3.,[[126,2],[136,30],[131,62],[110,78],[94,98],[62,113],[32,111],[6,112]]],
	["Press Road",TAR,3.,[[-98,4],[-104,34],[-92,60],[-58,68],[-26,62],[0,50]]],
	["Tip Road",TAR,3.,[[-104,34],[-129,52],[-132,84],[-108,106],[-72,105],[-40,108],[5,106]]],
	["Taxi Way",PAVE,3.,[[-124,-70],[-108,-88],[-88,-104],[-62,-108],[-40,-100]]],
	["Yard Lane",PAVE,2.4,[[-72,-34],[-44,-49],[0,-51],[40,-48],[66,-42]]],
	["Glue Alley",PAVE,2.4,[[136,30],[142,44],[139,62],[131,62]]],
	["Test Path",SOIL,1.4,[[64,-59],[71,-64],[79,-70]]],
	["Ditch Path",SOIL,1.6,[[-133,-14],[-116,-14],[-104,-4],[-98,4]]],
	["Heap Path",SOIL,1.6,[[-130,72],[-112,78],[-94,86],[-82,94],[-72,105]]]]
const WALKS=["Course Road"]
var DISTRICTS=[
	{"name":"VERGE","tint":"74794c","pattern":GRASS,"at":[-52,126],"poly":[[-190,-170],[190,-170],[190,170],[-190,170]]},
	{"name":"LINE ONE","tint":"7d7f7b","pattern":CONCRETE,"soft":0.,"at":[0,-14],"poly":[[-68,-7],[-70,-32],[-44,-46],[0,-48],[40,-45],[69,-38],[63,-14],[36,-11],[0,-9],[-34,-10]]},
	{"name":"AIRFIELD","tint":"747873","pattern":SLAB,"soft":0.,"at":[-104,-40],"poly":[[-66,-56],[-90,-70],[-122,-67],[-135,-46],[-130,-16],[-125,16],[-98,1],[-69,-7],[-77,-30]]},
	{"name":"LAUNCH APRON","tint":"8a8574","pattern":BALLAST,"soft":2.6,"at":[-96,-94],"poly":[[-68,-61],[-92,-76],[-126,-73],[-142,-46],[-170,-60],[-158,-100],[-124,-112],[-118,-136],[-72,-144],[-44,-126],[-37,-100],[-39,-72]]},
	{"name":"WIND TUNNEL","tint":"82857a","pattern":YARD,"soft":0.,"at":[84,-60],"poly":[[39,-70],[47,-96],[69,-113],[105,-114],[124,-94],[119,-63],[96,-49],[73,-36],[65,-53]]},
	{"name":"PRESS WORKS","tint":"756f66","pattern":YARD,"soft":0.,"at":[-56,14],"poly":[[-95,5],[-66,0],[-34,-2],[-5,-1],[-6,22],[-4,46],[-27,59],[-58,65],[-90,57],[-101,34]]},
	{"name":"THE TIP","tint":"85785c","pattern":BALLAST,"soft":3.,"at":[-116,60],"poly":[[-104,37],[-93,63],[-58,71],[-50,82],[-54,102],[-72,102],[-108,103],[-129,83],[-126,53]]},
	{"name":"HEAD OFFICE","tint":"96948b","pattern":COBBLE,"soft":0.,"at":[-22,96],"poly":[[-46,68],[-26,65],[-3,54],[0,76],[0,100],[-8,103],[-40,105],[-54,103],[-52,82]]},
	{"name":"TEST COURSE","tint":"6f7f52","pattern":GRASS,"at":[30,40],"poly":[[4,-2],[36,-4],[66,-9],[94,-3],[102,24],[94,49],[66,59],[34,57],[4,47],[0,22]]},
	{"name":"WORKERS BLOCKS","tint":"7f7d72","pattern":SLAB,"soft":0.,"at":[50,72],"poly":[[4,54],[34,63],[66,65],[98,55],[108,76],[92,96],[62,110],[32,108],[8,109],[8,101],[8,76]]},
	{"name":"QUAY","tint":"7a7f7e","pattern":CONCRETE,"soft":0.,"at":[122,-30],"poly":[[98,-9],[126,-1],[139,30],[134,64],[112,80],[118,99],[150,86],[170,48],[166,0],[172,-20],[170,-78],[146,-90],[128,-64],[100,-43],[88,-24]]}]
const PLOTS=[
	["6e6d67",CONCRETE,[[-62,16],[-20,16],[-16,30],[-18,52],[-60,56],[-78,46],[-76,22]]],
	["8b8a82",CONCRETE,[[-122,-104],[-96,-112],[-90,-126],[-112,-122]]],
	["8a887e",CONCRETE,[[36,10],[80,10],[80,42],[36,42]],1]]
var GROUND=[
	{"tint":"5f5c55","pattern":BALLAST,"soft":2.4,"poly":[[-108,72],[-96,69],[-82,74],[-80,88],[-88,97],[-102,97],[-109,86]]},
	{"tint":"6f6a5c","pattern":BALLAST,"soft":2.,"poly":[[62,-60],[72,-62],[76,-72],[62,-74]]},
	{"tint":"8c8468","pattern":BALLAST,"soft":2.,"poly":[[40,14],[76,14],[76,38],[40,38]]},
	{"tint":"66645e","pattern":CONCRETE,"poly":[[-24,-66],[24,-66],[24,-55],[-24,-55]]}]
var BREACHES=[[-152,-80],[-94,-128],[-10,-114],[70,-134],[136,-104],[136,88],[84,130],[-36,136],[-122,116],[-152,60],[-146,-26]]
var POSTS=[[-146,20],[26,-108]]
var EVACS=[[-104,-20],[126,-46],[-22,98]]

func _init():prepare()
func shapes():return [LAND]
func height(p):
	var d=p.distance_to(TIP)/13.
	return -1.5*(1.-smoothstep(.2,1.,d)) if d<1. else 0.

# ---- buildings -------------------------------------------------------------
var CORE=[[-30,82.6,0,"HEAD OFFICE",35,26,1],[-45.8,-59,0,"PAINT",20,18,0],[122,45,-90,"DISPATCH",16,33,0]]
var LOT=[44,-28.6,0]
var SLOTS=[
	{"take":5,"wide":true,"ids":[1,1,5,3,11,4,1,7],"at":[[18,75.6,0,0],[33,80,0,0],[48.6,82,0,0],[78,80.4,0,1],[94,72,-90,0],[22,92,0,2],[64,95,0,0]]},
	{"take":2,"ids":[39,6,35],"at":[[112,-78,-90,0],[28,-93,90,0],[84,-54.6,0,2]]},
	{"take":2,"ids":[17,31,15,21],"at":[[-88,40,60,0],[-24,30,-90,0],[-86,22,90,0]]},
	{"take":2,"wide":true,"ids":[33,16,23],"at":[[113,20,-90,0],[143,-30,-90,1],[112,60,-90,0]]},
	{"take":2,"ids":[27,28,33],"at":[[-137,-86,40,0],[-78,-88,0,0],[-147.9,-42.3,60,0]]},
	{"take":2,"ids":[23,19,20],"at":[[14,-59.6,0,2],[-14,-59.8,0,2],[32,-60,0,2]]},
	{"take":2,"yard":true,"ids":[0,28,10],"at":[[-30,122.6,0,0],[-115,117,200,0],[33.8,125.6,0,0]]}]
var HALLS=[[-60,84,0,9.6,4.8,"lab",["lab","lab","office"]]]
var MARK=[-34,14,-14]

# What only this place has: kind, place, degrees, then what the piece wants.
var PIECES=[
	["line",[0,-30],0],["press",[-54,34],0],["cage",[58,26],0],["tunnel",[84,-84],0],["tip",[-94,84],0],["grab",[-75.6,84],155],["plinth",[-12,84],0],
	["rack",[-88,-52],0],["rack",[-100,-52],0],["rack",[-112,-52],0],["rack",[-90,-10],-16],
	["catapult",[-104,-116],-14],["catapult",[-72,-120],-8],
	["stack",[-26,-61],0],["stack",[0,-60.6],0],["stack",[-94,18],0,1.,13.],
	["gantry",[146,10],0],["tower",[-52,122],0,"STAFF",3,7.6,4.],["barrack",[84,122],0,"HOSTEL",3],
	["shelter",[-12,113],0],["shelter",[72,55.6],0],
	["sentry",[-40,-13.6],0],["sentry",[40,-14.6],0],["sentry",[-120,-60],50],["sentry",[128,-14],-60],["sentry",[-4.6,64],0],["sentry",[24,104.6],180],["sentry",[-62,-75],0],["sentry",[49,-60],40],["sentry",[-140,28],-90],
	["post",[-154,34],0],["post",[26,118],0],["post",[-56,-122],0],["post",[134.6,-84],0]]

# ---- places of the game ----------------------------------------------------
var CRATES=[[6,86],[-50,-12]]
var PLACES=[[0,-30],[-20,-34],[-54,36],[58,32],[84,-94],[-94,80],[-110,-34],[-88,-96],[-60,86],[126,-70],[144,56],[96,30],[36,96],[-110,46],[-20,54],[100,-70],[-108,-112],[-60,-86],[110,110],[-46,120],[20,20]]
var BLOCKS=[[-70,-16],[18,-77],[50,-104],[100,8],[78,106],[-76,64],[-130,66],[-137,-34],[-40,-86],[122,-10]]

var PROPS=[
	# South gate: the strike line became a barricade.
	["hesco",0,130,20,4],["hesco",24,128,-16,3],["bags",1.6,122,90],["barrier",20,133,70],["fleet",20,122,70,3],["bodies",13,113,0],["flood",0,126,30],["cone",16,118,0],["tent",-14,124,10,"7f8a62"],["bag",1,117,20],["papers",13.6,110,0],["papers",2,110,40],["sign",24,124,0,"NO SHIFT TODAY"],["embers",20,116,0],
	# In front of the line: a lorry half unloaded, crates of rotors.
	["fleet",-20,-13,86,1],["fleet",22,-13.4,92,4],["crates",-28,-14,0],["pallets",-12,-15,0],["pallets",9,-18,0],["crates",32,-15,0],["spool",-34,-15,0],["bodies",4,-13,0],["cone",-6,-15,0],["cone",14,-10.4,0],["dumpster",38,-17,0],["bin",-40,-17,0],["container",-42,-26,90,"4f6a50"],["container",-42,-35,90,"7a4636"],["genset",38,-36,0],["pallets",40,-40,0],["crates",56,-24,0],["crates",56,-34,20],["fleet",60,-28,4,1],["flood",-36,-18,40],["flood",36,-18,320],["barrier",-52,-14,20],["barrier",50,-16,-20],
	["pallets",-52,-24,0],["crates",-56,-30,0],["fleet",-60,-22,10,4],["shells",-50,-36,0],["pipes",-20,-43.4,0],["pipes",20,-43.4,4],["valve",-8,-43.4,0],["cable",30,-42.6,0],
	# Paint shop.
	["tank",-60,-48,20],["tank",44,-57,0],["puddle",-34,-54,0,"8a4a34",1.5],["puddle",20,-54,0,"4d7486",1.4],["hazmat",6,-57.4,0],["hazmat",-34,-60,0],["scrap",-7,-57.6,0],["pallets",24,-60,0],["spool",-54,-52,0],
	# Airfield: rows, a refuelling crew.
	["genset",-104,-56,0],["genset",-94,-56,0],["cable",-100,-47,0],["fleet",-116,-26,20,1],["cone",-100,-36,0],["cone",-112,-36,0],["crates",-122,-44,0],["bags",-122,-34,90],["bodies",-94,-24,30],["trap",-84,-34,0],["flood",-82,-46,120],["flood",-126,-24,60],["spool",-84,-20,0],["pallets",-80,-14,0],["barrier",-112,2,-20],["tent",-116,-10,80,"7f8a62"],["hazmat",-106,-42,0],
	# Launch apron.
	["fleet",-116,-104,20,0],["crates",-96,-106,0],["crates",-84,-116,0],["genset",-90,-120,0],["dish",-136,-80,30],["tent",-62,-116,10,"7f8a62"],["bags",-100,-122,0],["bags",-82,-126,0],["flood",-113,-108,40],["flood",-60,-126,320],["cable",-94,-112,0],["bodies",-76,-112,0],["hulk",-54,-92,40],["snag",-60,-80,0,1],["embers",-58,-88,0],["container",-108,-80,20,"5f6248"],["trap",-88,-82,0],["boulder",-146,-70,0],["mast",-140,-88,0],
	# Wind tunnel: models lie about as they fell from their stand.
	["crates",70,-80,0],["pallets",72,-88,0],["genset",96,-80,0],["bench",96,-88,0],["cooler",74,-96,0],["cooler",92,-100,0],["fleet",56,-84,90,1],["bodies",88,-66,0],["flood",60,-72,40],["flood",112,-66,320],["spool",110,-100,0],["dumpster",64,-104,20],["bikes",100,-60,0],["planter",90,-64,0],["planter",78,-62,0],["cone",106,-92,0],["barrier",56,-106,40],
	# Press works.
	["fleet",-26,20,0,4],["crates",-32,48,0],["scrap",-76,50,0],["scrap",-70,18,0],["scrap",-14,40,0],["heap",-84,10,0,"5b5852",1.4],["spool",-20,44,0],["pallets",-44,48,0],["pallets",-60,48,0],["dumpster",-12,8,90],["dumpster",-12,14,90],["tyres",-10,30,0],["bodies",-42,18,0],["flood",-74,38,90],["flood",-34,20,0],["container",-70,8,10,"8c4a33"],["container",-60,7,-4,"5b6f74"],["genset",-78,30,0],["barrier",-20,54,20],["embers",-46,14,0],["hazmat",-88,30,0],
	# The tip.
	["fleet",-112,60,20,2],["container",-116,96,30,"7a4636"],["tyres",-70,96,0],["tyres",-122,80,0],["scrap",-64,76,0],["scrap",-118,86,0],["embers",-100,64,0],["bed",-74,74,0],["tent",-68,78,30,"a5603f"],["bags",-114,68,60],["bodies",-78,72,0],["trap",-108,100,0],["flood",-108,64,60],["sign",-84,68,0,"REJECTS ONLY"],
	# Head office plaza: chairs thrown from the windows, a van through the hedge.
	["planter",-38,96,0],["planter",-30,96,0],["planter",-22,92,0],["bench",-34,98,0],["bench",-4,76,90],["flagpole",-20,74,0],["flagpole",-16.6,74,0],["flagpole",-13.2,74,0],["car",-26,101,80,"4f5c66"],["car",-4,92,20,"8a8a80"],["bollard",-10,101.6,0],["bollard",-14,102,0],["bollard",-18,102.2,0],["bikes",-46,96,0],["papers",-28,92,0],["papers",-20,88,50],["papers",-34,90,20],["bodies",-16,90,0],["bin",-42,92,0],["flood",-46,74,60],["bag",-24,90,0],["hedge",-48,78,90],["hedge",-48,88,90],
	# Test course: tents of the pilots, stands, a score board.
	["tent",26,18,90,"a5603f"],["tent",26,26,90,"4d7486"],["tent",26,34,90,"c3ae86"],["crates",31,22,0],["crates",31,31,0],["genset",22,38,0],["bench",48,46,180],["bench",54,46,180],["bench",60,46,180],["bench",48,49,180],["bench",60,49,180],["billboard",86,8,-60,"AEROSTRIKE"],["car",12,40,70,"6f7f86"],["fleet",90,40,40,1],["bodies",42,44,0],["bag",56,48,0],["cone",36,12,0],["cone",82,38,0],["flood",32,12,40],["flood",84,42,220],["trap",88,24,0],["planter",12,10,0],["planter",18,8,0],["logs",92,14,0],
	# Workers' blocks.
	["swing",44,94,0],["sandpit",48,96,0],["bench",40,94,0],["hoop",56,98,0],["laundry",26,86,0],["laundry",40,88,10],["laundry",56,88,0],["table",32,92,0],["table",36,96,0],["car",14,100,90,"8f3f30"],["car",14,94,90,"b8a27a"],["car",14,88,90,"6f7f86"],["bikes",30,88,0],["mailbox",24,82,0],["mailbox",54,88,0],["bin",40,74,0],["bin",70,84,0],["dumpster",88,86,30],["planter",26,68,0],["planter",42,70,0],["bodies",50,90,0],["bags",70,98,20],["bed",60,102,0],["tent",80,92,20,"c3ae86"],["crops",50,101,0,[3.4,1.8]],["flood",36,100,0],
	# Quay.
	["fleet",128,24,8,1],["fleet",128,34,6,4],["pallets",142,24,0],["crates",146,34,0],["crates",148,46,0],["spool",146,-6,0],["cable",148,20,90],["tyres",150,0,0],["dumpster",134,-20,90],["container",140,-44,90,"3f6a78"],["container",146,-52,84,"8c4a33"],["container",134,-56,60,"b1833c"],["container",138,72,30,"4f6a50"],["crates",130,-36,0],["pallets",124,-28,0],["bags",116,-26,30],["bodies",138,14,0],["hazmat",141,-58,0],["flood",150,30,250],["flood",148,-30,260],["bench",150,60,-90],["pots",146,62,0],["nets",144,70,0],["barrier",112,-24,10],["fleet",108,-34,60,3],["boat",140,80,50,"5b6b52"],["trap",120,14,0],["cone",114,30,0],["genset",116,34,0],
	# West gate.
	["hesco",-150,20,6,4],["bags",-140,32,0],["barrier",-154,30,80],["flood",-150,16,60],["trap",-140,16,0],["fleet",-136,28,96,3],["genset",-146,38,0],["heap",-144,60,0,"6b5f50",1.4]]
var EITHER=[
	[[["container",44,-36,8,"5b6f74"]],[["crates",44,-37,0],["pallets",46,-34,0]]],
	[[["fleet",-116,-44,90,4]],[["crates",-116,-44,0],["genset",-114,-42,0]]],
	[[["scrap",-30,54,0]],[["container",-32,54,8,"6a5a45"]]],
	[[["tent",130,72,30,"7f8a62"]],[["crates",128,72,0],["bags",124,76,0]]],
	[[["hulk",-24,112,70]],[["barrier",-24,112,0],["cone",-22,114,0]]]]
var STACKS=[[144,-14,1,3,90],[136,-63,2,2,24]]
var OPEN=[[0,0,4.],[8,122,5.],[0,-30,3.],[-104,-20,6.],[126,-46,5.],[-22,98,4.],[-94,84,4.],[58,26,4.],[84,-68,3.],[-70,14,4.],[136,4,4.],[40,102,3.],[-70,-100,5.],[-94,-36,3.]]
const FILL=[
	[["oak"],["hedge",4.4],["reeds","bush"],["bench"],["oak"],["planter"],["reeds","bush"],["pine",3.4],["reeds",[1.6,.8]]],
	[["pallets"],["crates"],["cone"],["spool"],["barrier"],["dumpster"]],
	[["cone"],["cable"],["crates"],["cone"],["spool"]],
	[["reeds","bush"],["boulder"],["crates"],["reeds",[1.6,.8]],["trap"],["scrap"],["snag",1],["boulder"]],
	[["planter"],["crates"],["cone"],["cable"],["bench"],["pallets"]],
	[["scrap"],["pallets"],["spool"],["tyres"],["barrier"],["crates"]],
	[["scrap"],["tyres"],["heap","5b5852",1.2],["reeds","bush"],["reeds",[1.6,.8]],["pallets"]],
	[["planter"],["bench"],["bollard"],["bikes"],["planter"],["papers"]],
	[["reeds","bush"],["cone"],["reeds",[1.6,.8]],["oak"],["logs"],["planter"]],
	[["planter"],["bench"],["bikes"],["bin"],["laundry"],["oak"],["bag"]],
	[["pallets"],["crates"],["bollard"],["spool"],["tyres"],["barrier"],["cable"]]]
var FENCES=[["hedge",4.4,[[-6,56],[-4,74]],[]],["wire",4.9,[[-146,-60],[-130,-104]],[[20,5]]],["picket",2.9,[[-40,128],[-22,130]],[[6,4]]]]
var DRUMS=[[-48,-20],[-47,-22],[34,-22],[50,-30],[-38,-60],[26,-56],[6,-62],[-62,-46],[-98,-58],[-84,-26],[-120,-18],[-70,-108],[-92,-128],[70,-70],[104,-86],[98,-102],[-66,14],[-14,24],[-82,54],[-36,56],[-104,66],[-64,98],[100,-20],[132,-8],[146,4],[140,60],[118,66],[86,34],[34,44],[62,-46],[90,92]]
var OAKS=[[-14,62],[-46,112],[-66,116],[20,64],[52,68],[80,60],[8,16],[10,30],[84,50],[-90,112],[-134,100],[24,102],[74,90],[-6,96],[44,122],[66,124]]
var GROVES=[
	[[[-140,60],[-134,96],[-120,108],[-138,108],[-148,76]],5.,["oak","bush",4.4,3.4]],
	[[[-100,116],[-70,112],[-68,122],[-102,127]],5.2,["oak","bush","oak"]],
	[[[34,116],[74,118],[104,110],[108,124],[60,136],[34,134]],5.4,["oak","bush",4.4]],
	[[[-26,-80],[28,-78],[30,-112],[-18,-112]],5.4,["oak",4.4,"bush",3.4,"stump"]],
	[[[46,-120],[66,-124],[110,-124],[126,-112],[126,-120],[96,-134],[44,-132]],5.,[4.4,"bush",3.4]],
	[[[-156,0],[-142,-6],[-140,8],[-156,16]],4.6,["oak","bush"]],
	[[[-70,-64],[-56,-74],[-46,-92],[-60,-96]],5.,["snag","bush",3.4]]]

func beyond(p):return "mixed"
func rim(p):return "slab" if p.y<-60. or absf(p.x)>130. else "plant"
func paving(name):
	if name=="WORKERS BLOCKS":return ["8b887d","rail"]
	if name in ["VERGE","TEST COURSE"]:return ["82817a",""]
	return null

const ARMOUR=[[-33,-46.6,4,"box",3],[70,44,96,"box",0],[140,23,8,"semi",1],[118,-14,100,"box",1],[-60,10,90,"army",3],[14,-14,90,"box",0],[-122,30,110,"mrap",3],[8,60,10,"apc",3],[-52,101,96,"bus",3],[84,113,72,"bus",1],[-88,-90,60,"army",1],[50,-76,80,"box",3],[-138,8,90,"tank",3],[104,-108,30,"mrap",1],[20,-104,60,"apc",3]]

func grounds(b):
	Parts.barge(b,Vector2(163.6,20),.08)
	Parts.barge(b,Vector2(168,-46),-.06)
	for v in ARMOUR:Kit.vehicle(b,v)
	for v in [[-28,-13,"dbe8ff",2.4,5.],[-104,-34,"dbe8ff",3.,5.4],[84,-62,"cfe2ff",2.,4.2],[140,20,"ffd493",3.,5.],[-88,76,"ff8a4a",.8,3.4],[40,90,"ffcf86",2.4,4.],[-100,-104,"ffb765",2.,4.6]]:Own.light(b,"glow",Vector2(v[0],v[1]),0.,v.slice(2))
	# Gates.
	M.booth(b,Vector2(0,133),0.,4.4,.9,"GATE 1")
	M.pylon(b,Vector2(-6,108),0.,"AEROSTRIKE","depot",5.6)
	M.booth(b,Vector2(-150,24),0.,4.,.2,"STOP")
	# Yard before the line.
	for x in [-22.,-7.,8.,22.]:M.hatch(b,Vector2(x,-15.6),0.,Vector2(3.2,1.),Kit.YELLOW)
	for v in [[-46,-12,PI*.5],[48,-14,PI*.5],[-60,-40,0.],[60,-40,PI]]:M.arrow(b,Vector2(v[0],v[1]),v[2])
	M.drain(b,Vector2(-30,-11.6),Vector2(30,-11.8))
	for v in [[-22,-12],[26,-14],[-56,-20],[54,-30]]:Kit.stains(b,Vector2(v[0],v[1]),v[0])
	Plant.rack(b,Vector2(-40,-46),Vector2(40,-45))
	Dawn.pipe(b,Vector2(-22,-55),Vector2(12,-55))
	# Rows on the airfield: a grid of charging pads, machines on most.
	for i in 6:
		for j in 4:
			var q=Vector2(-122+i*7.6,-42+j*7.4)
			if absf(q.x+104)<6. and absf(q.y+20)<6. or b.area.road_gap(q)<2.4 or not b.open(q,[2.4,2.4],0.,.0):continue
			Kit.frame(b,q,0.,Vector2(2.9,2.9),.14,Kit.YELLOW if (i+j)%2 else Kit.WHITE)
			var h=Own.hash_(i*3.,j*5.)
			if h<.2:continue
			if h>.86:Parts.crashed(b,q,h*9.)
			else:Parts.fly(b,"scout" if j<2 else "cargo",q,.06*sin(i*3.+j))
	Kit.pad(b,Vector2(-104,-20),0.,5.6,"H")
	M.words(b,Vector2(-98.8,-29),0.,"HOT CELLS",Kit.YELLOW,1.)
	M.chain(b,[[-78,-30],[-69,-8]],[[10,5]])
	M.palisade(b,[[-122,-67],[-90,-70],[-68,-57]],[[10,5],[34,5],[50,5]])
	# Launch apron.
	for v in [[-94,-90,.4],[-66,-100,1.2],[-120,-96,2.],[-46,-116,.2]]:Parts.crashed(b,Vector2(v[0],v[1]),v[2],v[0]<-60)
	for v in [[-90,-108],[-112,-98],[-100,-96]]:Parts.fly(b,"scout",Vector2(v[0],v[1]),.4)
	# Wind tunnel and office.
	M.parking(b,Vector2(52,-86),PI*.5,5,.4)
	M.chain(b,[[47,-96],[69,-113],[105,-114],[124,-94]],[[16,5],[40,6],[66,5]])
	for v in [[70,-84,1.],[98,-84,2.]]:Parts.fly(b,"cargo",Vector2(v[0],v[1]),v[2])
	M.parking(b,Vector2(-30,99),0.,6,.3)
	M.zebra(b,Vector2(-20,106.4),0.,3.,5.6)
	M.brick(b,[[-46,68],[-26,65],[-6,57]],[[12,6],[32,5]],true,"8b8a82")
	M.tactile(b,Vector2(-30,90),Vector2(-14,96))
	# Press works.
	M.jersey(b,[[-95,8],[-100,30]],[[10,5]])
	M.words(b,Vector2(-54,50),0.,"HEAVY LOADS",Kit.YELLOW,1.4)
	for v in [[-40,14],[-66,50],[-24,40]]:Kit.stains(b,Vector2(v[0],v[1]),v[0])
	# The tip spills over its wall.
	for v in [[-66,90],[-72,70],[-114,80],[-104,58],[-80,100],[-118,100]]:Parts.fly(b,"quad",Vector2(v[0],v[1]),v[0])
	M.tape(b,[[-84,66],[-78,68],[-72,74]])
	# Workers' blocks.
	M.parking(b,Vector2(16,94),PI*.5,5,.2)
	for v in [[34,60],[96,40]]:M.zebra(b,Vector2(v[0],v[1]),1.55 if v[0]<50 else .2,5.6)
	Kit.frame(b,Vector2(58,100),0.,Vector2(5,3.4),.14,Kit.WHITE)
	# Quay.
	M.hatch(b,Vector2(146,20),0.,Vector2(4,1.4),Kit.YELLOW)
	for v in [[138,40,PI],[122,-20,PI*.5]]:M.arrow(b,Vector2(v[0],v[1]),v[2])
	M.jersey(b,[[100,-40],[112,-48]],[])
	for v in [[-58,-34],[42,-22],[86,16],[128,-24],[-80,-100]]:Parts.fly(b,"quad",Vector2(v[0],v[1]),v[1])
