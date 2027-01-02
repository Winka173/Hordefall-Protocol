extends "res://old/area_dawn.gd"
# Dawn Field at full size, 500 by 390 metres. Everything of the first plan stays
# where it was. Around it lie eight more districts: the jammed highway on its
# bank and the radar hill in the north, the sunken arsenal and the solar field
# in the west, the tents and the cargo yard in the south, the boneyard and the
# family quarters in the east. The runway now runs through all of it, so one can
# drive from fence to fence.
const Grand=preload("res://old/area_dawn_grand_parts.gd")
const WIDE=[[-250,-44],[-247,-70],[-252,-100],[-244,-138],[-232,-168],[-206,-186],[-172,-190],[-150,-188],[-138,-195],[-118,-193],[-104,-188],[-70,-186],[-20,-188],[26,-186],[66,-187],[90,-188],[98,-194],[120,-193],[128,-182],[160,-178],[190,-174],[218,-168],[238,-150],[250,-126],[246,-100],[236,-82],[246,-62],[250,-40],[248,-14],[240,6],[248,30],[244,56],[250,76],[250,104],[240,130],[244,156],[228,176],[200,186],[160,184],[120,190],[80,187],[40,190],[0,187],[-34,190],[-64,187],[-74,194],[-96,194],[-106,183],[-140,184],[-176,176],[-206,166],[-232,144],[-240,116],[-236,98],[-250,92],[-250,66],[-238,56],[-248,30],[-244,4],[-250,-10]]
# Machines that still run: [x, y, degrees, kind]. See driving.gd.
const RIDES=[[-68,98,20,"pickup"],[-24,31,104,"jeep"],[-222,58,190,"quad"],[104,-30,284,"mrap"],[176,82,100,"ram"],[-40,160,96,"pickup"],[168,-84,190,"jeep"],[-120,-176,60,"quad"]]
const HALL=Rect2(152,96,48,24)
const FLOOR=1.1
const POOL=Vector2(200,-118)
const HILL=Vector2(-196,-132)
const BANK=3.2
const DEEP=2.2
var old=PackedVector2Array()   # the first field, less its star points
const ARM=-225.

# Middle of the highway, and of the cutting the west road runs through.
static func crown(x):return -167.-21.*pow(maxf(0.,-70.-x)/58.,2.)
static func cut(x):return -26.+(x+262.)*.137

func grow():
	LAND=WIDE.duplicate(true)
	LAST=[214,-40.4,284.6]
	DISTRICTS[0].poly=[[-300,-300],[300,-300],[300,300],[-300,300]]
	# Both ends of the runway, then the old roads as far as the new fence.
	var strip=[[-236,76.9],[-180,62.2],[-125,47.9],[-90,38.8],[-60,30.9],[-30,23.1],[0,15.3],[30,7.5],[60,-.3],[90,-8.2],[119,-15.7],[180,-31.6],[236,-46.2]]
	ROADS[0][3]=strip
	ROADS[16][3]=[strip[0],strip[2],strip[4],strip[6],strip[8],strip[10],strip[12]]
	ROADS[2][3]=[[122,-240],[112,-206]]+ROADS[2][3]
	ROADS[5][3]=[[-92,240],[-86,205]]+ROADS[5][3]
	ROADS[8][3]=[[-262,-26],[-244,-23.5],[-225,-20.9],[-200,-17.5]]+ROADS[8][3].slice(1)
	ROADS[9][3]=[[262,96],[230,88],[200,80]]+ROADS[9][3]
	var top=[[-150,-250],[-142,-214]]
	for x in [-128.,-116.,-104.,-92.,-80.,-60.,-20.,26.,60.,80.]:top.append([x,crown(x)])
	ROADS+=[
		["Exodus Highway",TAR,5.,top+[[97,-162]]],
		["Arrivals Ramp",TAR,3.,[[-66,-167],[-66,-152],[-64,-134],[-58,-116]]],
		["Arsenal Road",TAR,3.,[[-222,73],[-226,50],[-227,20],[-225,0],[-225,-21]]],
		["Radar Road",TAR,2.8,[[-225,-21],[-225,-46],[-228,-66],[-214,-88],[-184,-92],[-162,-112],[-166,-144],[-190,-160],[-214,-150],[-218,-132],[-206,-122]]],
		["Service Road",TAR,3.,[[-162,-114],[-138,-110],[-112,-97],[-91,-81]]],
		["Pad Lane",PAVE,2.6,[[-116,-180],[-128,-166],[-138,-150],[-141,-130],[-138,-110]]],
		["South Road",TAR,3.4,[[203,81],[216,112],[208,144],[180,164],[140,171],[90,167],[40,165],[-10,167],[-44,168],[-76,162]]],
		["Solar Road",TAR,3.,[[-76,164],[-120,161],[-168,152],[-208,128],[-224,100],[-222,73]]],
		["East Road",TAR,3.4,[[96,-156],[120,-154],[146,-150],[166,-138],[176,-116],[177,-92],[172,-64],[168,-30],[165,0],[163,30],[166,52],[172,72]]],
		["Pool Drive",TAR,3.,[[167,-138],[190,-150],[216,-144],[229,-120],[221,-97],[198,-87],[177,-92]]],
		["Dock Lane",PAVE,3.,[[213,133],[180,133],[148,130],[121,108]]],
		["Boneyard Alley",SOIL,1.8,[[164,30],[186,30],[214,28],[240,30]]],
		["Queue Path",SOIL,2.,[[10,166],[10,150],[6,128],[0,104]]],
		["Battery Track",SOIL,2.,[[-131,46],[-150,62],[-168,84],[-176,112],[-168,152]]]]
	DISTRICTS+=[
		{"name":"THE LAST JAM","tint":"7a7346","pattern":GRASS,"at":[-20,-167],"poly":[[-150,-200],[104,-200],[94,-156],[60,-152],[20,-151],[-20,-150],[-56,-150],[-104,-158],[-124,-170]]},
		{"name":"RADAR HILL","tint":"77774a","pattern":GRASS,"at":[-186,-122],"poly":[[-262,-70],[-232,-56],[-200,-66],[-170,-80],[-150,-104],[-150,-130],[-152,-160],[-160,-200],[-262,-200]]},
		{"name":"THE ARSENAL","tint":"6f7345","pattern":GRASS,"at":[-214,-19.4],"poly":[[-262,-56],[-232,-56],[-200,-62],[-172,-50],[-164,-20],[-168,10],[-190,40],[-262,44]]},
		{"name":"SOLAR FIELD","tint":"87805c","pattern":BALLAST,"at":[-212,126],"poly":[[-262,92],[-228,90],[-196,84],[-166,96],[-150,130],[-160,200],[-262,200]]},
		{"name":"TENT CITY","tint":"857757","pattern":BALLAST,"at":[10,166],"poly":[[-66,136],[-44,128],[-24,130],[14,122],[24,140],[64,148],[108,146],[122,150],[122,200],[-70,200]]},
		{"name":"CARGO CITY","tint":"86837a","pattern":CONCRETE,"soft":0.,"at":[206,146],"poly":[[140,88],[160,84],[204,92],[234,98],[262,104],[262,200],[150,200],[140,178],[138,140],[136,122]]},
		{"name":"BONEYARD","tint":"968762","pattern":BALLAST,"at":[176,30],"poly":[[148,-10],[180,-18],[262,-30],[262,74],[232,76],[204,66],[176,60],[156,54],[146,30]]},
		{"name":"FAMILY QUARTERS","tint":"66703f","pattern":GRASS,"at":[190,-150],"poly":[[132,-200],[262,-200],[262,-70],[216,-76],[176,-78],[156,-90],[140,-110],[134,-150]]}]
	GROUND+=[
		{"tint":"918b7e","pattern":CONCRETE,"poly":[[180,-74],[216,-76],[218,-50],[182,-44]]},
		{"tint":"8b867a","pattern":CONCRETE,"poly":[[-152,-162],[-126,-164],[-122,-136],[-152,-134]]},
		{"tint":"7d7a72","pattern":CONCRETE,"poly":[[-262,-33],[-174,-21],[-174,-7],[-262,-19]]},
		{"tint":"7d7a72","pattern":CONCRETE,"poly":[[-229.4,-46],[-220.6,-46],[-220.6,2],[-229.4,2]]},
		{"tint":"837d70","pattern":CONCRETE,"poly":ringed(HILL,17.,14)},
		{"tint":"8f8b80","pattern":YARD,"poly":[[152,96],[200,96],[200,120],[152,120]]},
		{"tint":"6e6d73","pattern":YARD,"soft":0.,"poly":[[146,120],[206,120],[210,136],[182,138],[148,135]]},
		{"tint":"777066","pattern":STEEL,"soft":0.,"poly":[[216,140],[240,138],[242,156],[228,172],[214,164]]},
		{"tint":"8a8478","pattern":CONCRETE,"poly":[[178,-2],[190,-4],[190,24],[178,24]]},
		{"tint":"8a8478","pattern":CONCRETE,"poly":[[200,-6],[212,-8],[212,22],[200,22]]},
		{"tint":"8a8478","pattern":CONCRETE,"poly":[[222,-10],[234,-12],[234,22],[222,22]]},
		{"tint":"93907f","pattern":SLAB,"poly":[[184,-130],[216,-130],[216,-106],[184,-106]]},
		{"tint":"7fa3a5","pattern":SLAB,"poly":[[187,-123],[212.6,-123],[212.6,-113],[187,-113]]},
		{"tint":"7f6549","pattern":BALLAST,"soft":1.6,"poly":[[-4,133],[24,133],[24,156],[-4,156]]},
		{"tint":"6d6a48","pattern":GRASS,"soft":1.4,"poly":[[146,-140],[164,-128],[168,-110],[150,-112],[142,-126]]},
		{"tint":"4f4a42","pattern":BALLAST,"soft":2.,"poly":[[-186,104],[-168,102],[-164,116],[-178,122],[-190,116]]}]
	# What stood where the runway goes on now.
	OAKS=OAKS.filter(func(v):return v!=[-128,58])+[[-236,-60],[-214,-70],[-160,-70],[-150,-92],[-122,-124],[-108,-140],[-182,30],[-196,48],[-172,46],[-154,72],[-146,96],[-140,124],[-114,140],[-150,166],[-92,176],[-60,178],[140,-168],[176,-164],[204,-162],[232,-138],[238,-108],[206,-140],[184,-134],[152,-126],[148,-104],[158,-52],[150,-46],[140,20],[142,76],[-30,180],[128,164],[-20,-154],[36,-154],[78,-150],[-40,-156],[112,-172],[-238,30],[-206,14],[-190,-46]]
	PARTY=PARTY.filter(func(v):return not (v[1]==-122 and v[2]==50))+[
		["stand",-196,-116,0],["kit",-178,-138,70],["rest",-186,-146,20],["repair",-236,-36,90],["kit",-196,-44,10],["stand",-168,-32,-70],["stand",-206,2,0],["search",-168,-4,0],["kit",-232,14,30],
		["repair",-190,100,20],["kit",-198,150,0],["rest",-92,170,0],["triage",30,178,0],["triage",58,152,180],["wash",-20,178,0],["queue",20,160,0],["queue",0,160,20],["rest",74,176,0],["kit",-46,150,0],["search",-60,173,90],["queue",86,156,-6],
		["kit",150,142,0],["repair",192,140,0],["stand",224,122,80],["search",194,89,0],["kit",228,136,30],["repair",152,12,90],["kit",192,42,0],["repair",216,8,20],["stand",236,-22,60],["kit",150,46,0],
		["rest",184,-126,90],["rest",214,-112,-90],["kit",196,-164,0],["wash",212,-124,20],["queue",160,-150,30],["search",116,-160,0],["triage",206,-60,0],["kit",208,-70,30],["stand",180,-49,40],["stand",-126,-150,-60],["kit",-146,-140,0],["triage",-130,-140,20],["search",-120,-118,0],["rest",-40,-152,0],["repair",56,-154,10]]
	SHUT=[[112,-196],[-90,196],[-252,-24.6],[-137,-198],[252,93.4]]
	BLOCKS+=[[-40,-167],[40,-167],[-227,30],[-214,-88],[-164,-130],[-120,161],[-206,130],[100,168],[-20,167],[176,164],[212,130],[165,-4],[174,-76],[150,-149],[222,-134],[208,-90],[-138,-150],[168,132]]
	SITES+=[[-92,-170],[-10,-160],[54,-161],[-60,-136],[-230,-60],[-196,-90],[-166,-128],[-204,-157],[-128,-107],[-140,-138],[-222,34],[-230,4],[-180,-10],[-214,112],[-188,142],[-140,156],[-100,163],[-30,164],[26,161],[70,162],[118,170],[158,168],[212,122],[206,150],[160,132],[216,84],[170,56],[162,16],[168,-46],[180,-100],[172,-122],[134,-150],[202,-148],[226,-128],[212,-92],[190,30],[226,29]]
	PLACES+=[[-206,-146],[-182,-116],[-238,-90],[-240,-8],[-186,-36],[-200,20],[-234,122],[-180,130],[-206,160],[-130,176],[-100,130],[-52,180],[-34,146],[50,180],[92,178],[132,152],[166,176],[230,164],[238,116],[190,108],[162,104],[236,50],[196,56],[150,26],[232,0],[226,-70],[150,-84],[236,-128],[160,-160],[208,-160],[202,-118],[136,-120],[120,-176],[60,-176],[0,-178],[-90,-184],[-112,-150],[-146,-178],[-150,-40],[-172,48]]
	SLOTS+=[
		{"take":7,"ids":[0,1,8,0,5,1,8],"at":[[190,-162.5,0,0],[213,-157,0,0],[176,-156,20,0],[240,-120,-90,0],[163,-116,90,0],[164.6,-98,90,0],[205,-134,180,0],[232,-98,-60,0],[196,-97,0,0],[213,-104.5,0,0]]},
		{"take":5,"ids":[2,35,18,27,21],"at":[[-128,-122,0,0],[-150,-98,180,0],[-212,46,90,0],[-146,143,0,0],[-104,147,0,0],[-160,140,150,0],[-98,177,180,0]]},
		{"take":3,"ids":[2,16,33],"at":[[236,75,0,0],[222,72,0,0],[150,154,0,0],[122,157.6,0,0]]},
		{"take":2,"ids":[6,9],"at":[[119,-166.5,0,0],[134,-138,180,0],[148,-162,0,0]]}]
	HALLS+=[[176,108,0,24,12]]
	EVACS+=[[190,-62],[-138,-148]]
	OPEN+=[[190,-62,7.],[-138,-148,7.],[10,144,8.5],[176,108,12.],[186,20,3.],[-212,126,3.],[206,146,4.],[-186,-122,5.],[-20,-167,4.]]
	STACKS+=[[222,178,2,1,-20],[228,152,1,6,96],[170,150,4,4,0],[204,170,3,2,-14],[148,146,1,2,90]]
	FENCES+=[["wire",4.9,[[-248,62],[-232,48]],[]],["wire",4.9,[[140,60],[142,86]],[[10,5]]],["hesco",4.4,[[-168,-46],[-160,-30]],[]],["wire",4.9,[[150,-20],[150,6]],[[10,5]]],["wire",4.9,[[-160,96],[-150,128]],[[14,6]]]]
	BOUNDS+=[
		["mesh",[[-180,88],[-206,92],[-216,104]],[[-190,90]]],["mesh",[[-164,104],[-154,132],[-160,146]],[[-160,118]]],
		["rail",[[187,-130],[216,-130],[216,-124]],[[204,-130]]],["rail",[[184,-106],[210,-106]],[[196,-106]]],
		["jersey",[[182,-76],[214,-78]],[[198,-77]]],["jersey",[[-152,-160],[-152,-136]],[[-152,-148]]],
		["tape",[[-14,134],[-14,156]],[[-14,146]]],["tape",[[34,136],[34,158]],[[34,148]]],
		["mesh",[[148,60],[176,62]],[[160,61]]],["palisade",[[140,142],[142,162]],[[141,152]]],["mesh",[[100,-150],[112,-128],[136,-128]],[[122,-128]]]]
	DRUMS+=[[-236,-19],[-210,-13],[-190,-22],[-188,-11],[-60,-170],[-30,-162],[14,-171],[50,-163],[172,14],[194,8],[216,40],[238,24],[156,112],[168,100],[190,116],[196,104],[218,150],[186,152],[-186,110],[-172,120],[60,142],[100,160],[180,-140],[-180,-140],[-210,-126],[152,-46],[-160,-150]]
	LAMPS+=[[-96,-176],[-72,-162],[-40,-161],[-4,-173],[30,-161],[62,-173],[88,-160],[-62,-140],[-230,-10],[-220,20],[-230,54],[-220,-46],[-222,-76],[-190,-88],[-158,-118],[-174,-154],[-212,-146],[-126,-104],[-134,-160],[-142,-120],[210,96],[214,130],[190,162],[150,174],[110,164],[64,170],[16,162],[-30,172],[-64,160],[-110,166],[-156,150],[-200,138],[-228,104],[118,-150],[148,-146],[172,-128],[172,-100],[176,-70],[162,-20],[170,14],[160,44],[176,-144],[204,-152],[226,-132],[226,-106],[206,-84],[194,137],[160,128],[134,120],[200,76],[240,96]]
	GLOWS=GLOWS.filter(func(v):return v[0]!=108)+[[214,-42,.2,2.2,"8a6a3c"],[-30,-168,3.5,2.6,"ff6a1e"],[-27,-165,3.5,1.6,"ff7a2a"],[-176,111,.3,2.4,"ff6a1e"],[-171,108,.3,1.5,"ff8a3a"],[10,144,.3,2.8,"ff9a3e"],[-228,-28,-1.6,2.,"ffb04a"],[-206,-24,-1.6,1.8,"ffb04a"],[164,108,1.4,3.,"8a6a3c"],[188,108,1.4,3.,"6a5636"],[48,178,.3,1.8,"ff9a3e"],[-36,150,.3,1.8,"ff9a3e"],[228,-14,.3,1.6,"ff7a2a"],[200,-130,.3,1.6,"8a6a3c"]]
	PROPS+=[
		["mast",-184,-128,0,9.],["mast",-206,-118,0,9.],["genset",-192,-120,0],["cable",-190,-128,30],["crates",-208,-128,0],["boulder",-168,-160,0],["boulder",-226,-112,0],["boulder",-186,-172,0],["logs",-236,-112,30],["flood",-190,-146,200],
		["container",-190,-40,10,"5b6f74"],["shells",-214,-36,0],["pallets",-198,-6,0],["shells",-236,-2,0],["crates",-190,0,0],["truck",-206,22,84],["cable",-218,40,0],["genset",-200,-50,0],["trap",-170,-22,80],
		["genset",-222,118,90],["cable",-196,122,0],["spool",-230,132,0],["container",-200,160,20,"6a5a45"],["scrap",-184,124,0],["pallets",-160,160,0],
		["trough",-8,176,0],["trough",44,142,0],["genset",20,174,0],["bin",36,160,0],["bin",-26,158,0],["flood",-12,158,180],["flood",64,158,0],["bodies",96,182,0],["bodies",99.6,182,0],["bodies",96,186,0],["dumpster",110,176,0],["bikes",-50,176,0],["booth",18,158,0],["laundry",-30,152,10],["laundry",52,174,0],["laundry",80,150,20],
		["pallets",150,126,0],["cart",160,125,0],["cart",187,126,10],["spool",212,156,0],["container",238,146,90,"8c4a33"],["genset",146,112,90],["scrap",156,164,0],["coils",186,176,0],["tyres",146,104,0],
		["scrap",178,44,0],["tyres",200,40,0],["scrap",210,54,0],["coils",226,48,0],["cable",240,16,0],["container",156,-4,86,"7a4636"],["genset",194,2,0],["pipes",150,36,80],["tyres",240,58,0],
		["bikes",186,-112,0],["bench",190,-104,0],["bin",216,-120,0],["laundry",222,-160,0],["laundry",243,-112,90],["sandpit",208,-166,0],["bench",182,-108,90],["fountain",154,-124,0],["dumpster",234,-104,30],["bags",172,-146,40],["planter",198,-142,0],["planter",186,-140,0],
		["fleet",124,-162,86,0],["barrier",106,-160,0],["tent",110,-168,10,"7f8a62"],["tent",128,-168,-8,"7f8a62"],["bodies",140,-158,0],["booth",92,-172,0],["hesco",-120,-170,60,4],["barrier",-136,-190,60]]
	EITHER+=[
		[[["container",-226,12,4,"4f6a50"]],[["berm",-214,8,10]]],
		[[["fleet",132,158,90,1]],[["container",134,158,86,"b1833c"],["pallets",140,162,0]]],
		[[["bodies",196,-106,0],["bag",192,-107,20]],[["tent",194,-105,0,"bda880"]]],
		[[["berm",-160,-168,30]],[["wire",-160,-168,30],["shells",-164,-170,0]]]]
	FILL+=[
		[CALM,CALM,CALM,["reeds","low"],["reeds","low"],["bag"]],
		[CALM,CALM,["reeds","low"],["reeds","low"],["boulder"],["reeds","low"]],
		[CALM,CALM,CALM,["reeds","low"],["shells"],["barrier"]],
		[CALM,CALM,CALM,["reeds","low"],["cable"],["pallets"]],
		[CALM,CALM,CALM,["bag"],["papers"],["bench"],["crates"]],
		[CALM,CALM,CALM,["pallets"],["crates"],["barrier"],["cart"]],
		[CALM,CALM,CALM,["scrap"],["tyres"],["reeds","low"],["coils"]],
		[CALM,CALM,["reeds","low"],["bench"],["planter"],["bikes"]]]
	# The dead of the first plan came over its fence, which is open ground now.
	HOLES+=ENTRIES
	ENTRIES=[[109,-194],[-90,194],[-250,-24],[-140,-194],[250,92.6],[-250,80],[248,-52],[-248,-90],[-236,-160],[-186,-188],[-86,-187],[-40,-187],[6,-187],[50,-186],[142,-180],[176,-176],[206,-170],[246,-134],[241,-92],[244,-4],[246,44],[245,116],[237,166],[212,182],[176,185],[132,188],[60,188],[20,188],[-16,188],[-124,183],[-160,180],[-194,170],[-236,128],[-243,40],[-246,10],[-248,-58]]
	old=PackedVector2Array([[-166,-20],[-169,-52],[-158,-76],[-94,-106],[-80,-128],[-62,-141],[90,-155],[126,-147],[153,-68],[147,-12],[139,100],[131,128],[108,144],[64,147],[-64,132],[-118,112],[-142,52],[-167,20]].map(func(q):return Vector2(q[0],q[1])))
	var land=PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1])))
	for j in 15:
		for i in 19:
			var p=Vector2(-243+i*27+13*(j%2)+4*sin(i*2.1+j),-189+j*27+4*cos(i+j*1.7))
			if Geometry2D.is_point_in_polygon(p,land) and not Geometry2D.is_point_in_polygon(p,old) and not HALL.grow(3.).has_point(p) and absf(p.y+20.)>14.:HOLES.append([p.x,p.y])

static func ringed(mid,r,n):
	var out=[]
	for k in n:out.append([mid.x+cos(k*TAU/n)*r,mid.y+sin(k*TAU/n)*r])
	return out

# ---- high and low ground ---------------------------------------------------
func height(p):
	if p.x<-150.:
		if p.y<-82.:return 5.*(1.-smoothstep(16.,44.,p.distance_to(HILL)))
		if p.y>-52. and p.y<8.:return -DEEP*sunk(p)
		return 0.
	if p.y<-140. and p.x<90.:return BANK*bank(p)
	if p.x>140.:
		if p.y>88. and p.y<130.:return FLOOR*dock(p)
		if absf(p.x-POOL.x)<15. and absf(p.y-POOL.y)<7.:return -basin(p-POOL)
		return 0.
	return super(p)

# The highway leaves the ground in the west and comes down again in the east. A
# slip road falls towards the terminal, the grass sides can be climbed anywhere.
static func bank(p):
	if p.x<-128.:return 0.
	var bend=42.*maxf(0.,-70.-p.x)/3364.
	var d=absf(p.y-crown(p.x))/sqrt(1.+bend*bend)
	var out=1.-smoothstep(6.5,12.,d)
	if p.y>-167. and absf(p.x+66.)<8.:out=maxf(out,(1.-smoothstep(4.,7.6,absf(p.x+66.)))*(1.-smoothstep(-161.,-145.,p.y)))
	return out*smoothstep(-128.,-102.,p.x)*(1.-smoothstep(62.,88.,p.x))

# Stairs out of the cutting: [x, side].
const STEPS=[[-204.,-1],[-196.,1],[-240.,1]]
static func sunk(p):
	var d=p.y-cut(p.x)
	var long=smoothstep(-249.,-237.,p.x)*(1.-smoothstep(-188.,-170.,p.x))
	var out=long*(1.-smoothstep(6.8,7.6,absf(d)))
	if absf(p.x-ARM)<5.4:
		var far=(d-7.)/17. if d>0. else (-7.-d)/15.
		out=maxf(out,(1.-smoothstep(4.2,5.,absf(p.x-ARM)))*(1.-smoothstep(0.,1.,far)))
	for v in STEPS:
		var e=d*v[1]-6.8
		if absf(p.x-v[0])<1.8 and e>=0. and e<5.2:out=maxf(out,long*(1.-e/5.2))
	return out

static func dock(p):
	var q=(p-HALL.get_center()).abs()-HALL.size*.5
	var m=maxf(q.x,q.y)
	if m<0.:return 1.
	if m>6.5:return 0.
	var out=1.-smoothstep(0.,.5,m)
	if q.x>0. and absf(p.y-108.)<3.2:out=maxf(out,1.-q.x/6.5)
	if q.y>0. and absf(absf(p.x-176.)-15.)<2.6:out=maxf(out,1.-q.y/5.)
	return maxf(out,0.)

# An empty swimming pool, shallow in the west. A rubble slope leads out of the
# deep end where a shell broke the rim.
static func basin(q):
	if q.x<-8.:return .5*smoothstep(-13.,-8.,q.x)*(1.-smoothstep(4.6,5.2,absf(q.y)))
	var deep=lerpf(.5,1.6,smoothstep(-8.,6.,q.x))
	var side=1.-smoothstep(4.6,5.2,absf(q.y))
	var end=1.-smoothstep(9.,9.6,q.x)
	if absf(q.y-1.)<2.4:end=maxf(end,1.-smoothstep(8.,14.,q.x))
	return deep*side*end

func calm(p):return height(p)!=0. or HALL.grow(6.).has_point(p) or p.distance_to(Vector2(10,144))<17. or p.distance_to(POOL)<17. or p.x<-168. and p.y>94. and p.y<152.

func furnish(b):
	super(b)
	Grand.build(b,self)

# Small scenes on whatever is still bare between the new districts, by the kind
# of place. They are drawn in area_yards_sets.gd.
const Yards=preload("res://old/area_yards.gd")
const SCENES={
	"LANDING ZONE":["ruts","trail","tarp","digout","drums","landing","watercart","casings"],
	"LAST TRANSPORT":["trail","carcass","dragged","tentdown","drums","ash"],"MISSILE STANDS":["kitrow","ammo","ruts","digout"],"TERMINAL":["luggage","queue","skids"],"GARRISON":["kitchen","kitrow","latrine","skids"],
	"THE LAST JAM":["luggage","trail","moving","dragged","watercart","shrine","tentdown","barricade"],
	"RADAR HILL":["sensors","survey","camp","trunk","carcass","digout","ammo","trail"],
	"THE ARSENAL":["ammo","kitrow","drums","latrine","casings","weld","nest","ruts"],
	"SOLAR FIELD":["reels","herd","hives","weld","survey","trail","carcass"],
	"TENT CITY":["kitchen","washpoint","burnbin","longtable","queue","triage","hearth","luggage","latrine","shrine"],
	"CARGO CITY":["reels","skip","pipes","fishboxes","skids","spill","roadworks","compressor"],
	"BONEYARD":["weld","compressor","drums","reels","skip","spill","ruts"],
	"FAMILY QUARTERS":["swings","grill","moving","beds","coop","shrine","digout","goal","trampoline"]}
func late(b):
	var dice=RandomNumberGenerator.new()
	dice.seed=hash([b.arena.layout_seed,"dawn scenes"])
	var stood=[]
	var units=[]
	var mouths=b.area.mouths()
	var at=[]
	for j in 24:
		for i in 30:
			var p=Vector2(-246+i*17.+8.5*(j%2),-190+j*16.6)+Vector2(dice.randf_range(-3.,3.),dice.randf_range(-3.,3.))
			if b.area.inside(p) and not Geometry2D.is_point_in_polygon(p,old) and not HALL.has_point(p):at.append(p)
	b.shuffle(at)
	for p in at:
		var list=SCENES.get(b.area.district(p).name)
		if list:Yards.set_up(b,list,p,3.2,dice,stood,units,mouths)
	if units:
		var node=preload("res://old/area_yards_react.gd").new()
		node.arena=b.arena
		node.units=units
		b.arena.add_child(node)
