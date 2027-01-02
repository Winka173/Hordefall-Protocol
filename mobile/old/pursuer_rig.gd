extends RefCounted
# The body of the pursuer. One silhouette that nobody else has: antlers over a
# bone mask, a black mantle and a long blade made of a leaf spring that drags
# behind. Every escape leaves something in the flesh: plates first, spikes next.
const Rig=preload("res://old/breed_rig.gd")
const HIDE="2a2830"
const CLOAK="17161b"
const BONE="d9cfb4"
const EYE="ff3d5a"

static func dress(z,form):
	z.set_meta("dressed",form)
	z.scale=Vector3.ONE*(1.3+.07*form)
	# The common wardrobe leaves this body alone.
	z.feel.merge({"seed":0,"fit":0,"gait":0},true)
	for parent in [z.head,z.torso]:
		for n in parent.get_children():
			if n is MeshInstance3D and n!=z.head and n not in z.arms:n.queue_free()
	z.torso.scale=Vector3.ONE
	z.head.scale=Vector3.ONE
	Rig.put(z,z.torso,"pursuer/torso",Rig.CLOTH,func(g):
		g.loft([[-.07,.36,.29,0],[.08,.39,.31,.005],[.24,.33,.25,.015],[.42,.5,.35,.01],[.57,.6,.37,-.02],[.67,.46,.3,-.04],[.75,.2,.21,-.03]],HIDE,10)
		for s in [-1,1]:
			for j in 4:g.rod(Vector3(.2*s,.28+j*.075,.1),Vector3(.02*s,.25+j*.075,.2),.02,BONE,.6,5)
		# A mantle of torn strips, longest at the back.
		for row in [[.7,.68,13,.72],[.55,.62,11,.66],[.36,.52,9,.6]]:
			for j in row[2]:
				var a=lerpf(1.5,4.8,float(j)/(row[2]-1.))
				var top=Vector3(sin(a)*row[1]*.5,row[0],cos(a)*.25)
				var mid=top+Vector3(sin(a)*.15,-row[3]*.5,cos(a)*.19)
				g.rod(top,mid,.05,Color(CLOAK).lightened(.05*((j+int(row[0]*10))%4)),.85,4)
				g.rod(mid,mid+Vector3(.06*sin(j*2.),-row[3]*(.45+.18*sin(j*1.7)),.03+.08*cos(a)),.042,Color("2c2327").lightened(.04*(j%3)),.12,4)
		# What the others wore hangs from a chain.
		for j in 7:
			var a=lerpf(-1.1,1.1,j/6.)
			g.solid(Vector3(sin(a)*.27,.6-.13*cos(a),.2+.03*cos(a)),Vector3(.05,.07,.025),"b9b19a" if j%2 else "8a7a58",.8,Vector3(0,0,a),6))
	Rig.put(z,z.head,"pursuer/head",Rig.FLESH,func(g):
		g.loft([[-.25,.12,.15,.12],[-.14,.2,.25,.09],[.03,.27,.32,.01],[.16,.24,.28,-.04],[.23,.1,.12,-.06]],HIDE,10)
		g.solid(Vector3(0,-.06,.17),Vector3(.23,.4,.13),BONE,.66,Vector3(.12,0,0),7)
		g.solid(Vector3(0,-.24,.24),Vector3(.12,.16,.12),BONE,.6,Vector3(.3,0,0),6)
		for s in [-1,1]:
			g.solid(Vector3(.065*s,.02,.235),Vector3(.075,.085,.04),"120f12",.8)
			g.solid(Vector3(.065*s,.02,.252),Vector3(.05,.05,.03),EYE,.7)
			var root=Vector3(.1*s,.17,-.02)
			var one=root+Vector3(.17*s,.2,-.05)
			var two=one+Vector3(.09*s,.27,.03)
			g.rod(root,one,.035,"b7a988",.8,6)
			g.rod(one,two,.029,"b7a988",.45,6)
			g.rod(two,two+Vector3(-.04*s,.17,.05),.016,BONE,.1,5)
			g.rod(one,one+Vector3(.17*s,.09,.08),.024,BONE,.1,5)
			g.rod(one.lerp(two,.55),one.lerp(two,.55)+Vector3(.15*s,.12,-.04),.021,BONE,.1,5)
		Rig.fangs(g,Vector3(0,-.26,.2),.05,.07,6,.09,-1.))
	for i in 2:
		var s=i*2-1
		Rig.put(z,z.arms[i],"pursuer/arm%d"%i,Rig.FLESH,func(g):
			Rig.arm(g,s,HIDE,"77717a",.86,.07 if i==0 else .0)
			if i==1:
				# Leaf spring, ground sharp, bound to the wrist with cable.
				var wrist=Vector3(-.04,-.68,.17)
				for j in 6:
					var t=j/6.
					var a=wrist+Vector3(.01,-.05-t*.74,.04+.34*t*t+.12*t)
					var b=wrist+Vector3(.01,-.05-(t+1./6.)*.74,.04+.34*pow(t+1./6.,2.)+.12*(t+1./6.))
					g.rod(a,b,.062*(1.-.12*j),"6c6f74" if j%2 else "8b9096",.86,4)
				for j in 3:g.solid(wrist+Vector3(0,.04-.05*j,.0),Vector3(.15,.03,.15),"3a2d22",.95,Vector3(0,j,0),7))
		Rig.leg(z,i,"pursuer/","25232a","1b191c",.84)
	if form>0:
		Rig.add(z,z.torso,"pursuer/plates",Rig.STEEL,func(g):
			for s in [-1,1]:
				g.solid(Vector3(.31*s,.6,-.01),Vector3(.3,.15,.36),"5c5f63",.7,Vector3(0,0,-.35*s),7)
				Rig.bolts(g,[Vector3(.35*s,.67,.1),Vector3(.35*s,.67,-.1)])
			g.box(Vector3(.04,.33,.19),Vector3(.32,.28,.04),"6b4a35",Vector3(-.1,0,.12)))
	if form>1:
		Rig.add(z,z.torso,"pursuer/spikes",Rig.FLESH,func(g):
			for j in 7:
				var at=Vector3(.2*sin(j*2.3),.74-j*.085,-.2)
				g.rod(at,at+Vector3(.2*sin(j*2.3),.2+.05*(j%3),-.28),.045,BONE,.06,5))

# After the common walk: low and forward, the blade trailing.
static func pose(z,state,t):
	match state:
		"stalk":
			z.torso.rotation.x+=.22
			z.head.rotation.x-=.3
			z.arms[1].rotation=Vector3(.35,0,.22)
		"rush":
			z.torso.rotation.x+=.42
			z.head.rotation.x-=.4
			z.arms[1].rotation=Vector3(-2.35+.25*sin(t*9.),0,.35) if z.swipe<=0. else Vector3(-.4-1.2*z.swipe,0,-.1)
		"flee","back":
			z.torso.rotation.x+=.5
			z.arms[0].rotation=Vector3(-1.15,-.55,0)
