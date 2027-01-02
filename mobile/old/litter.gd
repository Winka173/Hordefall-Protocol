extends RefCounted
# Spent brass, shells, magazines and discarded guns. Flying pieces are
# simulated, settled ones stay on the ground until the area is left.
const Geo=preload("res://old/geometry.gd")
const Arsenal=preload("res://old/arsenal.gd")
enum { BRASS, SHELL, ROUND40 }
const CAP=[560,180,60]
const MAGS=36
static var shapes={}
var level
var groups={}
var flying=[]
var guns=[]
var rng=RandomNumberGenerator.new()
var ring=0.
var low=false
var landed=0

func setup(game):
	level=game.level
	rng.seed=5521

static func shape(kind):
	if shapes.has(kind):return shapes[kind]
	var g=Geo.new()
	match kind:
		BRASS:
			g.rod(Vector3(0,-.5,0),Vector3(0,.5,0),.5,"dca547",.9,7)
			g.rod(Vector3(0,.5,0),Vector3(0,.51,0),.36,"3b2d1c",1.,7)
			g.rod(Vector3(0,-.5,0),Vector3(0,-.42,0),.56,"b58232",1.,7)
		SHELL:
			g.rod(Vector3(0,-.5,0),Vector3(0,.5,0),.5,"c63a2a",1.,8)
			g.rod(Vector3(0,-.52,0),Vector3(0,-.2,0),.54,"d3a24a",1.,8)
			g.rod(Vector3(0,.5,0),Vector3(0,.51,0),.4,"47201b",1.,8)
		ROUND40:
			g.rod(Vector3(0,-.5,0),Vector3(0,.5,0),.5,"8a9554",1.,9)
			g.rod(Vector3(0,-.52,0),Vector3(0,-.34,0),.55,"c39844",1.,9)
			g.rod(Vector3(0,.5,0),Vector3(0,.51,0),.42,"2a2d22",1.,9)
	shapes[kind]=g.mesh(Geo.Paint.RIFLE)
	return shapes[kind]

func group(key):
	if groups.has(key):return groups[key]
	var node=MultiMeshInstance3D.new()
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(node)
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=shape(key) if key is int else Arsenal.build(int(key.substr(3))).mesh.mag
	mm.instance_count=MAGS if key is String else (CAP[key]/(3 if low else 1))
	mm.visible_instance_count=0
	node.multimesh=mm
	groups[key]={"mm":mm,"next":0}
	return groups[key]

func throw(key,p,vel,basis,size,lie,pitch,db):
	var set=group(key)
	var mm=set.mm
	var slot=set.next%mm.instance_count
	set.next+=1
	mm.visible_instance_count=mini(set.next,mm.instance_count)
	# A full ring reuses the oldest slot, so forget a piece still flying in it.
	for f in flying:
		if f.mm==mm and f.slot==slot:
			flying.erase(f)
			break
	flying.append({"mm":mm,"slot":slot,"p":p,"v":vel,"b":basis,"size":size,"lie":lie,"spin":Vector3(rng.randf_range(-1,1),rng.randf_range(-.4,.4),rng.randf_range(-1,1)).normalized(),"rate":rng.randf_range(9,19),"hops":0,"pitch":pitch,"db":db,"node":null})
	mm.set_instance_transform(slot,Transform3D(basis*Basis.from_scale(size),p))

# kind, radius and length in metres.
func casing(kind,p,vel,r,length):
	throw(kind,p,vel,Basis(Vector3.UP,rng.randf()*TAU)*Basis(Vector3.RIGHT,PI*.5),Vector3(r*2.,length,r*2.),r,{BRASS:1.5,SHELL:.92,ROUND40:.62}[kind]*rng.randf_range(.92,1.1)*(.8 if length>.12 else 1.),-27.)

func magazine(index,t,vel):
	var box=Arsenal.build(index).mesh.mag.get_aabb()
	throw("mag"+str(index),t.origin,vel,t.basis.orthonormalized(),Vector3.ONE*t.basis.get_scale().x,box.size.x*.5,.66,-21.)
	flying[-1]["center"]=box.get_center()

# The real model lying on its side on a crate top at height y.
static func lay(crate,index,y,turn=.12):
	var node=MeshInstance3D.new()
	node.mesh=Arsenal.whole(index)
	var box=node.mesh.get_aabb()
	node.basis=Basis(Vector3.UP,PI*.5+turn)*Basis(Vector3.BACK,PI*.5)
	node.position=Vector3(0,y+box.size.x*.5,0)-node.basis*box.get_center()
	crate.add_child(node)
	return node

# A whole gun that nobody holds any more.
func gun(index,p,vel,yaw):
	var node=MeshInstance3D.new()
	node.mesh=Arsenal.whole(index)
	level.add_child(node)
	guns.append(node)
	if guns.size()>14:guns.pop_front().queue_free()
	var box=node.mesh.get_aabb()
	node.position=p
	flying.append({"mm":null,"slot":-1,"p":p,"v":vel,"b":Basis(Vector3.UP,yaw),"size":Vector3.ONE,"lie":box.size.x*.42,"spin":Vector3(.1,.8,.5).normalized(),"rate":5.,"hops":0,"pitch":.5,"db":-19.,"node":node,"center":box.get_center()})
	return node

func tick(game,dt):
	ring=maxf(0.,ring-dt)
	low=game.reduced
	for i in range(flying.size()-1,-1,-1):
		var f=flying[i]
		f.v.y-=15.*dt
		f.p+=f.v*dt
		f.b=Basis(f.spin,f.rate*dt)*f.b
		var floor_y=.03+game.arena.terrain.height(Vector2(f.p.x,f.p.z))
		if f.p.y<floor_y+f.lie and f.v.y<0.:
			f.p.y=floor_y+f.lie
			if ring<=0. and f.hops<2 and not (low and f.hops>0):
				landed+=1
				ring=.045
				game.sound.warning("casing" if f.pitch>1.2 else "metal",Vector2(f.p.x,f.p.z)-game.flat(game.player),f.db-f.hops*6.,f.pitch*(.68 if f.pitch>1.2 else 1.))
			f.hops+=1
			f.v*=Vector3(.52,-.34,.52)
			f.rate*=.55
			if f.hops>2 or f.v.length()<.5:
				# Rest on a flank with whatever heading the last bounce left.
				var yaw=atan2(f.b.y.x,f.b.y.z)
				if f.has("center"):
					f.b=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,PI*.5*(1. if f.b.x.y>0. else -1.))
					f.p-=f.b*f.center*f.size.x*Vector3(1,1,1)-Vector3(0,0,0)
					f.p.y=floor_y+f.lie-(f.b*f.center).y*f.size.x
				else:f.b=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,PI*.5)
				place(f)
				flying.remove_at(i)
				continue
		place(f)

func place(f):
	if f.node:f.node.transform=Transform3D(f.b,f.p)
	else:f.mm.set_instance_transform(f.slot,Transform3D(f.b*Basis.from_scale(f.size),f.p))
