extends RefCounted
# Building modules and hidden rooms for layout 6. District asks this object for
# the back wall of each house and for wall fittings while a house is built.
# Everything else is added when all houses stand, always in the frame of a
# house and only on ground that is free, so roads and loot never move.
const Geo=preload("res://old/geometry.gd")
const Parts=preload("res://old/annex_parts.gd")
const Hidden=preload("res://old/hidden_parts.gd")
const Tales=preload("res://old/hidden_tales.gd")
const Rooms=preload("res://old/rooms.gd")
const ROAD=preload("res://old/district.gd")
enum {CELLAR,SHELF,CONTAINER,BUNKER}
const CHANCE=.66
const REACH=1.95
const HOLE=Vector2(1.05,.8)
const TINTS=["7b6a55","66707a","84614a","5f6b5a"]
# Tests pick a kind (0..3) or none (-2) here. -1 follows the seed.
static var force=-1
var arena
# Looked up each time: district already holds this object.
var district:
	get:return arena.get_meta("district")
var houses=[]
var list=[]
var covers=[]
var spots=[]
var blocked=[]
var secret=null
var s={"garage":false,"herbs":false,"tools":false,"valve":false,"fell":[],"seen":false,"open":false,"done":false,"code":false}
var pulse=0.
var opening=0.
var cross=Vector2(-ROAD.FORWARD.y,ROAD.FORWARD.x).normalized()
var along=ROAD.FORWARD.normalized()

func roll(salt):
	var rng=RandomNumberGenerator.new()
	rng.seed=arena.layout_seed*977+arena.region*53+salt
	return rng

func start(a):
	arena=a

# ---- called while a house is built --------------------------------------------
func shell(d,walls,index,address):
	d.annex=self
	var rng=roll(houses.size()*31+7)
	var hangar=d.location in [4,11] and index<3 and (not d.look or d.look.roof==-2)
	var roof=d.look.roof if d.look else address
	var plain=index!=3 and not hangar and roof!=40
	var info={"index":index,"address":address,"roof":roof,"plain":plain,"door":plain and rng.randf()<.42,"tank":0,"rng":rng}
	houses.append(info)
	d.rear_door=info.door
	if info.door:
		# Same split as the front wall, so sections and saves keep fourteen strips.
		walls[0]=[-2.452,-2.67,2.406,.22]
		walls.insert(1,[2.452,-2.67,2.406,.22])
	return walls

# Fittings for the blank sides and back. They share the house mesh, so they
# scale, hide and break together with the wall they hang on.
func dress(d,g,w,r,color):
	var info=houses.back()
	if info.index==3:return
	var rng=info.rng
	var warm=rng.randf()<.3
	var used=[]
	if info.door:
		rear_door(g,w,r,color)
		used=[-2.35,2.35]
	else:used=[-2.3,0.,2.3]
	var first=rng.randi_range(0,5)
	for i in used.size():
		var pick=(first+i*2+rng.randi_range(0,1))%6
		var x=used[i]
		match pick:
			0,3:window(w,Vector3(x,1.72,-2.86),0.,1.35,rng,warm)
			1:service_door(g,w,x)
			2:vent(w,Vector3(x,2.05,-2.87),PI)
			4:
				cooler(w,Vector3(x,1.6,-2.86))
				w.rod(Vector3(x+.3,1.3,-2.9),Vector3(x+.3,.2,-2.9),.03,Parts.STEEL,1.,5)
			5:meter(w,x)
	for side in [-1,1]:
		w.rod(Vector3(3.42*side,.14,-2.92),Vector3(3.42*side,2.74,-2.92),.065,"555050",1.,6)
		w.box(Vector3(3.42*side,1.4,-2.9),Vector3(.2,.06,.2),"aaa18a")
		if d.location==3 and arena.region<0:continue
		var pair=rng.randi_range(0,4)
		var z=rng.randf_range(.7,1.2)*(1 if rng.randf()<.5 else -.8)
		var yaw=side*PI*.5
		if pair in [0,1,4]:window(w,Vector3(3.77*side,1.74,z),yaw,1.15,rng,warm)
		if pair in [1,2]:vent(w,Vector3(3.78*side,2.1,z-1.45*signf(z)),yaw)
		if pair==3:
			w.box(Vector3(3.8*side,1.5,z),Vector3(.18,.7,.5),"6d716c")
			w.box(Vector3(3.9*side,1.62,z),Vector3(.03,.2,.3),"2b3436")
			w.rod(Vector3(3.8*side,1.85,z),Vector3(3.8*side,2.75,z),.03,Parts.STEEL,1.,5)
	w.rod(Vector3(-3.4,2.62,-2.9),Vector3(3.4,2.62,-2.9),.045,"6a5a4a",1.,6)
	# A flat, free roof may carry a water tank; the pipe comes down beside it.
	var bare=info.roof in [3,4,5,6,9,15,19,25,26,27,28,29]
	if bare and houses.filter(func(v):return v.tank!=0).is_empty() and rng.randf()<.5:
		info.tank=1 if rng.randf()<.5 else -1
		Parts.water_tank(r,2.45*info.tank,2.95,1.35)

func rear_door(g,w,r,color):
	for side in [-1,1]:
		w.box(Vector3(side*1.3,1.33,-2.76),Vector3(.17,2.66,.32),Parts.WOOD)
		g.box(Vector3(side*1.42,.55,-3.35),Vector3(.07,1.1,.07),Parts.WOOD)
		g.rod(Vector3(side*1.42,1.05,-2.85),Vector3(side*1.42,.82,-3.9),.035,Parts.PLANK,1.,5)
	w.box(Vector3(0,2.6,-2.76),Vector3(2.76,.3,.32),Parts.WOOD)
	r.box(Vector3(0,2.72,-3.3),Vector3(3.,.1,1.05),color,Vector3(-.2,0,0))
	for i in 9:r.box(Vector3((i-4)*.34,2.78,-3.3),Vector3(.05,.07,1.05),Color(color).darkened(.2),Vector3(-.2,0,0))
	w.solid(Vector3(1.3,2.28,-2.98),Vector3(.2,.24,.2),"ffd98a",.7)
	for j in 4:g.box(Vector3(0,.07-.012*j,-2.9-.3*j),Vector3(2.4-.1*j,.09,.27),["8d6846",Parts.PLANK][j%2])
	# The leaf stands open against the outside wall.
	w.box(Vector3(-1.98,1.2,-2.9),Vector3(1.16,2.26,.08),"6b4c35",Vector3(0,.07,0))
	for y in [.7,1.7]:w.box(Vector3(-1.98,y,-2.96),Vector3(.84,.62,.04),"59402d",Vector3(0,.07,0))
	w.solid(Vector3(-2.46,1.2,-2.99),Vector3(.09,.09,.09),"c0a05a")

func turned(w,p,yaw):
	var old=w.frame
	# Local +Z leaves the wall. The back wall uses yaw 0 with a half turn.
	w.frame=old*Transform3D(Basis(Vector3.UP,PI if yaw==0. else yaw),p)
	return old

func window(w,p,yaw,width,rng,warm):
	var old=turned(w,p,yaw)
	var style=rng.randi_range(0,3)
	w.box(Vector3(0,0,0),Vector3(width+.24,1.12,.08),"8f8468")
	w.box(Vector3(0,0,.04),Vector3(width,.9,.05),"232b2d")
	for i in 4:
		var broken=rng.randf()<.3
		var q=Vector3((i%2-.5)*width*.5,(i/2-.5)*.45,.07)
		if not broken:w.box(q,Vector3(width*.45,.39,.02),"c79a4e" if warm else ["3e5456","4b6367","31413f"][i%3])
		else:w.solid(q-Vector3(0,.1,0),Vector3(width*.3,.2,.02),"5d7a7c",0.,Vector3.ZERO,4)
	w.box(Vector3(0,0,.09),Vector3(.05,.94,.04),"b4a988")
	w.box(Vector3(0,0,.09),Vector3(width+.02,.05,.04),"b4a988")
	w.box(Vector3(0,-.6,.12),Vector3(width+.36,.09,.24),"9d9070")
	w.box(Vector3(0,.61,.07),Vector3(width+.34,.12,.16),"80593a")
	if style==0:
		for k in 2:w.box(Vector3(0,-.2+.42*k,.15),Vector3(width+.4,.17,.05),["a98557","8f6d47"][k],Vector3(0,0,.16-.3*k))
	elif style==1:
		for side in [-1,1]:
			w.box(Vector3(side*(width*.5+.3),0,.05),Vector3(.38,1.,.06),"5f6b58",Vector3(0,0,.05*side))
			for k in 5:w.box(Vector3(side*(width*.5+.3),-.36+.18*k,.09),Vector3(.3,.05,.03),"4c5747")
	elif style==2:
		for k in 5:w.rod(Vector3((k-2)*width*.21,-.5,.14),Vector3((k-2)*width*.21,.5,.14),.02,"4a4a48",1.,4)
	w.frame=old

func vent(w,p,yaw):
	var old=turned(w,p,0. if yaw==PI else yaw)
	w.box(Vector3.ZERO,Vector3(.84,.56,.14),"77766c")
	for k in 4:w.box(Vector3(0,-.18+.12*k,.09),Vector3(.72,.07,.05),"4b4c48",Vector3(.5,0,0))
	w.box(Vector3(.1,-.6,.02),Vector3(.3,.6,.02),"6a4a36",Vector3(0,0,.08))
	w.frame=old

func service_door(g,w,x):
	# Chained shut from the outside. Reads as closed even at play distance.
	w.box(Vector3(x,1.16,-2.84),Vector3(1.3,2.26,.1),"6c6457")
	w.box(Vector3(x,1.12,-2.9),Vector3(1.06,2.1,.07),"6e4a3b")
	for y in [.62,1.6]:w.box(Vector3(x,y,-2.95),Vector3(.8,.74,.03),"5b3c30")
	for k in [-1,1]:w.box(Vector3(x,1.12,-2.99),Vector3(1.5,.11,.05),"a98557",Vector3(0,0,k*.62))
	w.box(Vector3(x,1.12,-3.04),Vector3(.2,.22,.08),"d9b554")
	w.box(Vector3(x,2.4,-3.1),Vector3(1.6,.09,.62),"5b5b56",Vector3(-.2,0,0))
	g.box(Vector3(x,.07,-3.1),Vector3(1.4,.14,.5),"8b867a")

func cooler(w,p):
	w.box(p-Vector3(0,.4,.24),Vector3(.95,.07,.5),Parts.DARK)
	w.box(p-Vector3(0,0,.28),Vector3(.98,.74,.52),"8b8d83")
	w.rod(p-Vector3(.12,0,.55),p-Vector3(.12,0,.58),.28,"2f3433",1.,10)
	for k in 3:w.box(p-Vector3(.12,0,.6),Vector3(.5,.05,.02),"a9aaa2",Vector3(0,0,k*PI/3.))
	for k in 4:w.box(p-Vector3(-.36,-.2+.13*k,.55),Vector3(.18,.04,.02),"4b4c48")

func meter(w,x):
	for k in 2:
		w.box(Vector3(x-.32+.64*k,1.45,-2.92),Vector3(.46,.7,.2),"70756d")
		w.rod(Vector3(x-.32+.64*k,1.58,-3.02),Vector3(x-.32+.64*k,1.58,-3.05),.14,"cdbf9f",1.,8)
		w.rod(Vector3(x-.32+.64*k,1.8,-2.92),Vector3(x-.32+.64*k,2.6,-2.92),.035,"4a4a48",1.,5)
	w.box(Vector3(x,1.15,-3.03),Vector3(.34,.2,.02),"d39c3e")
	w.rod(Vector3(x,1.1,-2.92),Vector3(x,.1,-2.92),.05,"4a4a48",1.,5)

# ---- placement ------------------------------------------------------------------
func size(b):return b[4].footprint

func at(b,local):return b[0]+local.rotated(-b[3])

func gap(p,w):
	var q=(p-w[0]).rotated(w[1]).abs()-w[2]
	return q.max(Vector2.ZERO).length()+minf(0.,maxf(q.x,q.y))

# Free ground for a rectangle: off the road strip, inside the map, clear of
# walls, drums, doorsteps and the bypass radios.
func clear(c,yaw,half,margin,skip=-1):
	var near=[]
	for w in arena.walls:
		if w[0].distance_to(c)<half.length()+w[2].length()+margin and not (w.size()>3 and w[3]==skip):near.append(w)
	for w in blocked:
		if w[0].distance_to(c)<half.length()+w[2].length()+margin+.1:near.append(w)
	var drums=arena.barrels.filter(func(b):return b[0].distance_to(c)<half.length()+margin+.6)
	var steps=Vector2i((half*2./.45).ceil())
	for i in steps.x+1:
		for j in steps.y+1:
			var p=c+(Vector2(i,j)/Vector2(steps)*2.-Vector2.ONE)*half*Vector2.ONE
			p=c+(p-c).rotated(-yaw)
			# Quick questions first, the answer does not depend on the order.
			for w in near:
				if gap(p,w)<margin:return false
			if arena.area:
				if arena.area.road_gap(p)<1.6 or arena.area.edge_gap(p)>0. or arena.area.height(p)<0.:return false
			else:
				var x=p.dot(along)
				var y=p.dot(cross)
				if absf(y)<8.5 or absf(x)>arena.half_length-1. or y*arena.detour.side>20.3 or y*arena.detour.side<-19.2:return false
			for b in drums:
				if p.distance_to(b[0])<margin+.5:return false
	return true

func keep(c,yaw,half):blocked.append([c,yaw,half])

func paint(g,b):
	g.at(Vector3(b[0].x,0,b[0].y),b[3])
	return g

# parts: [roof, high, low, inner]. Roof and high fade; low and inner stay.
func raise(b,geos,walls,kind,health,tint,center):
	var first=arena.walls.size()
	for w in walls:arena.walls.append([at(b,w[0]),b[3],w[1]])
	var nodes=[]
	for g in geos:
		if g.filled():nodes.append(g.build(arena,Geo.Paint.STRUCTURE))
	var t=arena.wreckage.register(arena,first,nodes,kind,health,tint,at(b,center))
	t["annex"]=true
	return {"t":t,"nodes":nodes,"solids":[],"gone":false}

func solid(m,b,local,half):
	var w=[at(b,local),b[3],half]
	arena.walls.append(w)
	m.solids.append(w)

func build(a):
	arena=a
	if houses.is_empty():return
	for p in arena.detour.nodes:keep(p,0.,Vector2(2.9,2.9))
	for i in houses.size():
		var b=district.buildings[i]
		var z=2.67*size(b).y
		keep(at(b,Vector2(0,z+1.9)),b[3],Vector2(1.15*size(b).x+.3,1.9))
		if houses[i].door:
			keep(at(b,Vector2(0,-z-1.1)),b[3],Vector2(1.2,1.))
			houses[i]["yard"]=blocked.back()
	hide()
	var rng=roll(5)
	var order=range(houses.size())
	for i in order.size():
		var j=rng.randi_range(i,order.size()-1)
		var temp=order[i]
		order[i]=order[j]
		order[j]=temp
	var forms=[[0,"garage"],[1,"greenhouse"],[2,"escape"],[3,"escape"]]
	# Farm and pine country grows food, works and forts keep vehicles.
	if arena.region in [5,6,15,19,20,23,24,25,28]:forms.pop_at(1)
	for form in forms:
		for i in order:
			if side_module(i,form[1]):break
	for i in houses.size():
		inside(i)
		close_back(i)
		standpipe(i)

func side_module(i,kind):
	var b=district.buildings[i]
	var info=houses[i]
	if info.has("side") or info.index==3 or not info.plain:return false
	var k=size(b)
	var x=3.7*k.x
	var side=1 if roll(i*13+2).randf()<.5 else -1
	for flip in [side,-side]:
		if info.tank==flip:continue
		var w=3.1
		var d=minf(4.7,5.2*k.y)
		var front=2.67*k.y-.3
		if kind=="greenhouse":
			w=3.2
			d=minf(4.3,4.9*k.y)
			front=2.67*k.y-.7
		elif kind=="escape":
			w=1.08
			d=2.5
			front=1.4*k.y
			if b[1].scale.y<.99:return false
		var c=Vector2(flip*(x+w*.5+.03),front-d*.5)
		if not clear(at(b,c+Vector2(flip*.12,0)),b[3],Vector2(w*.5-.1,d*.5),.5,b[4].bounds[0][3]):continue
		if kind!="escape" and not clear(at(b,Vector2(c.x,front+1.3)),b[3],Vector2(.95,1.1),.42,b[4].bounds[0][3]):continue
		info["side"]=flip
		match kind:
			"garage":garage(b,flip,c,w,d)
			"greenhouse":greenhouse(b,flip,c,w,d)
			"escape":escape(b,flip,x,c,d)
		return true
	return false

func garage(b,side,c,w,d):
	var low=paint(Geo.new(),b)
	var high=paint(Geo.new(),b)
	var roof=paint(Geo.new(),b)
	var g=paint(Geo.new(),b)
	var tint=b[4].paint
	Parts.garage(g,low,high,roof,side,c.x,c.y,w,d,tint)
	var zf=c.y+d*.5
	var m=raise(b,[roof,high,low,g],[[Vector2(c.x+side*(w*.5-.05),c.y),Vector2(.1,d*.5)],[Vector2(c.x,c.y-d*.5+.1),Vector2(w*.5,.1)],[Vector2(c.x-w*.5+.15,zf-.06),Vector2(.16,.13)],[Vector2(c.x+w*.5-.15,zf-.06),Vector2(.16,.13)]],"works",150,tint,c)
	solid(m,b,Vector2(c.x-side*.32,c.y-d*.5+.62),Vector2(.95,.42))
	m["kind"]="garage"
	list.append(m)
	cover(m,b,c,Vector2(w,d)*.5)
	var g2=Geo.new()
	Parts.shutter(g2,w-.62)
	var first=arena.walls.size()
	arena.walls.append([at(b,Vector2(c.x,zf-.06)),b[3],Vector2(w*.5-.31,.09)])
	var leaf=g2.build(arena)
	leaf.position=Vector3(arena.walls[first][0].x,2.24,arena.walls[first][0].y)
	leaf.rotation.y=b[3]
	m["door"]=arena.wreckage.register(arena,first,[leaf],"works",95,"7f8480",at(b,Vector2(c.x,zf)))
	m["leaf"]=leaf
	spots.append({"do":"garage","p":at(b,Vector2(c.x,zf+.75)),"m":m})
	var box=Geo.new()
	Parts.chest(box,Vector3.ZERO,"a93f2c")
	spots.append(prize("tools",box,b,Vector2(c.x-side*.15,c.y+.1),m))

func prize(key,g,b,local,m):
	var node=g.build(arena)
	var p=at(b,local)
	node.position=Vector3(p.x,.07,p.y)
	node.rotation.y=b[3]
	return {"do":key,"p":p,"node":node,"m":m}

func greenhouse(b,side,c,w,d):
	var low=paint(Geo.new(),b)
	var high=paint(Geo.new(),b)
	var glass=paint(Geo.new(),b)
	var g=paint(Geo.new(),b)
	Parts.greenhouse(g,low,high,glass,side,c.x,c.y,w,d,b[4].paint)
	var zf=c.y+d*.5
	var m=raise(b,[high,low,g],[[Vector2(c.x+side*(w*.5-.36),c.y),Vector2(.36,d*.5)],[Vector2(c.x-side*.36,c.y-d*.5+.06),Vector2(w*.5-.37,.08)],[Vector2(c.x-w*.5+.31,zf-.06),Vector2(.31,.08)],[Vector2(c.x+w*.5-.31,zf-.06),Vector2(.31,.08)]],"timber",60,"cdbf9f",c)
	m["kind"]="greenhouse"
	m["glass"]=glass.build(arena)
	m.glass.material_override=pane()
	m.glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	list.append(m)
	# The frame is see-through, only the glass has to step aside.
	covers.append({"nodes":[m.glass],"c":at(b,c),"yaw":b[3],"half":Vector2(w,d)*.5,"m":m,"shut":false})
	var tray=Geo.new()
	Parts.tray(tray)
	spots.append(prize("herbs",tray,b,Vector2(c.x-side*.45,c.y-d*.5+.75),m))

static var glazing
static func pane():
	if glazing==null:
		glazing=StandardMaterial3D.new()
		glazing.vertex_color_use_as_albedo=true
		glazing.vertex_color_is_srgb=true
		glazing.albedo_color=Color(1,1,1,.3)
		glazing.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		glazing.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
		glazing.roughness=1.
	return glazing

func escape(b,side,x,c,d):
	var g=paint(Geo.new(),b)
	Parts.fire_escape(g,side,x,c.y,2.8*b[1].scale.y)
	var m=raise(b,[g],[[Vector2(c.x,c.y),Vector2(.52,d*.5)]],"works",80,Parts.RUST,c)
	m["kind"]="escape"
	m["p"]=at(b,c)
	list.append(m)

func standpipe(i):
	var info=houses[i]
	if not info.tank:return
	var b=district.buildings[i]
	var k=size(b)
	var g=paint(Geo.new(),b)
	var x=info.tank*3.74*k.x
	Parts.standpipe(g,info.tank,x,1.35*k.y)
	var c=Vector2(x+info.tank*.36,1.35*k.y)
	var m=raise(b,[g],[[c,Vector2(.3,.22)]],"works",45,"5f7f86",c)
	m["kind"]="tank"
	m["p"]=at(b,c+Vector2(info.tank*.5,.4))
	list.append(m)
	spots.append({"do":"valve","p":at(b,c+Vector2(info.tank*.85,0)),"m":m})

# Partition or stair landing. Both keep a lane as wide as the front door.
func inside(i):
	var info=houses[i]
	if info.address<0 or not info.plain or info.has("used") or info.address in [4,18,23]:return
	var b=district.buildings[i]
	var k=size(b)
	var rng=roll(i*17+3)
	var pick=rng.randf()
	var low=paint(Geo.new(),b)
	var high=paint(Geo.new(),b)
	var half=3.46*k.x
	var m
	if pick<(.62 if info.door else .3) and k.x>=.8 and k.y>=.8:
		var gap_width=2.35   # the dead need a whole cell of their grid to get in
		var z=.42*k.y
		Parts.partition(low,high,half,gap_width,z,b[4].paint,i)
		var c=(half+gap_width*.5)*.5
		var span=Vector2((half-gap_width*.5)*.5,.1)
		m=raise(b,[high,low],[[Vector2(-c,z),span],[Vector2(c,z),span]],"timber",75,"b9a987",Vector2(0,z))
		m["kind"]="partition"
	elif pick>.66 and k.x>=.84 and k.y>=.8:
		var side=1 if rng.randf()<.5 else -1
		var c=Vector2(side*(half-.76),2.56*k.y-.62)
		Parts.landing(low,high,side,c.x,c.y,i)
		m=raise(b,[high,low],[[c,Vector2(.74,.58)]],"timber",130,Parts.PLANK,c)
		m["kind"]="landing"
	else:return
	m["house"]=b
	m["upper"]=m.nodes[0]
	m["home"]=i
	list.append(m)

# A back door that opens into a tree or a wreck has been nailed up.
func close_back(i):
	var info=houses[i]
	if not info.door or info.has("sealed"):return
	var b=district.buildings[i]
	var k=size(b)
	var c=at(b,Vector2(0,-2.78*k.y-.95))
	var free=true
	for w in arena.walls:
		if w[0].distance_to(c)>w[2].length()+1.3 or w.size()>3 and w[3]==b[4].bounds[0][3]:continue
		for x in [-.4,0.,.4]:
			for y in [-.6,0.,.6]:
				if gap(c+Vector2(x,y).rotated(-b[3]),w)<.42:free=false
	if free:return
	var g=paint(Geo.new(),b)
	g.frame=g.frame*Transform3D(Basis.IDENTITY,Vector3(0,0,-2.62*k.y))
	Parts.boarded(g,2.6*k.x)
	var m=raise(b,[g],[[Vector2(0,-2.62*k.y),Vector2(1.28*k.x,.12)]],"timber",75,"a98557",Vector2(0,-2.62*k.y))
	m["kind"]="boards"
	list.append(m)

func cover(m,b,c,half,shut=false):
	covers.append({"nodes":m.nodes.slice(0,2),"c":at(b,c),"yaw":b[3],"half":half,"m":m,"shut":shut})

# ---- hidden rooms ------------------------------------------------------------------
func hide():
	var rng=roll(11)
	if force==-2 or force==-1 and rng.randf()>CHANCE:return
	var kinds=[CELLAR,SHELF,CONTAINER,BUNKER]
	var order=[]
	while kinds:order.append(kinds.pop_at(rng.randi_range(0,kinds.size()-1)))
	if force>=0:order=[force]
	var hosts=range(houses.size())
	for i in hosts.size():
		var j=rng.randi_range(i,hosts.size()-1)
		var temp=hosts[i]
		hosts[i]=hosts[j]
		hosts[j]=temp
	for kind in order:
		for i in hosts:
			if houses[i].index==3 or not houses[i].plain:continue
			var b=district.buildings[i]
			var tale=kind*3+rng.randi_range(0,2)
			if [cellar,hidden_room,container,bunker][kind].call(i,b,tale):
				secret.merge({"kind":kind,"tale":tale,"host":i})
				return

func cellar(i,b,tale):
	var info=houses[i]
	var k=size(b)
	if info.address<0 or k.x<.92 or k.y<.82 or info.address in [4,18,23]:return false
	info["used"]=true
	var side=1 if roll(i+90).randf()<.5 else -1
	var c=Vector2(side*(3.46*k.x-HOLE.x-.35),2.56*k.y-HOLE.y-.5)
	var p=at(b,c)
	var node=Node3D.new()
	arena.add_child(node)
	node.position=Vector3(p.x,0,p.y)
	node.rotation.y=b[3]
	var rug=Geo.new()
	Hidden.rug(rug,HOLE)
	secret={"p":p,"yaw":b[3],"node":node,"rug":rug.build(node,Geo.Paint.UNIFORM),"spot":at(b,c-Vector2(side*(HOLE.x+.42),0)),"stash":at(b,c-Vector2(side*(HOLE.x+.42),0)),"targets":[],"wall":[p,b[3],HOLE+Vector2(.12,.12)]}
	secret["tale"]=tale
	return true

func open_pit():
	var g=Geo.new()
	Hidden.pit(g,HOLE,1.08,secret.tale)
	var pit=g.build(secret.node)
	pit.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/cellar.gdshader")
	mat.set_shader_parameter("anchor",secret.p)
	mat.set_shader_parameter("axis",Vector2.from_angle(-secret.yaw))
	mat.set_shader_parameter("opening",HOLE)
	mat.set_shader_parameter("lantern",secret.node.transform*Vector3(.35,-.75,.1))
	pit.material_override=mat
	# Projection happens in the shader, so the box must not cull it early.
	pit.custom_aabb=AABB(Vector3(-3,-2,-3),Vector3(6,4,6))
	var rim=Geo.new()
	Hidden.hatch(rim,HOLE,true)
	rim.build(secret.node,Geo.Paint.STRUCTURE)

func hidden_room(i,b,tale):
	var info=houses[i]
	if not info.door:return false
	var k=size(b)
	var w=minf(4.5,7.1*k.x-.3)
	var d=2.85
	var back=-2.78*k.y
	# The room takes the ground kept for its own back door, and only that.
	blocked.erase(info.yard)
	if w<3.9 or not clear(at(b,Vector2(0,back-d*.5-.1)),b[3],Vector2(w*.5,d*.5-.05),.45,b[4].bounds[0][3]):
		blocked.append(info.yard)
		return false
	info["sealed"]=true
	info["used"]=true
	var frame=func():
		var g=paint(Geo.new(),b)
		g.frame=g.frame*Transform3D(Basis.IDENTITY,Vector3(0,0,back))
		return g
	var low=frame.call()
	var high=frame.call()
	var roof=frame.call()
	var g=frame.call()
	Hidden.lean_room(g,low,high,roof,w,d,TINTS[i%4],tale)
	var m=raise(b,[roof,high,low,g],[[Vector2(-w*.5+.1,back-d*.5),Vector2(.1,d*.5)],[Vector2(w*.5-.1,back-d*.5),Vector2(.1,d*.5)],[Vector2(0,back-d+.1),Vector2(w*.5,.1)]],"timber",110,TINTS[i%4],Vector2(0,back-d*.5))
	solid(m,b,Vector2(-w*.5+.72,back-d+1.2),Vector2(.44,.9))
	solid(m,b,Vector2(w*.5-.6,back-d+1.2),Vector2(.42,.88))
	m["kind"]="room"
	list.append(m)
	cover(m,b,Vector2(0,back-d*.5),Vector2(w,d)*.5,true)
	covers.back()["house"]=b
	var width=2.5*k.x+.16
	var gs=Geo.new()
	Hidden.shelf(gs,width)
	var first=arena.walls.size()
	var c=at(b,Vector2(0,-2.5*k.y))
	arena.walls.append([c,b[3],Vector2(width*.5,.2)])
	var leaf=gs.build(arena)
	leaf.position=Vector3(c.x,.07,c.y)
	leaf.rotation.y=b[3]
	var t=arena.wreckage.register(arena,first,[leaf],"timber",80,Parts.PLANK,c)
	var marks=paint(Geo.new(),b)
	marks.frame=marks.frame*Transform3D(Basis.IDENTITY,Vector3(0,0,-2.5*k.y+.1))
	Hidden.scrapes(marks,width)
	marks.build(arena,Geo.Paint.STRUCTURE).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	secret={"p":c,"yaw":b[3],"leaf":leaf,"door":t,"slide":Vector2(-1.35*k.x-.3,-.62).rotated(-b[3]),"spot":at(b,Vector2(0,-2.5*k.y+.75)),"stash":at(b,Vector2(0,back-1.35)),"targets":[m,{"t":t}],"m":m}
	return true

# Freestanding rooms look for a yard behind or beside a house.
func plot(b,half,front):
	var k=size(b)
	for spot in [Vector2(0,-2.8*k.y-half.y-1.5),Vector2(2.2,-2.8*k.y-half.y-1.2),Vector2(-2.2,-2.8*k.y-half.y-1.2),Vector2(3.8*k.x+half.x+.9,0),Vector2(-3.8*k.x-half.x-.9,0),Vector2(3.8*k.x+half.x+.9,-2.5),Vector2(-3.8*k.x-half.x-.9,-2.5),Vector2(6.,-2.8*k.y-half.y-1.),Vector2(-6.,-2.8*k.y-half.y-1.)]:
		if clear(at(b,spot),b[3],half,.55) and clear(at(b,spot+front),b[3],Vector2(.9,.9),.45):return spot
	return null

func container(_i,b,tale):
	var w=5.6
	var d=3.
	var side=1 if roll(tale+40).randf()<.5 else -1
	var c=plot(b,Vector2(w,d)*.5,Vector2(side*(w*.5+1.1),0))
	if c==null:return false
	keep(at(b,c),b[3],Vector2(w*.5+.4,d*.5+.4))
	keep(at(b,c+Vector2(side*(w*.5+1.1),0)),b[3],Vector2(1.,1.))
	var tint=["8c4a33","3f6a78","9a7a35","4f6a50"][roll(tale+44).randi_range(0,3)]
	var frame=func():
		var g=paint(Geo.new(),b)
		g.frame=g.frame*Transform3D(Basis(Vector3.UP,0. if side>0 else PI),Vector3(c.x,0,c.y))
		return g
	var low=frame.call()
	var high=frame.call()
	var roof=frame.call()
	var g=frame.call()
	Hidden.container(g,low,high,roof,w,d,tint,tale)
	Hidden.drag_marks(g,w*.5)
	var m=raise(b,[roof,high,low,g],[[c+Vector2(0,d*.5-.06),Vector2(w*.5,.08)],[c-Vector2(0,d*.5-.06),Vector2(w*.5,.08)],[c-Vector2(side*(w*.5-.06),0),Vector2(.08,d*.5)]],"rig",190,tint,c)
	solid(m,b,c+side*Vector2(2.1-w*.5,.55-d*.5),Vector2(1.75,.42))
	m["kind"]="container"
	list.append(m)
	cover(m,b,c,Vector2(w,d)*.5,true)
	var gs=Geo.new()
	Hidden.seal(gs,d-.16)
	var q=at(b,c+Vector2(side*(w*.5-.04),0))
	var first=arena.walls.size()
	arena.walls.append([q,b[3],Vector2(.09,d*.5-.06)])
	var leaf=gs.build(arena)
	leaf.position=Vector3(q.x,0,q.y)
	leaf.rotation.y=b[3]+(0. if side>0 else PI)
	var t=arena.wreckage.register(arena,first,[leaf],"rig",150,"7d4a34",q)
	secret={"p":q,"yaw":b[3],"leaf":leaf,"door":t,"swing":true,"spot":at(b,c+Vector2(side*(w*.5+.8),0)),"stash":at(b,c+side*Vector2(.4,.5)),"targets":[m,{"t":t}],"m":m}
	return true

func bunker(i,b,tale):
	var w=4.9
	var d=4.
	# The courier needs another house to have died beside.
	var post=null
	for j in houses.size():
		var k=(i+3+j)%houses.size()
		var h=district.buildings[k]
		if k==i or houses[k].index==3 or h[0].distance_to(b[0])<11.:continue
		for x in [-2.75,2.75]:
			var p=at(h,Vector2(x*size(h).x,2.67*size(h).y+.75))
			if p.distance_to(Vector2.ZERO)<7. or not clear(p,h[3],Vector2(.45,.3),.34,h[4].bounds[0][3]) and x>0:continue
			if arena.walls.all(func(v):return gap(p,v)>.3) and arena.barrels.all(func(v):return v[0].distance_to(p)>.9):
				post=[p,h[3]]
				break
		if post:break
	if post==null:return false
	var c=plot(b,Vector2(w*.5+.5,d*.5+.4),Vector2(0,d*.5+1.4))
	if c==null:return false
	keep(at(b,c),b[3],Vector2(w*.5+.6,d*.5+.5))
	keep(at(b,c+Vector2(0,d*.5+1.2)),b[3],Vector2(1.,1.))
	var frame=func():
		var g=paint(Geo.new(),b)
		g.frame=g.frame*Transform3D(Basis.IDENTITY,Vector3(c.x,0,c.y))
		return g
	var low=frame.call()
	var high=frame.call()
	var roof=frame.call()
	var g=frame.call()
	Hidden.bunker(g,low,high,roof,w,d,tale)
	var wing=w*.5-.95
	var m=raise(b,[roof,high,low,g],[[c+Vector2(-w*.5+.1,0),Vector2(.36,d*.5)],[c+Vector2(w*.5-.1,0),Vector2(.36,d*.5)],[c+Vector2(0,-d*.5+.08),Vector2(w*.5,.34)],[c+Vector2(-.95-wing*.5,d*.5-.18),Vector2(wing*.5,.18)],[c+Vector2(.95+wing*.5,d*.5-.18),Vector2(wing*.5,.18)]],"works",520,Parts.CONCRETE,c)
	solid(m,b,c+Vector2(-w*.5+.82,-.35),Vector2(.44,.9))
	solid(m,b,c+Vector2(w*.5-.86,-.35),Vector2(.44,.92))
	m["kind"]="bunker"
	list.append(m)
	cover(m,b,c,Vector2(w,d)*.5,true)
	var gs=Geo.new()
	Hidden.blast_door(gs)
	var q=at(b,c+Vector2(0,d*.5-.18))
	var first=arena.walls.size()
	arena.walls.append([q,b[3],Vector2(.95,.14)])
	var leaf=gs.build(arena)
	leaf.position=Vector3(q.x,.04,q.y)
	leaf.rotation.y=b[3]
	var t=arena.wreckage.register(arena,first,[leaf],"works",620,"59624f",q)
	var body=Geo.new()
	Hidden.courier(body)
	var fallen=body.build(arena,Geo.Paint.UNIFORM)
	fallen.position=Vector3(post[0].x,0,post[0].y)
	fallen.rotation.y=post[1]+.25
	secret={"p":q,"yaw":b[3],"leaf":leaf,"door":t,"slide":Vector2(-1.75,0).rotated(-b[3]),"spot":at(b,c+Vector2(0,d*.5+.75)),"stash":at(b,c+Vector2(-.25,-d*.5+1.05)),"targets":[m,{"t":t}],"m":m,"post":post[0],"code":100+roll(71).randi_range(11,888),"pad":at(b,c+Vector2(1.2,d*.5+.04))}
	pads(false)
	return true

func pads(ready):
	if is_instance_valid(secret.get("pad_node")):secret.pad_node.queue_free()
	var g=Geo.new()
	Hidden.keypad(g,Vector3(0,1.25,0),ready)
	secret["pad_node"]=g.build(arena)
	secret.pad_node.position=Vector3(secret.pad.x,0,secret.pad.y)
	secret.pad_node.rotation.y=secret.yaw

# ---- in play --------------------------------------------------------------------------
func enter(g,saved):
	for key in saved:s[key]=saved[key].duplicate() if saved[key] is Array else saved[key]
	for m in list:
		if m.kind=="garage" and s.garage:lift(m,true)
	for item in spots:
		if item.has("node") and s[item["do"]]:used(item)
	if s.valve:g.op.front.water(g,list.filter(func(m):return m.kind=="tank")[0].p)
	if secret:
		if s.code and secret.has("pad"):pads(true)
		if s.open:unlock(g,true)
	g.reroute()

func pack():
	var out=s.duplicate(true)
	return out

func used(item):
	# An emptied tray or box stays, only lower and without its glow.
	item.node.scale.y=.4

func lift(m,instant=false):
	drop_wall(m.door)
	if instant:m.leaf.scale.y=.07
	else:m["moving"]=1.
	for c in covers:
		if is_same(c.m,m):c.nodes.append(m.leaf)

func drop_wall(t):
	for w in t.bounds:arena.walls.erase(w)
	# Blasts must not cut a leaf that has already moved out of its frame.
	t.intact=false

func refresh(g):
	g.reroute()
	g.origin=Vector2i(99,99)
	g.expedition.dirty=true

func unlock(g,instant=false):
	s.open=true
	var kind=secret.kind
	if kind==CELLAR:
		if not secret.has("shown"):
			secret["shown"]=true
			secret.rug.visible=false
			arena.walls.append(secret.wall)
			open_pit()
	elif secret.door.intact and secret.door.hp.all(func(v):return v>0.):
		drop_wall(secret.door)
		secret["moving"]=0. if instant else 1.
		pose(1. if instant else 0.)
	if not secret.has("light"):
		secret["light"]=g.fx_field.marker(g,secret.stash,"ffcf8a",1.7 if kind!=CELLAR else 1.1)
		secret.light.omni_range=4.6
	stash(g)
	for c in covers:
		if c.shut:c.shut=false
	g.reroute()
	g.origin=Vector2i(99,99)

func pose(t):
	if not secret.has("leaf"):return
	if secret.has("swing"):
		# The seal end folds outwards as one leaf along the container side.
		if not secret.has("rest"):secret["rest"]=[secret.leaf.position,secret.leaf.rotation.y]
		var turn=secret.rest[1]
		var hinge=Vector3(0,0,-1.22).rotated(Vector3.UP,turn)
		var a=t*2.75
		secret.leaf.rotation.y=turn+a
		secret.leaf.position=secret.rest[0]+hinge-hinge.rotated(Vector3.UP,a)
		return
	if not secret.has("rest"):secret["rest"]=[secret.leaf.position,0.]
	secret.leaf.position=secret.rest[0]+Vector3(secret.slide.x,0,secret.slide.y)*t

func stash(g):
	if is_instance_valid(secret.get("box")):return
	var m=Geo.new()
	if secret.kind==CELLAR:Parts.chest(m,Vector3.ZERO,"6f563d")
	else:Parts.chest(m,Vector3.ZERO,["","576a78","9a7a35","4f5a45"][secret.kind])
	secret["box"]=m.build(g.level)
	secret.box.rotation.y=secret.yaw
	secret.box.scale=Vector3(.8,.8 if not s.done else .3,.8)
	secret.box.position=g.surface(secret.stash,.08)

func pressure(g,p,r,damage):
	# A blast on the floor lifts the hatch and burns the rug away.
	if secret and secret.kind==CELLAR and not s.open and damage>40. and p.distance_to(secret.p)<minf(r,3.4):
		found(g)
		unlock(g)

func found(g):
	if not s.seen:
		s.seen=true
		g.sound.play("rattle")
	g.expedition.dirty=true

func broken(m):return m.t.hp.any(func(v):return v<=0.)

func tick(g,dt):
	opening=maxf(0.,opening-dt)
	for m in list:
		if m.has("moving"):
			m.moving=maxf(0.,m.moving-dt*1.4)
			m.leaf.scale.y=lerpf(.07,1.,m.moving)
			if m.moving==0.:m.erase("moving")
	if secret and secret.get("moving",0.)>0.:
		secret.moving=maxf(0.,secret.moving-dt*1.25)
		pose(1.-smoothstep(0.,1.,secret.moving))
	var me=g.flat(g.player)
	if not g.convoy.driving and not g.story.near:offer(g,me)
	pulse-=dt
	if pulse>0.:return
	pulse=.2
	for i in list.size():
		var m=list[i]
		if m.has("glass") and is_instance_valid(m.glass) and m.t.hp.any(func(v):return v<m.t.max):
			var p=m.t.pos
			m.glass.queue_free()
			covers=covers.filter(func(c):return c.m!=m)
			if not i in s.fell:arena.wreckage.scatter(g,g.surface(p,1.4),Vector2.ZERO,"prop","94b8be",10)
		if m.solids and not m.t.intact:
			for w in m.solids:arena.walls.erase(w)
			m.solids=[]
			refresh(g)
		if m.gone or not broken(m):continue
		m.gone=true
		if i in s.fell:continue
		s.fell.append(i)
		g.expedition.dirty=true
		if m.kind=="escape":
			# The whole landing comes down on whoever stands below it.
			g.blast(m.p,1.9,95,null,"FALLING STEEL")
			g.sound.play("metal")
			g.op.threat.noise(m.p,"blast",12.,2.,1.)
		elif m.kind=="tank" and not s.valve:release(g,m)
	if secret and not s.open and secret.targets.any(broken):
		found(g)
		unlock(g)
		g.expedition.dirty=true
	if secret and not s.seen and secret.p.distance_to(me)<3.6:found(g)
	# Knocking from inside a sealed container can be heard before it is seen.
	if secret and secret.tale==6 and not s.open and opening<=0. and secret.p.distance_to(me)<13.:
		opening=4.4
		g.sound.play("knock",-13.)

func spot_open(item):
	match item["do"]:
		"garage":return not s.garage and not broken({"t":item.m.door})
		"valve":return not s.valve and not broken(item.m)
		"tools","herbs":return not s[item["do"]]
	return false

const LABELS={"garage":"RAISE THE DOOR","valve":"OPEN THE VALVE","tools":"TAKE THE TOOLBOX","herbs":"PICK HERBS"}

func offer(g,me):
	var best=REACH
	for item in spots:
		var d=item.p.distance_to(me)
		if d>=best or not spot_open(item) or item.has("node") and not sees(g,me,item.p):continue
		best=d
		g.story.near={"kind":"annex","label":LABELS[item["do"]],"item":item}
	if secret==null:return
	if secret.has("post") and not s.code and not s.open and secret.post.distance_to(me)<best:
		best=secret.post.distance_to(me)
		g.story.near={"kind":"annex","label":"READ THE ORDERS","item":{"do":"code"}}
	if not s.open and secret.spot.distance_to(me)<minf(best,1.7) and sees(g,me,secret.spot):
		var label=["LIFT THE RUG","MOVE THE SHELF","BREAK THE SEAL","ENTER THE CODE    /    %d"%secret.get("code",0) if s.code else "DOOR CODE NEEDED"][secret.kind]
		g.story.near={"kind":"annex","label":label,"item":{"do":"open"}}
	elif s.open and not s.done and secret.stash.distance_to(me)<minf(best,1.7) and sees(g,me,secret.stash):
		g.story.near={"kind":"annex","label":"OPEN THE STASH","item":{"do":"stash"}}

# Prompts must not reach through a wall.
func sees(g,a,b):
	var n=ceili(a.distance_to(b)/.2)
	for i in range(1,n):
		var p=a.lerp(b,float(i)/n)
		for w in arena.walls:
			if w[0].distance_squared_to(p)<20. and w!=(secret.get("wall") if secret else null) and gap(p,w)<0.:return false
	return true

func interact(g,item):
	var it=item.item
	match it["do"]:
		"garage":
			if s.garage:return
			s.garage=true
			lift(it.m)
			g.sound.play("metal")
			g.op.threat.noise(it.p,"radio",11.,2.,1.4)
			refresh(g)
		"valve":
			if not s.valve:release(g,it.m)
		"tools":
			if s.tools:return
			s.tools=true
			used(it)
			g.tools+=1
			g.scrap+=6
			g.sound.play("pickup")
			g.notify_player("TOOLBOX    /    +6 SCRAP")
			refresh(g)
		"herbs":
			if s.herbs:return
			s.herbs=true
			used(it)
			g.heal(20)
			g.sound.play("pickup")
			g.notify_player("FRESH HERBS    /    +20 HP")
			refresh(g)
		"code":
			s.code=true
			pads(true)
			g.sound.play("pickup")
			g.story.say(g,"DOOR CODE    /    %d"%secret.code)
			refresh(g)
		"open":
			found(g)
			if secret.kind==BUNKER and not s.code:
				g.story.say(g,"AN OFFICER ON THIS MAP CARRIES THE CODE")
				return
			g.sound.play(["planks","scrape","metal","metal"][secret.kind])
			g.op.threat.noise(secret.p,"radio",9.,1.6,1.2)
			unlock(g)
			if secret.kind==CELLAR:g.player.position=g.surface(g.resolve(secret.stash,.34))
			# Something had been scratching at the inside of that seal.
			if secret.tale==6:
				for i in 2:g.op.threat.spawn(g,g.resolve(secret.stash+Vector2(.4*i-.2,0),.3),0,false,3)
			refresh(g)
		"stash":claim(g)

func release(g,m):
	s.valve=true
	g.op.front.water(g,m.p)
	g.sound.play("crush")
	for i in (8 if g.reduced else 18):
		var dir=Vector2.from_angle(i*2.4)
		g.particle(g.surface(m.p,.6),g.world(dir*(1.2+.12*i),2.2+.1*(i%5)),.09,"8fc4d8" if i%3 else "d8ecef",.7,true)
	for z in g.enemies.duplicate():
		var away=g.flat(z)-m.p
		if away.length()<3.2 and z.kind!=7:z.knock=away.normalized()*7.
	g.notify_player("WATER RELEASED")
	refresh(g)

func claim(g):
	if s.done:return
	s.done=true
	var o=g.op
	secret.box.scale.y=.3
	g.op.discover(g,"room",secret.tale)
	o.s.caches+=1
	o.build.smart_loot(g)
	var pay=10
	match secret.kind:
		CELLAR:
			g.heal(30)
			g.tools+=1
		SHELF:
			g.scrap+=8
			pay=16
		CONTAINER:
			g.ammo[g.gun]=g.capacity(g.gun)
			g.armor+=1
			pay=12
		BUNKER:
			g.drop(g.resolve(secret.stash+Vector2(0,1.1).rotated(-secret.yaw),.36),[19,15,17,13][mini(3,g.room)])
			if not o.Rules.active(o.s,o.Rules.ISOLATED):o.s.calls+=1
			else:pay+=12
			pay+=6
	g.scrap+=pay
	g.sound.play("pickup")
	g.notify_player("HIDDEN ROOM    /    +%d SCRAP"%pay)
	g.story.say(g,Tales.line(secret.tale,g.language))
	refresh(g)

# ---- visibility --------------------------------------------------------------------------
func reveal(p,dt):
	if secret and is_instance_valid(secret.get("pad_node")):secret.pad_node.visible=secret.m.nodes[1].visible
	for c in covers:
		if not c.m.t.intact:continue
		var hidden=false
		if not c.shut:
			for back in [0.,1.1,2.2]:
				var q=(p+Vector2(0,back)-c.c).rotated(c.yaw).abs()
				if q.x<c.half.x+.45 and q.y<c.half.y+.45:hidden=true
			if c.has("house") and not c.house[1].visible:hidden=true
		for n in c.nodes:
			n.transparency=move_toward(n.transparency,1. if hidden else 0.,dt*6)
			n.visible=n.transparency<.987
	for m in list:
		if m.has("upper") and m.t.intact:
			var top=m.house[1]
			m.upper.visible=top.visible and m.house[4].intact
			m.upper.transparency=top.transparency
