extends RefCounted
# Puts a planned map on the ground: houses, set pieces, loose furniture and
# what lies beyond the fence. Everything goes into squares of 32 metres with
# their own meshes, so the renderer only draws what is near.
const Geo=preload("res://old/geometry.gd")
const Look=preload("res://old/flesh.gd")
const Life=preload("res://old/ground_life.gd")
const Props=preload("res://old/street_props.gd")
const Outer=preload("res://old/outskirts.gd")
const Region=preload("res://old/region.gd")
const HALLS=[4,12,16,17,31,32,36]
const KIOSKS=[3,10,15,23,27,28,37]
const CACHES=["supplies","salvage","gear","part"]
const CHUNK=32.
var area
var plan
var arena
var rng
var hard
var shells
const Modern=preload("res://old/area_modern.gd")
var cast            # poured concrete and paint on it, see area_modern.gd
var chunks={}
var kept=[]          # ground that must stay clear: [pos, yaw, half size]
var stamps={}
var doors=[]         # ground a hero walks to a front door
var spare=[]         # house slots the seed left empty
var missed=[]

func _init(a):
	area=a
	plan=a.plan
	arena=a.arena
	rng=a.rng

# Pieces in world metres. area_parts.gd has a builder for drawings that lie square.
func to(p):return p
func heading(yaw):return yaw

func own(p):
	var key=Vector2i((p/CHUNK).floor())
	if not chunks.has(key):chunks[key]=[Geo.new(),Geo.new(),Geo.new(),Geo.new()]
	arena.stock=chunks[key][0]
	hard=chunks[key][1]
	shells=chunks[key][2]
	cast=chunks[key][3]

# Walls and kept ground by square of 16 metres. Both lists only grow here.
var index=[{},{}]
var filed=[0,0]
func around(n,p):
	var list=arena.walls if n==0 else kept
	var cells=index[n]
	for i in range(filed[n],list.size()):
		var w=list[i]
		var r=w[2].length()+7.
		for x in range(floori((w[0].x-r)/16.),floori((w[0].x+r)/16.)+1):
			for y in range(floori((w[0].y-r)/16.),floori((w[0].y+r)/16.)+1):
				var key=Vector2i(x,y)
				if cells.has(key):cells[key].append(w)
				else:cells[key]=[w]
	filed[n]=list.size()
	return cells.get(Vector2i((p/16.).floor()),[])

func open(p,room,yaw,margin=.4,walls_only=false):
	for n in 1 if walls_only else 2:
		for w in around(n,p):
			var q=(p-w[0]).rotated(w[1]).abs()-w[2]
			# Boxes at odd angles are compared through their extents.
			var c=absf(cos(w[1]-yaw))
			var s=absf(sin(w[1]-yaw))
			if q.x<room[0]*c+room[1]*s+margin and q.y<room[0]*s+room[1]*c+margin:return false
	for b in arena.barrels:
		if b[0].distance_to(p)<maxf(room[0],room[1])+.8:return false
	return true

func keep(p,half,yaw=0.):kept.append([p,yaw,half])

static func front(yaw):return Vector2(sin(yaw),cos(yaw))

func shuffle(list):
	for i in range(list.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var v=list[i]
		list[i]=list[j]
		list[j]=v
	return list

# ---- houses ----------------------------------------------------------------
func raise(d):
	var main=arena.stock
	for r in area.roads:
		for i in r.points.size()-1:
			var a=r.points[i]
			var b=r.points[i+1]
			keep((a+b)*.5,Vector2(a.distance_to(b)*.5+.3,minf(r.half,2.4)),-(b-a).angle())
	for p in area.posts:keep(p,Vector2(2.6,2.6))
	for p in [Vector2.ZERO]+plan.EVACS.map(func(v):return Vector2(v[0],v[1])):keep(p,Vector2(3.6,3.6))
	keep(Vector2(plan.START[0],plan.START[1]),Vector2(4.,4.))
	var looks=arena.sector.plan.houses
	for i in 3:
		var h=plan.CORE[i]
		var p=Vector2(h[0],h[1])
		own(p)
		d.look={"room":h[4],"roof":h[5]}
		var size=Vector3(1.34,1.22,1.16) if h[6]==1 else Vector3(1.05,1.05,1.02)
		d.structure(arena,p,i,h[3],looks[i][6],deg_to_rad(h[2]),size)
		doorway(d.buildings.back())
	d.look={}
	if arena.sector.plan.lot:
		d.lot=arena.sector.plan.lot[2]
		d.lot_sign=arena.sector.plan.lot[3]
		d.lot_spot=Vector2(plan.LOT[0],plan.LOT[1])
		d.lot_yaw=deg_to_rad(plan.LOT[2])
		d.cache=d.lot_spot-front(d.lot_yaw)*.21
		# The outpost itself is raised later, its way in is held from now on.
		var way=[d.lot_spot+front(d.lot_yaw)*2.8,d.lot_yaw,Vector2(.45,2.8)]
		doors.append(way)
		keep(way[0]+front(d.lot_yaw)*2.5,Vector2(1.2,2.8),d.lot_yaw)
	var m=plan.MARK
	preload("res://old/monuments.gd").place(arena,area.id,Vector2(m[0],m[1]),deg_to_rad(m[2]))
	if arena.night:arena.sector.glow(arena)
	arena.stock=main

func doorway(b):
	var out=front(b[3])
	var size=b[4].footprint
	keep(b[0],Vector2(3.9,3.)*size,b[3])
	keep(b[0]+out*(2.7*size.y+2.6),Vector2(1.3,2.8),b[3])
	doors.append([b[0]+out*2.8,b[3],Vector2(.45,2.8)])

# Set pieces and road blocks are drawn by hand and the houses are dealt, so a
# solid piece that would stand in a doorway is left out.
func shuts(row,p,yaw):
	if row[0]=="reeds" or not doors.any(func(v):return v[0].distance_squared_to(p)<90.):return false
	var room=taken(row)
	yaw+=PI*.5 if row[0] in ["car","fleet","truck"] else 0.
	for w in doors:
		var q=(p-w[0]).rotated(w[1]).abs()-w[2]
		var c=absf(cos(w[1]-yaw))
		var s=absf(sin(w[1]-yaw))
		if q.x<room[0]*c+room[1]*s and q.y<room[0]*s+room[1]*c:return true
	return false

func homes(d):
	for g in plan.SLOTS:
		var ids=shuffle(g.ids.duplicate())
		var slots=shuffle(g.at.duplicate())
		# One lot of this row takes a broad house, or the market would never be dealt.
		if g.has("wide"):slots[0]=slots[0].slice(0,3)+[1]
		var left=g.take
		for i in slots.size():
			var v=slots[i]
			if left<=0:
				spare.append(v)
				continue
			if ids.is_empty():ids=shuffle(g.ids.duplicate())
			var id=ids[0]
			for k in ids.size():
				if (ids[k] in HALLS)==(v[3]==1) and not ids[k]==null:
					id=ids[k]
					break
			ids.erase(id)
			var p=Vector2(v[0],v[1])
			own(p)
			var size=Vector3(1.3,1.2,1.14) if v[3]==1 else (Vector3(.74,.9,.8) if v[3]==2 else Vector3(rng.randf_range(.9,1.1),rng.randf_range(.94,1.12),rng.randf_range(.88,1.06)))
			var yaw=deg_to_rad(v[2]+rng.randf_range(-2.,2.))
			var free=clear_road(p,yaw,size,id)
			if free==null and slots.size()-i>left:
				# No room for this one here, and there are other places.
				ids.push_front(id)
				spare.append(v)
				continue
			left-=1
			if free!=null:p=free
			own(p)
			d.structure(arena,p,4,Region.SIGNS[id],Region.PALETTE[(id+i*3)%8],yaw,size,id)
			var b=d.buildings.back()
			b[4]["address"]=id
			b[4]["loot"]=Region.LOOT[Region.category(id)]
			b[4]["weapon"]=rng.randi_range(2,preload("res://old/weapons.gd").NAMES.size()-1)
			doorway(b)
			if g.has("yard"):yard(b)

# The drawing names a place for a house of the usual size. A bigger one steps
# back from the kerb, and so does one whose roof would hide the road behind it.
func clear_road(p,yaw,size,id):
	var from=p
	var points=[[-3.5,0.],[3.7,0.],[-3.6,3.9],[0.,5.7]]
	var style=Modern.style(arena,p,id)
	if style and Modern.LOOKS[style][9]==1 and size.y>.95:points.append([-2.2,7.9])
	for turn in 3:
		var push=Vector2.ZERO
		for x in [-1,0,1]:
			for v in points:
				var q=p+Vector2(4.3*x*size.x,v[0]*size.z).rotated(-yaw)-Vector2(0,v[1]*size.y*1.22)
				var near=area.near_road(q,2.5 if v[1] else 0.)
				if near.gap==INF:continue
				var out=near.dir.orthogonal()
				if (p-near.p).dot(out)<0.:out=-out
				var lack=near.half+(-1.8 if v[1] else .8)-(q-near.p).dot(out)
				if lack>push.length():push=out*lack
		if push.length()<.1:return p if p==from or area.room(p)>3.4 else null
		p+=push
		if p.distance_to(from)>2.6:return null
	return null

# A picket or hedge around the back of a house, with two gaps: a neighbour may
# stand in front of one.
func yard(b):
	var out=front(b[3])
	var right=Vector2(out.y,-out.x)
	var size=b[4].footprint*Vector2(3.75,2.8)
	var kind=[["picket"],["picket"],["wire",2]][rng.randi_range(0,2)]
	var gap=rng.randi_range(0,6)
	var k=0
	for v in [[-1,.2],[-1,-.8],[-.62,-1.3],[.0,-1.3],[.62,-1.3],[1,-.8],[1,.2]]:
		k+=1
		if k-1==gap or k-1==(gap+3)%7:continue
		var p=b[0]+right*v[0]*(size.x+.9)-out*(size.y*0.+(-v[1])*(size.y+1.6))
		var turn=b[3]+(PI*.5 if absf(v[0])>.9 else 0.)
		if area.inside(p) and area.road_gap(p)>.5 and open(p,[1.3,.2],turn,.05):put(kind,p,turn)
	if rng.randf()<.7:add([["laundry"],["shed"],["crops",[3.,1.4]],["bench"]][rng.randi_range(0,3)],b[0]-out*(size.y+2.4),b[3],.1)

func wall(p,yaw,half):arena.walls.append([p,yaw,half])

# Stops bodies. Shots pass above it.
func low(p,yaw,half):arena.walls.append([p,yaw,half,-1])

# ---- furniture --------------------------------------------------------------
const SOLO=["car","fleet","truck","bags","fence","lamp","pumps","tyres","sign","billboard","helipad"]
# How far above a thing's foot one has to stand to fire over it.
const LOW={"barrier":.8,"crates":.9,"cart":.7,"hedge":.9,"picket":.7,"drystone":.7,"bench":.5,"logs":.7,"heap":.9,"boulder":.8,"spool":1.1,"pallets":.7,"bales":1.,"trough":.5,"planter":.5,"urns":.6,"scrap":1.,"coils":.9,"stocktank":.6,"hesco":1.1,"graves":.6,"casks":.9,"genset":1.,"pipes":.9,"trolley":.7,"handcart":.8,"embers":.4,"driftwood":.6,"marram":.8,"agave":.7,"skull":.6,"ties":.6,"pots":.7,"nets":.9,"boat":1.1,"snowmobile":.9,"drift":1.}
const PLAIN={"wire":[3],"hedge":[4.4],"hesco":[4],"reeds":[[1.6,.8]],"crops":[[3.4,1.8]],"boulder":[.9],"heap":["8f8064",1.3],"billboard":["PORT"]}

# Repeated props are built once and copied, which keeps the map quick to load.
func put(row,p,yaw):
	if shuts(row,p,yaw):return
	own(p)
	var kind=row[0]
	if row.size()<2 and PLAIN.has(kind):row=[kind]+PLAIN[kind]
	# These always stand at height nought. Desert things follow the ground.
	var far=Props.Far.has(kind)
	if (kind in SOLO or kind in ["neon","lighthouse"]) and area.height(p)!=0.:return
	if kind in SOLO or far and area.height(p)==0.:
		Props.place(arena,hard,kind,p,yaw,row.slice(1))
		return
	arena.fixtures.append([kind,p,yaw,row[1] if row.size()>1 else null])
	var v=int(absf(p.x*1.7+p.y))%3
	var key=str(row,v)
	if not stamps.has(key):
		var g=Geo.new()
		var walls=(Props.Far if far else Props).draw(g,kind,row.slice(1),v*2.3+.7)
		if Geo.lazy:g.dispatch()
		stamps[key]=[g,null,null,walls]
	var s=stamps[key]
	var tall=0.
	var code=-1
	if kind in ["oak","pine","snag"]:
		tall=row[1]*1.12 if row.size()>1 and row[1] is float else 4.2
		if s[0] is Geo:code=arena.timber.pick(p,tall,s[0].plant)
	copy(s,arena.stock if kind in Props.NATURAL or far and kind in Props.Far.NATURAL else hard,p,yaw,area.height(p),code)
	var over=LOW.get(kind) if plan.get("relief") else null
	for w in (s[3] if s[3] else []):
		Props.wall(arena,p,yaw,w)
		if over!=null:area.cover[arena.walls.back()[0]]=area.height(p)+over
	if code>=0:arena.timber.grow(p,tall,arena.walls.back() if s[3] else null,area.height(p),code)

func copy(s,g,p,yaw,y=0.,code=-1):
	var t=Transform3D(Basis(Vector3.UP,yaw),Vector3(p.x,y,p.y))
	g.copy(t,s[0] if s[0] is Geo else s,code)

func taken(row):
	if row[0] in ["car","fleet"]:return [1.3,2.6]
	if row[0]=="truck":return [1.6,4.6]
	if row[0]=="crops" and row.size()>1:return [row[1][0]*.5+.2,row[1][1]*.5+.2]
	return Outer.space(row[0])

func add(row,p,yaw,margin=.4):
	var size=taken(row)
	if not open(p,size,yaw+(PI*.5 if row[0] in ["car","fleet","truck"] else 0.),margin):
		missed.append([row[0],p.round()])
		return false
	put(row,p,yaw)
	return true

func furnish():
	var main=arena.stock
	homes(arena.get_meta("district"))
	Geo.lap("homes")
	if OS.has_environment("QA_BARE"):
		choose_sites()
		finish()
		arena.stock=main
		return
	# The big moment takes its ground before the scenery around it.
	arena.setpiece.claim(self)
	plan.furnish(self)
	Geo.lap("set pieces")
	choose_sites()
	for v in area.shut:
		var near=area.near_road(v,2.5)
		for k in 3:
			var p=near.p+near.dir.orthogonal()*(k-1)*3.3
			put(["barrier"] if k%2 else ["container",["6a5a45","7a4636"][rng.randi_range(0,1)]],p+near.dir*(k%2),-near.dir.angle()+PI*.5+(k-1)*.14)
	for v in plan.LAMPS:
		var spot=area.roadside(Vector2(v[0],v[1]),.8)
		if open(spot[0],[.3,.3],0.,.1) and area.height(spot[0])==0.:
			own(spot[0])
			arena.lamp(spot[0])
	for v in plan.FENCES:fence(v)
	stacks()
	Geo.lap("lamps, fences, stacks")
	for v in plan.PROPS:prop(v)
	for pair in plan.EITHER:
		for v in pair[rng.randi_range(0,1)]:prop(v)
	for v in plan.OPEN:keep(Vector2(v[0],v[1]),Vector2(v[2],v[2])*.8)
	for v in plan.OAKS:add(["oak"],Vector2(v[0],v[1]),rng.randf()*TAU,.3)
	for v in spare:shell(Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3])
	Geo.lap("listed props")
	caches()
	load("res://old/area_yards.gd").furnish(self,true)
	if plan.has_method("late"):plan.late(self)
	Geo.lap("yards")
	fill()
	load("res://old/area_yards.gd").furnish(self,false)
	Geo.lap("caches and fill")
	kerbs()
	Geo.lap("kerbs")
	coast()
	Geo.lap("coast")
	rim()
	Geo.lap("rim")
	litter()
	Geo.lap("litter")
	tufts()
	Geo.lap("tufts")
	if Look.on:
		Life.sow(self)
		Geo.lap("scatter")
		Look.ready_up()
	Geo.lap("life")
	finish()
	arena.stock=main

func prop(v):
	if v[0]=="swing":return
	add([v[0]]+v.slice(4),Vector2(v[1],v[2])+Vector2(rng.randf_range(-.5,.5),rng.randf_range(-.5,.5)),deg_to_rad(v[3]+rng.randf_range(-6.,6.)))

# Whatever is still empty gets something fitting the district.
func fill():
	var b=area.drawing
	for j in int(b.size.y/6.4):
		for i in int(b.size.x/6.4):
			var p=area.to(b.position+Vector2(i+.5*(j%2),j)*6.4+Vector2(rng.randf(),rng.randf())*4.)
			if not area.inside(p) or area.room(p)<2. or area.road_gap(p)<1.4 or area.height(p)<0. and area.height(p)>-1.05:continue
			if not open(p,[1.7,1.7],0.,.2) or plan.has_method("calm") and plan.calm(p):continue
			var list=plan.FILL[plan.DISTRICTS.find(area.district(p))]
			for k in 3:
				var side=area.near_road(p)
				var yaw=-side.dir.angle()+(0. if rng.randf()<.7 else PI*.5)+rng.randf_range(-.2,.2)
				if add(list[rng.randi_range(0,list.size()-1)],p,yaw,.5):break

func choose_sites():
	var list=shuffle(plan.SITES.duplicate())
	for v in list:
		if area.works.size()>=8:break
		var spot=area.roadside(Vector2(v[0],v[1]),2.7)
		if not open(spot[0],[4.3,2.2],spot[1],.1):
			missed.append(["site",v])
			continue
		area.works.append(spot)
		keep(spot[0],Vector2(4.5,2.3),spot[1])
	# Where the seed put something on too many of them, a few steps along the road.
	for v in list:
		for k in 7:
			if area.works.size()>=8:return
			var spot=area.roadside(Vector2(v[0],v[1])+Vector2.from_angle(k*.9)*7.,2.7)
			if area.works.any(func(o):return o[0].distance_to(spot[0])<14.) or not open(spot[0],[4.3,2.2],spot[1],.1):continue
			area.works.append(spot)
			keep(spot[0],Vector2(4.5,2.3),spot[1])
			break

func caches():
	for v in shuffle(plan.PLACES.duplicate()):
		if area.places.size()>=6:break
		for k in 24:
			var p=Vector2(v[0],v[1])+Vector2.from_angle(k*2.4)*.6*sqrt(k)
			if not open(p,[.8,.7],0.,.3) or not area.inside(p):continue
			area.places.append({"pos":p,"kind":CACHES[area.places.size()%4]})
			keep(p,Vector2(1.5,1.4))
			break

func fence(v):
	var gate=v[3][rng.randi_range(0,v[3].size()-1)] if v[3] else null
	var run=0.
	for i in v[2].size()-1:
		var a=Vector2(v[2][i][0],v[2][i][1])
		var c=Vector2(v[2][i+1][0],v[2][i+1][1])
		var n=maxi(1,roundi(a.distance_to(c)/v[1]))
		for k in n:
			var p=a.lerp(c,(k+.5)/n)
			var x=run+a.distance_to(p)
			if gate and absf(x-gate[0]-v[1]*.5)<v[1]*.5+.2:continue
			if rng.randf()<.92 and area.road_gap(p)>.4 and open(p,[v[1]*.36,.2],-(c-a).angle(),.0):put([v[0]],p,-(c-a).angle())
		run+=a.distance_to(c)

func stacks():
	for s in plan.STACKS:
		var yaw=deg_to_rad(s[4])
		for j in s[3]:
			# Two rows back to back, then an alley.
			var y=(j-(s[3]-1)*.5)*2.75+(j/2)*3.6-(s[3]-1)/2*1.8
			for i in s[2]:
				if rng.randf()<.1:continue
				var x=(i-(s[2]-1)*.5)*6.5+(1.6 if i%2 else -.4)*float(s[2]>2)
				var p=Vector2(s[0],s[1])+Vector2(x,y).rotated(-yaw)
				if plan.OPEN.any(func(o):return Vector2(o[0],o[1]).distance_to(p)<o[2]):continue
				if not area.inside(p) or not open(p,[3.1,1.3],yaw,.05):continue
				var turn=yaw+rng.randf_range(-.03,.03)
				put(["container",TINTS[rng.randi_range(0,6)]],p,turn)
				if j%2==0 and rng.randf()<.4:
					hard.at(Vector3(p.x,0,p.y),turn)
					Props.container(hard,TINTS[rng.randi_range(0,6)],Vector3(.15,2.6,0),.03,true)
					hard.at()

const TINTS=["8c4a33","3f6a78","b1833c","4f6a50","6a5a45","7a4636","5b6f74"]

# ---- gutted buildings -------------------------------------------------------
const BRICK=["8a5a45","8c7a5c","7f8480","6f6a62","93836a"]
func shell(p,yaw,kind):
	var half=[Vector2(3.9,2.9),Vector2(4.8,3.3),Vector2(2.7,2.3)][kind]
	if not open(p,[half.x,half.y],yaw,.2):
		missed.append(["shell",p])
		return
	own(p)
	var tint=Color(BRICK[rng.randi_range(0,4)])
	var g=arena.stock
	g.at(Vector3(p.x,0,p.y),yaw)
	for i in 5:
		for j in 4:
			if rng.randf()<.12:continue
			g.box(Vector3((i-2)*half.x*.4,.016,(j-1.5)*half.y*.5),Vector3(half.x*.4-.05,.05,half.y*.5-.05),tint.lerp(Color("8f8a80"),.7).darkened(.06+rng.randf()*.16))
	g.at()
	# Low towards the camera, taller at the back. Doors in front and in one side.
	for w in [[Vector2(-1,1),Vector2(1,1),[.5]],[Vector2(1,-1),Vector2(-1,-1),[]],[Vector2(-1,-1),Vector2(-1,1),[.5] if rng.randf()<.5 else []],[Vector2(1,1),Vector2(1,-1),[.5]]]:
		ruin(p,yaw,w[0]*half,w[1]*half,w[2],tint)
	for k in 3:add([["crates"],["bed"],["heap","776d60",.6],["pallets"]][(k+int(p.x))&3],p+Vector2(rng.randf_range(-.7,.7)*half.x,rng.randf_range(-.6,.6)*half.y).rotated(-yaw),yaw,.5)

# A broken wall from a to c with doors at the given shares of its length.
func ruin(p,yaw,a,c,doors,tint,full=2.5,wide=1.05):
	var span=a.distance_to(c)
	var way=(c-a)/span
	var up=((a+c)*.5).rotated(-yaw).y
	var tall=1. if up>1. else (full if up<-1. else full*.64)
	var spin=yaw-way.angle()
	var parts=[]
	var from=0.
	for v in doors+[2.]:
		parts.append([from,minf(span,v*span-wide)])
		from=v*span+wide
	for part in parts:
		if part[1]-part[0]<.4:continue
		wall(p+(a+way*(part[0]+part[1])*.5).rotated(-yaw),spin,Vector2((part[1]-part[0])*.5,.17))
		var n=maxi(1,int((part[1]-part[0])/.85))
		for k in n:
			var w=(part[1]-part[0])/n
			var q=p+(a+way*(part[0]+w*(k+.5))).rotated(-yaw)
			var h=tall*rng.randf_range(.45,1.)
			shells.at(Vector3(q.x,0,q.y),spin)
			shells.box(Vector3(0,h*.5,0),Vector3(w+.02,h,.3),tint.darkened(rng.randf()*.12))
			if k%3==0:shells.box(Vector3(.1,h+.05,0),Vector3(.44,.14,.34),tint.lightened(.12),Vector3(0,rng.randf()*.4,.1))
			if rng.randf()<.4:shells.solid(Vector3(rng.randf_range(-.3,.3),.09,rng.randf_range(.3,.8)*(1. if rng.randf()<.5 else -1.)),Vector3(.5,.24,.4),tint.darkened(.1),.7,Vector3(0,rng.randf()*3.,.1),6)
	shells.at()

# ---- edges ------------------------------------------------------------------
# Kerb stones and the broken centre line follow every road, but stop where
# another road joins.
func kerbs():
	for r in area.roads:
		if r.ground==1:continue
		var lane=area.Lane.new(r.points)
		var n=int(lane.hi/1.5)
		# gap_to() is boundless for a road whose box is more than 14 metres away.
		var others=area.roads.filter(func(o):return not is_same(o,r) and o.box.grow(14.).intersects(r.box.grow(r.half+2.),true))
		for k in n:
			var x=(k+.5)*lane.hi/n
			var d=lane.dir(x)
			var mid=lane.at(x)
			var clean=others.all(func(o):return gap_to(o,mid)>r.half+1.)
			own(mid)
			var g=arena.stock
			if r.ground==0 and r.half>3.3 and clean and k%4<2 and rng.randf()<.9:
				g.at(Vector3(mid.x,area.height(mid),mid.y),-d.angle())
				g.box(Vector3(0,.012,0),Vector3(1.35,.024,.14),Color("b9ab84").darkened(rng.randf()*.3))
			if plan.get("SHOULDER"):continue
			for s in [-1,1]:
				var p=mid+d.orthogonal()*s*(r.half+.12)
				if not area.inside(p) or others.any(func(o):return gap_to(o,p)<.25) or area.height(p)<0.:continue
				if rng.randf()<.06:continue
				g.at(Vector3(p.x,area.height(p),p.y),-d.angle()+rng.randf_range(-.02,.02))
				g.box(Vector3(0,.05,0),Vector3(lane.hi/n-.05,.14,.22),Color("a59f90" if r.ground==0 else "8d8779").darkened(rng.randf()*.2))
	arena.stock.at()

func gap_to(r,p):
	var far:=INF
	if not r.box.grow(14.).has_point(p):return far
	var q:Vector2=p
	var points:PackedVector2Array=r.points
	for i in points.size()-1:
		if absf(points[i].x-q.x)>14. or absf(points[i].y-q.y)>14.:continue
		far=minf(far,Geometry2D.get_closest_point_to_segment(q,points[i],points[i+1]).distance_to(q))
	return far-r.half

var pools=[]
func wet(p):
	var dry=plan.get("ISLES")!=null
	if pools.is_empty():
		for w in (plan.ISLES+plan.SPURS if dry else plan.WATER):
			var line=PackedVector2Array(w.map(func(q):return Vector2(q[0],q[1])))
			var box=Rect2(line[0],Vector2.ZERO)
			for q in line:box=box.expand(q)
			pools.append([line,box.grow(.1)])
	for v in pools:
		if v[1].has_point(p) and Geometry2D.is_point_in_polygon(p,v[0]):return not dry
	return dry

# Quay wall with coping, bollards and fenders where the land meets the sea.
func coast():
	if plan.has_method("shoreline"):return plan.shoreline(self)
	var land=area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if area.inside((a+c)*.5+out*2.):out=-out
		if not wet((a+c)*.5+out*2.5):continue
		var n=maxi(1,int(a.distance_to(c)/2.4))
		for k in n:
			var w=a.distance_to(c)/n
			var p=a+way*(k+.5)*w
			if plan.get("ISLES") and area.inside(p+out*1.6):continue
			own(p)
			var g=arena.stock
			g.at(Vector3(p.x,0,p.y),-way.angle())
			var o=(Vector3(out.x,0,out.y)*g.frame.basis).normalized()
			var tint=Color(["8b8475","958e7e","7f786a"][k%3])
			if area.district(p).pattern==0:
				# A river bank: stones and reeds.
				for j in 3:g.solid(o*(.2+j*.7)+Vector3(rng.randf_range(-1.,1.),-.1-.4*j,0),Vector3(rng.randf_range(.8,1.6),.8,1.),tint.darkened(.1*j),.6,Vector3(0,rng.randf()*3.,.1),6)
				if k%2:put(["reeds",[1.6,.8]],p+out*1.4,-way.angle())
				continue
			g.box(o*.55+Vector3(0,-.8,0),Vector3(w+.03,1.75,.7),tint.darkened(.3))
			g.box(o*.5+Vector3(0,.07,0),Vector3(w-.05,.2,.95),tint)
			if k%4==1:
				hard.at(Vector3(p.x,0,p.y),-way.angle())
				hard.solid(-o*.35+Vector3(0,.3,0),Vector3(.42,.6,.42),"33302e",1.3,Vector3.ZERO,8)
			if k%3==2:
				hard.at(Vector3(p.x,0,p.y),-way.angle())
				hard.solid(o*1.+Vector3(0,-.5,0),Vector3(.95,.3,.95),"232226",.94,Vector3(PI*.5,0,0),10)
			g.at()
			hard.at()

# On the land side: a wall or fence on the outline, then the town beyond it.
func rim():
	if plan.has_method("edge"):return plan.edge(self)
	var taken=[]
	var land=area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if area.inside((a+c)*.5+out*2.):out=-out
		if wet((a+c)*.5+out*2.5):continue
		var n=maxi(1,roundi(a.distance_to(c)/3.))
		for k in n:
			var w=a.distance_to(c)/n
			var p=a+way*(k+.5)*w+out*.5
			if area.entries.any(func(e):return e.distance_to(p)<4.) or area.road_gap(p)<1.:continue
			own(p)
			var g=shells
			# Lower on the near side, so it never covers the ground behind it.
			var h=1. if out.y>.3 else 2.3
			if rng.randf()<.1:h*=.4
			var tint=Color(["8b8678","7d786c","918a78"][k%3])
			g.at(Vector3(p.x,0,p.y),-way.angle())
			g.box(Vector3(0,h*.5,0),Vector3(w-.05,h,.2),tint,Vector3(rng.randf_range(-.03,.03),0,0))
			g.box(Vector3(-w*.5,h*.5+.06,0),Vector3(.24,h+.12,.32),tint.darkened(.18))
			if h>2.:g.box(Vector3(0,h+.03,0),Vector3(w,.1,.28),tint.lightened(.08))
			g.at()
		# Two rows of the town outside.
		var wild=plan.beyond(area.back((a+c)*.5+out*6.))=="snags"
		for row in (5 if wild else 3):
			var m=maxi(1,int(a.distance_to(c)/(3.4 if wild else 7.8)))
			for k in m:
				var p=a+way*(k+.5)*a.distance_to(c)/m+out*(7.+row*(4. if wild else 7.6)+rng.randf_range(0.,4. if wild else .8))+way*(rng.randf_range(-1.6,1.6) if wild else 0.)
				if area.edge_gap(p)<(2.4 if wild else 4.8+row*6.) or rng.randf()<.08 or wet(p) or area.road_gap(p)<4.:continue
				if not wild and taken.any(func(v):return v.distance_to(p)<6.7):continue
				taken.append(p)
				vista(plan.beyond(area.back(p)),row<(3 if wild else 0),p,-way.angle() if out.y<0. else -way.angle()+PI)

func vista(kind,near,p,yaw):
	var v=rng.randi_range(0,5)
	var key="%s %d %s"%[kind,v,near]
	if not stamps.has(key):
		var g=Geo.new()
		var dice=RandomNumberGenerator.new()
		dice.seed=v*77+11
		Props.scenery(g,kind,v,dice,near)
		if Geo.lazy:g.dispatch()
		stamps[key]=[g,null,null,[]]
	own(p)
	copy(stamps[key],arena.stock if Props.leafy(kind,v,near) else shells,p,yaw)

# Plans larger than the usual sheet get as much on every square metre.
func spread():return maxf(1.,area.drawing.get_area()/62000.) if area.sheet!=area.SHEET else 1.

# ---- small things -----------------------------------------------------------
# Stones, paper, planks and weeds on the open ground, by the floor they lie on.
func litter():
	var b=area.drawing
	for k in int(900*spread()):
		var p=area.to(b.position+Vector2(rng.randf(),rng.randf())*b.size)
		if not area.inside(p) or area.laid(p) or not open(p,[.3,.3],0.,.1):continue
		own(p)
		var g=arena.stock
		g.at(Vector3(p.x,area.height(p),p.y),rng.randf()*TAU)
		match rng.randi_range(0,4):
			0:g.solid(Vector3(0,.05,0),Vector3(.4,.18,.3),"776d60",.6,Vector3.ZERO,6)
			1:
				for j in 3:g.solid(Vector3(cos(j*2.)*.3,.03,sin(j*2.)*.3),Vector3(.2,.1,.16),"6b6357" if j else "857a68",.6,Vector3(0,j,0),5)
			2:g.box(Vector3(0,.03,0),Vector3(rng.randf_range(.8,1.7),.05,.16),"7a6447",Vector3(0,0,.02))
			3:g.box(Vector3(0,.015,0),Vector3(.3,.012,.22),"b9b29c")
			4:g.solid(Vector3(0,.06,0),Vector3(.13,.16,.13),"8c4a33",1.,Vector3(PI*.5,0,0),7)
		g.at()

func tufts():
	var g=Geo.new()
	var old=arena.rng.state
	for k in 3:
		g.at(Vector3([0.,.5,-.4][k],0,[0.,.35,.5][k]),k*1.9)
		arena.grass(g,[1.,.7,.85][k])
	arena.rng.state=old
	var mesh=g.mesh(Geo.Paint.OUTDOOR)
	var squares={}
	var b=area.drawing.grow(8.)
	for k in int(5200*spread()):
		var p=area.to(b.position+Vector2(rng.randf(),rng.randf())*b.size)
		var floor_=Life.floor_at(area,p) if Look.on else area.district(p).pattern
		# Weeds break through paving here and there, lawns are full of them.
		if floor_!=0 and rng.randf()>.16 and area.inside(p):continue
		if area.laid(p) or wet(p) or area.height(p)<0. or area.inside(p) and not open(p,[.2,.2],0.,0.):continue
		var key=Vector2i((p/48.).floor())
		if not squares.has(key):squares[key]=[]
		squares[key].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.5,1.2)),Vector3(p.x,area.height(p),p.y)))
	for key in squares:
		var many=MultiMesh.new()
		many.transform_format=MultiMesh.TRANSFORM_3D
		many.mesh=mesh
		many.instance_count=squares[key].size()
		for k in squares[key].size():many.set_instance_transform(k,squares[key][k])
		var node=MultiMeshInstance3D.new()
		node.multimesh=many
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arena.add_child(node)

func finish():
	# The squares copy the stamps on other threads, so those must be done.
	for key in stamps:
		if stamps[key] is Array and stamps[key][0] is Geo:stamps[key][0].work()
	# The meshes wait for bundle.gd, the corners are worked out meanwhile.
	for key in chunks:
		var row={}
		for i in 4:
			var g=chunks[key][i]
			if not g.filled():continue
			row[[Geo.Paint.OUTDOOR,Geo.Paint.MACHINE,Geo.Paint.STRUCTURE,Geo.Paint.CONCRETE][i]]=g
			if Geo.lazy:g.dispatch()
		arena.squares[key]=row
	chunks.clear()
