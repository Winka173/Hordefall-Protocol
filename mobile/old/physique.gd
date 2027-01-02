extends RefCounted
# Sixteen bodies, one for each class: how tall, how fat, how wide, how it holds
# itself. The clothes of attire.gd and everything found on the way are drawn for
# one plain body and bent to these numbers while the mesh is made, so a belly
# carries its plates and pouches. Nothing here is worked out again during play.
# Pictures only: speed, hit width and the line of a shot never read this file.
#
#   tall    height of the whole body, the gun keeps its own size
#   trunk   rows from the hips up: height, width, front depth, back depth
#   arms    thickness of the right and the left arm
#   legs    thickness at the hip, the knee and the foot
#   hips    how far apart the legs begin
#   head    size of the head, neck moves it
#   hold    how far the gun is pushed away from a big chest
#   back    how far things on the back hang behind the pack of the class
#   bulk    how much higher a roll goes, so that the load clears the ground
#   crown   metres that stand up over a tall man, for the camera of the menu
#   gait    stoop, sink, feet apart, waddle
const PLAIN={"tall":1.,"trunk":[],"arms":[1.,1.],"legs":[1.,1.,1.],"hips":1.,"head":1.,"neck":Vector3.ZERO,"hold":Vector3.ZERO,"back":0.,"bulk":0.,"crown":0.,"gait":[0.,0.,0.,0.]}
const BODY=[
	# ASSAULT: the measure of all others, square and fit.
	{"tall":1.02,"trunk":[[0.,1.08,1.04,1.02],[.3,1.06,1.06,1.02],[.55,1.2,1.12,1.04]],"arms":[1.2,1.2],"legs":[1.1,1.08,1.04],"hips":1.05,"hold":Vector3(0,0,.03),"back":.16,"bulk":.1,"gait":[.04,.02,.05,.01]},
	# ENGINEER: short and sturdy under the crane.
	{"tall":.97,"trunk":[[0.,1.16,1.12,1.05],[.25,1.18,1.2,1.05],[.55,1.14,1.1,1.]],"arms":[1.12,1.],"legs":[1.16,1.14,1.1],"hips":1.08,"hold":Vector3(0,0,.03),"back":.12,"bulk":.2,"gait":[.03,.01,.03,.02]},
	# DRONE OPERATOR: a slip of a body below a wide machine.
	{"tall":.97,"trunk":[[0.,.86,.88,.9],[.55,.82,.86,.9]],"arms":[.84,.84],"legs":[.86,.86,.95],"hips":.9,"back":.06,"bulk":.35,"crown":.2,"gait":[.0,0.,0.,0.]},
	# COMMANDER: tall and straight, a wall of a coat.
	{"tall":1.08,"trunk":[[0.,1.08,1.04,1.04],[.3,1.06,1.06,1.04],[.56,1.2,1.1,1.06]],"arms":[1.1,1.1],"legs":[1.,1.,1.05],"back":.04,"bulk":.3,"crown":.65,"gait":[-.07,0.,0.,-.01]},
	# JUGGERNAUT: more wall than man, with a small head sunk into it.
	{"tall":1.1,"trunk":[[0.,1.36,1.34,1.2],[.3,1.36,1.36,1.24],[.56,1.38,1.3,1.24],[.7,1.24,1.24,1.2]],"arms":[1.46,1.46],"legs":[1.44,1.36,1.22],"hips":1.24,"head":.82,"neck":Vector3(0,-.055,.04),"hold":Vector3(-.03,-.01,.1),"back":.24,"bulk":.15,"gait":[.04,.03,.06,.07]},
	# MUTANT: bent double under one grown arm and its spines.
	{"tall":1.02,"trunk":[[0.,.94,.94,1.],[.25,.96,.96,1.1],[.55,1.22,1.12,1.24]],"arms":[1.55,.94],"legs":[1.06,.92,1.1],"hips":1.05,"neck":Vector3(.04,-.05,.09),"hold":Vector3(0,.03,.06),"back":.12,"gait":[.36,.07,.06,.06]},
	# SNIPER: long and thin in a ragged cape.
	{"tall":1.1,"trunk":[[0.,.86,.88,.9],[.55,.82,.88,.9]],"arms":[.82,.82],"legs":[.84,.82,.92],"hips":.9,"head":.94,"back":.12,"bulk":.25,"crown":.4,"gait":[.05,0.,0.,0.]},
	# DEMOLITIONIST: a ball of padding.
	{"tall":.94,"trunk":[[-.1,1.6,1.66,1.5],[.08,1.8,2.04,1.7],[.25,1.78,2.12,1.74],[.42,1.4,1.62,1.5],[.62,1.04,1.18,1.2]],"arms":[1.2,1.2],"legs":[1.46,1.24,1.12],"hips":1.26,"head":1.06,"neck":Vector3(0,-.02,.02),"hold":Vector3(-.03,.05,.145),"back":.26,"bulk":.2,"gait":[-.05,.02,.06,.1]},
	# MEDIC: light on the feet, the cross does the talking.
	{"tall":.98,"trunk":[[0.,.9,.94,.96],[.3,.86,.94,.96],[.55,.92,.98,1.]],"arms":[.88,.88],"legs":[.9,.88,.98],"hips":.96,"back":.1,"bulk":.15,"gait":[.04,0.,0.,0.]},
	# BERSERKER: a wedge of muscle on narrow hips.
	{"tall":1.08,"trunk":[[0.,1.,1.02,1.],[.22,1.,1.04,1.02],[.4,1.24,1.18,1.12],[.56,1.36,1.22,1.18],[.7,1.3,1.2,1.2]],"arms":[1.5,1.5],"legs":[1.16,1.06,1.08],"hips":1.08,"head":.96,"neck":Vector3(0,-.02,.03),"hold":Vector3(-.02,0,.07),"back":.06,"bulk":.2,"crown":.25,"gait":[.12,.04,.07,.05]},
	# NECROMANCER: skin and bone over a bell of cloth.
	{"tall":1.06,"trunk":[[0.,.86,.86,.88],[.55,.8,.84,.86]],"arms":[.86,.86],"legs":[.8,.8,.9],"hips":.88,"neck":Vector3(0,0,.03),"back":.08,"bulk":.35,"crown":.55,"gait":[.15,0.,0.,-.02]},
	# ALCHEMIST: all belly, narrow shoulders.
	{"tall":.94,"trunk":[[-.1,1.24,1.36,1.1],[.1,1.36,1.84,1.12],[.25,1.32,1.84,1.1],[.42,1.06,1.34,1.02],[.6,.92,1.,.96]],"arms":[.94,.94],"legs":[1.14,1.04,1.08],"hips":1.12,"head":1.04,"hold":Vector3(-.02,.03,.11),"back":.38,"bulk":.2,"gait":[-.09,.01,.04,.08]},
	# PHANTOM: a thin low shadow.
	{"tall":.98,"trunk":[[0.,.8,.82,.84],[.55,.8,.84,.86]],"arms":[.76,.76],"legs":[.8,.78,.88],"hips":.9,"head":.94,"gait":[.2,.13,.05,0.]},
	# TECHNOMANCER: upright between two towers.
	{"tall":1.02,"trunk":[[0.,.96,.98,1.],[.55,1.04,1.04,1.04]],"arms":[1.04,1.04],"legs":[.96,.96,1.04],"back":.08,"bulk":.35,"crown":.35,"gait":[-.02,0.,.01,0.]},
	# SCAVENGER: small and bent under a house of junk.
	{"tall":.86,"trunk":[[0.,1.04,1.06,1.],[.3,1.02,1.1,1.],[.55,.94,1.,1.]],"arms":[.98,.98],"legs":[1.04,1.04,1.2],"head":1.12,"neck":Vector3(0,-.01,.05),"back":.42,"bulk":.25,"gait":[.24,.03,.03,.05]},
	# GAMBLER: lean, leaning back, all hat and coat.
	{"tall":1.06,"trunk":[[0.,.86,.88,.88],[.3,.82,.86,.86],[.56,.9,.92,.9]],"arms":[.88,.88],"legs":[.84,.84,.96],"hips":.9,"head":.98,"back":.04,"bulk":.1,"gait":[-.08,0.,0.,.03]}]

static func row(id):
	if id[0]!="j":return PLAIN
	var i=id.substr(1).to_int()
	return PLAIN.merged(BODY[i],true) if i<BODY.size() else PLAIN

# Sets the bones of a body to its build. Called when a body puts clothes on.
static func shape(a,id):
	var b=row(id)
	a.tall=b.tall
	a.hold=b.hold
	a.bulk=b.bulk
	a.behind=b.back
	a.crown=b.crown
	a.girth=ring(b.trunk,.22).x
	a.stoop=b.gait[0]
	a.sink=b.gait[1]
	a.splay=b.gait[2]
	a.waddle=b.gait[3]
	var at=ring(b.trunk,.533)
	var belly=ring(b.trunk,.25)
	# Hands that work in front of the body stay outside of this.
	a.belly=Vector2(.23*belly.x,.19*belly.y) if belly.y>1.3 else Vector2.ZERO
	a.pivot.scale=Vector3.ONE*b.tall
	a.head.position=Vector3(0,.805,.067)+b.neck
	a.head.scale=Vector3(.91,.94,.92)*b.head
	for i in 2:
		a.arms[i].position=Vector3((i*2-1)*.285*at.x,.533,.22*maxf(0.,at.y-1.))
		a.thighs[i].position.x=(i*2-1)*.143*b.hips
	a.strap()

static func ring(rows,y):
	if rows.is_empty():return Vector3.ONE
	var last=rows[0]
	for r in rows:
		if y<=r[0]:
			var k=clampf((y-last[0])/maxf(.001,r[0]-last[0]),0.,1.)
			return Vector3(lerpf(last[1],r[1],k),lerpf(last[2],r[2],k),lerpf(last[3],r[3],k))
		last=r
	return Vector3(last[1],last[2],last[3])

# Bends one freshly drawn layer of a bone to the body of the class.
static func fit(g,id,bone,key):
	if id[0]!="j" or bone=="head":return
	var b=row(id)
	var v=g.vertices
	if v.is_empty():return
	if bone=="torso":
		if key.begins_with("pack"):return
		if key.begins_with("set") or key.begins_with("frame"):
			g.vertices=Transform3D(Basis.IDENTITY,Vector3(0,0,-b.back))*v
			return
		for i in v.size():
			var p=v[i]
			var k=ring(b.trunk,p.y)
			v[i]=Vector3(p.x*k.x,p.y,p.z*(k.y if p.z>0. else k.z))
	else:
		var side=bone.right(1).to_int()
		var thick=b.arms[side]
		var legs=b.legs
		match bone.left(-1):
			"upper":
				for i in v.size():v[i]*=Vector3(thick,1.,thick)
			"fore":
				# The hand has to fit the gun, so the arm thins out to the wrist.
				for i in v.size():
					var k=lerpf(thick,1.,smoothstep(-.2,-.3,v[i].y))
					v[i]*=Vector3(k,1.,k)
			"thigh":
				for i in v.size():
					var k=lerpf(legs[0],legs[1],clampf(-v[i].y/.443,0.,1.))
					v[i]*=Vector3(k,1.,k)
			"calf":
				for i in v.size():
					var k=lerpf(legs[1],legs[2],clampf(-v[i].y/.4,0.,1.))
					v[i]*=Vector3(k,1.,k)
	var n=g.normals
	for i in range(0,v.size(),3):
		var face=(v[i+2]-v[i]).cross(v[i+1]-v[i]).normalized()
		n[i]=face
		n[i+1]=face
		n[i+2]=face
	g.vertices=v
	g.normals=n
