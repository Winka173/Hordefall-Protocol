extends MeshInstance3D
# Combat marks on the ground, without rings. Shape and motion say what to do,
# colour only repeats the element. The hit test reads the same outline.
#   LEAVE  star of cracks growing outwards: walk out before they reach the tips
#   LANE   torn strip with running arrowheads: step sideways
#   STAY   ragged spill with slanted streaks: walk out and keep off
#   BOOST  pale splinters drawn into the owner: the horde gets stronger
#   SPAWN  toothed split that opens: something arrives here
#   TRACE  lead from an Alpha to its mark
#   FAN    thin torn tracks with running chips: stand between them or shoot them
#   SWEEP  torn wedge that closes from one side: outrun it or leave by the far end
enum { LEAVE, LANE, STAY, BOOST, SPAWN, TRACE, FAN, SWEEP }
const BODY=.91
const RAYS=64
const ACID=1.96
const FIRE=.87
const QUIET="e9dfc6"
# effect: shape, tint, sign
const LOOK={
	"fire":[STAY,"ff9b34",4],"acid":[STAY,"c2e954",3],"breach":[LEAVE,"ff4e2b",0],
	"impact":[LEAVE,"ff4e2b",0],"rupture":[LEAVE,"ff4e2b",0],"pull":[LEAVE,"ff4e2b",0],
	"shock":[LEAVE,"74dbff",2],"jam":[LEAVE,"74dbff",2],"frost":[LEAVE,"bfe6ff",1],
	"spores":[LEAVE,"c2e954",3],"corrode":[LEAVE,"c2e954",3],"phase":[SPAWN,QUIET,0],"spike":[LEAVE,"ff4e2b",0],
	"soak":[LEAVE,"7fd4ea",0],"shell":[LEAVE,"ff4e2b",0]}
static var grid
static var spare=[]
static var rng=RandomNumberGenerator.new()
var mat
var source
var shape=0
var left=-9.
var layer=-1
var span=0.
var pace=0.
var table=PackedFloat32Array()

# One colour for every blow about to land, nobody else on the field wears it.
# Ground that keeps hurting shows its element inside an edge of this colour.
const DANGER="ff2f4e"
static func lay(g,parent,kind,p,r,tint,clock,sign=0,owner=0,from=null,puddle=false,box=null):
	var n=new()
	if kind in [LEAVE,LANE,TRACE,FAN,SWEEP]:tint=DANGER
	n.shape=kind
	n.source=clock
	if grid==null:
		grid=PlaneMesh.new()
		grid.size=Vector2.ONE*2.
		grid.subdivide_width=26
		grid.subdivide_depth=26
		grid.custom_aabb=AABB(Vector3(-1,-5,-1),Vector3(2,14,2))
	n.mesh=grid
	n.cast_shadow=SHADOW_CASTING_SETTING_OFF
	var axis=Vector2.RIGHT
	if from!=null and from.distance_to(p)>.05:
		n.span=from.distance_to(p)
		axis=from.direction_to(p)
	var side=.4 if kind==TRACE else maxf(r*1.25,BODY if kind==LANE else 0.)+.3
	var ahead=0. if kind==TRACE else side
	var behind=n.span if kind==TRACE else maxf(side,n.span+BODY+.2 if kind==LANE else 0.)
	if box:
		axis=box[0]
		ahead=box[1]
		behind=box[2]
		side=box[3]
		n.span=box[4]
	n.transform=Transform3D(Basis(Vector3.UP,-axis.angle())*Basis.from_scale(Vector3((ahead+behind)*.5,1.,side)),g.world(p+axis*(ahead-behind)*.5))
	var m=spare.pop_back() if spare else null
	if m==null:
		m=ShaderMaterial.new()
		m.shader=preload("res://old/telegraph.gdshader")
		m.next_pass=ShaderMaterial.new()
		m.next_pass.shader=preload("res://old/telegraph_ghost.gdshader")
		m.next_pass.render_priority=2
	n.mat=m
	n.material_override=m
	for v in [["scars",g.arena.terrain.map],["cell",g.arena.terrain.step],["raised",float(g.arena.area!=null)],["relief",g.arena.terrain.reliefs[g.arena.area.id] if g.arena.area else null],["turn",Vector2.from_angle(g.arena.area.plan.TURN if g.arena.area else 0.)],["shape",kind],["origin",p],["axis",axis],["radius",r],["span",n.span],["ran",-99.],["live",0.],["tint",Color(tint)],["glyph",sign],["owner",owner]]:n.put(v[0],v[1])
	if kind<=STAY:
		n.shade(outline(p,r,sign,kind==STAY and sign==3,puddle))
		n.split(p,r)
	n.top_level=kind==TRACE
	parent.add_child(n)
	n.refresh()
	return n

# One thin track per slow shot. A ray is [angle, length, head start of the
# others, still in the air]. The mark goes on under the shots.
static func fan(g,parent,p,rays,reach,tint,clock,aim,speed,owner=0):
	var wide=0.
	for ray in rays:wide=maxf(wide,absf(sin(ray[0]-aim)))
	var n=lay(g,parent,FAN,p,reach,tint,clock,0,owner,null,false,[Vector2.from_angle(aim),reach+.4,.2,reach*wide+.6,reach])
	n.pace=speed
	n.comb(rays)
	return n

func comb(rays):
	var list=PackedVector4Array()
	list.resize(14)
	for i in rays.size():
		var way=Vector2.from_angle(rays[i][0])
		list[i]=Vector4(way.x,way.y,rays[i][1] if rays[i][3] else 0.,rays[i][2])
	put("crack",list)
	put("cracks",rays.size())

static func wedge(g,parent,p,reach,tint,clock,aim,arc,turn,owner=0):
	var side=reach*sin(minf(absf(arc)*.5,PI*.5))+.4
	var n=lay(g,parent,SWEEP,p,reach,tint,clock,0,owner,null,false,[Vector2.from_angle(aim),reach+.4,.4,side,arc])
	n.pace=turn
	return n

# The arc of a beam as an outline, cut short by cover like the beam itself.
static func sector(g,p,r,aim,arc):
	var reach=PackedFloat32Array()
	var walls=near_walls(g,p,r)
	rng.seed=hash(Vector2i((p*64.).round()))
	for i in RAYS:
		var way=TAU*i/RAYS
		var rough=rng.randf_range(.88,1.)
		reach.append(minf(ray(walls,p,Vector2.from_angle(way),r)+.1,r*rough) if absf(angle_difference(aim,way))<arc*.5 else .05)
	return reach

# Half width of the track of a slow shot. The shader has the same edge.
static func thin(x):
	return .42*(.78+.22*absf(fposmod(x*1.3,1.)-.5)*2.)

# The ragged edge of a blow in 64 directions, never beyond its range. The
# landing point seeds it, so a loaded save tears the ground the same way.
# A puddle is judged by its full range, so it is drawn a little beyond it.
static func outline(p,r,sign=0,wet=false,puddle=false):
	rng.seed=hash(Vector2i((p*64.).round()))
	var out=PackedFloat32Array()
	out.resize(RAYS)
	if wet:
		# A splash with a few long runs.
		var runs=[]
		for k in 6:runs.append([TAU*(k+rng.randf_range(-.3,.3))/6.,rng.randf_range(.14,.36),rng.randf_range(.12,.25)])
		var turn=rng.randf()*TAU
		for i in RAYS:
			var a=TAU*i/RAYS
			var reach=.66+.035*sin(a*2.+turn)+.02*sin(a*5.-turn)
			for run in runs:reach+=run[1]*exp(-pow(angle_difference(a,run[0])/run[2],2.))
			out[i]=r*(clampf(reach,.6,1.-.2*int(puddle))+(.40 if puddle else 0.))
		return out
	# Straight splinters between tips and notches. Flames hook to one side.
	var hook=sign==4
	var tips=points(r)-2*int(hook)
	var at=[]
	for k in tips:
		# A hooked notch sits close to the next tip, so its tips may wander less.
		at.append([TAU*(k+rng.randf_range(-.27,.27)*(.55 if hook else 1.))/tips,r*rng.randf_range(.84,1.)])
		at.append([TAU*(k+(.78 if hook else .5)+rng.randf_range(-.06,.06))/tips,r*(rng.randf_range(.70,.77) if hook else rng.randf_range(.60,.70))])
	at[0][1]=r
	for i in RAYS:
		var a=TAU*i/RAYS
		for k in at.size():
			var one=at[k]
			var two=at[(k+1)%at.size()]
			var gap=fposmod(two[0]-one[0],TAU)
			var step=fposmod(a-one[0],TAU)
			if step<=gap:
				# Where this direction meets the straight edge between the two.
				out[i]=one[1]*two[1]*sin(gap)/(one[1]*sin(step)+two[1]*sin(gap-step))
				break
	return out

static func points(r):
	return clampi(roundi(r*1.5+4.2),6,11)

# Cracks run from the middle to the tips of the outline.
func split(p,r):
	var list=PackedVector4Array()
	list.resize(14)
	var count=0
	var every=2 if r<1.6 else 1
	var tip=0
	for i in RAYS:
		if count>13 or table[i]<r*.79:continue
		if table[i]>=table[(i+1)%RAYS] and table[i]>table[(i-1+RAYS)%RAYS]:
			tip+=1
			if tip%every:continue
			var way=Vector2.from_angle(TAU*i/RAYS)
			list[count]=Vector4(way.x,way.y,table[i]*.98,fposmod(p.x*3.1+p.y*1.7+i*.37,7.))
			count+=1
	put("crack",list)
	put("cracks",count)

func _notification(what):
	if what==NOTIFICATION_PREDELETE and mat:spare.append(mat)

func put(key,value):
	mat.set_shader_parameter(key,value)
	mat.next_pass.set_shader_parameter(key,value)

func _process(_dt):
	refresh()

func refresh():
	var puddle=source is Array and source.size()==6
	var now=source.time if source is Dictionary else source[4 if puddle else 0]
	if shape>=FAN:now-=source.get("ran",0.)
	if now==left:return
	left=now
	var show=left
	if shape>=FAN and left<0.:put("ran",-left*pace)
	if shape==LANE:
		# The strip bites when the body starts to run. The end star follows.
		var t=1.-left/source.duration
		show=maxf(0.,left-.35*source.duration)
		if t>=.65:put("ran",-span+span*smoothstep(.65,1.,t))
	elif puddle and left<=0.:
		put("live",1.)
		show=1.29+left+.32
	put("left",show)
	var top=1 if shape>=BOOST and shape<FAN else 3+clampi(int((2.-show)*12.),0,24)
	if top!=layer:
		layer=top
		mat.render_priority=top

func shade(reach):
	table=reach
	var line=PackedVector2Array()
	for i in RAYS:line.append(Vector2.from_angle(TAU*i/RAYS)*reach[i])
	put("rim_at",line)

# Acid that has landed keeps the look of the warning before it.
static func pool(g,row,owner=0):
	return lay(g,g.level,STAY,row[1],ACID,"c2e954",row,3,owner,null,true)

# The outline of a blow around its owner. Walls throw a safe shadow into it.
static func cover(g,p,r):
	var reach=outline(p,r)
	var walls=near_walls(g,p,r)
	if walls:
		for i in RAYS:reach[i]=minf(reach[i],ray(walls,p,Vector2.from_angle(TAU*i/RAYS),r)+.1)
	return reach

static func near_walls(g,p,r):
	var walls=[]
	var list=g.arena.walls
	if g.arena.area:
		g.arena.area.walls(p)
		var known={}
		for x in range(floori((p.x-r)/16.),floori((p.x+r)/16.)+1):
			for y in range(floori((p.y-r)/16.),floori((p.y+r)/16.)+1):
				for w in g.arena.area.cells.get(Vector2i(x,y),[]):known[[w[0],w[1],w[2]]]=w
		list=known.values()
	for wall in list:
		if wall[2].length()>2.1 and wall[0].length()>g.world_limit+.1:continue
		if wall[0].distance_to(p)<r+wall[2].length():walls.append(wall)
	return walls

static func ray(walls,p,dir,limit):
	for wall in walls:
		var delta=(wall[0]-p).rotated(wall[1])
		var way=dir.rotated(wall[1])
		if absf(way.x)<.00001:way.x=.00001
		if absf(way.y)<.00001:way.y=.00001
		var lo=(delta-wall[2])/way
		var hi=(delta+wall[2])/way
		var entry=maxf(minf(lo.x,hi.x),minf(lo.y,hi.y))
		if entry>0. and entry<limit and entry<minf(maxf(lo.x,hi.x),maxf(lo.y,hi.y)):limit=entry
	return limit

static func inside(p,reach,at):
	var d=at-p
	var turn=(d.angle()/TAU+1.)*RAYS
	var i=int(turn)%RAYS
	return d.length()<lerpf(reach[i],reach[(i+1)%RAYS],turn-int(turn))

# The strip of a rush, seen from its end. The shader has the same torn edge.
static func torn(x,side):
	return BODY*(.76+.24*absf(fposmod(x*.83+(.37 if side<0. else 0.),1.)-.5)*2.)

static func in_strip(from,to,at,tail=-INF,head=INF):
	var length=from.distance_to(to)
	var way=from.direction_to(to) if length>.05 else Vector2.RIGHT
	var x=(at-to).dot(way)
	var y=way.cross(at-to)
	return x<0. and x>-length-.7+.35*absf(y) and absf(y)<torn(x,y) and x>=tail-BODY and x<=head+BODY
