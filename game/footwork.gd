extends RefCounted
# What the upright bodies of actor.gd share: feet that stay where they are put,
# a spring that lets the trunk hang behind a start, a stop, a turn or a hit,
# and the blows of the infected. Pictures only: damage, reach and speed are decided in
# main.gd and never read this file. The walk itself is in actor.gd,
# where its own variables are quick to reach.
const THIGH=.443
const SHIN=.504
const HIP=.937
# Share of a step that a foot spends on the ground, by kind. The rest is lift.
const GROUND=[.36,.62,.56,.52,.64,.6,.68,.7]

# ---- legs

# Where a foot is: x ahead of the hip, y above the ground. While it stands it
# moves back exactly as fast as the body moves on, so it never slides.
static func foot(phase:float,ground:float,reach:float,high:float)->Vector2:
	if phase<ground:return Vector2(reach*(1.-2.*phase/ground),0.)
	var u=(phase-ground)/(1.-ground)
	return Vector2(reach*(2.*u*u*(3.-2.*u)-1.),high*sin(PI*u))

static func reach(speed:float,ground:float)->float:return speed*ground*PI/(2.7+speed*2.43)

# Two bones from the hip to a point `ahead`, `down` and `side` of it.
static func leg(thigh:Node3D,calf:Node3D,ahead:float,down:float,side:float)->void:
	var n:=clampf(sqrt(ahead*ahead+down*down),.3,.944)
	var knee:=acos(clampf((n*n-.450265)/.446544,-1.,1.))
	thigh.rotation=Vector3(-atan2(ahead,down)-atan2(SHIN*sin(knee),THIGH+SHIN*cos(knee)),0.,atan2(side,down))
	calf.rotation=Vector3(knee,0.,0.)

# ---- the spring

# actor.lag is a small turn of the trunk (pitch, yaw, roll) that always comes home.
static func kick(a,v):a.lag_v=(a.lag_v+v).limit_length(7.5)

# ---- blows

enum {MAUL,LUNGE,SLAM,RAKE,SWING,RETCH,SNATCH,BUTT}
# The hand lands at .18 s, when main.gd deals the damage.
const HIT=.18
const LAST=[.74,.72,.86,.74,.76,.74,.8,.66]
# Seconds and shape of the way there (0 even, 1 fast then slow, 2 slow then
# fast), then: trunk pitch, yaw, roll, head pitch, yaw, leading arm pitch,
# turn, spread, other arm pitch, turn, spread, how low, how far ahead.
const BLOWS=[
	# Both hands out wide, grab, pull in and chew twice.
	[[.11,1,.08,0,0,-.62,0,-1.8,.45,.6,-1.7,.45,.6,.03,-.09],[.18,2,.66,0,0,-.25,0,-1.95,-.15,.1,-1.9,-.15,.1,.1,.26],[.23,1,.8,.05,.06,.3,.1,-1.9,-.42,0,-1.8,-.42,0,.14,.32],[.31,0,.55,-.06,-.08,-.4,-.2,-1.75,-.4,0,-1.7,-.4,0,.09,.2],[.39,2,.76,.04,.05,.28,.15,-1.85,-.42,0,-1.8,-.42,0,.12,.26],[.5,0,.5,0,0,-.2,0,-1.2,-.1,.1,-1.2,-.1,.1,.05,.1]],
	# Low, arms back, then the whole body goes in.
	[[.11,1,.74,.1,0,-.75,0,.55,0,.4,.4,0,.4,.24,-.14],[.18,2,.95,0,0,-.85,0,-2.35,.1,.15,-2.2,.1,.15,.03,.42],[.24,1,1.06,-.12,-.05,-.5,.1,-2.65,-.12,0,-2.3,-.1,.05,.17,.5],[.36,0,.8,.12,.05,-.2,-.1,-1.5,-.35,0,-1.35,-.35,0,.2,.3],[.5,0,.5,0,0,-.3,0,-1.,0,.2,-1.,0,.2,.08,.08]],
	# Both fists over the head and down.
	[[.12,1,-.3,.06,0,-.2,0,-3.,-.12,.25,-3.05,-.12,.25,-.02,-.08],[.145,0,-.34,.06,0,-.25,0,-3.15,-.12,.2,-3.2,-.12,.2,-.02,-.1],[.19,2,.82,0,0,-.45,0,-1.45,-.25,0,-1.5,-.25,0,.2,.2],[.25,1,1.,-.04,0,-.2,0,-1.02,-.25,.02,-1.08,-.25,.02,.27,.24],[.42,0,.78,0,0,-.35,0,-1.,-.2,.05,-1.05,-.2,.05,.2,.16],[.58,0,.5,0,0,-.3,0,-.7,0,.15,-.7,0,.15,.06,.04]],
	# One hand across the face, the other straight after it.
	[[.1,1,.24,.75,.1,-.45,-.5,-2.3,.95,.4,-.8,0,.3,.08,-.05],[.18,2,.5,-.45,-.1,-.35,.3,-1.85,-.5,0,-1.4,.5,.4,.08,.2],[.23,1,.55,-.8,-.14,-.3,.55,-1.45,-1.,0,-2.2,.95,.4,.1,.2],[.33,2,.6,.45,.08,-.3,-.3,-.9,-.3,.2,-1.85,-.5,0,.1,.24],[.39,1,.55,.72,.1,-.25,-.45,-.7,0,.3,-1.45,-1.,0,.1,.2],[.52,0,.42,.1,0,-.3,0,-.9,0,.2,-1.,-.2,.1,.04,.06]],
	# A single arm brought round from far behind, the body turns with it.
	[[.12,1,.18,1.05,-.12,-.4,-.75,-1.05,1.05,.75,-.1,0,.25,.07,-.08],[.18,2,.5,-.35,.12,-.3,.2,-1.7,-.25,.15,-.3,0,.3,.1,.2],[.25,1,.62,-1.15,.2,-.25,.8,-1.4,-1.05,0,.35,0,.45,.15,.24],[.38,0,.58,-1.,.14,-.3,.7,-.95,-.75,.05,.3,0,.4,.12,.16],[.54,0,.44,-.2,.03,-.3,.1,-.7,0,.15,-.2,0,.25,.04,.03]],
	# Rears back with the chest open, then the head comes forward.
	[[.12,1,-.36,0,.05,-.85,0,.5,.1,.75,.4,.1,.75,.05,-.14],[.18,2,.72,0,0,.2,0,.1,0,.6,0,0,.6,.1,.22],[.24,1,.92,.05,-.05,.5,.1,.35,0,.7,.25,0,.7,.17,.28],[.38,0,.78,-.05,.05,.1,-.15,-.3,0,.4,-.4,0,.4,.14,.18],[.52,0,.45,0,0,-.3,0,-.7,0,.2,-.7,0,.2,.05,.04]],
	# On the ground: chest up, one hand thrown at the ankle, then it pulls.
	[[.11,1,1.02,.42,-.12,-1.15,-.3,-2.95,.5,.8,-1.75,.1,.4,0,-.08],[.18,2,1.38,-.2,.08,-1.15,.15,-2.85,-.05,.1,-1.55,.1,.5,0,.26],[.23,1,1.46,-.34,.12,-1.05,.3,-2.72,-.22,0,-1.5,.1,.55,0,.34],[.4,0,1.26,.1,-.06,-1.1,-.1,-1.95,-.1,.3,-1.9,.1,.5,0,.12],[.55,0,1.34,0,0,-1.03,0,-2.1,.2,.45,-2.1,.2,.45,0,0]],
	# No arms left. sever.gd bends the trunk, this carries it in.
	[[.11,1,.05,0,0,-.5,0,0,0,0,0,0,0,.05,-.1],[.18,2,.5,0,0,0,0,0,0,0,0,0,0,.08,.28],[.24,1,.6,0,0,.1,0,0,0,0,0,0,0,.12,.32],[.45,0,.4,0,0,-.3,0,0,0,0,0,0,0,.04,.06]]]
# The same numbers in one flat row per blow, which is several times faster.
const WIDE=15
static var flat=[]
static func table(way):
	if flat.is_empty():
		for blow in BLOWS:
			var line=PackedFloat32Array()
			for key in blow:line.append_array(PackedFloat32Array(key))
			flat.append(line)
	return flat[way]

static func gone(a,i):return a.lost.has("arm1" if i else "arm0") or a.lost.has("fore1" if i else "fore0")

# Kind and missing limbs choose the blow, the rest alternates.
static func begin(a,way=-1):
	settle(a)
	a.blow=0.
	a.lead=-a.lead
	var left=not a.lost.is_empty() and gone(a,0)
	var right=not a.lost.is_empty() and gone(a,1)
	if way<0:
		var m=a.mutation
		if left and right:way=BUTT
		elif a.crippled or m==27:way=SNATCH
		elif left or right:way=SWING
		elif m in [22,25,28]:way=RAKE
		elif m in [23,24] or a.kind==5:way=RETCH
		elif a.kind>5:way=SLAM
		elif a.kind==2:way=LUNGE
		elif a.kind==3:way=RAKE
		else:way=SWING if a.quirk>.55 and a.lead>0. else MAUL
	if left!=right:a.lead=-1. if right else 1.
	a.blow_kind=way
	a.span0=a.arms[0].scale
	a.span1=a.arms[1].scale

static func settle(a):
	if a.blow<0.:return
	a.blow=-1.
	a.grip=0.
	if a.arms.size()<2:return
	if is_instance_valid(a.arms[0]):a.arms[0].scale=a.span0
	if is_instance_valid(a.arms[1]):a.arms[1].scale=a.span1

# How much of the body the blow owns right now.
static func showing(a):return a.grip if a.blow>=0. else 0.

