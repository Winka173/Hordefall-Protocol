extends Node
# The small things that make ground look lived on: tall grass against walls,
# herbs in flower, blown leaves, pebbles, crumbs of concrete, paper, twigs.
# Every kind is a handful about a metre wide, drawn many times per square, so a
# whole region costs a few dozen draws. Nothing here blocks a step or a shot,
# and it has its own dice: what stands on the map stays where it was.
# A region is sown square by square while one plays, the nearest square first, so
# that nobody waits for leaves on the far side of the map.
const Geo=preload("res://old/geometry.gd")
const SQUARE=32.
enum {WEED,HERB,LEAVES,PEBBLES,CRUMBS,PAPER,TWIGS,SEDGE}

static func handful(kind,dice):
	var g=Geo.new()
	var spot=func(r):return Vector2.from_angle(dice.randf()*TAU)*r*sqrt(dice.randf())
	match kind:
		WEED,SEDGE:
			g.leaf(true)
			var tones=["6f7a33","869043","5c6a2c","a89a52"] if kind==WEED else ["b19b55","c4ad66","978544","7f8440"]
			for i in 11:
				var p=spot.call(.42)
				var k=dice.randf_range(.45,1.) if kind==WEED else dice.randf_range(.7,1.25)
				var lean=Vector2.from_angle(dice.randf()*TAU)*dice.randf_range(.1,.26)*k
				g.solid(Vector3(p.x,.24*k,p.y),Vector3(.085,.52*k,.05),tones[i%4],0,Vector3.ZERO,4,Vector3(lean.x,0,lean.y))
			g.leaf(false)
		HERB:
			for i in 6:
				var p=spot.call(.55)
				g.solid(Vector3(p.x,.05,p.y),Vector3(.26,.1,.22),["5f7434","728440","536a30"][i%3],.35,Vector3(0,i,0),5)
				if i%2:g.solid(Vector3(p.x,.15,p.y),Vector3(.075,.06,.075),"ddd3a2" if i%4==1 else "d2a83c",.6,Vector3.ZERO,5)
		LEAVES:
			for i in 13:
				var p=spot.call(.8)
				g.box(Vector3(p.x,.022,p.y),Vector3(.13,.012,.075),["8f5a2c","a9773a","6f4a2a","b08d45"][i%4],Vector3(dice.randf_range(-.2,.2),dice.randf()*TAU,dice.randf_range(-.2,.2)))
		PEBBLES:
			for i in 8:
				var p=spot.call(.6)
				var k=dice.randf_range(.06,.19)
				g.solid(Vector3(p.x,k*.25,p.y),Vector3(k*1.3,k*.7,k),["8d8370","756b5c","a0967f"][i%3],.6,Vector3(0,i,0),5)
		CRUMBS:
			for i in 9:
				var p=spot.call(.65)
				var k=dice.randf_range(.05,.2)
				g.box(Vector3(p.x,k*.25,p.y),Vector3(k*1.4,k*.6,k),["9b968a","827d73","b1aa9a"][i%3],Vector3(0,dice.randf()*TAU,dice.randf_range(-.2,.2)))
		PAPER:
			for i in 4:
				var p=spot.call(.7)
				g.box(Vector3(p.x,.02,p.y),Vector3(.24,.01,.17),["c9c1a6","b5ad97","c2b48c","a8a08e"][i],Vector3(dice.randf_range(-.12,.12),dice.randf()*TAU,0))
		TWIGS:
			for i in 5:
				var p=spot.call(.5)
				g.box(Vector3(p.x,.03,p.y),Vector3(dice.randf_range(.3,.8),.035,.04),["5f4a33","75603f"][i%2],Vector3(0,dice.randf()*TAU,.03))
	return g.mesh(Geo.Paint.OUTDOOR)

# The painted floor itself says what lies here: districts, lots and yards.
static func floor_at(area,p,from=null):
	var floors:Image=from if from else area.made[area.id][2]
	var at=Vector2i(area.back(p)/area.detail+Vector2(floors.get_size())*.5).clamp(Vector2i.ZERO,floors.get_size()-Vector2i.ONE)
	return int(floors.get_pixelv(at).a*8.)

static func sow(build):
	var node=new()
	node.build=build
	node.start()
	build.arena.add_child(node)

const SPARE=1800      # microseconds a frame for what lies far away
const HASTE=26000     # and for what may be in the picture
const NEAR=46.
var build
var drift=FastNoiseLite.new()
var root_=0
var left=[]           # corners of the squares still bare
var meshes=[]
var sheet:Image        # its own hold on the sheet, the shared one may be dropped
var row=null          # the square in work: [corner, dice, what is left, places by kind]
var count=0

func start():
	var area=build.area
	root_=hash([area.drawing.size,build.plan.DISTRICTS.size(),77])
	drift.seed=root_%9999
	drift.frequency=.09
	sheet=area.made[area.id][2]
	var box=Rect2(area.to(area.drawing.position),Vector2.ZERO)
	for k in [Vector2(1,0),Vector2(0,1),Vector2(1,1)]:box=box.expand(area.to(area.drawing.position+area.drawing.size*k))
	for y in range(int(floorf(box.position.y/SQUARE)),int(floorf(box.end.y/SQUARE))+1):
		for x in range(int(floorf(box.position.x/SQUARE)),int(floorf(box.end.x/SQUARE))+1):left.append(Vector2i(x,y))
	var dice=RandomNumberGenerator.new()
	dice.seed=root_
	meshes=range(8).map(func(k):return handful(k,dice))

func middle(c):return (Vector2(c)+Vector2(.5,.5))*SQUARE

func _process(_dt):
	if build==null or not is_instance_valid(build.arena) or build.arena.is_queued_for_deletion():return
	var eye=get_viewport().get_camera_3d()
	var till=Time.get_ticks_usec()+SPARE
	if row==null and left:
		# The camera stands to the south of what it looks at.
		var me=Vector2.ZERO
		if eye:
			var way=-eye.global_basis.z
			var p=eye.global_position
			if way.y<-.05:p+=way*(p.y/-way.y)
			me=Vector2(p.x,p.z)
		left.sort_custom(func(a,b):return middle(a).distance_squared_to(me)>middle(b).distance_squared_to(me))
		row=begin(left.pop_back())
		row.append(middle(row[0]).distance_to(me)<NEAR)
	if row==null:
		build.arena.set_meta("sown",count)
		build=null
		set_process(false)
		return
	if row[4]:till+=HASTE-SPARE
	while row[2]>0:
		scatter()
		if row[2]%12==0 and Time.get_ticks_usec()>till:return
	show_(row)
	row=null

func begin(c):
	var dice=RandomNumberGenerator.new()
	dice.seed=hash([root_,c])
	return [c,dice,int(SQUARE*SQUARE*.30),{}]

func scatter():
	row[2]-=1
	var area=build.area
	var dice=row[1]
	var p=(Vector2(row[0])+Vector2(dice.randf(),dice.randf()))*SQUARE
	if not area.drawing.has_point(area.back(p)) or not area.inside(p):return
	var dense=drift.get_noise_2d(p.x,p.y)
	var roll=dice.randf()
	var kind=-1
	var lift=0.
	if area.laid(p):
		# Traffic keeps a road clean, wind leaves things in drifts.
		if dense<.12 or roll>.34:return
		kind=[LEAVES,LEAVES,CRUMBS,PAPER][dice.randi()%4]
		lift=.02
	else:
		if not build.open(p,[.05,.05],0.,0.):return
		var soil=floor_at(area,p,sheet) in [0,5]
		if not build.open(p,[.3,.3],0.,.25):
			# In the lee of a wall or a wreck.
			if roll<.62:kind=(WEED if dense>-.1 else SEDGE) if soil or roll<.22 else (LEAVES if roll<.42 else CRUMBS)
		elif soil:
			if dense>.16:kind=HERB if roll<.42 else WEED if roll<.70 else -1
			elif dense<-.2:kind=PEBBLES if roll<.30 else TWIGS if roll<.40 else SEDGE if roll<.58 else -1
			elif roll<.24:kind=[LEAVES,HERB,PEBBLES,SEDGE,TWIGS][dice.randi()%5]
		elif roll<.30+dense*.4:kind=[CRUMBS,LEAVES,PAPER,CRUMBS,PEBBLES][dice.randi()%5]
	if kind<0 or build.wet(p):return
	var h=area.height(p)
	if h<0.:return
	if not row[3].has(kind):row[3][kind]=[]
	row[3][kind].append(Transform3D(Basis(Vector3.UP,dice.randf()*TAU).scaled(Vector3.ONE*dice.randf_range(.75,1.2)),Vector3(p.x,h+lift,p.y)))

func show_(done):
	for kind in done[3]:
		var many=MultiMesh.new()
		many.transform_format=MultiMesh.TRANSFORM_3D
		many.mesh=meshes[kind]
		many.instance_count=done[3][kind].size()
		count+=many.instance_count
		for k in many.instance_count:many.set_instance_transform(k,done[3][kind][k])
		var node=MultiMeshInstance3D.new()
		node.multimesh=many
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		build.arena.add_child(node)
