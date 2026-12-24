extends RefCounted
# Whole-body moves for kind 0: throws, blows, first aid, opening, getting up,
# leaping and six ways to die. Pictures only: no rule reads any of this.
# The left hand does the work, so the right one never lets go of the gun.
const Pose=preload("res://arm_pose.gd")
const T=preload("res://tailor.gd")
const Paint=preload("res://art/materials.gd")
const LENGTH={"throw":.44,"smash":.5,"slash":.5,"spray":.62,"mend":.95,"open":.7,"rise":1.1}
const STAY=10
static var props={}
static var bodies=[]

static func play(a,id,tool=""):
	if not a.dying.is_empty():return
	if a.act and a.act!=id and a.act_time<LENGTH[a.act]*.6 and id in ["mend","open"]:return
	drop(a)
	a.act=id
	a.act_time=0.
	if tool:
		a.held=MeshInstance3D.new()
		a.held.mesh=prop(tool)
		a.fores[1].add_child(a.held)

static func drop(a):
	if a.held:a.held.queue_free()
	a.held=null

static func stop(a):
	drop(a)
	if a.act and a.busy_hand:Pose.release(a,1,.14)
	a.busy_hand=false
	a.act=""

static func prop(id):
	if props.has(id):return props[id]
	var g=T.new()
	match id:
		"ball":
			g.ball(Vector3(0,-.44,.07),Vector3(.13,.15,.13),"4a5233",7)
			g.box(Vector3(0,-.36,.07),Vector3(.05,.05,.05),"b9a25a")
		"bottle":
			g.rod(Vector3(0,-.36,.06),Vector3(0,-.56,.08),.06,"6d7a3c")
			g.rod(Vector3(0,-.56,.08),Vector3(0,-.68,.09),.03,T.glow("ff9a35",.9),.4)
		"flesh":
			g.ball(Vector3(0,-.46,.07),Vector3(.2,.24,.18),"8c3a35",8)
			for i in 3:g.spike(Vector3(-.05+.05*i,-.52,.08),Vector3(-.09+.09*i,-.66,.1),.03,"d9c9a0")
		"hammer":
			g.rod(Vector3(0,-.2,.05),Vector3(0,-1.06,.12),.028,"7a5a38")
			g.box(Vector3(0,-1.06,.12),Vector3(.17,.17,.36),"55595c")
			g.box(Vector3(0,-1.06,.31),Vector3(.19,.19,.04),"8d9194")
		"saw":
			g.box(Vector3(0,-.44,.08),Vector3(.2,.28,.22),"b5532a")
			g.box(Vector3(0,-.82,.08),Vector3(.035,.56,.13),"8d9194")
			for i in 7:
				for x in [-1,1]:g.box(Vector3(0,-.6-.07*i,.08+.075*x),Vector3(.045,.035,.03),"33363a")
		"spray":
			g.rod(Vector3(0,-.42,-.12),Vector3(0,-.42,.3),.1,"a8342a")
			g.rod(Vector3(0,-.42,.3),Vector3(0,-.62,.33),.04,"2a2a2c",.6)
		_:
			g.rod(Vector3(0,-.38,.06),Vector3(0,-.56,.06),.032,"d8ded8")
			g.rod(Vector3(0,-.56,.06),Vector3(0,-.68,.06),.009,"9aa0a4")
			g.solid(Vector3(0,-.46,.09),Vector3(.05,.1,.03),"b93a2c")
	props[id]=g.mesh(Paint.MACHINE)
	return props[id]

static func path(points,t):
	# points: [time, place]. Eased between neighbours.
	if t<=points[0][0]:return points[0][1]
	for i in range(1,points.size()):
		if t<=points[i][0]:return points[i-1][1].lerp(points[i][1],smoothstep(points[i-1][0],points[i][0],t))
	return points[-1][1]

# Bends both legs so the hips sink by d. The feet stand at `feet` ahead of them.
static func sink(a,d,feet=[0.,0.]):
	a.pivot.position.y=-d
	for i in 2:
		var side=i*2-1
		var f=.035+sin(a.clock)*a.stride_weight*side*.322+feet[i]
		var down=.936-d
		var n=clampf(Vector2(f,down).length(),.12,.946)
		var knee=acos(clampf((n*n-.443*.443-.504*.504)/(2.*.443*.504),-1.,1.))
		a.thighs[i].rotation.x=-atan2(f,down)-atan2(.504*sin(knee),.443+.504*cos(knee))
		a.calves[i].rotation.x=knee

# Called by animate() before the gun is placed. Returns how far the gun lowers.
static func body(a,dt):
	var calm=a.Wardrobe.calm
	var rest=(1.-a.combat_pose)*(1.-a.stride_weight)
	var tired=1.+1.3*float(a.limp>.5)
	a.torso.rotation.x+=.02*tired*sin(a.breath*(1.+.5*float(a.limp>.5)))*(1.-a.stride_weight)
	a.torso.position.y+=.006*tired*sin(a.breath)*rest
	a.still=a.still+dt if rest>.9 and not a.act else 0.
	if a.still>3. and not calm:
		# Nobody stands like a post: shift the weight, look over a shoulder.
		var k=smoothstep(3.,4.2,a.still)
		var glance=sin(a.still*.62)
		a.head.rotation.y+=.5*k*signf(glance)*smoothstep(.35,.8,absf(glance))
		a.torso.rotation.z+=.035*k*sin(a.still*.47)
	if a.toss>0. and a.act!="throw":play(a,"throw","flesh" if a.toss>.375 else "ball")
	if a.act:
		if a.roll_elapsed>=0. or (a.act in ["mend","open"] and a.firing_pose):stop(a)
	var low=0.
	if a.act:
		a.act_time+=dt
		var t=a.act_time/LENGTH[a.act]
		if t>=1.:stop(a)
		else:low=move(a,t)
	if a.act not in ["open","rise"] and a.roll_elapsed<0. and a.pivot.position.y!=0.:a.pivot.position=Vector3.ZERO
	return low

static func reach(a,point,palm=null):
	if a.load_phase>=0. and a.act!="throw":return
	a.busy_hand=true
	Pose.hold(a,1,point,.07,null,palm)

static func move(a,t):
	var bell=smoothstep(0.,.22,t)*(1.-smoothstep(.72,1.,t))
	match a.act:
		"throw":
			var twist=path([[0.,Vector3.ZERO],[.24,Vector3(-.12,.42,.05)],[.55,Vector3(.24,-.42,-.09)],[1.,Vector3.ZERO]],t)
			a.torso.rotation+=twist
			a.head.rotation.y-=twist.y*.8
			if t<.72:reach(a,path([[0.,Vector3(.3,.5,.2)],[.24,Vector3(.52,.86,-.3)],[.4,Vector3(.36,1.1,.12)],[.56,Vector3(.12,.62,.62)],[.72,Vector3(.02,.32,.5)]],t))
			elif a.busy_hand:
				a.busy_hand=false
				Pose.release(a,1,.12)
			if a.held and t>.5:drop(a)
			return .12*bell
		"smash":
			var twist=path([[0.,Vector3.ZERO],[.34,Vector3(-.3,.3,.06)],[.58,Vector3(.52,-.22,-.05)],[1.,Vector3.ZERO]],t)
			a.torso.rotation+=twist
			a.head.rotation.x-=twist.x*.6
			reach(a,path([[0.,Vector3(.3,.5,.3)],[.34,Vector3(.36,1.12,-.02)],[.56,Vector3(.1,.36,.64)],[1.,Vector3(.16,.3,.5)]],t))
			return .5*bell
		"slash":
			a.torso.rotation.y+=path([[0.,Vector3.ZERO],[.25,Vector3(.55,0,0)],[.75,Vector3(-.65,0,0)],[1.,Vector3.ZERO]],t).x
			a.torso.rotation.x+=.16*bell
			reach(a,path([[0.,Vector3(.4,.4,.3)],[.25,Vector3(.74,.46,.26)],[.5,Vector3(.4,.4,.62)],[.78,Vector3(-.14,.36,.62)]],t)+Vector3(0,.012*sin(t*150.),0))
			return .45*bell
		"spray":
			a.torso.rotation.y+=.34*sin(t*TAU)*bell
			a.torso.rotation.x+=.1*bell
			reach(a,Vector3(.26,.36,.52))
			return .3*bell
		"mend":
			a.head.rotation.x+=.34*bell
			a.torso.rotation.x+=.1*bell
			reach(a,path([[0.,Vector3(.3,.4,.3)],[.22,Vector3(.27,.12,.14)],[.46,Vector3(-.1,.44,.32)],[.56,Vector3(-.2,.42,.2)],[.8,Vector3(-.2,.42,.2)],[1.,Vector3(.1,.4,.35)]],t))
			return .42*bell
		"open":
			var k=bell*(1.-.75*a.stride_weight)
			sink(a,.3*k,[-.16*k,.16*k])
			a.torso.rotation.x+=.36*k
			reach(a,path([[0.,Vector3(.2,.4,.4)],[.35,Vector3(.16,.05,.6)],[.55,Vector3(.24,.02,.56)],[.75,Vector3(.24,.34,.6)]],t))
			return .5*bell
		"rise":
			# Struck down to one knee, a hand on the ground, then up again.
			var k=smoothstep(0.,.14,t)*(1.-smoothstep(.55,1.,t))*(1.-.6*a.stride_weight)
			sink(a,.43*k,[-.34*k,.2*k])
			a.torso.rotation.x+=.62*k
			a.torso.rotation.z+=.12*k
			a.head.rotation.x+=.3*k*(1.-smoothstep(.35,.6,t))
			if t<.68:reach(a,Vector3(.34,.3,.3).lerp(Vector3(.3,-.12,.42),k))
			elif a.busy_hand:
				a.busy_hand=false
				Pose.release(a,1,.2)
			return .8*k
	return 0.

# --- Leaping -----------------------------------------------------------------
# A dash that crosses a body, a pit or a fire goes over it instead of through.
static func over(g,dir):
	var p=g.flat(g.player)
	var ground=g.arena.terrain.height(p)
	for i in range(1,6):
		if absf(g.arena.terrain.height(p+dir*.45*i)-ground)>.2:return true
	for z in g.fallen:
		if is_instance_valid(z) and beside(g.flat(z)-p,dir,.5):return true
	for f in g.traps:
		if f.kind==1 and beside(f.pos-p,dir,f.radius*.7):return true
	return false

static func beside(d,dir,wide):
	return d.dot(dir)>.3 and d.dot(dir)<2.2 and absf(d.cross(dir))<wide

static func leap(a,dt):
	a.roll_elapsed+=dt
	var t=clampf(a.roll_elapsed/.37,0.,1.)
	var k=smoothstep(0.,.2,t)*(1.-smoothstep(.74,1.,t))
	var yaw=wrapf(a.roll_heading-a.rotation.y,-PI,PI)
	a.pivot.rotation=Vector3(0,lerp_angle(a.pivot.rotation.y,yaw,k),0)
	a.pivot.position=Vector3(0,.5*sin(PI*t),0)
	a.torso.rotation.x+=.42*k
	a.torso.rotation.z-=.16*k
	a.thighs[0].rotation.x=lerpf(a.thighs[0].rotation.x,-.35,k)
	a.calves[0].rotation.x=lerpf(a.calves[0].rotation.x,1.75,k)
	a.thighs[1].rotation.x=lerpf(a.thighs[1].rotation.x,-1.62,k)
	a.calves[1].rotation.x=lerpf(a.calves[1].rotation.x,.5,k)
	if a.load_phase<0.:
		if t<.8:Pose.hold(a,1,Vector3(.62,.5,.1),.06)
		else:Pose.release(a,1,.1)
	if t>=1.:
		a.pivot.position=Vector3.ZERO
		a.roll_elapsed=-1.

# --- Dying -------------------------------------------------------------------
# 0 on the back, 1 on the face, 2 spun round, 3 blown away, 4 crumpled, 5 burning.
static func style(g,reason):
	if reason in ["BLAST","BARREL"]:return 3
	if reason=="FIRE":return 5
	if reason in ["ACID","POISON","VENOM","TOXIN","GAS"]:return 4
	var d=g.fx_field.injury
	if d==Vector2.ZERO:return 4
	var front=d.dot(Vector2(sin(g.player.rotation.y),cos(g.player.rotation.y)))
	return 0 if front>.45 else (1 if front<-.45 else 2)

static func fall(a,kind,side=1.):
	if not a.dying.is_empty():return
	stop(a)
	a.roll_elapsed=-1.
	a.dying={"t":0.,"kind":kind,"side":side,"loose":false,"drop":0.}

static func die(a,dt):
	var d=a.dying
	if d.t>2.2:return
	d.t+=dt
	var slow=1.5 if d.kind in [4,5] else 1.05
	var t=clampf(d.t/slow,0.,1.)
	a.stride_weight=0.
	a.firing_pose=false
	var side=d.side
	var tilt=Vector3.ZERO
	var lift=0.
	var push=Vector3.ZERO
	var knees=0.
	var hands=[Vector3(-.5,.62,.2),Vector3(.5,.62,.2)]
	var lean=Vector3.ZERO
	var hit=smoothstep(0.,.3,t)
	var down=pow(smoothstep(.24,.8,t),1.5)
	match d.kind:
		0:
			tilt=Vector3(-1.5*down,.18*side*down,0)
			lift=.2*down
			push=Vector3(0,0,-.35*hit)
			lean=Vector3(-.3*hit*(1.-down),0,.1*side)
			hands=[Vector3(-.62,.72,.18),Vector3(.68,.5+.3*down,.12)]
		1:
			knees=.42*smoothstep(0.,.36,t)*(1.-down)
			tilt=Vector3(1.46*down,.2*side*down,0)
			lift=.17*down
			lean=Vector3(-.24*hit*(1.-down)+.05,.2*side*down,0)
			hands=[Vector3(-.42,.42,.4).lerp(Vector3(-.46,.86,.12),down),Vector3(.3,.3,.42).lerp(Vector3(.36,.98,.1),down)]
		2:
			tilt=Vector3(-.2*down,2.7*side*smoothstep(0.,.75,t),1.46*side*down)
			lift=.24*down
			lean=Vector3(.25*hit,.5*side*hit*(1.-down),0)
			hands=[Vector3(-.58,.56,.24),Vector3(.44,.24,.42)]
		3:
			var air=clampf(t/.62,0.,1.)
			tilt=Vector3(-1.5*smoothstep(0.,.8,air)-.1*sin(PI*clampf((t-.62)/.3,0.,1.)),.5*side*air,.3*side*sin(PI*air))
			lift=1.15*sin(PI*air)+.2*air+.12*sin(PI*clampf((t-.62)/.3,0.,1.))
			push=Vector3(.3*side*air,0,-2.1*smoothstep(0.,1.,t))
			lean=Vector3(.35*sin(PI*air),0,.2*side)
			hands=[Vector3(-.66,.66,.28),Vector3(.68,.86,.2)]
		4:
			knees=.44*smoothstep(0.,.42,t)*(1.-smoothstep(.55,.95,t))
			var over=pow(smoothstep(.5,1.,t),1.4)
			tilt=Vector3(.5*over,.3*side*over,-1.4*side*over)
			lift=.23*over
			lean=Vector3(.66*hit,0,.1*side)
			hands=[Vector3(-.12,.2,.28),Vector3(.12,.24,.3)]
			down=over
		5:
			var flail=(1.-smoothstep(.5,.7,t))
			knees=.4*smoothstep(.3,.55,t)*(1.-smoothstep(.6,.95,t))
			var over=pow(smoothstep(.6,1.,t),1.4)
			tilt=Vector3(1.46*over,.7*sin(t*13.)*flail,0)
			lift=.17*over
			lean=Vector3(.2*sin(t*17.)*flail+.2,.5*sin(t*15.)*flail,0)
			hands=[Vector3(-.5+.12*sin(t*31.)*flail,.8,.22),Vector3(.5+.12*sin(t*27.)*flail,.84,.22)]
			down=over
	var bounce=.05*sin(PI*clampf((t-.8)/.2,0.,1.)) if d.kind!=3 else 0.
	a.torso.position.y=.916
	a.torso.rotation=lean
	a.head.rotation=Vector3(-.25*hit+.3*down*(-1. if d.kind in [0,3] else 1.),.5*side*down,.24*side*down)
	sink(a,knees,[-.2,-.28] if knees>0. else [0.,0.])
	a.pivot.rotation=tilt
	a.pivot.position=Vector3(0,lift-knees+bounce,0)+push
	for i in 2:
		var s=i*2-1
		a.thighs[i].rotation.x=lerpf(a.thighs[i].rotation.x,-.18-.34*float(s==side),down)
		a.calves[i].rotation.x=lerpf(a.calves[i].rotation.x,.2+.62*float(s==side),down)
		a.thighs[i].rotation.z=.16*s*down
		Pose.hold(a,i,hands[i],.12)
	loosen(a,d,dt)
	Pose.solve(a,dt)
	a.Wardrobe.motion(a,dt)

# The gun leaves the hand and lands beside the body.
static func loosen(a,d,dt):
	if not is_instance_valid(a.weapon):return
	if not d.loose:
		if d.t<.12:return
		d.loose=true
		a.weapon.reparent(a)
		d.drop=1.6
	var w=a.weapon
	if w.position.y<=.08:return
	d.drop-=9.8*dt
	w.position+=Vector3(-.7*d.side,d.drop,.5)*dt
	w.rotation+=Vector3(2.4,4.*d.side,0)*dt
	if w.position.y<=.08:
		w.position.y=.08
		w.rotation=Vector3(0,w.rotation.y,PI*.5)

static func bury(g,a,dir=Vector2.ZERO):
	fall(a,[0,1,2,4][absi(hash(g.kills+bodies.size()*7+int(a.position.x*10.)))%4],-1. if bodies.size()%2 else 1.)
	bodies=bodies.filter(func(b):return is_instance_valid(b) and not b.is_queued_for_deletion())
	bodies.append(a)
	while bodies.size()>STAY:bodies.pop_front().queue_free()

static func tick(dt):
	for b in bodies:
		if is_instance_valid(b) and not b.is_queued_for_deletion():die(b,dt)
