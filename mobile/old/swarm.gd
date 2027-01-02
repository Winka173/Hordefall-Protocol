extends RefCounted
# The Swarm Drone: one place in the squad, four small bodies. A quarter of the
# health is one body, and each body picks its own victim.
const Geo=preload("res://old/geometry.gd")
const CELLS=4
const BITE=5
static var shape

static func build(parent):
	if shape==null:
		var g=Geo.new()
		g.solid(Vector3.ZERO,Vector3(.36,.17,.44),"65b2b4",.7)
		g.box(Vector3(0,.01,.22),Vector3(.13,.06,.05),"affeec")
		g.rod(Vector3(0,-.05,.1),Vector3(0,-.07,.41),.035,"25272b")
		for x in [-1,1]:
			g.rod(Vector3.ZERO,Vector3(.3*x,.07,-.03),.032,"474443")
			g.solid(Vector3(.3*x,.1,-.03),Vector3(.34,.026,.34),"292935",1.,Vector3.ZERO,8)
		shape=g.mesh()
	var root=Node3D.new()
	parent.add_child(root)
	for i in CELLS:
		var cell=MeshInstance3D.new()
		cell.mesh=shape
		root.add_child(cell)
	pose(root,CELLS,0.)
	return root

static func alive(u):
	return clampi(ceili(CELLS*float(u.hp)/u.maxhp),0,CELLS)

static func pose(root,count,time):
	for i in root.get_child_count():
		var cell=root.get_child(i)
		cell.visible=i<count
		var a=time*1.7+TAU*i/CELLS
		cell.position=Vector3(cos(a)*.62,.94+.13*sin(time*3.1+i*1.9),sin(a)*.62)
		cell.rotation.z=.2*sin(a*2.)

# Every body fires. At most two share a victim, so a crowd is where it shines.
static func fire(g,u,foe,scale):
	var p=g.flat(u.node)
	var count=alive(u)
	var near=[foe]
	for z in g.enemies:
		if near.size()>=count:break
		var q=g.flat(z)
		var d=p.distance_to(q)
		if z==foe or z.health<=0 or not z.visible or d>6. or g.shot_limit(p,p.direction_to(q),d)<d-.04:continue
		near.append(z)
	for i in mini(count,near.size()*2):
		var z=near[i%near.size()]
		if z.health<=0:continue
		var from=u.node.get_child(i).global_position
		g.beam(from,z.position+Vector3.UP,.018,"65b2b4",.06)
		g.damage(z,roundi(BITE*scale),p.direction_to(g.flat(z)),false,false,"DRONE")
