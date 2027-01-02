extends RefCounted
# Regions opened after Dawn Field: Red Mesa, Salt Strand and Vesper Hill.
# Ids continue from 30 so saves, codex entries and the final map never move.
# Runs carry the flag s.far, older ones keep the routes they were dealt.
const FIRST=30
const MORE=[30,31,32]
const S=Vector3(.74,.96,.79)
const M=Vector3(.95,1.,.92)
const W=Vector3(1.09,1.,1.)
const GABLE=0
const SHED=2
const SHOP=3
const FLAT=9
# Same layout as sector.gd. Rooms 41 and up are furnished by far_town.gd.
const PLANS=[
	{"houses":[[-9.7,-11.8,"MOTEL",41,FLAT,W,"b5482c",0.],[10.1,-11.5,"CANTINA",42,SHOP,S,"2f6a6c",0.],[-7.8,11.6,"TRADER",43,FLAT,M,"c08a35",0.]],
		"lot":[6.2,12.1,0,"DINER"],"mark":[.7,-9.5,0.],"yard":[.8,-9.4,5.2,3.2,"96502f"],"horizon":"mesa","turf":["b4613a",.88],"dust":["b8673f",.42],"coat":"adobe","blades":["c8a35c","a67d45","d9b872","84794a"],"station":false,
		"drums":[[-4.4,-5.6],[6.3,-5.7],[.4,5.6]],
		"props":[["neon",-14.9,-6.7,.12,"MOTEL"],["trailer",13.8,10.2,1.5],["stocktank",14.7,-9.],["hoodoo",15.6,-14.6,.4,1.5],["hoodoo",-15.6,12.6,.9,1.1],["hoodoo",2.6,-15.6,0.,1.25],["saguaro",-2.4,-14.6,0.,4.2],["saguaro",-2.4,13.4,.6,3.8],["saguaro",-13.4,7.4,0.,3.],["saguaro",5.6,-14.8,1.,3.2],
			["agave",-2.2,9.2],["agave",1.2,8.],["agave",13.9,-6.5],["agave",-12.3,-6.6],["agave",5.7,-9.6],["skull",-.8,10.9,.4],["adobe",-13.1,9.6,1.5],["adobe",1.2,15.8,.1],["jerky",12.7,6.6,.1],["car",9.6,2.82,.05,"a8553a"],["car",-9.8,2.86,-.07,"6f8a86",true],["fleet",-3.4,2.9,.03,3],["lamp",11.4,-5.4],["lamp",-5.4,5.4],
			["tumble",3.4,2.6,.4],["tumble",-6.4,-2.7,1.1],["tumble?",12.6,-2.4,.2],["tumble?",-13.,3.1],["agave?",9.9,6.2],["skull?",-14.4,-2.9,2.],["tyres?",7.6,-6.3]]},
	{"houses":[[-10.3,-11.6,"ICE HOUSE",44,SHED,M,"3f6a78",0.],[11.2,-11.6,"LIFEBOAT",49,GABLE,M,"b0432a",0.],[-9.4,11.7,"NET LOFT",45,GABLE,M,"8a5a40",0.]],
		"lot":[7.4,12.1,3,"CANNERY"],"mark":[.3,-10.,0.],"yard":[.3,-9.6,5.6,3.6,"b9ad90"],"horizon":"coast","turf":["cfc7ad",.86],"dust":["d3ccb8",.4],"coat":"brine","blades":["a3a56e","8f9660","c4bd8c","72804f"],"station":false,
		"drums":[[-5.2,-5.6],[5.9,-5.6],[-4.4,5.6]],
		"props":[["lighthouse",16.6,-15.2],["pier",-1.4,11.4,0.,6.6],["tide",-1.4,13.2,0.,2.6],["tide",-14.9,-7.4,.4,1.7],["tide",14.8,7.6,.9,1.4],["saltpan",14.9,11.4,1.57],["saltheap",-15.6,-12.6,0.,1.3],["whale",-15.6,10.8,1.35],["nets",2.4,7.,.05],["pots",-3.2,7.,.1],["buoy",5.9,-14.4,.5],["boat",-4.4,-15.4,.2,"9b4b34"],
			["driftwood",13.4,-6.6,.2],["driftwood",-13.9,6.5,-.2],["marram",-4.9,15.2],["marram",16.4,-7.8,.6],["marram",2.4,14.8,.4],["marram",-16.4,-16.,.3],["car",9.9,2.86,.06,"4f7f96"],["fleet",-8.8,2.9,.04,1],["lamp",4.9,5.4],["lamp",-6.9,-5.4],["tide",3.6,1.8,.3,1.1],["tide",-12.4,-2.2,1.2,1.2],
			["pots?",13.1,5.9,.4],["driftwood?",-1.8,-2.6,.4],["marram?",15.8,3.2],["bollard",-2.9,8.6],["bollard",.1,8.6]]},
	{"houses":[[-8.8,-11.7,"CELLAR",46,GABLE,W,"7a2f35",0.],[9.5,-11.7,"BAKERY",47,GABLE,M,"4f6f60",0.],[-8.6,11.6,"CHAPEL",48,GABLE,M,"3f5a78",0.]],
		"lot":[7.2,12.1,2,"PRESS HOUSE"],"mark":[.6,-10.6,0.],"yard":[.7,-9.8,4.5,3.4,"b09c74"],"horizon":"terraces","turf":["8f8648",.7],"dust":["b69c6b",.2],"coat":"tile","blades":["a8a050","8a8c42","c9b566","6c7a3a"],"station":false,
		"drums":[[-3.9,-5.6],[5.1,-5.7],[2.6,5.6]],
		"props":[["fountain",-1.2,9.5],["vines",15.2,-9.,1.57,[4.6,2]],["vines",14.6,10.6,1.57,[5.,3]],["vines",-15.8,-8.6,1.57,[4.6,2]],["casks",-3.7,-7.9,.1],["handcart",-13.9,6.7,.2],["arbour",14.,-15.8,.1],["urns",5.2,-7.6],["urns",-4.4,7.,.6],["shrine",12.2,6.6],["drystone",-15.4,-5.9,.05],["drystone",13.9,-5.95,-.05],["drystone",-14.8,13.4,1.5],
			["cypress",-3.4,-14.8,0.,5.4],["cypress",4.9,-15.2,0.,4.8],["cypress",-1.3,15.2,0.,5.],["cypress",2.4,14.4,.6,4.4],["cypress",-14.9,-14.6,1.,5.],["olive",-14.2,10.2],["olive",2.9,8.2],["olive",9.8,-16.],["bench",.9,7.2,.3],["car",9.4,2.82,.06,"7f8a62"],["tractor",-9.6,2.7],["lamp",3.9,-5.4],["lamp",-5.9,5.4],
			["handcart?",12.7,-6.8,2.9],["urns?",10.4,6.4,.8],["bales?",-12.8,-6.9,.3]]}]

# Street look beyond the centre, in the format of outskirts.gd.
const LOOK=[
	{"road":["7d5140",.6,.5,1.],"kerb":"rubble","path":"gravel","walls":[4,8,1],"cars":[["car","a8553a"],["hulk"]],"block":[["hoodoo",.8],["tyres"]],"verge":[["agave"],["saguaro",3.],["skull"],["tumble"]],"rear":[["hoodoo",1.],["saguaro",3.6],["stocktank"],["adobe"],["trailer","9aa29a"],["agave"]],"far":[["hoodoo",1.5],["saguaro",3.8],["agave"],["hoodoo",1.1]],"poles":2},
	{"road":["777669",.6,.35,0.],"kerb":"timber","path":"wood","walls":[4,11,9],"cars":[["car","4f7f96"],["car","8a7a5c",true]],"block":[["boat","3f6a78"],["pots"]],"verge":[["marram"],["pots"],["driftwood"],["bollard"]],"rear":[["boat","9b4b34"],["nets"],["marram"],["saltheap",1.],["pots"],["saltpan"]],"far":[["marram"],["saltheap",1.2],["driftwood"],["tide",1.8]],"poles":2},
	{"road":["7f7460",.75,.0,0.],"kerb":"stone","path":"slab","walls":[2,5,6],"cars":[["tractor"],["car","8a6a4a",true]],"block":[["handcart"],["casks"]],"verge":[["urns"],["cypress",4.4],["shrine"],["olive"]],"rear":[["vines",[4.4,2]],["cypress",4.8],["casks"],["drystone"],["olive"],["vines",[4.4,2]]],"far":[["vines",[4.6,2]],["cypress",4.6],["drystone"],["olive"]],"poles":1}]

# Alphas at home here, tried before the wider list that suits the horde.
const ALPHAS=[[25,24,8,13],[4,28,35,1],[31,0,32,3]]
# Field sites each region favours, by fixture plan.
const SITES=[[21,16,3,9],[17,3,18,23],[10,22,14,2]]
const PERIL=[["tar seeps","brine pools","bell noise"],["hắc ín","vũng nước mặn","tiếng chuông"]]

static func look(id,old):return LOOK[id-FIRST] if id>=FIRST else old[id]
static func plan(id,old):return PLANS[id-FIRST] if id>=FIRST else old[id]
static func pool(s,base):return base+MORE if s.get("far",false) else base

static func alpha(id,wave,roll):
	var T=preload("res://old/tactics.gd")
	var fit=ALPHAS[id-FIRST].filter(func(b):return wave in T.PARTNERS[b])
	return fit[roll%fit.size()] if fit else -1

# The first two sites come from the regional list, the rest stay open.
static func site(id,deck,i,roll):
	if id<FIRST or i>1:return deck[roll%deck.size()]
	var fit=SITES[id-FIRST].filter(func(k):return k in deck)
	return fit[roll%fit.size()]
