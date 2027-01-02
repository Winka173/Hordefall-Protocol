extends "res://old/flesh.gd"
# One smooth skin over the joints of a four-legged beast: the stray (kind 8) and
# five of beast_rig.gd. The joints stay in charge, so leaps, blows, falls and
# lost legs work as before. Walks and runs come from recordings of real animals
# (bodies/strides.gd), fitted to the legs of each body. See tools/bodies/beast.py.
const Strides=preload("res://old/bodies/strides.gd")
enum {CHEST=1,RUMP,THROAT,SKULLB,JAW,TAIL0,TAIL1,TAIL2,UP0,LOW0,PAW0,UP1,LOW1,PAW1,LEG0,SHIN0,HEEL0,TOE0,LEG1,SHIN1,HEEL1,TOE1}
const HOCK=.45
const FRAMES_=16
# Columns of a stride: pitch, flex, chest, hips, head, tail, then seven for each side.
const SIDE=6
const WIDTH=20
const BEASTS={90:"beast90",91:"beast91",93:"beast93",94:"beast94",98:"beast98"}
static var shapes={}                # body to its skin, bones and pieces
static var tasks={}

var dog=false
var seat:Array[Transform3D]=[]      # bones at rest
var hip0:=Vector3.ZERO
var hip1:=Vector3.ZERO
var phase:=0.
var fast:=0.
var pace:=0.                        # how much of the pose the recording owns
var heel=[-HOCK,-HOCK]
var flat_=[0.,0.,0.,0.]             # paws and toes against the ground
var knee=[-.6,-.6,.8,.8]            # only the stray: its legs are single joints
var bend:=0.
var wag:=0.
var free:=0.
var gone={}
var now_=PackedFloat32Array()

static func cover(z,name_):
	if not on or z.flesh:return
	var f=new()
	f.body=name_
	f.name="Flesh"
	f.dog=name_=="beast8"
	z.add_child(f)
	f.start(z)

func start(actor):
	a=actor
	a.flesh=self
	process_priority=90
	var scene=model(body).instantiate()
	add_child(scene)
	bones=scene.find_children("*","Skeleton3D",true,false)[0]
	skin=scene.find_children("*","MeshInstance3D",true,false)[0]
	skin.extra_cull_margin=.6
	paint=ShaderMaterial.new()
	paint.shader=SHADER
	paint.set_shader_parameter("gain",2.3)
	skin.material_override=paint
	for i in bones.get_bone_count():seat.append(bones.get_bone_global_rest(i))
	now_.resize(WIDTH)
	phase=a.quirk
	if dog:
		a.torso.position=seat[CHEST].origin
		a.head.position=seat[SKULLB].origin-seat[CHEST].origin
		for i in 4:a.arms[i].position=seat[[UP1,UP0,LEG1,LEG0][i]].origin-seat[CHEST].origin
	else:
		hip0=a.thighs[0].position
		hip1=a.thighs[1].position
		a.limbs[2].position=Vector3.ZERO
		a.limbs[3].position=seat[TAIL0].origin-seat[CHEST].origin
	for n in joints():n.mesh=null
	hide_joints()
	ready_piece(body)
	finish()

func joints():return [a.torso,a.head]+a.arms+a.limbs+a.thighs+a.calves

func mark():pass
func follow():pass
func sink(_g,_body,_e,_dt):return false

# After the pose of beast_rig.gd or actor.gallop: the recorded stride goes over it.
func tick(dt,speed):
	if rigid:return
	var v:float=speed/a.scale.x
	var row=Strides.ROW[body]
	var own:=0.
	if dog:own=clampf(1.-absf(a.blow-.3)*2.6,0.,1.) if a.blow>=0. else 0.
	else:own=maxf(a.move_draw*(.35 if a.move in ["gore","charge","gallop"] else 1.),a.move_go*float(a.move not in ["gore","charge","gallop"]))
	free=own
	pace=lerpf(pace,clampf(v*1.5,0.,1.)*(1.-own),1.-exp(-dt*11.))
	fast=move_toward(fast,float(v>(1.9 if fast<.5 else 1.5)),dt*4.)
	var run_=fast>.5
	var way:float=row[int(run_)][0]*(1. if run_ else 1.05)
	# Below its full speed an animal takes shorter strides, not slower ones.
	var amp:=clampf(v/(way*(1.75 if run_ else .8)),.5,1.)
	phase=fposmod(phase+dt*v/(way*amp),1.)
	bend=0.
	wag=.12*sin(a.clock*.7+a.quirk*9.)
	knee=[-.6,-.6,.8,.8]
	heel=[-HOCK,-HOCK]
	flat_=[0.,0.,0.,0.]
	if not dog:
		a.thighs[0].position=hip0
		a.thighs[1].position=hip1
	if pace<.01:return
	read_(row[0][1],1.-fast,amp,true)
	read_(row[1][1],fast,amp,false)
	var s:PackedFloat32Array=now_
	var w:=pace
	bend=s[1]*w
	wag+=s[5]*w
	var p:float=a.torso.rotation.x+s[0]*w
	a.torso.rotation.x=p
	var hz:float=seat[LEG0].origin.z
	var mid:float=-hz/(seat[UP0].origin.z-hz)
	a.torso.position.y+=lerpf(s[3],s[2],mid)*w
	a.head.rotation.x+=(s[4]-s[0]*.7)*w
	for i:int in 2:
		var c:=SIDE+i*7
		var up:=s[c]
		var thigh:=s[c+3]
		var shin:=s[c+4]-HOCK
		if dog:
			var f:Node3D=a.arms[1-i]
			var h:Node3D=a.arms[3-i]
			f.rotation.x=lerpf(f.rotation.x,up-.3-p,w)
			h.rotation.x=lerpf(h.rotation.x,thigh+.45-p,w)
			knee[i]=lerpf(-.6,s[c+1]-up,w)
			knee[2+i]=lerpf(.8,shin-thigh,w)
		else:
			a.arms[i].rotation.x=lerpf(a.arms[i].rotation.x,up-p,w)
			a.limbs[i].rotation.x=lerpf(a.limbs[i].rotation.x,s[c+1]-up,w)
			a.thighs[i].position.y+=s[3]*w
			a.thighs[i].rotation.x=lerpf(a.thighs[i].rotation.x,thigh,w)
			a.calves[i].rotation.x=lerpf(a.calves[i].rotation.x,shin-thigh,w)
		heel[i]=lerpf(-HOCK,s[c+5]-shin,w)
		flat_[i]=s[c+2]*w
		flat_[2+i]=s[c+6]*w

# One frame of a stride, drawn in towards its middle by amp.
static var middles={}
func read_(table:PackedFloat32Array,k:float,amp:float,clear:bool)->void:
	if clear:now_.fill(0.)
	if k<=0.:return
	var key=body+str(clear)
	if not middles.has(key):
		var m=PackedFloat32Array()
		m.resize(WIDTH)
		for i in table.size():m[i%WIDTH]+=table[i]/FRAMES_
		middles[key]=m
	var mean:PackedFloat32Array=middles[key]
	var at:=phase*FRAMES_
	var f:=int(at)%FRAMES_
	var t:=at-floorf(at)
	var i0:=f*WIDTH
	var i1:=((f+1)%FRAMES_)*WIDTH
	for i:int in WIDTH:
		var x:=table[i0+i]+(table[i1+i]-table[i0+i])*t
		now_[i]+=(mean[i]+(x-mean[i])*amp)*k

func _process(_dt):
	if a==null or not is_instance_valid(a) or rigid:return
	colour()
	finish()
	if a.feel.has("end") and a.feel.end.has("still"):set_process(false)

func put_(b:int,t:Transform3D)->void:
	if gone.has(b):return
	t.basis=t.basis.orthonormalized()
	bones.set_bone_pose(b,t)

func out_(b:int,t:Transform3D,length:float)->Vector3:return t*Vector3(0.,-length,0.)

func finish():
	var P:Transform3D=a.pivot.transform
	var T:Transform3D=P*a.torso.transform
	var chest:=seat[CHEST].origin
	put_(CHEST,T*Transform3D(Basis(Vector3.RIGHT,bend),Vector3.ZERO))
	var rump:=T*Transform3D(Basis(Vector3.RIGHT,-bend),seat[RUMP].origin-chest)
	put_(RUMP,rump)
	var H:Transform3D=T*a.head.transform
	var nod:=seat[SKULLB].basis
	put_(THROAT,Transform3D(T.basis.orthonormalized().slerp((H.basis*nod.inverse()).orthonormalized(),.5),T*(seat[THROAT].origin-chest)))
	put_(SKULLB,H)
	var open:=.05+.05*sin(a.breath*1.3)
	if dog:open+=.75*free
	put_(JAW,H*Transform3D(Basis(Vector3.RIGHT,open),Vector3.ZERO) if dog else H*Transform3D(Basis(Vector3.RIGHT,a.limbs[2].rotation.x-.1),Vector3.ZERO))
	var tail:=rump*Transform3D(Basis.from_euler(Vector3(-.2+wag,.3*sin(a.clock*1.1),0.) if dog else a.limbs[3].rotation+Vector3(wag,0.,0.)),seat[TAIL0].origin-seat[RUMP].origin)
	put_(TAIL0,tail)
	for i:int in 2:
		tail=tail*Transform3D(Basis.from_euler(Vector3(.14+wag*.8,.22*sin(a.clock*1.1-i-1.),0.)),seat[TAIL1].origin-seat[TAIL0].origin)
		put_(TAIL1+i,tail)
	var ground:=P.basis.orthonormalized()
	var fore:=seat[UP0].origin.distance_to(seat[LOW0].origin)
	var wrist:=seat[LOW0].origin.distance_to(seat[PAW0].origin)
	var shin:=seat[SHIN0].origin.distance_to(seat[HEEL0].origin)
	var ankle:=seat[HEEL0].origin.distance_to(seat[TOE0].origin)
	for i:int in 2:
		var up:Transform3D
		var low:Transform3D
		var leg:Transform3D
		var calf:Transform3D
		if dog:
			up=T*a.arms[1-i].transform*Transform3D(Basis(Vector3.RIGHT,.3),Vector3.ZERO)
			low=up*Transform3D(Basis(Vector3.RIGHT,knee[i]),Vector3(0.,-fore,0.))
			leg=T*a.arms[3-i].transform*Transform3D(Basis(Vector3.RIGHT,-.45),Vector3.ZERO)
			calf=leg*Transform3D(Basis(Vector3.RIGHT,knee[2+i]),Vector3(0.,-seat[LEG0].origin.distance_to(seat[SHIN0].origin),0.))
		else:
			up=T*a.arms[i].transform
			low=up*a.limbs[i].transform
			leg=P*a.thighs[i].transform
			calf=leg*a.calves[i].transform
		put_(UP0+i*3,up)
		put_(LOW0+i*3,low)
		var hand:=ground*Basis(Vector3.RIGHT,flat_[i])
		if free>0.:hand=hand.slerp((low.basis*Basis(Vector3.RIGHT,.3)).orthonormalized(),free)
		put_(PAW0+i*3,Transform3D(hand,low*Vector3(0.,-wrist,0.)))
		put_(LEG0+i*4,leg)
		var hock:=calf*Transform3D(Basis(Vector3.RIGHT,HOCK),Vector3.ZERO)
		put_(SHIN0+i*4,hock)
		var foot:=Transform3D(calf.basis*Basis(Vector3.RIGHT,heel[i]),hock*Vector3(0.,-shin,0.))
		put_(HEEL0+i*4,foot)
		put_(TOE0+i*4,Transform3D(ground*Basis(Vector3.RIGHT,flat_[2+i]),foot*Vector3(0.,-ankle,0.)))

# ---- coming apart

# Which bones make up a joint, and how its frame lies at rest.
static func groups(name_):
	if name_=="beast8":
		return {"torso":[[CHEST,RUMP,THROAT,TAIL0,TAIL1,TAIL2],CHEST,0.],"head":[[SKULLB,JAW],SKULLB,0.],"arm0":[[UP1,LOW1,PAW1],UP1,-.3],"arm1":[[UP0,LOW0,PAW0],UP0,-.3],"arm2":[[LEG1,SHIN1,HEEL1,TOE1],LEG1,.45],"arm3":[[LEG0,SHIN0,HEEL0,TOE0],LEG0,.45]}
	return {"torso":[[CHEST,RUMP,THROAT],CHEST,0.],"head":[[SKULLB],SKULLB,0.],"limb2":[[JAW],JAW,0.],"limb3":[[TAIL0,TAIL1,TAIL2],TAIL0,0.],"arm0":[[UP0],UP0,0.],"arm1":[[UP1],UP1,0.],"limb0":[[LOW0,PAW0],LOW0,0.],"limb1":[[LOW1,PAW1],LOW1,0.],"leg0":[[LEG0],LEG0,0.],"leg1":[[LEG1],LEG1,0.],"calf0":[[SHIN0,HEEL0,TOE0],SHIN0,-HOCK],"calf1":[[SHIN1,HEEL1,TOE1],SHIN1,-HOCK]}

static func ready_piece(name_):
	if shapes.has(name_) or tasks.has(name_):return
	var scene=model(name_).instantiate()
	var arrays=scene.find_children("*","MeshInstance3D",true,false)[0].mesh.surface_get_arrays(0)
	var frame_=scene.find_children("*","Skeleton3D",true,false)[0]
	var rest_=[]
	for i in frame_.get_bone_count():rest_.append(frame_.get_bone_global_rest(i))
	scene.free()
	var out={}
	tasks[name_]=[WorkerThreadPool.add_task(split_.bind(arrays,rest_,groups(name_),out)),out]

static func ready_all():
	ready_piece("beast8")
	for id in BEASTS:ready_piece(BEASTS[id])

static func shape(name_):
	if shapes.has(name_):return shapes[name_]
	ready_piece(name_)
	WorkerThreadPool.wait_for_task_completion(tasks[name_][0])
	if whole==null:
		whole=ShaderMaterial.new()
		whole.shader=SHADER
		whole.set_shader_parameter("ground",-9.)
	var made={}
	for part_ in tasks[name_][1]:
		var m=ArrayMesh.new()
		var data=tasks[name_][1][part_]
		if data[Mesh.ARRAY_VERTEX].size():
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
			m.surface_set_material(0,whole)
		made[part_]=m
		preload("res://old/actor.gd").models[name_+"~:"+part_]=m
	tasks.erase(name_)
	shapes[name_]=made
	return made

static func split_(arrays,rest_,sets,out)->void:
	var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var c:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var w:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
	var b=arrays[Mesh.ARRAY_BONES]
	var order_=arrays[Mesh.ARRAY_INDEX]
	var count:int=order_.size() if order_!=null else v.size()
	var per:int=w.size()/v.size()
	var tag={}
	var place=[]
	var names=sets.keys()
	for k in names.size():
		var row=sets[names[k]]
		for x in row[0]:tag[x]=k
		place.append((rest_[row[1]]*Transform3D(Basis(Vector3.RIGHT,row[2]),Vector3.ZERO)).affine_inverse())
	var vs=[]
	var ns=[]
	var cs=[]
	for k in names.size():
		vs.append(PackedVector3Array())
		ns.append(PackedVector3Array())
		cs.append(PackedColorArray())
	for t in range(0,count,3):
		var x:int=order_[t] if order_!=null else t
		var best:=0
		for j in range(1,per):
			if w[x*per+j]>w[x*per+best]:best=j
		var g:int=tag.get(b[x*per+best],0)
		for j in 3:
			x=order_[t+j] if order_!=null else t+j
			vs[g].push_back(place[g]*v[x])
			ns[g].push_back(place[g].basis*n[x])
			cs[g].push_back(c[x])
	for k in names.size():
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=vs[k]
		data[Mesh.ARRAY_NORMAL]=ns[k]
		data[Mesh.ARRAY_COLOR]=cs[k]
		out[names[k]]=data

func node_(key):
	var i=key.right(1).to_int()
	if key=="torso":return a.torso
	if key=="head":return a.head
	return {"arm":a.arms,"limb":a.limbs,"leg":a.thighs,"calf":a.calves}[key.rstrip("0123")][i]

func part():
	if parted:return
	parted=true
	var made=shape(body)
	for key in made:
		var n=node_(key)
		if not is_instance_valid(n):continue
		n.mesh=made[key]
		n.material_override=null
		n.set_meta("salvage",["body",body+"~:"+key])

func lose(what,i):
	var key={"paw":"limb%d"%i,"shin":"calf%d"%i,"jaw":"limb2","half":"head"}.get(what,what if what=="head" else what+str(i))
	var sets=groups(body)
	if not sets.has(key):return
	var list=sets[key][0].duplicate()
	if not dog:
		if what=="arm":list+=sets["limb%d"%i][0]
		if what=="leg":list+=sets["calf%d"%i][0]
		if key=="head":list+=sets.limb2[0]
	# What is left closes up at the joint above.
	finish()
	var at:=bones.get_bone_pose(list[0]).origin
	for b in list:
		gone[b]=true
		bones.set_bone_pose(b,Transform3D(Basis.from_scale(Vector3.ONE*.001),at))
	var node=node_(key)
	if node.visible:reveal(node)

func harden():
	if rigid:return
	part()
	rigid=true
	skin.visible=false
	set_process(false)
	for n in joints():
		if is_instance_valid(n):reveal(n)
