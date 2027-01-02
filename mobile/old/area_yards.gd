extends RefCounted
# Life for ground the plans left bare. qa/bare.gd measured the open spots of
# every region, SPOTS keeps them in metres of the drawing, KINDS says what a
# district is, and SETS what people do in such a place. The seed picks the scene
# and its version. No scene comes twice within APART metres. One round of 18 m
# per district (ROUNDS) stays open for the fights and only gets a mark on the
# floor: ruts, chalk, ash.
const Sets=preload("res://old/area_yards_sets.gd")
const APART=52.
const SETS={
	"hospital":["triage","oxygen","queue","burnbin","wheelpark","washpoint","luggage","watercart","shrine","moving","barricade"],
	"home":["pool","grill","swings","moving","trampoline","digout","beds","shrine","chop","barricade","tarp"],
	"school":["desks","goal","swings","queue","wheelpark","tarp","shrine","luggage","longtable","barricade","digout"],
	"park":["longtable","goal","hearth","shrine","camp","tarp","swings","trunk","luggage","watercart","grill"],
	"farm":["beds","haycart","herd","chop","hives","coop","plough","well","watercart","hearth","digout"],
	"dock":["nets","pots","buoys","trestle","fishboxes","reels","spill","drums","luggage","pipes","tarp"],
	"army":["kitchen","nest","latrine","ammo","radio","kitrow","tentdown","drums","watercart","luggage","burnbin"],
	"works":["pipes","drums","reels","weld","manifold","spill","skip","mixer","compressor","latrine","hearth"],
	"street":["cafe","snacks","roadworks","shrine","luggage","barricade","spill","skip","queue","watercart","tarp"],
	"shop":["snacks","cafe","spill","queue","luggage","barricade","skip","moving","tarp","grill","roadworks"],
	"site":["mixer","roadworks","skip","pipes","reels","latrine","weld","compressor","spill","survey","drums"],
	"camp":["tarp","hearth","watercart","luggage","queue","tentdown","latrine","kitchen","shrine","burnbin","washpoint"],
	"wood":["trunk","carcass","camp","survey","hearth","chop","digout","drone","hives","tentdown"],
	"moor":["survey","carcass","drone","sensors","digout","herd","trunk","tentdown","nest","camp"],
	"marsh":["nets","trestle","trunk","pots","carcass","watercart","camp","survey","fishboxes"],
	"lab":["decon","dewars","cages","sensors","oxygen","burnbin","queue","reels","manifold","spill","triage"],
	"wine":["press","barrels","longtable","beds","haycart","well","chop","hives","coop","grill"],
	"mine":["orecart","cores","compressor","pipes","drums","weld","reels","hearth","survey","latrine"],
	"brood":["nestling","dragged","cages","carcass","tentdown","luggage","nestling","dragged","burnbin"],
	"bunker":["mushrooms","kitrow","manifold","reels","tarp","queue","drums","weld","desks","hearth"]}
const MARKS={
	"soil":["ruts","trail","landing","ash","drag","casings"],
	"hard":["slabs","skids","chalk","drag","landing","casings","trail"],
	"child":["pitch","chalk","trail","ash"]}
const CHILD=["home","school","park","shop"]
# What is left of a boundary behind some of them. A row is a prop, a word a bay
# of area_plots.gd.
const EDGE={"hospital":"mesh","home":["picket"],"park":["hedge",4.4],"farm":"pen","dock":"mesh","army":"wire","works":"palisade","street":"bollard","shop":"bollard","site":"mesh","camp":"mesh","wood":"pen","moor":"wire","marsh":"pen","lab":"mesh","wine":"stone","mine":"palisade"}
# By district. The first word stands for every district that is not named.
const KINDS={
	0:["home",{"HILL SCHOOL":"school","CORNER SHOPS":"shop","NEW PLOTS":"site","WILLOW PARK":"park","SEALED STREET":"camp","FIRE HOUSE":"street"}],
	1:["street",{"BROKEN METRO":"site","GLASS PLAZA":"shop","FALLEN TOWER":"camp","CRANE YARD":"site"}],
	2:["hospital",{"NURSES' HOMES":"home","COLD STORE":"lab","PHARMACY STREET":"street","CHAPEL GARDEN":"park"}],
	3:["shop",{"LOADING STREET":"works","SUNKEN DECK":"camp","CART FORT":"camp","GARDEN CENTRE":"farm","LAST ORDERS":"street"}],
	4:["school",{"DORM COURT":"home","BOTANY LABS":"lab","UNION ROW":"street","THE SIT-IN":"camp","THE QUAD":"park"}],
	5:["camp",{"BREACH FIELD":"army","WARDEN'S HILL":"home","WORKSHOPS":"works","INFIRMARY":"hospital","SALLY PORT":"army","THE FAN":"site"}],
	6:["works",{"WORKERS' YARD":"home","ORE YARD":"mine","SLAG PITS":"mine"}],
	8:["dock",{"HARBOUR SQUARE":"camp","CUSTOMS GATE":"army","COLD STORE":"lab","FUEL JETTY":"works"}],
	10:["street",{"CHECKPOINT":"army","NOISE WALL":"camp","RIG CIRCLE":"works","SALT DEPOT":"site","REST AREA":"park","THE PILE-UP":"site"}],
	11:["works",{"LOW LAKE":"marsh","BOAT CLUB":"dock","HATCHERY":"dock","WORKERS' VILLAGE":"home","FLOOD MEADOW":"farm"}],
	12:["wood",{"PINE SAWMILL":"works","RANGER POST":"camp","HOLLOW LANE":"farm","ANTLER LODGE":"park"}],
	13:["farm",{"GRAIN ELEVATOR":"works","MACHINE YARD":"works"}],
	14:["marsh",{"CHURCH GREEN":"farm","PUMP HOUSE":"works","PEAT CUTTINGS":"mine"}],
	15:["mine",{"MINERS' ROW":"home","SAINT'S YARD":"park","CRUSHER PLANT":"works"}],
	17:["home",{"RED FIELD":"wood","LOOKOUT ROCK":"wood","BLACK WOOD":"wood","FIRE BREAK":"camp","LAST PUMP":"street","SHELTER":"camp","SAWMILL":"works","GREEN HOLLOW":"park"}],
	18:["moor",{"OPERATIONS":"army","POWER YARD":"works","WHITE BALLS":"lab","CREW STREETS":"home"}],
	19:["army",{"MARRIED QUARTERS":"home","FERRY LANDING":"dock","SIX LANES":"camp"}],
	20:["moor",{"MOTOR COURT":"army","VIVARIUM":"lab","COLD STORE":"lab","STAFF VILLAGE":"home","GATE ONE":"army","GLASSHOUSES":"farm","SLED RANGE":"lab"}],
	21:["lab",{"VERGE":"moor","FURNACE HILL":"works","GLASS HOUSES":"farm","STAFF HOMES":"home","WATER WORKS":"works","QUARANTINE":"hospital"}],
	22:["works",{"COOLING TOWERS":"moor","ATOM TOWN":"home","EVACUATION PLAZA":"camp"}],
	23:["works",{"VERGE":"moor","HEAD OFFICE":"street","WORKERS BLOCKS":"home","QUAY":"dock","TEST COURSE":"lab"}],
	24:["army",{"PINE BELT":"wood","GARRISON STREETS":"home"}],
	25:["bunker",{}],
	26:["hospital",{"CLEARED STRIP":"army","SEALED STREETS":"home","HOPE PARK":"park","THE BREACH":"army"}],
	27:["army",{"THE STEPPE":"moor","CREW VILLAGE":"home","FUEL FARM":"works","TEST STAND":"works","IMPACT":"moor"}],
	28:["brood",{"OLD TOWN":"home","SCHOOL":"school","FERRY QUAY":"dock","LAKE END":"home","SEED FIELDS":"farm","THE BURN LINE":"army"}],
	32:["wine",{"PIAZZA":"street","OLD LANES":"home","CYPRESS REST":"park"}]}
const BURNT={0:["BURNT ROW"],17:["RED FIELD","TOWN SQUARE","MAPLE COURT","BLACK WOOD","LOOKOUT ROCK","SAWMILL"]}
const SPOTS={
	0:[[114,-26],[-130,66],[63,-91],[100,7],[116,12],[123,19],[106,32],[-17,47],[63,-78],[41,59],[101,-83],[120,3]],
	1:[[-150,12],[143,-12],[-103,3],[155,90],[-98,-73],[-83,-1],[156,-63],[142,1],[152,-50],[78,-67],[92,-67],[-95,-127],[104,-66],[64,-65],[-41,-67],[-48,-20],[-128,2],[-93,43],[11,-70],[34,-107],[-127,-98],[-127,-87],[-14,-67],[90,-46],[107,-46],[158,-16],[-55,-2],[-67,80],[-127,90],[138,92],[-118,103],[0,-119],[-31,-110],[11,-29],[-72,1],[-86,-106],[-53,10],[-12,-16],[-127,50],[142,-48],[-94,-2],[80,-45],[145,-72],[-4,-68],[23,-30],[105,-18],[94,-17],[-26,82],[-77,103],[89,105],[-55,127],[-45,127],[-35,127]],
	2:[[-64,-141],[7,71],[18,53],[-85,-148],[63,-67],[-90,95],[-9,81],[-17,-77],[46,-65],[-93,-139],[8,88],[-124,-18],[-136,-128],[38,-9],[46,3],[-76,-136],[-119,21],[46,-160],[-156,-107],[126,-66],[25,-45],[-162,-91],[-61,-64],[-148,-12],[30,-151],[-91,-41],[124,-7],[-65,-160],[129,-141],[-47,-89],[-113,-57],[-23,-25],[-33,-144],[37,-139],[37,62],[108,-6],[118,-148],[21,-146],[-133,-28],[-126,-104],[143,-70],[-22,9],[9,61],[1,80],[125,-50],[-118,-134],[-97,-86],[-22,-51],[-40,-50],[102,-43],[-23,-41],[-93,-22],[-163,-18],[-92,0],[-68,14],[91,32],[18,40]],
	3:[[-166,-56],[40,-64],[-74,-41],[-50,-65],[-35,-65],[-3,-63],[86,-52],[28,119],[-27,118],[-148,8],[28,-62],[85,-37],[-72,-29],[-41,21],[54,21],[-71,-52],[-147,-71],[-83,-109],[62,-30],[-157,-6],[-30,21],[39,21],[65,21],[151,74],[67,-11],[-56,41],[69,42],[-70,116],[78,64],[49,-69],[47,-92],[-122,-110],[61,-110],[84,-110],[109,-72],[7,-68],[25,-27],[-76,-19],[154,9],[154,38],[-36,43]],
	4:[[-89,104],[-58,81],[-39,-46],[-107,107],[38,-38],[-136,88],[-73,-43],[-90,74],[-120,106],[90,-71],[-37,-58],[-102,18],[-59,59],[-76,-116],[-28,-6],[-78,71],[24,-5],[-62,92],[-70,-65],[-138,76],[-38,109],[10,-69],[-141,16],[-169,53],[127,-13],[120,-140],[154,30],[158,80],[-78,103],[82,26],[-128,65],[-24,69],[-68,76],[-16,90],[52,-103],[-67,101],[-73,-97],[37,-57],[-120,18],[-132,100],[-66,-109],[-153,-96],[-138,-41],[147,97],[-110,-107],[80,-72],[-17,-69],[35,-68],[-157,-61],[47,35]],
	5:[[-85,5],[-12,-16],[38,-46],[16,-20],[-34,108],[138,-57],[32,-14],[-40,-13],[77,-80],[67,-121],[-76,-2],[71,-134],[81,4],[-84,-137],[76,14],[124,67],[16,-52],[94,29],[-52,-30],[-59,38],[-116,106],[14,10],[-88,-97],[-42,-27],[-102,-134],[-96,-87],[-96,40],[-52,-117],[-134,-58],[-91,-58],[5,-51],[-138,-34],[27,-29],[-119,-19],[8,-14]],
	6:[[-5,-127],[-52,113],[-70,-116],[84,-48],[-146,68],[-145,19],[-110,35],[55,-47],[-48,34],[-95,68],[-52,-116],[-72,-128],[-41,-40],[-53,127],[-22,104],[-92,-115],[2,-72],[-17,118],[142,-64],[-42,71],[75,-113],[25,-95],[6,-28],[-50,-137],[-39,-27],[-18,-4],[-100,-64],[-8,131],[131,-112],[-41,-125],[36,-10],[-64,45],[49,72],[-139,77],[-103,118],[-2,47],[-38,61],[-19,43],[-11,-117],[-138,5],[-151,28],[4,37],[-137,50],[-81,-134],[-117,-43],[40,32],[120,113],[79,129],[92,-104],[-106,14],[-127,18],[-158,42],[-102,47],[29,61],[-6,-137],[87,-138],[42,-109],[-38,-62],[-51,6],[-15,7],[-40,40],[94,77],[-61,82],[-95,93],[-85,117],[36,-143]],
	8:[[-20,118],[-154,-7],[-147,-102],[80,-62],[129,91],[-82,-28],[-130,-13],[-91,-1],[-49,24],[-154,-86],[-157,-64],[-73,-7],[-18,50],[-15,106]],
	10:[[-7,35],[152,-66],[-83,25],[45,22],[-58,30],[-24,-115],[1,-24],[-36,96],[-65,-113],[39,-55],[-34,-32],[48,59],[-70,91],[72,-71],[163,-65],[14,44],[120,-138],[3,-84],[70,-126],[-137,54],[-114,103],[26,-89],[47,-30],[-17,35],[-126,42],[-95,66],[-81,90]],
	11:[[32,78],[-52,-3]],
	12:[[-150,-98],[-10,36]],
	13:[[59,-76],[-2,77],[-94,-44],[36,7],[68,-74],[-104,43],[57,127]],
	14:[[103,99],[-4,-5],[59,-2],[-68,47],[-71,6],[-120,-15],[-6,8],[-146,-25],[-158,-47],[-158,-36]],
	15:[[32,-6],[148,-14],[3,-86],[143,-42],[15,63],[-84,0],[53,-30],[-88,9],[35,76],[-99,109]],
	17:[[47,93],[-143,-80],[110,80],[113,121]],
	18:[[0,-65],[-32,-73],[50,96],[-101,-82]],
	19:[[-12,-75],[-36,3],[31,-66],[-41,12],[24,118],[-46,-91],[-10,-65],[1,-83],[47,37],[18,-82],[58,38],[107,126],[15,103],[-78,133]],
	20:[[24,-95],[157,40],[2,-13],[120,6],[138,26],[-52,47],[3,-91],[-38,-42],[-14,13],[32,-58],[-47,75],[17,-89],[-8,-70]],
	21:[[-61,72],[-22,-59],[-39,7],[35,7],[-29,113]],
	22:[[41,13],[-140,7],[-95,109],[-118,-63],[-108,-54]],
	23:[[-116,-5],[92,-55],[83,-103],[111,-92],[152,-48],[111,41],[86,112]],
	24:[[2,-75],[62,-10]],
	25:[[74,-103],[28,-107],[-16,-109],[8,-115],[17,-114]],
	26:[[99,-83],[-9,-41],[-1,11],[-60,-62],[-162,79]],
	27:[[-11,0],[-99,-85],[148,45],[-88,51],[-112,-85],[71,111]],
	28:[[-82,-117],[13,-52],[-149,1],[134,105],[-37,-81],[25,-30],[27,-7],[-29,-121],[-141,-60],[-11,2],[-137,-82],[-155,-43],[-19,-8],[-59,84]],
	32:[[-163,-26],[-153,-63],[11,-6],[151,-41],[-140,-34],[-22,-16]]}
const ROUNDS={
	0:[],
	1:[[-35,-46],[-150,39],[-140,-31],[28,-75],[155,-85],[69,-9],[-83,118],[155,54]],
	2:[[20,13],[-53,8],[-151,-29],[68,-154],[105,-83],[-141,19]],
	3:[[-47,118],[-106,-109],[-156,-23],[125,-73],[-79,57],[-142,56],[82,102]],
	4:[[-109,-10],[-52,-68],[66,-64],[-120,-26],[118,-28],[-169,70],[4,84],[132,17]],
	5:[[-105,26],[-114,-123],[-82,49],[-56,-49],[42,-66],[56,-50],[85,-121]],
	6:[[-93,25],[-95,-84],[-12,-39],[-9,-19],[43,-33],[96,129],[145,38]],
	8:[[-113,-12],[-125,55],[-63,53],[114,72],[94,-12]],
	10:[[-20,51],[-178,6],[-114,-63],[5,-124],[96,-56],[78,-50],[71,76],[-101,31]],
	11:[[-174,16]],
	12:[],
	13:[[-60,-78],[-105,127],[-145,8]],
	14:[],
	15:[[0,-1]],
	17:[],
	18:[],
	19:[[59,2]],
	20:[],
	21:[],
	22:[],
	23:[[-125,-53]],
	24:[[-162,42]],
	25:[],
	26:[],
	27:[],
	28:[],
	32:[[15,-80]]}

static func kind(id,name):return KINDS[id][1].get(name,KINDS[id][0])

# Regions fill() of area_build.gd leaves half empty: scenes come first there. The
# others only get what fits once it is through.
const EMPTY=[1,2,3,4,5,6,8,10]

# `b` is the builder in area_build.gd. Called before and after its fill().
static func furnish(b,early):
	var id=b.area.id
	if (id in EMPTY)!=early or not KINDS.has(id) or not SPOTS.has(id):return
	var dice=RandomNumberGenerator.new()
	dice.seed=hash([b.arena.layout_seed,id,"yards"])
	var stood=[]       # [scene, place]
	var fences=[]
	var units=[]
	var drums=b.arena.barrels.size()
	var mouths=b.area.mouths()
	for v in ROUNDS.get(id,[]):
		var p=b.area.to(Vector2(v[0],v[1]))
		var d=b.area.district(p)
		var list=MARKS["child" if kind(id,d.get("name","")) in CHILD and dice.randf()<.6 else ("soil" if d.pattern in [0,5] else "hard")]
		set_up(b,list,p,.8,dice,stood,units,[])
	for v in SPOTS[id]:
		var p=b.area.to(Vector2(v[0],v[1]))
		var what=kind(id,b.area.district(p).get("name",""))
		var at=set_up(b,SETS[what],p,2.4,dice,stood,units,mouths)
		# One stretch of fence in view at a time; more look like stage scenery.
		if at and EDGE.has(what) and dice.randf()<.5 and fences.all(func(q):return q.distance_to(at[0])>44.):
			fences.append(at[0])
			edge(b,EDGE[what],at,dice)
	b.arena.set_meta("yards",stood)     # for qa
	for d in b.arena.barrels.slice(drums):clear_of_walls(b,d)
	if units:
		var node=preload("res://old/area_yards_react.gd").new()
		node.arena=b.arena
		node.units=units
		b.arena.add_child(node)

# A drum set down before the fence beside it moves out of the boards.
static func clear_of_walls(b,d):
	for turn in 3:
		var hit=false
		for w in b.arena.walls:
			if d[0].distance_squared_to(w[0])>w[2].length_squared()+9.:continue
			var local=(d[0]-w[0]).rotated(w[1])
			var span=w[2]+Vector2.ONE*.42
			if absf(local.x)>=span.x or absf(local.y)>=span.y:continue
			hit=true
			if span.x-absf(local.x)<span.y-absf(local.y):local.x=span.x+.02 if local.x>=0. else -span.x-.02
			else:local.y=span.y+.02 if local.y>=0. else -span.y-.02
			d[0]=w[0]+local.rotated(-w[1])
		if not hit:break
	d[1].position.x=d[0].x
	d[1].position.z=d[0].y

static func set_up(b,list,p,stray,dice,stood,units,mouths):
	var deck=list.duplicate()      # a constant is read-only
	for i in range(deck.size()-1,0,-1):
		var j=dice.randi_range(0,i)
		var swap=deck[i]
		deck[i]=deck[j]
		deck[j]=swap
	# What stands far away or nowhere yet comes first.
	var near=func(name):
		var best=APART
		for v in stood:
			if v[0]==name:best=minf(best,v[1].distance_to(p))
		return best
	# A third one of a kind waits until most others had their turn.
	var often=func(name):return stood.filter(func(v):return v[0]==name).size()
	var most=stood.size()/8
	var rank=deck.filter(func(name):return often.call(name)<=most).map(func(name):return [near.call(name),name])
	rank.sort_custom(func(a,c):return a[0]>c[0]+.01)
	var road=b.area.near_road(p)
	# In line with the street, its front towards it more often than not.
	var yaw=-road.dir.angle()
	if (road.p-p).dot(b.front(yaw))<0.:yaw+=PI
	yaw+=[0.,0.,0.,PI*.5,-PI*.5][dice.randi_range(0,4)]+dice.randf_range(-.24,.24)
	var n=dice.randi_range(0,11)
	for row in rank.slice(0,5):
		if row[0]<26.:return null
		var size=Sets.SIZE[row[1]]
		for k in 7:
			var q=p+Vector2.from_angle(k*2.4+n)*stray*sqrt(k/6.)
			if not room(b,q,yaw,size,mouths):continue
			var d=b.area.district(q)
			Sets.draw(row[1],b,q,yaw,n,BURNT.get(b.area.id,[]).has(d.get("name","")),units)
			stood.append([row[1],q])
			return [q,yaw,size]
	return null

# A few metres of fence behind a scene, never closed.
static func edge(b,what,at,dice):
	var half=at[2][0]+dice.randf_range(-.4,1.6)
	var z=-at[2][1]-.55
	var ends=[at[0]+Vector2(-half,z).rotated(-at[1]),at[0]+Vector2(half,z).rotated(-at[1])]
	if what is String:
		preload("res://old/area_plots.gd").fence(b,what,ends.map(func(q):return [q.x,q.y]),[],.8)
		return
	var wide=b.taken(what)[0]*2.
	for k in int(half*2./wide):
		var q=ends[0].lerp(ends[1],(k+.5)/int(half*2./wide))
		if dice.randf()<.8 and b.area.inside(q) and b.area.road_gap(q)>.8:b.add(what,q,at[1],.05)

static func room(b,p,yaw,size,mouths):
	var half=Vector2(size[0],size[1])
	var mark=size.size()>2
	for v in mouths:
		if v.distance_to(p)<half.x+1.6:return false
	# Most places fail on what already stands there, so that is asked first.
	if not mark and not b.open(p,[half.x,half.y],yaw,.5):return false
	var high=b.area.height(p)
	for x in [-1,0,1]:
		for z in [-1,0,1]:
			var q=p+(half*Vector2(x,z)).rotated(-yaw)
			if not b.area.inside(q) or b.area.road_gap(q)<(.3 if mark else 1.1) or absf(b.area.height(q)-high)>.1 or b.wet(q):return false
	return true
