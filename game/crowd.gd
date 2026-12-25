extends Node
# A body is nine parts or more, each two draw calls, and most of a crowd shares
# its legs, arms and heads. Parts with the same mesh are drawn here in one go.
# The parts themselves stay where they are and keep moving, only unseen: every
# rule, pose and cut works on them as before. Runs after everything else, once
# the bodies stand where this frame shows them.
const FAR=44.      # beyond this the camera drops them by itself
const FEW=2        # a mesh seen once stays with its own node
const AGAIN=.35    # how often a body is searched for new parts
static var live
var g
var rows={}        # body id to [body, parts, time of the next search, stamp]
var heaps={}       # mesh and shadow setting to [node, multimesh, places, last use]
var stamp=0
# Where bodies are drawn. Kept small, since the sun fits its shadow to it.
var box=AABB()
var clock=0.

func setup(game):
	g=game
	live=self
	process_priority=100
	name="Crowd"

func _exit_tree():
	if live==self:live=null

# Before a body is cut, copied or put away: it draws itself again.
static func out(z):
	if live and is_instance_valid(live):live.single(live.rows.get(z.get_instance_id()))

func single(row):
	if row==null:return
	for n in row[1]:
		if is_instance_valid(n) and n.layers==0:n.layers=1

func parts(z):
	var list=[]
	for n in z.find_children("*","MeshInstance3D",true,false):
		if n.mesh and n.layers<2 and n.skin==null and n.global_basis.determinant()>0.:list.append(n)
	return list

func _process(dt):
	clock+=dt
	stamp+=1
	var groups={}
	if not is_instance_valid(g.player):return
	var eye=g.flat(g.player)
	if absf(box.get_center().x-eye.x)>8. or absf(box.get_center().z-eye.y)>8. or not box.has_volume():
		box=AABB(Vector3(eye.x-FAR-10.,-8.,eye.y-FAR-10.),Vector3(FAR*2.+20.,26.,FAR*2.+20.))
		for key in heaps:heaps[key][1].custom_aabb=box
	for list in [g.enemies,g.fallen]:
		for z in list:
			if not is_instance_valid(z):continue
			var id=z.get_instance_id()
			var row=rows.get(id)
			if row==null:
				row=[z,[],0.,0]
				rows[id]=row
			row[3]=stamp
			if g.flat(z).distance_squared_to(eye)>FAR*FAR or not z.visible:
				single(row)
				row[2]=0.
				continue
			if clock>=row[2]:
				# What left the body since must not stay unseen.
				var now=parts(z)
				for n in row[1]:
					if is_instance_valid(n) and n.layers==0 and not n in now:n.layers=1
				row[1]=now
				row[2]=clock+AGAIN
			for n in row[1]:
				if not is_instance_valid(n):continue
				if n.material_overlay or n.material_override or n.transparency>0. or not n.is_visible_in_tree():
					if n.layers==0:n.layers=1
					continue
				var key=n.mesh.get_instance_id()*4+n.cast_shadow
				if groups.has(key):groups[key].append(n)
				else:groups[key]=[n]
	for id in rows.keys():
		if rows[id][3]==stamp:continue
		single(rows[id])
		rows.erase(id)
	for key in groups:
		var list=groups[key]
		if list.size()<FEW:
			if list[0].layers==0:list[0].layers=1
			continue
		var heap=heaps.get(key)
		if heap==null:
			heap=fresh(list[0])
			heaps[key]=heap
		var many=heap[1]
		if list.size()>heap[2]:
			heap[2]=maxi(list.size(),heap[2]*2)
			many.instance_count=heap[2]
		for i in list.size():
			many.set_instance_transform(i,list[i].global_transform)
			if list[i].layers:list[i].layers=0
		if many.visible_instance_count!=list.size():many.visible_instance_count=list.size()
		heap[3]=stamp
		if not heap[0].visible:heap[0].visible=true
	for key in heaps.keys():
		var heap=heaps[key]
		if heap[3]==stamp:continue
		heap[0].visible=false
		if stamp-heap[3]>1800:
			heap[0].queue_free()
			heaps.erase(key)

func fresh(one):
	var many=MultiMesh.new()
	many.transform_format=MultiMesh.TRANSFORM_3D
	many.mesh=one.mesh
	many.custom_aabb=box
	many.instance_count=8
	var node=MultiMeshInstance3D.new()
	node.multimesh=many
	node.cast_shadow=one.cast_shadow
	add_child(node)
	return [node,many,8,stamp]
