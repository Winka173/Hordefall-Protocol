extends RefCounted
# Live dismemberment. A hit can take off a hand, forearm, arm, shin, leg, jaw or
# half the head, and a kill can tear, slice or burst the body. main.gd asks
# wound() for the living and kill() for the dead, feel.gd runs the rest.
# z.lost names what is gone ("arm0", "shin1", "jaw") and is all a save needs.
# Blood that stays on ground and walls is gore.gd.
const Actor=preload("res://old/actor.gd")
const Geo=preload("res://old/geometry.gd")
const Body=preload("res://old/reactions_body.gd")
const Beast=preload("res://old/beast_rig.gd")
const Gore=preload("res://old/gore.gd")
const Flesh=preload("res://old/flesh.gd")

# --- every number that matters ------------------------------------------------
# LIVE: parts lost per full health bar of damage while alive. Light guns land
# about 0.8 of a bar before the last shot, so .2 maims one zombie in six.
# TEAR: chance that a kill rips something off, PARTS: how many at most.
# BURST, WAIST, DRAG: whole body apart, cut in two, upper half crawls on.
enum {LIVE,TEAR,PARTS,BURST,WAIST,DRAG,FORCE}
const TABLE={
	"light":  [.20,.14,1,0.,0.,0.,2.8],
	"pierce": [.45,.60,1,0.,.05,0.,4.],
	"scatter":[.60,.80,3,.22,.04,.05,4.4],
	"heavy":  [.70,.85,2,.32,.05,.05,5.2],
	"blade":  [.90,.94,2,0.,.55,0.,3.2],
	"blast":  [1.0,.95,4,.42,0.,.32,6.]}
const SECOND={"scatter":.3,"blast":.45}  # chance of one more part from the same hit
const AGAIN=.35       # chances of a body that already lost something
const TOUGH=.6        # large bodies, elites and breeds hold together better
const MOST=3          # parts one living body can lose
const HEADSHOT=[.4,.8]# a critical kill takes the head: light gun, any other
const STRAY=.6        # a headless body walks on before it drops
const WALKERS=3       # headless walkers and crawling halves at once
const REACH=[0.,.13,.22] # metres of reach lost with one arm, with both
const FLIGHTS=24      # parts that smoke, drip or twitch after the cut
const SPOUTS=18
const HORROR=20       # horror_rig.gd: each part is a warning, so they only come apart dead
const LIFE={"blood":1.1,"fire":3.2,"ice":.4,"shock":1.5,"acid":4.5}
# ------------------------------------------------------------------------------
# One letter per gun: Light, Pierce, Scatter, Heavy, Blade, eXplosive.
const GUNS="LLSLSPLLPLPSLLSXXLLLPBPHLPSHLHXLS"
const GRADE={"L":"light","P":"pierce","S":"scatter","H":"heavy","B":"blade","X":"blast"}
const SOURCES={"SAW BLADE":"blade","ZOMBIE JAW":"heavy","FIREBALL":"blast","SHATTER":"heavy","VEHICLE":"heavy","DOZER":"heavy","PRESS":"heavy","WATER TOWER":"heavy",
	"GUNSHIP":"pierce","FRAGMENT":"scatter","TORCH":"light","STATUS":"light"}
const ELEMENT=["fire","shock","ice","acid"]
const OF={"FIRE":"fire","FIREBALL":"fire","TORCH":"fire","ARC":"shock","WET ARC":"shock","BALL LIGHTNING":"shock","FORKED BOLT":"shock","LIVE WIRE":"shock","LIVE WATER":"shock","SHOCK":"shock","GRID":"shock",
	"SHATTER":"ice","TOXIN":"acid","ACID POOL":"acid"}
const ARM=["arm0","arm1"]
const FORE=["fore0","fore1"]
# flesh, deep, bone, shreds
const INK={"raw":["7a1613","4d0f0d","eadfc0","a2342a"],"char":["1f1715","120d0c","6a5847","33251f"],"ice":["93cbdd","5f9db4","e8f8fc","c9eef6"],
	"acid":["8a9e28","55691a","d8d29a","b7dc46"],"dry":["3d2c25","261b17","b3a486","4d392f"]}
var rng=RandomNumberGenerator.new()
var spouts=[]    # [plug, age, kind, tint]
var flights=[]   # [flying row of wreckage, kind, seconds left, wait, place, tint]
var beat=0.
static var coats={}
static var grades={}

func setup(g):
	rng.seed=g.run_seed*41+g.room*97+7
	spouts.clear()
	flights.clear()
	if not grades:
		for i in g.GUNS.size():grades[g.GUNS[i]]=GRADE[GUNS[i]] if i<GUNS.length() else "light"
		for key in Body.BLASTS:grades[key]="blast"
		grades.merge(SOURCES,true)

func grade_of(source,shatter,amount):
	var row=grades.get(source,"light")
	return "heavy" if row=="light" and (shatter or amount>=76) and source!="STATUS" else row

func element(g,z,source):
	if source==g.GUNS[g.gun]:
		var have=g.mix.elements(g.gun) if g.mix.mine(g) else []
		if have:return ELEMENT[have[0][0]]
		if g.mix.INNATE.has(g.gun):return ELEMENT[g.mix.INNATE[g.gun]]
	if OF.has(source):return OF[source]
	if z.frozen>.12:return "shock" if z.has_meta("jolt") else "ice"
	if z.burning>0.:return "fire"
	return "acid" if z.poison>0. else ""

# ---- the living

# True when a whole arm came off.
func wound(g,z,dir,amount,critical,shatter,source):
	if z.kind==7:
		crack(g,z,dir,amount)
		return false
	if dir.is_zero_approx() or z.mutation>=21 or z.breed==Beast.RATS or z.breed>=HORROR or z.airborne>0. or not z.visible or z.feel.has("enter") or z.has_meta("nest"):return false
	var grade=grade_of(source,shatter,amount)
	var chance=TABLE[grade][LIVE]*amount/maxf(1.,z.vitality)
	if z.kind==6 or z.breed>=0 or z.has_meta("elite"):chance*=TOUGH
	if z.lost:chance*=AGAIN
	if rng.randf()>=chance:return false
	var whole=false
	var e=element(g,z,source)
	for k in 1+int(rng.randf()<SECOND.get(grade,0.)):
		var part=choose(g,z,dir,critical,grade)
		if part=="" or not take(g,z,part,dir,grade,e):break
		whole=whole or part in ARM and z.kind<7 and z.breed<0
	return whole

# The side that faces the shot, 0 for the arm at -X.
func near_side(g,z,dir):
	var right=Vector2(cos(z.rotation.y),-sin(z.rotation.y))
	var gap=g.flat(z)-g.flat(g.player)
	var off=dir.cross(gap)
	var x=-dir.dot(right)
	if dir.dot(gap)>0. and absf(off)>.05 and absf(off)<.6*z.scale.x:x=-off*Vector2(-dir.y,dir.x).dot(right)
	return rng.randi()%2 if absf(x)<.04 else int(x>0.)

# Height comes from the blow the body already answers to (reactions_body.gd).
func choose(g,z,dir,critical,grade,dead=false):
	var a=near_side(g,z,dir)
	var b=1-a
	var strong=grade in ["heavy","blast","blade"]
	var list=[]
	if z.kind==8:list=["arm%d"%(rng.randi()%4),"arm%d"%(rng.randi()%4)]
	elif z.breed>=HORROR:list=[ARM[a],"shin%d"%a,ARM[b],"leg%d"%b]
	elif z.breed>9:
		match z.breed:
			Beast.SPIDER:list=["limb%d"%(rng.randi()%6),"limb%d"%(rng.randi()%6),"arm%d"%a]
			Beast.CENTIPEDE,Beast.MAW:list=["arm%d"%a,"arm%d"%b]
			Beast.BAT:list=["leg%d"%a,"leg%d"%b]
			_:
				list=["paw%d"%a,"shin%d"%a] if rng.randf()<.55 else ["shin%d"%a,"paw%d"%a]
				if dead and strong:list=["arm%d"%a,"leg%d"%a]+list
				if critical:list.push_front("jaw")
				list+=["paw%d"%b,"shin%d"%b]
	else:
		var hit=z.feel.hit[0] if z.feel.has("hit") else -1
		var roll=rng.randf()
		var zone=0 if roll<.58 else (1 if roll<.82 else 2)
		if critical or hit==Body.HEAD:zone=2
		elif hit==Body.SHOULDER:zone=0
		elif hit==Body.KNEE and roll<.7 or grade=="blast" and roll<.45:zone=1
		var cut=rng.randf()+(.3 if strong else 0.)
		var arms=["hand%d"%a,"fore%d"%a,ARM[a]] if cut<.3 else ([FORE[a],ARM[a]] if cut<.65 else [ARM[a],FORE[a]])
		var legs=["leg%d"%a,"shin%d"%a] if cut>.72 else ["shin%d"%a,"leg%d"%a]
		var skull=["half%d"%a,"jaw"] if rng.randf()<.6 else ["jaw","half%d"%a]
		list=[arms+legs,legs+arms,skull+arms][zone]+[ARM[b],"shin%d"%b]
	for part in list:
		if fits(z,part,dead):return part
	return ""

func armless(z,i):return ARM[i] in z.lost or FORE[i] in z.lost

func fits(z,part,dead):
	if part in z.lost or not dead and z.lost.size()>=MOST:return false
	var what=part.rstrip("0123456789")
	var i=part.right(1).to_int()
	var node=node_of(z,what,i)
	if node==null or not node.visible:return false
	match what:
		"arm","fore","hand":
			if z.kind==8:return dead or z.lost.is_empty()
			if z.breed>9:return true
			if what!="arm" and FORE[i] in z.lost:return false
			# A crawler keeps one arm to pull itself along.
			return dead or not (z.crippled and what!="hand" and armless(z,1-i))
		"leg","shin":
			if z.breed>9:return dead or z.breed==Beast.BAT or not z.crippled
			# The legs carry the warning before a breed strikes.
			return dead or z.breed<0 and not (armless(z,0) and armless(z,1))
		"paw":return Beast.QUAD.has(z.breed) and z.arms[i].visible and (dead or not z.crippled)
		"half":return z.breed<10 and "half%d"%(1-i) not in z.lost
		"jaw":return z.breed<0 or Beast.QUAD.has(z.breed)
	return true

static func node_of(z,what,i):
	match what:
		"arm","fore","hand":return z.arms[i] if i<z.arms.size() else null
		"leg":return z.thighs[i] if i<z.thighs.size() else null
		"shin":return z.calves[i] if i<z.calves.size() and z.thighs[i].visible else null
		"paw","limb":return z.limbs[i] if i<z.limbs.size() else null
		"jaw":return z.head if z.breed<10 else (z.limbs[2] if z.limbs.size()>2 and z.head.visible else null)
		"head","half":return z.head
	return null

# Take one named part off. quiet rebuilds an old loss after a load.
func take(g,z,part,dir=Vector2.ZERO,grade="light",e="",quiet=false):
	if z.lost and not quiet and not z.feel.has("sever"):mend(g,z)
	var what=part.rstrip("0123456789")
	var i=part.right(1).to_int()
	var node=node_of(z,what,i)
	if node==null or not quiet and not node.visible:return false
	preload("res://old/crowd.gd").out(z)
	if z.flesh:
		z.flesh.part()
		z.flesh.follow()
	var ink=ink_of(g,e)
	var shape="clean" if ink=="ice" or grade in ["pierce","blade"] else "end"
	var store=g.arena.wreckage
	var piece=null
	var stump
	if what in ["fore","hand","half"] or what=="jaw" and z.breed<10:
		if not node.has_meta("salvage"):return false
		var id=node.get_meta("salvage")[1]+"#"+("!" if ink in ["char","dry"] else "")+(part if what=="half" else what)
		var off=mesh(store,id+"+")
		var keep=mesh(store,id+"-")
		if off==null or keep==null:return false
		var cut=keep.get_meta("cut")
		if not quiet:
			piece=MeshInstance3D.new()
			piece.mesh=off
			piece.set_meta("salvage",["body",id+"+"])
			g.level.add_child(piece)
			piece.global_transform=node.global_transform*Transform3D(Basis.IDENTITY,off.get_meta("shift"))
			var end=off.get_meta("cut")
			plug(store,piece,end[0],end[2],end[1]*.8,shape,ink)
		node.mesh=keep
		node.set_meta("salvage",["body",id+"-"])
		worn(node,piece,cut,off.get_meta("shift"))
		stump=plug(store,node,cut[0],cut[2],cut[1]*(.95 if what in ["fore","hand"] else .5),shape,ink)
	else:
		var side=i*2-1
		var wide=width(z,what)
		var root=Vector3(0,-.13,0) if what=="head" else Vector3.ZERO
		var out=Vector3(side*.3,-1,0)
		if what=="head":out=Vector3.UP
		elif what=="jaw":out=Vector3(0,-.6,1.)
		elif what=="limb" or what=="arm" and z.breed<10 and z.kind!=8:out=Vector3(1. if what=="arm" and i==1 or what=="limb" and i%2 else -1.,-.3,0)
		if not quiet:
			piece=node.duplicate()
			if z.flesh and not z.flesh.puppet:Flesh.reveal(piece)
			g.level.add_child(piece)
			piece.global_transform=node.global_transform
			if what not in ["limb","jaw"]:plug(store,piece,root,Vector3.DOWN if what=="head" else Vector3.UP,wide*.8,shape,ink)
		node.visible=false
		stump=plug(store,node.get_parent(),node.position+root,out,wide,shape,ink)
	mark(z,part,what,i)
	if z.flesh:z.flesh.lose(what,i)
	if quiet:return true
	var force=TABLE[grade][FORCE]
	var way=dir.rotated(rng.randf_range(-.55,.55))*force*rng.randf_range(.75,1.15)
	if part in ["hand0","fore0","arm0","half0"] or part in ["hand1","fore1","arm1","half1"]:
		way+=Vector2(cos(z.rotation.y),-sin(z.rotation.y))*(i*2-1)*1.3
	fling(g,piece,way,rng.randf_range(2.4,3.9)+force*.16,ink,e,Gore.tint(z))
	spurt(g,z,stump,way.normalized(),e)
	return true

func mark(z,part,what,i):
	if part not in z.lost:z.lost.append(part)
	if z.kind==8:z.crippled=true
	elif z.breed>9:
		if what in ["paw","shin"] or what=="limb" and z.lost.size()>1:z.crippled=true
	elif what in ["arm","fore"]:z.injured_arm=true
	elif what in ["leg","shin"]:
		z.crippled=true
		z.lost_leg=i
		z.feel.gait=0

# Shorter arms, shorter reach.
func short(z):
	return REACH[int(armless(z,0))+int(armless(z,1))] if z.kind<7 else 0.

# Hats and tools beyond the cut go with the piece, old stumps vanish.
func worn(node,piece,cut,shift):
	var limit=cut[0].dot(cut[2])
	for child in node.get_children():
		if not child is MeshInstance3D or not child.visible or child==piece:continue
		var plugged=child.has_meta("plug")
		var center=child.position if plugged else child.transform*child.get_aabb().get_center()
		if center.dot(cut[2])<limit:continue
		if piece and not plugged and child.has_meta("salvage"):
			var copy=child.duplicate()
			piece.add_child(copy)
			copy.position-=shift
		child.visible=false

static func width(z,what):
	if Beast.QUAD.has(z.breed):return Beast.QUAD[z.breed][3]*{"arm":.09,"leg":.12,"paw":.07,"shin":.075,"jaw":.06,"head":.15}.get(what,.08)
	return {"arm":.1,"leg":.11,"shin":.085,"head":.095}.get(what,.07) if z.kind!=8 else .065

# ---- walking on without it

# After a load the body is whole again: take off what z.lost names.
func mend(g,z):
	z.feel.sever={"at":g.flat(z),"left":0.}
	var list=z.lost
	z.lost=[]
	for part in list:
		if not take(g,z,part,Vector2.ZERO,"light","",true):z.lost.append(part)

func recall(z,foe):
	if foe.has("lost"):z.lost=foe.lost.duplicate()
	elif z.mutation<21 and z.kind<7:
		# Saves from before this file only knew a hidden arm and a hidden shin.
		for i in mini(2,foe.arms.size()):
			if not foe.arms[i]:z.lost.append(ARM[i])
		if z.lost_leg>=0:z.lost.append("shin%d"%z.lost_leg)

# Only called for bodies with something missing. Runs after every other pose.
func pose(g,z,dt):
	if not z.feel.has("sever"):mend(g,z)
	var sway=sin(z.clock)*z.stride_weight
	if z.kind==8:z.torso.rotation.z+=.1+.08*absf(sway)
	elif z.breed>9:limp(z)
	else:
		var left=armless(z,0)
		var right=armless(z,1)
		if left!=right:
			var side=-1. if left else 1.
			z.torso.rotation.z+=side*(.13+.1*absf(sway))
			z.torso.rotation.y+=side*.2*sway
			if not z.crippled:z.arms[int(left)].rotation.z-=side*(.2+.32*absf(sway))
		elif left:
			# Nothing left to grab with: it lunges with the head.
			var butt=sin(PI*clampf(z.swipe/.35,0.,1.))
			z.torso.rotation.x+=.16+.8*butt
			z.head.rotation.x+=.6*butt-.25
			z.torso.rotation.z+=.17*sway
		for part in z.lost:
			if part=="jaw":z.head.rotation.x-=.12+.05*sin(z.breath*2.)
			elif part.begins_with("half"):
				z.head.rotation.z+=.3 if part=="half1" else -.3
				z.torso.rotation.z+=.11*sin(z.clock*.53)
	trail(g,z,dt)

func limp(z):
	for part in z.lost:
		var side=1. if part.ends_with("1") else -1.
		if part.begins_with("paw") or part.begins_with("arm"):
			var dip=maxf(0.,sin(z.run_cycle+(PI if side>0. else 0.)))*z.stride_weight
			z.torso.rotation.x+=.09+.13*dip
			z.torso.rotation.z-=side*(.07+.08*dip)
		elif part.begins_with("shin") or part.begins_with("limb"):
			var dip=maxf(0.,sin(z.run_cycle+(PI if side<0. else 0.)))*z.stride_weight
			z.torso.rotation.x-=.06+.08*dip
			z.torso.rotation.z-=side*(.06+.08*dip)

func trail(g,z,dt):
	var s=z.feel.sever
	if s.left<=0. or g.blood==0:return
	s.left-=dt
	var p=g.flat(z)
	if p.distance_squared_to(s.at)<(.16 if z.crippled else .36):return
	s.at=p
	if g.sparks.size()>(80 if g.reduced else 230):return
	g.stain(p+Vector2.from_angle(rng.randf()*TAU)*.12,(.2 if z.crippled else .1)*(.7 if g.blood==1 else 1.)*rng.randf_range(.8,1.2),Gore.tint(z),7.)

# ---- the dead

func kill(g,z,p,dir,amount,critical,shatter,source):
	if z.kind==7:
		stripped(g,z,dir)
		return
	if not z.visible:return
	var grade=grade_of(source,shatter,amount)
	var row=TABLE[grade]
	var e=element(g,z,source)
	# Many deaths at once share the room that is left for flying parts.
	var free_room=1.-g.arena.wreckage.flying.size()/(74. if g.reduced else 188.)
	var tough=TOUGH if z.breed>9 or z.kind==6 else 1.
	if free_room>.3 and rng.randf()<(maxf(.7,row[BURST]) if e=="ice" and grade!="light" else row[BURST])*tough:
		burst(g,z,p,dir,grade,e)
		return
	var upright=z.breed<10 and z.kind<7 and not z.crippled and z.mutation!=27 and z.feel.has("end") and z.thighs[0].visible and z.thighs[1].visible
	if upright and rng.randf()<row[WAIST] and slice(g,z,dir,grade,e):return
	if upright and e!="ice" and walkers(g)<WALKERS and rng.randf()<row[DRAG]*(1. if z.breed<0 and z.mutation<21 else 0.) and halve(g,z,dir,grade,e):return
	if critical and z.kind!=8 and z.breed!=Beast.RATS and rng.randf()<HEADSHOT[int(grade!="light")]*tough:
		if take(g,z,"head",dir,grade,e) and upright and e in ["","shock"] and z.breed<0 and z.mutation<21 and walkers(g)<WALKERS and rng.randf()<STRAY:
			z.feel.stray={"t":0.,"len":rng.randf_range(.95,1.7),"turn":rng.randf_range(-1.5,1.5)}
		return
	if z.breed==Beast.RATS or rng.randf()>=row[TEAR]:return
	for k in 1+(rng.randi()%int(row[PARTS]) if free_room>.4 else 0):
		var part=choose(g,z,dir,false,grade,true)
		if part=="" or not take(g,z,part,dir.rotated(rng.randf_range(-.7,.7)),grade,e):break

func walkers(g):
	var n=0
	for z in g.fallen:n+=int(z.feel.has("stray") or z.feel.has("drag"))
	return n

# Everything comes apart at once.
func burst(g,z,p,dir,grade,e):
	if z.flesh:z.flesh.harden()
	var ink=ink_of(g,e)
	var tint=Gore.tint(z)
	var store=g.arena.wreckage
	var shape="clean" if ink=="ice" else "end"
	var force=TABLE[grade][FORCE]
	if z.breed<10 and z.kind!=8 and z.thighs[0].visible:plug(store,z.torso,Vector3(0,.02,0),Vector3.DOWN,.2,"gut",ink)
	if z.head.visible:plug(store,z.torso,z.head.position+Vector3(0,-.13,0),Vector3.UP,width(z,"head"),shape,ink)
	var pieces=[z.head]+z.arms+z.thighs+[z.torso]
	for i in pieces.size():
		var part=pieces[i]
		if not part.visible:continue
		if part!=z.torso and z.breed<10:
			plug(store,part,Vector3(0,-.13,0) if part==z.head else Vector3.ZERO,Vector3.DOWN if part==z.head else Vector3.UP,.08,shape,ink)
		part.reparent(g.level)
		var spread=Vector2.from_angle(i*2.4+dir.angle())
		fling(g,part,spread*rng.randf_range(.4,1.1)*force+dir*3.4,rng.randf_range(3.5,7.4),ink,e,tint)
	z.visible=false
	g.sound.warning("crack_ice" if e=="ice" else "gore_bone",p-g.flat(g.player),-11.,rng.randf_range(.75,.95))
	var wet=g.blood>0 and e!="ice"
	if wet:g.stain(p,1.19*(.6 if g.blood==1 else 1.),"4d1512",14.)
	var tones={"ice":["c9eef6","8cc6da"],"fire":["2b211d","ff8a23"],"acid":["b7dc46","73851c"]}.get(e,["6b1813","4d1512"] if g.blood else ["4d392f","6b5a4c"])
	for j in (8 if g.reduced or g.blood<2 else 22):
		var v=Vector2.from_angle(j*2.4)*rng.randf_range(.74,6.9)+dir*2.4
		g.particle(g.surface(p,1.1),g.world(v,rng.randf_range(1.55,5.8)),rng.randf_range(.08,.23),tones[int(j%3==0)],1.22,true)
		if wet and j%2:g.stain(p+v*.5,rng.randf_range(.11,.43),"541712",9.)

# A blade parts the body at the belt. The legs stand a moment, then fold.
func slice(g,z,dir,grade,e):
	var row=waist(g,z,e)
	if not row:return false
	var ink=ink_of(g,e)
	var store=g.arena.wreckage
	var lower=MeshInstance3D.new()
	lower.mesh=row[0]
	lower.set_meta("salvage",["body",row[2]+"+"])
	z.pivot.add_child(lower)
	lower.transform=Transform3D(Basis.from_scale(z.torso.scale),Vector3(0,.916,0))*Transform3D(Basis.IDENTITY,row[0].get_meta("shift"))
	var end=row[0].get_meta("cut")
	var stump=plug(store,lower,end[0],Vector3.UP,.2,"clean",ink)
	var cut=belt(g,z,row,ink)
	var upper=z.torso.duplicate()
	g.level.add_child(upper)
	upper.global_transform=z.torso.global_transform
	z.torso.visible=false
	fling(g,upper,dir.rotated(rng.randf_range(-.4,.4))*rng.randf_range(1.9,3.1),rng.randf_range(1.8,2.9),ink,e,Gore.tint(z))
	z.feel.end.style=Body.KNEES
	z.feel.end.len=Body.LENGTH[Body.KNEES]*rng.randf_range(1.,1.3)
	z.knock*=.12
	spurt(g,z,stump,dir,e)
	return cut!=null

# A blast takes the legs. What is left pulls itself on for a few metres.
func halve(g,z,dir,grade,e):
	var row=waist(g,z,e)
	if not row:return false
	var ink=ink_of(g,e)
	var tint=Gore.tint(z)
	var lower=MeshInstance3D.new()
	lower.mesh=row[0]
	lower.set_meta("salvage",["body",row[2]+"+"])
	g.level.add_child(lower)
	lower.global_transform=z.torso.global_transform*Transform3D(Basis.IDENTITY,row[0].get_meta("shift"))
	fling(g,lower,dir*rng.randf_range(2.,4.),rng.randf_range(2.6,4.6),ink,e,tint)
	for i in 2:
		var leg=z.thighs[i].duplicate()
		g.level.add_child(leg)
		leg.global_transform=z.thighs[i].global_transform
		plug(g.arena.wreckage,leg,Vector3.ZERO,Vector3.UP,.09,"end",ink)
		fling(g,leg,dir.rotated((i*2-1)*.7)*rng.randf_range(3.,5.4),rng.randf_range(3.,5.6),ink,e,tint)
		z.thighs[i].visible=false
	var stump=belt(g,z,row,ink)
	z.feel.drag={"t":0.,"len":rng.randf_range(2.4,3.6),"at":g.flat(z)}
	z.knock*=.3
	spurt(g,z,stump,dir,e)
	return true

# Lower mesh, upper mesh and the shared name of a torso cut at the belt.
func waist(g,z,e):
	if not z.torso.has_meta("salvage") or not Body.joint(z,z.torso,z.pivot):return []
	if z.flesh:z.flesh.harden()
	var id=z.torso.get_meta("salvage")[1]+"#"+("!" if ink_of(g,e) in ["char","dry"] else "")+"waist"
	var lower=mesh(g.arena.wreckage,id+"+")
	var upper=mesh(g.arena.wreckage,id+"-")
	return [lower,upper,id] if lower and upper else []

func belt(g,z,row,ink):
	z.torso.mesh=row[1]
	z.torso.set_meta("salvage",["body",row[2]+"-"])
	return plug(g.arena.wreckage,z.torso,row[1].get_meta("cut")[0],Vector3.DOWN,.2,"gut",ink)

# True while a body without a head or without legs still moves.
func last(g,z,dt):
	if z.feel.has("drag"):return drag(g,z,dt)
	var s=z.feel.stray
	s.t+=dt
	var u=s.t/s.len
	if u>=1. or not z.feel.has("end"):
		z.feel.erase("stray")
		if not z.feel.has("end"):return false
		var end=z.feel.end
		end.style=[Body.KNEES,Body.FACE,Body.DROP][rng.randi()%3]
		end.len=Body.LENGTH[end.style]*rng.randf_range(.92,1.12)
		end.from=g.feel.body.grab(z)
		end.p=g.flat(z)
		end.yaw=z.rotation.y
		z.knock=Vector2(sin(end.yaw),cos(end.yaw))*1.1
		return false
	z.rotation=Vector3(0,z.rotation.y+s.turn*dt,0)
	var pace=1.9*(1.-.65*u)
	var way=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	z.position=g.surface(g.resolve(g.flat(z)+(way*pace+z.knock*.3)*dt,.3))
	z.knock=z.knock.move_toward(Vector2.ZERO,dt*16.)
	z.animate(dt,pace,0.)
	z.torso.rotation.z+=.24*sin(s.t*8.)
	z.torso.rotation.x-=.25
	for i in 2:z.arms[i].rotation=Vector3(-1.9-.5*u+.45*sin(s.t*10.+i*2.),0,(i*2-1)*(.35+.25*sin(s.t*7.)))
	return true

func drag(g,z,dt):
	var s=z.feel.drag
	s.t+=dt
	var u=s.t/s.len
	var down=smoothstep(0.,.32,s.t)
	var strength=1.-smoothstep(.55,.95,u)
	var a=s.t*6.2
	var pull=maxf(0.,sin(a*2.))*strength*down
	var way=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	z.rotation.x=0.
	z.rotation.z=0.
	z.position=g.surface(g.resolve(g.flat(z)+(way*.95*pull+z.knock)*dt,.24))
	z.knock=z.knock.move_toward(Vector2.ZERO,dt*16.)
	z.pivot.position.y=-.69*down
	z.torso.position.y=.925+.03*pull
	z.torso.rotation=Vector3(lerpf(.5,1.36,down),.13*sin(a)*strength,-.12*sin(a)*strength)
	z.head.rotation=Vector3(lerpf(.15,-1.,strength),0,.35*(1.-strength))
	for i in 2:
		var side=i*2-1
		z.arms[i].rotation=Vector3(-2.1+.62*side*sin(a)*strength,.24*side,(.45+.3*(1.-strength))*side)
	var p=g.flat(z)
	if g.blood and p.distance_squared_to(s.at)>.05:
		s.at=p
		g.stain(p-way*.25,.27*(.65 if g.blood==1 else 1.),"4d1512",11.)
	if u>=1.:
		z.feel.erase("drag")
		z.fall=1.
		z.feel.end.still=0.
	return true

# ---- alphas keep their limbs and shed armour

func crack(g,z,dir,amount):
	var quarter=maxf(1.,z.vitality)*.25
	var was=z.feel.get("shell",ceili((z.health+amount)/quarter))
	z.feel.shell=ceili(z.health/quarter)
	if z.feel.shell<was:plates(g,z,dir,2 if g.reduced else 4)

func stripped(g,z,dir):
	for part in z.sockets+[z.guard]:
		if not is_instance_valid(part) or not part.visible:continue
		var piece=part.duplicate()
		g.level.add_child(piece)
		piece.global_transform=part.global_transform
		part.visible=false
		# A weak point torn off by the last hit leaves its hole on the body too.
		if part.has_meta("wound"):part.get_meta("wound").visible=true
		fling(g,piece,dir.rotated(rng.randf_range(-.9,.9))*rng.randf_range(2.4,5.),rng.randf_range(3.,5.6),"","","")
	plates(g,z,dir,4 if g.reduced else 8)

func plates(g,z,dir,count):
	var id=int(z.get_meta("boss",0))
	for i in count:
		var key="#horn" if i%2 else "#plate:%d"%id
		var node=MeshInstance3D.new()
		node.mesh=mesh(g.arena.wreckage,key)
		node.set_meta("salvage",["body",key])
		g.level.add_child(node)
		var out=Vector2.from_angle(rng.randf()*TAU)
		node.position=z.position+Vector3(out.x*.4,rng.randf_range(.9,1.5),out.y*.4)*z.scale.x
		node.scale=Vector3.ONE*rng.randf_range(.8,1.25)*minf(1.5,z.scale.x)
		fling(g,node,out*rng.randf_range(1.4,3.4)+dir*2.2,rng.randf_range(2.6,5.),"","","")
	g.sound.warning("metal",g.flat(z)-g.flat(g.player),-12.,.8)

# ---- flight, stumps and spray

func ink_of(g,e):return {"fire":"char","ice":"ice","acid":"acid"}.get(e,"raw" if g.blood else "dry")

func fling(g,node,push,rise,ink,e,tint):
	clothe(node,ink)
	g.arena.wreckage.launch(g,node,push,rise,0.,.16)
	var row=g.arena.wreckage.flying.back()
	if e=="shock":row[3]*=1.6
	var kind=e if e!="" else ("blood" if g.blood and ink=="raw" else "")
	if kind=="" or flights.size()>=(FLIGHTS/2 if g.reduced else FLIGHTS):return
	flights.append([row,kind,{"blood":.8,"fire":3.4,"ice":.3,"shock":2.6,"acid":2.4}[kind],0.,node.position,tint])

# The coat stays on the part when wreckage.gd stores it, and in the save.
func clothe(node,ink):
	if node is MeshInstance3D:
		var mat=coat(ink)
		node.material_overlay=null
		node.material_override=mat
		if node.has_meta("salvage"):
			var id=node.get_meta("salvage")[1]
			node.set_meta("salvage",["body",id,ink] if mat else ["body",id])
	for child in node.get_children():
		if child is Node3D:clothe(child,ink)

static func coat(ink):
	if ink not in ["char","ice","acid","dry"]:return null
	if not coats.has(ink):
		if ink=="dry":
			var plain=StandardMaterial3D.new()
			plain.vertex_color_use_as_albedo=true
			plain.vertex_color_is_srgb=true
			plain.albedo_color=Color(.5,.43,.39)
			plain.roughness=1.
			plain.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
			coats[ink]=plain
		else:
			var mat=ShaderMaterial.new()
			mat.shader=preload("res://old/remains.gdshader")
			mat.set_shader_parameter("mode",{"ice":0,"char":2,"acid":3}[ink])
			coats[ink]=mat
	return coats[ink]

func plug(store,parent,at,out,r,shape,ink):
	var id="#"+shape+":"+ink
	var node=MeshInstance3D.new()
	node.mesh=mesh(store,id)
	node.set_meta("salvage",["body",id])
	node.set_meta("plug",true)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	# Straight up is the one turn a quaternion cannot find, hence the nudge.
	var turn=Quaternion(Vector3.DOWN,(out.normalized()+Vector3(.03,0,.02)).normalized())
	node.transform=Transform3D(Basis(turn)*Basis.from_scale(Vector3.ONE*clampf(r,.03,.4)*10.),at)
	return node

func spurt(g,z,stump,way,e):
	var kind=e if e!="" else ("blood" if g.blood else "")
	var tint=Gore.tint(z)
	var at=stump.global_position
	var tone={"ice":"c9eef6","fire":"ff8a23","acid":"b7dc46"}.get(e,tint if g.blood else "4d392f")
	for k in (4 if g.reduced or g.blood<2 else 11):
		var v=Vector3(way.x*2.4,1.6,way.y*2.4)+Vector3(rng.randf_range(-1.6,1.6),rng.randf_range(-.4,2.4),rng.randf_range(-1.6,1.6))
		g.particle(at,v,rng.randf_range(.06,.15),tone,.75,true)
	if g.blood and e in ["","shock"]:g.stain(g.flat(z)+way*.4,rng.randf_range(.3,.46)*(.6 if g.blood==1 else 1.),tint,8.)
	g.sound.warning({"ice":"crack_ice","acid":"sizzle","fire":"sizzle"}.get(e,"gore_tear" if g.blood else "gore_limb"),g.flat(z)-g.flat(g.player),-12.,rng.randf_range(.8,1.1))
	if not z.feel.has("sever"):z.feel.sever={"at":g.flat(z),"left":0.}
	z.feel.sever.left=9. if e in ["","shock"] else 0.
	if kind=="" or spouts.size()>=(SPOUTS/2 if g.reduced else SPOUTS):return
	spouts.append([stump,0.,kind,tint])

func tick(g,dt):
	if not spouts and not flights:return
	beat-=dt
	var now=beat<=0.
	if now:beat=.09 if g.reduced or g.blood==1 else .045
	for i in range(spouts.size()-1,-1,-1):
		var row=spouts[i]
		row[1]+=dt
		if row[1]>LIFE[row[2]] or not is_instance_valid(row[0]) or not row[0].is_visible_in_tree():
			spouts.remove_at(i)
			continue
		if now:pump(g,row)
	for i in range(flights.size()-1,-1,-1):
		var row=flights[i]
		row[2]-=dt
		row[3]-=dt
		if row[2]<=0.:
			flights.remove_at(i)
			continue
		var f=row[0]
		var alive=is_instance_valid(f[0]) and not f[0].is_queued_for_deletion()
		if alive:
			row[4]=f[0].position
			# A shocked limb never comes to rest: every landing kicks it up again.
			if row[1]=="shock" and f[1].y<0. and f[1].y>-3. and f[0].position.y<f[5]+.12+g.arena.terrain.height(g.flat(f[0])):
				f[1]=Vector3(rng.randf_range(-.6,.6),-3.4,rng.randf_range(-.6,.6))
				f[3]=rng.randf_range(-17.,17.)
		if row[3]<=0.:drip(g,row,alive)

# Three hard beats of the heart, each weaker than the last.
func pump(g,row):
	var u=row[1]/LIFE[row[2]]
	var out=-row[0].global_basis.y.normalized()
	var at=row[0].global_position+out*.05
	match row[2]:
		"blood":
			var push=sin(row[1]*17.)
			if push<.05:return
			for k in (1 if g.reduced or g.blood==1 else 2):
				g.particle(at,out*(1.4+2.7*push)*(1.-.7*u)+Vector3(rng.randf_range(-.4,.4),.9*push,rng.randf_range(-.4,.4)),rng.randf_range(.045,.1)*(1.1-.4*u),row[3],.6,true)
		"fire":
			if rng.randf()<.14:g.pyro.smoke(at,.24,Vector3(-.4,1.1,.1))
			if rng.randf()<.2:g.particle(at,Vector3(rng.randf_range(-.3,.3),1.3,rng.randf_range(-.3,.3)),.03,"ff8a23",.5,false)
		"ice":g.particle(at,out*1.6+Vector3(rng.randf_range(-1.,1.),.8,rng.randf_range(-1.,1.)),rng.randf_range(.04,.09),"c9eef6",.9,true)
		"shock":
			if rng.randf()<.3:arc(g,at,.3)
			if g.blood and sin(row[1]*17.)>.3:g.particle(at,out*2.+Vector3.UP*.6,.07,row[3],.5,true)
		"acid":
			if rng.randf()<.26:g.particle(at,out*.4+Vector3(rng.randf_range(-.2,.2),0,rng.randf_range(-.2,.2)),rng.randf_range(.045,.08),"b7dc46",.8,true)

func drip(g,row,alive):
	var at=row[4]
	match row[1]:
		"blood":
			row[3]=.06
			if alive:g.particle(at,Vector3(0,.2,0),rng.randf_range(.04,.09),row[5],.5,true)
		"fire":
			row[3]=.24
			g.pyro.smoke(at+Vector3.UP*.1,.3,Vector3(-.4,1.2,.1))
		"ice":
			row[3]=.05
			g.particle(at,Vector3(rng.randf_range(-1.4,1.4),1.,rng.randf_range(-1.4,1.4)),.06,"dff6fb",.8,true)
		"shock":
			row[3]=rng.randf_range(.12,.3)
			arc(g,at+Vector3.UP*.08,.34)
		"acid":
			row[3]=.2
			g.particle(at+Vector3.UP*.1,Vector3(rng.randf_range(-.3,.3),.9,rng.randf_range(-.3,.3)),.05,"b7dc46",.5,true)

func arc(g,at,far):
	var tip=at+Vector3(rng.randf_range(-far,far),rng.randf_range(-.1,far),rng.randf_range(-far,far))
	g.beam(at,tip,.022,"9fe3ff",.08)

# ---- shared meshes: name -> mesh, kept with all other body parts
# "1arm1/3.0.2#fore+" is the piece cut off, "...#fore-" what stays, "#end:raw"
# a stump. "!" before the cut paints it dark. wreckage.gd rebuilds by name.

static func mesh(store,id):
	if Actor.models.has(id):return Actor.models[id]
	var at=id.rfind("#")
	if at==0:
		Actor.models[id]=shape(id.substr(1))
		return Actor.models[id]
	var source=store.actor_mesh(id.left(at))
	if source==null or source.get_surface_count()==0:return null
	var stem=id.left(id.length()-1)
	var pair=split(source,stem.substr(at+1))
	if not pair:return null
	Actor.models[stem+"+"]=pair[0]
	Actor.models[stem+"-"]=pair[1]
	return Actor.models[id]

# Where a cut goes. The first value points at the side that comes off.
static func plane(tag,box):
	match tag:
		"fore","hand":
			var axis=Vector3(0,-1,.12 if tag=="fore" else 0.).normalized()
			return [axis,axis.dot(Vector3(0,box.position.y*(.46 if tag=="fore" else .77),0))]
		"waist":
			var axis=Vector3(.08,-1,0).normalized()
			return [axis,axis.dot(Vector3(0,.22,0))]
	# Heads differ in size, so the cut is measured in shares of the skull.
	var tilt={"jaw":Vector3(0,-1,.55),"half0":Vector3(-.8,.62,.12),"half1":Vector3(.8,.62,.12)}[tag]
	var level=.97 if tag=="jaw" else .1
	var half=(box.size*.5).max(Vector3.ONE*.01)
	var lean=tilt/half
	var long=lean.length()
	return [lean/long,(lean.dot(box.get_center())+level)/long]

static func split(source,tag):
	var dark=tag.begins_with("!")
	var arrays=source.surface_get_arrays(0)
	if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX]==null or arrays[Mesh.ARRAY_COLOR]==null or arrays[Mesh.ARRAY_INDEX]!=null:return []
	var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var c:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	if v.is_empty() or v.size()%3:return []
	var box:=AABB(v[0],Vector3.ZERO)
	for p in v:box=box.expand(p)
	var cut=plane(tag.trim_prefix("!"),box)
	var axis:Vector3=cut[0]
	var limit:float=cut[1]
	# 0 comes off, 1 stays
	var vs=[PackedVector3Array(),PackedVector3Array()]
	var ns=[PackedVector3Array(),PackedVector3Array()]
	var cs=[PackedColorArray(),PackedColorArray()]
	var seam:=PackedVector3Array()
	for i in range(0,v.size(),3):
		var d=[axis.dot(v[i])-limit,axis.dot(v[i+1])-limit,axis.dot(v[i+2])-limit]
		var out0:bool=d[0]>=0.
		var out1:bool=d[1]>=0.
		var out2:bool=d[2]>=0.
		if out0==out1 and out1==out2:
			var to=0 if out0 else 1
			for k in 3:
				vs[to].push_back(v[i+k])
				ns[to].push_back(n[i+k])
				cs[to].push_back(c[i+k])
			continue
		# One corner stands alone, the other two share a side.
		var one:int=0 if out1==out2 else (1 if out0==out2 else 2)
		var two:int=(one+1)%3
		var three:int=(one+2)%3
		var s:float=d[one]/(d[one]-d[two])
		var t:float=d[one]/(d[one]-d[three])
		var a:Vector3=v[i+one]
		var p:Vector3=a.lerp(v[i+two],s)
		var q:Vector3=a.lerp(v[i+three],t)
		var cp:Color=c[i+one].lerp(c[i+two],s)
		var cq:Color=c[i+one].lerp(c[i+three],t)
		var lone:=0 if d[one]>=0. else 1
		var normal:Vector3=n[i+one]
		vs[lone].append_array(PackedVector3Array([a,p,q]))
		ns[lone].append_array(PackedVector3Array([normal,normal,normal]))
		cs[lone].append_array(PackedColorArray([c[i+one],cp,cq]))
		vs[1-lone].append_array(PackedVector3Array([p,v[i+two],v[i+three],p,v[i+three],q]))
		ns[1-lone].append_array(PackedVector3Array([normal,normal,normal,normal,normal,normal]))
		cs[1-lone].append_array(PackedColorArray([cp,c[i+two],c[i+three],cp,c[i+three],cq]))
		seam.push_back(p)
		seam.push_back(q)
	if vs[0].is_empty() or vs[1].is_empty() or seam.is_empty():return []
	var center:=Vector3.ZERO
	for p in seam:center+=p
	center/=seam.size()
	var wide:=0.
	for p in seam:wide+=p.distance_to(center)
	wide=clampf(wide/seam.size(),.04,.3)
	# Close both open ends with flesh.
	var core:=Color("231714" if dark else "4d0f0d")
	var rim:=Color("38281f" if dark else "8e2a1f")
	for i in range(0,seam.size(),2):
		var p:Vector3=seam[i]
		var q:Vector3=seam[i+1]
		if (q-center).cross(p-center).dot(axis)<0.:
			var swap:=p
			p=q
			q=swap
		# center, p, q faces along the axis, so it closes the part that stays.
		vs[1].append_array(PackedVector3Array([center,p,q]))
		ns[1].append_array(PackedVector3Array([axis,axis,axis]))
		cs[1].append_array(PackedColorArray([core,rim,rim]))
		vs[0].append_array(PackedVector3Array([center,q,p]))
		ns[0].append_array(PackedVector3Array([-axis,-axis,-axis]))
		cs[0].append_array(PackedColorArray([core,rim,rim]))
	# The loose part turns about its own middle.
	var span:=AABB(vs[0][0],Vector3.ZERO)
	for p in vs[0]:span=span.expand(p)
	var shift:=span.get_center()
	vs[0]=Transform3D(Basis.IDENTITY,-shift)*vs[0]
	var made=[]
	for k in 2:
		var g=Geo.new()
		g.vertices=vs[k]
		g.normals=ns[k]
		g.colors=cs[k]
		var m=bake(g,Geo.Paint.HOST)
		m.surface_set_material(0,source.surface_get_material(0))
		made.append(m)
	made[0].set_meta("cut",[center-shift,wide,-axis])
	made[0].set_meta("shift",shift)
	made[1].set_meta("cut",[center,wide,axis])
	return made

static func bake(g,paint):
	if g.ops:g.work()
	var m=ArrayMesh.new()
	g._fill(m,paint)
	return m

# Drawn for a stump .1 wide, open end down.
static func shape(id):
	var g=Geo.new()
	var row=id.split(":")
	var key=row[1] if row.size()>1 else "raw"
	if row[0]=="horn":
		var bone="d7be91"
		g.rod(Vector3(0,-.2,0),Vector3(.03,.02,.02),.075,bone,.72,7)
		g.rod(Vector3(.03,.02,.02),Vector3(.11,.24,.05),.054,Color(bone).lightened(.1),.05,7)
		g.solid(Vector3(0,-.21,0),Vector3(.17,.05,.17),"5b2018",.8,Vector3(.1,0,.1),7)
		return bake(g,Geo.Paint.MUTATION)
	if row[0]=="plate":
		var tint=preload("res://old/alpha_rig.gd").PAINT[clampi(key.to_int(),0,43)]
		g.solid(Vector3.ZERO,Vector3(.36,.06,.27),tint,.86,Vector3(.08,0,.1),6)
		g.solid(Vector3(.05,.035,-.02),Vector3(.2,.04,.17),Color(tint).darkened(.2),.7,Vector3(.05,.4,.08),5)
		for s in [-1,1]:g.solid(Vector3(.12*s,.045,.06),Vector3.ONE*.036,"77776f",.7,Vector3.ZERO,6)
		g.solid(Vector3(-.15,-.01,.1),Vector3(.12,.05,.09),"393940",.3,Vector3(.4,.6,0),4)
		return bake(g,Geo.Paint.MACHINE)
	var ink=INK.get(key,INK["raw"])
	match row[0]:
		"clean":
			g.solid(Vector3(0,-.006,0),Vector3(.2,.035,.2),ink[0],.95,Vector3.ZERO,9)
			g.solid(Vector3(0,-.026,0),Vector3(.15,.014,.15),ink[3],1.,Vector3.ZERO,9)
			g.rod(Vector3(.004,.01,0),Vector3(.007,-.05,.003),.037,ink[2],1.,7)
			g.solid(Vector3(.007,-.052,.003),Vector3(.036,.012,.036),ink[1],1.,Vector3.ZERO,6)
		"end":
			g.solid(Vector3(0,-.012,0),Vector3(.2,.07,.2),ink[0],1.1,Vector3(.08,0,-.06),7)
			g.solid(Vector3(.01,-.045,.01),Vector3(.13,.03,.12),ink[1],1.1,Vector3(-.1,.5,.08),6)
			g.rod(Vector3(.01,-.02,0),Vector3(.022,-.15,.014),.032,ink[2],.8,6)
			g.rod(Vector3(.022,-.14,.014),Vector3(.045,-.2,.0),.024,Color(ink[2]).lightened(.08),.15,5)
			for i in 7:
				var a=i*TAU/7.+.3
				var long=.05+.09*absf(sin(i*2.3))
				var from=Vector3(cos(a)*.08,-.025,sin(a)*.08)
				g.rod(from,from+Vector3(cos(a)*.025,-long,sin(a)*.025),.028,ink[3] if i%2 else ink[0],.12,4)
		"gut":
			g.solid(Vector3(0,-.012,0),Vector3(.23,.07,.17),ink[0],1.06,Vector3(.05,0,-.05),9)
			g.solid(Vector3(0,-.045,0),Vector3(.17,.04,.12),ink[1],1.1,Vector3(-.05,.4,.06),8)
			for j in 4:g.solid(Vector3(.004*j,-.05-.032*j,-.045-.004*j),Vector3(.034,.024,.034),ink[2],.8,Vector3(.1*j,.3*j,0),6)
			for i in 5:
				var x=-.07+.035*i
				var from=Vector3(x,-.04,.02+.02*sin(i*2.1))
				var knee=from+Vector3(.02*cos(i*1.9),-.07-.03*(i%3),.02)
				g.rod(from,knee,.019,ink[3] if i%2 else ink[0],.95,6)
				g.rod(knee,knee+Vector3(.03*sin(i*2.7),-.05-.035*((i+1)%3),-.01),.017,ink[3],.5,6)
			for i in 6:
				var a=i*TAU/6.
				var from=Vector3(cos(a)*.1,-.02,sin(a)*.07)
				g.rod(from,from+Vector3(cos(a)*.01,-.04-.03*(i%2),0),.022,ink[0],.1,4)
	match key:
		"ice":
			for i in 5:
				var a=i*2.4
				var from=Vector3(cos(a)*.06,-.02,sin(a)*.06)
				g.rod(from,from+Vector3(cos(a)*.03,-.08-.04*(i%2),sin(a)*.03),.024,ink[3] if i%2 else ink[2],.05,4)
		"acid":
			for i in 4:
				var a=i*1.9
				var from=Vector3(cos(a)*.07,-.03,sin(a)*.07)
				var to=from+Vector3(.01,-.1-.05*(i%3),.005)
				g.rod(from,to,.014,ink[3],.7,5)
				g.solid(to,Vector3(.034,.045,.034),ink[3],.6,Vector3.ZERO,6)
		"char":
			for i in 4:
				var a=i*2.1+.4
				g.solid(Vector3(cos(a)*.07,-.05,sin(a)*.07),Vector3.ONE*.022,"ff7a2a" if i%2 else "c2441a",.6,Vector3(.3,i,.2),5)
	return bake(g,Geo.Paint.MUTATION)
