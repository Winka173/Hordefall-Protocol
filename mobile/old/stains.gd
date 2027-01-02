extends RefCounted
# What a fight leaves behind outside of gore.gd: blood that runs down cars,
# fences and low walls, bloody steps and drag marks, bullet marks that fit the
# gun, and what fire, frost, acid and current burn into the ground. One draw
# for all of it. A mark is written once and the shader ages it, so a quiet
# street costs nothing. Every ring reuses its oldest slot.
const Gore=preload("res://old/gore.gd")
const Ambience=preload("res://old/ambience.gd")
const Sound=preload("res://old/audio.gd")
enum {RUN,HOLE,BURN,RIME,BITE,FORK,BODY,SOLE,DRAG,GLASS,BARE}
enum {WALL,TREAD,FLOOR,SHOT}
const FULL=[70,200,100,90]
const LOW=[26,60,36,30]
# Height of the run on each kind of thing. The rest is tall.
const TALL={"car":.92,"fence":1.1,"bags":.82}
const LOW_WALL=.56
# Mark of a gun class on something hard: kind, metres, tint.
const DENT={"pistol":[HOLE,.2,"8d8478"],"smg":[HOLE,.17,"8d8478"],"rifle":[HOLE,.21,"938a7d"],"heavy":[HOLE,.3,"a0978a"],"revolver":[HOLE,.3,"938a7d"],"sniper":[HOLE,.38,"a89f92"],
	"shotgun":[HOLE,.16,"938a7d"],"rail":[BURN,.5,"7fc8ff"],"energy":[BURN,.5,"66d8ff"],"flame":[BURN,1.1,"ff7a2c"],"cryo":[RIME,.8,"c8ecf6"],"bio":[BITE,.62,"9ab83a"],
	"sonic":[HOLE,.62,"8d8478"],"saw":[HOLE,.34,"a89f92"],"bow":[HOLE,.12,"6d5a44"],"air":[HOLE,.12,"8d8478"]}
# Fire, arc, ice, acid: kind, tint, seconds.
const TRACE=[[BURN,"ff7a2c",0.],[FORK,"8fdcff",0.],[RIME,"c8ecf6",46.],[BITE,"9ab83a",0.]]
const STEPS=12
var clock=20.
var node
var mm
var mat
var rings=[]
var info=[]
var rng=RandomNumberGenerator.new()
var walkers={}
var later=[]
var arcs=[]
var walked=0.
var looked=0.
var washed=0.
var spent=0.
var dug=0.
var cursor=0
var low=false
var bled=true
# The gun in hand while it carries blood.
static var film
var coated=[]
var coat_key=0

func setup(g):
	rng.seed=g.run_seed*29+g.room*211+5
	clock=20.
	rings=[]
	info=[]
	walkers={}
	later=[]
	arcs=[]
	coated=[]
	coat_key=0
	cursor=0
	low=g.reduced
	node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mat=ShaderMaterial.new()
	mat.shader=preload("res://old/stains.gdshader")
	mat.render_priority=-6
	mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.mesh.material=mat
	var total=0
	for n in FULL:
		rings.append([total,0])
		total+=n
	mm.instance_count=total
	mm.custom_aabb=AABB(Vector3(-240,-6,-240),Vector3(480,30,480))
	node.multimesh=mm
	for i in total:
		info.append(null)
		wipe(i)
	g.level.add_child(node)

func wipe(slot):
	info[slot]=null
	mm.set_instance_transform(slot,Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3(-1.,.01,0.)),Vector3(0,-40,0)))
	mm.set_instance_color(slot,Color(0,0,0,0))
	mm.set_instance_custom_data(slot,Color(0,0,0,0))

# x and y are the full sides of the mark in the world. A life of 0 stays.
func put(kind,ring,p,x,y,tint,alpha,life,pull=.04,grow=0.,strength=1.,blood=false,owner=null):
	if mm==null:return -1
	var r=rings[ring]
	var slot=r[0]+r[1]%(LOW if low else FULL)[ring]
	r[1]+=1
	info[slot]=[blood,owner]
	mm.set_instance_transform(slot,Transform3D(Basis(x,y,Vector3(clock,life,pull)),p))
	mm.set_instance_color(slot,Color(tint.r,tint.g,tint.b,alpha))
	mm.set_instance_custom_data(slot,Color(rng.randf(),kind,grow,strength))
	return slot

# Flat on the ground, the top of the mark points along way.
func lay(g,kind,ring,p,wide,long,way,tint,alpha,life,pull=.04,grow=0.,strength=1.,blood=false,h=0.):
	var side=-way.orthogonal()
	var slope=g.tilt(p)
	return put(kind,ring,g.surface(p,h+.03+.0004*(rings[ring][1]%40)),slope*g.world(side)*wide,slope*g.world(way)*long,tint,alpha,life,pull,grow,strength,blood)

# ---- where a body or a round meets something

# The first wall along a line: [point, normal, wall]. Low ones can be left out.
static func ahead(g,p,dir,reach,with_low=true):
	var list=g.arena.walls
	if g.arena.area:
		list=g.arena.area.walls(p)
		if reach>1.:list=list+g.arena.area.walls(p+dir*reach)
	var best=reach
	var found=null
	for w in list:
		if w.size()==4 and not with_low:continue
		var span=w[2]
		if p.distance_squared_to(w[0])>pow(reach+span.x+span.y,2.):continue
		var o=(p-w[0]).rotated(w[1])
		var d=dir.rotated(w[1])
		var enter=-INF
		var leave=INF
		var axis=0
		var miss=false
		for i in 2:
			if absf(d[i])<.00001:
				miss=miss or absf(o[i])>span[i]
				continue
			var turn=signf(d[i])
			var a=(-span[i]*turn-o[i])/d[i]
			if a>enter:
				enter=a
				axis=i
			leave=minf(leave,(span[i]*turn-o[i])/d[i])
		if miss or enter>leave or enter>=best or enter<-.3:continue
		best=enter
		var n=Vector2.ZERO
		n[axis]=-signf(d[axis])
		found=[p+dir*enter,n.rotated(-w[1]),w]
	return found

static func owner_of(g,wall):
	if wall.size()<5 or wall[3]>=g.arena.wreckage.targets.size():return null
	return g.arena.wreckage.targets[wall[3]]

static func indoors(g,p,dir):
	return Ambience.house(g,p+dir*.4)!=null or Ambience.house(g,p-dir*.1)!=null

# ---- blood on what stands behind a hit body. House walls belong to gore.gd.
func splash(g,z,dir,strong):
	if g.blood<2 or dir.is_zero_approx() or low and not strong:return
	var hit=ahead(g,g.flat(z),dir.rotated(rng.randf_range(-.2,.2)),2.7 if strong else 1.7)
	if hit==null or indoors(g,hit[0],dir):return
	var t=owner_of(g,hit[2])
	var kind=t.kind if t else ""
	if kind in ["house","plane"]:return
	run(g,hit,t,Color(Gore.tint(z)),rng.randf_range(.75,1.2)*(1.2 if strong else .85))

func run(g,hit,t,tint,size):
	var kind=t.kind if t else ""
	var owner=null if t==null else [t,hit[2][4],t.pos]
	var h=LOW_WALL if hit[2].size()==4 else TALL.get(kind,1.6)
	var n=hit[1]
	if n.y<.22:
		# The camera never sees this face. Some of it lands on top instead.
		if kind not in ["car","bags"]:return
		put(RUN,WALL,g.surface(hit[0]-n*.42,.98 if kind=="car" else 1.08),g.world(-n.orthogonal())*size*.9,g.world(-n)*size*.9,tint,.9,0.,.3,.2,1.,true,owner)
		return
	var face=g.world(n)
	size=minf(size,1.25*h)
	put(RUN,WALL,g.surface(hit[0]+n*.05,h*.5+.09),Vector3.UP.cross(face)*size,Vector3.UP*h,tint,.94,0.,.36 if kind=="car" else .14,rng.randf_range(6.,11.),1.,true,owner)

# ---- bullet marks
func shot(g,p,dir,kind,pellet=false):
	if g.preview or kind not in ["stone","bags","works","timber","growth","fence"]:return
	if clock<spent:return
	spent=clock+.045
	var hit=ahead(g,Vector2(p.x,p.z)-dir*.45,dir,1.1,false)
	if hit==null or hit[1].y<.2 or indoors(g,hit[0],dir):return
	var row=DENT.get(Sound.REPORT[g.gun])
	var mark=trace(g)
	if row==null and mark<0:return
	var n=hit[1]
	var side=Vector3.UP.cross(g.world(n))
	var t=owner_of(g,hit[2])
	var owner=null if t==null else [t,hit[2][4],t.pos]
	var tint=Color({"bags":"b08d58","timber":"9c7a50","fence":"8a7360","works":"8f959a","growth":"6a2f2c"}.get(kind,row[2] if row else "8d8478"))
	var h=.86 if kind in ["bags","fence"] else 1.21
	if row and row[0]==HOLE:
		for i in (3 if pellet and not low else 1):
			var off=side*rng.randf_range(-.3,.3)*(1. if pellet else .3)+Vector3.UP*rng.randf_range(-.28,.28)*(1. if pellet else .3)
			var s=row[1]*rng.randf_range(.85,1.2)
			put(HOLE,SHOT,g.surface(hit[0]+n*.05,h)+off,side*s,Vector3.UP*s,tint,1.,0.,.12,0.,1.,false,owner)
	elif row:
		var s=row[1]*rng.randf_range(.85,1.15)
		put(row[0],SHOT,g.surface(hit[0]+n*.05,h),side*s,Vector3.UP*s,Color(row[2]),.95,0. if row[0]!=RIME else 40.,.12,.6,1.,false,owner)
	if mark>=0 and rng.randf()<.5:
		var s=rng.randf_range(.45,.7)
		put(TRACE[mark][0],SHOT,g.surface(hit[0]+n*.055,h),side*s,Vector3.UP*s,Color(TRACE[mark][1]),.9,TRACE[mark][2],.125,.7,1.,false,owner)

# The element fused onto the gun in hand, -1 for a plain one.
func trace(g):
	if not g.mix.live(g):return -1
	var have=g.mix.elements(g.gun)
	return have[0][0] if have and have[0][0]>=0 and have[0][0]<4 else -1

# A round that dug into the ground. Plain ones leave their skid in air.gd.
func scar(g,p,dir):
	if clock<dug or g.preview:return
	var row=DENT.get(Sound.REPORT[g.gun])
	var mark=trace(g)
	if mark<0 and (row==null or row[0]==HOLE):return
	dug=clock+.12
	if mark>=0:
		var s=rng.randf_range(.5,.85)
		lay(g,TRACE[mark][0],SHOT,p,s,s,dir,Color(TRACE[mark][1]),.9,TRACE[mark][2],.04,.7)
	else:lay(g,row[0],SHOT,p,row[1],row[1]*1.3,dir,Color(row[2]),.9,0. if row[0]!=RIME else 40.,.04,.6)

# ---- bodies

func fallen(g,z,style):
	if not z.visible or z.has_meta("nest"):return
	match style:
		"FIRE":later.append([2.5,BODY,z])
		"ICE":later.append([.8,RIME,z])
		"SHOCK":later.append([.1,FORK,z])
		"ACID":later.append([1.,BITE,z])

func settle(g,kind,z):
	var p=g.flat(z)
	var s=z.scale.x
	match kind:
		BODY:
			var way=Vector2(sin(z.rotation.y),cos(z.rotation.y))
			var down=absf(z.rotation.x)>.7
			if down:p+=way*signf(z.rotation.x)*.87*s
			if down:way*=signf(z.rotation.x)
			lay(g,BODY,FLOOR,p,1.9*s,2.7*s,way,Color.BLACK,.95,0.,.05)
		RIME:lay(g,RIME,FLOOR,p,2.3*s,2.3*s,Vector2.UP,Color("c8ecf6"),.9,60.,.05,1.3)
		FORK:
			lay(g,FORK,FLOOR,p,2.7*s,2.7*s,Vector2.UP,Color("8fdcff"),.9,0.,.05,.15)
			if g.op.enabled and g.op.elements.wet(p):arcs.append([p,4.2,0.])
		BITE:lay(g,BITE,FLOOR,p,1.7*s,1.7*s,Vector2.UP,Color("9ab83a"),.92,0.,.05,3.)

# Element pools of the fused guns burn themselves into the ground as they end.
func pools(g):
	for r in g.mix.pools:
		if r.left>.5 or r.has("stained") or r.e<0 or r.e>3:continue
		r.stained=true
		var row=TRACE[r.e]
		var line=[r.a,r.b]
		if r.has("path"):line=r.path
		var long=0.
		for i in line.size()-1:long+=line[i].distance_to(line[i+1])
		var n=clampi(ceili(long/maxf(1.2,r.r*2.2)),1,2 if low else 4)
		for i in n:
			var along=long*(i+.5)/n
			var p=line[0]
			for j in line.size()-1:
				var part=line[j].distance_to(line[j+1])
				if along<=part:
					p=line[j].move_toward(line[j+1],along)
					break
				along-=part
			var s=clampf(r.r*2.3,.9,3.4)*rng.randf_range(.85,1.1)
			lay(g,row[0],FLOOR,p,s,s,Vector2.from_angle(rng.randf()*TAU),Color(row[1]),.85,row[2],.05,.8)

# ---- feet

func red(tint):return Color("4d1512") if tint.r>tint.g*1.6 else tint.darkened(.35)

func walk(g):
	var here=g.flat(g.player)
	var wet=[]
	if g.blood:
		for m in g.feel.gore.marks:
			if m[7]==null and m[4]==0. and m[5]>.4:
				var r=m[1].x.length()*.36*minf(1.,m[5]/m[6]+.2)
				wet.append([Vector2(m[0].x,m[0].z),r*r,m[2]])
	var live={}
	var rain=g.air.soaked>.45
	step(g,g.player,-1,wet,live,rain)
	if g.op.enabled:
		for u in g.op.team.units:
			if u.family>1 and is_instance_valid(u.node):step(g,u.node,0,wet,live,rain)
	if g.blood:
		var budget=6 if low else 22
		for z in g.enemies:
			if z.health<=0 or not z.visible or z.breed>=0 or z.kind==8 or z.mutation>=21 or z.feel.has("enter"):continue
			if g.flat(z).distance_squared_to(here)>240.:continue
			step(g,z,1,wet,live,rain)
			budget-=1
			if budget<=0:break
		for z in g.fallen:
			if is_instance_valid(z) and z.visible and z.feel.has("end") and not z.feel.end.has("still"):slide(g,z,live)
	for key in walkers.keys():
		if not live.has(key):walkers.erase(key)

# who: -1 the hero, 0 a companion, 1 an infected.
func step(g,n,who,wet,live,rain):
	var key=n.get_instance_id()
	var p=g.flat(n)
	live[key]=true
	if not walkers.has(key):
		walkers[key]={"p":p,"left":0,"tint":Color("4d1512"),"side":1.,"drag":p,"open":0,"bare":key%7<3}
		return
	var w=walkers[key]
	var gap=p.distance_to(w.p)
	if gap>3.:
		# Put somewhere else, not walked.
		w.p=p
		w.drag=p
		return
	for m in wet:
		if p.distance_squared_to(m[0])>m[1]:continue
		w.tint=red(m[2])
		if who<0:
			# air.gd prints the hero's own soles.
			if g.air.gore<4 and g.blood==2 and not n.wear.is_empty():n.wear.blood=minf(.42,n.wear.blood+.03)
			g.air.gore=14
			g.air.gore_tint=w.tint
		else:w.left=STEPS
		break
	if who==1 and n.crippled:
		if w.open==0:w.open=11
		trailing(g,w,p,.34,.8,rain)
	elif who<0 and n.limp>.5 and g.blood==2:
		if w.open==0:w.open=9
		trailing(g,w,p,.11,.7,rain)
		if w.open==1:w.open=5
	else:w.drag=p
	if who<0:
		w.p=p
		return
	if gap<.56:return
	var way=(p-w.p)/gap
	w.p=p
	if w.left<=0:return
	w.left-=1
	w.side=-w.side
	var foot=p-way.orthogonal()*w.side*.13
	var size=.17 if who==1 and w.bare else .2
	lay(g,BARE if who==1 and w.bare else SOLE,TREAD,foot,size*(w.side if w.bare else 1.),size*2.05,way,w.tint,.22+.06*w.left,14. if rain else 46.,.04,0.,1.,true)

# A smear along the way a body was pulled.
func trailing(g,w,p,wide,alpha,rain):
	var gap=p.distance_to(w.drag)
	if gap<.62 or w.open<=1:return
	w.open-=1
	var way=(p-w.drag)/gap
	piece(g,w,(p+w.drag)*.5,wide,gap,way,w.tint,alpha*(.3+.7*w.open/11.),16. if rain else 60.,.04)
	w.drag=p

# One piece of a trail, joined to the piece before it.
func piece(g,w,p,wide,gap,way,tint,alpha,life,pull):
	if not w.has("seed"):w.merge({"seed":rng.randf(),"run":0.})
	var slot=lay(g,DRAG,TREAD,p,wide,gap*1.13,way,tint,alpha,life,pull,0.,0.,true)
	if slot>=0:mm.set_instance_custom_data(slot,Color(w.seed,DRAG,w.run+gap*.5,0.))
	w.run+=gap

func slide(g,z,live):
	var key=z.get_instance_id()
	live[key]=true
	var p=z.feel.end.p
	if not walkers.has(key) or not walkers[key].has("slid"):
		walkers[key]={"p":p,"slid":0}
		return
	var w=walkers[key]
	var gap=p.distance_to(w.p)
	if gap<.5 or w.slid>4:return
	if z.feel.end.style!=9 and gap<2.5:
		w.slid+=1
		# Heavy where it began, thinner with every piece.
		piece(g,w,(p+w.p)*.5,.5*z.scale.x,gap,(p-w.p)/gap,red(Color(Gore.tint(z))),1.02-.17*w.slid,0.,.045)
	w.p=p

# ---- blood on the gun

func wash(g):
	var a=g.player
	if a.wear.is_empty():return
	var p=g.flat(a)
	if g.air.soil(g,p)[2]:
		# Standing water takes it off, step by step.
		if g.walking.length()>.2:a.wear.blood=maxf(0.,a.wear.blood-.014)
		if walkers.has(a.get_instance_id()) and g.air.gore>2 and g.feel.ambience.ground==Ambience.WATER:g.air.gore-=2
	var amount=0. if low or g.blood<2 else smoothstep(.09,.42,a.wear.blood)
	var parts=[]
	if amount>.02 and is_instance_valid(a.weapon):
		parts.append(a.weapon)
		if a.action:
			for n in a.action.nodes.values():parts.append(n)
	if film==null:
		film=ShaderMaterial.new()
		film.shader=preload("res://old/gun_blood.gdshader")
	film.set_shader_parameter("amount",amount)
	var key=hash([a.weapon.get_instance_id() if is_instance_valid(a.weapon) else 0,parts.size()])
	if key==coat_key:return
	coat_key=key
	for n in coated:
		if is_instance_valid(n):n.material_overlay=null
	coated=parts.filter(func(n):return is_instance_valid(n) and n is GeometryInstance3D)
	for n in coated:n.material_overlay=film

# ---- brass of the squad. The hero's own comes from gun_rig.gd.
var ejected=0.
func brass(g,p,forward,role):
	if clock<ejected:return
	ejected=clock+(.16 if low else .05)
	var out=forward.cross(Vector3.UP)
	var row={"close":[1,.032,.1],"heavy":[0,.022,.105],"rail":[0,.029,.17]}.get(role,[0,.019,.075])
	g.gun_fx.litter.casing(row[0],p-forward*.5+out*.08,out*rng.randf_range(1.2,2.2)+Vector3.UP*rng.randf_range(1.5,2.5)-forward*rng.randf_range(0.,.6),row[1],row[2])

# ---- every frame

func tick(g,dt):
	if mm==null:return
	clock+=dt
	low=g.reduced
	mat.set_shader_parameter("clock",clock)
	for row in later.duplicate():
		row[0]-=dt
		if row[0]>0.:continue
		later.erase(row)
		if is_instance_valid(row[2]) and row[2].visible:settle(g,row[1],row[2])
	for a in arcs.duplicate():
		a[1]-=dt
		a[2]-=dt
		if a[1]<=0.:arcs.erase(a)
		elif a[2]<=0.:
			a[2]=rng.randf_range(.1,.34)
			var from=a[0]+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.2,1.2)
			var to=from+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(.3,.8)
			var mid=(from+to)*.5+Vector2.from_angle(rng.randf()*TAU)*.16
			g.beam(g.surface(from,.07),g.surface(mid,.13),.022,"9fe3ff",.08)
			g.beam(g.surface(mid,.13),g.surface(to,.07),.018,"e8fbff",.08)
	walked-=dt
	if walked<=0.:
		walked=.1
		walk(g)
		pools(g)
	looked-=dt
	if looked<=0.:
		looked=.15
		check(g)
	washed-=dt
	if washed<=0.:
		washed=.4
		wash(g)

# A mark goes with the thing it was on.
func check(g):
	if g.blood==0 and bled:
		for i in info.size():
			if info[i]!=null and info[i][0]:wipe(i)
	bled=g.blood>0
	for i in 12:
		cursor=(cursor+1)%info.size()
		var row=info[cursor]
		if row==null or row[1]==null:continue
		var t=row[1][0]
		if not t.intact or t.hp[row[1][1]]<=0. or t.pos!=row[1][2]:wipe(cursor)
