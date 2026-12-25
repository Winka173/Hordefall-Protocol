extends RefCounted
# Trees that a blast tears out. They stand in the shared batches of the map, so
# nothing is rebuilt: art/surface.gdshader turns the vertices around one root
# over to the ground. This file decides which tree falls, which way, and whom it
# hits. A fallen tree stays where it lies and is kept in the save.
const Paint=preload("res://art/materials.gd")
const MOST=40        # as many as the shader has room for, see surface.gdshader
const FEW=16         # on the cheap setting
const FLAT=1.5       # radians, almost lying
var standing=[]      # [root, height, reach, wall or null, ground, kind]
var down=[]          # [index in standing, way, seconds, burnt, landed]
var busy=true        # the first tick clears what the last map left in the shader

# Called while the map is built. The list has the same order for the same seed.
func grow(root,height,wall=null,ground=0.,kind=-1):
	if kind>=0:standing.append([root,height,height*.36+.5,wall,ground,kind])

func pressure(g,p,r,amount):
	if amount<50:return
	var reach=maxf(1.2,r*.72)
	for i in standing.size():
		if down.size()>=(FEW if g.reduced else MOST):return
		var tree=standing[i]
		if absf(tree[0].x-p.x)>reach or tree[0].distance_to(p)>reach or fallen(i):continue
		var way=p.direction_to(tree[0]) if tree[0].distance_to(p)>.15 else Vector2.from_angle(tree[0].x*7.)
		# The shock needs a moment to get there.
		down.append([i,way.angle(),-.04-tree[0].distance_to(p)/34.,clampf(1.25-tree[0].distance_to(p)/reach,.2,1.),false])
		if tree[3]:
			g.arena.walls.erase(tree[3])
			g.arena.wreckage.dirty=true
		busy=true
	if busy:show()

func fallen(i):return down.any(func(d):return d[0]==i)

# Slow to start, fast at the end, then it bounces once in its own branches.
static func turn(t,height):
	var whole=.62+.07*height
	if t<=0.:return 0.
	if t<whole:return FLAT*pow(t/whole,2.6)
	var u=(t-whole)/.42
	return FLAT if u>=1. else FLAT-.17*sin(u*PI)*(1.-u*.4)

func tick(g,dt):
	if not busy:return
	busy=false
	for d in down:
		if d[2]>3.:continue
		busy=true
		var tree=standing[d[0]]
		var before=d[2]
		d[2]+=dt
		if before<=0. and d[2]>0.:
			g.sound.warning("far_branch",tree[0]-g.flat(g.player),-7.,randf_range(.8,1.1))
			for k in 5:g.particle(g.surface(tree[0],.15),g.world(Vector2.from_angle(d[1]+PI+randf_range(-.9,.9))*randf_range(.6,2.6),randf_range(1.4,3.6)),randf_range(.05,.11),"5a4531",.9,true)
		if not d[4] and d[2]>=.62+.07*tree[1]:
			d[4]=true
			crash(g,tree,Vector2.from_angle(d[1]),d[3])
	show()

func crash(g,tree,way,burnt):
	var tip=tree[0]+way*tree[1]*.86
	g.sound.warning("fall_wood",tree[0].lerp(tip,.6)-g.flat(g.player),-2.,.62)
	g.sound.warning("debris",tip-g.flat(g.player),-9.,.8)
	for k in 5:
		var q=tree[0].lerp(tip,.25+.19*k)
		g.pyro.emit(g.Pyro.DUST,g.surface(q,.25),Vector3(way.y*(k%2*2-1)*.8,.5,-way.x*(k%2*2-1)*.8),.8+.1*tree[1],.9,.04,.5)
		for j in 3:g.particle(g.surface(q,.4),g.world(Vector2.from_angle(randf()*TAU)*randf_range(.5,2.4),randf_range(.8,3.)),randf_range(.04,.09),["4a5530","6b6a35","3a2f22"][j],1.1,true)
	if burnt>.7:
		for k in 2:g.pyro.smoke(g.surface(tree[0].lerp(tip,.4+.3*k),.6),.6)
	if g.shake_setting>0 and g.flat(g.player).distance_to(tip)<12.:g.camera.size=minf(g.camera.size+.25,g.framing()+1.)
	# Whoever stands under it. Never the hero or the squad: they cannot see it coming.
	for z in g.enemies.duplicate():
		if z.health<=0:continue
		var p=g.flat(z)
		var on=Geometry2D.get_closest_point_to_segment(p,tree[0],tip)
		if on.distance_to(p)<.75+.05*tree[1]:g.damage(z,45+14*tree[1],way,false,false,"TREE")

# Tell the shader. Only trees near the middle of the action matter to a vertex,
# so one circle around all of them lets most of the map skip the list.
func show():
	var mat=Paint.surface(Paint.OUTDOOR)
	if not mat is ShaderMaterial:return
	var a=PackedVector4Array()
	var b=PackedVector4Array()
	a.resize(MOST)
	b.resize(MOST)
	var box=Rect2()
	for i in down.size():
		var d=down[i]
		var tree=standing[d[0]]
		a[i]=Vector4(tree[0].x,tree[0].y,d[1],turn(d[2],tree[1]))
		b[i]=Vector4(tree[2],tree[1],tree[5]+.98*d[3]*smoothstep(0.,.8,d[2]),tree[4])
		var own=Rect2(tree[0]-Vector2.ONE*tree[2],Vector2.ONE*tree[2]*2.)
		box=own if i==0 else box.merge(own)
	mat.set_shader_parameter("felled",a)
	mat.set_shader_parameter("felled_more",b)
	mat.set_shader_parameter("felled_count",down.size())
	mat.set_shader_parameter("felled_box",Vector4(box.position.x,box.position.y,box.end.x,box.end.y))

func export_state():return down.map(func(d):return [standing[d[0]][0],d[1],d[3]])

func restore(g,rows):
	for row in rows:
		for i in standing.size():
			if standing[i][0].distance_squared_to(row[0])<.01 and not fallen(i) and down.size()<MOST:
				down.append([i,row[1],9.,row[2],true])
				if standing[i][3]:
					g.arena.walls.erase(standing[i][3])
					g.arena.wreckage.dirty=true
				break
	show()
