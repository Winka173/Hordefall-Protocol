# DRAFT, never run: the wide layout (about 340 x 285 m). Not in PLANS. See docs/progress/fort.md.
extends RefCounted
# Fort Bastion. An old star fort on a bend of the river, turned into a modern
# garrison: two gates, five breaches, a dry ditch all around. Inside lie the
# concrete drill square, the barrack rows and the magazines. Outside: a tank park
# behind slabs, a missile battery in the north, a helicopter field in the east,
# the shelled range, a ferry landing, the married quarters, and in the south the
# six checkpoint lanes where everybody queued, with the hospital beside them.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://area.gd")
const Parts=preload("res://area_fort_parts.gd")
const Pine=preload("res://area_pine_parts.gd")
const P=preload("res://area_parts.gd")
const M=preload("res://area_modern.gd")
const Kit=preload("res://area_fort_kit.gd")
const Lots=preload("res://area_lots.gd")
var MODERN=true
const TURN=0.
const PIT=Rect2(-2,-2,4,4)       # the page map draws a pit here, the ditch is in height()
var START=[5,62]
# Five bastions, each: neck, shoulder, tip, shoulder, neck.
var STAR=[[3.7,-63.8],[-3.7,-69.5],[9.8,-78],[23.8,-70.4],[16.9,-64.2],[55.2,-40.7],[59,-48.8],[69.9,-39.2],[68.4,-25.4],[59.7,-29.4],[47,11],[56.7,11.7],[55.3,30.4],[35,27.1],[36.6,18.4],
	[-12.6,18.4],[-11,27.1],[-30.7,29.6],[-32.7,11.7],[-23,11],[-35.7,-29.4],[-44.4,-25.4],[-50,-40.5],[-35,-48.8],[-31.2,-40.7]]
var LAND=[[-74,-140],[-86,-134],[-94,-118],[-88,-102],[-95,-86],[-91,-68],[-84,-54],[-79,-38],[-78,-20],[-82,-4],[-91,8],[-104,18],[-113,34],[-111,52],[-118,70],[-108,88],[-96,102],[-92,118],[-97,132],[-84,141],[-62,136],[-40,143],[-18,139],[8,145],[34,140],[58,146],[80,137],[98,141],[114,130],[121,114],[138,106],[156,98],[168,80],[161,60],[172,42],[166,22],[173,0],[165,-22],[172,-46],[163,-66],[150,-82],[131,-88],[119,-103],[106,-120],[86,-129],[62,-141],[38,-134],[14,-143],[-12,-135],[-36,-142],[-58,-132]]
var BRIDGES=[[[-105,58],[-134,59.4],[-134,64.6],[-105,64]],[[-74,-36],[-90,-39],[-89.4,-42],[-74,-39]]]
var WATER=[[[-240,-240],[-100,-240],[-78,-190],[-70,-156],[-74,-140],[-86,-134],[-94,-118],[-88,-102],[-95,-86],[-91,-68],[-84,-54],[-79,-38],[-78,-20],[-82,-4],[-91,8],[-104,18],[-113,34],[-111,52],[-118,70],[-108,88],[-96,102],[-92,118],[-97,132],[-84,141],[-92,160],[-86,190],[-110,240],[-240,240]]]
var ROADS=[
	["Garrison Road",TAR,4.2,[[-18,200],[-14,162],[-9,136],[-7,120],[-4,102],[2,80],[9,60],[12,40],[12,19],[15,6],[27,-5],[40,-9.4],[53,-10.6],[70,-12],[90,-10],[108,-7],[130,-8],[152,-11],[180,-10],[212,-16]]],
	["Village Street",TAR,3.4,[[-200,63],[-150,62],[-126,61.8],[-108,61],[-88,57],[-68,58],[-48,66],[-26,72],[2,80]]],
	["River Road",TAR,3.2,[[-68,58],[-63,40],[-55,24],[-55,6],[-63,-10],[-68,-30],[-66,-50],[-54,-70],[-38,-84],[-28,-98],[-25,-120],[-20,-162],[-18,-200]]],
	["Range Road",TAR,3.,[[-38,-84],[-18,-91],[10,-92.6],[36,-88],[58,-78],[78,-64],[90,-44],[92,-26],[90,-10]]],
	["Pool Road",TAR,3.4,[[90,-10],[92,8],[86,26],[74,43],[56,53],[36,57],[9,60]]],
	["Depot Road",TAR,3.2,[[86,26],[98,37],[114,42],[134,46],[162,48],[212,50]]],
	["Hill Road",TAR,3.,[[58,-78],[65,-92],[70,-110],[74,-130],[78,-162],[80,-200]]],
	["Battery Road",TAR,3.,[[-25.4,-112],[-8,-117],[12,-119],[36,-118],[54,-112],[68,-104]]],
	["Camp Road",TAR,3.,[[0,90],[20,95],[42,97],[66,98],[88,100],[106,92]]],
	["South Loop",TAR,3.,[[-10,133],[14,134],[40,133],[66,131],[86,124],[96,112],[106,92]]],
	["West Loop",TAR,3.,[[-10,133],[-34,132],[-58,127],[-72,113],[-76,100],[-77,87]]],
	["Tank Road",TAR,3.4,[[134,46],[153,52],[156,70],[146,88],[126,92],[106,92]]],
	["Pad Road",PAVE,2.8,[[130,-8],[118,-20],[116,-40],[118,-58],[106,-68],[78,-64]]],
	["Convoy Road",PAVE,2.8,[[152,-11],[156,6],[153,24],[144,34],[134,46]]],
	["Barrack Lane",PAVE,2.2,[[15,6],[1,8],[-11,3],[-16.6,-11],[-18.6,-28],[-9,-42],[9,-49.6],[26,-45.4],[40,-32],[43,-20],[40,-9.4]]],
	["Motor Apron",PAVE,2.6,[[98,37],[101,54],[93,71],[80,70],[72,58],[74,43]]],
	["Church Lane",SOIL,2.5,[[-88,57],[-99,72],[-89,87],[-66,86],[-45,85],[-26,72]]],
	["Breach Track",SOIL,1.9,[[-48,66],[-46,50],[-41,34],[-32,21],[-22,14],[-12,3]]],
	["Sally Path",SOIL,1.6,[[-63,-10],[-46,-12],[-30,-11],[-18,-12]]],
	["Range Path",SOIL,1.6,[[-9,-42],[-14,-54],[-20,-70],[-18,-91]]],
	["Powder Path",SOIL,1.6,[[26,-45.4],[38,-54],[50,-64],[58,-78]]]]
var DISTRICTS=[
	{"name":"THE KILLING GROUND","tint":"777249","pattern":GRASS,"at":[34,-93],"poly":[[-190,-170],[190,-170],[190,170],[-190,170]]},
	{"name":"MARRIED QUARTERS","tint":"7b7f4e","pattern":GRASS,"at":[-72,80],"poly":[[-190,14],[-91,8],[-58,16],[-44,26],[-38,38],[-20,46],[0,60],[2,80],[-4,100],[-60,104],[-80,112],[-120,112],[-190,120]]},
	{"name":"FERRY LANDING","tint":"6f7650","pattern":GRASS,"at":[-70,-62],"poly":[[-190,-170],[-24,-170],[-28,-98],[-38,-84],[-52,-66],[-60,-50],[-61,-30],[-57,-10],[-60,14],[-190,14]]},
	{"name":"TANK PARK","tint":"77766f","pattern":CONCRETE,"soft":0.,"at":[86,56],"poly":[[92,-4],[136,-2],[150,2],[190,4],[190,112],[120,108],[96,96],[78,90],[66,74],[58,64],[56,53],[74,43],[86,26],[92,8]]},
	{"name":"PARADE GROUND","tint":"85837a","pattern":CONCRETE,"soft":0.,"at":[8,-14],"poly":[]},
	{"name":"BARRACK ROWS","tint":"7b6f5a","pattern":YARD,"at":[-19,-20],"poly":[]},
	{"name":"SIX LANES","tint":"7a7a72","pattern":CONCRETE,"soft":0.,"at":[32,116],"poly":[[-190,170],[-190,120],[-100,112],[-80,108],[-60,104],[-4,100],[0,92],[24,91],[70,93],[100,95],[116,100],[130,110],[130,170]]},
	{"name":"HELICOPTER FIELD","tint":"74774c","pattern":GRASS,"at":[142,-40],"poly":[[112,-14],[111,-64],[122,-90],[190,-90],[190,-14]]}]
# Poured and paved plots, each inside its own kerb.
const PLOTS=[
	["7f7e76",CONCRETE,[[122,-66],[164,-66],[164,-18],[122,-18]]],
	["72736d",CONCRETE,[[-22,-137],[62,-137],[58,-123],[38,-122.6],[12,-123.4],[-10,-121.6],[-22,-118]]],
	["85847b",SLAB,[[42,101.4],[84,104],[84,117],[74,124],[42,128]]],
	["6b6c68",CONCRETE,[[-61,107.6],[-33,107.6],[-33,126],[-52,123.6],[-61,116]]],
	["8b897f",SLAB,[[-80,62.4],[-59,63],[-59,81],[-81,80.4]]],
	["75746c",CONCRETE,[[-73,-100],[-56,-100],[-50,-90],[-60,-74],[-74,-74]]],
	["6d6c66",CONCRETE,[[112,53],[136,53],[147,58],[149,68],[141,83],[112,85.6]]],
	["74736b",CONCRETE,[[-60,-130],[-44,-134],[-34,-128],[-34,-112],[-50,-110],[-60,-116]]]]
var GROUND=[
	# The range: mud, burnt turf and the tracks of tanks.
	{"tint":"66533c","pattern":BALLAST,"soft":3.,"poly":[[20,-104],[52,-104],[62,-94],[50,-84],[30,-82],[16,-90]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":3.,"poly":[[-34,-104],[-12,-98],[-4,-88],[-20,-82],[-30,-90]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":2.6,"poly":[[66,-8],[84,-6],[88,14],[78,28],[66,34],[62,20]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":2.6,"poly":[[18,36],[44,40],[62,46],[44,54],[20,54]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":2.6,"poly":[[-56,-22],[-46,-20],[-42,-6],[-52,0]]},
	# Village: church green, gardens, the pound by the river.
	{"tint":"735a40","pattern":BALLAST,"poly":[[-92,40],[-80,38],[-78,46],[-92,48]]},
	{"tint":"735a40","pattern":BALLAST,"poly":[[-48,74],[-36,76],[-38,83],[-50,82]]},
	{"tint":"a08a50","pattern":BALLAST,"soft":1.4,"poly":[[-30,80],[-10,84],[-12,98],[-34,97]]},
	{"tint":"8a7a5a","pattern":BALLAST,"soft":2.4,"poly":[[-110,64],[-104,58],[-98,70],[-100,90],[-110,82]]},
	# Ferry landing: gravel hard and a trampled camp.
	{"tint":"847a63","pattern":BALLAST,"poly":[[-78,-48],[-74,-28],[-70,-30],[-70,-50],[-80,-62],[-86,-60]]},
	# Motor pool: oil-dark slabs and the fuel point.
	{"tint":"66645e","pattern":CONCRETE,"poly":[[76,48],[96,42],[97,56],[90,67],[81,66],[75,57]]},
	# Forecourts of the magazines and of the gate.
	{"tint":"6a5c48","pattern":BALLAST,"soft":2.,"poly":[[56,-46],[66,-42],[66,-30],[56,-30]]},
	{"tint":"6a5c48","pattern":BALLAST,"soft":2.,"poly":[[28,-58],[44,-50],[42,-44],[28,-51]]},
	{"tint":"74664c","pattern":BALLAST,"soft":2.,"poly":[[-28,12],[-14,20],[-14,26],[-28,27]]}]
var ENTRIES=[[-9.4,139],[-135,61.8],[-22,-138],[75,-132],[166.4,-10],[167,48.4],[-90,-120],[-104,84],[110,128],[157,-67],[14,-139],[-62,134],[118,-97]]
var HOLES=[[-44,118],[18,112],[62,134],[104,104],[136,-58],[160,-36],[128,-20.6],[150,16],[126,70],[162,72],[-14,-128],[30,-130],[60,-124],[96,-104],[134,16],[88,116],[-62,2],[-76,-36],[-46,-56],[-20,-68],[8,-68],[64,-34],[46,24],[-22,22],[-42,-36],[36,-66],[74,-28],[72,24],[50,44],[22,46],[-34,42],[-84,30],[-58,96],[-96,64],[88,-54],[84,80],[108,60],[106,-34],[-26,-34],[32,2],[-74,-84],[54,-94]]
var POSTS=[[-80,-122],[153,90]]
var EVACS=[[-46,-112],[143,-28],[-84,122]]

# Runs once the ground is painted. The tar goes on outside, but vehicles need
# roads that begin at the outline, so the net keeps only that part.
func turn():
	var land=PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1])))
	for r in ROADS:
		var line=Array(Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1]))))
		for i in 2:
			while line.size()>4 and not Geometry2D.is_point_in_polygon(line[2],land):line.pop_front()
			line.reverse()
		r[3]=line.map(func(p):return [p.x,p.y])

func _init():
	var star=PackedVector2Array(STAR.map(func(q):return Vector2(q[0],q[1])))
	var all=STAR.duplicate(true)
	DISTRICTS[4].poly=all
	DISTRICTS[5].poly=cut(star,[[-60,40],[-60,-52],[-31,-41],[-6,-62],[4,-54],[-13,-38],[-13,0],[-4,6],[-4,40]])
	var arms=cut(star,[[14,-90],[90,-90],[90,-24],[48,-22],[36,-32],[22,-42],[10,-44],[6,-56]])
	GROUND.push_front({"tint":"72746c","pattern":CONCRETE,"poly":arms})
	for v in PLOTS:GROUND.append({"tint":v[0],"pattern":v[1],"poly":v[2]})
	# Paved walks on both sides of the streets people lived on.
	for name in ["Village Street","Church Lane","Camp Road"]:
		for r in ROADS:
			if r[0]==name:GROUND.push_front({"tint":"8a877b","pattern":SLAB,"poly":Lots.strip(Area.smooth(Kit.pts(r[3])),r[2]+2.6)})
	# Bare earth in the ditch: a band around the star, drawn as one loop.
	var outer=Array(Geometry2D.offset_polygon(star,9.,Geometry2D.JOIN_ROUND)[0]).map(func(q):return [q.x,q.y])
	var near=Array(Geometry2D.offset_polygon(star,1.6)[0]).map(func(q):return [q.x,q.y])
	outer.append(outer[0])
	near.append(near[0])
	near.reverse()
	var foot=Array(Geometry2D.offset_polygon(star,-5.2)[0]).map(func(q):return [q.x,q.y])
	foot.append(foot[0])
	foot.reverse()
	all.append(all[0])
	GROUND.push_front({"tint":"77734a","pattern":GRASS,"soft":1.2,"poly":all.duplicate()+foot})
	all.pop_back()
	var land=Geometry2D.offset_polygon(PackedVector2Array(LAND.map(func(q):return Vector2(q[0],q[1]))),1.2)[0]
	# Poured ground ends at the outline, beyond it lies the open country.
	for i in [3,6]:DISTRICTS[i].poly=cut(land,DISTRICTS[i].poly)
	GROUND.push_front({"tint":"6b5c42","pattern":BALLAST,"poly":outer+near})
	if relief.is_empty():dig(star)

static func cut(star,box):
	var parts=Geometry2D.intersect_polygons(star,PackedVector2Array(box.map(func(q):return Vector2(q[0],q[1]))))
	return Array(parts[0]).map(func(q):return [q.x,q.y])

# ---- relief ----------------------------------------------------------------
# The ditch and the shell holes, kept as heights on a grid of one metre.
const SIZE=Vector2i(361,301)
static var relief=PackedFloat32Array()
func dig(star):
	relief.resize(SIZE.x*SIZE.y)
	var far={}
	for i in star.size():gauge(far,star[i],star[(i+1)%star.size()],10.)
	var tar={}
	for r in ROADS:
		if r[1]==SOIL:continue
		var line=Area.smooth(r[3].map(func(q):return Vector2(q[0],q[1])))
		for i in line.size()-1:gauge(tar,line[i],line[i+1],r[2]+2.6,r[2])
	for c in far:
		if Geometry2D.is_point_in_polygon(Vector2(c),star):continue
		sink(c,-1.*(1.-smoothstep(.4,3.4,absf(far[c]-5.3))),tar)
	for v in CRATERS:
		for x in range(-6,7):
			for y in range(-6,7):
				var c=Vector2i(roundi(v[0])+x,roundi(v[1])+y)
				var d=Vector2(c).distance_to(Vector2(v[0],v[1]))/v[2]
				if d<1.:sink(c,-.75*(1.-smoothstep(.2,1.,d)),tar)

func gauge(into,a,c,r,less=0.):
	for x in range(floori(minf(a.x,c.x)-r),ceili(maxf(a.x,c.x)+r)+1):
		for y in range(floori(minf(a.y,c.y)-r),ceili(maxf(a.y,c.y)+r)+1):
			var p=Vector2(x,y)
			var d=p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,c))-less
			var key=Vector2i(x,y)
			if d<r-less and d<into.get(key,INF):into[key]=d

func sink(c,y,tar):
	var q=c+SIZE/2
	if q.x<0 or q.y<0 or q.x>=SIZE.x or q.y>=SIZE.y:return
	y*=smoothstep(.4,2.4,tar.get(c,9.))
	var i=q.y*SIZE.x+q.x
	relief[i]=minf(relief[i],y)

func height(p):
	var q=p+Vector2(SIZE/2)
	if q.x<0. or q.y<0. or q.x>=SIZE.x-1. or q.y>=SIZE.y-1.:return 0.
	var x=int(q.x)
	var i=int(q.y)*SIZE.x+x
	var a=relief[i]
	var b=relief[i+1]
	var c=relief[i+SIZE.x]
	var d=relief[i+SIZE.x+1]
	if a==0. and b==0. and c==0. and d==0.:return 0.
	var u=q.x-x
	return lerpf(lerpf(a,b,u),lerpf(c,d,u),q.y-int(q.y))

# The jetty is the first deck, then the stone bridge.
func shapes():return [LAND,BRIDGES[1],BRIDGES[0]]

# ---- buildings -------------------------------------------------------------
var CORE=[[7,-37.4,0,"FORT HQ",26,26,1],[25.2,-34,0,"ARMOURY",25,29,0],[27.4,9.6,-90,"GUARD",28,24,0]]
var LOT=[107,-19,2]
var SLOTS=[
	# Barrack huts along the west side of the yard.
	{"take":4,"ids":[24,24,30,27],"at":[[-22.6,-2.4,90,0],[-7.4,-15,-90,0],[-27,-25.6,90,0],[-7.6,-27.6,-90,0]]},
	{"take":2,"ids":[33,30],"at":[[37.6,3.2,180,0],[50.4,-21.6,-90,0]]},
	{"take":2,"ids":[31,33,15],"at":[[110,56,-90,0],[65.2,65.8,152,0],[104.4,-31,-90,0]]},
	{"take":3,"ids":[0,3,10,1],"at":[[-32,59,20,0],[-20,89.8,196,0],[38,67.4,186,0]]},
	{"take":7,"yard":true,"ids":[0,3,0,10,1,5,7,0],"at":[[-91,45,4,0],[-77.6,46.6,0,0],[-55.4,74.6,197,0],[-85,69,182,0],[-54.4,47.4,-70,0],[-43,94.4,184,0],[-66,96,180,0],[-86,97,180,0]]},
	{"take":2,"ids":[27,28,16],"at":[[-59.4,-83.4,42,0],[-77,-66,60,0]]},
	{"take":1,"ids":[27,28],"at":[[22,-102,0,0]]},
	# Beside the lanes, on the field and at the battery.
	{"take":2,"ids":[9,28,26],"at":[[29,104.4,0,0],[-37,111.6,0,0]]},
	{"take":2,"ids":[32,33,27],"at":[[146,-74,0,0],[126.6,-73,0,0]]},
	{"take":2,"ids":[31,15,33],"at":[[143,8,90,0],[143,24,90,0]]},
	{"take":1,"ids":[37,36],"at":[[84,-117,-60,0]]}]
var HALLS=[[106,6.6,88,9.,4.8],[89,83.4,3,10.,4.8],[93,-73,-38,6.6,4.2],
	[63,110,0,14.,6.,"hospital",["ward","lab","ward","ward"]],[146,-60,0,10.,5.,"office",["office","lab","office"]],[-48,-124,14,9.,5.,"plant",["mess","store","mess"]],[124,101.6,0,8.4,4.4,"depot",["store","","store"]]]
var MARK=[32.6,-20,0]

# ---- places of the game ----------------------------------------------------
var CRATES=[[17,48],[-2,74]]
var SITES=[[12,-114],[116,-36],[156,0],[60,95],[50,130],[-56,123],[152,72],[-28,-124],[120,88],[-60,30],[-74,62],[-36,76],[-60,-22],[-50,-66],[24,-96],[72,-62],[96,-34],[82,24],[104,46],[44,62],[4,50],[-2,14],[34,-34],[-24,-2],[76,-18],[-100,76],[84,66]]
var PLACES=[[73,116],[152,-54],[-46,116],[134,76],[30,-128],[158,-20],[96,126],[-78,130],[-26,24],[60,-44],[10,-72],[50,26],[-44,-34],[108,72],[-80,-54],[-101,28],[98,-84],[-20,92],[-6,-34],[46,-98],[78,38]]
var BLOCKS=[[116,-40],[40,133],[-58,127],[155,20],[24,-119],[-60,28],[90,-40],[-20,-24],[64,48],[-96,80],[-8,-92]]
var SHUT=[[-22,-137],[76,-134],[166,-10],[165,48],[-9,137]]

# Shell holes: x, y, radius.
const CRATERS=[[28,-96.4,3.],[42,-94,3.6],[50,-100,2.4],[80,-79,3.2],[84,-90,2.4],[102,-62,2.6],[-24,-96,2.8],[-6,-97,2.4],[76,2,3.],[72,14,2.4],[80,18,2.2],[30,42,2.8],[44,46,2.2],[-49,-4,2.2],[-38,46,2.4],[-60,-62,2.2],[24,28,2.2]]
# The screen of slabs around the motor pool and the second line in the north.
var SCREENS=[[[[95,-3],[96,-17],[94,-27]],[[18,5.]]],[[[73,70],[76,79]],[]],[[[93,14],[92,26]],[[5,4.]]],[[[104,33],[112,36],[117,36]],[]],[[[-8,-100],[2,-103]],[]],[[[54,-90],[46,-94]],[]]]
var ARMOUR=[[119,62,0,"tank",1],[123.8,62,0,"tank",0],[128.6,62,0,"tank",1],[138.2,62,0,"apc",1],[143,62.6,0,"apc",0],[118.6,79.4,180,"tank",1],[123.6,79.4,176,"apc",3],[133.4,79.4,180,"tank",0],[161.4,10.9,90,"army",1],[161.4,16.3,90,"army",0],[161.4,27.1,90,"army",3],[146,-3,90,"mrap",1],[-14.4,102.6,4,"bus",3],[66,120.4,90,"van",1],[47,121,84,"van",3],[36.6,-96,90,"apc",3],[87,48.6,90,"tank",1],[87,54.4,90,"apc",0],[87.4,60.4,88,"army",1],[80,-49,-60,"tank",3],[31,-98.6,115,"tank",3],[-38.4,48,20,"apc",3],[99,-22,2,"army",1],[70,4,30,"apc",3],[33.4,-13.2,96,"mrap",1],[-72,-90,60,"army",2]]
var GUNS=[[10,-69.6,90],[50.4,21.6,-45],[-41.4,-36.6,152]]
var TOWERS=[[46,1.4,0.],[-19,22.6,-.2],[107,29,0.],[-2,-97.4,.1],[-73.4,-16,.3],[25.6,128,0.],[147,-20.6,0.],[66,-128,.2]]

# ---- furniture -------------------------------------------------------------
var PROPS=[
	# At the main gate: those who were let in no further.
	["fleet",20.4,36,84,4],["hesco",2.4,30,80,4],["hesco",3,38,0,3],["bags",21,30,90],["tent",26,34,10,"7f8a62"],["tent",22,68,-20,"c3ae86"],["bag",22,44,20],["bag",5.6,46,0],["bodies",0,42,30],["wheelchair",20,48,0],["barrier",17.6,24.6,0],["trap",5.6,25.4,0],["trap",18.4,29.4,40],["flood",2.4,24.6,20],["car",19.6,50.4,20,"6f7f86"],["car",.4,50,8,"8c4a33"],["car",19,41,-10,"b8a27a"],["fleet",-6,68,40,2],["bikes",26,66,0],["cart",10,74,0],
	# Parade ground and the yard behind the gate.
	["hesco",3,-8,0,3],["hesco",-1,-10,90,4],["hesco",22,-17,90,3],["crates",20,-21,0],["crates",1,-21,10],["shells",27.6,-13.4,90],["tent",-7,14.4,0,"7f8a62"],["tent",-1.4,14.6,0,"c3ae86"],["shells",26,-24,0],["bed",-2.6,-6,60],["bodies",4,-4,0],["crates",18,-4,20],["bags",24,-10,70],["bed",-3,-21,0],["genset",18,-38,0],["mast",18.4,-34,0,8.],["cone",10,-3,0],["bodies",18,-16,20],["planter",0,-31.4,0],["planter",14,-31.4,0],["bin",33,8.6,0],["sign",20,14,0,"HALT"],
	# Barrack rows.
	["laundry",-24.6,-18.6,90],["laundry",-13.6,-35,30],["bench",-12.4,-21.4,-90],["trough",-23.6,-34,0],["bikes",-14,-7,0],["bag",-24,-8,0],["bin",-13,-10.6,0],["crates",-29.4,-19,0],["genset",-28,-33,40],["bags",-22,8,40],["tent",-27,3.6,70,"7f8a62"],
	# Magazines.
	["crates",50,-36,0],["crates",50.6,-33.4,20],["shells",47.6,-28.6,0],["shells",36,-46.6,20],["pallets",33,-48,0],["shells",19,-53,0],["crates",17,-55.6,0],["bollard",39,-42.6,0],["bollard",41.4,-40.4,0],["hesco",54,-20,70,3],["flood",47,-39,200],
	# On the bastions.
	["crates",14.6,-66.4,0],["shells",5,-66,0],["crates",45,19,0],["shells",44,24,90],["shells",-39,-30.6,40],["bags",-28,17,90],["embers",-24,18.6,0],["crates",-16,14.6,0],
	# Killing ground: wire, trenches, dugouts, what came at the walls.
	["trench",38,-101,4],["trench",26,-87.4,-6],["trench",82,-83,40],["trench",72,24,70],["trench",30,48,8],["wire",46,-86.6,20,3],["wire",40,-85,14,3],["wire",98,-60,60,3],["wire",101,-65,60,3],["wire",-14,-86,0,3],["wire",-9,-86.4,-8,3],["wire",78,8,80,3],["wire",78,-22,10,3],["trap",36,-96,0],["trap",40,-98.4,30],["trap",90,-72,0],["trap",74,-6,0],["trap",69,20,50],["trap",36,45,0],["trap",40,42,0],["trap",-30,-93,0],["trap",-52,-16,0],["trap",-50,-20,30],["bodies",46,-91,60],["bodies",70,8,0],["bodies",80,-74,40],["embers",50,-97,0],["berm",36,-105,0],["berm",91,-84,42],["flood",12,-97,0],["ruin",74,-82,20],["mast",50,-104,0,8.],
	# Motor pool: tyre stacks, drums, an engine on blocks.
	["tyres",94,60,0],["tyres",95.4,58,0],["tyres",80,62,0],["scrap",78,51,0],["scrap",112,68,40],["spool",111,46.4,0],["tank",109,-3.6,4],["tank",110,-20,80],["pumps",101,-9,0],["genset",97.4,-4,0],["crates",96,76,0],["crates",78,78,0],["pallets",101,77,20],["pipes",104,87,4],["flood",96.6,64,220],["fleet",110,16,2,3],["truck",74,82.6,40],["cone",91,51.6,0],["cone",91,57.6,0],["hulk",115,72,80],["container",100,20,86,"5f6248"],["container",66,72.6,60,"6b6a4c"],["barrier",93,31.4,40],["sign",91,36,-40,"MOTOR"],
	# Village: washing, gardens, graves by the church.
	["graves",-78,74,0],["graves",-78.6,78.4,0],["graves",-65,76.6,0],["bench",-63,65.4,0],["laundry",-72,51.6,0],["laundry",-92,63,80],["laundry",-49,78,20],["crops",-86,43,0,[3.4,1.8]],["crops",-43,79,8,[4.4,1.8]],["crops",-25,86,8,[4.4,1.8]],["crops",-21,92,8,[4.4,1.8]],["crops",-31,91,8,[3.4,1.8]],["shed",-80.6,40.4,0],["shed",-38,99,180],["car",-44,58.6,20,"8a8a80"],["car",-79,63,-4,"8f3f30"],["car",-96,64,60,"9a7c3a"],["cart",-100,82,40],["bikes",-60,63.6,0],["mailbox",-73,53.6,0],["mailbox",-50,72.4,0],["boat",-105,68,40,"3f6a78"],["boat",-108,77,100,"9b4b34"],["boat",-101,36,20,"5b6b52"],["logs",-104,46,60],["trough",-93,81,0],["bench",-37,68,0],["bales",-6,92,0],["bales",-11,96,30],["tractor",-26,79,60],["graves",-52,90,0],["planter",-68,64.4,0],
	# The lanes: luggage where people were taken out of the queue.
	["car",.6,124,176,"6f7f86"],["car",9,120.4,182,"8c4a33"],["car",9.2,126.6,176,"b8a27a"],["car",15.4,122,180,"5d6b56"],["car",-20.6,120,178,"8a8a80"],["car",-26.6,119,184,"8f3f30"],["car",-26.4,125,180,"5b6f74"],["bag",12,117,0],["bag",5.4,113,30],["bag",-17,116,0],["bag",-23.4,117,50],["bodies",11.6,112,20],["wheelchair",20,110,40],["hesco",20,126,90,3],["bags",-30,112,90],["flood",22,104,200],["flood",-31,120,120],["bed",36,121,10],["bed",38.6,121.6,-8],["genset",40,112,0],
	# Hospital: the yard ran out of room.
	["bed",50,117.6,0],["bed",52.6,118,8],["bed",55,117.4,-6],["wheelchair",58,118,0],["bin",80.6,118,0],["bin",80.6,120,0],["cryo",80,107,0],["genset",45,106,90],["bodies",77,122.6,0],["bodies",77,124.6,0],["planter",52,125.4,0],["planter",74,125.4,0],["bench",56,125.4,180],["tent",74,119,0,"c3ae86"],
	# Triage on the lorry park.
	["bed",-55,118,0],["bed",-52.4,118,0],["bed",-57.4,116.4,5],["bags",-36,124,0],["flood",-34.4,117,220],
	# Helicopter field.
	["crates",128,-41,0],["crates",146,-20.4,0],["bodies",150,-46,40],["scrap",158,-60,20],["flood",124.6,-20,60],["flood",162,-64,240],["fence",121.6,-46,90],["tank",127,-63.6,0],["crates",160,-24,0],["pallets",126,-34,0],["cone",136,-40,0],["cone",150,-40,0],
	# Battery: cables from the radar to the tubes, crates of the last reload.
	["cable",6,-125,0],["cable",26,-125,10],["genset",44,-126,0],["crates",-3,-126,0],["crates",36,-126.6,0],["bags",16,-124.4,0],["hesco",50,-126,80,3],["flood",-18,-124,60],["mast",56,-130,0,8.],
	# Tank park.
	["tyres",115,71,0],["spool",147,58,0],["crates",146,74,0],["genset",114.6,83,0],["flood",150,80,220],["scrap",106,60.6,40],["cone",130,70.6,0],["cone",124,71,0],["container",138,79,0,"5f6248"],
	# Ferry landing: rafts, army tents, a queue that never crossed.
	["boat",-80,-46,70,"5f6646"],["boat",-82,-52,40,"5f6646"],["pipes",-73,-46,80],["spool",-71,-41,0],["crates",-73,-34,0],["crates",-75,-26,30],["pallets",-72,-23,0],["tent",-78,-84,20,"7f8a62"],["tent",-70,-80,-10,"7f8a62"],["tent",-66,-92,40,"c3ae86"],["bed",-75,-79,0],["bodies",-64,-74,30],["car",-72,-55,80,"6b7052"],["car",-60,-54,120,"b8a27a"],["fleet",-73,-10,80,0],["dish",-62,-94,0],["genset",-55,-90,0],["trap",-61,-38,0],["bags",-73.4,-30,80],["flood",-76,-31,120],["logs",-86,-72,0],["wire",-45,-72,50,3]]
var EITHER=[
	[[["hesco",3,-14,90,4],["bags",20,-9,60]],[["tent",3,-15,0,"7f8a62"],["bed",20,-9.6,0]]],
	[[["container",70,-20,10,"6b6a4c"]],[["hulk",70,-20,60],["scrap",73,-19,0]]],
	[[["heap",50,-58,0,"776d60",1.6]],[["crates",49,-57,0],["shells",52,-58,0]]],
	[[["bales",-34,86,0],["cart",-36,88,40]],[["tent",-35,87,0,"a5603f"],["bag",-32,85,0]]],
	[[["fleet",-57,8,90,3]],[["car",-52,10,95,"8c7a5c"],["barrier",-53,14,10]]],
	[[["tyres",84,72,0],["scrap",88,74,0]],[["spool",85,74,0],["pallets",89,75,0]]]]
var STACKS=[[111,-1.4,1,1,80]]
# Fighting ground, [x, y, radius]. Nothing is put there, cover stands around it.
var OPEN=[[-6,116,4.],[63,121.6,4.],[143,-40,5.],[130,70,5.],[20,-128,4.],[-76,122,5.],[-44,116,4.],[0,0,5.],[12,-12,4.],[5,62,5.],[-68,-68,6.],[60,-94,6.],[84,30,5.],[-92,78,5.],[46,-14,5.]]
const FILL=[
	[["trap"],["stump"],["boulder"],["reeds","bush"],["crates"],["snag"],["wire",3],["reeds","bush"],["bags"],["reeds",[1.6,.8]],["snag"],["hesco",3]],
	[["oak"],["hedge",4.4],["reeds","bush"],["bench"],["oak"],["trough"],["logs"],["reeds","bush"],["crops",[3.4,1.8]],["bag"],["laundry"],["pine",4.4]],
	[["reeds",[1.6,.8]],["reeds","bush"],["boulder"],["crates"],["pine",4.4],["logs"],["pallets"],["oak"],["bag"],["stump"],["pine",3.4]],
	[["tyres"],["crates"],["pallets"],["spool"],["scrap"],["genset"],["hesco",3],["tank"],["barrier"],["container","5f6248"]],
	[["hesco",3],["bags"],["crates"],["shells"],["bag"],["barrier"],["bed"],["genset"]],
	[["crates"],["bench"],["bag"],["hesco",3],["laundry"],["bin"],["bags"],["pallets"]],
	[["bag"],["barrier"],["cone"],["bag"],["bodies"],["cone"],["bed"],["wheelchair"],["bag"]],
	[["reeds",[1.6,.8]],["reeds","bush"],["crates"],["reeds","bush"],["cone"],["bags"],["reeds",[1.6,.8]]]]
var FENCES=[
	["picket",2.9,[[-96,51],[-84,51.4]],[[5,3]]],["picket",2.9,[[-60,76],[-50,80]],[]],["hedge",4.4,[[-39,53],[-28,50]],[[4,4]]],["drystone",3.,[[-82,81.4],[-60,81.4]],[[9,4]]],["drystone",3.,[[-81.4,66],[-81.4,80]],[[6,4]]],["hedge",4.4,[[-74,90],[-56,92]],[[7,4]]],
	["picket",2.9,[[-22,81],[-8,84]],[[6,4]]],["wire",4.9,[[-30,40],[-14,46],[2,48]],[[14,5]]],["wire",4.9,[[34,64],[50,60]],[[7,5]]],["wire",4.9,[[-90,-74],[-72,-72]],[[9,5]]],["wire",4.9,[[-50,-100],[-60,-100]],[]],
	["wire",4.9,[[76,-30],[82,-14]],[[8,5]]],["wire",4.9,[[96,-52],[100,-44]],[]]]
# Red fuel drums, away from doors and from the landing.
var DRUMS=[[97.6,-8],[106,-4],[105,-5.4],[93,44.6],[82.4,50.4],[95.6,68],[80.6,75],[39,-47.4],[39.8,-46.8],[45,-31.4],[29,-56],[20,-30.4],[-14.4,-24],[-26,-14.4],[22.6,26],[23.4,25.4],[69,-2],[34,-90],[-53,-14],[-73,-38],[-66,-86],[-40,72.6],[84,-60]]
var OAKS=[[-97,56],[-61,85],[-74,86],[-50,56],[-40,50],[-80,34],[-94,20],[-30,64],[-20,56],[-8,56],[-2,62],[-26,102],[-48,100],[-70,34],[-74,24],[-102,52],[26,84],[34,70],[-66,-100],[-88,-80],[-40,82],[-105,40],[-14,64]]
var LAMPS=[[-1,106],[-13,112],[-3,126],[30,97],[56,98],[84,102],[100,106],[80,126],[50,131],[20,133],[-40,130],[-64,118],[112,-30],[122,-62],[134,-8],[158,-10],[158,20],[150,46],[158,66],[136,92],[112,92],[-12,-116],[20,-118],[48,-114],[92,-68],[-94,60],[-74,60],[-52,62],[-32,72],[-8,78],[4,58],[17,36],[8,12],[-8,8],[-15,-20],[-13,-38],[12,-47],[36,-36],[46,-6],[74,-14],[92,-14],[96,6],[88,30],[70,48],[42,60],[104,42],[97,66],[78,66],[-58,20],[-60,-8],[-64,-34],[-58,-60],[-34,-90],[0,-94],[36,-91],[62,-78],[88,-40],[-94,80],[-66,89]]

func village(p):return p.x<-20. and p.y>10. and p.y<112.
func beyond(_p):return "pines"

func grounds(b):
	for v in PLOTS:Kit.rim(b,v[2])
	# Landing field.
	Kit.pad(b,Vector2(133.6,-30),0.,7.,"1")
	Kit.pad(b,Vector2(153,-30),0.,7.,"2")
	Kit.pad(b,Vector2(133,-49),0.,6.4,"3",true)
	Kit.heli(b,Vector2(133,-49),.7,true)
	Kit.heli(b,Vector2(153.6,-31),-.5)
	M.chain(b,[[122,-18],[122,-66],[164,-66]],[[6,5],[34,6],[60,4],[78,5]])
	M.chain(b,[[164,-62],[164,-18],[122,-18]],[[20,5],[58,6],[80,4]])
	M.slide(b,Vector2(122,-52),PI*.5,6.)
	Kit.bladder(b,Vector2(157,-44),0.)
	# Missile battery.
	for v in [[-10,-129.6,.12,.8,false],[8,-131,-.08,.95,true],[27,-130.4,.1,.7,false]]:Kit.launcher(b,Vector2(v[0],v[1]),v[2],v[3],v[4])
	for x in [-19,-1,18,37]:
		for k in 3:b.add(["hesco",3],Vector2(x,-132.4+k*3.1),PI*.5,.1)
	Kit.rocket(b,Vector2(24,-113.6),.5)
	M.hatch(b,Vector2(24,-124.6),0.,Vector2(6,1.),Kit.YELLOW)
	M.chain(b,[[-22,-118],[-22,-137],[62,-137],[58,-123]],[[9,5],[60,5],[106,5]])
	# Six lanes through the southern gate.
	for x in [-29.6,-23.6,-17.6,5.6,12.,18.4]:
		M.jersey(b,[[x,108],[x,130]],[[9.4,3.4]])
	for x in [-26.6,-20.6,8.8,15.2]:
		M.booth(b,Vector2(x-1.8,112),0.,2.6,.2+fmod(absf(x),1.),"LANE")
		M.arrow(b,Vector2(x-.4,119),PI)
		M.hatch(b,Vector2(x,108.4),0.,Vector2(2.2,.9))
	M.pylon(b,Vector2(-31.6,103.4),0.,"STOP HERE","police",4.6)
	for x in [33.6,38.6]:M.tunnel(b,Vector2(x,114.6),0.,9.,3.8)
	M.tape(b,[[31,122.4],[36,124],[41,122.6]])
	# Garrison hospital.
	M.brick(b,[[42,101.4],[42,128],[74,124],[84,117],[84,104]],[[16,6],[36,5],[50,7],[78,5]])
	M.hatch(b,Vector2(63,118.8),0.,Vector2(5,1.4),"a33a2d")
	M.words(b,Vector2(63,122.8),0.,"AMBULANCE")
	M.pylon(b,Vector2(45,124.4),0.,"HOSPITAL")
	M.drain(b,Vector2(46,120.4),Vector2(56,120.4))
	M.tactile(b,Vector2(55,117),Vector2(55,125))
	# Lorry park, now the triage ground.
	M.parking(b,Vector2(-44,119.2),0.,5,.4,3.6,6.4)
	for x in [-56.4,-47.8]:Kit.marquee(b,Vector2(x,111.6),0.,Vector2(4.2,2.1),"b7b19c",true)
	M.chain(b,[[-61,107.6],[-61,116],[-52,123.6],[-33,126]],[[4,4],[14,5],[30,5]])
	M.chain(b,[[-61,107.6],[-33,107.6]],[[10,4],[24,5]],false)
	# Tank park.
	M.parking(b,Vector2(131,62),0.,6,0.,4.8,8.)
	M.parking(b,Vector2(126,79.6),PI,6,0.,4.9,8.)
	M.words(b,Vector2(130,67.8),0.,"KEEP CLEAR",Kit.YELLOW,1.4)
	M.palisade(b,[[112,53],[136,53],[147,58]],[[12,6],[29,5]])
	M.palisade(b,[[149,68],[141,83],[112,85.6]],[[8,5],[34,5]])
	M.drain(b,Vector2(114,70.4),Vector2(146,70.4))
	for v in [[118,66],[127,75],[137,66],[88,52],[90,60],[104,9]]:Kit.stains(b,Vector2(v[0],v[1]),v[0])
	M.parking(b,Vector2(162.4,19),PI*.5,4,0.,5.4,8.)
	# Drill square: painted ranks and the parking row of the staff.
	for k in 5:Kit.paint(b,Vector2(-5,-2.5-k*4.5),Vector2(21,-2.5-k*4.5),.12)
	Kit.frame(b,Vector2(8,-11.5),0.,Vector2(14,12),.2,Kit.YELLOW)
	M.parking(b,Vector2(12,-29),0.,5,.4)
	M.kerb(b,[[-6,-31.8],[21,-31.8]])
	# Quarters.
	M.manhole(b,Vector2(-70,65))
	for v in [[-58,62],[-20,73.6]]:M.zebra(b,Vector2(v[0],v[1]),1.35,6.)
	# Ferry landing: the army's ramp.
	M.chain(b,[[-56,-100],[-50,-90],[-60,-74]],[[14,6]])
	M.hatch(b,Vector2(-70,-77),0.,Vector2(3.4,1.6),Kit.YELLOW)
	Kit.marquee(b,Vector2(-68,-93),.1,Vector2(5,2.4),"6f7352")
	Kit.plots(b,func(p):
		var name=b.area.district(p).name
		if name=="MARRIED QUARTERS":return ["8d897d",["rail","rail","pale"][int(absf(p.x))%3]]
		if name in ["THE KILLING GROUND","FERRY LANDING","HELICOPTER FIELD","BARRACK ROWS"]:return ["83827a",""]
		return null)

func furnish(b):
	Pine.plant(b)
	var star=PackedVector2Array(STAR.map(func(q):return Vector2(q[0],q[1])))
	var holes=Parts.openings(b.area,star)
	for h in holes:
		if h[3]:Parts.gatehouse(b,h,1.)
		else:Parts.breach(b,h)
		b.keep(h[0],Vector2(2.6,7.),h[1])
	Parts.ramparts(b,star,holes)
	for v in GUNS:Parts.gun(b,Vector2(v[0],v[1]),deg_to_rad(v[2]))
	Parts.magazine(b,Vector2(62.6,-35),-PI*.5)
	Parts.magazine(b,Vector2(43.4,-42),-.55)
	Parts.magazine(b,Vector2(24,-53.6),-.55,true)
	Parts.parade(b,Vector2(8,-12))
	Parts.obelisk(b,Vector2(12,-12))
	for v in TOWERS:Parts.post(b,Vector2(v[0],v[1]),v[2])
	grounds(b)
	Pine.chapel(b,Vector2(-71,71.6),0.)
	Parts.well(b,Vector2(-63.6,71))
	Parts.bridge(b,Vector2(-107,61.2),Vector2(-133,62),5.2)
	Parts.jetty(b,Vector2(-77,-38),Vector2(-89.6,-40.5),2.8)
	for v in [[-96,-34],[-124,40],[-122,-60],[-140,66],[-104,-10],[-130,84]]:P.adrift(b,Vector2(v[0],v[1]),int(v[0]))
	for v in HALLS:
		if v.size()>5:M.block(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]),v[6].size(),v[5],Kit.fitter(v[6]))
		else:P.hall(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	P.bund(b,Rect2(99,-13.4,12.6,7.))
	for v in ARMOUR:Parts.armour(b,v)
	for v in CRATERS:Parts.crater(b,v)
	for v in SCREENS:Parts.screen(b,v[0],v[1])
	for v in SHUT:Parts.gate(b,Vector2(v[0],v[1]))
	for v in DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.markers(b)

func edge(b):Parts.edge(b)
