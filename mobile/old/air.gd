extends RefCounted
# The air of a region: smoke, dust, steam, mist, drifting litter, lamp light
# and what they leave on the ground. Three pooled draws carry all of it, plus
# the mist sheets and, on strong hardware, the heat above fires. A puff is
# written once at birth and moved by the shader, so nothing is spent on it later.
#
# weather.gd is read when it runs. Anything else may set these at any time,
# they only change the picture:
#   wind   one vector for smoke, litter, mist and flames, about 1 long when calm
#   mist   density of the ground mist, 1 is the usual density of the region
#   wet    0 dry to 1 soaked: splashes instead of dust, -1 follows the weather
#   dusk   0 day to 1 night, -1 follows the weather or arena.night
const Road=preload("res://old/district.gd")
const Floor=preload("res://old/ambience.gd")
const Under=preload("res://old/underground.gd")
const FIELD=preload("res://old/fire_noise.png")
enum { DUST, SMOKE, STEAM, EMBER, LEAF, CHIP, CROW, MOTE=10, FLAKE, PAPER, ASH, GLOW, FLY }
enum { BOX, BLOB, SPLAT, BOOT, SOOT, COAL, DRAIN, SKID }
enum { SHAFT, HALO, PANE, RAY }
const PUFFS=420
const LOW_PUFFS=150
const AMBIENT=190
const LOW_AMBIENT=54
const FLIES=48
const SWARM=8           # flies around one spot, the last two swarms follow the dead
const CROWS=18
const ACTORS=48
const BOXES=720
const TRACKS=260
const LOW_TRACKS=90
const LIGHTS=72
const POOLS=14
const LOW_POOLS=7
# Mist tint by day and night, density, then the litter of the region as shares
# of motes, leaves, paper, ash, glowing specks, and the colours of all five.
const TOWN={"day":"a3a298","night":"34466a","mist":.6,"litter":[.5,.14,.22,.14,0.],"leaf":"8f7a43","ash":"8d8a84","glow":"ffb45a"}
const LOOK={
	"homes":{"leaf":"b98a3a","litter":[.5,.34,.08,.0,.08],"glow":"d8ff7a"},
	"woods":{"day":"9aa593","night":"2f4a5c","mist":.85,"litter":[.45,.36,.0,.0,.19],"leaf":"9a8a3c","glow":"d2ff72"},
	"farm":{"day":"c2ac7a","night":"3d4a5c","mist":.5,"litter":[.58,.28,.0,.0,.14],"leaf":"d8bc64","glow":"d8ff7a"},
	"swamp":{"day":"93a07a","night":"33544c","mist":1.3,"litter":[.45,.2,.0,.0,.35],"leaf":"7d8a45","glow":"b6ff62"},
	"sand":{"day":"c0a878","night":"4a4a58","mist":.95,"litter":[.86,.06,.08,.0,.0],"leaf":"b8a26a"},
	"snow":{"day":"c3d0da","night":"4a638c","mist":.9,"litter":[.35,.0,.0,.65,.0],"ash":"eef4f8"},
	"burnt":{"day":"8a7a70","night":"45384a","mist":1.05,"litter":[.18,.04,.0,.58,.2],"leaf":"4a3a2c","ash":"5f5856","glow":"ff7a2c"},
	"works":{"day":"9c9a96","night":"3a4560","mist":.75,"litter":[.52,.06,.18,.24,.0],"ash":"6d6a68"},
	"coast":{"day":"a0acb2","night":"34506e","mist":1.05,"litter":[.62,.06,.24,.08,.0]},
	"plant":{"day":"a4ac92","night":"2c464c","mist":.7,"litter":[.6,.08,.08,.16,.08],"glow":"9dffb0"},
	"under":{"day":"8f8878","night":"4f4a40","mist":.42,"litter":[.74,.0,.18,.08,.0]},
	"hive":{"day":"a07a74","night":"543448","mist":1.2,"litter":[.3,.0,.0,.3,.4],"ash":"b58a86","glow":"ff6a5a"}}
const HORIZON={"homes":"homes","town":"","pines":"woods","silos":"farm","snags":"swamp","rocks":"sand","snow":"snow","dead":"burnt","stacks":"works","works":"works","cooling":"plant","hive":"hive"}
# Older maps have no plan, so their look follows the story district.
const ZONES=["homes","","","","","burnt","works","coast","woods","swamp","plant",""]
var wind=Vector3(-.94,0.,.26)
var mist=1.
var wet=-1.
var dusk=-1.
var enabled=true:
	set(v):
		enabled=v
		for node in nodes:node.visible=v
var skip={}
var low=false
var clock=0.
var drift=Vector3.ZERO
var look={}
var dark=0.
var soaked=0.
var breeze=1.
var storm=0.
var danger=0
var beating=true
var under=false
var sheet_low=false
var grade=Color(1,1,1,0)
var rng=RandomNumberGenerator.new()
var nodes=[]
var puffs
var puff_mat
var lights
var light_mat
var ground
var ground_mat
var heat
var heat_mat
var vapor
var floor_mat
var cursor=0
var track_cursor=0
var lamps=[]
var near=[]
var vents=[]
var flocks=[]
var bulbs=[]
var parts=[]
var pool_at=PackedVector4Array()
var pool_tint=PackedVector4Array()
var pools=0
var shafts=0
var walls_seen=-1
var skirted=Vector2.INF   # where the player stood when they were last laid
var actors_drawn=0
var think=0.
var plume=0.
var shuffle=0.
var stride=0.
var side=1.
var gore=0
var bloody={}   # ground slots that hold blood, so the option can wipe them
var seats=PackedFloat32Array()   # what every contact shadow was last written with
var gore_tint=Color.BLACK
var trail=Vector2.ZERO
var gust=0.
var rolling=false
var damp=[]
var smoulder={}
var spill=0.
var flare
var hold=false      # feel.gd sweep() has the cone
var beam=[Vector4.ZERO,Vector4.ZERO]

# Three stacked sheets in one mesh, drawn from the ground up.
static func sheets(n=3):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var span=108.
	for i in n:
		var y=[-.86,-.26,.62][i] if n>1 else -.3
		st.set_uv2(Vector2(i*.5,0.))
		for v in [[-1,-1],[1,-1],[1,1],[-1,-1],[1,1],[-1,1]]:st.add_vertex(Vector3(v[0]*span,y,v[1]*span))
	return st.commit()

func batch(g,count,shader,priority,mesh):
	var mat=ShaderMaterial.new()
	mat.shader=shader
	mat.render_priority=priority
	mat.set_shader_parameter("field",FIELD)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=mesh
	mm.mesh.material=mat
	mm.instance_count=count
	# The regions are wide: with a smaller box all smoke and light went out past 90 metres.
	mm.custom_aabb=AABB(Vector3(-400,-60,-400),Vector3(800,200,800))
	var node=MultiMeshInstance3D.new()
	node.multimesh=mm
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(node)
	nodes.append(node)
	return [mm,mat]

func quad(flat=false):
	var mesh=PlaneMesh.new() if flat else QuadMesh.new()
	mesh.size=Vector2.ONE
	return mesh

func setup(g):
	low=g.reduced
	rng.seed=g.arena.layout_seed*53+917
	clock=20.
	var made=batch(g,PUFFS+AMBIENT+FLIES+CROWS,preload("res://old/air_puff.gdshader"),-1,quad())
	puffs=made[0]
	puff_mat=made[1]
	made=batch(g,LIGHTS,preload("res://old/air_light.gdshader"),0,quad())
	lights=made[0]
	light_mat=made[1]
	made=batch(g,ACTORS+BOXES+TRACKS,preload("res://old/air_ground.gdshader"),-8,quad(true))
	ground=made[0]
	bloody.clear()
	seats.resize(ACTORS)
	seats.fill(-1.)
	ground_mat=made[1]
	if not g.mobile or not OS.has_feature("mobile"):
		made=batch(g,6,preload("res://old/air_heat.gdshader"),-7,quad())
		heat=made[0]
		heat_mat=made[1]
		heat.visible_instance_count=0
	var none=Transform3D(Basis(Vector3.ZERO,Vector3(-1.,.01,0.),Vector3.ZERO),Vector3(0,-40,0))
	for mm in [puffs,ground,lights]:
		for i in mm.instance_count:
			mm.set_instance_transform(i,none)
			mm.set_instance_color(i,Color(0,0,0,0))
			mm.set_instance_custom_data(i,Color(0,0,0,0))
	lights.visible_instance_count=0
	pool_at.resize(POOLS)
	pool_tint.resize(POOLS)
	for i in 8:parts.append(Vector4.ZERO)
	vapor=g.arena.vapor
	floor_mat=g.arena.ground_material
	vapor.set_shader_parameter("field",FIELD)
	look=TOWN.duplicate()
	var plan=g.arena.sector.plan if g.arena.sector else {}
	var key=HORIZON.get(plan.horizon,"") if plan else ZONES[clampi(g.story.zone if g.story_mode else 1,0,11)]
	if g.arena.region==8:key="coast"
	if plan.has("dust") and plan.get("coat","") in ["snow","ash","hive"]:key={"snow":"snow","ash":"burnt","hive":"hive"}[plan.coat]
	under=Under.at(g.arena)
	if under:key="under"
	look.merge(LOOK.get(key,{}),true)
	vapor.set_shader_parameter("day_tint",vec(Color(look.day)))
	vapor.set_shader_parameter("night_tint",vec(Color(look.night)))
	collect(g)
	litter()
	place_drains(g)
	flock(g)
	for i in 3:
		var bulb=OmniLight3D.new()
		bulb.visible=false
		bulb.omni_attenuation=1.2
		bulb.light_specular=0.
		# The ground shader already draws these pools from the shared list.
		bulb.light_cull_mask=1
		g.level.add_child(bulb)
		bulbs.append(bulb)
	# One forward cone is a single shadow pass, an omni light would need six.
	flare=SpotLight3D.new()
	flare.spot_angle=68.
	flare.spot_attenuation=.8
	flare.spot_range=8.5
	flare.light_specular=0.
	flare.shadow_enabled=true
	flare.shadow_bias=.06
	flare.visible=false
	hold=false
	g.level.add_child(flare)
	trail=g.flat(g.player) if g.player else Vector2.ZERO
	settle(g)
	tick(g,0.)

static func vec(c):return Vector3(c.r,c.g,c.b)

# Lamps, floodlights, windows and everything that smokes, read from the map.
func collect(g):
	var arena=g.arena
	for t in arena.wreckage.targets:
		if t.kind=="pole":
			lamp(Vector3(t.pos.x+1.24,4.5,t.pos.y),Color("ffbd6a"),4.1,t,SHAFT)
	for f in arena.fixtures:
		var p=f[1]
		var turn=Basis(Vector3.UP,f[2])
		var at=Vector3(p.x,0,p.y)
		match f[0]:
			"flood":lamp(at+turn*Vector3(0,4.4,.3),Color("dbe8ff"),5.4,null,SHAFT,turn*Vector3(0,0,3.6))
			"glow":
				# What shines by itself: [colour, height, reach]. No lamp post, no power cut.
				lamp(at+Vector3.UP*f[3][1],Color(f[3][0]),f[3][2],null,HALO)
				lamps.back()["own"]=true
			"mast":lamp(at+Vector3.UP*((f[3] if f[3] else 9.4)+1.75),Color("ff4a2a"),0.,null,HALO)
			"genset":vent(at+turn*Vector3(-.95,2.1,0),"exhaust",.75,bearer(g,p))
			"vents":
				for v in [[-1.,0,1.9],[.2,.4,1.5],[1.2,-.3,2.1]]:vent(at+turn*Vector3(v[0],v[2],v[1]),"steam",.6)
			"cooler":
				for i in 3:vent(at+Vector3(cos(i*2.1)*.9,5.1,sin(i*2.1)*.9),"tower",2.1)
			"chimney":vent(at+Vector3.UP*7.7,"stack",1.4)
			"embers","hulk":vent(at+Vector3(0,.3 if f[0]=="embers" else .9,0),"smoulder",.9)
			"pipes":vent(at+turn*Vector3(1.4,.9,.4),"steam",.55)
			"bodies","cocoon":flies(at+Vector3.UP*.5)
			"puddle","reeds":damp.append(p)
	# The story picks the district up only after this layer is built.
	for house in arena.get_meta("district").buildings if arena.has_meta("district") else []:
		var t=house[4]
		var size=house[1].scale
		var turn=Basis(Vector3.UP,house[3])
		var base=house[1].position
		var warm=Color(["ffcf86","ffc06a","e9e2c0","ffb35c"][rng.randi_range(0,3)])
		var share=rng.randf()
		for s in [-1,1]:
			lamp(base+turn*(Vector3(2.32*s,1.81,2.93)*size),warm,2.5,t,PANE,turn*Vector3(1.66*size.x,0,0),turn*Vector3(0,0,1),share)
		lamp(base+turn*(Vector3(0,3.2,3.2)*size),warm.lerp(Color("ffe898"),.5),0.,t,HALO,Vector3.ZERO,Vector3.ZERO,rng.randf(),house[1])
		if rng.randf()<.34 and size.y<1.3:vent(base+turn*(Vector3(-2.6,4.55,-1.46)*size),"hearth",.6,t)

func lamp(p,tint,reach,target,kind,axis=Vector3.ZERO,face=Vector3.ZERO,share=-1.,label=null):
	var draw=rng.randf()
	lamps.append({"p":p,"foot":Vector2(p.x,p.z),"tint":tint,"reach":reach,"target":target,"kind":kind,"axis":axis,"face":face,"seed":draw,"share":share if share>=0. else draw,"power":0.,"level":0.,"broken":target!=null and broken(target),"label":null,"wall":0,"fixture":null})
	if label and label.get_child_count() and label.get_child(0) is Label3D:lamps.back().label=label.get_child(0)
	if target and kind==PANE:
		# The window goes dark with the wall it sits in.
		var best=INF
		for w in target.bounds:
			var d=w[0].distance_squared_to(lamps.back().foot)
			if d<best:
				best=d
				lamps.back().wall=w[4]

func broken(t):return not t.intact or t.hp.count(0.)==t.hp.size()

# What stands at p and can be shot to pieces: [thing, its section], or null.
# soundscape.gd asks too, so what is broken neither smokes nor sounds.
static func bearer(g,p,reach=1.4):
	var best=reach
	var found=null
	for t in g.arena.wreckage.targets:
		if absf(t.pos.x-p.x)>14. or absf(t.pos.y-p.y)>14.:continue
		for w in t.bounds:
			var d=g.arena.wreckage.distance_to_wall(p,w)
			if d<best:
				best=d
				found=[t,w[4]]
	return found
static func lost(row):return row!=null and (not row[0].intact or row[0].hp[row[1]]<=0.)

func vent(p,kind,size,target=null):
	vents.append({"p":p,"kind":kind,"size":size,"wait":rng.randf(),"target":target})

func power_at(g,p):
	if g.fx_field.power_cut>0.:return 0.
	if g.op.enabled and g.op.weather.active and g.op.weather.powered(g,p) and not diverted(g,p):return 1.
	var f=g.op.front if g.op.enabled else null
	if f:
		for a in f.sites:
			if a.s.on and f.alive(a.slots[0]) and a.p.distance_squared_to(p)<196.:return 1.
		for r in f.grid.groups.values():
			# The breaker box feeds the lamps, the fence or the field, never two.
			if r.fuses==3 and r.p.distance_squared_to(p)<900.:
				if r.mode==0:return 1.
				if r.mode>0:return 0.
	if g.arena.blackout or (g.story_mode and g.story.zone==2 and g.story.stage==2):return 0.
	return .5

# A breaker box set to the fence or the evacuation field leaves the street dark.
func diverted(g,p):
	for r in g.op.front.grid.groups.values():
		if r.fuses==3 and r.mode>0 and r.p.distance_squared_to(p)<900.:return true
	return false

func lit_house(g,t):
	if not g.op.enabled:return 0.
	for lot in g.op.front.lots.list:
		if lot.p.distance_squared_to(t.pos)<1.:
			if lot.state==6 or lot.state==5:return 1.
			if lot.state in [1,3,4]:return -1.
	return 0.

# Half of the old grid still limps along. The rest waits for a breaker or a generator.
func settle(g):
	for l in lamps:
		l.broken=l.target!=null and (l.target.hp[l.wall]<=0. if l.kind==PANE and l.target.intact else broken(l.target))
		var power=power_at(g,l.foot)
		if l.kind in [PANE,HALO] and l.target:
			var special=lit_house(g,l.target)
			if special>0.:power=1.
			elif special<0.:power=0.
			elif power==.5:power=.5 if l.share<.42 else 0.
			elif power==1. and l.share>.8:power=0.
		elif power==.5:
			if l.fixture==null and l.target and g.op.enabled and g.op.weather.active:
				for f in g.op.weather.fixtures:
					if is_same(f.t,l.target):l.fixture=f
			if l.fixture!=null and not l.fixture.on or l.fixture==null and l.share>.58:power=0.
		if l.broken:power=0.
		if l.has("own"):power=1.
		if power>0. and l.power==0.:l.start=clock
		l.power=power

static func jitter(t,s):
	return sin(t*17.3+s*91.)+sin(t*7.1+s*53.)*.8+sin(t*31.7+s*17.)*.6

func level_of(l):
	if l.power<=0.:return 0.
	# A tube stutters before it holds, a weak grid drops out now and then.
	if l.has("start") and clock-l.start<.9:return 1. if jitter(clock*1.7,l.seed)>.1 else .08
	# Every fourth tube of a bunker is on its way out.
	if under and beating and l.has("own") and l.seed<.25 and sin(clock*(.5+l.seed*2.)+l.seed*90.)>.35:return .9 if jitter(clock,l.seed)>.2 else .12
	if l.power>=1.:return 1.-.05*absf(sin(clock*41.+l.seed*9.))
	var fault=sin(clock*(.31+.3*l.seed)+l.seed*40.)
	if l.seed>.3 and fault>.62:return .72 if jitter(clock,l.seed)>.35 else .06
	return .72+.05*sin(clock*2.3+l.seed*20.)

func litter():
	var total=AMBIENT
	var shares=look.litter
	var made=0
	for kind in 5:
		var count=roundi(total*shares[kind])
		for i in count:
			if made>=total:break
			var id=[MOTE,FLAKE,PAPER,ASH,GLOW][kind]
			var tint=[Color("e9dcb4"),Color(look.leaf),Color("d9d2bd"),Color(look.ash),Color(look.glow)][kind]
			tint=tint.darkened(rng.randf()*.3)
			var size=[rng.randf_range(.05,.10),rng.randf_range(.15,.27),rng.randf_range(.2,.34),rng.randf_range(.07,.17),rng.randf_range(.16,.27)][kind]
			var fall=[.02,.38,.3,.32,-.03][kind]*rng.randf_range(.7,1.3)
			tint.a=[.5,1.,.92,.85,1.][kind]
			var basis=Basis(Vector3(rng.randf(),rng.randf(),rng.randf()),Vector3(size,fall,[.4,.7,.8,.4,.9][kind]),Vector3([0.,1.6,2.2,.8,0.][kind]*rng.randf_range(-1.,1.),[.8,1.7,2.1,1.1,.25][kind]*rng.randf_range(.75,1.25),0.))
			# Low quality draws the front of the list, so mix the kinds through it.
			var slot=PUFFS+(made*67)%total
			made+=1
			puffs.set_instance_transform(slot,Transform3D(basis,Vector3.ZERO))
			puffs.set_instance_color(slot,tint)
			puffs.set_instance_custom_data(slot,Color(id,rng.randf(),0.,0.))

var fly_count=0
func flies(p):
	for i in SWARM:
		if fly_count>=FLIES-2*SWARM:return
		fly(PUFFS+AMBIENT+fly_count,p)
		fly_count+=1

# Bodies that have lain for a while draw flies too, as long as it is light.
var swarms=[null,null]
func swarm(g,p):
	var rest=[]
	if dark<.5 and storm<.3 and not low and not under:
		for z in g.fallen:
			if not is_instance_valid(z) or not z.visible or z.breed>=12 or not z.feel.has("end") or z.feel.end.rest<=0. and not z.feel.end.has("still"):continue
			if z.feel.end.style in [5,7] or g.flat(z).distance_squared_to(p)>190.:continue
			z.feel["lain"]=z.feel.get("lain",0.)+.3
			if z.feel.lain>4.:rest.append(z)
	for i in 2:
		var z=swarms[i]
		if z!=null and is_instance_valid(z) and z in rest:
			rest.erase(z)
			continue
		var next=rest.filter(func(o):return not is_same(o,swarms[1-i]))
		if z==null and not next:continue
		swarms[i]=next[0] if next else null
		for k in SWARM:
			var slot=PUFFS+AMBIENT+FLIES-(i+1)*SWARM+k
			if next:fly(slot,next[0].position+Vector3.UP*.35)
			else:puffs.set_instance_color(slot,Color(0,0,0,0))

func fly(slot,p):
	puffs.set_instance_transform(slot,Transform3D(Basis(p+Vector3(rng.randf_range(-.6,.6),rng.randf_range(0.,.6),rng.randf_range(-.5,.5)),Vector3(.13,0,0),Vector3.ZERO),Vector3.ZERO))
	puffs.set_instance_color(slot,Color(.02,.02,.025,.95))
	puffs.set_instance_custom_data(slot,Color(FLY,rng.randf(),0.,0.))

# Drain covers breathe steam on paved streets.
func place_drains(g):
	if g.arena.region<0 or look.day==LOOK.farm.day or look.day==LOOK.sand.day:return
	for x in [-31.,-19.,-6.5,8.5,21.,33.]:
		var p=Road.street(x+rng.randf_range(-1.5,1.5),(1.55 if rng.randf()<.5 else -1.55))
		if g.arena.area:p=g.arena.area.lane_spot(rng,1.55)
		var free=true
		for w in g.arena.walls:
			if g.arena.wreckage.distance_to_wall(p,w)<.7:free=false
		if not free:continue
		if absf(g.footing(p+Vector2(.6,0))-g.footing(p-Vector2(.6,0)))>.02:continue
		mark(Vector3(p.x,g.footing(p)+.03,p.y),Vector2(.46,.46),DRAIN,Color(.7,.7,.7),1.,0.)
		vent(Vector3(p.x,g.footing(p)+.1,p.y),"drain",.62)

func flock(g):
	if g.arena.region<0 or under:return
	var slot=PUFFS+AMBIENT+FLIES
	for k in 3:
		var c=Road.street([-9.5,14.5,27.][k]+rng.randf_range(-2.,2.),rng.randf_range(-3.6,3.6))
		if g.arena.area:c=g.arena.area.lane_spot(rng,rng.randf_range(-3.,3.))
		var birds=[]
		for i in CROWS/3:
			var p=c+Vector2.from_angle(i*2.4)*(.5+.42*i)
			if g.resolve(p,.3).distance_squared_to(p)>.001 or g.footing(p)!=0.:continue
			birds.append([slot+i,p,rng.randf()])
			still(slot+i,p,birds.back()[2])
		slot+=CROWS/3
		if birds:flocks.append({"p":c,"birds":birds,"gone":false})

func still(slot,p,s):
	var a=s*TAU
	puffs.set_instance_transform(slot,Transform3D(Basis(Vector3(sin(a),0,cos(a))*.0004,Vector3(clock-1.,1e6,.62),Vector3(.62,1.,0.)),Vector3(p.x,.16,p.y)))
	puffs.set_instance_color(slot,Color(.05,.055,.075,1.))
	puffs.set_instance_custom_data(slot,Color(CROW,s,0.,0.))

func startle(p,reach):
	for f in flocks:
		if f.gone or f.p.distance_to(p)>reach:continue
		f.gone=true
		for b in f.birds:
			var away=(b[1]-p).normalized().rotated(rng.randf_range(-.7,.7))*rng.randf_range(4.5,7.5)
			puffs.set_instance_transform(b[0],Transform3D(Basis(Vector3(away.x,rng.randf_range(1.8,3.2),away.y),Vector3(clock+b[2]*.25,3.6,.62),Vector3(1.05,.05,.8)),Vector3(b[1].x,.16,b[1].y)))

func puff(p,vel,kind,size,grow,life,tint,alpha,drag=1.2,lift=0.,lean=1.,heat_share=0.,delay=0.):
	var cap=LOW_PUFFS if low else PUFFS
	cursor=(cursor+1)%cap
	puffs.set_instance_transform(cursor,Transform3D(Basis(vel,Vector3(clock+delay,life,size),Vector3(grow,drag,lift)),p))
	puffs.set_instance_color(cursor,Color(tint.r,tint.g,tint.b,alpha))
	puffs.set_instance_custom_data(cursor,Color(kind,rng.randf(),heat_share,lean))

func mark(p,size,kind,tint,alpha,life,yaw=0.,slope=Basis.IDENTITY):
	track_cursor=(track_cursor+1)%(LOW_TRACKS if low else TRACKS)
	var slot=ACTORS+BOXES+track_cursor
	ground.set_instance_transform(slot,Transform3D(Basis(slope*Vector3(cos(yaw),0,-sin(yaw))*size.x*2.,Vector3(clock,life,0),slope*Vector3(sin(yaw),0,cos(yaw))*size.y*2.),p))
	ground.set_instance_color(slot,Color(tint.r,tint.g,tint.b,alpha))
	ground.set_instance_custom_data(slot,Color(kind,rng.randf(),0,0))
	bloody.erase(slot)
	return slot

# What the feet, wheels and bullets throw up here: tint, amount, water share.
func soil(g,p):
	var across=absf(p.dot(Vector2(-.65,.76)))
	for w in g.fx_field.wet:
		if p.distance_squared_to(w)<11.:return [Color("8fa4ae"),.8,true]
	for w in damp:
		if p.distance_squared_to(w)<4.:return [Color("7f8f86"),.8,true]
	if soaked>.55:return [Color("8794a0"),.7,true]
	var plan=g.arena.sector.plan if g.arena.sector else {}
	if plan.has("dust") and plan.dust[1]>.3:return [Color(plan.dust[0]).lightened(.12),1.25,false]
	var laid=Floor.floor_of(g,p)
	if laid:
		var c=laid[1]
		match laid[0]:
			"tar","slab","cobble","steel":return [c.lerp(Color("968f8a"),.6),.75,false]
			"mud":return [c.lightened(.1),.7,true]
			"grass","needles":return [c.lightened(.08),.7,false]
			"plank":return [c.lightened(.2),.5,false]
		return [c.lightened(.16),1.2,false]
	if across<4.8:return [Color("968f8a"),.75,false]
	if across<6.3:return [Color("a58a68"),1.,false]
	if plan.has("turf") and plan.turf[1]>.6:return [Color(plan.turf[0]).lightened(.1),1.,false]
	return [Color("8d8259"),.75,false]

func kick(g,p,dir,force):
	var s=soil(g,p)
	var at=g.surface(p,.07)
	if s[2]:
		for i in (2 if low else 5):
			puff(at,g.world(dir.rotated(rng.randf_range(-1.6,1.6))*rng.randf_range(.5,1.6)*force,rng.randf_range(1.4,2.6)*force),CHIP,.07,.05,.42,s[0].lightened(.3),.8,.4,-9.,0.)
		puff(at,g.world(dir*.4,.3),STEAM,.2*force,.7*force,.5,s[0],.3,2.)
		return
	for i in (1 if low else 2):
		puff(at+Vector3(rng.randf_range(-.1,.1),0,rng.randf_range(-.1,.1)),g.world(dir.rotated(rng.randf_range(-.6,.6))*rng.randf_range(.5,1.1)*force,rng.randf_range(.25,.6)),DUST,.24*force,rng.randf_range(.8,1.25)*force,rng.randf_range(.75,1.2),s[0],clampf(.44*s[1]*minf(1.2,force),0.,.62),2.6,-.1,.5)

# A shot that met nothing digs into the ground along its line.
func graze(g,from,dir,reach):
	if skip.has("dust"):return
	var p=from+dir*minf(reach*.9,rng.randf_range(5.6,9.8))
	kick(g,p,-dir,1.15)
	var s=soil(g,p)
	puff(g.surface(p,.06),g.world(-dir*.7,2.7),DUST,.16,.62,.6,s[0],.6*s[1],2.8,-1.6,.3)
	mark(g.surface(p,.03),Vector2(.09,.26),SKID,Color(.09,.08,.075),.8,26.,atan2(dir.x,dir.y))
	g.feel.stains.scar(g,p,dir)

func contact(g,p,dir,kind,pellet):
	if skip.has("dust") or pellet and rng.randf()<.6:return
	var tint={"house":Color("cdb68e"),"stone":Color("a39a8c"),"bags":Color("c2a26c"),"timber":Color("a8875c"),"growth":Color("8c4a44")}.get(kind,Color("6d6762"))
	var metal=kind in ["car","pump","pole","fence","plate","barrel","rig","works"]
	var back=g.world(-dir,.0)
	for i in (1 if low or pellet else 3):
		puff(p,back*rng.randf_range(.9,2.4)+Vector3(rng.randf_range(-.6,.6),rng.randf_range(.1,1.1),rng.randf_range(-.6,.6)),SMOKE if metal else DUST,.18,rng.randf_range(.5,.95)*(.7 if metal else 1.25),rng.randf_range(.5,.9)*(1. if metal else 1.7),tint,.4 if metal else .66,3.,-.25,.5)
	if not metal and not low:
		for i in 3:puff(p,back*rng.randf_range(1.,3.4)+Vector3(rng.randf_range(-1.4,1.4),rng.randf_range(.6,2.6),rng.randf_range(-1.4,1.4)),CHIP,.09,.07,.6,tint.darkened(.2),1.,.3,-11.,0.)

func muzzle(g,p,dir,shotgun):
	startle(g.flat(g.player),15.)
	if skip.has("smoke") or (rng.randf()<.45 and not shotgun):return
	for i in (3 if shotgun and not low else 1):
		puff(p+g.world(dir*.15*i),g.world(dir.rotated(rng.randf_range(-.3,.3))*rng.randf_range(.8,2.2),.35),STEAM,.12,.52 if not shotgun else .95,.8,Color("b3afa8"),.30,3.2,.3,.7,1.)

# Called for every blast. Dust races out, hangs, and comes down slowly.
func blast(g,at,size,secondary):
	startle(at,26.)
	open(at,(3.4 if secondary else 5.4)*size,1.)
	if skip.has("dust"):return
	var s=soil(g,at)
	var tint=s[0].lerp(Color("8f7a64"),.4)
	var n=(5 if low else 9) if secondary else (9 if low else 20)
	for i in n:
		var a=i*2.39996+rng.randf()
		var d=Vector2.from_angle(a)
		var speed=rng.randf_range(2.2,7.4)*size
		puff(g.surface(at+d*.5*size,.25),g.world(d*speed,rng.randf_range(.2,1.3)),DUST,.7*size,rng.randf_range(2.1,3.7)*size,rng.randf_range(2.6,5.4),tint.darkened(rng.randf()*.25),rng.randf_range(.30,.50),1.9,-.05,.8,0.,.06+.1*rng.randf())
	if secondary:return
	for i in (4 if low else 9):
		puff(g.surface(at,1.1+.35*i),Vector3(rng.randf_range(-.6,.6),rng.randf_range(1.6,2.9),rng.randf_range(-.4,.4)),SMOKE,1.1*size,rng.randf_range(2.9,4.4)*size,rng.randf_range(4.6,7.8),Color("35302f"),rng.randf_range(.46,.66),.62,.34,.95,.8,.12+.12*i)
	for i in (6 if low else 18):
		puff(g.surface(at,.8),Vector3(rng.randf_range(-3.,3.),rng.randf_range(2.5,6.5),rng.randf_range(-3.,3.)),EMBER,rng.randf_range(.10,.2),.05,rng.randf_range(1.6,3.8),Color("ffa03c"),1.,.8,-.55,1.2)
	if not low:
		for i in 7:puff(g.surface(at+Vector2.from_angle(i)*1.6,.2),Vector3(rng.randf_range(-3.4,3.4),rng.randf_range(2.,4.4),rng.randf_range(-3.,3.)),LEAF,rng.randf_range(.16,.3),.2,rng.randf_range(2.4,4.2),Color("cfc6ae") if i%2 else Color(look.leaf),.95,.8,-.9,1.1)
	mark(g.surface(at,.03),Vector2.ONE*2.4*size,SOOT,Color(.045,.04,.04),.8,0.,rng.randf()*TAU,g.tilt(at))
	mark(g.surface(at,.04),Vector2.ONE*1.25*size,COAL,Color(.05,.04,.04),.95,22.,rng.randf()*TAU,g.tilt(at))

# Plaster and brick dust from a broken bay. It drifts for seconds, then settles.
func breach(g,t,p):
	if skip.has("dust"):return
	var house=t.kind=="house"
	var tint=Color("c7b591") if house else Color(t.paint).lerp(Color("6f675f"),.7)
	open(p,3.2,.8)
	for i in ((5 if low else 11) if house else (2 if low else 5)):
		var d=Vector2.from_angle(i*2.39996+rng.randf())
		puff(g.surface(p+d*.5,rng.randf_range(.2,2.2)),g.world(d*rng.randf_range(.8,3.1),rng.randf_range(-.1,.9)),DUST,.7,rng.randf_range(1.9,3.1),rng.randf_range(3.4,6.6),tint.darkened(rng.randf()*.3),rng.randf_range(.34,.54),1.7,-.14,.6,0.,rng.randf()*.25)

func collapse(g,t):
	if skip.has("dust"):return
	var house=t.kind=="house"
	var tint=Color("bda982") if house else Color("6b635c")
	var half=t.get("footprint",Vector2(.6,.8))*Vector2(3.9,3.1)
	open(t.pos,8.,1.)
	for i in ((12 if low else 34) if house else (4 if low else 9)):
		var local=Vector2(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.))
		var d=(local*half).rotated(-t.yaw)
		var out=d.normalized() if d.length()>.1 else Vector2.RIGHT
		puff(g.surface(t.pos+d,rng.randf_range(.2,2.6)),g.world(out*rng.randf_range(.9,3.8),rng.randf_range(0.,1.4)),DUST,1.2,rng.randf_range(2.8,4.9),rng.randf_range(5.,9.5),tint.darkened(rng.randf()*.35),rng.randf_range(.34,.56),1.2,-.08,.75,0.,rng.randf()*.6)
	smoulder[t.bounds[0][3]]=true
	vent(Vector3(t.pos.x,.7,t.pos.y),"ruin",1.5)

func stain(g,p,r,tint):
	if r<.3 or skip.has("marks"):return
	var c=Color(tint)
	if r>1.2 and c.r<.3:
		mark(g.surface(p,.03),Vector2.ONE*r*1.25,SOOT,Color(.045,.04,.04),.85,0.,rng.randf()*TAU,g.tilt(p))
		mark(g.surface(p,.04),Vector2.ONE*r*.72,COAL,Color(.05,.04,.04),1.,34.,rng.randf()*TAU,g.tilt(p))
	elif c.r>c.g*2.2:
		if not g.blood:return
		bloody[mark(g.surface(p,.035),Vector2.ONE*r*rng.randf_range(1.6,2.3),SPLAT,c.lightened(.04),.95,54.,rng.randf()*TAU,g.tilt(p))]=true
		if g.flat(g.player).distance_squared_to(p)<1.4:
			gore=14
			gore_tint=c

# Push the mist aside at p. The oldest gap closes first.
func open(p,r,strength):
	var slot=2
	for i in range(2,8):
		if parts[i].w<parts[slot].w:slot=i
	parts[slot]=Vector4(p.x,p.y,r,strength)

func tick(g,dt):
	low=g.reduced
	beating=g.shake_setting>0
	clock+=dt
	var night=g.arena.night or (g.story_mode and g.story.zone==2 and g.story.stage==2)
	var sky=g.op.weather if g.op.enabled and g.op.weather.active else null
	if sky:
		night=sky.dark
		breeze=.55+.5*sky.now.wind
		storm=sky.now.fall
	dark=dusk if dusk>=0. else (move_toward(dark,float(night),dt*1.4) if dt>0. else float(night))
	soaked=wet if wet>=0. else (float(sky.s.wet) if sky else 0.)
	gust=breeze*(.86+.22*sin(clock*.23)+.12*sin(clock*.61+1.7))
	drift+=wind*gust*dt*1.15
	g.pyro.breeze=wind*lerpf(1.,gust,.7)
	if sheet_low!=low:
		sheet_low=low
		g.arena.fog.mesh=sheets(1 if low else 3)
	if not enabled:return
	var p=g.flat(g.player)
	think-=dt
	if think<=0.:
		think=.3
		settle(g)
		survey(g,p)
		if g.arena.walls.size()!=walls_seen or g.arena.area and g.flat(g.player).distance_squared_to(skirted)>64.:skirts(g)
		danger=threat(g,p)
		swarm(g,p)
		if not g.blood and bloody:
			for slot in bloody:ground.set_instance_color(slot,Color(0,0,0,0))
			bloody.clear()
			gore=0
	pools=0
	shafts=0
	if g.state!="menu":
		tread(g,p,dt)
		exhale(g,p,dt)
	fires(g,p)
	illuminate(g,p)
	shade(g)
	tint_danger(dt)
	send(g,p)

func survey(g,p):
	near.clear()
	for l in lamps:
		var d=l.foot.distance_squared_to(p)
		if d<460. and l.power>0.:near.append([d,l])
		if l.label and is_instance_valid(l.label):l.label.modulate=Color("ffe898") if l.power>0. else Color("ffe898").lerp(Color("8a8468"),dark*.7)
	near.sort_custom(func(a,b):return a[0]<b[0])
	for f in flocks:
		if not f.gone and f.p.distance_squared_to(p)<11.:startle(p,6.)
	for t in g.arena.wreckage.targets:
		if t.kind=="car" and t.hp.has(0.) and not smoulder.has(t.bounds[0][3]):
			smoulder[t.bounds[0][3]]=true
			vent(Vector3(t.pos.x,.9,t.pos.y),"wreck",1.05)
		elif t.kind=="house" and not t.intact and not smoulder.has(t.bounds[0][3]):
			smoulder[t.bounds[0][3]]=true
			vent(Vector3(t.pos.x,.7,t.pos.y),"ruin",1.5)

func tread(g,p,dt):
	var moving=p.distance_to(trail)
	parts[0]=Vector4(p.x,p.y,1.75,.82)
	# The wake trails behind and fills up again.
	trail=trail.lerp(p,1.-exp(-dt*1.6))
	parts[1]=Vector4(trail.x,trail.y,1.5,clampf(moving*.6,0.,.7))
	for i in range(2,8):
		var v=parts[i]
		if v.w<=0.:continue
		v.w=maxf(0.,v.w-dt*.17)
		v.z+=dt*.35
		parts[i]=v
	if skip.has("dust"):return
	var pace=g.player.stride_weight
	if g.convoy.driving:
		stride-=dt*absf(g.convoy.speed)*.3
		if stride<=0. and absf(g.convoy.speed)>2.:
			stride=.16
			var back=-g.convoy.world_dir()*signf(g.convoy.speed)
			var s=soil(g,g.convoy.vehicle.pos)
			for i in [-1,1]:
				var q=g.convoy.vehicle.pos+back*g.convoy.foot.y*.85+back.orthogonal()*(g.convoy.foot.x-.26)*i
				puff(g.surface(q,.15),g.world(back*1.4,.5),DUST,.5,rng.randf_range(1.5,2.4),rng.randf_range(1.2,2.),s[0],.34*s[1]+.06,1.6,.0,.7)
	elif g.dash_time>0.:
		rolling=true
		stride-=dt
		if stride<=0.:
			stride=.034
			kick(g,p,-g.dash_dir,1.25)
	elif rolling:
		rolling=false
		for i in 3:kick(g,p+g.dash_dir*.3,g.dash_dir.rotated((i-1)*.9),1.35)
	elif g.player.step_contact and g.player.visible:
		var way=Vector2(sin(g.player.travel_yaw),cos(g.player.travel_yaw))
		side=-side
		var foot=p+way.orthogonal()*.13*side
		kick(g,foot-way*.12,-way,.72+.3*pace)
		boot(g,foot,way)
	shuffle-=dt
	if shuffle<=0.:
		shuffle=.24 if low else .12
		var budget=1 if low else 3
		var total=g.enemies.size()
		for k in mini(total,8):
			var z=g.enemies[rng.randi_range(0,total-1)]
			if not z.visible or z.stride_weight<.45 or z.position.distance_squared_to(g.player.position)>120.:continue
			var q=g.flat(z)
			var way=Vector2(sin(z.rotation.y),cos(z.rotation.y))
			var s=soil(g,q)
			puff(g.surface(q,.08),g.world(-way*.4,.35),STEAM if s[2] else DUST,.22*z.scale.x,(1.05 if z.kind!=7 else 2.4)*z.scale.x,rng.randf_range(.8,1.3),s[0],.34*s[1],2.,0.,.6)
			budget-=1
			if budget<=0:break

func boot(g,p,way):
	if skip.has("marks"):return
	var s=soil(g,p)
	var yaw=atan2(way.x,way.y)
	if gore>0 and g.blood:
		gore-=1
		bloody[mark(g.surface(p,.035),Vector2(.18,.36),BOOT,gore_tint,minf(.95,.2+.07*gore),40.,yaw)]=true
	elif s[1]>=.95 or s[2]:mark(g.surface(p,.033),Vector2(.11,.2),BOOT,s[0].darkened(.62),.52,24.,yaw)

# Smoke, steam and exhaust. Only what is near the view breathes.
func exhale(g,p,dt):
	if skip.has("smoke"):return
	plume-=dt
	if plume>0.:return
	plume=.16
	var budget=2 if low else 5
	for v in vents:
		var d=Vector2(v.p.x,v.p.z).distance_squared_to(p)
		if d>330.:continue
		v.wait-=.16
		if v.wait>0.:continue
		if v.target is Array and lost(v.target) or v.target is Dictionary and not v.target.intact:continue
		budget-=1
		if budget<0:return
		var slow=1.9 if low else 1.
		var up=Vector3(rng.randf_range(-.15,.15),0.,rng.randf_range(-.15,.15))
		var at=v.p+up*2.*v.size
		match v.kind:
			"wreck","smoulder":
				v.wait=.34*slow
				puff(at,up+Vector3.UP*rng.randf_range(.9,1.4),SMOKE,.5*v.size,rng.randf_range(1.9,2.8)*v.size,rng.randf_range(3.4,5.),Color("3b3634"),.52,.35,.24,1.,.35)
				if rng.randf()<.3:puff(at,Vector3(up.x*4.,1.6,up.z*4.),EMBER,.10,.04,2.4,Color("ff9436"),1.,.4,.1,1.2)
			"ruin":
				v.wait=.5*slow
				puff(at+up*7.,up+Vector3.UP*.7,SMOKE,.9,rng.randf_range(2.8,4.2),rng.randf_range(4.5,6.5),Color("574f49"),.38,.35,.18,1.,.0)
			"hearth":
				v.wait=.5*slow
				puff(at,up+Vector3.UP*.8,SMOKE,.3,1.5,4.4,Color("77726e"),.42,.4,.16,1.)
			"stack":
				v.wait=.3*slow
				puff(at,up+Vector3.UP*1.1,SMOKE,.9,3.1,5.,Color("3a3638"),.55,.4,.2,1.2)
			"exhaust":
				v.wait=.26*slow
				puff(at,up+Vector3(-.5,1.,0),SMOKE,.2,1.15,2.,Color("4a474a"),.45,.8,.1,1.)
			"tower":
				v.wait=.36*slow
				puff(at,up+Vector3.UP*1.1,STEAM,1.5,4.,5.2,Color("c9d2d4"),.42,.4,.06,1.2)
			"steam":
				v.wait=.42*slow
				puff(at,up+Vector3.UP*1.2,STEAM,.3,1.5*v.size*2.,2.6,Color("c4cdd0"),.40,.7,.05,1.)
			"drain":
				# Breathes in pulses, quieter between them.
				v.wait=(.2 if sin(clock*.8+v.p.x)>-.2 else .6)*slow
				puff(at+up,up*2.+Vector3.UP*rng.randf_range(.8,1.3),STEAM,.35,rng.randf_range(1.3,2.),rng.randf_range(2.2,3.4),Color("bcc6cb"),.34,.6,.04,1.)
			"pipe":
				v.wait=.12*slow
				puff(at,up*4.+Vector3.UP*2.6,STEAM,.25,1.5,1.7,Color("cbd6da"),.42,1.6,.0,.9)
	burn(g,p,2 if low else 4)
	if not g.op.enabled:return
	for a in g.op.front.sites:
		if a.p.distance_squared_to(p)>260.:continue
		for o in a.slots:
			var alive=g.op.front.alive(o)
			if o.slot==1 and alive and a.s.on and rng.randf()<.55:
				puff(g.surface(o.pos,1.5),Vector3(rng.randf_range(-.2,.2),1.1,rng.randf_range(-.2,.2)),SMOKE,.2,1.2,2.1,Color("55524f"),.42,.8,.1,1.)
			elif not alive and o.kind in range(12,18) and rng.randf()<.5:
				puff(g.surface(o.pos,.3),Vector3(rng.randf_range(-.5,.5),2.4,rng.randf_range(-.5,.5)),STEAM,.25,1.7,1.7,Color("cbd6da"),.4,1.5,0.,.9)

# Open fires feed black smoke and embers, and creep through dry grass.
var creep=0.
func burn(g,p,budget):
	creep-=.16
	var spread=creep<=0.
	if spread:creep=.8
	for list in [g.fx_field.fires,g.fx_field.burning_debris]:
		for f in list:
			if budget<=0:return
			if f[0].distance_squared_to(p)>300. or f[1]<.4 or rng.randf()>.42:continue
			budget-=1
			puff(g.surface(f[0],1.3),Vector3(rng.randf_range(-.25,.25),rng.randf_range(1.5,2.2),rng.randf_range(-.2,.2)),SMOKE,.55,rng.randf_range(2.,3.1),rng.randf_range(3.,4.6),Color("2c2726"),.5,.5,.3,1.05,.7)
			if rng.randf()<.6:puff(g.surface(f[0],.7),Vector3(rng.randf_range(-.8,.8),rng.randf_range(1.6,3.2),rng.randf_range(-.8,.8)),EMBER,rng.randf_range(.08,.16),.03,rng.randf_range(1.6,3.),Color("ffa23e"),1.,.7,.2,1.3)
	if not spread or soaked>.3 or look.day==LOOK.snow.day:return
	for f in g.fx_field.fires:
		if f[1]<1.6 or absf(f[0].dot(Vector2(-.65,.76)))<5.6:continue
		var q=f[0]+Vector2(wind.x,wind.z).normalized().rotated(rng.randf_range(-1.2,1.2))*rng.randf_range(.8,2.3)
		if g.resolve(q,.2).distance_squared_to(q)>.001:continue
		g.fx_field.kindle(g,q,rng.randf_range(.28,.42),minf(f[1],3.6))
		mark(g.surface(q,.03),Vector2(.8,.7),SOOT,Color(.06,.05,.04),.7,60.,rng.randf()*TAU)

func pool(at,reach,tint,energy,mirror=0.):
	if pools>=(LOW_POOLS if low else POOLS):return
	pool_at[pools]=Vector4(at.x,at.y,at.z,reach)
	pool_tint[pools]=Vector4(tint.r*energy,tint.g*energy,tint.b*energy,mirror)
	pools+=1

func shaft(at,axis,from,to,energy,kind,tint,s,soft=1.):
	if shafts>=(26 if low else LIGHTS):return
	lights.set_instance_transform(shafts,Transform3D(Basis(axis,Vector3(from,to,energy),Vector3(kind,s,soft)),at))
	lights.set_instance_color(shafts,tint)
	shafts+=1

func fires(g,p):
	# Order matters: a flash or a fire must never lose its place to a lamp.
	var flash=g.flash_light
	var lit=flash.light_energy>.05 and not low and not skip.has("flare")
	if not hold:flare.visible=lit
	if lit and not hold:
		flare.position=flash.position-g.world(g.aim*.35,-.25)
		flare.look_at(flare.position+g.world(g.aim,-.13))
		flare.light_color=flash.light_color
		flare.light_energy=flash.light_energy*lerpf(.7,2.1,dark)
		# Every body in the cone is drawn again for its shadow, so crowds and phones go without.
		flare.shadow_enabled=g.enemies.size()<=6 and not OS.has_feature("mobile")
	if flash.light_energy>.05:pool(flash.position,flash.omni_range*1.25,flash.light_color,minf(1.5,flash.light_energy*.42)*lerpf(.35,1.,dark),.7)
	for l in g.pyro.lights:
		if l[1]>0.:pool(l[0].position,l[0].omni_range*1.2,l[0].light_color,l[0].light_energy*.42,.6)
	var shown=0
	var hot=0
	var fire=Color("ff7a2a")
	for list in [g.arena.timber.torches,g.fx_field.fires,g.fx_field.burning_debris]:
		for f in list:
			if shown>=(2 if low else 5):break
			if f[0].distance_squared_to(p)>300.:continue
			shown+=1
			var s=f[0].x*3.1+f[0].y
			var flicker=.80+.16*sin(clock*9.+s)+.13*sin(clock*17.3+s*2.)
			var fade=smoothstep(0.,1.4,f[1])
			var at=g.surface(f[0],.9)
			pool(at,5.4,fire,.95*flicker*fade*(.5+.5*dark),.8)
			shaft(at+Vector3.UP*.5,Vector3.ZERO,5.6,0.,.34*flicker*fade*(.45+.55*dark),HALO,fire,s)
			if heat and not low and hot<6 and not skip.has("heat"):
				heat.set_instance_transform(hot,Transform3D(Basis.from_scale(Vector3(2.8,4.4,1.)),g.surface(f[0],2.4)))
				heat.set_instance_custom_data(hot,Color(fade,fposmod(s,1.),0,0))
				hot+=1
	if heat:heat.visible_instance_count=hot

func illuminate(g,p):
	var bulb=0
	# weather.gd owns the light nodes of the lamp posts where it runs.
	var held=g.op.enabled and g.op.weather.active
	var cap=(0 if low else 1) if held else (1 if low else 3)
	var show=.12+.88*dark
	if not skip.has("lamps"):
		for row in near:
			var l=row[1]
			var level=level_of(l)
			l.level=level
			if level<=0.:continue
			var e=level*show
			match l.kind:
				SHAFT:
					if dark<.08 and l.power<1.:continue
					var lean=l.axis if l.axis!=Vector3.ZERO else Vector3(.25,0,0)
					var foot=Vector3(l.p.x+lean.x,0.,l.p.z+lean.z)
					pool(Vector3(foot.x,l.p.y,foot.z),l.reach*1.5,l.tint,1.7*e,1.)
					shaft(l.p,foot-l.p,.5,l.reach*1.25,.40*e,SHAFT,l.tint,l.seed,.75)
					shaft(l.p,Vector3.ZERO,3.1,0.,.95*e,HALO,l.tint,l.seed)
				PANE:
					var out=l.face*2.3
					shaft(l.p,l.axis,1.06,0.,.75*e,PANE,l.tint,l.seed)
					if row[0]<230.:
						shaft(l.p,out-Vector3.UP*1.6,1.05,2.5,.24*e,SHAFT,l.tint,l.seed,.9)
						pool(l.p+l.face*1.5,3.7,l.tint,1.05*e,.5)
				HALO when l.has("own"):
					pool(l.p,l.reach*1.5,l.tint,.85*e,.6)
					shaft(l.p,Vector3.ZERO,l.reach*.7,0.,.42*e,HALO,l.tint,l.seed)
				HALO:shaft(l.p,Vector3.ZERO,2.3 if l.target else 2.,0.,(.34 if l.target else (.9*float(sin(clock*2.6+l.seed*9.)>.1)))*e,HALO,l.tint,l.seed)
			if bulb<cap and l.kind!=HALO and (l.kind==PANE or not held or l.target==null) and row[0]<190. and dark>.2 and (l.kind==SHAFT or bulb<2):
				var b=bulbs[bulb]
				bulb+=1
				b.visible=true
				b.position=l.p+(Vector3(l.axis.x*.5,-1.3,l.axis.z*.5) if l.kind==SHAFT else l.face*1.)
				b.omni_range=l.reach*1.7
				b.light_color=l.tint
				b.light_energy=1.5*e
	for i in range(bulb,3):bulbs[i].visible=false
	# The torch, seen from outside: a dusty shaft in front of the hand.
	var aim=g.aim
	var from=g.player.position+g.world(aim*.55,1.4)
	var reach=g.lamp.spot_range if g.lamp.visible else 0.
	var weak=.25 if g.dark_time>0. else 1.
	var spread=tan(deg_to_rad(g.lamp.spot_angle))
	if g.player.visible and g.state=="play":
		beam[0]=Vector4(from.x,from.z,reach,(.07+.81*dark)*weak*float(not skip.has("beam")))
		beam[1]=Vector4(aim.x,aim.y,cos(deg_to_rad(g.lamp.spot_angle)),0.)
		if not skip.has("beam"):
			shaft(from,g.world(aim*minf(reach,9.),-1.),.16,minf(reach,9.)*spread*1.45,(.03+.35*dark)*weak,SHAFT,Color("ffeecb"),.3,1.15)
			shaft(from,Vector3.ZERO,1.5,0.,(.05+.63*dark)*weak,HALO,Color("ffeecb"),.3)
	elif g.convoy.driving:
		var way=g.convoy.world_dir()
		beam[0]=Vector4(g.convoy.vehicle.pos.x+way.x*2.4,g.convoy.vehicle.pos.y+way.y*2.4,11.,.3+.7*dark)
		beam[1]=Vector4(way.x,way.y,cos(.5),0.)
		for i in [-1,1]:
			var q=g.convoy.vehicle.pos+way*(g.convoy.foot.y+.02)+way.orthogonal()*(g.convoy.foot.x-.34)*i
			shaft(g.surface(q,.95),g.world(way*7.5,-.7),.3,3.2,(.1+.34*dark),SHAFT,Color("ffe2a8"),.6+i*.1,1.)
			shaft(g.surface(q,.95),Vector3.ZERO,1.7,0.,.2+.6*dark,HALO,Color("ffe2a8"),.6)
	else:beam[0]=Vector4.ZERO
	# Low sun through the haze. Slow bands that belong to the ground, not the lens.
	var low_sun=.35
	if held:low_sun=clampf(1.-absf(fposmod(g.op.weather.s.clock,24.)-17.9)/2.6,0.,1.)*(1.-g.op.weather.now.gloom)
	if dark<.5 and low_sun>.05 and not skip.has("rays"):
		for i in (2 if low else 5):
			var cell=roundf(p.x/9.)+i-2
			var x=cell*9.+3.*sin(cell*5.3)
			var z=roundf(p.y/11.)*11.+5.*sin(cell*3.1)
			var life=.5+.5*sin(clock*.11+cell*2.1)
			shaft(Vector3(x-3.4,7.6,z-7.),Vector3(6.2,-7.4,7.05),1.5+sin(cell),3.2+sin(cell*2.),.15*low_sun*life*(1.-dark*1.6)*minf(1.6,.6+look.mist),RAY,Color("ffc988"),fposmod(cell*.37,1.),1.)
	lights.visible_instance_count=shafts

func shade(g):
	var n=0
	var top=20 if low else ACTORS
	if not skip.has("shade"):
		if g.player.visible:n=blob(g,n,g.flat(g.player),.62,1.)
		for z in g.enemies:
			if n>=top:break
			if not z.visible or absf(z.position.x-g.player.position.x)>16. or absf(z.position.z-g.player.position.z)>15.:continue
			n=blob(g,n,g.flat(z),.66*z.scale.x*(2.1 if z.kind==7 else 1.),1.)
		if g.op.enabled:
			for u in g.op.team.units:
				if n<top and u.node.visible:n=blob(g,n,g.flat(u.node),.62,1.)
		for d in g.drops:
			if n<top:n=blob(g,n,d[0],.42,.7)
		if g.convoy.driving and n<top:
			var v=g.convoy.vehicle
			ground.set_instance_transform(n,Transform3D(Basis(Vector3.UP,v.yaw)*Basis.from_scale(Vector3(g.convoy.foot.x*2.84,0.,g.convoy.foot.y*2.37)),g.surface(v.pos,.035)))
			ground.set_instance_color(n,Color(1,1,1,1))
			ground.set_instance_custom_data(n,Color(BOX,0,0,0))
			seats[n]=-1.
			n+=1
	for i in range(n,actors_drawn):
		ground.set_instance_color(i,Color(0,0,0,0))
		seats[i]=-1.
	actors_drawn=n

func blob(g,n,p,r,a):
	ground.set_instance_transform(n,Transform3D(Basis(Vector3(r*2.,0,0),Vector3.ZERO,Vector3(0,0,r*1.5)),g.surface(p,.035)))
	# Only what moves is written: the rest of the slot stays as it was.
	if seats[n]!=a:
		seats[n]=a
		ground.set_instance_color(n,Color(1,1,1,a))
		ground.set_instance_custom_data(n,Color(BLOB,0,0,0))
	return n+1

# Dark skirts where walls, cars and crates meet the ground.
func skirts(g):
	walls_seen=g.arena.walls.size()
	var n=0
	# A wide region has more walls than places here, so take those in sight.
	var list=g.arena.walls
	if g.arena.area:
		skirted=g.flat(g.player)
		g.arena.area.walls(skirted)
		var known={}
		for x in range(-2,3):
			for y in range(-2,3):
				for w in g.arena.area.cells.get(Vector2i((skirted/16.).floor())+Vector2i(x,y),[]):known[[w[0],w[1],w[2]]]=w
		list=known.values()
	if not skip.has("shade"):
		for w in list:
			if n>=BOXES:break
			if w[2].x>9. or w[2].y>9.:continue
			# On a hill they lie on the hill. The face of a ledge has a shade of its own.
			var side=Vector2(0,w[2].y+.5).rotated(-w[1])
			var foot=g.footing(w[0])
			if absf(g.footing(w[0]+side)-g.footing(w[0]-side))>.6:continue
			ground.set_instance_transform(ACTORS+n,Transform3D(g.tilt(w[0])*Basis(Vector3.UP,w[1])*Basis.from_scale(Vector3(w[2].x*2.+1.04,0.,w[2].y*2.+1.04)),Vector3(w[0].x,foot+.035,w[0].y)))
			ground.set_instance_color(ACTORS+n,Color(1,1,1,1))
			ground.set_instance_custom_data(ACTORS+n,Color(BOX,0,0,0))
			n+=1
		for b in g.arena.barrels:
			if n>=BOXES:break
			ground.set_instance_transform(ACTORS+n,Transform3D(Basis.from_scale(Vector3(1.7,0.,1.5)),Vector3(b[0].x,g.footing(b[0])+.035,b[0].y)))
			ground.set_instance_color(ACTORS+n,Color(1,1,1,1))
			ground.set_instance_custom_data(ACTORS+n,Color(BLOB,0,0,0))
			n+=1
	for i in range(n,BOXES):ground.set_instance_color(ACTORS+i,Color(0,0,0,0))

# The edge of the picture takes the colour of the present danger.
const DANGER=[Color(1,1,1,0),Color(.42,.05,.04,.30),Color(.30,.38,.06,.22),Color(.36,.46,.07,.42),Color(.62,.07,.03,.20),Color(.40,.015,.02,.36)]
func threat(g,p):
	var kind=0
	if g.op.enabled:kind=1 if g.op.Rules.active(g.op.s,1) else (2 if g.op.Rules.active(g.op.s,11) else 0)
	if g.state!="play" or g.mode=="range":return kind
	for q in g.pools:
		if q[1].distance_squared_to(p)<30.:kind=3
	if g.op.enabled:
		for a in g.op.front.sites:
			if a.s.spill and a.slots.back().pos.distance_squared_to(p)<50.:kind=3
		for l in g.op.front.lots.list:
			if l.state==3 and not l.s.done and l.porch.distance_squared_to(p)<40.:kind=3
	for a in g.fx_field.alarms:
		if a[0].distance_squared_to(p)<110.:kind=4
	if g.op.enabled and g.expedition.phase==3:kind=4
	if g.player.health>0. and g.player.health<g.max_health()*.34:kind=5
	return kind

func tint_danger(dt):
	var goal=DANGER[danger]
	# People who switched camera shake off also get a still picture edge.
	if danger>3 and beating:goal.a+=.14*sin(clock*(5.2 if danger==4 else 3.4))
	var mix=1.-exp(-dt*3.) if dt>0. else 1.
	if goal.a<=0.:
		grade.a=lerpf(grade.a,0.,mix)
		return
	if grade.a<.02:grade=Color(goal.r,goal.g,goal.b,grade.a)
	grade=grade.lerp(goal,mix)

func send(g,p):
	var tone=Vector3(1.,.985,.95).lerp(Vector3(.40,.37,.32) if under else Vector3(.27,.34,.50),dark)
	var focus=g.player.position+Vector3.UP*1.05 if g.player.visible else Vector3(0,-150,0)
	var middle=Vector3(g.camera.position.x,2.7,g.camera.position.z-27.)
	g.pyro.tone=tone.lerp(Vector3.ONE,.12)
	for mat in [puff_mat,ground_mat,vapor,floor_mat]:
		mat.set_shader_parameter("pool_at",pool_at)
		mat.set_shader_parameter("pool_tint",pool_tint)
		mat.set_shader_parameter("pool_count",pools)
	for mat in [puff_mat,ground_mat,vapor,light_mat]:mat.set_shader_parameter("clock",clock)
	if heat_mat:heat_mat.set_shader_parameter("clock",clock)
	puff_mat.set_shader_parameter("wind",wind*gust*.8)
	puff_mat.set_shader_parameter("drift",drift)
	puff_mat.set_shader_parameter("focus",focus)
	puff_mat.set_shader_parameter("look",middle)
	puff_mat.set_shader_parameter("tone",tone)
	light_mat.set_shader_parameter("drift",drift)
	ground_mat.set_shader_parameter("tone",tone)
	floor_mat.set_shader_parameter("gloss",soaked)
	floor_mat.set_shader_parameter("lean",low)
	for mat in [vapor,floor_mat]:
		mat.set_shader_parameter("beam_at",beam[0])
		mat.set_shader_parameter("beam_dir",beam[1])
	vapor.set_shader_parameter("dark",dark)
	vapor.set_shader_parameter("thick",(0. if skip.has("mist") else 1.)*mist*look.mist*(.82+.3*dark)*(1.-.35*storm))
	vapor.set_shader_parameter("drift",Vector2(drift.x,drift.z)*.6)
	vapor.set_shader_parameter("parts",parts)
	vapor.set_shader_parameter("grade",grade)
	vapor.set_shader_parameter("sheets",1. if low else 3.)
	puff_mat.set_shader_parameter("murk",1.-.6*storm)
	puff_mat.set_shader_parameter("spare",Vector2i(PUFFS+LOW_AMBIENT,PUFFS+AMBIENT) if low else Vector2i(-1,-1))
	if g.op.enabled and g.op.weather.active and is_instance_valid(g.op.weather.haze):
		var haze=g.op.weather.haze.material_override
		haze.set_shader_parameter("field",FIELD)
		haze.set_shader_parameter("clock",clock)
		haze.set_shader_parameter("dark",dark)
		haze.set_shader_parameter("drift",Vector2(drift.x,drift.z)*.9)

func idle(g,dt):
	if dt>0.:tick(g,dt)
