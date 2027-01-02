extends Node3D
# A grown body worn over the joints of actor.gd: one skin on 22 bones, moved by
# recorded gaits. The old joints stay where they were, unseen. Rules, blows,
# hits, falls and guns still work on them, and this file carries what they say
# over to the bones:
#   the infected  gait from a clip, blows and falls copied from the joints,
#                 hits laid on top of the gait
#   the hero      legs from a clip, chest from the joints so that the gun stays
#                 on the aim, both hands brought to the gun
# When a limb comes off, the joints get pieces cut from the skin itself and
# sever.gd goes on as ever. Bodies come from tools/bodies, see README there.
const Moves=preload("res://old/bodies/moves.gd")
const CLIPS=preload("res://old/bodies/moves.glb")
const SHADER=preload("res://old/art/flesh.gdshader")
const SIZE=1.06
const UNSEEN=1<<18
const NAMES=["root","pelvis","spine_01","spine_02","spine_03","neck_01","Head","clavicle_l","upperarm_l","lowerarm_l","hand_l","clavicle_r","upperarm_r","lowerarm_r","hand_r","thigh_l","calf_l","foot_l","ball_l","thigh_r","calf_r","foot_r","ball_r"]
enum {ROOT,PELVIS,SPINE1,SPINE2,SPINE3,NECK,HEAD,CLAV_L,ARM_L,FORE_L,HAND_L,CLAV_R,ARM_R,FORE_R,HAND_R,THIGH_L,CALF_L,FOOT_L,BALL_L,THIGH_R,CALF_R,FOOT_R,BALL_R}
# Joint i=0 is the anatomical right.
const ARM=[ARM_R,ARM_L]
const FORE=[FORE_R,FORE_L]
const HAND=[HAND_R,HAND_L]
const THIGH=[THIGH_R,THIGH_L]
const CALF=[CALF_R,CALF_L]
const FOOT=[FOOT_R,FOOT_L]
const PLAIN_GAITS=["Zombie","Stumble","DragLeftLeg","LimpLeft","BentForward","Unsteady","Drunk","Limp","DragRightLeg"]
const GAITS={"zed3":["Heavyset","Unsteady","Drunk","Zombie"],"zed22":["Heavyset","Unsteady"],"zed20":["Heavyset"],"zed5":["Heavyset","Drunk","Unsteady"],"zed4":["BentForward","Stumble","LimpLeft"],"zed14":["Mummy","BentForward","DragLeftLeg"],"zed8":["Mummy","Limp","Stumble"],"zed11":["Zombie","LimpLeft","Unsteady"],"zed16":["Stumble","BentForward","Zombie"],"zed21":["Zombie","Stumble","BentForward"]}
# How a body goes down, by the ending reactions_body.gd chose: clip, where in it
# the fall begins, and how fast it runs. Endings not named here use the joints.
const ENDS={0:[["D_Back",0.,1.55],["D_Back2",1.1,1.45]],1:[["D_Slow",1.75,1.4],["D_Gut",.15,1.7]],2:[["D_Spine",1.05,1.5],["D_Back2",1.1,1.45]],3:[["D_Gut",.15,1.6]],4:[["D_Front",0.,1.5]],6:[["D_Shock",.6,1.5]],8:[["D_Gut",.1,1.3]]}
# The owner approved the grown bodies on 26 Dec 2026. "-- --old" shows the old make.
static var on=not "--old" in OS.get_cmdline_user_args()
static var library:AnimationLibrary
static var cuts={}      # body and colours to its rigid pieces
static var stock={}     # body to the arrays of its skin
static var jobs={}      # pieces being cut on another thread
static var whole:ShaderMaterial
var a
var body=""
var pal=""                          # colours of an infected, "outfit.tone"
var build=Vector3.ONE               # how tall and wide it stands
var puppet=false                    # no skin: the joints wear the gait instead
var laden=false                     # growths and plates hang on the joints
var was=[]                          # the joints before a stance was laid on
var was_at=Vector3.ZERO
var bones:Skeleton3D
var player:AnimationPlayer
var skin:MeshInstance3D
var paint:ShaderMaterial
var parent:=PackedInt32Array()
var rest:Array[Transform3D]=[]      # whole body at rest, skeleton space
var turn:Array[Quaternion]=[]       # the same, turns only
var home:Array[Vector3]=[]          # each bone in its parent
var frame:Array[Quaternion]=[]      # turn of the parent at rest
var down:Array[Quaternion]=[]       # what brings a bone of the T pose to the old joints
var pos:Array[Vector3]=[]           # worked out here each frame
var rot:Array[Quaternion]=[]
var gait=""
var clip=""
var fresh=false
var base=[]                         # turns of the joints before hits are added
var stiff:=0.                        # how much of the pose the joints own
var ended:=0.
var rolling:=0.
var rigid=false
var beat=0.
var held=0.

# Bodies stay in memory once used: the second of a kind must cost nothing.
static var kept={}
static func model(name_):
	if not kept.has(name_):kept[name_]=load("res://old/bodies/%s.glb"%name_)
	return kept[name_]

static func wear(actor,name,pal_=""):
	var f=new()
	f.body=name
	f.pal=pal_
	f.name="Flesh"
	actor.add_child(f)
	f.start(actor)
	return f

# Bodies modelled part by part (the drowned, the fused, Alphas) keep every part.
# Only their walk comes from a recording, carried over to the joints.
static func guide(z):
	var boss=z.get_meta("boss",-1)
	if z.thighs.size()<2 or z.arms.size()<2 or z.breed==1 or z.breed>9 or boss>43:return
	var f=new()
	f.puppet=true
	f.body="zed20"
	f.name="Flesh"
	z.add_child(f)
	f.gait="BentForward" if boss in range(24,30) else "Heavyset"
	if z.breed>=0:f.gait=["Heavyset","","Heavyset","BentForward","Stumble","DragLeftLeg","Limp","Drunk","Zombie","Heavyset"][z.breed]
	f.start(z)

func start(actor):
	a=actor
	a.flesh=self
	process_priority=90
	var scene=model(body).instantiate()
	add_child(scene)
	bones=scene.find_children("*","Skeleton3D",true,false)[0]
	skin=scene.find_children("*","MeshInstance3D",true,false)[0]
	if puppet:skin.visible=false
	skin.extra_cull_margin=1.
	paint=ShaderMaterial.new()
	paint.shader=SHADER
	skin.material_override=paint
	# The hero is the lightest figure in the picture.
	if a.kind==0:paint.set_shader_parameter("gain",2.4)
	player=AnimationPlayer.new()
	scene.add_child(player)
	player.root_node=NodePath("..")
	player.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.add_animation_library("",clips())
	scale=Vector3.ONE*SIZE
	for i in NAMES.size():
		var b=bones.find_bone(NAMES[i])
		assert(b==i,"bones come in the order of NAMES")
		parent.append(bones.get_bone_parent(i))
		rest.append(bones.get_bone_global_rest(i))
		turn.append(rest[i].basis.get_rotation_quaternion())
		home.append(bones.get_bone_rest(i).origin)
		frame.append(turn[parent[i]] if parent[i]>=0 else Quaternion.IDENTITY)
		down.append(Quaternion.IDENTITY)
		pos.append(rest[i].origin)
		rot.append(turn[i])
	for i:int in 2:
		var q=Quaternion((rest[HAND[i]].origin-rest[ARM[i]].origin).normalized(),Vector3.DOWN)
		for b in [ARM[i],FORE[i],HAND[i]]:down[b]=q
	if puppet:return
	if a.kind:
		var list=GAITS.get(body,PLAIN_GAITS)
		gait=list[int(a.quirk*97.)%list.size()]
		a.torso.scale=Vector3.ONE
		a.head.scale=Vector3.ONE
		paint.set_shader_parameter("dye",tints(body,pal))
		paint.set_shader_parameter("gain",2.3)
		order(body,pal)
	hide_joints()
	tick(0.,0.)
	finish()

static func clips():
	if library:return library
	var scene=CLIPS.instantiate()
	library=scene.find_children("*","AnimationPlayer",true,false)[0].get_animation_library("")
	# The import takes "_Loop" off a name.
	for name in Moves.ROW:
		if not library.has_animation(name):library.rename_animation(name.trim_suffix("_Loop"),name)
	for name in library.get_animation_list():
		if name.right(2) in ["_f","_b","_l","_r","_i"] or name.ends_with("Loop"):library.get_animation(name).loop_mode=Animation.LOOP_LINEAR
	scene.free()
	return library

func joints():return [a.torso,a.head]+a.arms+a.fores+a.thighs+a.calves

# ---- the infected

# Outfit of rags.gd to the bodies that wear it.
const SUITS=[["zed4","zed19"],["zed6"],["zed1"],["zed2"],["zed5","zed22"],["zed7"],["zed8"],["zed9"],["zed3"],["zed10"],["zed3","zed22"],["zed11"],["zed11","zed1"],["zed7","zed4"],["zed10"],["zed12","zed1"],["zed10"],["zed18"],["zed12"],["zed12"],["zed13"],["zed14"]]
# Body types of builds.gd that have a body of their own.
const FRAMES={1:["zed22","zed3"],2:["zed21","zed8"],3:["zed4"],4:["zed5"],6:["zed22"],7:["zed15"],8:["zed16"],9:["zed17"]}
const KINDS={2:["zed3","zed22","zed5"],3:["zed16","zed2","zed21"],5:["zed17"],6:["zed20"],7:["zed20"]}
# What the species of threat.gd were before.
const SPECIES={2:21,9:21,10:16,11:21,12:21,13:4,14:16,15:1,16:21,17:21,18:6,19:16,20:20,21:20,22:20,23:20,24:20,25:11,26:20,27:20,28:3,29:20,30:17,31:21,32:16,33:17,34:3,35:6,36:2,37:19,38:17,39:16,
	40:22,41:8,42:10,43:18,44:13,45:22,46:6,47:4,48:7,49:22,50:2,51:11,52:12,53:9,54:2,55:19,56:5,57:21,58:14,59:22,60:16,61:1,62:5,63:16,64:21,65:21,66:14,67:21,68:22,69:5,70:18,71:4,72:5,73:18,74:16,75:17,76:3,77:11,78:14,79:20}
const TRIM=["d0a24a","b8483a","d8cdb0","4f7d9a","8b9444"]
const WORK=["7d8c93","a89878","8d6a52","6f7f68","9a5a48"]
const HIDE=["b0a896","a2a68f","b0a29c","9da19c","bba58c"]
const LEATHER=["5a4632","453a32","6e5638"]

# Called by rags.gd once it is known who this is. Size and stance of the old
# joints are read off first, then they become a frame for whatever grows on it.
static func infect(z,fit,tone,seed_):
	var id=z.get_meta("type_id",-1)
	var name_=""
	if SPECIES.has(id):name_="zed%d"%SPECIES[id]
	elif z.mutation>=21:name_="zed20" if z.mutation in [26,28] else "zed21"
	elif z.kind in KINDS and (z.kind!=4):name_=KINDS[z.kind][seed_/17%KINDS[z.kind].size()]
	elif FRAMES.has(z.build) and (z.build==7 or seed_/19%5<2):name_=FRAMES[z.build][seed_/17%FRAMES[z.build].size()]
	else:name_=SUITS[fit][seed_/17%SUITS[fit].size()]
	z.stub=1 if name_=="zed15" else -1
	var size=z.pivot.scale
	var ts=z.torso.scale
	var olds=[ts,ts*z.head.scale,ts*z.arms[0].scale,ts*z.arms[1].scale,z.thighs[0].scale,z.thighs[1].scale,z.calves[0].scale,z.calves[1].scale]
	z.pivot.scale=Vector3.ONE
	var f=wear(z,name_,"%d.%d"%[fit,(tone*2+z.kind+seed_/23)%15])
	f.build=size
	f.scale=SIZE*size
	var list=f.joints()
	var fits_=[1. if name_=="zed20" else .9,.84,.9,.9,.9,.9,.9,.9]
	for i in list.size():
		for c in list[i].get_children():
			if c in list or not c is Node3D:continue
			c.transform=Transform3D(Basis.from_scale(olds[i]*fits_[i]),Vector3(0,.03 if i==1 else 0.,0))*c.transform
			f.laden=true
	f.tick(0.,0.)
	f.finish()

# White, shirt, trousers, leather, trim and skin.
static func tints(body_,pal_):
	var out=PackedVector3Array()
	var row=pal_.split(".") if pal_ else PackedStringArray(["2","0"])
	var R=preload("res://old/rags.gd")
	var fit=R.FITS[int(row[0])]
	var tone=int(row[1])
	var shirt=fit[1]
	var trim_=TRIM[tone%5]
	if body_ in ["zed3","zed10"]:
		trim_=shirt if body_=="zed3" else trim_
		shirt=WORK[tone%5]
	for c in [Color.WHITE,Color(shirt),Color(fit[2]),Color(LEATHER[tone%3]),Color(trim_),Color(HIDE[tone%5])]:
		if out.size() in [1,2]:c=c.lerp(Color("a39a88"),[.18,.32][out.size()-1]+.03*(tone%4))
		# Black cloth has no folds from above.
		if out.size() in [1,2,3]:c.v=maxf(c.v,.4)
		c=c.srgb_to_linear()
		out.append(Vector3(c.r,c.g,c.b))
	while out.size()<8:out.append(Vector3.ONE)
	return out

# After the common walk, before stances and growths move the joints.
func mark():
	was=[a.torso.basis,nod(),pose(a.arms[0]),pose(a.arms[1]),pose(a.thighs[0]),pose(a.thighs[1]),pose(a.calves[0]),pose(a.calves[1])]
	was_at=a.pivot.position

# ---- clothes of the living

# Which body wears a look of attire.gd. A class has its own, everybody else
# borrows the one that is dressed alike, in colours of their own.
static func figure(id,st):
	if id[0]=="j":return id
	if id=="p0":return "hero"
	if st.get("w",1.)<.95:return "f1"
	if st.head=="ghillie":return "j6"
	return {"tactical":"j0","hoodie":"j2","coat":"j3","plate":"j4" if st.pad=="massive" else "j13","quilt":"j7","hazmat":"j11","suit":"j12","bare":"j9","patched":"j14","robe":"j10","jacket":"j13"}.get(st.top,"m1")

# Limbs of the old make that stay: the machine arm.
static func keeps(st,s):return not on or st.arm=="hydraulic" and s>0

static func clothe(a_,o):
	var A=preload("res://old/attire.gd")
	var st=A.look(o.id)
	if o.tone>=0:
		st=st.duplicate()
		st.tone=o.tone
	var name_=figure(o.id,st)
	if a_.flesh and a_.flesh.body!=name_:
		for n in a_.flesh.worn:n.free()
		a_.flesh.free()
		a_.flesh=null
	if a_.flesh==null:wear(a_,name_)
	a_.flesh.put_on(st,o)

const HAT=.74
const GEAR=["torso","head","upper0","upper1","fore0","fore1","thigh0","thigh1","calf0","calf1"]
var worn=[]
func put_on(st,o):
	var A=preload("res://old/attire.gd")
	var W=preload("res://old/wardrobe.gd")
	var rank=o.rank
	var dyes=PackedVector3Array()
	for c in [Color.WHITE,A.cloth(st.c,rank),Color(st.p).darkened([0.,0.,.12,.3][rank]),Color(st.g),Color(st.k),Color(A.skin(st))]:
		# Trousers and leather were chosen for flat boxes, on folds they drown.
		if dyes.size() in [2,3]:c=c.lerp(Color("a39a88"),.30)
		elif dyes.size()==5:c.s*=.74
		c=c.srgb_to_linear()
		dyes.append(Vector3(c.r,c.g,c.b))
	while dyes.size()<8:dyes.append(Vector3.ONE)
	paint.set_shader_parameter("dye",dyes)
	paint.set_shader_parameter("gain",3.)
	if worn.is_empty():
		for i in GEAR.size():
			var n=MeshInstance3D.new()
			a.add_child(n)
			worn.append(n)
	for i in GEAR.size():
		worn[i].mesh=W.bone(a,GEAR[i]).mesh if body!="hero" or i!=1 else null
		worn[i].visible=worn[i].mesh!=null and worn[i].mesh.get_surface_count()>0
		worn[i].material_override=a.fabric
	hide_joints()
	bones.set_bone_pose_scale(HEAD,Vector3.ONE*(1.12 if body!="hero" else 1.))
	scale=Vector3.ONE*SIZE*a.tall
	finish()

# Old and new trunk by height above the joint of the chest: half a width, what
# lies in front and what lies behind.
const PLAIN=[[0.,.225,.16,.16],[.13,.22,.168,.168],[.306,.21,.15,.166],[.45,.262,.208,.184],[.545,.288,.203,.187],[.6,.275,.171,.179],[.65,.2,.129,.161],[.8,.2,.129,.161]]
static var trunks={}
static func trunk(name_):
	if trunks.has(name_):return trunks[name_]
	var scene=load("res://old/bodies/%s.glb"%name_).instantiate()
	var m=scene.find_children("*","MeshInstance3D",true,false)[0].mesh.surface_get_arrays(0)
	scene.free()
	var v:PackedVector3Array=m[Mesh.ARRAY_VERTEX]
	var b=m[Mesh.ARRAY_BONES]
	var per:int=b.size()/v.size()
	var rows=[]
	for i in 15:rows.append([i*.05,.12,.1,.1])
	for i in v.size():
		# The strongest bone comes first.
		if b[i*per]>SPINE3 or b[i*per]<PELVIS:continue
		var p:Vector3=v[i]*SIZE-NAVEL
		var r=rows[clampi(roundi(p.y/.05),0,14)]
		r[1]=maxf(r[1],minf(absf(p.x),.5))
		r[2]=maxf(r[2],p.z)
		r[3]=maxf(r[3],-p.z)
	trunks[name_]=rows
	return rows

static func at(rows,y):
	var last=rows[0]
	for r in rows:
		if y<=r[0]:
			var k=clampf((y-last[0])/maxf(.001,r[0]-last[0]),0.,1.)
			return Vector3(lerpf(last[1],r[1],k),lerpf(last[2],r[2],k),lerpf(last[3],r[3],k))
		last=r
	return Vector3(last[1],last[2],last[3])

# What was drawn for the old joints is cut to the grown body.
static func tailor(g,id,bone,key):
	if bone=="head" or g.vertices.is_empty():return
	var A=preload("res://old/attire.gd")
	var P=preload("res://old/physique.gd")
	var st=A.look(id)
	var name_=figure(id,st)
	var v=g.vertices
	if bone=="torso":
		var rows=trunk(name_)
		var build=P.row(id).trunk
		var old=at(PLAIN,.42)*P.ring(build,.42)
		if key.begins_with("pack") or key.begins_with("set") or key.begins_with("frame"):
			var shift=old.z-at(rows,.42).z
			for i in v.size():v[i]=Vector3(v[i].x*.9,v[i].y*.95+.03,v[i].z*.94+shift*.9)
		elif key.contains("pads") or key.contains("badge"):
			for i in v.size():v[i]=Vector3(v[i].x*.86,v[i].y*.9+.085,v[i].z*.86)
		else:
			for i in v.size():
				var p:Vector3=v[i]
				var y:float=clampf(p.y,.08,.62)
				var k:Vector3=at(rows,y)/(at(PLAIN,y)*P.ring(build,y))
				v[i]=Vector3(p.x*clampf(k.x,.6,1.15)*1.03,p.y,p.z*clampf(k.y if p.z>0. else k.z,.6,1.2)*1.03)
	else:
		var k={"upper":.86,"fore":.86,"thigh":.86,"calf":.88}[bone.left(-1)]
		for i in v.size():v[i]*=k
	g.vertices=v

# Hats, packs and plates go where the bones are.
func carry():
	if worn.is_empty():return
	for b in [NECK,HEAD,CLAV_R,CLAV_L,THIGH_R,THIGH_L,CALF_R,CALF_L]:forward(b)
	for i:int in 2:for b in [ARM[i],FORE[i]]:forward(b)
	var t:float=a.tall
	set_worn(0,chest_place(),Vector3.ONE*t)
	set_worn(1,transform*joint(HEAD,CROWN),Vector3(.91,.94,.92)*t*HAT*preload("res://old/physique.gd").row(a.look.id).head)
	for i:int in 2:
		set_worn(2+i,transform*joint(ARM[i],Vector3.ZERO),Vector3.ONE*t)
		set_worn(4+i,transform*joint(FORE[i],Vector3.ZERO),Vector3.ONE*t)
		set_worn(6+i,transform*joint(THIGH[i],Vector3.ZERO),Vector3.ONE*t)
		set_worn(8+i,transform*joint(CALF[i],Vector3.ZERO),Vector3.ONE*t)

const CROWN=Vector3(0.,.105,.02)
func set_worn(i,at_:Transform3D,k:Vector3):
	if worn[i].visible:worn[i].transform=Transform3D(at_.basis.orthonormalized().scaled_local(k),at_.origin)

func hide_joints():
	for n in joints():
		if n.layers!=UNSEEN:
			n.layers=UNSEEN
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var eye=get_viewport().get_camera_3d() if is_inside_tree() else null
	if eye:eye.cull_mask&=~UNSEEN

# The joints get their pieces of the skin, just before the first comes off.
var parted=false
func part():
	if puppet or parted or a.kind==0:return
	parted=true
	var set_=pieces(body,pal)
	var row=[[a.torso,"torso"],[a.head,"head"],[a.arms[0],"arm0"],[a.arms[1],"arm1"],[a.thighs[0],"leg0"],[a.thighs[1],"leg1"],[a.calves[0],"calf0"],[a.calves[1],"calf1"]]
	for r in row:
		r[0].mesh=set_[r[1]]
		r[0].material_override=null
		r[0].set_meta("salvage",["body",key_of(body,pal)+":"+r[1]])

static func reveal(n):
	if n is GeometryInstance3D and n.layers==UNSEEN:
		n.layers=1
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for c in n.get_children():reveal(c)

# ---- the clip

func play(name,blend=.18,rate=1.):
	if clip==name:
		player.speed_scale=rate
		return
	# Feet stay in step from one gait to the next.
	var from=Moves.ROW.get(clip)
	var to=Moves.ROW[name]
	var at=0.
	var loops=library.get_animation(name).loop_mode!=Animation.LOOP_NONE
	if loops:at=fposmod(player.current_animation_position/from[1]-from[2]+to[2],1.) if from and player.is_playing() else a.quirk
	player.play(name,blend)
	player.seek(at*to[1])
	player.speed_scale=rate
	clip=name

# Called at the end of actor.animate(): dt, speed over ground.
func tick(dt,speed):
	if rigid or puppet and (a.feel.has("end") or a.lost or a.crippled):return
	if a.kind:roam(speed)
	else:run(speed)
	player.advance(dt)
	fresh=true
	base=[a.torso.basis,nod(),pose(a.arms[0]),pose(a.arms[1]),pose(a.thighs[0]),pose(a.thighs[1]),pose(a.calves[0]),pose(a.calves[1])]
	if a.kind==0:finish()
	elif puppet:drive()
	else:
		var rise=a.pivot.position.y-was_at.y if was else 0.
		position=Vector3(0.,rise*build.y,0.)

# A head that was shot off has rolled away and may be gone.
func nod()->Basis:return a.head.basis if is_instance_valid(a.head) else Basis.IDENTITY
# The same for an arm or a leg that has been torn off or shattered.
static func pose(limb)->Basis:return limb.basis if is_instance_valid(limb) else Basis.IDENTITY

func has(part):
	return gait+part if Moves.ROW.has(gait+part) else ("Drunk" if part=="_FR_f" else "Zombie")+part

# The joints of a puppet take the turns of the bones, its weight goes up and
# down with the hips. Blows and stances lie on top, as on any other body.
func drive():
	stiff=a.grip if a.blow>=0. else 0.
	if stiff<.999:lay()
	if stiff>0.:copy(stiff)
	rot[ROOT]=turn[ROOT]
	pos[ROOT]=rest[ROOT].origin
	for b in [PELVIS,SPINE1,SPINE2,SPINE3,NECK,HEAD,CLAV_R,ARM_R,CLAV_L,ARM_L,THIGH_R,CALF_R,THIGH_L,CALF_L]:forward(b)
	var up:Quaternion=(Basis.from_euler(a.pivot.rotation).inverse()*Basis(quaternion)).get_rotation_quaternion()
	var chest:=up*bone(SPINE3)
	a.torso.quaternion=chest
	if is_instance_valid(a.head):a.head.quaternion=chest.inverse()*up*bone(HEAD)
	for i:int in 2:
		if is_instance_valid(a.arms[i]):a.arms[i].quaternion=chest.inverse()*up*bone(ARM[i])
		var thigh:=up*bone(THIGH[i])
		if is_instance_valid(a.thighs[i]):a.thighs[i].quaternion=thigh
		if is_instance_valid(a.calves[i]):a.calves[i].quaternion=thigh.inverse()*up*bone(CALF[i])
	var way:Vector3=(pos[PELVIS]-rest[PELVIS].origin)*SIZE*(1.-stiff)
	a.pivot.position+=Vector3(way.x,way.y,0.)

func bone(b:int)->Quaternion:return rot[b]*turn[b].inverse()*down[b].inverse()

# One frame of a recorded fall. False when the joints have to do it.
func sink(g,body_,e,dt):
	if rigid or puppet:return false
	if not e.has("clip"):
		e.clip=[]
		if ENDS.has(e.style) and not a.crippled and a.lost.is_empty():
			e.clip=ENDS[e.style][absi(hash(a.get_instance_id()))%ENDS[e.style].size()]
			e.len=(Moves.ROW[e.clip[0]][1]-e.clip[1])/e.clip[2]
	if e.clip.is_empty():return false
	if clip!=e.clip[0]:
		play(e.clip[0],.13,e.clip[2])
		player.seek(e.clip[1])
	e.t+=dt
	var u=minf(1.,e.t/e.len)
	e.p=g.resolve(e.p+a.knock*dt,.24) if g.arena.walls.size()<900 else e.p+a.knock*dt
	a.knock=a.knock.move_toward(Vector2.ZERO,dt*16.)
	a.rotation=Vector3(0.,e.yaw,0.)
	a.position=g.world(e.p,g.arena.terrain.height(e.p))
	rotation.y=lerp_angle(rotation.y,0.,1.-exp(-dt*12.))
	position.y=.05*u
	player.advance(dt)
	fresh=true
	body_.effects(g,a,e,u,dt)
	if u>=1.:
		e.rest+=dt
		if e.rest>(1.5 if e.style in [6,8] else .1):e.still=0.
	return true

func roam(speed):
	var v=speed/(SIZE*a.scale.y*build.y)
	var run_=has("_FR_f")
	var walk=Moves.ROW[gait+"_FW_f"]
	var fast=Moves.ROW[run_]
	var still=a.stride_weight<.22 and speed<.15
	if still:play(has("_ID_i"),.3)
	elif v>3.1:play("Rushed_FR_f",.22,clampf(v/2.742,.7,1.7))
	elif v>lerpf(walk[0],fast[0],.55) or clip==run_ and v>lerpf(walk[0],fast[0],.35):play(run_,.22,clampf(v/fast[0],.7,1.75))
	else:play(gait+"_FW_f",.22,clampf(v/walk[0],.55,2.))
	rotation.y=a.pivot.rotation.y*.75

func run(speed):
	if a.dying:
		if clip!="U_Death01":play("U_Death01",.1,1.35)
		return
	if a.roll_elapsed>=0. and not a.leaping:
		if clip!="U_Roll":
			play("U_Roll",.06,2.5)
			player.seek(.12)
		rolling=1.
		rotation.y=lerp_angle(rotation.y,wrapf(a.roll_heading-a.rotation.y,-PI,PI),.5)
		return
	rolling=move_toward(rolling,0.,.12)
	var hips=a.pivot.rotation.y
	var v=speed/(SIZE*a.tall)
	if a.stride_weight<.2 and a.shuffle<.2:play("Swat_ID_i",.16)
	elif a.stride_weight<.2:play("Swat_FW_f",.12,1.2)
	elif a.backing:
		if v<2.:play("Swat_BR_b",.14,clampf(v/1.382,.6,1.6))
		else:play("U_Jog_Fwd_Loop",.14,-clampf(v/5.6,.5,1.25))
	elif v<1.6:play("Swat_FW_f",.14,clampf(v/1.24,.6,1.4))
	elif v<2.9:play("Swat_FR_f",.14,clampf(v/1.926,.7,1.6))
	else:play("U_Jog_Fwd_Loop",.12,clampf(v/6.083,.5,1.3))
	rotation.y=hips
	# The sound of a step belongs to the foot that lands.
	var row=Moves.ROW[clip]
	var now=floorf((player.current_animation_position/row[1]-row[2])*2.)
	a.step_contact=speed>1. and now!=beat
	beat=now

func _process(_dt):
	if a==null or not is_instance_valid(a) or rigid or puppet:return
	colour()
	if a.kind==0:return
	if not fresh:
		if ended<=0. and not a.feel.has("end"):return
		player.advance(0.)
	finish()

func colour():
	var hit=1. if is_instance_valid(a.torso) and a.torso.material_overlay else 0.
	set_dye("flash",hit)
	set_dye("ground",a.global_position.y)
	if a.kind==0:
		if a.fabric:
			set_dye("grime",a.fabric.get_shader_parameter("grime"))
			set_dye("halo",a.fabric.get_shader_parameter("halo"))
		return
	var c=a.feel.get("coat","")
	set_dye("coat",Vector4(float(c=="ice"),float(c=="burn"),float(c=="char"),float(c=="acid")))
	if a.feel.has("end"):set_dye("rest",lerpf(1.,.62,a.fall))

func set_dye(key,value):
	if value!=null and paint.get_shader_parameter(key)!=value:paint.set_shader_parameter(key,value)

# ---- from the joints to the bones

func finish():
	fresh=false
	if a.kind==0:
		hero()
		return
	var dead=a.feel.has("end") and not a.feel.has("stray")
	if dead:
		ended=1.
		stiff=clampf(a.feel.end.t/.12,0.,1.) if a.feel.end.get("clip",[]).is_empty() else -1.
	elif a.crippled or a.mutation==27 or a.form>=0 and a.Forms.BUILD[a.form][4]==13:stiff=1.
	else:stiff=a.grip if a.blow>=0. else 0.
	if stiff>=0. and stiff<.999:lay()
	if stiff>0.:copy(stiff)
	if a.lost or laden:follow()
	if dead and a.feel.end.has("still"):
		set_process(false)
		colour()

func nudge(b,q):
	bones.set_bone_pose_rotation(b,(frame[b].inverse()*q*frame[b]*bones.get_bone_pose_rotation(b)).normalized())

# What a hit, a shove or a missing arm added to the joints since the walk.
func lay():
	var free=1.-stiff
	# What a stance or a growth asks of the body, on top of its own gait.
	if was:
		var lean=(base[0]*was[0].inverse()).get_rotation_quaternion()
		if not lean.is_equal_approx(Quaternion.IDENTITY):
			# Some gaits are bent already.
			lean=Quaternion.IDENTITY.slerp(lean,.5 if gait!="BentForward" else .16)
			nudge(SPINE1,lean)
			nudge(SPINE3,lean)
		change(HEAD,base[1],was[1])
		for i:int in 2:
			change(ARM[i],base[2+i],was[2+i])
			change(THIGH[i],base[4+i],was[4+i])
			change(CALF[i],base[6+i],was[6+i])
	var lag=Vector3(a.lag.x-a.stagger*.4,a.lag.y,a.lag.z+a.hit_side*a.stagger*.28)*free
	var q=(a.torso.basis*base[0].inverse()).get_rotation_quaternion()*Quaternion.from_euler(lag)
	if not q.is_equal_approx(Quaternion.IDENTITY):
		q=Quaternion.IDENTITY.slerp(q,.75)
		nudge(SPINE1,q)
		nudge(SPINE3,q)
	change(HEAD,nod(),base[1])
	var near=a.reach_weight*free
	for i:int in 2:
		change(ARM[i],pose(a.arms[i]),base[2+i])
		if near>.01:
			# Hands come up near food.
			var side=i*2-1
			nudge(ARM[i],Quaternion.from_euler(Vector3(-(.75+.2*sin(a.breath*3.+i*2.2))*near,-side*.25*near,0.)))
		change(THIGH[i],pose(a.thighs[i]),base[4+i])
		change(CALF[i],pose(a.calves[i]),base[6+i])

func change(b,now,was):
	if now.is_equal_approx(was):return
	nudge(b,(now*was.inverse()).get_rotation_quaternion())

# The whole pose of the joints, on the bones. k is how much of it.
func copy(k:float)->void:
	var P:Transform3D=a.pivot.transform
	var out:=Quaternion.from_euler(Vector3(0.,-rotation.y,0.))
	var hip:=out*P.basis.get_rotation_quaternion()
	var chest:Quaternion=hip*a.torso.basis.get_rotation_quaternion()
	var skull:Quaternion=chest*nod().get_rotation_quaternion()
	rot[ROOT]=turn[ROOT]
	aim(PELVIS,hip.slerp(chest,.2),k)
	aim(SPINE1,hip.slerp(chest,.45),k)
	aim(SPINE2,hip.slerp(chest,.75),k)
	aim(SPINE3,chest,k)
	aim(NECK,chest.slerp(skull,.5),k)
	aim(HEAD,skull,k)
	for i:int in 2:
		var side:=float(i*2-1)
		aim([CLAV_R,CLAV_L][i],chest,k)
		var arm:Quaternion=chest*pose(a.arms[i]).get_rotation_quaternion()
		# A raised arm straightens as the blow lands, a hanging one is slack.
		var lift:float=a.arms[i].rotation.x if is_instance_valid(a.arms[i]) else 0.
		var bend:=.38+.5*clampf(-lift-1.6,0.,1.)*(1.-float(ended>0.))
		if a.blow>=0.:bend+=.75*maxf(0.,1.-absf(a.blow-.08)/.09)
		aim(ARM[i],arm*down[ARM[i]],k)
		aim(FORE[i],arm*Quaternion.from_euler(Vector3(-bend,0.,-side*.12))*down[FORE[i]],k)
		aim(HAND[i],arm*Quaternion.from_euler(Vector3(-bend+.35,0.,-side*.12))*down[HAND[i]],k)
		var thigh:Quaternion=hip*pose(a.thighs[i]).get_rotation_quaternion()
		var calf:Quaternion=thigh*pose(a.calves[i]).get_rotation_quaternion()
		aim(THIGH[i],thigh,k)
		aim(CALF[i],calf,k)
		aim(FOOT[i],calf.slerp(hip,.65*(1.-minf(1.,ended))),k)
	var at:Vector3=P*Vector3(0.,.937,0.)-position/build+P.basis.y*(rest[PELVIS].origin.y*SIZE-.937)
	var want:=turn[ROOT].inverse()*(out*(at/SIZE)-rest[ROOT].origin)
	bones.set_bone_pose_position(PELVIS,bones.get_bone_pose_position(PELVIS).lerp(want,k))

# Turn of a bone away from its rest, all in skeleton space.
func aim(b:int,q:Quaternion,k:float)->void:
	rot[b]=q*turn[b]
	var local:=rot[parent[b]].inverse()*rot[b]
	bones.set_bone_pose_rotation(b,bones.get_bone_pose_rotation(b).slerp(local,k) if k<.999 else local.normalized())

# ---- the hero

func hero():
	var P:Transform3D=a.pivot.transform
	var out:=Quaternion.from_euler(Vector3(0.,-rotation.y,0.))
	rot[ROOT]=turn[ROOT]
	pos[ROOT]=rest[ROOT].origin
	forward(PELVIS)
	if a.dying or rolling>=1.:
		for b in [SPINE1,SPINE2,SPINE3,NECK,HEAD]:forward(b)
		var c:=chest_place()
		a.torso.transform=P.affine_inverse()*c
		if not a.dying:hands(1.)
		carry()
		return
	var hip:=rot[PELVIS]*turn[PELVIS].inverse()
	var sway:=Quaternion.IDENTITY
	var chest:Quaternion=(out*(P.basis*a.torso.basis).get_rotation_quaternion())
	var k:=1.-rolling
	set_spine(SPINE1,hip.slerp(chest,.33),k)
	set_spine(SPINE2,hip.slerp(chest,.68),k)
	set_spine(SPINE3,chest*sway,k)
	var skull:Quaternion=chest*nod().get_rotation_quaternion()
	set_spine(NECK,chest.slerp(skull,.5),k)
	set_spine(HEAD,skull,k)
	# The joint of the chest goes where the bones carry it, gun and all.
	var c:=chest_place()
	a.torso.position=P.affine_inverse()*c.origin
	hands(1.)
	carry()

func forward(b:int)->void:
	rot[b]=rot[parent[b]]*bones.get_bone_pose_rotation(b)
	pos[b]=pos[parent[b]]+rot[parent[b]]*bones.get_bone_pose_position(b)

func set_spine(b:int,q:Quaternion,k:float)->void:
	var local:=(rot[parent[b]].inverse()*q*turn[b]).normalized()
	if k<1.:local=bones.get_bone_pose_rotation(b).slerp(local,k)
	bones.set_bone_pose_rotation(b,local)
	forward(b)

# Where the torso joint belongs, in the space of the actor.
const NAVEL=Vector3(0.,.916,0.)
func chest_place()->Transform3D:
	var q:=rot[SPINE3]*turn[SPINE3].inverse()
	var p:=pos[SPINE3]+q*(NAVEL/SIZE-rest[SPINE3].origin)
	return Transform3D(Basis(quaternion*q),transform*p)

# Both hands to where arm_pose.gd wants them.
func hands(k:float)->void:
	var into:Transform3D=transform.affine_inverse()*a.pivot.transform*a.torso.transform
	var spin:=into.basis.get_rotation_quaternion()
	for i:int in 2:
		var side:=float(i*2-1)
		var clav:int=[CLAV_R,CLAV_L][i]
		forward(clav)
		forward(ARM[i])
		var old:Quaternion=spin*(a.arms[i].basis*a.fores[i].basis).orthonormalized().get_rotation_quaternion()
		var along:=old*Vector3.DOWN
		var palm:=old*Vector3.BACK
		var goal:Vector3=into*a.hands[i].last-along*.082
		var root:=pos[ARM[i]]
		var u:=home[FORE[i]].length()
		var l:=home[HAND[i]].length()
		var d:=goal-root
		var far:=clampf(d.length(),.12,(u+l)*.997)
		var way:=d.normalized()
		var near:=(u*u+far*far-l*l)/(2.*far)
		var pole:=(spin*Vector3(side*.62,-.86,-.2)).slide(way).normalized()
		var elbow:=root+way*near+pole*sqrt(maxf(0.,u*u-near*near))
		var wrist:=root+way*far
		# At rest the arm lies along x, the elbow points back and the palm down.
		var flat:=Vector3(side,0.,0.)
		var upper:=turned(flat,Vector3.FORWARD,elbow-root,pole)*settle(i)
		var by_elbow:=turned(flat,Vector3.FORWARD,wrist-elbow,pole)
		var by_palm:=turned(flat,Vector3.DOWN,wrist-elbow,palm)
		put(ARM[i],upper,k)
		put(FORE[i],by_elbow.slerp(by_palm,.55)*settle(i),k)
		put(HAND[i],turned(flat,Vector3.DOWN,along,palm)*settle(i),k)

# The arm at rest droops a little: what makes it lie along x.
func settle(i:int)->Quaternion:
	return Quaternion((rest[HAND[i]].origin-rest[ARM[i]].origin).normalized(),Vector3(i*2.-1.,0.,0.))

# The turn that takes one pair of directions to another.
static func turned(d0:Vector3,p0:Vector3,d1:Vector3,p1:Vector3)->Quaternion:
	var x0:=d0.normalized()
	var y0:=p0.slide(x0).normalized()
	var x1:=d1.normalized()
	var y1:=p1.slide(x1)
	if y1.length_squared()<.0001:y1=Vector3.UP.slide(x1)
	y1=y1.normalized()
	return (Basis(x1,y1,x1.cross(y1))*Basis(x0,y0,x0.cross(y0)).transposed()).get_rotation_quaternion()

func put(b:int,q:Quaternion,k:float)->void:
	var local:=(rot[parent[b]].inverse()*q*turn[b]).normalized()
	bones.set_bone_pose_rotation(b,bones.get_bone_pose_rotation(b).slerp(local,k))
	forward(b)

# ---- coming apart

# The joints go to where the bones are.
func follow():
	if puppet:return
	rot[ROOT]=turn[ROOT]
	pos[ROOT]=rest[ROOT].origin
	for b in [PELVIS,SPINE1,SPINE2,SPINE3,NECK,HEAD,CLAV_R,ARM_R,CLAV_L,ARM_L,THIGH_R,CALF_R,THIGH_L,CALF_L]:forward(b)
	var up:Transform3D=a.pivot.transform.affine_inverse()
	var c:=chest_place()
	c.basis=c.basis*Basis.from_scale(build)
	a.torso.transform=up*c
	var in_:=c.affine_inverse()
	if is_instance_valid(a.head):a.head.transform=in_*sized(HEAD,SKULL)
	for i:int in 2:
		if is_instance_valid(a.arms[i]):a.arms[i].transform=in_*sized(ARM[i],Vector3.ZERO)
		var thigh:=sized(THIGH[i],Vector3.ZERO)
		if is_instance_valid(a.thighs[i]):a.thighs[i].transform=up*thigh
		if is_instance_valid(a.calves[i]):a.calves[i].transform=thigh.affine_inverse()*sized(CALF[i],Vector3.ZERO)

func sized(b:int,off:Vector3)->Transform3D:
	var t:=transform*joint(b,off)
	t.basis=t.basis.orthonormalized()
	if b==HEAD:t.basis=t.basis*Basis.from_scale(build)
	else:t.basis=t.basis*Basis.from_scale(Vector3(build.x,build.y,build.x))
	return t

const SKULL=Vector3(0.,.075,.02)
func joint(b:int,off:Vector3)->Transform3D:
	return Transform3D(Basis(rot[b]*turn[b].inverse()*down[b].inverse()),pos[b]+rot[b]*turn[b].inverse()*off)

# sever.gd has taken a part: the skin lets go of it.
func lose(what,i):
	if puppet:return
	var b=HEAD if what in ["head","half","jaw"] else (ARM[i] if what in ["arm","fore","hand"] else (THIGH[i] if what=="leg" else CALF[i]))
	bones.set_bone_pose_scale(b,Vector3.ONE*.001)
	var node=a.head if b==HEAD else (a.arms[i] if b==ARM[i] else (a.thighs[i] if b==THIGH[i] else a.calves[i]))
	if is_instance_valid(node) and node.visible:reveal(node)

# From here on the body is made of its pieces.
func harden():
	if rigid or puppet:return
	part()
	follow()
	rigid=true
	skin.visible=false
	set_process(false)
	for n in joints():reveal(n)

static func key_of(body_,pal_):return body_+"~"+pal_

# After a load the pieces on the ground are cut again.
static func restore(id):
	var name_=id.get_slice(":",0)
	var body_=name_.get_slice("~",0)
	if body_.begins_with("beast"):
		load("res://old/pelt.gd").shape(body_)
		return
	if ResourceLoader.exists("res://old/bodies/%s.glb"%body_):pieces(body_,name_.get_slice("~",1) if name_.contains("~") else "")

# The skin of a body, read back from the card once while a map loads.
static func skin_of(body_):
	if not stock.has(body_):
		var scene=model(body_).instantiate()
		stock[body_]=[scene.find_children("*","MeshInstance3D",true,false)[0].mesh.surface_get_arrays(0),[]]
		var bones_=scene.find_children("*","Skeleton3D",true,false)[0]
		for i in NAMES.size():stock[body_][1].append(bones_.get_bone_global_rest(i).origin)
		scene.free()
	return stock[body_]

static func ready_up():
	# The mobile game keeps only the two bodies the unseen player wears: there is nothing to cut up here.
	if not ResourceLoader.exists("res://old/bodies/zed1.glb"):return
	clips()
	for i in range(1,23):skin_of("zed%d"%i)
	load("res://old/pelt.gd").ready_all()

# Cutting takes a while, so it is done ahead of need and off the main thread.
static func order(body_,pal_):
	var k=key_of(body_,pal_)
	if cuts.has(k) or jobs.has(k):return
	var out=[]
	var from=skin_of(body_)
	jobs[k]=[WorkerThreadPool.add_task(carve.bind(from[0],from[1],tints(body_,pal_),out)),out]

# Rigid parts cut from the skin, in the space of the old joints.
static func pieces(body_,pal_):
	var k=key_of(body_,pal_)
	if cuts.has(k):return cuts[k]
	order(body_,pal_)
	WorkerThreadPool.wait_for_task_completion(jobs[k][0])
	if whole==null:
		whole=ShaderMaterial.new()
		whole.shader=SHADER
		whole.set_shader_parameter("ground",-9.)
	var made={}
	var names=["torso","head","arm0","arm1","leg0","leg1","calf0","calf1"]
	for g in 8:
		var m=ArrayMesh.new()
		if jobs[k][1][g][Mesh.ARRAY_VERTEX].size():
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,jobs[k][1][g])
			m.surface_set_material(0,whole)
		made[names[g]]=m
		preload("res://old/actor.gd").models[k+":"+names[g]]=m
	jobs.erase(k)
	cuts[k]=made
	return made

static func carve(arrays,at_,dyes:PackedVector3Array,out:Array)->void:
	var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var c:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var w:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
	var uv=arrays[Mesh.ARRAY_TEX_UV]
	var b=arrays[Mesh.ARRAY_BONES]
	var order_=arrays[Mesh.ARRAY_INDEX]
	var count:int=order_.size() if order_!=null else v.size()
	var per:int=w.size()/v.size()
	var tag=PackedInt32Array()
	tag.resize(NAMES.size())
	tag[HEAD]=1
	for i:int in 2:
		for x in [ARM[i],FORE[i],HAND[i]]:tag[x]=2+i
		tag[THIGH[i]]=4+i
		for x in [CALF[i],FOOT[i],[BALL_R,BALL_L][i]]:tag[x]=6+i
	var origin=[NAVEL/SIZE,at_[HEAD]+SKULL,at_[ARM_R],at_[ARM_L],at_[THIGH_R],at_[THIGH_L],at_[CALF_R],at_[CALF_L]]
	var spin=[Basis(),Basis()]
	for i:int in 2:spin.append(Basis(Quaternion((at_[HAND[i]]-at_[ARM[i]]).normalized(),Vector3.DOWN)))
	for i in 4:spin.append(Basis())
	var vs=[]
	var ns=[]
	var cs=[]
	for i in 8:
		vs.append(PackedVector3Array())
		ns.append(PackedVector3Array())
		cs.append(PackedColorArray())
	for t in range(0,count,3):
		var x:int=order_[t] if order_!=null else t
		var best:=0
		for j in range(1,per):
			if w[x*per+j]>w[x*per+best]:best=j
		var g:int=tag[b[x*per+best]]
		var slot:=int(uv[x].x*8.) if uv!=null else 0
		var hue:=c[x]
		if slot:
			var k:=hue.srgb_to_linear()
			var d:=dyes[slot]
			hue=Color(minf(1.,k.r*2.*d.x),minf(1.,k.g*2.*d.y),minf(1.,k.b*2.*d.z),hue.a).linear_to_srgb()
		for j in 3:
			x=order_[t+j] if order_!=null else t+j
			vs[g].push_back(spin[g]*(v[x]-origin[g])*SIZE)
			ns[g].push_back(spin[g]*n[x])
			cs[g].push_back(hue)
	for g in 8:
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=vs[g]
		data[Mesh.ARRAY_NORMAL]=ns[g]
		data[Mesh.ARRAY_COLOR]=cs[g]
		out.append(data)
