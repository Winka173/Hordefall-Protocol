extends "res://old/area_mesa.gd"
# Red Mesa at full size, 500 by 390 metres. The first plan stays where it was.
# Around it lies the crossing itself: a dry lake where people raced and never
# went home, buried cars and the crater in the north, an open mine in the north
# east, wind towers in the east, a rodeo beyond the canyon ford, a film town and
# a trailer park in the south, the weigh station on Route 30, and a stone arch on
# a table of its own in the west. One circle of roads joins all of them, long
# enough that a machine pays.
const Grand=preload("res://old/area_mesa_grand_parts.gd")
const Relief=preload("res://old/area_relief.gd")
const WIDE=[[-250,130],[-246,100],[-250,72],[-240,44],[-248,16],[-242,-14],[-250,-44],[-244,-74],[-250,-104],[-242,-136],[-248,-164],[-232,-186],[-204,-192],[-172,-188],[-140,-194],[-108,-188],[-76,-194],[-40,-189],[-14,-187],[18,-192],[52,-194],[86,-190],[112,-194],[140,-186],[170,-191],[200,-188],[228,-182],[244,-164],[250,-136],[242,-108],[250,-80],[244,-52],[250,-24],[246,0],[250,16],[226,18],[214,12],[196,13],[186,19],[172,20],[150,25],[134,19],[112.4,27.8],[112.8,48.4],[136,38],[158,44],[174,42],[194,49],[214,50],[228,44],[250,48],[244,74],[250,98],[242,126],[248,152],[236,176],[208,188],[176,184],[146,192],[112,188],[78,194],[44,188],[10,194],[-20,188],[-40,190],[-72,186],[-104,192],[-138,186],[-170,192],[-204,184],[-230,172],[-246,152]]
# The canyon goes on to the east. One road dares to go down and through it.
const WASH=[[196,9],[214,8],[213.6,54],[195.6,53]]
const DIP=1.7
const CRATER=Vector2(60,-161)
const ARENA=Vector2(221,150)
const TIP=Vector2(231,-81)
# Machines that still run: [x, y, degrees, kind]. See driving.gd.
const RIDES=[[-6,37,70,"pickup"],[-218,-84,170,"quad"],[-150,-140,100,"ram"],[156,-90,75,"jeep"],[214,-36,10,"quad"],[190,90,95,"ram"],[60,170,90,"pickup"],[-178,122,110,"pickup"],[-190,8,200,"moto"]]
var old=PackedVector2Array()
var wider=[]

func _init():
	# The first plan draws itself, houses and all.
	super()
	old=land()
	LAND=WIDE.duplicate(true)
	outline=null
	hulls=[]
	mouth=gulf()
	var more=Relief.new([
		# The table under the arch: sheer to the south and east, a long back in the north.
		{"high":2.6,"run":1.,"look":"mesa","runs":{0:8.,1:8.},"poly":[[-240,-30],[-222,-42],[-200,-34],[-193,-14],[-202,4],[-224,8],[-238,-6]]},
		# A wall of thrown-up ground and the bowl inside it.
		{"high":2.3,"run":7.4,"poly":ringed(CRATER,27.,16)},
		{"high":-3.9,"run":11.6,"poly":ringed(CRATER,18.6,14)},
		# Two benches of the mine.
		{"high":-2.2,"run":1.,"look":"mesa","poly":[[180,-150],[196,-161],[222,-161],[239,-149],[241,-124],[230,-108],[204,-102],[186,-108],[178,-124]]},
		{"high":-2.2,"run":1.,"look":"mesa","poly":[[193,-143],[212,-147],[227,-139],[227,-125],[212,-117],[197,-121]]},
		# What came out of it, and the bank the rodeo is watched from.
		{"high":3.2,"run":9.,"poly":ringed(TIP,14.6,12)},
		{"high":1.7,"run":5.,"poly":[[198,127],[204,117],[222,113],[240,117],[246,127],[232,125],[216,124]]}],
		[[[-181,-13],[-194.6,-14.6],1.9,"mesa"],[[-214,17.6],[-213,5],1.9,"mesa"],[[177,-113.6],[189,-119.4],3.1,"mesa"],[[223.4,-151],[216,-137],3.1,"mesa"]])
	relief.shapes+=more.shapes
	relief.ways+=more.ways
	GROUND+=more.paths("c4946a")
	# ---- roads
	lengthen("Route 30",[[-262,113],[-236,105]],[[173,-196],[182,-250]])
	lengthen("Screen Road",[],[[-234,-61],[-262,-56]])
	lengthen("Boneyard Road",[],[[232,88],[262,85]])
	lengthen("North Grade",[],[[-16,-250]])
	lengthen("South Road",[],[[-38,250]])
	road("Copper Road",TAR,3.3,[[139,-105],[158,-96],[178,-90],[198,-80],[212,-64],[220,-42],[216,-18],[206,0],[205,30],[206,60],[208,85]])
	road("Pit Ramp",SOIL,2.8,[[178,-90],[172,-104],[178,-114],[188,-119.4],[186.4,-133],[193,-150],[208,-154],[222,-151.6],[216.6,-138],[208,-131]])
	road("Mine Road",TAR,3.,[[220,-42],[238,-40],[262,-41]])
	road("Crater Road",SOIL,3.,[[-12,-146],[10,-138],[30,-128],[60,-126],[92,-130],[118,-140],[148,-128]])
	road("Lake Road",SOIL,3.,[[-206,-62],[-222,-88],[-220,-116],[-206,-136],[-170,-143],[-130,-142],[-96,-146],[-56,-150],[-12,-146]])
	road("Salt Loop",SOIL,4.6,[[-212,-128],[-228,-146],[-222,-164],[-190,-170],[-130,-172],[-92,-168],[-74,-158],[-70,-148]])
	road("Arch Road",SOIL,2.8,[[-206,-62],[-186,-48],[-179,-22],[-182,8],[-196,24],[-222,32],[-236,54],[-228,80],[-220,99]])
	road("Scale Lane",PAVE,3.6,[[-236,105],[-222,119],[-196,121],[-172,108],[-156,74]])
	road("Paradise Lane",SOIL,2.8,[[-222,119],[-226,142],[-210,164],[-176,170],[-136,168],[-100,164],[-66,158],[-40,150]])
	road("Cactus Row",SOIL,2.,[[-222,144],[-190,146],[-150,146],[-118,146],[-88,148],[-66,158]])
	road("Backlot Road",TAR,3.4,[[-39,164],[-6,167],[24,167],[60,162],[104,162],[140,161],[168,158],[186,146],[194,124],[205,104],[208,85]])
	road("Set Row",SOIL,2.,[[24,167],[30,152],[44,143],[70,142],[96,145],[104,162]])
	DISTRICTS[0].poly=[[-300,-300],[300,-300],[300,300],[-300,300]]
	DISTRICTS[1].poly=[[-300,-300],[300,-300],[300,300],[-300,300]]
	# Where a new district begins the first plan has ended, so none covers another.
	DISTRICTS+=[
		{"name":"THE DRY LAKE","tint":"c2ae8c","pattern":BALLAST,"soft":3.,"at":[-150,-158],"poly":[[-262,-104],[-238,-112],[-212,-122],[-176,-134],[-150,-134],[-124,-136],[-98,-134],[-72,-140],[-56,-156],[-66,-200],[-262,-200]]},
		{"name":"CADILLAC ROW","tint":"a07c50","pattern":BALLAST,"at":[-30,-160],"poly":[[-66,-200],[-56,-156],[-70,-138],[-36,-142],[-18,-154],[6,-150],[16,-166],[22,-200]]},
		{"name":"THE CRATER","tint":"6d564c","pattern":BALLAST,"at":[60,-129],"poly":[[22,-200],[16,-166],[6,-150],[12,-130],[34,-115],[60,-121],[84,-114],[104,-127],[130,-143],[130,-200]]},
		{"name":"COPPER PIT","tint":"7a7068","pattern":BALLAST,"at":[172,-104],"poly":[[156,-104],[150,-120],[152,-148],[172,-172],[186,-200],[262,-200],[262,-64],[226,-60],[204,-70],[190,-78],[172,-86],[158,-90]]},
		{"name":"WIND TOWERS","tint":"b0935f","pattern":BALLAST,"at":[212,-20],"poly":[[174,-34],[168,-6],[176,18],[190,22],[262,20],[262,-62],[226,-60],[204,-70],[188,-76],[164,-66]]},
		{"name":"COPPER FORD","tint":"9a5f42","pattern":BALLAST,"at":[205,30],"poly":[[178,2],[262,4],[262,72],[176,72],[174,46],[176,20]]},
		{"name":"RODEO GROUND","tint":"b28d58","pattern":BALLAST,"at":[207,100],"poly":[[178,92],[262,74],[262,200],[184,200],[176,172],[184,146],[180,118]]},
		{"name":"THE BACKLOT","tint":"9b7b58","pattern":BALLAST,"at":[70,162],"poly":[[-20,150],[-4,137],[14,123],[34,119],[58,129],[84,137],[112,141],[142,131],[166,114],[180,118],[184,146],[176,172],[184,200],[-24,200]]},
		{"name":"PARADISE ACRES","tint":"86805a","pattern":BALLAST,"at":[-150,146],"poly":[[-262,132],[-232,130],[-204,132],[-176,126],[-154,108],[-134,107],[-112,113],[-92,129],[-66,135],[-52,151],[-52,200],[-262,200]]},
		{"name":"WEIGH STATION","tint":"86807a","pattern":CONCRETE,"at":[-196,121],"poly":[[-262,78],[-236,80],[-210,90],[-180,80],[-168,66],[-160,98],[-176,126],[-204,132],[-262,132]]},
		{"name":"ARCH PARK","tint":"96674a","pattern":BALLAST,"at":[-180,-20],"poly":[[-262,-62],[-206,-56],[-174,-50],[-166,-38],[-150,-22],[-126,-8],[-118,12],[-138,26],[-158,40],[-170,62],[-206,72],[-262,66]]}]
	GROUND+=[
		# The lake: a pale heart, dark lines of rubber, the camp of the racers.
		{"tint":"dccbac","pattern":BALLAST,"soft":3.,"poly":[[-240,-150],[-226,-178],[-188,-184],[-130,-186],[-88,-180],[-72,-162],[-90,-155],[-136,-154],[-196,-152],[-222,-138]]},
		{"tint":"a98f6c","pattern":BALLAST,"soft":2.,"poly":[[-196,-160],[-150,-161],[-112,-159],[-110,-152],[-150,-150],[-196,-151]]},
		{"tint":"5d4c44","pattern":BALLAST,"soft":2.4,"poly":ringed(CRATER,8.4,12)},
		{"tint":"a88468","pattern":BALLAST,"soft":2.,"poly":ringed(CRATER,21.4,16)},
		{"tint":"a3714c","pattern":BALLAST,"soft":.8,"poly":[[180,-150],[196,-161],[222,-161],[239,-149],[241,-124],[230,-108],[204,-102],[186,-108],[178,-124]]},
		{"tint":"87806f","pattern":BALLAST,"soft":1.4,"poly":[[195,-141],[211,-144.6],[225,-138],[225,-126],[212,-119],[199,-123]]},
		{"tint":"7b6a5c","pattern":CONCRETE,"poly":[[182,-104],[206,-99],[208,-88],[188,-87],[178,-96]]},
		{"tint":"827c6a","pattern":BALLAST,"soft":2.4,"poly":ringed(TIP,15.4,12)},
		{"tint":"8b877c","pattern":CONCRETE,"poly":[[182,-22],[196,-24],[198,-10],[184,-8]]},
		{"tint":"b48a62","pattern":BALLAST,"soft":1.4,"poly":[[196,18],[214,18],[214,46],[196,47]]},
		{"tint":"b08c5e","pattern":BALLAST,"soft":1.2,"poly":oval(ARENA,Vector2(17.6,12.6),20)},
		{"tint":"a5895f","pattern":YARD,"soft":1.6,"poly":[[26,150],[44,146],[98,148],[108,158],[104,176],[60,180],[28,178]]},
		{"tint":"8b877c","pattern":CONCRETE,"poly":[[122,168],[158,166],[160,182],[124,184]]},
		{"tint":"7b7974","pattern":CONCRETE,"soft":0.,"poly":[[-232,109],[-212,102],[-184,96],[-166,96],[-172,114],[-196,128],[-224,126]]},
		{"tint":"b07a52","pattern":BALLAST,"soft":1.2,"poly":[[-236,-22],[-220,-34],[-202,-28],[-196,-14],[-204,1],[-223,5],[-235,-6]]},
		{"tint":"7f7a52","pattern":GRASS,"soft":2.4,"poly":[[-168,-14],[-146,-8],[-136,6],[-146,20],[-166,18]]}]
	for l in lines.slice(-12)+lines.filter(func(v):return v[0] in wider):
		if l[1]>=3.2 and l[0]!="Scale Lane":GROUND.push_front({"tint":"9c7c5a","pattern":BALLAST,"soft":.8,"poly":strip(l[2],l[1]+1.5)})
	# ---- houses by their use
	for v in [[-150,-165,58.],[CRATER.x,CRATER.y,28.],[210,-131,34.],[TIP.x,TIP.y,16.],[ARENA.x,ARENA.y,24.],[-216,-16,26.],[205,30,20.],[-196,112,20.],[68,160,34.],[-120,-6,3.],[-32,-172,12.],[212,-26,3.],[192,-94,12.],[-176,20,3.],[222,-6,8.]]:taken.append([Vector2(v[0],v[1]),v[2]])
	EVACS+=[[126,-172],[-140,8],[142,176]]
	for v in EVACS.slice(-3):taken.append([Vector2(v[0],v[1]),8.])
	SLOTS+=[
		{"take":2,"ids":[2,15,19],"at":row("Lake Road",20.,16.,1,240.)+row("Lake Road",20.,16.,-1,240.)},
		{"take":2,"ids":[6,35,5],"at":row("Crater Road",16.,16.,-1,160.)},
		{"take":3,"ids":[17,18,16,27],"at":row("Copper Road",14.,16.,1,120.)+row("Copper Road",14.,16.,-1,120.)},
		{"take":2,"ids":[18,23],"at":row("Copper Road",90.,16.,-1,130.)+row("Mine Road",10.,16.,1)},
		{"take":2,"ids":[4,5,8],"at":row("Copper Road",176.,16.,1)+row("Backlot Road",236.,16.,-1)},
		{"take":3,"ids":[16,33,8,3],"at":row("Backlot Road",14.,16.,-1,70.)+row("Backlot Road",140.,16.,1,190.)+row("Backlot Road",140.,16.,-1,190.)},
		{"take":5,"ids":[0,0,1,3,22],"at":row("Paradise Lane",30.,17.,1,190.)+row("Paradise Lane",30.,17.,-1,190.)},
		{"take":2,"ids":[9,6,5],"at":row("Scale Lane",16.,16.,-1)+row("Paradise Lane",6.,14.,1,24.)},
		{"take":2,"ids":[27,21,2],"at":row("Arch Road",30.,16.,1)+row("Arch Road",70.,16.,-1)}]
	SHUT=[[-240,106.6],[-240,-59.6],[-14.6,-183],[171,-186],[242,86.6],[-38,185],[242,-40]]
	BLOCKS+=[[-222,-100],[-110,-144],[64,-126],[214,-60],[205,30],[190,136],[120,162],[-120,166],[-182,8],[-196,121]]
	EXTRAS()

# A road of the first plan goes on. Its houses stand by now.
func lengthen(name,before,after):
	for r in ROADS:
		if r[0]!=name:continue
		r[3]=before+r[3]+after
		wider.append(name)
		for l in lines:
			if l[0]==name:l[2]=Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1])))

func road(name,kind,half,points):
	ROADS.append([name,kind,half,points])
	lines.append([name,half,Area.smooth(points.map(func(q):return Vector2(q[0],q[1])))])

static func oval(mid,r,n):
	var out=[]
	for k in n:out.append([mid.x+cos(k*TAU/n)*r.x,mid.y+sin(k*TAU/n)*r.y])
	return out
static func ringed(mid,r,n):return oval(mid,Vector2(r,r),n)

func EXTRAS():
	SITES+=[[-214,-104],[-186,-140],[-120,-143],[-80,-146],[-40,-148],[20,-134],[80,-127],[110,-137],[164,-94],[206,-72],[220,-30],[208,-8],[206,68],[196,116],[176,154],[120,161],[10,167],[-20,166],[-90,162],[-140,168],[-190,168],[-224,140],[-170,146],[-110,146],[-208,121],[-180,113],[-232,66],[-206,28],[-180,-6],[-184,-44],[-226,-90]]
	PLACES+=[[-234,-178],[-180,-180],[-120,-180],[-96,-160],[-52,-176],[-4,-172],[CRATER.x,CRATER.y],[36,-184],[96,-180],[120,-156],[166,-160],[200,-134],[234,-172],[236,-100],[184,-100],[190,-50],[236,-20],[238,-56],[186,4],[232,60],[192,72],[238,106],[ARENA.x,ARENA.y],[230,184],[160,140],[120,148],[80,184],[30,184],[0,150],[-60,176],[-100,182],[-150,184],[-196,180],[-236,164],[-130,128],[-236,118],[-200,100],[-190,58],[-150,30],[-160,4],[-216,-16],[-240,40],[-226,-50],[-236,-94]]
	OPEN+=[[126,-172,7.],[-140,8,7.],[142,176,7.],[-150,-158,4.],[-190,-171,4.],[60,-129,4.],[CRATER.x,CRATER.y,4.],[212,-20,4.],[205,30,8.],[ARENA.x,ARENA.y,13.],[70,162,5.],[-196,121,5.],[-180,-20,4.],[-150,146,4.]]
	FENCES+=[["wire",4.9,[[178,-168],[164,-150],[162,-124]],[[16,6]]],["wire",4.9,[[-190,84],[-206,92]],[]],["wire",4.9,[[184,-60],[194,-48]],[[4,5]]]]
	DRUMS+=[[-168,-154],[-166.4,-155],[-128,-152],[-98,-156],[202,-89.4],[203.4,-90.2],[210,-93],[180,-98],[226,-128],[181,-11],[182.4,-12],[-180,118],[-178.8,116.8],[-226,130],[36,176],[112,141],[150,180],[-170,180],[-118,152],[-84,170],[240,140],[204,174],[-160,-4]]
	LAMPS+=[[-222,-76],[-226,-104],[-196,-144],[-146,-148],[-108,-142],[-70,-156],[-26,-146],[-6,-170],[24,-128],[76,-132],[110,-142],[152,-104],[172,-86],[204,-68],[226,-52],[212,-4],[214,64],[202,78],[228,94],[200,104],[186,132],[178,160],[146,166],[112,157],[84,168],[50,158],[16,172],[-14,162],[-60,152],[-92,168],[-130,162],[-160,174],[-196,172],[-218,154],[-230,130],[-200,126],[-176,116],[-228,102],[-228,66],[-216,38],[-188,20],[-174,-12],[-182,-44],[-204,150],[-164,150],[-134,142],[-100,150]]
	PERIL+=[[-148,-156],[204,-92],[-200,115],[220,-38],[80,158]]
	PROPS+=[
		# Dry lake.
		["tent",-176,-156,10,"c3ae86"],["tent",-160,-155,-8,"4f7a78"],["tent",-134,-156,4,"a5603f"],["tent",-120,-155,12,"c3ae86"],["genset",-168,-151,0],["tyres",-154,-153,0],["tyres",-144,-157,0],["tyres",-126,-152,0],["crates",-170,-158,0],["crates",-140,-152,30],["bags",-184,-160,0],["bags",-116,-161,10],["bench",-150,-159.6,180],["bench",-130,-160,180],["bodies",-146,-154,0],["bodies",-186,-154,30],["bag",-157,-159,0],["papers",-138,-160,0],["cone",-178,-164.6,0],["cone",-160,-165.6,0],["cone",-142,-166,0],["cone",-124,-166.4,0],["cone",-106,-165.6,0],["bin",-164,-160,0],["scrap",-112,-178,0],["scrap",-206,-180,30],["skull",-216,-182,0],["skull",-96,-182,0],["tumble",-160,-181,0],["tumble",-232,-152,0],["windpump",-238,-124,0],["stocktank",-234,-120,0],["hulk",-200,-158,20],["billboard",-212,-108,24,"FASTEST LAKE"],["hoodoo",-240,-108,0,1.1],["boulder",-206,-120,0],["agave",-190,-130,0],
		# Row and crater.
		["bench",-30,-160,180],["bin",-26,-161,0],["cart",-20,-164,0],["agave",-8,-178,0],["tumble",-46,-164,0],["saguaro",4,-160,0,4.2],["saguaro",-60,-182,0,3.8],["billboard",26,-120,-8,"METEOR 1 MI"],["bags",20,-146,60],["bench",46,-131,180],["bin",50,-132,0],["bikes",78,-133,0],["tent",96,-150,40,"7f8a62"],["embers",92,-148,0],["crates",98,-146,0],["bodies",44,-140,0],["bodies",72,-138,30],["saguaro",110,-160,0,4.4],["saguaro",18,-180,0,4.],["boulder",92,-172,0],["boulder",28,-168,0],["boulder",100,-184,0],["agave",84,-184,0],["agave",40,-188,0],["skull",112,-182,0],["tumble",70,-190,0],["jerky",106,-152,0],
		# Mine.
		["genset",182,-92,0],["pipes",206,-98,80],["spool",178,-100,0],["coils",186,-101,0],["scrap",212,-96,0],["pallets",208,-90,0],["cone",174,-100,0],["cone",178.6,-104,0],["barrier",168,-108,60],["barrier",172,-118,70],["boulder",202,-136,0],["boulder",222,-131,30],["boulder",190,-142,0],["boulder",232,-120,0],["boulder",214,-108,0],["scrap",212,-126,30],["crates",200,-127,0],["skull",206,-143,0],["bodies",196,-133,0],["bodies",184,-126,0],["container",164,-140,80,"7a4636"],["container",172,-164,20,"5b6f74"],["tyres",170,-128,0],["truck",176,-146,80],["saguaro",160,-172,0,4.2],["hoodoo",240,-176,0,1.2],["agave",222,-172,0],["billboard",158,-84,-20,"COPPER PAYS"],["tank",240,-94,90],["reeds",236,-104,0,"low"],["scrap",246,-72,0],["genset",220,-66,0],
		# Wind towers.
		["spool",188,-34,0],["cable",196,-30,30],["container",184,-46,8,"6a5a45"],["crates",204,-28,0],["genset",190,-14,0],["cone",208,-34,0],["cone",226,-28,0],["scrap",232,-10,0],["bodies",206,-24,0],["skull",240,-60,0],["agave",182,-2,0],["agave",236,2,0],["saguaro",178,-26,0,4.],["saguaro",242,-30,0,4.4],["tumble",196,-54,0],["reeds",228,-20,0,"low"],["bags",222,-14,20],
		# Ford.
		["barrier",200,6,0],["barrier",210.6,5.4,10],["bags",198,60,0],["billboard",194,64,14,"FORD CLOSED"],["car",212,66,30,"8f5a3c"],["agave",184,10,0],["agave",226,8,0],["agave",222,58,0],["hoodoo",232,8,0,1.1],["hoodoo",186,60,0,1.],["skull",218,2,0],["bodies",210,62,0],["tent",186,68,-12,"a5603f"],["embers",190,66,0],["reeds",220,64,0,"low"],
		# Rodeo.
		["trough",202,162,0],["trough",242,140,90],["bales",206,170,0],["bales",209.6,170.4,10],["bales",240,166,40],["cart",206,112,0],["bikes",196,96,0],["bin",200,108,0],["dumpster",238,94,0],["kennel",238,178,0],["bodies",218,150,0],["bodies",226,156,30],["skull",222,146,0],["hulk",192,178,30],["car",200,184,80,"6b7052"],["tyres",214,178,0],["saguaro",184,104,0,4.],["windpump",186,176,0],["stocktank",190,172,0],["agave",246,90,0],["tumble",230,104,0],["laundry",216,182,0],["billboard",196,88,0,"RODEO SAT"],["bags",226,106,0],
		# Film town.
		["genset",38,184,0],["cable",44,182,30],["crates",50,184,0],["crates",74,183,20],["container",84,184,4,"3f6a78"],["container",26,176,86,"b1833c"],["cart",64,158,20],["cart",90,166,-30],["bodies",58,164,0],["bodies",74,158.6,0],["bodies",82,165,40],["papers",66,166,0],["papers",50,160,0],["trough",52,157,0],["trough",88,157,0],["bench",60,178,180],["bench",66,178,180],["bag",68,176,0],["flood",56,180,200],["flood",80,180,160],["bin",98,176,0],["saguaro",112,174,0,3.8],["agave",16,156,0],["agave",116,146,0],["tumble",76,163,0],["laundry",0,156,0],["bikes",-8,176,0],["dumpster",16,182,0],["windpump",20,144,0],["billboard",-12,158,10,"SILVER STAR FILMS"],["car",112,154,20,"4f6b72"],["tent",124,152,0,"c3ae86"],["tent",160,176,20,"c3ae86"],["skull",150,150,0],["saguaro",166,146,0,4.2],["hoodoo",4,184,0,1.],
		# Paradise Acres.
		["laundry",-196,155,0],["laundry",-166,156,10],["laundry",-126,154,0],["laundry",-96,176,0],["kennel",-184,139,0],["kennel",-146,155,0],["kennel",-108,154,0],["bikes",-176,152,0],["bikes",-116,137,0],["cooler",-160,152,0],["trough",-204,140,0],["bin",-150,142,0],["bin",-186,152,0],["dumpster",-206,152,90],["dumpster",-80,152,20],["bench",-150,152,180],["sandpit",-134,154,0],["bags",-228,136,60],["bodies",-154,149,0],["bodies",-124,150,0],["bodies",-190,142,30],["embers",-140,152,0],["logs",-143,151,40],["cart",-104,150,0],["tyres",-210,178,0],["car",-162,178,80,"5b7378"],["hulk",-120,178,100],["car",-86,180,30,"a08a5c"],["scrap",-232,150,0],["agave",-70,178,0],["agave",-140,178,0],["saguaro",-60,166,0,4.],["saguaro",-240,146,0,4.2],["saguaro",-182,184,0,3.8],["tumble",-128,164,0],["planter",-168,152,0],["planter",-112,142,0],["papers",-172,148,0],
		# Weigh station.
		["cone",-216,112,0],["cone",-212,113,0],["cone",-184,108,0],["barrier",-226,110,20],["barrier",-178,100,0],["bin",-206,104,0],["pallets",-190,129,0],["pallets",-230,124,0],["container",-236,122,80,"8c4a33"],["bodies",-200,117,0],["bodies",-214,120,0],["papers",-194,111,0],["bags",-168,104,70],["booth",-176,108,0],["dumpster",-184,128,0],["saguaro",-164,120,0,4.2],["agave",-238,90,0],["billboard",-226,92,20,"ALL TRUCKS STOP"],["genset",-196,128,0],
		# Arch park.
		["tent",-216,-24,10,"a5603f"],["embers",-212,-22,0],["bench",-208,-7,180],["bench",-214,-6,180],["bags",-220,0,0],["crates",-206,-26,0],["bodies",-210,-14,0],["agave",-230,-18,0],["agave",-204,-18,0],["skull",-226,0,0],["tent",-160,-10,20,"7f8a62"],["tent",-150,4,-30,"bda880"],["tent",-164,12,60,"4f7a78"],["embers",-156,2,0],["logs",-159,4,40],["logs",-153,0,-50],["bench",-168,2,90],["cooler",-154,-6,0],["bin",-172,-8,0],["bikes",-172,14,0],["hoodoo",-236,16,0,1.3],["hoodoo",-246,28,0,1.1],["hoodoo",-226,22,0,1.],["hoodoo",-240,-52,0,1.2],["hoodoo",-222,-50,0,1.],["hoodoo",-206,-46,0,1.1],["hoodoo",-160,-34,0,1.],["saguaro",-172,-30,0,4.4],["saguaro",-150,-16,0,4.],["saguaro",-134,18,0,4.2],["saguaro",-168,36,0,4.4],["saguaro",-214,56,0,4.6],["saguaro",-244,62,0,4.],["saguaro",-196,46,0,3.6],["boulder",-206,16,0],["boulder",-186,34,0],["boulder",-218,46,0],["boulder",-176,50,0],["agave",-204,60,0],["skull",-186,46,0],["billboard",-192,-54,30,"RED ARCH"],["car",-170,-22,10,"a08a5c"],["stocktank",-244,80,0],["windpump",-240,84,0],["tumble",-208,78,0]]
	EITHER+=[
		[[["container",-96,-152,10,"5b6f74"]],[["hulk",-96,-152,20],["bodies",-92,-154,0]]],
		[[["tent",-176,28,20,"a5603f"],["embers",-172,31,0]],[["hoodoo",-175,29,0,1.1]]],
		[[["truck",150,150,100]],[["container",150,152,90,"6a5a45"],["pallets",154,154,0]]],
		[[["bodies",232,62,0],["bag",228,62,20]],[["tent",232,62,0,"bda880"]]]]
	var lone=[["agave"],["reeds","low"],["boulder"],["tumble"]]
	FILL+=[
		[CALM,CALM,CALM,["tumble"],["skull"],["reeds","low"]],
		[CALM,["agave"],["reeds","low"],["tumble"],["skull"]],
		[CALM,["boulder"],["agave"],["reeds","low"],["boulder"]],
		[CALM,["boulder"],["scrap"],["coils"],["reeds","low"],["pipes"]],
		[CALM,CALM,["reeds","low"],["agave"],["cable"],["tumble"]],
		[CALM,["agave"],["boulder"],["reeds","low"],["hoodoo",.7]],
		[CALM,CALM,["bales"],["reeds","low"],["tumble"],["tyres"]],
		[CALM,["crates"],["reeds","low"],["agave"],["pallets"],["tumble"]],
		[CALM,["planter"],["bag"],["reeds","low"],["tyres"],["bench"]],
		[CALM,CALM,["cone"],["pallets"],["papers"],["reeds","low"]],
		[CALM]+lone+[["hoodoo",.7],["agave"]]]
	# The dead of the first plan came over its rim, which is open ground now.
	HOLES+=ENTRIES
	ENTRIES=[[-244,108],[-240,48],[-243,18],[-237,-14],[-245,-46],[-239,-74],[-245,-104],[-237,-136],[-240,-166],[-204,-187],[-170,-183],[-138,-189],[-106,-183],[-74,-188],[-18,-182],[20,-187],[54,-189],[88,-185],[140,-181],[174,-185],[202,-183],[238,-162],[245,-136],[237,-106],[245,-80],[239,-50],[245,-24],[240,6],[240,54],[239,74],[244,98],[237,126],[242,152],[230,174],[206,183],[176,179],[146,187],[110,183],[78,189],[44,183],[12,188],[-36,184],[-70,181],[-104,187],[-138,181],[-172,187],[-202,179],[-226,167],[-240,150]]
	for j in 15:
		for i in 19:
			var p=Vector2(-243+i*27+13*(j%2)+4*sin(i*2.1+j),-189+j*27+4*cos(i+j*1.7))
			if Geometry2D.is_point_in_polygon(p,land()) and not Geometry2D.is_point_in_polygon(p,old) and not relief.sloped(p) and p.distance_to(ARENA)>22.:HOLES.append([p.x,p.y])

const CALM=["reeds","calm"]

# ---- high and low ground ---------------------------------------------------
func shapes():return [LAND,BRIDGE,WASH]

# Of the canyon only what the first plan had is drawn by it, the rest goes on east.
func gulf():return PackedVector2Array([Vector2(300,18),Vector2(250,16),Vector2(226,18),Vector2(214,12),Vector2(196,13),Vector2(186,19)])+ravine()+PackedVector2Array([Vector2(194,49),Vector2(214,50),Vector2(228,44),Vector2(250,48),Vector2(300,46)])

func in_wash(p):return p.x>194.5 and p.x<215.5 and p.y>7. and p.y<56.
# The road goes down on both sides. Its bed is as deep as a knee in water.
static func ford(p):return -DIP*smoothstep(9.,19.,p.y)*(1.-smoothstep(43.,53.,p.y))
func height(p):
	if in_wash(p) and Geometry2D.is_point_in_polygon(p,bed()):return ford(p)
	return relief.height(p)
var wash
func bed():
	if wash==null:wash=PackedVector2Array(WASH.map(func(q):return Vector2(q[0],q[1])))
	return wash
func depth(p):
	if p.x<112.6 or p.y<6. or p.y>82.:return relief.height(p)
	if in_wash(p) and Geometry2D.is_point_in_polygon(p,bed()):return ford(p)
	if not Geometry2D.is_point_in_polygon(p,mouth):return relief.height(p)
	var far=INF
	for i in range(1,mouth.size()-2):far=minf(far,Geometry2D.get_closest_point_to_segment(p,mouth[i],mouth[i+1]).distance_to(p))
	var out=-DEEP*smoothstep(.2,3.4,far)-.3*sin(p.x*.31+p.y*.2)*smoothstep(3.,5.,far)
	if p.x>189. and p.x<221.:
		var side=INF
		for e in [[0,3],[1,2]]:side=minf(side,Geometry2D.get_closest_point_to_segment(p,bed()[e[0]],bed()[e[1]]).distance_to(p))
		out=lerpf(maxf(ford(p),out),out,smoothstep(.4,4.,side))
	return out

func calm(p):return super(p) or p.distance_to(ARENA)<21. or p.y<-151. and p.x<-76. and p.x>-240. or p.distance_to(CRATER)<28. or in_wash(p) or p.distance_to(Vector2(68,161))<16.
func furnish(b):
	super(b)
	Grand.build(b,self)

# Small scenes on whatever is still bare between the new districts, by the kind
# of place. They are drawn in area_yards_sets.gd.
const Scenes=preload("res://old/area_yards.gd")
const SCENES={
	"THE DESERT":["carcass","trail","camp","herd","digout","shrine","survey","hearth","watercart"],
	"THE DRY LAKE":["ruts","tarp","skids","trail","carcass","survey"],
	"CADILLAC ROW":["camp","trail","hearth","shrine","carcass","tarp"],
	"THE CRATER":["survey","sensors","camp","digout","carcass","trail"],
	"COPPER PIT":["orecart","drums","compressor","weld","pipes","reels","ruts","spill","skip"],
	"WIND TOWERS":["reels","herd","survey","weld","carcass","trail","compressor"],
	"COPPER FORD":["camp","carcass","watercart","digout","shrine","trail"],
	"RODEO GROUND":["herd","haycart","grill","luggage","trail","goal","beds"],
	"THE BACKLOT":["moving","longtable","reels","snacks","luggage","tarp","wheelpark"],
	"PARADISE ACRES":["grill","pool","swings","trampoline","beds","coop","moving","washpoint","shrine"],
	"WEIGH STATION":["luggage","queue","triage","burnbin","roadworks","skids","dragged"],
	"ARCH PARK":["camp","hearth","carcass","trail","survey","shrine","herd"]}
func late(b):
	var dice=RandomNumberGenerator.new()
	dice.seed=hash([b.arena.layout_seed,"mesa scenes"])
	var stood=[]
	var units=[]
	var mouths=b.area.mouths()
	var at=[]
	for j in 24:
		for i in 30:
			var p=Vector2(-246+i*17.+8.5*(j%2),-190+j*16.6)+Vector2(dice.randf_range(-3.,3.),dice.randf_range(-3.,3.))
			if b.area.inside(p) and not Geometry2D.is_point_in_polygon(p,old) and p.distance_to(ARENA)>22. and not in_wash(p):at.append(p)
	b.shuffle(at)
	for p in at:
		var list=SCENES.get(b.area.district(p).name)
		if list:Scenes.set_up(b,list,p,3.2,dice,stood,units,mouths)
	if units:
		var node=preload("res://old/area_yards_react.gd").new()
		node.arena=b.arena
		node.units=units
		b.arena.add_child(node)
