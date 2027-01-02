extends RefCounted
# One big moment per wide region, set off by shooting a worn part of a landmark:
# a tower comes down, a wagon rolls, steel runs. This file finds the ground for
# it while the map is built, takes the shot, keeps the clock, hurts whoever is in
# the way, checks that every way stays open, and writes it into the save.
# What a moment looks like is in setpieces_*.gd, one small class per region.
# How to write one: docs/progress/setpieces.md
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Marks=preload("res://old/ground_marks.gd")
# Regions 0-10, 11-21, 22-32. A book that is not written yet is no error.
const BOOKS=["res://old/setpieces_a.gd","res://old/setpieces_b.gd","res://old/setpieces_c.gd"]
enum {IDLE,WARN,RUN,DONE}
const TOUGH=62.       # what the worn part takes, two or three good hits
const NAME="LANDMARK" # source of the damage in the reports
const HEAR=26.        # the noise calls everybody within this
const LAMP=Color("ffb14a")

class Piece:
	extends RefCounted
	var k              # the frame below, it has all the helpers
	var SITES=[]       # [x,y,degrees] in drawing metres, the first with room is taken
	var ROOM=[]        # [x,z,half x,half z] of its own ground, kept clear of filler
	var WARN=1.5       # seconds between the shot and the first harm
	var WIDE=4.5       # metres the camera steps back while it happens
	var HARM=[[0,0]]   # [x,z] where it surely hits, for the test
	var STILL=false    # idle() moves none of its models, so they can be drawn as one
	var FILM=[.2,.7,1.4,2.4] # seconds of run() worth a picture, for the test
	func build():pass            # what stands there, its walls and its trigger
	func idle(_g,_dt):pass       # while nobody has touched it, only when near
	func struck(_g):pass         # hit, but still holding
	func warn(_g,_t,_dt):pass
	func begin(_g):pass          # the moment it lets go
	func run(_g,_t,_dt):return true   # true when it is over
	func rest(_g):pass           # how it lies afterwards, also after loading
	# Optional: func after(g,dt), every frame near it once it is over.
	static func on(t,dt,x):return t>=x and t-dt<x

var play              # the piece of this region
var arena
var at=Vector2.ZERO
var yaw=0.
var root              # its own metres: x to the right, z towards its front
var phase=IDLE
var t=0.
var hp=TOUGH
var part              # wall of the worn part
var part_at=Vector3.ZERO
var bulb
var walls=[]          # what it stands on before
var left=[]           # what stays in the way afterwards: [point, yaw, half]
var hits={}
var dice=RandomNumberGenerator.new()
var beat=0.
var wide=0.           # added to the height of the picture by main.gd
var nodes=[]          # warnings on the ground
var notes={}          # what a piece wants to find again after loading
var loading=false
var lasting=false
var lights=[]
const MOST=70
var took=0            # what the player was dealt, for the test
static var draft={}   # region: class, for tests

# The frame and its piece hold each other. The map that goes away lets go of both,
# or every load would leave one behind with all its drawings.
func close():
	if play:play.k=null
	play=null
	drawn.clear()

# ---- while the map is built --------------------------------------------------
# Called with the houses in place and before the filler, so that nothing else
# takes the ground. A save from before there were moments gets none, or its
# streets would be dealt differently than they were.
var asleep=false
func claim(b):
	if asleep:return
	play=pick(b.area.id)
	if not play:return
	play.k=self
	lasting=play.has_method("after")
	arena=b.arena
	dice.seed=arena.layout_seed*7+b.area.id*131+3
	for s in play.SITES:
		at=b.area.to(Vector2(s[0],s[1]))
		yaw=deg_to_rad(s[2])-b.area.plan.TURN
		if fits(b):break
		at=Vector2.INF
	if at==Vector2.INF:
		b.missed.append(["set piece",Vector2(play.SITES[0][0],play.SITES[0][1])])
		play=null
		return
	for v in play.ROOM:b.keep(p(v[0],v[1]),Vector2(v[2],v[3]),yaw)
	root=Node3D.new()
	arena.add_child(root)
	root.position=Vector3(at.x,b.area.height(at),at.y)
	root.rotation.y=yaw
	play.build()

static func pick(id):
	if draft.has(id):return draft[id].new()
	var path=BOOKS[id/11]
	if not ResourceLoader.exists(path):return null
	var row=load(path).BOOK.get(id)
	return row.new() if row else null

func fits(b):
	var calls=[Vector2.ZERO]+b.area.plan.EVACS.map(func(v):return b.area.to(Vector2(v[0],v[1])))
	for v in play.ROOM:
		var q=p(v[0],v[1])
		# It is drawn for level ground.
		for x in [-1,0,1]:
			for z in [-1,1]:
				if absf(b.area.height(p(v[0]+x*v[2],v[1]+z*v[3]))-b.area.height(at))>.12:return false
		for o in calls:
			var d=(o-q).rotated(yaw).abs()-Vector2(v[2],v[3])
			if maxf(d.x,d.y)<3.:return false
		if not b.area.inside(q) or not b.open(q,[v[2],v[3]],yaw,.1,true):return false
		for o in b.area.posts+b.area.entries+[b.area.start_point()]:
			var d=(o-q).rotated(yaw).abs()-Vector2(v[2],v[3])
			if maxf(d.x,d.y)<2.2:return false
	return true

const APART=15.
func crowded(g):
	if not g.op.enabled:return false
	var beat=g.expedition.beat
	if beat.live():
		var spots=beat.s.get("spots",[]).duplicate()
		if beat.s.kind=="truck":spots.append(beat.truck()[0])
		if beat.s.kind=="siege":spots.append(beat.house(g)[0])
		if spots.any(func(v):return at.distance_to(v)<APART):return true
	return g.op.director.active().any(func(j):return j.pos.distance_to(at)<APART)

# Ground of the moment, for events and middle parts that look for a place.
func taken(q):
	if not play:return false
	return q.distance_to(at)<5. or part and q.distance_to(part[0])<3.5 or play.HARM.any(func(v):return q.distance_to(p(v[0],v[1]))<4.5)

# ---- drawing, in metres of the piece ------------------------------------------
func p(x,z):return at+Vector2(x,z).rotated(-yaw)
func way(x,z):return Vector2(x,z).rotated(-yaw).normalized()
func own(q):return (q-at).rotated(yaw)
func spot(v:Vector3):return root.transform*v

# draw gets a geometry.gd and works in the metres of the new node.
func model(draw:Callable,where=Vector3.ZERO,look=Geo.Paint.MACHINE,parent=null):
	var g=Geo.new()
	draw.call(g)
	var n=g.build(parent if parent else root,look)
	n.position=where
	drawn[n.mesh]=g
	return n

# Every node costs a draw call and one more for its shadow. While nothing moves
# they are drawn together: before the shot if the piece says STILL, and for good
# once it is over. A node with the meta "live" stays alone, with all it carries.
var drawn={}         # mesh to the geometry it came from
var settled=false
var sheets=[]        # the common meshes
var hushed=[]        # nodes they stand in for
func gather():
	loosen()
	var rows={}
	collect(root,Transform3D.IDENTITY,rows)
	for key in rows:
		if rows[key].size()<2:continue
		var g=Geo.new()
		for v in rows[key]:
			var from=drawn[v[0].mesh]
			g.copy(v[1],[from.vertices,from.normals,from.colors])
			v[0].layers=0
			hushed.append(v[0])
		var n=g.build(root,key[0])
		n.cast_shadow=key[1]
		sheets.append(n)

func collect(at_,t,rows):
	for n in at_.get_children():
		if not n is Node3D or not n.visible or n.is_queued_for_deletion() or n.has_meta("live") or n==bulb:continue
		var own_=t*n.transform
		if n is MeshInstance3D and drawn.has(n.mesh):
			var key=[n.material_override if n.material_override else n.mesh.surface_get_material(0),n.cast_shadow]
			if not rows.has(key):rows[key]=[]
			rows[key].append([n,own_])
		collect(n,own_,rows)

func loosen():
	for n in sheets:n.free()
	for n in hushed:n.layers=1
	sheets.clear()
	hushed.clear()

# What shines by itself.
static var shining
func glow(draw:Callable,where=Vector3.ZERO,parent=null):
	var n=model(draw,where,Geo.Paint.MACHINE,parent)
	if not shining:
		shining=StandardMaterial3D.new()
		shining.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		shining.vertex_color_use_as_albedo=true
	n.material_override=shining
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

# Stands until the moment comes. A low one stops bodies, not shots.
func wall(x,z,hx,hz,low=false,turn=0.):
	var w=[p(x,z),yaw+turn,Vector2(hx,hz)]
	if low:w.append(-1)
	arena.walls.append(w)
	walls.append(w)
	return w

# The one part to shoot at: red, worn, hazard stripes and a warm lamp on every
# map, so that it is known at sight after the first time.
func trigger(x,z,hx,hz,draw=null,lamp=1.75):
	part=wall(x,z,hx,hz)
	part_at=Vector3(x,.8,z)
	model(draw if draw else func(g):box(g,hx,hz),Vector3(x,0,z)).set_meta("part",true)
	arena.fixtures.append(["glow",p(x,z),yaw,["ffa640",maxf(lamp,.9),3.4]])
	# Something grown brings its own light.
	if lamp<=0.:return
	bulb=Node3D.new()
	root.add_child(bulb)
	bulb.position=Vector3(x,lamp,z)
	model(func(g):
		g.rod(Vector3(0,-lamp+.5,0),Vector3(0,-.12,0),.035,"3d3b3a",1.,5)
		g.box(Vector3(0,-.12,0),Vector3(.24,.1,.24),"3d3b3a"),Vector3.ZERO,Geo.Paint.MACHINE,bulb)
	glow(func(g):g.solid(Vector3(0,.04,0),Vector3(.24,.26,.24),LAMP,.7,Vector3.ZERO,8),Vector3.ZERO,bulb)

# Light that belongs to it and goes out with it.
func light(x,z,y,tint,reach):
	arena.fixtures.append(["glow",p(x,z),yaw,[tint,y,reach]])
	lights.append(p(x,z))

# A brake box: the usual worn part.
static func box(g,hx,hz):
	g.box(Vector3(0,.09,0),Vector3(hx*2.,.18,hz*2.),"4a4644")
	g.box(Vector3(0,.66,0),Vector3(hx*1.8,1.,hz*1.7),"9c3b2a")
	g.box(Vector3(0,1.2,0),Vector3(hx*1.95,.12,hz*1.9),"b85a3a")
	P.hazard(g,Vector3(0,.5,hz*.88),hx*1.7,.34,5)
	for s in [-1,1]:P.flakes(g,Vector3(s*hx*.5,.9,hz*.9),Vector2(.4,.3),3,"5e3524")
	g.rod(Vector3(hx*.6,1.2,0),Vector3(hx*.9,1.62,.1),.05,"3d3b3a",1.,6)
	g.solid(Vector3(hx*.92,1.66,.1),Vector3(.16,.16,.16),"26232a",1.,Vector3.ZERO,7)

# ---- the shot ------------------------------------------------------------------
# From wreckage.gd: a round that ends on a wall, and every blast.
func shot(g,point,dir,amount):
	if not play or phase!=IDLE or not part or arena.wreckage.distance_to_wall(point+dir*.004,part)>.03:return false
	wear(g,amount,dir)
	return true

func pressure(g,point,r,amount):
	if not play or phase!=IDLE or not part or arena.wreckage.distance_to_wall(point,part)>r:return
	wear(g,amount,point.direction_to(part[0]))

func wear(g,amount,dir):
	# It holds while something else goes on right here, one thing at a time.
	hp=maxf(1.,hp-amount) if crowded(g) else hp-amount
	var q=spot(part_at)
	sparks(g,q-g.world(dir*.4),7,-dir)
	loosen()
	if hp>0.:
		hear(g,"metal",part[0],-9.,.8)
		play.struck(g)
		return
	start(g)

func start(g):
	loosen()
	phase=WARN
	t=0.
	hp=0.
	hits={}
	sparks(g,spot(part_at),18)
	hear(g,"wreck",part[0],-6.,.9)
	if g.op.enabled:
		g.op.threat.noise(at,"set piece",HEAR,3.5,play.WARN+2.5)
		for z in g.enemies:
			if z.has_meta("sleep") and g.flat(z).distance_to(at)<HEAR:z.remove_meta("sleep")
	dark(g)

# The lamp goes out with the part it belongs to.
func dark(g):
	if bulb:bulb.visible=false
	if g.air and part:
		for l in g.air.lamps.duplicate():
			if l.has("own") and (lights+[part[0]]).any(func(q):return l.foot.distance_to(q)<.05):g.air.lamps.erase(l)

# ---- the clock -------------------------------------------------------------------
func tick(g,dt):
	if not play:return
	var near=g.flat(g.player).distance_to(at)
	wide=move_toward(wide,play.WIDE*smoothstep(34.,22.,near)*float(phase in [WARN,RUN]),dt*(7. if phase==WARN else 3.))
	if dt<=0.:return
	if not settled:
		settled=true
		if phase==DONE or phase==IDLE and play.STILL:gather()
	if phase==DONE:
		# What keeps burning. Its blows are forgotten or the list would grow.
		if near<30. and lasting:
			if hits.size()>3:hits.clear()
			play.after(g,dt)
		return
	if phase==IDLE:
		if near>30.:return
		beat-=dt
		if bulb:bulb.get_child(1).visible=fposmod(g.run_time,1.1)<.72
		if beat<=0.:
			beat=dice.randf_range(1.1,2.6)
			sparks(g,spot(part_at)+Vector3.UP*.5,4)
			if near<17.:hear(g,"far_metal" if beat>1.9 else "sign_creak",part[0],-19.,1.2)
		play.idle(g,dt)
		return
	t+=dt
	if phase==WARN:
		play.warn(g,t,dt)
		if t<play.WARN:return
		phase=RUN
		t=0.
		clean()
		drop_walls()
		play.begin(g)
		return
	if play.run(g,t,dt):finish(g)

func finish(g):
	phase=DONE
	hits={}
	clean()
	play.rest(g)
	gather()
	arena.wreckage.dirty=true

func clean():
	for n in nodes:
		if is_instance_valid(n):n.queue_free()
	nodes.clear()

func drop_walls():
	for w in walls:arena.walls.erase(w)
	walls.clear()
	arena.wreckage.dirty=true

func busy():return play!=null and phase in [WARN,RUN]

# ---- harm -----------------------------------------------------------------------
# inside(point) says who is hit, out(point) which way they fly. Under one name of
# a blow nobody is hit twice.
func strike(g,inside:Callable,out:Callable,foes,hero,push=8.,blow="",word=NAME):
	if not hits.has(blow):hits[blow]={}
	var seen=hits[blow]
	for z in g.enemies.duplicate():
		if z.health<=0 or seen.has(z.get_instance_id()):continue
		var q=g.flat(z)
		if not inside.call(q):continue
		seen[z.get_instance_id()]=true
		var dir=out.call(q)
		# An Alpha is hurt by it and never finished by it.
		g.damage(z,mini(foes,ceili(z.vitality*.14)) if z.kind==7 else foes,dir,false,foes>=150,word)
		if is_instance_valid(z):z.knock=(z.knock+dir*push*(.3 if z.kind==7 else 1.)).limit_length(16.)
	var me=g.flat(g.player)
	var part=hero
	# Many small blows in a row never add up to a death from full health.
	hero=mini(hero,MOST-took)
	if hero>0 and not seen.has("hero") and g.state=="play" and inside.call(me):
		seen["hero"]=true
		took+=hero
		g.injure(hero,word,me-out.call(me))
	if g.op.enabled:
		for u in g.op.team.units:
			var id=u.node.get_instance_id()
			if part<=0 or u.hp<=0 or u.family==1 or seen.has(id) or not inside.call(g.flat(u.node)):continue
			seen[id]=true
			g.op.team.hurt(g,u,part,"",NAME)

func round_(g,c,r,foes,hero,push=8.,blow="",word=NAME):
	strike(g,func(q):return q.distance_to(c)<r,func(q):return c.direction_to(q),foes,hero,push,blow,word)

# Everybody within half a width of the line from a to b, pushed along dir or away.
func strip(g,a,b,half,foes,hero,push=8.,blow="",dir=null,word=NAME):
	strike(g,func(q):return Geometry2D.get_closest_point_to_segment(q,a,b).distance_to(q)<half,
		func(q):return dir if dir!=null else Geometry2D.get_closest_point_to_segment(q,a,b).direction_to(q),foes,hero,push,blow,word)

# Water or a heap that carries everybody within r of q along dir.
func wash(g,q,dir,r,dt):
	for z in g.enemies:
		if z.kind!=7 and z.health>0 and g.flat(z).distance_to(q)<r:z.knock=(z.knock+dir*dt*46.).limit_length(9.)
	var me=g.flat(g.player)
	if me.distance_to(q)<r and g.state=="play":g.player.position=g.surface(g.resolve(me+dir*3.4*dt,.34))

# Houses, cars, trees and drums in reach break the usual way.
func smash(g,c,r,amount):
	arena.wreckage.pressure(g,c,r,amount)
	if g.op.enabled:g.op.front.pressure(g,c,r,amount)
	for b in arena.barrels.duplicate():
		if b[0].distance_to(c)<r:g.explode(b)

# A blast that belongs to the piece: the fire of all explosions, a crater, and
# its own share of harm.
func boom(g,q,size,r,foes,hero,blow=""):
	g.burst(q,size)
	g.sound.blast(q-g.flat(g.player),size)
	smash(g,q,r*.85,70.+60.*size)
	round_(g,q,r,foes,hero,11.,blow)

# ---- what stays in the way ----------------------------------------------------------
# A wall is only set where everything around it can still be reached. Where the
# whole piece would close a way its thirds are tried. The rest is rubble one can
# climb over.
func block(g,x,z,hx,hz,turn=0.,low=false):
	if loading:return false
	var w=[p(x,z),yaw+turn,Vector2(hx,hz)]
	if low:w.append(-1)
	if clear_of(g,w):
		put(w)
		return true
	var long=Vector2.RIGHT if hx>hz else Vector2.DOWN
	var some=false
	for s in [-1,0,1]:
		var q=[w[0]+(long*maxf(hx,hz)*2./3.*s).rotated(-w[1]),w[1],Vector2(hx/3.,hz) if hx>hz else Vector2(hx,hz/3.)]
		if low:q.append(-1)
		if clear_of(g,q):
			put(q)
			some=true
	return some

func put(w):
	arena.walls.append(w)
	left.append(w)
	arena.wreckage.dirty=true

func clear_of(g,w):
	if not arena.area:return true
	for q in points(g):
		if arena.wreckage.distance_to_wall(q,w)<1.7:return false
	if g.walkable.is_empty():g.rebuild_navigation()
	if g.stale or g.mending:g.patch_navigation()
	var cells={}
	var c=g.nav_cell(w[0])
	var reach=ceili((w[2].length()+2.6)/.8)
	for x in range(-reach,reach+1):
		for y in range(-reach,reach+1):
			var key=c+Vector2i(x,y)
			if g.walkable.has(key):cells[key]=null
	# Cells of its own walls set a moment ago are not in the grid yet.
	for o in left:g.fence_cells(cells,o)
	var before=groups(cells)
	g.fence_cells(cells,w)
	return groups(cells)<=before

# Everything one still has to get to.
func points(g):
	var out=arena.area.posts+arena.area.entries
	for q in g.expedition.evac.sites if g.mode=="expedition" else []:out.append(q)
	for s in g.story.spots if g.story_mode else []:out.append(s.pos)
	for d in g.drops:out.append(d[0])
	return out

static func groups(cells):
	var seen={}
	var n=0
	for c in cells:
		if seen.has(c):continue
		var line=[c]
		seen[c]=true
		while line:
			var q=line.pop_back()
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if cells.has(q+d) and not seen.has(q+d):
					seen[q+d]=true
					line.append(q+d)
		# A corner of two or three cells is no place to get to.
		n+=int(seen.size()>0 and size_of(cells,c)>3)
	return n

static func size_of(cells,c):
	var line=[c]
	var got={c:true}
	while line and got.size()<5:
		var q=line.pop_back()
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if cells.has(q+d) and not got.has(q+d):
				got[q+d]=true
				line.append(q+d)
	return got.size()

# ---- signs, noise and dust --------------------------------------------------------------
func hear(g,key,q,db=-8.,pitch=1.):
	if g.sound.samples.has(key):g.sound.warning(key,q-g.flat(g.player),db,pitch)

# Knocks the camera and the crowd. 1 is a big blast.
func thump(g,q,size):
	g.pyro.shock.start(g,q,size)
	g.feel.boomed(g,q,size)
	g.shake=maxf(g.shake,.09*size)

# A tremble while something gives way, 0 to 1.
func tremble(g,q,force):
	var near=clampf(1.2-g.flat(g.player).distance_to(q)*.045,0.,1.)
	if g.shake_setting>0:g.shake=maxf(g.shake,.045*force*near)

func sparks(g,v,n,dir=null,tint="ffc25a"):
	for i in (n+1)/2 if g.reduced else n:
		var d=Vector2.from_angle(randf()*TAU) if dir==null else dir.rotated(randf_range(-.8,.8))
		g.particle(v,g.world(d*randf_range(.8,4.2),randf_range(.8,4.4)),randf_range(.03,.06),tint if i%3 else "fff0c4",randf_range(.35,.8),true)

# Dust that rolls away from a point over the ground.
func dust(g,q,n,size,speed=3.,tint=Color("a08c70"),alpha=.46):
	var air=g.air
	g.air.open(q,size*2.6,1.)
	for i in (n+1)/2 if g.reduced else n:
		var d=Vector2.from_angle(i*2.39996+randf())
		air.puff(g.surface(q+d*size*.3,.25),g.world(d*speed*randf_range(.45,1.2),randf_range(.1,1.)),air.DUST,.5*size,size*randf_range(1.5,2.6),randf_range(2.4,5.2),tint.darkened(randf()*.3),alpha*randf_range(.75,1.15),1.7,-.05,.8,0.,randf()*.1)

# Trickles from something that starts to give.
func crumbs(g,v,n=2,tint=Color("9a8a74")):
	for i in n:g.air.puff(v+Vector3(randf_range(-.6,.6),0,randf_range(-.6,.6)),Vector3(0,-1.6,0),g.air.DUST,.12,.7,1.1,tint,.4,.3,-1.4,.3)

func steam(g,v,vel,size,life=1.6,alpha=.4,tint=Color("d5dcdc")):
	g.air.puff(v,vel,g.air.STEAM,size*.35,size*1.7,life,tint,alpha,1.6,.12,.8)

# Drops thrown by water.
func spray(g,q,n,size=1.,dir=null):
	for i in (n+1)/2 if g.reduced else n:
		var d=Vector2.from_angle(randf()*TAU) if dir==null else dir.rotated(randf_range(-.7,.7))
		g.particle(g.surface(q,.3),g.world(d*randf_range(1.,4.6)*size,randf_range(1.6,5.4)*size),randf_range(.05,.13)*size,"cfe4e8" if i%2 else "a5cad4",randf_range(.5,1.),true)
	if randf()<.5:steam(g,g.surface(q,.5),g.world((dir if dir!=null else Vector2.from_angle(randf()*TAU))*randf_range(1.,3.4),randf_range(.8,2.6)),1.2*size,.8,.32)

# The shadow of what is about to come down. Move and scale it each frame.
func shadow(g,q,half,turn=0.):
	var n=MeshInstance3D.new()
	var r=RandomNumberGenerator.new()
	r.seed=5
	n.mesh=Marks.blot(1.,Color("0b090c"),.66,.62,r,.05)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(n)
	n.position=g.surface(q,.045)
	n.rotation.y=yaw+turn
	n.scale=Vector3(half.x*1.25,1.,half.y*1.25)
	nodes.append(n)
	return n

# The cracks the game shows before every heavy impact. open them with crack().
func cracks(g,q,r,tint="ff7a2e"):
	var n=g.disc(q,r,tint,.2,"crack")
	n.position=g.surface(q,.04)
	nodes.append(n)
	return n
func crack(n,u):Marks.open(n,u)

# A torn strip with arrowheads: something will come along here.
func arrows(g,a,b,half,tint="ff6a2e"):
	var n=g.op.elements.lane(a,a.direction_to(b),a.distance_to(b),half,tint)
	n.position=g.surface(a,.05)
	nodes.append(n)
	return n

# ---- things that move ----------------------------------------------------------------------
# Thrown from a to b in the metres of the piece: the same path every time, so
# that it lies at the same spot after loading. u runs from 0 to 1.
static func toss(node,a:Vector3,b:Vector3,top,u,turn:Vector3,last=Vector3.ZERO):
	u=clampf(u,0.,1.)
	node.position=a.lerp(b,u)+Vector3.UP*4.*top*u*(1.-u)
	node.rotation=last+turn*(1.-u)

# Height of a load that fell from h, with one short bounce. Lands after sqrt(h/11).
static func fall(t,h,bounce=.06):
	var y=h-11.*t*t
	if y>0.:return y
	var s=t-sqrt(h/11.)
	var v=sqrt(44.*h*bounce)
	return maxf(0.,v*s-11.*s*s)

# A sheet of water or steel that runs along x from its own place. flow() moves
# its front, u from 0 to 1. Water carries a crest of foam in front.
const FLOW=preload("res://old/setpiece_flow.gdshader")
func river(x,z,long,half,water=false,turn=0.):
	var n=Node3D.new()
	root.add_child(n)
	n.position=Vector3(x,.07,z)
	n.rotation.y=turn
	var sheet=MeshInstance3D.new()
	sheet.mesh=PlaneMesh.new()
	sheet.mesh.size=Vector2(long,half*2.)
	var mat=ShaderMaterial.new()
	mat.shader=FLOW
	mat.render_priority=-7
	mat.set_shader_parameter("field",preload("res://old/fire_noise.png"))
	mat.set_shader_parameter("size",Vector2(long,half*2.))
	mat.set_shader_parameter("water",float(water))
	sheet.material_override=mat
	sheet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.position.x=long*.5
	n.add_child(sheet)
	var r={"node":n,"mat":mat,"long":long,"half":half,"crest":null}
	if water:
		r.crest=glow(func(g):
			var d=RandomNumberGenerator.new()
			d.seed=int(long*31.)
			for i in int(half*9.):
				var a=d.randf()*TAU
				var c=Color("9fbcc2").lerp(Color("e8f1f1"),d.randf())
				g.solid(Vector3(cos(a)*d.randf()*.55,sin(a)*d.randf()*.55,d.randf_range(-.92,.92)*half),Vector3(d.randf_range(.3,.8),d.randf_range(.25,.6),d.randf_range(.5,1.3)),c,.6,Vector3(a,a*2.,a*3.),6),Vector3.ZERO,n)
	n.visible=false
	return r

func flow(g,r,u,dt):
	r.node.visible=true
	r.mat.set_shader_parameter("front",u)
	r.mat.set_shader_parameter("day",1.-.75*g.air.dark)
	if not r.crest:return
	var up=sin(PI*clampf(.12+u*.88,0.,1.))
	r.crest.visible=u<1.
	r.crest.position=Vector3(u*r.long,.42*up,0)
	r.crest.scale=Vector3(1.,.3+up,1.)
	r.crest.rotation.z-=dt*9.
	var turn=yaw+r.node.rotation.y
	for i in 1 if g.reduced else 3:
		var q=p(r.node.position.x,r.node.position.z)+Vector2(u*r.long,randf_range(-.9,.9)*r.half).rotated(-turn)
		spray(g,q,2,.8+.4*up,Vector2(1,0).rotated(-turn))

# A stream along its own y: core, skin and rim colour, then speed, spin, twist and
# how torn it is. grow() sets how far it has come and how solid it is.
const JET=preload("res://old/setpiece_jet.gdshader")
const FIRE=["ffe9a6","ff7a1e","5a1206",1.1,.5,.8,.44]
const STEAM=["f4f7f6","cdd6d6","9aa5a6",1.5,.12,.2,.46]
const WATER=["eef6f6","8fb4bd","3f6672",2.4,.1,.2,.4]
func jet(low,high,long,style,where=Vector3.ZERO,parent=null):
	var v=PackedVector3Array()
	var n=PackedVector3Array()
	var uv=PackedVector2Array()
	var ids=PackedInt32Array()
	for y in 13:
		var u=y/12.
		var r=lerpf(low,high,pow(u,1.3))
		for i in 15:
			var a=i*TAU/14.
			v.append(Vector3(cos(a)*r,u*long,sin(a)*r))
			n.append(Vector3(cos(a),0,sin(a)))
			uv.append(Vector2(i/14.,u))
			if y and i:
				var k=y*15+i
				ids.append_array([k,k-1,k-15,k-1,k-16,k-15])
	var rows=[]
	rows.resize(Mesh.ARRAY_MAX)
	rows[Mesh.ARRAY_VERTEX]=v
	rows[Mesh.ARRAY_NORMAL]=n
	rows[Mesh.ARRAY_TEX_UV]=uv
	rows[Mesh.ARRAY_INDEX]=ids
	var node=MeshInstance3D.new()
	node.mesh=ArrayMesh.new()
	node.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,rows)
	var mat=ShaderMaterial.new()
	mat.shader=JET
	mat.set_shader_parameter("field",preload("res://old/fire_noise.png"))
	for i in 3:
		var c=Color(style[i])
		mat.set_shader_parameter(["core","skin","rim"][i],Vector3(c.r,c.g,c.b))
	for i in 4:mat.set_shader_parameter(["speed","spin","twist","cut"][i],style[3+i])
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin=6.
	(parent if parent else root).add_child(node)
	node.position=where
	node.visible=false
	return node

func grow(g,j,front,fade=1.,cold=false):
	j.visible=fade>0. and front>0.
	j.material_override.set_shader_parameter("front",front*1.14)
	j.material_override.set_shader_parameter("fade",fade)
	if cold:j.material_override.set_shader_parameter("day",1.-.6*g.air.dark)

# The ball of a blast rides up on a stem of fire.
func pillar(g,q,n=13,size=1.):
	if g.reduced:n=(n+1)/2
	for j in n:
		var h=.6+j*.62*size
		g.pyro.emit(g.pyro.BURST_BALL,g.surface(q,h),Vector3(randf_range(-.5,.5),2.6+.2*j,randf_range(-.5,.5)),(2.1+.12*j)*size,.9+.06*j,.95,.95,.02*j)
		if j%2:g.air.puff(g.surface(q,h+1.),Vector3(randf_range(-.5,.5),3.4,randf_range(-.4,.4)),g.air.SMOKE,1.4*size,4.6*size,6.5,Color("2b2727"),.62,.6,.3,.9,.7,.3+.06*j)

# ---- save ----------------------------------------------------------------------------------
# Halfway through the warning it starts over, halfway through the rest it is over.
func export_state():
	if not play:return {}
	return {"id":arena.area.id,"phase":DONE if phase==RUN else phase,"hp":hp,"left":left.duplicate(true),"notes":notes.duplicate(true)}

func restore(g,data):
	if not play or data.get("id",-1)!=arena.area.id:return
	hp=data.hp
	notes=data.get("notes",{}).duplicate(true)
	if data.phase==IDLE:return
	if data.phase==WARN:
		start(g)
		return
	dark(g)
	drop_walls()
	phase=DONE
	# The walls were judged once and are taken as they were.
	loading=true
	play.rest(g)
	loading=false
	for w in data.left:put(w.duplicate())
