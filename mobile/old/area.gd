extends RefCounted
# A map as a real piece of ground: an outline made by the place, roads that
# fork and loop, and several districts with a ground of their own. Regions that
# have a plan here use it in layout 6. All others keep the straight street.
# Everything is in world metres. A yaw of 0 faces +y, towards the camera.
const Road=preload("res://old/district.gd")
# Loaded when first needed, so one plan being edited cannot stop the others.
const PLANS={25:"res://old/area_bunker.gd",26:"res://old/area_quarantine.gd",27:"res://old/area_missile.gd",32:"res://old/area_vesper.gd",11:"res://old/area_spillway.gd",17:"res://old/area_ashland.gd",18:"res://old/area_relay.gd",20:"res://old/area_blacksite.gd",21:"res://old/area_lab.gd",23:"res://old/area_drone.gd",24:"res://old/area_depot.gd",28:"res://old/area_hive.gd",1:"res://old/area_zero.gd",2:"res://old/area_clinic.gd",3:"res://old/area_mall.gd",5:"res://old/area_prison.gd",6:"res://old/area_iron.gd",10:"res://old/area_toll.gd",14:"res://old/area_marsh.gd",15:"res://old/area_pit.gd",16:"res://old/area_snow.gd",30:"res://old/area_mesa.gd",31:"res://old/area_strand.gd",0:"res://old/area_suburb.gd",4:"res://old/area_campus.gd",7:"res://old/area_fill.gd",8:"res://old/area_dock.gd",9:"res://old/area_rail.gd",12:"res://old/area_pine.gd",13:"res://old/area_silos.gd",19:"res://old/area_fort_wide.gd",29:"res://old/area_dawn.gd",22:"res://old/area_reactor_wide.gd"}
# Plans that grew after runs were saved on them. A run keeps the plan of the frame
# it began with, so what was wrecked and where one stood still fit: [frame, plan].
const GROWN={29:[4,"res://old/area_dawn_grand.gd"],30:[5,"res://old/area_mesa_grand.gd"]}
enum {TAR,SOIL,PAVE}
enum {GRASS,SLAB,COBBLE,CONCRETE,PLANK,BALLAST,STEEL,YARD}
const STEP=.7
const REACH=3.2
const SHEET=Vector2(308,294)
const FINE=.5
const MARGIN=44.     # ground painted beyond the outline
var sheet=SHEET      # what the plan needs, see measure()
var pitch=STEP
var detail=FINE
var limit=180.       # no ground lies farther from the middle
static var swap={}   # a draft in the place of a plan, for tests only
var frame=3          # of the run, see GROWN
static var laid_out={}
static var made={}   # finished sheets per region, the ground never changes
var id=-1
var plan
var arena
var rng=RandomNumberGenerator.new()
var shapes=[]        # polygons one can stand in: the land, then decks and bridges
var bounds=Rect2()
var drawing=Rect2()  # the same before it is turned
var roads=[]         # {ground, half, points, name}
var net=AStar2D.new()
var gates=[]         # net ids where a road leaves the map
var size=Vector2i.ZERO
var bytes=PackedByteArray()
var entries=[]
var posts=[]
var places=[]        # caches on open ground, {pos, kind}
var crates=[]        # two crates by the road
var shut=[]          # where the seed closed a road
var works=[]         # eight field sites, [point, yaw]
var build
var missed=[]        # pieces that found no room, for the tests
var cells={}         # walls by square, for quick lookups
var cover={}         # on maps with hills: middle of a low wall, ground one must stand on to fire over it
var filed=[0,null]

# From the drawing to the world, and back.
func to(p):return p.rotated(plan.TURN)
func back(p):return p.rotated(-plan.TURN)

func start_point():return Vector2(plan.START[0],plan.START[1])

# The frame a save was begun with: 1 knew the Dry Dock only, 2 Black Pine as
# well, 3 every region with a plan.
static func known(map,frame):return frame>=(1 if map==8 else (2 if map==12 else 3)) and (PLANS.has(map) or swap.has(map))

static func plan_of(id_,frame_):return swap[id_] if swap.has(id_) else (GROWN[id_][1] if GROWN.has(id_) and frame_>=GROWN[id_][0] else PLANS[id_])

# While one still chooses where to go, the ground of the regions on offer is
# painted on a thread of its own and put on the disk, where start() finds it.
static var painter
const NOW=5          # the frame of every run that begins today
static func ahead(ids,frame_=NOW):
	settle()
	var list=[]
	for i in ids:
		if not known(i,frame_):continue
		load(plan_of(i,frame_))
		list.append(i)
	if list.is_empty():return
	painter=Thread.new()
	painter.start(func():
		for i in list:
			var draft=load("res://old/area.gd").new()
			draft.frame=frame_
			draft.prepare(i),Thread.PRIORITY_LOW)
static func settle():
	if painter:painter.wait_to_finish()
	painter=null

# The same steps as start() and terrain.spread(), without a scene. The shared
# lists belong to the main thread and are not touched here.
func prepare(id_):
	id=id_
	plan=load(plan_of(id,frame)).new()
	lay()
	drawing=bounds
	measure()
	size=Vector2i(ceili(sheet.x/pitch),ceili(sheet.y/pitch))
	var row
	if not FileAccess.file_exists(sheet_file()):
		row=bake()
		pack(row)
	else:row=unpack()
	plan.turn()
	lay()
	var grid=preload("res://old/terrain.gd").grid_of(self)
	# The step is given in full: the vector keeps half its digits, and the file's name hangs on it.
	if row:folds(int(grid.x),int(grid.y),64./preload("res://old/terrain.gd").TILE,row[1])

func start(a):
	settle()
	arena=a
	id=a.region
	var path=plan_of(id,frame)
	# Two sizes of one region never share their finished sheets.
	if laid_out.get(id,path)!=path:
		made.erase(id)
		preload("res://old/terrain.gd").reliefs.erase(id)
	laid_out[id]=path
	plan=load(path).new()
	rng.seed=a.layout_seed*613+id*31+5
	lay()
	drawing=bounds
	sheets()
	plan.turn()
	lay()
	link()
	close()
	crates=plan.CRATES.map(func(q):return roadside(Vector2(q[0],q[1]),1.5)[0])
	entries=plan.ENTRIES.map(func(q):return Vector2(q[0],q[1]))
	posts=plan.POSTS.map(func(q):return Vector2(q[0],q[1]))

func lay():
	roads.clear()
	stretches=[]
	near={}
	wider={}
	quarters=[]
	shapes=plan.shapes().map(func(v):return PackedVector2Array(v.map(func(q):return Vector2(q[0],q[1]))))
	bounds=Rect2(shapes[0][0],Vector2.ZERO)
	for s in shapes:
		for p in s:bounds=bounds.expand(p)
	for r in plan.ROADS:
		var points=r[3].map(func(q):return Vector2(q[0],q[1]))
		roads.append({"name":r[0],"ground":r[1],"half":r[2],"points":smooth(points)})
		var box=Rect2(points[0],Vector2.ZERO)
		for p in roads.back().points:box=box.expand(p)
		roads.back()["box"]=box

# A rounded line through the points, about three metres between samples.
static func smooth(points):
	var out=PackedVector2Array([points[0]])
	for i in points.size()-1:
		var a=points[i-1] if i else points[0]*2.-points[1]
		var d=points[i+2] if i+2<points.size() else points[i+1]*2.-points[i]
		var n=maxi(1,int(points[i].distance_to(points[i+1])/3.))
		for k in n:out.append(points[i].cubic_interpolate(points[i+1],a,d,(k+1.)/n))
	return out

# ---- roads as a graph ------------------------------------------------------
func link():
	var first=[]
	for r in roads:
		first.append(net.get_point_count())
		for i in r.points.size():
			net.add_point(first.back()+i,r.points[i])
			if i:net.connect_points(first.back()+i-1,first.back()+i)
	for i in roads.size():
		for e in [0,roads[i].points.size()-1]:
			var p=roads[i].points[e]
			var best=-1
			var far=9.
			for j in roads.size():
				if j==i:continue
				for k in roads[j].points.size():
					var d=roads[j].points[k].distance_to(p)
					if d<far:
						far=d
						best=first[j]+k
			if best>=0:net.connect_points(first[i]+e,best)
			elif roads[i].half>2.9:gates.append(first[i]+e)

# The seed shuts one gate and one road inside. The net is cut there.
func close():
	for list in [plan.SHUT,plan.BLOCKS]:
		var v=list[rng.randi_range(0,list.size()-1)]
		var i=net.get_closest_point(Vector2(v[0],v[1]))
		shut.append(net.get_point_position(i))
		gates.erase(i)
		net.set_point_disabled(i)

# The road under or beside a point: {p, dir, gap, half, road}. The gap is
# measured from the kerb and is negative on the road itself.
func near_road(p,least=0.):
	var best={"gap":INF}
	var gap:=INF
	var point:Vector2=p
	var win=null
	for v in lines(point,least):
		var d:float=Geometry2D.get_closest_point_to_segment(point,v[0],v[1]).distance_to(point)-v[2]
		if d<gap:
			gap=d
			win=v
	if win:best={"gap":gap,"p":Geometry2D.get_closest_point_to_segment(point,win[0],win[1]),"dir":win[0].direction_to(win[1]),"half":win[2],"road":win[3]}
	return best

# The stretches of road that can be the nearest one somewhere in a square of
# eight metres. Each square is worked out when it is first asked for.
var stretches=[]
var near={}
var wider={}     # the same for squares of 32 and 128 metres, the small ones pick from them
func lines(p:Vector2,least):
	var c:=Vector2i((p/8.).floor())
	var key:=Vector3(c.x,c.y,least)
	var out=near.get(key)
	if out==null:
		out=pick(p,least,8.)
		near[key]=out
	return out

func pick(p:Vector2,least,wide:float):
	var from=stretches
	if wide<100.:
		var big:float=wide*4.
		var c:=Vector2i((p/big).floor())
		var key:=Vector4(c.x,c.y,least,big)
		if not wider.has(key):wider[key]=pick(p,least,big)
		from=wider[key]
	elif stretches.is_empty():
		for r in roads:
			for i in r.points.size()-1:stretches.append([r.points[i],r.points[i+1],float(r.half),r])
		from=stretches
	var mid:=((p/wide).floor()+Vector2(.5,.5))*wide
	var gaps:=PackedFloat32Array()
	var best:=INF
	for v in from:
		var d:float=INF if v[3].half<least else Geometry2D.get_closest_point_to_segment(mid,v[0],v[1]).distance_to(mid)-v[2]
		gaps.push_back(d)
		best=minf(best,d)
	var out=[]
	# Half the diagonal, there and back, and a little for rounding. A large square
	# also has to hold what its small ones may take on top of that.
	var more:float={8.:11.4,32.:57.,128.:240.}[wide]
	for i in gaps.size():
		if gaps[i]<=best+more and gaps[i]<INF:out.append(from[i])
	return out

func road_gap(p):
	var gap:=INF
	var point:Vector2=p
	for v in lines(point,0.):gap=minf(gap,Geometry2D.get_closest_point_to_segment(point,v[0],v[1]).distance_to(point)-v[2])
	return gap

func way(a,b):
	return net.get_point_path(net.get_closest_point(a),net.get_closest_point(b))

# A stretch of road as one line, with metres along it and across it.
class Lane:
	var points
	var marks=[0.]
	var hi=0.
	func _init(line):
		points=line
		for i in range(1,points.size()):marks.append(marks.back()+points[i-1].distance_to(points[i]))
		hi=marks.back()
	func seat(x):
		var i=clampi(marks.bsearch(x)-1,0,maxi(0,points.size()-2))
		return i
	func dir(x):
		var i=seat(x)
		return points[i].direction_to(points[i+1])
	func at(x,y=0.):
		var i=seat(x)
		var d=points[i].direction_to(points[i+1])
		return points[i]+d*(x-marks[i])+Vector2(-d.y,d.x)*y
	func yaw(x):return -dir(x).angle()
	func find(p):
		var best=INF
		var out=0.
		for i in points.size()-1:
			var q=Geometry2D.get_closest_point_to_segment(p,points[i],points[i+1])
			if q.distance_to(p)<best:
				best=q.distance_to(p)
				out=marks[i]+points[i].distance_to(q)
		return out

# From every gate to the point, and on past it for as long as the road runs.
func lanes(p):
	var out=[]
	var goal=net.get_closest_point(p)
	for g in gates:
		if g==goal:continue
		var line=net.get_point_path(g,goal)
		if line.size()<4:continue
		var old=line[line.size()-2]
		var here=goal
		for k in 5:
			var next=-1
			var turn=.5
			for v in net.get_point_connections(here):
				var d=net.get_point_position(here).direction_to(net.get_point_position(v)).dot(old.direction_to(net.get_point_position(here)))
				if d>turn:
					turn=d
					next=v
			if next<0:break
			old=net.get_point_position(here)
			here=next
			line.append(net.get_point_position(here))
		out.append(Lane.new(line))
	return out

# The road a point stands on, both ways.
func street(p):
	var near=near_road(p,2.9)
	return Lane.new(near.road.points)

# ---- ground one can stand on -----------------------------------------------
func inside(p):
	for s in shapes:
		if Geometry2D.is_point_in_polygon(p,s):return true
	return false

func hold(p):
	if inside(p):return p
	var best=p
	var far=INF
	for s in shapes:
		for i in s.size():
			var q=Geometry2D.get_closest_point_to_segment(p,s[i],s[(i+1)%s.size()])
			if q.distance_squared_to(p)<far:
				far=q.distance_squared_to(p)
				best=q
	return best

func edge_gap(p):return hold(p).distance_to(p)

# Distance to the outline, positive on the walkable side.
func room(p):
	var far=INF
	for s in shapes:
		var own=INF
		for i in s.size():own=minf(own,Geometry2D.get_closest_point_to_segment(p,s[i],s[(i+1)%s.size()]).distance_to(p))
		if not Geometry2D.is_point_in_polygon(p,s):own=-own
		far=own if far==INF else maxf(far,own)
	return far

var base={}
func ground(turn,cell):
	if base.is_empty():raster(base,turn,cell)
	return base

# Navigation cells inside the outline, filled row by row.
func raster(out,turn,cell):
	for s in shapes:
		var poly=[]
		var lo=INF
		var hi=-INF
		for p in s:
			poly.append(p.rotated(-turn)/cell)
			lo=minf(lo,poly.back().y)
			hi=maxf(hi,poly.back().y)
		for y in range(ceili(lo),floori(hi)+1):
			var cuts=crossings(poly,y)
			for i in range(0,cuts.size()-1,2):
				for x in range(ceili(cuts[i]),floori(cuts[i+1])+1):out[Vector2i(x,y)]=null

static func crossings(poly,y):
	var cuts=[]
	for i in poly.size():
		var a=poly[i]
		var b=poly[(i+1)%poly.size()]
		if (a.y<=y)!=(b.y<=y):cuts.append(a.x+(b.x-a.x)*(y-a.y)/(b.y-a.y))
	cuts.sort()
	return cuts

func height(p):return plan.height(back(p))

# Walls near a point. New ones are filed at once and a removal files them all
# again. Vehicles move theirs, so a fresh copy also grows a few walls per call.
var renewed={}
var turnover=0
func walls(p):
	var list_=arena.walls
	var n=list_.size()
	if n<filed[0] or n and filed[0] and not is_same(list_[filed[0]-1],filed[1]):
		renewed={}
		turnover=0
		if not strike(list_):
			filed=[0,null]
			cells={}
			roll=[]
	if n>filed[0]:
		for i in range(filed[0],n):
			put(cells,list_[i])
			roll.append(list_[i])
		filed=[n,list_[n-1]]
	for i in 3:
		if turnover>=n:
			cells=renewed
			renewed={}
			turnover=0
			break
		put(renewed,list_[turnover])
		turnover+=1
	return cells.get(Vector2i((p/16.).floor()),[])

# Take the walls that went out of the squares they were filed in. The others
# keep their order, so one walk along both lists finds them.
var roll=[]
func strike(list_):
	var gone=[]
	var kept=[]
	var j=0
	for w in roll:
		if j<list_.size() and is_same(w,list_[j]):
			kept.append(w)
			j+=1
		elif gone.size()>=24:return false
		else:gone.append(w)
	for w in gone:
		for key in squares(w):
			var row=cells.get(key,[])
			for i in range(row.size()-1,-1,-1):
				if is_same(row[i],w):row.remove_at(i)
	roll=kept
	filed=[j,kept.back() if kept else null]
	return true

static func squares(w):
	var out=[]
	var r=w[2].length()+3.
	for x in range(floori((w[0].x-r)/16.),floori((w[0].x+r)/16.)+1):
		for y in range(floori((w[0].y-r)/16.),floori((w[0].y+r)/16.)+1):out.append(Vector2i(x,y))
	return out

static func put(into,w):
	for key in squares(w):
		if into.has(key):into[key].append(w)
		else:into[key]=[w]

# ---- places for others -----------------------------------------------------
# Free roadside spots, [point, yaw facing the road], spread by the given dice.
func verge(dice,room_=1.6,away=[],apart=8.):
	for k in 120:
		var r=roads[dice.randi_range(0,roads.size()-1)]
		if r.half<2.5:continue
		var i=dice.randi_range(1,r.points.size()-2)
		var d=r.points[i-1].direction_to(r.points[i+1])
		var side=1. if dice.randf()<.5 else -1.
		var p=r.points[i]+d.orthogonal()*side*(r.half+room_+.5)
		if road_gap(p)<room_ or room(p)<room_+1. or away.any(func(v):return v.distance_to(p)<apart):continue
		if not vacant(p,room_):continue
		var to=r.points[i]-p
		return [p,atan2(to.x,to.y)]
	return null

# Beside the road nearest to a point, on the same side: [point, yaw to the road].
func roadside(p,off):
	var near=near_road(p,2.5)
	var out=near.dir.orthogonal()
	if (p-near.p).dot(out)<0.:out=-out
	return [near.p+out*(near.half+off),atan2(-out.x,-out.y)]

# A spot on the asphalt, this far from the middle of the road.
func lane_spot(dice,y):
	var r=roads[dice.randi_range(0,5)]
	var i=dice.randi_range(2,r.points.size()-3)
	return r.points[i]+r.points[i-1].direction_to(r.points[i+1]).orthogonal()*y

func vacant(p,r):
	for w in arena.walls:
		if w[0].distance_squared_to(p)<120. and gap(p,w)<r:return false
	for b in arena.barrels:
		if b[0].distance_to(p)<r+.6:return false
	for h in arena.get_meta("district").buildings:
		var q=(p-h[0]).rotated(h[3])
		if absf(q.x)<2.+r and q.y>0. and q.y<9.:return false
	return true

static func gap(p,w):
	var q=(p-w[0]).rotated(w[1]).abs()-w[2]
	return q.max(Vector2.ZERO).length()+minf(0.,maxf(q.x,q.y))

# Where the dead come from: gates and shores around the map, and holds, drains
# and open containers inside it, so that something is always near enough.
func mouths():return entries+plan.HOLES.map(func(q):return Vector2(q[0],q[1]))

var quarters=[]      # [district, outline, box]
func district(p):
	if quarters.is_empty():
		for d in plan.DISTRICTS:
			if not d.has("poly"):continue
			var line_=PackedVector2Array(d.poly.map(func(q):return Vector2(q[0],q[1])))
			var box=Rect2(line_[0],Vector2.ZERO) if line_ else Rect2()
			for q in line_:box=box.expand(q)
			quarters.append([d,line_,box.grow(.1)])
	var out=plan.DISTRICTS[0]
	for v in quarters:
		if v[2].has_point(p) and Geometry2D.is_point_in_polygon(p,v[1]):out=v[0]
	return out

# ---- ground sheets ---------------------------------------------------------
# The sheets grow with the plan. Up to 512 metres they keep their fineness, past
# that the cells grow instead, so no texture is wider than 1024.
func measure():
	var need=drawing.end.max(-drawing.position)*2.+Vector2.ONE*MARGIN
	sheet=SHEET.max((need/STEP).ceil()*STEP)
	pitch=maxf(STEP,maxf(sheet.x,sheet.y)/1024.)
	detail=maxf(FINE,maxf(sheet.x,sheet.y)/1024.)
	limit=180.
	if sheet!=SHEET:
		for s in shapes:
			for p in s:limit=maxf(limit,ceilf(p.length())+6.)

func sheets():
	measure()
	size=Vector2i(ceili(sheet.x/pitch),ceili(sheet.y/pitch))
	if not made.has(id):
		var row=unpack()
		if row==null:
			row=bake()
			pack(row)
		made[id]=row
	bytes=made[id][0].duplicate()
	# This region and the last one. The others come back from the disk.
	for other in made.keys():
		if made.size()>2 and other!=id:made.erase(other)

func bake():
	# Roads in bands of rows, then shore and floors: all at once on workers.
	var shore=Image.create(size.x,size.y,false,Image.FORMAT_L8)
	var fine=Vector2i(sheet/detail)
	var zone=Image.create(fine.x,fine.y,false,Image.FORMAT_RGBA8)
	var bands=[]
	bands.resize(BANDS)
	var coast=WorkerThreadPool.add_task(wash.bind(shore),true)
	var floors=WorkerThreadPool.add_task(tile.bind(zone),true)
	var lanes=WorkerThreadPool.add_group_task(pave.bind(bands),BANDS,3,true)
	WorkerThreadPool.wait_for_group_task_completion(lanes)
	WorkerThreadPool.wait_for_task_completion(coast)
	WorkerThreadPool.wait_for_task_completion(floors)
	var all=PackedByteArray()
	for b in bands:all.append_array(b)
	return [all,shore,zone]

const BANDS=12
func pave(k,out):
	var from=size.y*k/BANDS
	var till=size.y*(k+1)/BANDS
	var part=PackedByteArray()
	part.resize(size.x*(till-from)*4)
	for r in roads:
		for i in r.points.size()-1:line(part,from,till,r.ground,r.half,r.points[i],r.points[i+1])
	out[k]=part

func wash(shore):
	for w in plan.WATER:flood(shore,w)
	# Decks are dry ground. The ship's side covers the step down.
	for s in (Geometry2D.offset_polygon(shapes[1],-.8) if shapes.size()>1 else []):fill(shore,Array(s).map(func(q):return [q.x,q.y]),pitch,Color.BLACK)
	# A plan that is mostly water lists its dry ground instead: ISLES have a shore,
	# SPURS and STILTS end sharply.
	if plan.get("ISLES"):
		for s in plan.ISLES:flood(shore,s,Color.BLACK)
		for s in plan.SPURS+plan.STILTS:fill(shore,s,pitch,Color.BLACK)

func tile(zone):
	for d in plan.DISTRICTS+plan.GROUND:
		var c=Color(d.tint)
		var poly=soften(d.poly,d.get("soft",1.8 if d.pattern in [GRASS,BALLAST,COBBLE,YARD] or d.has("name") else 0.))
		c.a=(d.pattern+.5)/8.
		fill(zone,poly,detail,c)

# The ground's own rise and fall as a picture, one texel per corner of the
# terrain grid. Kept like the sheets.
func folds(wide,deep,step,shore=null):
	var file=relief_file(wide,deep,step)
	if FileAccess.file_exists(file):
		var data=FileAccess.get_file_as_bytes(file).decompress(wide*deep*2,FileAccess.COMPRESSION_ZSTD)
		if data.size()==wide*deep*2:return Image.create_from_data(wide,deep,false,Image.FORMAT_RH,data)
	var rows=[]
	rows.resize(deep)
	height(Vector2.ZERO)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(fold.bind(rows,wide,deep,step,shore if shore else made[id][1]),deep,4,true))
	var all=PackedFloat32Array()
	for row in rows:all.append_array(row)
	var img=Image.create_from_data(wide,deep,false,Image.FORMAT_RF,all.to_byte_array())
	img.convert(Image.FORMAT_RH)
	for old in DirAccess.get_files_at("user://"):
		if old.begins_with("relief-%d-"%id):DirAccess.remove_absolute("user://"+old)
	var out=FileAccess.open(file,FileAccess.WRITE)
	if out:out.store_buffer(img.get_data().compress(FileAccess.COMPRESSION_ZSTD))
	return img

func fold(z,rows,wide,deep,step,shore):
	var half=Vector2(shore.get_size())*.5
	var sunk=plan.has_method("depth")   # ground one only looks down on
	var row=PackedFloat32Array()
	row.resize(wide)
	var deep_:float=plan.get("SEA") if plan.get("SEA")!=null else -1.5
	for x in wide:
		var p=Vector2(x-(wide-1)*.5,z-(deep-1)*.5)*step
		var q=(p/pitch+half).floor()
		if sheet!=SHEET:q=q.clamp(Vector2.ZERO,half*2.-Vector2.ONE)
		if q.x<0. or q.y<0. or q.x>=shore.get_width() or q.y>=shore.get_height():row[x]=-1.5 if p.y<-86. else 0.
		elif shore.get_pixel(int(q.x),int(q.y)).r>.55:row[x]=deep_
		else:row[x]=plan.depth(p) if sunk else plan.height(p)
	rows[z]=row

# Heights are a rule, not a list. Probes and the script stand for it.
func relief_file(wide,deep,step):
	var from=[sheet_file(),wide,deep,step,plan.get_script().source_code]
	for z in range(0,deep,24):
		for x in range(0,wide,24):from.append(plan.height(Vector2(x-(wide-1)*.5,z-(deep-1)*.5)*step))
	return "user://relief-%d-%x.bin"%[id,hash(from)]

# Painting the sheets takes a third of the load, so they are kept on the device.
# The name carries a hash of what they were painted from.
func sheet_file():
	var from=[2,pitch,REACH,sheet,detail,plan.WATER,plan.DISTRICTS,plan.GROUND,shapes,roads]
	return "user://ground-%d-%x.bin"%[id,hash(from)]
func pack(row):
	for old in DirAccess.get_files_at("user://"):
		if old.begins_with("ground-%d-"%id):DirAccess.remove_absolute("user://"+old)
	var file=FileAccess.open_compressed(sheet_file(),FileAccess.WRITE,FileAccess.COMPRESSION_ZSTD)
	if not file:return
	file.store_var([row[0],row[1].get_data(),row[2].get_size(),row[2].get_data()])
	file.close()
func unpack():
	if not FileAccess.file_exists(sheet_file()):return null
	var file=FileAccess.open_compressed(sheet_file(),FileAccess.READ,FileAccess.COMPRESSION_ZSTD)
	var row=file.get_var() if file else null
	if not row is Array or row.size()!=4 or row[0].size()!=size.x*size.y*4 or row[1].size()!=size.x*size.y or row[3].size()!=row[2].x*row[2].y*4:return null
	return [row[0],Image.create_from_data(size.x,size.y,false,Image.FORMAT_L8,row[1]),Image.create_from_data(row[2].x,row[2].y,false,Image.FORMAT_RGBA8,row[3])]

# Floors wear away at the edge, so no border between two of them is straight.
static func soften(poly,k):
	if k<=0.:return poly
	var out=[]
	for i in poly.size():
		var a=Vector2(poly[i][0],poly[i][1])
		var c=Vector2(poly[(i+1)%poly.size()][0],poly[(i+1)%poly.size()][1])
		var n=maxi(1,int(a.distance_to(c)/1.3))
		for j in n:
			var p=a.lerp(c,float(j)/n)
			out.append([p.x+k*(sin(p.y*.47+p.x*.21)*.6+sin(p.y*1.9+p.x*.8)*.4),p.y+k*(sin(p.x*.41-p.y*.27)*.6+sin(p.x*1.7+p.y*1.1)*.4)])
	return out

static func fill(img,poly,cell,c):
	var half=Vector2(img.get_size())*.5
	var points=poly.map(func(q):return Vector2(q[0],q[1])/cell+half-Vector2(.5,.5))
	var lo:=INF
	var hi:=-INF
	for q in points:
		lo=minf(lo,q.y)
		hi=maxf(hi,q.y)
	if points.is_empty():return
	for y in range(maxi(0,floori(lo)),mini(img.get_height()-1,ceili(hi))+1):
		var cuts=crossings(points,y)
		for i in range(0,cuts.size()-1,2):
			var x=maxi(0,ceili(cuts[i]))
			img.fill_rect(Rect2i(x,y,mini(img.get_width(),floori(cuts[i+1])+1)-x,1),c)

# White is deep water, black is dry, with a soft band along the shore.
func flood(img,poly,tone=Color.WHITE):
	fill(img,poly,pitch,tone)
	var data=img.get_data()
	var half=Vector2(size)*.5
	var k=127.5/REACH
	for i in poly.size():
		var a=Vector2(poly[i][0],poly[i][1])
		var b=Vector2(poly[(i+1)%poly.size()][0],poly[(i+1)%poly.size()][1])
		var from=((a.min(b)-Vector2.ONE*REACH)/pitch+half).floor().max(Vector2.ZERO)
		var to=((a.max(b)+Vector2.ONE*REACH)/pitch+half).ceil().min(Vector2(size)-Vector2.ONE)
		for y in range(int(from.y),int(to.y)+1):
			for x in range(int(from.x),int(to.x)+1):
				var p=(Vector2(x+.5,y+.5)-half)*pitch
				var d=int(p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))*k)
				if d>127:continue
				var o=y*size.x+x
				data[o]=mini(data[o],128+d) if data[o]>127 else maxi(data[o],127-d)
	img.set_data(size.x,size.y,false,Image.FORMAT_L8,data)

func line(into,top,till,ground,wide,a,c):
	var from=((a.min(c)-Vector2.ONE*(wide+REACH))/pitch+Vector2(size)*.5).floor()
	var to=((a.max(c)+Vector2.ONE*(wide+REACH))/pitch+Vector2(size)*.5).ceil()
	var step=c-a
	var span=maxf(.0001,step.length_squared())
	var k=127.5/REACH
	for y in range(maxi(top,int(from.y)),mini(till-1,int(to.y))+1):
		var py=(y+.5-size.y*.5)*pitch-a.y
		var i=((y-top)*size.x+maxi(0,int(from.x)))*4+ground
		for x in range(maxi(0,int(from.x)),mini(size.x-1,int(to.x))+1):
			var p=Vector2((x+.5-size.x*.5)*pitch-a.x,py)
			var v=int(127.5+(wide-p.distance_to(step*clampf(p.dot(step)/span,0.,1.)))*k)
			if v>into[i]:into[i]=mini(v,255)
			i+=4

func laid(p,only=-1):
	var q:Vector2=p.rotated(-plan.TURN) if plan.TURN else p
	var i:=clampi(int(q.x/pitch+size.x*.5),0,size.x-1)
	var j:=clampi(int(q.y/pitch+size.y*.5),0,size.y-1)
	var o:int=(j*size.x+i)*4
	if only>=0:return bytes[o+only]>127
	return bytes[o]>127 or bytes[o+1]>127 or bytes[o+2]>127

func paint():
	var mat=arena.ground_material
	mat.set_shader_parameter("plan",ImageTexture.create_from_image(Image.create_from_data(size.x,size.y,false,Image.FORMAT_RGBA8,bytes)))
	mat.set_shader_parameter("plan_size",Vector2(size)*pitch)
	mat.set_shader_parameter("shore",ImageTexture.create_from_image(made[id][1]))
	mat.set_shader_parameter("zones",ImageTexture.create_from_image(made[id][2]))
	mat.set_shader_parameter("turn",Vector2.from_angle(plan.TURN))
	mat.set_shader_parameter("zone_size",Vector2(made[id][2].get_size())*detail)
	mat.set_shader_parameter("bypass",Vector3.ZERO)
	mat.set_shader_parameter("yard",Vector4.ZERO)
	mat.set_shader_parameter("station",false)
	if "TRACK" in plan:mat.set_shader_parameter("track_tint",plan.TRACK)

# ---- building --------------------------------------------------------------
func raise(d):
	build=load("res://old/area_build.gd").new(self)
	build.raise(d)

func furnish():
	build.furnish()
	missed=build.missed
	build=null
