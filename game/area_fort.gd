extends RefCounted
# Fort Bastion. An old star fort of brick and turf on a bend of the river, taken
# back by the army: two gates, five breaches, a dry ditch all around. Inside lie
# the parade ground, the barrack rows and the magazines. Outside: a motor pool
# behind slabs and wire, the shelled range, a ferry landing and the village whose
# people waited at the gate.
# Drawn as it is seen in play: x to the right, y towards the camera. Yaw 0 looks
# at the camera, 90 to the right.
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const Area=preload("res://area.gd")
const Parts=preload("res://area_fort_parts.gd")
const Pine=preload("res://area_pine_parts.gd")
const P=preload("res://area_parts.gd")
const TURN=0.
const PIT=Rect2(-2,-2,4,4)       # the page map draws a pit here, the ditch is in height()
var START=[5,62]
# Five bastions, each: neck, shoulder, tip, shoulder, neck.
var STAR=[[3.7,-63.8],[-3.7,-69.5],[9.8,-78],[23.8,-70.4],[16.9,-64.2],[55.2,-40.7],[59,-48.8],[69.9,-39.2],[68.4,-25.4],[59.7,-29.4],[47,11],[56.7,11.7],[55.3,30.4],[35,27.1],[36.6,18.4],
	[-12.6,18.4],[-11,27.1],[-30.7,29.6],[-32.7,11.7],[-23,11],[-35.7,-29.4],[-44.4,-25.4],[-50,-40.5],[-35,-48.8],[-31.2,-40.7]]
var LAND=[[-88,-102],[-95,-86],[-91,-68],[-84,-54],[-79,-38],[-78,-20],[-82,-4],[-91,8],[-104,18],[-113,34],[-111,52],[-118,70],[-108,88],[-96,102],[-76,99],[-57,109],[-37,103],[-18,107],[4,99],[24,91],[37,77],[52,70],[66,77],[80,95],[100,93],[117,78],[112,62],[122,50],[119,34],[124,22],[115,10],[121,-6],[111,-21],[117,-40],[104,-55],[110,-73],[92,-90],[76,-95],[58,-108],[34,-102],[14,-111],[-10,-102],[-34,-109],[-52,-102],[-70,-110]]
var BRIDGES=[[[-105,58],[-134,59.4],[-134,64.6],[-105,64]],[[-74,-36],[-90,-39],[-89.4,-42],[-74,-39]]]
var WATER=[[[-190,-190],[-104,-190],[-88,-146],[-100,-122],[-88,-102],[-95,-86],[-91,-68],[-84,-54],[-79,-38],[-78,-20],[-82,-4],[-91,8],[-104,18],[-113,34],[-111,52],[-118,70],[-108,88],[-96,102],[-108,120],[-101,146],[-120,190],[-190,190]]]
var ROADS=[
	["Garrison Road",TAR,4.2,[[-14,162],[-8,122],[-4,102],[2,80],[9,60],[12,40],[12,19],[15,6],[27,-5],[40,-9.4],[53,-10.6],[70,-12],[90,-10],[108,-7],[130,-8],[162,-14]]],
	["Village Street",TAR,3.4,[[-150,62],[-126,61.8],[-108,61],[-88,57],[-68,58],[-48,66],[-26,72],[2,80]]],
	["River Road",TAR,3.2,[[-68,58],[-63,40],[-55,24],[-55,6],[-63,-10],[-68,-30],[-66,-50],[-54,-70],[-38,-84],[-28,-98],[-24,-120],[-20,-162]]],
	["Range Road",TAR,3.,[[-38,-84],[-18,-91],[10,-92.6],[36,-88],[58,-78],[78,-64],[90,-44],[92,-26],[90,-10]]],
	["Pool Road",TAR,3.4,[[90,-10],[92,8],[86,26],[74,43],[56,53],[36,57],[9,60]]],
	["Depot Road",TAR,3.2,[[86,26],[98,37],[114,42],[132,45],[162,48]]],
	["Hill Road",TAR,3.,[[58,-78],[65,-92],[70,-110],[74,-130],[78,-162]]],
	["Barrack Lane",PAVE,2.2,[[15,6],[1,8],[-11,3],[-16.6,-11],[-18.6,-28],[-9,-42],[9,-49.6],[26,-45.4],[40,-32],[43,-20],[40,-9.4]]],
	["Motor Apron",PAVE,2.6,[[98,37],[101,54],[93,71],[80,70],[72,58],[74,43]]],
	["Church Lane",SOIL,2.5,[[-88,57],[-99,72],[-89,87],[-66,86],[-45,85],[-26,72]]],
	["Breach Track",SOIL,1.9,[[-48,66],[-46,50],[-41,34],[-32,21],[-22,14],[-12,3]]],
	["Sally Path",SOIL,1.6,[[-63,-10],[-46,-12],[-30,-11],[-18,-12]]],
	["Range Path",SOIL,1.6,[[-9,-42],[-14,-54],[-20,-70],[-18,-91]]],
	["Powder Path",SOIL,1.6,[[26,-45.4],[38,-54],[50,-64],[58,-78]]]]
var DISTRICTS=[
	{"name":"THE KILLING GROUND","tint":"7d774b","pattern":GRASS,"at":[34,-93],"poly":[[-160,-150],[160,-150],[160,150],[-160,150]]},
	{"name":"RIVER VILLAGE","tint":"83834e","pattern":GRASS,"at":[-72,80],"poly":[[-160,14],[-91,8],[-58,16],[-44,26],[-38,38],[-20,46],[0,60],[2,80],[-6,110],[-10,150],[-160,150]]},
	{"name":"FERRY LANDING","tint":"6f7650","pattern":GRASS,"at":[-70,-62],"poly":[[-160,-150],[-24,-150],[-28,-98],[-38,-84],[-52,-66],[-60,-50],[-61,-30],[-57,-10],[-60,14],[-160,14]]},
	{"name":"MOTOR POOL","tint":"77736a","pattern":CONCRETE,"at":[86,56],"poly":[[92,-20],[160,-20],[160,150],[78,150],[66,74],[58,64],[56,53],[74,43],[86,26],[92,8]]},
	{"name":"PARADE GROUND","tint":"8f8672","pattern":SLAB,"at":[8,-14],"poly":[]},
	{"name":"BARRACK ROWS","tint":"7d6c51","pattern":BALLAST,"at":[-19,-20],"poly":[]},
	{"name":"MAGAZINES","tint":"7a7c72","pattern":CONCRETE,"at":[38,-40],"poly":[]}]
var GROUND=[
	# The range: mud, burnt turf and the tracks of tanks.
	{"tint":"66533c","pattern":BALLAST,"soft":3.,"poly":[[20,-104],[52,-104],[62,-94],[50,-84],[30,-82],[16,-90]]},
	{"tint":"66533c","pattern":BALLAST,"soft":3.,"poly":[[76,-88],[96,-84],[104,-70],[96,-56],[84,-66]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":3.,"poly":[[-34,-104],[-12,-98],[-4,-88],[-20,-82],[-30,-90]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":2.6,"poly":[[66,-8],[84,-6],[88,14],[78,28],[66,34],[62,20]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":2.6,"poly":[[18,36],[44,40],[62,46],[44,54],[20,54]]},
	{"tint":"6d5a40","pattern":BALLAST,"soft":2.6,"poly":[[-56,-22],[-46,-20],[-42,-6],[-52,0]]},
	# Village: church green, gardens, the pound by the river.
	{"tint":"857f6d","pattern":COBBLE,"poly":[[-78,60],[-60,61],[-59,70],[-66,80],[-80,79]]},
	{"tint":"735a40","pattern":BALLAST,"poly":[[-92,40],[-80,38],[-78,46],[-92,48]]},
	{"tint":"735a40","pattern":BALLAST,"poly":[[-48,74],[-36,76],[-38,83],[-50,82]]},
	{"tint":"a08a50","pattern":BALLAST,"soft":1.4,"poly":[[-30,80],[-10,84],[-12,98],[-34,97]]},
	{"tint":"8a7a5a","pattern":BALLAST,"soft":2.4,"poly":[[-110,64],[-104,58],[-98,70],[-100,90],[-110,82]]},
	# Ferry landing: gravel hard and a trampled camp.
	{"tint":"847a63","pattern":BALLAST,"soft":2.4,"poly":[[-78,-48],[-74,-28],[-70,-30],[-70,-50],[-80,-62],[-86,-60]]},
	{"tint":"75654a","pattern":BALLAST,"soft":2.6,"poly":[[-84,-92],[-64,-98],[-56,-88],[-66,-74],[-82,-76]]},
	# Motor pool: oil-dark slabs and the fuel point.
	{"tint":"66645e","pattern":CONCRETE,"poly":[[76,48],[96,42],[97,56],[90,67],[81,66],[75,57]]},
	{"tint":"6f6b5f","pattern":YARD,"poly":[[95,-20],[110,-18],[116,-6],[96,-2]]},
	# Forecourts of the magazines and of the gate.
	{"tint":"6a5c48","pattern":BALLAST,"soft":2.,"poly":[[56,-46],[66,-42],[66,-30],[56,-30]]},
	{"tint":"6a5c48","pattern":BALLAST,"soft":2.,"poly":[[28,-58],[44,-50],[42,-44],[28,-51]]},
	{"tint":"74664c","pattern":BALLAST,"soft":2.,"poly":[[-28,12],[-14,20],[-14,26],[-28,27]]}]
var ENTRIES=[[-4,99.6],[-131,61.8],[-28,-104],[66.6,-99],[113,-7.6],[117.6,42.6],[-90,-99],[-104,84],[98,90],[107,-76],[20,-105.5],[-58,105]]
var HOLES=[[-62,2],[-76,-36],[-46,-56],[-20,-68],[8,-68],[64,-34],[46,24],[-22,22],[-42,-36],[36,-66],[74,-28],[72,24],[50,44],[22,46],[-34,42],[-84,30],[-58,96],[-96,64],[88,-54],[84,80],[108,60],[106,-34],[-26,-34],[32,2],[-74,-84],[54,-94]]
var POSTS=[[-84,-86],[107,79]]
var EVACS=[[-46,-94],[64,-60],[-94,30]]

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
	DISTRICTS[6].poly=cut(star,[[14,-90],[90,-90],[90,-24],[48,-22],[36,-32],[22,-42],[10,-44],[6,-56]])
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
	DISTRICTS[3].poly=cut(land,DISTRICTS[3].poly)
	GROUND.push_front({"tint":"6b5c42","pattern":BALLAST,"poly":outer+near})
	if relief.is_empty():dig(star)

static func cut(star,box):
	var parts=Geometry2D.intersect_polygons(star,PackedVector2Array(box.map(func(q):return Vector2(q[0],q[1]))))
	return Array(parts[0]).map(func(q):return [q.x,q.y])

# ---- relief ----------------------------------------------------------------
# The ditch and the shell holes, kept as heights on a grid of one metre.
const SIZE=Vector2i(261,241)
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
var LOT=[104.6,-16.4,2]
var SLOTS=[
	# Barrack huts along the west side of the yard.
	{"take":4,"ids":[24,24,30,27],"at":[[-22.6,-2.4,90,0],[-7.4,-15,-90,0],[-27,-25.6,90,0],[-7.6,-27.6,-90,0]]},
	{"take":2,"ids":[33,30],"at":[[37.6,3.2,180,0],[50.4,-21.6,-90,0]]},
	{"take":2,"ids":[31,33,15],"at":[[110,56,-90,0],[65.2,65.8,152,0],[104.4,-31,-90,0]]},
	{"take":3,"ids":[0,3,10,1],"at":[[-32,59,20,0],[-20,89.8,196,0],[38,67.4,186,0]]},
	{"take":7,"yard":true,"ids":[0,3,0,10,1,5,7,0],"at":[[-91,45,4,0],[-77.6,46.6,0,0],[-55.4,74.6,197,0],[-85,69,182,0],[-54.4,47.4,-70,0],[-43,94.4,184,0],[-66,96,180,0],[-86,97,180,0]]},
	{"take":2,"ids":[27,28,16],"at":[[-59.4,-83.4,42,0],[-77,-66,60,0]]},
	{"take":1,"ids":[27,28],"at":[[22,-102,0,0]]}]
var HALLS=[[106,6.6,88,9.,4.8],[89,83.4,3,10.,4.8],[93,-73,-38,6.6,4.2]]
var MARK=[32.6,-20,0]

# ---- places of the game ----------------------------------------------------
var CRATES=[[17,48],[-2,74]]
var SITES=[[-60,30],[-74,62],[-36,76],[-60,-22],[-50,-66],[24,-96],[72,-62],[96,-34],[82,24],[104,46],[44,62],[4,50],[-2,14],[34,-34],[-24,-2],[76,-18],[-100,76],[84,66]]
var PLACES=[[-26,24],[60,-44],[10,-72],[50,26],[-44,-34],[108,72],[-80,-54],[-101,28],[98,-84],[-20,92],[-6,-34],[46,-98],[78,38]]
var BLOCKS=[[-60,28],[90,-40],[-20,-24],[64,48],[-96,80],[-8,-92]]
var SHUT=[[-27,-104],[67,-98],[111,-7.4],[116,42.4],[-6,100]]

# Shell holes: x, y, radius.
const CRATERS=[[28,-96.4,3.],[42,-94,3.6],[50,-100,2.4],[80,-79,3.2],[84,-90,2.4],[102,-62,2.6],[-24,-96,2.8],[-6,-97,2.4],[76,2,3.],[72,14,2.4],[80,18,2.2],[30,42,2.8],[44,46,2.2],[-49,-4,2.2],[-38,46,2.4],[-60,-62,2.2],[24,28,2.2]]
# The screen of slabs around the motor pool and the second line in the north.
var SCREENS=[[[[95,-3],[96,-17],[94,-27]],[[18,5.]]],[[[73,70],[76,79]],[]],[[[93,14],[92,26]],[[5,4.]]],[[[104,33],[112,36],[117,36]],[]],[[[-8,-100],[2,-103]],[]],[[[54,-90],[46,-94]],[]]]
var ARMOUR=[[87,48.6,90,"tank",1],[87,54.4,90,"apc",0],[87.4,60.4,88,"army",1],[80,-49,-60,"tank",3],[31,-98.6,115,"tank",3],[-38.4,48,20,"apc",3],[99,-22,2,"army",1],[70,4,30,"apc",3],[33.4,-13.2,96,"mrap",1],[-72,-90,60,"army",2]]
var GUNS=[[10,-69.6,90],[50.4,21.6,-45],[-41.4,-36.6,152]]
var TOWERS=[[46,1.4,0.],[-19,22.6,-.2],[107,29,0.],[-2,-97.4,.1],[-73.4,-16,.3]]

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
	["graves",-78,74,0],["graves",-78.6,78.4,0],["graves",-65,76.6,0],["bench",-63,65.4,0],["laundry",-72,51.6,0],["laundry",-92,63,80],["laundry",-49,78,20],["crops",-86,43,0,[3.4,1.8]],["crops",-43,79,8,[4.4,1.8]],["crops",-25,86,8,[4.4,1.8]],["crops",-21,92,8,[4.4,1.8]],["crops",-31,91,8,[3.4,1.8]],["shed",-80.6,40.4,0],["shed",-38,99,180],["car",-44,58.6,20,"8a8a80"],["car",-79,63,-4,"8f3f30"],["car",-96,64,60,"9a7c3a"],["cart",-100,82,40],["bikes",-60,63.6,0],["mailbox",-73,53.6,0],["mailbox",-50,72.4,0],["boat",-105,68,40,"3f6a78"],["boat",-108,77,100,"9b4b34"],["boat",-101,36,20,"5b6b52"],["logs",-104,46,60],["trough",-93,81,0],["bench",-37,68,0],["bales",-6,92,0],["bales",-11,96,30],["tractor",-26,79,60],["swing",0,0,0],["graves",-52,90,0],["planter",-68,64.4,0],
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
var OPEN=[[0,0,5.],[12,-12,4.],[5,62,5.],[-68,-68,6.],[60,-94,6.],[84,30,5.],[-92,78,5.],[46,-14,5.]]
const FILL=[
	[["trap"],["stump"],["boulder"],["reeds","bush"],["crates"],["snag"],["wire",3],["reeds","bush"],["bags"],["reeds",[1.6,.8]],["snag"],["hesco",3]],
	[["oak"],["hedge",4.4],["reeds","bush"],["bench"],["oak"],["trough"],["logs"],["reeds","bush"],["crops",[3.4,1.8]],["bag"],["laundry"],["pine",4.4]],
	[["reeds",[1.6,.8]],["reeds","bush"],["boulder"],["crates"],["pine",4.4],["logs"],["pallets"],["oak"],["bag"],["stump"],["pine",3.4]],
	[["tyres"],["crates"],["pallets"],["spool"],["scrap"],["genset"],["hesco",3],["tank"],["barrier"],["container","5f6248"]],
	[["hesco",3],["bags"],["crates"],["shells"],["bag"],["barrier"],["bed"],["genset"]],
	[["crates"],["bench"],["bag"],["hesco",3],["laundry"],["bin"],["bags"],["pallets"]],
	[["shells"],["crates"],["pallets"],["hesco",3],["bags"],["bollard"],["crates"]]]
var FENCES=[
	["picket",2.9,[[-96,51],[-84,51.4]],[[5,3]]],["picket",2.9,[[-60,76],[-50,80]],[]],["hedge",4.4,[[-39,53],[-28,50]],[[4,4]]],["drystone",3.,[[-82,81.4],[-60,81.4]],[[9,4]]],["drystone",3.,[[-81.4,66],[-81.4,80]],[[6,4]]],["hedge",4.4,[[-74,90],[-56,92]],[[7,4]]],
	["picket",2.9,[[-22,81],[-8,84]],[[6,4]]],["wire",4.9,[[-30,40],[-14,46],[2,48]],[[14,5]]],["wire",4.9,[[34,64],[50,60]],[[7,5]]],["wire",4.9,[[-90,-74],[-72,-72]],[[9,5]]],["wire",4.9,[[-50,-100],[-60,-100]],[]],
	["wire",4.9,[[76,-30],[82,-14]],[[8,5]]],["wire",4.9,[[96,-52],[100,-44]],[]]]
# Red fuel drums, away from doors and from the landing.
var DRUMS=[[97.6,-8],[106,-4],[105,-5.4],[93,44.6],[82.4,50.4],[95.6,68],[80.6,75],[39,-47.4],[39.8,-46.8],[45,-31.4],[29,-56],[20,-30.4],[-14.4,-24],[-26,-14.4],[22.6,26],[23.4,25.4],[69,-2],[34,-90],[-53,-14],[-73,-38],[-66,-86],[-40,72.6],[84,-60]]
var OAKS=[[-97,56],[-61,85],[-74,86],[-50,56],[-40,50],[-80,34],[-94,20],[-30,64],[-20,56],[-8,56],[-2,62],[-26,102],[-48,100],[-70,34],[-74,24],[-102,52],[26,84],[34,70],[-66,-100],[-88,-80],[-40,82],[-105,40],[-14,64]]
var LAMPS=[[-94,60],[-74,60],[-52,62],[-32,72],[-8,78],[4,58],[17,36],[8,12],[-8,8],[-15,-20],[-13,-38],[12,-47],[36,-36],[46,-6],[74,-14],[92,-14],[96,6],[88,30],[70,48],[42,60],[104,42],[97,66],[78,66],[-58,20],[-60,-8],[-64,-34],[-58,-60],[-34,-90],[0,-94],[36,-91],[62,-78],[88,-40],[-94,80],[-66,89]]

func village(p):return p.x<30. and p.y>14. or p.x<-52.
func beyond(_p):return "pines"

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
	Pine.chapel(b,Vector2(-71,71.6),0.)
	Parts.well(b,Vector2(-63.6,71))
	Parts.bridge(b,Vector2(-107,61.2),Vector2(-133,62),5.2)
	Parts.jetty(b,Vector2(-77,-38),Vector2(-89.6,-40.5),2.8)
	for v in [[-96,-34],[-124,40],[-122,-60],[-140,66],[-104,-10],[-130,84]]:P.adrift(b,Vector2(v[0],v[1]),int(v[0]))
	for v in HALLS:P.hall(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),Vector2(v[3],v[4]))
	P.bund(b,Rect2(99,-13.4,12.6,7.))
	for v in ARMOUR:Parts.armour(b,v)
	for v in CRATERS:Parts.crater(b,v)
	for v in SCREENS:Parts.screen(b,v[0],v[1])
	for v in SHUT:Parts.gate(b,Vector2(v[0],v[1]))
	for v in DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	Pine.markers(b)

func edge(b):Parts.edge(b)
var SHOULDER=true
