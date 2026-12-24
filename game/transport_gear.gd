extends MultiMeshInstance3D
# Wheels or track links of a machine in one draw. They turn by the distance the
# machine has really covered, so any scene that moves it gets rolling wheels.
var radius=.5
var spots=[]
# Closed path of a track as points [z, y], with the length of each side.
var loop=[]
var sides=[]
var total=0.
var roll=0.
var last

static func wheels(parent,mesh,mat,places,r,width=1.):
	var node=new()
	node.radius=r
	node.spots=places
	node.start(parent,mesh,mat,places.size())
	node.set_meta("width",width)
	node.turn(0.)
	return node

static func track(parent,mesh,mat,points,xs,pitch=.24):
	var node=new()
	node.loop=points
	for i in points.size():
		node.sides.append(points[i].distance_to(points[(i+1)%points.size()]))
		node.total+=node.sides[-1]
	var count=int(node.total/pitch)
	for x in xs:
		for i in count:node.spots.append([x,node.total*i/count])
	node.start(parent,mesh,mat,node.spots.size())
	node.turn(0.)
	return node

func start(parent,mesh,mat,count):
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.mesh=mesh
	multimesh.instance_count=count
	material_override=mat
	custom_aabb=AABB(Vector3(-2,-.2,-4),Vector3(4,1.8,8))
	parent.add_child(self)

func _process(_dt):
	var now=global_position
	var step=0. if last==null else (now-last).dot(global_basis.z)/maxf(.001,global_basis.z.length_squared())
	last=now
	# A jump is a new scene, not a journey.
	if absf(step)>.0004 and absf(step)<2.5:turn(step)

func turn(step):
	roll+=step
	if loop:
		for i in spots.size():
			var s=fposmod(spots[i][1]+roll,total)
			var k=0
			while k<sides.size()-1 and s>sides[k]:
				s-=sides[k]
				k+=1
			var a=loop[k]
			var b=loop[(k+1)%loop.size()]
			var q=a.lerp(b,s/sides[k])
			multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.RIGHT,-(b-a).angle()),Vector3(spots[i][0],q.y,q.x)))
		return
	var spin=Basis(Vector3.RIGHT,fposmod(roll/radius,TAU))
	for i in spots.size():
		var p=spots[i]
		# The hub faces outwards on both sides.
		var b=spin*Basis(Vector3.UP,PI if p.x<0. else 0.)
		multimesh.set_instance_transform(i,Transform3D(b,p))
