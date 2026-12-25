extends RefCounted
# Two-bone arms for every kind 0 body: hero, allies, survivors, previews.
#
#   arms[i]   upper arm, at the shoulder, mesh runs along local -Y for UPPER
#   fores[i]  forearm and hand, child of arms[i], mesh runs along -Y for LOWER;
#             the palm looks along local +Z
#   i=0 is the anatomical RIGHT hand (x<0 when facing +Z) and holds the trigger,
#   i=1 is the LEFT hand: foregrip, reloads and throws
#
# Hands stay on the gun unless something claims them:
#   hold(a,i,point,blend,node,palm)  move hand i to `point` over `blend` seconds.
#       `point` is local to `node` (torso when null). Call it every frame to
#       animate the point: only the first call starts a blend.
#       `palm` is the direction the palm faces, in the same space.
#   release(a,i,blend)               hand goes back to the gun.
#   held(a,i)                        true while the hand is claimed.
#   where(a,i)                       hand centre in torso space right now.
#   grip(a,i)                        where the gun wants that hand, torso space.
#   rest(a)                          gun transform in torso space, no recoil.
# Never write arms[i].rotation for kind 0: solve() overwrites it each animate().
const UPPER=.34
const LOWER=.36
const REACH=.685
const STRETCH=1.13

static func fresh():
	return {"on":false,"node":null,"at":Vector3.ZERO,"palm":null,"from":Vector3.ZERO,"blend":0.,"rate":8.,"last":Vector3.ZERO,"set":false}

static func hold(a,i,point,blend=.12,node=null,palm=null):
	var h=a.hands[i]
	if not h.on:start(h,blend)
	h.on=true
	h.node=node
	h.at=point
	h.palm=palm

static func release(a,i,blend=.12):
	var h=a.hands[i]
	if not h.on:return
	h.on=false
	start(h,blend)

static func start(h,blend):
	h.from=h.last
	h.blend=1. if blend>0. and h.set else 0.
	h.rate=1./maxf(.01,blend)

static func held(a,i):return a.hands[i].on
static func where(a,i):return a.hands[i].last
static func grip(a,i):return a.weapon.transform*a.grips[i]

static func local(a,node):
	# Transform of a descendant of torso, without waiting for the scene tree.
	var t=Transform3D.IDENTITY
	while node and node!=a.torso:
		t=node.transform*t
		node=node.get_parent_node_3d()
	return t

# How far the chest turns away from the gun, where the gun is anchored in torso
# space, inward yaw and pitch.
const STANCE={
	"long":[-.56,Vector3(-.155,.475,.135),-.115,0.],
	"hip":[-.5,Vector3(-.21,.315,.12),-.13,-.015],
	"side":[-.12,Vector3(-.035,.452,.40),0.,0.],
	"tube":[-.3,Vector3(-.262,.7,.02),-.06,0.]}

static func rest(a):
	return place(a,0.,0.,0.,Vector3.ZERO)

static func place(a,pitch,yaw,roll,shift):
	var s=STANCE[a.stance]
	var level=(a.pivot.basis*a.torso.basis).orthonormalized().inverse()
	# A gun keeps its size in the hands of a giant and rests outside of a big chest.
	var basis=(level*Basis.from_euler(Vector3(pitch+s[3],yaw-s[2],roll))).scaled(Vector3.ONE/a.tall)
	return Transform3D(basis,s[1]+a.hold*(Vector3(1.8,1,1.5) if a.stance=="hip" else Vector3.ONE)-basis*a.anchor+basis*shift)

static func solve(a,dt):
	for i in 2:
		var h=a.hands[i]
		var side=2*i-1
		var target
		var palm=null
		if h.on:
			var t=local(a,h.node) if h.node else Transform3D.IDENTITY
			target=t*h.at
			if h.palm!=null:palm=t.basis*h.palm
		else:
			target=grip(a,i)
			palm=a.weapon.transform.basis*a.palms[i]
		h.blend=maxf(0.,h.blend-dt*h.rate) if dt>0. else 0.
		if h.blend>0.:target=target.lerp(h.from,smoothstep(0.,1.,h.blend))
		if a.belly.x>0. and h.on and target.y<.42 and target.z>-.1:
			# Working hands go round a belly, not through it.
			var deep=Vector2(target.x/a.belly.x,target.z/a.belly.y).length()
			if deep<1.:
				var out=1./maxf(.2,deep)
				target.x*=out
				target.z*=out
		h.last=target
		h.set=true
		if palm==null:palm=Vector3(-side,0,.2)
		bend(a,i,side,target,palm)

static func bend(a,i,side,target,palm):
	var root=a.arms[i].position
	var d=target-root
	var dir=d.normalized()
	# A long foregrip may stretch the arm a little. Beyond that the hand slips.
	var k=clampf(d.length()/REACH,1.,STRETCH if a.belly.x<=0. else 1.2)
	var u=UPPER*k
	var l=LOWER*k
	var reach=clampf(d.length(),.1,(u+l)*.996)
	var along=(u*u+reach*reach-l*l)/(2.*reach)
	# Elbows stand out from a big belly instead of sinking into it.
	var pole=Vector3(side*(.62+2.4*a.belly.x),-.86+.9*a.belly.x,-.2).slide(dir).normalized()
	var elbow=root+dir*along+pole*sqrt(maxf(0.,u*u-along*along))
	var hand=root+dir*reach
	var upper=limb(elbow-root,-pole)
	var fore=limb(hand-elbow,palm)
	a.arms[i].transform=Transform3D(upper*Basis.from_scale(Vector3(1,k,1)),root)
	# The parent stretches along its own length, so undo that first.
	a.fores[i].transform=Transform3D(Basis.from_scale(Vector3(1,1./k,1))*upper.inverse()*fore*Basis.from_scale(Vector3(1,k,1)),Vector3(0,-UPPER,0))

static func limb(along,face):
	var y=-along.normalized()
	var z=face.slide(y)
	if z.length_squared()<.0001:z=Vector3.FORWARD.slide(y)
	z=z.normalized()
	return Basis(y.cross(z),y,z)
