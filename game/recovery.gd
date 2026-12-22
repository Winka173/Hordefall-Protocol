extends RefCounted
const Geo=preload("res://geometry.gd")
var joints=[]

func build(actor):
	for side in [-1,1]:
		var upper=Geo.new()
		upper.rod(Vector3.ZERO,Vector3.UP,.115,"62603b",.83)
		upper.rod(Vector3.UP*.56,Vector3.UP*.76,.114,"4a4931")
		upper.rod(Vector3.UP*.76,Vector3.UP,.087,"bd875c")
		var forearm=Geo.new()
		forearm.rod(Vector3.ZERO,Vector3.UP,.088,"bd875c",.71)
		forearm.rod(Vector3.UP*.64,Vector3.UP*.88,.081,"473326")
		var glove=Geo.new()
		glove.solid(Vector3.ZERO,Vector3(.163,.105,.18),"422e24")
		for j in 4:glove.box(Vector3(.037*j-.055,-.014,.09),Vector3(.031,.059,.109),"79533a")
		glove.box(Vector3(-side*.083,-.004,.046),Vector3(.051,.071,.104),"67432e")
		joints.append([upper.build(actor),forearm.build(actor),glove.build(actor)])

func link(node,a,b):
	var d=b-a
	node.transform=Transform3D(Basis(Quaternion(Vector3.UP,d.normalized())).scaled_local(Vector3(1,d.length(),1)),a)

func reach(i,shoulder,target,side):
	var v=target-shoulder
	var length=clampf(v.length(),.17,.735)
	var direction=v.normalized()
	var bend=Vector3(side*.88,-.44,-1.).slide(direction).normalized()
	var end=shoulder+direction*length
	var elbow=(shoulder+end)*.5+bend*sqrt(.37*.37-.25*length*length)
	elbow.y=maxf(.093,elbow.y)
	link(joints[i][0],shoulder,elbow)
	link(joints[i][1],elbow,end)
	joints[i][2].position=end

func finish(actor):
	if joints.is_empty():return
	for arm in actor.arms:arm.visible=true
	for limb in joints:
		for node in limb:node.queue_free()
	joints.clear()
	actor.pivot.position=Vector3.ZERO
	actor.torso.position.x=0.
	actor.torso.position.z=0.
	for leg in actor.thighs:leg.rotation=Vector3.ZERO
	actor.weapon.visible=true
	actor.animate(0.,0.,0.)

func pose(actor,t):
	if joints.is_empty():build(actor)
	actor.visible=true
	actor.weapon.visible=t>12.64
	var unsling=smoothstep(12.64,13.1,t)
	actor.weapon.position=Vector3(.21,.26,-.12).lerp(Vector3(.035,.425,.035),unsling)
	actor.weapon.rotation=Vector3(1.52-.63*unsling,0.,-.78+.55*unsling)
	var pull=smoothstep(10.03,11.69,t)
	var brace=smoothstep(11.51,12.02,t)
	var knee=smoothstep(11.88,12.4,t)
	var rise=smoothstep(12.38,13.05,t)
	var draw=smoothstep(12.68,13.09,t)
	var phase=(t-10.03)*TAU*1.43
	var sway=sin(phase)*(1.-brace)
	var advance=pull-.026*sway*sway
	actor.position=Vector3(-2.84,.45,-.53).lerp(Vector3(-1.47,0,1.61),advance)
	actor.position.y=.46*(1.-smoothstep(10.03,10.67,t))
	actor.rotation=Vector3(0,.57+.091*sway+.37*knee,0)
	var hip=.24+.042*absf(sway)+.19*brace+.096*knee+.411*rise
	actor.pivot.position=Vector3(sway*.064,hip-.937,.18*knee*(1.-rise))
	var torso=actor.torso
	torso.position=Vector3(0,.916,0)
	torso.rotation=Vector3(1.41-.21*brace-.31*knee-.784*rise+.072*sway,.16*sway,-.12*sway)
	actor.head.rotation=Vector3(-.69+.56*rise+.14*cos(phase)*(1.-rise),-.27*sway+.47*sin(knee*PI),.12*sway)
	for i in 2:
		actor.arms[i].visible=false
		var side=2*i-1
		var stride=side*sway
		var lift=maxf(0,side*cos(phase))*(1.-brace)
		var thigh=lerpf(1.24+.29*stride,.39,brace)
		var shin=1.57-thigh+.24*lift
		thigh=lerpf(thigh,-1.32 if i==0 else .43,knee)
		shin=lerpf(shin,1.27 if i==0 else 1.22,knee)
		actor.thighs[i].rotation=Vector3(lerpf(thigh,-.189,rise),0,side*(.27+.13*stride)*(1.-rise))
		actor.calves[i].rotation.x=lerpf(shin,.285,rise)
		var shoulder=actor.pivot.transform*torso.transform*actor.arms[i].position
		var hand=Vector3(side*(.382+.057*stride),.063+.171*lift,.77+.349*stride-.21*brace)
		var release=smoothstep(11.97+i*.33,12.59+i*.28,t)
		hand=hand.lerp(Vector3(side*.232,hip+.14,.43),release)
		var grip=actor.pivot.transform*torso.transform*actor.weapon.transform*Vector3(.025*side,-.048,.6 if i==0 else .28)
		hand=hand.lerp(grip,draw)
		reach(i,shoulder,hand,side)
